import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yagiz_prenses_kurtarma/data/repositories/progress_repository.dart';
import 'package:yagiz_prenses_kurtarma/domain/levels/level_blueprints.dart';
import 'package:yagiz_prenses_kurtarma/domain/models/game_entities.dart';
import 'package:yagiz_prenses_kurtarma/domain/models/level_config.dart';
import 'package:yagiz_prenses_kurtarma/main.dart';
import 'package:yagiz_prenses_kurtarma/ui/features/game/view_models/game_engine.dart';
import 'package:yagiz_prenses_kurtarma/ui/features/menu/view_models/app_flow_vm.dart';

void main() {
  group('8-Chapter Level Blueprints & Game Mechanics', () {
    test('All 8 levels have unique biomes, long maps (1-7 >= 4200px), chests, checkpoints, and Calico Cat Boss only appears in Level 8', () {
      expect(LevelBlueprints.all.length, 8);
      final biomes = LevelBlueprints.all.map((l) => l.biome).toSet();
      expect(biomes.length, 8);

      for (int i = 1; i <= 7; i++) {
        final cfg = LevelBlueprints.byNumber(i);
        expect(cfg.worldWidth, greaterThanOrEqualTo(4200));
        expect(cfg.chests, isNotEmpty, reason: 'Level $i should have treasure chests');
        expect(cfg.checkpoints, isNotEmpty, reason: 'Level $i should have a checkpoint flag');
        final eng = GameEngine(initialLevel: cfg);
        expect(eng.boss, isNull, reason: 'Level $i must NOT contain the Calico Cat Boss');
        expect(eng.princess, isNull);
        eng.dispose();
      }

      final bossEng = GameEngine(initialLevel: LevelBlueprints.level8BossCastle);
      expect(bossEng.boss, isNotNull);
      expect(bossEng.princess, isNotNull);
      expect(bossEng.phase, GamePhase.bossIntro);
      bossEng.dispose();
    });

    test('Level 2 crumbling ice breaks after standing on it and respawns safely', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level2Ice);
      final crumblePlat = eng.platforms
          .firstWhere((p) => p.def.kind == PlatformKind.crumblingIce);

      eng.player.x = crumblePlat.x + 20;
      eng.player.y = crumblePlat.y - PlayerState.height - 2;
      eng.player.vy = 20;

      for (int i = 0; i < 6; i++) {
        eng.step(0.016);
      }
      expect(crumblePlat.triggered, isTrue);
      expect(eng.player.onIce, isTrue);

      for (int i = 0; i < 60; i++) {
        eng.step(0.02);
      }
      expect(crumblePlat.broken, isTrue);

      for (int i = 0; i < 160; i++) {
        eng.step(0.02);
      }
      expect(crumblePlat.broken, isFalse);
      eng.dispose();
    });

    test('Level 3 Ay-Yıldız Shield reflects Fire Imp fireballs back at enemies', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level3Lava);
      eng.player.x = 200;
      eng.player.y = LevelBlueprints.groundY - PlayerState.height;
      eng.setShield(true);

      final fb = ProjectileState(
        x: 224,
        y: eng.player.y + 30,
        vx: -240,
        vy: 0,
        radius: 12,
        kind: ProjectileKind.fireball,
      );
      eng.projectiles.add(fb);

      eng.step(0.016);
      expect(fb.fromPlayer, isTrue);
      expect(fb.vx, greaterThan(0));
      expect(eng.player.hp, eng.player.maxHp);
      eng.dispose();
    });

    test('Level 7 Shadow Dungeon requires 2 Golden Keys before opening gate', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level7ShadowDungeon);
      expect(eng.level.hasDarkness, isTrue);
      expect(eng.level.requiredKeys, 2);
      expect(eng.hasCastleKey, isFalse);

      final keys = eng.collectibles
          .where((c) => c.def.kind == CollectibleKind.castleKey)
          .toList();
      expect(keys.length, 2);

      // Collect 1st key -> gate still locked!
      eng.player.x = keys[0].def.x - 10;
      eng.player.y = keys[0].def.y - 20;
      eng.step(0.016);
      expect(eng.keysCollected, 1);
      expect(eng.hasCastleKey, isFalse);

      // Collect 2nd key -> gate opens!
      eng.player.x = keys[1].def.x - 10;
      eng.player.y = keys[1].def.y - 20;
      eng.step(0.016);
      expect(eng.keysCollected, 2);
      expect(eng.hasCastleKey, isTrue);

      eng.player.x = eng.level.goalX - 10;
      eng.player.y = eng.level.goalY - PlayerState.height;
      eng.step(0.016);
      expect(eng.phase, GamePhase.levelComplete);
      eng.dispose();
    });

    test('Level 8 Final Boss transitions through minimal defeat to Princess Yağmur rescue', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level8BossCastle);
      eng.triggerAttack();
      expect(eng.phase, GamePhase.playing);

      final boss = eng.boss!;
      for (int hit = 0; hit < 18 && !boss.isDefeated; hit++) {
        eng.player.x = boss.x - 42;
        eng.player.y = LevelBlueprints.groundY - PlayerState.height;
        eng.player.facingRight = true;
        eng.player.attackCooldown = 0;
        eng.triggerAttack();
        eng.step(0.016);
      }

      expect(boss.isDefeated, isTrue);
      expect(boss.action, BossAction.minimallyDefeated);
      expect(eng.phase, GamePhase.bossDefeatCutscene);
      expect(eng.princess!.cageBroken, isTrue);

      for (int i = 0; i < 180; i++) {
        eng.step(0.02);
      }
      expect(eng.phase, GamePhase.princessRescued);
      eng.dispose();
    });

    test('Power-ups (Speed, Double Jump, Fire Sword), Chests, Checkpoints, Quicksand, and Portals work', () {
      const sandboxLevel = LevelConfig(
        number: 9,
        title: 'Test Arenası',
        subtitle: 'Test',
        challengeTag: 'Test',
        tipText: 'Test',
        biome: LevelBiome.mushroomForest,
        worldWidth: 1600,
        spawnX: 50,
        spawnY: 360,
        goalX: 1500,
        goalY: LevelBlueprints.groundY,
        accentColor: Color(0xFFA855F7),
        platforms: [
          PlatformDef(x: 0, y: LevelBlueprints.groundY, w: 600, h: 100),
          PlatformDef(
            x: 600,
            y: LevelBlueprints.groundY,
            w: 200,
            h: 100,
            kind: PlatformKind.quicksand,
          ),
          PlatformDef(x: 800, y: LevelBlueprints.groundY, w: 800, h: 100),
        ],
        hazards: [
          HazardDef(
            x: 540,
            y: LevelBlueprints.groundY - 40,
            w: 36,
            h: 68,
            kind: HazardKind.portal,
            targetX: 1100,
            targetY: LevelBlueprints.groundY - 70,
          ),
        ],
        enemies: [],
        collectibles: [
          CollectibleDef(x: 120, y: 400, kind: CollectibleKind.doubleJumpFeather),
          CollectibleDef(x: 190, y: 400, kind: CollectibleKind.fireSwordOrb),
          CollectibleDef(x: 240, y: 400, kind: CollectibleKind.gem),
        ],
        chests: [
          ChestDef(x: 390, y: LevelBlueprints.groundY, reward: CollectibleKind.speedElixir),
        ],
        checkpoints: [
          CheckpointDef(x: 470, y: LevelBlueprints.groundY),
        ],
      );

      final eng = GameEngine(initialLevel: sandboxLevel);

      eng.player.x = 110;
      eng.player.y = 370;
      eng.step(0.016);
      expect(eng.player.hasDoubleJump, isTrue);
      eng.player.onGround = false;
      eng.player.coyoteTimer = 0;
      eng.player.vy = 100;
      eng.triggerJump();
      expect(eng.player.vy, lessThan(0));

      eng.player.x = 180;
      eng.player.y = 370;
      eng.step(0.016);
      expect(eng.player.hasFireSword, isTrue);
      eng.triggerAttack();
      expect(
        eng.projectiles.any((p) => p.kind == ProjectileKind.swordWave && p.fromPlayer),
        isTrue,
      );

      eng.player.x = 230;
      eng.player.y = 370;
      eng.step(0.016);
      expect(eng.coinsCollected, 5);

      eng.player.x = 375;
      eng.player.y = LevelBlueprints.groundY - PlayerState.height;
      eng.step(0.016);
      expect(eng.chestsOpened, 1);
      expect(eng.player.hasSpeedBoost, isTrue);
      expect(eng.coinsCollected, 10);

      eng.player.hp = 3;
      eng.player.x = 455;
      eng.player.y = LevelBlueprints.groundY - PlayerState.height;
      eng.step(0.016);
      expect(eng.activeCheckpointX, isNotNull);
      expect(eng.player.hp, 4);

      eng.player.x = 530;
      eng.player.y = LevelBlueprints.groundY - PlayerState.height;
      eng.step(0.016);
      expect(eng.player.x, closeTo(1100, 30));

      eng.player.x = 680;
      eng.player.y = LevelBlueprints.groundY - PlayerState.height + 4;
      eng.step(0.016);
      expect(eng.player.inQuicksand, isTrue);

      eng.dispose();
    });
  });

  group('UI Screens & Mobile Landscape Responsiveness', () {
    Future<void> pumpLandscape(
      WidgetTester tester,
      AppFlowViewModel vm,
      Size size,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(YagizPrensesKurtarmaApp(initialFlowVm: vm));
      await tester.pump(const Duration(milliseconds: 350));
    }

    testWidgets('960x540 renders all screens including new Chapters 5, 6, 7 & Boss 8 cleanly',
        (tester) async {
      final vm = AppFlowViewModel(progress: ProgressRepository());
      addTearDown(vm.dispose);

      await pumpLandscape(tester, vm, const Size(960, 540));
      expect(find.text('ŞÖVALYE YAĞIZ'), findsWidgets);

      vm.openLevelMap();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('KRALİYET MACERA HARİTASI (8 BÖLÜM)'), findsWidgets);

      vm.unlockAllChapters();
      await tester.pump(const Duration(milliseconds: 200));

      for (final lvl in [1, 5, 6, 7, 8]) {
        vm.startLevel(lvl);
        await tester.pump(const Duration(milliseconds: 350));
      }
      expect(find.text('KRAL KALİKO KEDİ'), findsWidgets);

      vm.onLevelCompleted(levelNumber: 8, crowns: 3, starsCollected: 3);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('ZAFER! PRENSES YAĞMUR KURTARILDI!'), findsWidgets);
    });

    testWidgets('Compact 780x360 renders map, new levels, Boss 8, and victory without overflow',
        (tester) async {
      final vm = AppFlowViewModel(progress: ProgressRepository());
      addTearDown(vm.dispose);

      await pumpLandscape(tester, vm, const Size(780, 360));
      vm.openLevelMap();
      await tester.pump(const Duration(milliseconds: 350));
      vm.unlockAllChapters();
      await tester.pump(const Duration(milliseconds: 200));

      for (final lvl in [1, 5, 7, 8]) {
        vm.startLevel(lvl);
        await tester.pump(const Duration(milliseconds: 350));
      }

      vm.onLevelCompleted(levelNumber: 8, crowns: 3, starsCollected: 3);
      await tester.pump(const Duration(milliseconds: 350));
    });
  });
}
