# ☕ CATATAN BELAJAR SANTAI PRAKTIKUM 7: STATE MANAGEMENT DENGAN PROVIDER

Halo Akmal! Catatan ini sengaja ditulis dengan **bahasa santai, gampang dimengerti, dan penuh analogi**, biar kamu nggak pusing sama istilah-istilah kaku. Dokumen ini siap jadi contekan kamu pas ditanya dosen atau pas nulis laporan praktikum.

---

## 🧐 1. Kenapa Sih Kita Harus Pakai Provider? (Masalah di Praktikum 6)

Biar gampang bayanginnya:

* **Di Praktikum 6 (Oper-operan lewat Constructor):**
  Ibaratnya kamu mau kirim paket dari Halaman Welcome ke Halaman Home, tapi harus oper-operan lewat orang di Halaman Login dulu. 
  * Semua halaman pintunya harus dibuka lebar-lebar buat nerima paket (`User account`, `User user`).
  * Repotnya: Kalau kamu edit profil di Halaman Edit Profil, data di Halaman Home **nggak bakal berubah**, kecuali kamu oper balik paketnya secara manual! Capek kan?

* **Di Praktikum 7 (Pakai Provider):**
  Provider itu ibarat **Papan Pengumuman Digital di Tengah Kampus (Pusat)**.
  * Siapapun yang mau lihat data (Welcome, Login, Home, Drawer), tinggal lirik ke papan pengumuman ini.
  * Halaman mana pun nggak perlu lagi oper-oper data lewat constructor pintu masuk.
  * Pas kamu edit nama di Edit Profil, kamu cukup ubah tulisan di papan pengumuman itu. Seketika, **semua halaman dan Drawer yang lagi nampilin nama kamu otomatis langsung berubah saat itu juga!**

---

## 📚 2. KAMUS LENGKAP SEMUA KOMPONEN (Shared State & Kawan-kawannya)

Ini dia penjelasan lengkap semua istilah dan komponen yang ada di Modul Bab VIII (Tabel 8.2 & 8.3) dengan bahasa sehari-hari:

---

### 1. State Lokal (*Local State*)
* **Analoginya:** Buku diary pribadi atau pakaian dalam kamu. Cuma kamu yang pakai dan tahu isinya. Orang lain di rumah nggak perlu tahu dan nggak peduli.
* **Maksudnya di Flutter:** Data yang cuma penting buat **satu widget itu saja**.
* **Contoh:** Tombol mata buat sembunyiin/intip kata sandi (`obscurePassword`) di form login. Halaman Home kan nggak peduli password lagi diintip atau nggak.
* **Cukup dikelola dengan:** `StatefulWidget` dan `setState()`.

---

### 2. State Bersama (*Shared State*)
* **Analoginya:** Kulkas bersama di ruang tengah rumah atau saldo rekening keluarga. Siapapun anggota keluarga boleh buka kulkas, ambil susu, atau taruh makanan baru. Kalau isi kulkas berubah, semua orang di rumah tahu.
* **Maksudnya di Flutter:** Data yang **dibutuhkan atau dipakai bareng-bareng oleh banyak halaman** yang letaknya berjauhan di widget tree.
* **Contoh:** Siapa akun yang lagi login (`currentUser`), daftar akun yang terdaftar di aplikasi, dan pilihan tema (mode gelap/terang).
* **Wajib dikelola dengan:** `ChangeNotifier` dan `Provider`.

---

### 3. Single Source of Truth (Sumber Kebenaran Tunggal)
* **Analoginya:** Jam dinding raksasa di aula stasiun kereta. Semua masinis, penumpang, dan petugas stasiun mencocokkan jamnya ke jam utama itu. Jadi nggak ada yang salah paham soal jadwal karena rujukannya cuma SATU.
* **Maksudnya di Flutter:** Data akun dan profil **cuma disimpan di 1 tempat saja**, yaitu di dalam class `AccountState`. Tidak ada lagi salinan data yang disimpan terpisah di WelcomePage, LoginPage, atau HomePage. Kalau mau cek data, rujukannya pasti ke `AccountState`.

---

### 4. ChangeNotifier
* **Analoginya:** Speaker Pengumuman Masjid / Pos Ronda di desa yang terhubung ke mikrofon. Di pos ronda ini disimpan data-data penting, dan pos ronda ini punya kemampuan buat ngumumin ke seluruh warga desa.
* **Maksudnya di Flutter:** Class bawaan Flutter yang punya sistem pemantau (*Observer Pattern*). Class yang mewarisinya (kayak `AccountState` dan `ThemeState`) berfungsi menyimpan data bersama dan punya kemampuan membunyikan pengumuman pembaruan.

---

### 5. notifyListeners()
* **Analoginya:** Tombol mikrofon pengumuman di pos ronda: *"PENGUMUMAN KEPADA SELURUH WARGA DESA, DATA TELAH BERUBAH!"*.
* **Maksudnya di Flutter:** Perintah yang kita panggil setiap kali data di dalam `ChangeNotifier` berhasil diubah (misalnya setelah registrasi sukses, login berhasil, atau nama profil diedit). Seketika fungsi ini dipanggil, semua widget yang lagi berlangganan data tersebut bakal langsung **menggambar ulang layarnya (*rebuild*)** agar menampilkan data terbaru.

---

### 6. ChangeNotifierProvider
* **Analoginya:** Tiang pemancar sinyal WiFi untuk 1 router. Dia bertugas menyebarkan sinyal internet (`ChangeNotifier`) ke seluruh ruangan rumah, biar gadget siapa pun bisa menangkap sinyalnya. Kalau rumahnya udah dibongkar, tiang ini otomatis matiin router (`dispose`) biar nggak boros listrik.
* **Maksudnya di Flutter:** Widget khusus yang membungkus aplikasi. Tugasnya membuat objek `ChangeNotifier`, menyediakannya ke widget tree di bawahnya melalui `BuildContext`, dan otomatis memanggil fungsi `dispose()` saat widget sudah tidak dipakai agar memori HP bersih dari kebocoran (*memory leak*).

---

### 7. MultiProvider
* **Analoginya:** Stopkontak colokan T / kabel roll cabang banyak di meja belajar. Daripada kamu pasang stopkontak bertingkat-tingkat colok-colokan kusut kayak sarang burung, kamu pasang 1 kabel roll rapi buat colok charger laptop, charger HP, dan lampu belajar sekaligus.
* **Maksudnya di Flutter:** Widget pembungkus jika aplikasi kita punya **lebih dari satu state** (di project kita ada dua: `AccountState` untuk data akun, dan `ThemeState` untuk mode gelap). Dengan `MultiProvider`, daftarnya rapi berjejer dalam satu list `providers: [...]` di `main.dart`.

---

### 8. `context.watch<T>()`
* **Analoginya:** CCTV 24 Jam. Matanya mantau terus-menerus tanpa berkedip.
* **Maksudnya di Flutter:** Dipanggil di dalam method `build()`. Dia membaca data sekaligus **memasang telinga terus-menerus**. Setiap kali `notifyListeners()` berbunyi, dia bakal **merobohkan dan menggambar ulang seluruh halaman itu dari atas sampai bawah**.
* **Contoh di kodingan:** Teks `Akun terdaftar: ${context.watch<AccountState>().accounts.length}` di `WelcomePage`.

---

### 9. `context.read<T>()`
* **Analoginya:** Kurir ekspedisi yang cuma nganter paket sekali jepret ke depan pintu, terus langsung tancap gas pergi. Dia nggak peduli dan nggak ikutan mantau apa yang terjadi di dalam rumah setelahnya.
* **Maksudnya di Flutter:** Dipanggil di dalam **aksi tombol (`onPressed`)** atau di `initState()`. Dia cuma mau mengambil data atau menjalankan fungsi (misal: panggil fungsi `.login()` atau `.register()`) **satu kali saja tanpa berlangganan**. Jadi tombolnya nggak akan ikut-ikutan digambar ulang.

---

### 10. Consumer<T>
* **Analoginya:** Dokter bedah yang cuma mengoperasi jempol kaki yang luka. Dia nggak akan membongkar seluruh badan pasien, cuma area jempol itu saja yang diobati.
* **Maksudnya di Flutter:** Widget yang membungkus **sebagian kecil area layar**. Kalau datanya berubah, yang digambar ulang **hanya widget di dalam `builder` milik Consumer itu saja**. Elemen di luarnya (seperti `Scaffold`, `AppBar`, gambar logo) tetap anteng dan tidak ikut dirender ulang.
* **Contoh di kodingan:** Daftar riwayat aktivitas di `HistoryPage` dan saklar Switch mode gelap di Drawer `HomePage`.

---

### 11. Selector<T, R>
* **Analoginya:** Satpam cerdas pemegang checklist khusus. Misalnya bos bilang: *"Pak Satpam, tolong hitung jumlah mobil merah di parkiran aja ya"*. Pas ada mobil hitam atau putih keluar masuk, satpam ini cuek tidur. Dia baru bangun dan lapor HANYA kalau jumlah mobil merah beneran bertambah atau berkurang.
* **Maksudnya di Flutter:** Mirip Consumer, tapi jauh lebih hemat dan pintar! `Selector` hanya mendengarkan **satu variabel/nilai spesifik (`R`)**. Meski alarm `notifyListeners()` berbunyi (misal profil nama diedit), `Selector` akan membandingkan dulu: *"Nilai yang gue pantau berubah nggak? Masih sama? Kalau masih sama, gue nggak usah buang tenaga buat gambar ulang widget ini."*
* **Contoh di kodingan:** Chip angka riwayat di pojok kanan atas AppBar `HomePage`.

---

### 12. `context.select<T, R>()`
* **Analoginya:** Versi ringkas dari Selector, tapi bisa ditulis dalam 1 baris kode saja.
* **Maksudnya di Flutter:** Digunakan di dalam `build()` halaman Home:
  ```dart
  final user = context.select<AccountState, User?>((s) => s.currentUser);
  ```
  Halaman Home hanya akan menggambar ulang layarnya jika `currentUser`-nya beneran berganti orang atau logout. Kalau cuma riwayat aktivitas yang nambah, halaman Home tidak akan rebuild!

---

### 13. List.unmodifiable
* **Analoginya:** Dokumen naskah proklamasi asli di museum yang ditaruh di dalam etalase kaca tebal anti peluru. Siapapun pengunjung boleh lihat dan baca, tapi nggak boleh ada yang mencoret-coret atau merobek kertasnya dari luar etalase!
* **Maksudnya di Flutter:** Di `AccountState`, getter list dibuat begini:
  ```dart
  List<User> get accounts => List.unmodifiable(_accounts);
  ```
  Ini mengunci list agar halaman UI di luar tidak bisa iseng memanggil `accounts.clear()` atau `accounts.add()` secara ilegal tanpa melewati method resmi yang memanggil `notifyListeners()`.

---

### 14. copyWith (pada Model User)
* **Analoginya:** Mesin fotokopi ajaib. Kamu masukkan KTP lama kamu, mesinnya mencetak KTP baru yang persis sama, tapi foto atau alamatnya sudah diganti yang baru. KTP fisik lama tetap utuh, dan sekarang kamu punya KTP baru dengan data teranyar.
* **Maksudnya di Flutter:** Karena atribut pada class `User` bersifat `final` (tidak bisa diubah nilainya langsung), method `copyWith` dipakai untuk menduplikasi objek User lama dengan mengganti sebagian nilai saja (misalnya nama atau usia baru) saat edit profil.

---

## 💻 3. Bedah Kode: Apa Saja yang Diubah & Kenapa?

Ini contekan per file biar kamu paham fungsi tiap baris kodenya saat ditanya dosen:

---

### 1. `lib/models/user.dart`
**Apa yang ditambah?** Method `copyWith()`.
```dart
User copyWith({String? name, String? email, int? age, String? role, String? phone, String? major}) {
  return User(
    name: name ?? this.name,
    nim: nim, // NIM dikunci, nggak bisa diubah
    email: email ?? this.email,
    password: password, // Password juga aman
    age: age ?? this.age,
    role: role ?? this.role,
    phone: phone ?? this.phone,
    major: major ?? this.major,
  );
}
```
* **Penjelasan:** Bikin objek `User` baru hasil salinan dari objek lama. Tanda `??` artinya: kalau ada data baru pakai yang baru, kalau tidak ada (null) pakai data lama.

---

### 2. `lib/state/account_state.dart` *(File Baru)*
Ini adalah **Markas Pusat Data Akun** kita.
* **`_accounts` & `_currentUser` pakai garis bawah `_`:** Artinya datanya dirahasiakan (*private*). Halaman UI luar nggak boleh otak-atik data ini secara langsung.
* **`register(User user)`**: Mengecek apakah NIM sudah ada. Kalau belum, masukkan ke list akun, catat riwayatnya, lalu bunyikan `notifyListeners()`.
* **`login(nim, password)`**: Mencari akun yang cocok. Kalau ketemu, simpan ke `_currentUser`, catat riwayat, lalu bunyikan `notifyListeners()`.
* **`updateProfile(name, email, age)`**: Bikin User baru pakai `copyWith`, perbarui list akun dan `_currentUser`, lalu bunyikan `notifyListeners()`.
* **`logout()`**: Menghapus `_currentUser` jadi `null`, catat riwayat, dan bunyikan `notifyListeners()`.

---

### 3. `lib/state/theme_state.dart` *(File Baru - Tugas Mandiri)*
Ini **Markas Pengatur Mode Gelap (Dark Mode)**.
```dart
class ThemeState extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  void setDark(bool value) {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _mode) return; // Kalau temanya sama, abaikan
    _mode = newMode;
    notifyListeners(); // Kasih tahu MaterialApp biar ganti tema
  }
}
```

---

### 4. `lib/main.dart`
**Apa yang diubah?** Membungkus aplikasi dengan `MultiProvider`.
```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AccountState(seedAccount: MyApp.sampleUser),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeState(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
```
* **Kenapa ditaruh di atas `MyApp()`?** Biar `AccountState` dan `ThemeState` berada di posisi paling atas pohon widget. Jadi semua halaman yang dibuka nanti lewat `Navigator.push` tetap bisa mengakses data akun dan tema.
* `themeMode: context.select<ThemeState, ThemeMode>((s) => s.mode)`: Membaca status tema biar pas saklar diklik, seluruh aplikasi langsung berubah gelap.

---

### 5. `lib/pages/welcome_page.dart`
* **Sebelumnya:** Butuh nerima `sampleUser` di constructor.
* **Sekarang:** Bersih tanpa parameter constructor! Cukup `const WelcomePage()`.
* **Kodingan Kerennya:**
  ```dart
  Text('Akun terdaftar: ${context.watch<AccountState>().accounts.length}')
  ```
  Karena pakai `context.watch`, pas ada mahasiswa baru yang daftar di halaman Register, begitu balik ke Welcome, angka ini otomatis nambah dari 1 jadi 2!

---

### 6. `lib/pages/register_page.dart`
* Pas tombol Daftar diklik:
  ```dart
  final success = context.read<AccountState>().register(user);
  if (!success) {
    // Kalau NIM kembar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('NIM sudah terdaftar')),
    );
    return;
  }
  Navigator.pop(context, true); // Balik sambil ngabarin 'berhasil'
  ```
  * Pakai `context.read` karena ini aksi di dalam tombol, bukan tampilan teks yang harus dipantau terus.

---

### 7. `lib/pages/login_page.dart`
* Pas tombol Masuk diklik:
  ```dart
  final success = context.read<AccountState>().login(
    nimController.text.trim(),
    passwordController.text,
  );
  if (!success) {
    // Salah password/NIM
    setState(() {
      message = 'NIM atau kata sandi salah';
    });
    return;
  }
  // Pindah ke Home tanpa perlu oper parameter user lagi!
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => const HomePage()),
  );
  ```

---

### 8. `lib/pages/edit_profile_page.dart` *(File Baru)*
* **Di `initState()`:**
  ```dart
  final user = context.read<AccountState>().currentUser!;
  nameController = TextEditingController(text: user.name);
  ```
  Kita ambil nama, email, dan usia pengguna saat ini buat nampilin teks awal di kotak form.
* **NIM dibuat `enabled: false`:** Supaya nggak bisa diedit sembarangan (kotaknya terkunci abu-abu).
* **Pas tombol Simpan diklik:**
  Memanggil `context.read<AccountState>().updateProfile(...)`. Seketika data profil di Home dan Drawer langsung berubah!

---

### 9. `lib/pages/history_page.dart` *(File Baru)*
* Halaman ini isinya daftar aktivitas (Login, Register, Edit Profil, Logout).
* Dibungkus pakai `Consumer<AccountState>`: Supaya cuma daftar `ListView`-nya aja yang di-rebuild kalau ada riwayat baru, AppBar atasnya nggak usah ikut-ikutan render ulang.

---

### 10. `lib/pages/home_page.dart`
* **Membaca user yang lagi login:**
  ```dart
  final user = context.select<AccountState, User?>((s) => s.currentUser);
  if (user == null) return const Scaffold();
  ```
* **Chip Angka di Pojok Kanan Atas (AppBar):**
  Pakai `Selector<AccountState, int>` buat mantau `s.activities.length`.
* **Di Drawer ada menu baru:**
  1. Edit Profil -> Membuka `EditProfilePage`.
  2. Riwayat Aktivitas -> Membuka `HistoryPage`.
  3. Saklar Mode Gelap -> Mengubah tema jadi gelap/terang pakai `Consumer<ThemeState>`.
  4. Keluar -> Konfirmasi dialog, tutup semua halaman, lalu panggil `account.logout()`.

---

## 📝 4. Jawaban Pertanyaan Analisis (8.5.5) — Siap Salin ke Laporan!

### ❓ Soal 1: 
**Kenapa `context.read` lebih cocok di tombol (`onPressed`) daripada `context.watch`? Apa bahayanya kalau pakai `context.watch` di situ?**
* **Jawaban Gampang:** 
  Tombol itu tujuannya cuma ngejalanin perintah (misal: "tolong login-kan data ini"). Tombol nggak perlu mantau perubahan layar. Kalau kita nekat pasang `context.watch` di dalam fungsi klik tombol, Flutter bakal melempar error (*crash*). Kenapa? Karena `watch` cuma boleh dipasang di tempat yang menggambar UI (method `build`), bukan di aksi tombol sesaat.

### ❓ Soal 2:
**Bandingkan `Consumer` sama `context.watch` di method build. Kapan `Consumer` atau `Selector` lebih untung dari sisi performa?**
* **Jawaban Gampang:** 
  Kalau pakai `context.watch` di method build, satu halaman penuh beserta tombol, background, dan header bakal digambar ulang dari nol. Boros tenaga HP!
  Nah, `Consumer` dan `Selector` itu kayak dokter bedah: cuma bagian kecil yang dibungkus aja yang dibikin ulang.
  * *Contoh di aplikasi kita:* Chip angka di pojok AppBar `HomePage`. Dia pakai `Selector` buat mantau jumlah riwayat doang. Pas kamu edit nama profil, Chip ini diam aja nggak ikut digambar ulang, jadi aplikasi tetap enteng dan nggak lag!

### ❓ Soal 3:
**Kenapa Provider ditaruh di atas `MaterialApp`, bukan di dalam `HomePage`? Apa yang terjadi kalau ditaruh di `HomePage`?**
* **Jawaban Gampang:** 
  Karena semua halaman (Welcome, Login, Register, Home, Edit Profil) posisinya ada di bawah `MaterialApp`. Kalau Provider ditaruh di dalam `HomePage`:
  1. Halaman Login dan Register bakal *crash* (layar merah) karena teriak: *"Mana datanya? Gue nggak nemu Provider!"*.
  2. Begitu kamu logout dari `HomePage`, halaman Home dihancurkan dari memori, dan data akun yang tersimpan di dalamnya bakal **ikut hilang lenyap seketika**.

### ❓ Soal 4:
**Case Method: Kalau aplikasi mau ditambah fitur Jadwal Kuliah dan Nilai KHS yang punya state sendiri, gimana rancangannya biar rapi?**
* **Jawaban Gampang:**
  Bikin class state masing-masing (jangan ditumpuk jadi satu):
  * `AccountState`: Khusus akun & profil.
  * `ThemeState`: Khusus tema gelap.
  * `ScheduleState`: Khusus jadwal kuliah & ruangan.
  * `GradeState`: Khusus nilai, IPK, dan KHS.
  Lalu semuanya didaftarkan rapi di `main.dart` pakai `MultiProvider`:
  ```dart
  MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AccountState(...)),
      ChangeNotifierProvider(create: (_) => ThemeState()),
      ChangeNotifierProvider(create: (_) => ScheduleState()),
      ChangeNotifierProvider(create: (_) => GradeState()),
    ],
    child: const MyApp(),
  )
  ```
  Dengan cara ini, kodingan tetap bersih (*modular*), dan kalau modul Jadwal lagi diupdate, modul Nilai dan Akun nggak bakal terganggu sama sekali.

---

## 🚀 5. Urutan Simulasi Pengujian Pas Maju ke Dosen

Biar pas ditest dosen kamu pede 100%, ikuti urutan ini:
1. **Jalankan Aplikasi:** Di layar Welcome, tunjukkin tulisan `Akun terdaftar: 1`.
2. **Coba Daftar Akun Baru:** Klik Daftar, masukkan nama kamu, NIM baru, email, dan password. Pas diklik Daftar, kembali ke Login dan muncul pesan hijau. Pas balik ke Welcome, tunjukkin angkanya udah jadi `Akun terdaftar: 2`!
3. **Coba Daftar NIM yang Sama:** Coba masukkan NIM yang barusan lagi -> SnackBar merah keluar: `"NIM sudah terdaftar"`.
4. **Login:** Masuk pakai akun kamu. Masuk ke Beranda.
5. **Coba Tombol Back:** Tekan tombol Back di HP/emulator -> Aplikasi nggak bakal balik ke Login (karena pakai `pushReplacement`).
6. **Edit Profil:** Klik tombol "Edit Profil". Ganti nama kamu dan usia. Klik Simpan. Tunjukkin ke dosen: **"Pak/Bu, lihat nama di Beranda dan di Header Drawer langsung berubah seketika tanpa perlu refresh!"**
7. **Buka Riwayat Aktivitas:** Tunjukkin log waktu aktivitas `[HH:mm] Login berhasil`, `[HH:mm] Profil diperbarui`.
8. **Uji Mode Gelap:** Buka Drawer, pencet saklar "Mode Gelap". Seketika seluruh aplikasi jadi hitam keren.
9. **Logout:** Klik Keluar di Drawer, konfirmasi Keluar -> Balik ke halaman Welcome dengan bersih.
