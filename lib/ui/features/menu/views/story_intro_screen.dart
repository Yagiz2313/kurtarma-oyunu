import 'package:material_ui/material_ui.dart';

import '../../../core/clash_widgets.dart';
import '../view_models/app_flow_vm.dart';

/// 3 quick Clash Royale-style comic panels setting up the story.
/// Keeps the Calico Cat Boss hidden as a mystery until Level 5!
class StoryIntroScreen extends StatefulWidget {
  const StoryIntroScreen({super.key, required this.vm});

  final AppFlowViewModel vm;

  @override
  State<StoryIntroScreen> createState() => _StoryIntroScreenState();
}

class _StoryIntroScreenState extends State<StoryIntroScreen> {
  int _page = 0;

  static const _slides = [
    (
      title: 'EYVAH! PRENSES YAĞMUR KAÇIRILDI!',
      body:
          'Mavi-pembe elbisesiyle saray bahçesinde gezen Prenses Yağmur, gizemli ve yaramaz bir kedi tarafından en son şatoya götürüldü!',
      asset: 'assets/images/princess_avatar.png',
      badge: 'HİKAYE 1 / 3',
      accent: Color(0xFFF472B6),
    ),
    (
      title: 'ŞÖVALYE YAĞIZ GÖREVE HAZIR!',
      body:
          'Ay-Yıldızlı ve Atatürk armalı zırhını kuşanan Şövalye Yağız, kılıcını ve kalkanını alıp Prenses Yağmur\'u kurtarmak için yola çıktı!',
      asset: 'assets/images/knight_yagiz.png',
      badge: 'HİKAYE 2 / 3',
      accent: Color(0xFFEF4444),
    ),
    (
      title: '7 ZORLU DİYAR VE GİZEMLİ SON ŞATO!',
      body:
          'Yeşil Köprü, Buzul, Lav, Fırtına, Mantar Ormanı, Kum Piramidi ve Karanlık Zindan\'ı aş! Sandıkları açıp süper güçler kazan, 8. Final Bölümde Kedi Boss\'u yen!',
      asset: 'assets/images/knight_avatar.png',
      badge: 'HİKAYE 3 / 3',
      accent: Color(0xFFFFCA3A),
    ),
  ];

  void _next() {
    if (_page < _slides.length - 1) {
      setState(() => _page++);
    } else {
      widget.vm.finishIntroAndPlay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_page];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF172554), Color(0xFF312E81), Color(0xFF581C87)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 740),
                child: ClashPanel(
                  borderColor: slide.accent,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      // Left Character Portrait Card
                      Container(
                        width: 175,
                        height: 175,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: slide.accent, width: 3.5),
                          boxShadow: [
                            BoxShadow(
                              color: slide.accent.withValues(alpha: 0.35),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          slide.asset,
                          fit: _page == 1 ? BoxFit.contain : BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 22),
                      // Right Story Content
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: slide.accent.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: slide.accent, width: 1.5),
                              ),
                              child: ClashText(
                                slide.badge,
                                fontSize: 12,
                                color: slide.accent,
                                strokeWidth: 2.5,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ClashText(
                              slide.title,
                              fontSize: 20,
                              color: const Color(0xFFFFE45E),
                              textAlign: TextAlign.left,
                              strokeWidth: 3.6,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              slide.body,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                height: 1.38,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Step dots
                                Row(
                                  children: List.generate(
                                    _slides.length,
                                    (i) => Container(
                                      margin: const EdgeInsets.only(right: 7),
                                      width: i == _page ? 24 : 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: i == _page
                                            ? const Color(0xFFFFCA3A)
                                            : Colors.white30,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                                Row(
                                  children: [
                                    TextButton(
                                      onPressed: widget.vm.finishIntroAndPlay,
                                      child: const Text(
                                        'Geç',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ClashButton(
                                      label: _page == _slides.length - 1
                                          ? '1. BÖLÜME BAŞLA!'
                                          : 'DEVAM ET',
                                      icon: _page == _slides.length - 1
                                          ? Icons.shield_rounded
                                          : Icons.arrow_forward_rounded,
                                      tone: _page == _slides.length - 1
                                          ? ClashButtonTone.green
                                          : ClashButtonTone.gold,
                                      fontSize: 14,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 10,
                                      ),
                                      onPressed: _next,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
