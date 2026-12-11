# 🌐 CATATAN BELAJAR SANTAI PRAKTIKUM 8: KONSUMSI REST API & DATA CLOUD

Halo Akmal! Catatan ini dibuat khusus dengan **bahasa yang santai, lugas, tidak kaku, dan mudah dipahami**. Isinya merangkum seluruh konsep penting, penjelasan tabel modul, rincian kodingan yang sudah diubah/dibuat, hingga jawaban lengkap pertanyaan analisis agar kamu siap 100% menghadapi dosen maupun menyusun laporan praktikum.

---

## 🧐 1. Pengantar: Apa Bedanya Praktikum 7 vs Praktikum 8?

* **Di Praktikum 7 (Memori Lokal HP / RAM):**  
  Semua data (akun, riwayat, tema) cuma tersimpan di memori sementara aplikasi (*RAM HP*). Begitu aplikasi ditutup atau di-restart (*hot restart*), datanya langsung hilang kembali ke awal.
* **Di Praktikum 8 (Data Cloud / Server Internet):**  
  Aplikasi kita sekarang terhubung ke **dunia luar (Internet)** menggunakan **REST API**. Aplikasi mengambil 100 data postingan dari server cloud (JSONPlaceholder), menampilkannya di layar, dan bisa mengirimkan postingan baru ke server.

---

## 📚 2. PENJELASAN LENGKAP TABEL KONSEP MODUL

### A. Tabel 9.2: Konsep dalam Konsumsi API
| Konsep | Penjelasan Santai & Fungsinya | Letak File & Contoh Kodenya di Project |
| :--- | :--- | :--- |
| **Endpoint** | **Alamat URL spesifik** di server tujuan kita. Contohnya: `https://jsonplaceholder.typicode.com/posts`. Ibaratnya seperti alamat rumah lengkap si penyedia data. | **File:** `lib/services/api_service.dart`<br>• Baris 10: `static const _baseUrl = 'https://jsonplaceholder.typicode.com';`<br>• Baris 16: `Uri.parse('$_baseUrl/posts')` |
| **Request & Response** | **Surat tanya-jawab lewat internet**. HP kita mengirim *Request* (permintaan) ke server, lalu server menjawab dengan *Response* yang berisi status sukses/gagal beserta data yang diminta. | **File:** `lib/services/api_service.dart`<br>• Baris 15: `final response = await http.get(...)`<br>• Baris 33: `final response = await http.post(...)` |
| **jsonDecode / jsonEncode** | **Penerjemah bahasa**. Server internet mengirim data berupa teks panjang (*JSON String*). Fungsi `jsonDecode` menerjemahkannya jadi objek Map/List di Dart. Sebaliknya, `jsonEncode` mengubah data Dart kita jadi teks JSON sebelum dikirim ke server. | **File:** `lib/services/api_service.dart`<br>• Baris 24: `jsonDecode(response.body) as List<dynamic>`<br>• Baris 37: `body: jsonEncode({'title': title, ...})` |
| **Model & fromJson** | **Cetakan data yang aman (*Type-Safe*)**. Daripada kita panggil manual `data['title']` yang rawan typo, kita buatkan class `Post`. Method `Post.fromJson` bertugas memindahkan isi JSON ke variabel class yang jelas tipe datanya (int, String). | **File:** `lib/models/post.dart`<br>• Baris 16: `factory Post.fromJson(Map<String, dynamic> json)`<br>• Baris 26: `Map<String, dynamic> toJson()` |
| **Future** | **Janji / Tiket Antrean**. Mengambil data lewat internet itu butuh waktu (bisa 1–3 detik). Objek `Future` ibarat struk nomor antrean: datanya belum ada sekarang, tapi dijanjikan bakal datang di masa mendatang (bisa sukses atau gagal/error). | **File:** `lib/services/api_service.dart`<br>• Baris 14: `Future<List<Post>> fetchPosts()`<br>**File:** `lib/pages/posts_page.dart`<br>• Baris 21: `late Future<List<Post>> _futurePosts;` |
| **async & await** | **Bekerja santai tanpa membekukan layar HP**. Kata kunci `async` menandai fungsi yang butuh proses tunggu. Kata kunci `await` menyuruh sistem: *"Tunggu data internet sampai selesai ya, tapi jangan bikin tombol atau animasi di layar HP macet (*freeze*)"*. | **File:** `lib/services/api_service.dart`<br>• Baris 14-15: `fetchPosts() async { await http.get(...) }`<br>**File:** `lib/pages/create_post_page.dart`<br>• Baris 31: `_submit() async { await _api.createPost(...) }` |
| **FutureBuilder** | **Widget pintar bunglon**. Widget ini otomatis mengubah tampilannya sendiri sesuai fase kedatangan data internet: saat masih nunggu dia tampilkan muter-muter (*loading*), kalau internet mati dia tampilkan tombol coba lagi (*error*), dan kalau data sampai dia tampilkan daftar list (*data*). | **File:** `lib/pages/posts_page.dart`<br>• Baris 66-150:<br>`FutureBuilder<List<Post>>(`<br>`  future: _futurePosts,`<br>`  builder: (context, snapshot) { ... }`<br>`)` |
| **Timeout** | **Batas waktu menyerah**. Jika sinyal HP jelek atau server mati, kita pasang batas waktu (misal 10 detik). Kalau lewat 10 detik belum ada jawaban, aplikasi langsung stop menunggu dan memberi tahu pengguna bahwa koneksi bermasalah. | **File:** `lib/services/api_service.dart`<br>• Baris 17: `.timeout(const Duration(seconds: 10))` pada request GET<br>• Baris 43: `.timeout(const Duration(seconds: 10))` pada request POST |
| **ApiService** | **Kantor kurir khusus jaringan**. Kode untuk menghubungi internet dipisahkan ke file tersendiri (`api_service.dart`). Jadi widget tampilan tidak perlu pusing memikirkan cara data diambil. | **File:** `lib/services/api_service.dart` (Seluruh class arsitektur service)<br>Dipanggil di:<br>• `lib/pages/posts_page.dart` (baris 18: `final _api = ApiService();`)<br>• `lib/pages/create_post_page.dart` (baris 20: `final _api = ApiService();`) |

---

### B. Tabel 9.3: Metode HTTP dan Kode Status
| Item | Kode Status & Keterangan |
| :--- | :--- |
| **GET** | Mengambil data dari server. Respons sukses umumnya **200 OK**. |
| **POST** | Mengirim dan membuat data baru di server. Respons sukses umumnya **201 Created**. |
| **PUT / PATCH** | Mengubah / memperbarui data yang sudah ada di server. |
| **DELETE** | Menghapus data dari server. |
| **400 / 401 / 404** | **Kesalahan dari sisi klien (HP kita)**. `400` data tidak valid, `401` belum login, `404` alamat endpoint tidak ditemukan. |
| **500** | **Kesalahan server internal**. Server tujuan yang sedang rusak atau mengalami error di database mereka. |

---

### C. Tabel 9.4: Kondisi Tampilan pada FutureBuilder
FutureBuilder menangani 4 kemungkinan kondisi:
1. **Loading** (`ConnectionState.waiting`): Menampilkan animasi lingkaran putar (`CircularProgressIndicator`).
2. **Error** (`snapshot.hasError`): Menampilkan pesan error dan tombol "Coba lagi".
3. **Kosong** (`posts.isEmpty`): Menampilkan teks *"Data kosong"*.
4. **Data** (`snapshot.hasData`): Menampilkan daftar data ke dalam `ListView.builder`.

---

## 🛠️ 3. RANGKUMAN KODE YANG DIBUAT & DIUBAH (Lengkap dengan Tanda)

Semua kode di project sudah diberi tanda komentar `// ===== PRAKTIKUM 8: ... =====`. Berikut rinciannya:

### 1. `pubspec.yaml` *(Diperbarui)*
Menambahkan library HTTP resmi dari Flutter:
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.5+1
  # ===== PRAKTIKUM 8: Ditambahkan package http untuk konsumsi REST API =====
  http: ^1.6.0
```

### 2. `android/app/src/main/AndroidManifest.xml` *(Diperbarui)*
Menambahkan izin agar aplikasi Android diizinkan mengakses internet:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- ===== PRAKTIKUM 8: Izin Akses Jaringan Internet ===== -->
    <uses-permission android:name="android.permission.INTERNET" />
    <application ...
```

### 3. `lib/models/post.dart` *(File Baru - Kode 9.1)*
Class model untuk menampung satu item postingan dari JSONPlaceholder:
```dart
class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  const Post({required this.userId, required this.id, required this.title, required this.body});

  // factory fromJson: mengubah Map JSON dari server menjadi Object Post
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  // toJson: mengubah Object Post jadi Map JSON saat mau dikirim (POST)
  Map<String, dynamic> toJson() => {
    'userId': userId,
    'title': title,
    'body': body,
  };
}
```

### 4. `lib/services/api_service.dart` *(File Baru - Kode 9.2 & 9.6)*
Class yang memisahkan semua fungsi komunikasi jaringan:
* `fetchPosts()`: Melakukan HTTP GET ke `/posts` dengan `timeout(10 detik)`, cek status `200`, lalu memetakan JSON ke `List<Post>`.
* `createPost(title, body)`: Melakukan HTTP POST ke `/posts`, menyertakan header JSON dan body JSON, cek status `201`, lalu mengembalikan objek `Post` yang baru dibuat.

### 5. `lib/state/account_state.dart` *(Diperbarui - Kode 9.7)*
Menambahkan method publik agar aktivitas pembuatan post dari cloud bisa dicatat ke riwayat aplikasi:
```dart
  // ===== PRAKTIKUM 8 (Kode 9.7): Mencatat aktivitas dari luar class =====
  void recordActivity(String message) {
    _addActivity(message);
    notifyListeners();
  }
```

### 6. `lib/pages/posts_page.dart` *(File Baru - Kode 9.3, 9.9, & 9.10)*
Halaman utama Data Cloud yang memiliki fitur:
1. `_futurePosts = _api.fetchPosts();` disimpan di `initState()` (hanya diambil 1 kali saat buka halaman).
2. Tampilan bunglon `FutureBuilder` menangani loading, error, data kosong, dan daftar data.
3. Fitur tarik ke bawah untuk memuat ulang (*Pull to Refresh*) menggunakan `RefreshIndicator`.
4. Tombol tambah post di pojok kanan bawah (`FloatingActionButton.extended`).
5. **Fitur Pencarian Lokal (Pengembangan Mandiri):** Kotak pencarian judul yang langsung menyaring list di memori HP tanpa perlu request ulang ke server!

### 7. `lib/pages/post_detail_page.dart` *(File Baru - Kode 9.5)*
Halaman detail untuk membaca postingan secara lengkap (ID, User ID, Judul, dan Isi Postingan) yang dikirim lewat parameter constructor.

### 8. `lib/pages/create_post_page.dart` *(File Baru - Kode 9.8)*
Halaman form untuk membuat postingan baru:
* Validasi input (Judul min 3 karakter, Isi min 10 karakter).
* Status `_isSending` untuk menonaktifkan tombol dan menampilkan animasi loading kecil.
* Integrasi Provider: memanggil `context.read<AccountState>().recordActivity(...)` saat sukses `201`.
* Menampilkan SnackBar hijau dengan ID post baru lalu kembali ke halaman sebelumnya (`navigator.pop()`).

### 9. `lib/pages/home_page.dart` *(Diperbarui - Kode 9.4)*
Menambahkan menu navigasi *"Data Cloud"* dengan icon awan (`Icons.cloud`) di dalam Drawer, tepat di bawah menu Riwayat Aktivitas.

---

## 🔍 4. PENJELASAN PENGEMBANGAN MANDIRI (Pencarian Lokal)

Di subbab 9.5, kita menambahkan kotak pencarian judul di halaman Data Cloud.
* Saat kita mengetik huruf di kolom pencarian, dipanggil `setState(() => _query = value)`.
* **Kenapa tidak ada request baru ke internet?**  
  Karena `_futurePosts` **tidak dipanggil ulang**. Data 100 post sudah aman tersimpan di variabel `snapshot.data`. Flutter hanya menjalankan fungsi filter ringan di memori RAM:
  ```dart
  final posts = all.where((p) => p.title.toLowerCase().contains(_query)).toList();
  ```
* Keuntungannya: Pencarian terasa super kilat (*instant/realtime*) dan tidak memboroskan kuota internet pengguna!

---

## 📝 5. JAWABAN LENGKAP PERTANYAAN ANALISIS (Subbab 9.5.4)

### ❓ Pertanyaan 1:
**Jelaskan hubungan antara Future, async, await, dan FutureBuilder dalam alur pengambilan data dari API!**
* **Jawaban:**
  * `Future` adalah objek penampung nilai yang saat ini belum ada karena proses jaringannya masih berjalan.
  * `async` dipasang pada method fungsi untuk memberitahu bahwa di dalamnya ada proses yang membutuhkan waktu tunggu.
  * `await` digunakan di depan pemanggilan API agar baris kode berikutnya tidak dijalankan sebelum data respons dari server benar-benar diterima, tanpa membuat antarmuka aplikasi macet.
  * `FutureBuilder` adalah widget yang menerima `Future` tersebut dan secara otomatis memantau statusnya (*waiting*, *error*, atau *done*). Begitu data tiba, `FutureBuilder` langsung menggambar tampilan yang sesuai ke layar.

### ❓ Pertanyaan 2:
**Mengapa Future disimpan pada `initState()` dan tidak dipanggil langsung di dalam `build()`? Jelaskan dampaknya pada jumlah request yang terlihat di DevTools!**
* **Jawaban:**
  * Method `build()` di Flutter dapat dipanggil berulang kali (misalnya saat orientasi layar berubah, keyboard muncul/tutup, atau ada widget lain yang memicu rebuild).
  * Jika `fetchPosts()` dipanggil langsung di dalam `build()`, maka **setiap kali layar digambar ulang, aplikasi akan mengirimkan request HTTP baru ke server secara terus-menerus**. Di DevTools Network akan terlihat banjir request yang tidak ada habisnya (*infinite request flood*), memboroskan kuota dan membebani server.
  * Dengan menyimpannya di `initState()`, request hanya dikirim **satu kali saja** saat halaman pertama kali dibuka.

### ❓ Pertanyaan 3:
**Apakah fitur pencarian lokal melakukan request baru ke server? Jelaskan berdasarkan hasil pengamatan Anda!**
* **Jawaban:**
  * **Tidak sama sekali.**
  * Berdasarkan pengamatan pada tab **DevTools Network**, saat kita mengetik di kolom pencarian, tidak ada satupun entri request baru yang muncul.
  * Hal ini terjadi karena `setState()` pada kotak pencarian hanya mengubah variabel string `_query`. Penyaringan data dilakukan menggunakan method `.where()` langsung pada list data yang sudah ada di memori lokal (*client-side filtering*).

### ❓ Pertanyaan 4:
**Mengapa `fetchPosts` memeriksa status 200, sedangkan `createPost` memeriksa status 201?**
* **Jawaban:**
  * Sesuai standar spesifikasi protokol HTTP (RESTful API):
    * **Status 200 (OK):** Merupakan kode status standar untuk permintaan pembacaan data (**GET**) yang berhasil ditemukan dan dikembalikan oleh server.
    * **Status 201 (Created):** Merupakan kode status standar untuk permintaan pembuatan data baru (**POST**) yang menandakan bahwa resource baru telah berhasil dibuat dan disimpan di server.

### ❓ Pertanyaan 5:
**Case method: Pada Praktikum 7 data akun dikelola oleh `AccountState`. Rancang `PostsState` berbasis `ChangeNotifier` yang menyimpan status loading, error, dan daftar post sehingga halaman tidak lagi memakai FutureBuilder. Jelaskan keuntungan dan kerugiannya!**
* **Jawaban:**
  1. **Rancangan Class `PostsState`:**
     ```dart
     enum PostStatus { initial, loading, success, error }

     class PostsState extends ChangeNotifier {
       final ApiService _api = ApiService();
       List<Post> _posts = [];
       PostStatus _status = PostStatus.initial;
       String? _errorMessage;

       List<Post> get posts => _posts;
       PostStatus get status => _status;
       String? get errorMessage => _errorMessage;

       Future<void> loadPosts() async {
         _status = PostStatus.loading;
         notifyListeners();
         try {
           _posts = await _api.fetchPosts();
           _status = PostStatus.success;
         } catch (e) {
           _status = PostStatus.error;
           _errorMessage = e.toString();
         }
         notifyListeners();
       }
     }
     ```
  2. **Keuntungan:**
     * **State Bersifat Global & Awet (Persistent):** Jika pengguna berpindah ke halaman lain lalu kembali lagi ke halaman Posts, data tidak perlu di-fetch ulang dari server karena tersimpan di `PostsState`.
     * **Arsitektur Lebih Bersih:** Tampilan UI benar-benar bebas dari logika jaringan (*Separation of Concerns*).
     * **Kemudahan Testing:** Logika pengambilan data dan status error dapat diuji melalui unit test tanpa memerlukan context UI Flutter.
  3. **Kerugian:**
     * **Kode Lebih Panjang (*Boilerplate*):** Harus menulis enum status, getter, setter, dan mendaftarkannya ke `MultiProvider`.
     * **Manajemen Memori:** Data list post akan terus tersimpan di memori aplikasi selama provider aktif kecuali dibersihkan secara manual.

---

## 🎯 6. Panduan Pengujian & Simulasi Demo ke Dosen (Tabel 9.5 & 9.6)

Urutan lancar saat kamu mendemonstrasikan ke dosen:
1. **Login ke Aplikasi:** Masuk ke Beranda. Buka Drawer samping, klik menu **Data Cloud**.
2. **Lihat Loading & 100 Data:** Tunjukkan animasi loading sebentar, lalu muncul 100 data post dengan avatar nomor id di sebelah kiri.
3. **Uji Tarik Layar (Refresh):** Tarik layar dari atas ke bawah (*pull to refresh*), tunjukkan animasi putar refresh berjalan mulus.
4. **Buka Detail Post:** Klik salah satu post, tunjukkan halaman detail terbuka menampilkan User ID, Judul lengkap, dan Isi post. Tekan tombol Back, halaman list tidak loading ulang!
5. **Uji Pencarian Lokal:** Ketikkan sebuah kata di kolom cari (misal: `"qui"`). Tunjukkan data langsung terfilter seketika. Ketik kata ngawur sampai muncul *"Tidak ada hasil"*. Hapus teks cari, 100 data tampil kembali.
6. **Uji Buat Post (POST):** Klik tombol **Buat Post** di pojok kanan bawah. Masukkan judul dan isi. Klik **Kirim**. Tunjukkan tombol berubah jadi loading kecil, lalu muncul SnackBar hijau bertuliskan *"Berhasil (201). Post dibuat dengan id 101"*.
7. **Cek Riwayat Aktivitas:** Buka Drawer, klik **Riwayat Aktivitas**. Tunjukkan entri paling atas tertulis `[HH:mm] Membuat post (id 101)`.
8. **Uji Skenario Error (Bila diminta dosen):**
   * Putuskan koneksi internet di emulator, klik Coba lagi -> Tampil pesan error jaringan dan tombol "Coba lagi".
   * Nyalakan internet kembali, klik Coba lagi -> Data kembali muncul normal.

