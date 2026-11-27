import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/audio/sound_manager.dart';
import 'core/storage/save_manager.dart';
import 'ui/screens/main_menu_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
  ]);

  final saveManager = SaveManager();
  await saveManager.load();

  final soundManager = SoundManager()
    ..setSfxEnabled(saveManager.data.sfxEnabled);
  await soundManager.setBgmEnabled(saveManager.data.bgmEnabled);

  runApp(SuperMarioKingdomApp(
    saveManager: saveManager,
    soundManager: soundManager,
  ));
}

class SuperMarioKingdomApp extends StatelessWidget {
  final SaveManager? saveManager;
  final SoundManager? soundManager;

  const SuperMarioKingdomApp({
    super.key,
    this.saveManager,
    this.soundManager,
  });

  @override
  Widget build(BuildContext context) {
    final save = saveManager ?? SaveManager();
    final sound = soundManager ?? SoundManager();

    return MaterialApp(
      title: 'Super Mario: Radiant Kingdom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFFFF1E38),
      ),
      home: MainMenuScreen(
        saveManager: save,
        soundManager: sound,
      ),
    );
  }
}
