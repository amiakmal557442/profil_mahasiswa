// ===== PRAKTIKUM 9 (Kode 10.2): MENYIMPAN PREFERENSI TEMA PADA THEMESTATE =====
import 'package:flutter/material.dart';
import '../storage/settings_storage.dart';

class ThemeState extends ChangeNotifier {
  ThemeState(this._storage);

  final SettingsStorage _storage;
  ThemeMode _mode = ThemeMode.light;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  // Membaca status tema dari SharedPreferences saat aplikasi pertama kali dimulai
  Future<void> load() async {
    final dark = await _storage.getDarkMode();
    _mode = dark ? ThemeMode.dark : ThemeMode.light;
  }

  void setDark(bool value) {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _mode) return;

    _mode = newMode;
    notifyListeners();
    // Simpan ke SharedPreferences secara asynchronous tanpa blocking UI
    _storage.setDarkMode(value);
  }
}
