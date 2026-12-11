// Pengaturan Firebase untuk Finly.
//
// CARA ISI (cukup sekali):
// Firebase Console › Project settings › General › Your apps › aplikasi Web (</>)
// › bagian "SDK setup and configuration" › pilih "Config".
// Salin nilai-nilainya ke bagian _web di bawah (ganti tulisan ISI_...).
//
// Kalau kamu menjalankan `flutterfire configure`, file ini akan ditimpa otomatis
// dan Android/iOS ikut teratur. Itu juga boleh.
//
// Selama masih ada ISI_..., login email & Google tidak aktif, tapi mode tamu tetap jalan.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static const FirebaseOptions _web = FirebaseOptions(
    apiKey: 'ISI_apiKey',
    authDomain: 'ISI_authDomain',
    projectId: 'ISI_projectId',
    storageBucket: 'ISI_storageBucket',
    messagingSenderId: 'ISI_messagingSenderId',
    appId: 'ISI_appId',
  );

  static FirebaseOptions get currentPlatform {
    if (_web.apiKey.startsWith('ISI_')) {
      throw UnsupportedError('Firebase belum diisi. Buka lib/firebase_options.dart.');
    }
    if (kIsWeb) return _web;
      return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDWuCBqwddPMSpqIpF4O9zk9igTL6JiVlQ',
    appId: '1:1088998495295:web:6d422f85cfed72b42f548a',
    messagingSenderId: '1088998495295',
    projectId: 'fiinly',
    authDomain: 'fiinly.firebaseapp.com',
    storageBucket: 'fiinly.firebasestorage.app',
  );
}
