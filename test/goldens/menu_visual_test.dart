import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/app/haptics.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpMenu(WidgetTester tester, GameVariant variant) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ColorfunApp(
          variant: variant,
          settings: InMemorySettingsRepository(hasSeenTutorial: true),
          progress: InMemoryProgressRepository(),
          audio: const NullAudioController(),
          haptics: const NullHaptics(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
  }

  testWidgets('Color Fun menu visual baseline', (tester) async {
    await pumpMenu(tester, GameVariant.colorFun);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('baselines/menu_colorfun.png'),
    );
  });

  testWidgets('Space Fun menu visual baseline', (tester) async {
    await pumpMenu(tester, GameVariant.spaceFun);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('baselines/menu_spacefun.png'),
    );
  });
}
