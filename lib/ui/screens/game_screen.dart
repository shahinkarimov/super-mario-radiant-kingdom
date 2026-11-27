import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../../game/engine/game_engine.dart';
import '../../game/models/game_types.dart';
import '../../game/models/level_data.dart';
import '../../game/rendering/game_painter.dart';
import '../app_theme.dart';

class GameScreen extends StatefulWidget {
  final int initialLevelIndex;
  final SaveManager saveManager;
  final SoundManager soundManager;
  final GameEngine? injectedEngine;

  const GameScreen({
    super.key,
    required this.initialLevelIndex,
    required this.saveManager,
    required this.soundManager,
    this.injectedEngine,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameEngine _engine;
  late final Ticker _ticker;
  final FocusNode _focusNode = FocusNode();
  Duration _lastTick = Duration.zero;
  late bool _showTouchControls;

  @override
  void initState() {
    super.initState();
    _showTouchControls = widget.saveManager.data.showTouchControls ??
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    _engine = widget.injectedEngine ??
        GameEngine(
          sound: widget.soundManager,
          initialLevelIndex: widget.initialLevelIndex,
          onLevelCleared: (lvlIdx, score, coins, stars) {
            widget.saveManager.recordLevelClear(
              levelIndex: lvlIdx,
              score: score,
              coins: coins,
              stars: stars,
            );
          },
        );

    _ticker = createTicker((elapsed) {
      if (_lastTick == Duration.zero) {
        _lastTick = elapsed;
        return;
      }
      final double dt = (elapsed - _lastTick).inMicroseconds / 1000000.0;
      _lastTick = elapsed;
      _engine.update(dt);
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    widget.soundManager.stopBgm();
    if (widget.injectedEngine == null) {
      _engine.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    final bool isDown = event is KeyDownEvent || event is KeyRepeatEvent;
    final bool isFirstPress = event is KeyDownEvent;
    final bool isUp = event is KeyUpEvent;

    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      if (isDown) _engine.input.left = true;
      if (isUp) _engine.input.left = false;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.keyD) {
      if (isDown) _engine.input.right = true;
      if (isUp) _engine.input.right = false;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.keyS) {
      if (isDown) _engine.input.down = true;
      if (isUp) _engine.input.down = false;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW) {
      if (isFirstPress) _engine.input.jumpPressedThisFrame = true;
      if (isDown) _engine.input.jumpHeld = true;
      if (isUp) _engine.input.jumpHeld = false;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight ||
        key == LogicalKeyboardKey.keyJ ||
        key == LogicalKeyboardKey.keyX) {
      if (isFirstPress) _engine.input.firePressedThisFrame = true;
      if (isDown) _engine.input.runHeld = true;
      if (isUp) _engine.input.runHeld = false;
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyE || key == LogicalKeyboardKey.keyK) {
      if (isFirstPress) _engine.input.dashPressedThisFrame = true;
      return KeyEventResult.handled;
    }
    if (isFirstPress &&
        (key == LogicalKeyboardKey.keyP || key == LogicalKeyboardKey.escape)) {
      _engine.togglePause();
      return KeyEventResult.handled;
    }
    if (isFirstPress && key == LogicalKeyboardKey.keyM) {
      _toggleAllAudio();
      return KeyEventResult.handled;
    }
    if (isFirstPress && key == LogicalKeyboardKey.f11) {
      widget.soundManager.toggleFullscreen();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Future<void> _toggleAllAudio() async {
    final bool next =
        !(widget.soundManager.sfxEnabled || widget.soundManager.bgmEnabled);
    widget.soundManager.setSfxEnabled(next);
    await widget.soundManager.setBgmEnabled(next);
    widget.saveManager.data.sfxEnabled = next;
    widget.saveManager.data.bgmEnabled = next;
    await widget.saveManager.save();
    if (mounted) setState(() {});
  }

  void _toggleTouchOverlay() {
    setState(() {
      _showTouchControls = !_showTouchControls;
      widget.saveManager.data.showTouchControls = _showTouchControls;
    });
    widget.saveManager.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _engine.setViewportSize(
              Size(constraints.maxWidth, constraints.maxHeight),
            );
            return AnimatedBuilder(
              animation: _engine,
              builder: (context, _) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    // Main Game Canvas
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: GamePainter(engine: _engine),
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                      ),
                    ),

                    // Top HUD
                    SafeArea(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _buildHud(),
                      ),
                    ),

                    // Multi-Touch Controls (for Android, iOS, or toggled on Windows)
                    if (_showTouchControls &&
                        _engine.status == GameStatus.playing)
                      SafeArea(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: _buildTouchControls(),
                        ),
                      ),

                    // Pause / Level Clear / Game Over Modals
                    if (_engine.status == GameStatus.paused)
                      _buildPauseModal(),
                    if (_engine.status == GameStatus.levelClear)
                      _buildLevelClearModal(),
                    if (_engine.status == GameStatus.gameOver)
                      _buildGameOverModal(),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHud() {
    final bool audioOn =
        widget.soundManager.sfxEnabled || widget.soundManager.bgmEnabled;
    final String powerBadge = switch (_engine.player.power) {
      PowerState.small => 'MARIO',
      PowerState.superBig => 'SUPER',
      PowerState.fire => 'FIRE',
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.deepNight.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28), width: 1.5),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _HudStat(
                    label: 'DÜNYA',
                    value: _engine.level.code,
                    color: AppColors.cyanNeon,
                  ),
                  _HudStat(
                    label: 'XAL',
                    value: _engine.score.toString().padLeft(5, '0'),
                    color: Colors.white,
                  ),
                  _HudStat(
                    label: 'SİKKƏ',
                    value: '×${_engine.coins.toString().padLeft(2, '0')}',
                    color: AppColors.coinGold,
                  ),
                  _HudStat(
                    label: 'CAN',
                    value: '♥ ×${_engine.lives}',
                    color: const Color(0xFFFF5D8F),
                  ),
                  _HudStat(
                    label: 'VAXT',
                    value: _engine.timeLeft.ceil().toString(),
                    color: _engine.timeLeft <= 40
                        ? AppColors.marioRed
                        : const Color(0xFF80FFDB),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _engine.player.starTimer > 0
                          ? AppColors.coinGold
                          : (_engine.player.power == PowerState.fire
                              ? const Color(0xFFFF7B00)
                              : AppColors.marioBlue),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _engine.player.starTimer > 0 ? 'STAR!' : powerBadge,
                      style: TextStyle(
                        color: _engine.player.starTimer > 0
                            ? Colors.black
                            : Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (_engine.player.comboCount >= 2)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.berryPink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'COMBO ×${_engine.player.comboCount.clamp(1, 5)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _HudIconBtn(
            key: const Key('hud_touch_toggle'),
            icon: _showTouchControls
                ? Icons.gamepad_rounded
                : Icons.gamepad_outlined,
            tooltip: 'Ekran Düymələri',
            active: _showTouchControls,
            onPressed: _toggleTouchOverlay,
          ),
          const SizedBox(width: 6),
          _HudIconBtn(
            key: const Key('hud_audio_toggle'),
            icon: audioOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            tooltip: 'Səs',
            active: audioOn,
            onPressed: _toggleAllAudio,
          ),
          const SizedBox(width: 6),
          _HudIconBtn(
            key: const Key('hud_pause_button'),
            icon: _engine.status == GameStatus.paused
                ? Icons.play_arrow_rounded
                : Icons.pause_rounded,
            tooltip: 'Fasilə',
            active: true,
            onPressed: _engine.togglePause,
          ),
        ],
      ),
    );
  }

  Widget _buildTouchControls() {
    final bool dashReady = _engine.player.dashCooldownTimer <= 0 &&
        (_engine.player.onGround || _engine.player.airDashAvailable);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double scale = (constraints.maxWidth / 460.0).clamp(0.72, 1.0);
        final double padH = 14.0 * scale;
        final double gap = 8.0 * scale;

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: padH, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Left Directional Cluster
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TouchPadButton(
                    key: const Key('touch_left'),
                    icon: Icons.arrow_back_rounded,
                    size: 56 * scale,
                    color: Colors.white,
                    onDown: () => _engine.input.left = true,
                    onUp: () => _engine.input.left = false,
                  ),
                  SizedBox(width: gap),
                  _TouchPadButton(
                    key: const Key('touch_down'),
                    icon: Icons.arrow_downward_rounded,
                    size: 48 * scale,
                    color: AppColors.cyanNeon,
                    onDown: () => _engine.input.down = true,
                    onUp: () => _engine.input.down = false,
                  ),
                  SizedBox(width: gap),
                  _TouchPadButton(
                    key: const Key('touch_right'),
                    icon: Icons.arrow_forward_rounded,
                    size: 56 * scale,
                    color: Colors.white,
                    onDown: () => _engine.input.right = true,
                    onUp: () => _engine.input.right = false,
                  ),
                ],
              ),

              // Right Action Cluster (Dash, Fire/Run, Jump)
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _TouchPadButton(
                    key: const Key('touch_dash'),
                    label: 'DASH',
                    size: 52 * scale,
                    color: dashReady ? AppColors.cyanNeon : Colors.white38,
                    onDown: () => _engine.input.dashPressedThisFrame = true,
                    onUp: () {},
                  ),
                  SizedBox(width: gap),
                  _TouchPadButton(
                    key: const Key('touch_fire'),
                    label:
                        _engine.player.power == PowerState.fire ? 'FIRE' : 'RUN',
                    size: 56 * scale,
                    color: const Color(0xFFFF7B00),
                    onDown: () {
                      _engine.input.runHeld = true;
                      _engine.input.firePressedThisFrame = true;
                    },
                    onUp: () => _engine.input.runHeld = false,
                  ),
                  SizedBox(width: gap),
                  _TouchPadButton(
                    key: const Key('touch_jump'),
                    label: 'JUMP',
                    size: 66 * scale,
                    color: AppColors.emerald,
                    onDown: () {
                      _engine.input.jumpPressedThisFrame = true;
                      _engine.input.jumpHeld = true;
                    },
                    onUp: () => _engine.input.jumpHeld = false,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPauseModal() {
    return _ModalOverlay(
      title: 'FASİLƏ',
      accentColor: AppColors.cyanNeon,
      children: [
        ArcadeButton(
          key: const Key('resume_button'),
          label: 'DAVAM ET',
          icon: Icons.play_arrow_rounded,
          gradient: const [Color(0xFF28E04A), Color(0xFF00B4D8)],
          onPressed: _engine.togglePause,
        ),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('restart_level_button'),
          label: 'YENİDƏN BAŞLA',
          icon: Icons.refresh_rounded,
          gradient: const [Color(0xFFFF9F1C), Color(0xFFFF2A54)],
          onPressed: () =>
              _engine.loadLevel(_engine.currentLevelIndex, resetStats: true),
        ),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('pause_menu_button'),
          label: 'ƏSAS MENYU',
          icon: Icons.home_rounded,
          gradient: const [Color(0xFF7B2CBF), Color(0xFF4361EE)],
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildLevelClearModal() {
    final bool hasNext =
        _engine.currentLevelIndex + 1 < LevelBuilder.levelCount;
    return _ModalOverlay(
      title: hasNext ? 'MƏRHƏLƏ KEÇİLDİ!' : 'BÜTÜN KRALLIQ XİLAS EDİLDİ!',
      accentColor: AppColors.coinGold,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (i) => Icon(
              Icons.star_rounded,
              size: 40,
              color: i < _engine.lastStarsEarned
                  ? AppColors.coinGold
                  : Colors.white24,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'XAL: ${_engine.score}   •   VAXT BONUSU: +${_engine.lastTimeBonus}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        if (hasNext)
          ArcadeButton(
            key: const Key('next_world_button'),
            label: 'NÖVBƏTİ DÜNYA',
            icon: Icons.arrow_forward_rounded,
            gradient: const [Color(0xFF28E04A), Color(0xFF00B4D8)],
            onPressed: () => _engine.loadLevel(
              _engine.currentLevelIndex + 1,
              resetStats: false,
            ),
          ),
        if (hasNext) const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('clear_replay_button'),
          label: 'TƏKRAR OYNA',
          icon: Icons.refresh_rounded,
          gradient: const [Color(0xFFFF9F1C), Color(0xFFFF2A54)],
          onPressed: () =>
              _engine.loadLevel(_engine.currentLevelIndex, resetStats: true),
        ),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('clear_menu_button'),
          label: 'ƏSAS MENYU',
          icon: Icons.home_rounded,
          gradient: const [Color(0xFF7B2CBF), Color(0xFF4361EE)],
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildGameOverModal() {
    return _ModalOverlay(
      title: 'OYUN BİTDİ',
      accentColor: AppColors.marioRed,
      children: [
        Text(
          'YEKUN XAL: ${_engine.score}',
          style: const TextStyle(
            color: AppColors.coinGold,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 18),
        ArcadeButton(
          key: const Key('retry_button'),
          label: 'YENİDƏN CƏHD ET',
          icon: Icons.refresh_rounded,
          gradient: const [Color(0xFF28E04A), Color(0xFF00B4D8)],
          onPressed: () =>
              _engine.loadLevel(_engine.currentLevelIndex, resetStats: true),
        ),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('gameover_menu_button'),
          label: 'ƏSAS MENYU',
          icon: Icons.home_rounded,
          gradient: const [Color(0xFF7B2CBF), Color(0xFF4361EE)],
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _HudStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HudStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _HudIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool active;
  final VoidCallback onPressed;

  const _HudIconBtn({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.deepNight.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? AppColors.cyanNeon : Colors.white38,
                width: 1.5,
              ),
            ),
            child: Icon(icon,
                color: active ? Colors.white : Colors.white54, size: 22),
          ),
        ),
      ),
    );
  }
}

class _TouchPadButton extends StatefulWidget {
  final IconData? icon;
  final String? label;
  final double size;
  final Color color;
  final VoidCallback onDown;
  final VoidCallback onUp;

  const _TouchPadButton({
    super.key,
    this.icon,
    this.label,
    required this.size,
    required this.color,
    required this.onDown,
    required this.onUp,
  });

  @override
  State<_TouchPadButton> createState() => _TouchPadButtonState();
}

class _TouchPadButtonState extends State<_TouchPadButton> {
  bool _pressed = false;
  int? _activePointer;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (_activePointer == null) {
          _activePointer = e.pointer;
          setState(() => _pressed = true);
          widget.onDown();
        }
      },
      onPointerUp: (e) {
        if (_activePointer == e.pointer) {
          _activePointer = null;
          setState(() => _pressed = false);
          widget.onUp();
        }
      },
      onPointerCancel: (e) {
        if (_activePointer == e.pointer) {
          _activePointer = null;
          setState(() => _pressed = false);
          widget.onUp();
        }
      },
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: _pressed ? 0.55 : 0.28),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.9),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: widget.icon != null
              ? Icon(widget.icon, color: Colors.white, size: widget.size * 0.48)
              : Text(
                  widget.label ?? '',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: widget.size * 0.22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
        ),
      ),
    );
  }
}

class _ModalOverlay extends StatelessWidget {
  final String title;
  final Color accentColor;
  final List<Widget> children;

  const _ModalOverlay({
    required this.title,
    required this.accentColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accentColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 18),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
