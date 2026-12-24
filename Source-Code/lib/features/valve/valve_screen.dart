import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/water_tank.dart';
import '../../services/leak_alert_controller.dart';
import '../shared/widgets.dart';

class ValveScreen extends StatelessWidget {
  const ValveScreen({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  Widget build(BuildContext context) {
    final valve = controller.valve;
    final tank = controller.tank;
    final isOpen = valve.isOpen;
    final hasFault = valve.hasFault;
    final isWide = !Responsive.isCompact(context);

    final tankCard = _WaterTankCard(
      tank: tank,
      simulationMode: controller.simulationMode,
      onLevelChanged: controller.updateTankLevel,
    );

    final pipelineCard = _PipelineFlowCard(
      tank: tank,
      valveOpen: isOpen && !hasFault,
      valveFault: hasFault,
    );

    final controlPanel = SmartCard(
      padding: const EdgeInsets.all(24),
      borderColor: hasFault ? LeakAlertColors.criticalCoral : null,
      child: Column(
        children: [
          if (hasFault)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LeakAlertColors.criticalSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: LeakAlertColors.criticalCoral),
              ),
              child: Text(
                valve.faultMessage ??
                    'URGENT: Valve disconnected or failed to respond!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: LeakAlertColors.criticalCoral,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            width: 158,
            height: 158,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: hasFault
                  ? LeakAlertColors.criticalSoft
                  : isOpen
                      ? LeakAlertColors.iceTint
                      : LeakAlertColors.warningSoft,
              border: Border.all(
                color: hasFault
                    ? LeakAlertColors.criticalCoral
                    : isOpen
                        ? LeakAlertColors.royalBlue
                        : LeakAlertColors.warningAmber,
                width: 8,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasFault
                      ? Icons.error_outline_rounded
                      : isOpen
                          ? Icons.water_drop_rounded
                          : Icons.verified_user_rounded,
                  size: 46,
                  color: hasFault
                      ? LeakAlertColors.criticalCoral
                      : isOpen
                          ? LeakAlertColors.royalBlue
                          : const Color(0xFFB45309),
                ),
                const SizedBox(height: 6),
                Text(
                  hasFault
                      ? 'FAULT'
                      : isOpen
                          ? 'OPEN'
                          : 'VERIFIED\nCLOSED',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: hasFault
                        ? LeakAlertColors.criticalCoral
                        : isOpen
                            ? LeakAlertColors.deepOcean
                            : const Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            valve.name,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Location: ${valve.floorLabel} • Stops supply to ALL 3 floors',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (valve.triggeredBySensor != null) ...[
            const SizedBox(height: 6),
            StatusPill(
              label: 'Triggered by: ${valve.triggeredBySensor}',
              foreground: LeakAlertColors.criticalCoral,
              background: LeakAlertColors.criticalSoft,
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: isOpen
                      ? LeakAlertColors.criticalCoral
                      : LeakAlertColors.royalBlue,
                ),
                onPressed: () {
                  final ok = controller.setValveOpen(
                    !isOpen,
                    reason: isOpen
                        ? 'Emergency shutoff from Valve Console'
                        : 'Manual supply restore from Valve Console',
                  );
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          hasFault
                              ? 'Valve is unresponsive! Inspect the top-floor valve manually.'
                              : 'Safety lock active: resolve the leak before reopening.',
                        ),
                      ),
                    );
                  }
                },
                icon: Icon(
                  isOpen ? Icons.block_rounded : Icons.water_drop_rounded,
                ),
                label: Text(isOpen ? 'Close Main Valve' : 'Open Main Valve'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  controller.runValveSelfTest();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        hasFault
                            ? 'Self-test FAILED: top-floor valve unreachable.'
                            : 'Self-test passed and verified.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.build_circle_outlined),
                label: const Text('Self-Test'),
              ),
            ],
          ),
        ],
      ),
    );

    final rulesPanel = SmartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Automatic Leak Protection',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Any leak on Ground, First, or Second floor closes the top-floor valve and verifies actuator feedback.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Auto-Shutoff on Any Leak'),
            subtitle: const Text('Close top-floor main valve automatically'),
            value: valve.autoShutoffEnabled,
            onChanged: controller.updateAutoShutoff,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Simulate Valve Fault / Disconnect'),
            subtitle: const Text('Test urgent warning when valve fails to respond'),
            value: controller.simulateValveFault,
            onChanged: controller.setSimulateValveFault,
          ),
          const Divider(height: 18),
          Row(
            children: [
              const Expanded(child: Text('Burst Flow Threshold')),
              Text(
                '${valve.shutoffThresholdLpm.toStringAsFixed(0)} L/min',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: LeakAlertColors.royalBlue,
                    ),
              ),
            ],
          ),
          Slider(
            min: 10,
            max: 60,
            divisions: 10,
            value: valve.shutoffThresholdLpm,
            onChanged: controller.updateShutoffThreshold,
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tank, Pipeline & Smart Valve',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 2),
            Text(
              'Top-floor main tank monitoring, full supply pipeline & verified shutoff',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            pipelineCard,
            const SizedBox(height: 16),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: tankCard),
                  const SizedBox(width: 16),
                  Expanded(child: controlPanel),
                ],
              )
            else ...[
              tankCard,
              const SizedBox(height: 16),
              controlPanel,
            ],
            const SizedBox(height: 16),
            rulesPanel,
            const SizedBox(height: 18),
            Text(
              'Valve Action History',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            SmartCard(
              child: Column(
                children: [
                  for (final event in controller.valveEvents) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: LeakAlertColors.iceTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.history_rounded,
                          color: LeakAlertColors.royalBlue,
                        ),
                      ),
                      title: Text(event.action),
                      subtitle: Text(
                        '${event.reason}\n${event.triggerLabel} • ${formatRelativeTime(event.timestamp)}',
                      ),
                      isThreeLine: true,
                    ),
                    if (event != controller.valveEvents.last)
                      const Divider(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterTankCard extends StatelessWidget {
  const _WaterTankCard({
    required this.tank,
    required this.simulationMode,
    required this.onLevelChanged,
  });

  final WaterTankState tank;
  final bool simulationMode;
  final ValueChanged<double> onLevelChanged;

  @override
  Widget build(BuildContext context) {
    final pct = tank.percentage;
    final statusColor = switch (tank.status) {
      TankStatus.optimal => LeakAlertColors.safeEmerald,
      TankStatus.moderate => LeakAlertColors.royalBlue,
      TankStatus.low => LeakAlertColors.warningAmber,
      TankStatus.criticalEmpty ||
      TankStatus.overflowRisk =>
        LeakAlertColors.criticalCoral,
    };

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
                      tank.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      tank.floorLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: tank.statusLabel,
                foreground: statusColor,
                background: statusColor.withAlpha(30),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 82,
                height: 112,
                decoration: BoxDecoration(
                  color: LeakAlertColors.iceTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: LeakAlertColors.deepOcean, width: 2.5),
                ),
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.antiAlias,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: double.infinity,
                  height: (pct / 100) * 108,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [LeakAlertColors.royalBlue, statusColor],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${pct.round()}%',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    Text(
                      '${tank.currentLiters.round()} L / ${tank.capacityLiters.round()} L',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Est. availability: ~${tank.estimatedHoursRemaining.toStringAsFixed(0)} hrs',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      tank.mqttTopic,
                      style: Theme.of(context).textTheme.labelSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (simulationMode) ...[
            const SizedBox(height: 14),
            Text(
              'Simulation Mode — Adjust Tank Water Level',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            Slider(
              min: 0,
              max: tank.capacityLiters,
              divisions: 20,
              value: tank.currentLiters
                  .clamp(0.0, tank.capacityLiters)
                  .toDouble(),
              onChanged: onLevelChanged,
            ),
          ],
        ],
      ),
    );
  }
}

class _PipelineFlowCard extends StatelessWidget {
  const _PipelineFlowCard({
    required this.tank,
    required this.valveOpen,
    required this.valveFault,
  });

  final WaterTankState tank;
  final bool valveOpen;
  final bool valveFault;

  @override
  Widget build(BuildContext context) {
    final flowColor = valveFault
        ? LeakAlertColors.criticalCoral
        : valveOpen
            ? LeakAlertColors.royalBlue
            : LeakAlertColors.inkMuted;

    return SmartCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Main Water Source Pipeline',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              StatusPill(
                label: valveFault
                    ? 'Valve Unresponsive'
                    : valveOpen
                        ? 'Supply Flowing'
                        : 'All 3 Floors Stopped',
                foreground: flowColor,
                background: flowColor.withAlpha(28),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 10,
            children: [
              const _PipeNode(icon: Icons.public_rounded, label: 'Main Source', sub: 'Municipal'),
              Icon(Icons.arrow_forward_rounded, color: flowColor),
              _PipeNode(
                icon: Icons.storage_rounded,
                label: 'Main Tank',
                sub: '${tank.percentage.round()}% • Top Fl',
              ),
              Icon(Icons.arrow_forward_rounded, color: flowColor),
              _PipeNode(
                icon: valveFault
                    ? Icons.error_outline_rounded
                    : valveOpen
                        ? Icons.water_drop_rounded
                        : Icons.lock_rounded,
                label: 'Smart Valve',
                sub: valveFault
                    ? 'FAULT'
                    : valveOpen
                        ? 'OPEN'
                        : 'CLOSED',
                color: flowColor,
              ),
              Icon(Icons.arrow_forward_rounded, color: flowColor),
              _PipeNode(
                icon: Icons.apartment_rounded,
                label: '3 Floors',
                sub: valveOpen ? 'Active' : 'Isolated',
                color: flowColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PipeNode extends StatelessWidget {
  const _PipeNode({
    required this.icon,
    required this.label,
    required this.sub,
    this.color = LeakAlertColors.royalBlue,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          Text(sub, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
