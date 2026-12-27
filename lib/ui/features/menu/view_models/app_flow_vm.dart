import 'package:flutter/foundation.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/audio_service.dart';
import '../../../../domain/levels/level_blueprints.dart';
import '../../../../domain/models/level_config.dart';

enum AppScreen {
  title,
  storyIntro,
  levelMap,
  playing,
  victory,
}

/// Top-level MVVM ViewModel managing screen transitions and campaign progress.
class AppFlowViewModel extends ChangeNotifier {
  AppFlowViewModel({
    required this.progress,
    AudioService? audio,
  }) : _audio = audio ?? AudioService.instance;

  final ProgressRepository progress;
  final AudioService _audio;

  AppScreen _screen = AppScreen.title;
  int _activeLevelNumber = 1;
  bool _seenIntro = false;
  int _lastVictoryCrowns = 3;
  int _lastVictoryStars = 0;

  AppScreen get screen => _screen;
  int get activeLevelNumber => _activeLevelNumber;
  LevelConfig get activeLevel => LevelBlueprints.byNumber(_activeLevelNumber);
  int get lastVictoryCrowns => _lastVictoryCrowns;
  int get lastVictoryStars => _lastVictoryStars;
  bool get isMuted => _audio.isMuted;

  void startAdventure() {
    _audio.playSfx('click');
    _audio.startBgm();
    if (!_seenIntro) {
      _seenIntro = true;
      _screen = AppScreen.storyIntro;
    } else {
      _activeLevelNumber =
          progress.highestUnlockedLevel.clamp(1, LevelBlueprints.totalLevels);
      _screen = AppScreen.playing;
    }
    notifyListeners();
  }

  void openLevelMap() {
    _audio.playSfx('click');
    _audio.startBgm();
    _screen = AppScreen.levelMap;
    notifyListeners();
  }

  void backToTitle() {
    _audio.playSfx('click');
    _screen = AppScreen.title;
    notifyListeners();
  }

  void finishIntroAndPlay() {
    _audio.playSfx('click');
    _activeLevelNumber = 1;
    _screen = AppScreen.playing;
    notifyListeners();
  }

  void startLevel(int levelNumber) {
    if (!progress.isUnlocked(levelNumber)) return;
    _audio.playSfx('click');
    _audio.startBgm();
    _activeLevelNumber = levelNumber;
    _screen = AppScreen.playing;
    notifyListeners();
  }

  void onLevelCompleted({
    required int levelNumber,
    required int crowns,
    required int starsCollected,
  }) {
    progress.recordLevelComplete(
      levelNumber: levelNumber,
      crowns: crowns,
      starsCollected: starsCollected,
    );
    if (levelNumber == LevelBlueprints.totalLevels) {
      _lastVictoryCrowns = crowns;
      _lastVictoryStars = starsCollected;
      _screen = AppScreen.victory;
      notifyListeners();
    }
  }

  void goToNextLevel() {
    _audio.playSfx('click');
    if (_activeLevelNumber < LevelBlueprints.totalLevels) {
      _activeLevelNumber++;
      _screen = AppScreen.playing;
      notifyListeners();
    } else {
      _screen = AppScreen.victory;
      notifyListeners();
    }
  }

  void unlockAllChapters() {
    _audio.playSfx('star');
    progress.unlockAllForPractice();
    notifyListeners();
  }

  Future<void> toggleMute() async {
    await _audio.toggleMute();
    notifyListeners();
  }
}
