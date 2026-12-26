import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/audio_service.dart';
import '../../../../domain/levels/level_blueprints.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/level_config.dart';

/// Core 60fps arcade platformer & boss-fight simulation engine.
class GameEngine extends ChangeNotifier {
  GameEngine({
    required LevelConfig initialLevel,
    AudioService? audio,
  })  : _audio = audio ?? AudioService.instance,
        level = initialLevel {
    _loadLevel(initialLevel);
  }

  static const double gravity = 1480.0;
  static const double runSpeed = 290.0;
  static const double jumpVelocity = -645.0;
  static const double springVelocity = -910.0;

  final AudioService _audio;
  final Random _rng = Random(2026);

  late LevelConfig level;
  late PlayerState player;
  late List<PlatformRuntime> platforms;
  late List<HazardRuntime> hazards;
  late List<EnemyRuntime> enemies;
  late List<CollectibleRuntime> collectibles;

  final List<ProjectileState> projectiles = [];
  final List<Particle> particles = [];
  final List<FloatingText> floatingTexts = [];

  CalicoBossState? boss;
  PrincessState? princess;

  GamePhase phase = GamePhase.playing;
  double worldTime = 0;
  double cameraX = 0;
  double shakeTimer = 0;
  double shakeIntensity = 0;
  double bossIntroTimer = 0;
  double victoryCutsceneTimer = 0;

  // Input flags
  bool moveLeft = false;
  bool moveRight = false;

  // Progress counters for current level
  int starsCollected = 0;
  int totalStars = 0;
  bool hasCastleKey = false;
  bool bossHealSpawned = false;

  // Level 4 storm wind & Level 5 boss purr gust
  double windForce = 0; // px/s² horizontal push
  double windWarning = 0; // -1..1 direction when telegraphing
  double _windCycleTimer = 0;
  double _windDir = -1;

  int get earnedCrowns {
    if (phase != GamePhase.levelComplete &&
        phase != GamePhase.princessRescued) {
      return 0;
    }
    int crowns = 1;
    if (player.hp >= 3) crowns++;
    if (totalStars == 0 || starsCollected >= (totalStars * 0.6).ceil()) {
      crowns++;
    }
    return crowns.clamp(1, 3);
  }

  void loadLevel(LevelConfig config) {
    _loadLevel(config);
    notifyListeners();
  }

  void restartLevel() {
    _loadLevel(level);
    notifyListeners();
  }

  void _loadLevel(LevelConfig config) {
    level = config;
    player = PlayerState(x: config.spawnX, y: config.spawnY);
    platforms = config.platforms.map(PlatformRuntime.new).toList();
    hazards = config.hazards.map(HazardRuntime.new).toList();
    enemies = config.enemies.map(EnemyRuntime.new).toList();
    collectibles = [
      for (int i = 0; i < config.collectibles.length; i++)
        CollectibleRuntime(config.collectibles[i])..bobPhase = i * 0.7,
    ];

    projectiles.clear();
    particles.clear();
    floatingTexts.clear();

    starsCollected = 0;
    totalStars = config.collectibles
        .where((c) => c.kind == CollectibleKind.star)
        .length;
    hasCastleKey = !config.requiresKey;
    bossHealSpawned = false;

    worldTime = 0;
    cameraX = 0;
    shakeTimer = 0;
    shakeIntensity = 0;
    windForce = 0;
    windWarning = 0;
    _windCycleTimer = 0;
    _windDir = -1;
    moveLeft = false;
    moveRight = false;

    if (config.isBossLevel) {
      boss = CalicoBossState(
        x: 700,
        y: LevelBlueprints.groundY - CalicoBossState.height,
        maxHp: 12,
      );
      princess = PrincessState(x: 792, y: 194);
      phase = GamePhase.bossIntro;
      bossIntroTimer = 2.3;
      _audio.playSfx('meow');
    } else {
      boss = null;
      princess = null;
      phase = GamePhase.playing;
      bossIntroTimer = 0;
    }
    victoryCutsceneTimer = 0;
  }

  // --- Controls ---

  void setMoveLeft(bool pressed) {
    moveLeft = pressed;
  }

  void setMoveRight(bool pressed) {
    moveRight = pressed;
  }

  void triggerJump() {
    if (phase == GamePhase.bossIntro) {
      bossIntroTimer = 0;
      phase = GamePhase.playing;
      return;
    }
    if (phase != GamePhase.playing) return;
    player.jumpBufferTimer = 0.14;
  }

  void triggerAttack() {
    if (phase == GamePhase.bossIntro) {
      bossIntroTimer = 0;
      phase = GamePhase.playing;
      return;
    }
    if (phase != GamePhase.playing) return;
    if (player.attackCooldown > 0) return;

    player.attackTimer = 0.25;
    player.attackCooldown = 0.31;
    player.attackSerial++;
    player.squashX = 1.18;
    player.squashY = 0.88;
    _audio.playSfx('slash');

    // Sparkle trail from sword
    final dir = player.facingRight ? 1.0 : -1.0;
    for (int i = 0; i < 6; i++) {
      particles.add(Particle(
        x: player.x + PlayerState.width * 0.5 + dir * (28 + _rng.nextDouble() * 34),
        y: player.y + 18 + _rng.nextDouble() * 32,
        vx: dir * (70 + _rng.nextDouble() * 110),
        vy: -50 + _rng.nextDouble() * 90,
        size: 4 + _rng.nextDouble() * 4,
        color: i.isEven ? const Color(0xFFFFD54F) : Colors.white,
        life: 0.26,
        gravity: 80,
        isStar: i == 0,
      ));
    }
  }

  void setShield(bool held) {
    if (phase != GamePhase.playing) {
      player.shieldHeld = false;
      return;
    }
    if (held && !player.shieldHeld && player.shieldEnergy > 0.15) {
      _audio.playSfx('shield');
    }
    player.shieldHeld = held;
  }

  void togglePause() {
    if (phase == GamePhase.playing) {
      phase = GamePhase.paused;
      moveLeft = false;
      moveRight = false;
      player.shieldHeld = false;
      notifyListeners();
    } else if (phase == GamePhase.paused) {
      phase = GamePhase.playing;
      notifyListeners();
    }
  }

  // --- Main Fixed-Step Update ---

  void step(double rawDt) {
    final dt = rawDt.clamp(0.0, 0.04);
    worldTime += dt;

    if (shakeTimer > 0) {
      shakeTimer = max(0, shakeTimer - dt);
    }

    if (phase == GamePhase.paused ||
        phase == GamePhase.levelComplete ||
        phase == GamePhase.gameOver ||
        phase == GamePhase.princessRescued) {
      _updateParticles(dt);
      notifyListeners();
      return;
    }

    if (phase == GamePhase.bossIntro) {
      bossIntroTimer -= dt;
      boss?.animTime += dt;
      princess?.animTime += dt;
      if (bossIntroTimer <= 0) {
        phase = GamePhase.playing;
        boss?.speechBubble = 'Miyav! Prenses benim!';
        boss?.speechTimer = 2.4;
      }
      notifyListeners();
      return;
    }

    if (phase == GamePhase.bossDefeatCutscene) {
      _updateBossDefeatCutscene(dt);
      _updateParticles(dt);
      _updateFloatingTexts(dt);
      notifyListeners();
      return;
    }

    // Active Gameplay Simulation
    _updateWind(dt);
    _updatePlatforms(dt);
    _updatePlayer(dt);
    _updateHazards(dt);
    _updateEnemies(dt);
    _updateBoss(dt);
    _updateProjectiles(dt);
    _updateCollectibles(dt);
    _updatePrincess(dt);
    _checkGoal();
    _updateCamera(dt);
    _updateParticles(dt);
    _updateFloatingTexts(dt);

    notifyListeners();
  }

  void _updateWind(double dt) {
    if (!level.hasWind) {
      // In Level 5, Boss Purr Gust controls windForce directly
      if (boss == null || boss!.action != BossAction.purrGust) {
        windForce = 0;
        windWarning = 0;
      }
      return;
    }

    _windCycleTimer += dt;
    const calmDur = 3.2;
    const warnDur = 1.1;
    const gustDur = 2.8;
    const cycle = calmDur + warnDur + gustDur;

    final t = _windCycleTimer % cycle;
    final cycleIdx = (_windCycleTimer / cycle).floor();
    _windDir = cycleIdx.isEven ? -1.0 : 1.0;

    if (t < calmDur) {
      windForce = 0;
      windWarning = 0;
    } else if (t < calmDur + warnDur) {
      windForce = 0;
      windWarning = _windDir;
    } else {
      windWarning = _windDir;
      windForce = _windDir * 440.0;
      if (_rng.nextDouble() < 0.45) {
        particles.add(Particle(
          x: cameraX + (_windDir < 0 ? LevelBlueprints.viewportWidth + 10 : -10),
          y: 70 + _rng.nextDouble() * 360,
          vx: _windDir * (480 + _rng.nextDouble() * 180),
          vy: -20 + _rng.nextDouble() * 40,
          size: 5,
          color: const Color(0xFFDDD6FE),
          life: 1.5,
          gravity: 0,
        ));
      }
    }
  }

  void _updatePlatforms(double dt) {
    for (final p in platforms) {
      final prevX = p.x;
      final prevY = p.y;

      switch (p.def.kind) {
        case PlatformKind.movingHorizontal:
          p.x = p.def.x +
              sin(worldTime * p.def.moveSpeed + p.def.phaseOffset) *
                  p.def.moveRange;
          break;
        case PlatformKind.movingVertical:
          p.y = p.def.y +
              sin(worldTime * p.def.moveSpeed + p.def.phaseOffset) *
                  p.def.moveRange;
          break;
        case PlatformKind.crumblingIce:
          if (p.broken) {
            p.respawnTimer -= dt;
            if (p.respawnTimer <= 0) {
              p.broken = false;
              p.triggered = false;
              p.crumbleTimer = 0;
            }
          } else if (p.triggered) {
            p.crumbleTimer -= dt;
            if (p.crumbleTimer <= 0) {
              p.broken = true;
              p.respawnTimer = 2.8;
              _spawnBurst(
                p.x + p.def.w / 2,
                p.y + 10,
                const Color(0xFFBAE6FD),
                10,
              );
            }
          }
          break;
        case PlatformKind.solid:
        case PlatformKind.ice:
        case PlatformKind.stoneCastle:
          break;
      }

      p.dx = p.x - prevX;
      p.dy = p.y - prevY;
    }
  }

  void _updatePlayer(double dt) {
    // Timers
    if (player.attackTimer > 0) player.attackTimer = max(0, player.attackTimer - dt);
    if (player.attackCooldown > 0) player.attackCooldown = max(0, player.attackCooldown - dt);
    if (player.invulnTimer > 0) player.invulnTimer = max(0, player.invulnTimer - dt);
    if (player.shieldFlashTimer > 0) player.shieldFlashTimer = max(0, player.shieldFlashTimer - dt);
    if (player.jumpBufferTimer > 0) player.jumpBufferTimer = max(0, player.jumpBufferTimer - dt);

    // Relax squash & stretch smoothly back to 1.0
    player.squashX += (1.0 - player.squashX) * min(1.0, dt * 14);
    player.squashY += (1.0 - player.squashY) * min(1.0, dt * 14);

    // Shield energy drain / recharge
    if (player.shieldHeld && player.shieldEnergy > 0.08) {
      player.shieldEnergy = max(0.0, player.shieldEnergy - dt * 0.45);
      if (player.shieldEnergy <= 0.08) {
        player.shieldHeld = false;
      }
    } else {
      player.shieldEnergy = min(1.0, player.shieldEnergy + dt * 0.36);
    }

    // Horizontal input
    double inputDir = 0;
    if (moveLeft) inputDir -= 1;
    if (moveRight) inputDir += 1;

    if (inputDir > 0) player.facingRight = true;
    if (inputDir < 0) player.facingRight = false;

    final maxSpd = player.isShieldActive ? runSpeed * 0.48 : runSpeed;
    final targetVx = inputDir * maxSpd;

    if (player.onIce && player.onGround) {
      // Authentic slippery ice physics for Level 2!
      final accel = inputDir != 0 ? 7.0 : 2.3;
      player.vx += (targetVx - player.vx) * min(1.0, dt * accel);
      if (player.vx.abs() > 80 && _rng.nextDouble() < 0.25) {
        particles.add(Particle(
          x: player.x + PlayerState.width / 2,
          y: player.y + PlayerState.height - 2,
          vx: -player.vx * 0.2,
          vy: -20 - _rng.nextDouble() * 35,
          size: 4,
          color: const Color(0xFFE0F2FE),
          life: 0.35,
          gravity: 140,
        ));
      }
    } else {
      final accel = player.onGround ? 18.0 : 11.0;
      player.vx += (targetVx - player.vx) * min(1.0, dt * accel);
    }

    // Wind / Purr Gust push (Ay-Yıldız Shield braces Yağız firmly!)
    if (windForce != 0 && !player.isShieldActive) {
      player.vx += windForce * dt;
      player.vx = player.vx.clamp(-420.0, 420.0);
    }

    // Coyote time
    if (player.onGround) {
      player.coyoteTimer = 0.13;
    } else if (player.coyoteTimer > 0) {
      player.coyoteTimer = max(0, player.coyoteTimer - dt);
    }

    // Execute buffered jump
    if (player.jumpBufferTimer > 0 && player.coyoteTimer > 0) {
      player.vy = jumpVelocity;
      player.onGround = false;
      player.coyoteTimer = 0;
      player.jumpBufferTimer = 0;
      player.squashX = 0.84;
      player.squashY = 1.2;
      _audio.playSfx('jump');
      _spawnBurst(
        player.x + PlayerState.width / 2,
        player.y + PlayerState.height,
        Colors.white70,
        5,
      );
    }

    // Gravity
    player.vy = min(840.0, player.vy + gravity * dt);

    // Move X & clamp to world bounds
    player.x += player.vx * dt;
    player.x = player.x.clamp(4.0, level.worldWidth - PlayerState.width - 4.0);

    // Move Y & resolve solid platforms
    final prevBottom = player.y + PlayerState.height;
    player.y += player.vy * dt;

    final wasOnGround = player.onGround;
    player.onGround = false;
    player.onIce = false;

    for (final p in platforms) {
      if (p.broken) continue;
      final r = p.rect;
      final overlapsX =
          player.x + PlayerState.width - 6 > r.left && player.x + 6 < r.right;
      if (!overlapsX) continue;

      final newBottom = player.y + PlayerState.height;
      // Landing on top of platform
      if (player.vy >= 0 &&
          prevBottom <= r.top + 14 + max(0.0, p.dy) &&
          newBottom >= r.top) {
        player.y = r.top - PlayerState.height;
        player.vy = 0;
        player.onGround = true;

        // Carry along moving platform
        player.x = (player.x + p.dx)
            .clamp(4.0, level.worldWidth - PlayerState.width - 4.0);

        if (p.def.kind == PlatformKind.ice ||
            p.def.kind == PlatformKind.crumblingIce) {
          player.onIce = true;
        }
        if (p.def.kind == PlatformKind.crumblingIce && !p.triggered) {
          p.triggered = true;
          p.crumbleTimer = 0.78;
        }
        // Save safe checkpoint only on non-crumbling solid platforms
        if (p.def.kind != PlatformKind.crumblingIce &&
            p.def.kind != PlatformKind.movingHorizontal &&
            p.def.kind != PlatformKind.movingVertical &&
            p.def.w >= 140) {
          player.safeX = player.x.clamp(r.left + 12, r.right - PlayerState.width - 12);
          player.safeY = r.top - PlayerState.height - 4;
        }
        if (!wasOnGround) {
          player.squashX = 1.15;
          player.squashY = 0.86;
        }
      }
    }

    if (player.onGround && player.vx.abs() > 25) {
      player.runAnimTime += dt * (player.vx.abs() / 160);
    }

    // Pitfall safety respawn
    if (player.y > LevelBlueprints.viewportHeight + 60) {
      _damagePlayer(1, fromPit: true);
    }
  }

  void _updateHazards(double dt) {
    final pRect = player.rect;

    for (final h in hazards) {
      if (h.springAnim > 0) h.springAnim = max(0, h.springAnim - dt * 4);

      switch (h.def.kind) {
        case HazardKind.springPad:
          final r = Rect.fromLTWH(h.x, h.y - 6, h.def.w, h.def.h + 8);
          if (pRect.overlaps(r) && player.vy >= -40) {
            player.vy = springVelocity;
            player.onGround = false;
            player.squashX = 0.78;
            player.squashY = 1.28;
            h.springAnim = 1.0;
            _audio.playSfx('spring');
            _spawnBurst(h.x + h.def.w / 2, h.y, const Color(0xFFFFD54F), 10);
          }
          break;

        case HazardKind.spikes:
          final r = Rect.fromLTWH(h.x + 6, h.y + 4, h.def.w - 12, h.def.h - 4);
          if (pRect.overlaps(r)) {
            _damagePlayer(1);
          }
          break;

        case HazardKind.fallingIcicle:
          if (!h.icicleFalling && !h.icicleShaking) {
            final dist = (player.x - h.x).abs();
            if (dist < 115 && player.y > h.y) {
              h.icicleShaking = true;
              h.icicleTimer = 0.42;
            }
          } else if (h.icicleShaking) {
            h.icicleTimer -= dt;
            if (h.icicleTimer <= 0) {
              h.icicleShaking = false;
              h.icicleFalling = true;
              h.vy = 90;
            }
          } else if (h.icicleFalling) {
            h.vy = min(640, h.vy + 1100 * dt);
            h.y += h.vy * dt;
            final r = Rect.fromLTWH(h.x + 5, h.y + 6, h.def.w - 10, h.def.h - 10);
            if (pRect.overlaps(r)) {
              if (player.isShieldActive) {
                player.shieldFlashTimer = 0.25;
                _audio.playSfx('shield');
                _spawnBurst(h.x + 16, h.y + 24, const Color(0xFFBAE6FD), 10);
                _resetIcicle(h);
              } else {
                _damagePlayer(1);
                _resetIcicle(h);
              }
            } else if (h.y > LevelBlueprints.groundY - 26) {
              _spawnBurst(h.x + 16, LevelBlueprints.groundY - 6, const Color(0xFFBAE6FD), 8);
              _resetIcicle(h);
            }
          }
          break;

        case HazardKind.lavaGeyser:
          final t = (worldTime + h.def.phaseOffset) % h.def.period;
          final ratio = t / h.def.period;
          if (ratio < 0.45) {
            h.warning = false;
            h.active = false;
            h.activeHeight = 0;
          } else if (ratio < 0.65) {
            h.warning = true;
            h.active = false;
            h.activeHeight = 16;
          } else {
            h.warning = false;
            h.active = true;
            final eruptPhase = (ratio - 0.65) / 0.35;
            h.activeHeight = sin(eruptPhase * pi) * h.def.h;
            if (h.activeHeight > 22) {
              final r = Rect.fromLTWH(
                h.x + 8,
                h.y - h.activeHeight,
                h.def.w - 16,
                h.activeHeight,
              );
              if (pRect.overlaps(r)) {
                _damagePlayer(1);
              }
            }
          }
          break;

        case HazardKind.fireSpinner:
          h.angle = worldTime * 2.15 + h.def.phaseOffset;
          // 2 opposite fire orbs orbiting the hub
          for (final offset in [0.0, pi]) {
            final ox = h.x + cos(h.angle + offset) * h.def.orbitRadius;
            final oy = h.y + sin(h.angle + offset) * h.def.orbitRadius;
            final orbRect = Rect.fromCircle(center: Offset(ox, oy), radius: 13);
            if (pRect.overlaps(orbRect)) {
              if (player.isShieldActive) {
                player.shieldFlashTimer = 0.2;
              } else {
                _damagePlayer(1);
              }
            }
          }
          break;

        case HazardKind.electricGate:
          final t = (worldTime + h.def.phaseOffset) % h.def.period;
          final ratio = t / h.def.period;
          h.active = ratio > 0.52;
          h.warning = ratio > 0.36 && ratio <= 0.52;
          if (h.active) {
            final r = Rect.fromLTWH(h.x + 3, h.y + 4, h.def.w - 6, h.def.h - 8);
            if (pRect.overlaps(r)) {
              _damagePlayer(1);
            }
          }
          break;
      }
    }
  }

  void _resetIcicle(HazardRuntime h) {
    h.y = h.def.y;
    h.vy = 0;
    h.icicleFalling = false;
    h.icicleShaking = false;
  }

  void _updateEnemies(double dt) {
    final sword = player.swordHitbox;
    final pRect = player.rect;

    for (final e in enemies) {
      if (!e.alive) continue;
      e.animTime += dt;
      if (e.hurtFlash > 0) e.hurtFlash = max(0, e.hurtFlash - dt);

      // Patrol movement
      final speed = switch (e.def.kind) {
        EnemyKind.goblin => 92.0,
        EnemyKind.snowSlime => 58.0,
        EnemyKind.fireImp => 48.0,
        EnemyKind.stormBat => 115.0,
      };

      e.x += (e.facingRight ? speed : -speed) * dt;
      if (e.x <= e.def.minX) {
        e.x = e.def.minX;
        e.facingRight = true;
      } else if (e.x >= e.def.maxX) {
        e.x = e.def.maxX;
        e.facingRight = false;
      }

      if (e.def.kind == EnemyKind.stormBat) {
        e.y = e.def.y + sin(e.animTime * 3.8) * 26;
      }

      // Ranged enemies (Snow Slime in Level 2 & Fire Imp in Level 3)
      if (e.def.kind == EnemyKind.snowSlime || e.def.kind == EnemyKind.fireImp) {
        e.shootCooldown -= dt;
        final distToPlayer = (player.x - e.x).abs();
        if (e.shootCooldown <= 0 && distToPlayer < 430) {
          e.shootCooldown = e.def.kind == EnemyKind.fireImp ? 2.3 : 2.7;
          final dir = player.x >= e.x ? 1.0 : -1.0;
          e.facingRight = dir > 0;
          projectiles.add(ProjectileState(
            x: e.x + e.w / 2 + dir * 20,
            y: e.y + e.h * 0.45,
            vx: dir * (e.def.kind == EnemyKind.fireImp ? 250 : 210),
            vy: e.def.kind == EnemyKind.snowSlime ? -60 : 0,
            radius: 12,
            kind: e.def.kind == EnemyKind.fireImp
                ? ProjectileKind.fireball
                : ProjectileKind.snowball,
          ));
        }
      }

      // Player sword hits enemy
      if (sword != null &&
          e.lastHitAttackSerial != player.attackSerial &&
          sword.overlaps(e.rect)) {
        e.lastHitAttackSerial = player.attackSerial;
        _damageEnemy(e, 1);
        continue;
      }

      // Body collision with player
      if (e.alive && pRect.overlaps(e.rect)) {
        // Stomp from above deals cartoon bonk!
        if (player.vy > 80 && player.y + PlayerState.height - 16 < e.y + 18) {
          player.vy = -440;
          _damageEnemy(e, 1);
        } else if (player.isShieldActive) {
          player.shieldFlashTimer = 0.25;
          player.vx = (player.x < e.x ? -220 : 220);
          _audio.playSfx('shield');
        } else {
          _damagePlayer(1);
        }
      }
    }
  }

  void _damageEnemy(EnemyRuntime e, int dmg) {
    e.hp -= dmg;
    e.hurtFlash = 0.22;
    _audio.playSfx('hit');
    _triggerShake(0.12, 4.5);
    _spawnBurst(e.x + e.w / 2, e.y + e.h / 2, const Color(0xFFFFD54F), 10);

    if (e.hp <= 0) {
      e.alive = false;
      floatingTexts.add(FloatingText(
        x: e.x + e.w / 2,
        y: e.y,
        text: 'BONK!',
        color: const Color(0xFFFFD54F),
      ));
      _spawnBurst(e.x + e.w / 2, e.y + e.h / 2, Colors.white, 14, stars: true);
    }
  }

  // -------------------------------------------------------------------------
  // LEVEL 5 FINAL BOSS: KRAL KALİKO (3 PLAYFUL PHASES + MINIMAL DEFEAT!)
  // -------------------------------------------------------------------------
  void _updateBoss(double dt) {
    final b = boss;
    if (b == null || b.isDefeated) return;

    b.animTime += dt;
    if (b.hurtFlash > 0) b.hurtFlash = max(0, b.hurtFlash - dt);
    if (b.speechTimer > 0) {
      b.speechTimer -= dt;
      if (b.speechTimer <= 0) b.speechBubble = null;
    }

    // Spawn a helpful healing heart once if player gets low in Boss Fight
    if (!bossHealSpawned && player.hp <= 2) {
      bossHealSpawned = true;
      collectibles.add(CollectibleRuntime(
        const CollectibleDef(x: 375, y: 392, kind: CollectibleKind.heart),
      ));
      floatingTexts.add(FloatingText(
        x: 375,
        y: 350,
        text: 'Prenses Kalbi!',
        color: const Color(0xFFF472B6),
      ));
    }

    b.facingRight = player.x > b.x + CalicoBossState.width / 2;
    b.actionTimer -= dt;

    // Reset boss wind unless actively purring
    if (b.action != BossAction.purrGust) {
      windForce = 0;
      windWarning = 0;
    }

    const floorY = LevelBlueprints.groundY - CalicoBossState.height;

    switch (b.action) {
      case BossAction.idle:
        b.vx *= 0.85;
        b.y = floorY;
        if (b.actionTimer <= 0) {
          _chooseNextBossAction(b);
        }
        break;

      case BossAction.rollYarn:
        // Fire giant bouncing yarn ball once at start of action
        b.y = floorY;
        if (b.actionTimer <= 0) {
          b.action = BossAction.idle;
          b.actionTimer = b.phase == 3 ? 0.9 : 1.25;
        }
        break;

      case BossAction.catHop:
        b.vy += gravity * 0.85 * dt;
        b.x = (b.x + b.vx * dt).clamp(110.0, 770.0);
        b.y += b.vy * dt;
        if (b.y >= floorY) {
          b.y = floorY;
          b.vy = 0;
          b.vx = 0;
          _triggerShake(0.14, 5);
          _spawnBurst(b.x + CalicoBossState.width / 2, LevelBlueprints.groundY,
              const Color(0xFFFFE082), 10);
          b.action = BossAction.idle;
          b.actionTimer = 1.25;
        }
        break;

      case BossAction.fishBoomerang:
        b.y = floorY;
        if (b.actionTimer <= 0) {
          b.action = BossAction.idle;
          b.actionTimer = 1.1;
        }
        break;

      case BossAction.megaPounceWindup:
        b.y = floorY;
        if (b.actionTimer <= 0) {
          b.action = BossAction.megaPounceAir;
          b.pounceShockwaveFired = false;
          b.vy = -760;
          b.vx = (b.targetX - b.x) * 1.05;
          _audio.playSfx('jump');
        }
        break;

      case BossAction.megaPounceAir:
        b.vy += gravity * 0.92 * dt;
        b.x = (b.x + b.vx * dt).clamp(100.0, 770.0);
        b.y += b.vy * dt;
        if (b.y >= floorY) {
          b.y = floorY;
          b.vy = 0;
          b.vx = 0;
          if (!b.pounceShockwaveFired) {
            b.pounceShockwaveFired = true;
            _triggerShake(0.24, 7.5);
            _audio.playSfx('hit');
            // Dual low royal shockwave rings to jump over!
            for (final dir in [-1.0, 1.0]) {
              projectiles.add(ProjectileState(
                x: b.x + CalicoBossState.width / 2 + dir * 24,
                y: LevelBlueprints.groundY - 14,
                vx: dir * 275,
                vy: 0,
                radius: 14,
                kind: ProjectileKind.shockwave,
                life: 3.0,
              ));
            }
          }
          b.action = BossAction.exhausted;
          b.actionTimer = 1.65;
          b.speechBubble = 'Huff... Çok zıpladım!';
          b.speechTimer = 1.5;
        }
        break;

      case BossAction.purrGust:
        b.y = floorY;
        final pushDir = player.x < b.x ? -1.0 : 1.0;
        windWarning = pushDir;
        windForce = pushDir * 370.0;
        if (_rng.nextDouble() < 0.35) {
          particles.add(Particle(
            x: b.x + CalicoBossState.width / 2,
            y: b.y + 42 + _rng.nextDouble() * 40,
            vx: pushDir * 360,
            vy: -20 + _rng.nextDouble() * 40,
            size: 5,
            color: const Color(0xFFFDE68A),
            life: 0.9,
            gravity: 0,
          ));
        }
        if (b.actionTimer <= 0) {
          windForce = 0;
          windWarning = 0;
          b.action = BossAction.exhausted;
          b.actionTimer = 1.8;
          b.speechBubble = 'Mırrr... Yoruldum!';
          b.speechTimer = 1.7;
        }
        break;

      case BossAction.exhausted:
        b.y = floorY;
        if (b.actionTimer <= 0) {
          b.action = BossAction.idle;
          b.actionTimer = 0.85;
        }
        break;

      case BossAction.minimallyDefeated:
        break;
    }

    // Sword hits Calico Boss
    final sword = player.swordHitbox;
    if (sword != null &&
        b.lastHitAttackSerial != player.attackSerial &&
        sword.overlaps(b.rect)) {
      b.lastHitAttackSerial = player.attackSerial;
      _damageBoss(1);
    }

    // Contact with boss body
    if (!b.isDefeated && player.rect.overlaps(b.rect)) {
      if (player.isShieldActive) {
        player.shieldFlashTimer = 0.25;
        player.vx = (player.x < b.x ? -240 : 240);
        _audio.playSfx('shield');
      } else if (b.action != BossAction.exhausted) {
        _damagePlayer(1);
      }
    }
  }

  void _chooseNextBossAction(CalicoBossState b) {
    final phase = b.phase;
    final idx = b.attackCycleIndex++;
    final dirToPlayer = player.x < b.x ? -1.0 : 1.0;

    if (phase == 1) {
      if (idx.isEven) {
        // Giant Yarn Ball Roll
        b.action = BossAction.rollYarn;
        b.actionTimer = 1.05;
        b.speechBubble = 'Yün Yumağı!';
        b.speechTimer = 1.4;
        _audio.playSfx('meow');
        projectiles.add(ProjectileState(
          x: b.x + CalicoBossState.width / 2 + dirToPlayer * 44,
          y: LevelBlueprints.groundY - 22,
          vx: dirToPlayer * 265,
          vy: -140,
          radius: 20,
          kind: ProjectileKind.yarnBall,
          bounces: true,
          life: 4.5,
        ));
      } else {
        // Bouncy Royal Cat Hop
        b.action = BossAction.catHop;
        b.actionTimer = 1.4;
        b.vy = -590;
        b.vx = dirToPlayer * 230;
        _audio.playSfx('jump');
      }
    } else if (phase == 2) {
      if (idx % 2 == 0) {
        // Fish-Bone Boomerang (can be shield-reflected back at boss!)
        b.action = BossAction.fishBoomerang;
        b.actionTimer = 1.15;
        b.speechBubble = 'Kılçık Bumerangı!';
        b.speechTimer = 1.5;
        _audio.playSfx('meow');
        projectiles.add(ProjectileState(
          x: b.x + CalicoBossState.width / 2 + dirToPlayer * 40,
          y: b.y + 62,
          vx: dirToPlayer * 285,
          vy: 0,
          radius: 15,
          kind: ProjectileKind.fishBone,
          life: 4.2,
        ));
      } else {
        // Telegraphed Mega Pounce
        b.action = BossAction.megaPounceWindup;
        b.actionTimer = 0.72;
        b.targetX = player.x.clamp(130.0, 740.0);
        b.speechBubble = 'Dev Pati Sıçrayışı!';
        b.speechTimer = 1.3;
      }
    } else {
      // Phase 3: Cute Purr Gust + Double Yarn + Exhausted Window!
      if (idx % 3 == 0) {
        b.action = BossAction.purrGust;
        b.actionTimer = 2.0;
        b.speechBubble = 'Mırlama Fırtınası!';
        b.speechTimer = 1.9;
        _audio.playSfx('meow');
      } else if (idx % 3 == 1) {
        b.action = BossAction.rollYarn;
        b.actionTimer = 1.25;
        projectiles.add(ProjectileState(
          x: b.x + CalicoBossState.width / 2 + dirToPlayer * 44,
          y: LevelBlueprints.groundY - 22,
          vx: dirToPlayer * 290,
          vy: -220,
          radius: 19,
          kind: ProjectileKind.yarnBall,
          bounces: true,
        ));
        projectiles.add(ProjectileState(
          x: b.x + CalicoBossState.width / 2 + dirToPlayer * 40,
          y: b.y + 52,
          vx: dirToPlayer * 245,
          vy: 0,
          radius: 15,
          kind: ProjectileKind.fishBone,
        ));
      } else {
        b.action = BossAction.megaPounceWindup;
        b.actionTimer = 0.75;
        b.targetX = player.x.clamp(140.0, 720.0);
      }
    }
  }

  void _damageBoss(int dmg, {bool fromDeflect = false}) {
    final b = boss;
    if (b == null || b.isDefeated) return;

    b.hp = max(0, b.hp - dmg);
    b.hurtFlash = 0.25;
    _audio.playSfx('hit');
    _triggerShake(0.18, 6.0);
    _spawnBurst(
      b.x + CalicoBossState.width / 2,
      b.y + CalicoBossState.height / 2,
      const Color(0xFFFFD54F),
      14,
      stars: true,
    );

    floatingTexts.add(FloatingText(
      x: b.x + CalicoBossState.width / 2,
      y: b.y + 10,
      text: fromDeflect ? 'YANSITILDI! -$dmg' : '-$dmg',
      color: fromDeflect ? const Color(0xFF38BDF8) : const Color(0xFFFFD54F),
    ));

    // Princess cheers as boss loses health!
    if (princess != null && b.hp > 0) {
      if (b.hp == 8) {
        princess!.cheerText = 'Harikasın Yağız! Devam et!';
        princess!.cheerTimer = 2.8;
      } else if (b.hp == 4) {
        princess!.cheerText = 'Kalkanını kullan, az kaldı!';
        princess!.cheerTimer = 2.8;
      }
    }

    // Minimal Cartoonish Defeat when Boss HP reaches 0!
    if (b.hp <= 0) {
      b.action = BossAction.minimallyDefeated;
      b.defeatTime = 0;
      b.vx = 0;
      b.vy = 0;
      b.y = LevelBlueprints.groundY - CalicoBossState.height;
      b.speechBubble = 'Miyav... Pes ettim! 💫';
      b.speechTimer = 4.0;

      windForce = 0;
      windWarning = 0;
      projectiles.clear();
      moveLeft = false;
      moveRight = false;
      player.shieldHeld = false;

      phase = GamePhase.bossDefeatCutscene;
      victoryCutsceneTimer = 3.1;
      _audio.playSfx('boss_dizzy');

      // Pop Princess Yağmur's magic cage into blue & pink hearts!
      if (princess != null) {
        princess!.cageBroken = true;
        princess!.cheerText = 'YAĞIZ! KURTARDIN BENİ!';
        princess!.cheerTimer = 4.0;
        _spawnHearts(princess!.x, princess!.y + 30, 18);
      }
      _spawnBurst(
        b.x + CalicoBossState.width / 2,
        b.y + 30,
        const Color(0xFFFFD54F),
        18,
        stars: true,
      );
    }
  }

  void _updateBossDefeatCutscene(double dt) {
    victoryCutsceneTimer -= dt;
    if (boss != null) {
      boss!.defeatTime += dt;
      boss!.animTime += dt;
    }

    // Gently glide Princess Yağmur down from her popped bubble cage toward Knight Yağız!
    if (princess != null) {
      princess!.animTime += dt;
      const targetFloorY = LevelBlueprints.groundY - 72;
      if (princess!.y < targetFloorY) {
        princess!.y = min(targetFloorY, princess!.y + 180 * dt);
      } else {
        final targetX = (player.x + 74).clamp(110.0, 620.0);
        final diff = targetX - princess!.x;
        if (diff.abs() > 8) {
          princess!.x += diff.sign * min(diff.abs(), 210 * dt);
        } else if (!princess!.reunited) {
          princess!.reunited = true;
          _audio.playSfx('victory');
          _spawnHearts(
            (player.x + princess!.x) / 2 + 24,
            player.y + 10,
            24,
          );
        }
      }
    }

    if (victoryCutsceneTimer <= 0) {
      phase = GamePhase.princessRescued;
      _audio.playSfx('victory');
    }
  }

  void _updateProjectiles(double dt) {
    final pRect = player.rect;
    final sword = player.swordHitbox;

    for (int i = projectiles.length - 1; i >= 0; i--) {
      final pr = projectiles[i];
      pr.life -= dt;
      pr.spin += dt * 7.5;

      if (pr.bounces || pr.kind == ProjectileKind.snowball) {
        pr.vy += gravity * 0.55 * dt;
      }

      pr.x += pr.vx * dt;
      pr.y += pr.vy * dt;

      if (pr.bounces && pr.y + pr.radius >= LevelBlueprints.groundY) {
        pr.y = LevelBlueprints.groundY - pr.radius;
        pr.vy = -340;
      }

      if (pr.life <= 0 ||
          pr.x < -60 ||
          pr.x > level.worldWidth + 60 ||
          pr.y > LevelBlueprints.viewportHeight + 60) {
        projectiles.removeAt(i);
        continue;
      }

      // Deflected player projectile hitting enemies or Boss!
      if (pr.fromPlayer) {
        bool consumed = false;
        for (final e in enemies) {
          if (e.alive && pr.rect.overlaps(e.rect)) {
            _damageEnemy(e, 2);
            consumed = true;
            break;
          }
        }
        if (!consumed && boss != null && !boss!.isDefeated && pr.rect.overlaps(boss!.rect)) {
          _damageBoss(2, fromDeflect: true);
          consumed = true;
        }
        if (consumed) {
          projectiles.removeAt(i);
        }
        continue;
      }

      // Player sword can slice snowballs & yarn balls!
      if (sword != null &&
          (pr.kind == ProjectileKind.snowball || pr.kind == ProjectileKind.yarnBall) &&
          sword.overlaps(pr.rect)) {
        _audio.playSfx('hit');
        _spawnBurst(pr.x, pr.y, Colors.white, 8);
        projectiles.removeAt(i);
        continue;
      }

      // Player hits projectile
      if (pRect.overlaps(pr.rect)) {
        if (player.isShieldActive && pr.kind != ProjectileKind.shockwave) {
          // HEROIC AY-YILDIZ SHIELD REFLECT!
          player.shieldFlashTimer = 0.28;
          _audio.playSfx('shield');
          _spawnBurst(pr.x, pr.y, const Color(0xFFFFD54F), 10, stars: true);
          if (pr.kind == ProjectileKind.fireball ||
              pr.kind == ProjectileKind.fishBone) {
            pr.fromPlayer = true;
            pr.vx = -pr.vx * 1.35;
            pr.vy = 0;
            pr.life = 2.6;
            floatingTexts.add(FloatingText(
              x: player.x + 24,
              y: player.y - 10,
              text: 'KALKAN YANSITMA!',
              color: const Color(0xFFFFD54F),
            ));
          } else {
            projectiles.removeAt(i);
          }
        } else {
          _damagePlayer(1);
          projectiles.removeAt(i);
        }
      }
    }
  }

  void _updateCollectibles(double dt) {
    final pRect = player.rect;
    for (final c in collectibles) {
      if (c.collected) continue;
      c.bobPhase += dt * 3.4;

      if (pRect.overlaps(c.rect)) {
        c.collected = true;
        _audio.playSfx('star');

        switch (c.def.kind) {
          case CollectibleKind.star:
            starsCollected++;
            _spawnBurst(c.def.x, c.def.y, const Color(0xFFFFD54F), 10, stars: true);
            break;
          case CollectibleKind.heart:
            player.hp = min(player.maxHp, player.hp + 1);
            _spawnHearts(c.def.x, c.def.y, 8);
            floatingTexts.add(FloatingText(
              x: c.def.x,
              y: c.def.y - 12,
              text: '+1 CAN',
              color: const Color(0xFFF43F5E),
            ));
            break;
          case CollectibleKind.castleKey:
            hasCastleKey = true;
            _spawnBurst(c.def.x, c.def.y, const Color(0xFFFBBF24), 18, stars: true);
            floatingTexts.add(FloatingText(
              x: c.def.x,
              y: c.def.y - 16,
              text: 'ŞATO ANAHTARI ALINDI!',
              color: const Color(0xFFFDE047),
              life: 1.8,
            ));
            break;
        }
      }
    }
  }

  void _updatePrincess(double dt) {
    final p = princess;
    if (p == null) return;
    p.animTime += dt;
    if (p.cheerTimer > 0) p.cheerTimer = max(0, p.cheerTimer - dt);
  }

  void _checkGoal() {
    if (level.isBossLevel) return;

    final goalRect = Rect.fromLTWH(level.goalX - 38, level.goalY - 120, 76, 120);
    if (player.rect.overlaps(goalRect)) {
      if (level.requiresKey && !hasCastleKey) {
        // Gentle reminder if player reached Level 4 gate without the Golden Key
        if (floatingTexts.every((f) => !f.text.contains('Anahtar'))) {
          floatingTexts.add(FloatingText(
            x: level.goalX - 40,
            y: level.goalY - 130,
            text: 'Önce Altın Anahtarı Al!',
            color: const Color(0xFFFDE047),
            life: 1.5,
          ));
        }
        return;
      }

      phase = GamePhase.levelComplete;
      moveLeft = false;
      moveRight = false;
      player.shieldHeld = false;
      _audio.playSfx('level_clear');
      _spawnBurst(level.goalX, level.goalY - 70, const Color(0xFFFFD54F), 24,
          stars: true);
    }
  }

  void _damagePlayer(int dmg, {bool fromPit = false}) {
    if (!fromPit && player.invulnTimer > 0) return;

    player.hp = max(0, player.hp - dmg);
    player.invulnTimer = 1.25;
    _audio.playSfx('hurt');
    _triggerShake(0.2, 6.5);
    _spawnBurst(
      player.x + PlayerState.width / 2,
      player.y + PlayerState.height / 2,
      const Color(0xFFFB7185),
      10,
    );

    if (fromPit && player.hp > 0) {
      player.x = player.safeX;
      player.y = player.safeY;
      player.vx = 0;
      player.vy = 0;
    } else if (!fromPit) {
      player.vy = -310;
      player.vx = player.facingRight ? -180 : 180;
    }

    if (player.hp <= 0) {
      phase = GamePhase.gameOver;
      moveLeft = false;
      moveRight = false;
      player.shieldHeld = false;
    }
  }

  void _updateCamera(double dt) {
    if (level.worldWidth <= LevelBlueprints.viewportWidth) {
      cameraX = 0;
      return;
    }
    final target = (player.x - LevelBlueprints.viewportWidth * 0.36)
        .clamp(0.0, level.worldWidth - LevelBlueprints.viewportWidth);
    cameraX += (target - cameraX) * min(1.0, dt * 8.5);
  }

  void _triggerShake(double duration, double intensity) {
    shakeTimer = max(shakeTimer, duration);
    shakeIntensity = max(shakeIntensity, intensity);
  }

  void _spawnBurst(
    double x,
    double y,
    Color color,
    int count, {
    bool stars = false,
  }) {
    for (int i = 0; i < count; i++) {
      final a = _rng.nextDouble() * pi * 2;
      final spd = 65 + _rng.nextDouble() * 190;
      particles.add(Particle(
        x: x,
        y: y,
        vx: cos(a) * spd,
        vy: sin(a) * spd - 60,
        size: 4 + _rng.nextDouble() * 5,
        color: color,
        life: 0.45 + _rng.nextDouble() * 0.35,
        isStar: stars && i.isEven,
      ));
    }
  }

  void _spawnHearts(double x, double y, int count) {
    for (int i = 0; i < count; i++) {
      final a = -pi / 2 + (_rng.nextDouble() - 0.5) * 2.2;
      final spd = 70 + _rng.nextDouble() * 150;
      particles.add(Particle(
        x: x + (_rng.nextDouble() - 0.5) * 40,
        y: y + (_rng.nextDouble() - 0.5) * 20,
        vx: cos(a) * spd,
        vy: sin(a) * spd - 40,
        size: 9 + _rng.nextDouble() * 6,
        color: i.isEven
            ? const Color(0xFFF472B6) // Pink heart
            : const Color(0xFF38BDF8), // Sky-blue heart (Prenses Yağmur colors!)
        life: 1.1 + _rng.nextDouble() * 0.6,
        gravity: 90,
        isHeart: true,
      ));
    }
  }

  void _updateParticles(double dt) {
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        particles.removeAt(i);
        continue;
      }
      p.vy += p.gravity * dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
  }

  void _updateFloatingTexts(double dt) {
    for (int i = floatingTexts.length - 1; i >= 0; i--) {
      final f = floatingTexts[i];
      f.life -= dt;
      f.y -= 42 * dt;
      if (f.life <= 0) {
        floatingTexts.removeAt(i);
      }
    }
  }
}
