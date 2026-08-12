import 'package:colorfun/app/theme.dart';
import 'package:colorfun/ui/widgets/star_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: AppTheme.dark,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('shows the balance and the star glyph', (tester) async {
    await tester.pumpWidget(_host(const StarChip(count: 128, animate: false)));

    expect(find.text('128'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('animates to a new balance', (tester) async {
    await tester.pumpWidget(_host(const StarChip(count: 0)));
    await tester.pumpWidget(_host(const StarChip(count: 50)));
    await tester.pumpAndSettle();

    expect(find.text('50'), findsOneWidget);
  });

  testWidgets('the compact variant still builds', (tester) async {
    await tester.pumpWidget(
      _host(const StarChip(count: 7, compact: true, animate: false)),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('7'), findsOneWidget);
  });
}
