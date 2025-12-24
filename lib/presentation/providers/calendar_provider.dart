import 'package:flutter/foundation.dart';
import '../../data/models/prayer_times.dart';
import '../../data/services/api_service.dart';
import '../../data/models/location.dart';

class CalendarProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  Map<DateTime, PrayerTimes> _monthlyPrayers = {};
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  bool _isLoading = false;
  String? _error;

  Map<DateTime, PrayerTimes> get monthlyPrayers => _monthlyPrayers;
  DateTime get focusedDay => _focusedDay;
  DateTime get selectedDay => _selectedDay;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMonthlyCalendar(UserLocation location, DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prayers = await _apiService.getMonthlyCalendar(
        latitude: location.latitude,
        longitude: location.longitude,
        month: date.month,
        year: date.year,
      );

      _monthlyPrayers = {};
      for (var prayer in prayers) {
        _monthlyPrayers[prayer.date] = prayer;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Erreur lors du chargement du calendrier: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectDay(DateTime day) {
    _selectedDay = day;
    notifyListeners();
  }

  void changeFocusedDay(DateTime day) {
    _focusedDay = day;
    notifyListeners();
  }

  PrayerTimes? getPrayerTimesForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _monthlyPrayers[normalizedDay];
  }

  // Conversion Grégorien vers Hijri (calcul approximatif)
  String getHijriDate(DateTime date) {
    // Calcul simplifié de la date Hijri
    // Époque Hijri: 16 juillet 622 (jour julien 1948440)
    final julianDay = _toJulianDay(date);
    final hijriDay = julianDay - 1948440;

    // Une année hijri fait environ 354.36 jours
    final hijriYear = 1 + (hijriDay / 354.36).floor();
    final dayInYear = hijriDay % 354.36;
    final hijriMonth = 1 + (dayInYear / 29.53).floor();
    final hijriDayOfMonth = 1 + (dayInYear % 29.53).floor();

    return '$hijriDayOfMonth ${_getHijriMonthName(hijriMonth)} $hijriYear H';
  }

  // Convertir une date grégorienne en jour julien
  int _toJulianDay(DateTime date) {
    int a = (14 - date.month) ~/ 12;
    int y = date.year + 4800 - a;
    int m = date.month + 12 * a - 3;

    return date.day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  String _getHijriMonthName(int month) {
    const months = [
      'Mouharram', 'Safar', 'Rabia al awal', 'Rabia ath-thani',
      'Joumada al oula', 'Joumada ath-thania', 'Rajab', 'Chaabane',
      'Ramadan', 'Chawwal', 'Dhou al qi\'da', 'Dhou al-hijja'
    ];

    // S'assurer que le mois est entre 1 et 12
    final validMonth = ((month - 1) % 12).clamp(0, 11);
    return months[validMonth];
  }
}