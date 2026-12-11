// ===== PRAKTIKUM 10 (Kode 11.17 & 11.19): HALAMAN CATATAN CLOUD REALTIME & FILTER PENTING =====
// File baru: lib/pages/notes_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/note_service.dart';
import 'note_form_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  NoteService? _service;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _stream;

  // ===== PRAKTIKUM 10 (Kode 11.19 - Tugas Mandiri): Status Filter Catatan Penting =====
  bool _onlyImportant = false;

  @override
  void initState() {
    super.initState();
    final user = AuthService().currentUser;
    if (user != null) {
      _service = NoteService(user.uid);
      _stream = _service!.watchNotes(onlyImportant: _onlyImportant);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_service == null || _stream == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Catatan Cloud')),
        body: const Center(child: Text('Pengguna belum login')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Cloud'),
        actions: [
          // Tombol filter catatan penting di AppBar (Kode 11.19)
          IconButton(
            tooltip: 'Hanya catatan penting',
            icon: Icon(_onlyImportant ? Icons.filter_alt : Icons.filter_alt_off),
            onPressed: () {
              setState(() {
                _onlyImportant = !_onlyImportant;
                _stream = _service!.watchNotes(onlyImportant: _onlyImportant);
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Catatan'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NoteFormPage()),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(
              child: Text(
                _onlyImportant
                    ? 'Belum ada catatan penting'
                    : 'Belum ada catatan',
              ),
            );
          }

          return Column(
            children: [
              // Metadata isFromCache menandakan pembacaan dari cache lokal Firestore saat offline
              if (snapshot.data!.metadata.isFromCache)
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.cloud_off),
                  title: Text('Menampilkan data tersimpan di perangkat'),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data();
                    final title = (data['title'] as String?) ?? '-';
                    final content = (data['content'] as String?) ?? '';
                    final important = data['important'] == true;

                    return ListTile(
                      title: Text(title),
                      subtitle: Text(
                        content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NoteFormPage(
                            noteId: doc.id,
                            initialTitle: title,
                            initialContent: content,
                          ),
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Tandai penting',
                            icon: Icon(
                              important ? Icons.star : Icons.star_border,
                              color: important ? Colors.amber : null,
                            ),
                            onPressed: () =>
                                _service!.setImportant(doc.id, !important),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _service!.deleteNote(doc.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
