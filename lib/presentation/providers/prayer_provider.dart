import 'package:flutter/foundation.dart';
import '../../data/models/prayer_times.dart';
import '../../data/models/location.dart';
import '../../data/services/api_service.dart';

class PrayerProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  PrayerTimes? _prayerTimes;
  Prayer? _nextPrayer;
  Duration? _timeUntilNextPrayer;
  bool _isLoading = false;
  String? _error;

  PrayerTimes? get prayerTimes => _prayerTimes;
  Prayer? get nextPrayer => _nextPrayer;
  Duration? get timeUntilNextPrayer => _timeUntilNextPrayer;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPrayerTimes(UserLocation location, {int method = 2}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _prayerTimes = await _apiService.getTodayPrayerTimes(
        latitude: location.latitude,
        longitude: location.longitude,
        method: method,
      );

      _calculateNextPrayer();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateNextPrayer() {
    if (_prayerTimes == null) return;

    final now = DateTime.now();
    final prayers = _prayerTimes!.getAllPrayers();

    for (var prayer in prayers) {
      final prayerTime = _parseTime(prayer.time, now);

      if (prayerTime.isAfter(now) && prayer.name.toLowerCase() != 'sunrise') {
        _nextPrayer = prayer;
        _timeUntilNextPrayer = prayerTime.difference(now);
        return;
      }
    }

    _nextPrayer = prayers.first;
    final tomorrowFajr = _parseTime(prayers.first.time, now).add(const Duration(days: 1));
    _timeUntilNextPrayer = tomorrowFajr.difference(now);
  }

  void updateCountdown() {
    if (_timeUntilNextPrayer != null && _timeUntilNextPrayer!.inSeconds > 0) {
      _timeUntilNextPrayer = _timeUntilNextPrayer! - const Duration(seconds: 1);

      if (_timeUntilNextPrayer!.inSeconds <= 0) {
        _calculateNextPrayer();
      }

      notifyListeners();
    }
  }

  DateTime _parseTime(String time, DateTime date) {
    final parts = time.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}