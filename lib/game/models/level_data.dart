import 'dart:ui';

import 'entities.dart';
import 'game_types.dart';

class LevelTheme {
  final Color skyTop;
  final Color skyBottom;
  final Color accentGlow;
  final Color farHill;
  final Color nearHill;
  final Color groundTop;
  final Color groundBody;
  final Color brickColor;
  final Color brickHighlight;
  final Color questionColor;
  final Color pipeMain;
  final Color pipeHighlight;
  final bool hasStars;
  final bool hasAurora;

  const LevelTheme({
    required this.skyTop,
    required this.skyBottom,
    required this.accentGlow,
    required this.farHill,
    required this.nearHill,
    required this.groundTop,
    required this.groundBody,
    required this.brickColor,
    required this.brickHighlight,
    required this.questionColor,
    required this.pipeMain,
    required this.pipeHighlight,
    this.hasStars = false,
    this.hasAurora = false,
  });

  static const LevelTheme sunlitMeadow = LevelTheme(
    skyTop: Color(0xFF0FA3FF),
    skyBottom: Color(0xFF8BE9FF),
    accentGlow: Color(0xFFFFEA59),
    farHill: Color(0xFF3CC47C),
    nearHill: Color(0xFF1EE368),
    groundTop: Color(0xFF28E04A),
    groundBody: Color(0xFFC86D2D),
    brickColor: Color(0xFFE05A2B),
    brickHighlight: Color(0xFFFF8F5C),
    questionColor: Color(0xFFFFC928),
    pipeMain: Color(0xFF19C94A),
    pipeHighlight: Color(0xFF7BFF7D),
  );

  static const LevelTheme coralSkyways = LevelTheme(
    skyTop: Color(0xFF6A24C8),
    skyBottom: Color(0xFFFF7A90),
    accentGlow: Color(0xFFFFD166),
    farHill: Color(0xFF8D4CE0),
    nearHill: Color(0xFF47C1FF),
    groundTop: Color(0xFF00E5C4),
    groundBody: Color(0xFF53408C),
    brickColor: Color(0xFFFF5E7E),
    brickHighlight: Color(0xFFFFA5BA),
    questionColor: Color(0xFFFFD83B),
    pipeMain: Color(0xFF00D4A8),
    pipeHighlight: Color(0xFF88FFE4),
    hasStars: true,
  );

  static const LevelTheme starlightFortress = LevelTheme(
    skyTop: Color(0xFF140C47),
    skyBottom: Color(0xFF7A1EA1),
    accentGlow: Color(0xFF00F5D4),
    farHill: Color(0xFF3B1A6E),
    nearHill: Color(0xFF5C228F),
    groundTop: Color(0xFF9B5DE5),
    groundBody: Color(0xFF342A54),
    brickColor: Color(0xFF6D5BD0),
    brickHighlight: Color(0xFFA89AFF),
    questionColor: Color(0xFFFFD60A),
    pipeMain: Color(0xFF00D09C),
    pipeHighlight: Color(0xFF75FFDF),
    hasStars: true,
    hasAurora: true,
  );
}

class LevelDefinition {
  final int index;
  final String code;
  final String name;
  final String subtitle;
  final LevelTheme theme;
  final int cols;
  final int timeLimit;
  final List<List<TileType>> grid;
  final List<EnemyEntity> enemies;
  final List<ItemEntity> coins;
  final List<MovingPlatform> platforms;
  final List<SpringPad> springs;
  final double spawnX;
  final double spawnY;
  final double checkpointX;
  final double checkpointY;
  final double flagX;
  final double flagTopY;
  final bool hasBoss;

  LevelDefinition({
    required this.index,
    required this.code,
    required this.name,
    required this.subtitle,
    required this.theme,
    required this.cols,
    required this.timeLimit,
    required this.grid,
    required this.enemies,
    required this.coins,
    required this.platforms,
    required this.springs,
    required this.spawnX,
    required this.spawnY,
    required this.checkpointX,
    required this.checkpointY,
    required this.flagX,
    required this.flagTopY,
    this.hasBoss = false,
  });

  double get worldWidth => cols * GamePhysics.tileSize;
}

class LevelBuilder {
  static const int rows = GamePhysics.worldRows; // 16
  static const double ts = GamePhysics.tileSize; // 32.0

  static List<List<TileType>> _blankGrid(int cols) => List.generate(
        rows,
        (_) => List<TileType>.filled(cols, TileType.empty),
      );

  static void _fillGround(List<List<TileType>> grid, int startCol, int endCol,
      {int topRow = 14}) {
    for (int c = startCol; c <= endCol && c < grid[0].length; c++) {
      for (int r = topRow; r < rows; r++) {
        grid[r][c] = TileType.ground;
      }
    }
  }

  static void _fillLava(List<List<TileType>> grid, int startCol, int endCol) {
    for (int c = startCol; c <= endCol && c < grid[0].length; c++) {
      grid[15][c] = TileType.lava;
    }
  }

  static void _placePipe(List<List<TileType>> grid, int col, int topRow,
      {int groundRow = 14}) {
    if (col + 1 >= grid[0].length) return;
    grid[topRow][col] = TileType.pipeTopLeft;
    grid[topRow][col + 1] = TileType.pipeTopRight;
    for (int r = topRow + 1; r < groundRow; r++) {
      grid[r][col] = TileType.pipeBodyLeft;
      grid[r][col + 1] = TileType.pipeBodyRight;
    }
  }

  static void _placeRow(
      List<List<TileType>> grid, int startCol, int row, List<TileType> tiles) {
    for (int i = 0; i < tiles.length; i++) {
      final c = startCol + i;
      if (c >= 0 && c < grid[0].length) {
        grid[row][c] = tiles[i];
      }
    }
  }

  static void _placeStairs(
      List<List<TileType>> grid, int startCol, int height, int baseRow,
      {bool ascending = true}) {
    for (int i = 0; i < height; i++) {
      final h = ascending ? (i + 1) : (height - i);
      for (int k = 0; k < h; k++) {
        grid[baseRow - 1 - k][startCol + i] = TileType.hardStone;
      }
    }
  }

  static List<ItemEntity> _coinArc(
      String prefix, double startCol, double peakRow, int count,
      {double spacingCols = 1.2}) {
    final List<ItemEntity> list = [];
    for (int i = 0; i < count; i++) {
      final double t = count <= 1 ? 0.5 : i / (count - 1);
      final double arc = 4.0 * t * (1.0 - t); // 0 -> 1 -> 0
      final double x = (startCol + i * spacingCols) * ts + 4;
      final double y = (peakRow + (1.0 - arc) * 1.4) * ts + 4;
      list.add(ItemEntity(
        id: '${prefix}_$i',
        type: ItemType.coin,
        x: x,
        y: y,
        floatingCoin: true,
      ));
    }
    return list;
  }

  static List<ItemEntity> _coinRow(
      String prefix, int startCol, int row, int count) {
    return List.generate(
      count,
      (i) => ItemEntity(
        id: '${prefix}_$i',
        type: ItemType.coin,
        x: (startCol + i) * ts + 4,
        y: row * ts + 4,
        floatingCoin: true,
      ),
    );
  }

  static LevelDefinition buildLevel(int index) {
    switch (index) {
      case 0:
        return _buildWorld1();
      case 1:
        return _buildWorld2();
      case 2:
        return _buildWorld3();
      default:
        return _buildWorld1();
    }
  }

  static int get levelCount => 3;

  static LevelDefinition _buildWorld1() {
    const int cols = 120;
    final grid = _blankGrid(cols);

    // Main ground with 3 classic jumpable gaps
    _fillGround(grid, 0, 34);
    _fillGround(grid, 38, 60);
    _fillGround(grid, 64, 86);
    _fillGround(grid, 90, cols - 1);

    // First ? block & brick cluster
    grid[10][12] = TileType.questionCoin;
    _placeRow(grid, 16, 10, [
      TileType.brick,
      TileType.questionPower,
      TileType.brick,
      TileType.questionCoin,
      TileType.brick,
    ]);
    grid[6][18] = TileType.questionOneUp; // High bonus block!

    // Warp pipes (with piranha plants on pipes 2 & 3)
    _placePipe(grid, 24, 12);
    _placePipe(grid, 31, 11);
    _placePipe(grid, 44, 10);

    // Elevated brick sky-bridge with Starman!
    _placeRow(grid, 48, 9, [
      TileType.brick,
      TileType.brick,
      TileType.questionStar,
      TileType.brick,
    ]);
    _placeRow(grid, 54, 6, [
      TileType.brick,
      TileType.brick,
      TileType.brick,
      TileType.brick,
      TileType.brick,
    ]);

    // Gap 2 (61..63) has a bouncy spring before it & high sky coins!
    _placeRow(grid, 65, 10, [
      TileType.questionCoin,
      TileType.brick,
      TileType.questionPower,
      TileType.brick,
    ]);

    // Elevated coin bridge over Gap 3 (87..89)
    _placeRow(grid, 74, 10, [
      TileType.brick,
      TileType.questionCoin,
      TileType.questionCoin,
      TileType.brick,
    ]);

    // Staircase finale + Flagpole ground
    _placeStairs(grid, 94, 4, 14, ascending: true);
    _placeStairs(grid, 100, 4, 14, ascending: false);
    _placeStairs(grid, 106, 5, 14, ascending: true);
    grid[13][114] = TileType.hardStone; // Flagpole base

    final enemies = <EnemyEntity>[
      EnemyEntity(id: 'w1_g1', type: EnemyType.goomba, x: 15 * ts, y: 13 * ts),
      EnemyEntity(id: 'w1_g2', type: EnemyType.goomba, x: 21 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w1_p1',
          type: EnemyType.piranha,
          x: 31.5 * ts + 2,
          y: 11 * ts - 28,
          vx: 0,
          width: 28,
          height: 32),
      EnemyEntity(
          id: 'w1_k1',
          type: EnemyType.koopaGreen,
          x: 41 * ts,
          y: 13 * ts - 6,
          height: 36),
      EnemyEntity(
          id: 'w1_p2',
          type: EnemyType.piranha,
          x: 44.5 * ts + 2,
          y: 10 * ts - 28,
          vx: 0,
          width: 28,
          height: 32),
      EnemyEntity(id: 'w1_g3', type: EnemyType.goomba, x: 52 * ts, y: 13 * ts),
      EnemyEntity(id: 'w1_g4', type: EnemyType.goomba, x: 56 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w1_k2',
          type: EnemyType.koopaRed,
          x: 70 * ts,
          y: 13 * ts - 6,
          height: 36),
      EnemyEntity(id: 'w1_g5', type: EnemyType.goomba, x: 77 * ts, y: 13 * ts),
      EnemyEntity(id: 'w1_g6', type: EnemyType.goomba, x: 81 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w1_k3',
          type: EnemyType.koopaGreen,
          x: 92 * ts,
          y: 13 * ts - 6,
          height: 36),
    ];

    final coins = <ItemEntity>[
      ..._coinArc('w1_a1', 34.8, 10.5, 4, spacingCols: 0.9),
      ..._coinRow('w1_r1', 54, 5, 5),
      ..._coinArc('w1_a2', 60.5, 8.2, 5, spacingCols: 0.9),
      ..._coinRow('w1_r2', 75, 9, 2),
      ..._coinArc('w1_a3', 86.5, 10.2, 4, spacingCols: 0.9),
      ..._coinRow('w1_r3', 100, 9, 4),
    ];

    final platforms = <MovingPlatform>[
      MovingPlatform(
        startX: 85 * ts,
        startY: 11 * ts,
        endX: 90 * ts,
        endY: 11 * ts,
        width: 80,
        speed: 0.55,
      ),
    ];

    final springs = <SpringPad>[
      SpringPad(x: 59 * ts, y: 14 * ts - 18),
    ];

    return LevelDefinition(
      index: 0,
      code: '1-1',
      name: 'Günəşli Göbələk Vadisi',
      subtitle: 'Sunlit Mushroom Meadow',
      theme: LevelTheme.sunlitMeadow,
      cols: cols,
      timeLimit: 300,
      grid: grid,
      enemies: enemies,
      coins: coins,
      platforms: platforms,
      springs: springs,
      spawnX: 3 * ts,
      spawnY: 12 * ts,
      checkpointX: 65 * ts,
      checkpointY: 12 * ts,
      flagX: 114 * ts + 10,
      flagTopY: 6 * ts,
    );
  }

  static LevelDefinition _buildWorld2() {
    const int cols = 128;
    final grid = _blankGrid(cols);

    // Crystal sky islands & bridges
    _fillGround(grid, 0, 22);
    _fillGround(grid, 27, 46);
    _fillGround(grid, 55, 76);
    _fillGround(grid, 86, 105);
    _fillGround(grid, 110, cols - 1);

    // Crystal sky platforms
    _placeRow(grid, 10, 10, [
      TileType.crystalBlock,
      TileType.questionPower,
      TileType.crystalBlock,
      TileType.questionCoin,
      TileType.crystalBlock,
    ]);
    _placePipe(grid, 18, 11);

    // High crystal bridge after first gap
    _placeRow(grid, 30, 10, [
      TileType.crystalBlock,
      TileType.brick,
      TileType.questionCoin,
      TileType.brick,
      TileType.crystalBlock,
    ]);
    _placeRow(grid, 36, 7, [
      TileType.crystalBlock,
      TileType.questionStar,
      TileType.crystalBlock,
    ]);
    _placePipe(grid, 42, 11);

    // Mid-section crystal fortress + Checkpoint
    _placeRow(grid, 58, 10, [
      TileType.questionPower,
      TileType.crystalBlock,
      TileType.questionOneUp,
      TileType.crystalBlock,
    ]);
    _placePipe(grid, 68, 10);
    _placeRow(grid, 72, 9, [
      TileType.brick,
      TileType.questionCoin,
      TileType.brick,
    ]);

    // Upper crystal walkway
    _placeRow(grid, 90, 9, [
      TileType.crystalBlock,
      TileType.crystalBlock,
      TileType.questionCoin,
      TileType.crystalBlock,
      TileType.crystalBlock,
    ]);

    // Goal staircase & Flagpole
    _placeStairs(grid, 112, 5, 14, ascending: true);
    grid[13][121] = TileType.hardStone;

    final enemies = <EnemyEntity>[
      EnemyEntity(id: 'w2_g1', type: EnemyType.goomba, x: 12 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w2_p1',
          type: EnemyType.piranha,
          x: 18.5 * ts + 2,
          y: 11 * ts - 28,
          vx: 0,
          width: 28,
          height: 32),
      EnemyEntity(
          id: 'w2_k1',
          type: EnemyType.koopaRed,
          x: 32 * ts,
          y: 13 * ts - 6,
          height: 36),
      EnemyEntity(id: 'w2_g2', type: EnemyType.goomba, x: 37 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w2_p2',
          type: EnemyType.piranha,
          x: 42.5 * ts + 2,
          y: 11 * ts - 28,
          vx: 0,
          width: 28,
          height: 32),
      EnemyEntity(
          id: 'w2_k2',
          type: EnemyType.koopaGreen,
          x: 61 * ts,
          y: 13 * ts - 6,
          height: 36),
      EnemyEntity(id: 'w2_g3', type: EnemyType.goomba, x: 64 * ts, y: 13 * ts),
      EnemyEntity(id: 'w2_s1', type: EnemyType.spiny, x: 74 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w2_k3',
          type: EnemyType.koopaRed,
          x: 92 * ts,
          y: 13 * ts - 6,
          height: 36),
      EnemyEntity(id: 'w2_g4', type: EnemyType.goomba, x: 98 * ts, y: 13 * ts),
    ];

    final coins = <ItemEntity>[
      ..._coinArc('w2_a1', 23.0, 9.5, 4, spacingCols: 0.9),
      ..._coinRow('w2_r1', 35, 6, 4),
      ..._coinArc('w2_a2', 48.0, 9.0, 5, spacingCols: 1.0),
      ..._coinRow('w2_r2', 78, 8, 6),
      ..._coinRow('w2_r3', 90, 8, 5),
      ..._coinArc('w2_a3', 106.0, 9.5, 4, spacingCols: 0.9),
    ];

    final platforms = <MovingPlatform>[
      // Gap 1 moving bridge (cols 23..26)
      MovingPlatform(
        startX: 22.5 * ts,
        startY: 12 * ts,
        endX: 25.5 * ts,
        endY: 12 * ts,
        width: 78,
        speed: 0.55,
      ),
      // Gap 2 dual-platform sky crossing (cols 47..54)
      MovingPlatform(
        startX: 47 * ts,
        startY: 12 * ts,
        endX: 50.5 * ts,
        endY: 10 * ts,
        width: 82,
        speed: 0.5,
      ),
      MovingPlatform(
        startX: 52 * ts,
        startY: 10 * ts,
        endX: 54.5 * ts,
        endY: 12 * ts,
        width: 78,
        speed: 0.55,
      ),
      // Gap 3 elevator + horizontal platform (cols 77..85)
      MovingPlatform(
        startX: 77 * ts,
        startY: 13 * ts,
        endX: 77 * ts,
        endY: 9 * ts,
        width: 82,
        speed: 0.6,
      ),
      MovingPlatform(
        startX: 80.5 * ts,
        startY: 10 * ts,
        endX: 84.5 * ts,
        endY: 10 * ts,
        width: 84,
        speed: 0.55,
      ),
    ];

    final springs = <SpringPad>[
      SpringPad(x: 45 * ts, y: 14 * ts - 18),
      SpringPad(x: 104 * ts, y: 14 * ts - 18),
    ];

    return LevelDefinition(
      index: 1,
      code: '1-2',
      name: 'Mərcan Kristal Səmaları',
      subtitle: 'Coral Crystal Skyways',
      theme: LevelTheme.coralSkyways,
      cols: cols,
      timeLimit: 320,
      grid: grid,
      enemies: enemies,
      coins: coins,
      platforms: platforms,
      springs: springs,
      spawnX: 3 * ts,
      spawnY: 12 * ts,
      checkpointX: 57 * ts,
      checkpointY: 12 * ts,
      flagX: 121 * ts + 10,
      flagTopY: 6 * ts,
    );
  }

  static LevelDefinition _buildWorld3() {
    const int cols = 134;
    final grid = _blankGrid(cols);

    // Starlight Fortress with glowing lava moats & Boss Arena
    _fillGround(grid, 0, 20);
    _fillLava(grid, 21, 27);
    _fillGround(grid, 28, 52);
    _fillLava(grid, 53, 62);
    _fillGround(grid, 63, 88);
    _fillLava(grid, 89, 94);
    _fillGround(grid, 95, cols - 1); // Boss Arena + Finale!

    // Bridge tiles over lava 1
    _placeRow(grid, 22, 12, [
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
    ]);

    // Power-up station 1 (Fire Flower!)
    _placeRow(grid, 11, 10, [
      TileType.brick,
      TileType.questionPower,
      TileType.questionCoin,
      TileType.brick,
    ]);
    _placePipe(grid, 17, 11);

    // Mid-section castle blocks + Starman
    _placeRow(grid, 33, 10, [
      TileType.hardStone,
      TileType.questionCoin,
      TileType.questionPower,
      TileType.hardStone,
    ]);
    _placeRow(grid, 42, 8, [
      TileType.brick,
      TileType.questionStar,
      TileType.brick,
    ]);
    _placePipe(grid, 47, 11);

    // Bridge over lava 2 + Checkpoint at 65
    _placeRow(grid, 66, 10, [
      TileType.questionPower,
      TileType.brick,
      TileType.questionOneUp,
      TileType.brick,
    ]);
    _placeRow(grid, 75, 9, [
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
    ]);

    // Boss Arena (cols 96..118) with high side platforms for tactical stomps!
    _placeRow(grid, 99, 10, [
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
    ]);
    _placeRow(grid, 110, 10, [
      TileType.bridge,
      TileType.bridge,
      TileType.bridge,
    ]);
    grid[10][105] = TileType.questionPower; // Emergency Fire Flower in Arena!

    // Arena exit barrier wall (broken/opened or climbable after boss!) & Goal Flag
    grid[13][126] = TileType.hardStone;

    final enemies = <EnemyEntity>[
      EnemyEntity(id: 'w3_s1', type: EnemyType.spiny, x: 14 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w3_p1',
          type: EnemyType.piranha,
          x: 17.5 * ts + 2,
          y: 11 * ts - 28,
          vx: 0,
          width: 28,
          height: 32),
      EnemyEntity(
          id: 'w3_k1',
          type: EnemyType.koopaRed,
          x: 35 * ts,
          y: 13 * ts - 6,
          height: 36),
      EnemyEntity(id: 'w3_g1', type: EnemyType.goomba, x: 40 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w3_p2',
          type: EnemyType.piranha,
          x: 47.5 * ts + 2,
          y: 11 * ts - 28,
          vx: 0,
          width: 28,
          height: 32),
      EnemyEntity(id: 'w3_s2', type: EnemyType.spiny, x: 70 * ts, y: 13 * ts),
      EnemyEntity(
          id: 'w3_k2',
          type: EnemyType.koopaGreen,
          x: 82 * ts,
          y: 13 * ts - 6,
          height: 36),
      // KING KOOPA REX BOSS!
      EnemyEntity(
        id: 'w3_boss',
        type: EnemyType.bossRex,
        x: 112 * ts,
        y: 14 * ts - 56,
        vx: -80,
        width: 48,
        height: 56,
        hp: 5,
        maxHp: 5,
      ),
    ];

    final coins = <ItemEntity>[
      ..._coinRow('w3_r1', 22, 10, 4),
      ..._coinArc('w3_a1', 54.0, 9.0, 5, spacingCols: 1.1),
      ..._coinRow('w3_r2', 75, 7, 5),
      ..._coinArc('w3_a2', 89.5, 9.5, 4, spacingCols: 0.9),
      ..._coinRow('w3_r3', 99, 8, 3),
      ..._coinRow('w3_r4', 110, 8, 3),
    ];

    final platforms = <MovingPlatform>[
      MovingPlatform(
        startX: 53.5 * ts,
        startY: 12 * ts,
        endX: 59.5 * ts,
        endY: 12 * ts,
        width: 86,
        speed: 0.5,
      ),
      MovingPlatform(
        startX: 89 * ts,
        startY: 12 * ts,
        endX: 93 * ts,
        endY: 12 * ts,
        width: 78,
        speed: 0.6,
      ),
    ];

    final springs = <SpringPad>[
      SpringPad(x: 96 * ts, y: 14 * ts - 18),
      SpringPad(x: 115 * ts, y: 14 * ts - 18),
    ];

    return LevelDefinition(
      index: 2,
      code: '1-3',
      name: 'Ulduz İşıqlı Lava Qalası',
      subtitle: 'Starlight Lava Fortress (Boss)',
      theme: LevelTheme.starlightFortress,
      cols: cols,
      timeLimit: 360,
      grid: grid,
      enemies: enemies,
      coins: coins,
      platforms: platforms,
      springs: springs,
      spawnX: 3 * ts,
      spawnY: 12 * ts,
      checkpointX: 65 * ts,
      checkpointY: 12 * ts,
      flagX: 126 * ts + 10,
      flagTopY: 6 * ts,
      hasBoss: true,
    );
  }
}
