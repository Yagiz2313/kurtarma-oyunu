import 'package:material_ui/material_ui.dart';

/// Visual and mechanical theme for each distinct chapter.
/// Remember: The Calico Cat Boss ONLY appears in the final `bossCastle` chapter!
enum LevelBiome {
  meadow, // Bölüm 1: Yeşil Kale Köprüsü
  ice, // Bölüm 2: Kaygan Buzul Vadisi
  lava, // Bölüm 3: Alevli Lav Mağarası
  storm, // Bölüm 4: Fırtına Kulesi
  mushroomForest, // Bölüm 5: Büyülü Mantar Ormanı
  desertPyramid, // Bölüm 6: Kum Fırtınası Piramidi
  shadowDungeon, // Bölüm 7: Karanlık Kale Zindanı
  bossCastle, // Bölüm 8 (Final): Kaliko Kral'ın Büyük Şatosu
}

enum PlatformKind {
  solid,
  movingHorizontal,
  movingVertical,
  ice,
  crumblingIce,
  stoneCastle,
  mushroomBounce, // Esnek dev mantar — basınca yükseğe fırlatır!
  quicksand, // Batan kum — içine yavaşça çekilirsin, zıplayarak kurtul!
  dungeonStone, // Koyu zindan taşı
}

enum HazardKind {
  spikes,
  springPad,
  fallingIcicle,
  lavaGeyser,
  fireSpinner,
  electricGate,
  poisonMist, // Bölüm 5: Alçak zehirli mor sis bulutu
  portal, // Bölüm 5: Sihirli ışınlanma portalı (targetX, targetY'ye ışınlar)
  rollingBoulder, // Bölüm 6: Periyodik yuvarlanan taş kaya üretici
  pendulum, // Bölüm 7: Zincirde sallanan dikenli gülle
}

enum EnemyKind {
  goblin, // Bölüm 1: Neşeli yeşil goblin muhafız
  snowSlime, // Bölüm 2: Kartopu atan buz slime'ı
  fireImp, // Bölüm 3: Kalkanla yansıtılabilen ateş topu atan cin
  stormBat, // Bölüm 4: Uçan fırtına yarasası
  mushroomKnight, // Bölüm 5: Zıplayarak yaklaşan mantar şövalye
  desertArcher, // Bölüm 6: Kalkanla yansıtılabilen ok atan kum mumyası
  skeletonKnight, // Bölüm 7: Hızlı ve dayanıklı zırhlı iskelet şövalye
}

enum CollectibleKind {
  star, // Altın Yıldız (Taç kazanımı için)
  coin, // Altın Sikke (Harita boyunca bol ödül)
  gem, // Kraliyet Yakutu (+5 sikke değerinde gizli ödül)
  heart, // Şifa Kalbi (+1 Can)
  speedElixir, // Mavi Hız İksiri (7 sn süper koşu + mavi iz)
  doubleJumpFeather, // Altın Zıplama Tüyü (12 sn havada çift zıplama!)
  fireSwordOrb, // Ateş Kılıcı Küresi (9 sn kılıçla enerji dalgası fırlatır!)
  castleKey, // Altın Şato Anahtarı (Kilitli kapılar için)
}

class PlatformDef {
  const PlatformDef({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.kind = PlatformKind.solid,
    this.moveRange = 0,
    this.moveSpeed = 1.6,
    this.phaseOffset = 0,
  });

  final double x;
  final double y;
  final double w;
  final double h;
  final PlatformKind kind;
  final double moveRange;
  final double moveSpeed;
  final double phaseOffset;
}

class HazardDef {
  const HazardDef({
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.kind,
    this.period = 2.8,
    this.phaseOffset = 0,
    this.orbitRadius = 64,
    this.targetX = 0,
    this.targetY = 0,
    this.direction = -1,
  });

  final double x;
  final double y;
  final double w;
  final double h;
  final HazardKind kind;
  final double period;
  final double phaseOffset;
  final double orbitRadius;
  final double targetX; // Portal hedef X koordinatı
  final double targetY; // Portal hedef Y koordinatı
  final double direction; // Yuvarlanan kaya yönü (-1 sol, +1 sağ)
}

class EnemyDef {
  const EnemyDef({
    required this.x,
    required this.y,
    required this.minX,
    required this.maxX,
    required this.kind,
    this.hp = 2,
  });

  final double x;
  final double y;
  final double minX;
  final double maxX;
  final EnemyKind kind;
  final int hp;
}

class CollectibleDef {
  const CollectibleDef({
    required this.x,
    required this.y,
    this.kind = CollectibleKind.star,
  });

  final double x;
  final double y;
  final CollectibleKind kind;
}

/// Clash Royale tarzı kılıçla açılan Hazine Sandığı!
class ChestDef {
  const ChestDef({
    required this.x,
    required this.y,
    this.reward = CollectibleKind.speedElixir,
  });

  final double x;
  final double y;
  final CollectibleKind reward;
}

/// Uzun haritaların ortasına konulan Ay-Yıldız Kontrol Bayrağı.
class CheckpointDef {
  const CheckpointDef({
    required this.x,
    required this.y,
  });

  final double x;
  final double y;
}

class LevelConfig {
  const LevelConfig({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.challengeTag,
    required this.tipText,
    required this.biome,
    required this.worldWidth,
    required this.spawnX,
    required this.spawnY,
    required this.goalX,
    required this.goalY,
    required this.accentColor,
    required this.platforms,
    required this.hazards,
    required this.enemies,
    required this.collectibles,
    this.chests = const [],
    this.checkpoints = const [],
    this.torchPositions = const [],
    this.hasWind = false,
    this.hasDarkness = false,
    bool requiresKey = false,
    int? requiredKeys,
    this.isBossLevel = false,
  }) : requiredKeys = requiredKeys ?? (requiresKey ? 1 : 0);

  final int number;
  final String title;
  final String subtitle;
  final String challengeTag;
  final String tipText;
  final LevelBiome biome;
  final double worldWidth;
  final double spawnX;
  final double spawnY;
  final double goalX;
  final double goalY;
  final Color accentColor;
  final List<PlatformDef> platforms;
  final List<HazardDef> hazards;
  final List<EnemyDef> enemies;
  final List<CollectibleDef> collectibles;
  final List<ChestDef> chests;
  final List<CheckpointDef> checkpoints;
  final List<Offset> torchPositions;
  final bool hasWind;
  final bool hasDarkness;
  final int requiredKeys;
  final bool isBossLevel;

  bool get requiresKey => requiredKeys > 0;
}
