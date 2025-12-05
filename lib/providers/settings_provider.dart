import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  final SharedPreferences _prefs;

  late bool _enableBootSequence;
  late bool _enableCrtEffect;
  late bool _enableStarWarp;

  // Konstruktor sekarang menerima 'prefs' yang sudah siap
  SettingsProvider(this._prefs) {
    _loadFromPrefs();
  }

  void _loadFromPrefs() {
    _enableBootSequence = _prefs.getBool('boot') ?? true;
    _enableCrtEffect = _prefs.getBool('crt') ?? true;
    _enableStarWarp = _prefs.getBool('warp') ?? true;
  }

  bool get enableBootSequence => _enableBootSequence;
  bool get enableCrtEffect => _enableCrtEffect;
  bool get enableStarWarp => _enableStarWarp;

  Future<void> toggleBootSequence(bool value) async {
    _enableBootSequence = value;
    await _prefs.setBool('boot', value);
    notifyListeners();
  }

  Future<void> toggleCrtEffect(bool value) async {
    _enableCrtEffect = value;
    await _prefs.setBool('crt', value);
    notifyListeners();
  }

  Future<void> toggleStarWarp(bool value) async {
    _enableStarWarp = value;
    await _prefs.setBool('warp', value);
    notifyListeners();
  }
}
