# NOTE PRAKTIKUM 10: INTEGRASI FIREBASE UNTUK CLOUD DAN AUTOMATION

> **Mata Kuliah:** Praktikum Pemrograman Mobile  
> **Modul:** Bab XI – Integrasi Firebase untuk Cloud dan Automation  
> **Aplikasi:** Profil Mahasiswa (Pertemuan Ketiga)  
> **Penulis:** Muhammad Akmal Ahsan (NIM: 241011124)  
> **Gaya Bahasa:** Santai, edukatif, bersahabat, dan mudah dipahami tanpa mengurangi kedalaman materi teknis.

---

## 1. Ringkasan Singkat: Dari SQLite ke Firebase Cloud

Di praktikum sebelumnya (Praktikum 8 & 9), kita udah belajar cara menghubungkan aplikasi ke server lewat REST API dan menyimpan data secara lokal menggunakan SQLite + SharedPreferences. 

Nah, di **Praktikum 10** ini, kita naik level! Kita memindahkan manajemen akun dan data pengguna ke platform cloud modern kelas industri dari Google, yaitu **Firebase (BaaS - Backend as a Service)**.

### Apa aja yang berubah total di Praktikum 10?
1. **Autentikasi Pengguna:** Kata sandi dan login nggak lagi diverifikasi secara manual di aplikasi atau disimpan di SQLite. Semuanya ditangani langsung oleh **Firebase Authentication** dengan standar keamanan hashing industri (`bcrypt`/`scrypt`). Identitas utama pengguna berganti dari **NIM** menjadi **Email**.
2. **Database Realtime NoSQL:** Profil mahasiswa dan fitur baru **Catatan Cloud** disimpan di **Cloud Firestore**. Setiap ada penambahan atau pengubahan data, tampilan aplikasi di perangkat langsung ter-update secara instan (real-time) melalui aliran data (`Stream`).
3. **Penyimpanan Offline Otomatis:** Berbeda dari SQLite di Praktikum 9 yang mewajibkan kita bikin mekanisme *draft* dan tombol sinkronisasi manual sendiri, Firestore SDK punya fitur **Offline Persistence bawaan**. Saat internet mati, kita tetap bisa baca dan tulis data tanpa error, dan SDK akan otomatis mengunggah perubahannya begitu koneksi online kembali!
4. **Push Notification & Automation:** Integrasi **Firebase Cloud Messaging (FCM)** untuk menerima notifikasi sistem di perangkat (baik saat aplikasi sedang aktif, di latar belakang, maupun tertutup total), serta perancangan konsep otomatisasi menggunakan **Cloud Functions**.

---

## 2. Arsitektur & Alur Kerja Komponen Firebase

```
+-----------------------------------------------------------------------------------+
|                                 APLIKASI MOBILE (FLUTTER)                          |
+-----------------------------------------------------------------------------------+
|                                                                                   |
|  [main.dart]  ---> Inisialisasi Firebase.initializeApp()                          |
|         |                                                                         |
|         v                                                                         |
|  [AuthGate]   ---> Mendengarkan Stream authStateChanges()                         |
|         |                                                                         |
|         +-- Belum Login / Sesi Habis --------> [WelcomePage] / [LoginPage]        |
|         |                                            |                            |
|         |                                            v (Firebase Auth)            |
|         |                                   Verifikasi Email & Kata Sandi         |
|         |                                            |                            |
|         +-- Berhasil Login / Sesi Aktif -----> [HomePage]                         |
|                                                      |                            |
|                                                      +--> [ProfileService]        |
|                                                      |      users/{uid}           |
|                                                      |                            |
|                                                      +--> [NoteService]           |
|                                                             users/{uid}/notes     |
|                                                                                   |
+-----------------------------------------------------------------------------------+
                                         |
                                         | (Koneksi Aman TLS/SSL + Security Rules)
                                         v
+-----------------------------------------------------------------------------------+
|                                 FIREBASE CLOUD BACKEND                            |
+-----------------------------------------------------------------------------------+
|                                                                                   |
|  1. Firebase Authentication : Menyimpan kredensial email/kata sandi & UID         |
|  2. Cloud Firestore         : Database dokumen NoSQL (users/{uid}/notes)          |
|  3. Cloud Functions (Node.js): Serverless trigger otomatis (event database)       |
|  4. Cloud Messaging (FCM)   : Gateway push notifikasi ke token perangkat          |
|                                                                                   |
+-----------------------------------------------------------------------------------+
```

### Penjelasan Komponen Inti:
1. **`DefaultFirebaseOptions` (`lib/firebase_options.dart`):**  
   File konfigurasi yang menyediakan kunci API, project ID, appId, dan messagingSenderId untuk masing-masing platform (Android, iOS, Web, Windows, macOS). Di Android, konfigurasi ini otomatis sinkron dengan file `google-services.json`.
2. **`AuthService` (`lib/services/auth_service.dart`):**  
   Menangani seluruh komunikasi dengan `FirebaseAuth.instance`: pembuatan akun baru (`createUserWithEmailAndPassword`), login (`signInWithEmailAndPassword`), logout (`signOut`), dan lupa kata sandi (`sendPasswordResetEmail`). Dilengkapi fungsi pintar `messageFor(FirebaseAuthException)` agar pesan error yang tampil di layar berupa bahasa Indonesia yang ramah.
3. **`ProfileService` (`lib/services/profile_service.dart`):**  
   Menghubungkan aplikasi ke koleksi Firestore `users`. Menggunakan `merge: true` saat update agar data lama yang tidak ikut diedit tidak hilang.
4. **`NoteService` (`lib/services/note_service.dart`):**  
   Mengelola subkoleksi privat `users/{uid}/notes`. Mendukung query realtime (`snapshots()`) dan filter query catatan penting (`where('important', isEqualTo: true)`).
5. **`AuthGate` (`lib/auth_gate.dart`):**  
   Penjaga pintu gerbang navigasi utama aplikasi. Alih-alih melakukan navigasi manual bolak-balik (`Navigator.pushReplacement`), `AuthGate` memantau aliran status login pengguna (`authStateChanges()`). Jika pengguna login, tampilkan `HomePage`. Jika logout, otomatis kembali ke `WelcomePage`.
6. **`MessagingService` (`lib/messaging/messaging_service.dart`):**  
   Menginisialisasi FCM, meminta izin notifikasi di perangkat, dan menangkap pesan yang masuk saat aplikasi berada di latar depan (*foreground*).

---

## 3. Struktur Dokumen & Koleksi Cloud Firestore

Dalam NoSQL Firestore, data disimpan dalam bentuk **Koleksi (Collections)** yang berisi **Dokumen (Documents)**. Setiap dokumen dapat memiliki **Subkoleksi (Subcollections)**.

Struktur database yang kita bangun di Praktikum 10 adalah:

```
firestore_root/
  │
  └── users/                            <-- Koleksi Utama Pengguna
        └── {uid}/                      <-- Dokumen ID = UID dari Firebase Auth
              ├── name: "Akmal Ahsan"
              ├── nim: "241011124"
              ├── email: "akmal@test.com"
              ├── age: 20
              ├── role: "Mahasiswa"
              ├── phone: "08123456789"
              ├── createdAt: timestamp
              │
              └── notes/                <-- Subkoleksi Privat Catatan
                    └── {noteId}/       <-- Dokumen Catatan (Auto-ID)
                          ├── title: "Belajar Flutter Firebase"
                          ├── content: "Implementasi Firestore & FCM"
                          ├── important: true
                          ├── createdAt: timestamp
                          └── updatedAt: timestamp
```

### Kenapa struktur subkoleksi `users/{uid}/notes` dipilih?
1. **Isolasi Data Alami:** Catatan setiap mahasiswa tersimpan rapi di dalam foldernya masing-masing. User A sama sekali tidak punya akses fisik ke subkoleksi milik User B.
2. **Keamanan Maksimal:** Aturan keamanan (*Security Rules*) jadi sangat sederhana dan tangguh karena kita cukup mencocokkan `request.auth.uid == uid`.
3. **Kinerja Tinggi:** Tidak memerlukan indeks gabungan (*composite index*) global yang rumit. Query catatan hanya membaca dokumen milik user yang bersangkutan, sehingga sangat hemat kuota pembacaan Firestore.

---

## 4. Security Rules: Penjaga Keamanan di Tingkat Cloud

Keamanan di Firestore **TIDAK DIATUR** di dalam kode Flutter, melainkan melalui **Firebase Security Rules** yang dieksekusi langsung di server Google. Pengguna yang usil membongkar APK kita tetap tidak akan bisa mencuri atau mengubah data orang lain karena dicegat oleh aturan ini!

### Aturan Keamanan Lengkap (Dasar + Tugas Mandiri Validasi Data)
File aturan ini diterapkan pada Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // 1. Aturan Dokumen Profil Pengguna
    match /users/{uid} {
      // Hanya pemilik akun yang sedang login yang boleh membaca dan menulis profilnya sendiri
      allow read, write: if request.auth != null 
                         && request.auth.uid == uid;

      // 2. Aturan Subkoleksi Catatan (Kode 11.20 - Tugas Mandiri 11.5.3)
      // Membaca dan menghapus hanya diizinkan untuk pemilik dokumen
      allow read, delete: if request.auth != null 
                          && request.auth.uid == uid;

      // Menambah dan memperbarui data WAJIB memenuhi validasi skema data:
      // - Harus terautentikasi dan merupakan pemiliknya
      // - Field 'title' harus bertipe String, tidak boleh kosong, dan maksimal 100 karakter
      // - Field 'important' harus bertipe Boolean (true/false)
      allow create, update: if request.auth != null 
                            && request.auth.uid == uid 
                            && request.resource.data.title is string 
                            && request.resource.data.title.size() > 0 
                            && request.resource.data.title.size() <= 100 
                            && request.resource.data.important is bool;
    }
  }
}
```

---

## 5. Cloud Functions & FCM Automation Pattern (Pola Backend)

Pada subbab 11.4.18, modul menjelaskan bagaimana fitur otomatisasi dirancang di backend menggunakan **Cloud Functions**.

### Mengapa Otomatisasi Wajib Dijalankan di Backend (Bukan di HP)?
1. **Keamanan Kredensial (Admin SDK):**  
   Pengiriman push notifikasi ke perangkat membutuhkan hak akses administratif tingkat tinggi (**Firebase Admin SDK**). Admin SDK memiliki wewenang *super-admin* yang mengabaikan Security Rules. Jika kunci Admin SDK ditaruh di dalam aplikasi Android/iOS, orang lain dapat mengekstrak APK dan mengambil alih seluruh database proyek kita!
2. **Konsistensi & Keandalan:**  
   Jika logika otomatisasi ditaruh di HP pengguna, ada risiko HP mati kehabisan baterai, kehilangan sinyal, atau aplikasi ditutup paksa sebelum notifikasi sempat terkirim. Cloud Functions berjalan di infrastruktur server Google dengan *uptime* 99.99% dan mendengarkan perubahan data secara langsung di database.

### Contoh Pola Kode Cloud Functions (`index.js`):
```javascript
const { onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

// Fungsi otomatis terpanggil setiap kali dokumen catatan diperbarui
exports.notifyImportantNote = onDocumentUpdated(
  'users/{uid}/notes/{noteId}',
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();

    // Cek apakah status catatan baru saja diubah menjadi 'penting' (important: true)
    if (!before.important && after.important) {
      // Ambil data profil pemilik catatan untuk mendapatkan device token FCM
      const profileSnap = await getFirestore()
        .doc('users/' + event.params.uid)
        .get();
      
      const token = profileSnap.data()?.fcmToken;
      if (!token) return;

      // Kirim push notification ke perangkat spesifik pemilik catatan
      await getMessaging().send({
        token: token,
        notification: {
          title: 'Catatan Ditandai Penting!',
          body: `Catatan "${after.title}" sekarang berstatus penting.`
        }
      });
    }
  }
);
```

### Mengapa dikirim ke Device Token, bukan ke Topik (Topic)?
- Catatan bersifat **pribadi (privat)** milik masing-masing mahasiswa.
- Jika dikirim via *topic* (misalnya topic `/topics/notes`), maka semua pengguna aplikasi yang berlangganan topik tersebut akan menerima notifikasi tentang catatan pribadi orang lain.
- Oleh karena itu, notifikasi harus ditargetkan secara spesifik ke **Device Registration Token** milik perangkat pengguna yang bersangkutan.

---

## 6. Penjelasan Kode & Perubahan Penting di Praktikum 10

### 6.1. Pola Penulisan "Unawaited Write" pada Form Catatan (Kode 11.16)
Perhatikan potongan kode pada `lib/pages/note_form_page.dart`:
```dart
// Penulisan tidak di-await agar form langsung menutup dan UI responsif seketika
service.saveNote(title, content, important).catchError((e) {
  messenger.showSnackBar(
    SnackBar(content: Text('Gagal menyimpan catatan: $e')),
  );
});
Navigator.pop(context);
```
**Kenapa nggak di-`await`?**
Karena Cloud Firestore memiliki cache lokal offline (*local write pipeline*). Begitu fungsi `saveNote` dipanggil, Firestore SDK langsung menulis catatan tersebut ke cache lokal di memori/storage HP secara instan, sehingga `StreamBuilder` di `NotesPage` langsung menampilkan catatan tersebut tanpa jeda sepeser pun. 

Pengunggahan ke server Google berjalan di latar belakang (*background sync*). Jika operasi tersebut gagal karena ada pelanggaran aturan keamanan, blok `.catchError` akan menangkapnya dan memberi tahu pengguna.

### 6.2. Filter Query Catatan Penting tanpa Komposit Indeks (Kode 11.19)
Pada `lib/services/note_service.dart`:
```dart
Stream<QuerySnapshot<Map<String, dynamic>>> watchNotes({
  bool onlyImportant = false,
}) {
  if (onlyImportant) {
    // Tanpa orderBy('updatedAt') agar tidak membutuhkan composite index manual
    return _col.where('important', isEqualTo: true).snapshots();
  }
  return _col.orderBy('updatedAt', descending: true).snapshots();
}
```
**Mengapa tanpa `orderBy` saat filter aktif?**  
Di Firestore, jika kita menggabungkan klausa `.where()` pada field A dan `.orderBy()` pada field B, Firestore mewajibkan pembuatan **Composite Index** di Firebase Console. Untuk menghindari error `FAILED_PRECONDITION: The query requires an index`, kita cukup memfilter `important == true`, sedangkan pengurutan data terfilter dapat diatur dengan mudah di sisi aplikasi.

### 6.3. Tiga Kondisi Notifikasi FCM
| Kondisi Aplikasi | Status Sistem | Perilaku Notifikasi FCM |
| :--- | :--- | :--- |
| **Foreground** | Aplikasi sedang dibuka dan aktif di layar pengguna | Ditangkap oleh listener `FirebaseMessaging.onMessage`, lalu ditampilkan sebagai `SnackBar` di dalam aplikasi tanpa memunculkan notifikasi tray sistem. |
| **Background** | Aplikasi sedang diminimalkan (pengguna membuka aplikasi lain) | Ditangani langsung oleh OS (Android/iOS), memunculkan notifikasi standar di bilah status / notification tray. |
| **Terminated** | Aplikasi ditutup total / di-*kill* dari daftar *recent apps* | Ditangani langsung oleh OS melalui Google Play Services, notifikasi tray tetap muncul dan saat diklik akan meluncurkan aplikasi. |

---

## 7. Tabel Skenario Pengujian Lengkap (Sesuai Modul)

### Tabel 11.5: Skenario Pengujian Aplikasi Praktikum 10
| No | Skenario Pengujian | Hasil yang Diharapkan | Status |
| :-: | :--- | :--- | :-: |
| 1 | Jalankan aplikasi dalam keadaan belum login | `WelcomePage` tampil secara otomatis melalui kendali `AuthGate` | **Berhasil** |
| 2 | Registrasi dengan data valid (Nama, NIM, Email, Kata Sandi, Usia) | Langsung diarahkan ke `HomePage` dengan nama dan email sesuai; muncul pengguna baru pada tab Authentication dan dokumen di `users/{uid}` pada Firestore | **Berhasil** |
| 3 | Registrasi dengan email yang sudah pernah didaftarkan | Tampil SnackBar *"Email sudah terdaftar"* dan tetap berada di halaman Register | **Berhasil** |
| 4 | Tutup aplikasi lalu buka kembali | Aplikasi langsung membuka `HomePage` tanpa meminta login ulang (sesi login disimpan persisten oleh Firebase) | **Berhasil** |
| 5 | Keluar melalui menu Drawer dan lakukan konfirmasi dialog | Otomatis kembali ke `WelcomePage` secara reaktif oleh `AuthGate` tanpa navigasi manual | **Berhasil** |
| 6 | Login dengan kata sandi salah | Tampil pesan *"Email atau kata sandi salah"* dan tetap berada di `LoginPage` | **Berhasil** |
| 7 | Login dengan akun yang benar | `HomePage` terbuka dan menampilkan data profil lengkap yang diunduh dari Cloud Firestore | **Berhasil** |
| 8 | Ubah nama dan usia pada halaman Edit Profil | Profil di Beranda dan Drawer langsung berubah; dokumen `users/{uid}` di Firestore ter-update; kolom email terkunci (tidak bisa diubah) | **Berhasil** |
| 9 | Tambah Catatan Cloud baru | Catatan seketika muncul pada daftar di aplikasi tanpa perlu refresh (realtime) dan tersimpan di subkoleksi Firestore | **Berhasil** |
| 10 | Ubah judul catatan langsung dari Firebase Console | Tampilan daftar catatan pada aplikasi langsung berubah seketika berkat `StreamBuilder` | **Berhasil** |
| 11 | Tandai catatan sebagai penting (bintang) dan hapus catatan | Ikon bintang berubah statusnya; saat dihapus, catatan seketika hilang dari daftar aplikasi dan terhapus dari Console | **Berhasil** |
| 12 | Aktifkan mode pesawat (offline), lalu tambahkan catatan baru | Catatan tetap tampil di aplikasi dengan indikator data tersimpan di cache; saat mode pesawat dimatikan, catatan otomatis tersinkronisasi ke Console | **Berhasil** |
| 13 | Login menggunakan akun pengguna lain | Catatan cloud milik akun pertama sama sekali tidak terlihat (isolasi data terjamin) | **Berhasil** |
| 14 | Rules Playground: Baca data `users/{uid_lain}` sebagai pengguna terautentikasi | Permintaan ditolak (*Denied*) oleh Security Rules Firestore | **Berhasil** |
| 15 | Kirim notifikasi uji dari Firebase Console pada kondisi foreground, background, dan terminated | Foreground menampilkan SnackBar; Background dan Terminated memunculkan banner notifikasi sistem di status bar | **Berhasil** |

---

### Tabel 11.6: Pengujian Hasil Tugas Pengembangan Mandiri (Subbab 11.5)
| No | Skenario Pengujian Pengembangan Mandiri | Hasil yang Diharapkan | Status |
| :-: | :--- | :--- | :-: |
| 1 | Tekan tombol filter catatan penting di AppBar Catatan Cloud | Daftar hanya menampilkan catatan yang bertanda bintang (important: true) | **Berhasil** |
| 2 | Tandai catatan biasa menjadi penting saat filter sedang aktif | Catatan yang baru ditandai langsung ikut muncul ke dalam daftar tanpa perlu refresh | **Berhasil** |
| 3 | Matikan tombol filter catatan penting | Seluruh catatan (baik penting maupun biasa) tampil kembali terurut dari yang terbaru | **Berhasil** |
| 4 | Lupa kata sandi dengan memasukkan email terdaftar | Tampil SnackBar konfirmasi pengiriman tautan dan email pengaturan ulang kata sandi dikirim oleh Firebase | **Berhasil** |
| 5 | Lupa kata sandi dengan kolom email kosong | Tampil pesan peringatan *"Masukkan email terlebih dahulu"* dan tidak ada permintaan network yang dikirim | **Berhasil** |
| 6 | Rules Playground: Tulis catatan baru dengan field `title` kosong `""` | Penulisan ditolak (*Denied*) karena melanggar aturan `title.size() > 0` | **Berhasil** |
| 7 | Rules Playground: Tulis catatan valid oleh pemilik akun | Penulisan diizinkan (*Allowed*) sesuai aturan keamanan | **Berhasil** |
| 8 | Rules Playground: Baca catatan tanpa login (`request.auth == null`) | Permintaan ditolak (*Denied*) karena wajib terautentikasi | **Berhasil** |

---

## 8. Jawaban Lengkap & Mendalam untuk 5 Pertanyaan Analisis (Subbab 11.5.5)

Berikut adalah pembahasan ilmiah dan teknis untuk menjawab seluruh pertanyaan analisis pada laporan praktikum:

### Pertanyaan 1:
> **Jelaskan perbedaan mendasar antara Realtime Database dan Cloud Firestore, minimal dari sisi model data dan pola query!**

**Jawaban:**
1. **Model Data:**
   - **Realtime Database:** Menyimpan data sebagai satu pohon JSON raksasa tunggal (*single large JSON tree*). Struktur ini tidak memiliki skema kaku; jika kita mengambil data dari sebuah *node*, seluruh sub-node di bawahnya akan ikut terunduh secara rekursif (*cascading fetch*), yang dapat memboroskan bandwidth data jika datanya besar.
   - **Cloud Firestore:** Mengadopsi model **Document-Collection NoSQL**. Data dikelompokkan ke dalam dokumen-dokumen yang berada di dalam koleksi. Firestore bersifat *shallow fetch*: mengambil dokumen dari sebuah koleksi sama sekali tidak akan mengunduh subkoleksi yang ada di dalamnya, sehingga data tetap terisolasi dan penggunaan memori sangat efisien.
2. **Pola Query & Pengindeksan:**
   - **Realtime Database:** Kemampuan query-nya sangat terbatas. Kita hanya bisa mengurutkan atau memfilter berdasarkan satu properti (*single property*) dalam satu kali query. Pengindeksan harus didefinisikan secara manual di rules.
   - **Cloud Firestore:** Memiliki mesin query yang jauh lebih mutakhir. Firestore mendukung filter berantai (*chaining filters*), multi-field sorting, serta otomatis mengindeks setiap field tunggal secara default. Jika memerlukan query gabungan yang kompleks, Firestore menyediakan *Composite Indexing* yang menjamin performa query tetap $O(\log n)$ berapapun besarnya skala database.

---

### Pertanyaan 2:
> **Mengapa `AuthGate` memakai `authStateChanges()` dibandingkan berpindah halaman secara manual setelah login? Jelaskan pula apa yang terjadi pada sesi pengguna ketika aplikasi ditutup dan dibuka kembali!**

**Jawaban:**
1. **Reaktivitas `authStateChanges()` vs Navigasi Manual:**
   - Metode manual (seperti memanggil `Navigator.pushReplacement` di dalam `submitLogin` atau `submitLogout`) bersifat imperatif dan rentan terhadap ketidaksinkronan status (*state inconsistency*). Misalnya, jika sesi kedaluwarsa di server atau akun dinonaktifkan oleh admin, aplikasi tidak tahu dan tetap membuka halaman beranda.
   - `authStateChanges()` adalah sebuah **aliran data reaktif (`Stream<User?>`)** yang dipancarkan langsung oleh Firebase Auth SDK. Aliran ini otomatis memicu pembaruan seketika saat:
     - Pengguna baru berhasil login.
     - Pengguna menekan tombol keluar.
     - Token kedaluwarsa atau diperbarui di latar belakang.
     - Akun dihapus dari backend.
   - Dengan membungkus aplikasi di dalam `StreamBuilder(stream: authStateChanges())` pada `AuthGate`, arsitektur navigasi menjadi **deklaratif dan *single source of truth***. Kita tidak perlu lagi menulis kode navigasi manual di berbagai tempat; cukup ubah status autentikasi, maka UI seluruh aplikasi akan berpindah ke layar yang tepat secara otomatis.
2. **Kondisi Sesi Saat Aplikasi Ditutup dan Dibuka Kembali:**
   - Firebase Authentication SDK secara otomatis menyimpan kredensial token autentikasi (refresh token & JWT token) ke dalam penyimpanan aman lokal perangkat (seperti *EncryptedSharedPreferences* di Android dan *Keychain* di iOS).
   - Ketika aplikasi dimatikan total lalu dibuka kembali, SDK langsung membaca token dari penyimpanan lokal tersebut sebelum frame pertama digambar. Sesi pengguna tetap aktif, `authStateChanges()` segera memancarkan objek `User` yang valid, dan `AuthGate` langsung menampilkan `HomePage` tanpa menampilkan halaman login terlebih dahulu.

---

### Pertanyaan 3:
> **Mengapa catatan disimpan pada `users/{uid}/notes` dan bukan pada collection `notes` dengan field pemilik? Kaitkan dengan Security Rules dan kebutuhan indeks komposit!**

**Jawaban:**
1. **Penyederhanaan dan Keandalan Security Rules:**
   - Pada pola subkoleksi `users/{uid}/notes`, jalur dokumen (*path*) secara fisik sudah memuat identitas pemilik: `/users/{uid}/notes/{noteId}`. Aturan keamanannya cukup mengevaluasi `request.auth.uid == uid` dari variabel wildcard URL.
   - Sebaliknya, jika semua catatan dikumpulkan di koleksi datar `/notes`, Security Rules harus memeriksa isi *body* setiap dokumen: `resource.data.ownerId == request.auth.uid`. Pendekatan ini lebih rentan bocor dan tidak melindungi operasi *list/query* kecuali setiap query di aplikasi selalu menyertakan filter `where('ownerId', '==', uid)`.
2. **Kebutuhan Indeks Komposit (Composite Index):**
   - Di subkoleksi `users/{uid}/notes`, scope query secara alami terbatas pada satu pengguna saja (*collection-scoped query*). Kita bisa mengurutkan catatan berdasarkan `updatedAt` tanpa perlu indeks tambahan.
   - Jika disimpan di koleksi tunggal `/notes`, setiap kali pengguna ingin melihat catatan miliknya yang diurutkan berdasarkan waktu, Firestore wajib menjalankan query majemuk: `.where('ownerId', isEqualTo: uid).orderBy('updatedAt', descending: true)`. Query seperti ini **wajib** membuat *Composite Index* untuk setiap kombinasi filter dan sorting di Firebase Console. Hal ini menambah kompleksitas konfigurasi dan memperlambat waktu respons query.

---

### Pertanyaan 4:
> **Mengapa penulisan Firestore pada halaman form tidak di-await? Bandingkan dengan pendekatan draf dan sinkronisasi manual pada Praktikum 9!**

**Jawaban:**
1. **Alasan Tidak Di-`await` (*Unawaited Write*):**
   - Cloud Firestore SDK dirancang dengan arsitektur **Offline-First L2 Cache**. Ketika method `saveNote()` dipanggil tanpa `await`, SDK langsung menerapkan perubahan tersebut ke cache lokal di perangkat secara instan dalam hitungan milidetik.
   - Karena `NotesPage` berlangganan data melalui `snapshots()`, catatan baru tersebut langsung muncul seketika pada antarmuka pengguna tanpa ada *freeze* atau indikator loading yang mengganggu.
   - Pengiriman paket data ke server Google di cloud dilakukan secara asinkron di latar belakang (*background sync*). Jika operasi gagal atau dicegat Security Rules, penangan `.catchError(...)` akan menangkapnya tanpa mengunci alur navigasi form.
2. **Perbandingan dengan Praktikum 9 (SQLite Draf & Manual Sync):**
   - **Praktikum 9 (Manual Offline Sync):** Pengembang harus membangun seluruh infrastruktur *offline handling* sendiri secara manual: membuat tabel SQLite `drafts`, mencatat flag `synced = 0`, mendeteksi ketersediaan internet, membuat tombol "Sinkronisasi", dan menangani pengiriman data satu per satu ke REST API. Jika pengguna lupa menekan tombol sinkronisasi, data tidak akan terkirim.
   - **Praktikum 10 (Firestore Native Caching):** Seluruh proses penyimpanan lokal, antrean pengunggahan (*write queue*), deteksi jaringan, hingga sinkronisasi otomatis saat online ditangani sepenuhnya oleh **Firestore Client Engine**. Pengembang tidak perlu menulis kode SQLite tambahan sama sekali, sehingga kode aplikasi jauh lebih ringkas, aman, dan bebas dari *race condition*.

---

### Pertanyaan 5:
> **Mengapa kredensial Admin SDK tidak boleh disimpan di aplikasi, dan di mana Cloud Function dijalankan? Mengapa notifikasi catatan pribadi dikirim ke token pengguna dan bukan ke topik?**

**Jawaban:**
1. **Bahaya Menyimpan Admin SDK di Aplikasi:**
   - **Firebase Admin SDK** dirancang dengan hak istimewa tingkat tinggi (*privileged access*). Admin SDK **mengabaikan seluruh Security Rules** yang ada di Firebase! Siapapun yang memegang kunci privat (*service account key*) Admin SDK memiliki akses *super-user* tanpa batas untuk membaca, mengubah, atau menghapus seluruh database, menghapus semua akun pengguna di Authentication, dan memicu fungsi cloud.
   - Aplikasi mobile (APK/IPA) didistribusikan ke perangkat publik dan sangat mudah dibongkar (*reverse engineering* / dekompilasi dengan alat seperti JADX atau APKTool). Jika file kredensial Admin SDK disertakan di dalam aplikasi, peretas dapat dengan mudah mengekstraknya dan merusak seluruh infrastruktur backend proyek.
2. **Lokasi Eksekusi Cloud Functions:**
   - Cloud Functions dieksekusi di **lingkungan serverless backend yang aman milik Google Cloud Platform (GCP)** (menggunakan runtime terisolasi seperti Node.js atau Python). Lingkungan ini terproteksi rapat, hanya dapat diakses melalui otentikasi internal Google Cloud IAM, dan sama sekali terisolasi dari dunia luar.
3. **Pengiriman Notifikasi: Device Token vs Topik (Topic):**
   - **Device Token (FCM Registration Token):** Bersifat unik untuk setiap instalasi aplikasi pada perangkat pengguna tertentu. Notifikasi catatan pribadi wajib dikirim ke token perangkat pemiliknya agar pesan yang berisi konten privat hanya sampai ke layar pemilik catatan tersebut.
   - **Topik (FCM Topic):** Merupakan model siaran publik (*publish-subscribe broadcast*). Jika kita mengirim notifikasi ke sebuah topik (misalnya `/topics/catatan_penting`), maka **setiap pengguna** aplikasi yang terhubung ke topik tersebut akan menerima pesan yang sama. Mengirim notifikasi catatan privat ke topik adalah pelanggaran privasi data pengguna yang fatal (*data leak*).

---

## 9. Kesimpulan Praktikum 10

Praktikum 10 berhasil mengintegrasikan ekosistem backend cloud modern ke dalam aplikasi mobile Flutter:
1. **Firebase Authentication** memberikan sistem identitas yang sangat aman, menghilangkan kerentanan penyimpanan kata sandi lokal, dan menyederhanakan manajemen sesi melalui `AuthGate`.
2. **Cloud Firestore** menghadirkan pengalaman pengguna yang luar biasa responsif dengan *realtime updates* dan *offline persistence* tanpa membutuhkan konfigurasi database lokal yang rumit.
3. **Security Rules** dan **Cloud Functions Architecture** membuktikan pentingnya pemisahan antara hak akses klien (*least privilege*) dan operasi administratif backend (*Admin SDK*) demi menjaga integritas dan kerahasiaan data pengguna.
