import 'package:colorfun/ui/responsive_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('classifies compact, tablet, and desktop widths consistently', () {
    AppResponsiveLayout layout(double width, double height) =>
        AppResponsiveLayout.fromConstraints(
          BoxConstraints.tightFor(width: width, height: height),
        );

    expect(layout(599, 900).windowClass, AppWindowClass.compact);
    expect(layout(600, 900).windowClass, AppWindowClass.medium);
    expect(layout(1023, 768).windowClass, AppWindowClass.medium);
    expect(layout(1024, 768).windowClass, AppWindowClass.expanded);
    expect(layout(1366, 768).usesSplitMenu, isTrue);
  });
}
