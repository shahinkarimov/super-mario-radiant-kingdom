import 'dart:io';

import 'package:flutter/services.dart';

const MethodChannel _nativeChannel = MethodChannel('super_mario_kingdom/native');

Future<String?> resolvePlatformSavePath() async {
  try {
    if (Platform.isWindows) {
      final appData = Platform.environment['APPDATA'];
      if (appData != null && appData.isNotEmpty) {
        return '$appData${Platform.pathSeparator}SuperMarioKingdom${Platform.pathSeparator}save.json';
      }
    }
    final String? dir = await _nativeChannel.invokeMethod<String>('getSaveDir');
    if (dir != null && dir.isNotEmpty) {
      return '$dir${Platform.pathSeparator}save.json';
    }
  } on MissingPluginException {
    return null;
  } catch (_) {
    return null;
  }
  return null;
}

Future<String?> readSaveFile(String path) async {
  final file = File(path);
  if (await file.exists()) {
    return file.readAsString();
  }
  return null;
}

Future<void> writeSaveFile(String path, String contents) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsString(contents);
}
