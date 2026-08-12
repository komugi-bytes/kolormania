import 'package:colorfun/app/palette.dart';
import 'package:colorfun/app/theme.dart';
import 'package:colorfun/app/typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the theme is dark only and wired to the palette', () {
    final theme = AppTheme.dark;

    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.brightness, Brightness.dark);
    expect(theme.colorScheme.surface, Palette.surface);
    expect(theme.scaffoldBackgroundColor, Palette.bgBottom);
  });

  test('chrome text uses only the two chrome colors', () {
    final colors =
        <TextStyle?>[
          AppType.display,
          AppType.title,
          AppType.body,
          AppType.label,
        ].map((s) => s!.color).toSet();

    expect(colors.difference({Palette.text, Palette.textMuted}), isEmpty);
  });

  testWidgets('Material widgets pick up the theme text styles', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: Text('score')),
      ),
    );

    final style = tester.widget<RichText>(find.byType(RichText)).text.style;
    expect(style?.color, Palette.text);
    expect(style?.fontSize, AppType.body.fontSize);
  });
}
