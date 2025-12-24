import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/app_settings.dart';

class SettingsProvider with ChangeNotifier {
  AppSettings _settings = AppSettings();

  AppSettings get settings => _settings;

  Future<void> initialize() async {
    await _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString('app_settings');

    if (settingsJson != null) {
      _settings = AppSettings.fromJson(jsonDecode(settingsJson));
      notifyListeners();
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_settings', jsonEncode(_settings.toJson()));
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setCalculationMethod(int method) async {
    _settings = _settings.copyWith(calculationMethod: method);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    _settings = _settings.copyWith(language: language);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> toggle24HourFormat(bool value) async {
    _settings = _settings.copyWith(use24HourFormat: value);
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setNotificationAdvance(int minutes) async {
    _settings = _settings.copyWith(notificationAdvanceMinutes: minutes);
    await _saveSettings();
    notifyListeners();
  }
}
