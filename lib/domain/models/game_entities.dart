import 'package:material_ui/material_ui.dart';

import 'level_config.dart';

enum GamePhase {
  bossIntro,
  playing,
  paused,
  bossDefeatCutscene,
  levelComplete,
  gameOver,
  princessRescued,
}

/// Hız İksiri etkisindeyken Şövalye Yağız'ın arkasında bıraktığı ışık gölgesi.
class AfterimageGhost {
  AfterimageGhost({
    required this.x,
    required this.y,
    required this.facingRight,
    required this.color,
    this.life = 0.24,
  }) : maxLife = life;

  final double x;
  final double y;
  final bool facingRight;
  final Color color;
  double life;
  final double maxLife;
}

class PlayerState {
  PlayerState({
    required this.x,
    required this.y,
    this.maxHp = 5,
  })  : hp = maxHp,
        safeX = x,
        safeY = y;

  static const double width = 46;
  static const double height = 66;

  double x;
  double y;
  double vx = 0;
  double vy = 0;
  double safeX;
  double safeY;

  int hp;
  final int maxHp;

  bool facingRight = true;
  bool onGround = false;
  bool onIce = false;
  bool inQuicksand = false;

  double coyoteTimer = 0;
  double jumpBufferTimer = 0;
  int airJumpsLeft = 0;

  double attackTimer = 0;
  double attackCooldown = 0;
  int attackSerial = 0;

  bool shieldHeld = false;
  double shieldEnergy = 1.0; // 0..1
  double shieldFlashTimer = 0;

  // Süreli Güçlendirmeler (Power-Up Timers!)
  double speedBoostTimer = 0;
  double doubleJumpTimer = 0;
  double fireSwordTimer = 0;
  double portalCooldown = 0;

  double invulnTimer = 0;
  double runAnimTime = 0;
  double squashX = 1.0;
  double squashY = 1.0;

  final List<AfterimageGhost> afterimages = [];

  Rect get rect => Rect.fromLTWH(x, y, width, height);

  Rect? get swordHitbox {
    if (attackTimer <= 0.04) return null;
    final reach = hasFireSword ? 86.0 : 74.0;
    final sx = facingRight ? x + width - 6 : x - reach + 6;
    return Rect.fromLTWH(sx, y - 4, reach, height + 8);
  }

  bool get isShieldActive => shieldHeld && shieldEnergy > 0.08;
  bool get hasSpeedBoost => speedBoostTimer > 0;
  bool get hasDoubleJump => doubleJumpTimer > 0;
  bool get hasFireSword => fireSwordTimer > 0;
}

class PlatformRuntime {
  PlatformRuntime(this.def)
      : x = def.x,
        y = def.y;

  final PlatformDef def;
  double x;
  double y;
  double dx = 0;
  double dy = 0;

  // Kırılan buz blokları için (Bölüm 2)
  bool triggered = false;
  double crumbleTimer = 0;
  bool broken = false;
  double respawnTimer = 0;

  // Esnek mantar platformu görsel sıkışma animasyonu (Bölüm 5)
  double bounceAnim = 0;

  Rect get rect => Rect.fromLTWH(x, y, def.w, def.h);
}

class HazardRuntime {
  HazardRuntime(this.def)
      : x = def.x,
        y = def.y;

  final HazardDef def;
  double x;
  double y;
  double vy = 0;

  // Düşen sarkıt durumu
  bool icicleShaking = false;
  bool icicleFalling = false;
  double icicleTimer = 0;

  // Yay zıplama görseli
  double springAnim = 0;

  // Periyodik tehlikeler (lav gayzeri, elektrik kapısı, kaya üretici)
  bool active = false;
  bool warning = false;
  double activeHeight = 0;
  double spawnTimer = 0;

  // Ateş çemberi & sallanan gülle açısı
  double angle = 0;
}

class EnemyRuntime {
  EnemyRuntime(this.def)
      : x = def.x,
        y = def.y,
        hp = def.hp,
        maxHp = def.hp;

  final EnemyDef def;
  double x;
  double y;
  double vx = 85;
  double vy = 0;
  int hp;
  final int maxHp;
  bool alive = true;
  bool facingRight = true;
  double animTime = 0;
  double hurtFlash = 0;
  double shootCooldown = 1.6;
  double hopCooldown = 1.4;
  int lastHitAttackSerial = -1;

  double get w => switch (def.kind) {
        EnemyKind.stormBat => 48,
        EnemyKind.skeletonKnight => 50,
        _ => 46,
      };

  double get h => switch (def.kind) {
        EnemyKind.stormBat => 42,
        EnemyKind.skeletonKnight => 56,
        _ => 48,
      };

  Rect get rect => Rect.fromLTWH(x, y, w, h);
}

class CollectibleRuntime {
  CollectibleRuntime(this.def);

  final CollectibleDef def;
  bool collected = false;
  double bobPhase = 0;

  Rect get rect => Rect.fromLTWH(def.x - 18, def.y - 18, 36, 36);
}

class ChestRuntime {
  ChestRuntime(this.def);

  final ChestDef def;
  bool opened = false;
  double openAnim = 0; // 0..1 kapak açılma animasyonu

  Rect get rect => Rect.fromLTWH(def.x - 24, def.y - 40, 48, 40);
}

class CheckpointRuntime {
  CheckpointRuntime(this.def);

  final CheckpointDef def;
  bool activated = false;
  double raiseAnim = 0; // 0..1 bayrak yükselme animasyonu

  Rect get rect => Rect.fromLTWH(def.x - 22, def.y - 84, 44, 84);
}

enum ProjectileKind {
  snowball,
  fireball,
  yarnBall,
  fishBone,
  shockwave,
  arrow, // Bölüm 6: Kum mumyası oku (kalkanla geri yansıtılabilir!)
  boulder, // Bölüm 6: Yuvarlanan dev taş kaya
  swordWave, // Ateş Kılıcı güçlendirmesiyle Şövalye Yağız'ın attığı enerji dalgası!
}

class ProjectileState {
  ProjectileState({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.kind,
    this.fromPlayer = false,
    this.bounces = false,
    this.life = 5.0,
  });

  double x;
  double y;
  double vx;
  double vy;
  double radius;
  ProjectileKind kind;
  bool fromPlayer;
  bool bounces;
  double life;
  double spin = 0;

  Rect get rect =>
      Rect.fromCircle(center: Offset(x, y), radius: radius);
}

enum BossAction {
  idle,
  rollYarn,
  catHop,
  fishBoomerang,
  megaPounceWindup,
  megaPounceAir,
  purrGust,
  exhausted,
  minimallyDefeated,
}

/// Final Boss: Fotoğraftaki sevimli Kaliko Kedi Kraliyet Tacı ve Peleriniyle!
/// Sadece en son (Final) bölümde ortaya çıkar.
class CalicoBossState {
  CalicoBossState({
    required this.x,
    required this.y,
    this.maxHp = 15,
  }) : hp = maxHp;

  static const double width = 112;
  static const double height = 132;

  double x;
  double y;
  double vx = 0;
  double vy = 0;
  int hp;
  final int maxHp;
  bool facingRight = false;

  BossAction action = BossAction.idle;
  double actionTimer = 1.2;
  double targetX = 640;
  double hurtFlash = 0;
  double animTime = 0;
  int lastHitAttackSerial = -1;
  int attackCycleIndex = 0;
  bool pounceShockwaveFired = false;

  double defeatTime = 0;
  String? speechBubble;
  double speechTimer = 0;

  int get phase {
    if (hp <= 0) return 0;
    if (hp > (maxHp * 0.66).ceil()) return 1;
    if (hp > (maxHp * 0.33).ceil()) return 2;
    return 3;
  }

  bool get isDefeated => hp <= 0 || action == BossAction.minimallyDefeated;

  Rect get rect => Rect.fromLTWH(x + 12, y + 14, width - 24, height - 16);
}

class PrincessState {
  PrincessState({required this.x, required this.y});

  double x;
  double y;
  bool cageBroken = false;
  bool reunited = false;
  double animTime = 0;
  String cheerText = 'Yağız! Beni kurtar!';
  double cheerTimer = 3.2;
}

class Particle {
  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.life,
    this.gravity = 380,
    this.isHeart = false,
    this.isStar = false,
  }) : maxLife = life;

  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  double life;
  final double maxLife;
  double gravity;
  bool isHeart;
  bool isStar;
}

class FloatingText {
  FloatingText({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
    this.life = 1.1,
  }) : maxLife = life;

  double x;
  double y;
  final String text;
  final Color color;
  double life;
  final double maxLife;
}
