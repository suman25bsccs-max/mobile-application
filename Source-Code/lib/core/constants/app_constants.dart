class AppConstants {
  AppConstants._();

  static const String appName = 'LeakAlert';
  static const String appTagline = 'Smart Home Water Protection';
  static const String packageId = 'com.leakalert.app';
  static const String appVersion = '1.0.0';

  // Responsive layout breakpoints (logical pixels)
  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 900;
  static const double maxContentWidth = 1200;

  // Sensor safety thresholds
  static const double criticalMoistureThreshold = 65;
  static const double warningHumidityThreshold = 75;
  static const double maxSafePressurePsi = 85;
  static const double minSafePressurePsi = 25;
  static const int lowBatteryThreshold = 20;

  // Default MQTT broker settings
  static const String defaultBrokerHost = 'mqtt.leakalert.local';
  static const int defaultBrokerPort = 8883;
}
