import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_alert/main.dart';
import 'package:leak_alert/models/floor_blueprint.dart';
import 'package:leak_alert/models/valve_state.dart';
import 'package:leak_alert/models/water_tank.dart';
import 'package:leak_alert/services/leak_alert_controller.dart';

void main() {
  group('LeakAlert complete system integration', () {
    test('auto-shutoff closes top-floor valve and records trigger sensor', () {
      final controller = LeakAlertController();
      expect(controller.valve.isOpen, isTrue);

      controller.triggerBlueprintLeak(FloorId.ground, 'bp-gf-2');

      expect(controller.hasActiveLeak, isTrue);
      expect(controller.valve.isClosed, isTrue);
      expect(controller.valve.verifiedClosed, isTrue);
      expect(controller.valve.triggeredBySensor, contains('Kitchen'));
      expect(controller.criticalAlertCount, greaterThan(0));
    });

    test('valve fault raises urgent warning instead of claiming shutoff', () {
      final controller = LeakAlertController();
      controller.setSimulateValveFault(true);
      expect(controller.valve.hasFault, isTrue);

      controller.triggerBlueprintLeak(FloorId.first, 'bp-ff-1');

      expect(controller.valve.position, ValvePosition.fault);
      expect(controller.valve.verifiedClosed, isFalse);
      expect(controller.valve.faultMessage, contains('URGENT'));
    });

    test('tank level monitoring updates status and persists to database', () {
      final controller = LeakAlertController();
      controller.updateTankLevel(300);
      expect(controller.tank.status, TankStatus.low);

      controller.updateTankLevel(1950);
      expect(controller.tank.status, TankStatus.overflowRisk);
      expect(controller.savedDatabaseJson, contains('"currentLiters":1950'));
    });

    test('add, move, and remove sensors keep other floors isolated', () {
      final controller = LeakAlertController();
      final gfCount = controller.sensorsForFloor(FloorId.ground).length;
      final ffCount = controller.sensorsForFloor(FloorId.first).length;

      final added = controller.addBlueprintSensor(
        FloorId.ground,
        const Offset(850, 210),
        customName: 'Dishwasher Rope Sensor',
        type: BlueprintSensorType.ropeSensor,
      );
      expect(controller.sensorsForFloor(FloorId.ground).length, gfCount + 1);
      expect(controller.sensorsForFloor(FloorId.first).length, ffCount);

      controller.moveBlueprintSensor(
        FloorId.ground,
        added.id,
        const Offset(500, 180),
      );
      final moved = controller
          .sensorsForFloor(FloorId.ground)
          .firstWhere((s) => s.id == added.id);
      expect(moved.position, const Offset(500, 180));
      expect(moved.room, 'Main Bathroom');

      controller.removeBlueprintSensor(FloorId.ground, added.id);
      expect(controller.sensorsForFloor(FloorId.ground).length, gfCount);
    });

    test('alert acknowledge, resolve, and clear work correctly', () {
      final controller = LeakAlertController();
      final firstId = controller.alerts.first.id;
      controller.acknowledgeAlert(firstId);
      expect(
        controller.alerts.firstWhere((a) => a.id == firstId).acknowledged,
        isTrue,
      );
      controller.resolveAlert(firstId);
      final beforeClear = controller.alerts.length;
      controller.clearResolvedAlerts();
      expect(controller.alerts.length, lessThan(beforeClear));
    });
  });

  testWidgets('All 5 main screens render and navigate cleanly', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LeakAlertApp());
    expect(find.text('LeakAlert Dashboard'), findsOneWidget);

    await tester.tap(find.text('Blueprint'));
    await tester.pumpAndSettle();
    expect(find.text('Add Sensor'), findsOneWidget);

    await tester.tap(find.text('Sensors'));
    await tester.pumpAndSettle();
    expect(find.text('Sensor Monitoring'), findsOneWidget);

    await tester.tap(find.text('Valve'));
    await tester.pumpAndSettle();
    expect(find.text('Tank, Pipeline & Smart Valve'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Alerts & History'), findsOneWidget);
  });
}
