enum AlertSeverity { critical, warning, info }

class LeakAlert {
  const LeakAlert({
    required this.id,
    required this.sensorId,
    required this.sensorName,
    required this.room,
    required this.severity,
    required this.title,
    required this.message,
    required this.timestamp,
    this.floorLabel = 'Ground Floor',
    this.acknowledged = false,
    this.resolved = false,
  });

  final String id;
  final String sensorId;
  final String sensorName;
  final String floorLabel;
  final String room;
  final AlertSeverity severity;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool acknowledged;
  final bool resolved;

  String get severityLabel {
    switch (severity) {
      case AlertSeverity.critical:
        return 'Critical';
      case AlertSeverity.warning:
        return 'Warning';
      case AlertSeverity.info:
        return 'Info';
    }
  }

  String get statusLabel {
    if (resolved) return 'Resolved';
    if (acknowledged) return 'Acknowledged';
    return 'Active';
  }

  LeakAlert copyWith({
    bool? acknowledged,
    bool? resolved,
  }) {
    return LeakAlert(
      id: id,
      sensorId: sensorId,
      sensorName: sensorName,
      floorLabel: floorLabel,
      room: room,
      severity: severity,
      title: title,
      message: message,
      timestamp: timestamp,
      acknowledged: acknowledged ?? this.acknowledged,
      resolved: resolved ?? this.resolved,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sensorId': sensorId,
        'sensorName': sensorName,
        'floorLabel': floorLabel,
        'room': room,
        'severity': severity.name,
        'title': title,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'acknowledged': acknowledged,
        'resolved': resolved,
      };
}
