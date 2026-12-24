import '../models/leak_alert.dart';
import '../models/sensor_node.dart';
import '../models/valve_state.dart';

/// Abstraction for communicating with LeakAlert IoT devices via MQTT / API
/// or local simulation when running offline without live hardware.
class IoTBridgeService {
  List<SensorNode> loadInitialSensors() {
    final now = DateTime.now();
    return [
      SensorNode(
        id: 'sens-main-flow',
        name: 'Main Supply Flow',
        room: 'Utility Room',
        type: SensorType.flowMeter,
        status: SensorStatus.normal,
        flowRateLpm: 4.2,
        pressurePsi: 58,
        moisturePercent: 12,
        batteryPercent: 100,
        signalDbm: -46,
        lastSeen: now.subtract(const Duration(seconds: 8)),
      ),
      SensorNode(
        id: 'sens-kitchen',
        name: 'Under Sink Probe',
        room: 'Kitchen',
        type: SensorType.leakProbe,
        status: SensorStatus.normal,
        flowRateLpm: 0.0,
        pressurePsi: 57,
        moisturePercent: 18,
        batteryPercent: 86,
        signalDbm: -54,
        lastSeen: now.subtract(const Duration(seconds: 15)),
      ),
      SensorNode(
        id: 'sens-master-bath',
        name: 'Vanity Leak Probe',
        room: 'Master Bath',
        type: SensorType.leakProbe,
        status: SensorStatus.warning,
        flowRateLpm: 0.4,
        pressurePsi: 59,
        moisturePercent: 48,
        batteryPercent: 62,
        signalDbm: -61,
        lastSeen: now.subtract(const Duration(seconds: 22)),
      ),
      SensorNode(
        id: 'sens-laundry',
        name: 'Washer Line Sensor',
        room: 'Laundry',
        type: SensorType.leakProbe,
        status: SensorStatus.normal,
        flowRateLpm: 0.0,
        pressurePsi: 56,
        moisturePercent: 21,
        batteryPercent: 19,
        signalDbm: -68,
        lastSeen: now.subtract(const Duration(minutes: 1)),
      ),
      SensorNode(
        id: 'sens-water-heater',
        name: 'Tank Pressure Node',
        room: 'Basement',
        type: SensorType.pressure,
        status: SensorStatus.normal,
        flowRateLpm: 0.0,
        pressurePsi: 61,
        moisturePercent: 14,
        batteryPercent: 91,
        signalDbm: -59,
        lastSeen: now.subtract(const Duration(seconds: 34)),
      ),
      SensorNode(
        id: 'sens-crawlspace',
        name: 'Crawlspace Monitor',
        room: 'Basement',
        type: SensorType.humidity,
        status: SensorStatus.offline,
        flowRateLpm: 0.0,
        pressurePsi: 0,
        moisturePercent: 0,
        batteryPercent: 45,
        signalDbm: -88,
        lastSeen: now.subtract(const Duration(hours: 2, minutes: 14)),
      ),
    ];
  }

  ValveState loadInitialValve() {
    return ValveState(
      id: 'valve-main-01',
      name: 'Main Smart Shutoff Valve',
      position: ValvePosition.open,
      autoShutoffEnabled: true,
      shutoffThresholdLpm: 25.0,
      shutoffDelaySeconds: 10,
      lastChanged: DateTime.now().subtract(const Duration(hours: 6)),
      lastChangedBy: 'System Self-Test',
    );
  }

  List<ValveEvent> loadInitialValveEvents() {
    final now = DateTime.now();
    return [
      ValveEvent(
        id: 'evt-1',
        action: 'Self-Test Passed',
        reason: 'Monthly motorized exercise completed smoothly',
        triggeredBy: ValveTrigger.schedule,
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
      ValveEvent(
        id: 'evt-2',
        action: 'Valve Opened',
        reason: 'Restored supply after filter cartridge swap',
        triggeredBy: ValveTrigger.user,
        timestamp: now.subtract(const Duration(days: 2, hours: 3)),
      ),
      ValveEvent(
        id: 'evt-3',
        action: 'Valve Closed',
        reason: 'Manual maintenance shutoff',
        triggeredBy: ValveTrigger.user,
        timestamp: now.subtract(const Duration(days: 2, hours: 4)),
      ),
    ];
  }

  List<LeakAlert> loadInitialAlerts() {
    final now = DateTime.now();
    return [
      LeakAlert(
        id: 'alt-1',
        sensorId: 'sens-master-bath',
        sensorName: 'Vanity Leak Probe',
        room: 'Master Bath',
        severity: AlertSeverity.warning,
        title: 'Elevated Moisture Detected',
        message: 'Humidity reached 48% near vanity drain line. Check for slow condensation or drip.',
        timestamp: now.subtract(const Duration(minutes: 18)),
      ),
      LeakAlert(
        id: 'alt-2',
        sensorId: 'sens-laundry',
        sensorName: 'Washer Line Sensor',
        room: 'Laundry',
        severity: AlertSeverity.warning,
        title: 'Low Battery (19%)',
        message: 'Replace AA lithium cells soon to maintain continuous leak monitoring.',
        timestamp: now.subtract(const Duration(hours: 3)),
        acknowledged: true,
      ),
      LeakAlert(
        id: 'alt-3',
        sensorId: 'sens-crawlspace',
        sensorName: 'Crawlspace Monitor',
        room: 'Basement',
        severity: AlertSeverity.info,
        title: 'Sensor Reconnecting',
        message: 'No heartbeat received for 2h 14m. Check Wi-Fi repeater range.',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 14)),
      ),
      LeakAlert(
        id: 'alt-4',
        sensorId: 'sens-main-flow',
        sensorName: 'Main Supply Flow',
        room: 'Utility Room',
        severity: AlertSeverity.info,
        title: 'Daily Flow Report Normal',
        message: 'Total household water usage yesterday was 184 L (12% below weekly average).',
        timestamp: now.subtract(const Duration(hours: 14)),
        acknowledged: true,
        resolved: true,
      ),
    ];
  }

  List<double> loadHourlyFlowLiters() {
    return [4, 2, 1, 1, 3, 18, 42, 31, 16, 12, 14, 9];
  }

  String buildValveCommandTopic(String homeId, String valveId) {
    return 'leakalert/v1/$homeId/valves/$valveId/command';
  }
}
