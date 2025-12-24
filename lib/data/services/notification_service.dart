import '../models/prayer_times.dart';
import '../models/notification_settings.dart';

/// Service de notifications désactivé
/// Les notifications ne sont pas disponibles dans cette version
class NotificationService {

  Future<void> initialize() async {
    // Désactivé - pas de notifications
    return;
  }

  Future<void> requestPermissions() async {
    // Désactivé - pas de notifications
    return;
  }

  Future<void> scheduleAllPrayerNotifications(
      PrayerTimes prayerTimes,
      NotificationSettings settings,
      ) async {
    // Désactivé - pas de notifications
    return;
  }

  Future<void> cancelAllNotifications() async {
    // Désactivé - pas de notifications
    return;
  }

  Future<void> cancelNotification(int id) async {
    // Désactivé - pas de notifications
    return;
  }
}