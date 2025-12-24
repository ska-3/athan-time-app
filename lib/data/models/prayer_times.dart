class PrayerTimes {
  final DateTime date;
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;

  PrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  factory PrayerTimes.fromJson(Map<String, dynamic> json) {
    // ✅ CORRECTION: Parser la date au format DD-MM-YYYY
    String dateStr = json['date']['gregorian']['date'];
    DateTime parsedDate;

    try {
      // Si la date est au format "DD-MM-YYYY"
      if (dateStr.contains('-')) {
        final parts = dateStr.split('-');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          parsedDate = DateTime(year, month, day);
        } else {
          // Format ISO standard
          parsedDate = DateTime.parse(dateStr);
        }
      } else {
        // Format ISO standard
        parsedDate = DateTime.parse(dateStr);
      }
    } catch (e) {
      // En cas d'erreur, utiliser la date actuelle
      parsedDate = DateTime.now();
      print('⚠️ Erreur parsing date: $e, utilisation de la date actuelle');
    }

    return PrayerTimes(
      date: parsedDate,
      fajr: json['timings']['Fajr'].split(' ')[0],
      sunrise: json['timings']['Sunrise'].split(' ')[0],
      dhuhr: json['timings']['Dhuhr'].split(' ')[0],
      asr: json['timings']['Asr'].split(' ')[0],
      maghrib: json['timings']['Maghrib'].split(' ')[0],
      isha: json['timings']['Isha'].split(' ')[0],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'fajr': fajr,
      'sunrise': sunrise,
      'dhuhr': dhuhr,
      'asr': asr,
      'maghrib': maghrib,
      'isha': isha,
    };
  }

  List<Prayer> getAllPrayers() {
    return [
      Prayer(name: 'Fajr', time: fajr),
      Prayer(name: 'Sunrise', time: sunrise),
      Prayer(name: 'Dhuhr', time: dhuhr),
      Prayer(name: 'Asr', time: asr),
      Prayer(name: 'Maghrib', time: maghrib),
      Prayer(name: 'Isha', time: isha),
    ];
  }
}

class Prayer {
  final String name;
  final String time;

  Prayer({
    required this.name,
    required this.time,
  });
}