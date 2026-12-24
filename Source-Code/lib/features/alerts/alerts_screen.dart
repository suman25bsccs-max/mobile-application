import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/leak_alert.dart';
import '../../services/leak_alert_controller.dart';
import '../shared/widgets.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _filter = 'All';

  String _formatDateTime(DateTime dt) {
    final date =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$date • $time';
  }

  void _showAlertDetails(LeakAlert alert) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(alert.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sensor: ${alert.sensorName}'),
            Text('Floor: ${alert.floorLabel}'),
            Text('Room: ${alert.room}'),
            Text('Detected: ${_formatDateTime(alert.timestamp)}'),
            Text('Status: ${alert.statusLabel}'),
            const SizedBox(height: 10),
            Text(alert.message),
          ],
        ),
        actions: [
          if (!alert.acknowledged)
            TextButton(
              onPressed: () {
                widget.controller.acknowledgeAlert(alert.id);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Acknowledge'),
            ),
          if (!alert.resolved)
            FilledButton(
              onPressed: () {
                widget.controller.resolveAlert(alert.id);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Resolve'),
            )
          else
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alerts = widget.controller.alerts.where((a) {
      switch (_filter) {
        case 'Active':
          return !a.resolved;
        case 'Critical':
          return a.severity == AlertSeverity.critical;
        case 'Resolved':
          return a.resolved;
        default:
          return true;
      }
    }).toList();

    return SingleChildScrollView(
      padding: Responsive.pagePadding(context),
      child: ResponsiveContainer(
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
                        'Alerts & History',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.controller.activeAlertCount} active notifications • saved in database',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: widget.controller.clearResolvedAlerts,
                  icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                  label: const Text('Clear Resolved'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final label in const [
                    'All',
                    'Active',
                    'Critical',
                    'Resolved',
                  ]) ...[
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == label,
                      onSelected: (_) => setState(() => _filter = label),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (alerts.isEmpty)
              const SmartCard(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Text('No alerts match this filter.'),
                  ),
                ),
              )
            else
              for (final alert in alerts) ...[
                _AlertHistoryCard(
                  alert: alert,
                  dateTimeLabel: _formatDateTime(alert.timestamp),
                  onView: () => _showAlertDetails(alert),
                  onAcknowledge: () =>
                      widget.controller.acknowledgeAlert(alert.id),
                  onResolve: () => widget.controller.resolveAlert(alert.id),
                  onClear: () => widget.controller.deleteAlert(alert.id),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _AlertHistoryCard extends StatelessWidget {
  const _AlertHistoryCard({
    required this.alert,
    required this.dateTimeLabel,
    required this.onView,
    required this.onAcknowledge,
    required this.onResolve,
    required this.onClear,
  });

  final LeakAlert alert;
  final String dateTimeLabel;
  final VoidCallback onView;
  final VoidCallback onAcknowledge;
  final VoidCallback onResolve;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, icon) = switch (alert.severity) {
      AlertSeverity.critical => (
          LeakAlertColors.criticalCoral,
          LeakAlertColors.criticalSoft,
          Icons.warning_amber_rounded,
        ),
      AlertSeverity.warning => (
          LeakAlertColors.warningAmber,
          LeakAlertColors.warningSoft,
          Icons.water_damage_outlined,
        ),
      AlertSeverity.info => (
          LeakAlertColors.royalBlue,
          LeakAlertColors.iceTint,
          Icons.info_outline_rounded,
        ),
    };

    return SmartCard(
      onTap: onView,
      borderColor: !alert.resolved && alert.severity == AlertSeverity.critical
          ? LeakAlertColors.criticalCoral
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: fg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${alert.sensorName} • ${alert.floorLabel} • ${alert.room}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                    Text(
                      dateTimeLabel,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: alert.statusLabel,
                foreground: alert.resolved ? LeakAlertColors.safeEmerald : fg,
                background: alert.resolved ? LeakAlertColors.safeSoft : bg,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alert.message,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              OutlinedButton(
                onPressed: onView,
                child: const Text('View'),
              ),
              if (!alert.acknowledged && !alert.resolved)
                OutlinedButton(
                  onPressed: onAcknowledge,
                  child: const Text('Acknowledge'),
                ),
              if (!alert.resolved)
                FilledButton.tonal(
                  onPressed: onResolve,
                  child: const Text('Resolve'),
                ),
              TextButton(
                onPressed: onClear,
                child: const Text('Clear'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
