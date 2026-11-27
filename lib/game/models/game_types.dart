enum PowerState { small, superBig, fire }

enum GameStatus {
  playing,
  paused,
  dying,
  levelClear,
  gameOver,
  victory,
}

enum TileType {
  empty,
  ground,
  brick,
  questionCoin,
  questionPower,
  questionStar,
  questionOneUp,
  usedBlock,
  hardStone,
  pipeTopLeft,
  pipeTopRight,
  pipeBodyLeft,
  pipeBodyRight,
  lava,
  bridge,
  crystalBlock,
}

extension TileTypeChecks on TileType {
  bool get isSolid =>
      this != TileType.empty &&
      this != TileType.lava;

  bool get isQuestion =>
      this == TileType.questionCoin ||
      this == TileType.questionPower ||
      this == TileType.questionStar ||
      this == TileType.questionOneUp;

  bool get isPipe =>
      this == TileType.pipeTopLeft ||
      this == TileType.pipeTopRight ||
      this == TileType.pipeBodyLeft ||
      this == TileType.pipeBodyRight;
}

enum EnemyType {
  goomba,
  koopaGreen,
  koopaRed,
  piranha,
  spiny,
  bossRex,
}

enum ItemType {
  coin,
  mushroom,
  fireFlower,
  starman,
  oneUp,
}

class GamePhysics {
  static const double tileSize = 32.0;
  static const int worldRows = 16;
  static const double worldHeight = worldRows * tileSize; // 512.0

  static const double gravity = 1580.0;
  static const double maxFallSpeed = 680.0;
  static const double walkSpeed = 235.0;
  static const double runSpeed = 335.0;
  static const double groundAccel = 1850.0;
  static const double airAccel = 1250.0;
  static const double groundFriction = 1650.0;
  static const double jumpVelocity = -595.0;
  static const double springVelocity = -830.0;
  static const double stompBounceVelocity = -430.0;
  static const double dashSpeed = 540.0;
  static const double dashDuration = 0.16;
  static const double dashCooldown = 0.65;
  static const double coyoteDuration = 0.10;
  static const double jumpBufferDuration = 0.12;
}
