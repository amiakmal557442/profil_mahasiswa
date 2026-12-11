# NOTE PRAKTIKUM 12: BUILD DAN DEPLOYMENT APLIKASI

> **Mata Kuliah:** Praktikum Pemrograman Mobile  
> **Modul:** Bab XIII – Build dan Deployment *(Praktikum Terakhir!)*  
> **Aplikasi:** Profil Mahasiswa (`pertemuan_ketiga`)  
> **Penulis:** Muhammad Akmal Ahsan (NIM: 241011124)  
> **Gaya Bahasa:** Santai, jelas, gampang diingat saat asistensi/check-off, dan bebas dari data sensitif/kata sandi!

---

## 1. Gambaran Besar: Apa Tujuan Praktikum Terakhir Ini?

Di Praktikum 1 sampai 11, kita sudah bikin seluruh fitur aplikasi + mengujinya dengan 59 unit/widget test + integration test.  
Nah, di **Praktikum 12**, kita **tidak mengubah kode Dart sama sekali**. Fokus kita adalah tahap akhir siklus pengembangan perangkat lunak (**Release Engineering & Deployment**):
1. Menyiapkan **identitas & aset rilis** (nama aplikasi di launcher, app icon, splash screen native, versi `versionName+versionCode`).
2. Membuat **tanda tangan digital (Upload Keystore `.jks`)** dan mengamankan kredensial (`android/key.properties` + `.gitignore`).
3. Menjalankan **Quality Gate** (`flutter analyze` + `flutter test`) sebelum build.
4. Membangun paket rilis **APK** & **Android App Bundle (AAB)** yang dikecilkan oleh **R8 (`isMinifyEnabled` + `isShrinkResources`)**.
5. Membandingkan ukuran build, menganalisis komponen terbesar (`--analyze-size`), serta memahami alur rilis di **Google Play Console**.

---

## 2. Konsep-Konsep Kunci (Wajib Hafal Buat Check-Off!)

### A. Identitas & Versi Aplikasi
- **`android:label`** (di `AndroidManifest.xml`): Nama aplikasi yang muncul di bawah ikon pada layar utama HP → diubah menjadi **`Profil Mahasiswa`**.
- **`applicationId`** (di `android/app/build.gradle.kts`): ID unik aplikasi di Android & Google Play. Di dunia nyata, Google Play menolak awalan `com.example.*` dan **tidak bisa diubah lagi setelah rilis**. *(Di praktikum simulasi ini kita pertahankan `com.example.pertemuan10` sesuai izin Subbab 13.4.1 karena sudah terikat dengan `google-services.json` Firebase dari Praktikum 10).*
- **`version: 1.0.0+1`** (di `pubspec.yaml`):
  - **`1.0.0` (`versionName`)**: Label versi yang dilihat pengguna di Play Store / Settings HP.
  - **`1` (`versionCode`)**: Bilangan bulat internal yang **wajib selalu naik** di setiap unggahan baru ke Google Play (misal `1.0.1+2`, `1.1.0+3`, `1.1.0+4`). Unggahan dengan `versionCode` sama akan ditolak!

### B. APK vs AAB (Android App Bundle)
| Aspek | APK (`.apk`) | AAB (`.aab`) |
| :--- | :--- | :--- |
| **Fungsi** | Paket siap pasang langsung di HP Android | Format publikasi resmi untuk diunggah ke Google Play Console |
| **Install langsung?** | ✅ Ya (`adb install` atau tap file APK) | ❌ Tidak bisa langsung di-install (harus lewat Play Store atau `bundletool`) |
| **Ukuran unduhan user** | Besar (jika universal: memuat semua arsitektur CPU & semua ukuran layar sekaligus) | Kecil! Google Play otomatis merakit **Split APK** yang cuma berisi arsitektur & layar HP si pengguna |
| **Aturan Google Play** | Ditolak untuk aplikasi baru sejak Agustus 2021 | **Wajib** untuk semua aplikasi baru di Google Play |

### C. Keystore, Upload Key, & Play App Signing
Bayangkan **Keystore (`.jks`)** itu seperti **stempel tanda tangan resmi + segel keaslian** milik developer. Android menolak meng-update aplikasi kalau tanda tangan versi baru beda dari versi lama!
- **Upload Key:** Kunci privat yang kita pegang di laptop (`upload-keystore.jks`) untuk menandatangani `.aab` sebelum diunggah ke Google Play.
- **App Signing Key (di Play App Signing):** Kunci master yang disimpan aman di server Google. Saat kita unggah AAB yang ditandatangani *upload key*, Google memverifikasinya, lalu menandatangani ulang APK untuk pengguna memakai *app signing key*.
- **Kenapa Play App Signing itu penyelamat hidup?**  
  Kalau laptop rusak atau *upload key* hilang, kita masih bisa minta **reset upload key** di Google Play Console selama *Play App Signing* aktif! Tanpa *Play App Signing*, kehilangan keystore = aplikasi **mati total tidak bisa di-update selamanya** (harus upload aplikasi baru dengan `applicationId` baru dan kehilangan semua pengguna lama).
- **Aturan Emas Keamanan:** `android/key.properties` dan `*.jks` **HARAM masuk ke Git/repository** dan **TIDAK BOLEH ditampilkan kata sandinya** di laporan atau screenshot! Makanya keduanya kita masukkan ke `.gitignore`.

### D. R8: `isMinifyEnabled` dan `isShrinkResources`
Di `android/app/build.gradle.kts` blok `buildTypes.release`:
- **`isMinifyEnabled = true`**: Mengaktifkan compiler **R8** untuk menghapus kode/class yang tidak terpakai (*code shrinking*) dan memperpendek nama simbol (*obfuscation*).
- **`isShrinkResources = true`**: Menghapus file resource (gambar/XML) yang tidak terpakai oleh kode yang tersisa.
- Selain itu, Flutter otomatis melakukan **tree-shaking font ikon** (`MaterialIcons-Regular.otf` turun dari **1,64 MB → 5 KB**, hemat **99,7%**!).

---

## 3. Hasil Pengukuran Nyata di Proyek Kita (Tabel 13.7 & Tugas Mandiri 13.5.4)

### A. Perbandingan Ukuran Build (Tabel 13.7)
| Jenis Build | Perintah | Ukuran Nyata (MB) | Keterangan |
| :--- | :--- | :---: | :--- |
| **APK debug** | `flutter build apk --debug` | **167,49 MB** | Menyertakan JIT compiler, debug symbols, VM service/Hot Reload, tanpa optimasi R8 |
| **APK release (minify & shrink)** | `flutter build apk --release` | **53,32 MB** | Kompilasi AOT, R8 minify + shrink aktif, font tree-shaken (turun **68,2%** dari debug!) |
| **App Bundle release** | `flutter build appbundle --release` | **53,80 MB** | Format unggahan Play Console (memuat semua ABI); pengguna hanya mengunduh ~18–20 MB |

### B. Build Split-per-ABI (`flutter build apk --release --split-per-abi`)
- `app-armeabi-v7a-release.apk` (HP Android 32-bit): **17,74 MB**
- `app-arm64-v8a-release.apk` (HP Android modern 64-bit): **20,16 MB**
- `app-x86_64-release.apk` (Emulator PC 64-bit): **21,55 MB**

*(Terbukti tiap APK per arsitektur jauh lebih kecil ~60–67% dibandingkan APK gabungan 53,32 MB!)*

### C. 3 Komponen Terbesar Hasil `--analyze-size` (APK arm64: total 20,4 MB)
File analisis tersimpan di `apk-code-size-analysis_01.json` (bisa dibuka via `dart devtools --appSizeBase=...`):
1. **`lib/arm64-v8a` (~17 MB):** Library native C/C++ (Flutter engine `libflutter.so`, kode Dart AOT `libapp.so` ~6 MB dengan `package:flutter` 3 MB, serta native Firebase/gRPC). *(Kode proyek kita sendiri `package:pertemuan_ketiga` cuma **91 KB**!)*
2. **`classes.dex` (~2 MB):** Bytecode Android/Kotlin/AndroidX/Firebase SDK yang sudah di-minify oleh R8.
3. **`assets/flutter_assets` (~596 KB):** Aset font `Poppins`, gambar logo ITH, dan font ikon hasil tree-shaking *(diikuti `resources.arsc` sebesar **224 KB**)*.

### D. Verifikasi Sertifikat Release
- **Owner:** `CN=Muhammad Akmal Ahsan, OU=Ilmu Komputer, O=ITH, L=Parepare, ST=Sulawesi Selatan, C=ID` *(bukan `Android Debug`!)*
- **Alias:** `upload` | **Masa berlaku:** hingga tahun 2054 (10.000 hari)
- **Tips Penting Check-Off (AGP 9.x):** Pada Android Gradle Plugin versi 9, `app-release.apk` menggunakan *APK Signature Scheme v2/v3* (tanpa v1 JAR signing), sehingga `keytool -printcert -jarfile app-release.apk` akan menulis `Not a signed jar file`. Cara mengeceknya yang benar adalah menggunakan **`apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk`** atau **`keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab`**!

---

## 4. Pipeline Quality Gate & Skrip Otomatis (`tool/release.ps1`)

Di **Tugas Mandiri 13.5.1**, kita membuat skrip `tool/release.ps1` (Windows PowerShell) dan `tool/release.sh` (macOS/Linux):
```powershell
function Step($cmd) {
    Write-Host ">> $cmd"
    Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Gagal: $cmd"
        exit 1
    }
}

Step 'flutter analyze'
Step 'flutter test'
Step 'flutter build appbundle --release'
```
- **Kenapa pakai `$LASTEXITCODE`?** Di PowerShell, error dari perintah eksternal (`flutter analyze` / `flutter test`) tidak otomatis menghentikan skrip seperti `set -e` di Bash. Dengan mengecek `$LASTEXITCODE -ne 0`, jika ada 1 saja error lint atau test yang gagal, skrip langsung berhenti (`exit 1`) sehingga **build rilis tidak akan pernah jalan dari kode yang cacat**.

---

## 5. Jalur Rilis Google Play Console (Tabel 13.8)
Urutan rilis bertahap di Google Play supaya bug tertangkap sebelum sampai ke jutaan user:
1. **Internal testing:** Tim inti / penguji internal (sangat cepat, hampir instan).
2. **Closed testing:** Penguji terundang via daftar email / Google Group (umpan balik terarah).
3. **Open testing:** Siapa saja di Play Store boleh ikut beta testing.
4. **Production:** Rilis publik untuk seluruh pengguna Play Store (bisa *staged rollout* 10% → 50% → 100%).

*(Catatan kebijakan Play Store: Aplikasi kita mengumpulkan **Nama, NIM, dan Email** lewat Firebase, sehingga wajib dideklarasikan pada **Data Safety Form** dan menyediakan mekanisme penghapusan akun sesuai kebijakan Google Play).*

---

## 6. Jawaban Lengkap 5 Pertanyaan Analisis (Subbab 13.5.6)

### Pertanyaan 1:
> **Jelaskan perbedaan APK dan Android App Bundle, termasuk alasan Google Play mewajibkan format AAB untuk aplikasi baru!**

**Jawaban:**
- **APK (Android Package):** Berkas paket instalasi siap pasang yang dapat langsung di-install ke perangkat Android (melalui `adb install` atau langsung dari file manager). Namun, APK universal harus membawa seluruh binary arsitektur CPU (`armeabi-v7a`, `arm64-v8a`, `x86_64`), seluruh kepadatan layar (`hdpi`, `xhdpi`, `xxhdpi`), dan semua bahasa dalam satu berkas besar (pada proyek ini: **53,32 MB**).
- **AAB (Android App Bundle):** Format publikasi modular yang hanya diunggah ke Google Play Console dan **tidak dapat dipasang langsung** di perangkat tanpa diproses terlebih dahulu (misalnya oleh Google Play atau `bundletool`).
- **Alasan Google Play Mewajibkan AAB (sejak Agustus 2021):**
  1. **Penghematan Ukuran Unduhan Pengguna (Dynamic Delivery):** Google Play merakit *Split APK* yang hanya menyertakan arsitektur CPU, kepadatan layar, dan bahasa yang sesuai dengan perangkat pengguna (pada proyek ini turun dari 53,32 MB menjadi hanya ~17,7–20,2 MB).
  2. **Integrasi Play App Signing:** Mewajibkan AAB memastikan manajemen kunci rilis lebih aman di bawah infrastruktur Google.
  3. **Dukungan Fitur Modern:** Memungkinkan *Play Feature Delivery* (unduh fitur sesuai kebutuhan) dan *Play Asset Delivery* untuk aset berukuran besar.

---

### Pertanyaan 2:
> **Jelaskan perbedaan upload key dan app signing key pada Play App Signing, serta alasan `key.properties` dan berkas keystore tidak boleh masuk ke repository!**

**Jawaban:**
- **Perbedaan Upload Key vs App Signing Key:**
  - **Upload Key:** Kunci privat yang dibuat dan disimpan oleh pengembang (`upload-keystore.jks`) untuk menandatangani AAB sebelum diunggah ke Google Play Console. Gunanya untuk membuktikan kepada Google bahwa paket tersebut benar-benar berasal dari pengembang resmi.
  - **App Signing Key:** Kunci utama (*master signing key*) yang disimpan dan dikelola secara aman di infrastruktur server Google melalui layanan **Play App Signing**. Google memverifikasi tanda tangan *upload key*, menghapusnya, lalu menandatangani ulang APK yang akan didistribusikan ke pengguna menggunakan *app signing key*.
- **Alasan `key.properties` dan `.jks` Tidak Boleh Masuk ke Repository:**
  - Berkas `.jks` berisi **kunci privat kriptografi** dan `key.properties` berisi **kata sandi pembuka kunci tersebut**.
  - Jika keduanya ikut ter-commit ke Git (bahkan di repository privat sekalipun, karena riwayat commit tersimpan permanen dan bisa bocor atau diakses pihak tak berwenang), penyerang dapat menandatangani aplikasi palsu/berbahaya (malware) menggunakan identitas resmi pengembang, menyamar sebagai pembaruan sah (*update hijacking*), dan membahayakan seluruh pengguna aplikasi.

---

### Pertanyaan 3:
> **Berdasarkan Tabel 13.7, jelaskan penyebab perbedaan ukuran APK debug dan APK release!**

**Jawaban:**
Pada Tabel 13.7 hasil pengukuran proyek ini, **APK debug berukuran 167,49 MB**, sedangkan **APK release hanya 53,32 MB** (berkurang **114,17 MB** atau sekitar **68,2%** lebih kecil). Penyebab utamanya adalah:
1. **Mode Kompilasi (JIT vs AOT):** APK debug menyertakan runtime **JIT (Just-In-Time)**, *Dart VM Service*, alat *Hot Reload / Hot Restart*, protokol komunikasi DevTools, serta tabel simbol debugging yang sangat besar. Sebaliknya, APK release dikompilasi penuh menjadi kode mesin native **AOT (Ahead-of-Time)** tanpa alat bantu debugging.
2. **Optimasi R8 (`isMinifyEnabled = true` & `isShrinkResources = true`):** Pada build release, R8 melakukan *code shrinking* (membuang seluruh class/method pustaka yang tidak dipanggil), *obfuscation* (memperpendek nama identifier), dan *resource shrinking* (membuang resource XML/gambar tak terpakai). Pada build debug, seluruh optimasi ini dimatikan agar waktu kompilasi cepat.
3. **Tree-Shaking Aset Font Ikon:** Build release secara otomatis membuang ribuan glif ikon yang tidak dipakai — terbukti dari log build kita, `MaterialIcons-Regular.otf` menyusut dari **1.645.184 byte menjadi hanya 5.068 byte** (pengurangan **99,7%**).

---

### Pertanyaan 4:
> **Berdasarkan eksperimen 13.5.3, jelaskan mengapa build release harus diuji pada perangkat sebelum didistribusikan!**

**Jawaban:**
Pada eksperimen 13.5.3 (menghapus/mengomentari izin `<uses-permission android:name="android.permission.INTERNET" />` di `android/app/src/main/AndroidManifest.xml`):
- **Saat mode debug (`flutter run`):** Aplikasi tetap bisa mengakses internet (registrasi Firebase, login, dan Data Cloud berjalan normal) karena template debug Flutter di `android/app/src/debug/AndroidManifest.xml` **secara otomatis menyuntikkan izin `INTERNET`** agar Hot Reload dan DevTools dapat berkomunikasi dengan laptop.
- **Saat build release (`app-release.apk`):** Manifest debug tidak ikut digabungkan! Akibatnya, seluruh fitur yang memerlukan jaringan (Firebase Auth, Cloud Firestore, dan REST API Data Cloud) **langsung gagal total** saat dipasang di perangkat.
- **Kesimpulan:** Build release menggunakan konfigurasi yang berbeda drastis dari debug (manifest terpisah, optimasi R8 *minify/shrink* yang berisiko menghapus class yang dipanggil via refleksi, sertifikat signing berbeda, serta penonaktifan `assert`). Oleh karena itu, lulus di mode debug **tidak menjamin** aplikasi berjalan baik di mode release — pengujian langsung APK release pada perangkat nyata adalah tahap wajib sebelum distribusi.

---

### Pertanyaan 5 (Case Method):
> **Sebuah tim ingin merilis pembaruan aplikasi tetapi upload keystore lama tidak dapat ditemukan. Jelaskan dampaknya terhadap proses pembaruan di Play Store dan langkah mitigasi yang seharusnya dilakukan sejak awal proyek!**

**Jawaban:**
1. **Dampak Terhadap Proses Pembaruan di Google Play Store:**
   - **Skenario A — Aplikasi Terdaftar di Play App Signing (Standar AAB Modern):** Tim tidak bisa langsung mengunggah AAB yang ditandatangani keystore baru karena tanda tangan tidak cocok dengan *upload key* terdaftar, sehingga rilis pembaruan **tertunda**. Namun, dampaknya **masih dapat dipulihkan**: pemilik akun (*Account Owner*) dapat membuat upload keystore baru, mengekspor sertifikat publik `.pem`, lalu mengajukan **permintaan reset upload key** di Play Console. Setelah disetujui Google (biasanya 1–2 hari kerja), tim bisa kembali merilis pembaruan ke pengguna lama tanpa masalah karena *app signing key* tetap aman di server Google.
   - **Skenario B — Aplikasi Lama Tanpa Play App Signing:** Dampaknya **sangat fatal dan permanen**. Android menolak pembaruan jika tanda tangan berbeda, sehingga aplikasi **tidak akan pernah bisa diperbarui lagi selamanya**. Tim terpaksa mempublikasikan aplikasi baru dengan `applicationId` baru, yang berarti kehilangan seluruh basis pengguna lama, rating, ulasan, riwayat unduhan, dan peringkat pencarian di Play Store.
2. **Langkah Mitigasi yang Seharusnya Dilakukan Sejak Awal Proyek:**
   - **Wajib mengaktifkan Play App Signing** dan menggunakan format AAB sejak rilis pertama.
   - **Backup terenkripsi berlapis (3-2-1):** Menyimpan salinan berkas `.jks` dan kata sandinya di *Password Manager* tim / *Secrets Vault* perusahaan yang terenkripsi (seperti 1Password, HashiCorp Vault, atau Google Secret Manager) serta penyimpanan cadangan terpisah — bukan hanya di laptop satu orang developer.
   - **Integrasi CI/CD Secrets:** Menyimpan kredensial signing di *CI/CD Encrypted Secrets* (misal GitHub Actions Secrets) dan menjaga `.gitignore` agar `key.properties` serta `*.jks` tidak pernah masuk repository.
   - **Dokumentasi & Serah Terima (Ownership):** Mencatat alias, lokasi backup, dan prosedur reset upload key secara resmi agar tim tidak bergantung pada satu individu saja.

---

## 7. Penutup
Selamat! 🎉 Dari **Praktikum 1** sampai **Praktikum 12**, aplikasi **Profil Mahasiswa** telah melewati seluruh siklus rekayasa perangkat lunak mobile secara lengkap: perancangan UI → form & validasi → navigasi → state management Provider → REST API → offline-first SQLite & SharedPreferences → Firebase Cloud (Auth, Firestore, FCM) → automated testing & DevTools → hingga **Build Release & Deployment**!
