import 'dart:convert';

import 'save_stub.dart' if (dart.library.io) 'save_io.dart' as platform_io;

class LevelRecord {
  bool cleared;
  int bestScore;
  int bestCoins;
  int stars;

  LevelRecord({
    this.cleared = false,
    this.bestScore = 0,
    this.bestCoins = 0,
    this.stars = 0,
  });

  Map<String, dynamic> toJson() => {
        'cleared': cleared,
        'bestScore': bestScore,
        'bestCoins': bestCoins,
        'stars': stars,
      };

  factory LevelRecord.fromJson(Map<String, dynamic> json) => LevelRecord(
        cleared: json['cleared'] == true,
        bestScore: (json['bestScore'] as num?)?.toInt() ?? 0,
        bestCoins: (json['bestCoins'] as num?)?.toInt() ?? 0,
        stars: (json['stars'] as num?)?.toInt() ?? 0,
      );
}

class SaveData {
  int highScore;
  int totalCoins;
  bool sfxEnabled;
  bool bgmEnabled;
  bool? showTouchControls;
  Map<int, LevelRecord> levels;

  SaveData({
    this.highScore = 0,
    this.totalCoins = 0,
    this.sfxEnabled = true,
    this.bgmEnabled = true,
    this.showTouchControls,
    Map<int, LevelRecord>? levels,
  }) : levels = levels ??
            {
              0: LevelRecord(),
              1: LevelRecord(),
              2: LevelRecord(),
            };

  Map<String, dynamic> toJson() => {
        'highScore': highScore,
        'totalCoins': totalCoins,
        'sfxEnabled': sfxEnabled,
        'bgmEnabled': bgmEnabled,
        'showTouchControls': showTouchControls,
        'levels': levels.map((k, v) => MapEntry(k.toString(), v.toJson())),
      };

  factory SaveData.fromJson(Map<String, dynamic> json) {
    final rawLevels = json['levels'];
    final parsedLevels = <int, LevelRecord>{
      0: LevelRecord(),
      1: LevelRecord(),
      2: LevelRecord(),
    };
    if (rawLevels is Map) {
      for (final entry in rawLevels.entries) {
        final idx = int.tryParse(entry.key.toString());
        if (idx != null && entry.value is Map) {
          parsedLevels[idx] = LevelRecord.fromJson(
            Map<String, dynamic>.from(entry.value as Map),
          );
        }
      }
    }
    return SaveData(
      highScore: (json['highScore'] as num?)?.toInt() ?? 0,
      totalCoins: (json['totalCoins'] as num?)?.toInt() ?? 0,
      sfxEnabled: json['sfxEnabled'] != false,
      bgmEnabled: json['bgmEnabled'] != false,
      showTouchControls: json['showTouchControls'] as bool?,
      levels: parsedLevels,
    );
  }
}

class SaveManager {
  SaveData data = SaveData();
  String? _overridePath;

  SaveManager({this._overridePath});

  Future<void> load() async {
    try {
      final path = _overridePath ?? await platform_io.resolvePlatformSavePath();
      if (path == null) return;
      _overridePath ??= path;
      final raw = await platform_io.readSaveFile(path);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          data = SaveData.fromJson(decoded);
        }
      }
    } catch (_) {
      // Safe fallback to default SaveData
    }
  }

  Future<void> save() async {
    try {
      final path = _overridePath ?? await platform_io.resolvePlatformSavePath();
      if (path == null) return;
      _overridePath ??= path;
      await platform_io.writeSaveFile(path, jsonEncode(data.toJson()));
    } catch (_) {}
  }

  Future<void> recordLevelClear({
    required int levelIndex,
    required int score,
    required int coins,
    required int stars,
  }) async {
    if (score > data.highScore) {
      data.highScore = score;
    }
    data.totalCoins += coins;
    final rec = data.levels[levelIndex] ?? LevelRecord();
    rec.cleared = true;
    if (score > rec.bestScore) rec.bestScore = score;
    if (coins > rec.bestCoins) rec.bestCoins = coins;
    if (stars > rec.stars) rec.stars = stars;
    data.levels[levelIndex] = rec;
    await save();
  }
}
