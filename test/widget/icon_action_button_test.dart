import 'package:colorfun/app/theme.dart';
import 'package:colorfun/ui/widgets/icon_action_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('builds and shows its glyph', (tester) async {
    await tester.pumpWidget(
      _host(
        const IconActionButton(
          icon: Icons.pause_rounded,
          onPressed: null,
          semanticLabel: 'Pause',
        ),
      ),
    );

    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reports its tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(IconActionButton(icon: Icons.settings, onPressed: () => taps++)),
    );

    await tester.tap(find.byType(IconActionButton));
    await tester.pumpAndSettle();

    expect(taps, 1);
  });

  testWidgets('stays a 44px thumb target by default', (tester) async {
    await tester.pumpWidget(
      _host(IconActionButton(icon: Icons.arrow_back, onPressed: () {})),
    );

    expect(tester.getSize(find.byType(IconActionButton)).width, 44);
  });
}
