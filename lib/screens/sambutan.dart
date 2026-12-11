import 'package:flutter/material.dart';

import '../data.dart';
import '../nav.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'akun.dart' show importProgres;
import 'lapak.dart';

/// Layar pertama kali membuka aplikasi.
class SambutanScreen extends StatelessWidget {
  const SambutanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightBg(
        child: SafeArea(
          child: Bound(max: 520, child: LayoutBuilder(builder: (context, c) {
            return Stack(children: [
              const Positioned(left: 0, right: 0, top: 58, child: BulbString()),
              const Positioned(left: 32, top: 70, child: Lantern(size: 22, delay: .6)),
              const Positioned(right: 24, top: 60, child: Lantern(size: 26, color: Color(0xFFE2582A), delay: .2)),
              Positioned(left: 0, right: 0, top: 16, child: Center(child: Text('finly', style: display(46, color: C.gold).copyWith(shadows: const [Shadow(color: Color(0xFF7A1414), offset: Offset(0, 4)), Shadow(color: Color(0x80F2B640), blurRadius: 26)])))),
              const Positioned(left: 0, right: 0, top: 140, child: Bamboo(height: 12)),
              Positioned(
                left: 0,
                right: 0,
                top: 146,
                height: c.maxHeight * .42,
                child: ClipRect(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Transform.scale(
                      scale: 1.45,
                      alignment: Alignment.topCenter,
                      child: HangingBag(jenisById('hmyellow'), rope: 26),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text.rich(
                    TextSpan(children: [
                      const TextSpan(text: 'Kenal & rawat\n'),
                      TextSpan(text: 'cupangmu', style: display(40, color: C.goldLight).copyWith(shadows: const [Shadow(color: Color(0xFF7A1414), offset: Offset(0, 3))])),
                    ]),
                    textAlign: TextAlign.center,
                    style: display(40).copyWith(shadows: const [Shadow(color: Color(0xFF7A1414), offset: Offset(0, 3))]),
                  ),
                  const SizedBox(height: 12),
                  Text('Pilih teman bersirip, beri nama, lalu rawat setiap hari. Caranya sama dengan merawat cupang sungguhan.',
                      textAlign: TextAlign.center, style: body(15, color: const Color(0xFFF0D9C8), height: 1.45)),
                  const SizedBox(height: 22),
                  GoldButton('Mulai, pilih cupang', height: 56, onTap: () {
                    app.onboarded = true;
                    app.tundaCheckIn = true;
                    app.save();
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      navKey.currentState?.push(MaterialPageRoute(builder: (_) => const LapakScreen()));
                    });
                  }),
                  const SizedBox(height: 14),
                  TextButton.icon(
                    onPressed: () => importProgres(context),
                    icon: const Ico('upl', size: 16, color: C.gold, stroke: 2),
                    label: Text('Sudah punya progres? Muat dari file', style: body(14, w: FontWeight.w700, color: C.gold)),
                  ),
                ]),
              ),
            ]);
          })),
        ),
      ),
    );
  }
}
