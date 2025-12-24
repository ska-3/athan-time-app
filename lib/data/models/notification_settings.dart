class NotificationSettings {
  final bool notificationsEnabled;
  final bool fajrEnabled;
  final bool dhuhrEnabled;
  final bool asrEnabled;
  final bool maghribEnabled;
  final bool ishaEnabled;
  final bool reminderEnabled;
  final int reminderMinutes;
  final int advanceMinutes;
  final String soundName;

  NotificationSettings({
    this.notificationsEnabled = true,
    this.fajrEnabled = true,
    this.dhuhrEnabled = true,
    this.asrEnabled = true,
    this.maghribEnabled = true,
    this.ishaEnabled = true,
    this.reminderEnabled = true,
    this.reminderMinutes = 10,
    this.advanceMinutes = 10,
    this.soundName = 'default',
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      fajrEnabled: json['fajrEnabled'] ?? true,
      dhuhrEnabled: json['dhuhrEnabled'] ?? true,
      asrEnabled: json['asrEnabled'] ?? true,
      maghribEnabled: json['maghribEnabled'] ?? true,
      ishaEnabled: json['ishaEnabled'] ?? true,
      reminderEnabled: json['reminderEnabled'] ?? true,
      reminderMinutes: json['reminderMinutes'] ?? 10,
      advanceMinutes: json['advanceMinutes'] ?? 10,
      soundName: json['soundName'] ?? 'default',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'fajrEnabled': fajrEnabled,
      'dhuhrEnabled': dhuhrEnabled,
      'asrEnabled': asrEnabled,
      'maghribEnabled': maghribEnabled,
      'ishaEnabled': ishaEnabled,
      'reminderEnabled': reminderEnabled,
      'reminderMinutes': reminderMinutes,
      'advanceMinutes': advanceMinutes,
      'soundName': soundName,
    };
  }

  NotificationSettings copyWith({
    bool? notificationsEnabled,
    bool? fajrEnabled,
    bool? dhuhrEnabled,
    bool? asrEnabled,
    bool? maghribEnabled,
    bool? ishaEnabled,
    bool? reminderEnabled,
    int? reminderMinutes,
    int? advanceMinutes,
    String? soundName,
  }) {
    return NotificationSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      fajrEnabled: fajrEnabled ?? this.fajrEnabled,
      dhuhrEnabled: dhuhrEnabled ?? this.dhuhrEnabled,
      asrEnabled: asrEnabled ?? this.asrEnabled,
      maghribEnabled: maghribEnabled ?? this.maghribEnabled,
      ishaEnabled: ishaEnabled ?? this.ishaEnabled,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      advanceMinutes: advanceMinutes ?? this.advanceMinutes,
      soundName: soundName ?? this.soundName,
    );
  }
}