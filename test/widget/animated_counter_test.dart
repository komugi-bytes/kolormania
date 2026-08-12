import 'package:colorfun/ui/widgets/animated_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(int value, {Duration? duration}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: AnimatedCounter(
        value: value,
        duration: duration ?? const Duration(milliseconds: 600),
      ),
    ),
  ),
);

int _shown(WidgetTester tester) =>
    int.parse(tester.widget<Text>(find.byType(Text)).data!);

void main() {
  testWidgets('shows its initial value without animating', (tester) async {
    await tester.pumpWidget(_host(42));
    expect(_shown(tester), 42);
  });

  testWidgets('tweens to a new value', (tester) async {
    await tester.pumpWidget(_host(0));
    await tester.pumpWidget(_host(100));

    await tester.pump(const Duration(milliseconds: 200));
    final mid = _shown(tester);
    expect(mid, greaterThan(0));
    expect(mid, lessThan(100));

    await tester.pumpAndSettle();
    expect(_shown(tester), 100);
  });

  testWidgets('retargets from the displayed value, never jumping backwards', (
    tester,
  ) async {
    await tester.pumpWidget(_host(0));
    await tester.pumpWidget(_host(100));
    await tester.pump(const Duration(milliseconds: 200));
    final mid = _shown(tester);

    // New target arrives mid-flight, as star pickups do.
    await tester.pumpWidget(_host(300));
    await tester.pump();
    expect(_shown(tester), greaterThanOrEqualTo(mid));

    var previous = _shown(tester);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      final now = _shown(tester);
      expect(now, greaterThanOrEqualTo(previous));
      previous = now;
    }

    await tester.pumpAndSettle();
    expect(_shown(tester), 300);
  });

  testWidgets('a zero duration reads out instantly', (tester) async {
    await tester.pumpWidget(_host(0, duration: Duration.zero));
    await tester.pumpWidget(_host(77, duration: Duration.zero));
    await tester.pump();

    expect(_shown(tester), 77);
  });
}
