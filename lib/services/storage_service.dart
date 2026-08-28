import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dhikr.dart';

class StorageService {
  static const String _dhikrListKey = 'dhikr_list';
  static const String _activeDhikrIdKey = 'active_dhikr_id';
  static const String _isDarkModeKey = 'is_dark_mode';
  static const String _localeKey = 'locale';
  static const String _isSoundEnabledKey = 'is_sound_enabled';
  static const String _soundVolumeKey = 'sound_volume';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // Dhikr list
  List<Dhikr> loadDhikrList() {
    final String? jsonString = _prefs.getString(_dhikrListKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => Dhikr.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveDhikrList(List<Dhikr> list) async {
    final String jsonString = jsonEncode(list.map((e) => e.toJson()).toList());
    await _prefs.setString(_dhikrListKey, jsonString);
  }

  // Active dhikr id
  String? loadActiveDhikrId() {
    return _prefs.getString(_activeDhikrIdKey);
  }

  Future<void> saveActiveDhikrId(String id) async {
    await _prefs.setString(_activeDhikrIdKey, id);
  }

  // Dark mode
  bool loadIsDarkMode() {
    return _prefs.getBool(_isDarkModeKey) ?? false;
  }

  Future<void> saveIsDarkMode(bool value) async {
    await _prefs.setBool(_isDarkModeKey, value);
  }

  // Locale
  String loadLocale() {
    return _prefs.getString(_localeKey) ?? 'tr';
  }

  Future<void> saveLocale(String locale) async {
    await _prefs.setString(_localeKey, locale);
  }

  // Sound settings
  bool loadIsSoundEnabled() {
    return _prefs.getBool(_isSoundEnabledKey) ?? true;
  }

  Future<void> saveIsSoundEnabled(bool value) async {
    await _prefs.setBool(_isSoundEnabledKey, value);
  }

  // Sound volume (0.2: Çok Kısık, 0.5: Kısık, 1.0: Normal)
  double loadSoundVolume() {
    return _prefs.getDouble(_soundVolumeKey) ?? 1.0;
  }

  Future<void> saveSoundVolume(double value) async {
    await _prefs.setDouble(_soundVolumeKey, value);
  }
}
