import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:super_mario_kingdom/core/audio/sound_manager.dart';
import 'package:super_mario_kingdom/core/storage/save_manager.dart';
import 'package:super_mario_kingdom/game/engine/game_engine.dart';
import 'package:super_mario_kingdom/game/models/game_types.dart';
import 'package:super_mario_kingdom/main.dart';
import 'package:super_mario_kingdom/ui/screens/game_screen.dart';

void main() {
  testWidgets('MainMenu navigation, audio toggles, and LevelSelect work cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final save = SaveManager();
    final sound = SoundManager();

    await tester.pumpWidget(
      SuperMarioKingdomApp(saveManager: save, soundManager: sound),
    );
    await tester.pump();

    expect(find.text('SUPER MARIO'), findsOneWidget);
    expect(find.byKey(const Key('play_button')), findsOneWidget);

    // Toggle SFX & BGM buttons
    await tester.tap(find.byKey(const Key('menu_sfx_toggle')));
    await tester.pump();
    expect(sound.sfxEnabled, isFalse);

    await tester.tap(find.byKey(const Key('menu_bgm_toggle')));
    await tester.pump();
    expect(sound.bgmEnabled, isFalse);

    // Open Controls Guide & go back
    await tester.tap(find.byKey(const Key('controls_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('İDARƏETMƏ VƏ YENİLİKLƏR'), findsOneWidget);
    await tester.tap(find.byKey(const Key('controls_back')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 50));

    // Open Level Select, verify all 3 worlds, launch World 1-2
    await tester.tap(find.byKey(const Key('worlds_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('1-1'), findsOneWidget);
    expect(find.text('1-2'), findsOneWidget);
    expect(find.text('1-3'), findsOneWidget);
    expect(find.text('BOSS'), findsOneWidget);

    await tester.tap(find.byKey(const Key('play_world_1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('1-2'), findsWidgets);
  });

  testWidgets('GameScreen HUD, touch controls, keyboard input, pause & modals work on desktop and mobile sizes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final save = SaveManager();
    save.data.showTouchControls = true;
    final sound = SoundManager();
    final engine = GameEngine(sound: sound, initialLevelIndex: 0);

    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          initialLevelIndex: 0,
          saveManager: save,
          soundManager: sound,
          injectedEngine: engine,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Verify HUD stats & touch buttons are visible
    expect(find.text('DÜNYA'), findsOneWidget);
    expect(find.text('1-1'), findsOneWidget);
    expect(find.byKey(const Key('touch_left')), findsOneWidget);
    expect(find.byKey(const Key('touch_right')), findsOneWidget);
    expect(find.byKey(const Key('touch_jump')), findsOneWidget);
    expect(find.byKey(const Key('touch_dash')), findsOneWidget);
    expect(find.byKey(const Key('touch_fire')), findsOneWidget);

    // Keyboard right + jump moves Mario
    final double startX = engine.player.x;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    expect(engine.player.x, greaterThan(startX));

    // Pause button & Resume button
    await tester.tap(find.byKey(const Key('hud_pause_button')));
    await tester.pump();
    expect(engine.status, equals(GameStatus.paused));
    expect(find.text('FASİLƏ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('resume_button')));
    await tester.pump();
    expect(engine.status, equals(GameStatus.playing));

    // Toggle touch controls off and back on
    await tester.tap(find.byKey(const Key('hud_touch_toggle')));
    await tester.pump();
    expect(find.byKey(const Key('touch_jump')), findsNothing);
    await tester.tap(find.byKey(const Key('hud_touch_toggle')));
    await tester.pump();
    expect(find.byKey(const Key('touch_jump')), findsOneWidget);

    // Responsive mobile portrait size check (390x844) -> zero overflow errors
    tester.view.physicalSize = const Size(390, 844);
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);

    // Trigger Level Clear modal & click Next World
    engine.player.x = engine.level.flagX;
    engine.update(1 / 60);
    await tester.pump();
    expect(engine.status, equals(GameStatus.levelClear));
    expect(find.byKey(const Key('next_world_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('next_world_button')));
    await tester.pump();
    expect(engine.currentLevelIndex, equals(1));
    expect(engine.status, equals(GameStatus.playing));

    // Trigger Game Over modal & click Retry
    engine.status = GameStatus.gameOver;
    engine.notifyListeners();
    await tester.pump();
    expect(find.byKey(const Key('retry_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('retry_button')));
    await tester.pump();
    expect(engine.status, equals(GameStatus.playing));
    expect(engine.lives, equals(3));
  });
}
