import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pertemuan_ketiga/pages/settings_page.dart';
import 'package:pertemuan_ketiga/pages/welcome_page.dart';
import 'package:pertemuan_ketiga/state/account_state.dart';
import 'package:pertemuan_ketiga/state/theme_state.dart';
import 'package:pertemuan_ketiga/storage/database_helper.dart';
import 'package:pertemuan_ketiga/storage/settings_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    DatabaseHelper.isTesting = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  group('Praktikum 10 - Widget Tests', () {
    testWidgets('WelcomePage menampilkan judul dan tombol navigasi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: WelcomePage(),
        ),
      );

      expect(find.text('Aplikasi Profil Mahasiswa'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
    });

    testWidgets('SettingsPage menampilkan saklar mode gelap dan tombol lupakan email',
        (WidgetTester tester) async {
      final storage = SettingsStorage();
      await storage.setLastEmail('akmal@test.com');
      final theme = ThemeState(storage);
      final account = AccountState();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: theme),
            ChangeNotifierProvider.value(value: account),
          ],
          child: const MaterialApp(
            home: SettingsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Mode Gelap'), findsOneWidget);
      expect(find.text('Email terakhir'), findsOneWidget);
      expect(find.text('akmal@test.com'), findsOneWidget);
      expect(find.text('Lupakan Email Tersimpan'), findsOneWidget);

      // Tekan tombol lupakan email
      await tester.tap(find.text('Lupakan Email Tersimpan'));
      await tester.pumpAndSettle();

      expect(find.text('Belum tersimpan'), findsOneWidget);
    });
  });
}
