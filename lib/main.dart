import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'auth.dart';
import 'cloud.dart';
import 'nav.dart';
import 'screens/akun.dart';
import 'screens/beranda.dart';
import 'screens/checkin.dart';
import 'screens/main_hub.dart';
import 'screens/rak.dart';
import 'screens/splash.dart';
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
  await app.load();
  await Auth.init();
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
        home: const SplashScreen(),
      );
}

/// Kerangka utama: 5 tab. Navbar bawah di HP/tablet, navigasi samping di laptop.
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
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      // Aplikasi ditutup/diminimalkan: kirim progres ke cloud sekarang juga.
      Cloud.kirimSekarang();
    }
  }

  void _onOpen() {
    if (!mounted) return;
    if (app.tundaCheckIn) {
      app.tundaCheckIn = false;
      return;
    }
    if (app.perluCheckIn) {
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted && app.perluCheckIn) showCheckIn(context);
      });
      return;
    }
    _ingatkan();
  }

  void _ingatkan() {
    if (!app.pengingat || app.ikan.isEmpty) return;
    final jam = int.tryParse(app.jamIngat.split('.').first) ?? 19;
    if (DateTime.now().hour < jam) return;
    final perlu = app.ikan.where((f) => f.kenyang < 40 || f.sakit != null || f.air < 50).toList();
    if (perlu.isNotEmpty) toast(context, 'Pengingat: ${perlu.first.nama} butuh perhatianmu');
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
          final wide = c.maxWidth >= 900;
          final pages = Bound(
            max: kWideMax,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(a), child: child),
              ),
              child: KeyedSubtree(
                key: ValueKey(i),
                child: const [BerandaScreen(), RakScreen(), MainHubScreen(), TokoScreen(), AkunScreen()][i],
              ),
            ),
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
