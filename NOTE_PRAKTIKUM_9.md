# 💾 CATATAN BELAJAR SANTAI PRAKTIKUM 9: PENYIMPANAN DATA LOKAL (SHARED PREFERENCES & SQLITE)

Halo Akmal! Catatan ini sengaja ditulis dengan **bahasa yang santai, gampang dimengerti, penuh analogi, dan tidak kaku**, biar kamu paham luar dalam tentang cara kerja penyimpanan data lokal di Flutter. Catatan ini siap jadi pegangan kamu saat ditanya dosen atau pas bikin laporan praktikum!

---

## 🧐 1. Evolusi Aplikasi Kita: Dari Praktikum 7, 8, sampai 9

Biar kebayang gambaran besarnya:

* **Di Praktikum 7 (Memori RAM Sementara):**  
  Data akun, profil, dan tema cuma disimpan di memori sementara HP (*state Provider*). Begitu aplikasi ditutup paksa atau di-restart, **semua datanya langsung lenyap kembali ke nol**.
* **Di Praktikum 8 (Data Cloud REST API):**  
  Aplikasi sudah bisa mengambil data dari internet (JSONPlaceholder). Tapi masalahnya: **kalau HP masuk mode pesawat atau internet mati, aplikasi langsung error dan layarnya kosong melompong**.
* **Di Praktikum 9 (Penyimpanan Lokal & Offline-First):**  
  Aplikasi kita sekarang punya **Brankas & Lemari Arsip di dalam HP**!
  * Pengaturan simpel (Mode Gelap & NIM terakhir) disimpan di **SharedPreferences**.
  * Data terstruktur (Akun mahasiswa, Cache 100 post, dan Draf yang gagal kirim) disimpan di **Database SQLite (`sqflite`)**.
  * Hasilnya: Aplikasi sekarang berstatus **Offline-First**! Mau internet mati, aplikasi tetap bisa dibuka, postingan tetap bisa dibaca dari cache, dan kalau bikin postingan baru saat offline, postingan itu otomatis disimpan sebagai **Draf** dan bisa disinkronkan saat online kembali. Keren banget kan?

---

## 📚 2. KAMUS KONSEP & PENJELASAN TABEL MODUL

### A. Tabel 10.2: Konsep dalam Penyimpanan Data Lokal

| Konsep | Penjelasan Santai & Fungsinya | Contoh Kodenya di Project |
| :--- | :--- | :--- |
| **Key-Value Storage** | **Kotak catatan label tempel**. Menyimpan data simpel berpasangan antara kunci (*Key*) dan nilai (*Value*). Cocok untuk data satuan seperti boolean, int, atau string. | `_prefs.setBool('dark_mode', true)` |
| **SharedPreferencesAsync** | Versi modern dari `shared_preferences` di mana proses simpan dan bacanya berjalan secara non-blocking (*asynchronous*), jadi layar HP tidak akan tersendat saat membaca preferensi. | Di file `lib/storage/settings_storage.dart` |
| **SQLite** | **Lemari arsip database relasional** mini yang tertanam langsung di dalam file HP kita. Mendukung pembuatan tabel, kolom, baris data, dan pencarian cepat. | Database `profil_mahasiswa.db` dengan tabel `users`, `posts_cache`, dan `drafts`. |
| **sqflite** | Package resmi Flutter untuk berkomunikasi dengan database SQLite (membuka database, query SQL, insert, update, dan delete). | Di file `lib/storage/database_helper.dart` |
| **CRUD** | Singkatan dari 4 aksi dasar data: **C**reate (tambah data), **R**ead (baca data), **U**pdate (ubah data), dan **D**elete (hapus data). | `insertUser`, `getUsers`, `updateUser`, `clearCachedPosts`. |
| **Versi Database & Migrasi** | Angka versi (`version: 1`). Kalau di masa depan kita mau menambah kolom baru pada tabel yang sudah ada di HP user, kita cukup menaikkan versinya ke `version: 2` dan menulis perintah SQL di `onUpgrade`. | Parameter `version` di `openDatabase(...)`. |
| **Parameterized Query** | **Penulisan query anti-hacker**. Menggunakan tanda tanya (`where: 'nim = ?'`) dan nilai aslinya ditaruh di `whereArgs: [user.nim]`. Ini memisahkan perintah SQL dari input pengguna agar aman dari serangan **SQL Injection**. | `db.update('users', ..., where: 'nim = ?', whereArgs: [user.nim])` |
| **Cache Lokal** | **Salinan fotokopi data server**. Data 100 post dari cloud difotokopi dan disimpan di HP. Jadi pas internet mati, aplikasi tinggal membuka fotokopi tersebut. | Tabel `posts_cache` di SQLite. |
| **Offline-First** | **Filosofi antarmuka mandiri**. Layar HP selalu mengutamakan menampilkan data lokal terlebih dahulu agar pengguna tidak menunggu lama. Internet dipakai untuk memperbarui data saat sinyal tersedia. | Di file `lib/services/post_repository.dart` |
| **Pending / Synced** | **Status pengiriman barang**. Draf yang belum berhasil terkirim ke cloud diberi tanda `synced = 0` (*pending*). Begitu internet nyala dan berhasil terkirim, statusnya diubah jadi `synced = 1`. | Kolom `synced` di tabel `drafts`. |
| **Repository Pattern** | **Pintu satu atap**. Class penghubung yang menggabungkan internet (`ApiService`) dan database lokal (`DatabaseHelper`). Widget halaman tidak perlu pusing memikirkan data diambil dari mana, cukup panggil `repo.loadPosts()`. | Class `PostRepository` di `lib/services/post_repository.dart`. |

---

### B. Tabel 10.3: Memilih Jenis Penyimpanan yang Tepat

| Jenis Penyimpanan | Kapan Harus Dipakai? | Contoh di Aplikasi Kita |
| :--- | :--- | :--- |
| **`shared_preferences`** | Untuk data pengaturan tunggal/sederhana yang strukturnya tidak rumit dan jarang berubah. | Pilihan **Mode Gelap** dan **NIM Terakhir** yang dipakai login. |
| **`SQLite` (`sqflite`)** | Untuk kumpulan data banyak yang berulang, butuh tabel, punya banyak kolom, dan butuh disaring/diurutkan. | Tabel **Akun Pengguna** (`users`), **Cache Post** (`posts_cache`), dan **Draf Post** (`drafts`). |
| **Memori RAM (Provider)** | Untuk data sementara yang memang boleh hilang begitu aplikasi ditutup. | **Riwayat Aktivitas** jam dan **Akun yang Sedang Aktif Login** (`currentUser`). |

---

### C. Tabel 10.4: Alur 5 Langkah Offline-First pada PostRepository

1. **Layar Meminta Data:** Halaman `PostsPage` memanggil perintah `_repo.loadPosts()`.
2. **Coba Hubungi Server:** Repository mencoba mengambil data terbaru lewat internet (`_api.fetchPosts()`) dengan batas waktu 10 detik.
3. **Jika Internet Nyala (Sukses):** Data dari server langsung disimpan menimpa cache lama di SQLite (`posts_cache`), lalu ditampilkan di layar secara bersih tanpa banner.
4. **Jika Internet Mati & Ada Cache:** Repository menangkap error jaringan, lalu segera membaca data dari tabel `posts_cache`. Tampilan memunculkan **MaterialBanner kuning bertuliskan: *"Mode offline: menampilkan data tersimpan"***.
5. **Jika Internet Mati & Cache Kosong:** Error dilempar ke UI sehingga `FutureBuilder` menampilkan layar error dan tombol *"Coba lagi"*.

---

## 🔑 2.5. KUPAS TUNTAS SHARED PREFERENCES (APA, CARA KERJA, & DI MANA LETAK KODENYA?)

Biar kamu makin mantap pas ditanya dosen: *"Mas Akmal, di aplikasi ini SharedPreferences dipakai buat apa aja dan kodenya ada di file mana?"*, ini rangkuman super jelasnya!

### 💡 Apa Itu SharedPreferences Secara Gampang?
* **Analogi:** Bayangkan SharedPreferences itu seperti **buku saku kecil** di HP kamu. Isinya cuma catatan label pendek berpasangan: `kunci (key) = nilai (value)`.
* **Kapan Harus Dipakai:** Untuk data setelan/preferensi pengguna yang ukurannya kecil dan bukan berbentuk tabel panjang. Di aplikasi kita ada 2 hal:
  1. Status Mode Gelap: key `'dark_mode'` dengan value boolean (`true` / `false`).
  2. Nomor NIM Terakhir Login: key `'last_nim'` dengan value String (contoh: `'241011124'`).
* **Kenapa di Modul 9 Pakai `SharedPreferencesAsync` (Bukan yang Lama)?**  
  Pada versi lawas, orang memakai `SharedPreferences.getInstance()` yang memuat seluruh data ke memori RAM sekaligus (*blocking*). Di Modul 9 (Flutter versi modern), kita memakai `SharedPreferencesAsync()` yang berjalan secara **non-blocking / asynchronous**. Keunggulannya: memori HP lebih hemat dan antarmuka aplikasi tidak akan patah-patah (*stutter*) saat membaca data setelan.
* **Tipe Data yang Didukung:** `bool`, `String`, `int`, `double`, dan `List<String>`.

---

### 📍 PETA LETAK KODE SHARED PREFERENCES DI PROJECT KITA:

Di project kita, kode SharedPreferences bekerja sama di **5 file berbeda**:

#### 1. File Pusat Pembungkus: `lib/storage/settings_storage.dart`
[Buka file: settings_storage.dart](file:///c:/akmal%20project/third_project/pertemuan_ketiga/lib/storage/settings_storage.dart)  
Di file inilah class `SharedPreferencesAsync` diinisialisasi dan dibungkus menjadi class pembantu (*service layer*):
```dart
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  // Inisialisasi SharedPreferencesAsync non-blocking
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // 1. Simpan & Baca Mode Gelap (Tipe: boolean)
  Future<void> setDarkMode(bool value) => _prefs.setBool('dark_mode', value);
  Future<bool> getDarkMode() async => await _prefs.getBool('dark_mode') ?? false;

  // 2. Simpan, Baca, & Hapus NIM Terakhir (Tipe: String)
  Future<void> setLastNim(String nim) => _prefs.setString('last_nim', nim);
  Future<String?> getLastNim() => _prefs.getString('last_nim');
  Future<void> clearLastNim() => _prefs.remove('last_nim');
}
```
* **Fungsinya:** Sebagai "pintu tunggal". Halaman lain tidak perlu mengutak-atik `_prefs` langsung, cukup memanggil method simpel di atas.

---

#### 2. File State Tema: `lib/state/theme_state.dart`
[Buka file: theme_state.dart](file:///c:/akmal%20project/third_project/pertemuan_ketiga/lib/state/theme_state.dart)  
Menghubungkan SharedPreferences dengan state management Provider tema aplikasi:
* **Saat Aplikasi Startup (`load()`):**
  ```dart
  Future<void> load() async {
    _isDark = await _storage.getDarkMode(); // <-- Baca preferensi tersimpan
    notifyListeners();
  }
  ```
* **Saat Pengguna Menggeser Saklar Tema (`setDark()`):**
  ```dart
  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners();
    await _storage.setDarkMode(value); // <-- Simpan pilihan baru ke HP!
  }
  ```
* **Fungsinya:** Begitu kamu geser saklar di Drawer atau halaman Pengaturan, nilai barunya langsung ditulis permanen ke memori HP.

---

#### 3. File Titik Masuk Utama: `lib/main.dart`
[Buka file: main.dart](file:///c:/akmal%20project/third_project/pertemuan_ketiga/lib/main.dart)  
Memuat SharedPreferences **sebelum** layar antarmuka pertama digambar:
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Wajib agar plugin native siap digunakan

  final account = AccountState(seedAccount: MyApp.sampleUser);
  final theme = ThemeState(SettingsStorage());
  
  // Baca SharedPreferences & SQLite SEBELUM runApp()!
  await Future.wait([account.load(), theme.load()]);

  runApp(
    MultiProvider(...),
  );
}
```
* **Fungsinya:** Mencegah fenomena *UI Flickering* (layar berkedip). Jika kamu mengatur tema gelap, aplikasi langsung berwarna hitam sejak detik pertama dibuka, tidak menyilaukan mata.

---

#### 4. File Halaman Login: `lib/pages/login_page.dart`
[Buka file: login_page.dart](file:///c:/akmal%20project/third_project/pertemuan_ketiga/lib/pages/login_page.dart)  
Fitur mengingat NIM yang terakhir kali dipakai login:
* **Saat Form Login Pertama Kali Terbuka (`_loadLastNim()` di `initState`):**
  ```dart
  Future<void> _loadLastNim() async {
    final lastNim = await _storage.getLastNim(); // <-- BACA DARI SHARED PREFERENCES
    if (lastNim != null && mounted) {
      _nimController.text = lastNim; // Otomatis mengisi kolom input NIM!
    }
  }
  ```
* **Saat Tombol Masuk Diklik (`submitLogin()`):**
  ```dart
  // Begitu login berhasil, simpan NIM yang diketik ke SharedPreferences
  await _storage.setLastNim(_nimController.text);
  ```
* **Fungsinya:** Memudahkan pengguna agar tidak perlu mengetik ulang nomor NIM setiap kali membuka form Login.

---

#### 5. File Halaman Pengaturan: `lib/pages/settings_page.dart`
[Buka file: settings_page.dart](file:///c:/akmal%20project/third_project/pertemuan_ketiga/lib/pages/settings_page.dart)  
Fitur Tugas Mandiri untuk melihat NIM tersimpan dan menghapusnya:
* **Saat Halaman Pengaturan Dimuat (`_load()`):**
  ```dart
  final nim = await _storage.getLastNim(); // Tampilkan info: "NIM tersimpan: 241011124"
  ```
* **Saat Tombol "Lupakan NIM Tersimpan" Diklik (`_forgetNim()`):**
  ```dart
  Future<void> _forgetNim() async {
    await _storage.clearLastNim(); // <-- MENGHAPUS KEY 'last_nim' DARI HP
    await _load();
  }
  ```
* **Fungsinya:** Menjaga privasi pengguna jika ingin menghapus jejak NIM dari HP tersebut.

---

## 🛠️ 3. BEDAH KODE PER FILE & PENANDA PRAKTIKUM 9

Semua baris kodingan baru di project sudah diberi tanda komentar `// ===== PRAKTIKUM 9: ... =====`. Berikut rangkuman lengkapnya:

### 1. `lib/models/draft.dart` *(File Baru - Kode 10.6)*
Menampung postingan yang dibuat pengguna saat kondisi offline:
* Memiliki atribut: `id`, `title`, `body`, `createdAt`, dan `synced`.
* **Trik SQLite:** SQLite tidak memiliki tipe data `boolean`. Maka saat di-`toMap()`, nilai `synced` diubah jadi angka: `synced ? 1 : 0`. Sebaliknya saat `fromMap()`, angka `1` diubah kembali jadi boolean `true`.

### 2. `lib/models/user.dart` & `post.dart` *(Diperbarui - Kode 10.4 & 10.5)*
Menambahkan dua method penting untuk SQLite:
* `toMap()`: Mengubah objek Dart menjadi Map key-value agar bisa di-insert ke tabel SQLite.
* `fromMap()`: Membaca baris tabel SQLite dan menyusunnya kembali menjadi objek Dart. Di `post.dart`, kolom SQL memakai gaya `user_id` (*snake_case*).

### 3. `lib/storage/settings_storage.dart` *(File Baru - Kode 10.1)*
Class khusus untuk mengelola `SharedPreferencesAsync`:
* `setDarkMode(bool)` & `getDarkMode()`: Menyimpan preferensi tema gelap.
* `setLastNim(String)`, `getLastNim()`, dan `clearLastNim()`: Mengingat dan melupakan NIM terakhir yang dipakai login.

### 4. `lib/storage/database_helper.dart` *(File Baru - Kode 10.7)*
Pusat pengendali SQLite dengan pola **Singleton** (`DatabaseHelper.instance`):
* `_open()`: Membuat file `profil_mahasiswa.db` dan mengeksekusi perintah SQL `CREATE TABLE` untuk tabel `users`, `posts_cache`, dan `drafts`.
* **Operasi CRUD Lengkap:**
  * Users: `insertUser()`, `getUsers()`, `updateUser()`.
  * Posts Cache: `replaceCachedPosts()` (pakai fitur canggih `transaction` dan `batch` biar 100 data tersimpan sekaligus tanpa macet), `getCachedPosts()`, `clearCachedPosts()`.
  * Drafts: `insertDraft()`, `getPendingDrafts()`, `markDraftSynced()`, `countPendingDrafts()`.

### 5. `lib/services/post_repository.dart` *(File Baru - Kode 10.12)*
Otak dari pola **Offline-First**:
* Memiliki class return `PostsResult(posts, fromCache)` agar UI tahu apakah data berasal dari internet asli atau dari cache lokal.
* Method `submitOrSaveDraft(title, body)`: Mencoba kirim POST ke server. Kalau gagal (karena offline), otomatis menyimpan postingan ke tabel `drafts` lokal!
* Method `syncDrafts()`: Mengambil semua draf yang pending (`synced = 0`), mengirimkannya satu per satu ke server, dan menandainya `synced = 1`.

### 6. `lib/state/theme_state.dart` *(Diperbarui - Kode 10.2)*
* Sekarang menerima objek `SettingsStorage`.
* Punya method `load()` untuk membaca status tema dari memori HP saat aplikasi pertama kali dinyalakan.
* Pas pengguna menggeser saklar di Drawer, method `setDark()` langsung menyimpan nilai barunya ke SharedPreferences.

### 7. `lib/state/account_state.dart` *(Diperbarui - Kode 10.8)*
* Punya method `load()` yang memastikan akun awal (`seedAccount`) masuk ke tabel `users` SQLite.
* Method `register()` dan `updateProfile()` sekarang bersifat **`async`**: data disimpan/diperbarui di SQLite terlebih dahulu, baru memori RAM dan UI diperbarui!

### 8. `lib/main.dart` *(Diperbarui - Kode 10.9)*
Fungsi `main()` sekarang menjadi `async`:
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Wajib agar plugin native siap
  final account = AccountState(seedAccount: MyApp.sampleUser);
  final theme = ThemeState(SettingsStorage());
  await Future.wait([account.load(), theme.load()]); // Baca data lokal sebelum UI tampil!

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: theme),
      ],
      child: const MyApp(),
    ),
  );
}
```

### 9. `lib/pages/login_page.dart` *(Diperbarui - Kode 10.3)*
* Di `initState()`: Memanggil `_loadLastNim()` dari SharedPreferences. Jadi kalau kamu buka form Login, kotak NIM sudah otomatis terisi nomor NIM kamu yang kemarin!
* Di `submitLogin()`: Memanggil `SettingsStorage().setLastNim(...)` untuk menyimpan NIM yang baru dipakai.

### 10. `lib/pages/register_page.dart` & `edit_profile_page.dart` *(Diperbarui - Kode 10.10 & 10.11)*
* Method `submitRegistration()` dan `saveProfile()` kini menggunakan kata kunci `await` karena menunggu penulisan data ke SQLite selesai.
* Dilengkapi pengecekan `if (!mounted) return;` agar aman dari error asinkron.

### 11. `lib/pages/posts_page.dart` *(Diperbarui - Kode 10.13)*
* Menggunakan `PostRepository` untuk mengambil data `PostsResult`.
* Menampilkan **`MaterialBanner`** di bagian atas jika aplikasi sedang dalam mode offline.
* Di AppBar pojok kanan atas, ada ikon awan upload dengan **`Badge` angka** jika ada draf yang menunggu disinkronkan. Pas diklik, draf langsung dikirim ke cloud!
* Fitur pencarian judul lokal dari Praktikum 8 tetap aktif dan berjalan normal.

### 12. `lib/pages/create_post_page.dart` *(Diperbarui - Kode 10.14)*
* Memanggil `_repo.submitOrSaveDraft(...)`.
* Jika internet menyala: SnackBar hijau bertuliskan *"Berhasil (201). Post dibuat dengan id 101"*.
* Jika internet mati: SnackBar oranye bertuliskan *"Tidak ada koneksi. Post disimpan sebagai draf lokal"*, dan otomatis tercatat di Riwayat Aktivitas!

### 13. `lib/pages/settings_page.dart` *(File Baru - Tugas Mandiri Kode 10.15)*
Halaman Pengaturan baru yang bisa diakses dari Drawer:
* Menampilkan status saklar Mode Gelap.
* Menampilkan jumlah cache post yang tersimpan di SQLite.
* Menampilkan jumlah draf yang menunggu sinkronisasi.
* Menampilkan NIM terakhir yang tersimpan.
* Dua tombol aksi: **"Hapus Cache Data Cloud"** dan **"Lupakan NIM Tersimpan"**.

### 14. `lib/pages/home_page.dart` *(Diperbarui - Kode 10.16)*
Menambahkan menu **"Pengaturan"** dengan ikon gear/settings (`Icons.settings`) pada Drawer, tepat di atas menu Keluar.

---

## 📝 4. JAWABAN LENGKAP PERTANYAAN ANALISIS (Subbab 10.5.4)

### ❓ Soal 1:
**Mengapa mode gelap dan NIM terakhir cocok disimpan dengan `shared_preferences`, sedangkan akun dan cache post disimpan dengan SQLite?**
* **Jawaban:**
  * **Mode Gelap dan NIM Terakhir:** Keduanya adalah data sederhana berupa nilai tunggal (boolean dan string satu baris) yang tidak memiliki relasi, tidak butuh diurutkan (*sorting*), dan tidak butuh disaring (*filtering*). `shared_preferences` sangat ringan dan efisien untuk kebutuhan ini karena langsung menyimpan format pasangan key-value tanpa beban overhead database.
  * **Akun dan Cache Post:** Merupakan data terstruktur (*structured data*) dengan banyak kolom (NIM, nama, email, password, usia, role, dsb.) dan terdiri dari banyak baris rekaman (contohnya 100 post). SQLite memiliki mesin database relasional yang mendukung tipe data kolom, kunci utama (*primary key*), pengurutan, transaksi massal (*batch*), dan query yang aman sehingga sangat ideal untuk mengelola data kompleks seperti akun dan cache.

---

### ❓ Soal 2:
**Jelaskan fungsi `WidgetsFlutterBinding.ensureInitialized()` dan alasan `load()` dipanggil sebelum `runApp()`. Apa dampaknya pada tampilan jika data dimuat setelah aplikasi tampil?**
* **Jawaban:**
  * **Fungsi `WidgetsFlutterBinding.ensureInitialized()`:** Berfungsi untuk menghubungkan dan memastikan saluran komunikasi antara mesin Flutter (Dart framework) dengan platform native (Android/iOS) sudah aktif sepenuhnya. Hal ini wajib dipanggil jika kita ingin mengakses plugin native (seperti `shared_preferences` dan database SQLite) sebelum fungsi `runApp()` dieksekusi.
  * **Alasan `load()` sebelum `runApp()`:** Agar data esensial (status tema gelap dan data akun pengguna) sudah siap sedia di memori sebelum frame antarmuka pertama kali digambar ke layar HP.
  * **Dampak jika dimuat setelah aplikasi tampil:** Akan terjadi fenomena **kejutan tampilan (UI flickering / layout jumping)**. Misalnya: aplikasi awalnya terbuka dengan tema putih terang yang menyilaukan mata, lalu sedetik kemudian mendadak berubah menjadi gelap gulita. Selain itu, angka akun di WelcomePage awalnya bisa terbaca 0 sebelum mendadak meloncat menjadi 1.

---

### ❓ Soal 3:
**Jelaskan pola offline-first pada `PostRepository`: kapan UI menampilkan data cache, dan apa kelemahan strategi sederhana ini bila data di server dan di perangkat berbeda?**
* **Jawaban:**
  * **Kapan UI menampilkan data cache:** Antarmuka menampilkan data cache lokal saat transmisi jaringan internet mengalami kegagalan (misalnya HP mode pesawat, server mati, atau timeout 10 detik habis) dan di saat yang sama tabel `posts_cache` di database SQLite sudah terisi data dari kunjungan sebelumnya. Pada kondisi ini, aplikasi memunculkan `MaterialBanner` bertuliskan *"Mode offline: menampilkan data tersimpan"*.
  * **Kelemahan strategi sederhana ini:**
    1. **Data Kedaluwarsa (*Stale Data*):** Jika ada orang lain yang memperbarui postingan di server cloud, pengguna yang sedang offline tidak akan tahu bahwa data di HP-nya sudah usang karena tidak ada mekanisme perbandingan waktu pembaruan (*timestamp check*).
    2. **Konflik Data (*Conflict Resolution*):** Jika pengguna mengedit draf di lokal sementara data yang sama di server sudah diubah atau dihapus, strategi ini belum memiliki algoritma penggabungan data (*merging*) untuk menentukan data mana yang harus dimenangkan.

---

### ❓ Soal 4:
**Mengapa query memakai `where: 'nim = ?'` dan `whereArgs`, bukan menggabungkan nilai langsung ke string SQL?**
* **Jawaban:**
  * **Mencegah Serangan SQL Injection:** Jika kita menggabungkan nilai secara mentah (`where: "nim = '$input'"`), pengguna berniat jahat bisa memasukkan karakter berbahaya (seperti `' OR '1'='1`) yang dapat memanipulasi logika query dan membocorkan atau menghapus seluruh isi database.
  * **Keamanan Tipe Data & Escape Otomatis:** Dengan `whereArgs`, sqflite memperlakukan nilai input murni sebagai parameter data (bukan bagian dari sintaks perintah SQL) dan secara otomatis melakukan *escaping* karakter khusus (seperti tanda petik satu atau garis miring), sehingga query terbebas dari kesalahan sintaks runtime (*syntax error*).

---

### ❓ Soal 5:
**Case method: Kata sandi pada tabel `users` tersimpan sebagai teks biasa. Jelaskan risikonya dan rancang perbaikannya. Selain itu, tentukan penyimpanan yang tepat dan rancang tabelnya jika riwayat aktivitas ingin dipertahankan setelah aplikasi ditutup!**
* **Jawaban:**
  1. **Risiko Kata Sandi Teks Biasa & Solusinya:**
     * *Risikonya:* Jika perangkat HP di-root atau dicuri dan file database `profil_mahasiswa.db` diekstrak menggunakan Android Debug Bridge (ADB) / Database Inspector, penyerang dapat langsung membaca kata sandi asli pengguna tanpa rintangan.
     * *Rancang Perbaikannya:* Kata sandi tidak boleh disimpan dalam bentuk teks mentah (*plaintext*). Kata sandi harus diacak menggunakan algoritma fungsi hash satu arah yang kuat dan aman dengan tambahan salt unik per pengguna, misalnya menggunakan pustaka kriptografi **BCrypt** atau **Argon2** (atau minimal `SHA-256 + Salt`). Saat login, sistem cukup membandingkan hasil hash dari password inputan dengan hash yang tersimpan di SQLite.
  2. **Penyimpanan Permanen untuk Riwayat Aktivitas:**
     * *Penyimpanan yang Tepat:* **SQLite Database**, karena riwayat aktivitas merupakan data log kronologis yang terus bertambah, memiliki stempel waktu, dan sewaktu-waktu perlu diurutkan atau dibatasi jumlahnya (misal maksimal 50 log terakhir).
     * *Rancangan Tabel SQLite:*
       ```sql
       CREATE TABLE activities(
         id INTEGER PRIMARY KEY AUTOINCREMENT,
         nim TEXT NOT NULL,
         message TEXT NOT NULL,
         timestamp TEXT NOT NULL,
         FOREIGN KEY (nim) REFERENCES users (nim) ON DELETE CASCADE
       );
       ```

---

## 🎯 5. URUTAN PENGUJIAN & SIMULASI DEMO KE DOSEN (Tabel 10.5 & 10.6)

Ikuti urutan langkah ini saat kamu maju ke dosen:

1. **Uji Persistensi Tema Gelap:**
   * Masuk ke aplikasi -> Buka Drawer -> Nyalakan **Mode Gelap**.
   * Tutup paksa aplikasi (*force close*) atau lakukan *Hot Restart*.
   * Buka kembali aplikasi -> **Tunjukkan ke dosen bahwa tema gelap langsung aktif sejak detik pertama tanpa berkedip!**
2. **Uji Mengingat NIM Terakhir:**
   * Di halaman Welcome, klik Masuk -> Tunjukkan bahwa kolom NIM sudah terisi otomatis dengan nomor NIM kamu dari SharedPreferences.
3. **Uji Persistensi Akun Baru:**
   * Klik Daftar -> Daftarkan akun teman kamu (misal NIM 241011999).
   * Lakukan *Hot Restart* -> Coba login menggunakan akun baru tersebut -> **Login berhasil! Akun tidak hilang karena tersimpan di SQLite!**
4. **Uji Mode Offline Data Cloud:**
   * Buka menu **Data Cloud** saat ada internet (100 data muncul dan otomatis tersimpan ke cache).
   * **Nyalakan Mode Pesawat** di HP/emulator kamu.
   * Lakukan *Hot Restart*, lalu buka kembali menu **Data Cloud**.
   * **Tunjukkan ke dosen:** 100 data tetap muncul lengkap dengan banner kuning di atas: *"Mode offline: menampilkan data tersimpan"*.
5. **Uji Draf Post Saat Offline:**
   * Dalam kondisi mode pesawat masih nyala, klik tombol **Buat Post** -> Isi judul & konten -> Klik Kirim.
   * Muncul SnackBar oranye: *"Tidak ada koneksi. Post disimpan sebagai draf lokal"*.
   * Di pojok kanan atas AppBar Data Cloud, tunjukkan muncul ikon awan dengan **Badge angka 1**!
   * Buka Riwayat Aktivitas -> Tercatat log `[HH:mm] Menyimpan draf post (offline)`.
6. **Uji Sinkronisasi Draf Saat Online:**
   * **Matikan Mode Pesawat** (internet kembali nyala).
   * Klik ikon awan bersinkronisasi di AppBar -> Muncul SnackBar hijau: *"1 draf berhasil disinkronkan"*, dan badge angka otomatis hilang!
7. **Uji Halaman Pengaturan (Pengembangan Mandiri):**
   * Buka Drawer -> Klik menu **Pengaturan**.
   * Tunjukkan statistik: Cache Data Cloud menampilkan angka 100 post, Draf 0, dan NIM terakhir terdaftar.
   * Klik **"Hapus Cache Data Cloud"** -> Angkanya berubah jadi 0 post.
   * Nyalakan mode pesawat dan buka Data Cloud -> Muncul pesan error dan tombol "Coba lagi" (membuktikan cache benar-benar terhapus).
   * Klik **"Lupakan NIM Tersimpan"** -> Buka halaman Login -> Kolom NIM kembali kosong bersih!
