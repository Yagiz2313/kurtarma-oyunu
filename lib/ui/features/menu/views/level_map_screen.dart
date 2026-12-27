import 'package:material_ui/material_ui.dart';

import '../../../../domain/levels/level_blueprints.dart';
import '../../../../domain/models/level_config.dart';
import '../../../core/clash_widgets.dart';
import '../view_models/app_flow_vm.dart';

/// Kaydırılabilir 8 bölümlük Clash Royale Kraliyet Macera Haritası.
class LevelMapScreen extends StatelessWidget {
  const LevelMapScreen({super.key, required this.vm});

  final AppFlowViewModel vm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1D4ED8), Color(0xFF1E3A8A), Color(0xFF172554)],
          ),
        ),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([vm, vm.progress]),
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  children: [
                    // Üst Harita Başlığı
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClashButton(
                                  label: 'GERİ',
                                  icon: Icons.arrow_back_rounded,
                                  tone: ClashButtonTone.red,
                                  fontSize: 13,
                                  minWidth: 84,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  onPressed: vm.backToTitle,
                                ),
                                const SizedBox(width: 12),
                                const AyYildizBadge(size: 30),
                                const SizedBox(width: 8),
                                const ClashText(
                                  'KRALİYET MACERA HARİTASI (8 BÖLÜM)',
                                  fontSize: 19,
                                  color: Color(0xFFFFE45E),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFFFCA3A),
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.workspace_premium_rounded,
                                    color: Color(0xFFFFD54F),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 4),
                                  ClashText(
                                    '${vm.progress.totalCrowns} / ${vm.progress.maxPossibleCrowns}',
                                    fontSize: 13,
                                    strokeWidth: 2.6,
                                  ),
                                ],
                              ),
                            ),
                            if (vm.progress.highestUnlockedLevel <
                                LevelBlueprints.totalLevels) ...[
                              const SizedBox(width: 8),
                              ClashButton(
                                label: 'TÜMÜNÜ AÇ',
                                icon: Icons.lock_open_rounded,
                                tone: ClashButtonTone.purple,
                                fontSize: 12,
                                minWidth: 92,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                onPressed: vm.unlockAllChapters,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // 8 Farklı Bölüm Kartı (Yatay Kaydırılabilir!)
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: LevelBlueprints.all.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final cfg = LevelBlueprints.all[index];
                          return SizedBox(
                            width: 172,
                            child: _LevelNodeCard(
                              config: cfg,
                              unlocked: vm.progress.isUnlocked(cfg.number),
                              crowns: vm.progress.crownsFor(cfg.number),
                              onTap: () => vm.startLevel(cfg.number),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '◀ Sağa kaydır! 7 benzersiz diyar ve 8. Final Bölümünde Kedi Boss seni bekliyor ▶',
                      style: TextStyle(
                        color: Color(0xFFBFDBFE),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LevelNodeCard extends StatelessWidget {
  const _LevelNodeCard({
    required this.config,
    required this.unlocked,
    required this.crowns,
    required this.onTap,
  });

  final LevelConfig config;
  final bool unlocked;
  final int crowns;
  final VoidCallback onTap;

  IconData get _biomeIcon => switch (config.biome) {
        LevelBiome.meadow => Icons.park_rounded,
        LevelBiome.ice => Icons.ac_unit_rounded,
        LevelBiome.lava => Icons.local_fire_department_rounded,
        LevelBiome.storm => Icons.bolt_rounded,
        LevelBiome.mushroomForest => Icons.forest_rounded,
        LevelBiome.desertPyramid => Icons.wb_sunny_rounded,
        LevelBiome.shadowDungeon => Icons.castle_rounded,
        LevelBiome.bossCastle => Icons.pets_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final isBoss = config.isBossLevel;

    return GestureDetector(
      onTap: unlocked ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: unlocked ? 1.0 : 0.62,
        child: ClashPanel(
          borderColor: unlocked ? config.accentColor : Colors.white30,
          backgroundColor: isBoss
              ? const Color(0xFF581C3A)
              : const Color(0xFF1E3568),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 235;
              final avatarSize = compact ? 42.0 : 58.0;
              return Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: config.accentColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF1A102B),
                          width: 1.8,
                        ),
                      ),
                      child: ClashText(
                        isBoss ? '8 • FİNAL BOSS' : 'BÖLÜM ${config.number}',
                        fontSize: compact ? 10 : 11,
                        strokeWidth: 2.3,
                      ),
                    ),
                  ),
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          config.accentColor.withValues(alpha: 0.9),
                          const Color(0xFF0F172A),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFFFFCA3A),
                        width: 2.4,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: !unlocked
                        ? Icon(
                            Icons.lock_rounded,
                            color: Colors.white70,
                            size: avatarSize * 0.5,
                          )
                        : (isBoss
                            ? Image.asset(
                                'assets/images/calico_avatar.png',
                                fit: BoxFit.cover,
                              )
                            : Icon(
                                _biomeIcon,
                                color: Colors.white,
                                size: avatarSize * 0.52,
                              )),
                  ),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClashText(
                          isBoss && !unlocked ? 'Gizemli Şato' : config.title,
                          fontSize: compact ? 11.5 : 13,
                          color: Colors.white,
                          strokeWidth: 2.5,
                          maxLines: 2,
                        ),
                        if (!compact) const SizedBox(height: 3),
                        Text(
                          isBoss && !unlocked
                              ? '7 bölümü geç ve aç!'
                              : config.challengeTag,
                          textAlign: TextAlign.center,
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: unlocked
                                ? const Color(0xFFDBEAFE)
                                : Colors.white54,
                            fontSize: compact ? 9.5 : 10.5,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClashCrownsRow(earned: crowns, size: compact ? 14 : 18),
                      SizedBox(height: compact ? 3 : 5),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: compact ? 3 : 5),
                        decoration: BoxDecoration(
                          color: unlocked
                              ? (isBoss
                                  ? const Color(0xFFE11D48)
                                  : const Color(0xFF22C55E))
                              : Colors.white12,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF1A102B),
                            width: 1.8,
                          ),
                        ),
                        child: ClashText(
                          unlocked ? 'OYNA' : 'KİLİTLİ',
                          fontSize: compact ? 11 : 12,
                          strokeWidth: 2.4,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
