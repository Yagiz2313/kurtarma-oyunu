import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/clash_widgets.dart';
import '../view_models/app_flow_vm.dart';

/// Grand Clash Royale Victory Celebration showing Knight Yağız rescuing Princess Yağmur
/// while the minimally-defeated Calico Cat snoozes peacefully with cartoon stars!
class VictoryScreen extends StatefulWidget {
  const VictoryScreen({super.key, required this.vm});

  final AppFlowViewModel vm;

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _confettiCtrl;

  @override
  void initState() {
    super.initState();
    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Gorgeous generated Clash Royale Victory Illustration!
          Image.asset(
            'assets/images/victory_scene.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          // Soft bottom & top gradient for readable celebratory typography
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1E1B4B).withValues(alpha: 0.65),
                  Colors.transparent,
                  const Color(0xFF1E1B4B).withValues(alpha: 0.78),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          // Animated celebratory confetti overlay
          AnimatedBuilder(
            animation: _confettiCtrl,
            builder: (context, _) => CustomPaint(
              painter: _ConfettiPainter(_confettiCtrl.value),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top Victory Banner
                  Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            AyYildizBadge(size: 34),
                            SizedBox(width: 10),
                            ClashText(
                              'ZAFER! PRENSES YAĞMUR KURTARILDI!',
                              fontSize: 24,
                              color: Color(0xFFFFE45E),
                              strokeWidth: 4.5,
                            ),
                            SizedBox(width: 10),
                            AyYildizBadge(size: 34),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClashCrownsRow(
                        earned: widget.vm.lastVictoryCrowns,
                        size: 32,
                      ),
                    ],
                  ),

                  // Bottom Celebration Bar
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3568).withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFF472B6),
                            width: 2.5,
                          ),
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ClashText(
                            'Şövalye Yağız, Kral Kaliko\'yu yenip uykuya gönderdi ve Prenses Yağmur\'a kavuştu! 💙🩷',
                            fontSize: 13.5,
                            color: Colors.white,
                            strokeWidth: 2.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClashButton(
                              label: 'BÖLÜM HARİTASI',
                              icon: Icons.map_rounded,
                              tone: ClashButtonTone.blue,
                              fontSize: 15,
                              onPressed: widget.vm.openLevelMap,
                            ),
                            const SizedBox(width: 14),
                            ClashButton(
                              label: 'FİNALİ TEKRAR OYNA',
                              icon: Icons.replay_rounded,
                              tone: ClashButtonTone.gold,
                              fontSize: 15,
                              onPressed: () => widget.vm.startLevel(8),
                            ),
                            const SizedBox(width: 14),
                            ClashButton(
                              label: 'ANA MENÜ',
                              icon: Icons.home_rounded,
                              tone: ClashButtonTone.green,
                              fontSize: 15,
                              onPressed: widget.vm.backToTitle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress);

  final double progress;

  static const _colors = [
    Color(0xFFFFD54F),
    Color(0xFFF472B6),
    Color(0xFF38BDF8),
    Color(0xFFEF4444),
    Color(0xFF4ADE80),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 36; i++) {
      final seed = i * 97.3;
      final x = ((seed * 13) % size.width) + sin(progress * pi * 2 + i) * 26;
      final y = ((seed * 7 + progress * size.height * (1 + (i % 3) * 0.35)) %
          (size.height + 20)) -
          10;
      final color = _colors[i % _colors.length];
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * pi * 4 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5, -3, 10, 6),
          const Radius.circular(2),
        ),
        Paint()..color = color.withValues(alpha: 0.9),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
