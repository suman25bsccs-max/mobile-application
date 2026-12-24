import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/leak_alert.dart';
import '../../models/sensor_node.dart';
import '../../services/leak_alert_controller.dart';
import '../shared/widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  Widget build(BuildContext context) {
    final isLeak = controller.hasActiveLeak;
    final valveOpen = controller.valve.isOpen;
    final metricCols = Responsive.gridColumns(
      context,
      compact: 2,
      medium: 4,
      expanded: 4,
    );
    final recentAlerts = controller.alerts.take(3).toList();
    final isWide = !Responsive.isCompact(context);

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 18),
            _buildHeroStatusCard(context, isLeak, valveOpen),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: metricCols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: metricCols == 2 ? 1.18 : 1.25,
              children: [
                MetricTile(
                  icon: Icons.water_drop_rounded,
                  label: 'Live Flow',
                  value: '${controller.currentFlowLpm.toStringAsFixed(1)} L/m',
                  subtitle: valveOpen ? 'Main line active' : 'Flow halted',
                  accent: LeakAlertColors.royalBlue,
                ),
                MetricTile(
                  icon: Icons.speed_rounded,
                  label: 'Water Pressure',
                  value: '${controller.averagePressurePsi.toStringAsFixed(0)} PSI',
                  subtitle: 'Normal 25–85 PSI',
                  accent: LeakAlertColors.azureBlue,
                ),
                MetricTile(
                  icon: Icons.sensors_rounded,
                  label: 'Online Sensors',
                  value:
                      '${controller.onlineBlueprintSensorCount}/${controller.totalBlueprintSensorCount()}',
                  subtitle: 'Synced across 3 floors',
                  accent: LeakAlertColors.safeEmerald,
                ),
                MetricTile(
                  icon: Icons.storage_rounded,
                  label: 'Main Tank',
                  value: '${controller.tank.percentage.round()}%',
                  subtitle:
                      '${controller.tank.currentLiters.round()} L • ${controller.tank.statusLabel}',
                  accent: LeakAlertColors.deepOcean,
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: _buildFlowCard(context),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: _buildAlertsCard(context, recentAlerts),
                  ),
                ],
              )
            else ...[
              _buildFlowCard(context),
              const SizedBox(height: 18),
              _buildAlertsCard(context, recentAlerts),
            ],
            const SizedBox(height: 22),
            SectionHeader(
              title: 'Room Monitoring',
              actionLabel: 'Open Blueprint',
              onAction: () => controller.selectTab(1),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: Responsive.gridColumns(
                  context,
                  compact: 1,
                  medium: 2,
                  expanded: 3,
                ),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 98,
              ),
              itemCount: controller.sensors.take(6).length,
              itemBuilder: (context, index) {
                final sensor = controller.sensors[index];
                return _RoomSensorTile(
                  sensor: sensor,
                  onTap: () => controller.selectTab(2),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.settings.homeName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: LeakAlertColors.royalBlue,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'LeakAlert Dashboard',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
        ),
        StatusPill(
          label: controller.settings.awayMode ? 'Away Mode' : 'Home Mode',
          foreground: LeakAlertColors.deepOcean,
          background: LeakAlertColors.iceTint,
          icon: controller.settings.awayMode
              ? Icons.shield_rounded
              : Icons.home_rounded,
        ),
      ],
    );
  }

  Widget _buildHeroStatusCard(
    BuildContext context,
    bool isLeak,
    bool valveOpen,
  ) {
    final gradientColors = isLeak
        ? const [Color(0xFFB91C1C), LeakAlertColors.criticalCoral]
        : valveOpen
            ? const [LeakAlertColors.deepOcean, LeakAlertColors.royalBlue]
            : const [Color(0xFF1E3A5F), Color(0xFF335C8E)];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: gradientColors.last.withAlpha(70),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 16,
        spacing: 20,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PulsingStatusDot(
                      color: isLeak
                          ? const Color(0xFFFFD1D1)
                          : valveOpen
                              ? LeakAlertColors.safeEmerald
                              : LeakAlertColors.skyAccent,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isLeak
                          ? 'CRITICAL LEAK DETECTED'
                          : valveOpen
                              ? 'ALL ZONES PROTECTED'
                              : 'WATER SUPPLY SHUT OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  isLeak
                      ? 'Moisture spike triggered emergency alert'
                      : valveOpen
                          ? 'Smart monitoring active across ${controller.totalBlueprintSensorCount()} sensors'
                          : 'Top-floor main valve is closed — all 3 floors isolated',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  controller.valve.hasFault
                      ? 'URGENT: Top-floor valve unresponsive! Water may still be flowing.'
                      : controller.valve.triggeredBySensor != null
                          ? 'Auto-shutoff verified by ${controller.valve.triggeredBySensor}'
                          : controller.valve.autoShutoffEnabled
                              ? 'Top-floor auto-shutoff armed (${controller.valve.shutoffDelaySeconds}s delay)'
                              : 'Auto-shutoff is currently paused',
                  style: TextStyle(
                    color: Colors.white.withAlpha(220),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: isLeak
                      ? LeakAlertColors.criticalCoral
                      : LeakAlertColors.deepOcean,
                  elevation: 0,
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final ok = controller.setValveOpen(
                    !valveOpen,
                    reason: valveOpen
                        ? 'Quick shutoff from dashboard'
                        : 'Restored supply from dashboard',
                  );
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Resolve the active leak before reopening the valve.',
                        ),
                      ),
                    );
                  }
                },
                icon: Icon(
                  valveOpen ? Icons.block_rounded : Icons.water_drop_rounded,
                  size: 19,
                ),
                label: Text(valveOpen ? 'Shut Off Valve' : 'Open Valve'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withAlpha(140)),
                  minimumSize: const Size(0, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  if (isLeak) {
                    controller.clearSimulatedLeaks();
                  } else {
                    controller.triggerSimulatedLeak('sens-kitchen');
                  }
                },
                icon: Icon(
                  isLeak ? Icons.check_circle_outline : Icons.science_outlined,
                  size: 18,
                ),
                label: Text(isLeak ? 'Clear Test Leak' : 'Test Leak Alert'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlowCard(BuildContext context) {
    return SmartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '24-Hour Water Usage',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Peak flow observed around 12:00 PM',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const StatusPill(
                label: '-12% vs avg',
                foreground: LeakAlertColors.safeEmerald,
                background: LeakAlertColors.safeSoft,
              ),
            ],
          ),
          const SizedBox(height: 18),
          FlowBarChart(values: controller.hourlyFlow),
        ],
      ),
    );
  }

  Widget _buildAlertsCard(
    BuildContext context,
    List<LeakAlert> recentAlerts,
  ) {
    return SmartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent Alerts',
            actionLabel: 'See all',
            onAction: () => controller.selectTab(4),
          ),
          const SizedBox(height: 10),
          if (recentAlerts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No alerts recorded yet.'),
            )
          else
            for (final alert in recentAlerts) ...[
              _CompactAlertRow(
                alert: alert,
                onTap: () => controller.selectTab(4),
              ),
              if (alert != recentAlerts.last) const Divider(height: 18),
            ],
        ],
      ),
    );
  }
}

class _CompactAlertRow extends StatelessWidget {
  const _CompactAlertRow({
    required this.alert,
    required this.onTap,
  });

  final LeakAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (alert.severity) {
      AlertSeverity.critical => LeakAlertColors.criticalCoral,
      AlertSeverity.warning => LeakAlertColors.warningAmber,
      AlertSeverity.info => LeakAlertColors.royalBlue,
    };
    final bg = switch (alert.severity) {
      AlertSeverity.critical => LeakAlertColors.criticalSoft,
      AlertSeverity.warning => LeakAlertColors.warningSoft,
      AlertSeverity.info => LeakAlertColors.iceTint,
    };
    final icon = switch (alert.severity) {
      AlertSeverity.critical => Icons.warning_amber_rounded,
      AlertSeverity.warning => Icons.water_damage_outlined,
      AlertSeverity.info => Icons.info_outline_rounded,
    };

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  '${alert.room} • ${formatRelativeTime(alert.timestamp)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomSensorTile extends StatelessWidget {
  const _RoomSensorTile({
    required this.sensor,
    required this.onTap,
  });

  final SensorNode sensor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (sensor.status) {
      SensorStatus.normal => (
          LeakAlertColors.safeEmerald,
          LeakAlertColors.safeSoft,
        ),
      SensorStatus.warning => (
          LeakAlertColors.warningAmber,
          LeakAlertColors.warningSoft,
        ),
      SensorStatus.leak => (
          LeakAlertColors.criticalCoral,
          LeakAlertColors.criticalSoft,
        ),
      SensorStatus.offline => (
          LeakAlertColors.inkMuted,
          const Color(0xFFEDF1F7),
        ),
    };

    return SmartCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              sensor.type == SensorType.flowMeter
                  ? Icons.waves_rounded
                  : sensor.type == SensorType.pressure
                      ? Icons.speed_rounded
                      : Icons.water_drop_outlined,
              color: fg,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  sensor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  '${sensor.room} • ${sensor.batteryPercent}% bat',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                      ),
                ),
              ],
            ),
          ),
          StatusPill(
            label: sensor.status == SensorStatus.leak ? 'Leak' : sensor.statusLabel,
            foreground: fg,
            background: bg,
          ),
        ],
      ),
    );
  }
}
