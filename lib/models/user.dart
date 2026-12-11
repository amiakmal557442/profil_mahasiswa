// ===== PRAKTIKUM 10 (Kode 11.1): MODEL USER UNTUK CLOUD FIRESTORE =====
// Field password dihapus karena kredensial kata sandi kini dikelola aman oleh Firebase Auth

class User {
  final String name;
  final String nim;
  final String email;
  final int age;
  final String role;
  final String? phone;

  const User({
    required this.name,
    required this.nim,
    required this.email,
    required this.age,
    required this.role,
    this.phone,
  });

  String get greeting => 'Hello, $name!';
  bool get isAdult => age >= 18;
  String get phoneDisplay => phone ?? 'Belum diisi';

  User copyWith({
    String? name,
    String? email,
    int? age,
    String? role,
    String? phone,
  }) {
    return User(
      name: name ?? this.name,
      nim: nim, // NIM tidak dapat diubah
      email: email ?? this.email,
      age: age ?? this.age,
      role: role ?? this.role,
      phone: phone ?? this.phone,
    );
  }

  // Serialisasi data ke format Map untuk disimpan pada dokumen Cloud Firestore users/{uid}
  Map<String, Object?> toMap() => {
    'name': name,
    'nim': nim,
    'email': email,
    'age': age,
    'role': role,
    if (phone != null) 'phone': phone,
  };

  // Deserialisasi Map dari Cloud Firestore menjadi objek Dart User yang type-safe
  factory User.fromMap(Map<String, Object?> map) => User(
    name: (map['name'] as String?) ?? '',
    nim: (map['nim'] as String?) ?? '',
    email: (map['email'] as String?) ?? '',
    age: ((map['age'] as num?) ?? 0).toInt(),
    role: (map['role'] as String?) ?? 'Mahasiswa',
    phone: map['phone'] as String?,
  );
}
