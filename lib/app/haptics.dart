import 'package:flutter/services.dart';

/// Every vibration the game makes goes through this interface.
///
/// Same shape and same reasoning as `AudioController`: it is injected, it holds
/// the user's toggle itself rather than making callers check it, and it must
/// never throw. Haptics go through a platform channel that simply is not there
/// on web or in a widget test, so a failure has to degrade to "no buzz" rather
/// than to a crash on the game loop.
abstract class Haptics {
  /// Tap, star, colour switch. Frequent, so it must stay cheap and light.
  void light();

  /// Death. Once per run, so it is allowed to be felt.
  void heavy();

  /// Re-read the user's haptics toggle from settings.
  void applySettings({required bool enabled});
}

/// Does nothing. The default everywhere a real device is not involved, which is
/// what keeps the game constructible in a test with no plugin registrar.
class NullHaptics implements Haptics {
  const NullHaptics();

  @override
  void light() {}

  @override
  void heavy() {}

  @override
  void applySettings({required bool enabled}) {}
}

/// The real implementation, on `HapticFeedback`.
///
/// A platform that cannot vibrate throws on the first call; that is caught once
/// and the whole service switches itself off for the session rather than paying
/// for a failing channel round trip on every tap.
class PlatformHaptics implements Haptics {
  PlatformHaptics({bool enabled = true}) : _enabled = enabled;

  bool _enabled;
  bool _available = true;

  @override
  void light() => _fire(HapticFeedback.lightImpact);

  @override
  void heavy() => _fire(HapticFeedback.heavyImpact);

  @override
  void applySettings({required bool enabled}) => _enabled = enabled;

  void _fire(Future<void> Function() impact) {
    if (!_enabled || !_available) {
      return;
    }
    // Fire and forget: a tap must never wait on a platform channel.
    impact().catchError((Object _) {
      _available = false;
    });
  }
}
