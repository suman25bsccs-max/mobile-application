#include "leak_alert_core.hpp"

#include <algorithm>
#include <iomanip>
#include <sstream>

namespace leakalert {

MainTankMonitor::MainTankMonitor(double capacityLiters, double currentLiters,
                                 int lowThresholdPct, int overflowThresholdPct)
    : capacityLiters_(capacityLiters > 0 ? capacityLiters : 2000.0),
      currentLiters_(std::clamp(currentLiters, 0.0, capacityLiters_)),
      lowThresholdPct_(lowThresholdPct),
      overflowThresholdPct_(overflowThresholdPct) {}

void MainTankMonitor::setLevelLiters(double liters) {
    currentLiters_ = std::clamp(liters, 0.0, capacityLiters_);
}

double MainTankMonitor::percentage() const {
    return (currentLiters_ / capacityLiters_) * 100.0;
}

TankStatus MainTankMonitor::status() const {
    const double pct = percentage();
    if (pct >= overflowThresholdPct_) return TankStatus::OverflowRisk;
    if (pct >= 60.0) return TankStatus::Optimal;
    if (pct >= lowThresholdPct_) return TankStatus::Moderate;
    if (pct >= 10.0) return TankStatus::Low;
    return TankStatus::CriticalEmpty;
}

std::string MainTankMonitor::statusString() const {
    switch (status()) {
        case TankStatus::Optimal: return "OPTIMAL";
        case TankStatus::Moderate: return "MODERATE";
        case TankStatus::Low: return "LOW";
        case TankStatus::CriticalEmpty: return "CRITICAL_EMPTY";
        case TankStatus::OverflowRisk: return "OVERFLOW_RISK";
    }
    return "UNKNOWN";
}

std::string MainTankMonitor::toJson() const {
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(1)
        << "{\"tankId\":\"tank-main-top\","
        << "\"floor\":\"Second Floor (Top)\","
        << "\"currentLiters\":" << currentLiters_ << ","
        << "\"capacityLiters\":" << capacityLiters_ << ","
        << "\"percentage\":" << percentage() << ","
        << "\"status\":\"" << statusString() << "\"}";
    return oss.str();
}

SmartValveController::SmartValveController(std::string valveId,
                                           std::string floorLabel,
                                           bool autoShutoffEnabled,
                                           double burstFlowThresholdLpm)
    : valveId_(std::move(valveId)),
      floorLabel_(std::move(floorLabel)),
      autoShutoffEnabled_(autoShutoffEnabled),
      burstFlowThresholdLpm_(burstFlowThresholdLpm) {}

void SmartValveController::setConnected(bool connected) {
    connected_ = connected;
    if (!connected_) {
        position_ = ValvePosition::Fault;
        lastReason_ = "URGENT: Actuator disconnected";
    } else if (position_ == ValvePosition::Fault) {
        position_ = ValvePosition::Open;
        lastReason_ = "Reconnected";
    }
}

bool SmartValveController::commandCloseAndVerify(
    const std::string& reason, const std::string& triggerSensor) {
    triggeredBy_ = triggerSensor;
    if (!connected_) {
        position_ = ValvePosition::Fault;
        lastReason_ = "FAULT: Close command unverified (valve offline)";
        return false;
    }
    // Simulated limit-switch confirmation
    position_ = ValvePosition::ClosedVerified;
    lastReason_ = reason;
    return true;
}

bool SmartValveController::commandOpen(bool hasActiveCriticalLeak,
                                       bool forceOverride) {
    if (!connected_) {
        position_ = ValvePosition::Fault;
        lastReason_ = "FAULT: Open command failed (valve offline)";
        return false;
    }
    if (hasActiveCriticalLeak && !forceOverride) {
        lastReason_ = "Blocked: active critical leak requires override";
        return false;
    }
    position_ = ValvePosition::Open;
    triggeredBy_.clear();
    lastReason_ = forceOverride ? "Opened with homeowner override"
                                : "Opened normally";
    return true;
}

std::string SmartValveController::toStateJson() const {
    const std::string posStr =
        position_ == ValvePosition::Open ? "OPEN"
        : position_ == ValvePosition::ClosedVerified ? "CLOSED_VERIFIED"
                                                     : "FAULT";
    std::ostringstream oss;
    oss << "{"
        << "\"valveId\":\"" << valveId_ << "\","
        << "\"floor\":\"" << floorLabel_ << "\","
        << "\"position\":\"" << posStr << "\","
        << "\"connected\":" << (connected_ ? "true" : "false") << ","
        << "\"autoShutoff\":" << (autoShutoffEnabled_ ? "true" : "false") << ","
        << "\"triggeredBy\":\"" << triggeredBy_ << "\","
        << "\"reason\":\"" << lastReason_ << "\""
        << "}";
    return oss.str();
}

std::string LeakDetector::severityToString(Severity s) {
    switch (s) {
        case Severity::Critical: return "CRITICAL";
        case Severity::Warning: return "WARNING";
        case Severity::Info:
        default: return "INFO";
    }
}

std::vector<AlertEvent> LeakDetector::evaluate(
    const SensorTelemetry& t, SmartValveController& valve) const {
    std::vector<AlertEvent> alerts;

    if (t.moisturePercent >= kCriticalMoisture) {
        alerts.push_back({
            Severity::Critical, t.sensorId, t.floorLabel, t.room,
            "Water Leak Detected",
            "Moisture reached " + std::to_string(static_cast<int>(t.moisturePercent)) + "%",
        });
        if (valve.autoShutoffEnabled()) {
            const bool verified = valve.commandCloseAndVerify(
                "Auto-shutoff verified: stopping supply to all 3 floors",
                t.sensorId + " (" + t.floorLabel + ", " + t.room + ")");
            if (!verified) {
                alerts.push_back({
                    Severity::Critical, valve.valveId(), "Second Floor (Top)",
                    "Overhead Tank Room", "URGENT: Valve Close Failed",
                    "Top-floor main valve did not confirm shutoff!"
                });
            }
        }
    } else if (t.moisturePercent >= kWarningMoisture) {
        alerts.push_back({
            Severity::Warning, t.sensorId, t.floorLabel, t.room,
            "Elevated Moisture",
            "Moisture at " + std::to_string(static_cast<int>(t.moisturePercent)) + "%",
        });
    }

    if (t.flowLpm >= valve.burstThresholdLpm()) {
        alerts.push_back({
            Severity::Critical, t.sensorId, t.floorLabel, t.room,
            "Burst Flow Detected",
            "Flow exceeded threshold (" + std::to_string(static_cast<int>(t.flowLpm)) + " L/min)",
        });
        if (valve.autoShutoffEnabled()) {
            valve.commandCloseAndVerify(
                "Auto-shutoff: burst flow on " + t.floorLabel,
                t.sensorId);
        }
    }

    if (t.pressurePsi > 0 &&
        (t.pressurePsi < kMinSafePressure || t.pressurePsi > kMaxSafePressure)) {
        alerts.push_back({
            Severity::Warning, t.sensorId, t.floorLabel, t.room,
            "Pressure Anomaly",
            "Pressure reading out of 25-85 PSI safe range",
        });
    }

    if (t.batteryPercent <= kLowBattery) {
        alerts.push_back({
            Severity::Warning, t.sensorId, t.floorLabel, t.room,
            "Low Battery",
            "Sensor battery at " + std::to_string(t.batteryPercent) + "%",
        });
    }

    return alerts;
}

std::string LeakDetector::toTelemetryJson(const SensorTelemetry& t) {
    std::ostringstream oss;
    oss << std::fixed << std::setprecision(1)
        << "{"
        << "\"sensorId\":\"" << t.sensorId << "\","
        << "\"floor\":\"" << t.floorLabel << "\","
        << "\"room\":\"" << t.room << "\","
        << "\"flowLpm\":" << t.flowLpm << ","
        << "\"pressurePsi\":" << t.pressurePsi << ","
        << "\"moisturePercent\":" << t.moisturePercent << ","
        << "\"batteryPercent\":" << t.batteryPercent << ","
        << "\"rssiDbm\":" << t.rssiDbm
        << "}";
    return oss.str();
}

} // namespace leakalert
