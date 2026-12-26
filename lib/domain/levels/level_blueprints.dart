import 'package:material_ui/material_ui.dart';

import '../models/level_config.dart';

/// Handcrafted, geometrically verified blueprints for all 5 levels.
/// Notice: The Calico Cat Boss NEVER appears before Level 5!
class LevelBlueprints {
  LevelBlueprints._();

  static const double viewportWidth = 960;
  static const double viewportHeight = 540;
  static const double groundY = 448;

  static final List<LevelConfig> all = [
    level1Meadow,
    level2Ice,
    level3Lava,
    level4Storm,
    level5BossCastle,
  ];

  static LevelConfig byNumber(int number) =>
      all[(number - 1).clamp(0, all.length - 1)];

  // -------------------------------------------------------------------------
  // BÖLÜM 1: YEŞİL KALE KÖPRÜSÜ — Hareketli Köprüler & Zıplatan Mantarlar
  // -------------------------------------------------------------------------
  static const LevelConfig level1Meadow = LevelConfig(
    number: 1,
    title: 'Yeşil Kale Köprüsü',
    subtitle: 'Bölüm 1 • Kraliyet Çayırı',
    challengeTag: 'Zıplama Yayları & Hareketli Köprüler',
    tipText: 'Zıplatan mantarlarla yükseğe sıçra, goblinleri kılıcınla alt et!',
    biome: LevelBiome.meadow,
    worldWidth: 2520,
    spawnX: 70,
    spawnY: 365,
    goalX: 2370,
    goalY: groundY,
    accentColor: Color(0xFF2ECC71),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 460, h: 110),
      PlatformDef(x: 580, y: groundY, w: 410, h: 110),
      // High bonus sky-island via spring pad
      PlatformDef(x: 990, y: 274, w: 260, h: 28),
      // Moving horizontal stone bridge across the moat
      PlatformDef(
        x: 1110,
        y: 426,
        w: 150,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 88,
        moveSpeed: 1.5,
      ),
      PlatformDef(x: 1380, y: groundY, w: 390, h: 110),
      PlatformDef(x: 1500, y: 348, w: 180, h: 26),
      // Moving vertical lift
      PlatformDef(
        x: 1830,
        y: 375,
        w: 140,
        h: 28,
        kind: PlatformKind.movingVertical,
        moveRange: 64,
        moveSpeed: 1.8,
      ),
      PlatformDef(x: 2030, y: groundY, w: 490, h: 110),
    ],
    hazards: [
      HazardDef(x: 745, y: groundY - 22, w: 48, h: 22, kind: HazardKind.spikes),
      HazardDef(x: 912, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 1695, y: groundY - 22, w: 44, h: 22, kind: HazardKind.spikes),
    ],
    enemies: [
      EnemyDef(x: 290, y: groundY - 48, minX: 200, maxX: 410, kind: EnemyKind.goblin, hp: 2),
      EnemyDef(x: 1470, y: groundY - 48, minX: 1400, maxX: 1650, kind: EnemyKind.goblin, hp: 2),
      EnemyDef(x: 2140, y: groundY - 48, minX: 2050, maxX: 2280, kind: EnemyKind.goblin, hp: 2),
    ],
    collectibles: [
      CollectibleDef(x: 340, y: 380),
      CollectibleDef(x: 520, y: 370),
      CollectibleDef(x: 1055, y: 225),
      CollectibleDef(x: 1120, y: 210),
      CollectibleDef(x: 1185, y: 225),
      CollectibleDef(x: 1120, y: 250, kind: CollectibleKind.heart),
      CollectibleDef(x: 1590, y: 300),
      CollectibleDef(x: 1900, y: 270),
      CollectibleDef(x: 2220, y: 380),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 2: KAYGAN BUZUL VADİSİ — Buz Fiziği, Kırılan Buzlar & Düşen Sarkıtlar
  // -------------------------------------------------------------------------
  static const LevelConfig level2Ice = LevelConfig(
    number: 2,
    title: 'Kaygan Buzul Vadisi',
    subtitle: 'Bölüm 2 • Donmuş Zirve',
    challengeTag: 'Kaygan Buz, Kırılan Bloklar & Sarkıtlar',
    tipText: 'Buzda kayarken dengeni koru! Kırılan buz bloklarından hızlıca zıpla!',
    biome: LevelBiome.ice,
    worldWidth: 2640,
    spawnX: 70,
    spawnY: 365,
    goalX: 2495,
    goalY: groundY,
    accentColor: Color(0xFF38BDF8),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 370, h: 110),
      PlatformDef(x: 440, y: groundY, w: 450, h: 110, kind: PlatformKind.ice),
      // Crumbling ice bridge stones
      PlatformDef(x: 965, y: 418, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 1185, y: 384, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 1405, y: 416, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      // Mid frozen plateau
      PlatformDef(x: 1630, y: groundY, w: 430, h: 110, kind: PlatformKind.ice),
      PlatformDef(x: 1755, y: 286, w: 195, h: 26, kind: PlatformKind.ice),
      // Final crumbling bridge
      PlatformDef(x: 2135, y: 422, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 2350, y: groundY, w: 290, h: 110),
    ],
    hazards: [
      HazardDef(x: 565, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 745, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 1815, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 1985, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
    ],
    enemies: [
      EnemyDef(x: 680, y: groundY - 48, minX: 520, maxX: 840, kind: EnemyKind.snowSlime, hp: 2),
      EnemyDef(x: 1840, y: groundY - 48, minX: 1660, maxX: 1950, kind: EnemyKind.snowSlime, hp: 3),
    ],
    collectibles: [
      CollectibleDef(x: 500, y: 390),
      CollectibleDef(x: 660, y: 365),
      CollectibleDef(x: 1035, y: 365),
      CollectibleDef(x: 1255, y: 330),
      CollectibleDef(x: 1475, y: 365),
      CollectibleDef(x: 1820, y: 235),
      CollectibleDef(x: 1890, y: 235),
      CollectibleDef(x: 1855, y: 248, kind: CollectibleKind.heart),
      CollectibleDef(x: 2205, y: 365),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 3: ALEVLİ LAV MAĞARASI — Lav Gayzerleri, Ateş Çemberleri & Kalkan
  // -------------------------------------------------------------------------
  static const LevelConfig level3Lava = LevelConfig(
    number: 3,
    title: 'Alevli Lav Mağarası',
    subtitle: 'Bölüm 3 • Volkan Geçidi',
    challengeTag: 'Lav Gayzerleri & Kalkanla Alev Yansıtma',
    tipText: 'Ay-Yıldız Kalkanını tutarak ateş toplarını düşmana geri yansıt!',
    biome: LevelBiome.lava,
    worldWidth: 2700,
    spawnX: 70,
    spawnY: 365,
    goalX: 2555,
    goalY: 378,
    accentColor: Color(0xFFFF6B35),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 410, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 485, y: 424, w: 170, h: 130, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 735, y: 404, w: 205, h: 150, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 1005, y: groundY, w: 455, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 1135, y: 318, w: 195, h: 26, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 1585,
        y: 422,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 88,
        moveSpeed: 1.55,
      ),
      PlatformDef(x: 1835, y: groundY, w: 415, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 2320, y: 378, w: 380, h: 180, kind: PlatformKind.stoneCastle),
    ],
    hazards: [
      HazardDef(x: 422, y: 525, w: 48, h: 190, kind: HazardKind.lavaGeyser, period: 3.1, phaseOffset: 0.0),
      HazardDef(x: 672, y: 525, w: 48, h: 190, kind: HazardKind.lavaGeyser, period: 3.1, phaseOffset: 1.5),
      HazardDef(x: 1230, y: 375, w: 26, h: 26, kind: HazardKind.fireSpinner, orbitRadius: 68, phaseOffset: 0.0),
      HazardDef(x: 1620, y: 525, w: 48, h: 175, kind: HazardKind.lavaGeyser, period: 3.3, phaseOffset: 0.7),
      HazardDef(x: 2035, y: 368, w: 26, h: 26, kind: HazardKind.fireSpinner, orbitRadius: 66, phaseOffset: 1.6),
      HazardDef(x: 2180, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
    ],
    enemies: [
      EnemyDef(x: 820, y: 404 - 48, minX: 750, maxX: 900, kind: EnemyKind.fireImp, hp: 2),
      EnemyDef(x: 1950, y: groundY - 48, minX: 1860, maxX: 2140, kind: EnemyKind.fireImp, hp: 3),
    ],
    collectibles: [
      CollectibleDef(x: 570, y: 372),
      CollectibleDef(x: 840, y: 348),
      CollectibleDef(x: 1190, y: 265),
      CollectibleDef(x: 1270, y: 265),
      CollectibleDef(x: 1230, y: 274, kind: CollectibleKind.heart),
      CollectibleDef(x: 1640, y: 355),
      CollectibleDef(x: 2035, y: 280),
      CollectibleDef(x: 2420, y: 325),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 4: FIRTINA KULESİ — Rüzgar Akımları, Şimşek Kapıları & Şato Anahtarı
  // -------------------------------------------------------------------------
  static const LevelConfig level4Storm = LevelConfig(
    number: 4,
    title: 'Fırtına Kulesi',
    subtitle: 'Bölüm 4 • Gökler Kalesi',
    challengeTag: 'Fırtına Rüzgarı, Şimşek & Altın Anahtar',
    tipText: 'Rüzgar eserken KALKAN ile sabitlen! Şato kapısı için Altın Anahtarı bul!',
    biome: LevelBiome.storm,
    worldWidth: 2740,
    spawnX: 70,
    spawnY: 365,
    goalX: 2600,
    goalY: 426,
    accentColor: Color(0xFF8B5CF6),
    hasWind: true,
    requiresKey: true,
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 440, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 530, y: 418, w: 320, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 945, y: 388, w: 340, h: 34, kind: PlatformKind.stoneCastle),
      // Upper sky platform holding the Golden Castle Key!
      PlatformDef(x: 1355, y: 228, w: 295, h: 28, kind: PlatformKind.stoneCastle),
      // Lower safety bridge with spring pad back up to the key platform
      PlatformDef(x: 1355, y: 434, w: 360, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 1845,
        y: 398,
        w: 150,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 84,
        moveSpeed: 1.65,
      ),
      PlatformDef(x: 2065, y: 426, w: 300, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 2445, y: 426, w: 295, h: 120, kind: PlatformKind.stoneCastle),
    ],
    hazards: [
      HazardDef(x: 340, y: 340, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.8, phaseOffset: 0.0),
      HazardDef(x: 1110, y: 280, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.8, phaseOffset: 1.2),
      HazardDef(x: 1218, y: 388 - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 1405, y: 434 - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 2205, y: 318, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.6, phaseOffset: 0.6),
    ],
    enemies: [
      EnemyDef(x: 680, y: 290, minX: 550, maxX: 810, kind: EnemyKind.stormBat, hp: 2),
      EnemyDef(x: 1500, y: 150, minX: 1370, maxX: 1610, kind: EnemyKind.stormBat, hp: 2),
      EnemyDef(x: 2220, y: 290, minX: 2080, maxX: 2340, kind: EnemyKind.stormBat, hp: 2),
    ],
    collectibles: [
      CollectibleDef(x: 620, y: 365),
      CollectibleDef(x: 760, y: 365),
      CollectibleDef(x: 1020, y: 332),
      // Mandatory Golden Castle Key!
      CollectibleDef(x: 1505, y: 176, kind: CollectibleKind.castleKey),
      CollectibleDef(x: 1585, y: 180, kind: CollectibleKind.heart),
      CollectibleDef(x: 1540, y: 382),
      CollectibleDef(x: 1915, y: 338),
      CollectibleDef(x: 2300, y: 372),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 5 (FİNAL BOSS): KALİKO KRAL'IN ŞATOSU — DEV KALİKO KEDİ & PRENSES YAĞMUR!
  // -------------------------------------------------------------------------
  static const LevelConfig level5BossCastle = LevelConfig(
    number: 5,
    title: 'Kaliko Kral\'ın Şatosu',
    subtitle: 'FİNAL BÖLÜMÜ • Taht Salonu',
    challengeTag: 'FİNAL BOSS: Kral Kaliko\'yu Yen!',
    tipText: 'Yün yumaklarından zıpla, kılçıkları KALKAN ile geri yansıt ve Prenses Yağmur\'u kurtar!',
    biome: LevelBiome.bossCastle,
    worldWidth: 960,
    spawnX: 95,
    spawnY: 365,
    goalX: 840,
    goalY: groundY,
    accentColor: Color(0xFFE11D48),
    isBossLevel: true,
    platforms: [
      // Royal carpet throne arena floor
      PlatformDef(x: 0, y: groundY, w: 960, h: 110, kind: PlatformKind.stoneCastle),
      // Two raised dodge ledges
      PlatformDef(x: 115, y: 330, w: 165, h: 24, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 470, y: 330, w: 165, h: 24, kind: PlatformKind.stoneCastle),
    ],
    hazards: [
      HazardDef(x: 34, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
    ],
    enemies: [],
    collectibles: [
      CollectibleDef(x: 195, y: 282),
      CollectibleDef(x: 552, y: 282),
      CollectibleDef(x: 375, y: 235),
    ],
  );
}
