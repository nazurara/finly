import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'cloud.dart';
import 'firebase_options.dart';
import 'state.dart';

/// Login lewat Firebase (email & Google). Kalau Firebase belum diatur,
/// aplikasi tetap jalan dan hanya mode tamu yang bisa dipakai.
class Auth {
  static bool siap = false;

  /// Pesan asli kalau Firebase gagal dinyalakan (untuk mencari penyebabnya).
  static String galat = '';

  static const belumSiap = 'Login email & Google belum aktif karena Firebase belum disambungkan. Untuk sekarang, masuk sebagai tamu dulu.';

  static Future<void> init() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      siap = true;
      Cloud.pasang();
    } catch (e) {
      siap = false;
      galat = '$e';
      debugPrint('Firebase gagal dinyalakan: $e');
      if (app.masuk) app.keluar();
      return;
    }
    try {
      // Di web, sesi login dipulihkan sebentar setelah aplikasi dibuka.
      final u = await FirebaseAuth.instance.authStateChanges().first.timeout(const Duration(seconds: 6));
      if (!app.masuk) return;
      if (u == null || u.uid != app.uid) {
        // Sesi login sudah berakhir di perangkat ini: kembali ke halaman login.
        app.keluar();
        return;
      }
      // Ambil progres terbaru dari cloud (misalnya habis main di perangkat lain).
      final data = await Cloud.ambil(u.uid);
      if (data != null) app.gantiAkun(app.akunJenis, id: u.uid, email: app.akunEmail, cloud: data);
    } catch (_) {
      // Offline atau lambat: tetap pakai progres yang tersimpan di perangkat.
    }
  }

  /// Pesan untuk ditampilkan setelah login berhasil (misalnya progres tamu ikut dipindah).
  static String? pesanMasuk;

  static Future<void> _masukKe(String jenis, User? u, {String emailCadangan = ''}) async {
    if (u == null) throw FirebaseAuthException(code: 'user-not-found');
    final data = await Cloud.ambil(u.uid);
    final nama = (u.displayName ?? '').trim().split(' ').first;
    final pindah = app.gantiAkun(jenis, id: u.uid, email: u.email ?? emailCadangan, cloud: data, namaAwal: nama);
    pesanMasuk = pindah
        ? 'Progres tamu dipindah ke akunmu'
        : data != null
            ? 'Progres akunmu sudah dimuat'
            : null;
    await Cloud.kirimSekarang();
  }

  static String get namaTampil {
    if (!siap) return app.namaTampil;
    final u = FirebaseAuth.instance.currentUser;
    return (u?.displayName?.trim().isNotEmpty ?? false) ? u!.displayName! : app.namaTampil;
  }

  static Future<String?> masukEmail(String email, String sandi) async {
    if (!siap) return belumSiap;
    try {
      final c = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(), password: sandi);
      await _masukKe('email', c.user, emailCadangan: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesan(e.code);
    } catch (_) {
      return 'Gagal masuk. Coba lagi sebentar.';
    }
  }

  static Future<String?> daftarEmail(String email, String sandi) async {
    if (!siap) return belumSiap;
    try {
      final c = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email.trim(), password: sandi);
      await _masukKe('email', c.user, emailCadangan: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesan(e.code);
    } catch (_) {
      return 'Gagal mendaftar. Coba lagi sebentar.';
    }
  }

  static Future<String?> masukGoogle() async {
    if (!siap) return belumSiap;
    try {
      final p = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
      final c = kIsWeb ? await FirebaseAuth.instance.signInWithPopup(p) : await FirebaseAuth.instance.signInWithProvider(p);
      await _masukKe('google', c.user);
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesan(e.code);
    } catch (_) {
      return 'Login Google dibatalkan atau gagal.';
    }
  }

  static Future<String?> lupaSandi(String email) async {
    if (!siap) return belumSiap;
    if (email.trim().isEmpty) return 'Isi email dulu, lalu tekan "Lupa sandi".';
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesan(e.code);
    }
  }

  static Future<void> keluar() async {
    app.save();
    await Cloud.kirimSekarang();
    if (siap) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    app.keluar();
  }

  static String _pesan(String code) => switch (code) {
        'invalid-email' => 'Format email belum benar.',
        'user-not-found' || 'invalid-credential' || 'wrong-password' => 'Email atau sandi salah.',
        'email-already-in-use' => 'Email ini sudah terdaftar. Pilih "Masuk".',
        'weak-password' => 'Sandi terlalu pendek, minimal 6 karakter.',
        'too-many-requests' => 'Terlalu banyak percobaan. Tunggu beberapa menit.',
        'network-request-failed' => 'Tidak ada koneksi internet.',
        'popup-closed-by-user' || 'cancelled-popup-request' || 'web-context-canceled' => 'Login Google dibatalkan.',
        'operation-not-allowed' => 'Cara login ini belum diaktifkan di Firebase Console.',
        'unauthorized-domain' => 'Domain ini belum diizinkan di Firebase Console › Authentication › Settings.',
        _ => 'Gagal masuk ($code).',
      };
}
