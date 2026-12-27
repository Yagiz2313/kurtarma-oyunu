import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/sprite_loader.dart';
import '../../../../domain/levels/level_blueprints.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/level_config.dart';
import '../view_models/game_engine.dart';

/// Gelişmiş 60 FPS Clash Royale tarzı 2D grafik motoru:
/// 8 çok katmanlı parallax biyom, 3D gölgeli çizimler, meşale ışığı karanlığı,
/// hazine sandıkları, Ay-Yıldız kontrol bayrakları ve güç efektleri.
class GameCanvasPainter extends CustomPainter {
  GameCanvasPainter({
    required this.engine,
    required this.sprites,
  }) : super(repaint: engine);

  final GameEngine engine;
  final GameSprites? sprites;

  static const Color _ink = Color(0xFF1E142D);

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / LevelBlueprints.viewportWidth;
    final scaleY = size.height / LevelBlueprints.viewportHeight;
    final scale = max(scaleX, scaleY);
    final offsetX = (size.width - LevelBlueprints.viewportWidth * scale) / 2;
    final offsetY = (size.height - LevelBlueprints.viewportHeight * scale) / 2;

    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);
    canvas.clipRect(const Rect.fromLTWH(
      0,
      0,
      LevelBlueprints.viewportWidth,
      LevelBlueprints.viewportHeight,
    ));

    // Ekran sarsıntısı (vuruş & boss zıplaması)
    if (engine.shakeTimer > 0) {
      final amp = engine.shakeIntensity * (engine.shakeTimer * 4).clamp(0.0, 1.0);
      canvas.translate(
        sin(engine.worldTime * 55) * amp,
        cos(engine.worldTime * 48) * amp,
      );
    }

    // 1. Çok Katmanlı Parallax Arka Planlar
    _drawBackground(canvas);

    // 2. Dünya Koordinat Katmanı
    canvas.save();
    canvas.translate(-engine.cameraX, 0);

    _drawBottomPitDecoration(canvas);
    _drawWallTorches(canvas);
    _drawPlatforms(canvas);
    _drawCheckpoints(canvas);
    _drawChests(canvas);
    _drawGoalGate(canvas);
    _drawHazards(canvas);
    _drawCollectibles(canvas);
    _drawEnemies(canvas);
    _drawPrincess(canvas);
    _drawBoss(canvas);
    _drawPlayer(canvas);
    _drawProjectiles(canvas);
    _drawParticles(canvas);
    _drawFloatingTexts(canvas);

    canvas.restore();

    // 3. Zindan Dinamik Meşale Işığı Karanlık Katmanı (Bölüm 7!)
    if (engine.level.hasDarkness) {
      _drawDungeonDarkness(canvas);
    }

    // 4. Rüzgar Göstergesi (Bölüm 4 & Final Boss Mırlama Rüzgarı)
    _drawWindOverlay(canvas);

    canvas.restore();
  }

  // -------------------------------------------------------------------------
  // 8 ÇOK KATMANLI PARALLAX BİYOM ARKA PLANI
  // -------------------------------------------------------------------------
  void _drawBackground(Canvas canvas) {
    const rect = Rect.fromLTWH(
      0,
      0,
      LevelBlueprints.viewportWidth,
      LevelBlueprints.viewportHeight,
    );
    final cam = engine.cameraX;
    final t = engine.worldTime;

    switch (engine.level.biome) {
      case LevelBiome.meadow:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0EA5E9), Color(0xFF7DD3FC), Color(0xFFDCFCE7)],
            ).createShader(rect),
        );
        // Parlayan güneş + yumuşak güneş ışınları (god-rays)
        _drawSunWithRays(canvas, const Offset(825, 86), 34, const Color(0xFFFFE45E), t);
        for (int i = 0; i < 6; i++) {
          final cx = ((i * 220.0 - cam * 0.12 + t * 10) % 1160) - 90;
          final cy = 58.0 + (i % 3) * 34;
          _drawCloud(canvas, cx, cy, 1.0 - (i % 2) * 0.18, Colors.white);
        }
        // Uzak mavi dağ siluetleri
        _drawHills(canvas, cam * 0.14, 330, const Color(0xFF38BDF8).withValues(alpha: 0.45), 55);
        _drawHills(canvas, cam * 0.25, 365, const Color(0xFF4ADE80), 42);
        _drawHills(canvas, cam * 0.42, 405, const Color(0xFF22C55E), 30);
        for (int i = 0; i < 4; i++) {
          final tx = 220.0 + i * 380.0 - (cam * 0.30 % 1520);
          _drawBgTower(canvas, tx, 275, withTurkishBanner: true);
        }
        break;

      case LevelBiome.ice:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0369A1), Color(0xFF38BDF8), Color(0xFFE0F2FE)],
            ).createShader(rect),
        );
        // Yumuşak kuzey ışıkları şeridi
        final aurora = Path()
          ..moveTo(0, 115)
          ..quadraticBezierTo(300, 55 + sin(t) * 18, 620, 110)
          ..quadraticBezierTo(800, 145 - sin(t) * 16, 960, 85)
          ..lineTo(960, 165)
          ..quadraticBezierTo(620, 195, 0, 175)
          ..close();
        canvas.drawPath(
          aurora,
          Paint()..color = const Color(0xFF67E8F9).withValues(alpha: 0.24),
        );
        _drawMountains(canvas, cam * 0.18, const Color(0xFF0284C7), const Color(0xFFF0F9FF));
        _drawMountains(canvas, cam * 0.34 + 140, const Color(0xFF0EA5E9), Colors.white);
        // Kar taneleri
        final snowPaint = Paint()..color = Colors.white.withValues(alpha: 0.88);
        for (int i = 0; i < 42; i++) {
          final sx = ((i * 73.0 + t * (22 + (i % 5) * 6) - cam * 0.25) % 980);
          final sy = ((i * 47.0 + t * (45 + (i % 4) * 10)) % 540);
          canvas.drawCircle(Offset(sx, sy), 2.0 + (i % 3), snowPaint);
        }
        break;

      case LevelBiome.lava:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1F0817), Color(0xFF7F1D1D), Color(0xFFEA580C)],
            ).createShader(rect),
        );
        final pillarPaint = Paint()..color = const Color(0xFF3B111E);
        for (int i = 0; i < 6; i++) {
          final px = ((i * 230.0 - (cam * 0.28 % 1380)) + 1380) % 1380 - 120;
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(px, 0, 78, 470), const Radius.circular(18)),
            pillarPaint,
          );
          if (i.isEven) {
            // Parlayan lav şelalesi
            final wfRect = Rect.fromLTWH(px + 28, 70, 22, 400);
            canvas.drawRect(
              wfRect,
              Paint()
                ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFEF08A), Color(0xFFF97316), Color(0xFFDC2626)],
                ).createShader(wfRect),
            );
          }
        }
        for (int i = 0; i < 28; i++) {
          final ex = ((i * 89.0 - cam * 0.2 + sin(t * 2 + i) * 18) % 960 + 960) % 960;
          final ey = 540 - ((i * 53.0 + t * (55 + (i % 4) * 14)) % 540);
          canvas.drawCircle(
            Offset(ex, ey),
            2.2 + (i % 3),
            Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.8),
          );
        }
        break;

      case LevelBiome.storm:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF17153B), Color(0xFF3730A3), Color(0xFF6366F1)],
            ).createShader(rect),
        );
        if (sin(t * 3.1) > 0.94) {
          canvas.drawRect(
            rect,
            Paint()..color = const Color(0xFFE0E7FF).withValues(alpha: 0.24),
          );
          // Uzakta şimşek çizgisi
          final bolt = Path()
            ..moveTo(640, 0)
            ..lineTo(615, 95)
            ..lineTo(648, 120)
            ..lineTo(610, 235);
          canvas.drawPath(
            bolt,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..color = const Color(0xFFE0F2FE),
          );
        }
        for (int i = 0; i < 6; i++) {
          final cx = ((i * 210.0 - cam * 0.18 + t * 28) % 1160) - 90;
          final cy = 58.0 + (i % 3) * 44;
          _drawCloud(canvas, cx, cy, 1.15, const Color(0xFF312E81));
        }
        for (int i = 0; i < 3; i++) {
          final tx = 180.0 + i * 420.0 - (cam * 0.28 % 1260);
          _drawBgTower(canvas, tx, 250, withTurkishBanner: false);
        }
        break;

      case LevelBiome.mushroomForest:
        // Büyülü Mantar Ormanı — Alacakaranlık mor-zümrüt gökyüzü + dev mantarlar + ateş böcekleri!
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E103C), Color(0xFF4C1D95), Color(0xFF065F46)],
            ).createShader(rect),
        );
        // Parlayan ay
        canvas.drawCircle(
          const Offset(780, 96),
          54,
          Paint()..color = const Color(0xFFF5D0FE).withValues(alpha: 0.2),
        );
        canvas.drawCircle(
          const Offset(780, 96),
          32,
          Paint()..color = const Color(0xFFFAE8FF),
        );
        // Uzak büyülü orman tepeleri
        _drawHills(canvas, cam * 0.2, 345, const Color(0xFF3B0764).withValues(alpha: 0.7), 48);
        _drawHills(canvas, cam * 0.35, 392, const Color(0xFF064E3B), 34);
        // Arka planda dev ışıklı benekli mantarlar
        for (int i = 0; i < 6; i++) {
          final mx = ((i * 240.0 - (cam * 0.32 % 1440)) + 1440) % 1440 - 80;
          final mh = 95.0 + (i % 3) * 32;
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(mx - 12, 448 - mh, 24, mh), const Radius.circular(10)),
            Paint()..color = const Color(0xFFDDD6FE).withValues(alpha: 0.5),
          );
          canvas.drawArc(
            Rect.fromCenter(center: Offset(mx, 448 - mh + 6), width: 88, height: 54),
            pi,
            pi,
            true,
            Paint()..color = i.isEven ? const Color(0xFFC026D3) : const Color(0xFF7C3AED),
          );
          canvas.drawCircle(Offset(mx - 16, 448 - mh - 10), 6, Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.75));
          canvas.drawCircle(Offset(mx + 14, 448 - mh - 14), 5, Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.75));
        }
        // Süzülen büyülü ateş böcekleri
        for (int i = 0; i < 26; i++) {
          final fx = ((i * 97.0 - cam * 0.24 + sin(t * 1.4 + i) * 28) % 960 + 960) % 960;
          final fy = 95.0 + (i * 41.0 % 320) + cos(t * 2.1 + i) * 16;
          final glow = 0.45 + 0.55 * sin(t * 4 + i).abs();
          canvas.drawCircle(
            Offset(fx, fy),
            6,
            Paint()..color = const Color(0xFFFDE047).withValues(alpha: glow * 0.35),
          );
          canvas.drawCircle(
            Offset(fx, fy),
            2.4,
            Paint()..color = const Color(0xFFFEF08A).withValues(alpha: glow),
          );
        }
        break;

      case LevelBiome.desertPyramid:
        // Kum Fırtınası Piramidi — Altın çöl gökyüzü, dev piramitler, kum tepeleri!
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0284C7), Color(0xFFFBBF24), Color(0xFFF59E0B)],
            ).createShader(rect),
        );
        _drawSunWithRays(canvas, const Offset(800, 92), 38, const Color(0xFFFEF08A), t);
        // Parallax Dev Piramitler
        for (int i = 0; i < 5; i++) {
          final px = ((i * 290.0 - (cam * 0.18 % 1450)) + 1450) % 1450 - 140;
          final topY = 185.0 + (i % 2) * 55;
          final leftFace = Path()
            ..moveTo(px, 455)
            ..lineTo(px + 135, topY)
            ..lineTo(px + 165, 455)
            ..close();
          final rightFace = Path()
            ..moveTo(px + 135, topY)
            ..lineTo(px + 275, 455)
            ..lineTo(px + 165, 455)
            ..close();
          canvas.drawPath(leftFace, Paint()..color = const Color(0xFFF59E0B));
          canvas.drawPath(rightFace, Paint()..color = const Color(0xFFB45309));
        }
        // Altın kum tepeleri
        _drawHills(canvas, cam * 0.32, 385, const Color(0xFFFCD34D), 28);
        _drawHills(canvas, cam * 0.48, 418, const Color(0xFFD97706), 22);
        // Uçuşan ince çöl kumları
        for (int i = 0; i < 20; i++) {
          final dx = ((i * 113.0 - t * 140 - cam * 0.3) % 960 + 960) % 960;
          final dy = 140.0 + (i * 39.0 % 300);
          canvas.drawCircle(
            Offset(dx, dy),
            2.2,
            Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.6),
          );
        }
        break;

      case LevelBiome.shadowDungeon:
        // Karanlık Kale Zindanı — Taş kemerler, zincirler ve derin gölge duvarları!
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0B1020), Color(0xFF1E293B), Color(0xFF334155)],
            ).createShader(rect),
        );
        // Taş kemerli sütunlar
        for (int i = 0; i < 6; i++) {
          final ax = ((i * 240.0 - (cam * 0.35 % 1440)) + 1440) % 1440 - 100;
          canvas.drawRect(
            Rect.fromLTWH(ax, 0, 44, 460),
            Paint()..color = const Color(0xFF0F172A),
          );
          final archRect = Rect.fromLTWH(ax + 44, 52, 196, 170);
          canvas.drawArc(
            archRect,
            pi,
            pi,
            false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 18
              ..color = const Color(0xFF0F172A),
          );
          // Parmaklıklı zindan penceresi
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTWH(ax + 114, 115, 56, 74),
              topLeft: const Radius.circular(28),
              topRight: const Radius.circular(28),
            ),
            Paint()..color = const Color(0xFF1E1B4B),
          );
        }
        break;

      case LevelBiome.bossCastle:
        // Kraliyet Taht Salonu — Vitray pencereler + diyagonal ışık hüzmeleri + Türk flamaları!
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3B1347), Color(0xFF5B1B4C), Color(0xFF7C2D3B)],
            ).createShader(rect),
        );
        for (final wx in [145.0, 415.0, 685.0]) {
          final winRect = Rect.fromLTWH(wx, 64, 120, 220);
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              winRect,
              topLeft: const Radius.circular(60),
              topRight: const Radius.circular(60),
            ),
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF38BDF8), Color(0xFFF472B6), Color(0xFFFDE047)],
              ).createShader(winRect),
          );
          // Vitraydan salona süzülen yumuşak ışık hüzmesi
          final beam = Path()
            ..moveTo(wx + 12, 284)
            ..lineTo(wx + 108, 284)
            ..lineTo(wx + 165, 448)
            ..lineTo(wx - 20, 448)
            ..close();
          canvas.drawPath(
            beam,
            Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.08),
          );
          canvas.drawRRect(
            RRect.fromRectAndCorners(
              winRect,
              topLeft: const Radius.circular(60),
              topRight: const Radius.circular(60),
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = const Color(0xFF2E1038),
          );
        }
        for (final bx in [54.0, 304.0, 574.0, 912.0]) {
          canvas.drawRect(
            Rect.fromLTWH(bx - 16, 0, 32, 450),
            Paint()..color = const Color(0xFF4A1D52),
          );
          _drawTurkishBanner(canvas, bx, 96, 32, 92);
        }
        canvas.drawRect(
          const Rect.fromLTWH(0, LevelBlueprints.groundY - 4, 960, 14),
          Paint()..color = const Color(0xFFDC2626),
        );
        canvas.drawRect(
          const Rect.fromLTWH(0, LevelBlueprints.groundY - 4, 960, 4),
          Paint()..color = const Color(0xFFFFD54F),
        );
        break;
    }
  }

  void _drawSunWithRays(Canvas canvas, Offset center, double r, Color color, double t) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(t * 0.18);
    final rayPaint = Paint()..color = color.withValues(alpha: 0.16);
    for (int i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final ray = Path()
        ..moveTo(0, 0)
        ..lineTo(cos(a - 0.14) * 125, sin(a - 0.14) * 125)
        ..lineTo(cos(a + 0.14) * 125, sin(a + 0.14) * 125)
        ..close();
      canvas.drawPath(ray, rayPaint);
    }
    canvas.restore();
    canvas.drawCircle(center, r * 1.45, Paint()..color = color.withValues(alpha: 0.32));
    canvas.drawCircle(center, r, Paint()..color = color);
  }

  void _drawWallTorches(Canvas canvas) {
    for (final pos in engine.level.torchPositions) {
      if (pos.dx < engine.cameraX - 80 ||
          pos.dx > engine.cameraX + LevelBlueprints.viewportWidth + 80) {
        continue;
      }
      final flicker = sin(engine.worldTime * 16 + pos.dx) * 3;
      // Sıcak radyal ışık halesi
      canvas.drawCircle(
        Offset(pos.dx, pos.dy - 14),
        46 + flicker * 1.6,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFDE047).withValues(alpha: 0.36),
              const Color(0xFFF97316).withValues(alpha: 0.12),
              Colors.transparent,
            ],
          ).createShader(Rect.fromCircle(center: Offset(pos.dx, pos.dy - 14), radius: 52)),
      );
      // Ahşap meşale sapı
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(pos.dx - 4, pos.dy - 4, 8, 28), const Radius.circular(3)),
        Paint()..color = const Color(0xFF78350F),
      );
      // Hareketli alev
      final flame = Path()
        ..moveTo(pos.dx - 8, pos.dy - 4)
        ..quadraticBezierTo(pos.dx - 10, pos.dy - 20, pos.dx + flicker * 0.4, pos.dy - 28 - flicker.abs())
        ..quadraticBezierTo(pos.dx + 10, pos.dy - 20, pos.dx + 8, pos.dy - 4)
        ..close();
      canvas.drawPath(flame, Paint()..color = const Color(0xFFF97316));
      canvas.drawCircle(Offset(pos.dx, pos.dy - 11), 4.5, Paint()..color = const Color(0xFFFEF08A));
    }
  }

  /// Bölüm 7 Karanlık Zindan dinamik meşale ışığı karanlık maskesi!
  void _drawDungeonDarkness(Canvas canvas) {
    const fullRect = Rect.fromLTWH(
      0,
      0,
      LevelBlueprints.viewportWidth,
      LevelBlueprints.viewportHeight,
    );
    canvas.saveLayer(fullRect, Paint());
    // Hafif koyu zindan gölgesi (ekran tamamen kararmadan gizemli atmosfer!)
    canvas.drawRect(
      fullRect,
      Paint()..color = const Color(0xFF050816).withValues(alpha: 0.62),
    );

    void punchLight(Offset screenPos, double radius) {
      canvas.drawCircle(
        screenPos,
        radius,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..shader = RadialGradient(
            colors: const [Colors.white, Color(0x99FFFFFF), Colors.transparent],
            stops: const [0.0, 0.55, 1.0],
          ).createShader(Rect.fromCircle(center: screenPos, radius: radius)),
      );
    }

    // Şövalye Yağız'ın çevresindeki sıcak kahraman ışığı
    punchLight(
      Offset(
        engine.player.x + PlayerState.width / 2 - engine.cameraX,
        engine.player.y + PlayerState.height / 2,
      ),
      engine.player.hasFireSword ? 230 : 185,
    );

    // Duvar meşalelerinin ışık havuzları
    for (final tPos in engine.level.torchPositions) {
      final sx = tPos.dx - engine.cameraX;
      if (sx < -160 || sx > LevelBlueprints.viewportWidth + 160) continue;
      punchLight(Offset(sx, tPos.dy - 12), 145 + sin(engine.worldTime * 12 + sx) * 8);
    }

    // Açılmamış sandıklar ve ateş kılıcı dalgaları da parlar!
    for (final ch in engine.chests) {
      if (!ch.opened) {
        punchLight(Offset(ch.def.x - engine.cameraX, ch.def.y - 20), 90);
      }
    }
    for (final pr in engine.projectiles) {
      if (pr.kind == ProjectileKind.swordWave) {
        punchLight(Offset(pr.x - engine.cameraX, pr.y), 95);
      }
    }

    canvas.restore();
  }

  void _drawCloud(Canvas canvas, double x, double y, double scale, Color color) {
    final p = Paint()..color = color.withValues(alpha: 0.92);
    canvas.drawCircle(Offset(x, y), 24 * scale, p);
    canvas.drawCircle(Offset(x + 24 * scale, y - 8 * scale), 30 * scale, p);
    canvas.drawCircle(Offset(x + 52 * scale, y), 22 * scale, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 16 * scale, y, 82 * scale, 22 * scale),
        Radius.circular(12 * scale),
      ),
      p,
    );
  }

  void _drawHills(Canvas canvas, double scroll, double baseY, Color color, double amp) {
    final path = Path()..moveTo(0, 540);
    for (double x = 0; x <= 960; x += 24) {
      final y = baseY - sin((x + scroll) * 0.0085).abs() * amp - cos((x + scroll) * 0.004) * 14;
      path.lineTo(x, y);
    }
    path.lineTo(960, 540);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawMountains(Canvas canvas, double scroll, Color body, Color cap) {
    for (int i = -1; i < 6; i++) {
      final mx = (i * 230.0 - (scroll % 230.0));
      final peak = Offset(mx + 115, 195 + (i.abs() % 2) * 35);
      final tri = Path()
        ..moveTo(mx - 20, 460)
        ..lineTo(peak.dx, peak.dy)
        ..lineTo(mx + 250, 460)
        ..close();
      canvas.drawPath(tri, Paint()..color = body);

      final snow = Path()
        ..moveTo(peak.dx, peak.dy)
        ..lineTo(peak.dx - 46, peak.dy + 78)
        ..lineTo(peak.dx - 16, peak.dy + 62)
        ..lineTo(peak.dx + 8, peak.dy + 82)
        ..lineTo(peak.dx + 46, peak.dy + 76)
        ..close();
      canvas.drawPath(snow, Paint()..color = cap);
    }
  }

  void _drawBgTower(Canvas canvas, double x, double y, {required bool withTurkishBanner}) {
    final body = Rect.fromLTWH(x, y, 64, 185);
    canvas.drawRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE7E5E4), Color(0xFFA8A29E)],
        ).createShader(body),
    );
    canvas.drawRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF57534E),
    );
    final roof = Path()
      ..moveTo(x - 10, y)
      ..lineTo(x + 32, y - 54)
      ..lineTo(x + 74, y)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF2563EB));
    canvas.drawPath(
      roof,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _ink,
    );
    if (withTurkishBanner) {
      _drawTurkishBanner(canvas, x + 32, y + 20, 24, 58);
    }
  }

  void _drawTurkishBanner(Canvas canvas, double cx, double topY, double w, double h) {
    final wave = sin(engine.worldTime * 3.5 + cx * 0.03) * 3.2;
    final path = Path()
      ..moveTo(cx - w / 2, topY)
      ..lineTo(cx + w / 2, topY)
      ..lineTo(cx + w / 2 + wave * 0.5, topY + h - 10)
      ..lineTo(cx + wave, topY + h)
      ..lineTo(cx - w / 2 + wave * 0.5, topY + h - 10)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFDC2626));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFFFFCA3A),
    );
    final cy = topY + h * 0.42;
    final cr = w * 0.26;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset(cx - 2 + wave * 0.2, cy), radius: cr)),
      Path()..addOval(Rect.fromCircle(center: Offset(cx + 1.5 + wave * 0.2, cy), radius: cr * 0.78)),
    );
    canvas.drawPath(crescent, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(cx + cr * 0.85 + wave * 0.2, cy), cr * 0.28, Paint()..color = Colors.white);
  }

  void _drawBottomPitDecoration(Canvas canvas) {
    final w = engine.level.worldWidth;
    final t = engine.worldTime;
    if (engine.level.biome == LevelBiome.lava) {
      final lavaRect = Rect.fromLTWH(0, 502, w, 50);
      canvas.drawRect(
        lavaRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFDE047), Color(0xFFF97316), Color(0xFFDC2626)],
          ).createShader(lavaRect),
      );
      // Dalgalanan lav yüzeyi
      for (double x = (engine.cameraX - 40).clamp(0, w);
          x < min(w, engine.cameraX + 1000);
          x += 60) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, 504 + sin(t * 5 + x * 0.05) * 3), width: 32, height: 8),
          Paint()..color = const Color(0xFFFEF08A),
        );
      }
    } else if (engine.level.biome == LevelBiome.meadow) {
      canvas.drawRect(
        Rect.fromLTWH(0, 512, w, 40),
        Paint()..color = const Color(0xFF0284C7).withValues(alpha: 0.78),
      );
      for (double x = (engine.cameraX - 40).clamp(0, w);
          x < min(w, engine.cameraX + 1000);
          x += 75) {
        canvas.drawLine(
          Offset(x, 518 + sin(t * 4 + x * 0.04) * 2),
          Offset(x + 32, 518 + sin(t * 4 + x * 0.04) * 2),
          Paint()
            ..color = const Color(0xFFBAE6FD).withValues(alpha: 0.7)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  // -------------------------------------------------------------------------
  // 3D GÖLGELİ PLATFORMLAR
  // -------------------------------------------------------------------------
  void _drawPlatforms(Canvas canvas) {
    for (final p in engine.platforms) {
      if (p.broken) continue;
      if (p.x + p.def.w < engine.cameraX - 40 ||
          p.x > engine.cameraX + LevelBlueprints.viewportWidth + 40) {
        continue;
      }

      final shakeX = p.triggered ? sin(engine.worldTime * 48) * 3.5 : 0.0;
      final squishY = p.bounceAnim * 7.0;
      final r = Rect.fromLTWH(p.x + shakeX, p.y + squishY, p.def.w, p.def.h - squishY * 0.4);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(12));

      final (Color bodyTop, Color bodyBot, Color topCap) = switch (p.def.kind) {
        PlatformKind.ice => (
            const Color(0xFF38BDF8),
            const Color(0xFF0369A1),
            const Color(0xFFE0F2FE),
          ),
        PlatformKind.crumblingIce => (
            p.triggered ? const Color(0xFFBAE6FD) : const Color(0xFF60A5FA),
            const Color(0xFF1D4ED8),
            Colors.white,
          ),
        PlatformKind.stoneCastle => switch (engine.level.biome) {
            LevelBiome.lava => (
                const Color(0xFF57534E),
                const Color(0xFF292524),
                const Color(0xFFA8A29E),
              ),
            LevelBiome.desertPyramid => (
                const Color(0xFFF59E0B),
                const Color(0xFFB45309),
                const Color(0xFFFEF3C7),
              ),
            LevelBiome.bossCastle => (
                const Color(0xFF92400E),
                const Color(0xFF451A03),
                const Color(0xFFFBBF24),
              ),
            _ => (
                const Color(0xFF64748B),
                const Color(0xFF334155),
                const Color(0xFFE2E8F0),
              ),
          },
        PlatformKind.movingHorizontal || PlatformKind.movingVertical => (
            const Color(0xFFD97706),
            const Color(0xFF78350F),
            const Color(0xFFFDE047),
          ),
        PlatformKind.mushroomBounce => (
            const Color(0xFF9333EA),
            const Color(0xFF581C87),
            const Color(0xFFF0ABFC),
          ),
        PlatformKind.quicksand => (
            const Color(0xFFEAB308),
            const Color(0xFFA16207),
            const Color(0xFFFEF08A),
          ),
        PlatformKind.dungeonStone => (
            const Color(0xFF475569),
            const Color(0xFF1E293B),
            const Color(0xFF94A3B8),
          ),
        PlatformKind.solid => switch (engine.level.biome) {
            LevelBiome.ice => (
                const Color(0xFF475569),
                const Color(0xFF1E293B),
                const Color(0xFFE0F2FE),
              ),
            LevelBiome.mushroomForest => (
                const Color(0xFF581C87),
                const Color(0xFF2E1065),
                const Color(0xFF34D399),
              ),
            _ => (
                const Color(0xFFB45309),
                const Color(0xFF78350F),
                const Color(0xFF4ADE80),
              ),
          },
      };

      // 3D dikey degrade gövde dolgusu
      canvas.drawRRect(
        rr,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bodyTop, bodyBot],
          ).createShader(r),
      );

      // Taş tuğla dokusu veya batan kum dalgaları
      if (p.def.kind == PlatformKind.quicksand) {
        final wavePaint = Paint()
          ..color = const Color(0xFF92400E).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        for (double wy = r.top + 18; wy < r.top + 52; wy += 16) {
          final shift = sin(engine.worldTime * 3.5 + wy) * 8;
          canvas.drawLine(Offset(r.left + 12 + shift, wy), Offset(r.right - 12 + shift, wy), wavePaint);
        }
      } else {
        final brickPaint = Paint()
          ..color = Colors.black.withValues(alpha: 0.16)
          ..strokeWidth = 2;
        for (double bx = r.left + 32; bx < r.right - 16; bx += 42) {
          canvas.drawLine(Offset(bx, r.top + 14), Offset(bx, min(r.bottom, r.top + 56)), brickPaint);
        }
      }

      // Parlak üst kaplama + 3D parlama çizgisi
      final capH = min(16.0, r.height * 0.55);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(r.left, r.top, r.width, capH),
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
        ),
        Paint()..color = topCap,
      );
      canvas.drawLine(
        Offset(r.left + 10, r.top + 4),
        Offset(r.right - 10, r.top + 4),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.42)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );

      // Esnek mantar beyaz benekleri
      if (p.def.kind == PlatformKind.mushroomBounce) {
        for (double sx = r.left + 22; sx < r.right - 16; sx += 30) {
          canvas.drawCircle(Offset(sx, r.top + 9), 5, Paint()..color = Colors.white);
        }
      }

      // Kırılan buz çatlakları
      if (p.def.kind == PlatformKind.crumblingIce) {
        final crackPaint = Paint()
          ..color = const Color(0xFF1E3A8A)
          ..strokeWidth = 2.4
          ..style = PaintingStyle.stroke;
        final cx = r.center.dx;
        final path = Path()
          ..moveTo(cx - 14, r.top + 3)
          ..lineTo(cx - 4, r.top + 14)
          ..lineTo(cx + 8, r.top + 9)
          ..lineTo(cx + 16, r.bottom - 3);
        canvas.drawPath(path, crackPaint);
      }

      canvas.drawRRect(
        rr,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..color = _ink,
      );
    }
  }

  // -------------------------------------------------------------------------
  // HAZİNE SANDIKLARI (CLASH ROYALE CHESTS!) & KONTROL BAYRAKLARI
  // -------------------------------------------------------------------------
  void _drawChests(Canvas canvas) {
    for (final ch in engine.chests) {
      final cx = ch.def.x;
      final cy = ch.def.y;
      if (cx < engine.cameraX - 60 || cx > engine.cameraX + LevelBlueprints.viewportWidth + 60) {
        continue;
      }

      // Kapalıyken altın parıltı halesi
      if (!ch.opened) {
        canvas.drawCircle(
          Offset(cx, cy - 20),
          32 + sin(engine.worldTime * 5) * 4,
          Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.25),
        );
      }

      // Ahşap gövde
      final bodyRect = Rect.fromLTWH(cx - 22, cy - 26, 44, 26);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(6)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB45309), Color(0xFF78350F)],
          ).createShader(bodyRect),
      );
      // Altın şeritler
      canvas.drawRect(Rect.fromLTWH(cx - 22, cy - 26, 44, 6), Paint()..color = const Color(0xFFFFCA3A));
      canvas.drawRRect(
        RRect.fromRectAndRadius(bodyRect, const Radius.circular(6)),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink,
      );

      // Açılan kapak
      final lidLift = ch.openAnim * 12;
      final lidRect = Rect.fromLTWH(cx - 24, cy - 39 - lidLift, 48, 15);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          lidRect,
          topLeft: const Radius.circular(10),
          topRight: const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFFD97706),
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          lidRect,
          topLeft: const Radius.circular(10),
          topRight: const Radius.circular(10),
        ),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink,
      );
      // Altın kilit tokası
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - 5, cy - 28 - lidLift * 0.4, 10, 10), const Radius.circular(3)),
        Paint()..color = const Color(0xFFFFE45E),
      );

      if (!ch.opened) {
        _drawText(canvas, 'SANDIK', Offset(cx, cy - 50), 10, const Color(0xFFFFE45E));
      }
    }
  }

  void _drawCheckpoints(Canvas canvas) {
    for (final cp in engine.checkpoints) {
      final cx = cp.def.x;
      final cy = cp.def.y;
      if (cx < engine.cameraX - 60 || cx > engine.cameraX + LevelBlueprints.viewportWidth + 60) {
        continue;
      }

      // Bayrak direği
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - 3, cy - 86, 6, 86), const Radius.circular(3)),
        Paint()..color = const Color(0xFFE2E8F0),
      );
      canvas.drawCircle(Offset(cx, cy - 88), 6, Paint()..color = const Color(0xFFFFCA3A));

      // Bayrak (aktif olunca kırmızı Ay-Yıldız bayrağı yukarı çıkar ve dalgalanır!)
      final flagTop = cy - 42 - cp.raiseAnim * 40;
      final wave = cp.activated ? sin(engine.worldTime * 6) * 4 : 0.0;
      final flagPath = Path()
        ..moveTo(cx + 3, flagTop)
        ..lineTo(cx + 42, flagTop + 4 + wave)
        ..lineTo(cx + 36, flagTop + 16 + wave * 0.5)
        ..lineTo(cx + 42, flagTop + 28 + wave)
        ..lineTo(cx + 3, flagTop + 28)
        ..close();

      canvas.drawPath(
        flagPath,
        Paint()..color = cp.activated ? const Color(0xFFDC2626) : const Color(0xFF64748B),
      );
      canvas.drawPath(
        flagPath,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..color = _ink,
      );
      if (cp.activated) {
        canvas.drawCircle(Offset(cx + 18, flagTop + 14), 5, Paint()..color = Colors.white);
        canvas.drawCircle(Offset(cx + 20, flagTop + 14), 3.8, Paint()..color = const Color(0xFFDC2626));
        canvas.drawCircle(Offset(cx + 26, flagTop + 14), 2, Paint()..color = Colors.white);
      }
    }
  }

  // -------------------------------------------------------------------------
  // KALE KAPISI (BÖLÜM 1-7)
  // -------------------------------------------------------------------------
  void _drawGoalGate(Canvas canvas) {
    if (engine.level.isBossLevel) return;
    final gx = engine.level.goalX;
    final gy = engine.level.goalY;
    final locked = engine.level.requiresKey && !engine.hasCastleKey;

    final frame = RRect.fromRectAndCorners(
      Rect.fromLTWH(gx - 46, gy - 126, 92, 126),
      topLeft: const Radius.circular(42),
      topRight: const Radius.circular(42),
    );
    canvas.drawRRect(frame, Paint()..color = const Color(0xFF94A3B8));
    canvas.drawRRect(
      frame,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..color = _ink,
    );

    final door = RRect.fromRectAndCorners(
      Rect.fromLTWH(gx - 31, gy - 104, 62, 104),
      topLeft: const Radius.circular(30),
      topRight: const Radius.circular(30),
    );
    canvas.drawRRect(
      door,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: locked
              ? const [Color(0xFF475569), Color(0xFF1E293B)]
              : const [Color(0xFFFFF59D), Color(0xFFF59E0B)],
        ).createShader(door.outerRect),
    );
    canvas.drawRRect(
      door,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = _ink,
    );

    _drawTurkishBanner(canvas, gx, gy - 165, 28, 42);

    if (locked) {
      canvas.drawCircle(Offset(gx, gy - 54), 16, Paint()..color = const Color(0xFFFBBF24));
      canvas.drawCircle(
        Offset(gx, gy - 54),
        16,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink,
      );
      _drawText(
        canvas,
        'KİLİTLİ (${engine.keysCollected}/${engine.level.requiredKeys})',
        Offset(gx, gy - 142),
        12,
        const Color(0xFFFDE047),
      );
    } else {
      final bob = sin(engine.worldTime * 5) * 5;
      _drawText(canvas, 'KAPI AÇIK!', Offset(gx, gy - 142 + bob), 12, const Color(0xFF86EFAC));
    }
  }

  // -------------------------------------------------------------------------
  // TUZAKLAR & ENGELLER
  // -------------------------------------------------------------------------
  void _drawHazards(Canvas canvas) {
    for (final h in engine.hazards) {
      if (h.x + h.def.w + 180 < engine.cameraX ||
          h.x - 180 > engine.cameraX + LevelBlueprints.viewportWidth) {
        continue;
      }

      switch (h.def.kind) {
        case HazardKind.springPad:
          final bounce = h.springAnim * 8;
          canvas.drawRect(
            Rect.fromLTWH(h.x + 14, h.y + 8 - bounce, h.def.w - 28, 12 + bounce),
            Paint()..color = const Color(0xFFF59E0B),
          );
          final cap = RRect.fromRectAndRadius(
            Rect.fromLTWH(h.x, h.y - bounce, h.def.w, 14),
            const Radius.circular(10),
          );
          canvas.drawRRect(cap, Paint()..color = const Color(0xFFEF4444));
          canvas.drawCircle(Offset(h.x + 14, h.y + 7 - bounce), 3.5, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(h.x + h.def.w - 14, h.y + 7 - bounce), 3.5, Paint()..color = Colors.white);
          canvas.drawRRect(cap, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
          break;

        case HazardKind.spikes:
          final count = max(2, (h.def.w / 16).round());
          final sw = h.def.w / count;
          for (int i = 0; i < count; i++) {
            final sx = h.x + i * sw;
            final tri = Path()
              ..moveTo(sx, h.y + h.def.h)
              ..lineTo(sx + sw / 2, h.y)
              ..lineTo(sx + sw, h.y + h.def.h)
              ..close();
            canvas.drawPath(tri, Paint()..color = const Color(0xFFE2E8F0));
            canvas.drawPath(tri, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
          }
          break;

        case HazardKind.fallingIcicle:
          final sx = h.icicleShaking ? sin(engine.worldTime * 55) * 4 : 0.0;
          final path = Path()
            ..moveTo(h.x + sx, h.y)
            ..lineTo(h.x + h.def.w + sx, h.y)
            ..lineTo(h.x + h.def.w / 2 + sx, h.y + h.def.h)
            ..close();
          canvas.drawPath(path, Paint()..color = const Color(0xFFBAE6FD));
          canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = const Color(0xFF0369A1));
          if (h.icicleShaking) {
            _drawText(canvas, '!', Offset(h.x + h.def.w / 2, h.y - 16), 20, const Color(0xFFFEE2E2));
          }
          break;

        case HazardKind.lavaGeyser:
          if (h.warning) {
            final pulse = 8 + sin(engine.worldTime * 22).abs() * 8;
            canvas.drawCircle(Offset(h.x + h.def.w / 2, h.y - 12), pulse, Paint()..color = const Color(0xFFFDE047));
            _drawText(canvas, '!', Offset(h.x + h.def.w / 2, h.y - 38), 18, const Color(0xFFFDE047));
          }
          if (h.active && h.activeHeight > 4) {
            final gRect = Rect.fromLTWH(h.x + 6, h.y - h.activeHeight, h.def.w - 12, h.activeHeight);
            canvas.drawRRect(
              RRect.fromRectAndCorners(gRect, topLeft: const Radius.circular(18), topRight: const Radius.circular(18)),
              Paint()
                ..shader = const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFEF08A), Color(0xFFF97316), Color(0xFFDC2626)],
                ).createShader(gRect),
            );
          }
          break;

        case HazardKind.fireSpinner:
          canvas.drawCircle(Offset(h.x, h.y), 12, Paint()..color = const Color(0xFF44403C));
          canvas.drawCircle(Offset(h.x, h.y), 12, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = _ink);
          for (final offset in [0.0, pi]) {
            final ox = h.x + cos(h.angle + offset) * h.def.orbitRadius;
            final oy = h.y + sin(h.angle + offset) * h.def.orbitRadius;
            canvas.drawLine(
              Offset(h.x, h.y),
              Offset(ox, oy),
              Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.5)..strokeWidth = 4,
            );
            canvas.drawCircle(Offset(ox, oy), 15, Paint()..color = const Color(0xFFEA580C));
            canvas.drawCircle(Offset(ox, oy), 9, Paint()..color = const Color(0xFFFEF08A));
          }
          break;

        case HazardKind.electricGate:
          for (final ey in [h.y, h.y + h.def.h - 14]) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(h.x - 4, ey, h.def.w + 8, 14), const Radius.circular(6)),
              Paint()..color = const Color(0xFF475569),
            );
          }
          if (h.active) {
            final bolt = Path()..moveTo(h.x + h.def.w / 2, h.y + 12);
            for (double y = h.y + 24; y < h.y + h.def.h - 12; y += 16) {
              bolt.lineTo(h.x + h.def.w / 2 + sin(engine.worldTime * 50 + y) * 7, y);
            }
            bolt.lineTo(h.x + h.def.w / 2, h.y + h.def.h - 12);
            canvas.drawPath(bolt, Paint()..style = PaintingStyle.stroke..strokeWidth = 7..color = const Color(0xFF38BDF8).withValues(alpha: 0.55));
            canvas.drawPath(bolt, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.2..color = const Color(0xFFE0F2FE));
          } else if (h.warning) {
            canvas.drawLine(
              Offset(h.x + h.def.w / 2, h.y + 14),
              Offset(h.x + h.def.w / 2, h.y + h.def.h - 14),
              Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.65)..strokeWidth = 2.5,
            );
          }
          break;

        case HazardKind.poisonMist:
          final mistRect = Rect.fromLTWH(h.x, h.y, h.def.w, h.def.h);
          canvas.drawRRect(
            RRect.fromRectAndRadius(mistRect, const Radius.circular(18)),
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFC026D3).withValues(alpha: 0.35),
                  const Color(0xFF7E22CE).withValues(alpha: 0.72),
                ],
              ).createShader(mistRect),
          );
          for (double bx = h.x + 28; bx < h.x + h.def.w - 20; bx += 54) {
            final by = h.y + 16 + sin(engine.worldTime * 3.2 + bx * 0.05) * 6;
            canvas.drawCircle(Offset(bx, by), 7, Paint()..color = const Color(0xFFF0ABFC).withValues(alpha: 0.55));
          }
          break;

        case HazardKind.portal:
          // Dönen büyülü çok halkalı ışınlanma portalı!
          final pulse = sin(engine.worldTime * 6) * 4;
          canvas.drawOval(
            Rect.fromCenter(center: Offset(h.x, h.y), width: 46 + pulse, height: 76 + pulse),
            Paint()..color = const Color(0xFFC026D3).withValues(alpha: 0.35),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(h.x, h.y), width: 38, height: 68),
            Paint()..color = const Color(0xFF9333EA),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(h.x, h.y), width: 22, height: 46),
            Paint()..color = const Color(0xFF38BDF8),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(h.x, h.y), width: 38, height: 68),
            Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFFDE047),
          );
          _drawText(canvas, 'PORTAL', Offset(h.x, h.y - 46), 10, const Color(0xFFF0ABFC));
          break;

        case HazardKind.rollingBoulder:
          // Taş kaya fırlatma oyuğu
          canvas.drawCircle(Offset(h.x, h.y), 18, Paint()..color = const Color(0xFF44403C));
          canvas.drawCircle(Offset(h.x, h.y), 18, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
          break;

        case HazardKind.pendulum:
          final bx = h.x + sin(h.angle) * h.def.orbitRadius;
          final by = h.y + cos(h.angle) * h.def.orbitRadius;
          // Zincir halkaları
          canvas.drawLine(
            Offset(h.x, h.y),
            Offset(bx, by),
            Paint()..color = const Color(0xFF94A3B8)..strokeWidth = 5,
          );
          canvas.drawCircle(Offset(h.x, h.y), 9, Paint()..color = const Color(0xFF475569));
          // Dikenli dev demir gülle
          for (int i = 0; i < 8; i++) {
            final a = i * pi / 4 + h.angle;
            canvas.drawLine(
              Offset(bx, by),
              Offset(bx + cos(a) * 24, by + sin(a) * 24),
              Paint()..color = const Color(0xFFE2E8F0)..strokeWidth = 4..strokeCap = StrokeCap.round,
            );
          }
          canvas.drawCircle(Offset(bx, by), 17, Paint()..color = const Color(0xFF334155));
          canvas.drawCircle(Offset(bx - 5, by - 5), 5, Paint()..color = Colors.white30);
          canvas.drawCircle(Offset(bx, by), 17, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;
      }
    }
  }

  // -------------------------------------------------------------------------
  // 8 ÇEŞİT EŞYA & SÜPER GÜÇ İKSİRLERİ
  // -------------------------------------------------------------------------
  void _drawCollectibles(Canvas canvas) {
    for (final c in engine.collectibles) {
      if (c.collected) continue;
      if (c.def.x < engine.cameraX - 40 ||
          c.def.x > engine.cameraX + LevelBlueprints.viewportWidth + 40) {
        continue;
      }
      final cy = c.def.y + sin(c.bobPhase) * 5.5;
      final center = Offset(c.def.x, cy);

      switch (c.def.kind) {
        case CollectibleKind.star:
          _drawStar(canvas, center, 16, const Color(0xFFFFD54F), _ink);
          break;

        case CollectibleKind.coin:
          // 3D dönen altın sikke!
          canvas.save();
          canvas.translate(center.dx, center.dy);
          final spinW = (0.35 + 0.65 * cos(engine.worldTime * 5 + c.bobPhase).abs());
          canvas.scale(spinW, 1.0);
          canvas.drawCircle(Offset.zero, 11, Paint()..color = const Color(0xFFFFCA3A));
          canvas.drawCircle(Offset.zero, 7, Paint()..color = const Color(0xFFF59E0B));
          canvas.drawCircle(Offset.zero, 11, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _ink);
          canvas.restore();
          break;

        case CollectibleKind.gem:
          canvas.drawCircle(center, 18, Paint()..color = const Color(0xFFEC4899).withValues(alpha: 0.25));
          final diamond = Path()
            ..moveTo(center.dx, center.dy - 15)
            ..lineTo(center.dx + 12, center.dy)
            ..lineTo(center.dx, center.dy + 15)
            ..lineTo(center.dx - 12, center.dy)
            ..close();
          canvas.drawPath(diamond, Paint()..color = const Color(0xFFEC4899));
          canvas.drawPath(
            Path()
              ..moveTo(center.dx, center.dy - 11)
              ..lineTo(center.dx + 6, center.dy - 2)
              ..lineTo(center.dx, center.dy + 2)
              ..lineTo(center.dx - 6, center.dy - 2)
              ..close(),
            Paint()..color = const Color(0xFFFBCFE8),
          );
          canvas.drawPath(diamond, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _ink);
          break;

        case CollectibleKind.heart:
          _drawHeart(canvas, center, 15, const Color(0xFFF43F5E));
          break;

        case CollectibleKind.speedElixir:
          // Parlayan mavi Clash Royale iksir şişesi!
          canvas.drawCircle(center, 22, Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.28));
          canvas.drawCircle(Offset(center.dx, center.dy + 3), 12, Paint()..color = const Color(0xFF0EA5E9));
          canvas.drawCircle(Offset(center.dx - 3, center.dy), 4, Paint()..color = const Color(0xFFBAE6FD));
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(center.dx - 5, center.dy - 15, 10, 8), const Radius.circular(3)),
            Paint()..color = const Color(0xFFD97706),
          );
          canvas.drawCircle(Offset(center.dx, center.dy + 3), 12, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _ink);
          _drawText(canvas, 'HIZ', Offset(center.dx, center.dy - 24), 10, const Color(0xFF7DD3FC));
          break;

        case CollectibleKind.doubleJumpFeather:
          // Altın Kanatlı Zıplama Tüyü!
          canvas.drawCircle(center, 22, Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.28));
          final feather = Path()
            ..moveTo(center.dx - 10, center.dy + 12)
            ..quadraticBezierTo(center.dx - 12, center.dy - 12, center.dx + 12, center.dy - 12)
            ..quadraticBezierTo(center.dx + 10, center.dy + 6, center.dx - 10, center.dy + 12)
            ..close();
          canvas.drawPath(feather, Paint()..color = const Color(0xFFFFD54F));
          canvas.drawPath(feather, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _ink);
          _drawText(canvas, '2x ZIPLAMA', Offset(center.dx, center.dy - 24), 10, const Color(0xFFFDE047));
          break;

        case CollectibleKind.fireSwordOrb:
          // Ateş Kılıcı Enerji Küresi!
          canvas.drawCircle(center, 23, Paint()..color = const Color(0xFFFF6B35).withValues(alpha: 0.32));
          canvas.drawCircle(center, 13, Paint()..color = const Color(0xFFEA580C));
          canvas.drawCircle(center, 8, Paint()..color = const Color(0xFFFEF08A));
          canvas.drawCircle(center, 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _ink);
          _drawText(canvas, 'ATEŞ KILICI', Offset(center.dx, center.dy - 24), 10, const Color(0xFFFDBA74));
          break;

        case CollectibleKind.castleKey:
          canvas.drawCircle(
            center,
            26 + sin(engine.worldTime * 6) * 3,
            Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.28),
          );
          final keyPaint = Paint()..color = const Color(0xFFFFCA3A);
          final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink;
          canvas.drawCircle(Offset(center.dx - 10, center.dy), 10, keyPaint);
          canvas.drawCircle(Offset(center.dx - 10, center.dy), 10, stroke);
          canvas.drawCircle(Offset(center.dx - 10, center.dy), 4, Paint()..color = const Color(0xFF312E81));
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(center.dx - 2, center.dy - 4, 22, 8), const Radius.circular(3)),
            keyPaint,
          );
          canvas.drawRect(Rect.fromLTWH(center.dx + 10, center.dy + 4, 5, 7), keyPaint);
          canvas.drawRect(Rect.fromLTWH(center.dx + 16, center.dy + 4, 5, 5), keyPaint);
          _drawText(canvas, 'ANAHTAR', Offset(center.dx, center.dy - 24), 11, const Color(0xFFFDE047));
          break;
      }
    }
  }

  // -------------------------------------------------------------------------
  // 7 ÇEŞİT 3D GÖLGELİ ÇİZGİ FİLM DÜŞMAN
  // -------------------------------------------------------------------------
  void _drawEnemies(Canvas canvas) {
    for (final e in engine.enemies) {
      if (!e.alive) continue;
      if (e.x + e.w < engine.cameraX - 60 ||
          e.x > engine.cameraX + LevelBlueprints.viewportWidth + 60) {
        continue;
      }
      final cx = e.x + e.w / 2;
      final cy = e.y + e.h / 2;
      final hop = e.def.kind == EnemyKind.mushroomKnight ? 0.0 : sin(e.animTime * 9).abs() * 5;

      // Zemin gölgesi
      if (e.def.kind != EnemyKind.stormBat) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, e.y + e.h - 2), width: e.w * 0.85, height: 10),
          Paint()..color = Colors.black.withValues(alpha: 0.25),
        );
      }

      canvas.save();
      canvas.translate(cx, cy - hop);
      if (!e.facingRight) canvas.scale(-1, 1);

      final flash = e.hurtFlash > 0;
      switch (e.def.kind) {
        case EnemyKind.goblin:
          canvas.drawOval(const Rect.fromLTWH(-20, -18, 40, 38),
              Paint()..color = flash ? Colors.white : const Color(0xFF4ADE80));
          final earL = Path()..moveTo(-18, -8)..lineTo(-30, -14)..lineTo(-16, 2)..close();
          final earR = Path()..moveTo(18, -8)..lineTo(30, -14)..lineTo(16, 2)..close();
          canvas.drawPath(earL, Paint()..color = const Color(0xFF22C55E));
          canvas.drawPath(earR, Paint()..color = const Color(0xFF22C55E));
          canvas.drawRect(const Rect.fromLTWH(-16, 8, 32, 12), Paint()..color = const Color(0xFF92400E));
          // Mini mızrak
          canvas.drawLine(const Offset(14, 12), const Offset(28, -14), Paint()..color = const Color(0xFF78350F)..strokeWidth = 4);
          canvas.drawCircle(const Offset(-6, -4), 6, Paint()..color = const Color(0xFFFEF08A));
          canvas.drawCircle(const Offset(8, -4), 6, Paint()..color = const Color(0xFFFEF08A));
          canvas.drawCircle(const Offset(-4, -4), 3, Paint()..color = _ink);
          canvas.drawCircle(const Offset(10, -4), 3, Paint()..color = _ink);
          canvas.drawOval(const Rect.fromLTWH(-20, -18, 40, 38), Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;

        case EnemyKind.snowSlime:
          final body = RRect.fromRectAndCorners(
            const Rect.fromLTWH(-21, -18, 42, 38),
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),
            bottomLeft: const Radius.circular(10),
            bottomRight: const Radius.circular(10),
          );
          canvas.drawRRect(body, Paint()..color = flash ? Colors.white : const Color(0xFF7DD3FC));
          canvas.drawCircle(const Offset(-8, -10), 5, Paint()..color = Colors.white54);
          canvas.drawCircle(const Offset(-6, -3), 4.5, Paint()..color = _ink);
          canvas.drawCircle(const Offset(9, -3), 4.5, Paint()..color = _ink);
          final nose = Path()..moveTo(2, 1)..lineTo(18, 4)..lineTo(2, 7)..close();
          canvas.drawPath(nose, Paint()..color = const Color(0xFFF97316));
          canvas.drawRRect(body, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;

        case EnemyKind.fireImp:
          final flame = Path()
            ..moveTo(-18, 16)
            ..quadraticBezierTo(-22, -8, 0, -26 - sin(e.animTime * 16) * 3)
            ..quadraticBezierTo(22, -8, 18, 16)
            ..close();
          canvas.drawPath(flame, Paint()..color = flash ? Colors.white : const Color(0xFFF97316));
          canvas.drawCircle(const Offset(0, 2), 14, Paint()..color = const Color(0xFFFDE047));
          canvas.drawCircle(const Offset(-5, 0), 4, Paint()..color = _ink);
          canvas.drawCircle(const Offset(7, 0), 4, Paint()..color = _ink);
          canvas.drawPath(flame, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;

        case EnemyKind.stormBat:
          final flap = sin(e.animTime * 18) * 10;
          final wingL = Path()..moveTo(-10, 0)..lineTo(-28, -14 + flap)..lineTo(-22, 8 + flap * 0.5)..close();
          final wingR = Path()..moveTo(10, 0)..lineTo(28, -14 + flap)..lineTo(22, 8 + flap * 0.5)..close();
          canvas.drawPath(wingL, Paint()..color = const Color(0xFF7C3AED));
          canvas.drawPath(wingR, Paint()..color = const Color(0xFF7C3AED));
          canvas.drawCircle(Offset.zero, 15, Paint()..color = flash ? Colors.white : const Color(0xFF9333EA));
          canvas.drawCircle(const Offset(-5, -2), 4.5, Paint()..color = const Color(0xFFFDE047));
          canvas.drawCircle(const Offset(6, -2), 4.5, Paint()..color = const Color(0xFFFDE047));
          canvas.drawCircle(const Offset(-4, -2), 2, Paint()..color = _ink);
          canvas.drawCircle(const Offset(7, -2), 2, Paint()..color = _ink);
          canvas.drawCircle(Offset.zero, 15, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          break;

        case EnemyKind.mushroomKnight:
          // Zıplayan Mantar Şövalye (benekli mor şapka + mini kalkan!)
          final stem = RRect.fromRectAndRadius(const Rect.fromLTWH(-14, -4, 28, 26), const Radius.circular(8));
          canvas.drawRRect(stem, Paint()..color = flash ? Colors.white : const Color(0xFFFEF3C7));
          canvas.drawRRect(stem, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
          canvas.drawArc(const Rect.fromLTWH(-25, -28, 50, 34), pi, pi, true, Paint()..color = const Color(0xFFA855F7));
          canvas.drawCircle(const Offset(-10, -16), 4.5, Paint()..color = Colors.white);
          canvas.drawCircle(const Offset(8, -18), 5, Paint()..color = Colors.white);
          canvas.drawArc(const Rect.fromLTWH(-25, -28, 50, 34), pi, pi, true, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          canvas.drawCircle(const Offset(-5, 5), 3.4, Paint()..color = _ink);
          canvas.drawCircle(const Offset(7, 5), 3.4, Paint()..color = _ink);
          break;

        case EnemyKind.desertArcher:
          // Kum Mumyası Okçu (sargı bezleri + altın başlık + yay!)
          final body = RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -20, 32, 42), const Radius.circular(10));
          canvas.drawRRect(body, Paint()..color = flash ? Colors.white : const Color(0xFFFEF3C7));
          for (double y = -12; y <= 14; y += 8) {
            canvas.drawLine(Offset(-15, y), Offset(15, y + 2), Paint()..color = const Color(0xFFD97706)..strokeWidth = 2);
          }
          canvas.drawRect(const Rect.fromLTWH(-16, -18, 32, 6), Paint()..color = const Color(0xFFFFCA3A));
          canvas.drawCircle(const Offset(-5, -8), 3.6, Paint()..color = const Color(0xFFEF4444));
          canvas.drawCircle(const Offset(7, -8), 3.6, Paint()..color = const Color(0xFFEF4444));
          // Yay
          canvas.drawArc(const Rect.fromLTWH(8, -14, 16, 28), -1.3, 2.6, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.2..color = const Color(0xFF92400E));
          canvas.drawRRect(body, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          break;

        case EnemyKind.skeletonKnight:
          // Zırhlı İskelet Şövalye (parlayan mavi gözler + boynuzlu miğfer + kılıç!)
          final armor = RRect.fromRectAndRadius(const Rect.fromLTWH(-18, -22, 36, 46), const Radius.circular(10));
          canvas.drawRRect(armor, Paint()..color = flash ? Colors.white : const Color(0xFF475569));
          canvas.drawCircle(const Offset(0, -14), 14, Paint()..color = const Color(0xFFE2E8F0));
          // Boynuzlu miğfer
          canvas.drawArc(const Rect.fromLTWH(-16, -30, 32, 22), pi, pi, true, Paint()..color = const Color(0xFF334155));
          canvas.drawCircle(const Offset(-5, -13), 4, Paint()..color = const Color(0xFF38BDF8));
          canvas.drawCircle(const Offset(7, -13), 4, Paint()..color = const Color(0xFF38BDF8));
          // Zindan kılıcı
          canvas.drawLine(const Offset(18, 8), const Offset(28, -18), Paint()..color = const Color(0xFFCBD5E1)..strokeWidth = 5..strokeCap = StrokeCap.round);
          canvas.drawRRect(armor, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          break;
      }
      canvas.restore();

      if (e.hp < e.maxHp) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(e.x + 6, e.y - 12, e.w - 12, 6), const Radius.circular(3)),
          Paint()..color = Colors.black54,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(e.x + 6, e.y - 12, (e.w - 12) * (e.hp / e.maxHp), 6),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFFEF4444),
        );
      }
    }
  }

  // -------------------------------------------------------------------------
  // PRENSES YAĞMUR (FİNAL BÖLÜM — KRİSTAL KÜRE & KURTARMA ANİMASYONU)
  // -------------------------------------------------------------------------
  void _drawPrincess(Canvas canvas) {
    final p = engine.princess;
    if (p == null) return;

    final bob = p.cageBroken ? 0.0 : sin(p.animTime * 2.8) * 6;
    final px = p.x;
    final py = p.y + bob;

    if (!p.cageBroken) {
      canvas.drawLine(
        Offset(px, 84),
        Offset(px, py - 56),
        Paint()..color = const Color(0xFFFFCA3A)..strokeWidth = 4,
      );
      canvas.drawCircle(Offset(px, 86), 6, Paint()..color = const Color(0xFFFFCA3A));
    }

    canvas.save();
    canvas.translate(px, py);

    final princessImg = sprites?.princessAvatar;
    if (!p.cageBroken && princessImg != null) {
      canvas.drawCircle(Offset.zero, 62, Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.28));
      canvas.drawCircle(Offset.zero, 54, Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.25));
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 50)));
      canvas.drawImageRect(
        princessImg,
        Rect.fromLTWH(0, 0, princessImg.width.toDouble(), princessImg.height.toDouble()),
        Rect.fromCircle(center: Offset.zero, radius: 52),
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
      canvas.drawCircle(Offset.zero, 52, Paint()..style = PaintingStyle.stroke..strokeWidth = 4.2..color = const Color(0xFFFFCA3A));
      canvas.drawCircle(Offset.zero, 55.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0xFFF472B6));
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 44),
        -2.45,
        1.15,
        false,
        Paint()..style = PaintingStyle.stroke..strokeWidth = 4.5..strokeCap = StrokeCap.round..color = Colors.white.withValues(alpha: 0.72),
      );
    } else {
      final hairBack = Path()
        ..moveTo(-20, -14)
        ..quadraticBezierTo(-28, 6, -22, 22)
        ..quadraticBezierTo(-10, 28, 0, 24)
        ..quadraticBezierTo(10, 28, 22, 22)
        ..quadraticBezierTo(28, 6, 20, -14)
        ..close();
      canvas.drawPath(hairBack, Paint()..color = const Color(0xFF6D3B23));
      canvas.drawPath(hairBack, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);

      final skirtRect = const Rect.fromLTWH(-26, 8, 52, 42);
      final skirtPath = Path()
        ..moveTo(-12, 8)
        ..lineTo(12, 8)
        ..quadraticBezierTo(28, 30, 26, 48)
        ..quadraticBezierTo(0, 54, -26, 48)
        ..quadraticBezierTo(-28, 30, -12, 8)
        ..close();
      canvas.drawPath(
        skirtPath,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF38BDF8), Color(0xFFF472B6), Color(0xFF38BDF8)],
          ).createShader(skirtRect),
      );
      final centerPanel = Path()..moveTo(-7, 10)..lineTo(7, 10)..lineTo(13, 49)..quadraticBezierTo(0, 53, -13, 49)..close();
      canvas.drawPath(centerPanel, Paint()..color = const Color(0xFFF472B6));
      canvas.drawPath(skirtPath, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-11, -3, 22, 16), const Radius.circular(6)), Paint()..color = const Color(0xFF38BDF8));
      canvas.drawCircle(const Offset(0, -16), 17, Paint()..color = const Color(0xFFFFD5B8));
      canvas.drawCircle(const Offset(-6, -16), 3.2, Paint()..color = _ink);
      canvas.drawCircle(const Offset(6, -16), 3.2, Paint()..color = _ink);
      canvas.drawCircle(const Offset(0, -16), 17, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = _ink);
      final tiara = Path()..moveTo(-10, -30)..lineTo(-8, -40)..lineTo(-3, -34)..lineTo(0, -43)..lineTo(3, -34)..lineTo(8, -40)..lineTo(10, -30)..close();
      canvas.drawPath(tiara, Paint()..color = const Color(0xFFFFD54F));
      canvas.drawPath(tiara, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = _ink);
    }

    canvas.restore();

    _drawText(canvas, 'Prenses Yağmur', Offset(px, py + 66), 12.5, const Color(0xFFF9A8D4));
    if (p.cheerTimer > 0) {
      _drawSpeechBubble(
        canvas,
        Offset(p.cageBroken ? px : px - 120, p.cageBroken ? py - 58 : py - 18),
        p.cheerText,
        const Color(0xFFFDF2F8),
      );
    }
  }

  // -------------------------------------------------------------------------
  // FİNAL BOSS: KRAL KALİKO (SADECE 8. BÖLÜM!)
  // -------------------------------------------------------------------------
  void _drawBoss(Canvas canvas) {
    final b = engine.boss;
    if (b == null) return;

    if (b.action == BossAction.megaPounceWindup) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(b.targetX + 56, LevelBlueprints.groundY - 4), width: 110, height: 22),
        Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.45),
      );
      _drawText(canvas, 'DİKKAT!', Offset(b.targetX + 56, LevelBlueprints.groundY - 26), 14, const Color(0xFFFDE047));
    }

    final cx = b.x + CalicoBossState.width / 2;
    final bottomY = b.y + CalicoBossState.height;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, LevelBlueprints.groundY - 2), width: 102, height: 18),
      Paint()..color = Colors.black.withValues(alpha: 0.34),
    );

    canvas.save();
    canvas.translate(cx, bottomY);

    double scaleX = b.facingRight ? -1.0 : 1.0;
    double scaleY = 1.0;
    double rot = 0.0;

    if (b.isDefeated) {
      final settle = min(1.0, b.defeatTime * 1.4);
      scaleY = 1.0 - settle * 0.22;
      scaleX = (b.facingRight ? -1.0 : 1.0) * (1.0 + settle * 0.12);
      rot = sin(b.defeatTime * 5) * 0.07 * (1.0 - settle * 0.6);
    } else if (b.action == BossAction.megaPounceWindup) {
      scaleX *= 1.16;
      scaleY = 0.82;
    } else if (b.action == BossAction.exhausted) {
      scaleY = 0.94 + sin(b.animTime * 9) * 0.04;
    } else {
      scaleY = 1.0 + sin(b.animTime * 4.5) * 0.035;
    }

    canvas.rotate(rot);
    canvas.scale(scaleX, scaleY);

    final bossImg = sprites?.calicoBoss;
    const drawW = 132.0;
    const drawH = 152.0;
    final dst = const Rect.fromLTWH(-drawW / 2, -drawH + 6, drawW, drawH);

    if (bossImg != null) {
      final paint = Paint()..filterQuality = FilterQuality.high;
      if (b.hurtFlash > 0) {
        paint.colorFilter = const ColorFilter.mode(Color(0xAAFFFFFF), BlendMode.srcATop);
      }
      canvas.drawImageRect(
        bossImg,
        Rect.fromLTWH(0, 0, bossImg.width.toDouble(), bossImg.height.toDouble()),
        dst,
        paint,
      );
    } else {
      canvas.drawOval(const Rect.fromLTWH(-46, -120, 92, 118), Paint()..color = const Color(0xFFFFF8F0));
    }
    canvas.restore();

    if (b.isDefeated) {
      final haloCenter = Offset(cx, b.y + 18);
      canvas.drawOval(
        Rect.fromCenter(center: haloCenter, width: 76, height: 20),
        Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFFFFF59D).withValues(alpha: 0.75),
      );
      for (int i = 0; i < 3; i++) {
        final a = b.defeatTime * 4.2 + i * (2 * pi / 3);
        _drawStar(canvas, Offset(haloCenter.dx + cos(a) * 38, haloCenter.dy + sin(a) * 10), 9, const Color(0xFFFFD54F), _ink);
      }
    }

    if (b.speechBubble != null) {
      _drawSpeechBubble(canvas, Offset(cx, b.y - 22), b.speechBubble!, const Color(0xFFFFFBEB));
    }
  }

  // -------------------------------------------------------------------------
  // ŞÖVALYE YAĞIZ (HAYALET İZ + ATEŞ KILICI + ÇİFT ZIPLAMA + AY-YILDIZ KALKANI)
  // -------------------------------------------------------------------------
  void _drawPlayer(Canvas canvas) {
    final p = engine.player;
    final knightImg = sprites?.knight;

    // 1. Hız İksiri mavi hayalet izleri (Afterimages!)
    if (knightImg != null) {
      for (final g in p.afterimages) {
        final alpha = (g.life / g.maxLife).clamp(0.0, 1.0) * 0.42;
        canvas.save();
        canvas.translate(g.x + PlayerState.width / 2, g.y + PlayerState.height);
        canvas.scale(g.facingRight ? 1.0 : -1.0, 1.0);
        canvas.drawImageRect(
          knightImg,
          Rect.fromLTWH(0, 0, knightImg.width.toDouble(), knightImg.height.toDouble()),
          const Rect.fromLTWH(-43, -92, 86, 98),
          Paint()
            ..colorFilter = ColorFilter.mode(
              g.color.withValues(alpha: alpha),
              BlendMode.srcATop,
            )
            ..color = Colors.white.withValues(alpha: alpha),
        );
        canvas.restore();
      }
    }

    if (p.invulnTimer > 0 && ((p.invulnTimer * 16).floor().isEven)) {
      return;
    }

    final cx = p.x + PlayerState.width / 2;
    final bottomY = p.y + PlayerState.height;

    if (p.onGround) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, bottomY - 1), width: 48, height: 11),
        Paint()..color = Colors.black.withValues(alpha: 0.28),
      );
    }

    // Aktif Ateş Kılıcı / Çift Zıplama halesi
    if (p.hasFireSword) {
      canvas.drawCircle(
        Offset(cx, p.y + PlayerState.height / 2),
        44,
        Paint()..color = const Color(0xFFFF6B35).withValues(alpha: 0.18),
      );
    }
    if (p.hasDoubleJump) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawCircle(
          Offset(cx + side * 24, bottomY - 10 + sin(engine.worldTime * 10) * 3),
          5,
          Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.8),
        );
      }
    }

    canvas.save();
    canvas.translate(cx, bottomY);

    final runBob = p.onGround && p.vx.abs() > 25 ? sin(p.runAnimTime * 11).abs() * 5.0 : 0.0;
    final runTilt = p.onGround && p.vx.abs() > 25 ? sin(p.runAnimTime * 11) * 0.07 : 0.0;
    canvas.translate(0, -runBob);
    canvas.rotate(runTilt);
    canvas.scale((p.facingRight ? 1.0 : -1.0) * p.squashX, p.squashY);

    const drawW = 86.0;
    const drawH = 98.0;
    final dst = const Rect.fromLTWH(-drawW / 2, -drawH + 6, drawW, drawH);

    if (knightImg != null) {
      canvas.drawImageRect(
        knightImg,
        Rect.fromLTWH(0, 0, knightImg.width.toDouble(), knightImg.height.toDouble()),
        dst,
        Paint()..filterQuality = FilterQuality.high,
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-22, -66, 44, 66), const Radius.circular(10)),
        Paint()..color = const Color(0xFFDC2626),
      );
    }

    if (p.attackTimer > 0) {
      final prog = 1.0 - (p.attackTimer / 0.25);
      final arcRect = const Rect.fromLTWH(-8, -76, 102, 80);
      canvas.drawArc(
        arcRect,
        -1.35 + prog * 0.65,
        1.75,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (p.hasFireSword ? 18 : 14) * (1.0 - prog * 0.5)
          ..strokeCap = StrokeCap.round
          ..color = (p.hasFireSword ? const Color(0xFFFF6B35) : const Color(0xFFFFD54F))
              .withValues(alpha: 0.88),
      );
      canvas.drawArc(
        arcRect,
        -1.25 + prog * 0.65,
        1.5,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1.0 - prog * 0.4)
          ..strokeCap = StrokeCap.round
          ..color = p.hasFireSword ? const Color(0xFFFEF08A) : Colors.white,
      );
    }

    canvas.restore();

    if (p.isShieldActive || p.shieldFlashTimer > 0) {
      final center = Offset(cx, p.y + PlayerState.height * 0.48);
      final alpha = p.shieldFlashTimer > 0 ? 0.55 : 0.28;
      canvas.drawCircle(center, 48, Paint()..color = const Color(0xFFEF4444).withValues(alpha: alpha));
      canvas.drawCircle(center, 48, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..color = const Color(0xFFFFCA3A));
      final dir = p.facingRight ? 1.0 : -1.0;
      final sc = Offset(center.dx + dir * 24, center.dy);
      final cres = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: sc, radius: 11)),
        Path()..addOval(Rect.fromCircle(center: Offset(sc.dx + dir * 4, sc.dy), radius: 9)),
      );
      canvas.drawPath(cres, Paint()..color = Colors.white.withValues(alpha: 0.9));
    }
  }

  // -------------------------------------------------------------------------
  // MERMİLER, PARÇACIKLAR & METİNLER
  // -------------------------------------------------------------------------
  void _drawProjectiles(Canvas canvas) {
    for (final pr in engine.projectiles) {
      canvas.save();
      canvas.translate(pr.x, pr.y);
      canvas.rotate(pr.spin);

      switch (pr.kind) {
        case ProjectileKind.snowball:
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..color = const Color(0xFFE0F2FE));
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0xFF0284C7));
          break;
        case ProjectileKind.fireball:
          canvas.drawCircle(Offset.zero, pr.radius + 3, Paint()..color = pr.fromPlayer ? const Color(0xFF38BDF8) : const Color(0xFFEA580C));
          canvas.drawCircle(Offset.zero, pr.radius * 0.65, Paint()..color = const Color(0xFFFEF08A));
          break;
        case ProjectileKind.yarnBall:
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..color = const Color(0xFFEC4899));
          final stripe = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFFBCFE8);
          canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: pr.radius * 0.72), -1, 2.2, false, stripe);
          canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: pr.radius * 0.45), 1.4, 2.4, false, stripe);
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          break;
        case ProjectileKind.fishBone:
          final bonePaint = Paint()..color = pr.fromPlayer ? const Color(0xFF38BDF8) : Colors.white..strokeWidth = 3.2..strokeCap = StrokeCap.round;
          canvas.drawLine(const Offset(-14, 0), const Offset(14, 0), bonePaint);
          canvas.drawLine(const Offset(-6, -8), const Offset(-6, 8), bonePaint);
          canvas.drawLine(const Offset(2, -9), const Offset(2, 9), bonePaint);
          canvas.drawLine(const Offset(9, -6), const Offset(9, 6), bonePaint);
          canvas.drawCircle(const Offset(-13, 0), 4, Paint()..color = bonePaint.color);
          break;
        case ProjectileKind.shockwave:
          canvas.rotate(-pr.spin);
          final wave = Path()..moveTo(-16, 12)..quadraticBezierTo(0, -18, 16, 12)..close();
          canvas.drawPath(wave, Paint()..color = const Color(0xFFFFCA3A));
          canvas.drawPath(wave, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
          break;
        case ProjectileKind.arrow:
          canvas.rotate(-pr.spin);
          final dir = pr.vx >= 0 ? 1.0 : -1.0;
          canvas.scale(dir, 1);
          canvas.drawLine(const Offset(-14, 0), const Offset(12, 0), Paint()..color = pr.fromPlayer ? const Color(0xFF38BDF8) : const Color(0xFFFDE68A)..strokeWidth = 3.6);
          final tip = Path()..moveTo(16, 0)..lineTo(8, -5)..lineTo(8, 5)..close();
          canvas.drawPath(tip, Paint()..color = Colors.white);
          break;
        case ProjectileKind.boulder:
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..color = const Color(0xFF78716C));
          canvas.drawCircle(const Offset(-6, -5), 5, Paint()..color = const Color(0xFFA8A29E));
          canvas.drawCircle(const Offset(6, 6), 4, Paint()..color = const Color(0xFF57534E));
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;
        case ProjectileKind.swordWave:
          canvas.rotate(-pr.spin);
          final dir = pr.vx >= 0 ? 1.0 : -1.0;
          canvas.scale(dir, 1);
          canvas.drawArc(
            const Rect.fromLTWH(-18, -22, 34, 44),
            -1.2,
            2.4,
            false,
            Paint()..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round..color = const Color(0xFFFF6B35),
          );
          canvas.drawArc(
            const Rect.fromLTWH(-14, -18, 28, 36),
            -1.1,
            2.2,
            false,
            Paint()..style = PaintingStyle.stroke..strokeWidth = 4.5..strokeCap = StrokeCap.round..color = const Color(0xFFFEF08A),
          );
          break;
      }
      canvas.restore();
    }
  }

  void _drawParticles(Canvas canvas) {
    for (final p in engine.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      if (p.isHeart) {
        _drawHeart(canvas, Offset(p.x, p.y), p.size * (0.6 + alpha * 0.4), p.color.withValues(alpha: alpha));
      } else if (p.isStar) {
        _drawStar(canvas, Offset(p.x, p.y), p.size, p.color.withValues(alpha: alpha), _ink.withValues(alpha: alpha));
      } else {
        canvas.drawCircle(Offset(p.x, p.y), p.size * alpha, Paint()..color = p.color.withValues(alpha: alpha));
      }
    }
  }

  void _drawFloatingTexts(Canvas canvas) {
    for (final f in engine.floatingTexts) {
      final alpha = (f.life / f.maxLife).clamp(0.0, 1.0);
      _drawText(canvas, f.text, Offset(f.x, f.y), 15, f.color.withValues(alpha: alpha));
    }
  }

  void _drawWindOverlay(Canvas canvas) {
    if (engine.windWarning == 0 && engine.windForce == 0) return;
    final isLeft = (engine.windWarning != 0 ? engine.windWarning : engine.windForce) < 0;
    final blowing = engine.windForce != 0;

    if (blowing) {
      final streakPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.25)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final y = 90.0 + i * 48;
        final x = ((i * 190.0 + engine.worldTime * (isLeft ? -520 : 520)) % 1040) - 40;
        canvas.drawLine(Offset(x, y), Offset(x + 74, y), streakPaint);
      }
    }

    final badgeText = blowing
        ? (isLeft ? '◀◀ FIRTINA RÜZGARI! (KALKAN TUT)' : 'FIRTINA RÜZGARI! (KALKAN TUT) ▶▶')
        : (isLeft ? '◀ Rüzgar Geliyor!' : 'Rüzgar Geliyor! ▶');
    _drawText(
      canvas,
      badgeText,
      const Offset(LevelBlueprints.viewportWidth / 2, 92),
      15,
      blowing ? const Color(0xFFFDE047) : const Color(0xFFDDD6FE),
    );
  }

  void _drawStar(Canvas canvas, Offset center, double r, Color fill, Color stroke) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final a = (i * pi / 5) - pi / 2;
      final rr = i.isEven ? r : r * 0.46;
      final pt = Offset(center.dx + cos(a) * rr, center.dy + sin(a) * rr);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = stroke);
  }

  void _drawHeart(Canvas canvas, Offset c, double s, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.72)
      ..cubicTo(c.dx - s * 1.1, c.dy + s * 0.1, c.dx - s * 0.9, c.dy - s * 0.85, c.dx, c.dy - s * 0.25)
      ..cubicTo(c.dx + s * 0.9, c.dy - s * 0.85, c.dx + s * 1.1, c.dy + s * 0.1, c.dx, c.dy + s * 0.72)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..color = _ink);
  }

  void _drawSpeechBubble(Canvas canvas, Offset center, String text, Color bg) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: _ink, fontSize: 12, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 190);

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: tp.width + 20, height: tp.height + 12),
      const Radius.circular(12),
    );
    canvas.drawRRect(rect, Paint()..color = bg);
    canvas.drawRRect(rect, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _ink);
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _drawText(Canvas canvas, String text, Offset center, double size, Color color) {
    final strokeTp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.5
            ..strokeJoin = StrokeJoin.round
            ..color = _ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final fillTp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final pos = Offset(center.dx - fillTp.width / 2, center.dy - fillTp.height / 2);
    strokeTp.paint(canvas, pos);
    fillTp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant GameCanvasPainter oldDelegate) =>
      oldDelegate.engine != engine || oldDelegate.sprites != sprites;
}
