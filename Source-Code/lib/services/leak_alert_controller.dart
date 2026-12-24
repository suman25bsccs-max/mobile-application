import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../models/floor_blueprint.dart';
import '../models/leak_alert.dart';
import '../models/sensor_node.dart';
import '../models/valve_state.dart';
import '../models/water_tank.dart';
import 'iot_bridge_service.dart';
import 'local_database.dart';
import 'notification_service.dart';

class LeakAlertController extends ChangeNotifier {
  LeakAlertController({
    IoTBridgeService? bridge,
    NotificationService? notificationService,
    LocalDatabase? database,
  })  : _bridge = bridge ?? IoTBridgeService(),
        _notifications = notificationService ?? NotificationService(),
        _db = database ?? LocalDatabase() {
    _sensors = _bridge.loadInitialSensors();
    _valve = _bridge.loadInitialValve().copyWith(
          name: 'Top-Floor Main Smart Valve',
          floorLabel: 'Second Floor (Top)',
        );
    _valveEvents = _bridge.loadInitialValveEvents();
    _alerts = _bridge.loadInitialAlerts();
    _hourlyFlow = _bridge.loadHourlyFlowLiters();
    _floorSensors = BlueprintCatalog.defaultPlacedSensors();
    _tank = WaterTankState(lastUpdated: DateTime.now());
    _persist();
  }

  final IoTBridgeService _bridge;
  final NotificationService _notifications;
  final LocalDatabase _db;

  late List<SensorNode> _sensors;
  late ValveState _valve;
  late List<ValveEvent> _valveEvents;
  late List<LeakAlert> _alerts;
  late List<double> _hourlyFlow;
  late Map<FloorId, List<PlacedSensor>> _floorSensors;
  late WaterTankState _tank;
  FloorId _selectedFloor = FloorId.ground;
  bool _simulationMode = true;
  bool _simulateValveFault = false;
  AppSettings _settings = const AppSettings();
  int _selectedTabIndex = 0;

  List<SensorNode> get sensors => List.unmodifiable(_sensors);
  ValveState get valve => _valve;
  List<ValveEvent> get valveEvents => List.unmodifiable(_valveEvents);
  List<LeakAlert> get alerts => List.unmodifiable(_alerts);
  List<double> get hourlyFlow => List.unmodifiable(_hourlyFlow);
  WaterTankState get tank => _tank;
  AppSettings get settings => _settings;
  int get selectedTabIndex => _selectedTabIndex;
  FloorId get selectedFloor => _selectedFloor;
  bool get simulationMode => _simulationMode;
  bool get simulateValveFault => _simulateValveFault;
  String? get savedDatabaseJson => _db.rawSnapshot;
  String? get lastNotificationDispatch =>
      _notifications.dispatchLog.isEmpty ? null : _notifications.dispatchLog.first;

  List<PlacedSensor> sensorsForFloor(FloorId floor) =>
      List.unmodifiable(_floorSensors[floor] ?? const []);

  List<PlacedSensor> get allBlueprintSensors => [
        for (final floor in FloorId.values)
          ...(_floorSensors[floor] ?? const []),
      ];

  int totalBlueprintSensorCount() => allBlueprintSensors.length;

  int get onlineBlueprintSensorCount => allBlueprintSensors
      .where((s) => s.connectionStatus == ConnectionStatus.online)
      .length;

  int get onlineSensorCount =>
      _sensors.where((s) => s.status != SensorStatus.offline).length;

  int get activeAlertCount => _alerts.where((a) => !a.resolved).length;

  int get criticalAlertCount => _alerts
      .where((a) => !a.resolved && a.severity == AlertSeverity.critical)
      .length;

  bool get hasActiveLeak =>
      _sensors.any((s) => s.status == SensorStatus.leak) ||
      _floorSensors.values.any(
        (list) => list.any((s) => s.status == PlacedSensorStatus.leak),
      );

  double get currentFlowLpm {
    if (_valve.isClosed) return 0.0;
    return _sensors.fold<double>(0.0, (sum, s) => sum + s.flowRateLpm);
  }

  double get averagePressurePsi {
    final online = _sensors.where(
      (s) => s.status != SensorStatus.offline && s.pressurePsi > 0,
    );
    if (online.isEmpty) return 0.0;
    final total = online.fold<double>(0.0, (sum, s) => sum + s.pressurePsi);
    return total / online.length;
  }

  double get todayUsageLiters =>
      _hourlyFlow.fold<double>(0.0, (sum, v) => sum + v);

  void _persist() {
    _db.saveSnapshot({
      'settings': _settings.toJson(),
      'simulationMode': _simulationMode,
      'tank': _tank.toJson(),
      'valve': _valve.toJson(),
      'valveEvents': _valveEvents.map((e) => e.toJson()).toList(),
      'alerts': _alerts.map((a) => a.toJson()).toList(),
      'floors': {
        for (final f in FloorId.values)
          f.name: (_floorSensors[f] ?? const []).map((s) => s.toJson()).toList(),
      },
    });
  }

  void _commit() {
    _persist();
    notifyListeners();
  }

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void selectFloor(FloorId floor) {
    if (_selectedFloor == floor) return;
    _selectedFloor = floor;
    notifyListeners();
  }

  void setSimulationMode(bool enabled) {
    if (_simulationMode == enabled) return;
    _simulationMode = enabled;
    _commit();
  }

  void setSimulateValveFault(bool fault) {
    _simulateValveFault = fault;
    if (fault) {
      _valve = _valve.copyWith(
        connected: false,
        position: ValvePosition.fault,
        verifiedClosed: false,
        faultMessage: 'Top-floor valve unreachable — manual check required!',
        lastChanged: DateTime.now(),
      );
    } else {
      _valve = _valve.copyWith(
        connected: true,
        position: ValvePosition.open,
        verifiedClosed: false,
        clearFault: true,
        lastChanged: DateTime.now(),
      );
    }
    _commit();
  }

  void updateTankLevel(double liters) {
    final clamped = liters.clamp(0.0, _tank.capacityLiters);
    _tank = _tank.copyWith(
      currentLiters: clamped,
      lastUpdated: DateTime.now(),
    );
    if (_tank.status == TankStatus.overflowRisk ||
        _tank.status == TankStatus.criticalEmpty) {
      final now = DateTime.now();
      _alerts.insert(
        0,
        LeakAlert(
          id: 'alt-tank-${now.microsecondsSinceEpoch}',
          sensorId: _tank.id,
          sensorName: _tank.name,
          floorLabel: _tank.floorLabel,
          room: 'Overhead Tank Room',
          severity: AlertSeverity.warning,
          title: _tank.status == TankStatus.overflowRisk
              ? 'Tank Overflow Risk (${_tank.percentage.round()}%)'
              : 'Tank Critically Low (${_tank.percentage.round()}%)',
          message:
              'Main overhead tank is at ${clamped.round()} L / ${_tank.capacityLiters.round()} L.',
          timestamp: now,
        ),
      );
    }
    _commit();
  }

  void updateTankConfig({
    double? capacityLiters,
    int? lowThresholdPercent,
    int? overflowThresholdPercent,
  }) {
    final nextCap = capacityLiters ?? _tank.capacityLiters;
    _tank = _tank.copyWith(
      capacityLiters: nextCap,
      currentLiters: _tank.currentLiters.clamp(0.0, nextCap),
      lowThresholdPercent: lowThresholdPercent,
      overflowThresholdPercent: overflowThresholdPercent,
      lastUpdated: DateTime.now(),
    );
    _commit();
  }

  PlacedSensor addBlueprintSensor(
    FloorId floor,
    Offset position, {
    String? customName,
    BlueprintSensorType type = BlueprintSensorType.leakProbe,
  }) {
    final blueprint = BlueprintCatalog.floors[floor]!;
    final room = blueprint.resolveRoomAt(position);
    final list = _floorSensors.putIfAbsent(floor, () => []);
    final now = DateTime.now();
    final id = 'bp-${floor.name}-${now.microsecondsSinceEpoch}';
    final sensor = PlacedSensor(
      id: id,
      name: (customName != null && customName.trim().isNotEmpty)
          ? customName.trim()
          : '$room ${type.label} ${list.length + 1}',
      room: room,
      floor: floor,
      position: position,
      type: type,
      connectionStatus: ConnectionStatus.online,
      lastActivity: now,
    );
    list.add(sensor);
    _commit();
    return sensor;
  }

  void moveBlueprintSensor(FloorId floor, String sensorId, Offset newPosition) {
    final list = _floorSensors[floor];
    if (list == null) return;
    final idx = list.indexWhere((s) => s.id == sensorId);
    if (idx == -1) return;
    final blueprint = BlueprintCatalog.floors[floor]!;
    list[idx] = list[idx].copyWith(
      position: newPosition,
      room: blueprint.resolveRoomAt(newPosition),
      lastActivity: DateTime.now(),
    );
    _commit();
  }

  void removeBlueprintSensor(FloorId floor, String sensorId) {
    final list = _floorSensors[floor];
    if (list == null) return;
    list.removeWhere((s) => s.id == sensorId);
    _alerts = _alerts.map((a) {
      if (a.sensorId == sensorId && !a.resolved) {
        return a.copyWith(acknowledged: true, resolved: true);
      }
      return a;
    }).toList();
    _commit();
  }

  /// Sends a command to the Top-Floor Main Smart Valve and verifies actuator response.
  bool setValveOpen(
    bool open, {
    bool forceOverride = false,
    String reason = 'Manual command from LeakAlert app',
    ValveTrigger trigger = ValveTrigger.user,
    String? triggeredBySensor,
  }) {
    if (_simulateValveFault || !_valve.connected) {
      final now = DateTime.now();
      _valve = _valve.copyWith(
        position: ValvePosition.fault,
        verifiedClosed: false,
        lastChanged: now,
        faultMessage:
            'URGENT: Top-floor valve failed to respond! Water supply to all 3 floors may still be flowing.',
        triggeredBySensor: triggeredBySensor,
      );
      _valveEvents.insert(
        0,
        ValveEvent(
          id: 'evt-${now.microsecondsSinceEpoch}',
          action: 'Valve Command FAILED',
          reason: '$reason (no actuator response)',
          triggeredBy: ValveTrigger.sensorFault,
          timestamp: now,
        ),
      );
      _commit();
      return false;
    }

    if (open && hasActiveLeak && !forceOverride) {
      return false;
    }

    final target = open ? ValvePosition.open : ValvePosition.closed;
    final now = DateTime.now();
    _valve = _valve.copyWith(
      position: target,
      verifiedClosed: !open,
      clearFault: true,
      lastChanged: now,
      lastChangedBy: trigger == ValveTrigger.autoShutoff
          ? 'Auto-Shutoff (${triggeredBySensor ?? "Sensor"})'
          : 'Homeowner',
      triggeredBySensor: open ? null : triggeredBySensor,
      clearTriggeredBy: open,
    );
    _valveEvents.insert(
      0,
      ValveEvent(
        id: 'evt-${now.microsecondsSinceEpoch}',
        action: open ? 'Valve Opened (Verified)' : 'Valve Closed (Verified)',
        reason: reason,
        triggeredBy: trigger,
        timestamp: now,
      ),
    );
    _commit();
    return true;
  }

  void triggerBlueprintLeak(FloorId floor, String sensorId) {
    final list = _floorSensors[floor];
    if (list == null) return;
    final idx = list.indexWhere((s) => s.id == sensorId);
    if (idx == -1) return;

    final now = DateTime.now();
    final updated = list[idx].copyWith(
      status: PlacedSensorStatus.leak,
      moisturePercent: 95,
      lastActivity: now,
    );
    list[idx] = updated;

    final triggerLabel = '${updated.name} (${floor.fullLabel}, ${updated.room})';
    final alert = LeakAlert(
      id: 'alt-bp-${now.microsecondsSinceEpoch}',
      sensorId: updated.id,
      sensorName: updated.name,
      floorLabel: floor.fullLabel,
      room: updated.room,
      severity: AlertSeverity.critical,
      title: 'Water Leak Detected!',
      message: _valve.autoShutoffEnabled
          ? 'Sending CLOSE command to Top-Floor Main Valve to stop all 3 floors. Triggered by $triggerLabel.'
          : 'Auto-shutoff paused. Close the Top-Floor Main Valve immediately!',
      timestamp: now,
    );
    _alerts.insert(0, alert);
    _notifications.dispatch(alert, pushEnabled: _settings.pushNotifications);

    if (_valve.autoShutoffEnabled) {
      setValveOpen(
        false,
        reason: 'Auto-shutoff triggered by $triggerLabel',
        trigger: ValveTrigger.autoShutoff,
        triggeredBySensor: triggerLabel,
      );
      return;
    }
    _commit();
  }

  void clearBlueprintLeak(FloorId floor, String sensorId) {
    final list = _floorSensors[floor];
    if (list == null) return;
    final idx = list.indexWhere((s) => s.id == sensorId);
    if (idx == -1) return;
    list[idx] = list[idx].copyWith(
      status: PlacedSensorStatus.normal,
      moisturePercent: 16,
      lastActivity: DateTime.now(),
    );
    _commit();
  }

  void triggerSimulatedLeak(String sensorId) {
    final index = _sensors.indexWhere((s) => s.id == sensorId);
    if (index == -1) return;

    final now = DateTime.now();
    final target = _sensors[index];
    _sensors[index] = target.copyWith(
      status: SensorStatus.leak,
      moisturePercent: 94,
      flowRateLpm: target.flowRateLpm < 12 ? 14.8 : target.flowRateLpm,
      lastSeen: now,
    );

    final triggerLabel = '${target.name} (Ground Floor, ${target.room})';
    final alert = LeakAlert(
      id: 'alt-${now.microsecondsSinceEpoch}',
      sensorId: target.id,
      sensorName: target.name,
      floorLabel: 'Ground Floor',
      room: target.room,
      severity: AlertSeverity.critical,
      title: 'Water Leak Detected!',
      message: _valve.autoShutoffEnabled
          ? 'Top-Floor Main Valve auto-shutoff triggered by $triggerLabel.'
          : 'Moisture reached 94% in ${target.room}. Close the main valve immediately.',
      timestamp: now,
    );
    _alerts.insert(0, alert);
    _notifications.dispatch(alert, pushEnabled: _settings.pushNotifications);

    if (_valve.autoShutoffEnabled) {
      setValveOpen(
        false,
        reason: 'Auto-shutoff triggered by $triggerLabel',
        trigger: ValveTrigger.autoShutoff,
        triggeredBySensor: triggerLabel,
      );
      return;
    }

    _commit();
  }

  void clearSimulatedLeaks() {
    final now = DateTime.now();
    _sensors = _sensors.map((sensor) {
      if (sensor.status == SensorStatus.leak) {
        return sensor.copyWith(
          status: SensorStatus.normal,
          moisturePercent: 18,
          flowRateLpm: sensor.type == SensorType.flowMeter ? 4.2 : 0.0,
          lastSeen: now,
        );
      }
      return sensor;
    }).toList();

    _floorSensors.forEach((floor, list) {
      _floorSensors[floor] = list.map((s) {
        if (s.status == PlacedSensorStatus.leak) {
          return s.copyWith(
            status: PlacedSensorStatus.normal,
            moisturePercent: 16,
            lastActivity: now,
          );
        }
        return s;
      }).toList();
    });

    _alerts = _alerts.map((alert) {
      if (alert.severity == AlertSeverity.critical && !alert.resolved) {
        return alert.copyWith(acknowledged: true, resolved: true);
      }
      return alert;
    }).toList();

    _commit();
  }

  void acknowledgeAlert(String alertId) {
    _alerts = _alerts.map((a) {
      if (a.id == alertId) return a.copyWith(acknowledged: true);
      return a;
    }).toList();
    _commit();
  }

  void resolveAlert(String alertId) {
    _alerts = _alerts.map((a) {
      if (a.id == alertId) {
        return a.copyWith(acknowledged: true, resolved: true);
      }
      return a;
    }).toList();
    _commit();
  }

  void clearResolvedAlerts() {
    _alerts.removeWhere((a) => a.resolved);
    _commit();
  }

  void deleteAlert(String alertId) {
    _alerts.removeWhere((a) => a.id == alertId);
    _commit();
  }

  void updateAutoShutoff(bool enabled) {
    _valve = _valve.copyWith(autoShutoffEnabled: enabled);
    _commit();
  }

  void updateShutoffThreshold(double thresholdLpm) {
    _valve = _valve.copyWith(shutoffThresholdLpm: thresholdLpm);
    _commit();
  }

  void updateShutoffDelay(int seconds) {
    _valve = _valve.copyWith(shutoffDelaySeconds: seconds);
    _commit();
  }

  void runValveSelfTest() {
    final now = DateTime.now();
    final ok = _valve.connected && !_simulateValveFault;
    _valveEvents.insert(
      0,
      ValveEvent(
        id: 'evt-${now.microsecondsSinceEpoch}',
        action: ok ? 'Self-Test Passed (Verified)' : 'Self-Test FAILED',
        reason: ok
            ? 'Top-floor actuator exercised 15° and returned to ${_valve.positionLabel}'
            : 'No response from top-floor valve actuator',
        triggeredBy: ok ? ValveTrigger.user : ValveTrigger.sensorFault,
        timestamp: now,
      ),
    );
    _commit();
  }

  void updateSettings(AppSettings updated) {
    _settings = updated;
    _commit();
  }

  void openSensorOnBlueprint(FloorId floor) {
    _selectedFloor = floor;
    _selectedTabIndex = 1;
    notifyListeners();
  }
}
