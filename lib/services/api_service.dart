// ===== PRAKTIKUM 8: SERVICE KOMUNIKASI JARINGAN (REST API) =====
// File baru: lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class ApiService {
  // Endpoint dasar menggunakan JSONPlaceholder (HTTPS)
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';

  /// Mengambil daftar 100 post dari server (HTTP GET)
  /// Dilengkapi batas waktu (timeout) 10 detik agar tidak hanging jika sinyal jelek
  Future<List<Post>> fetchPosts() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/posts'))
        .timeout(const Duration(seconds: 10));

    // Status 200 menandakan request GET berhasil
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: gagal mengambil data');
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengirim post baru ke server (HTTP POST)
  /// Server mengembalikan status 201 (Created) beserta data yang disimulasikan
  Future<Post> createPost(String title, String body) async {
    final response = await http
        .post(
          Uri.parse('$_baseUrl/posts'),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({'title': title, 'body': body, 'userId': 1}),
        )
        .timeout(const Duration(seconds: 10));

    // Status 201 menandakan resource baru berhasil dibuat di server
    if (response.statusCode != 201) {
      throw Exception('HTTP ${response.statusCode}: gagal membuat data');
    }

    return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
