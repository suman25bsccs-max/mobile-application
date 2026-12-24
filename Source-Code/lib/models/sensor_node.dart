enum SensorType { leakProbe, flowMeter, pressure, humidity }

enum SensorStatus { normal, warning, leak, offline }

class SensorNode {
  const SensorNode({
    required this.id,
    required this.name,
    required this.room,
    required this.type,
    required this.status,
    required this.flowRateLpm,
    required this.pressurePsi,
    required this.moisturePercent,
    required this.batteryPercent,
    required this.signalDbm,
    required this.lastSeen,
  });

  final String id;
  final String name;
  final String room;
  final SensorType type;
  final SensorStatus status;
  final double flowRateLpm;
  final double pressurePsi;
  final double moisturePercent;
  final int batteryPercent;
  final int signalDbm;
  final DateTime lastSeen;

  String get typeLabel {
    switch (type) {
      case SensorType.leakProbe:
        return 'Leak Probe';
      case SensorType.flowMeter:
        return 'Flow Meter';
      case SensorType.pressure:
        return 'Pressure Sensor';
      case SensorType.humidity:
        return 'Humidity Sensor';
    }
  }

  String get statusLabel {
    switch (status) {
      case SensorStatus.normal:
        return 'Normal';
      case SensorStatus.warning:
        return 'Warning';
      case SensorStatus.leak:
        return 'Leak Detected';
      case SensorStatus.offline:
        return 'Offline';
    }
  }

  SensorNode copyWith({
    SensorStatus? status,
    double? flowRateLpm,
    double? pressurePsi,
    double? moisturePercent,
    int? batteryPercent,
    int? signalDbm,
    DateTime? lastSeen,
  }) {
    return SensorNode(
      id: id,
      name: name,
      room: room,
      type: type,
      status: status ?? this.status,
      flowRateLpm: flowRateLpm ?? this.flowRateLpm,
      pressurePsi: pressurePsi ?? this.pressurePsi,
      moisturePercent: moisturePercent ?? this.moisturePercent,
      batteryPercent: batteryPercent ?? this.batteryPercent,
      signalDbm: signalDbm ?? this.signalDbm,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'room': room,
      'type': type.name,
      'status': status.name,
      'flowRateLpm': flowRateLpm,
      'pressurePsi': pressurePsi,
      'moisturePercent': moisturePercent,
      'batteryPercent': batteryPercent,
      'signalDbm': signalDbm,
      'lastSeen': lastSeen.toIso8601String(),
    };
  }
}
