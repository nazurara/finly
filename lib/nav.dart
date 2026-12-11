import 'package:flutter/material.dart';

/// Tab aktif di navbar bawah (0 Beranda, 1 Cupang, 2 Main, 3 Toko, 4 Akun).
final tabIndex = ValueNotifier<int>(0);

/// Pindah tab dan tutup semua halaman yang sedang terbuka di atasnya.
void goTab(BuildContext context, int i) {
  Navigator.of(context).popUntil((r) => r.isFirst);
  tabIndex.value = i;
}

/// Navigator utama, dipakai saat layar asal sudah hilang (misalnya setelah Sambutan).
final navKey = GlobalKey<NavigatorState>();
