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

  // Original Super Mario Bros bright radiant overworld
  static const LevelTheme sunlitMeadow = LevelTheme(
    skyTop: Color(0xFF5C94FC),
    skyBottom: Color(0xFF90C4FF),
    accentGlow: Color(0xFFFFD700),
    farHill: Color(0xFF00A800),
    nearHill: Color(0xFF00E000),
    groundTop: Color(0xFF00D800),
    groundBody: Color(0xFFC84C0C),
    brickColor: Color(0xFFD84000),
    brickHighlight: Color(0xFFFFA044),
    questionColor: Color(0xFFFCBC3C),
    pipeMain: Color(0xFF00A800),
    pipeHighlight: Color(0xFF68FF68),
  );

  // Underground classic
  static const LevelTheme undergroundCavern = LevelTheme(
    skyTop: Color(0xFF000000),
    skyBottom: Color(0xFF14142B),
    accentGlow: Color(0xFF00F5D4),
    farHill: Color(0xFF1B2038),
    nearHill: Color(0xFF2B3A67),
    groundTop: Color(0xFF008088),
    groundBody: Color(0xFF005860),
    brickColor: Color(0xFF008088),
    brickHighlight: Color(0xFF48D8E0),
    questionColor: Color(0xFFFCBC3C),
    pipeMain: Color(0xFF008088),
    pipeHighlight: Color(0xFF48D8E0),
    hasStars: false,
  );

  // Athletic mushroom heights
  static const LevelTheme coralSkyways = LevelTheme(
    skyTop: Color(0xFF4A148C),
    skyBottom: Color(0xFFFF4081),
    accentGlow: Color(0xFFFFD700),
    farHill: Color(0xFF7B1FA2),
    nearHill: Color(0xFF00E5FF),
    groundTop: Color(0xFF00E5C4),
    groundBody: Color(0xFF4A2A70),
    brickColor: Color(0xFFFF5252),
    brickHighlight: Color(0xFFFF8A80),
    questionColor: Color(0xFFFFD600),
    pipeMain: Color(0xFF00C853),
    pipeHighlight: Color(0xFF69F0AE),
    hasStars: true,
  );

  // Castle fiery fortress
  static const LevelTheme starlightFortress = LevelTheme(
    skyTop: Color(0xFF0A0008),
    skyBottom: Color(0xFF38000A),
    accentGlow: Color(0xFFFF3D00),
    farHill: Color(0xFF26040A),
    nearHill: Color(0xFF4D0510),
    groundTop: Color(0xFF888888),
    groundBody: Color(0xFF555555),
    brickColor: Color(0xFF888888),
    brickHighlight: Color(0xFFBBBBBB),
    questionColor: Color(0xFFFCBC3C),
    pipeMain: Color(0xFF666666),
    pipeHighlight: Color(0xFFAAAAAA),
    hasStars: true,
    hasAurora: true,
  );

  // Deep ocean water world
  static const LevelTheme deepOcean = LevelTheme(
    skyTop: Color(0xFF003058),
    skyBottom: Color(0xFF006898),
    accentGlow: Color(0xFF00F5D4),
    farHill: Color(0xFF004468),
    nearHill: Color(0xFF007A9C),
    groundTop: Color(0xFF00A0A8),
    groundBody: Color(0xFF005068),
    brickColor: Color(0xFF008898),
    brickHighlight: Color(0xFF68E0F0),
    questionColor: Color(0xFFFCBC3C),
    pipeMain: Color(0xFF00A068),
    pipeHighlight: Color(0xFF50F0B0),
  );

  // Snow / Ice world
  static const LevelTheme snowPeak = LevelTheme(
    skyTop: Color(0xFF1E88E5),
    skyBottom: Color(0xFF90CAF9),
    accentGlow: Color(0xFFFFFFFF),
    farHill: Color(0xFFB0BEC5),
    nearHill: Color(0xFFE0F7FA),
    groundTop: Color(0xFFFFFFFF),
    groundBody: Color(0xFF78909C),
    brickColor: Color(0xFF80DEEA),
    brickHighlight: Color(0xFFE0F7FA),
    questionColor: Color(0xFFFFD600),
    pipeMain: Color(0xFF00ACC1),
    pipeHighlight: Color(0xFF80DEEA),
  );

  // Desert Dunes
  static const LevelTheme desertDunes = LevelTheme(
    skyTop: Color(0xFFFF8F00),
    skyBottom: Color(0xFFFFD54F),
    accentGlow: Color(0xFFFFF9C4),
    farHill: Color(0xFFD87800),
    nearHill: Color(0xFFFFA000),
    groundTop: Color(0xFFFFE082),
    groundBody: Color(0xFFD47A00),
    brickColor: Color(0xFFE65100),
    brickHighlight: Color(0xFFFFB74D),
    questionColor: Color(0xFFFFEA00),
    pipeMain: Color(0xFF2E7D32),
    pipeHighlight: Color(0xFF81C784),
  );

  // Volcanic Inferno (World 8-4)
  static const LevelTheme volcanicCore = LevelTheme(
    skyTop: Color(0xFF200000),
    skyBottom: Color(0xFF600000),
    accentGlow: Color(0xFFFF5722),
    farHill: Color(0xFF380000),
    nearHill: Color(0xFF500000),
    groundTop: Color(0xFF3E2723),
    groundBody: Color(0xFF1B0000),
    brickColor: Color(0xFF4E342E),
    brickHighlight: Color(0xFF8D6E63),
    questionColor: Color(0xFFFFAB00),
    pipeMain: Color(0xFF37474F),
    pipeHighlight: Color(0xFF78909C),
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
  final LevelVariant variant;
  final int cols;
  final int timeLimit;
  final List<List<TileType>> grid;
  final List<EnemyEntity> enemies;
  final List<ItemEntity> coins;
  final List<MovingPlatform> platforms;
  final List<SpringPad> springs;
  final List<FireBar> fireBars;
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
    this.variant = LevelVariant.overworld,
    required this.cols,
    required this.timeLimit,
    required this.grid,
    required this.enemies,
    required this.coins,
    required this.platforms,
    required this.springs,
    this.fireBars = const [],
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

  static int get levelCount => 32;

  static List<List<TileType>> _blankGrid(int cols) => List.generate(
        rows,
        (_) => List<TileType>.filled(cols, TileType.empty),
      );

  static void _fillGround(List<List<TileType>> grid, int startCol, int endCol,
      {int topRow = 14, TileType type = TileType.ground}) {
    for (int c = startCol; c <= endCol && c < grid[0].length; c++) {
      for (int r = topRow; r < rows; r++) {
        grid[r][c] = type;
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
      {bool ascending = true, TileType stone = TileType.hardStone}) {
    for (int i = 0; i < height; i++) {
      final h = ascending ? (i + 1) : (height - i);
      for (int k = 0; k < h; k++) {
        final col = startCol + i;
        if (col < grid[0].length && baseRow - 1 - k >= 0) {
          grid[baseRow - 1 - k][col] = stone;
        }
      }
    }
  }

  static List<ItemEntity> _coinArc(
      String prefix, double startCol, double peakRow, int count,
      {double spacingCols = 1.0}) {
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

  // World Names metadata
  static const List<Map<String, String>> _worldNames = [
    // World 1
    {'az': 'Günəşli Göbələk Vadisi', 'en': 'Sunlit Mushroom Meadow'},
    {'az': 'Qaranlıq Yeraltı Keçid', 'en': 'Dark Underground Pass'},
    {'az': 'Bulud Platformaları', 'en': 'High Cloudway Athletic'},
    {'az': 'Kral Kupanın Qalası', 'en': 'Koopa Castle I (Fake Bowser)'},
    // World 2
    {'az': 'Qızılı Təpəliklər', 'en': 'Golden Green Hills'},
    {'az': 'Mərcan Dəniz Dərinliyi', 'en': 'Coral Reef Deep Water'},
    {'az': 'Uçan Çip-Çip Körpüsü', 'en': 'Flying Cheep-Cheep Bridge'},
    {'az': 'Lava Dəhlizi Qalası', 'en': 'Lava Hall Castle II'},
    // World 3
    {'az': 'Gecə Meşəsi Cığırı', 'en': 'Night Woods Trail'},
    {'az': 'Kristal Mağara', 'en': 'Crystal Underground Cavern'},
    {'az': 'Ağac Zirvəsi Yolları', 'en': 'Treetop Canopy Run'},
    {'az': 'Zirehli Qala', 'en': 'Armored Keep III'},
    // World 4
    {'az': 'Tikanlı Göbələk Təpəsi', 'en': 'Spiny Mushroom Highlands'},
    {'az': 'Dərin Qranit Şaxtası', 'en': 'Deep Granite Mines'},
    {'az': 'Səma Göbələkləri', 'en': 'Sky Mushroom Canopy'},
    {'az': 'Alov Zənciri Qalası', 'en': 'Fire Chain Castle IV'},
    // World 5
    {'az': 'Şaxtalı Qarlı Zirvələr', 'en': 'Frosty Snow Peaks'},
    {'az': 'Buzlu Su Altı Tuneli', 'en': 'Frozen Sunken Passage'},
    {'az': 'Küləkli Körpülər', 'en': 'Gale Winds High Bridge'},
    {'az': 'Donmuş Od Qalası', 'en': 'Frozen Inferno Keep V'},
    // World 6
    {'az': 'Qızmar Səhra Qumları', 'en': 'Scorching Desert Dunes'},
    {'az': 'Qədim Piramida İçi', 'en': 'Ancient Pyramid Crypt'},
    {'az': 'Lakitu Hava Hücumu', 'en': 'Lakitu Sky Ambush'},
    {'az': 'Qaranlıq Labirint Qalası', 'en': 'Dark Maze Fortress VI'},
    // World 7
    {'az': 'Göy Qurşağı Təpələri', 'en': 'Rainbow Rolling Hills'},
    {'az': 'Qaynar Geyser Mağarası', 'en': 'Boiling Geyser Depths'},
    {'az': 'Çəkic Qardaşları Səması', 'en': 'Hammer Bro Skywalk'},
    {'az': 'Cəhənnəm Lava Qalası', 'en': 'Inferno Bastion VII'},
    // World 8
    {'az': 'Sonluq Yolu: Qaranlıq Çöl', 'en': 'Dark Plains of Fate'},
    {'az': 'Təhlükəli Yeraltı Labirint', 'en': 'Perilous Deep Catacombs'},
    {'az': 'Son Qala Önü Səma Yolu', 'en': 'Final Bastion Approach'},
    {'az': 'Əsl Bouzerin Əzəmətli Taxtı', 'en': 'Bowser’s Final Throne'},
  ];

  static LevelDefinition buildLevel(int index) {
    final clampedIdx = index.clamp(0, 31);
    final world = (clampedIdx ~/ 4) + 1;
    final stage = (clampedIdx % 4) + 1;
    final code = '$world-$stage';
    final nameData = _worldNames[clampedIdx];

    // Determine variant & theme
    LevelVariant variant;
    LevelTheme theme;
    bool hasBoss = stage == 4;

    if (stage == 1) {
      variant = LevelVariant.overworld;
      theme = world == 3 || world == 6
          ? LevelTheme.desertDunes
          : (world == 5 ? LevelTheme.snowPeak : LevelTheme.sunlitMeadow);
    } else if (stage == 2) {
      if (world == 2 || world == 5) {
        variant = LevelVariant.water;
        theme = LevelTheme.deepOcean;
      } else {
        variant = LevelVariant.underground;
        theme = LevelTheme.undergroundCavern;
      }
    } else if (stage == 3) {
      variant = LevelVariant.athletic;
      theme = LevelTheme.coralSkyways;
    } else {
      variant = LevelVariant.castle;
      theme = world == 8 ? LevelTheme.volcanicCore : LevelTheme.starlightFortress;
    }

    return _generateStage(
      index: clampedIdx,
      code: code,
      name: nameData['az']!,
      subtitle: nameData['en']!,
      world: world,
      stage: stage,
      variant: variant,
      theme: theme,
      hasBoss: hasBoss,
    );
  }

  static LevelDefinition _generateStage({
    required int index,
    required String code,
    required String name,
    required String subtitle,
    required int world,
    required int stage,
    required LevelVariant variant,
    required LevelTheme theme,
    required bool hasBoss,
  }) {
    final int cols = 110 + world * 4 + (stage == 4 ? 12 : 0);
    final grid = _blankGrid(cols);
    final enemies = <EnemyEntity>[];
    final coins = <ItemEntity>[];
    final platforms = <MovingPlatform>[];
    final springs = <SpringPad>[];
    final fireBars = <FireBar>[];

    final TileType groundType = variant == LevelVariant.castle
        ? TileType.hardStone
        : (variant == LevelVariant.underground
            ? TileType.hardStone
            : TileType.ground);
    final TileType brickType = variant == LevelVariant.underground
        ? TileType.undergroundBrick
        : (variant == LevelVariant.castle ? TileType.castleStone : TileType.brick);

    // ==========================================
    // STAGE 4: CASTLE & BOSS LEVEL
    // ==========================================
    if (stage == 4) {
      // Lava moats and stone walkways
      _fillGround(grid, 0, 22, topRow: 14, type: groundType);
      _fillLava(grid, 23, 30);
      _fillGround(grid, 31, 56, topRow: 14, type: groundType);
      _fillLava(grid, 57, 66);
      _fillGround(grid, 67, 88, topRow: 14, type: groundType);
      _fillLava(grid, 89, 96);
      _fillGround(grid, 97, cols - 1, topRow: 14, type: groundType);

      // Bridges over lava
      _placeRow(grid, 24, 12, [TileType.bridge, TileType.bridge, TileType.bridge, TileType.bridge]);
      _placeRow(grid, 58, 12, [TileType.bridge, TileType.bridge, TileType.bridge, TileType.bridge, TileType.bridge]);
      _placeRow(grid, 90, 12, [TileType.bowserBridge, TileType.bowserBridge, TileType.bowserBridge, TileType.bowserBridge, TileType.bowserBridge]);

      // Power-up blocks
      _placeRow(grid, 12, 10, [TileType.brick, TileType.questionPower, TileType.questionCoin, TileType.brick]);
      _placeRow(grid, 42, 9, [TileType.hardStone, TileType.questionStar, TileType.questionPower, TileType.hardStone]);
      _placeRow(grid, 74, 9, [TileType.brick, TileType.questionOneUp, TileType.questionPower, TileType.brick]);

      // Fire bars in castle hallways
      fireBars.add(FireBar(centerX: 38 * ts, centerY: 11 * ts, speed: 2.2, ballCount: 5));
      fireBars.add(FireBar(centerX: 72 * ts, centerY: 10 * ts, speed: -2.5, ballCount: 5));
      if (world >= 5) {
        fireBars.add(FireBar(centerX: 82 * ts, centerY: 8 * ts, speed: 3.0, ballCount: 6));
      }

      // Podoboos jumping from lava
      enemies.add(EnemyEntity(
        id: 'pod_1',
        type: EnemyType.podoboo,
        x: 26.5 * ts,
        y: 15 * ts,
        vx: 0,
        vy: -550.0,
      ));
      enemies.add(EnemyEntity(
        id: 'pod_2',
        type: EnemyType.podoboo,
        x: 62.5 * ts,
        y: 15 * ts,
        vx: 0,
        vy: -600.0,
      ));

      // Regular castle guard enemies
      enemies.add(EnemyEntity(id: 'c_e1', type: EnemyType.spiny, x: 35 * ts, y: 13 * ts));
      enemies.add(EnemyEntity(id: 'c_e2', type: EnemyType.buzzyBeetle, x: 48 * ts, y: 13 * ts));
      enemies.add(EnemyEntity(id: 'c_e3', type: EnemyType.hammerBro, x: 76 * ts, y: 13 * ts));

      // Boss Arena in the last section
      final int bossHp = world == 8 ? 8 : (3 + (world > 4 ? 1 : 0));
      final double bossX = (cols - 16) * ts;
      enemies.add(EnemyEntity(
        id: 'boss_w$world',
        type: EnemyType.bowser,
        x: bossX,
        y: 14 * ts - 56,
        vx: -70.0 - world * 5,
        width: 52,
        height: 56,
        hp: bossHp,
        maxHp: bossHp,
      ));

      // Golden Axe at the far end of the bridge
      grid[11][cols - 6] = TileType.axe;

      // Castle moving platforms over lava
      platforms.add(MovingPlatform(
        startX: 57.5 * ts,
        startY: 12 * ts,
        endX: 65.5 * ts,
        endY: 12 * ts,
        width: 76,
        speed: 0.55,
      ));

      springs.add(SpringPad(x: 96 * ts, y: 14 * ts - 18));

      coins.addAll(_coinRow('c_c1', 24, 9, 4));
      coins.addAll(_coinArc('c_c2', 58.0, 8.5, 5));
      coins.addAll(_coinRow('c_c3', 75, 7, 4));

      return LevelDefinition(
        index: index,
        code: code,
        name: name,
        subtitle: subtitle,
        theme: theme,
        variant: variant,
        cols: cols,
        timeLimit: 360 + world * 10,
        grid: grid,
        enemies: enemies,
        coins: coins,
        platforms: platforms,
        springs: springs,
        fireBars: fireBars,
        spawnX: 3 * ts,
        spawnY: 12 * ts,
        checkpointX: 68 * ts,
        checkpointY: 12 * ts,
        flagX: (cols - 5) * ts + 10,
        flagTopY: 6 * ts,
        hasBoss: true,
      );
    }

    // ==========================================
    // STAGE 2: WATER LEVEL
    // ==========================================
    if (variant == LevelVariant.water) {
      // Coral sea floor and high coral arches
      _fillGround(grid, 0, cols - 1, topRow: 14, type: TileType.ground);

      // Sea coral obstacles & water blocks
      for (int c = 12; c < cols - 20; c += 14) {
        grid[13][c] = TileType.coral;
        grid[12][c] = TileType.coral;
        grid[11][c] = TileType.coral;
        if (c % 28 == 0) {
          _placeRow(grid, c + 2, 7, [TileType.brick, TileType.questionPower, TileType.brick]);
        } else {
          _placeRow(grid, c + 2, 9, [TileType.questionCoin, TileType.questionCoin]);
        }
      }

      // Water enemies: Bloopers and Cheep Cheeps
      for (int c = 20; c < cols - 25; c += 16) {
        if ((c ~/ 16).isEven) {
          enemies.add(EnemyEntity(
            id: 'blooper_$c',
            type: EnemyType.blooper,
            x: c * ts,
            y: 8 * ts,
            vx: -35.0,
            vy: 0,
            width: 28,
            height: 32,
          ));
        } else {
          enemies.add(EnemyEntity(
            id: 'cheep_$c',
            type: EnemyType.cheepCheep,
            x: c * ts,
            y: 11 * ts,
            vx: -80.0,
            vy: 0,
            width: 26,
            height: 24,
          ));
        }
      }

      // Water coin arcs
      coins.addAll(_coinArc('w_a1', 15.0, 6.0, 6, spacingCols: 1.2));
      coins.addAll(_coinArc('w_a2', 45.0, 5.0, 6, spacingCols: 1.2));
      coins.addAll(_coinArc('w_a3', 75.0, 6.0, 6, spacingCols: 1.2));

      _placeStairs(grid, cols - 18, 5, 14, ascending: true);
      grid[13][cols - 10] = TileType.hardStone;

      return LevelDefinition(
        index: index,
        code: code,
        name: name,
        subtitle: subtitle,
        theme: theme,
        variant: variant,
        cols: cols,
        timeLimit: 380,
        grid: grid,
        enemies: enemies,
        coins: coins,
        platforms: platforms,
        springs: springs,
        spawnX: 3 * ts,
        spawnY: 10 * ts,
        checkpointX: (cols ~/ 2) * ts,
        checkpointY: 10 * ts,
        flagX: (cols - 10) * ts + 10,
        flagTopY: 6 * ts,
      );
    }

    // ==========================================
    // STAGE 2: UNDERGROUND LEVEL
    // ==========================================
    if (variant == LevelVariant.underground) {
      _fillGround(grid, 0, 32, topRow: 14, type: groundType);
      _fillGround(grid, 36, 68, topRow: 14, type: groundType);
      _fillGround(grid, 72, cols - 1, topRow: 14, type: groundType);

      // Underground ceiling for authentic SMB underground feel
      for (int c = 0; c < cols - 12; c++) {
        grid[0][c] = brickType;
        grid[1][c] = brickType;
      }

      // Brick rows & Question blocks
      _placeRow(grid, 14, 10, [TileType.questionCoin, brickType, TileType.questionPower, brickType]);
      _placeRow(grid, 22, 6, [brickType, brickType, TileType.questionStar, brickType, brickType]);
      _placeRow(grid, 42, 10, [brickType, TileType.questionCoin, TileType.questionOneUp, brickType]);
      _placeRow(grid, 54, 7, [brickType, brickType, brickType, TileType.questionCoin]);
      _placeRow(grid, 78, 10, [TileType.questionPower, brickType, TileType.questionCoin]);

      // Pipes
      _placePipe(grid, 28, 11);
      _placePipe(grid, 62, 10);
      _placePipe(grid, 84, 12);

      // Buzzy Beetles and Goombas thrive underground
      enemies.add(EnemyEntity(id: 'ug_g1', type: EnemyType.goomba, x: 16 * ts, y: 13 * ts));
      enemies.add(EnemyEntity(id: 'ug_b1', type: EnemyType.buzzyBeetle, x: 24 * ts, y: 13 * ts));
      enemies.add(EnemyEntity(id: 'ug_p1', type: EnemyType.piranha, x: 28.5 * ts + 2, y: 11 * ts - 28, vx: 0, height: 32));
      enemies.add(EnemyEntity(id: 'ug_b2', type: EnemyType.buzzyBeetle, x: 46 * ts, y: 13 * ts));
      enemies.add(EnemyEntity(id: 'ug_k1', type: EnemyType.koopaGreen, x: 58 * ts, y: 13 * ts - 6, height: 36));
      enemies.add(EnemyEntity(id: 'ug_p2', type: EnemyType.piranha, x: 62.5 * ts + 2, y: 10 * ts - 28, vx: 0, height: 32));
      enemies.add(EnemyEntity(id: 'ug_s1', type: EnemyType.spiny, x: 76 * ts, y: 13 * ts));
      if (world >= 4) {
        enemies.add(EnemyEntity(id: 'ug_h1', type: EnemyType.hammerBro, x: 80 * ts, y: 13 * ts));
      }

      platforms.add(MovingPlatform(
        startX: 32.5 * ts,
        startY: 12 * ts,
        endX: 35.5 * ts,
        endY: 12 * ts,
        width: 78,
        speed: 0.55,
      ));
      platforms.add(MovingPlatform(
        startX: 68.5 * ts,
        startY: 12 * ts,
        endX: 71.5 * ts,
        endY: 12 * ts,
        width: 78,
        speed: 0.55,
      ));

      springs.add(SpringPad(x: 35 * ts, y: 14 * ts - 18));

      coins.addAll(_coinRow('ug_r1', 14, 9, 4));
      coins.addAll(_coinArc('ug_a1', 32.5, 9.0, 4));
      coins.addAll(_coinRow('ug_r2', 54, 6, 4));
      coins.addAll(_coinArc('ug_a2', 68.5, 9.0, 4));

      // Exit stairs & flagpole (uncovered at end)
      _placeStairs(grid, cols - 16, 5, 14, ascending: true);
      grid[13][cols - 8] = TileType.hardStone;

      return LevelDefinition(
        index: index,
        code: code,
        name: name,
        subtitle: subtitle,
        theme: theme,
        variant: variant,
        cols: cols,
        timeLimit: 320 + world * 5,
        grid: grid,
        enemies: enemies,
        coins: coins,
        platforms: platforms,
        springs: springs,
        spawnX: 3 * ts,
        spawnY: 12 * ts,
        checkpointX: 52 * ts,
        checkpointY: 12 * ts,
        flagX: (cols - 8) * ts + 10,
        flagTopY: 6 * ts,
      );
    }

    // ==========================================
    // STAGE 3: ATHLETIC / SKY LEVEL
    // ==========================================
    if (variant == LevelVariant.athletic) {
      // Small ground islands with many gaps and high mushroom/cloud platforms
      _fillGround(grid, 0, 18, topRow: 14, type: groundType);
      _fillGround(grid, 26, 42, topRow: 14, type: groundType);
      _fillGround(grid, 54, 70, topRow: 14, type: groundType);
      _fillGround(grid, 82, 98, topRow: 14, type: groundType);
      _fillGround(grid, 106, cols - 1, topRow: 14, type: groundType);

      // High mushroom / cloud walkways
      _placeRow(grid, 10, 10, [TileType.cloudPlatform, TileType.questionPower, TileType.cloudPlatform]);
      _placeRow(grid, 20, 8, [TileType.cloudPlatform, TileType.questionCoin, TileType.cloudPlatform, TileType.questionStar, TileType.cloudPlatform]);
      _placeRow(grid, 44, 7, [TileType.cloudPlatform, TileType.cloudPlatform, TileType.questionOneUp, TileType.cloudPlatform]);
      _placeRow(grid, 72, 8, [TileType.cloudPlatform, TileType.questionCoin, TileType.cloudPlatform]);
      _placeRow(grid, 100, 9, [TileType.cloudPlatform, TileType.questionPower, TileType.cloudPlatform]);

      // Moving platforms connecting gaps
      platforms.add(MovingPlatform(startX: 18.5 * ts, startY: 12 * ts, endX: 25.5 * ts, endY: 10 * ts, width: 80, speed: 0.5));
      platforms.add(MovingPlatform(startX: 42.5 * ts, startY: 11 * ts, endX: 53.5 * ts, endY: 11 * ts, width: 84, speed: 0.6));
      platforms.add(MovingPlatform(startX: 70.5 * ts, startY: 13 * ts, endX: 81.5 * ts, endY: 9 * ts, width: 80, speed: 0.55));
      platforms.add(MovingPlatform(startX: 98.5 * ts, startY: 11 * ts, endX: 105.5 * ts, endY: 11 * ts, width: 80, speed: 0.5));

      // Springs for high air launches
      springs.add(SpringPad(x: 17 * ts, y: 14 * ts - 18));
      springs.add(SpringPad(x: 41 * ts, y: 14 * ts - 18));
      springs.add(SpringPad(x: 69 * ts, y: 14 * ts - 18));
      springs.add(SpringPad(x: 97 * ts, y: 14 * ts - 18));

      // Flying Koopa Paratroopas & Lakitu in later athletic worlds
      enemies.add(EnemyEntity(id: 'ath_kp1', type: EnemyType.koopaParatroopa, x: 22 * ts, y: 7 * ts, vx: -50, hasWings: true));
      enemies.add(EnemyEntity(id: 'ath_k1', type: EnemyType.koopaRed, x: 32 * ts, y: 13 * ts - 6, height: 36));
      enemies.add(EnemyEntity(id: 'ath_g1', type: EnemyType.goomba, x: 38 * ts, y: 13 * ts));
      enemies.add(EnemyEntity(id: 'ath_kp2', type: EnemyType.koopaParatroopa, x: 48 * ts, y: 6 * ts, vx: 50, hasWings: true));
      enemies.add(EnemyEntity(id: 'ath_k2', type: EnemyType.koopaGreen, x: 62 * ts, y: 13 * ts - 6, height: 36));

      if (world >= 3) {
        enemies.add(EnemyEntity(id: 'ath_hb', type: EnemyType.hammerBro, x: 66 * ts, y: 13 * ts));
      }
      if (world >= 6) {
        enemies.add(EnemyEntity(id: 'ath_lak', type: EnemyType.lakitu, x: 40 * ts, y: 2.5 * ts, vx: 60));
      }

      coins.addAll(_coinArc('ath_a1', 18.0, 7.5, 5));
      coins.addAll(_coinArc('ath_a2', 43.0, 6.0, 6));
      coins.addAll(_coinArc('ath_a3', 71.0, 7.0, 5));
      coins.addAll(_coinRow('ath_r1', 84, 8, 5));

      _placeStairs(grid, cols - 16, 5, 14, ascending: true);
      grid[13][cols - 8] = TileType.hardStone;

      return LevelDefinition(
        index: index,
        code: code,
        name: name,
        subtitle: subtitle,
        theme: theme,
        variant: variant,
        cols: cols,
        timeLimit: 340 + world * 5,
        grid: grid,
        enemies: enemies,
        coins: coins,
        platforms: platforms,
        springs: springs,
        spawnX: 3 * ts,
        spawnY: 12 * ts,
        checkpointX: 56 * ts,
        checkpointY: 12 * ts,
        flagX: (cols - 8) * ts + 10,
        flagTopY: 6 * ts,
      );
    }

    // ==========================================
    // STAGE 1: OVERWORLD CLASSIC
    // ==========================================
    // Classic Overworld ground with 3 jumpable gaps
    final int gap1 = 30 + (world * 2);
    final int gap2 = 58 + (world * 2);
    final int gap3 = 84 + (world * 2);

    _fillGround(grid, 0, gap1, topRow: 14, type: groundType);
    _fillGround(grid, gap1 + 4, gap2, topRow: 14, type: groundType);
    _fillGround(grid, gap2 + 4, gap3, topRow: 14, type: groundType);
    _fillGround(grid, gap3 + 4, cols - 1, topRow: 14, type: groundType);

    // Initial ? blocks & bricks
    grid[10][12] = TileType.questionCoin;
    _placeRow(grid, 16, 10, [
      TileType.brick,
      TileType.questionPower,
      TileType.brick,
      TileType.questionCoin,
      TileType.brick,
    ]);
    grid[6][18] = TileType.questionOneUp;

    // Warp pipes
    _placePipe(grid, 22, 12);
    _placePipe(grid, 28, 11);
    _placePipe(grid, 42, 10);
    _placePipe(grid, 68, 11);

    // Mid sky-bridge with Starman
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

    // Elevated blocks near gaps
    _placeRow(grid, gap1 + 6, 10, [
      TileType.questionCoin,
      TileType.brick,
      TileType.questionPower,
      TileType.brick,
    ]);
    _placeRow(grid, gap2 + 6, 10, [
      TileType.brick,
      TileType.questionCoin,
      TileType.questionCoin,
      TileType.brick,
    ]);

    // Enemies scaled by world
    enemies.add(EnemyEntity(id: 'ow_g1', type: EnemyType.goomba, x: 15 * ts, y: 13 * ts));
    enemies.add(EnemyEntity(id: 'ow_g2', type: EnemyType.goomba, x: 20 * ts, y: 13 * ts));
    enemies.add(EnemyEntity(id: 'ow_p1', type: EnemyType.piranha, x: 28.5 * ts + 2, y: 11 * ts - 28, vx: 0, height: 32));
    enemies.add(EnemyEntity(id: 'ow_k1', type: EnemyType.koopaGreen, x: 36 * ts, y: 13 * ts - 6, height: 36));
    enemies.add(EnemyEntity(id: 'ow_p2', type: EnemyType.piranha, x: 42.5 * ts + 2, y: 10 * ts - 28, vx: 0, height: 32));
    enemies.add(EnemyEntity(id: 'ow_g3', type: EnemyType.goomba, x: 50 * ts, y: 13 * ts));
    enemies.add(EnemyEntity(id: 'ow_k2', type: EnemyType.koopaRed, x: 62 * ts, y: 13 * ts - 6, height: 36));
    enemies.add(EnemyEntity(id: 'ow_g4', type: EnemyType.goomba, x: 74 * ts, y: 13 * ts));

    if (world >= 2) {
      enemies.add(EnemyEntity(id: 'ow_kp1', type: EnemyType.koopaParatroopa, x: 46 * ts, y: 8 * ts, vx: -40, hasWings: true));
    }
    if (world >= 3) {
      enemies.add(EnemyEntity(id: 'ow_bz', type: EnemyType.buzzyBeetle, x: 80 * ts, y: 13 * ts));
    }
    if (world >= 5) {
      enemies.add(EnemyEntity(id: 'ow_hb', type: EnemyType.hammerBro, x: 92 * ts, y: 13 * ts));
    }
    if (world >= 7) {
      enemies.add(EnemyEntity(id: 'ow_lak', type: EnemyType.lakitu, x: 30 * ts, y: 2.5 * ts, vx: 50));
    }

    // Coins
    coins.addAll(_coinArc('ow_a1', gap1 - 1.0, 10.0, 4, spacingCols: 0.9));
    coins.addAll(_coinRow('ow_r1', 54, 5, 5));
    coins.addAll(_coinArc('ow_a2', gap2 - 1.0, 9.5, 4, spacingCols: 0.9));
    coins.addAll(_coinArc('ow_a3', gap3 - 1.0, 10.0, 4, spacingCols: 0.9));

    // Moving platform over gap 2
    platforms.add(MovingPlatform(
      startX: (gap2 + 0.5) * ts,
      startY: 11 * ts,
      endX: (gap2 + 3.5) * ts,
      endY: 11 * ts,
      width: 80,
      speed: 0.55,
    ));

    // Spring before gap 1
    springs.add(SpringPad(x: (gap1 - 1) * ts, y: 14 * ts - 18));

    // Staircase finale + flagpole ground
    _placeStairs(grid, cols - 24, 4, 14, ascending: true);
    _placeStairs(grid, cols - 18, 4, 14, ascending: false);
    _placeStairs(grid, cols - 12, 5, 14, ascending: true);
    grid[13][cols - 5] = TileType.hardStone;

    return LevelDefinition(
      index: index,
      code: code,
      name: name,
      subtitle: subtitle,
      theme: theme,
      variant: variant,
      cols: cols,
      timeLimit: 300 + world * 5,
      grid: grid,
      enemies: enemies,
      coins: coins,
      platforms: platforms,
      springs: springs,
      spawnX: 3 * ts,
      spawnY: 12 * ts,
      checkpointX: (gap2 + 8) * ts,
      checkpointY: 12 * ts,
      flagX: (cols - 5) * ts + 10,
      flagTopY: 6 * ts,
    );
  }
}
