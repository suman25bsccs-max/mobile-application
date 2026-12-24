import '../core/constants/app_constants.dart';

enum LeakSensitivity { low, balanced, high }

class AppSettings {
  const AppSettings({
    this.ownerName = 'Homeowner',
    this.homeName = 'Maple Residence',
    this.pushNotifications = true,
    this.criticalAlarmSound = true,
    this.awayMode = false,
    this.emailDigest = true,
    this.darkMode = false,
    this.sensitivity = LeakSensitivity.balanced,
    this.brokerHost = AppConstants.defaultBrokerHost,
    this.brokerPort = AppConstants.defaultBrokerPort,
  });

  final String ownerName;
  final String homeName;
  final bool pushNotifications;
  final bool criticalAlarmSound;
  final bool awayMode;
  final bool emailDigest;
  final bool darkMode;
  final LeakSensitivity sensitivity;
  final String brokerHost;
  final int brokerPort;

  String get sensitivityLabel {
    switch (sensitivity) {
      case LeakSensitivity.low:
        return 'Low';
      case LeakSensitivity.balanced:
        return 'Balanced';
      case LeakSensitivity.high:
        return 'High';
    }
  }

  AppSettings copyWith({
    String? ownerName,
    String? homeName,
    bool? pushNotifications,
    bool? criticalAlarmSound,
    bool? awayMode,
    bool? emailDigest,
    bool? darkMode,
    LeakSensitivity? sensitivity,
    String? brokerHost,
    int? brokerPort,
  }) {
    return AppSettings(
      ownerName: ownerName ?? this.ownerName,
      homeName: homeName ?? this.homeName,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      criticalAlarmSound: criticalAlarmSound ?? this.criticalAlarmSound,
      awayMode: awayMode ?? this.awayMode,
      emailDigest: emailDigest ?? this.emailDigest,
      darkMode: darkMode ?? this.darkMode,
      sensitivity: sensitivity ?? this.sensitivity,
      brokerHost: brokerHost ?? this.brokerHost,
      brokerPort: brokerPort ?? this.brokerPort,
    );
  }

  Map<String, dynamic> toJson() => {
        'ownerName': ownerName,
        'homeName': homeName,
        'pushNotifications': pushNotifications,
        'criticalAlarmSound': criticalAlarmSound,
        'awayMode': awayMode,
        'emailDigest': emailDigest,
        'darkMode': darkMode,
        'sensitivity': sensitivity.name,
        'brokerHost': brokerHost,
        'brokerPort': brokerPort,
      };
}
