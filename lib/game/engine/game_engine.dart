import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../core/audio/sound_manager.dart';
import '../models/entities.dart';
import '../models/game_types.dart';
import '../models/level_data.dart';

class GameEngine extends ChangeNotifier {
  final SoundManager sound;
  final math.Random _rng = math.Random();

  late LevelDefinition level;
  late List<List<TileType>> grid;
  late PlayerState player;
  final InputState input = InputState();
  final CameraState camera = CameraState();

  List<EnemyEntity> enemies = [];
  List<ItemEntity> items = [];
  List<FireballEntity> fireballs = [];
  List<MovingPlatform> platforms = [];
  List<SpringPad> springs = [];
  List<FireBar> fireBars = [];
  List<HammerProjectile> hammerProjectiles = [];
  List<TileBump> tileBumps = [];
  List<Particle> particles = [];
  List<FloatingText> floatingTexts = [];

  GameStatus status = GameStatus.playing;
  int currentLevelIndex = 0;
  int score = 0;
  int coins = 0;
  int lives = 3;
  double timeLeft = 300;
  double elapsedTime = 0;

  bool checkpointReached = false;
  double deathTimer = 0;
  double flagSlideProgress = 0;
  bool flagSliding = false;
  bool bossDefeated = false;
  int lastStarsEarned = 0;
  int lastTimeBonus = 0;

  void Function(int levelIndex, int score, int coins, int stars)? onLevelCleared;

  GameEngine({
    required this.sound,
    int initialLevelIndex = 0,
    this.onLevelCleared,
  }) {
    loadLevel(initialLevelIndex, resetStats: true);
  }

  void loadLevel(int index, {bool resetStats = false}) {
    currentLevelIndex = index.clamp(0, LevelBuilder.levelCount - 1);
    level = LevelBuilder.buildLevel(currentLevelIndex);
    grid = level.grid.map((row) => List<TileType>.from(row)).toList();

    if (resetStats) {
      score = 0;
      coins = 0;
      lives = 3;
    }

    player = PlayerState(x: level.spawnX, y: level.spawnY);
    player.inWater = level.variant == LevelVariant.water;
    enemies = level.enemies.map((e) => EnemyEntity(
      id: e.id,
      type: e.type,
      x: e.x,
      y: e.y,
      vx: e.vx,
      vy: e.vy,
      width: e.width,
      height: e.height,
      hp: e.hp,
      maxHp: e.maxHp,
      hasWings: e.hasWings,
    )).toList();
    items = level.coins.map((c) => ItemEntity(
      id: c.id,
      type: c.type,
      x: c.x,
      y: c.y,
      vx: c.vx,
      vy: c.vy,
      width: c.width,
      height: c.height,
      emergeOffset: c.emergeOffset,
      floatingCoin: c.floatingCoin,
    )).toList();
    fireballs = [];
    platforms = level.platforms;
    springs = level.springs;
    fireBars = level.fireBars.map((fb) => FireBar(
      centerX: fb.centerX,
      centerY: fb.centerY,
      length: fb.length,
      speed: fb.speed,
      angle: fb.angle,
      ballCount: fb.ballCount,
    )).toList();
    hammerProjectiles = [];
    tileBumps = [];
    particles = [];
    floatingTexts = [];

    timeLeft = level.timeLimit.toDouble();
    checkpointReached = false;
    flagSliding = false;
    flagSlideProgress = 0;
    bossDefeated = !level.hasBoss;
    status = GameStatus.playing;
    deathTimer = 0;
    lastStarsEarned = 0;
    lastTimeBonus = 0;
    input.clearAll();

    camera.reset(
      (player.x - camera.viewWidth * 0.3).clamp(
          0.0, math.max(0.0, level.worldWidth - camera.viewWidth)),
      0.0,
    );

    sound.playBgm(currentLevelIndex);
    notifyListeners();
  }

  void respawnAtCheckpoint() {
    final fresh = LevelBuilder.buildLevel(currentLevelIndex);
    grid = fresh.grid.map((row) => List<TileType>.from(row)).toList();
    enemies = fresh.enemies.map((e) => EnemyEntity(
      id: e.id,
      type: e.type,
      x: e.x,
      y: e.y,
      vx: e.vx,
      vy: e.vy,
      width: e.width,
      height: e.height,
      hp: e.hp,
      maxHp: e.maxHp,
      hasWings: e.hasWings,
    )).toList();
    fireballs = [];
    hammerProjectiles = [];
    platforms = fresh.platforms;
    springs = fresh.springs;
    fireBars = fresh.fireBars.map((fb) => FireBar(
      centerX: fb.centerX,
      centerY: fb.centerY,
      length: fb.length,
      speed: fb.speed,
      angle: fb.angle,
      ballCount: fb.ballCount,
    )).toList();
    tileBumps = [];
    particles = [];
    floatingTexts = [];

    final double sx = checkpointReached ? level.checkpointX : level.spawnX;
    final double sy = checkpointReached ? level.checkpointY : level.spawnY;
    player = PlayerState(x: sx, y: sy);
    player.inWater = level.variant == LevelVariant.water;
    player.invulnerableTimer = 1.6;
    timeLeft = level.timeLimit.toDouble();
    bossDefeated = !level.hasBoss;
    status = GameStatus.playing;
    input.clearAll();

    camera.reset(
      (player.x - camera.viewWidth * 0.3).clamp(
          0.0, math.max(0.0, level.worldWidth - camera.viewWidth)),
      0.0,
    );
    sound.playBgm(currentLevelIndex);
    notifyListeners();
  }

  void togglePause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
      input.clearAll();
      sound.stopBgm();
      notifyListeners();
    } else if (status == GameStatus.paused) {
      status = GameStatus.playing;
      sound.playBgm(currentLevelIndex);
      notifyListeners();
    }
  }

  void setViewportSize(Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double aspect = size.width / size.height;
    if (aspect >= 1.0) {
      camera.viewHeight = GamePhysics.worldHeight;
      camera.viewWidth = camera.viewHeight * aspect;
    } else {
      camera.viewWidth = 480.0;
      camera.viewHeight = camera.viewWidth / aspect;
    }
    _clampCamera();
  }

  void update(double rawDt) {
    final double dt = rawDt.clamp(0.0, 0.033);
    if (dt <= 0) return;

    elapsedTime += dt;
    _updateParticles(dt);
    _updateFloatingTexts(dt);
    _updateCameraShake(dt);

    if (status == GameStatus.paused ||
        status == GameStatus.gameOver ||
        status == GameStatus.victory) {
      input.resetFrameEdges();
      return;
    }

    if (status == GameStatus.dying) {
      deathTimer -= dt;
      player.vy += GamePhysics.gravity * dt;
      player.y += player.vy * dt;
      if (deathTimer <= 0) {
        lives--;
        if (lives <= 0) {
          status = GameStatus.gameOver;
          sound.stopBgm();
        } else {
          respawnAtCheckpoint();
        }
      }
      input.resetFrameEdges();
      notifyListeners();
      return;
    }

    if (status == GameStatus.levelClear) {
      if (flagSliding) {
        flagSlideProgress = (flagSlideProgress + dt * 1.4).clamp(0.0, 1.0);
        final double targetY = 14 * GamePhysics.tileSize - player.height;
        player.y = player.y + (targetY - player.y) * (dt * 6).clamp(0.0, 1.0);
        if (flagSlideProgress >= 1.0) {
          flagSliding = false;
        }
      }
      input.resetFrameEdges();
      notifyListeners();
      return;
    }

    timeLeft = math.max(0.0, timeLeft - dt);
    if (timeLeft <= 0) {
      _killPlayer();
      input.resetFrameEdges();
      notifyListeners();
      return;
    }

    _updatePlatforms(dt);
    _updateSprings(dt);
    _updateFireBars(dt);
    _updateHammerProjectiles(dt);
    _updateTileBumps(dt);
    _updatePlayer(dt);
    _updateItems(dt);
    _updateEnemies(dt);
    _updateFireballs(dt);
    _checkCheckpoint();
    _checkGoalFlagpole();
    _updateCamera(dt);

    input.resetFrameEdges();
    notifyListeners();
  }

  void _updatePlatforms(double dt) {
    for (final p in platforms) {
      final oldX = p.x;
      final oldY = p.y;
      p.progress += p.dir * p.speed * dt;
      if (p.progress >= 1.0) {
        p.progress = 1.0;
        p.dir = -1;
      } else if (p.progress <= 0.0) {
        p.progress = 0.0;
        p.dir = 1;
      }
      final double eased = 0.5 - 0.5 * math.cos(p.progress * math.pi);
      p.x = p.startX + (p.endX - p.startX) * eased;
      p.y = p.startY + (p.endY - p.startY) * eased;
      p.dx = p.x - oldX;
      p.dy = p.y - oldY;
    }
  }

  void _updateSprings(double dt) {
    for (final s in springs) {
      if (s.compressTimer > 0) {
        s.compressTimer = math.max(0.0, s.compressTimer - dt);
      }
    }
  }

  void _updateFireBars(double dt) {
    for (final fb in fireBars) {
      fb.angle += fb.speed * dt;
      final double segLen = fb.length / fb.ballCount;
      for (int i = 1; i <= fb.ballCount; i++) {
        final double dist = i * segLen;
        final double bx = fb.centerX + math.cos(fb.angle) * dist;
        final double by = fb.centerY + math.sin(fb.angle) * dist;
        final Rect ballRect = Rect.fromCircle(center: Offset(bx, by), radius: 6.5);

        if (player.rect.overlaps(ballRect)) {
          if (player.starTimer <= 0 &&
              player.invulnerableTimer <= 0 &&
              player.dashTimer <= 0) {
            _hurtPlayer();
          }
        }
      }
    }
  }

  void _updateHammerProjectiles(double dt) {
    for (int i = hammerProjectiles.length - 1; i >= 0; i--) {
      final h = hammerProjectiles[i];
      if (!h.active) {
        hammerProjectiles.removeAt(i);
        continue;
      }
      h.life -= dt;
      h.animTimer += dt * 10;
      h.vy += GamePhysics.gravity * 0.7 * dt;
      h.x += h.vx * dt;
      h.y += h.vy * dt;

      if (h.life <= 0 || h.y > GamePhysics.worldHeight + 48) {
        h.active = false;
        continue;
      }

      if (player.rect.overlaps(h.rect)) {
        if (player.starTimer <= 0 &&
            player.invulnerableTimer <= 0 &&
            player.dashTimer <= 0) {
          h.active = false;
          _hurtPlayer();
        }
      }
    }
  }

  void _updateTileBumps(double dt) {
    for (int i = tileBumps.length - 1; i >= 0; i--) {
      tileBumps[i].timer -= dt;
      if (tileBumps[i].timer <= 0) {
        tileBumps.removeAt(i);
      }
    }
  }

  void _updatePlayer(double dt) {
    final bool isWater = level.variant == LevelVariant.water;
    player.inWater = isWater;

    if (player.coyoteTimer > 0) player.coyoteTimer -= dt;
    if (player.jumpBufferTimer > 0) player.jumpBufferTimer -= dt;
    if (player.invulnerableTimer > 0) player.invulnerableTimer -= dt;
    if (player.starTimer > 0) player.starTimer -= dt;
    if (player.dashCooldownTimer > 0) player.dashCooldownTimer -= dt;
    if (player.fireCooldown > 0) player.fireCooldown -= dt;
    if (player.comboTimer > 0) {
      player.comboTimer -= dt;
      if (player.comboTimer <= 0) {
        player.comboCount = 0;
      }
    }
    player.feverMeter = math.max(0.0, player.feverMeter - dt * 0.06);

    player.squashX += (1.0 - player.squashX) * (dt * 14).clamp(0.0, 1.0);
    player.squashY += (1.0 - player.squashY) * (dt * 14).clamp(0.0, 1.0);

    for (int i = player.afterimages.length - 1; i >= 0; i--) {
      player.afterimages[i].life -= dt;
      if (player.afterimages[i].life <= 0) {
        player.afterimages.removeAt(i);
      }
    }

    final bool wasCrouching = player.crouching;
    player.crouching = input.down && player.onGround && player.power != PowerState.small;
    if (player.crouching && !wasCrouching) {
      player.y += 16.0;
    } else if (!player.crouching && wasCrouching) {
      player.y -= 16.0;
      if (_collidesWithSolidTiles(player.rect)) {
        player.crouching = true;
        player.y += 16.0;
      }
    }

    if (input.down && !player.onGround && !player.groundPounding && player.dashTimer <= 0 && !isWater) {
      player.groundPounding = true;
      player.vx *= 0.2;
      player.vy = 540.0;
    }

    if (input.dashPressedThisFrame &&
        player.dashTimer <= 0 &&
        player.dashCooldownTimer <= 0 &&
        (player.onGround || player.airDashAvailable) &&
        !isWater) {
      player.dashTimer = GamePhysics.dashDuration;
      player.dashCooldownTimer = GamePhysics.dashCooldown;
      if (!player.onGround) {
        player.airDashAvailable = false;
      }
      player.groundPounding = false;
      player.vx = player.facing * GamePhysics.dashSpeed;
      player.vy = 0;
      player.squashX = 1.28;
      player.squashY = 0.78;
      sound.playSfx('dash');
      _spawnBurst(
        player.x + player.width / 2,
        player.y + player.height / 2,
        const Color(0xFF00F5D4),
        count: 10,
      );
    }

    if (input.firePressedThisFrame &&
        player.power == PowerState.fire &&
        player.fireCooldown <= 0) {
      final activePlayerFireballs = fireballs.where((f) => !f.fromBoss).length;
      if (activePlayerFireballs < 3) {
        player.fireCooldown = 0.22;
        fireballs.add(FireballEntity(
          x: player.x + (player.facing > 0 ? player.width + 4 : -4),
          y: player.y + player.height * 0.45,
          vx: player.facing * 430.0,
          vy: 60.0,
        ));
        sound.playSfx('fireball');
      }
    }

    if (input.jumpPressedThisFrame) {
      player.jumpBufferTimer = GamePhysics.jumpBufferDuration;
    }

    if (isWater) {
      // WATER SWIMMING
      final double maxWaterSpeed = input.runHeld ? 190.0 : GamePhysics.waterWalkSpeed;
      if (input.left && !input.right) {
        player.facing = -1;
        player.vx = math.max(-maxWaterSpeed, player.vx - 800.0 * dt);
      } else if (input.right && !input.left) {
        player.facing = 1;
        player.vx = math.min(maxWaterSpeed, player.vx + 800.0 * dt);
      } else {
        final double decel = 600.0 * dt;
        if (player.vx.abs() <= decel) {
          player.vx = 0;
        } else {
          player.vx -= player.vx.sign * decel;
        }
      }

      if (input.jumpPressedThisFrame) {
        player.vy = GamePhysics.waterSwimVelocity;
        player.swimAnimTimer = 0.3;
        sound.playSfx('jump');
      }
      player.vy = math.min(GamePhysics.waterMaxFallSpeed, player.vy + GamePhysics.waterGravity * dt);
      if (player.swimAnimTimer > 0) player.swimAnimTimer -= dt;
    } else if (player.dashTimer > 0) {
      player.dashTimer -= dt;
      player.vx = player.facing * GamePhysics.dashSpeed;
      player.vy = 0;
      player.afterimages.add(Afterimage(
        x: player.x,
        y: player.y,
        width: player.width,
        height: player.height,
        facing: player.facing,
        life: 0.18,
        color: player.starTimer > 0
            ? const Color(0xFFFFD60A)
            : const Color(0xFF00F5D4),
      ));
    } else {
      // REGULAR OVERWORLD MOVEMENT
      final double maxSpeed =
          input.runHeld ? GamePhysics.runSpeed : GamePhysics.walkSpeed;
      final double accel =
          player.onGround ? GamePhysics.groundAccel : GamePhysics.airAccel;

      if (input.left && !input.right && !player.crouching) {
        player.facing = -1;
        player.vx -= accel * dt;
        if (player.vx < -maxSpeed) player.vx = -maxSpeed;
      } else if (input.right && !input.left && !player.crouching) {
        player.facing = 1;
        player.vx += accel * dt;
        if (player.vx > maxSpeed) player.vx = maxSpeed;
      } else {
        final double decel =
            (player.onGround ? GamePhysics.groundFriction : 450.0) * dt;
        if (player.vx.abs() <= decel) {
          player.vx = 0;
        } else {
          player.vx -= player.vx.sign * decel;
        }
      }

      // Enhanced Jump (jumpVelocity = -700 for high jumps)
      if (player.jumpBufferTimer > 0 &&
          (player.onGround || player.coyoteTimer > 0)) {
        player.vy = GamePhysics.jumpVelocity;
        player.onGround = false;
        player.coyoteTimer = 0;
        player.jumpBufferTimer = 0;
        player.groundPounding = false;
        player.squashX = 0.78;
        player.squashY = 1.26;
        sound.playSfx('jump');
        _spawnBurst(
          player.x + player.width / 2,
          player.y + player.height,
          const Color(0xFFFFFFFF),
          count: 5,
        );
      }

      // Variable jump height
      if (!input.jumpHeld && player.vy < -240.0) {
        player.vy += GamePhysics.gravity * 1.5 * dt;
      }

      final double grav = player.groundPounding
          ? GamePhysics.gravity * 2.1
          : GamePhysics.gravity;
      player.vy = math.min(GamePhysics.maxFallSpeed, player.vy + grav * dt);
    }

    player.x += player.vx * dt;
    if (player.x < 0) {
      player.x = 0;
      player.vx = 0;
    } else if (player.x + player.width > level.worldWidth) {
      player.x = level.worldWidth - player.width;
      player.vx = 0;
    }
    _resolveHorizontalTileCollisions();

    final bool wasOnGround = player.onGround;
    player.onGround = false;
    player.y += player.vy * dt;
    _resolveVerticalTileCollisions(wasOnGround);
    _resolveMovingPlatformCollisions(wasOnGround);
    _checkSpringPads();

    if (player.onGround) {
      player.coyoteTimer = GamePhysics.coyoteDuration;
      player.airDashAvailable = true;
      if (player.groundPounding) {
        player.groundPounding = false;
        camera.triggerShake(5.5, 0.14);
        _spawnBurst(
          player.x + player.width / 2,
          player.y + player.height,
          const Color(0xFFFFD60A),
          count: 10,
        );
      }
      if (!wasOnGround) {
        player.squashX = 1.24;
        player.squashY = 0.78;
      }
    }

    if (player.vx.abs() > 15 && player.onGround) {
      player.walkAnimTimer += dt * (player.vx.abs() / 160.0);
    } else {
      player.walkAnimTimer = 0;
    }

    if (_touchesLava(player.rect) || player.y > GamePhysics.worldHeight + 48) {
      _killPlayer();
    }
  }

  bool _collidesWithSolidTiles(Rect r) {
    const double ts = GamePhysics.tileSize;
    final int leftCol = (r.left / ts).floor().clamp(0, level.cols - 1);
    final int rightCol = ((r.right - 0.01) / ts).floor().clamp(0, level.cols - 1);
    final int topRow = (r.top / ts).floor().clamp(0, LevelBuilder.rows - 1);
    final int bottomRow =
        ((r.bottom - 0.01) / ts).floor().clamp(0, LevelBuilder.rows - 1);

    for (int row = topRow; row <= bottomRow; row++) {
      for (int col = leftCol; col <= rightCol; col++) {
        if (grid[row][col].isSolid) {
          return true;
        }
      }
    }
    return false;
  }

  bool _touchesLava(Rect r) {
    const double ts = GamePhysics.tileSize;
    final int leftCol = (r.left / ts).floor().clamp(0, level.cols - 1);
    final int rightCol = ((r.right - 0.01) / ts).floor().clamp(0, level.cols - 1);
    final int topRow = (r.top / ts).floor().clamp(0, LevelBuilder.rows - 1);
    final int bottomRow =
        ((r.bottom - 0.01) / ts).floor().clamp(0, LevelBuilder.rows - 1);
    for (int row = topRow; row <= bottomRow; row++) {
      for (int col = leftCol; col <= rightCol; col++) {
        if (grid[row][col] == TileType.lava) return true;
      }
    }
    return false;
  }

  void _resolveHorizontalTileCollisions() {
    const double ts = GamePhysics.tileSize;
    final Rect r = player.rect;
    final int leftCol = (r.left / ts).floor().clamp(0, level.cols - 1);
    final int rightCol = ((r.right - 0.01) / ts).floor().clamp(0, level.cols - 1);
    final int topRow = (r.top / ts).floor().clamp(0, LevelBuilder.rows - 1);
    final int bottomRow =
        ((r.bottom - 0.01) / ts).floor().clamp(0, LevelBuilder.rows - 1);

    for (int row = topRow; row <= bottomRow; row++) {
      for (int col = leftCol; col <= rightCol; col++) {
        final tile = grid[row][col];
        if (tile == TileType.axe) {
          _triggerAxeVictory();
          continue;
        }
        if (!tile.isSolid) continue;
        final Rect tileRect = Rect.fromLTWH(col * ts, row * ts, ts, ts);
        if (!player.rect.overlaps(tileRect)) continue;
        if (player.vx > 0) {
          player.x = tileRect.left - player.width;
          player.vx = 0;
        } else if (player.vx < 0) {
          player.x = tileRect.right;
          player.vx = 0;
        }
      }
    }
  }

  void _resolveVerticalTileCollisions(bool wasOnGround) {
    const double ts = GamePhysics.tileSize;
    final Rect r = player.rect;
    final int leftCol = (r.left / ts).floor().clamp(0, level.cols - 1);
    final int rightCol = ((r.right - 0.01) / ts).floor().clamp(0, level.cols - 1);
    final int topRow = (r.top / ts).floor().clamp(0, LevelBuilder.rows - 1);
    final int bottomRow =
        ((r.bottom - 0.01) / ts).floor().clamp(0, LevelBuilder.rows - 1);

    for (int row = topRow; row <= bottomRow; row++) {
      for (int col = leftCol; col <= rightCol; col++) {
        final tile = grid[row][col];
        if (tile == TileType.axe) {
          _triggerAxeVictory();
          continue;
        }
        if (!tile.isSolid) continue;
        final Rect tileRect = Rect.fromLTWH(col * ts, row * ts, ts, ts);
        if (!player.rect.overlaps(tileRect)) continue;

        if (player.vy >= 0) {
          player.y = tileRect.top - player.height;
          player.vy = 0;
          player.onGround = true;
        } else if (player.vy < 0) {
          player.y = tileRect.bottom;
          player.vy = 20.0;
          final double centerX = player.x + player.width / 2;
          final int hitCol = (centerX / ts).floor().clamp(0, level.cols - 1);
          if (grid[row][hitCol].isSolid) {
            _hitBlockFromBelow(hitCol, row);
          } else {
            _hitBlockFromBelow(col, row);
          }
          break;
        }
      }
    }
  }

  void _triggerAxeVictory() {
    if (bossDefeated && status == GameStatus.levelClear) return;
    bossDefeated = true;
    for (final e in enemies) {
      if (e.type == EnemyType.bowser || e.type == EnemyType.bossRex) {
        e.alive = false;
      }
    }
    status = GameStatus.levelClear;
    lastTimeBonus = timeLeft.round() * 10;
    score += lastTimeBonus + 5000;
    lastStarsEarned = 1 +
        (coins >= 12 ? 1 : 0) +
        (timeLeft >= level.timeLimit * 0.35 ? 1 : 0);

    sound.stopBgm();
    sound.playSfx('win');
    camera.triggerShake(9.0, 0.4);
    _addScore(5000, player.x, player.y - 20, const Color(0xFFFFD60A));
    _spawnBurst(player.x, player.y, const Color(0xFFFFD60A), count: 35);

    onLevelCleared?.call(currentLevelIndex, score, coins, lastStarsEarned);
  }

  void _hitBlockFromBelow(int col, int row) {
    final TileType tile = grid[row][col];
    const double ts = GamePhysics.tileSize;
    final double bx = col * ts;
    final double by = row * ts;

    final Rect above = Rect.fromLTWH(bx - 2, by - 14, ts + 4, 16);
    for (final e in enemies) {
      if (e.alive && !e.squished && e.type != EnemyType.piranha && e.rect.overlaps(above)) {
        _defeatEnemy(e, bouncePlayer: false, basePoints: 100);
      }
    }

    if (tile.isQuestion) {
      grid[row][col] = TileType.usedBlock;
      tileBumps.add(TileBump(col, row));
      if (tile == TileType.questionCoin) {
        _addCoins(1);
        _addScore(100, bx + ts / 2, by - 10, const Color(0xFFFFEA59));
        _spawnBurst(bx + ts / 2, by - 8, const Color(0xFFFFD60A), count: 8);
      } else if (tile == TileType.questionPower) {
        final itemType = player.power == PowerState.small
            ? ItemType.mushroom
            : ItemType.fireFlower;
        items.add(ItemEntity(
          id: 'item_${col}_${row}_${elapsedTime.toStringAsFixed(2)}',
          type: itemType,
          x: bx + 4,
          y: by - 26,
          vx: itemType == ItemType.mushroom ? 85.0 : 0.0,
          emergeOffset: 24.0,
        ));
        sound.playSfx('powerup');
      } else if (tile == TileType.questionStar) {
        items.add(ItemEntity(
          id: 'star_${col}_$row',
          type: ItemType.starman,
          x: bx + 4,
          y: by - 26,
          vx: 115.0,
          vy: -240.0,
          emergeOffset: 24.0,
        ));
        sound.playSfx('powerup');
      } else if (tile == TileType.questionOneUp) {
        items.add(ItemEntity(
          id: 'oneup_${col}_$row',
          type: ItemType.oneUp,
          x: bx + 4,
          y: by - 26,
          vx: 85.0,
          emergeOffset: 24.0,
        ));
        sound.playSfx('powerup');
      }
    } else if (tile == TileType.brick || tile == TileType.undergroundBrick || tile == TileType.castleStone) {
      if (player.power != PowerState.small) {
        grid[row][col] = TileType.empty;
        sound.playSfx('brick');
        camera.triggerShake(4.0, 0.12);
        _addScore(50, bx + ts / 2, by, const Color(0xFFFF8F5C));
        for (int k = 0; k < 4; k++) {
          particles.add(Particle(
            x: bx + (k.isEven ? 6 : 20),
            y: by + (k < 2 ? 6 : 20),
            vx: (k.isEven ? -1 : 1) * (90 + _rng.nextDouble() * 80),
            vy: -260 - (k < 2 ? 90 : 20),
            size: 9,
            color: level.theme.brickColor,
            maxLife: 0.75,
            square: true,
          ));
        }
      } else {
        tileBumps.add(TileBump(col, row));
        sound.playSfx('stomp');
      }
    }
  }

  void _resolveMovingPlatformCollisions(bool wasOnGround) {
    for (final p in platforms) {
      final Rect pr = p.rect;
      final Rect mRect = player.rect;
      final bool horizontallyAligned =
          mRect.right > pr.left + 2 && mRect.left < pr.right - 2;
      if (!horizontallyAligned) continue;

      final double prevBottom = mRect.bottom - player.vy * 0.016 - p.dy;
      if (player.vy >= 0 &&
          mRect.bottom >= pr.top &&
          mRect.bottom <= pr.top + 18 &&
          prevBottom <= pr.top + 12) {
        player.y = pr.top - player.height;
        player.vy = 0;
        player.onGround = true;
        player.x = (player.x + p.dx).clamp(0.0, level.worldWidth - player.width);
      }
    }
  }

  void _checkSpringPads() {
    for (final s in springs) {
      if (player.vy >= 0 && player.rect.overlaps(s.rect)) {
        player.y = s.rect.top - player.height;
        player.vy = player.groundPounding
            ? GamePhysics.springVelocity * 1.12
            : GamePhysics.springVelocity;
        player.onGround = false;
        player.groundPounding = false;
        player.airDashAvailable = true;
        player.squashX = 0.74;
        player.squashY = 1.32;
        s.compressTimer = 0.22;
        sound.playSfx('spring');
        _spawnBurst(s.x + s.width / 2, s.y, const Color(0xFFFFEA59), count: 10);
      }
    }
  }

  void _updateItems(double dt) {
    const double ts = GamePhysics.tileSize;
    for (final item in items) {
      if (item.collected) continue;
      item.animTimer += dt;

      if (item.emergeOffset > 0) {
        final double step = math.min(item.emergeOffset, 64.0 * dt);
        item.emergeOffset -= step;
      } else if (!item.floatingCoin) {
        if (item.type == ItemType.mushroom ||
            item.type == ItemType.oneUp ||
            item.type == ItemType.starman) {
          item.vy = math.min(GamePhysics.maxFallSpeed, item.vy + GamePhysics.gravity * dt);
          item.x += item.vx * dt;
          final int checkCol = item.vx >= 0
              ? ((item.x + item.width) / ts).floor()
              : (item.x / ts).floor();
          final int midRow = ((item.y + item.height * 0.5) / ts).floor();
          if (checkCol >= 0 &&
              checkCol < level.cols &&
              midRow >= 0 &&
              midRow < LevelBuilder.rows &&
              grid[midRow][checkCol].isSolid) {
            item.vx = -item.vx;
            item.x += item.vx * dt * 2;
          }

          item.y += item.vy * dt;
          final int footRow = ((item.y + item.height) / ts).floor();
          final int leftCol = (item.x / ts).floor().clamp(0, level.cols - 1);
          final int rightCol =
              ((item.x + item.width - 1) / ts).floor().clamp(0, level.cols - 1);
          if (footRow >= 0 && footRow < LevelBuilder.rows) {
            if (grid[footRow][leftCol].isSolid ||
                grid[footRow][rightCol].isSolid) {
              item.y = footRow * ts - item.height;
              item.vy = item.type == ItemType.starman ? -360.0 : 0.0;
            }
          }
          if (item.y > GamePhysics.worldHeight + 40) {
            item.collected = true;
          }
        }
      }

      if (player.rect.overlaps(item.rect)) {
        _collectItem(item);
      }
    }
  }

  void _collectItem(ItemEntity item) {
    item.collected = true;
    final double cx = item.x + item.width / 2;
    final double cy = item.y;
    switch (item.type) {
      case ItemType.coin:
        _addCoins(1);
        _addScore(100, cx, cy, const Color(0xFFFFEA59));
        _spawnBurst(cx, cy + 8, const Color(0xFFFFD60A), count: 6);
      case ItemType.mushroom:
        if (player.power == PowerState.small) {
          player.y -= 18.0;
          player.power = PowerState.superBig;
        }
        sound.playSfx('powerup');
        _addScore(1000, cx, cy, const Color(0xFFFF595E));
        _spawnBurst(cx, cy + 8, const Color(0xFFFF595E), count: 14);
      case ItemType.fireFlower:
        if (player.power == PowerState.small) {
          player.y -= 18.0;
        }
        player.power = PowerState.fire;
        sound.playSfx('powerup');
        _addScore(1000, cx, cy, const Color(0xFFFF924C));
        _spawnBurst(cx, cy + 8, const Color(0xFFFF924C), count: 16);
      case ItemType.starman:
        player.starTimer = 9.0;
        sound.playSfx('powerup');
        _addScore(1000, cx, cy, const Color(0xFF00F5D4));
        _spawnBurst(cx, cy + 8, const Color(0xFFFFEA59), count: 18);
      case ItemType.oneUp:
        lives++;
        sound.playSfx('oneup');
        floatingTexts.add(FloatingText(
          x: cx,
          y: cy,
          text: '1-UP!',
          color: const Color(0xFF38E54D),
        ));
        _spawnBurst(cx, cy + 8, const Color(0xFF38E54D), count: 14);
    }
  }

  void _updateEnemies(double dt) {
    const double ts = GamePhysics.tileSize;
    for (final e in enemies) {
      if (!e.alive) continue;
      e.animTimer += dt;
      if (e.hitFlashTimer > 0) e.hitFlashTimer -= dt;

      if (e.squished) {
        e.squishTimer -= dt;
        if (e.squishTimer <= 0) e.alive = false;
        continue;
      }

      if (!e.shellMoving &&
          e.type != EnemyType.bossRex &&
          e.type != EnemyType.bowser &&
          (e.x < camera.x - 180 || e.x > camera.x + camera.viewWidth + 240)) {
        continue;
      }

      if (e.type == EnemyType.piranha) {
        e.phaseTimer += dt;
        final double cycle = e.phaseTimer % 3.4;
        final bool playerClose = (player.x - e.originX).abs() < 36;
        double offsetY = 0;
        if (cycle < 1.1) {
          offsetY = playerClose ? 32.0 : (1.0 - cycle / 1.1) * 32.0;
        } else if (cycle < 2.2) {
          offsetY = 0.0;
        } else {
          offsetY = ((cycle - 2.2) / 1.2).clamp(0.0, 1.0) * 32.0;
        }
        e.y = e.originY + offsetY;
      } else if (e.type == EnemyType.podoboo) {
        // Podoboo jumps straight up and falls back
        e.phaseTimer += dt;
        e.vy += GamePhysics.gravity * 0.8 * dt;
        e.y += e.vy * dt;
        if (e.y > e.originY + 16) {
          e.y = e.originY + 16;
          if (e.phaseTimer % 2.5 < dt) {
            e.vy = -620.0; // Launch out of lava
          }
        }
      } else if (e.type == EnemyType.lakitu) {
        // Lakitu flies at top of screen, tracking player
        final double targetX = player.x + (player.facing * 40.0);
        e.x += (targetX - e.x) * (dt * 1.5);
        e.y = 2.5 * ts + math.sin(e.animTimer * 3) * 8.0;

        e.throwTimer += dt;
        if (e.throwTimer > 3.2) {
          e.throwTimer = 0;
          enemies.add(EnemyEntity(
            id: 'spiny_drop_${e.x.toInt()}_${elapsedTime.toInt()}',
            type: EnemyType.spiny,
            x: e.x,
            y: e.y + 16,
            vx: player.x < e.x ? -60 : 60,
            vy: -120.0,
          ));
        }
      } else if (e.type == EnemyType.hammerBro) {
        // Hammer bro hops and throws hammers
        e.jumpTimer += dt;
        e.throwTimer += dt;
        e.facing = player.x < e.x ? -1 : 1;

        if (e.throwTimer > 1.8) {
          e.throwTimer = 0;
          hammerProjectiles.add(HammerProjectile(
            x: e.x + (e.facing > 0 ? e.width : 0),
            y: e.y + 4,
            vx: e.facing * (160.0 + _rng.nextDouble() * 60.0),
            vy: -320.0,
          ));
        }

        if (e.jumpTimer > 2.8) {
          e.jumpTimer = 0;
          e.vy = -400.0;
        }
        e.vy = math.min(GamePhysics.maxFallSpeed, e.vy + GamePhysics.gravity * dt);
        e.y += e.vy * dt;
        final int footRow = ((e.y + e.height) / ts).floor();
        final int lCol = (e.x / ts).floor().clamp(0, level.cols - 1);
        if (footRow >= 0 && footRow < LevelBuilder.rows && grid[footRow][lCol].isSolid) {
          e.y = footRow * ts - e.height;
          e.vy = 0;
        }
      } else if (e.type == EnemyType.blooper) {
        // Blooper pulses in water/air toward player
        e.phaseTimer += dt;
        if (e.phaseTimer % 2.0 < 0.6) {
          e.vy = -120.0;
          e.vx = player.x < e.x ? -70 : 70;
        } else {
          e.vy = 60.0;
          e.vx *= 0.95;
        }
        e.x += e.vx * dt;
        e.y += e.vy * dt;
      } else if (e.type == EnemyType.cheepCheep) {
        // Cheep cheep swims horizontally
        e.x += e.vx * dt;
        e.y += math.sin(e.animTimer * 4) * 1.5;
      } else if (e.type == EnemyType.bulletBill) {
        // Direct horizontal flight
        e.x += e.vx * dt;
      } else if (e.type == EnemyType.koopaParatroopa) {
        // Paratroopa bounces high
        e.vy = math.min(GamePhysics.maxFallSpeed, e.vy + GamePhysics.gravity * 0.7 * dt);
        e.x += e.vx * dt;
        e.y += e.vy * dt;
        final int footRow = ((e.y + e.height) / ts).floor();
        final int lCol = (e.x / ts).floor().clamp(0, level.cols - 1);
        if (footRow >= 0 && footRow < LevelBuilder.rows && grid[footRow][lCol].isSolid) {
          e.y = footRow * ts - e.height;
          e.vy = -450.0; // Bounce back up!
        }
      } else if (e.type == EnemyType.bossRex || e.type == EnemyType.bowser) {
        _updateBowser(e, dt);
      } else {
        // Standard walker / sliding shell
        e.vy = math.min(GamePhysics.maxFallSpeed, e.vy + GamePhysics.gravity * dt);
        e.x += e.vx * dt;

        final int wallCol = e.vx >= 0
            ? ((e.x + e.width) / ts).floor()
            : (e.x / ts).floor();
        final int topR = ((e.y + 4) / ts).floor().clamp(0, LevelBuilder.rows - 1);
        final int botR = ((e.y + e.height - 4) / ts).floor().clamp(0, LevelBuilder.rows - 1);
        bool hitWall = false;
        if (e.x <= 0 || e.x + e.width >= level.worldWidth) {
          hitWall = true;
        } else if (wallCol >= 0 && wallCol < level.cols) {
          for (int r = topR; r <= botR; r++) {
            if (grid[r][wallCol].isSolid) {
              hitWall = true;
              break;
            }
          }
        }
        if (hitWall) {
          e.vx = -e.vx;
          e.x += e.vx * dt * 2;
        }

        if (e.type == EnemyType.koopaRed && !e.isShell) {
          final int aheadCol = ((e.vx > 0 ? e.x + e.width + 2 : e.x - 2) / ts)
              .floor()
              .clamp(0, level.cols - 1);
          final int belowRow =
              ((e.y + e.height + 4) / ts).floor().clamp(0, LevelBuilder.rows - 1);
          if (!grid[belowRow][aheadCol].isSolid) {
            e.vx = -e.vx;
          }
        }

        e.y += e.vy * dt;
        final int footRow = ((e.y + e.height) / ts).floor();
        final int lCol = (e.x / ts).floor().clamp(0, level.cols - 1);
        final int rCol =
            ((e.x + e.width - 1) / ts).floor().clamp(0, level.cols - 1);
        if (footRow >= 0 && footRow < LevelBuilder.rows) {
          if (grid[footRow][lCol].isSolid || grid[footRow][rCol].isSolid) {
            e.y = footRow * ts - e.height;
            e.vy = 0;
          }
        }

        if (e.y > GamePhysics.worldHeight + 48) {
          e.alive = false;
        }

        if (e.shellMoving) {
          for (final other in enemies) {
            if (other != e &&
                other.alive &&
                !other.squished &&
                other.type != EnemyType.bossRex &&
                other.type != EnemyType.bowser &&
                e.rect.overlaps(other.rect)) {
              _defeatEnemy(other, bouncePlayer: false, basePoints: 200);
            }
          }
        }
      }

      if (e.alive && !e.squished && player.rect.overlaps(e.rect)) {
        _handlePlayerEnemyCollision(e);
      }
    }
  }

  void _updateBowser(EnemyEntity boss, double dt) {
    const double ts = GamePhysics.tileSize;
    final double arenaMinX = (level.cols - 25) * ts;
    final double arenaMaxX = (level.cols - 7) * ts - boss.width;

    boss.vy = math.min(GamePhysics.maxFallSpeed, boss.vy + GamePhysics.gravity * dt);
    boss.x += boss.vx * dt;
    if (boss.x < arenaMinX) {
      boss.x = arenaMinX;
      boss.vx = boss.vx.abs();
    } else if (boss.x > arenaMaxX) {
      boss.x = arenaMaxX;
      boss.vx = -boss.vx.abs();
    }

    boss.y += boss.vy * dt;
    final double floorY = 14 * ts - boss.height;
    if (boss.y >= floorY) {
      boss.y = floorY;
      boss.vy = 0;
    }

    if (player.x > arenaMinX - 8 * ts) {
      boss.attackCooldown -= dt;
      if (boss.attackCooldown <= 0) {
        boss.attackCooldown = boss.hp <= 2 ? 1.2 : 1.8;
        if (boss.y >= floorY - 1) {
          boss.vy = -440.0;
        }
        final int dir = player.x < boss.x ? -1 : 1;
        boss.vx = dir * (boss.hp <= 2 ? 110.0 : 80.0);

        fireballs.add(FireballEntity(
          x: boss.x + (dir > 0 ? boss.width : 0),
          y: boss.y + 18,
          vx: dir * 260.0,
          vy: -40.0,
          fromBoss: true,
        ));

        // In later worlds (5-8), Bowser also tosses hammers!
        final int worldNum = (currentLevelIndex ~/ 4) + 1;
        if (worldNum >= 5) {
          hammerProjectiles.add(HammerProjectile(
            x: boss.x + 20,
            y: boss.y + 10,
            vx: dir * (170.0 + _rng.nextDouble() * 50),
            vy: -350.0,
          ));
        }
      }
    }
  }

  void _handlePlayerEnemyCollision(EnemyEntity e) {
    if (player.starTimer > 0) {
      if (e.type == EnemyType.bossRex || e.type == EnemyType.bowser) {
        _damageBoss(e);
      } else {
        _defeatEnemy(e, bouncePlayer: false, basePoints: 200);
      }
      return;
    }

    if (e.isShell && !e.shellMoving) {
      final int kickDir =
          (player.x + player.width / 2) < (e.x + e.width / 2) ? 1 : -1;
      e.shellMoving = true;
      e.vx = kickDir * 370.0;
      e.x += kickDir * 12.0;
      sound.playSfx('stomp');
      _addScore(100, e.x + e.width / 2, e.y, const Color(0xFF38E54D));
      return;
    }

    // Check stomp
    final double playerPrevBottom = player.y + player.height - player.vy * 0.016;
    final bool isStomp = player.vy > 0 &&
        playerPrevBottom <= e.y + e.height * 0.62 &&
        e.type != EnemyType.piranha &&
        e.type != EnemyType.spiny &&
        e.type != EnemyType.podoboo;

    if (isStomp) {
      if (e.type == EnemyType.bossRex || e.type == EnemyType.bowser) {
        player.vy = GamePhysics.stompBounceVelocity * 1.1;
        player.airDashAvailable = true;
        _damageBoss(e);
      } else if (e.type == EnemyType.koopaParatroopa) {
        // Lose wings and fall down as regular Koopa
        e.hasWings = false;
        player.vy = GamePhysics.stompBounceVelocity;
        player.airDashAvailable = true;
        sound.playSfx('stomp');
        _registerComboAndScore(e.x + e.width / 2, e.y, 100);
      } else if ((e.type == EnemyType.koopaGreen ||
              e.type == EnemyType.koopaRed ||
              e.type == EnemyType.buzzyBeetle) &&
          !e.isShell) {
        e.isShell = true;
        e.shellMoving = false;
        e.vx = 0;
        player.vy = GamePhysics.stompBounceVelocity;
        player.airDashAvailable = true;
        sound.playSfx('stomp');
        _registerComboAndScore(e.x + e.width / 2, e.y, 100);
      } else {
        _defeatEnemy(e, bouncePlayer: true, basePoints: 100);
      }
      return;
    }

    if (player.invulnerableTimer <= 0 && player.dashTimer <= 0) {
      _hurtPlayer();
    }
  }

  void _damageBoss(EnemyEntity boss) {
    if (boss.hitFlashTimer > 0) return;
    boss.hp--;
    boss.hitFlashTimer = 0.6;
    sound.playSfx('boss_hit');
    camera.triggerShake(7.0, 0.22);
    _spawnBurst(
      boss.x + boss.width / 2,
      boss.y + boss.height / 2,
      const Color(0xFFFF595E),
      count: 16,
    );

    if (boss.hp <= 0) {
      boss.alive = false;
      bossDefeated = true;
      _addScore(5000, boss.x + boss.width / 2, boss.y, const Color(0xFFFFD60A));
      _spawnBurst(
        boss.x + boss.width / 2,
        boss.y + boss.height / 2,
        const Color(0xFFFFD60A),
        count: 35,
      );
      sound.playSfx('win');
      floatingTexts.add(FloatingText(
        x: boss.x,
        y: boss.y - 14,
        text: 'BOUZER MƏĞLUB EDİLDİ!',
        color: const Color(0xFF00F5D4),
      ));
    } else {
      _addScore(300, boss.x + boss.width / 2, boss.y, const Color(0xFFFFEA59));
    }
  }

  void _defeatEnemy(EnemyEntity e,
      {required bool bouncePlayer, required int basePoints}) {
    if (e.type == EnemyType.goomba) {
      e.squished = true;
      e.squishTimer = 0.35;
      e.vx = 0;
    } else {
      e.alive = false;
    }
    if (bouncePlayer) {
      player.vy = player.groundPounding
          ? GamePhysics.stompBounceVelocity * 1.15
          : GamePhysics.stompBounceVelocity;
      player.groundPounding = false;
      player.airDashAvailable = true;
    }
    sound.playSfx('stomp');
    _spawnBurst(
      e.x + e.width / 2,
      e.y + e.height / 2,
      const Color(0xFFFFD60A),
      count: 10,
    );
    _registerComboAndScore(e.x + e.width / 2, e.y, basePoints);
  }

  void _registerComboAndScore(double x, double y, int basePoints) {
    player.comboCount++;
    player.comboTimer = 2.4;
    player.feverMeter = (player.feverMeter + 0.25).clamp(0.0, 1.0);
    final int mult = player.comboCount.clamp(1, 5);
    final int pts = basePoints * mult;
    _addScore(pts, x, y, mult > 1 ? const Color(0xFF00F5D4) : const Color(0xFFFFFFFF));
    if (mult >= 3) {
      floatingTexts.add(FloatingText(
        x: x,
        y: y - 20,
        text: 'COMBO x$mult!',
        color: const Color(0xFFFF5D8F),
      ));
    }
  }

  void _updateFireballs(double dt) {
    const double ts = GamePhysics.tileSize;
    for (int i = fireballs.length - 1; i >= 0; i--) {
      final f = fireballs[i];
      if (!f.active) {
        fireballs.removeAt(i);
        continue;
      }
      f.life -= dt;
      if (f.life <= 0) {
        f.active = false;
        continue;
      }

      if (!f.fromBoss) {
        f.vy = math.min(500.0, f.vy + GamePhysics.gravity * 0.85 * dt);
      } else {
        f.vy = math.sin(elapsedTime * 8 + i) * 35.0;
      }
      f.x += f.vx * dt;
      f.y += f.vy * dt;

      final int col = (f.x / ts).floor();
      final int row = (f.y / ts).floor();
      if (col < 0 ||
          col >= level.cols ||
          row < 0 ||
          row >= LevelBuilder.rows) {
        f.active = false;
        continue;
      }
      if (grid[row][col].isSolid) {
        if (!f.fromBoss && f.vy > 0 && row > 0 && !grid[row - 1][col].isSolid) {
          f.y = row * ts - f.radius;
          f.vy = -270.0;
        } else {
          f.active = false;
          _spawnBurst(f.x, f.y, const Color(0xFFFF924C), count: 5);
          continue;
        }
      }

      if (f.fromBoss) {
        if (player.starTimer <= 0 &&
            player.invulnerableTimer <= 0 &&
            player.dashTimer <= 0 &&
            f.rect.overlaps(player.rect)) {
          f.active = false;
          _hurtPlayer();
        }
      } else {
        for (final e in enemies) {
          if (e.alive && !e.squished && f.rect.overlaps(e.rect)) {
            f.active = false;
            if (e.type == EnemyType.buzzyBeetle) {
              // Buzzy Beetle is FIREPROOF! Fireball clinks off
              sound.playSfx('stomp');
              _spawnBurst(f.x, f.y, const Color(0xFF888888), count: 4);
            } else if (e.type == EnemyType.bossRex || e.type == EnemyType.bowser) {
              _damageBoss(e);
            } else {
              _defeatEnemy(e, bouncePlayer: false, basePoints: 200);
            }
            break;
          }
        }
      }
    }
  }

  void _hurtPlayer() {
    if (player.power == PowerState.fire) {
      player.power = PowerState.superBig;
      player.invulnerableTimer = 1.8;
      sound.playSfx('hurt');
      camera.triggerShake(5.0, 0.16);
    } else if (player.power == PowerState.superBig) {
      player.power = PowerState.small;
      player.invulnerableTimer = 1.8;
      sound.playSfx('hurt');
      camera.triggerShake(5.0, 0.16);
    } else {
      _killPlayer();
    }
  }

  void _killPlayer() {
    if (status == GameStatus.dying) return;
    status = GameStatus.dying;
    deathTimer = 1.25;
    player.vy = -460.0;
    player.vx = 0;
    sound.stopBgm();
    sound.playSfx('hurt');
    camera.triggerShake(6.5, 0.2);
  }

  void _checkCheckpoint() {
    if (!checkpointReached && player.x >= level.checkpointX) {
      checkpointReached = true;
      player.spawnX = level.checkpointX;
      player.spawnY = level.checkpointY;
      sound.playSfx('checkpoint');
      floatingTexts.add(FloatingText(
        x: level.checkpointX,
        y: level.checkpointY - 30,
        text: 'CHECKPOINT!',
        color: const Color(0xFF00F5D4),
      ));
      _spawnBurst(
        level.checkpointX + 12,
        level.checkpointY - 12,
        const Color(0xFF00F5D4),
        count: 16,
      );
    }
  }

  void _checkGoalFlagpole() {
    if (level.hasBoss && !bossDefeated) return;
    if (player.x + player.width >= level.flagX - 14) {
      status = GameStatus.levelClear;
      flagSliding = true;
      flagSlideProgress = 0.0;
      player.vx = 0;
      player.vy = 0;
      input.clearAll();

      lastTimeBonus = timeLeft.round() * 10;
      score += lastTimeBonus + 1000;
      lastStarsEarned = 1 +
          (coins >= 12 ? 1 : 0) +
          (timeLeft >= level.timeLimit * 0.35 ? 1 : 0);

      sound.stopBgm();
      sound.playSfx('win');

      for (int i = 0; i < 3; i++) {
        _spawnBurst(
          level.flagX + (i - 1) * 45,
          level.flagTopY + 30 + (i % 2) * 35,
          i == 0
              ? const Color(0xFFFFD60A)
              : (i == 1 ? const Color(0xFF00F5D4) : const Color(0xFFFF5D8F)),
          count: 22,
        );
      }

      onLevelCleared?.call(
          currentLevelIndex, score, coins, lastStarsEarned);
    }
  }

  void _addCoins(int count) {
    coins += count;
    sound.playSfx('coin');
    if (coins >= 100) {
      coins -= 100;
      lives++;
      sound.playSfx('oneup');
      floatingTexts.add(FloatingText(
        x: player.x,
        y: player.y - 20,
        text: '100 COINS -> 1-UP!',
        color: const Color(0xFF38E54D),
      ));
    }
  }

  void _addScore(int pts, double x, double y, Color color) {
    score += pts;
    floatingTexts.add(FloatingText(
      x: x,
      y: y,
      text: '+$pts',
      color: color,
    ));
  }

  void _spawnBurst(double x, double y, Color color, {int count = 10}) {
    for (int i = 0; i < count; i++) {
      final double angle = (_rng.nextDouble() * math.pi * 2);
      final double speed = 60.0 + _rng.nextDouble() * 190.0;
      particles.add(Particle(
        x: x,
        y: y,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 60.0,
        size: 3.5 + _rng.nextDouble() * 4.5,
        color: color,
        maxLife: 0.45 + _rng.nextDouble() * 0.35,
      ));
    }
  }

  void _updateParticles(double dt) {
    for (int i = particles.length - 1; i >= 0; i--) {
      final p = particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        particles.removeAt(i);
        continue;
      }
      if (p.gravity) {
        p.vy += 680.0 * dt;
      }
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
  }

  void _updateFloatingTexts(double dt) {
    for (int i = floatingTexts.length - 1; i >= 0; i--) {
      final ft = floatingTexts[i];
      ft.life -= dt;
      ft.y -= 36.0 * dt;
      if (ft.life <= 0) {
        floatingTexts.removeAt(i);
      }
    }
  }

  void _updateCamera(double dt) {
    final double lookAhead = player.facing * 60.0;
    final double targetX =
        player.x + player.width / 2 + lookAhead - camera.viewWidth * 0.42;
    final double smooth = 1.0 - math.exp(-7.5 * dt);
    camera.x += (targetX - camera.x) * smooth;

    final double targetY =
        (player.y - camera.viewHeight * 0.55).clamp(-120.0, 0.0);
    camera.y += (targetY - camera.y) * smooth;

    _clampCamera();
  }

  void _clampCamera() {
    final double maxCamX = math.max(0.0, level.worldWidth - camera.viewWidth);
    camera.x = camera.x.clamp(0.0, maxCamX);
    final double maxCamY =
        math.max(0.0, GamePhysics.worldHeight - camera.viewHeight);
    camera.y = camera.y.clamp(math.min(0.0, maxCamY), maxCamY);
  }

  void _updateCameraShake(double dt) {
    if (camera.shakeTimer > 0) {
      camera.shakeTimer -= dt;
      final double mag = camera.shakeIntensity * (camera.shakeTimer / 0.2).clamp(0.0, 1.0);
      camera.offsetX = (_rng.nextDouble() * 2 - 1) * mag;
      camera.offsetY = (_rng.nextDouble() * 2 - 1) * mag;
    } else {
      camera.offsetX = 0;
      camera.offsetY = 0;
      camera.shakeIntensity = 0;
    }
  }
}
