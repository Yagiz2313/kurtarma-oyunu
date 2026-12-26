import 'package:flutter/foundation.dart';

/// Tracks player progression across the 5 Clash Royale-style adventure levels.
class ProgressRepository extends ChangeNotifier {
  int _highestUnlockedLevel = 1;
  final Map<int, int> _crownsByLevel = {};
  final Map<int, int> _starsByLevel = {};
  bool _hasRescuedPrincess = false;

  int get highestUnlockedLevel => _highestUnlockedLevel;
  bool get hasRescuedPrincess => _hasRescuedPrincess;

  int crownsFor(int levelNumber) => _crownsByLevel[levelNumber] ?? 0;
  int starsFor(int levelNumber) => _starsByLevel[levelNumber] ?? 0;

  int get totalCrowns =>
      _crownsByLevel.values.fold<int>(0, (sum, c) => sum + c);

  int get totalStars =>
      _starsByLevel.values.fold<int>(0, (sum, s) => sum + s);

  bool isUnlocked(int levelNumber) => levelNumber <= _highestUnlockedLevel;

  void recordLevelComplete({
    required int levelNumber,
    required int crowns,
    required int starsCollected,
  }) {
    final prevCrowns = _crownsByLevel[levelNumber] ?? 0;
    if (crowns > prevCrowns) {
      _crownsByLevel[levelNumber] = crowns;
    }

    final prevStars = _starsByLevel[levelNumber] ?? 0;
    if (starsCollected > prevStars) {
      _starsByLevel[levelNumber] = starsCollected;
    }

    if (levelNumber < 5 && _highestUnlockedLevel <= levelNumber) {
      _highestUnlockedLevel = levelNumber + 1;
    }
    if (levelNumber == 5) {
      _hasRescuedPrincess = true;
    }
    notifyListeners();
  }

  /// Optional practice unlock so players can also test any chapter freely.
  void unlockAllForPractice() {
    _highestUnlockedLevel = 5;
    notifyListeners();
  }

  void resetProgress() {
    _highestUnlockedLevel = 1;
    _crownsByLevel.clear();
    _starsByLevel.clear();
    _hasRescuedPrincess = false;
    notifyListeners();
  }
}
