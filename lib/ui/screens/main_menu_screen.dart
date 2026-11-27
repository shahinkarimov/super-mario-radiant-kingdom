import 'package:flutter/material.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../app_theme.dart';
import 'controls_guide_screen.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';

class MainMenuScreen extends StatefulWidget {
  final SaveManager saveManager;
  final SoundManager soundManager;

  const MainMenuScreen({
    super.key,
    required this.saveManager,
    required this.soundManager,
  });

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _openLevel(int index) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          initialLevelIndex: index,
          saveManager: widget.saveManager,
          soundManager: widget.soundManager,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final save = widget.saveManager.data;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0FA3FF),
              Color(0xFF56CCF2),
              Color(0xFF28E04A),
            ],
            stops: [0.0, 0.72, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Animated Logo Card
                    AnimatedBuilder(
                      animation: _anim,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -6 * _anim.value),
                          child: child,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF1E38), Color(0xFFFF7B00)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                              color: const Color(0xFFFFD60A), width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 22,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD60A),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'RADIANT EDITION • 3 WORLDS + BOSS',
                                style: TextStyle(
                                  color: Color(0xFF5C1D00),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'SUPER MARIO',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                shadows: [
                                  Shadow(
                                    color: Color(0xFF6B0015),
                                    offset: Offset(0, 4),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                            ),
                            const Text(
                              'RADIANT KINGDOM',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFFFF3B0),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // High Score & Coins Summary Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.deepNight.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3)),
                      ),
                      child: Wrap(
                        spacing: 20,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          _StatChip(
                            icon: Icons.emoji_events_rounded,
                            color: AppColors.coinGold,
                            label: 'REKORD: ${save.highScore}',
                          ),
                          _StatChip(
                            icon: Icons.monetization_on_rounded,
                            color: const Color(0xFFFFEA59),
                            label: 'SİKKƏLƏR: ${save.totalCoins}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Action Buttons
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      alignment: WrapAlignment.center,
                      children: [
                        ArcadeButton(
                          key: const Key('play_button'),
                          label: 'OYUNA BAŞLA',
                          icon: Icons.play_arrow_rounded,
                          gradient: const [
                            Color(0xFF28E04A),
                            Color(0xFF00B4D8),
                          ],
                          height: 58,
                          fontSize: 18,
                          onPressed: () => _openLevel(0),
                        ),
                        ArcadeButton(
                          key: const Key('worlds_button'),
                          label: 'DÜNYALAR (1-1..1-3)',
                          icon: Icons.map_rounded,
                          gradient: const [
                            Color(0xFF7B2CBF),
                            Color(0xFFFF4D8D),
                          ],
                          height: 58,
                          fontSize: 16,
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => LevelSelectScreen(
                                  saveManager: widget.saveManager,
                                  soundManager: widget.soundManager,
                                ),
                              ),
                            );
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ArcadeButton(
                          key: const Key('controls_button'),
                          label: 'İDARƏETMƏ & YENİLİKLƏR',
                          icon: Icons.sports_esports_rounded,
                          gradient: const [
                            Color(0xFFFF9F1C),
                            Color(0xFFFF2A54),
                          ],
                          height: 48,
                          fontSize: 14,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ControlsGuideScreen(),
                              ),
                            );
                          },
                        ),
                        _AudioChip(
                          key: const Key('menu_sfx_toggle'),
                          icon: widget.soundManager.sfxEnabled
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          label:
                              'SFX: ${widget.soundManager.sfxEnabled ? "AÇIQ" : "SƏSSİZ"}',
                          active: widget.soundManager.sfxEnabled,
                          onTap: () {
                            setState(() {
                              final next = !widget.soundManager.sfxEnabled;
                              widget.soundManager.setSfxEnabled(next);
                              widget.saveManager.data.sfxEnabled = next;
                            });
                            widget.saveManager.save();
                          },
                        ),
                        _AudioChip(
                          key: const Key('menu_bgm_toggle'),
                          icon: widget.soundManager.bgmEnabled
                              ? Icons.music_note_rounded
                              : Icons.music_off_rounded,
                          label:
                              'MUSİQİ: ${widget.soundManager.bgmEnabled ? "AÇIQ" : "SƏSSİZ"}',
                          active: widget.soundManager.bgmEnabled,
                          onTap: () async {
                            final next = !widget.soundManager.bgmEnabled;
                            await widget.soundManager.setBgmEnabled(next);
                            widget.saveManager.data.bgmEnabled = next;
                            await widget.saveManager.save();
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _StatChip({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _AudioChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _AudioChip({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: active
                ? AppColors.deepNight.withValues(alpha: 0.85)
                : Colors.black.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? AppColors.cyanNeon : Colors.white38,
              width: 1.8,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  color: active ? AppColors.cyanNeon : Colors.white60,
                  size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white70,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
