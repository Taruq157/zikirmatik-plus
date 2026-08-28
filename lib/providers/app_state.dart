import 'package:flutter/material.dart';
import '../models/dhikr.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage;

  List<Dhikr> _dhikrList = [];
  String? _activeDhikrId;
  bool _isDarkMode = false;
  String _locale = 'tr';
  bool _isSoundEnabled = true;
  double _soundVolume = 1.0; // 0.2, 0.5, 1.0

  AppState(this._storage) {
    _loadState();
  }

  // Getters
  List<Dhikr> get dhikrList => _dhikrList;
  bool get isDarkMode => _isDarkMode;
  String get locale => _locale;
  bool get isSoundEnabled => _isSoundEnabled;
  double get soundVolume => _soundVolume;

  Dhikr? get activeDhikr {
    if (_activeDhikrId == null && _dhikrList.isNotEmpty) {
      _activeDhikrId = _dhikrList.first.id;
    }
    try {
      return _dhikrList.firstWhere((d) => d.id == _activeDhikrId);
    } catch (_) {
      if (_dhikrList.isNotEmpty) {
        _activeDhikrId = _dhikrList.first.id;
        return _dhikrList.first;
      }
      return null;
    }
  }

  ThemeData get currentTheme =>
      _isDarkMode ? AppTheme.darkTheme() : AppTheme.lightTheme();

  // Load initial state
  void _loadState() {
    _dhikrList = _storage.loadDhikrList();
    _activeDhikrId = _storage.loadActiveDhikrId();
    _isDarkMode = _storage.loadIsDarkMode();
    _locale = _storage.loadLocale();
    _isSoundEnabled = _storage.loadIsSoundEnabled();
    _soundVolume = _storage.loadSoundVolume();

    // SoundService'i ayarlarla senkronize et
    SoundService().init(enabled: _isSoundEnabled, vol: _soundVolume);

    // Create default dhikr if list is empty
    if (_dhikrList.isEmpty) {
      _dhikrList.add(Dhikr(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: 'Sübhanallah',
        target: 33,
        colorValue: AppTheme.dhikrColors[0].toARGB32(),
        style: 2,
      ));
      _storage.saveDhikrList(_dhikrList);
    }

    notifyListeners();
  }

  // Counter operations
  void incrementCounter() {
    final dhikr = activeDhikr;
    if (dhikr == null) return;
    dhikr.count++;

    // Hedefe tam ulaşıldığında zafer sesi çal!
    if (dhikr.target > 0 && dhikr.count == dhikr.target) {
      SoundService().playCompletionSound();
    }

    _storage.saveDhikrList(_dhikrList);
    notifyListeners();
  }

  void resetCounter() {
    final dhikr = activeDhikr;
    if (dhikr == null) return;
    dhikr.count = 0;
    _storage.saveDhikrList(_dhikrList);
    notifyListeners();
  }

  // Dhikr CRUD
  void addDhikr(Dhikr dhikr) {
    _dhikrList.add(dhikr);
    _activeDhikrId = dhikr.id;
    _storage.saveDhikrList(_dhikrList);
    _storage.saveActiveDhikrId(dhikr.id);
    notifyListeners();
  }

  void updateDhikr(Dhikr updated) {
    final index = _dhikrList.indexWhere((d) => d.id == updated.id);
    if (index != -1) {
      _dhikrList[index] = updated;
      _storage.saveDhikrList(_dhikrList);
      notifyListeners();
    }
  }

  void updateActiveDhikrStyle(int newStyle) {
    final dhikr = activeDhikr;
    if (dhikr == null) return;
    dhikr.style = newStyle;
    _storage.saveDhikrList(_dhikrList);
    notifyListeners();
  }

  void updateActiveDhikrColor(int newColorValue) {
    final dhikr = activeDhikr;
    if (dhikr == null) return;
    dhikr.colorValue = newColorValue;
    _storage.saveDhikrList(_dhikrList);
    notifyListeners();
  }

  void updateActiveDhikrName(String newName) {
    final dhikr = activeDhikr;
    if (dhikr == null || newName.trim().isEmpty) return;
    dhikr.name = newName.trim();
    _storage.saveDhikrList(_dhikrList);
    notifyListeners();
  }

  void deleteDhikr(String id) {
    _dhikrList.removeWhere((d) => d.id == id);
    if (_activeDhikrId == id) {
      _activeDhikrId = _dhikrList.isNotEmpty ? _dhikrList.first.id : null;
      if (_activeDhikrId != null) {
        _storage.saveActiveDhikrId(_activeDhikrId!);
      }
    }
    _storage.saveDhikrList(_dhikrList);
    notifyListeners();
  }

  void setActiveDhikr(String id) {
    _activeDhikrId = id;
    _storage.saveActiveDhikrId(id);
    notifyListeners();
  }

  // Settings
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _storage.saveIsDarkMode(_isDarkMode);
    notifyListeners();
  }

  void setLocale(String locale) {
    _locale = locale;
    _storage.saveLocale(locale);
    notifyListeners();
  }

  void toggleSoundEnabled() {
    _isSoundEnabled = !_isSoundEnabled;
    SoundService().isSoundEnabled = _isSoundEnabled;
    _storage.saveIsSoundEnabled(_isSoundEnabled);
    notifyListeners();
  }

  void setSoundVolume(double volume) {
    _soundVolume = volume;
    SoundService().updateVolume(volume);
    _storage.saveSoundVolume(volume);
    notifyListeners();
  }
}
