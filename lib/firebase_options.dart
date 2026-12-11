// File konfigurasi Firebase Options (Default Firebase Options)
// Sesuai Praktikum 10 - Subbab 11.4.2
// Project Firebase: pemrograman-mobile-9aea2

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Konfigurasi Android (dari google-services.json)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDI9FPqDAxUSMN6CiX7CmANUNt483mGA5E',
    appId: '1:1084405841060:android:291aa3f40e6a870ac1fa31',
    messagingSenderId: '1084405841060',
    projectId: 'pemrograman-mobile-9aea2',
    storageBucket: 'pemrograman-mobile-9aea2.firebasestorage.app',
  );

  // Untuk Web/Windows, tambahkan Web App di Firebase Console jika ingin menjalankan di browser
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDI9FPqDAxUSMN6CiX7CmANUNt483mGA5E',
    appId: '1:1084405841060:android:291aa3f40e6a870ac1fa31',
    messagingSenderId: '1084405841060',
    projectId: 'pemrograman-mobile-9aea2',
    authDomain: 'pemrograman-mobile-9aea2.firebaseapp.com',
    storageBucket: 'pemrograman-mobile-9aea2.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDI9FPqDAxUSMN6CiX7CmANUNt483mGA5E',
    appId: '1:1084405841060:android:291aa3f40e6a870ac1fa31',
    messagingSenderId: '1084405841060',
    projectId: 'pemrograman-mobile-9aea2',
    storageBucket: 'pemrograman-mobile-9aea2.firebasestorage.app',
    iosBundleId: 'com.example.pertemuan10',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDI9FPqDAxUSMN6CiX7CmANUNt483mGA5E',
    appId: '1:1084405841060:android:291aa3f40e6a870ac1fa31',
    messagingSenderId: '1084405841060',
    projectId: 'pemrograman-mobile-9aea2',
    storageBucket: 'pemrograman-mobile-9aea2.firebasestorage.app',
    iosBundleId: 'com.example.pertemuan10',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDI9FPqDAxUSMN6CiX7CmANUNt483mGA5E',
    appId: '1:1084405841060:android:291aa3f40e6a870ac1fa31',
    messagingSenderId: '1084405841060',
    projectId: 'pemrograman-mobile-9aea2',
    authDomain: 'pemrograman-mobile-9aea2.firebaseapp.com',
    storageBucket: 'pemrograman-mobile-9aea2.firebasestorage.app',
  );
}
