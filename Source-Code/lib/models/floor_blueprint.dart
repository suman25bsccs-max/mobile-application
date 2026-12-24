import 'dart:ui';

enum FloorId { ground, first, second }

extension FloorIdX on FloorId {
  String get shortLabel {
    switch (this) {
      case FloorId.ground:
        return 'Ground';
      case FloorId.first:
        return 'First';
      case FloorId.second:
        return 'Second (Top)';
    }
  }

  String get fullLabel {
    switch (this) {
      case FloorId.ground:
        return 'Ground Floor';
      case FloorId.first:
        return 'First Floor';
      case FloorId.second:
        return 'Second Floor (Top)';
    }
  }

  String get subtitle {
    switch (this) {
      case FloorId.ground:
        return 'Living • Kitchen • Bedroom • Bathroom • Main Valve';
      case FloorId.first:
        return 'Bedrooms • Bathrooms • Balconies • Hot/Cold Loops';
      case FloorId.second:
        return 'Penthouse Suite • Terrace • Overhead Tank • Risers';
    }
  }
}

enum PipeKind { mainRiser, coldSupply, hotSupply, drain }

enum RoomKind {
  living,
  kitchen,
  bathroom,
  bedroom,
  utility,
  dining,
  balcony,
  stairwell,
  terrace,
  study,
  tank,
}

enum PlacedSensorStatus { normal, warning, leak }

enum BlueprintSensorType { leakProbe, ropeSensor, flowMeter, pressureNode, humidity }

extension BlueprintSensorTypeX on BlueprintSensorType {
  String get label {
    switch (this) {
      case BlueprintSensorType.leakProbe:
        return 'Leak Probe';
      case BlueprintSensorType.ropeSensor:
        return 'Rope Sensor';
      case BlueprintSensorType.flowMeter:
        return 'Flow Meter';
      case BlueprintSensorType.pressureNode:
        return 'Pressure Node';
      case BlueprintSensorType.humidity:
        return 'Humidity Sensor';
    }
  }

  String get description {
    switch (this) {
      case BlueprintSensorType.leakProbe:
        return 'Under sinks, toilets & appliances';
      case BlueprintSensorType.ropeSensor:
        return 'Wide coverage along walls & pipes';
      case BlueprintSensorType.flowMeter:
        return 'Inline flow rate & burst detection';
      case BlueprintSensorType.pressureNode:
        return 'Monitors pipe pressure drops';
      case BlueprintSensorType.humidity:
        return 'Tracks damp basements & tanks';
    }
  }
}

enum ConnectionStatus { online, reconnecting, offline }

extension ConnectionStatusX on ConnectionStatus {
  String get label {
    switch (this) {
      case ConnectionStatus.online:
        return 'Online';
      case ConnectionStatus.reconnecting:
        return 'Reconnecting';
      case ConnectionStatus.offline:
        return 'Offline';
    }
  }
}

class BlueprintRoom {
  const BlueprintRoom({
    required this.name,
    required this.dimensionsLabel,
    required this.rect,
    required this.kind,
  });

  final String name;
  final String dimensionsLabel;
  final Rect rect;
  final RoomKind kind;
}

class PipeSegment {
  const PipeSegment({
    required this.id,
    required this.label,
    required this.kind,
    required this.points,
  });

  final String id;
  final String label;
  final PipeKind kind;
  final List<Offset> points;
}

class DoorArc {
  const DoorArc({
    required this.hinge,
    required this.radius,
    required this.startAngle,
    required this.sweepAngle,
  });

  final Offset hinge;
  final double radius;
  final double startAngle;
  final double sweepAngle;
}

class RecommendedSensorSpot {
  const RecommendedSensorSpot({
    required this.id,
    required this.label,
    required this.room,
    required this.position,
  });

  final String id;
  final String label;
  final String room;
  final Offset position;
}

class PlacedSensor {
  const PlacedSensor({
    required this.id,
    required this.name,
    required this.room,
    required this.floor,
    required this.position,
    this.type = BlueprintSensorType.leakProbe,
    this.connectionStatus = ConnectionStatus.online,
    this.status = PlacedSensorStatus.normal,
    this.moisturePercent = 16,
    this.flowRateLpm = 0.0,
    this.pressurePsi = 58.0,
    this.batteryPercent = 94,
    this.signalDbm = -54,
    this.lastActivity,
  });

  final String id;
  final String name;
  final String room;
  final FloorId floor;
  final Offset position; // Plan coordinates (0..1000, 0..700)
  final BlueprintSensorType type;
  final ConnectionStatus connectionStatus;
  final PlacedSensorStatus status;
  final double moisturePercent;
  final double flowRateLpm;
  final double pressurePsi;
  final int batteryPercent;
  final int signalDbm;
  final DateTime? lastActivity;

  String get waterDetectionLabel {
    switch (status) {
      case PlacedSensorStatus.normal:
        return 'Dry / Normal';
      case PlacedSensorStatus.warning:
        return 'Damp / Warning';
      case PlacedSensorStatus.leak:
        return 'Leak Detected';
    }
  }

  String get mqttTopic => 'leakalert/v1/home-01/sensors/$id/telemetry';

  PlacedSensor copyWith({
    String? name,
    String? room,
    Offset? position,
    BlueprintSensorType? type,
    ConnectionStatus? connectionStatus,
    PlacedSensorStatus? status,
    double? moisturePercent,
    double? flowRateLpm,
    double? pressurePsi,
    int? batteryPercent,
    int? signalDbm,
    DateTime? lastActivity,
  }) {
    return PlacedSensor(
      id: id,
      name: name ?? this.name,
      room: room ?? this.room,
      floor: floor,
      position: position ?? this.position,
      type: type ?? this.type,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      status: status ?? this.status,
      moisturePercent: moisturePercent ?? this.moisturePercent,
      flowRateLpm: flowRateLpm ?? this.flowRateLpm,
      pressurePsi: pressurePsi ?? this.pressurePsi,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      signalDbm: signalDbm ?? this.signalDbm,
      lastActivity: lastActivity ?? this.lastActivity,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'room': room,
        'floor': floor.name,
        'x': position.dx,
        'y': position.dy,
        'type': type.name,
        'connectionStatus': connectionStatus.name,
        'status': status.name,
        'moisturePercent': moisturePercent,
        'flowRateLpm': flowRateLpm,
        'pressurePsi': pressurePsi,
        'batteryPercent': batteryPercent,
        'signalDbm': signalDbm,
        'lastActivity': lastActivity?.toIso8601String(),
      };
}

class FloorBlueprintData {
  const FloorBlueprintData({
    required this.floor,
    required this.canvasSize,
    required this.footprint,
    required this.rooms,
    required this.pipes,
    required this.doors,
    required this.recommendedSpots,
    required this.riserPoints,
    this.mainValvePoint,
  });

  final FloorId floor;
  final Size canvasSize;
  final Rect footprint;
  final List<BlueprintRoom> rooms;
  final List<PipeSegment> pipes;
  final List<DoorArc> doors;
  final List<RecommendedSensorSpot> recommendedSpots;
  final List<Offset> riserPoints;
  final Offset? mainValvePoint;

  String resolveRoomAt(Offset point) {
    for (final room in rooms) {
      if (room.rect.contains(point)) return room.name;
    }
    return '${floor.shortLabel} Corridor';
  }
}

class BlueprintCatalog {
  BlueprintCatalog._();

  static const Size planSize = Size(1000, 700);
  static const Rect outerBounds = Rect.fromLTWH(70, 80, 860, 540);

  // Common vertical pipe riser coordinates aligned across all 3 floors
  static const Offset _mainRiser = Offset(145, 165);
  static const Offset _kitchenRiser = Offset(830, 145);
  static const Offset _bathRiser = Offset(555, 145);

  static final Map<FloorId, FloorBlueprintData> floors = {
    FloorId.ground: _groundFloor,
    FloorId.first: _firstFloor,
    FloorId.second: _secondFloor,
  };

  static const FloorBlueprintData _groundFloor = FloorBlueprintData(
    floor: FloorId.ground,
    canvasSize: planSize,
    footprint: outerBounds,
    mainValvePoint: Offset(112, 165),
    riserPoints: [_mainRiser, _bathRiser, _kitchenRiser],
    rooms: [
      BlueprintRoom(
        name: 'Utility & Main Valve',
        dimensionsLabel: "10' x 8'",
        rect: Rect.fromLTWH(70, 80, 190, 150),
        kind: RoomKind.utility,
      ),
      BlueprintRoom(
        name: 'Ground Bedroom',
        dimensionsLabel: "14' x 12'",
        rect: Rect.fromLTWH(70, 230, 250, 220),
        kind: RoomKind.bedroom,
      ),
      BlueprintRoom(
        name: 'Stairwell & Lobby',
        dimensionsLabel: "12' x 9'",
        rect: Rect.fromLTWH(70, 450, 250, 170),
        kind: RoomKind.stairwell,
      ),
      BlueprintRoom(
        name: 'Main Bathroom',
        dimensionsLabel: "11' x 8'",
        rect: Rect.fromLTWH(450, 80, 210, 150),
        kind: RoomKind.bathroom,
      ),
      BlueprintRoom(
        name: 'Kitchen',
        dimensionsLabel: "15' x 12'",
        rect: Rect.fromLTWH(660, 80, 270, 230),
        kind: RoomKind.kitchen,
      ),
      BlueprintRoom(
        name: 'Dining Area',
        dimensionsLabel: "13' x 11'",
        rect: Rect.fromLTWH(660, 310, 270, 310),
        kind: RoomKind.dining,
      ),
      BlueprintRoom(
        name: 'Living Room',
        dimensionsLabel: "19' x 16'",
        rect: Rect.fromLTWH(320, 230, 340, 390),
        kind: RoomKind.living,
      ),
    ],
    pipes: [
      PipeSegment(
        id: 'gf-main-in',
        label: 'Municipal Cold Inlet',
        kind: PipeKind.mainRiser,
        points: [Offset(30, 165), Offset(112, 165), Offset(145, 165)],
      ),
      PipeSegment(
        id: 'gf-cold-trunk',
        label: 'Main Cold Distribution',
        kind: PipeKind.coldSupply,
        points: [
          Offset(145, 165),
          Offset(145, 108),
          Offset(555, 108),
          Offset(830, 108),
          Offset(830, 145),
        ],
      ),
      PipeSegment(
        id: 'gf-cold-bath',
        label: 'Bathroom Cold Branch',
        kind: PipeKind.coldSupply,
        points: [Offset(555, 108), Offset(555, 145), Offset(495, 145), Offset(495, 198)],
      ),
      PipeSegment(
        id: 'gf-cold-sink',
        label: 'Kitchen Sink Cold Line',
        kind: PipeKind.coldSupply,
        points: [Offset(830, 145), Offset(885, 145), Offset(885, 225)],
      ),
      PipeSegment(
        id: 'gf-hot-loop',
        label: 'Water Heater Hot Supply',
        kind: PipeKind.hotSupply,
        points: [
          Offset(205, 155),
          Offset(205, 124),
          Offset(530, 124),
          Offset(530, 185),
        ],
      ),
      PipeSegment(
        id: 'gf-hot-kitchen',
        label: 'Kitchen Hot Supply',
        kind: PipeKind.hotSupply,
        points: [Offset(530, 124), Offset(810, 124), Offset(810, 225)],
      ),
      PipeSegment(
        id: 'gf-drain',
        label: 'Floor & Sink Drain Stack',
        kind: PipeKind.drain,
        points: [
          Offset(480, 200),
          Offset(585, 200),
          Offset(585, 92),
          Offset(895, 92),
          Offset(895, 230),
        ],
      ),
    ],
    doors: [
      DoorArc(hinge: Offset(260, 230), radius: 42, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(320, 310), radius: 46, startAngle: -1.57, sweepAngle: 1.57),
      DoorArc(hinge: Offset(450, 230), radius: 40, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(660, 240), radius: 42, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(480, 620), radius: 52, startAngle: -1.57, sweepAngle: 1.57),
    ],
    recommendedSpots: [
      RecommendedSensorSpot(
        id: 'rec-gf-valve',
        label: 'Main Valve & Heater',
        room: 'Utility & Main Valve',
        position: Offset(190, 178),
      ),
      RecommendedSensorSpot(
        id: 'rec-gf-sink',
        label: 'Under Kitchen Sink',
        room: 'Kitchen',
        position: Offset(862, 220),
      ),
      RecommendedSensorSpot(
        id: 'rec-gf-bath',
        label: 'Bathroom Vanity / WC',
        room: 'Main Bathroom',
        position: Offset(530, 196),
      ),
    ],
  );

  static const FloorBlueprintData _firstFloor = FloorBlueprintData(
    floor: FloorId.first,
    canvasSize: planSize,
    footprint: outerBounds,
    riserPoints: [_mainRiser, _bathRiser, _kitchenRiser],
    rooms: [
      BlueprintRoom(
        name: 'North Balcony',
        dimensionsLabel: "22' x 6'",
        rect: Rect.fromLTWH(70, 80, 380, 95),
        kind: RoomKind.balcony,
      ),
      BlueprintRoom(
        name: 'Master Bedroom',
        dimensionsLabel: "16' x 14'",
        rect: Rect.fromLTWH(70, 175, 300, 275),
        kind: RoomKind.bedroom,
      ),
      BlueprintRoom(
        name: 'Stairwell Landing',
        dimensionsLabel: "12' x 9'",
        rect: Rect.fromLTWH(70, 450, 250, 170),
        kind: RoomKind.stairwell,
      ),
      BlueprintRoom(
        name: 'Master Bathroom',
        dimensionsLabel: "11' x 9'",
        rect: Rect.fromLTWH(450, 80, 210, 165),
        kind: RoomKind.bathroom,
      ),
      BlueprintRoom(
        name: 'Guest Bathroom',
        dimensionsLabel: "11' x 8'",
        rect: Rect.fromLTWH(660, 80, 270, 165),
        kind: RoomKind.bathroom,
      ),
      BlueprintRoom(
        name: 'Bedroom 2',
        dimensionsLabel: "15' x 13'",
        rect: Rect.fromLTWH(660, 245, 270, 260),
        kind: RoomKind.bedroom,
      ),
      BlueprintRoom(
        name: 'South Balcony',
        dimensionsLabel: "26' x 6'",
        rect: Rect.fromLTWH(320, 520, 610, 100),
        kind: RoomKind.balcony,
      ),
      BlueprintRoom(
        name: 'Family Lounge',
        dimensionsLabel: "16' x 14'",
        rect: Rect.fromLTWH(370, 245, 290, 275),
        kind: RoomKind.living,
      ),
    ],
    pipes: [
      PipeSegment(
        id: 'ff-cold-loop',
        label: 'First Floor Cold Supply Loop',
        kind: PipeKind.coldSupply,
        points: [
          Offset(145, 165),
          Offset(145, 112),
          Offset(555, 112),
          Offset(830, 112),
          Offset(830, 195),
        ],
      ),
      PipeSegment(
        id: 'ff-cold-mbath',
        label: 'Master Bath Cold Branch',
        kind: PipeKind.coldSupply,
        points: [Offset(555, 112), Offset(555, 195), Offset(495, 195)],
      ),
      PipeSegment(
        id: 'ff-hot-loop',
        label: 'First Floor Hot Water Line',
        kind: PipeKind.hotSupply,
        points: [
          Offset(180, 130),
          Offset(535, 130),
          Offset(535, 210),
          Offset(795, 210),
          Offset(795, 130),
          Offset(535, 130),
        ],
      ),
      PipeSegment(
        id: 'ff-balcony-drain',
        label: 'Balcony Rain Drain Line',
        kind: PipeKind.drain,
        points: [Offset(115, 155), Offset(115, 585), Offset(895, 585)],
      ),
    ],
    doors: [
      DoorArc(hinge: Offset(230, 175), radius: 42, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(370, 320), radius: 44, startAngle: -1.57, sweepAngle: 1.57),
      DoorArc(hinge: Offset(450, 245), radius: 40, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(660, 245), radius: 40, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(520, 520), radius: 46, startAngle: -1.57, sweepAngle: 1.57),
    ],
    recommendedSpots: [
      RecommendedSensorSpot(
        id: 'rec-ff-mbath',
        label: 'Master Bath Vanity',
        room: 'Master Bathroom',
        position: Offset(530, 200),
      ),
      RecommendedSensorSpot(
        id: 'rec-ff-gbath',
        label: 'Guest Bath Shower',
        room: 'Guest Bathroom',
        position: Offset(812, 198),
      ),
      RecommendedSensorSpot(
        id: 'rec-ff-balcony',
        label: 'Balcony Drain Outlet',
        room: 'South Balcony',
        position: Offset(875, 575),
      ),
    ],
  );

  static const FloorBlueprintData _secondFloor = FloorBlueprintData(
    floor: FloorId.second,
    canvasSize: planSize,
    footprint: outerBounds,
    riserPoints: [_mainRiser, _bathRiser, _kitchenRiser],
    rooms: [
      BlueprintRoom(
        name: 'Overhead Water Tank',
        dimensionsLabel: "10' x 8' • 2000L",
        rect: Rect.fromLTWH(70, 80, 210, 155),
        kind: RoomKind.tank,
      ),
      BlueprintRoom(
        name: 'Top Floor Study',
        dimensionsLabel: "14' x 12'",
        rect: Rect.fromLTWH(70, 235, 250, 215),
        kind: RoomKind.study,
      ),
      BlueprintRoom(
        name: 'Stairwell Headroom',
        dimensionsLabel: "12' x 9'",
        rect: Rect.fromLTWH(70, 450, 250, 170),
        kind: RoomKind.stairwell,
      ),
      BlueprintRoom(
        name: 'Top Bathroom',
        dimensionsLabel: "10' x 8'",
        rect: Rect.fromLTWH(450, 80, 210, 155),
        kind: RoomKind.bathroom,
      ),
      BlueprintRoom(
        name: 'Roof Suite Bedroom',
        dimensionsLabel: "16' x 14'",
        rect: Rect.fromLTWH(660, 80, 270, 250),
        kind: RoomKind.bedroom,
      ),
      BlueprintRoom(
        name: 'Open Sky Terrace',
        dimensionsLabel: "28' x 18'",
        rect: Rect.fromLTWH(320, 330, 610, 290),
        kind: RoomKind.terrace,
      ),
      BlueprintRoom(
        name: 'Hallway',
        dimensionsLabel: "10' x 6'",
        rect: Rect.fromLTWH(280, 80, 170, 155),
        kind: RoomKind.living,
      ),
    ],
    pipes: [
      PipeSegment(
        id: 'sf-tank-drop',
        label: 'Tank Gravity Main Feed',
        kind: PipeKind.mainRiser,
        points: [Offset(175, 165), Offset(145, 165), Offset(145, 112), Offset(555, 112), Offset(830, 112)],
      ),
      PipeSegment(
        id: 'sf-cold-bath',
        label: 'Top Bath Cold Line',
        kind: PipeKind.coldSupply,
        points: [Offset(555, 112), Offset(555, 196)],
      ),
      PipeSegment(
        id: 'sf-solar-hot',
        label: 'Solar Heater Hot Loop',
        kind: PipeKind.hotSupply,
        points: [Offset(760, 415), Offset(760, 145), Offset(530, 145), Offset(530, 196)],
      ),
      PipeSegment(
        id: 'sf-terrace-drain',
        label: 'Terrace Storm Drain',
        kind: PipeKind.drain,
        points: [Offset(355, 580), Offset(895, 580), Offset(895, 360)],
      ),
    ],
    doors: [
      DoorArc(hinge: Offset(280, 235), radius: 40, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(450, 235), radius: 40, startAngle: 0, sweepAngle: 1.57),
      DoorArc(hinge: Offset(720, 330), radius: 44, startAngle: -1.57, sweepAngle: 1.57),
    ],
    recommendedSpots: [
      RecommendedSensorSpot(
        id: 'rec-sf-tank',
        label: 'Overhead Tank Overflow',
        room: 'Overhead Water Tank',
        position: Offset(205, 188),
      ),
      RecommendedSensorSpot(
        id: 'rec-sf-bath',
        label: 'Top Bath Pipe Joint',
        room: 'Top Bathroom',
        position: Offset(545, 196),
      ),
      RecommendedSensorSpot(
        id: 'rec-sf-solar',
        label: 'Solar Heater Manifold',
        room: 'Open Sky Terrace',
        position: Offset(760, 420),
      ),
    ],
  );

  static Map<FloorId, List<PlacedSensor>> defaultPlacedSensors() {
    final now = DateTime.now();
    return {
      FloorId.ground: [
        PlacedSensor(
          id: 'bp-gf-1',
          name: 'Main Valve Probe',
          room: 'Utility & Main Valve',
          floor: FloorId.ground,
          position: const Offset(190, 178),
          type: BlueprintSensorType.flowMeter,
          moisturePercent: 12,
          flowRateLpm: 4.2,
          pressurePsi: 58,
          batteryPercent: 100,
          signalDbm: -46,
          lastActivity: now.subtract(const Duration(seconds: 12)),
        ),
        PlacedSensor(
          id: 'bp-gf-2',
          name: 'Kitchen Sink Probe',
          room: 'Kitchen',
          floor: FloorId.ground,
          position: const Offset(862, 220),
          type: BlueprintSensorType.leakProbe,
          moisturePercent: 18,
          batteryPercent: 86,
          signalDbm: -54,
          lastActivity: now.subtract(const Duration(seconds: 35)),
        ),
        PlacedSensor(
          id: 'bp-gf-3',
          name: 'Ground Bath Sensor',
          room: 'Main Bathroom',
          floor: FloorId.ground,
          position: const Offset(530, 196),
          type: BlueprintSensorType.ropeSensor,
          status: PlacedSensorStatus.warning,
          moisturePercent: 48,
          flowRateLpm: 0.4,
          batteryPercent: 62,
          signalDbm: -61,
          lastActivity: now.subtract(const Duration(minutes: 4)),
        ),
      ],
      FloorId.first: [
        PlacedSensor(
          id: 'bp-ff-1',
          name: 'Master Bath Probe',
          room: 'Master Bathroom',
          floor: FloorId.first,
          position: const Offset(530, 200),
          type: BlueprintSensorType.leakProbe,
          moisturePercent: 15,
          batteryPercent: 91,
          signalDbm: -58,
          lastActivity: now.subtract(const Duration(minutes: 2)),
        ),
        PlacedSensor(
          id: 'bp-ff-2',
          name: 'Guest Bath Sensor',
          room: 'Guest Bathroom',
          floor: FloorId.first,
          position: const Offset(812, 198),
          type: BlueprintSensorType.humidity,
          connectionStatus: ConnectionStatus.reconnecting,
          moisturePercent: 19,
          batteryPercent: 88,
          signalDbm: -79,
          lastActivity: now.subtract(const Duration(minutes: 16)),
        ),
      ],
      FloorId.second: [
        PlacedSensor(
          id: 'bp-sf-1',
          name: 'Tank Overflow Probe',
          room: 'Overhead Water Tank',
          floor: FloorId.second,
          position: const Offset(205, 188),
          type: BlueprintSensorType.pressureNode,
          moisturePercent: 14,
          pressurePsi: 61,
          batteryPercent: 95,
          signalDbm: -52,
          lastActivity: now.subtract(const Duration(minutes: 1)),
        ),
      ],
    };
  }
}
