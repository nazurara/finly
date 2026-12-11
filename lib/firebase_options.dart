// Pengaturan Firebase untuk Finly (project: fiinly).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    throw UnsupportedError('Untuk Android/iOS jalankan "flutterfire configure".');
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
