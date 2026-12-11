import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login.dart';
import 'wadah_art.dart';

/// Kategori Toko yang dipilih (bisa diatur dari layar lain sebelum pindah tab).
final tokoKategori = ValueNotifier<String>('Semua');

const _kats = ['Semua', 'Pakan', 'Perawatan', 'Peralatan', 'Dekor', 'Rak & wadah'];

class TokoScreen extends StatelessWidget {
  const TokoScreen({super.key});

  Future<void> _beli(BuildContext context, Item it) async {
    if (app.punya(it)) return;
    if (app.koin < it.harga) {
      final ok = await confirmDialog(context, title: 'Koin belum cukup', message: '${it.nama} seharga ${it.harga} koin. Koinmu ${fmt(app.koin)}. Main dulu untuk menambah koin.', ok: 'Ke Main');
      if (ok == true && context.mounted) goTab(context, 2);
      return;
    }
    final ok = await confirmDialog(context, title: 'Beli ${it.nama}?', message: 'Harga ${it.harga} koin. Sisa saldo ${fmt(app.koin - it.harga)} koin.', ok: 'Beli');
    if (ok == true && context.mounted) toast(context, app.beli(it) ?? 'Koin belum cukup');
  }

  Future<void> _upgrade(BuildContext context) async {
    if (app.rak >= rakList.length - 1) return;
    if (!await perluMasuk(context, 'Upgrade rak butuh akun.')) return;
    if (!context.mounted) return;
    final n = rakList[app.rak + 1];
    if (app.koin < n.harga) {
      toast(context, 'Koin belum cukup untuk ${n.nama}');
      return;
    }
    final ok = await confirmDialog(context, title: 'Pasang ${n.nama}?', message: '${n.ket}. Harga ${fmt(n.harga)} koin, sisa ${fmt(app.koin - n.harga)} koin.', ok: 'Pasang');
    if (ok == true && context.mounted) toast(context, app.upgradeRak() ?? 'Koin belum cukup');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, tokoKategori]),
      builder: (context, _) {
        final kat = tokoKategori.value;
        final items = itemList.where((i) => kat == 'Semua' || i.kat.name == kat.toLowerCase()).toList();
        // Jumlah barang per rak: 3 di HP, 5 di tablet & laptop.
        final per = MediaQuery.sizeOf(context).width >= 600 ? 5 : 3;
        return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          const ScreenHeader('Toko'),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const RadialGradient(center: Alignment(1, -1), radius: 1.6, colors: [C.gold, C.red, Color(0xFF5E0F13)], stops: [0, .48, 1]),
                boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 30, offset: Offset(0, 14))],
              ),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Saldo kamu', style: body(12.5, w: FontWeight.w700, color: C.paper2)),
                    Text('${fmt(app.koin)} koin', style: display(32, shadow: false)),
                    Text('Tambah koin dari Main dan lampion harian.', style: body(12.5, color: C.paper2)),
                  ]),
                ),
                const GoldCoin(size: 54),
              ]),
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: _kats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pill(_kats[i], on: kat == _kats[i], onTap: () => tokoKategori.value = _kats[i]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: SectionTitle(kat == 'Rak & wadah' ? 'Rak & wadah' : kat == 'Semua' ? 'Rak barang' : 'Rak $kat'.toLowerCase().replaceFirst('r', 'R'),
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 12), trailing: LinkText('Inventaris', () => _inventaris(context))),
          ),
          if (kat == 'Rak & wadah')
            Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: _RakList(onUpgrade: () => _upgrade(context)))
          else
            for (var r = 0; r < items.length; r += per)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _Shelf(per, [
                  for (final it in items.skip(r).take(per)) _Packet(it, onTap: () => _beli(context, it)),
                ]),
              ),
          if (kat != 'Rak & wadah')
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              child: Row(children: [
                const IconBox('spark', size: 30, radius: 9, iconSize: 15),
                const SizedBox(width: 10),
                Expanded(child: Text('Selingi pelet dengan pakan hidup supaya mood cupang tetap naik.', style: body(13, color: C.mute, height: 1.4))),
              ]),
            ),
        ]);
      },
    );
  }

  void _inventaris(BuildContext context) {
    showSheet(context, (c) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetTitle('Inventaris'),
          RowGroup([
            for (final it in itemList.where((i) => !i.alat && !i.dekor))
              ListRow(icon: it.pakan ? 'bowl' : it.id == 'ketapang' ? 'leaf' : it.id == 'kondisioner' ? 'drop' : 'pill', title: it.nama, trailing: Text('${app.inv[it.id] ?? 0}', style: body(15, w: FontWeight.w800, color: C.white))),
            for (final it in itemList.where((i) => i.alat || i.dekor))
              ListRow(icon: it.dekor ? 'leaf' : 'kit', tone: Tone.leaf, title: it.nama, trailing: Text(app.punya(it) ? 'Terpasang' : '—', style: body(13, w: FontWeight.w700, color: app.punya(it) ? C.leaf : C.mute))),
            ListRow(icon: 'grid', title: 'Perabot', trailing: Text(app.rakNow.nama, style: body(13, w: FontWeight.w700, color: C.white))),
          ]),
        ]));
  }
}

class _Shelf extends StatelessWidget {
  final int per;
  final List<Widget> packets;
  const _Shelf(this.per, this.packets);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 18,
            height: 16,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFB07A3E), Color(0xFF7A4A1E)]),
                boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 14, offset: Offset(0, 10))],
              ),
            ),
          ),
          Positioned(left: 14, bottom: 0, child: Container(width: 8, height: 18, color: const Color(0xFF5A3414))),
          Positioned(right: 14, bottom: 0, child: Container(width: 8, height: 18, color: const Color(0xFF5A3414))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
              ...packets,
              for (var k = packets.length; k < per; k++) const SizedBox(width: 104),
            ]),
          ),
        ]),
      );
}

class _Packet extends StatefulWidget {
  final Item it;
  final VoidCallback onTap;
  const _Packet(this.it, {required this.onTap});
  @override
  State<_Packet> createState() => _PacketState();
}

class _PacketState extends State<_Packet> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  @override
  void initState() {
    super.initState();
    _c.value = (widget.it.harga % 7) / 7;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.it;
    final own = app.punya(it);
    final punya = app.inv[it.id] ?? 0;
    return Semantics(
      button: true,
      label: '${it.nama}, ${it.harga} koin',
      child: Pressable(
        onTap: own ? null : widget.onTap,
        child: SizedBox(
          width: 104,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 100,
                height: 128,
                padding: const EdgeInsets.only(top: 14),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(8)),
                  gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFF3DF), Color(0xFFF3D9AE)]),
                  boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 16, offset: Offset(0, 10))],
                ),
                child: Column(children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0xFFFFFBF2), Color(0xFFF1DDB8)])),
                    alignment: Alignment.center,
                    child: ProdArt(it.art),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(it.nama, textAlign: TextAlign.center, maxLines: 2, style: body(12.5, w: FontWeight.w800, color: C.ink, height: 1.15)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(it.ket, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(12, color: C.inkSoft)),
                  ),
                ]),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 9,
                child: Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                    gradient: LinearGradient(colors: [C.red, Color(0xFFE0563F), C.red, Color(0xFFE0563F), C.red, Color(0xFFE0563F), C.red], tileMode: TileMode.repeated),
                  ),
                ),
              ),
              if (punya > 0 || own)
                Positioned(
                  left: -4,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: const BoxDecoration(color: C.gold, borderRadius: BorderRadius.horizontal(right: Radius.circular(6))),
                    child: Text(own ? 'Terpasang' : 'Punya $punya', style: body(12, w: FontWeight.w800, color: C.ink)),
                  ),
                ),
            ]),
            AnimatedBuilder(
              animation: _c,
              builder: (_, child) => Transform.rotate(alignment: Alignment.topCenter, angle: (Curves.easeInOut.transform(_c.value) - .6) * .16, child: child),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 1, height: 8, color: const Color(0xFFE9B85A)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(color: own ? C.leaf : C.gold, borderRadius: BorderRadius.circular(7), boxShadow: const [BoxShadow(color: Color(0x59000000), blurRadius: 10, offset: Offset(0, 4))]),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (!own) ...[const Ico('coin', size: 13, color: C.ink, stroke: 2.4), const SizedBox(width: 4)],
                    Text(own ? 'Ada' : '${it.harga}', style: body(13, w: FontWeight.w800, color: C.ink)),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _RakList extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _RakList({required this.onUpgrade});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        RowGroup([
          for (var i = 0; i < rakList.length; i++)
            Opacity(
              opacity: i > app.rak + 1 ? .6 : 1,
              child: ListRow(
                icon: 'grid',
                tone: i == app.rak ? Tone.leaf : Tone.gold,
                title: rakList[i].nama,
                sub: rakList[i].ket,
                trailing: i == app.rak
                    ? Text('Dipakai', style: body(12.5, w: FontWeight.w800, color: C.leaf))
                    : i < app.rak
                        ? Text('Dimiliki', style: body(12.5, w: FontWeight.w700, color: C.mute))
                        : i == app.rak + 1
                            ? Tag('${fmt(rakList[i].harga)} koin')
                            : const Ico('lock', size: 16, color: C.mute),
                onTap: i == app.rak + 1 ? onUpgrade : null,
              ),
            ),
        ]),
        const SectionTitle('Wadah per ikan'),
        Panel(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: wadahList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => Column(children: [
                  SizedBox(height: 62, child: FittedBox(child: WadahArt(level: i, width: 110, hidup: false))),
                  const SizedBox(height: 4),
                  Text(wadahList[i].nama, style: body(12, w: FontWeight.w700, color: C.cream)),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            Text('Setiap cupang punya wadah sendiri. Upgrade wadahnya dari tab Cupang: ketuk wadahnya, lalu pilih Upgrade.', style: body(13, color: C.mute, height: 1.4)),
            const SizedBox(height: 12),
            LineButton('Buka rak', icon: 'grid', onTap: () => goTab(context, 1)),
          ]),
        ),
      ]);
}
