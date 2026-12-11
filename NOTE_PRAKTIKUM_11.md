# NOTE PRAKTIKUM 11: TESTING DAN DEBUGGING APLIKASI

> **Mata Kuliah:** Praktikum Pemrograman Mobile  
> **Modul:** Bab XII – Testing dan Debugging Aplikasi  
> **Aplikasi:** Profil Mahasiswa (`pertemuan_ketiga`)  
> **Penulis:** Muhammad Akmal Ahsan (NIM: 241011124)  
> **Gaya Bahasa:** Santai, mengalir, gampang dicerna, tapi tetap lengkap dan akurat secara teknis buat persiapan asistensi/check-off!

---

## 1. Gambaran Besar: Ngapain Sih Kita di Praktikum 11?

Di praktikum sebelumnya (Praktikum 7–10), kita sibuk bikin fitur baru: Provider, REST API, SQLite Offline-First, sampai Firebase Cloud.  
Nah, di **Praktikum 11**, kita **nggak nambah fitur baru sama sekali**. Fokus kita adalah **menjaga kualitas kode** sebelum aplikasi dirilis lewat dua hal utama:
1. **Automated Testing (Pengujian Otomatis):** Supaya kalau suatu hari kita ubah kode dan nggak sengaja bikin bug, komputer langsung kasih tahu dalam hitungan detik!
2. **Debugging & Profiling:** Belajar cara melacak bug secara sistematis (`debugPrint`, `assert`, Breakpoint) dan membedah performa/memori/jaringan aplikasi pakai **Flutter DevTools**.

---

## 2. Piramida Pengujian (Testing Pyramid) di Flutter

Bayangkan piramida: **bawahnya lebar (paling banyak), puncaknya runcing (paling sedikit)**.

```
            /\
           /  \         Integration Test  --> Sedikit, lambat, mahal, butuh emulator/HP
          /----\                              (Contoh: alur Register -> Home -> Logout)
         /      \
        /        \      Widget Test       --> Sedang, cepat, tanpa emulator
       /----------\                           (Contoh: RegisterPage, EditProfilePage, HomePage)
      /            \
     /              \   Unit Test         --> Paling banyak, super cepat (ms), biaya rendah
    /________________\                        (Contoh: User, Post, Draft, AccountState, PostRepository, ThemeState)
```

| Jenis Test | Yang Diuji | Butuh HP/Emulator? | Kecepatan | Lokasi Folder |
| :--- | :--- | :---: | :---: | :--- |
| **Unit Test** | 1 fungsi, method, atau class secara terisolasi | ❌ Tidak | Sangat cepat (milidetik) | `test/unit/` |
| **Widget Test** | 1 halaman/widget + interaksi user (tap, ketik, scroll) | ❌ Tidak | Cepat (detik) | `test/widget/` |
| **Integration Test** | Alur utuh end-to-end (pindah antar halaman nyata) | ✅ Ya | Lambat | `integration_test/` |

---

## 3. Kenapa Kode Harus Direfactor Dulu? (Testability, DI, & Fake)

Sebelum nulis test, kita melakukan 2 perbaikan desain kecil pada kode aplikasi:

### A. Bungkus `fb.User` jadi `AuthUser` & Suntikkan `tokenProvider`
- **Masalahnya:** Di Praktikum 10, `AuthService` langsung mengembalikan objek `fb.User` milik Firebase, dan `AccountState` langsung memanggil `getDeviceToken()` milik FCM. Kalau kita jalankan `flutter test` di laptop (tanpa HP & tanpa koneksi Firebase), test bakal langsung meledak dengan error `[core/no-app] No Firebase App '[DEFAULT]' has been created`!
- **Solusinya (Dependency Injection + Wrapper):**
  1. Di `lib/services/auth_service.dart`, kita bikin class super simpel:
     ```dart
     class AuthUser {
       final String uid;
       final String? email;
       const AuthUser({required this.uid, this.email});
     }
     ```
  2. Di `lib/state/account_state.dart`, semua dependensi (`auth`, `profiles`, `tokenProvider`) dimasukkan lewat constructor (**Dependency Injection**). Kalau di aplikasi asli nggak diisi, otomatis pakai yang asli (`FirebaseAuth`, `Firestore`, `getDeviceToken`). Tapi kalau di test, kita bisa menyuntikkan versi **Fake (tiruan)**!
  3. Di `updateProfile()`, kita tambah `assert(name.trim().isNotEmpty, 'Nama tidak boleh kosong');`. Saat mode debug/test, kalau ada bug kode yang mengirim nama kosong, Dart langsung lempar `AssertionError`. Saat mode release (APK jadi), `assert` otomatis dihapus oleh compiler jadi nggak bikin aplikasi crash di HP user.

### B. Apa Itu `Fake` (`test/helpers/fakes.dart`)?
`Fake` adalah **objek tiruan** yang mewarisi `Fake` dari `flutter_test` dan `implements` class aslinya (`FakeAuthService`, `FakeProfileService`, `FakeApiService`, `FakeDatabase`, `FakeSettingsStorage`).
- **Kelebihannya:** Constructor class asli **tidak pernah dipanggil** (jadi Firebase/SQLite/HTTP sama sekali nggak nyala!). Datanya cuma disimpan di `Map`/`List` di RAM.
- Kita bisa bebas atur skenario error pakai flag seperti `auth.errorCode = 'wrong-password'` atau `api.fail = true` untuk mengetes kondisi offline dalam hitungan milidetik!

### C. Menambahkan `Key` pada Widget (Tabel 12.6)
Mencari widget di test pakai teks (misal `find.text('Daftar')`) itu rawan patah kalau nanti tulisannya diganti jadi `'Buat Akun'`, atau kalau ada 2 teks yang sama di satu layar. Makanya kita pasang `Key` permanen:
- `welcome_page.dart`: `welcome_login`, `welcome_register`
- `register_page.dart`: `register_name`, `register_nim`, `register_email`, `register_password`, `register_confirm_password`, `register_submit`
- `edit_profile_page.dart`: `edit_name`, `edit_age`, `edit_save`

---

## 4. Istilah Penting di Pengujian Flutter (Wajib Paham Saat Check-Off!)

1. **`flutter analyze` & `analysis_options.yaml`:**  
   Analisis statis tanpa menjalankan aplikasi. Kita aktifkan aturan `avoid_print: true` (larang `print()`, suruh pakai `debugPrint`) dan `prefer_const_constructors: true` (hemat rebuild/memori dengan `const`).
2. **`group` / `test` / `setUp` / `expect`:**
   - `setUp()` dijalankan ulang **sebelum setiap `test()`** agar setiap test mulai dari keadaan bersih (tidak saling mengotori state).
   - `expect(actual, matcher)` mengecek apakah hasil sesuai harapan (`isNull`, `isTrue`, `isFalse`, `contains(...)`, `throwsAssertionError`).
   - `await expectLater(future, throwsException)` khusus untuk mengecek apakah fungsi `async` melempar exception.
3. **`tester.pump()` vs `tester.pumpAndSettle()`:**
   - **`pump()`**: Memproses **1 frame** (atau maju selama durasi tertentu, misal `pump(Duration(milliseconds: 500))`).
   - **`pumpAndSettle()`**: Terus memproses frame berulang-ulang sampai **semua animasi berhenti**.
   - **Jebakan klasik!** Pada test logout di `HomePage`, setelah `account.logout()` dipanggil, `user` menjadi `null` sehingga `HomePage` menampilkan `CircularProgressIndicator()` (spinner muter terus tanpa henti!). Kalau kita pakai `pumpAndSettle()`, test bakal menunggu selamanya sampai **timeout dan gagal**. Makanya test logout WAJIB memakai `pump()`!
4. **Fungsi Bantu `launcher(page)` di `fakes.dart`:**  
   Halaman seperti `RegisterPage` dan `EditProfilePage` memanggil `Navigator.pop()` / `popUntil()` setelah berhasil menyimpan. Kalau halaman itu langsung ditaruh sebagai satu-satunya route di `MaterialApp`, stack navigasi bakal kosong dan error. `launcher()` menaruh halaman dummy dengan tombol `'open'` di bawahnya supaya `pop()` punya tempat kembali!

---

## 5. Hasil Eksekusi Pengujian & Code Coverage Nyata Proyek Kita

### A. Ringkasan Test Suite
- **`flutter analyze`**: `No issues found!` ✅
- **`flutter test --coverage`**: **59 dari 59 test LULUS (100% pass!)** ✅
  - `test/unit/models_test.dart`: 9 test (User, Post, Draft)
  - `test/unit/auth_messages_test.dart`: 10 test (table-driven semua kode error Firebase Auth)
  - `test/unit/account_state_test.dart`: 10 test (register, login, logout, updateProfile, assert, limit 20 aktivitas)
  - `test/unit/post_repository_test.dart`: 7 test (loadPosts online/offline, submitOrSaveDraft, syncDrafts)
  - `test/unit/theme_state_test.dart` *(Tugas Mandiri 12.5.1)*: 3 test (load, setDark, no-op)
  - `test/widget/register_page_test.dart`: 3 test (form kosong, data valid, email sudah terdaftar)
  - `test/widget/edit_profile_page_test.dart`: 4 test (data awal, simpan, usia bukan angka, usia di luar rentang)
  - `test/widget/home_page_test.dart`: 5 test (tampil data, drawer, batal logout, konfirmasi logout, **Switch Mode Gelap Tugas Mandiri 12.5.2**)
  - `test/post_test.dart` & `test/widget_test.dart` *(Suite Praktikum 10)*: 8 test
  - `integration_test/app_test.dart`: 1 skenario end-to-end (`Welcome -> Register -> Home -> Drawer -> Logout -> Welcome`)

### B. Hasil Code Coverage (`coverage/lcov.info`)
- **Total Coverage Seluruh `lib/`:** **457 / 1085 baris (42.12%)**
- **Coverage File Target Praktikum 11 (Sangat Tinggi!):**
  - `lib/models/post.dart`: **100.0%** (21/21)
  - `lib/state/theme_state.dart`: **100.0%** (11/11)
  - `lib/pages/edit_profile_page.dart`: **100.0%** (45/45)
  - `lib/services/post_repository.dart`: **91.3%** (21/23)
  - `lib/pages/settings_page.dart`: **90.0%** (36/40)
  - `lib/state/account_state.dart`: **85.2%** (52/61)
  - `lib/models/user.dart`: **84.6%** (22/26)
  - `lib/pages/register_page.dart`: **82.1%** (78/95)
  - `lib/pages/home_page.dart`: **74.8%** (89/119)

> **Ingat catatan penting modul:** Persentase coverage tinggi **bukan** satu-satunya ukuran mutu! Bisa saja sebuah test mengeksekusi 100% baris kode tapi `expect()`-nya lemah/kosong. Yang paling penting adalah assertion yang bermakna pada jalur sukses maupun jalur gagal.

---

## 6. Debugging & Flutter DevTools (4 Panel Wajib Check-Off)

### A. Teknik Debugging di Kode
1. **`kDebugMode` + `debugPrint`:**  
   Selalu bungkus log debugging dengan `if (kDebugMode) debugPrint('...');` agar log tidak bocor atau membebani performa di versi release.
2. **Breakpoint (F5, F10 Step Over, F11 Step Into):**  
   Pasang titik merah di sisi kiri baris kode (misal di `PostRepository.loadPosts`), jalankan debug mode, lalu pantau isi variabel secara live saat internet nyala vs mati (masuk blok `catch`).
3. **Latihan Sengaja Merusak Kode (Mutation Testing Sederhana):**  
   Kalau baris `await _db.replaceCachedPosts(posts);` di `PostRepository.loadPosts` dikomentari, aplikasi kelihatan normal saat online — tapi mode offline bakal rusak diam-diam! Begitu `flutter test test/unit/post_repository_test.dart` dijalankan, test `'online: mengembalikan data server dan memperbarui cache'` langsung merah (`Expected: 2, Actual: 0`). Ini membuktikan unit test melindungi efek samping tersembunyi.

### B. 4 Panel Flutter DevTools
| Panel DevTools | Cara Membuka / Mode | Yang Diamati | Hal Penting Saat Ditanya Asisten |
| :--- | :--- | :--- | :--- |
| **Inspector** | Debug mode (`flutter run`) | Widget tree `HomePage`, Layout Explorer, aktifkan **Track Widget Rebuilds** | Bisa melihat constraints ukuran widget dan widget mana yang paling sering rebuild |
| **Performance** | **Profile mode** (`flutter run --profile`) di **HP fisik** | Timeline frame UI & Raster saat pindah halaman & scroll Data Cloud | Layar 60 Hz punya budget **16 ms/frame** (1000 ms / 60). Frame > 16 ms menyebabkan **jank** (patah-patah). Jangan ukur di debug mode karena JIT debug jauh lebih lambat! |
| **Memory** | Debug / Profile mode | Grafik penggunaan heap saat buka Data Cloud (100 item) → balik ke Home → tekan tombol **GC** | Memori harus **turun kembali** setelah halaman ditutup dan GC ditekan. Kalau terus menanjak, tanda ada **memory leak** (misal controller/listener lupa di-`dispose`) |
| **Network** | Debug mode | Buka Data Cloud & buat 1 post baru | Muncul request `GET /posts` (status **200**) dan `POST /posts` (status **201**) beserta durasi (ms). **Catatan:** Trafik Cloud Firestore **tidak muncul** di panel Network karena Firestore memakai protokol gRPC/WebChannel, bukan HTTP REST biasa! |

---

## 7. Eksperimen Tugas Mandiri 12.5.3: `context.select` vs `context.watch` (Tabel 12.8)

Pada `HomePage`, data profil dibaca memakai:
```dart
final user = context.select<AccountState, User?>((s) => s.currentUser);
```
Sementara jumlah riwayat aktivitas di AppBar dibaca terpisah lewat `Selector<AccountState, int>`.

### Hasil Pengamatan Eksperimen Rebuild (Tabel 12.8):
| Aksi Pengguna | Jumlah `HomePage build` dengan `context.select` | Jumlah `HomePage build` dengan `context.watch` | Penjelasan |
| :--- | :---: | :---: | :--- |
| **Kirim post (`recordActivity`)** | **0 kali** *(hanya Chip `Selector` yang rebuild)* | **1 kali** *(seluruh `HomePage` ikut rebuild)* | `recordActivity()` hanya mengubah `activities`, bukan `currentUser`. `select` membandingkan nilai `currentUser` lama == baru → skip rebuild! `watch` langsung rebuild karena `AccountState` memanggil `notifyListeners()`. |
| **Simpan Edit Profil** | **1 kali** | **1 kali** | `updateProfile()` mengubah objek `currentUser` (via `copyWith`), sehingga nilai baru ≠ nilai lama. Baik `select` maupun `watch` sama-sama membangun ulang `HomePage` agar nama/usia terbaru tampil. |

---

## 8. Jawaban Lengkap 5 Pertanyaan Analisis (Subbab 12.5.5)

### Pertanyaan 1:
> **Jelaskan dengan kata-kata sendiri mengapa unit test sebaiknya lebih banyak dibandingkan integration test pada sebuah project!**

**Jawaban:**
1. **Kecepatan Eksekusi & Umpan Balik Cepat:** Unit test berjalan di memori Dart VM tanpa emulator dalam hitungan milidetik, sehingga developer bisa menjalankannya berkali-kali setiap selesai mengedit satu fungsi. Integration test harus membangun APK, memasangnya ke emulator/HP, dan merender animasi nyata sehingga memakan waktu puluhan detik hingga menit.
2. **Biaya Pemeliharaan & Stabilitas (Tidak Flaky):** Unit test menguji satu tanggung jawab kecil secara terisolasi. Jika gagal, kita langsung tahu baris dan method mana yang rusak. Integration test melibatkan banyak lapisan (UI, navigasi, animasi, sistem operasi) sehingga jauh lebih rapuh (*flaky* — sering gagal karena timing atau sedikit perubahan label UI) dan sulit melacak sumber kesalahannya.
3. **Kemudahan Menguji Edge Cases / Jalur Gagal:** Di unit test, mensimulasikan error jaringan, timeout, atau kode error Firebase tertentu cukup dengan mengubah 1 properti pada `Fake`. Di integration test pada perangkat nyata, merekayasa semua kombinasi kegagalan tersebut sangat mahal dan tidak praktis.

---

### Pertanyaan 2:
> **Mengapa `AuthService` diubah agar mengembalikan `AuthUser` dan dependensi `AccountState` disuntikkan lewat constructor? Apa masalahnya bila `AccountState` langsung memanggil `FirebaseAuth.instance` pada unit test?**

**Jawaban:**
1. **Alasan Wrapper `AuthUser`:** Class `User` bawaan `firebase_auth` (`fb.User`) sangat besar, kompleks, memiliki puluhan method/properti internal serta bergantung pada platform channel native Firebase. Meniru `fb.User` di dalam fake sangat rumit dan rawan rusak saat versi SDK berubah. Dengan membungkus hanya data yang dibutuhkan (`uid` dan `email`) ke dalam class sederhana `AuthUser`, pembuatan `FakeAuthService` menjadi sangat ringkas dan bersih.
2. **Alasan Dependency Injection via Constructor:** Dengan menerima `auth`, `profiles`, dan `tokenProvider` melalui constructor, `AccountState` tidak terikat mati (*tightly coupled*) pada implementasi nyata Firebase/FCM. Saat produksi ia memakai service asli, sedangkan saat unit test kita bisa menyuntikkan `FakeAuthService`, `FakeProfileService`, dan `() async => null`.
3. **Masalah Bila Langsung Memanggil `FirebaseAuth.instance` di Unit Test:**
   - Unit test berjalan di Dart VM lokal tanpa inisialisasi native Android/iOS, sehingga memanggil `FirebaseAuth.instance` langsung melempar error `[core/no-app] No Firebase App '[DEFAULT]' has been created`.
   - Kalaupun dipaksa terhubung ke server sungguhan, test menjadi lambat, bergantung pada koneksi internet, tidak deterministik (bisa gagal karena kuota/jaringan), dan akan mengotori database/Authentication asli di Firebase Console dengan akun-akun sampah hasil test.

---

### Pertanyaan 3:
> **Jelaskan perbedaan `pump()` dan `pumpAndSettle()`. Mengapa test logout pada `HomePage` memakai `pump()`?**

**Jawaban:**
- **`tester.pump([duration])`:** Memicu pemrosesan **tepat satu frame** (dan secara opsional memajukan jam pengujian selama `duration`). Pengembang memiliki kendali penuh atas berapa frame yang ingin diproses.
- **`tester.pumpAndSettle()`:** Terus-menerus memanggil `pump()` secara otomatis sampai **tidak ada lagi frame terjadwal atau animasi yang masih berjalan** (misalnya animasi transisi halaman, dialog menutup, atau SnackBar muncul).
- **Mengapa Test Logout di `HomePage` Memakai `pump()`:**  
  Pada `HomePage`, ketika pengguna menekan konfirmasi **Keluar**, `account.logout()` mengatur `_currentUser = null` lalu memanggil `notifyListeners()`. Di `build()` `HomePage`, kondisi `if (user == null)` mengembalikan `CircularProgressIndicator()`. Karena `CircularProgressIndicator` adalah **animasi berputar tanpa akhir (*infinite animation*)**, `pumpAndSettle()` tidak akan pernah menemukan kondisi "animasi berhenti" dan akhirnya **gagal karena timeout**. Oleh karena itu, kita wajib memakai `pump()` agar test cukup memproses frame perubahan state tanpa menunggu spinner selesai berputar.

---

### Pertanyaan 4:
> **Berdasarkan Tabel 12.8, jelaskan perbedaan jumlah rebuild antara `context.select` dan `context.watch`, serta kapan masing-masing lebih tepat dipakai!**

**Jawaban:**
- **Perbedaan pada Tabel 12.8:**
  - Ketika pengguna mengirim post (`recordActivity()`), hanya list `activities` yang berubah sedangkan `currentUser` tetap sama. Dengan `context.select<AccountState, User?>((s) => s.currentUser)`, `HomePage` mengalami **0 rebuild** karena `select` membandingkan hasil selector sebelumnya dengan yang baru dan melewatkan rebuild jika nilainya sama. Sebaliknya, dengan `context.watch<AccountState>()`, `HomePage` mengalami **1 rebuild** yang sebenarnya tidak perlu karena `watch` selalu membangun ulang widget setiap kali `notifyListeners()` dipanggil pada `AccountState`.
  - Ketika pengguna menyimpan Edit Profil, `currentUser` benar-benar berubah ke objek baru, sehingga baik `select` maupun `watch` sama-sama memicu **1 rebuild**.
- **Kapan Masing-Masing Lebih Tepat Dipakai:**
  - **`context.select` (atau `Selector`):** Lebih tepat dipakai ketika sebuah state menyimpan **banyak properti** (seperti `AccountState` yang menyimpan `currentUser` sekaligus `activities`), sementara widget hanya butuh satu bagian kecil saja dan pohon widget-nya cukup besar (seperti `HomePage`).
  - **`context.watch`:** Lebih tepat dipakai untuk widget kecil/sederhana yang memang bergantung pada hampir seluruh isi state (misal `ThemeState` yang cuma punya satu properti `mode`), sehingga kode lebih ringkas dan mudah dibaca tanpa overhead tambahan.

---

### Pertanyaan 5 (Case Method):
> **Tim pengembang tidak punya waktu menulis seluruh jenis pengujian. Susun prioritas jenis pengujian untuk fitur sinkronisasi draf offline pada Praktikum 9 beserta alasannya, dan sebutkan risiko yang tidak tertangkap oleh test berbasis fake (misalnya perilaku jaringan nyata dan Security Rules)!**

**Jawaban:**
1. **Urutan Prioritas Pengujian untuk Fitur Sinkronisasi Draf Offline:**
   - **Prioritas 1 — Unit Test pada `PostRepository` & Model `Draft` (Wajib / Paling Tinggi):**  
     *Alasan:* Inti logika bisnis paling rawan bug ada di sini — membedakan kondisi online vs offline, fallback ke cache, menyimpan draf saat gagal kirim, menandai `synced = 1` satu per satu saat sinkronisasi, dan memastikan jika draf ke-2 gagal maka draf yang tersisa tidak hilang. Unit test ini murah, super cepat dibuat, dan langsung mengamankan integritas data pengguna (mencegah data hilang/duplikat).
   - **Prioritas 2 — Widget Test pada Halaman `PostsPage` & `CreatePostPage` (Menengah):**  
     *Alasan:* Setelah logika repository aman, kita perlu memastikan tombol "Sinkronkan", badge jumlah draf pending, indikator offline, dan pesan error benar-benar tampil dan memanggil method repository dengan benar saat ditekan pengguna.
   - **Prioritas 3 — Integration Test End-to-End (Terakhir / Cukup 1 Smoke Test):**  
     *Alasan:* Waktu tim terbatas, sedangkan integration test lambat dan mahal dirawat. Cukup buat 1 skenario *happy path* utama (atau lakukan pengujian manual terstruktur sebelum rilis) karena detail logika sudah dikawal ketat oleh unit test.

2. **Risiko yang TIDAK Tertangkap oleh Test Berbasis Fake:**
   - **Perilaku Jaringan Nyata:** Fake hanya mensimulasikan gagal/sukses biner (`api.fail = true/false`). Ia tidak menguji koneksi lambat (*high latency*), putus di tengah pengiriman (*partial write* yang bisa memicu duplikasi post di server), sertifikat SSL, perubahan format JSON asli dari server REST API, atau status HTTP tak terduga (misal `429 Too Many Requests`, `502 Bad Gateway`).
   - **Query & Skema SQLite Sungguhan:** `FakeDatabase` memakai `List` di memori, sehingga bug syntax SQL, typo nama kolom (`created_at` vs `createdAt`), migrasi versi database (`onUpgrade`), atau kunci unik (`PRIMARY KEY` constraint conflict) tidak akan terdeteksi.
   - **Firebase Security Rules & Konfigurasi Cloud:** Fake melewati server Firebase sepenuhnya, sehingga salah tulis Security Rules, kebutuhan Composite Index Firestore, atau token autentikasi kedaluwarsa tidak akan tertangkap di unit test.
   - **Kendala Perangkat & OS Nyata:** Izin runtime Android, penyimpanan penuh, memori rendah, atau aplikasi di-*kill* oleh OS saat proses sinkronisasi sedang berjalan di latar belakang.

---

## 9. Kesimpulan Praktikum 11
Dengan menerapkan **Dependency Injection**, **Test Double (`Fake`)**, **Widget `Key`**, serta kombinasi **Unit Test, Widget Test, Integration Test, dan Flutter DevTools**, aplikasi Profil Mahasiswa kini tidak hanya kaya fitur tetapi juga terverifikasi kualitas, stabilitas, dan performanya secara ilmiah sebelum dirilis.
