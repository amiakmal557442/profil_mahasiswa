// ===== PRAKTIKUM 10 (Kode 11.7): AUTH GATE PENGATUR NAVIGASI STATUS LOGIN FIREBASE =====
// File baru: lib/auth_gate.dart

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/welcome_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder mendengarkan authStateChanges() secara realtime
    return StreamBuilder<fb.User?>(
      stream: fb.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Tampilkan loading saat status sesi sedang diperiksa
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // Jika pengguna sudah login, arahkan ke HomePage
        if (snapshot.hasData) {
          return const HomePage();
        }
        // Jika belum login, arahkan ke WelcomePage
        return const WelcomePage();
      },
    );
  }
}
