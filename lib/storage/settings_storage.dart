// ===== PRAKTIKUM 10 (Kode 11.10): PENYIMPANAN PREFERENSI (SHARED PREFERENCES ASYNC) =====
// Menggunakan last_email sebagai identitas login utama menggantikan NIM

import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  // SharedPreferencesAsync membaca dan menulis preferensi secara non-blocking / asynchronous
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // Menyimpan dan membaca preferensi Mode Gelap
  Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);

  Future<bool> getDarkMode() async {
    return await _prefs.getBool('dark_mode') ?? false;
  }

  // ===== PRAKTIKUM 10 (Kode 11.10): Menyimpan, membaca, dan menghapus preferensi Email terakhir login =====
  Future<void> setLastEmail(String email) => _prefs.setString('last_email', email);

  Future<String?> getLastEmail() => _prefs.getString('last_email');

  Future<void> clearLastEmail() => _prefs.remove('last_email');

  // Alias kompatibilitas NIM dari Praktikum 9
  Future<void> setLastNim(String nim) => _prefs.setString('last_nim', nim);
  Future<String?> getLastNim() => _prefs.getString('last_nim');
  Future<void> clearLastNim() => _prefs.remove('last_nim');
}
