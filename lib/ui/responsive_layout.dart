import 'package:flutter/widgets.dart';

/// Shared window classes used by overlays to adapt without relying on a
/// particular device type or platform.
enum AppWindowClass { compact, medium, expanded }

/// Responsive measurements derived from the space a widget actually receives.
///
/// Using layout constraints instead of the physical display keeps this useful
/// for resizable desktop windows, split-screen tablets, and embedded previews.
@immutable
class AppResponsiveLayout {
  const AppResponsiveLayout._({required this.size, required this.windowClass});

  factory AppResponsiveLayout.fromConstraints(BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : 0.0;
    final height = constraints.hasBoundedHeight ? constraints.maxHeight : 0.0;
    final windowClass = switch (width) {
      < mediumBreakpoint => AppWindowClass.compact,
      < expandedBreakpoint => AppWindowClass.medium,
      _ => AppWindowClass.expanded,
    };
    return AppResponsiveLayout._(
      size: Size(width, height),
      windowClass: windowClass,
    );
  }

  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = 1024;

  final Size size;
  final AppWindowClass windowClass;

  bool get isCompact => windowClass == AppWindowClass.compact;
  bool get isMedium => windowClass == AppWindowClass.medium;
  bool get isExpanded => windowClass == AppWindowClass.expanded;

  /// A split menu remains comfortable down to a typical 8-inch tablet. Below
  /// this, the compact layout is less cramped even though the window is medium.
  bool get usesSplitMenu => size.width >= 720;

  EdgeInsets get pagePadding => switch (windowClass) {
    AppWindowClass.compact => const EdgeInsets.symmetric(horizontal: 20),
    AppWindowClass.medium => const EdgeInsets.symmetric(
      horizontal: 32,
      vertical: 24,
    ),
    AppWindowClass.expanded => const EdgeInsets.symmetric(
      horizontal: 48,
      vertical: 32,
    ),
  };

  double get contentMaxWidth => switch (windowClass) {
    AppWindowClass.compact => 430,
    AppWindowClass.medium => 960,
    AppWindowClass.expanded => 1120,
  };

  double get columnGap => isExpanded ? 48 : 32;
  double get menuHeroHeight => isExpanded ? 300 : 240;
}
