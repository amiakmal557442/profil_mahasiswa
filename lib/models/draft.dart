// ===== PRAKTIKUM 9 (Kode 10.6): MODEL DRAFT POST UNTUK SQLITE =====
// File baru: lib/models/draft.dart

class Draft {
  final int? id;
  final String title;
  final String body;
  final String createdAt;
  final bool synced;

  const Draft({
    this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.synced = false,
  });

  // Konversi Draft ke Map untuk disimpan di tabel SQLite drafts
  // Nilai boolean synced diubah jadi integer (1 atau 0) karena SQLite tidak punya tipe boolean
  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'created_at': createdAt,
        'synced': synced ? 1 : 0,
      };

  Draft copyWith({
    int? id,
    String? title,
    String? body,
    String? createdAt,
    bool? synced,
  }) {
    return Draft(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt ?? this.createdAt,
      synced: synced ?? this.synced,
    );
  }

  // Konversi baris SQLite (Map) menjadi Object Draft
  factory Draft.fromMap(Map<String, Object?> map) => Draft(
        id: map['id'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: map['created_at'] as String,
        synced: (map['synced'] as int) == 1,
      );
}
