import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:super_mario_kingdom/core/audio/sound_manager.dart';
import 'package:super_mario_kingdom/core/audio/wav_synthesizer.dart';
import 'package:super_mario_kingdom/core/storage/save_manager.dart';
import 'package:super_mario_kingdom/game/engine/game_engine.dart';
import 'package:super_mario_kingdom/game/models/game_types.dart';
import 'package:super_mario_kingdom/game/models/level_data.dart';

void main() {
  group('WavSynthesizer & SoundManager', () {
    test('generates valid RIFF WAVE headers for all SFX and BGM tracks', () {
      final buffers = [
        WavSynthesizer.jump(),
        WavSynthesizer.coin(),
        WavSynthesizer.stomp(),
        WavSynthesizer.powerUp(),
        WavSynthesizer.fireball(),
        WavSynthesizer.brickBreak(),
        WavSynthesizer.dash(),
        WavSynthesizer.oneUp(),
        WavSynthesizer.hurt(),
        WavSynthesizer.spring(),
        WavSynthesizer.bossHit(),
        WavSynthesizer.win(),
        WavSynthesizer.checkpoint(),
        WavSynthesizer.bgmForWorld(0),
        WavSynthesizer.bgmForWorld(1),
        WavSynthesizer.bgmForWorld(2),
        WavSynthesizer.bgmForWorld(3),
      ];

      for (final bytes in buffers) {
        expect(bytes.length, greaterThan(44));
        expect(String.fromCharCodes(bytes.sublist(0, 4)), equals('RIFF'));
        expect(String.fromCharCodes(bytes.sublist(8, 12)), equals('WAVE'));
      }
    });

    test('SoundManager records played SFX and respects toggles', () async {
      final sound = SoundManager();
      await sound.playSfx('jump');
      await sound.playSfx('coin');
      expect(sound.playedLog, containsAll(['jump', 'coin']));

      sound.setSfxEnabled(false);
      await sound.setBgmEnabled(false);
      expect(sound.sfxEnabled, isFalse);
      expect(sound.bgmEnabled, isFalse);
    });
  });

  group('SaveManager persistence (32 Levels)', () {
    test('saves and reloads high score, stars, and audio preferences for 32 levels', () async {
      final tempDir = await Directory.systemTemp.createTemp('mario_save_test');
      final savePath = '${tempDir.path}${Platform.pathSeparator}save.json';

      final manager = SaveManager(overridePath: savePath);
      manager.data.sfxEnabled = false;
      await manager.recordLevelClear(
        levelIndex: 0,
        score: 4250,
        coins: 18,
        stars: 3,
      );
      await manager.recordLevelClear(
        levelIndex: 31,
        score: 99999,
        coins: 100,
        stars: 3,
      );

      final reloaded = SaveManager(overridePath: savePath);
      await reloaded.load();
      expect(reloaded.data.highScore, equals(99999));
      expect(reloaded.data.totalCoins, equals(118));
      expect(reloaded.data.sfxEnabled, isFalse);
      expect(reloaded.data.levels[0]?.cleared, isTrue);
      expect(reloaded.data.levels[0]?.stars, equals(3));
      expect(reloaded.data.levels[31]?.cleared, isTrue);
      expect(reloaded.data.levels[31]?.bestScore, equals(99999));

      await tempDir.delete(recursive: true);
    });
  });

  group('LevelBuilder (8 Worlds · 32 Levels)', () {
    test('builds all 32 levels with valid grid, spawns, checkpoints, flags, and bosses', () {
      expect(LevelBuilder.levelCount, equals(32));
      for (int i = 0; i < LevelBuilder.levelCount; i++) {
        final lvl = LevelBuilder.buildLevel(i);
        expect(lvl.cols, greaterThanOrEqualTo(100));
        expect(lvl.grid.length, equals(GamePhysics.worldRows));
        expect(lvl.enemies, isNotEmpty);
        expect(lvl.coins, isNotEmpty);
        expect(lvl.flagX, greaterThan(lvl.checkpointX));
        expect(lvl.checkpointX, greaterThan(lvl.spawnX));
      }

      // Check castle boss levels (every 4th level: 1-4, 2-4, ..., 8-4)
      for (int w = 1; w <= 8; w++) {
        final castleIdx = w * 4 - 1;
        final castleLvl = LevelBuilder.buildLevel(castleIdx);
        expect(castleLvl.hasBoss, isTrue, reason: 'World $w Castle should have boss');
        expect(
          castleLvl.enemies.any((e) => e.type == EnemyType.bowser || e.type == EnemyType.bossRex),
          isTrue,
          reason: 'World $w Castle must contain Bowser/Boss',
        );
      }

      // Final Castle 8-4 check
      final finalLvl = LevelBuilder.buildLevel(31);
      expect(finalLvl.code, equals('8-4'));
      expect(
        finalLvl.enemies.any((e) => (e.type == EnemyType.bowser || e.type == EnemyType.bossRex) && e.hp >= 5),
        isTrue,
      );
    });
  });

  group('GameEngine Physics, Mechanics & Camera', () {
    late SoundManager sound;
    late GameEngine engine;

    setUp(() {
      sound = SoundManager();
      engine = GameEngine(sound: sound, initialLevelIndex: 0);
      engine.setViewportSize(const Size(1280, 720));
      for (int i = 0; i < 30; i++) {
        engine.update(1 / 60);
      }
    });

    test('moves horizontally and clamps to world bounds', () {
      final startX = engine.player.x;
      engine.input.right = true;
      for (int i = 0; i < 30; i++) {
        engine.update(1 / 60);
      }
      expect(engine.player.x, greaterThan(startX + 40));
      expect(engine.player.facing, equals(1));

      engine.input.right = false;
      engine.input.left = true;
      for (int i = 0; i < 120; i++) {
        engine.update(1 / 60);
      }
      expect(engine.player.x, greaterThanOrEqualTo(0.0));
      expect(engine.player.facing, equals(-1));
    });

    test('jumps with coyote time and executes Air Dash with afterimages', () {
      expect(engine.player.onGround, isTrue);
      engine.input.jumpPressedThisFrame = true;
      engine.input.jumpHeld = true;
      engine.update(1 / 60);
      expect(engine.player.vy, lessThan(-500));
      expect(engine.player.onGround, isFalse);

      engine.input.dashPressedThisFrame = true;
      engine.update(1 / 60);
      expect(engine.player.dashTimer, greaterThan(0));
      expect(engine.player.afterimages, isNotEmpty);
      expect(sound.playedLog, containsAll(['jump', 'dash']));
    });

    test('hits ? coin block and ? power block to evolve Small -> Super -> Fire', () {
      const ts = GamePhysics.tileSize;
      engine.player.x = 12 * ts + 4;
      engine.player.y = 11 * ts + 2;
      engine.player.vy = -400;
      engine.update(1 / 60);

      expect(engine.grid[10][12], equals(TileType.usedBlock));
      expect(engine.coins, equals(1));
      expect(engine.score, greaterThanOrEqualTo(100));

      // Hit ? power block at col 17, row 10 -> spawns Mushroom
      engine.player.x = 17 * ts + 4;
      engine.player.y = 11 * ts + 2;
      engine.player.vy = -400;
      engine.update(1 / 60);
      expect(
        engine.items.any((it) => it.type == ItemType.mushroom),
        isTrue,
      );

      // Collect Mushroom -> SuperBig
      final mush = engine.items.firstWhere((it) => it.type == ItemType.mushroom);
      mush.emergeOffset = 0;
      engine.player.x = mush.x;
      engine.player.y = mush.y;
      engine.update(1 / 60);
      expect(engine.player.power, equals(PowerState.superBig));

      // Place a ? power block and hit as SuperBig -> spawns Fire Flower
      engine.grid[9][20] = TileType.questionPower;
      engine.player.x = 20 * ts + 4;
      engine.player.y = 10 * ts + 2;
      engine.player.vy = -400;
      engine.update(1 / 60);
      final flower =
          engine.items.firstWhere((it) => it.type == ItemType.fireFlower);
      flower.emergeOffset = 0;
      engine.player.x = flower.x;
      engine.player.y = flower.y;
      engine.update(1 / 60);
      expect(engine.player.power, equals(PowerState.fire));

      // Shoot Fireball!
      engine.input.firePressedThisFrame = true;
      engine.update(1 / 60);
      expect(engine.fireballs.where((f) => !f.fromBoss), isNotEmpty);
      expect(sound.playedLog, contains('fireball'));
    });

    test('stomps Goomba and bounces off Spring Pad with high jump velocity', () {
      final goomba =
          engine.enemies.firstWhere((e) => e.type == EnemyType.goomba);
      engine.player.x = goomba.x;
      engine.player.y = goomba.y - engine.player.height + 4;
      engine.player.vy = 180;
      engine.update(1 / 60);
      expect(goomba.squished, isTrue);
      expect(engine.player.vy, lessThan(0));
      expect(engine.player.comboCount, equals(1));

      // Spring pad bounce
      final spring = engine.springs.first;
      engine.player.x = spring.x;
      engine.player.y = spring.y - engine.player.height + 2;
      engine.player.vy = 120;
      engine.update(1 / 60);
      expect(engine.player.vy, lessThan(-750));
      expect(sound.playedLog, contains('spring'));
    });

    test('camera follows smoothly and stays strictly clamped within level bounds', () {
      engine.player.x = 0;
      for (int i = 0; i < 20; i++) {
        engine.update(1 / 60);
      }
      expect(engine.camera.x, greaterThanOrEqualTo(0.0));

      engine.player.x = engine.level.worldWidth - 40;
      for (int i = 0; i < 60; i++) {
        engine.update(1 / 60);
      }
      expect(
        engine.camera.x,
        lessThanOrEqualTo(engine.level.worldWidth - engine.camera.viewWidth + 0.01),
      );
    });

    test('checkpoint activates and restores player on life loss, then GameOver at 0 lives', () {
      engine.player.x = engine.level.checkpointX + 5;
      engine.update(1 / 60);
      expect(engine.checkpointReached, isTrue);

      engine.player.y = GamePhysics.worldHeight + 100;
      for (int i = 0; i < 90; i++) {
        engine.update(1 / 60);
      }
      expect(engine.lives, equals(2));
      expect(engine.status, equals(GameStatus.playing));
      expect(engine.player.x, closeTo(engine.level.checkpointX, 5));

      for (int attempt = 0; attempt < 2; attempt++) {
        engine.player.y = GamePhysics.worldHeight + 100;
        for (int i = 0; i < 90; i++) {
          engine.update(1 / 60);
        }
      }
      expect(engine.lives, equals(0));
      expect(engine.status, equals(GameStatus.gameOver));
    });

    test('Castle 1-4 Bowser defeat unlocks Goal and triggers levelClear', () {
      bool clearedCalled = false;
      final bossEngine = GameEngine(
        sound: sound,
        initialLevelIndex: 3, // World 1-4 Castle
        onLevelCleared: (idx, s, c, stars) {
          clearedCalled = true;
        },
      );
      bossEngine.setViewportSize(const Size(1280, 720));
      expect(bossEngine.bossDefeated, isFalse);

      // Trying to hit flagpole before boss defeat does NOT clear level
      bossEngine.player.x = bossEngine.level.flagX;
      bossEngine.update(1 / 60);
      expect(bossEngine.status, equals(GameStatus.playing));

      // Defeat Bowser via stomps or axe
      final boss = bossEngine.enemies.firstWhere((e) => e.type == EnemyType.bowser || e.type == EnemyType.bossRex);
      final int maxHp = boss.hp;
      for (int hit = 0; hit < maxHp; hit++) {
        boss.hitFlashTimer = 0;
        bossEngine.player.x = boss.x + 8;
        bossEngine.player.y = boss.y - bossEngine.player.height + 4;
        bossEngine.player.vy = 220;
        bossEngine.update(1 / 60);
      }
      expect(bossEngine.bossDefeated, isTrue);
      expect(boss.alive, isFalse);

      // Touch flagpole -> levelClear!
      bossEngine.player.x = bossEngine.level.flagX;
      bossEngine.update(1 / 60);
      expect(bossEngine.status, equals(GameStatus.levelClear));
      expect(clearedCalled, isTrue);
      expect(bossEngine.lastStarsEarned, greaterThanOrEqualTo(1));
    });

    test('Touching Golden Axe defeats Bowser and clears castle level', () {
      final castleEngine = GameEngine(
        sound: sound,
        initialLevelIndex: 3, // 1-4 Castle
      );
      expect(castleEngine.bossDefeated, isFalse);

      // Move Mario to the Axe tile
      final axeCol = castleEngine.level.cols - 6;
      const ts = GamePhysics.tileSize;
      castleEngine.player.x = axeCol * ts;
      castleEngine.player.y = 11 * ts;
      castleEngine.update(1 / 60);

      expect(castleEngine.bossDefeated, isTrue);
      expect(castleEngine.status, equals(GameStatus.levelClear));
    });
  });
}
