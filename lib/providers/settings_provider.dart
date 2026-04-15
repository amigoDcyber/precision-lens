import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  bool _vibrateOnScan = true;
  bool _soundOnScan = false;
  bool _isLoaded = false;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get vibrateOnScan => _vibrateOnScan;
  bool get soundOnScan => _soundOnScan;
  bool get isLoaded => _isLoaded;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode =
        (prefs.getBool('dark_mode') ?? true) ? ThemeMode.dark : ThemeMode.light;
    _vibrateOnScan = prefs.getBool('vibrate_on_scan') ?? true;
    _soundOnScan = prefs.getBool('sound_on_scan') ?? false;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _themeMode = value ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }

  Future<void> setVibrateOnScan(bool value) async {
    _vibrateOnScan = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibrate_on_scan', value);
  }

  Future<void> setSoundOnScan(bool value) async {
    _soundOnScan = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_on_scan', value);
  }
}
