import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/sprite_loader.dart';
import '../../../../domain/levels/level_blueprints.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/level_config.dart';
import '../view_models/game_engine.dart';

/// Renders the entire 960x540 Clash Royale-style cartoon world at 60fps.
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
    // Scale virtual 960x540 viewport to cover cleanly while preserving aspect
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

    // Screen shake offset
    if (engine.shakeTimer > 0) {
      final sx = sin(engine.worldTime * 55) * engine.shakeIntensity * (engine.shakeTimer * 4).clamp(0.0, 1.0);
      final sy = cos(engine.worldTime * 48) * engine.shakeIntensity * (engine.shakeTimer * 4).clamp(0.0, 1.0);
      canvas.translate(sx, sy);
    }

    // 1. Parallax Sky & Biome Scenery
    _drawBackground(canvas);

    // 2. World-space camera layer
    canvas.save();
    canvas.translate(-engine.cameraX, 0);

    _drawBottomPitDecoration(canvas);
    _drawPlatforms(canvas);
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

    // 3. Screen-space Wind Indicator (Level 4 & Level 5 Purr Gust)
    _drawWindOverlay(canvas);

    canvas.restore();
  }

  // -------------------------------------------------------------------------
  // BACKGROUNDS (5 DISTINCT BIOMES IN CLASH ROYALE COLORFUL CARTOON STYLE)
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
              colors: [Color(0xFF38BDF8), Color(0xFF93E5FF), Color(0xFFDCFCE7)],
            ).createShader(rect),
        );
        // Bright sunny orb
        canvas.drawCircle(
          const Offset(820, 86),
          46,
          Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.4),
        );
        canvas.drawCircle(
          const Offset(820, 86),
          32,
          Paint()..color = const Color(0xFFFFD54F),
        );
        // Puffy Clash Royale clouds
        for (int i = 0; i < 6; i++) {
          final cx = ((i * 220.0 - cam * 0.14 + t * 10) % 1140) - 90;
          final cy = 62.0 + (i % 3) * 34;
          _drawCloud(canvas, cx, cy, 1.0 - (i % 2) * 0.18, Colors.white);
        }
        // Rolling emerald cartoon hills
        _drawHills(canvas, cam * 0.25, 365, const Color(0xFF4ADE80), 42);
        _drawHills(canvas, cam * 0.42, 405, const Color(0xFF22C55E), 32);
        // Distant Clash Royale Castle Towers with Turkish banners
        for (int i = 0; i < 3; i++) {
          final tx = 240.0 + i * 440.0 - cam * 0.32;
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
              colors: [Color(0xFF0284C7), Color(0xFF7DD3FC), Color(0xFFE0F2FE)],
            ).createShader(rect),
        );
        // Snowy mountains
        _drawMountains(canvas, cam * 0.2, const Color(0xFF38BDF8), const Color(0xFFF0F9FF));
        _drawMountains(canvas, cam * 0.35 + 140, const Color(0xFF0EA5E9), const Color(0xFFFFFFFF));
        // Drifting snowflakes
        final snowPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
        for (int i = 0; i < 34; i++) {
          final sx = ((i * 73.0 + t * (22 + (i % 5) * 6) - cam * 0.25) % 980);
          final sy = ((i * 47.0 + t * (45 + (i % 4) * 10)) % 540);
          canvas.drawCircle(Offset(sx, sy), 2.2 + (i % 3), snowPaint);
        }
        break;

      case LevelBiome.lava:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2B0B1E), Color(0xFF7F1D1D), Color(0xFFEA580C)],
            ).createShader(rect),
        );
        // Volcanic cave pillars in parallax
        final pillarPaint = Paint()..color = const Color(0xFF3F1320);
        for (int i = 0; i < 6; i++) {
          final px = ((i * 230.0 - cam * 0.3) % 1200) - 80;
          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(px, 0, 74, 460), const Radius.circular(18)),
            pillarPaint,
          );
          // Glowing magma waterfall strip inside alternate pillars
          if (i.isEven) {
            canvas.drawRect(
              Rect.fromLTWH(px + 28, 90, 18, 370),
              Paint()..color = const Color(0xFFFB923C).withValues(alpha: 0.55),
            );
          }
        }
        // Rising embers
        for (int i = 0; i < 24; i++) {
          final ex = (i * 89.0 - cam * 0.2 + sin(t * 2 + i) * 18) % 960;
          final ey = 540 - ((i * 53.0 + t * (55 + (i % 4) * 14)) % 540);
          canvas.drawCircle(
            Offset(ex, ey),
            2.5 + (i % 3),
            Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.78),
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
              colors: [Color(0xFF1E1B4B), Color(0xFF4338CA), Color(0xFF6366F1)],
            ).createShader(rect),
        );
        // Periodic cartoon lightning glow
        if (sin(t * 3.1) > 0.94) {
          canvas.drawRect(
            rect,
            Paint()..color = const Color(0xFFE0E7FF).withValues(alpha: 0.22),
          );
        }
        for (int i = 0; i < 6; i++) {
          final cx = ((i * 210.0 - cam * 0.18 + t * 28) % 1160) - 90;
          final cy = 58.0 + (i % 3) * 44;
          _drawCloud(canvas, cx, cy, 1.15, const Color(0xFF312E81));
        }
        for (int i = 0; i < 3; i++) {
          final tx = 180.0 + i * 420.0 - cam * 0.28;
          _drawBgTower(canvas, tx, 250, withTurkishBanner: false);
        }
        break;

      case LevelBiome.bossCastle:
        // Grand Royal Throne Room for Final Boss Kral Kaliko!
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF3B1347), Color(0xFF5B1B4C), Color(0xFF7C2D3B)],
            ).createShader(rect),
        );
        // Grand arched stained glass windows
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
        // Marble columns + Crimson Turkish Ay-Yıldız Banners!
        for (final bx in [54.0, 304.0, 574.0, 912.0]) {
          canvas.drawRect(
            Rect.fromLTWH(bx - 16, 0, 32, 450),
            Paint()..color = const Color(0xFF4A1D52),
          );
          _drawTurkishBanner(canvas, bx, 96, 32, 92);
        }
        // Royal red plush carpet along throne floor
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
    canvas.drawRect(body, Paint()..color = const Color(0xFFD6CFC7));
    canvas.drawRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF6B5B53),
    );
    // Pointed royal blue roof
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
    final path = Path()
      ..moveTo(cx - w / 2, topY)
      ..lineTo(cx + w / 2, topY)
      ..lineTo(cx + w / 2, topY + h - 10)
      ..lineTo(cx, topY + h)
      ..lineTo(cx - w / 2, topY + h - 10)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFDC2626));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = const Color(0xFFFFCA3A),
    );
    // Mini white crescent & dot star
    final cy = topY + h * 0.42;
    final cr = w * 0.26;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: Offset(cx - 2, cy), radius: cr)),
      Path()..addOval(Rect.fromCircle(center: Offset(cx + 1.5, cy), radius: cr * 0.78)),
    );
    canvas.drawPath(crescent, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(cx + cr * 0.85, cy), cr * 0.28, Paint()..color = Colors.white);
  }

  void _drawBottomPitDecoration(Canvas canvas) {
    if (engine.level.biome == LevelBiome.lava) {
      // Glowing magma floor along bottom of Level 3
      final lavaRect = Rect.fromLTWH(0, 502, engine.level.worldWidth, 50);
      canvas.drawRect(
        lavaRect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFDE047), Color(0xFFF97316), Color(0xFFDC2626)],
          ).createShader(lavaRect),
      );
    } else if (engine.level.biome == LevelBiome.meadow) {
      // Sparkling royal moat water at bottom of Level 1
      canvas.drawRect(
        Rect.fromLTWH(0, 512, engine.level.worldWidth, 40),
        Paint()..color = const Color(0xFF0EA5E9).withValues(alpha: 0.75),
      );
    }
  }

  // -------------------------------------------------------------------------
  // PLATFORMS
  // -------------------------------------------------------------------------
  void _drawPlatforms(Canvas canvas) {
    for (final p in engine.platforms) {
      if (p.broken) continue;

      final shakeX = p.triggered ? sin(engine.worldTime * 48) * 3.5 : 0.0;
      final r = Rect.fromLTWH(p.x + shakeX, p.y, p.def.w, p.def.h);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(12));

      Color bodyColor;
      Color topColor;
      switch (p.def.kind) {
        case PlatformKind.ice:
          bodyColor = const Color(0xFF38BDF8);
          topColor = const Color(0xFFE0F2FE);
          break;
        case PlatformKind.crumblingIce:
          bodyColor = p.triggered ? const Color(0xFF7DD3FC) : const Color(0xFF60A5FA);
          topColor = Colors.white;
          break;
        case PlatformKind.stoneCastle:
          bodyColor = engine.level.biome == LevelBiome.lava
              ? const Color(0xFF57534E)
              : engine.level.biome == LevelBiome.bossCastle
                  ? const Color(0xFF78350F)
                  : const Color(0xFF64748B);
          topColor = engine.level.biome == LevelBiome.bossCastle
              ? const Color(0xFFF59E0B)
              : const Color(0xFFCBD5E1);
          break;
        case PlatformKind.movingHorizontal:
        case PlatformKind.movingVertical:
          bodyColor = const Color(0xFFB45309);
          topColor = const Color(0xFFFCD34D);
          break;
        case PlatformKind.solid:
          bodyColor = engine.level.biome == LevelBiome.ice
              ? const Color(0xFF475569)
              : const Color(0xFF92400E);
          topColor = engine.level.biome == LevelBiome.ice
              ? const Color(0xFFE0F2FE)
              : const Color(0xFF4ADE80);
          break;
      }

      // Main block fill
      canvas.drawRRect(rr, Paint()..color = bodyColor);

      // Stone brick texture lines
      final brickPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.14)
        ..strokeWidth = 2;
      for (double bx = r.left + 32; bx < r.right - 16; bx += 42) {
        canvas.drawLine(Offset(bx, r.top + 14), Offset(bx, min(r.bottom, r.top + 56)), brickPaint);
      }

      // Chunky top cap (grass / ice / golden wood)
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(r.left, r.top, r.width, min(16.0, r.height * 0.55)),
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
        ),
        Paint()..color = topColor,
      );

      // Crack lines on crumbling ice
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

      // Bold Clash Royale cartoon outline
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
  // GOAL CASTLE GATE (LEVELS 1-4)
  // -------------------------------------------------------------------------
  void _drawGoalGate(Canvas canvas) {
    if (engine.level.isBossLevel) return;
    final gx = engine.level.goalX;
    final gy = engine.level.goalY;
    final locked = engine.level.requiresKey && !engine.hasCastleKey;

    // Stone castle frame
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

    // Inner portal / wooden door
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

    // Floating Turkish flag crown atop the goal gate
    _drawTurkishBanner(canvas, gx, gy - 165, 28, 42);

    // Lock icon if Level 4 key not yet found
    if (locked) {
      canvas.drawCircle(
        Offset(gx, gy - 54),
        16,
        Paint()..color = const Color(0xFFFBBF24),
      );
      canvas.drawCircle(
        Offset(gx, gy - 54),
        16,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = _ink,
      );
      _drawText(canvas, 'KİLİTLİ', Offset(gx, gy - 142), 12, const Color(0xFFFDE047));
    } else {
      final bob = sin(engine.worldTime * 5) * 5;
      _drawText(canvas, 'KAPI AÇIK!', Offset(gx, gy - 142 + bob), 12, const Color(0xFF86EFAC));
    }
  }

  // -------------------------------------------------------------------------
  // HAZARDS
  // -------------------------------------------------------------------------
  void _drawHazards(Canvas canvas) {
    for (final h in engine.hazards) {
      switch (h.def.kind) {
        case HazardKind.springPad:
          final bounce = h.springAnim * 8;
          // Spring coil base
          canvas.drawRect(
            Rect.fromLTWH(h.x + 14, h.y + 8 - bounce, h.def.w - 28, 12 + bounce),
            Paint()..color = const Color(0xFFF59E0B),
          );
          // Bouncy cute red-and-white mushroom/royal cushion cap
          final cap = RRect.fromRectAndRadius(
            Rect.fromLTWH(h.x, h.y - bounce, h.def.w, 14),
            const Radius.circular(10),
          );
          canvas.drawRRect(cap, Paint()..color = const Color(0xFFEF4444));
          canvas.drawCircle(Offset(h.x + 14, h.y + 7 - bounce), 3.5, Paint()..color = Colors.white);
          canvas.drawCircle(Offset(h.x + h.def.w - 14, h.y + 7 - bounce), 3.5, Paint()..color = Colors.white);
          canvas.drawRRect(
            cap,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..color = _ink,
          );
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
            canvas.drawPath(
              tri,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.6
                ..color = _ink,
            );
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
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.8
              ..color = const Color(0xFF0369A1),
          );
          if (h.icicleShaking) {
            _drawText(canvas, '!', Offset(h.x + h.def.w / 2, h.y - 16), 20, const Color(0xFFFEE2E2));
          }
          break;

        case HazardKind.lavaGeyser:
          if (h.warning) {
            final pulse = 8 + sin(engine.worldTime * 22).abs() * 8;
            canvas.drawCircle(
              Offset(h.x + h.def.w / 2, h.y - 12),
              pulse,
              Paint()..color = const Color(0xFFFDE047),
            );
            _drawText(canvas, '!', Offset(h.x + h.def.w / 2, h.y - 38), 18, const Color(0xFFFDE047));
          }
          if (h.active && h.activeHeight > 4) {
            final gRect = Rect.fromLTWH(
              h.x + 6,
              h.y - h.activeHeight,
              h.def.w - 12,
              h.activeHeight,
            );
            canvas.drawRRect(
              RRect.fromRectAndCorners(
                gRect,
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
              ),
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
          // Center stone hub
          canvas.drawCircle(Offset(h.x, h.y), 12, Paint()..color = const Color(0xFF44403C));
          canvas.drawCircle(
            Offset(h.x, h.y),
            12,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = _ink,
          );
          for (final offset in [0.0, pi]) {
            final ox = h.x + cos(h.angle + offset) * h.def.orbitRadius;
            final oy = h.y + sin(h.angle + offset) * h.def.orbitRadius;
            canvas.drawLine(
              Offset(h.x, h.y),
              Offset(ox, oy),
              Paint()
                ..color = const Color(0xFFF97316).withValues(alpha: 0.5)
                ..strokeWidth = 4,
            );
            canvas.drawCircle(Offset(ox, oy), 15, Paint()..color = const Color(0xFFEA580C));
            canvas.drawCircle(Offset(ox, oy), 9, Paint()..color = const Color(0xFFFEF08A));
          }
          break;

        case HazardKind.electricGate:
          // Top and bottom Tesla emitters
          for (final ey in [h.y, h.y + h.def.h - 14]) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(h.x - 4, ey, h.def.w + 8, 14), const Radius.circular(6)),
              Paint()..color = const Color(0xFF475569),
            );
          }
          if (h.active) {
            final bolt = Path()..moveTo(h.x + h.def.w / 2, h.y + 12);
            for (double y = h.y + 24; y < h.y + h.def.h - 12; y += 16) {
              final jitter = sin(engine.worldTime * 50 + y) * 7;
              bolt.lineTo(h.x + h.def.w / 2 + jitter, y);
            }
            bolt.lineTo(h.x + h.def.w / 2, h.y + h.def.h - 12);
            canvas.drawPath(
              bolt,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 7
                ..color = const Color(0xFF38BDF8).withValues(alpha: 0.55),
            );
            canvas.drawPath(
              bolt,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3.2
                ..color = const Color(0xFFE0F2FE),
            );
          } else if (h.warning) {
            canvas.drawLine(
              Offset(h.x + h.def.w / 2, h.y + 14),
              Offset(h.x + h.def.w / 2, h.y + h.def.h - 14),
              Paint()
                ..color = const Color(0xFFFDE047).withValues(alpha: 0.65)
                ..strokeWidth = 2.5,
            );
          }
          break;
      }
    }
  }

  // -------------------------------------------------------------------------
  // COLLECTIBLES (STARS, HEARTS, GOLDEN CASTLE KEY)
  // -------------------------------------------------------------------------
  void _drawCollectibles(Canvas canvas) {
    for (final c in engine.collectibles) {
      if (c.collected) continue;
      final cy = c.def.y + sin(c.bobPhase) * 6;
      final center = Offset(c.def.x, cy);

      switch (c.def.kind) {
        case CollectibleKind.star:
          _drawStar(canvas, center, 16, const Color(0xFFFFD54F), _ink);
          break;
        case CollectibleKind.heart:
          _drawHeart(canvas, center, 15, const Color(0xFFF43F5E));
          break;
        case CollectibleKind.castleKey:
          // Radiant golden halo + ornate Castle Key!
          canvas.drawCircle(
            center,
            26 + sin(engine.worldTime * 6) * 3,
            Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.28),
          );
          final keyPaint = Paint()..color = const Color(0xFFFFCA3A);
          final stroke = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8
            ..color = _ink;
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
  // CARTOON ENEMIES (GOBLIN, SNOW SLIME, FIRE IMP, STORM BAT)
  // -------------------------------------------------------------------------
  void _drawEnemies(Canvas canvas) {
    for (final e in engine.enemies) {
      if (!e.alive) continue;
      final cx = e.x + e.w / 2;
      final cy = e.y + e.h / 2;
      final hop = sin(e.animTime * 9).abs() * 5;

      canvas.save();
      canvas.translate(cx, cy - hop);
      if (!e.facingRight) canvas.scale(-1, 1);

      final flash = e.hurtFlash > 0;
      switch (e.def.kind) {
        case EnemyKind.goblin:
          // Cheeky Clash Royale green goblin
          canvas.drawOval(const Rect.fromLTWH(-20, -18, 40, 38),
              Paint()..color = flash ? Colors.white : const Color(0xFF4ADE80));
          // Pointy goblin ears
          final earL = Path()..moveTo(-18, -8)..lineTo(-30, -14)..lineTo(-16, 2)..close();
          final earR = Path()..moveTo(18, -8)..lineTo(30, -14)..lineTo(16, 2)..close();
          canvas.drawPath(earL, Paint()..color = const Color(0xFF22C55E));
          canvas.drawPath(earR, Paint()..color = const Color(0xFF22C55E));
          // Brown tunic belt
          canvas.drawRect(const Rect.fromLTWH(-16, 8, 32, 12), Paint()..color = const Color(0xFF92400E));
          // Big cartoon eyes
          canvas.drawCircle(const Offset(-6, -4), 6, Paint()..color = const Color(0xFFFEF08A));
          canvas.drawCircle(const Offset(8, -4), 6, Paint()..color = const Color(0xFFFEF08A));
          canvas.drawCircle(const Offset(-4, -4), 3, Paint()..color = _ink);
          canvas.drawCircle(const Offset(10, -4), 3, Paint()..color = _ink);
          // Outline
          canvas.drawOval(
            const Rect.fromLTWH(-20, -18, 40, 38),
            Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink,
          );
          break;

        case EnemyKind.snowSlime:
          // Bouncy cute frosty slime
          final body = RRect.fromRectAndCorners(
            const Rect.fromLTWH(-21, -18, 42, 38),
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),
            bottomLeft: const Radius.circular(10),
            bottomRight: const Radius.circular(10),
          );
          canvas.drawRRect(body, Paint()..color = flash ? Colors.white : const Color(0xFF7DD3FC));
          canvas.drawCircle(const Offset(-6, -3), 4.5, Paint()..color = _ink);
          canvas.drawCircle(const Offset(9, -3), 4.5, Paint()..color = _ink);
          // Cute orange carrot nose
          final nose = Path()..moveTo(2, 1)..lineTo(18, 4)..lineTo(2, 7)..close();
          canvas.drawPath(nose, Paint()..color = const Color(0xFFF97316));
          canvas.drawRRect(body, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;

        case EnemyKind.fireImp:
          // Cute glowing Fire Spirit (Clash Royale Fire Spirit vibe!)
          final flame = Path()
            ..moveTo(-18, 16)
            ..quadraticBezierTo(-22, -8, 0, -24)
            ..quadraticBezierTo(22, -8, 18, 16)
            ..close();
          canvas.drawPath(flame, Paint()..color = flash ? Colors.white : const Color(0xFFF97316));
          canvas.drawCircle(const Offset(0, 2), 14, Paint()..color = const Color(0xFFFDE047));
          canvas.drawCircle(const Offset(-5, 0), 4, Paint()..color = _ink);
          canvas.drawCircle(const Offset(7, 0), 4, Paint()..color = _ink);
          canvas.drawPath(flame, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = _ink);
          break;

        case EnemyKind.stormBat:
          // Flapping purple Clash Royale Bat
          final flap = sin(e.animTime * 18) * 10;
          final wingL = Path()
            ..moveTo(-10, 0)
            ..lineTo(-28, -14 + flap)
            ..lineTo(-22, 8 + flap * 0.5)
            ..close();
          final wingR = Path()
            ..moveTo(10, 0)
            ..lineTo(28, -14 + flap)
            ..lineTo(22, 8 + flap * 0.5)
            ..close();
          canvas.drawPath(wingL, Paint()..color = const Color(0xFF7C3AED));
          canvas.drawPath(wingR, Paint()..color = const Color(0xFF7C3AED));
          canvas.drawCircle(Offset.zero, 15, Paint()..color = flash ? Colors.white : const Color(0xFF9333EA));
          canvas.drawCircle(const Offset(-5, -2), 4.5, Paint()..color = const Color(0xFFFDE047));
          canvas.drawCircle(const Offset(6, -2), 4.5, Paint()..color = const Color(0xFFFDE047));
          canvas.drawCircle(const Offset(-4, -2), 2, Paint()..color = _ink);
          canvas.drawCircle(const Offset(7, -2), 2, Paint()..color = _ink);
          canvas.drawCircle(Offset.zero, 15, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          break;
      }
      canvas.restore();

      // Tiny enemy HP pips if damaged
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
  // PRINCESS YAĞMUR (LEVEL 5 — BLUE & PINK MIXED DRESS, MEDIUM BROWN HAIR!)
  // -------------------------------------------------------------------------
  void _drawPrincess(Canvas canvas) {
    final p = engine.princess;
    if (p == null) return;

    final bob = p.cageBroken ? 0.0 : sin(p.animTime * 2.8) * 6;
    final px = p.x;
    final py = p.y + bob;

    // Suspension chain from throne ceiling if cage intact
    if (!p.cageBroken) {
      canvas.drawLine(
        Offset(px, 84),
        Offset(px, py - 56),
        Paint()
          ..color = const Color(0xFFFFCA3A)
          ..strokeWidth = 4,
      );
      canvas.drawCircle(
        Offset(px, 86),
        6,
        Paint()..color = const Color(0xFFFFCA3A),
      );
    }

    canvas.save();
    canvas.translate(px, py);

    final princessImg = sprites?.princessAvatar;
    if (!p.cageBroken && princessImg != null) {
      // Soft blue & pink royal aura glow behind crystal orb
      canvas.drawCircle(
        Offset.zero,
        62,
        Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.28),
      );
      canvas.drawCircle(
        Offset.zero,
        54,
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.25),
      );

      // Clip high-res Clash Royale Princess Yağmur portrait cleanly inside crystal bubble
      canvas.save();
      canvas.clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 50)),
      );
      canvas.drawImageRect(
        princessImg,
        Rect.fromLTWH(
          0,
          0,
          princessImg.width.toDouble(),
          princessImg.height.toDouble(),
        ),
        Rect.fromCircle(center: Offset.zero, radius: 52),
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      // Golden-pink glossy crystal bubble rim
      canvas.drawCircle(
        Offset.zero,
        52,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..color = const Color(0xFFFFCA3A),
      );
      canvas.drawCircle(
        Offset.zero,
        55.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = const Color(0xFFF472B6),
      );
      // Glossy highlight arc on crystal bubble
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: 44),
        -2.45,
        1.15,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.72),
      );
    } else {
      // Animated full-body Princess Yağmur gliding down & running to Yağız!
      // 1. Medium-length wavy chestnut-brown back hair (Yarı uzun saçlı!)
      final hairBack = Path()
        ..moveTo(-20, -14)
        ..quadraticBezierTo(-28, 6, -22, 22)
        ..quadraticBezierTo(-10, 28, 0, 24)
        ..quadraticBezierTo(10, 28, 22, 22)
        ..quadraticBezierTo(28, 6, 20, -14)
        ..close();
      canvas.drawPath(hairBack, Paint()..color = const Color(0xFF6D3B23));
      canvas.drawPath(
        hairBack,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = _ink,
      );

      // 2. Blue & Pink Mixed Fairy-Tale Princess Gown (Mavi-Pembe Karışık Elbise!)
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
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF38BDF8),
              Color(0xFFF472B6),
              Color(0xFF38BDF8),
            ],
          ).createShader(skirtRect),
      );
      final centerPanel = Path()
        ..moveTo(-7, 10)
        ..lineTo(7, 10)
        ..lineTo(13, 49)
        ..quadraticBezierTo(0, 53, -13, 49)
        ..close();
      canvas.drawPath(centerPanel, Paint()..color = const Color(0xFFF472B6));
      canvas.drawPath(
        skirtPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = _ink,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-11, -3, 22, 16),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF38BDF8),
      );
      canvas.drawCircle(
        const Offset(-14, 2),
        6,
        Paint()..color = const Color(0xFFF9A8D4),
      );
      canvas.drawCircle(
        const Offset(14, 2),
        6,
        Paint()..color = const Color(0xFFF9A8D4),
      );

      final waveAngle = -0.7 + sin(p.animTime * 8) * 0.35;
      canvas.save();
      canvas.translate(-14, 3);
      canvas.rotate(waveAngle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-14, -3, 14, 6),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFFFD5B8),
      );
      canvas.restore();

      canvas.drawCircle(
        const Offset(0, -16),
        17,
        Paint()..color = const Color(0xFFFFD5B8),
      );
      final bangs = Path()
        ..moveTo(-17, -18)
        ..quadraticBezierTo(-6, -34, 10, -31)
        ..quadraticBezierTo(18, -26, 17, -15)
        ..quadraticBezierTo(6, -24, -4, -19)
        ..quadraticBezierTo(-12, -23, -17, -18)
        ..close();
      canvas.drawPath(bangs, Paint()..color = const Color(0xFF7C4429));
      canvas.drawCircle(
        const Offset(-9, -12),
        3,
        Paint()..color = const Color(0xFFFDA4AF),
      );
      canvas.drawCircle(
        const Offset(9, -12),
        3,
        Paint()..color = const Color(0xFFFDA4AF),
      );
      canvas.drawCircle(const Offset(-6, -16), 3.2, Paint()..color = _ink);
      canvas.drawCircle(const Offset(6, -16), 3.2, Paint()..color = _ink);
      canvas.drawCircle(const Offset(-7, -17), 1.1, Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(5, -17), 1.1, Paint()..color = Colors.white);
      canvas.drawArc(
        const Rect.fromLTWH(-5, -13, 10, 7),
        0.1,
        pi - 0.2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0xFF9F1239),
      );
      canvas.drawCircle(
        const Offset(0, -16),
        17,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = _ink,
      );

      final tiara = Path()
        ..moveTo(-10, -30)
        ..lineTo(-8, -40)
        ..lineTo(-3, -34)
        ..lineTo(0, -43)
        ..lineTo(3, -34)
        ..lineTo(8, -40)
        ..lineTo(10, -30)
        ..close();
      canvas.drawPath(tiara, Paint()..color = const Color(0xFFFFD54F));
      canvas.drawPath(
        tiara,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = _ink,
      );
      canvas.drawCircle(
        const Offset(0, -34),
        2.5,
        Paint()..color = const Color(0xFFF43F5E),
      );
    }

    canvas.restore();

    // Nameplate & Speech Bubble positioned cleanly clear of top HUD
    _drawText(
      canvas,
      'Prenses Yağmur',
      Offset(px, py + 66),
      12.5,
      const Color(0xFFF9A8D4),
    );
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
  // FINAL BOSS: PHOTO-ACCURATE CALICO CAT KING (ONLY LEVEL 5!)
  // -------------------------------------------------------------------------
  void _drawBoss(Canvas canvas) {
    final b = engine.boss;
    if (b == null) return;

    // Ground target indicator during Mega Pounce windup
    if (b.action == BossAction.megaPounceWindup) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(b.targetX + 56, LevelBlueprints.groundY - 4), width: 110, height: 22),
        Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.45),
      );
      _drawText(canvas, 'DİKKAT!', Offset(b.targetX + 56, LevelBlueprints.groundY - 26), 14, const Color(0xFFFDE047));
    }

    final cx = b.x + CalicoBossState.width / 2;
    final bottomY = b.y + CalicoBossState.height;

    // Ground contact shadow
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
      // Minimal, adorable cartoonish defeat: gentle sleepy squish & wobble!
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
        paint.colorFilter = const ColorFilter.mode(
          Color(0xAAFFFFFF),
          BlendMode.srcATop,
        );
      }
      canvas.drawImageRect(
        bossImg,
        Rect.fromLTWH(0, 0, bossImg.width.toDouble(), bossImg.height.toDouble()),
        dst,
        paint,
      );
    } else {
      // Fallback cartoon calico cat in unit tests without decoded images
      canvas.drawOval(const Rect.fromLTWH(-46, -120, 92, 118), Paint()..color = const Color(0xFFFFF8F0));
    }

    canvas.restore();

    // Cute spinning golden cartoon stars & dizzy halo on minimal defeat!
    if (b.isDefeated) {
      final haloCenter = Offset(cx, b.y + 18);
      canvas.drawOval(
        Rect.fromCenter(center: haloCenter, width: 76, height: 20),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0xFFFFF59D).withValues(alpha: 0.75),
      );
      for (int i = 0; i < 3; i++) {
        final a = b.defeatTime * 4.2 + i * (2 * pi / 3);
        final sx = haloCenter.dx + cos(a) * 38;
        final sy = haloCenter.dy + sin(a) * 10;
        _drawStar(canvas, Offset(sx, sy), 9, const Color(0xFFFFD54F), _ink);
      }
    }

    if (b.speechBubble != null) {
      _drawSpeechBubble(canvas, Offset(cx, b.y - 22), b.speechBubble!, const Color(0xFFFFFBEB));
    }
  }

  // -------------------------------------------------------------------------
  // PLAYER: ŞÖVALYE YAĞIZ (TURKISH AY-YILDIZ & ATATÜRK ARMOR SPRITE!)
  // -------------------------------------------------------------------------
  void _drawPlayer(Canvas canvas) {
    final p = engine.player;
    // Blink gracefully while invulnerable
    if (p.invulnTimer > 0 && ((p.invulnTimer * 16).floor().isEven)) {
      return;
    }

    final cx = p.x + PlayerState.width / 2;
    final bottomY = p.y + PlayerState.height;

    // Ground shadow
    if (p.onGround) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, bottomY - 1), width: 48, height: 11),
        Paint()..color = Colors.black.withValues(alpha: 0.28),
      );
    }

    canvas.save();
    canvas.translate(cx, bottomY);

    final runBob = p.onGround && p.vx.abs() > 25 ? sin(p.runAnimTime * 11).abs() * 5.0 : 0.0;
    final runTilt = p.onGround && p.vx.abs() > 25 ? sin(p.runAnimTime * 11) * 0.07 : 0.0;
    canvas.translate(0, -runBob);
    canvas.rotate(runTilt);
    canvas.scale((p.facingRight ? 1.0 : -1.0) * p.squashX, p.squashY);

    final knightImg = sprites?.knight;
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

    // Golden-White Heroic Sword Slash Arc when attacking!
    if (p.attackTimer > 0) {
      final prog = 1.0 - (p.attackTimer / 0.25);
      final arcRect = const Rect.fromLTWH(-8, -76, 98, 78);
      canvas.drawArc(
        arcRect,
        -1.35 + prog * 0.65,
        1.75,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14 * (1.0 - prog * 0.5)
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFD54F).withValues(alpha: 0.85),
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
          ..color = Colors.white,
      );
    }

    canvas.restore();

    // Radiant Turkish Ay-Yıldız Shield Dome when KALKAN is active!
    if (p.isShieldActive || p.shieldFlashTimer > 0) {
      final center = Offset(cx, p.y + PlayerState.height * 0.48);
      final alpha = p.shieldFlashTimer > 0 ? 0.55 : 0.28;
      canvas.drawCircle(
        center,
        48,
        Paint()..color = const Color(0xFFEF4444).withValues(alpha: alpha),
      );
      canvas.drawCircle(
        center,
        48,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = const Color(0xFFFFCA3A),
      );
      // Glowing white crescent on shield front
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
  // PROJECTILES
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
          // Cute colorful royal pink-magenta giant yarn ball!
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..color = const Color(0xFFEC4899));
          final stripe = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xFFFBCFE8);
          canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: pr.radius * 0.72), -1, 2.2, false, stripe);
          canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: pr.radius * 0.45), 1.4, 2.4, false, stripe);
          canvas.drawCircle(Offset.zero, pr.radius, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.8..color = _ink);
          break;
        case ProjectileKind.fishBone:
          final bonePaint = Paint()
            ..color = pr.fromPlayer ? const Color(0xFF38BDF8) : Colors.white
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(const Offset(-14, 0), const Offset(14, 0), bonePaint);
          canvas.drawLine(const Offset(-6, -8), const Offset(-6, 8), bonePaint);
          canvas.drawLine(const Offset(2, -9), const Offset(2, 9), bonePaint);
          canvas.drawLine(const Offset(9, -6), const Offset(9, 6), bonePaint);
          canvas.drawCircle(const Offset(-13, 0), 4, Paint()..color = bonePaint.color);
          break;
        case ProjectileKind.shockwave:
          canvas.rotate(-pr.spin);
          final wave = Path()
            ..moveTo(-16, 12)
            ..quadraticBezierTo(0, -18, 16, 12)
            ..close();
          canvas.drawPath(wave, Paint()..color = const Color(0xFFFFCA3A));
          canvas.drawPath(wave, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = _ink);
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

  // --- Geometry Helpers ---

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
        style: const TextStyle(
          color: _ink,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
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
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w900,
          color: color,
        ),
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
