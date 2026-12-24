enum ValvePosition { open, closed, moving, fault }

enum ValveTrigger { user, autoShutoff, schedule, sensorFault }

class ValveState {
  const ValveState({
    required this.id,
    required this.name,
    required this.position,
    required this.autoShutoffEnabled,
    required this.shutoffThresholdLpm,
    required this.shutoffDelaySeconds,
    required this.lastChanged,
    required this.lastChangedBy,
    this.floorLabel = 'Second Floor (Top)',
    this.connected = true,
    this.verifiedClosed = false,
    this.faultMessage,
    this.triggeredBySensor,
  });

  final String id;
  final String name;
  final String floorLabel;
  final ValvePosition position;
  final bool autoShutoffEnabled;
  final double shutoffThresholdLpm;
  final int shutoffDelaySeconds;
  final DateTime lastChanged;
  final String lastChangedBy;
  final bool connected;
  final bool verifiedClosed;
  final String? faultMessage;
  final String? triggeredBySensor;

  bool get isOpen => position == ValvePosition.open;
  bool get isClosed => position == ValvePosition.closed;
  bool get hasFault => position == ValvePosition.fault || !connected;

  String get positionLabel {
    switch (position) {
      case ValvePosition.open:
        return 'Open';
      case ValvePosition.closed:
        return verifiedClosed ? 'Closed (Verified)' : 'Closed';
      case ValvePosition.moving:
        return 'Verifying...';
      case ValvePosition.fault:
        return 'Fault / Unresponsive';
    }
  }

  ValveState copyWith({
    String? name,
    String? floorLabel,
    ValvePosition? position,
    bool? autoShutoffEnabled,
    double? shutoffThresholdLpm,
    int? shutoffDelaySeconds,
    DateTime? lastChanged,
    String? lastChangedBy,
    bool? connected,
    bool? verifiedClosed,
    String? faultMessage,
    bool clearFault = false,
    String? triggeredBySensor,
    bool clearTriggeredBy = false,
  }) {
    return ValveState(
      id: id,
      name: name ?? this.name,
      floorLabel: floorLabel ?? this.floorLabel,
      position: position ?? this.position,
      autoShutoffEnabled: autoShutoffEnabled ?? this.autoShutoffEnabled,
      shutoffThresholdLpm: shutoffThresholdLpm ?? this.shutoffThresholdLpm,
      shutoffDelaySeconds: shutoffDelaySeconds ?? this.shutoffDelaySeconds,
      lastChanged: lastChanged ?? this.lastChanged,
      lastChangedBy: lastChangedBy ?? this.lastChangedBy,
      connected: connected ?? this.connected,
      verifiedClosed: verifiedClosed ?? this.verifiedClosed,
      faultMessage: clearFault ? null : (faultMessage ?? this.faultMessage),
      triggeredBySensor: clearTriggeredBy
          ? null
          : (triggeredBySensor ?? this.triggeredBySensor),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'floorLabel': floorLabel,
        'position': position.name,
        'autoShutoffEnabled': autoShutoffEnabled,
        'shutoffThresholdLpm': shutoffThresholdLpm,
        'shutoffDelaySeconds': shutoffDelaySeconds,
        'lastChanged': lastChanged.toIso8601String(),
        'lastChangedBy': lastChangedBy,
        'connected': connected,
        'verifiedClosed': verifiedClosed,
        'faultMessage': faultMessage,
        'triggeredBySensor': triggeredBySensor,
      };
}

class ValveEvent {
  const ValveEvent({
    required this.id,
    required this.action,
    required this.reason,
    required this.triggeredBy,
    required this.timestamp,
  });

  final String id;
  final String action;
  final String reason;
  final ValveTrigger triggeredBy;
  final DateTime timestamp;

  String get triggerLabel {
    switch (triggeredBy) {
      case ValveTrigger.user:
        return 'Manual';
      case ValveTrigger.autoShutoff:
        return 'Auto-Shutoff';
      case ValveTrigger.schedule:
        return 'Schedule';
      case ValveTrigger.sensorFault:
        return 'Valve Fault';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'reason': reason,
        'triggeredBy': triggeredBy.name,
        'timestamp': timestamp.toIso8601String(),
      };
}
