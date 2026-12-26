import 'dart:ui' as ui;

import 'package:flutter/services.dart';

/// Holds decoded `dart:ui` images for fast 60fps canvas rendering.
class GameSprites {
  const GameSprites({
    required this.knight,
    required this.calicoBoss,
    required this.knightAvatar,
    required this.princessAvatar,
    required this.calicoAvatar,
  });

  final ui.Image knight;
  final ui.Image calicoBoss;
  final ui.Image knightAvatar;
  final ui.Image princessAvatar;
  final ui.Image calicoAvatar;
}

/// Decodes and caches bundled character sprites for the game canvas.
class SpriteLoader {
  SpriteLoader._();

  static GameSprites? _cached;

  static GameSprites? get cached => _cached;

  static Future<GameSprites> loadAll() async {
    if (_cached != null) return _cached!;

    final results = await Future.wait<ui.Image>([
      _loadUiImage('assets/images/knight_yagiz.png'),
      _loadUiImage('assets/images/calico_boss.png'),
      _loadUiImage('assets/images/knight_avatar.png'),
      _loadUiImage('assets/images/princess_avatar.png'),
      _loadUiImage('assets/images/calico_avatar.png'),
    ]);

    _cached = GameSprites(
      knight: results[0],
      calicoBoss: results[1],
      knightAvatar: results[2],
      princessAvatar: results[3],
      calicoAvatar: results[4],
    );
    return _cached!;
  }

  static Future<ui.Image> _loadUiImage(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
