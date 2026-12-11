// ===== PRAKTIKUM 8: MODEL POST UNTUK SERIALISASI JSON (REST API) =====
// File baru: lib/models/post.dart

class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  // factory constructor untuk mengubah Map JSON dari server menjadi Object Post (deserialisasi)
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  // Method untuk mengubah Object Post menjadi Map JSON sebelum dikirim ke server (serialisasi)
  // Catatan: field 'id' tidak dimasukkan karena 'id' di-generate secara otomatis oleh server
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };

  // ===== PRAKTIKUM 9 (Kode 10.5): Konversi Post ke Map untuk tabel posts_cache SQLite =====
  // Menggunakan format snake_case (user_id) sesuai konvensi kolom SQL
  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'body': body,
      };

  // ===== PRAKTIKUM 9 (Kode 10.5): Konversi baris tabel posts_cache menjadi Object Post =====
  factory Post.fromMap(Map<String, Object?> map) => Post(
        userId: map['user_id'] as int,
        id: map['id'] as int,
        title: map['title'] as String,
        body: map['body'] as String,
      );
}

