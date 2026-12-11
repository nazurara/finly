import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import '../auth.dart';
import '../nav.dart';
import 'login.dart';
import 'main_hub.dart' show MisiScreen;

Future<void> exportProgres(BuildContext context) async {
  try {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/finly-progres-${todayStr()}.json');
    await f.writeAsString(app.exportJson());
    await Share.shareXFiles([XFile(f.path, mimeType: 'application/json')], subject: 'Progres Finly');
  } catch (e) {
    if (context.mounted) toast(context, 'Gagal menyimpan progres');
  }
}

Future<void> importProgres(BuildContext context) async {
  try {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
    if (res == null || res.files.isEmpty) return;
    final bytes = res.files.first.bytes ?? (res.files.first.path != null ? await File(res.files.first.path!).readAsBytes() : null);
    if (bytes == null) return;
    final ok = app.importJson(utf8.decode(bytes));
    if (context.mounted) toast(context, ok ? 'Progres berhasil dimuat' : 'File ini bukan progres Finly');
  } catch (e) {
    if (context.mounted) toast(context, 'Gagal membaca file');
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

  void _ubahNama(BuildContext context) {
    final c = TextEditingController(text: app.nama);
    showSheet(context, (ctx) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Nama perawat'),
          TextField(
            controller: c,
            maxLength: 16,
            autofocus: true,
            style: body(18, w: FontWeight.w700, color: C.white),
            decoration: InputDecoration(
              filled: true,
              hintText: 'Tulis namamu',
              hintStyle: body(16, color: C.mute),
              fillColor: const Color(0x59000000),
              counterStyle: body(12, color: C.mute),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: alpha(C.gold, .5))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: C.gold, width: 2)),
            ),
          ),
          const SizedBox(height: 10),
          GoldButton('Simpan', onTap: () {
            app.nama = c.text.trim();
            app.save();
            Navigator.pop(ctx);
          }),
        ]));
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
      builder: (context, _) {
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
              onTap: () => _ubahNama(context),
              child: Panel(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Stack(clipBehavior: Clip.none, children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(shape: BoxShape.circle, gradient: const RadialGradient(center: Alignment(0, -.3), colors: [Color(0xFFFF8A5A), C.red], stops: [0, .7]), border: Border.all(color: C.gold, width: 2)),
                      alignment: Alignment.center,
                      child: Text(app.namaTampil[0].toUpperCase(), style: display(28, shadow: false)),
                    ),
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
                      const SizedBox(height: 3),
                      Text('Level $lv · $judul', style: body(13, w: FontWeight.w700, color: C.gold)),
                      Text(app.masuk ? (app.akunEmail.isEmpty ? 'Akun ${app.akunJenis}' : app.akunEmail) : 'Mode tamu', style: body(12, color: C.mute)),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SectionTitle('Aktivitas', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
              RowGroup([
                ListRow(icon: 'fish', tone: Tone.coral, title: 'Koleksi cupang', sub: 'Cupang aktif dan kenangan', trailing: const Chevron(), onTap: () => showKoleksi(context)),
                ListRow(icon: 'trophy', title: 'Misi & pencapaian', sub: 'Misi harian dan target', trailing: const Chevron(), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MisiScreen()))),
                ListRow(icon: 'coin', title: 'Riwayat koin', sub: 'Hadiah dan pembelian', trailing: const Chevron(), onTap: () => _riwayat(context)),
                ListRow(icon: 'bell', tone: Tone.cream, title: 'Pengingat perawatan', sub: app.pengingat ? 'Aktif · setiap hari ${app.jamIngat}' : 'Nonaktif', trailing: Toggle(app.pengingat), onTap: () => _pengingat(context)),
              ]),
            ]),
          ),
        ];
        final kanan = <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SectionTitle('Akun', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
              RowGroup([
                if (app.masuk)
                  const ListRow(icon: 'cloud', tone: Tone.leaf, title: 'Progres tersimpan di akun', sub: 'Masuk di perangkat lain, cupangmu ikut'),
                if (app.masuk)
                  ListRow(
                    icon: 'logout',
                    tone: Tone.coral,
                    title: 'Keluar',
                    sub: app.akunEmail.isEmpty ? 'Masuk lewat ${app.akunJenis}' : app.akunEmail,
                    trailing: const Chevron(),
                    onTap: () async {
                      final ok = await confirmDialog(context, title: 'Keluar dari akun?', message: 'Progres tetap tersimpan di perangkat ini.', ok: 'Keluar');
                      if (ok == true) {
                        await Auth.keluar();
                        navKey.currentState?.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                      }
                    },
                  )
                else
                  ListRow(
                    icon: 'user',
                    title: 'Masuk atau daftar',
                    sub: 'Mode tamu: progres hanya ada di perangkat ini',
                    trailing: const Chevron(),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen(dariGerbang: true))),
                  ),
              ]),
              const SectionTitle('Pengaturan', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
              RowGroup([
                ListRow(icon: 'sound', tone: Tone.cream, title: 'Getar & efek', trailing: Toggle(app.suara), onTap: () {
                  app.suara = !app.suara;
                  app.save();
                }),
                ListRow(icon: 'clock', title: 'Mode demo', sub: '1 menit = 1 jam di simulasi', trailing: Toggle(app.demo), onTap: () {
                  app.catchUp();
                  app.demo = !app.demo;
                  app.save();
                  toast(context, app.demo ? 'Mode demo aktif' : 'Waktu nyata aktif');
                }),
              ]),
              const SectionTitle('Data', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
              RowGroup([
                ListRow(icon: 'file', tone: Tone.leaf, title: 'Simpan progres ke file', sub: 'Cadangan supaya progres aman', trailing: const Chevron(), onTap: () => exportProgres(context)),
                ListRow(icon: 'upl', title: 'Muat progres dari file', sub: 'File .json dari Finly', trailing: const Chevron(), onTap: () => importProgres(context)),
                ListRow(icon: 'trash', tone: Tone.coral, title: 'Reset semua data', sub: 'Mulai lagi dari awal', trailing: const Chevron(), onTap: () async {
                  final ok = await confirmDialog(context,
                      title: 'Reset semua data?', message: 'Cupang, koin, dan kenangan akan dihapus permanen dari HP ini. Simpan progres ke file dulu kalau ingin cadangan.', ok: 'Ya, hapus semua', danger: true);
                  if (ok == true) app.reset();
                }),
              ]),
              const SectionTitle('Segera hadir', padding: EdgeInsets.fromLTRB(0, 18, 0, 10)),
              const RowGroup([
                ListRow(icon: 'trophy', tone: Tone.cream, title: 'Papan peringkat', sub: 'Bandingkan skor dengan teman', trailing: SoonTag(), dim: true),
                ListRow(icon: 'bell', tone: Tone.cream, title: 'Notifikasi HP', sub: 'Pengingat makan walau aplikasi tertutup', trailing: SoonTag(), dim: true),
              ]),
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Text('Finly v2.0 · Kenal & rawat cupangmu', textAlign: TextAlign.center, style: body(12.5, color: C.mute)),
              ),
            ]),
          ),
        ];
        return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          const ScreenHeader('Akun', coin: false),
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
      },
    );
  }
}
