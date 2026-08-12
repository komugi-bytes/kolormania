import 'package:colorfun/app/theme.dart';
import 'package:colorfun/ui/widgets/panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) =>
    MaterialApp(theme: AppTheme.dark, home: Scaffold(body: child));

void main() {
  testWidgets('panel renders its title and body', (tester) async {
    await tester.pumpWidget(
      _host(
        const OverlayScrim(
          child: OverlayPanel(title: 'PAUSED', child: Text('body')),
        ),
      ),
    );

    expect(find.text('PAUSED'), findsOneWidget);
    expect(find.text('body'), findsOneWidget);
  });

  testWidgets('tapping the scrim dismisses, tapping the panel does not', (
    tester,
  ) async {
    var dismissed = 0;
    await tester.pumpWidget(
      _host(
        OverlayScrim(
          onDismiss: () => dismissed++,
          child: const OverlayPanel(child: Text('body')),
        ),
      ),
    );

    await tester.tap(find.text('body'));
    await tester.pump();
    expect(dismissed, 0);

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(dismissed, 1);
  });

  testWidgets('a modal scrim swallows taps', (tester) async {
    await tester.pumpWidget(
      _host(const OverlayScrim(child: OverlayPanel(child: Text('body')))),
    );

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('panel respects its max width', (tester) async {
    await tester.pumpWidget(
      _host(
        const OverlayScrim(
          child: OverlayPanel(maxWidth: 200, child: Text('body')),
        ),
      ),
    );

    expect(tester.getSize(find.byType(OverlayPanel)).width, 200);
  });
}
