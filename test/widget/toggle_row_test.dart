import 'package:colorfun/app/theme.dart';
import 'package:colorfun/ui/widgets/toggle_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('renders label, subtitle and switch state', (tester) async {
    await tester.pumpWidget(
      _host(
        const ToggleRow(
          label: 'Music',
          subtitle: 'Ambient loop',
          value: true,
          onChanged: null,
          icon: Icons.music_note,
        ),
      ),
    );

    expect(find.text('Music'), findsOneWidget);
    expect(find.text('Ambient loop'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('tapping the row toggles the value', (tester) async {
    bool? received;
    await tester.pumpWidget(
      _host(
        ToggleRow(label: 'SFX', value: false, onChanged: (v) => received = v),
      ),
    );

    await tester.tap(find.text('SFX'));
    await tester.pumpAndSettle();

    expect(received, isTrue);
  });

  testWidgets('tapping the switch itself toggles once', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _host(
        ToggleRow(label: 'Haptics', value: true, onChanged: (_) => calls++),
      ),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(calls, 1);
  });

  testWidgets('a null onChanged makes the row inert', (tester) async {
    await tester.pumpWidget(
      _host(const ToggleRow(label: 'Music', value: true, onChanged: null)),
    );

    await tester.tap(find.text('Music'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
