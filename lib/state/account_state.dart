// ===== PRAKTIKUM 10 & 11 (Kode 11.5 & 12.2): STATE MANAGEMENT AKUN DENGAN DEPENDENCY INJECTION =====
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../messaging/messaging_service.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AccountState extends ChangeNotifier {
  AccountState({
    AuthService? auth,
    ProfileService? profiles,
    Future<String?> Function()? tokenProvider,
  })  : _auth = auth ?? AuthService(),
        _profiles = profiles ?? ProfileService(),
        _tokenProvider = tokenProvider ?? getDeviceToken;

  final AuthService _auth;
  final ProfileService _profiles;
  final Future<String?> Function() _tokenProvider;

  final List<String> _activities = [];
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  List<String> get activities => List.unmodifiable(_activities);

  /// Dipanggil sebelum runApp() agar sesi Firebase yang masih aktif
  /// langsung memiliki data profil tanpa reload berkedip.
  Future<void> restoreSession() async {
    final authUser = _auth.currentUser;
    if (authUser == null) return;
    _currentUser = await _loadProfile(authUser);
    _saveDeviceToken(authUser.uid);
  }

  Future<User> _loadProfile(AuthUser authUser) async {
    try {
      final profile = await _profiles.get(authUser.uid);
      if (profile != null) return profile;
    } catch (_) {}
    final email = authUser.email ?? '-';
    return User(name: email, nim: '-', email: email, age: 0, role: 'Mahasiswa');
  }

  Future<void> _saveDeviceToken(String uid) async {
    final token = await _tokenProvider();
    if (token == null) return;
    try {
      await _profiles.update(uid, {'fcmToken': token});
    } catch (_) {}
  }

  // Registrasi pengguna baru: Buat akun di Auth, simpan profil ke Firestore
  Future<String?> register(User profile, String password) async {
    try {
      final authUser = await _auth.register(profile.email, password);
      await _profiles.save(authUser.uid, profile);
      _currentUser = profile;
      _addActivity('Registrasi akun baru (${profile.email})');
      notifyListeners();
      _saveDeviceToken(authUser.uid);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      await _auth.logout();
      return 'Terjadi kesalahan: $e';
    }
  }

  // Login akun: Verifikasi kredensial di Auth, ambil profil dari Firestore
  Future<String?> login(String email, String password) async {
    try {
      final authUser = await _auth.login(email, password);
      _currentUser = await _loadProfile(authUser);
      _addActivity('Login berhasil ($email)');
      notifyListeners();
      _saveDeviceToken(authUser.uid);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return AuthService.messageFor(e);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }

  // Logout akun: Keluar dari Firebase Auth dan bersihkan state lokal
  Future<void> logout() async {
    final email = _currentUser?.email;
    await _auth.logout();
    _addActivity('Logout ($email)');
    _currentUser = null;
    notifyListeners();
  }

  // Update profil: Perbarui state lokal seketika (non-blocking) lalu sync ke Firestore
  void updateProfile({required String name, required int age}) {
    // Praktikum 11 (Kode 12.2): Assert untuk memeriksa asumsi selama pengembangan
    assert(name.trim().isNotEmpty, 'Nama tidak boleh kosong');

    final current = _currentUser;
    final uid = _auth.currentUser?.uid;
    if (current == null || uid == null) return;

    _currentUser = current.copyWith(name: name, age: age);
    _addActivity('Profil diperbarui');
    notifyListeners();

    _profiles.update(uid, {'name': name, 'age': age}).catchError(
          (Object e) => debugPrint('Gagal menyimpan profil: $e'),
        );
  }

  // Pencatatan log aktivitas pengguna
  void recordActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }

  void _addActivity(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    _activities.insert(0, '[$hh:$mm] $message');
    if (_activities.length > 20) _activities.removeLast();
  }
}
