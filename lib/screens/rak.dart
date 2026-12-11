import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'akun.dart' show showKoleksi;
import 'lapak.dart';
import 'login.dart';
import 'wadah.dart';
import 'wadah_art.dart';

/// Warna status ikan: merah = sakit, emas = butuh perhatian, hijau = sehat.
Color warnaStatus(Ikan f) => f.sakit != null || f.kesehatan < 30
    ? C.danger
    : (f.kenyang < 40 || f.air < 50 || f.mood < 35)
        ? C.gold
        : C.leaf;

String teksStatus(Ikan f) {
  if (f.sakit != null) return 'Sakit: ${penyakitById(f.sakit!).nama.toLowerCase()}';
  if (f.kenyang < 40) return 'Lapar';
  if (f.air < 50) return 'Air mulai keruh';
  if (f.mood < 35) return 'Bosan';
  return 'Sehat & ceria';
}

void bukaWadah(BuildContext context, Ikan f) => Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => WadahScreen(f.id),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOut), child: child),
      ),
    );

/// Tab "Cupang": meja/rak berisi wadah. Tekan untuk mendekat, tekan lama lalu geser untuk memindah.
class RakScreen extends StatelessWidget {
  const RakScreen({super.key});

  Future<void> _upgradeRak(BuildContext context) async {
    if (app.rak >= rakList.length - 1) return;
    if (!await perluMasuk(context, 'Upgrade rak butuh akun.')) return;
    if (!context.mounted) return;
    final n = rakList[app.rak + 1];
    if (app.koin < n.harga) {
      toast(context, 'Koin belum cukup untuk ${n.nama} (${fmt(n.harga)} koin)');
      return;
    }
    final ok = await confirmDialog(context, title: 'Pasang ${n.nama}?', message: '${n.ket}. Harga ${fmt(n.harga)} koin, sisa ${fmt(app.koin - n.harga)} koin.', ok: 'Pasang');
    if (ok == true && context.mounted) toast(context, app.upgradeRak() ?? 'Koin belum cukup');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 900;
        final scene = FadeSlideIn(child: _Ruangan(lebar: wide ? c.maxWidth - 36 - 360 : c.maxWidth - 36));
        final samping = _Samping(onUpgrade: () => _upgradeRak(context));
        return ListView(padding: const EdgeInsets.only(bottom: 28), children: [
          const ScreenHeader('Rak cupangku'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
            child: Row(children: [
              Expanded(
                child: Text('${app.rakNow.nama} · ${app.ikan.length}/${app.rakNow.slot} wadah', style: body(14, w: FontWeight.w700, color: C.gold)),
              ),
              if (app.ikan.isNotEmpty)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Ico('zoom', size: 15, color: C.mute),
                  const SizedBox(width: 4),
                  Text('ketuk', style: body(12.5, color: C.mute)),
                  const SizedBox(width: 10),
                  const Ico('move', size: 15, color: C.mute),
                  const SizedBox(width: 4),
                  Text('tahan & geser', style: body(12.5, color: C.mute)),
                ]),
            ]),
          ),
          if (wide)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: scene),
                const SizedBox(width: 18),
                SizedBox(width: 342, child: samping),
              ]),
            )
          else ...[
            Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: scene),
            Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 0), child: samping),
          ],
        ]);
      }),
    );
  }
}

/// Dinding kamar dengan lampu hangat, lalu meja/rak berisi wadah.
class _Ruangan extends StatelessWidget {
  final double lebar;
  const _Ruangan({required this.lebar});

  @override
  Widget build(BuildContext context) {
    final r = app.rakNow;
    final w = min(lebar, 760.0);
    final slotW = (w - 64) / r.kolom;
    final slotH = slotW * 1.08 + 6;
    final meja = app.rak == 0;
    final rows = <Widget>[];
    for (var b = 0; b < r.baris; b++) {
      rows.add(Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var k = 0; k < r.kolom; k++) _Slot(slot: b * r.kolom + k, w: slotW, h: slotH),
      ]));
      rows.add(meja
          ? const MejaPapan(height: 26)
          : Container(
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB07A3E), Color(0xFF7A4A1E)]),
                boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 14, offset: Offset(0, 10))],
              ),
            ));
      if (b < r.baris - 1) rows.add(const SizedBox(height: 10));
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: alpha(C.gold, .22)),
        gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF4E1216), Color(0xFF2E080A)]),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 16))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        const Positioned(left: 0, right: 0, top: 6, child: BulbString()),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 260,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -1), radius: 1, colors: [alpha(const Color(0xFFFFC878), .28), alpha(const Color(0xFFFFC878), 0)])),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            width: w,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 54, 20, 0),
              child: Stack(clipBehavior: Clip.none, children: [
                if (!meja) ...[
                  Positioned(left: -6, top: -10, bottom: 0, child: Container(width: 12, decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), gradient: const LinearGradient(colors: [Color(0xFF7A4A1E), Color(0xFFB07A3E), Color(0xFF7A4A1E)])))),
                  Positioned(right: -6, top: -10, bottom: 0, child: Container(width: 12, decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), gradient: const LinearGradient(colors: [Color(0xFF7A4A1E), Color(0xFFB07A3E), Color(0xFF7A4A1E)])))),
                ],
                Column(mainAxisSize: MainAxisSize.min, children: [
                  ...rows,
                  if (meja)
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      for (var k = 0; k < 2; k++)
                        Container(width: 14, height: 46, margin: const EdgeInsets.symmetric(horizontal: 22), decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF5E3A18), Color(0xFF8A5A2B), Color(0xFF5E3A18)]))),
                    ])
                  else
                    const SizedBox(height: 22),
                ]),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

class _Slot extends StatelessWidget {
  final int slot;
  final double w, h;
  const _Slot({required this.slot, required this.w, required this.h});

  @override
  Widget build(BuildContext context) {
    final f = app.ikanDiSlot(slot);
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != f?.id,
      onAcceptWithDetails: (d) => app.pindah(d.data, slot),
      builder: (context, cand, _) {
        final hover = cand.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: w,
          height: h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: hover ? alpha(C.gold, .12) : null,
            border: hover ? Border.all(color: C.gold, width: 2) : null,
          ),
          child: f == null ? _Kosong(w: w, h: h) : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomCenter, child: _Isi(f: f, w: w, h: h)),
        );
      },
    );
  }
}

class _Kosong extends StatelessWidget {
  final double w, h;
  const _Kosong({required this.w, required this.h});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Slot kosong, tambah cupang',
        child: Pressable(
          onTap: () async {
            if (!await perluMasuk(context, 'Memelihara cupang butuh akun.')) return;
            if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LapakScreen()));
          },
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: w * .6,
              height: h * .62,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: alpha(C.cream, .25), width: 1.5), color: const Color(0x1AFFFFFF)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Ico('plus', size: max(18, w * .14), color: alpha(C.cream, .6), stroke: 2),
                const SizedBox(height: 4),
                Text(app.ikan.isEmpty && app.gratis ? 'Gratis!' : 'Tambah', style: body(12.5, w: FontWeight.w700, color: alpha(C.cream, .75))),
              ]),
            ),
          ),
        ),
      );
}

class _Isi extends StatelessWidget {
  final Ikan f;
  final double w, h;
  const _Isi({required this.f, required this.w, required this.h});
  @override
  Widget build(BuildContext context) {
    final lebar = f.wadah < 2 ? w * .66 : w * .92;
    final art = WadahArt(level: f.wadah, jenis: jenisById(f.jenis), width: lebar, sakit: f.sakit != null, air: f.air);
    final label = Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.fromLTRB(8, 3, 10, 3),
      decoration: BoxDecoration(color: const Color(0x991A0304), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: warnaStatus(f), boxShadow: [BoxShadow(color: warnaStatus(f), blurRadius: 6)])),
        const SizedBox(width: 5),
        ConstrainedBox(constraints: BoxConstraints(maxWidth: w * .75), child: Text(f.nama, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, w: FontWeight.w800, color: C.white))),
      ]),
    );
    return Semantics(
      button: true,
      label: '${f.nama}, ${teksStatus(f)}. Ketuk untuk merawat.',
      child: LongPressDraggable<int>(
        data: f.id,
        feedback: Material(color: Colors.transparent, child: Opacity(opacity: .9, child: Transform.scale(scale: 1.08, child: WadahArt(level: f.wadah, jenis: jenisById(f.jenis), width: lebar, hidup: false)))),
        childWhenDragging: Opacity(opacity: .25, child: Column(mainAxisSize: MainAxisSize.min, children: [art, label])),
        child: Pressable(
          onTap: () => bukaWadah(context, f),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Hero(tag: 'wadah-${f.id}', flightShuttleBuilder: heroWadah, child: art),
            label,
          ]),
        ),
      ),
    );
  }
}

class _Samping extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _Samping({required this.onUpgrade});
  @override
  Widget build(BuildContext context) {
    final next = app.rak < rakList.length - 1 ? rakList[app.rak + 1] : null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (app.ikan.isEmpty)
        FadeSlideIn(
          delay: 80,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: paperGradient, borderRadius: BorderRadius.circular(20)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Mejamu masih kosong', style: display(24, color: C.ink, shadow: false)),
              const SizedBox(height: 6),
              Text('Pilih cupang pertamamu di lapak. Gratis, dan ia langsung tinggal di toples di meja ini.', style: body(14, color: C.inkSoft, height: 1.4)),
              const SizedBox(height: 12),
              GoldButton('Pilih cupang, gratis', icon: 'heart', onTap: () async {
                if (!await perluMasuk(context, 'Memelihara cupang butuh akun.')) return;
                if (context.mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LapakScreen()));
              }),
            ]),
          ),
        )
      else ...[
        const SectionTitle('Penghuni', padding: EdgeInsets.fromLTRB(0, 0, 0, 10)),
        FadeSlideIn(
          delay: 80,
          child: RowGroup([
            for (final f in [...app.ikan]..sort((a, b) => a.slot.compareTo(b.slot)))
              Pressable(
                scale: .98,
                onTap: () => bukaWadah(context, f),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(width: 58, height: 46, child: WarmStage(child: Padding(padding: const EdgeInsets.all(4), child: FishImg(jenisById(f.jenis))))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(f.nama, style: body(14.5, w: FontWeight.w800, color: C.white)),
                        Row(children: [
                          Container(width: 7, height: 7, decoration: BoxDecoration(shape: BoxShape.circle, color: warnaStatus(f))),
                          const SizedBox(width: 5),
                          Flexible(child: Text('${teksStatus(f)} · ${f.w.nama}', maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12.5, color: C.mute))),
                        ]),
                      ]),
                    ),
                    const Chevron(),
                  ]),
                ),
              ),
          ]),
        ),
      ],
      const SizedBox(height: 14),
      FadeSlideIn(
        delay: 140,
        child: Panel(
          padding: const EdgeInsets.all(14),
          child: next == null
              ? Row(children: [
                  const IconBox('trophy', tone: Tone.leaf),
                  const SizedBox(width: 12),
                  Expanded(child: Text('Rak terbesar sudah terpasang. Keren!', style: body(14, w: FontWeight.w700, color: C.white))),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const IconBox('grid'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Upgrade ke ${next.nama}', style: body(14.5, w: FontWeight.w800, color: C.white)),
                        Text('${next.ket} · sekarang ${app.rakNow.slot}', style: body(12.5, color: C.mute)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  GoldButton('${fmt(next.harga)} koin', icon: 'up', height: 46, onTap: onUpgrade),
                ]),
        ),
      ),
      if (app.kenangan.isNotEmpty) ...[
        const SizedBox(height: 10),
        LineButton('Kenangan (${app.kenangan.length})', icon: 'frame', onTap: () => showKoleksi(context)),
      ],
    ]);
  }
}
