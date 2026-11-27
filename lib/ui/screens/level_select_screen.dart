import 'package:flutter/material.dart';

import '../../core/audio/sound_manager.dart';
import '../../core/storage/save_manager.dart';
import '../../game/models/level_data.dart';
import '../app_theme.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatefulWidget {
  final SaveManager saveManager;
  final SoundManager soundManager;

  const LevelSelectScreen({
    super.key,
    required this.saveManager,
    required this.soundManager,
  });

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  int _selectedWorld = 1; // 1..8

  @override
  Widget build(BuildContext context) {
    // 4 stages for currently selected world
    final int startIdx = (_selectedWorld - 1) * 4;
    final worldLevels = List.generate(
      4,
      (i) => LevelBuilder.buildLevel(startIdx + i),
    );

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A0F4E),
              Color(0xFF4B1D8C),
              Color(0xFF0096C7),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    IconButton.filled(
                      key: const Key('level_select_back'),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white24,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'DÜNYA SEÇİMİ (8 DÜNYA · 32 MƏRHƏLƏ)',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // World Selector Tabs (1..8)
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 8,
                  itemBuilder: (context, wIdx) {
                    final int wNum = wIdx + 1;
                    final bool isSel = wNum == _selectedWorld;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(
                          'DÜNYA $wNum',
                          style: TextStyle(
                            color: isSel ? Colors.black : Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                        selected: isSel,
                        selectedColor: AppColors.coinGold,
                        backgroundColor: Colors.white12,
                        side: BorderSide(
                          color: isSel
                              ? AppColors.coinGold
                              : Colors.white.withValues(alpha: 0.25),
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selectedWorld = wNum;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // 4 Stages in Selected World
              Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: worldLevels.length,
                  itemBuilder: (context, i) {
                    final globalIdx = startIdx + i;
                    final lvl = worldLevels[i];
                    final rec =
                        widget.saveManager.data.levels[globalIdx] ?? LevelRecord();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [lvl.theme.skyTop, lvl.theme.skyBottom],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.35),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: AppColors.coinGold, width: 2),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                lvl.code,
                                style: const TextStyle(
                                  color: AppColors.coinGold,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          lvl.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            shadows: [
                                              Shadow(
                                                color: Colors.black45,
                                                offset: Offset(0, 2),
                                                blurRadius: 4,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (lvl.hasBoss) ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.marioRed,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            lvl.code == '8-4'
                                                ? 'REAL BOWSER'
                                                : 'BOSS',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Rekord: ${rec.bestScore}  •  Sikkə: ${rec.bestCoins}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: List.generate(
                                      3,
                                      (s) => Icon(
                                        Icons.star_rounded,
                                        size: 20,
                                        color: s < rec.stars
                                            ? AppColors.coinGold
                                            : Colors.white38,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ArcadeButton(
                              key: Key('play_world_$globalIdx'),
                              label: 'OYNA',
                              icon: Icons.play_arrow_rounded,
                              height: 44,
                              fontSize: 13,
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => GameScreen(
                                      initialLevelIndex: globalIdx,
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
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
