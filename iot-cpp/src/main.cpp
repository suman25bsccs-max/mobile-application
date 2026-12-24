#include "leak_alert_core.hpp"

#include <cassert>
#include <iostream>
#include <vector>

using leakalert::LeakDetector;
using leakalert::MainTankMonitor;
using leakalert::SensorTelemetry;
using leakalert::Severity;
using leakalert::SmartValveController;
using leakalert::TankStatus;
using leakalert::ValvePosition;

int main() {
    std::cout << "=== LeakAlert C++17 Full Edge Core & Simulator ===\n\n";

    MainTankMonitor tank(2000.0, 1520.0, 25, 95);
    std::cout << "Top-Floor Main Tank: " << tank.toJson() << "\n";
    assert(tank.status() == TankStatus::Optimal);
    tank.setLevelLiters(350.0);
    assert(tank.status() == TankStatus::Low);
    tank.setLevelLiters(1960.0);
    assert(tank.status() == TankStatus::OverflowRisk);
    tank.setLevelLiters(1520.0);
    std::cout << "Tank threshold tests PASSED.\n\n";

    LeakDetector detector;
    SmartValveController topValve("valve-main-top", "Second Floor (Top)", true, 25.0);

    const std::vector<SensorTelemetry> samples = {
        {"bp-gf-1", "Ground Floor", "Utility & Valve", 4.2, 58.0, 12.0, 100, -46},
        {"bp-ff-1", "First Floor", "Master Bathroom", 0.4, 59.0, 48.0, 62, -61},
        {"bp-gf-2", "Ground Floor", "Kitchen", 14.8, 57.0, 94.0, 86, -54},
    };

    for (const auto& s : samples) {
        std::cout << "MQTT leakalert/v1/home-01/sensors/" << s.sensorId
                  << "/telemetry\n  " << LeakDetector::toTelemetryJson(s) << "\n";
        auto alerts = detector.evaluate(s, topValve);
        for (const auto& a : alerts) {
            std::cout << "  [" << LeakDetector::severityToString(a.severity)
                      << "] " << a.title << " (" << a.floorLabel << " / "
                      << a.room << ") - " << a.detail << "\n";
        }
        std::cout << "  Top-Floor Valve: " << topValve.toStateJson() << "\n\n";
    }

    // Verified close & safety lock tests
    assert(topValve.position() == ValvePosition::ClosedVerified);
    assert(!topValve.commandOpen(true, false));
    assert(topValve.commandOpen(false, false));

    // Valve fault / disconnected warning test
    topValve.setConnected(false);
    auto faultAlerts = detector.evaluate(
        {"bp-sf-1", "Second Floor (Top)", "Roof Bath", 8.0, 52.0, 92.0, 90, -55},
        topValve);
    assert(topValve.position() == ValvePosition::Fault);
    assert(faultAlerts.size() == 2); // Leak + URGENT Valve Close Failed
    std::cout << "Fault-handling test PASSED (" << faultAlerts.back().title << ").\n";

    std::cout << "\nALL C++17 SAFETY, TANK & VALVE INVARIANTS PASSED.\n";
    return 0;
}
