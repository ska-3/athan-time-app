class AppSettings {
  final int calculationMethod; //declarer calculation method
  final String language; //declarer
  final bool use24HourFormat;
  final int notificationAdvanceMinutes;

  AppSettings({
    this.calculationMethod = 2, /// methode de calcul isna par défaut
    this.language = 'fr',
    this.use24HourFormat = true,
    this.notificationAdvanceMinutes = 10,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      calculationMethod: json['calculationMethod'] ?? 2,
      language: json['language'] ?? 'fr',
      use24HourFormat: json['use24HourFormat'] ?? true,
      notificationAdvanceMinutes: json['notificationAdvanceMinutes'] ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calculationMethod': calculationMethod,
      'language': language,
      'use24HourFormat': use24HourFormat,
      'notificationAdvanceMinutes': notificationAdvanceMinutes,
    };
  }

  AppSettings copyWith({
    int? calculationMethod,
    String? language,
    bool? use24HourFormat,
    int? notificationAdvanceMinutes,
  }) {
    return AppSettings(
      calculationMethod: calculationMethod ?? this.calculationMethod,
      language: language ?? this.language,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      notificationAdvanceMinutes: notificationAdvanceMinutes ?? this.notificationAdvanceMinutes,
    );
  }

  String getMethodName() {
    switch (calculationMethod) {
      case 2:
        return 'ISNA';
      case 3:
        return 'Muslim World League';
      case 4:
        return 'Umm al-Qura';
      case 5:
        return 'Egyptian';
      case 12:
        return 'UOIF';
      case 13:
        return 'Diyanet';
      default:
        return 'ISNA';
    }
  }
}