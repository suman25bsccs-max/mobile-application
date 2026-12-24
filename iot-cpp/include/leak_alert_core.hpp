#ifndef LEAK_ALERT_CORE_HPP
#define LEAK_ALERT_CORE_HPP

#include <string>
#include <vector>

namespace leakalert {

enum class Severity { Info, Warning, Critical };
enum class ValvePosition { Open, ClosedVerified, Fault };
enum class TankStatus { Optimal, Moderate, Low, CriticalEmpty, OverflowRisk };

struct SensorTelemetry {
    std::string sensorId;
    std::string floorLabel;
    std::string room;
    double flowLpm = 0.0;
    double pressurePsi = 58.0;
    double moisturePercent = 15.0;
    int batteryPercent = 100;
    int rssiDbm = -55;
};

struct AlertEvent {
    Severity severity;
    std::string sensorId;
    std::string floorLabel;
    std::string room;
    std::string title;
    std::string detail;
};

class MainTankMonitor {
public:
    MainTankMonitor(double capacityLiters = 2000.0,
                    double currentLiters = 1520.0,
                    int lowThresholdPct = 25,
                    int overflowThresholdPct = 95);

    void setLevelLiters(double liters);
    double capacityLiters() const { return capacityLiters_; }
    double currentLiters() const { return currentLiters_; }
    double percentage() const;
    TankStatus status() const;
    std::string statusString() const;
    std::string toJson() const;

private:
    double capacityLiters_;
    double currentLiters_;
    int lowThresholdPct_;
    int overflowThresholdPct_;
};

class SmartValveController {
public:
    SmartValveController(std::string valveId,
                         std::string floorLabel = "Second Floor (Top)",
                         bool autoShutoffEnabled = true,
                         double burstFlowThresholdLpm = 25.0);

    ValvePosition position() const { return position_; }
    bool autoShutoffEnabled() const { return autoShutoffEnabled_; }
    bool isConnected() const { return connected_; }
    double burstThresholdLpm() const { return burstFlowThresholdLpm_; }
    const std::string& valveId() const { return valveId_; }
    const std::string& triggeredBy() const { return triggeredBy_; }

    void setAutoShutoff(bool enabled) { autoShutoffEnabled_ = enabled; }
    void setConnected(bool connected);
    bool commandCloseAndVerify(const std::string& reason,
                               const std::string& triggerSensor = "");
    bool commandOpen(bool hasActiveCriticalLeak, bool forceOverride = false);
    std::string toStateJson() const;

private:
    std::string valveId_;
    std::string floorLabel_;
    ValvePosition position_ = ValvePosition::Open;
    bool connected_ = true;
    bool autoShutoffEnabled_ = true;
    double burstFlowThresholdLpm_ = 25.0;
    std::string lastReason_ = "Initial boot";
    std::string triggeredBy_;
};

class LeakDetector {
public:
    static constexpr double kCriticalMoisture = 65.0;
    static constexpr double kWarningMoisture = 45.0;
    static constexpr double kMinSafePressure = 25.0;
    static constexpr double kMaxSafePressure = 85.0;
    static constexpr int kLowBattery = 20;

    std::vector<AlertEvent> evaluate(const SensorTelemetry& t,
                                     SmartValveController& valve) const;

    static std::string toTelemetryJson(const SensorTelemetry& t);
    static std::string severityToString(Severity s);
};

} // namespace leakalert

#endif // LEAK_ALERT_CORE_HPP
