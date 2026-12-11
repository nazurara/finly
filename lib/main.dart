import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'nav.dart';
import 'screens/akuarium.dart';
import 'screens/akun.dart';
import 'screens/beranda.dart';
import 'screens/checkin.dart';
import 'screens/main_hub.dart';
import 'screens/sambutan.dart';
import 'screens/toko.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: C.navBot,
  ));
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await app.load();
  runApp(const FinlyApp());
}

class FinlyApp extends StatelessWidget {
  const FinlyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Finly',
        navigatorKey: navKey,
        debugShowCheckedModeBanner: false,
        theme: finlyTheme(),
        home: ListenableBuilder(
          listenable: app,
          builder: (_, __) => app.onboarded ? const Shell() : const SambutanScreen(),
        ),
      );
}

/// Kerangka utama: 5 tab + navbar berlampu.
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onOpen());
    app.addListener(_cekMati);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    app.removeListener(_cekMati);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      app.catchUp();
      _onOpen();
    }
  }

  void _onOpen() {
    if (!mounted) return;
    if (app.tundaCheckIn) {
      app.tundaCheckIn = false;
      return;
    }
    if (app.perluCheckIn) {
      showCheckIn(context);
      return;
    }
    _ingatkan();
  }

  void _ingatkan() {
    if (!app.pengingat || app.ikan.isEmpty) return;
    final jam = int.tryParse(app.jamIngat.split('.').first) ?? 19;
    if (DateTime.now().hour < jam) return;
    final perlu = app.ikan.where((f) => f.kenyang < 40 || f.sakit != null).toList();
    if (app.air < 50) {
      toast(context, 'Pengingat: air akuarium mulai keruh, ganti sebagian air');
    } else if (perlu.isNotEmpty) {
      toast(context, 'Pengingat: ${perlu.first.nama} butuh perhatianmu');
    }
  }

  void _cekMati() {
    final p = app.pendingMati;
    if (p == null || !mounted) return;
    app.ambilPesanMati();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      confirmDialog(context, title: 'Selamat jalan', message: '$p Kenangannya tersimpan di Akun › Koleksi.', ok: 'Oke');
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (_, i, __) => PopScope(
        canPop: i == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) tabIndex.value = 0;
        },
        child: LayoutBuilder(builder: (context, c) {
          // HP & tablet kecil: navbar bawah. Tablet besar & laptop: navigasi samping.
          final wide = c.maxWidth >= 840;
          final pages = Bound(
            child: IndexedStack(index: i, children: const [BerandaScreen(), AkuariumScreen(), MainHubScreen(), TokoScreen(), AkunScreen()]),
          );
          return Scaffold(
            body: NightBg(
              child: wide
                  ? Row(children: [
                      LanternRail(index: i, onTap: (k) => tabIndex.value = k),
                      Expanded(child: SafeArea(left: false, child: pages)),
                    ])
                  : SafeArea(bottom: false, child: pages),
            ),
            bottomNavigationBar: wide ? null : LanternNav(index: i, onTap: (k) => tabIndex.value = k),
          );
        }),
      ),
    );
  }
}
