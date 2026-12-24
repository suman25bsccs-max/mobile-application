import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/app_settings.dart';
import '../../services/leak_alert_controller.dart';
import '../shared/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  Widget build(BuildContext context) {
    final settings = controller.settings;
    final tank = controller.tank;

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings & Application Control',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 2),
            Text(
              'Notifications, auto-shutoff, tank monitoring, database & simulation mode',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            SmartCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Protection & Notifications',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Real-time alerts via FCM / local channel'),
                    value: settings.pushNotifications,
                    onChanged: (v) => controller.updateSettings(
                      settings.copyWith(pushNotifications: v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Critical Alarm Sound'),
                    subtitle: const Text('Bypass silent mode on active water leaks'),
                    value: settings.criticalAlarmSound,
                    onChanged: (v) => controller.updateSettings(
                      settings.copyWith(criticalAlarmSound: v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Away Mode'),
                    subtitle: const Text('Tighten micro-leak sensitivity when away'),
                    value: settings.awayMode,
                    onChanged: (v) => controller.updateSettings(
                      settings.copyWith(awayMode: v),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Deep navy smart-home night theme'),
                    value: settings.darkMode,
                    onChanged: (v) => controller.updateSettings(
                      settings.copyWith(darkMode: v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SmartCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Automatic Shutoff & Tank Settings',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Automatic Water Shutoff'),
                    subtitle: const Text('Closes Top-Floor Main Valve on any leak'),
                    value: controller.valve.autoShutoffEnabled,
                    onChanged: controller.updateAutoShutoff,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Simulation Mode'),
                    subtitle: const Text('Safe testing without physical IoT hardware'),
                    value: controller.simulationMode,
                    onChanged: controller.setSimulationMode,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Simulate Valve Fault'),
                    subtitle: const Text('Test urgent warning when valve disconnects'),
                    value: controller.simulateValveFault,
                    onChanged: controller.setSimulateValveFault,
                  ),
                  const Divider(height: 18),
                  Row(
                    children: [
                      const Expanded(child: Text('Tank Low-Level Alert')),
                      Text(
                        '${tank.lowThresholdPercent}%',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                  Slider(
                    min: 10,
                    max: 50,
                    divisions: 8,
                    value: tank.lowThresholdPercent.toDouble(),
                    onChanged: (v) => controller.updateTankConfig(
                      lowThresholdPercent: v.round(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<LeakSensitivity>(
                    segments: const [
                      ButtonSegment(
                        value: LeakSensitivity.low,
                        label: Text('Low'),
                      ),
                      ButtonSegment(
                        value: LeakSensitivity.balanced,
                        label: Text('Balanced'),
                      ),
                      ButtonSegment(
                        value: LeakSensitivity.high,
                        label: Text('High'),
                      ),
                    ],
                    selected: {settings.sensitivity},
                    onSelectionChanged: (values) {
                      controller.updateSettings(
                        settings.copyWith(sensitivity: values.first),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SmartCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Database, Sensors & App Info',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  const _InfoRow(
                    label: 'Application',
                    value: '${AppConstants.appName} v${AppConstants.appVersion}',
                  ),
                  const Divider(height: 16),
                  _InfoRow(
                    label: 'Home / Owner',
                    value: '${settings.homeName} (${settings.ownerName})',
                  ),
                  const Divider(height: 16),
                  _InfoRow(
                    label: 'Saved Sensors',
                    value: '${controller.totalBlueprintSensorCount()} across 3 floors',
                  ),
                  const Divider(height: 16),
                  _InfoRow(
                    label: 'Local DB Snapshot',
                    value:
                        '${controller.savedDatabaseJson?.length ?? 0} bytes saved',
                  ),
                  const Divider(height: 16),
                  _InfoRow(
                    label: 'MQTT Broker (TLS)',
                    value: '${settings.brokerHost}:${settings.brokerPort}',
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => controller.selectTab(2),
                        icon: const Icon(Icons.sensors_rounded, size: 18),
                        label: const Text('Manage Sensors'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => controller.selectTab(3),
                        icon: const Icon(Icons.storage_rounded, size: 18),
                        label: const Text('Tank & Valve'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: LeakAlertColors.royalBlue,
                ),
          ),
        ),
      ],
    );
  }
}
