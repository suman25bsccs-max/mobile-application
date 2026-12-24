import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_alert/main.dart';

void main() {
  testWidgets('LeakAlertApp renders dashboard and bottom navigation',
      (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LeakAlertApp());
    expect(find.text('LeakAlert Dashboard'), findsOneWidget);
    expect(find.byIcon(Icons.water_drop_rounded), findsWidgets);
  });
}
