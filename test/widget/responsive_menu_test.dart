import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/app/haptics.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpMenu(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: ColorfunApp(
          variant: GameVariant.spaceFun,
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

  void expectInsideViewport(WidgetTester tester, Finder finder, Size size) {
    final rect = tester.getRect(finder);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(size.width));
    expect(rect.bottom, lessThanOrEqualTo(size.height));
  }

  testWidgets(
    'tablet menu splits identity and actions with wrapped navigation',
    (tester) async {
      const size = Size(800, 1280);
      await pumpMenu(tester, size);

      expect(find.byKey(const ValueKey('menu-split-layout')), findsOneWidget);
      expect(find.byKey(const ValueKey('menu-compact-layout')), findsNothing);
      expect(tester.takeException(), isNull);

      final identity = tester.getRect(
        find.byKey(const ValueKey('menu-identity-column')),
      );
      final actions = tester.getRect(
        find.byKey(const ValueKey('menu-action-column')),
      );
      expect(identity.right, lessThan(actions.left));

      final chooseMode = find.bySemanticsLabel('CHOOSE A MODE');
      final settings = find.bySemanticsLabel('Settings');
      expectInsideViewport(tester, chooseMode, size);
      expectInsideViewport(tester, settings, size);
      expect(
        tester.getTopLeft(settings).dy,
        greaterThan(tester.getTopLeft(chooseMode).dy),
      );

      await tester.tap(settings);
      await tester.pump();
      expect(find.text('SETTINGS'), findsOneWidget);
    },
  );

  testWidgets('desktop menu keeps every primary action visible and usable', (
    tester,
  ) async {
    const size = Size(1366, 768);
    await pumpMenu(tester, size);

    expect(find.byKey(const ValueKey('menu-split-layout')), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (final label in [
      'CHOOSE A MODE',
      'Progress',
      'Shop',
      'How to play',
      'Settings',
    ]) {
      expectInsideViewport(tester, find.bySemanticsLabel(label), size);
    }

    final chooseMode = tester.getTopLeft(
      find.bySemanticsLabel('CHOOSE A MODE'),
    );
    final settings = tester.getTopLeft(find.bySemanticsLabel('Settings'));
    expect(settings.dy, closeTo(chooseMode.dy, 1));

    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const ValueKey('menu-split-layout')), findsNothing);
    expect(find.text('TAP TO START'), findsOneWidget);
  });
}
