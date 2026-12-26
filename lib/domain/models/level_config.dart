import 'package:material_ui/material_ui.dart';

/// Visual and mechanical theme for each of the 5 distinct levels.
enum LevelBiome {
  meadow, // Level 1: Yeşil Kale Köprüsü (Moving platforms & bouncy springs)
  ice, // Level 2: Kaygan Buzul Vadisi (Slippery ice, crumbling blocks, icicles)
  lava, // Level 3: Alevli Lav Mağarası (Lava geysers, fire spinners, shield deflect)
  storm, // Level 4: Fırtına Kulesi (Wind gusts, zap gates, castle key hunt)
  bossCastle, // Level 5: Kaliko Kral'ın Şatosu (FINAL BOSS Calico Cat & Princess Yağmur!)
}

enum PlatformKind {
  solid,
  movingHorizontal,
  movingVertical,
  ice,
  crumblingIce,
  stoneCastle,
}

enum HazardKind {
  spikes,
  springPad,
  fallingIcicle,
  lavaGeyser,
  fireSpinner,
  electricGate,
}

enum EnemyKind {
  goblin, // Level 1 cheeky cartoon goblin
  snowSlime, // Level 2 icy slime that throws snowballs
  fireImp, // Level 3 fire archer whose fireballs can be deflected by shield!
  stormBat, // Level 4 flying sky bat guarding the golden key
}

enum CollectibleKind {
  star,
  heart,
  castleKey,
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
  });

  final double x;
  final double y;
  final double w;
  final double h;
  final HazardKind kind;
  final double period;
  final double phaseOffset;
  final double orbitRadius;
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
    this.hasWind = false,
    this.requiresKey = false,
    this.isBossLevel = false,
  });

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
  final bool hasWind;
  final bool requiresKey;
  final bool isBossLevel;
}
