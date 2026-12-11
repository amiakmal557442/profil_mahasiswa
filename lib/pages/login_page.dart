// ===== PRAKTIKUM 10 (Kode 11.11 & 11.21): HALAMAN LOGIN DENGAN FIREBASE AUTH =====
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../state/account_state.dart';
import '../storage/settings_storage.dart';
import '../utils/app_colors.dart';
import '../utils/validators.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscurePassword = true;
  bool loginSuccess = false;
  bool _isLoading = false;
  String message = '';
  int failedAttempts = 0;

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  // Memuat Email terakhir yang tersimpan pada SharedPreferences
  Future<void> _loadLastEmail() async {
    final email = await SettingsStorage().getLastEmail();
    if (!mounted || email == null) return;
    emailController.text = email;
  }

  // Login menggunakan Firebase Auth melalui AccountState
  Future<void> submitLogin() async {
    final isValid = formKey.currentState!.validate();
    if (!isValid) {
      setState(() {
        loginSuccess = false;
        message = '';
      });
      return;
    }

    final account = context.read<AccountState>();
    final email = emailController.text.trim();

    setState(() => _isLoading = true);
    final error = await account.login(email, passwordController.text);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      loginSuccess = error == null;
      message = error ?? '';
      if (error != null) {
        failedAttempts++;
      }
    });
    if (error != null) return;

    // Simpan email terakhir agar mempermudah login berikutnya
    SettingsStorage().setLastEmail(email);
    // Navigasi kembali ke root; AuthGate akan otomatis menampilkan HomePage
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // Fitur Pengembangan Mandiri 11.5.2: Pengaturan Ulang Kata Sandi
  Future<void> _handleForgotPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan email terlebih dahulu')),
      );
      return;
    }

    try {
      await AuthService().sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tautan pengaturan ulang kata sandi telah dikirim ke email Anda.',
          ),
        ),
      );
    } on fb.FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AuthService.messageFor(e))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengirim tautan pengaturan ulang kata sandi'),
        ),
      );
    }
  }

  void resetLogin() {
    formKey.currentState?.reset();
    emailController.clear();
    passwordController.clear();
    setState(() {
      message = '';
      loginSuccess = false;
      failedAttempts = 0;
      obscurePassword = true;
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              elevation: 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.login,
                        size: 64,
                        color: Color.fromARGB(255, 246, 177, 85),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Masuk ke Akun',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      // Input Email sebagai identitas login Firebase
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => emailController.clear(),
                          ),
                        ),
                        validator: validateEmailInput,
                      ),
                      const SizedBox(height: 16),
                      // Input Kata Sandi
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Kata Sandi',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                        ),
                        validator: validatePasswordInput,
                      ),
                      // Tombol Lupa Kata Sandi (Tugas Mandiri 11.5.2)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _isLoading ? null : _handleForgotPassword,
                          child: const Text('Lupa kata sandi?'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Tombol Masuk
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : submitLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Masuk'),
                        ),
                      ),
                      // Tampilan Pesan Status Login
                      if (message.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: loginSuccess ? Colors.green : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (failedAttempts > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Percobaan gagal: $failedAttempts',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: resetLogin,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset Login'),
                      ),
                      const SizedBox(height: 16),
                      // Tautan Registrasi
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Belum memiliki akun? '),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Daftar',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
