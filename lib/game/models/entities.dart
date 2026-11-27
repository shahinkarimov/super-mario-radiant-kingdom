import 'dart:ui';

import 'game_types.dart';

class InputState {
  bool left = false;
  bool right = false;
  bool up = false;
  bool down = false;
  bool jumpHeld = false;
  bool jumpPressedThisFrame = false;
  bool runHeld = false;
  bool firePressedThisFrame = false;
  bool dashPressedThisFrame = false;

  void resetFrameEdges() {
    jumpPressedThisFrame = false;
    firePressedThisFrame = false;
    dashPressedThisFrame = false;
  }

  void clearAll() {
    left = false;
    right = false;
    up = false;
    down = false;
    jumpHeld = false;
    runHeld = false;
    resetFrameEdges();
  }
}

class Afterimage {
  double x;
  double y;
  double width;
  double height;
  int facing;
  double life;
  Color color;

  Afterimage({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.facing,
    required this.life,
    required this.color,
  });
}

class PlayerState {
  double x;
  double y;
  double vx = 0;
  double vy = 0;
  int facing = 1; // 1 = right, -1 = left
  PowerState power = PowerState.small;
  bool onGround = false;
  bool crouching = false;
  bool groundPounding = false;
  bool inWater = false;

  // Timers
  double coyoteTimer = 0;
  double jumpBufferTimer = 0;
  double invulnerableTimer = 0;
  double starTimer = 0;
  double dashTimer = 0;
  double dashCooldownTimer = 0;
  bool airDashAvailable = true;
  double fireCooldown = 0;
  double walkAnimTimer = 0;
  double squashX = 1.0;
  double squashY = 1.0;
  double swimAnimTimer = 0;

  // Combo Fever mechanic
  int comboCount = 0;
  double comboTimer = 0;
  double feverMeter = 0; // 0.0 -> 1.0

  // Checkpoint
  double spawnX;
  double spawnY;

  final List<Afterimage> afterimages = [];

  PlayerState({required this.x, required this.y})
      : spawnX = x,
        spawnY = y;

  double get width => power == PowerState.small ? 24.0 : 26.0;
  double get height {
    if (power == PowerState.small) return 28.0;
    return crouching ? 30.0 : 46.0;
  }

  Rect get rect => Rect.fromLTWH(x, y, width, height);
}

class EnemyEntity {
  final String id;
  final EnemyType type;
  double x;
  double y;
  double vx;
  double vy;
  final double width;
  final double height;
  final double originX;
  final double originY;

  bool alive = true;
  bool squished = false;
  double squishTimer = 0;
  bool isShell = false;
  bool shellMoving = false;
  double animTimer = 0;
  int facing = -1; // 1 = right, -1 = left

  // Piranha, Boss, special enemy helpers
  double phaseTimer = 0;
  int hp = 1;
  int maxHp = 1;
  double hitFlashTimer = 0;
  double attackCooldown = 1.8;

  // v2.0 — Hammer Bro / Lakitu helpers
  double throwTimer = 0;
  double jumpTimer = 0;
  bool hasWings = false; // For KoopaParatroopa

  EnemyEntity({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    this.vx = -65.0,
    this.vy = 0.0,
    this.width = 28.0,
    this.height = 28.0,
    this.hp = 1,
    this.maxHp = 1,
    this.hasWings = false,
  })  : originX = x,
        originY = y;

  Rect get rect => Rect.fromLTWH(x, y, width, height);
}

class ItemEntity {
  final String id;
  final ItemType type;
  double x;
  double y;
  double vx;
  double vy;
  final double width;
  final double height;
  bool collected = false;
  double emergeOffset;
  double animTimer = 0;
  final bool floatingCoin;

  ItemEntity({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    this.vx = 0,
    this.vy = 0,
    this.width = 24.0,
    this.height = 24.0,
    this.emergeOffset = 0.0,
    this.floatingCoin = false,
  });

  Rect get rect => Rect.fromLTWH(x, y, width, height);
}

class FireballEntity {
  double x;
  double y;
  double vx;
  double vy;
  final bool fromBoss;
  bool active = true;
  double life = 3.2;
  final double radius = 7.0;

  FireballEntity({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    this.fromBoss = false,
  });

  Rect get rect =>
      Rect.fromCenter(center: Offset(x, y), width: radius * 2, height: radius * 2);
}

class HammerProjectile {
  double x;
  double y;
  double vx;
  double vy;
  bool active = true;
  double life = 2.5;
  double animTimer = 0;

  HammerProjectile({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
  });

  Rect get rect => Rect.fromLTWH(x - 8, y - 8, 16, 16);
}

class MovingPlatform {
  double x;
  double y;
  final double startX;
  final double startY;
  final double endX;
  final double endY;
  final double width;
  final double height;
  final double speed;
  double progress = 0;
  int dir = 1;
  double dx = 0;
  double dy = 0;

  MovingPlatform({
    required this.startX,
    required this.startY,
    required this.endX,
    required this.endY,
    required this.width,
    this.height = 18.0,
    this.speed = 0.45,
  })  : x = startX,
        y = startY;

  Rect get rect => Rect.fromLTWH(x, y, width, height);
}

class SpringPad {
  final double x;
  final double y;
  final double width;
  final double height;
  double compressTimer = 0;

  SpringPad({
    required this.x,
    required this.y,
    this.width = 32.0,
    this.height = 18.0,
  });

  Rect get rect => Rect.fromLTWH(x, y, width, height);
}

class FireBar {
  final double centerX;
  final double centerY;
  final double length;
  final double speed;
  double angle;
  final int ballCount;

  FireBar({
    required this.centerX,
    required this.centerY,
    this.length = 80.0,
    this.speed = 2.0,
    this.angle = 0.0,
    this.ballCount = 5,
  });
}

class TileBump {
  final int col;
  final int row;
  double timer = 0.18;

  TileBump(this.col, this.row);

  double get yOffset {
    final t = 1.0 - (timer / 0.18).clamp(0.0, 1.0);
    return -10.0 * (1.0 - (2 * t - 1) * (2 * t - 1));
  }
}

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  double life;
  final double maxLife;
  final bool gravity;
  final bool square;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.maxLife,
    this.gravity = true,
    this.square = false,
  }) : life = maxLife;
}

class FloatingText {
  double x;
  double y;
  final String text;
  final Color color;
  double life = 0.9;
  final double maxLife = 0.9;

  FloatingText({
    required this.x,
    required this.y,
    required this.text,
    required this.color,
  });
}

class CameraState {
  double x = 0;
  double y = 0;
  double viewWidth = 800;
  double viewHeight = 512;
  double shakeTimer = 0;
  double shakeIntensity = 0;
  double offsetX = 0;
  double offsetY = 0;

  void triggerShake(double intensity, [double duration = 0.16]) {
    if (intensity > shakeIntensity || shakeTimer <= 0) {
      shakeIntensity = intensity;
    }
    if (duration > shakeTimer) {
      shakeTimer = duration;
    }
  }

  void reset(double startX, double startY) {
    x = startX;
    y = startY;
    shakeTimer = 0;
    shakeIntensity = 0;
    offsetX = 0;
    offsetY = 0;
  }
}
