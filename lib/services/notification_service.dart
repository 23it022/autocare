/// Notification service stub for web platform.
/// On web, browser notifications would be used.
/// This provides an interface for scheduling reminders.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// Initialize notification service
  Future<void> init() async {
    // On web, we could use the Notification API
    // For this app, reminders are shown in-app on the dashboard
  }

  /// Schedule a notification (stub for web)
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // In a native app, this would use flutter_local_notifications
    // For web, reminders are displayed in the dashboard
    // ignore: avoid_print - debug only
  }

  /// Cancel a scheduled notification
  Future<void> cancelNotification(int id) async {
    // Stub for web platform
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    // Stub for web platform
  }
}
