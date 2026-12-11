// ===== PRAKTIKUM 10 (Kode 11.15 & Kode 11.19): SERVICE CRUD CATATAN REALTIME CLOUD FIRESTORE =====
// File baru: lib/services/note_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class NoteService {
  NoteService(String uid)
      : _col = FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('notes');

  final CollectionReference<Map<String, dynamic>> _col;

  // Create: Menambahkan catatan baru dengan id otomatis dari Firestore
  Future<void> addNote(String title, String content) {
    return _col.add({
      'title': title,
      'content': content,
      'important': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update: Memperbarui judul dan isi catatan
  Future<void> updateNote(
    String id, {
    required String title,
    required String content,
  }) {
    return _col.doc(id).update({
      'title': title,
      'content': content,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Update: Menandai catatan penting (bintang)
  Future<void> setImportant(String id, bool value) {
    return _col.doc(id).update({
      'important': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete: Menghapus dokumen catatan berdasarkan id
  Future<void> deleteNote(String id) => _col.doc(id).delete();

  // Read: Stream realtime catatan (Kode 11.19 - Tugas Mandiri dengan Filter Catatan Penting)
  Stream<QuerySnapshot<Map<String, dynamic>>> watchNotes({
    bool onlyImportant = false,
  }) {
    if (onlyImportant) {
      return _col.where('important', isEqualTo: true).snapshots();
    }
    return _col.orderBy('updatedAt', descending: true).snapshots();
  }
}
