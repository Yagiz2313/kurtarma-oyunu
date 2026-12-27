import 'package:material_ui/material_ui.dart';

import '../models/level_config.dart';

/// 8 handcrafted, geometrically verified chapters (~4200-4650px long for Levels 1-7).
/// Rule: The Calico Cat Boss NEVER appears before Level 8 (Final Boss)!
class LevelBlueprints {
  LevelBlueprints._();

  static const double viewportWidth = 960;
  static const double viewportHeight = 540;
  static const double groundY = 448;
  static const int totalLevels = 8;

  static final List<LevelConfig> all = [
    level1Meadow,
    level2Ice,
    level3Lava,
    level4Storm,
    level5MushroomForest,
    level6DesertPyramid,
    level7ShadowDungeon,
    level8BossCastle,
  ];

  static LevelConfig byNumber(int number) =>
      all[(number - 1).clamp(0, all.length - 1)];

  // -------------------------------------------------------------------------
  // BÖLÜM 1: YEŞİL KALE KÖPRÜSÜ (4250 px)
  // Hareketli Köprüler, Yaylar, Hazine Sandıkları & İlk İksirler
  // -------------------------------------------------------------------------
  static const LevelConfig level1Meadow = LevelConfig(
    number: 1,
    title: 'Yeşil Kale Köprüsü',
    subtitle: 'Bölüm 1 • Kraliyet Çayırı',
    challengeTag: 'Zıplama Yayları, Köprüler & Sandıklar',
    tipText: 'Sandıkları açıp Hız İksiri ve Çift Zıplama al, goblinleri alt et!',
    biome: LevelBiome.meadow,
    worldWidth: 4250,
    spawnX: 70,
    spawnY: 365,
    goalX: 4085,
    goalY: groundY,
    accentColor: Color(0xFF2ECC71),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 500, h: 110),
      PlatformDef(x: 615, y: groundY, w: 460, h: 110),
      // High bonus sky-island reachable via spring pad
      PlatformDef(x: 1055, y: 274, w: 280, h: 28),
      PlatformDef(
        x: 1200,
        y: 426,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 92,
        moveSpeed: 1.45,
      ),
      PlatformDef(x: 1485, y: groundY, w: 420, h: 110),
      PlatformDef(x: 1600, y: 344, w: 200, h: 26),
      // Mid-level Checkpoint Plaza
      PlatformDef(x: 2020, y: groundY, w: 440, h: 110),
      PlatformDef(
        x: 2560,
        y: 372,
        w: 145,
        h: 28,
        kind: PlatformKind.movingVertical,
        moveRange: 66,
        moveSpeed: 1.7,
      ),
      PlatformDef(x: 2785, y: groundY, w: 470, h: 110),
      PlatformDef(x: 2925, y: 332, w: 210, h: 26),
      PlatformDef(
        x: 3380,
        y: 416,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 90,
        moveSpeed: 1.6,
        phaseOffset: 1.1,
      ),
      PlatformDef(x: 3650, y: groundY, w: 600, h: 110),
    ],
    hazards: [
      HazardDef(x: 785, y: groundY - 22, w: 48, h: 22, kind: HazardKind.spikes),
      HazardDef(x: 995, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 1835, y: groundY - 22, w: 44, h: 22, kind: HazardKind.spikes),
      HazardDef(x: 3185, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 3810, y: groundY - 22, w: 48, h: 22, kind: HazardKind.spikes),
    ],
    enemies: [
      EnemyDef(x: 300, y: groundY - 48, minX: 210, maxX: 440, kind: EnemyKind.goblin, hp: 2),
      EnemyDef(x: 1560, y: groundY - 48, minX: 1505, maxX: 1790, kind: EnemyKind.goblin, hp: 2),
      EnemyDef(x: 2260, y: groundY - 48, minX: 2180, maxX: 2410, kind: EnemyKind.goblin, hp: 2),
      EnemyDef(x: 2940, y: groundY - 48, minX: 2810, maxX: 3140, kind: EnemyKind.goblin, hp: 2),
      EnemyDef(x: 3920, y: groundY - 48, minX: 3870, maxX: 4030, kind: EnemyKind.goblin, hp: 3),
    ],
    chests: [
      ChestDef(x: 1190, y: 274, reward: CollectibleKind.speedElixir),
      ChestDef(x: 3030, y: 332, reward: CollectibleKind.doubleJumpFeather),
    ],
    checkpoints: [
      CheckpointDef(x: 2110, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 220, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 260, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 350, y: 380),
      CollectibleDef(x: 555, y: 364, kind: CollectibleKind.coin),
      CollectibleDef(x: 710, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 810, y: 362),
      CollectibleDef(x: 1110, y: 224),
      CollectibleDef(x: 1265, y: 224, kind: CollectibleKind.gem),
      CollectibleDef(x: 1695, y: 292),
      CollectibleDef(x: 1750, y: 292, kind: CollectibleKind.heart),
      CollectibleDef(x: 1960, y: 364, kind: CollectibleKind.coin),
      CollectibleDef(x: 2340, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2630, y: 274),
      CollectibleDef(x: 2850, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2980, y: 280, kind: CollectibleKind.gem),
      CollectibleDef(x: 3455, y: 355),
      CollectibleDef(x: 3730, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 3835, y: 356),
      CollectibleDef(x: 3960, y: 396, kind: CollectibleKind.coin),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 2: KAYGAN BUZUL VADİSİ (4350 px)
  // Kaygan Buz Fiziği, Kırılan Buz Blokları, Düşen Sarkıtlar & Buz Slime'ları
  // -------------------------------------------------------------------------
  static const LevelConfig level2Ice = LevelConfig(
    number: 2,
    title: 'Kaygan Buzul Vadisi',
    subtitle: 'Bölüm 2 • Donmuş Zirve',
    challengeTag: 'Kaygan Buz, Kırılan Bloklar & Sarkıtlar',
    tipText: 'Buzda kayarken dengeni koru, kırılan buz bloklarından hızlıca zıpla!',
    biome: LevelBiome.ice,
    worldWidth: 4350,
    spawnX: 70,
    spawnY: 365,
    goalX: 4185,
    goalY: groundY,
    accentColor: Color(0xFF38BDF8),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 380, h: 110),
      PlatformDef(x: 455, y: groundY, w: 480, h: 110, kind: PlatformKind.ice),
      PlatformDef(x: 1015, y: 418, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 1235, y: 384, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 1455, y: 416, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 1680, y: groundY, w: 430, h: 110, kind: PlatformKind.ice),
      PlatformDef(x: 1790, y: 286, w: 220, h: 26, kind: PlatformKind.ice),
      // Checkpoint Snow Island
      PlatformDef(x: 2195, y: groundY, w: 370, h: 110),
      PlatformDef(x: 2645, y: 416, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 2865, y: 380, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 3090, y: groundY, w: 470, h: 110, kind: PlatformKind.ice),
      PlatformDef(x: 3220, y: 310, w: 210, h: 26, kind: PlatformKind.ice),
      PlatformDef(x: 3640, y: 420, w: 145, h: 28, kind: PlatformKind.crumblingIce),
      PlatformDef(x: 3865, y: groundY, w: 485, h: 110),
    ],
    hazards: [
      HazardDef(x: 585, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 780, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 1850, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 2035, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 3230, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 3425, y: 74, w: 32, h: 52, kind: HazardKind.fallingIcicle),
      HazardDef(x: 3490, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
    ],
    enemies: [
      EnemyDef(x: 700, y: groundY - 48, minX: 520, maxX: 880, kind: EnemyKind.snowSlime, hp: 2),
      EnemyDef(x: 1860, y: groundY - 48, minX: 1710, maxX: 2000, kind: EnemyKind.snowSlime, hp: 3),
      EnemyDef(x: 3280, y: groundY - 48, minX: 3120, maxX: 3450, kind: EnemyKind.snowSlime, hp: 3),
      EnemyDef(x: 4000, y: groundY - 48, minX: 3900, maxX: 4120, kind: EnemyKind.snowSlime, hp: 3),
    ],
    chests: [
      ChestDef(x: 1900, y: 286, reward: CollectibleKind.doubleJumpFeather),
      ChestDef(x: 3325, y: 310, reward: CollectibleKind.fireSwordOrb),
    ],
    checkpoints: [
      CheckpointDef(x: 2295, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 260, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 520, y: 386),
      CollectibleDef(x: 685, y: 374, kind: CollectibleKind.coin),
      CollectibleDef(x: 1085, y: 364),
      CollectibleDef(x: 1305, y: 330),
      CollectibleDef(x: 1525, y: 364, kind: CollectibleKind.coin),
      CollectibleDef(x: 1835, y: 236, kind: CollectibleKind.gem),
      CollectibleDef(x: 1965, y: 236, kind: CollectibleKind.heart),
      CollectibleDef(x: 2430, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2715, y: 362),
      CollectibleDef(x: 2935, y: 326),
      CollectibleDef(x: 3170, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 3265, y: 258, kind: CollectibleKind.gem),
      CollectibleDef(x: 3710, y: 364),
      CollectibleDef(x: 3960, y: 396, kind: CollectibleKind.coin),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 3: ALEVLİ LAV MAĞARASI (4450 px)
  // Lav Gayzerleri, Dönen Ateş Çemberleri & Kalkanla Alev Yansıtma
  // -------------------------------------------------------------------------
  static const LevelConfig level3Lava = LevelConfig(
    number: 3,
    title: 'Alevli Lav Mağarası',
    subtitle: 'Bölüm 3 • Volkan Geçidi',
    challengeTag: 'Lav Gayzerleri & Kalkanla Alev Yansıtma',
    tipText: 'Ay-Yıldız Kalkanını tutarak ateş toplarını düşmana geri yansıt!',
    biome: LevelBiome.lava,
    worldWidth: 4450,
    spawnX: 70,
    spawnY: 365,
    goalX: 4290,
    goalY: 378,
    accentColor: Color(0xFFFF6B35),
    torchPositions: [
      Offset(280, 320),
      Offset(1180, 290),
      Offset(2290, 310),
      Offset(3320, 290),
      Offset(4120, 270),
    ],
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 420, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 495, y: 424, w: 175, h: 130, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 750, y: 404, w: 215, h: 150, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 1035, y: groundY, w: 465, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 1165, y: 314, w: 210, h: 26, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 1630,
        y: 422,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 92,
        moveSpeed: 1.55,
      ),
      PlatformDef(x: 1890, y: groundY, w: 500, h: 110, kind: PlatformKind.stoneCastle),
      // Second volcanic ridge after Checkpoint
      PlatformDef(x: 2470, y: 416, w: 185, h: 135, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 2740, y: 392, w: 195, h: 160, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 3020, y: groundY, w: 480, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 3150, y: 312, w: 215, h: 26, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 3630,
        y: 412,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 90,
        moveSpeed: 1.65,
        phaseOffset: 0.9,
      ),
      PlatformDef(x: 3900, y: 378, w: 550, h: 180, kind: PlatformKind.stoneCastle),
    ],
    hazards: [
      HazardDef(x: 432, y: 525, w: 48, h: 190, kind: HazardKind.lavaGeyser, period: 3.1, phaseOffset: 0.0),
      HazardDef(x: 685, y: 525, w: 48, h: 190, kind: HazardKind.lavaGeyser, period: 3.1, phaseOffset: 1.5),
      HazardDef(x: 1265, y: 375, w: 26, h: 26, kind: HazardKind.fireSpinner, orbitRadius: 68, phaseOffset: 0.0),
      HazardDef(x: 1665, y: 525, w: 48, h: 175, kind: HazardKind.lavaGeyser, period: 3.3, phaseOffset: 0.7),
      HazardDef(x: 2670, y: 525, w: 48, h: 195, kind: HazardKind.lavaGeyser, period: 2.9, phaseOffset: 0.4),
      HazardDef(x: 2950, y: 525, w: 48, h: 195, kind: HazardKind.lavaGeyser, period: 2.9, phaseOffset: 1.8),
      HazardDef(x: 3260, y: 370, w: 26, h: 26, kind: HazardKind.fireSpinner, orbitRadius: 66, phaseOffset: 1.4),
      HazardDef(x: 3435, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
    ],
    enemies: [
      EnemyDef(x: 840, y: 404 - 48, minX: 765, maxX: 920, kind: EnemyKind.fireImp, hp: 2),
      EnemyDef(x: 2060, y: groundY - 48, minX: 1920, maxX: 2210, kind: EnemyKind.fireImp, hp: 3),
      EnemyDef(x: 2820, y: 392 - 48, minX: 2755, maxX: 2900, kind: EnemyKind.fireImp, hp: 2),
      EnemyDef(x: 4070, y: 378 - 48, minX: 3950, maxX: 4210, kind: EnemyKind.fireImp, hp: 3),
    ],
    chests: [
      ChestDef(x: 1270, y: 314, reward: CollectibleKind.fireSwordOrb),
      ChestDef(x: 3255, y: 312, reward: CollectibleKind.speedElixir),
    ],
    checkpoints: [
      CheckpointDef(x: 2295, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 250, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 580, y: 370),
      CollectibleDef(x: 855, y: 344),
      CollectibleDef(x: 1210, y: 264, kind: CollectibleKind.gem),
      CollectibleDef(x: 1330, y: 264, kind: CollectibleKind.heart),
      CollectibleDef(x: 1680, y: 356),
      CollectibleDef(x: 2000, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2560, y: 360),
      CollectibleDef(x: 2835, y: 334, kind: CollectibleKind.coin),
      CollectibleDef(x: 3195, y: 260, kind: CollectibleKind.gem),
      CollectibleDef(x: 3320, y: 260),
      CollectibleDef(x: 3705, y: 348),
      CollectibleDef(x: 4030, y: 324, kind: CollectibleKind.coin),
      CollectibleDef(x: 4160, y: 324),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 4: FIRTINA KULESİ (4500 px)
  // Rüzgar Akımları, Şimşek Kapıları, Uçan Yarasalar & Şato Anahtarı
  // -------------------------------------------------------------------------
  static const LevelConfig level4Storm = LevelConfig(
    number: 4,
    title: 'Fırtına Kulesi',
    subtitle: 'Bölüm 4 • Gökler Kalesi',
    challengeTag: 'Fırtına Rüzgarı, Şimşek & Altın Anahtar',
    tipText: 'Rüzgar eserken KALKAN ile sabitlen, yüksek kuledeki Altın Anahtarı al!',
    biome: LevelBiome.storm,
    worldWidth: 4500,
    spawnX: 70,
    spawnY: 365,
    goalX: 4345,
    goalY: 426,
    accentColor: Color(0xFF8B5CF6),
    hasWind: true,
    requiredKeys: 1,
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 450, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 545, y: 418, w: 330, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 965, y: 388, w: 350, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 1440,
        y: 398,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 88,
        moveSpeed: 1.55,
      ),
      // Checkpoint Cloud Bastion
      PlatformDef(x: 1710, y: groundY, w: 460, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 2265, y: 408, w: 320, h: 34, kind: PlatformKind.stoneCastle),
      // Upper Sky Key Tower!
      PlatformDef(x: 2665, y: 228, w: 315, h: 28, kind: PlatformKind.stoneCastle),
      // Lower Safety Deck with spring pad back up
      PlatformDef(x: 2665, y: 432, w: 380, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 3180,
        y: 392,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 86,
        moveSpeed: 1.65,
      ),
      PlatformDef(x: 3440, y: 424, w: 380, h: 34, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 3915, y: 426, w: 585, h: 120, kind: PlatformKind.stoneCastle),
    ],
    hazards: [
      HazardDef(x: 340, y: 340, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.8, phaseOffset: 0.0),
      HazardDef(x: 1125, y: 280, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.8, phaseOffset: 1.1),
      HazardDef(x: 2430, y: 300, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.6, phaseOffset: 0.5),
      HazardDef(x: 2515, y: 408 - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 2715, y: 432 - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 3630, y: 316, w: 22, h: 108, kind: HazardKind.electricGate, period: 2.6, phaseOffset: 1.4),
    ],
    enemies: [
      EnemyDef(x: 690, y: 290, minX: 560, maxX: 840, kind: EnemyKind.stormBat, hp: 2),
      EnemyDef(x: 1930, y: 300, minX: 1740, maxX: 2120, kind: EnemyKind.stormBat, hp: 2),
      EnemyDef(x: 2820, y: 152, minX: 2680, maxX: 2940, kind: EnemyKind.stormBat, hp: 2),
      EnemyDef(x: 3620, y: 285, minX: 3460, maxX: 3780, kind: EnemyKind.stormBat, hp: 3),
    ],
    chests: [
      ChestDef(x: 1245, y: 388, reward: CollectibleKind.doubleJumpFeather),
      ChestDef(x: 3510, y: 424, reward: CollectibleKind.fireSwordOrb),
    ],
    checkpoints: [
      CheckpointDef(x: 1810, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 220, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 640, y: 362),
      CollectibleDef(x: 785, y: 362, kind: CollectibleKind.coin),
      CollectibleDef(x: 1030, y: 330),
      CollectibleDef(x: 1515, y: 338),
      CollectibleDef(x: 1950, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2350, y: 350, kind: CollectibleKind.coin),
      // Zorunlu Altın Şato Anahtarı!
      CollectibleDef(x: 2820, y: 176, kind: CollectibleKind.castleKey),
      CollectibleDef(x: 2905, y: 176, kind: CollectibleKind.heart),
      CollectibleDef(x: 2740, y: 176, kind: CollectibleKind.gem),
      CollectibleDef(x: 2860, y: 378),
      CollectibleDef(x: 3255, y: 334),
      CollectibleDef(x: 3740, y: 368),
      CollectibleDef(x: 4070, y: 372, kind: CollectibleKind.coin),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 5 (YENİ!): BÜYÜLÜ MANTAR ORMANI (4500 px)
  // Esnek Dev Mantarlar, Zehirli Mor Sis, Işınlanma Portalları & Mantar Şövalye!
  // -------------------------------------------------------------------------
  static const LevelConfig level5MushroomForest = LevelConfig(
    number: 5,
    title: 'Büyülü Mantar Ormanı',
    subtitle: 'Bölüm 5 • Sihirli Koruluk',
    challengeTag: 'Zehirli Sis, Portallar & Dev Mantarlar',
    tipText: 'Mor zehirli sisten uzak dur! Esnek mantarlardan zıpla ve sihirli portalları kullan!',
    biome: LevelBiome.mushroomForest,
    worldWidth: 4500,
    spawnX: 70,
    spawnY: 365,
    goalX: 4330,
    goalY: groundY,
    accentColor: Color(0xFFD946EF),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 460, h: 110),
      // Poison mist valley crossed via Giant Bouncy Mushrooms!
      PlatformDef(x: 560, y: 416, w: 120, h: 30, kind: PlatformKind.mushroomBounce),
      PlatformDef(x: 785, y: 328, w: 125, h: 30, kind: PlatformKind.mushroomBounce),
      PlatformDef(x: 1020, y: 256, w: 280, h: 28),
      PlatformDef(x: 1380, y: groundY, w: 460, h: 110),
      // Portal 1 lands on high canopy bridge!
      PlatformDef(x: 1960, y: 230, w: 360, h: 28),
      PlatformDef(x: 2410, y: 320, w: 125, h: 30, kind: PlatformKind.mushroomBounce),
      // Checkpoint Forest Glade
      PlatformDef(x: 2630, y: groundY, w: 470, h: 110),
      PlatformDef(x: 3190, y: 400, w: 125, h: 30, kind: PlatformKind.mushroomBounce),
      PlatformDef(x: 3420, y: 310, w: 230, h: 28),
      // Portal 2 warps over wide toxic bog straight to Final Glade!
      PlatformDef(x: 3860, y: groundY, w: 640, h: 110),
    ],
    hazards: [
      HazardDef(x: 475, y: 446, w: 890, h: 52, kind: HazardKind.poisonMist),
      // Portal 1: warps from end of glade up to enchanted canopy!
      HazardDef(
        x: 1785,
        y: groundY - 40,
        w: 38,
        h: 68,
        kind: HazardKind.portal,
        targetX: 2015,
        targetY: 155,
      ),
      HazardDef(x: 3115, y: 446, w: 730, h: 52, kind: HazardKind.poisonMist),
      // Portal 2: warps from high tree ledge across to Final Glade!
      HazardDef(
        x: 3595,
        y: 310 - 40,
        w: 38,
        h: 68,
        kind: HazardKind.portal,
        targetX: 3920,
        targetY: groundY - 76,
      ),
    ],
    enemies: [
      EnemyDef(x: 290, y: groundY - 48, minX: 180, maxX: 410, kind: EnemyKind.mushroomKnight, hp: 2),
      EnemyDef(x: 1530, y: groundY - 48, minX: 1410, maxX: 1710, kind: EnemyKind.mushroomKnight, hp: 2),
      EnemyDef(x: 2140, y: 230 - 48, minX: 2040, maxX: 2270, kind: EnemyKind.mushroomKnight, hp: 2),
      EnemyDef(x: 2880, y: groundY - 48, minX: 2770, maxX: 3040, kind: EnemyKind.mushroomKnight, hp: 3),
      EnemyDef(x: 4120, y: groundY - 48, minX: 3980, maxX: 4240, kind: EnemyKind.mushroomKnight, hp: 3),
    ],
    chests: [
      ChestDef(x: 1160, y: 256, reward: CollectibleKind.doubleJumpFeather),
      ChestDef(x: 2950, y: groundY, reward: CollectibleKind.speedElixir),
    ],
    checkpoints: [
      CheckpointDef(x: 2710, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 240, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 620, y: 355),
      CollectibleDef(x: 845, y: 255),
      CollectibleDef(x: 1090, y: 206, kind: CollectibleKind.gem),
      CollectibleDef(x: 1230, y: 206, kind: CollectibleKind.coin),
      CollectibleDef(x: 1560, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2090, y: 178),
      CollectibleDef(x: 2210, y: 178, kind: CollectibleKind.heart),
      CollectibleDef(x: 2470, y: 252),
      CollectibleDef(x: 2820, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 3250, y: 325),
      CollectibleDef(x: 3480, y: 256, kind: CollectibleKind.gem),
      CollectibleDef(x: 4050, y: 386),
      CollectibleDef(x: 4180, y: 396, kind: CollectibleKind.coin),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 6 (YENİ!): KUM FIRTINASI PİRAMİDİ (4550 px)
  // Batan Kum Tuzakları, Yuvarlanan Taş Kayalar & Kum Mumyası Okçuları!
  // -------------------------------------------------------------------------
  static const LevelConfig level6DesertPyramid = LevelConfig(
    number: 6,
    title: 'Kum Fırtınası Piramidi',
    subtitle: 'Bölüm 6 • Altın Çöl Harabeleri',
    challengeTag: 'Batan Kum, Yuvarlanan Kayalar & Okçular',
    tipText: 'Batan kumda kalma, zıplayarak çık! Mumya oklarını KALKAN ile geri yansıt!',
    biome: LevelBiome.desertPyramid,
    worldWidth: 4550,
    spawnX: 70,
    spawnY: 365,
    goalX: 4380,
    goalY: groundY,
    accentColor: Color(0xFFF59E0B),
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 460, h: 110, kind: PlatformKind.stoneCastle),
      // Quicksand pit 1
      PlatformDef(x: 460, y: groundY, w: 260, h: 110, kind: PlatformKind.quicksand),
      PlatformDef(x: 720, y: groundY, w: 490, h: 110, kind: PlatformKind.stoneCastle),
      // Pyramid step climbs with rolling boulders!
      PlatformDef(x: 1290, y: 382, w: 220, h: 170, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 1580, y: 320, w: 260, h: 230, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 1920, y: 382, w: 230, h: 170, kind: PlatformKind.stoneCastle),
      // Checkpoint Oasis Terrace
      PlatformDef(x: 2230, y: groundY, w: 490, h: 110, kind: PlatformKind.stoneCastle),
      // Quicksand pit 2 + suspended sandstone stones
      PlatformDef(x: 2720, y: groundY, w: 340, h: 110, kind: PlatformKind.quicksand),
      PlatformDef(x: 2820, y: 344, w: 140, h: 26, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 3060, y: groundY, w: 460, h: 110, kind: PlatformKind.stoneCastle),
      PlatformDef(x: 3200, y: 322, w: 200, h: 26, kind: PlatformKind.stoneCastle),
      PlatformDef(
        x: 3640,
        y: 416,
        w: 150,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 82,
        moveSpeed: 1.6,
      ),
      PlatformDef(x: 3910, y: groundY, w: 640, h: 110, kind: PlatformKind.stoneCastle),
    ],
    hazards: [
      // Rolling stone boulders rolling down from pyramid steps!
      HazardDef(x: 1165, y: groundY - 22, w: 32, h: 32, kind: HazardKind.rollingBoulder, period: 3.4, direction: -1),
      HazardDef(x: 1805, y: 320 - 22, w: 32, h: 32, kind: HazardKind.rollingBoulder, period: 3.6, direction: -1),
      HazardDef(x: 3465, y: groundY - 22, w: 32, h: 32, kind: HazardKind.rollingBoulder, period: 3.2, direction: -1),
      HazardDef(x: 3115, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 4045, y: groundY - 22, w: 48, h: 22, kind: HazardKind.spikes),
    ],
    enemies: [
      EnemyDef(x: 920, y: groundY - 48, minX: 780, maxX: 1110, kind: EnemyKind.desertArcher, hp: 2),
      EnemyDef(x: 1680, y: 320 - 48, minX: 1600, maxX: 1780, kind: EnemyKind.desertArcher, hp: 2),
      EnemyDef(x: 2510, y: groundY - 48, minX: 2420, maxX: 2670, kind: EnemyKind.desertArcher, hp: 3),
      EnemyDef(x: 3320, y: groundY - 48, minX: 3180, maxX: 3430, kind: EnemyKind.desertArcher, hp: 3),
      EnemyDef(x: 4200, y: groundY - 48, minX: 4110, maxX: 4310, kind: EnemyKind.desertArcher, hp: 3),
    ],
    chests: [
      ChestDef(x: 1700, y: 320, reward: CollectibleKind.fireSwordOrb),
      ChestDef(x: 3300, y: 322, reward: CollectibleKind.speedElixir),
    ],
    checkpoints: [
      CheckpointDef(x: 2320, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 260, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 590, y: 370),
      CollectibleDef(x: 840, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 1390, y: 326),
      CollectibleDef(x: 1630, y: 266, kind: CollectibleKind.gem),
      CollectibleDef(x: 2030, y: 326),
      CollectibleDef(x: 2440, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2890, y: 288, kind: CollectibleKind.gem),
      CollectibleDef(x: 2890, y: 246, kind: CollectibleKind.heart),
      CollectibleDef(x: 3240, y: 270),
      CollectibleDef(x: 3715, y: 356),
      CollectibleDef(x: 3980, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 4140, y: 376),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 7 (YENİ!): KARANLIK KALE ZİNDANI (4650 px — Boss Öncesi Son Sınav!)
  // Meşale Işığı Karanlığı, Sallanan Gülleler, 2 Anahtar & İskelet Şövalyeler!
  // -------------------------------------------------------------------------
  static const LevelConfig level7ShadowDungeon = LevelConfig(
    number: 7,
    title: 'Karanlık Kale Zindanı',
    subtitle: 'Bölüm 7 • Gölge Koridorları',
    challengeTag: 'Meşale Işığı, Sallanan Gülleler & 2 Anahtar',
    tipText: 'Meşale ışığında yolunu bul, sallanan güllelerden kaç ve 2 Altın Anahtarı topla!',
    biome: LevelBiome.shadowDungeon,
    worldWidth: 4650,
    spawnX: 70,
    spawnY: 365,
    goalX: 4475,
    goalY: groundY,
    accentColor: Color(0xFF6366F1),
    hasDarkness: true,
    requiredKeys: 2,
    torchPositions: [
      Offset(220, 315),
      Offset(680, 290),
      Offset(1160, 220),
      Offset(1560, 315),
      Offset(2260, 310),
      Offset(2740, 290),
      Offset(3290, 220),
      Offset(3820, 310),
      Offset(4350, 310),
    ],
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 500, h: 110, kind: PlatformKind.dungeonStone),
      PlatformDef(x: 590, y: groundY, w: 460, h: 110, kind: PlatformKind.dungeonStone),
      // Upper Vault 1 holding Key #1!
      PlatformDef(x: 1020, y: 266, w: 280, h: 28, kind: PlatformKind.dungeonStone),
      PlatformDef(x: 1140, y: groundY, w: 520, h: 110, kind: PlatformKind.dungeonStone),
      PlatformDef(
        x: 1785,
        y: 416,
        w: 155,
        h: 28,
        kind: PlatformKind.movingHorizontal,
        moveRange: 88,
        moveSpeed: 1.55,
      ),
      // Mid-Dungeon Checkpoint Hall
      PlatformDef(x: 2060, y: groundY, w: 500, h: 110, kind: PlatformKind.dungeonStone),
      PlatformDef(x: 2650, y: groundY, w: 480, h: 110, kind: PlatformKind.dungeonStone),
      // Upper Vault 2 holding Key #2!
      PlatformDef(x: 3150, y: 252, w: 285, h: 28, kind: PlatformKind.dungeonStone),
      PlatformDef(x: 3220, y: groundY, w: 520, h: 110, kind: PlatformKind.dungeonStone),
      PlatformDef(
        x: 3860,
        y: 374,
        w: 145,
        h: 28,
        kind: PlatformKind.movingVertical,
        moveRange: 64,
        moveSpeed: 1.75,
      ),
      PlatformDef(x: 4085, y: groundY, w: 565, h: 110, kind: PlatformKind.dungeonStone),
    ],
    hazards: [
      HazardDef(x: 785, y: 210, w: 36, h: 36, kind: HazardKind.pendulum, orbitRadius: 170, phaseOffset: 0.0),
      HazardDef(x: 970, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 1445, y: 210, w: 36, h: 36, kind: HazardKind.pendulum, orbitRadius: 170, phaseOffset: 1.5),
      HazardDef(x: 2875, y: 210, w: 36, h: 36, kind: HazardKind.pendulum, orbitRadius: 170, phaseOffset: 0.7),
      HazardDef(x: 3060, y: groundY - 20, w: 54, h: 20, kind: HazardKind.springPad),
      HazardDef(x: 3530, y: 210, w: 36, h: 36, kind: HazardKind.pendulum, orbitRadius: 170, phaseOffset: 2.1),
      HazardDef(x: 4235, y: groundY - 22, w: 48, h: 22, kind: HazardKind.spikes),
    ],
    enemies: [
      EnemyDef(x: 320, y: groundY - 56, minX: 210, maxX: 450, kind: EnemyKind.skeletonKnight, hp: 3),
      EnemyDef(x: 1320, y: groundY - 56, minX: 1180, maxX: 1580, kind: EnemyKind.skeletonKnight, hp: 3),
      EnemyDef(x: 2380, y: groundY - 56, minX: 2280, maxX: 2510, kind: EnemyKind.skeletonKnight, hp: 3),
      EnemyDef(x: 3390, y: groundY - 56, minX: 3250, maxX: 3660, kind: EnemyKind.skeletonKnight, hp: 3),
      EnemyDef(x: 4330, y: groundY - 56, minX: 4295, maxX: 4430, kind: EnemyKind.skeletonKnight, hp: 3),
    ],
    chests: [
      ChestDef(x: 1225, y: 266, reward: CollectibleKind.fireSwordOrb),
      ChestDef(x: 2470, y: groundY, reward: CollectibleKind.doubleJumpFeather),
      ChestDef(x: 3365, y: 252, reward: CollectibleKind.heart),
    ],
    checkpoints: [
      CheckpointDef(x: 2165, y: groundY),
    ],
    collectibles: [
      CollectibleDef(x: 240, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 720, y: 386),
      // Anahtar #1 (Üst Mahzen 1)
      CollectibleDef(x: 1120, y: 214, kind: CollectibleKind.castleKey),
      CollectibleDef(x: 1060, y: 214, kind: CollectibleKind.gem),
      CollectibleDef(x: 1410, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 1860, y: 355),
      CollectibleDef(x: 2320, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 2810, y: 386),
      // Anahtar #2 (Üst Mahzen 2)
      CollectibleDef(x: 3260, y: 198, kind: CollectibleKind.castleKey),
      CollectibleDef(x: 3195, y: 198, kind: CollectibleKind.gem),
      CollectibleDef(x: 3500, y: 396, kind: CollectibleKind.coin),
      CollectibleDef(x: 3930, y: 274),
      CollectibleDef(x: 4160, y: 396, kind: CollectibleKind.coin),
    ],
  );

  // -------------------------------------------------------------------------
  // BÖLÜM 8 (FİNAL BOSS): KALİKO KRAL'IN BÜYÜK ŞATOSU!
  // Kedi Boss SADECE burada ortaya çıkar — Prenses Yağmur'u kurtar!
  // -------------------------------------------------------------------------
  static const LevelConfig level8BossCastle = LevelConfig(
    number: 8,
    title: 'Kaliko Kral\'ın Şatosu',
    subtitle: 'FİNAL BÖLÜMÜ • Büyük Taht Salonu',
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
    torchPositions: [
      Offset(54, 210),
      Offset(304, 210),
      Offset(574, 210),
      Offset(912, 210),
    ],
    platforms: [
      PlatformDef(x: 0, y: groundY, w: 960, h: 110, kind: PlatformKind.stoneCastle),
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
      CollectibleDef(x: 552, y: 240, kind: CollectibleKind.doubleJumpFeather),
    ],
  );
}
