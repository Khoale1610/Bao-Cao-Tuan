// Cấu hình thực tế kết nối dự án Firebase: educloud-notes-demo (Project #887227680514)
// - Authentication & Cloud Firestore: Kết nối trực tiếp Firebase Cloud (Spark Free)
// - Firebase Storage: Kết nối Firebase Storage Emulator cục bộ (:9199) theo Cách 2

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  /// Đã kết nối cấu hình thật cho dự án `educloud-notes-demo`!
  static bool get isConfigured => true;

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.windows:
        return windows;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAkxzJuoalBptgQpYm_B2gFzV9TXMeMRkc',
    appId: '1:887227680514:web:c371de7bbef4cba67a641b',
    messagingSenderId: '887227680514',
    projectId: 'educloud-notes-demo',
    authDomain: 'educloud-notes-demo.firebaseapp.com',
    storageBucket: 'educloud-notes-demo.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAkxzJuoalBptgQpYm_B2gFzV9TXMeMRkc',
    appId: '1:887227680514:android:e72f7f60fd282cf67a641b',
    messagingSenderId: '887227680514',
    projectId: 'educloud-notes-demo',
    storageBucket: 'educloud-notes-demo.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAkxzJuoalBptgQpYm_B2gFzV9TXMeMRkc',
    appId: '1:887227680514:web:c371de7bbef4cba67a641b',
    messagingSenderId: '887227680514',
    projectId: 'educloud-notes-demo',
    authDomain: 'educloud-notes-demo.firebaseapp.com',
    storageBucket: 'educloud-notes-demo.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAkxzJuoalBptgQpYm_B2gFzV9TXMeMRkc',
    appId: '1:887227680514:web:c371de7bbef4cba67a641b',
    messagingSenderId: '887227680514',
    projectId: 'educloud-notes-demo',
    storageBucket: 'educloud-notes-demo.firebasestorage.app',
    iosBundleId: 'com.educloud.firebaseFlutterDemo',
  );
}
