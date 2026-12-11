// ===== PRAKTIKUM 9 (Kode 10.13): HALAMAN POSTS DENGAN POLA OFFLINE-FIRST =====
// Diperbarui dari Praktikum 8 untuk menggunakan PostRepository & Cache SQLite

import 'package:flutter/material.dart';
import '../services/post_repository.dart';
import 'create_post_page.dart';
import 'post_detail_page.dart';

class PostsPage extends StatefulWidget {
  const PostsPage({super.key});

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  // PostRepository menggabungkan jaringan (ApiService) dan cache lokal (DatabaseHelper)
  final _repo = PostRepository();
  late Future<PostsResult> _futurePosts;
  int _pending = 0;
  bool _syncing = false;

  // Filter pencarian lokal (dari Pengembangan Mandiri Praktikum 8)
  String _query = '';

  @override
  void initState() {
    super.initState();
    _futurePosts = _repo.loadPosts();
    _loadPending();
  }

  Future<void> _loadPending() async {
    final count = await _repo.pendingCount();
    if (!mounted) return;
    setState(() => _pending = count);
  }

  void _reload() {
    setState(() {
      _futurePosts = _repo.loadPosts();
    });
    _loadPending();
  }

  Future<void> _sync() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _syncing = true);
    try {
      final count = await _repo.syncDrafts();
      messenger.showSnackBar(
        SnackBar(content: Text('$count draf berhasil disinkronkan')),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Sinkronisasi gagal: $e')),
      );
    }
    if (!mounted) return;
    setState(() => _syncing = false);
    _loadPending();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Cloud'),
        actions: [
          // Ikon sinkronisasi dengan badge hanya tampil jika ada draf pending
          if (_pending > 0)
            IconButton(
              tooltip: 'Sinkronkan $_pending draf',
              onPressed: _syncing ? null : _sync,
              icon: Badge(
                label: Text('$_pending'),
                child: const Icon(Icons.cloud_upload),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Buat Post'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreatePostPage(),
            ),
          );
          // Muat ulang jumlah draf setelah kembali dari CreatePostPage
          _loadPending();
        },
      ),
      body: FutureBuilder<PostsResult>(
        future: _futurePosts,
        builder: (context, snapshot) {
          // 1. Kondisi Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Kondisi Error
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Error: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final result = snapshot.data;
          final all = result?.posts ?? [];
          if (all.isEmpty) {
            return const Center(child: Text('Data kosong'));
          }

          // Filter Pencarian Lokal
          final posts = all
              .where((p) => p.title.toLowerCase().contains(_query))
              .toList();

          return Column(
            children: [
              // MaterialBanner muncul jika data berasal dari Cache SQLite (Mode Offline)
              if (result != null && result.fromCache)
                MaterialBanner(
                  leading: const Icon(Icons.cloud_off),
                  content: const Text('Mode offline: menampilkan data tersimpan'),
                  actions: [
                    TextButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari berdasarkan judul...',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() => _query = value.trim().toLowerCase());
                  },
                ),
              ),
              if (posts.isEmpty)
                Expanded(
                  child: Center(
                    child: Text('Tidak ada hasil untuk "$_query"'),
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      _reload();
                      try {
                        await _futurePosts;
                      } catch (_) {}
                    },
                    child: ListView.builder(
                      itemCount: posts.length,
                      itemBuilder: (context, index) {
                        final post = posts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            child: Text('${post.id}'),
                          ),
                          title: Text(
                            post.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            post.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PostDetailPage(post: post),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
