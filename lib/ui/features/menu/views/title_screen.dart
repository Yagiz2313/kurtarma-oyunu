import 'package:material_ui/material_ui.dart';

import '../../../core/clash_widgets.dart';
import '../view_models/app_flow_vm.dart';

class TitleScreen extends StatelessWidget {
  const TitleScreen({super.key, required this.vm});

  final AppFlowViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fullscreen Clash Royale Key Art (Knight Yağız & Princess Yağmur!)
          Image.asset(
            'assets/images/title_key_art.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          // Gentle vignette so title plaque & glossy buttons pop crisply
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0F172A).withValues(alpha: 0.45),
                  Colors.transparent,
                  const Color(0xFF0F172A).withValues(alpha: 0.72),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top bar: Turkish Hero Badge + Mute Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Plaque
                      Row(
                        children: [
                          const AyYildizBadge(size: 40),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              ClashText(
                                'ŞÖVALYE YAĞIZ',
                                fontSize: 28,
                                color: Color(0xFFFFE45E),
                                strokeWidth: 5,
                                textAlign: TextAlign.left,
                              ),
                              ClashText(
                                'Prenses Yağmur\'u Kurtar!',
                                fontSize: 15,
                                color: Color(0xFFF9A8D4),
                                strokeWidth: 3.4,
                                textAlign: TextAlign.left,
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Sound toggle pill
                      ListenableBuilder(
                        listenable: vm,
                        builder: (context, _) => GestureDetector(
                          onTap: vm.toggleMute,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E3568).withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFFFCA3A),
                                width: 2.5,
                              ),
                            ),
                            child: Icon(
                              vm.isMuted
                                  ? Icons.volume_off_rounded
                                  : Icons.volume_up_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Bottom Action Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClashButton(
                        label: 'MACERAYA BAŞLA!',
                        icon: Icons.play_arrow_rounded,
                        tone: ClashButtonTone.gold,
                        fontSize: 19,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 13,
                        ),
                        onPressed: vm.startAdventure,
                      ),
                      const SizedBox(width: 16),
                      ClashButton(
                        label: 'BÖLÜM HARİTASI',
                        icon: Icons.map_rounded,
                        tone: ClashButtonTone.blue,
                        fontSize: 16,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 13,
                        ),
                        onPressed: vm.openLevelMap,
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
