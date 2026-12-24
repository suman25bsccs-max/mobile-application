enum TankStatus { optimal, moderate, low, criticalEmpty, overflowRisk }

class WaterTankState {
  const WaterTankState({
    this.id = 'tank-main-top',
    this.name = 'Main Overhead Tank',
    this.floorLabel = 'Second Floor (Top)',
    this.capacityLiters = 2000,
    this.currentLiters = 1520,
    this.lowThresholdPercent = 25,
    this.overflowThresholdPercent = 95,
    this.sensorConnected = true,
    this.lastUpdated,
  });

  final String id;
  final String name;
  final String floorLabel;
  final double capacityLiters;
  final double currentLiters;
  final int lowThresholdPercent;
  final int overflowThresholdPercent;
  final bool sensorConnected;
  final DateTime? lastUpdated;

  double get percentage => capacityLiters <= 0
      ? 0.0
      : (currentLiters / capacityLiters * 100).clamp(0.0, 100.0).toDouble();

  double get estimatedHoursRemaining =>
      (currentLiters / 18.0).clamp(0.0, 999.0).toDouble(); // ~18 L/hr avg household use

  String get mqttTopic => 'leakalert/v1/home-01/tank/$id/level';

  TankStatus get status {
    final pct = percentage;
    if (pct >= overflowThresholdPercent) return TankStatus.overflowRisk;
    if (pct >= 60) return TankStatus.optimal;
    if (pct >= lowThresholdPercent) return TankStatus.moderate;
    if (pct >= 10) return TankStatus.low;
    return TankStatus.criticalEmpty;
  }

  String get statusLabel {
    switch (status) {
      case TankStatus.optimal:
        return 'Optimal';
      case TankStatus.moderate:
        return 'Moderate';
      case TankStatus.low:
        return 'Low Level';
      case TankStatus.criticalEmpty:
        return 'Critical Empty';
      case TankStatus.overflowRisk:
        return 'Overflow Risk';
    }
  }

  WaterTankState copyWith({
    double? capacityLiters,
    double? currentLiters,
    int? lowThresholdPercent,
    int? overflowThresholdPercent,
    bool? sensorConnected,
    DateTime? lastUpdated,
  }) {
    return WaterTankState(
      id: id,
      name: name,
      floorLabel: floorLabel,
      capacityLiters: capacityLiters ?? this.capacityLiters,
      currentLiters: currentLiters ?? this.currentLiters,
      lowThresholdPercent: lowThresholdPercent ?? this.lowThresholdPercent,
      overflowThresholdPercent:
          overflowThresholdPercent ?? this.overflowThresholdPercent,
      sensorConnected: sensorConnected ?? this.sensorConnected,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'floorLabel': floorLabel,
        'capacityLiters': capacityLiters,
        'currentLiters': currentLiters,
        'lowThresholdPercent': lowThresholdPercent,
        'overflowThresholdPercent': overflowThresholdPercent,
        'sensorConnected': sensorConnected,
        'lastUpdated': lastUpdated?.toIso8601String(),
      };
}
