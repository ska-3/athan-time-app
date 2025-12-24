class NotificationConstants {
  // IDs des canaux de notification
  static const String prayerChannelId = 'prayer_notifications';
  static const String prayerChannelName = 'Horaires de prière';
  static const String prayerChannelDescription = 'Notifications pour les horaires de prière';

  static const String reminderChannelId = 'reminder_notifications';
  static const String reminderChannelName = 'Rappels';
  static const String reminderChannelDescription = 'Rappels avant les prières';

  // IDs des notifications (un par prière)
  static const int fajrNotificationId = 1;
  static const int sunriseNotificationId = 2;
  static const int dhuhrNotificationId = 3;
  static const int asrNotificationId = 4;
  static const int maghribNotificationId = 5;
  static const int ishaNotificationId = 6;

  // IDs des rappels (décalés de 100)
  static const int fajrReminderNotificationId = 101;
  static const int dhuhrReminderNotificationId = 103;
  static const int asrReminderNotificationId = 104;
  static const int maghribReminderNotificationId = 105;
  static const int ishaReminderNotificationId = 106;

  // Obtenir l'ID selon le nom de la prière
  static int getNotificationId(String prayerName) {
    switch (prayerName.toLowerCase()) {
      case 'fajr':
        return fajrNotificationId;
      case 'sunrise':
        return sunriseNotificationId;
      case 'dhuhr':
        return dhuhrNotificationId;
      case 'asr':
        return asrNotificationId;
      case 'maghrib':
        return maghribNotificationId;
      case 'isha':
        return ishaNotificationId;
      default:
        return 0;
    }
  }

  static int getReminderNotificationId(String prayerName) {
    switch (prayerName.toLowerCase()) {
      case 'fajr':
        return fajrReminderNotificationId;
      case 'dhuhr':
        return dhuhrReminderNotificationId;
      case 'asr':
        return asrReminderNotificationId;
      case 'maghrib':
        return maghribReminderNotificationId;
      case 'isha':
        return ishaReminderNotificationId;
      default:
        return 0;
    }
  }
}