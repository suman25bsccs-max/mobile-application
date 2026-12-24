import '../models/leak_alert.dart';

/// Handles alert routing and local/push notification formatting.
/// In production this wires directly into Firebase Cloud Messaging (FCM)
/// and platform local notification channels.
class NotificationService {
  final List<String> _dispatchLog = [];

  List<String> get dispatchLog => List.unmodifiable(_dispatchLog);

  String dispatch(LeakAlert alert, {required bool pushEnabled}) {
    final channel = alert.severity == AlertSeverity.critical
        ? 'CRITICAL_ALARM'
        : 'STANDARD_ALERT';
    final status = pushEnabled ? 'sent' : 'muted_in_app_only';
    final entry = '[$channel][$status] ${alert.title} (${alert.room})';
    _dispatchLog.insert(0, entry);
    return entry;
  }
}
