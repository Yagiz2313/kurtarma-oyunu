import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'data/repositories/progress_repository.dart';
import 'data/services/sprite_loader.dart';
import 'ui/features/game/views/game_screen.dart';
import 'ui/features/menu/view_models/app_flow_vm.dart';
import 'ui/features/menu/views/level_map_screen.dart';
import 'ui/features/menu/views/story_intro_screen.dart';
import 'ui/features/menu/views/title_screen.dart';
import 'ui/features/menu/views/victory_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock landscape immersive gaming mode on mobile devices
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const YagizPrensesKurtarmaApp());
}

class YagizPrensesKurtarmaApp extends StatefulWidget {
  const YagizPrensesKurtarmaApp({super.key, this.initialFlowVm});

  final AppFlowViewModel? initialFlowVm;

  @override
  State<YagizPrensesKurtarmaApp> createState() =>
      _YagizPrensesKurtarmaAppState();
}

class _YagizPrensesKurtarmaAppState extends State<YagizPrensesKurtarmaApp> {
  late final AppFlowViewModel _flowVm;
  GameSprites? _sprites;

  @override
  void initState() {
    super.initState();
    _flowVm = widget.initialFlowVm ??
        AppFlowViewModel(progress: ProgressRepository());
    // Preload transparent character sprites immediately on launch
    SpriteLoader.loadAll().then((loaded) {
      if (mounted) {
        setState(() => _sprites = loaded);
      }
    }).catchError((_) {
      // Allow graceful fallback in constrained headless widget tests
    });
  }

  @override
  void dispose() {
    if (widget.initialFlowVm == null) {
      _flowVm.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Şövalye Yağız: Prenses Yağmur\'u Kurtar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD90429),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: ListenableBuilder(
        listenable: _flowVm,
        builder: (context, _) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: switch (_flowVm.screen) {
              AppScreen.title => TitleScreen(
                  key: const ValueKey('title'),
                  vm: _flowVm,
                ),
              AppScreen.storyIntro => StoryIntroScreen(
                  key: const ValueKey('intro'),
                  vm: _flowVm,
                ),
              AppScreen.levelMap => LevelMapScreen(
                  key: const ValueKey('map'),
                  vm: _flowVm,
                ),
              AppScreen.playing => GameScreen(
                  key: ValueKey('level_${_flowVm.activeLevelNumber}'),
                  vm: _flowVm,
                  levelConfig: _flowVm.activeLevel,
                  initialSprites: _sprites,
                ),
              AppScreen.victory => VictoryScreen(
                  key: const ValueKey('victory'),
                  vm: _flowVm,
                ),
            },
          );
        },
      ),
    );
  }
}
