import 'package:colorfun/data/skins.dart';
import 'package:colorfun/ui/widgets/skin_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Skin _skin(SkinStyle style) =>
    Skin(id: style.name, name: style.name, price: 0, style: style);

void main() {
  testWidgets('every style paints at grid size and at hero size', (
    tester,
  ) async {
    for (final style in SkinStyle.values) {
      for (final side in const [32.0, 200.0]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: side,
                height: side,
                child: SkinPreview(skin: _skin(style), colorIndex: 1),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$style at $side');
      }
    }
  });

  testWidgets('fills bounded constraints when no size is given', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 120,
            height: 60,
            child: SkinPreview(skin: _skin(SkinStyle.orbit)),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(SkinPreview)), const Size(120, 60));
  });

  testWidgets('an explicit size wins over loose constraints', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(child: SkinPreview(skin: _skin(SkinStyle.glow), size: 64)),
      ),
    );

    expect(tester.getSize(find.byType(SkinPreview)), const Size(64, 64));
  });

  testWidgets('the locked variant renders without a gameplay color', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SkinPreview(
            skin: _skin(SkinStyle.trail),
            size: 48,
            locked: true,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('the default skin from the catalog renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: SkinPreview(skin: defaultSkin, size: 48)),
      ),
    );

    expect(find.byType(SkinPreview), findsOneWidget);
  });
}
