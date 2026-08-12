import 'package:colorfun/app/theme.dart';
import 'package:colorfun/ui/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('renders its label and optional icon', (tester) async {
    await tester.pumpWidget(
      _host(
        const PrimaryButton(
          label: 'PLAY',
          onPressed: null,
          icon: Icons.play_arrow_rounded,
        ),
      ),
    );

    expect(find.text('PLAY'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  testWidgets('fires onPressed once per tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(PrimaryButton(label: 'RETRY', onPressed: () => taps++)),
    );

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });

  testWidgets('does not fire when disabled', (tester) async {
    await tester.pumpWidget(
      _host(const PrimaryButton(label: 'BUY', onPressed: null)),
    );

    await tester.tap(find.text('BUY'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('scales down on tap-down and springs back on release', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(PrimaryButton(label: 'PLAY', onPressed: () {})),
    );

    double scaleX() {
      final transform = find.descendant(
        of: find.byType(PrimaryButton),
        matching: find.byType(Transform),
      );
      return tester.widget<Transform>(transform.first).transform.getColumn(0).x;
    }

    expect(scaleX(), moreOrLessEquals(1, epsilon: 0.001));

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('PLAY')),
    );
    // The tap recognizer reports tap-down only after the press timeout; the
    // shrink then needs a further frame to tick.
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 120));
    expect(scaleX(), lessThan(1));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scaleX(), moreOrLessEquals(1, epsilon: 0.001));
  });
}
