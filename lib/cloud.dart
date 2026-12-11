import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'state.dart';

/// Penyimpanan progres per akun di Firestore.
/// Setiap akun punya satu dokumen: pemain/{uid}.
class Cloud {
  static bool aktif = false;
  static Timer? _tunda;
  static String? _uidTunda;
  static Map<String, dynamic>? _dataTunda;

  static DocumentReference<Map<String, dynamic>> _doc(String uid) => FirebaseFirestore.instance.collection('pemain').doc(uid);

  /// Dipanggil sekali setelah Firebase siap.
  static void pasang() {
    aktif = true;
    AppState.cloudSimpan = (uid, data) {
      _uidTunda = uid;
      _dataTunda = data;
      // Kumpulkan perubahan selama 2 detik supaya tidak menulis setiap ketukan.
      _tunda?.cancel();
      _tunda = Timer(const Duration(seconds: 2), kirimSekarang);
    };
  }

  /// Ambil progres akun dari cloud. Null kalau belum ada atau gagal dibaca.
  static Future<Map<String, dynamic>?> ambil(String uid) async {
    if (!aktif || uid.isEmpty) return null;
    try {
      final snap = await _doc(uid).get().timeout(const Duration(seconds: 8));
      final raw = snap.data()?['data'];
      if (raw is! String) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  /// Tulis perubahan yang masih menunggu sekarang juga (misalnya sebelum keluar).
  static Future<void> kirimSekarang() async {
    _tunda?.cancel();
    final uid = _uidTunda, data = _dataTunda;
    _uidTunda = null;
    _dataTunda = null;
    if (!aktif || uid == null || data == null) return;
    try {
      await _doc(uid).set({
        'data': jsonEncode(data),
        'last': data['last'] ?? 0,
        'nama': data['nama'] ?? '',
        'diubah': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Gagal (misalnya offline): progres tetap aman di perangkat
      // dan akan terkirim lagi pada penyimpanan berikutnya.
    }
  }
}
