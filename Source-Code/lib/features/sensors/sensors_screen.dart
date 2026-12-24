import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/floor_blueprint.dart';
import '../../services/leak_alert_controller.dart';
import '../shared/widgets.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  FloorId? _floorFilter;
  String _statusFilter = 'All';

  static const List<String> _statusFilters = [
    'All',
    'Online',
    'Reconnecting',
    'Warning',
    'Leak',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmRemove(PlacedSensor sensor) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Sensor?'),
        content: Text(
          'Remove "${sensor.name}" from ${sensor.floor.fullLabel} (${sensor.room})? '
          'It will be deleted from the blueprint and dashboard immediately.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: LeakAlertColors.criticalCoral,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      widget.controller.removeBlueprintSensor(sensor.floor, sensor.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed "${sensor.name}".')),
      );
    }
  }

  void _showSensorDetails(PlacedSensor sensor) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sensor.name,
                          style: Theme.of(sheetContext).textTheme.titleLarge,
                        ),
                        Text(
                          '${sensor.floor.fullLabel} • ${sensor.room} • ${sensor.type.label}',
                          style: Theme.of(sheetContext).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: sensor.waterDetectionLabel,
                    foreground: sensor.status == PlacedSensorStatus.leak
                        ? LeakAlertColors.criticalCoral
                        : sensor.status == PlacedSensorStatus.warning
                            ? LeakAlertColors.warningAmber
                            : LeakAlertColors.safeEmerald,
                    background: sensor.status == PlacedSensorStatus.leak
                        ? LeakAlertColors.criticalSoft
                        : sensor.status == PlacedSensorStatus.warning
                            ? LeakAlertColors.warningSoft
                            : LeakAlertColors.safeSoft,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _DetailRow(label: 'Connection', value: sensor.connectionStatus.label),
              _DetailRow(label: 'Moisture Level', value: '${sensor.moisturePercent.toStringAsFixed(0)}%'),
              _DetailRow(label: 'Flow Rate', value: '${sensor.flowRateLpm.toStringAsFixed(1)} L/min'),
              _DetailRow(label: 'Pipe Pressure', value: '${sensor.pressurePsi.toStringAsFixed(0)} PSI'),
              _DetailRow(label: 'Battery', value: '${sensor.batteryPercent}%'),
              _DetailRow(label: 'Signal (RSSI)', value: '${sensor.signalDbm} dBm'),
              _DetailRow(
                label: 'Blueprint Coords',
                value: '(${sensor.position.dx.round()}, ${sensor.position.dy.round()})',
              ),
              _DetailRow(label: 'MQTT Topic', value: sensor.mqttTopic),
              _DetailRow(
                label: 'Last Activity',
                value: sensor.lastActivity == null
                    ? 'Unknown'
                    : formatRelativeTime(sensor.lastActivity!),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      widget.controller.openSensorOnBlueprint(sensor.floor);
                    },
                    icon: const Icon(Icons.architecture_rounded, size: 18),
                    label: const Text('Show on Blueprint'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      if (sensor.status == PlacedSensorStatus.leak) {
                        widget.controller
                            .clearBlueprintLeak(sensor.floor, sensor.id);
                      } else {
                        widget.controller
                            .triggerBlueprintLeak(sensor.floor, sensor.id);
                      }
                    },
                    icon: Icon(
                      sensor.status == PlacedSensorStatus.leak
                          ? Icons.check_circle_outline
                          : Icons.science_outlined,
                      size: 18,
                    ),
                    label: Text(
                      sensor.status == PlacedSensorStatus.leak
                          ? 'Clear Leak'
                          : 'Test Leak',
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: LeakAlertColors.criticalCoral,
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _confirmRemove(sensor);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Remove'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allSensors = widget.controller.allBlueprintSensors;
    final normalizedQuery = _query.trim().toLowerCase();

    final filtered = allSensors.where((s) {
      if (_floorFilter != null && s.floor != _floorFilter) return false;
      switch (_statusFilter) {
        case 'Online':
          if (s.connectionStatus != ConnectionStatus.online) return false;
          break;
        case 'Reconnecting':
          if (s.connectionStatus != ConnectionStatus.reconnecting) return false;
          break;
        case 'Warning':
          if (s.status != PlacedSensorStatus.warning) return false;
          break;
        case 'Leak':
          if (s.status != PlacedSensorStatus.leak) return false;
          break;
      }
      if (normalizedQuery.isEmpty) return true;
      return s.name.toLowerCase().contains(normalizedQuery) ||
          s.room.toLowerCase().contains(normalizedQuery) ||
          s.floor.fullLabel.toLowerCase().contains(normalizedQuery) ||
          s.type.label.toLowerCase().contains(normalizedQuery) ||
          s.id.toLowerCase().contains(normalizedQuery);
    }).toList();

    final columns = Responsive.gridColumns(
      context,
      compact: 1,
      medium: 2,
      expanded: 3,
    );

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
                        'Sensor Monitoring',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.controller.onlineBlueprintSensorCount} of ${allSensors.length} sensors online across 3 floors',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => widget.controller.selectTab(1),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add on Blueprint'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Clearly labelled Simulation vs Live Hardware mode banner
            SmartCard(
              color: widget.controller.simulationMode
                  ? LeakAlertColors.warningSoft
                  : LeakAlertColors.iceTint,
              borderColor: widget.controller.simulationMode
                  ? LeakAlertColors.warningAmber
                  : LeakAlertColors.royalBlue,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    widget.controller.simulationMode
                        ? Icons.science_rounded
                        : Icons.router_rounded,
                    color: widget.controller.simulationMode
                        ? const Color(0xFFB45309)
                        : LeakAlertColors.deepOcean,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.controller.simulationMode
                              ? 'SIMULATION MODE ACTIVE (Testing Data)'
                              : 'LIVE IoT HARDWARE MODE (MQTT Ready)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          widget.controller.simulationMode
                              ? 'Simulated readings are clearly separated from live hardware. Test leaks safely.'
                              : 'Broker target: ${widget.controller.settings.brokerHost}:${widget.controller.settings.brokerPort} (awaiting physical ESP32 nodes).',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: widget.controller.simulationMode,
                    onChanged: widget.controller.setSimulationMode,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: 'Search by sensor name, room, floor, or type...',
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Floor & Status Filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All Floors'),
                    selected: _floorFilter == null,
                    onSelected: (_) => setState(() => _floorFilter = null),
                  ),
                  const SizedBox(width: 6),
                  for (final f in FloorId.values) ...[
                    ChoiceChip(
                      label: Text(f.shortLabel),
                      selected: _floorFilter == f,
                      onSelected: (_) => setState(() => _floorFilter = f),
                    ),
                    const SizedBox(width: 6),
                  ],
                  const SizedBox(width: 10),
                  for (final st in _statusFilters) ...[
                    FilterChip(
                      label: Text(st),
                      selected: _statusFilter == st,
                      onSelected: (_) => setState(() => _statusFilter = st),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (filtered.isEmpty)
              const SmartCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text('No sensors match your search or filter.'),
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 232,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final sensor = filtered[index];
                  return _ManagedSensorCard(
                    sensor: sensor,
                    onDetails: () => _showSensorDetails(sensor),
                    onSimulateLeak: () => widget.controller
                        .triggerBlueprintLeak(sensor.floor, sensor.id),
                    onRemove: () => _confirmRemove(sensor),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ManagedSensorCard extends StatelessWidget {
  const _ManagedSensorCard({
    required this.sensor,
    required this.onDetails,
    required this.onSimulateLeak,
    required this.onRemove,
  });

  final PlacedSensor sensor;
  final VoidCallback onDetails;
  final VoidCallback onSimulateLeak;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (sensor.status) {
      PlacedSensorStatus.normal => (
          LeakAlertColors.safeEmerald,
          LeakAlertColors.safeSoft,
        ),
      PlacedSensorStatus.warning => (
          LeakAlertColors.warningAmber,
          LeakAlertColors.warningSoft,
        ),
      PlacedSensorStatus.leak => (
          LeakAlertColors.criticalCoral,
          LeakAlertColors.criticalSoft,
        ),
    };

    return SmartCard(
      onTap: onDetails,
      borderColor: sensor.status == PlacedSensorStatus.leak
          ? LeakAlertColors.criticalCoral
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.water_drop_rounded, color: fg, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sensor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${sensor.floor.shortLabel} Floor • ${sensor.room}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12.5,
                          ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: sensor.status == PlacedSensorStatus.leak
                    ? 'Leak'
                    : sensor.status == PlacedSensorStatus.warning
                        ? 'Damp'
                        : 'Dry',
                foreground: fg,
                background: bg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Connection',
                  value: sensor.connectionStatus.label,
                ),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Moisture',
                  value: '${sensor.moisturePercent.toStringAsFixed(0)}%',
                ),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Battery',
                  value: '${sensor.batteryPercent}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Last activity: ${sensor.lastActivity == null ? "Unknown" : formatRelativeTime(sensor.lastActivity!)} • ${sensor.type.label}',
            style: Theme.of(context).textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onDetails, child: const Text('Details')),
              TextButton(onPressed: onSimulateLeak, child: const Text('Test')),
              IconButton(
                tooltip: 'Remove sensor',
                onPressed: onRemove,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: LeakAlertColors.criticalCoral,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        Text(
          value,
          style: Theme.of(context).textTheme.labelLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}
