// ===== PRAKTIKUM 8, 9, & 10: UNIT TEST MODEL & LAYANAN FIREBASE =====
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart';
import 'package:pertemuan_ketiga/models/draft.dart';
import 'package:pertemuan_ketiga/models/post.dart';
import 'package:pertemuan_ketiga/models/user.dart';
import 'package:pertemuan_ketiga/services/auth_service.dart';
import 'package:pertemuan_ketiga/state/account_state.dart';

void main() {
  group('Praktikum 10 - Unit Tests Model & Servis', () {
    test('Post fromJson dan toJson bekerja dengan tepat', () {
      final jsonMap = {
        'userId': 1,
        'id': 101,
        'title': 'Test Judul Cloud',
        'body': 'Test Isi Konten Cloud',
      };

      final post = Post.fromJson(jsonMap);

      expect(post.userId, 1);
      expect(post.id, 101);
      expect(post.title, 'Test Judul Cloud');
      expect(post.body, 'Test Isi Konten Cloud');

      final outputMap = post.toJson();
      expect(outputMap['userId'], 1);
      expect(outputMap['title'], 'Test Judul Cloud');
      expect(outputMap['body'], 'Test Isi Konten Cloud');
      expect(outputMap.containsKey('id'), isFalse);
    });

    test('Post toMap dan fromMap SQLite bekerja dengan tepat', () {
      const post = Post(
        id: 1,
        userId: 2,
        title: 'Judul SQLite',
        body: 'Isi SQLite',
      );

      final map = post.toMap();
      expect(map['id'], 1);
      expect(map['user_id'], 2);
      expect(map['title'], 'Judul SQLite');
      expect(map['body'], 'Isi SQLite');

      final fromMap = Post.fromMap(map);
      expect(fromMap.id, 1);
      expect(fromMap.userId, 2);
      expect(fromMap.title, 'Judul SQLite');
      expect(fromMap.body, 'Isi SQLite');
    });

    test('User toMap dan fromMap Cloud Firestore bekerja dengan tepat (Kode 11.1)', () {
      const user = User(
        name: 'Akmal Ahsan',
        nim: '241011124',
        email: 'akmal@test.com',
        age: 20,
        role: 'Mahasiswa',
        phone: '08123456789',
      );

      final map = user.toMap();
      expect(map['nim'], '241011124');
      expect(map['name'], 'Akmal Ahsan');
      expect(map['email'], 'akmal@test.com');
      expect(map['age'], 20);
      expect(map['role'], 'Mahasiswa');
      expect(map['phone'], '08123456789');

      final fromMap = User.fromMap(map);
      expect(fromMap.nim, '241011124');
      expect(fromMap.name, 'Akmal Ahsan');
      expect(fromMap.email, 'akmal@test.com');
      expect(fromMap.age, 20);
      expect(fromMap.role, 'Mahasiswa');
      expect(fromMap.phone, '08123456789');
    });

    test('Draft toMap dan fromMap SQLite mengonversi boolean ke integer 0/1', () {
      const draft = Draft(
        id: 5,
        title: 'Draft Judul',
        body: 'Draft Isi',
        createdAt: '2026-11-20T10:00:00',
        synced: false,
      );

      final map = draft.toMap();
      expect(map['id'], 5);
      expect(map['title'], 'Draft Judul');
      expect(map['synced'], 0);

      final fromMap = Draft.fromMap(map);
      expect(fromMap.id, 5);
      expect(fromMap.title, 'Draft Judul');
      expect(fromMap.synced, isFalse);

      const syncedDraft = Draft(
        title: 'Synced Judul',
        body: 'Synced Isi',
        createdAt: '2026-11-20T10:00:00',
        synced: true,
      );
      expect(syncedDraft.toMap()['synced'], 1);
    });

    test('AccountState recordActivity mencatat aktivitas dari luar', () {
      final accountState = AccountState();
      final initialCount = accountState.activities.length;

      accountState.recordActivity('Membuat catatan cloud baru');

      expect(accountState.activities.length, initialCount + 1);
      expect(
        accountState.activities.first.contains('Membuat catatan cloud baru'),
        isTrue,
      );
    });

    test('AuthService messageFor menerjemahkan pesan error Firebase Auth', () {
      final userNotFound = fb.FirebaseAuthException(code: 'user-not-found');
      final wrongPassword = fb.FirebaseAuthException(code: 'wrong-password');
      final emailInUse = fb.FirebaseAuthException(code: 'email-already-in-use');

      expect(
        AuthService.messageFor(userNotFound),
        'Email atau kata sandi salah',
      );
      expect(
        AuthService.messageFor(wrongPassword),
        'Email atau kata sandi salah',
      );
      expect(
        AuthService.messageFor(emailInUse),
        'Email sudah terdaftar',
      );
    });
  });
}
