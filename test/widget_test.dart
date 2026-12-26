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
  group('Level Blueprints & Game Mechanics', () {
    test('All 5 levels have unique biomes and Calico Cat Boss only appears in Level 5', () {
      final biomes = LevelBlueprints.all.map((l) => l.biome).toSet();
      expect(biomes.length, 5);

      for (int i = 1; i <= 4; i++) {
        final eng = GameEngine(initialLevel: LevelBlueprints.byNumber(i));
        expect(eng.boss, isNull, reason: 'Level $i must NOT contain the Calico Cat Boss');
        expect(eng.princess, isNull);
        eng.dispose();
      }

      final bossEng = GameEngine(initialLevel: LevelBlueprints.level5BossCastle);
      expect(bossEng.boss, isNotNull);
      expect(bossEng.princess, isNotNull);
      expect(bossEng.phase, GamePhase.bossIntro);
      bossEng.dispose();
    });

    test('Level 2 crumbling ice breaks after standing on it and respawns safely', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level2Ice);
      final crumblePlat = eng.platforms
          .firstWhere((p) => p.def.kind == PlatformKind.crumblingIce);

      // Drop Knight Yağız onto the crumbling ice platform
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

    test('Level 4 Castle Gate stays locked until Golden Castle Key is collected', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level4Storm);
      expect(eng.hasCastleKey, isFalse);

      // Reach gate without key -> stays playing
      eng.player.x = eng.level.goalX - 10;
      eng.player.y = eng.level.goalY - PlayerState.height;
      eng.step(0.016);
      expect(eng.phase, GamePhase.playing);

      // Collect key -> gate opens!
      final keyItem = eng.collectibles
          .firstWhere((c) => c.def.kind == CollectibleKind.castleKey);
      eng.player.x = keyItem.def.x - 10;
      eng.player.y = keyItem.def.y - 20;
      eng.step(0.016);
      expect(eng.hasCastleKey, isTrue);

      eng.player.x = eng.level.goalX - 10;
      eng.player.y = eng.level.goalY - PlayerState.height;
      eng.step(0.016);
      expect(eng.phase, GamePhase.levelComplete);
      eng.dispose();
    });

    test('Level 5 Final Boss transitions through minimal defeat to Princess Yağmur rescue', () {
      final eng = GameEngine(initialLevel: LevelBlueprints.level5BossCastle);
      // Dismiss boss intro
      eng.triggerAttack();
      expect(eng.phase, GamePhase.playing);

      // Position Yağız near Boss and deal repeated sword strikes until Boss HP hits 0
      final boss = eng.boss!;
      for (int hit = 0; hit < 14 && !boss.isDefeated; hit++) {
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

      // Advance cutscene to full reunion & Victory!
      for (int i = 0; i < 180; i++) {
        eng.step(0.02);
      }
      expect(eng.phase, GamePhase.princessRescued);
      eng.dispose();
    });
  });

  group('UI Screens & Mobile Landscape Responsiveness', () {
    Future<void> pumpLandscape(
      WidgetTester tester,
      AppFlowViewModel vm,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(YagizPrensesKurtarmaApp(initialFlowVm: vm));
      await tester.pump(const Duration(milliseconds: 350));
    }

    testWidgets('Title, Story Intro, Level Map, Gameplay, and Victory render cleanly without overflow',
        (tester) async {
      final progress = ProgressRepository();
      final vm = AppFlowViewModel(progress: progress);
      addTearDown(vm.dispose);

      // 1. Title Screen
      await pumpLandscape(tester, vm);
      expect(find.text('ŞÖVALYE YAĞIZ'), findsWidgets);
      expect(find.text('MACERAYA BAŞLA!'), findsWidgets);

      // 2. Story Intro
      vm.startAdventure();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('EYVAH! PRENSES YAĞMUR KAÇIRILDI!'), findsWidgets);

      // 3. Level Map + Unlock All
      vm.openLevelMap();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('KRALİYET MACERA HARİTASI'), findsWidgets);
      expect(find.text('Yeşil Kale Köprüsü'), findsWidgets);
      expect(find.text('Kaygan Buzul Vadisi'), findsWidgets);

      vm.unlockAllChapters();
      await tester.pump(const Duration(milliseconds: 200));

      // 4. Final Boss Level 5 Screen
      vm.startLevel(5);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('KRAL KALİKO KEDİ'), findsWidgets);

      // 5. Victory Screen
      vm.onLevelCompleted(levelNumber: 5, crowns: 3, starsCollected: 3);
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('ZAFER! PRENSES YAĞMUR KURTARILDI!'), findsWidgets);
    });

    testWidgets('Compact 780x360 mobile landscape renders all screens without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(780, 360);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = AppFlowViewModel(progress: ProgressRepository());
      addTearDown(vm.dispose);

      await tester.pumpWidget(YagizPrensesKurtarmaApp(initialFlowVm: vm));
      await tester.pump(const Duration(milliseconds: 350));

      vm.startAdventure();
      await tester.pump(const Duration(milliseconds: 350));

      vm.openLevelMap();
      await tester.pump(const Duration(milliseconds: 350));

      vm.unlockAllChapters();
      vm.startLevel(1);
      await tester.pump(const Duration(milliseconds: 350));

      vm.startLevel(5);
      await tester.pump(const Duration(milliseconds: 350));

      vm.onLevelCompleted(levelNumber: 5, crowns: 3, starsCollected: 3);
      await tester.pump(const Duration(milliseconds: 350));
    });
  });
}
