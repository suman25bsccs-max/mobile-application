import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../models/floor_blueprint.dart';
import '../../services/leak_alert_controller.dart';
import '../shared/widgets.dart';

class BlueprintScreen extends StatefulWidget {
  const BlueprintScreen({
    super.key,
    required this.controller,
  });

  final LeakAlertController controller;

  @override
  State<BlueprintScreen> createState() => _BlueprintScreenState();
}

class _BlueprintScreenState extends State<BlueprintScreen> {
  final Map<FloorId, TransformationController> _zoomControllers = {
    FloorId.ground: TransformationController(),
    FloorId.first: TransformationController(),
    FloorId.second: TransformationController(),
  };

  bool _placeMode = false;
  String _pendingName = '';
  BlueprintSensorType _pendingType = BlueprintSensorType.leakProbe;
  bool _showPipes = true;
  bool _showSuggestions = true;
  String? _selectedSensorId;

  @override
  void dispose() {
    for (final c in _zoomControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TransformationController get _activeZoom =>
      _zoomControllers[widget.controller.selectedFloor]!;

  void _adjustZoom(double factor) {
    final matrix = _activeZoom.value.clone();
    final currentScale = matrix.getMaxScaleOnAxis();
    final nextScale = (currentScale * factor).clamp(0.75, 3.2);
    final ratio = nextScale / currentScale;
    matrix.multiply(Matrix4.diagonal3Values(ratio, ratio, 1.0));
    _activeZoom.value = matrix;
  }

  void _resetZoom() {
    _activeZoom.value = Matrix4.identity();
  }

  Future<void> _openAddSensorDialog() async {
    var chosenFloor = widget.controller.selectedFloor;
    var chosenType = BlueprintSensorType.leakProbe;
    final nameController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Add Water Leak Sensor'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Sensor Name',
                        hintText: 'e.g. Kitchen Under-Sink Probe',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Select Sensor Type',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final type in BlueprintSensorType.values)
                          ChoiceChip(
                            label: Text(type.label),
                            selected: chosenType == type,
                            onSelected: (_) =>
                                setModalState(() => chosenType = type),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      chosenType.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<FloorId>(
                      initialValue: chosenFloor,
                      decoration: const InputDecoration(
                        labelText: 'Target Floor',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final f in FloorId.values)
                          DropdownMenuItem(
                            value: f,
                            child: Text(f.fullLabel),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setModalState(() => chosenFloor = v);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                  label: const Text('Choose Position'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      widget.controller.selectFloor(chosenFloor);
      setState(() {
        _pendingType = chosenType;
        _pendingName = nameController.text.trim();
        _placeMode = true;
      });
    }
    nameController.dispose();
  }

  Future<void> _confirmDeleteSensor(PlacedSensor sensor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Remove Sensor?'),
          content: Text(
            'Remove "${sensor.name}" from ${sensor.floor.fullLabel} (${sensor.room})? '
            'This will update the sensor list and dashboard counts automatically.',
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
        );
      },
    );

    if (confirmed == true && mounted) {
      widget.controller.removeBlueprintSensor(sensor.floor, sensor.id);
      setState(() {
        if (_selectedSensorId == sensor.id) _selectedSensorId = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed "${sensor.name}" from ${sensor.floor.shortLabel} Floor.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final floor = widget.controller.selectedFloor;
    final blueprint = BlueprintCatalog.floors[floor]!;
    final placed = widget.controller.sensorsForFloor(floor);

    PlacedSensor? selectedSensor;
    for (final s in placed) {
      if (s.id == _selectedSensorId) {
        selectedSensor = s;
        break;
      }
    }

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
                        'House Water Blueprint',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        blueprint.subtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: _openAddSensorDialog,
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Add Sensor'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 3 Independent Floor Tabs
            SegmentedButton<FloorId>(
              showSelectedIcon: false,
              segments: [
                for (final f in FloorId.values)
                  ButtonSegment<FloorId>(
                    value: f,
                    label: Text(
                      '${f.shortLabel} (${widget.controller.sensorsForFloor(f).length})',
                      overflow: TextOverflow.ellipsis,
                    ),
                    icon: Icon(
                      f == FloorId.ground
                          ? Icons.layers_outlined
                          : f == FloorId.first
                              ? Icons.apartment_rounded
                              : Icons.roofing_rounded,
                      size: 18,
                    ),
                  ),
              ],
              selected: {floor},
              onSelectionChanged: (set) {
                setState(() => _selectedSensorId = null);
                widget.controller.selectFloor(set.first);
              },
            ),
            const SizedBox(height: 12),

            if (_placeMode)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SmartCard(
                  color: LeakAlertColors.iceTint,
                  borderColor: LeakAlertColors.royalBlue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_location_alt_rounded,
                        color: LeakAlertColors.royalBlue,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Tap anywhere on ${floor.fullLabel} to place '
                          '"${_pendingName.isEmpty ? _pendingType.label : _pendingName}"',
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: LeakAlertColors.deepOcean,
                              ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _placeMode = false),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ),
              ),

            // Toolbar
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilterChip(
                  label: const Text('Pipes'),
                  selected: _showPipes,
                  onSelected: (v) => setState(() => _showPipes = v),
                ),
                FilterChip(
                  label: const Text('Suggested Spots'),
                  selected: _showSuggestions,
                  onSelected: (v) => setState(() => _showSuggestions = v),
                ),
                OutlinedButton.icon(
                  onPressed: () => _adjustZoom(1.25),
                  icon: const Icon(Icons.zoom_in_rounded, size: 18),
                  label: const Text('Zoom +'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _adjustZoom(0.8),
                  icon: const Icon(Icons.zoom_out_rounded, size: 18),
                  label: const Text('Zoom -'),
                ),
                OutlinedButton.icon(
                  onPressed: _resetZoom,
                  icon: const Icon(Icons.center_focus_strong_rounded, size: 18),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Interactive Architectural Blueprint Canvas
            SmartCard(
              padding: const EdgeInsets.all(10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio:
                      blueprint.canvasSize.width / blueprint.canvasSize.height,
                  child: InteractiveViewer(
                    transformationController: _activeZoom,
                    minScale: 0.75,
                    maxScale: 3.2,
                    boundaryMargin: const EdgeInsets.all(80),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final scaleX =
                            constraints.maxWidth / blueprint.canvasSize.width;
                        final scaleY =
                            constraints.maxHeight / blueprint.canvasSize.height;

                        return GestureDetector(
                          onTapUp: _placeMode
                              ? (details) {
                                  final planPos = Offset(
                                    (details.localPosition.dx / scaleX)
                                        .clamp(78.0, 922.0)
                                        .toDouble(),
                                    (details.localPosition.dy / scaleY)
                                        .clamp(88.0, 612.0)
                                        .toDouble(),
                                  );
                                  final added = widget.controller
                                      .addBlueprintSensor(
                                    floor,
                                    planPos,
                                    customName: _pendingName,
                                    type: _pendingType,
                                  );
                                  setState(() {
                                    _selectedSensorId = added.id;
                                    _placeMode = false;
                                  });
                                }
                              : null,
                          child: Stack(
                            children: [
                              CustomPaint(
                                size: Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                                painter: _ArchitecturalBlueprintPainter(
                                  blueprint: blueprint,
                                  showPipes: _showPipes,
                                  showSuggestions: _showSuggestions,
                                  valveOpen: widget.controller.valve.isOpen,
                                ),
                              ),
                              for (final sensor in placed)
                                Positioned(
                                  left: sensor.position.dx * scaleX - 18,
                                  top: sensor.position.dy * scaleY - 18,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _selectedSensorId = sensor.id,
                                    ),
                                    onPanUpdate: (details) {
                                      final next = Offset(
                                        (sensor.position.dx +
                                                details.delta.dx / scaleX)
                                            .clamp(78.0, 922.0)
                                            .toDouble(),
                                        (sensor.position.dy +
                                                details.delta.dy / scaleY)
                                            .clamp(88.0, 612.0)
                                            .toDouble(),
                                      );
                                      widget.controller.moveBlueprintSensor(
                                        floor,
                                        sensor.id,
                                        next,
                                      );
                                    },
                                    child: _SensorPin(
                                      sensor: sensor,
                                      selected: sensor.id == _selectedSensorId,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: const [
                _LegendItem(color: Color(0xFF0A3D91), label: 'Main Riser'),
                _LegendItem(color: Color(0xFF0D6EFD), label: 'Cold Supply'),
                _LegendItem(color: Color(0xFFEF4444), label: 'Hot Supply'),
                _LegendItem(color: Color(0xFF64748B), label: 'Drain Stack'),
                _LegendItem(color: Color(0xFF10B981), label: 'Sensor Normal'),
              ],
            ),

            if (selectedSensor != null)
              Builder(
                builder: (context) {
                  final activeSensor = selectedSensor!;
                  return Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: SmartCard(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeSensor.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${floor.fullLabel} • ${activeSensor.room} • ${activeSensor.type.label} • '
                                'Pos (${activeSensor.position.dx.round()}, ${activeSensor.position.dy.round()})',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton.tonalIcon(
                                onPressed: () {
                                  if (activeSensor.status ==
                                      PlacedSensorStatus.leak) {
                                    widget.controller.clearBlueprintLeak(
                                      floor,
                                      activeSensor.id,
                                    );
                                  } else {
                                    widget.controller.triggerBlueprintLeak(
                                      floor,
                                      activeSensor.id,
                                    );
                                  }
                                },
                                icon: Icon(
                                  activeSensor.status == PlacedSensorStatus.leak
                                      ? Icons.check_circle_outline
                                      : Icons.warning_amber_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  activeSensor.status == PlacedSensorStatus.leak
                                      ? 'Clear Leak'
                                      : 'Test Leak',
                                ),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: LeakAlertColors.criticalCoral,
                                ),
                                onPressed: () =>
                                    _confirmDeleteSensor(activeSensor),
                                icon: const Icon(Icons.delete_outline, size: 18),
                                label: const Text('Remove'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SensorPin extends StatelessWidget {
  const _SensorPin({
    required this.sensor,
    required this.selected,
  });

  final PlacedSensor sensor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = switch (sensor.status) {
      PlacedSensorStatus.normal => LeakAlertColors.safeEmerald,
      PlacedSensorStatus.warning => LeakAlertColors.warningAmber,
      PlacedSensorStatus.leak => LeakAlertColors.criticalCoral,
    };

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? LeakAlertColors.deepOcean : Colors.white,
          width: selected ? 3.5 : 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withAlpha(110),
            blurRadius: selected ? 14 : 8,
            spreadRadius: selected ? 2 : 0,
          ),
        ],
      ),
      child: const Icon(
        Icons.water_drop_rounded,
        size: 18,
        color: Colors.white,
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _ArchitecturalBlueprintPainter extends CustomPainter {
  const _ArchitecturalBlueprintPainter({
    required this.blueprint,
    required this.showPipes,
    required this.showSuggestions,
    required this.valveOpen,
  });

  final FloorBlueprintData blueprint;
  final bool showPipes;
  final bool showSuggestions;
  final bool valveOpen;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / blueprint.canvasSize.width;
    final sy = size.height / blueprint.canvasSize.height;
    canvas.save();
    canvas.scale(sx, sy);

    canvas.drawRect(
      Offset.zero & blueprint.canvasSize,
      Paint()..color = const Color(0xFFF6FAFF),
    );

    final gridPaint = Paint()
      ..color = const Color(0xFFDFECFA)
      ..strokeWidth = 0.8;
    for (double x = 0; x <= 1000; x += 25) {
      canvas.drawLine(Offset(x, 0), Offset(x, 700), gridPaint);
    }
    for (double y = 0; y <= 700; y += 25) {
      canvas.drawLine(Offset(0, y), Offset(1000, y), gridPaint);
    }

    final wallPaint = Paint()
      ..color = const Color(0xFF0A3D91)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;

    for (final room in blueprint.rooms) {
      final fillColor = switch (room.kind) {
        RoomKind.bathroom => const Color(0xFFE0F2FE),
        RoomKind.kitchen => const Color(0xFFECFDF5),
        RoomKind.utility || RoomKind.tank => const Color(0xFFE2EEFF),
        RoomKind.balcony || RoomKind.terrace => const Color(0xFFF0F9FF),
        RoomKind.stairwell => const Color(0xFFEFF4FA),
        _ => const Color(0xFFFFFFFF),
      };
      canvas.drawRect(room.rect, Paint()..color = fillColor);
      canvas.drawRect(room.rect, wallPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: '${room.name}\n${room.dimensionsLabel}',
          style: const TextStyle(
            color: Color(0xFF0F2C59),
            fontSize: 13,
            fontWeight: FontWeight.w700,
            height: 1.35,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: room.rect.width - 12);

      tp.paint(
        canvas,
        Offset(
          room.rect.center.dx - tp.width / 2,
          room.rect.center.dy - tp.height / 2,
        ),
      );
    }

    canvas.drawRect(
      blueprint.footprint,
      Paint()
        ..color = const Color(0xFF0A2A66)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    final doorPaint = Paint()
      ..color = const Color(0xFF476A9C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final door in blueprint.doors) {
      canvas.drawArc(
        Rect.fromCircle(center: door.hinge, radius: door.radius),
        door.startAngle,
        door.sweepAngle,
        false,
        doorPaint,
      );
    }

    if (showPipes) {
      for (final pipe in blueprint.pipes) {
        final color = switch (pipe.kind) {
          PipeKind.mainRiser => const Color(0xFF0A3D91),
          PipeKind.coldSupply =>
            valveOpen ? const Color(0xFF0D6EFD) : const Color(0xFF94A3B8),
          PipeKind.hotSupply => const Color(0xFFEF4444),
          PipeKind.drain => const Color(0xFF64748B),
        };
        final path = Path()..moveTo(pipe.points.first.dx, pipe.points.first.dy);
        for (int i = 1; i < pipe.points.length; i++) {
          path.lineTo(pipe.points[i].dx, pipe.points[i].dy);
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = pipe.kind == PipeKind.mainRiser ? 6 : 4,
        );
      }

      for (final r in blueprint.riserPoints) {
        canvas.drawCircle(r, 8, Paint()..color = const Color(0xFF0A3D91));
        canvas.drawCircle(r, 4, Paint()..color = Colors.white);
      }

      if (blueprint.mainValvePoint != null) {
        canvas.drawCircle(
          blueprint.mainValvePoint!,
          11,
          Paint()
            ..color = valveOpen
                ? const Color(0xFF10B981)
                : const Color(0xFFEF4444),
        );
        canvas.drawCircle(
          blueprint.mainValvePoint!,
          11,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }

    if (showSuggestions) {
      final hintPaint = Paint()
        ..color = const Color(0xFF0D6EFD).withAlpha(65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      for (final spot in blueprint.recommendedSpots) {
        canvas.drawCircle(spot.position, 22, hintPaint);
      }
    }

    final dimTp = TextPainter(
      text: const TextSpan(
        text: "48'-0\" (Overall Width)  •  Scale 1:100  •  N ↑",
        style: TextStyle(
          color: Color(0xFF0A3D91),
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    dimTp.paint(canvas, Offset(500 - dimTp.width / 2, 32));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ArchitecturalBlueprintPainter oldDelegate) {
    return oldDelegate.blueprint.floor != blueprint.floor ||
        oldDelegate.showPipes != showPipes ||
        oldDelegate.showSuggestions != showSuggestions ||
        oldDelegate.valveOpen != valveOpen;
  }
}
