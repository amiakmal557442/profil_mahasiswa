// ===== PRAKTIKUM 10 (Kode 11.3): SERVICE PROFIL MAHASISWA PADA CLOUD FIRESTORE =====
// File baru: lib/services/profile_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class ProfileService {
  ProfileService({FirebaseFirestore? firestore}) : _customFirestore = firestore;

  final FirebaseFirestore? _customFirestore;
  CollectionReference<Map<String, dynamic>> get _users =>
      (_customFirestore ?? FirebaseFirestore.instance).collection('users');

  // Menyimpan data profil lengkap ke dokumen users/{uid} dengan serverTimestamp
  Future<void> save(String uid, User profile) {
    return _users.doc(uid).set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Mengambil data profil dari dokumen users/{uid}
  Future<User?> get(String uid) async {
    final snap = await _users.doc(uid).get();
    final data = snap.data();
    return data == null ? null : User.fromMap(data);
  }

  // Memperbarui sebagian field tanpa menghapus field lain (merge: true)
  Future<void> update(String uid, Map<String, Object?> data) {
    return _users.doc(uid).set(data, SetOptions(merge: true));
  }
}
