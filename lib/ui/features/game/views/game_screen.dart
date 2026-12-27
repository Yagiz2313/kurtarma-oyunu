import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../../data/services/sprite_loader.dart';
import '../../../../domain/levels/level_blueprints.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/level_config.dart';
import '../../../core/clash_widgets.dart';
import '../../menu/view_models/app_flow_vm.dart';
import '../view_models/game_engine.dart';
import 'game_painter.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.vm,
    required this.levelConfig,
    this.initialSprites,
  });

  final AppFlowViewModel vm;
  final LevelConfig levelConfig;
  final GameSprites? initialSprites;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameEngine _engine;
  late final Ticker _ticker;
  final FocusNode _focusNode = FocusNode();

  GameSprites? _sprites;
  Duration _lastTick = Duration.zero;
  bool _reportedCompletion = false;
  int? _dpadPointerId;

  @override
  void initState() {
    super.initState();
    _sprites = widget.initialSprites ?? SpriteLoader.cached;
    _engine = GameEngine(initialLevel: widget.levelConfig);
    _engine.addListener(_onEngineChanged);

    if (_sprites == null) {
      SpriteLoader.loadAll().then((loaded) {
        if (mounted) {
          setState(() => _sprites = loaded);
        }
      });
    }

    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(covariant GameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.levelConfig.number != widget.levelConfig.number) {
      _reportedCompletion = false;
      _engine.loadLevel(widget.levelConfig);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _engine.removeListener(_onEngineChanged);
    _engine.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;
    _engine.step(dt);
  }

  void _onEngineChanged() {
    if (!_reportedCompletion &&
        (_engine.phase == GamePhase.levelComplete ||
            _engine.phase == GamePhase.princessRescued)) {
      _reportedCompletion = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.vm.onLevelCompleted(
          levelNumber: _engine.level.number,
          crowns: _engine.earnedCrowns,
          starsCollected: _engine.starsCollected,
        );
      });
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final isDown = event is KeyDownEvent;
    final isUp = event is KeyUpEvent;
    if (!isDown && !isUp) return KeyEventResult.ignored;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _engine.setMoveLeft(isDown);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      _engine.setMoveRight(isDown);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW ||
        key == LogicalKeyboardKey.space) {
      if (isDown) _engine.triggerJump();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyJ ||
        key == LogicalKeyboardKey.keyZ ||
        key == LogicalKeyboardKey.enter) {
      if (isDown) _engine.triggerAttack();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyK ||
        key == LogicalKeyboardKey.keyX ||
        key == LogicalKeyboardKey.shiftLeft) {
      _engine.setShield(isDown);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && isDown) {
      _engine.togglePause();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _updateDpadFromLocalX(double localX, double width) {
    final half = width / 2;
    if (localX < half) {
      _engine.setMoveLeft(true);
      _engine.setMoveRight(false);
    } else {
      _engine.setMoveLeft(false);
      _engine.setMoveRight(true);
    }
  }

  void _releaseDpad() {
    _dpadPointerId = null;
    _engine.setMoveLeft(false);
    _engine.setMoveRight(false);
  }

  void _restart() {
    _reportedCompletion = false;
    _engine.restartLevel();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. 60fps Game World Canvas
            RepaintBoundary(
              child: CustomPaint(
                painter: GameCanvasPainter(
                  engine: _engine,
                  sprites: _sprites,
                ),
                size: Size.infinite,
              ),
            ),

            // 2. Top Clash Royale HUD + Boss Health Bar
            SafeArea(
              child: ListenableBuilder(
                listenable: Listenable.merge([_engine, widget.vm]),
                builder: (context, _) => Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: _buildTopHud(),
                    ),
                    _buildActivePowerUpsRow(),
                    // Helpful level tip banner during first 5 seconds
                    if (_engine.phase == GamePhase.playing &&
                        _engine.worldTime < 5.5)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3568).withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFFFCA3A),
                            width: 2,
                          ),
                        ),
                        child: Text(
                          _engine.level.tipText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 3. Bottom Multi-Touch Mobile Controls
            ListenableBuilder(
              listenable: _engine,
              builder: (context, _) {
                if (_engine.phase != GamePhase.playing) {
                  return const SizedBox.shrink();
                }
                return SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildDirectionalPad(),
                          _buildActionButtons(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            // 4. Phase Overlays (Boss Intro, Pause, Level Complete, Game Over)
            ListenableBuilder(
              listenable: _engine,
              builder: (context, _) {
                return switch (_engine.phase) {
                  GamePhase.bossIntro => _buildBossIntroOverlay(),
                  GamePhase.paused => _buildPauseOverlay(),
                  GamePhase.levelComplete => _buildLevelCompleteOverlay(),
                  GamePhase.gameOver => _buildGameOverOverlay(),
                  GamePhase.playing ||
                  GamePhase.bossDefeatCutscene ||
                  GamePhase.princessRescued =>
                    const SizedBox.shrink(),
                };
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHud() {
    final p = _engine.player;
    final b = _engine.boss;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Knight Yağız Avatar + Hearts + Shield Bar
        Container(
          padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
          decoration: BoxDecoration(
            color: const Color(0xFF132247).withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFCA3A), width: 2.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFFCA3A), width: 2.2),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/knight_avatar.png',
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const ClashText(
                        'Şövalye Yağız',
                        fontSize: 12,
                        color: Color(0xFFFFE45E),
                        strokeWidth: 2.5,
                      ),
                      const SizedBox(width: 6),
                      ...List.generate(p.maxHp, (i) {
                        final filled = i < p.hp;
                        return Icon(
                          Icons.favorite_rounded,
                          size: 16,
                          color: filled
                              ? const Color(0xFFF43F5E)
                              : Colors.white24,
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Ay-Yıldız Shield Energy Bar
                  Row(
                    children: [
                      const Icon(
                        Icons.shield_rounded,
                        size: 13,
                        color: Color(0xFFFFCA3A),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 108,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white30, width: 1),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: p.shieldEnergy.clamp(0.0, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFEF4444), Color(0xFFFFCA3A)],
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        // Center: Either Boss HP Bar (Level 5!) or Level Title Plaque
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: b != null
                ? Container(
                    padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4C0519).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFFFCA3A),
                        width: 2.6,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFFCA3A),
                              width: 2,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/images/calico_avatar.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClashText(
                              b.isDefeated
                                  ? 'KRAL KALİKO UYKUDA 💫'
                                  : 'KRAL KALİKO • FAZ ${b.phase}',
                              fontSize: 12,
                              color: const Color(0xFFFFE45E),
                              strokeWidth: 2.6,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 165,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.white38,
                                  width: 1.4,
                                ),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: (b.hp / b.maxHp).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFF43F5E),
                                        Color(0xFFF59E0B),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132247).withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: _engine.level.accentColor, width: 2.4),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClashText(
                          'BÖLÜM ${_engine.level.number}: ${_engine.level.title}',
                          fontSize: 13,
                          color: Colors.white,
                          strokeWidth: 2.8,
                        ),
                        Text(
                          _engine.level.challengeTag,
                          style: const TextStyle(
                            color: Color(0xFFBAE6FD),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 8),

        // Right: Coins, Stars, Multi-Key (Levels 4 & 7), Mute, Pause
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF132247).withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFFCA3A), width: 2),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFBBF24),
                    size: 16,
                  ),
                  const SizedBox(width: 3),
                  ClashText(
                    '${_engine.coinsCollected}',
                    fontSize: 12.5,
                    strokeWidth: 2.4,
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFFD54F),
                    size: 17,
                  ),
                  const SizedBox(width: 3),
                  ClashText(
                    '${_engine.starsCollected}/${_engine.totalStars}',
                    fontSize: 12.5,
                    strokeWidth: 2.4,
                  ),
                  if (_engine.level.requiresKey) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.vpn_key_rounded,
                      size: 17,
                      color: _engine.hasCastleKey
                          ? const Color(0xFFFDE047)
                          : Colors.white38,
                    ),
                    if (_engine.level.requiredKeys > 1) ...[
                      const SizedBox(width: 2),
                      ClashText(
                        '${_engine.keysCollected}/${_engine.level.requiredKeys}',
                        fontSize: 11.5,
                        color: const Color(0xFFFDE047),
                        strokeWidth: 2.2,
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            _HudIconBtn(
              icon: widget.vm.isMuted
                  ? Icons.volume_off_rounded
                  : Icons.volume_up_rounded,
              onTap: widget.vm.toggleMute,
            ),
            const SizedBox(width: 6),
            _HudIconBtn(
              icon: Icons.pause_rounded,
              onTap: _engine.togglePause,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActivePowerUpsRow() {
    final p = _engine.player;
    final pills = <Widget>[];
    if (p.hasSpeedBoost) {
      pills.add(_powerPill(
        icon: Icons.bolt_rounded,
        label: 'HIZ ${p.speedBoostTimer.ceil()}s',
        color: const Color(0xFF0EA5E9),
      ));
    }
    if (p.hasDoubleJump) {
      pills.add(_powerPill(
        icon: Icons.keyboard_double_arrow_up_rounded,
        label: '2x ZIPLAMA ${p.doubleJumpTimer.ceil()}s',
        color: const Color(0xFFEAB308),
      ));
    }
    if (p.hasFireSword) {
      pills.add(_powerPill(
        icon: Icons.local_fire_department_rounded,
        label: 'ATEŞ KILICI ${p.fireSwordTimer.ceil()}s',
        color: const Color(0xFFEA580C),
      ));
    }
    if (pills.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(spacing: 6, runSpacing: 4, children: pills),
      ),
    );
  }

  Widget _powerPill({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 1.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          ClashText(label, fontSize: 10.5, strokeWidth: 2.2),
        ],
      ),
    );
  }

  Widget _buildDirectionalPad() {
    const padWidth = 176.0;
    const padHeight = 72.0;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _dpadPointerId = e.pointer;
        _updateDpadFromLocalX(e.localPosition.dx, padWidth);
      },
      onPointerMove: (e) {
        if (e.pointer == _dpadPointerId) {
          _updateDpadFromLocalX(e.localPosition.dx, padWidth);
        }
      },
      onPointerUp: (e) {
        if (e.pointer == _dpadPointerId) _releaseDpad();
      },
      onPointerCancel: (e) {
        if (e.pointer == _dpadPointerId) _releaseDpad();
      },
      child: SizedBox(
        width: padWidth,
        height: padHeight,
        child: Row(
          children: [
            Expanded(
              child: _TouchCircleCap(
                icon: Icons.arrow_left_rounded,
                label: 'SOL',
                active: _engine.moveLeft,
                color: const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TouchCircleCap(
                icon: Icons.arrow_right_rounded,
                label: 'SAĞ',
                active: _engine.moveRight,
                color: const Color(0xFF2563EB),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Crimson Turkish Ay-Yıldız Shield (Hold!)
        Listener(
          onPointerDown: (_) => _engine.setShield(true),
          onPointerUp: (_) => _engine.setShield(false),
          onPointerCancel: (_) => _engine.setShield(false),
          child: _TouchActionBall(
            size: 66,
            color: const Color(0xFFDC2626),
            borderColor: const Color(0xFFFFCA3A),
            active: _engine.player.isShieldActive,
            icon: Icons.shield_rounded,
            label: 'KALKAN',
          ),
        ),
        const SizedBox(width: 12),
        // Gold Sword Slash!
        Listener(
          onPointerDown: (_) => _engine.triggerAttack(),
          child: _TouchActionBall(
            size: 74,
            color: const Color(0xFFF59E0B),
            borderColor: const Color(0xFFFFF59D),
            active: _engine.player.attackTimer > 0,
            icon: Icons.flash_on_rounded,
            label: 'KILIÇ',
          ),
        ),
        const SizedBox(width: 12),
        // Emerald Jump!
        Listener(
          onPointerDown: (_) => _engine.triggerJump(),
          child: _TouchActionBall(
            size: 78,
            color: const Color(0xFF22C55E),
            borderColor: const Color(0xFFBBF7D0),
            active: !_engine.player.onGround,
            icon: Icons.arrow_upward_rounded,
            label: 'ZIPLA',
          ),
        ),
      ],
    );
  }

  Widget _buildBossIntroOverlay() {
    return GestureDetector(
      onTap: _engine.triggerAttack,
      child: Container(
        color: Colors.black.withValues(alpha: 0.58),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ClashPanel(
            borderColor: const Color(0xFFE11D48),
            backgroundColor: const Color(0xFF4C0519),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 98,
                  height: 98,
                  child: Image.asset(
                    'assets/images/calico_boss.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 16),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      ClashText(
                        'FİNAL BOSS ORTAYA ÇIKTI!',
                        fontSize: 14,
                        color: Color(0xFFF9A8D4),
                        strokeWidth: 3,
                        textAlign: TextAlign.left,
                      ),
                      SizedBox(height: 4),
                      ClashText(
                        'KRAL KALİKO KEDİ',
                        fontSize: 24,
                        color: Color(0xFFFFE45E),
                        strokeWidth: 4.2,
                        textAlign: TextAlign.left,
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Yün yumaklarından zıpla, kılçıkları KALKAN ile geri yansıt ve Prenses Yağmur\'u özgür bırak!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.62),
      alignment: Alignment.center,
      child: ClashPanel(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ClashText(
              'OYUN DURAKLATILDI',
              fontSize: 22,
              color: Color(0xFFFFE45E),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClashButton(
                  label: 'DEVAM ET',
                  icon: Icons.play_arrow_rounded,
                  tone: ClashButtonTone.green,
                  onPressed: _engine.togglePause,
                ),
                const SizedBox(width: 12),
                ClashButton(
                  label: 'TEKRARLA',
                  icon: Icons.replay_rounded,
                  tone: ClashButtonTone.gold,
                  onPressed: _restart,
                ),
                const SizedBox(width: 12),
                ClashButton(
                  label: 'HARİTA',
                  icon: Icons.map_rounded,
                  tone: ClashButtonTone.blue,
                  onPressed: widget.vm.openLevelMap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCompleteOverlay() {
    final nextNum = _engine.level.number + 1;
    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      alignment: Alignment.center,
      child: ClashPanel(
        borderColor: const Color(0xFFFFD54F),
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ClashText(
              'BÖLÜM GEÇİLDİ!',
              fontSize: 25,
              color: Color(0xFFFFE45E),
              strokeWidth: 4.5,
            ),
            const SizedBox(height: 8),
            ClashCrownsRow(earned: _engine.earnedCrowns, size: 34),
            const SizedBox(height: 8),
            Text(
              nextNum == LevelBlueprints.totalLevels
                  ? 'Harika Şövalye Yağız! Şimdi 8. Final Şato ve Kedi Boss zamanı!'
                  : 'Yıldız: ${_engine.starsCollected}/${_engine.totalStars} • Altın: ${_engine.coinsCollected} • Yeni zorluk seni bekliyor!',
              style: const TextStyle(
                color: Color(0xFFDBEAFE),
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClashButton(
                  label: 'HARİTA',
                  icon: Icons.map_rounded,
                  tone: ClashButtonTone.blue,
                  onPressed: widget.vm.openLevelMap,
                ),
                const SizedBox(width: 14),
                ClashButton(
                  label: nextNum == LevelBlueprints.totalLevels
                      ? 'FİNAL BOSS\'A GİT!'
                      : 'SONRAKİ BÖLÜM',
                  icon: Icons.arrow_forward_rounded,
                  tone: nextNum == LevelBlueprints.totalLevels
                      ? ClashButtonTone.red
                      : ClashButtonTone.green,
                  onPressed: widget.vm.goToNextLevel,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.68),
      alignment: Alignment.center,
      child: ClashPanel(
        borderColor: const Color(0xFFEF4444),
        backgroundColor: const Color(0xFF3F1320),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ClashText(
              'PES ETME ŞÖVALYE YAĞIZ!',
              fontSize: 22,
              color: Color(0xFFFFE45E),
            ),
            const SizedBox(height: 8),
            const Text(
              'Prenses Yağmur seni bekliyor! Hemen yeniden dene!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClashButton(
                  label: 'TEKRAR DENE',
                  icon: Icons.replay_rounded,
                  tone: ClashButtonTone.gold,
                  onPressed: _restart,
                ),
                const SizedBox(width: 14),
                ClashButton(
                  label: 'HARİTA',
                  icon: Icons.map_rounded,
                  tone: ClashButtonTone.blue,
                  onPressed: widget.vm.openLevelMap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HudIconBtn extends StatelessWidget {
  const _HudIconBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: const Color(0xFF132247).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFCA3A), width: 2),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _TouchCircleCap extends StatelessWidget {
  const _TouchCircleCap({
    required this.icon,
    required this.label,
    required this.active,
    required this.color,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 60),
      scale: active ? 0.92 : 1.0,
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: color.withValues(alpha: active ? 0.92 : 0.68),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? const Color(0xFFFFE45E) : Colors.white70,
            width: 3,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              offset: Offset(0, 4),
              blurRadius: 6,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            ClashText(label, fontSize: 10, strokeWidth: 2.2),
          ],
        ),
      ),
    );
  }
}

class _TouchActionBall extends StatelessWidget {
  const _TouchActionBall({
    required this.size,
    required this.color,
    required this.borderColor,
    required this.active,
    required this.icon,
    required this.label,
  });

  final double size;
  final Color color;
  final Color borderColor;
  final bool active;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 60),
      scale: active ? 0.9 : 1.0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(color, Colors.white, 0.25)!.withValues(alpha: active ? 0.96 : 0.8),
              color.withValues(alpha: active ? 0.96 : 0.78),
            ],
          ),
          border: Border.all(color: borderColor, width: 3.2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black45,
              offset: Offset(0, 4),
              blurRadius: 7,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: size * 0.38),
            ClashText(label, fontSize: 10.5, strokeWidth: 2.4),
          ],
        ),
      ),
    );
  }
}
