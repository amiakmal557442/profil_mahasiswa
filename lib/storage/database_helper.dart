// ===== PRAKTIKUM 10 (Subbab 11.4.12): DATABASE HELPER SQLITE UNTUK DATA CLOUD REST API =====
// Tabel users pada SQLite telah dihapus karena manajemen pengguna dan autentikasi telah dipindahkan ke Firebase Auth & Cloud Firestore.
// Tabel posts_cache dan drafts tetap dipertahankan untuk fitur offline caching Data Cloud (Praktikum 8 & 9).

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/draft.dart';
import '../models/post.dart';

class DatabaseHelper {
  DatabaseHelper._();
  DatabaseHelper.forTesting() {
    isTesting = true;
  }
  static final DatabaseHelper instance = DatabaseHelper._();
  static bool isTesting = false;

  Future<Database>? _opening;

  bool get _isMobileSqliteSupported =>
      !isTesting &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  final List<Post> _webPosts = [];
  final List<Draft> _webDrafts = [];
  int _nextDraftId = 1;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final path = join(basePath, 'profil_mahasiswa.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Tabel posts_cache untuk menyimpan cache post REST API
        await db.execute('''
          CREATE TABLE posts_cache(
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            body TEXT NOT NULL
          )
        ''');

        // Tabel drafts untuk draf post yang dibuat saat offline
        await db.execute('''
          CREATE TABLE drafts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // ---------- OPERASI CRUD: POSTS CACHE ----------
  Future<void> replaceCachedPosts(List<Post> posts) async {
    if (!_isMobileSqliteSupported) {
      _webPosts
        ..clear()
        ..addAll(posts);
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('posts_cache');
      final batch = txn.batch();
      for (final post in posts) {
        batch.insert('posts_cache', post.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Post>> getCachedPosts() async {
    if (!_isMobileSqliteSupported) {
      return List<Post>.from(_webPosts);
    }
    final db = await database;
    final rows = await db.query('posts_cache', orderBy: 'id ASC');
    return rows.map(Post.fromMap).toList();
  }

  Future<int> clearCachedPosts() async {
    if (!_isMobileSqliteSupported) {
      final count = _webPosts.length;
      _webPosts.clear();
      return count;
    }
    final db = await database;
    return db.delete('posts_cache');
  }

  Future<int> countCachedPosts() async {
    if (!_isMobileSqliteSupported) {
      return _webPosts.length;
    }
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) FROM posts_cache');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ---------- OPERASI CRUD: DRAF POST ----------
  Future<int> insertDraft(Draft draft) async {
    if (!_isMobileSqliteSupported) {
      final id = _nextDraftId++;
      final newDraft = draft.copyWith(id: id);
      _webDrafts.add(newDraft);
      return id;
    }
    final db = await database;
    final map = draft.toMap()..remove('id');
    return db.insert('drafts', map);
  }

  Future<List<Draft>> getPendingDrafts() async {
    if (!_isMobileSqliteSupported) {
      return _webDrafts.where((d) => !d.synced).toList();
    }
    final db = await database;
    final rows = await db.query(
      'drafts',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
    return rows.map(Draft.fromMap).toList();
  }

  Future<int> markDraftSynced(int id) async {
    if (!_isMobileSqliteSupported) {
      final idx = _webDrafts.indexWhere((d) => d.id == id);
      if (idx != -1) {
        _webDrafts[idx] = _webDrafts[idx].copyWith(synced: true);
        return 1;
      }
      return 0;
    }
    final db = await database;
    return db.update(
      'drafts',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countPendingDrafts() async {
    if (!_isMobileSqliteSupported) {
      return _webDrafts.where((d) => !d.synced).length;
    }
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM drafts WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
