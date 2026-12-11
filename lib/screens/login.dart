import 'package:flutter/material.dart';

import '../auth.dart';
import '../main.dart' show Shell;
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'splash.dart' show fadeRoute;

/// Memastikan pemain sudah masuk (bukan tamu) sebelum merawat atau check-in.
/// Mengembalikan true kalau boleh lanjut.
Future<bool> perluMasuk(BuildContext context, String alasan) async {
  if (app.masuk) return true;
  final ok = await showSheet<bool>(
    context,
    (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(child: Image.asset('assets/img/logo.webp', height: 90)),
      const SizedBox(height: 10),
      sheetTitle('Masuk dulu, yuk', '$alasan Akun gratis, dan progresmu tetap tersimpan di perangkat ini.'),
      GoldButton('Masuk atau daftar', icon: 'user', onTap: () => Navigator.pop(c, true)),
      const SizedBox(height: 10),
      LineButton('Nanti saja', onTap: () => Navigator.pop(c, false)),
    ]),
  );
  if (ok == true && context.mounted) {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen(dariGerbang: true)));
  }
  return app.masuk;
}

class LoginScreen extends StatefulWidget {
  final bool dariGerbang;
  const LoginScreen({super.key, this.dariGerbang = false});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _daftar = false, _sibuk = false, _lihat = false;
  String? _err;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  void _lanjut() {
    if (!mounted) return;
    final pesan = Auth.pesanMasuk;
    Auth.pesanMasuk = null;
    final dariTamu = app.tamu;
    if (widget.dariGerbang && dariTamu) {
      Navigator.of(context).pop();
      return;
    }
    // Progres akun bisa berbeda dengan yang tadi tampil, jadi mulai lagi dari Beranda.
    tabIndex.value = 0;
    navKey.currentState?.pushAndRemoveUntil(fadeRoute(const Shell()), (_) => false);
    if (app.masuk) {
      Future.delayed(const Duration(milliseconds: 700), () {
        final ctx = navKey.currentContext;
        if (ctx != null) toast(ctx, pesan ?? 'Berhasil masuk. Selamat merawat!');
      });
    }
  }

  Future<void> _jalankan(Future<String?> Function() f) async {
    setState(() {
      _sibuk = true;
      _err = null;
    });
    final e = await f();
    if (!mounted) return;
    setState(() {
      _sibuk = false;
      _err = e;
    });
    if (e == null) _lanjut();
  }

  void _tamu() {
    app.setAkun('tamu');
    _lanjut();
  }

  InputDecoration _dec(String label, String icon, {Widget? suffix}) => InputDecoration(
        labelText: label,
        labelStyle: body(14, color: C.mute),
        prefixIcon: Padding(padding: const EdgeInsets.all(12), child: Ico(icon, size: 20, color: C.gold)),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0x59000000),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: alpha(C.gold, .4), width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.gold, width: 2)),
      );

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final form = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      FadeSlideIn(child: Center(child: Image.asset('assets/img/logo.webp', height: wide ? 0 : 150))),
      if (!wide) const SizedBox(height: 6),
      FadeSlideIn(delay: 80, child: Text(_daftar ? 'Buat akun' : 'Masuk ke Finly', textAlign: TextAlign.center, style: display(32))),
      const SizedBox(height: 6),
      FadeSlideIn(
        delay: 120,
        child: Text('Masuk untuk merawat cupang dan mengambil lampion harian.', textAlign: TextAlign.center, style: body(14.5, color: C.mute, height: 1.4)),
      ),
      const SizedBox(height: 20),
      if (!Auth.siap)
        FadeSlideIn(
          delay: 140,
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: alpha(C.gold, .12), borderRadius: BorderRadius.circular(14), border: Border.all(color: alpha(C.gold, .35))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Ico('info', size: 18, color: C.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Login email & Google belum disambungkan ke Firebase. Untuk sekarang, pakai mode tamu.', style: body(13, color: C.cream, height: 1.4)),
                  if (Auth.galat.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: SelectableText('Penyebab: ${Auth.galat}', style: body(12, color: C.mute, height: 1.4))),
                ]),
              ),
            ]),
          ),
        ),
      FadeSlideIn(
        delay: 160,
        child: Pressable(
          onTap: _sibuk ? null : () => _jalankan(Auth.masukGoogle),
          child: Container(
            height: 54,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 14, offset: Offset(0, 6))]),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('G', style: TextStyle(fontFamily: 'Figtree', fontSize: 22, fontWeight: FontWeight.w800, foreground: Paint()..shader = const LinearGradient(colors: [Color(0xFF4285F4), Color(0xFF34A853), Color(0xFFFBBC05), Color(0xFFEA4335)]).createShader(const Rect.fromLTWH(0, 0, 20, 22)))),
              const SizedBox(width: 10),
              Text('Lanjut dengan Google', style: body(15.5, w: FontWeight.w800, color: const Color(0xFF2A2A2A))),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: Container(height: 1, color: alpha(C.gold, .2))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text('atau dengan email', style: body(12.5, color: C.mute))),
        Expanded(child: Container(height: 1, color: alpha(C.gold, .2))),
      ]),
      const SizedBox(height: 16),
      FadeSlideIn(
        delay: 200,
        child: TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          style: body(16, w: FontWeight.w600, color: C.white),
          cursorColor: C.gold,
          decoration: _dec('Email', 'mail'),
        ),
      ),
      const SizedBox(height: 12),
      FadeSlideIn(
        delay: 240,
        child: TextField(
          controller: _sandi,
          obscureText: !_lihat,
          autofillHints: [_daftar ? AutofillHints.newPassword : AutofillHints.password],
          style: body(16, w: FontWeight.w600, color: C.white),
          cursorColor: C.gold,
          onSubmitted: (_) => _submit(),
          decoration: _dec(
            'Sandi',
            'lock',
            suffix: IconButton(
              tooltip: _lihat ? 'Sembunyikan sandi' : 'Lihat sandi',
              onPressed: () => setState(() => _lihat = !_lihat),
              icon: Ico(_lihat ? 'eyeoff' : 'eye', size: 20, color: C.mute),
            ),
          ),
        ),
      ),
      if (!_daftar)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _sibuk
                ? null
                : () async {
                    final e = await Auth.lupaSandi(_email.text);
                    if (!mounted) return;
                    setState(() => _err = e);
                    if (e == null) toast(context, 'Tautan atur ulang sandi sudah dikirim ke email');
                  },
            child: Text('Lupa sandi?', style: body(13.5, w: FontWeight.w700, color: C.gold)),
          ),
        )
      else
        const SizedBox(height: 14),
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: _err == null
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: alpha(C.danger, .18), borderRadius: BorderRadius.circular(12), border: Border.all(color: alpha(C.danger, .5))),
                child: Text(_err!, style: body(13.5, w: FontWeight.w600, color: const Color(0xFFFFD6CC))),
              ),
      ),
      GoldButton(_sibuk ? 'Sebentar…' : (_daftar ? 'Daftar' : 'Masuk'), height: 56, onTap: _sibuk ? null : _submit),
      const SizedBox(height: 8),
      TextButton(
        onPressed: () => setState(() {
          _daftar = !_daftar;
          _err = null;
        }),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: _daftar ? 'Sudah punya akun? ' : 'Belum punya akun? '),
            TextSpan(text: _daftar ? 'Masuk' : 'Daftar', style: body(14, w: FontWeight.w800, color: C.gold)),
          ]),
          style: body(14, color: C.mute),
        ),
      ),
      if (!widget.dariGerbang) ...[
        const SizedBox(height: 4),
        LineButton('Masuk sebagai tamu', icon: 'user', onTap: _tamu),
        const SizedBox(height: 8),
        Text('Tamu bisa melihat lapak, panduan, dan main game. Merawat cupang dan lampion harian butuh akun.',
            textAlign: TextAlign.center, style: body(12.5, color: C.mute, height: 1.4)),
      ],
    ]);

    return Scaffold(
      body: NightBg(
        child: SafeArea(
          child: Stack(children: [
            if (widget.dariGerbang) Positioned(left: 12, top: 8, child: RoundIconButton('x', 'Tutup', () => Navigator.of(context).maybePop())),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                child: wide
                    ? ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: Row(children: [
                          Expanded(
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              FadeSlideIn(child: Image.asset('assets/img/logo.webp', width: 420)),
                              const SizedBox(height: 18),
                              Text('Kenal & rawat cupangmu', style: display(30, color: C.goldLight)),
                            ]),
                          ),
                          const SizedBox(width: 40),
                          SizedBox(
                            width: 420,
                            child: Container(
                              padding: const EdgeInsets.all(26),
                              decoration: BoxDecoration(
                                color: const Color(0x66000000),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: alpha(C.gold, .3)),
                                boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 40, offset: Offset(0, 20))],
                              ),
                              child: form,
                            ),
                          ),
                        ]),
                      )
                    : ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: form),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _submit() {
    final email = _email.text.trim(), sandi = _sandi.text;
    if (email.isEmpty || sandi.isEmpty) {
      setState(() => _err = 'Isi email dan sandi dulu.');
      return;
    }
    _jalankan(() => _daftar ? Auth.daftarEmail(email, sandi) : Auth.masukEmail(email, sandi));
  }
}
