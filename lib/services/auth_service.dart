// ===== PRAKTIKUM 10 & 11 (Kode 11.2, 11.21, 12.1): SERVICE AUTENTIKASI FIREBASE & AUTHUSER =====
// File: lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart' as fb;

// Praktikum 11 (Kode 12.1): Model sederhana AuthUser untuk meningkatkan testability
class AuthUser {
  final String uid;
  final String? email;

  const AuthUser({required this.uid, this.email});
}

class AuthService {
  AuthService({fb.FirebaseAuth? auth}) : _customAuth = auth;

  final fb.FirebaseAuth? _customAuth;
  fb.FirebaseAuth get _auth => _customAuth ?? fb.FirebaseAuth.instance;

  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  Future<AuthUser> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<AuthUser> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAuthUser(cred.user)!;
  }

  Future<void> logout() => _auth.signOut();

  // ===== PRAKTIKUM 10 (Kode 11.21 - Tugas Mandiri): Fitur Lupa Kata Sandi =====
  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  static AuthUser? _toAuthUser(fb.User? user) {
    return user == null ? null : AuthUser(uid: user.uid, email: user.email);
  }

  // Menerjemahkan kode error internal Firebase menjadi pesan yang ramah pengguna
  static String messageFor(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter)';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan, coba lagi nanti';
      default:
        return e.message ?? 'Autentikasi gagal';
    }
  }
}
