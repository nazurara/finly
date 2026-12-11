import 'package:flutter/material.dart';

import '../auth.dart';
import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login.dart';
import 'main_hub.dart' show MisiScreen;

/// Pilihan warna latar foto profil.
const warnaAvatar = <(Color, Color)>[
  (Color(0xFFFF8A5A), Color(0xFFB3202A)),
  (Color(0xFFFFD27A), Color(0xFFC07A12)),
  (Color(0xFF9FD98A), Color(0xFF2E7A3A)),
  (Color(0xFF8AD3E0), Color(0xFF1F6E86)),
  (Color(0xFFF2A2C0), Color(0xFFA23468)),
  (Color(0xFFE8D9C0), Color(0xFF6E5A44)),
];

/// Cupang yang bisa dipakai sebagai foto profil: beberapa pilihan awal
/// ditambah semua jenis yang pernah dirawat.
List<Jenis> get pilihanAvatar {
  final ids = <String>{'halfmoon', 'koi', 'crowntail', 'hmgold', ...app.koleksi};
  return [for (final j in jenisList) if (ids.contains(j.id)) j];
}

/// Foto profil: cupang pilihan atau huruf depan nama, di atas latar berwarna.
class ProfilAvatar extends StatelessWidget {
  final double size;
  final String? avatar;
  final int? warna;
  final String? nama;
  const ProfilAvatar({super.key, this.size = 62, this.avatar, this.warna, this.nama});
  @override
  Widget build(BuildContext context) {
    final a = avatar ?? app.avatar;
    final w = warnaAvatar[(warna ?? app.avaWarna).clamp(0, warnaAvatar.length - 1)];
    final n = (nama ?? app.namaTampil).trim();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(center: const Alignment(0, -.3), colors: [w.$1, w.$2], stops: const [0, .75]),
        border: Border.all(color: C.gold, width: 2),
        boxShadow: [BoxShadow(color: alpha(w.$1, .35), blurRadius: 18)],
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (c, an) => ScaleTransition(scale: CurvedAnimation(parent: an, curve: Curves.easeOutBack), child: c),
        child: a.isNotEmpty
            ? Padding(key: ValueKey(a), padding: EdgeInsets.all(size * .1), child: FishImg(jenisById(a), hidup: true))
            : Text(n.isEmpty ? 'T' : n[0].toUpperCase(), key: ValueKey('h$n'), style: display(size * .45, shadow: false)),
      ),
    );
  }
}

void showKoleksi(BuildContext context) {
  showSheet(context, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        sheetTitle('Koleksi cupang'),
        Text('Aktif (${app.ikan.length})', style: body(13, w: FontWeight.w800, color: C.gold)),
        const SizedBox(height: 8),
        if (app.ikan.isEmpty) Text('Belum ada cupang.', style: body(14, color: C.mute)),
        for (final f in app.ikan)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              padding: const EdgeInsets.all(10),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 64, height: 50, child: WarmStage(child: Padding(padding: const EdgeInsets.all(4), child: FishImg(jenisById(f.jenis)))))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(f.nama, style: body(14.5, w: FontWeight.w700, color: C.white)),
                    Text('${jenisById(f.jenis).nama} · ${f.tahap.toLowerCase()} · hari ke-${f.hari}', style: body(12.5, color: C.mute)),
                  ]),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 10),
        Text('Jenis yang pernah dirawat (${app.koleksi.length}/${jenisList.length})', style: body(13, w: FontWeight.w800, color: C.gold)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final j in jenisList) Tag(j.nama, bg: app.koleksi.contains(j.id) ? C.gold : const Color(0x40000000), fg: app.koleksi.contains(j.id) ? C.ink : C.mute),
        ]),
        const SizedBox(height: 14),
        Text('Kenangan (${app.kenangan.length})', style: body(13, w: FontWeight.w800, color: C.gold)),
        const SizedBox(height: 8),
        if (app.kenangan.isEmpty) Text('Belum ada. Semoga cupangmu panjang umur.', style: body(14, color: C.mute)),
        for (final k in app.kenangan)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const IconBox('frame', tone: Tone.cream),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(k.nama, style: body(14.5, w: FontWeight.w700, color: C.white)),
                    Text('${jenisById(k.jenis).nama} · ${k.hari} hari bersamamu', style: body(12.5, color: C.mute)),
                    Text('Penyebab: ${k.sebab}', style: body(12.5, color: C.mute)),
                  ]),
                ),
              ]),
            ),
          ),
      ]));
}

class AkunScreen extends StatelessWidget {
  const AkunScreen({super.key});

  void _editProfil(BuildContext context) {
    final cNama = TextEditingController(text: app.nama);
    final cMotto = TextEditingController(text: app.motto);
    var avatar = app.avatar;
    var warna = app.avaWarna;
    InputDecoration dec(String label, String hint) => InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: body(14, color: C.mute),
          hintStyle: body(15, color: C.mute),
          filled: true,
          fillColor: const Color(0x59000000),
          counterStyle: body(12, color: C.mute),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: alpha(C.gold, .5))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.gold, width: 2)),
        );
    showSheet(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Edit profil'),
          Center(child: ProfilAvatar(size: 92, avatar: avatar, warna: warna, nama: cNama.text.isEmpty ? app.namaTampil : cNama.text)),
          const SizedBox(height: 16),
          TextField(
            controller: cNama,
            maxLength: 16,
            onChanged: (_) => set(() {}),
            style: body(17, w: FontWeight.w700, color: C.white),
            decoration: dec('Nama', 'Tulis namamu'),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: cMotto,
            maxLength: 40,
            style: body(15, color: C.white),
            decoration: dec('Motto', 'Misalnya: Sirip sehat, hati senang'),
          ),
          const SizedBox(height: 8),
          Text('Foto profil', style: body(13, w: FontWeight.w800, color: C.gold)),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _PilihAvatar(on: avatar.isEmpty, onTap: () => set(() => avatar = ''), child: Text(cNama.text.trim().isEmpty ? app.namaTampil[0].toUpperCase() : cNama.text.trim()[0].toUpperCase(), style: display(22, shadow: false))),
            for (final j in pilihanAvatar)
              _PilihAvatar(on: avatar == j.id, onTap: () => set(() => avatar = j.id), child: Padding(padding: const EdgeInsets.all(6), child: FishImg(j))),
          ]),
          const SizedBox(height: 6),
          Text('Rawat jenis cupang baru untuk membuka foto lainnya.', style: body(12, color: C.mute)),
          const SizedBox(height: 14),
          Text('Warna latar', style: body(13, w: FontWeight.w800, color: C.gold)),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (var k = 0; k < warnaAvatar.length; k++)
              Pressable(
                onTap: () => set(() => warna = k),
                hover: 1.12,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [warnaAvatar[k].$1, warnaAvatar[k].$2]),
                    border: Border.all(color: warna == k ? C.goldLight : const Color(0x00000000), width: 3),
                  ),
                  child: warna == k ? const Center(child: Ico('check', size: 18, color: C.white, stroke: 3)) : null,
                ),
              ),
          ]),
          const SizedBox(height: 18),
          GoldButton('Simpan profil', icon: 'check', onTap: () {
            app.nama = cNama.text.trim();
            app.motto = cMotto.text.trim();
            app.avatar = avatar;
            app.avaWarna = warna;
            app.save();
            Navigator.pop(ctx);
            toast(context, 'Profil tersimpan');
          }),
        ]),
      ),
    );
  }

  Future<void> _keluar(BuildContext context) async {
    final ok = await confirmDialog(context, title: 'Keluar dari akun?', message: 'Progresmu aman tersimpan di akun. Masuk lagi kapan saja untuk melanjutkan.', ok: 'Keluar');
    if (ok == true) {
      await Auth.keluar();
      navKey.currentState?.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    }
  }

  void _riwayat(BuildContext context) {
    showSheet(context, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Riwayat koin'),
          if (app.riwayat.isEmpty) Text('Belum ada.', style: body(14, color: C.mute)),
          if (app.riwayat.isNotEmpty)
            RowGroup([
              for (final r in app.riwayat)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.ket, style: body(14, w: FontWeight.w600, color: C.white)),
                        Text(_tgl(r.t), style: body(12, color: C.mute)),
                      ]),
                    ),
                    Text('${r.j > 0 ? '+' : ''}${fmt(r.j)}', style: body(15, w: FontWeight.w800, color: r.j < 0 ? C.coral : C.leaf)),
                  ]),
                ),
            ]),
        ]));
  }

  String _tgl(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    const bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${d.day} ${bln[d.month - 1]}, ${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';
  }

  void _pengingat(BuildContext context) {
    showSheet(context, (c) => ListenableBuilder(
          listenable: app,
          builder: (c, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            sheetTitle('Pengingat perawatan', 'Muncul saat aplikasi dibuka setelah jam yang dipilih. Notifikasi HP menyusul di versi berikutnya.'),
            RowGroup([
              ListRow(icon: 'bell', tone: Tone.cream, title: 'Ingatkan setiap hari', trailing: Toggle(app.pengingat), onTap: () {
                app.pengingat = !app.pengingat;
                app.save();
              }),
            ]),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final j in ['07.00', '12.00', '18.00', '19.00', '20.00'])
                Pill(j, on: app.jamIngat == j, onTap: () {
                  app.jamIngat = j;
                  app.save();
                }),
            ]),
          ]),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => app.masuk ? _akun(context) : const _Tamu(),
    );
  }

  Widget _akun(BuildContext context) {
    final (lv, judul, next) = app.level;
    final prevXp = levels[lv - 1].$1;
    final prog = next == null ? 100.0 : (app.xp - prevXp) / (next - prevXp) * 100;
    Widget tile(String v, String l) => Expanded(
          child: Panel(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(children: [
              Text(v, style: display(22, shadow: false)),
              Text(l, style: body(12, color: C.mute)),
            ]),
          ),
        );
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final kiri = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
        child: Pressable(
          onTap: () => _editProfil(context),
          hover: 1.02,
          builder: (_, h) => Panel(
            border: h ? alpha(C.gold, .7) : null,
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Stack(clipBehavior: Clip.none, children: [
                ProfilAvatar(),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: C.gold, border: Border.all(color: const Color(0xFF3A080B), width: 2)), alignment: Alignment.center, child: const Ico('pencil', size: 11, color: C.ink, stroke: 2.6)),
                ),
              ]),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(app.namaTampil, style: display(22, shadow: false)),
                  if (app.motto.isNotEmpty) Text(app.motto, style: body(13, color: C.cream, height: 1.3)),
                  const SizedBox(height: 3),
                  Text('Level $lv · $judul', style: body(13, w: FontWeight.w700, color: C.gold)),
                  Text(app.akunEmail, style: body(12, color: C.mute)),
                  const SizedBox(height: 7),
                  Bar(prog, C.gold, height: 6),
                  const SizedBox(height: 5),
                  Text(next == null ? 'Level tertinggi tercapai' : '${app.xp} / $next XP ke ${levels[lv].$2}', style: body(12, color: C.mute)),
                ]),
              ),
            ]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
        child: Row(children: [
          tile('${app.ikan.length}', 'Cupang'),
          const SizedBox(width: 10),
          tile(fmt(app.koin), 'Koin'),
          const SizedBox(width: 10),
          tile('${app.streak}', 'Hari beruntun'),
        ]),
      ),
    ];
    final kanan = <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Aktivitas', padding: EdgeInsets.fromLTRB(0, wide ? 14 : 18, 0, 10)),
          RowGroup([
            ListRow(icon: 'fish', tone: Tone.coral, title: 'Koleksi cupang', sub: 'Cupang aktif dan kenangan', trailing: const Chevron(), onTap: () => showKoleksi(context)),
            ListRow(icon: 'trophy', title: 'Misi & pencapaian', sub: 'Misi harian dan target', trailing: const Chevron(), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MisiScreen()))),
            ListRow(icon: 'coin', title: 'Riwayat koin', sub: 'Hadiah dan pembelian', trailing: const Chevron(), onTap: () => _riwayat(context)),
          ]),
          const SectionTitle('Pengaturan', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
          RowGroup([
            ListRow(icon: 'bell', tone: Tone.cream, title: 'Pengingat perawatan', sub: app.pengingat ? 'Aktif · setiap hari ${app.jamIngat}' : 'Nonaktif', trailing: Toggle(app.pengingat), onTap: () => _pengingat(context)),
            ListRow(icon: 'sound', tone: Tone.cream, title: 'Getar & efek', trailing: Toggle(app.suara), onTap: () {
              app.suara = !app.suara;
              app.save();
            }),
          ]),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text('Finly v2.0 · Kenal & rawat cupangmu', textAlign: TextAlign.center, style: body(12.5, color: C.mute)),
          ),
        ]),
      ),
    ];
    final tombolKeluar = Pressable(
      onTap: () => _keluar(context),
      hover: 1.06,
      builder: (_, h) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: h ? alpha(C.coral, .22) : const Color(0x4D000000),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: alpha(C.coral, h ? .8 : .4)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Ico('logout', size: 17, color: C.coral, stroke: 2.2),
          const SizedBox(width: 6),
          Text('Keluar', style: body(13.5, w: FontWeight.w800, color: C.coral)),
        ]),
      ),
    );
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      ScreenHeader('Akun', trailing: tombolKeluar),
      if (wide)
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: FadeSlideIn(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kiri))),
          Expanded(child: FadeSlideIn(delay: 120, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kanan))),
        ])
      else ...[
        ...kiri,
        ...kanan,
      ],
    ]);
  }
}

class _PilihAvatar extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  final Widget child;
  const _PilihAvatar({required this.on, required this.onTap, required this.child});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        hover: 1.1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? alpha(C.gold, .22) : const Color(0x4D000000),
            border: Border.all(color: on ? C.goldLight : alpha(C.gold, .3), width: on ? 2.5 : 1.2),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      );
}

/// Halaman Akun untuk tamu: hanya ajakan untuk masuk.
class _Tamu extends StatelessWidget {
  const _Tamu();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        const ScreenHeader('Akun', coin: false),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 40, 18, 0),
              child: FadeSlideIn(
                child: Panel(
                  padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const Center(child: Mengambang(jarak: 4, child: ProfilAvatar(size: 96, avatar: '', warna: 5, nama: 'Tamu'))),
                    const SizedBox(height: 16),
                    Text('Kamu masuk sebagai tamu', textAlign: TextAlign.center, style: display(24)),
                    const SizedBox(height: 8),
                    Text('Masuk atau daftar untuk memelihara cupang, mengambil lampion harian, dan menyimpan koin serta progresmu.', textAlign: TextAlign.center, style: body(14, color: C.mute, height: 1.45)),
                    const SizedBox(height: 20),
                    GoldButton('Masuk atau daftar', icon: 'user', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen(dariGerbang: true)))),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]);
}
