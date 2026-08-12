import 'package:colorfun/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('supports the five requested languages', () {
    expect(
      AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
      unorderedEquals(['en', 'fr', 'es', 'pt', 'de']),
    );
  });

  test('every locale resolves representative UI and parameterized text', () {
    const expectedPlay = {
      'en': 'PLAY',
      'fr': 'JOUER',
      'es': 'JUGAR',
      'pt': 'JOGAR',
      'de': 'SPIELEN',
    };

    for (final entry in expectedPlay.entries) {
      final l10n = lookupAppLocalizations(Locale(entry.key));
      expect(l10n.play, entry.value);
      expect(l10n.settings, isNotEmpty);
      expect(l10n.tutorialMatchBody, isNotEmpty);
      expect(l10n.fruitTutorialMatchBody, isNotEmpty);
      expect(l10n.fruitTutorialSwitcherBody, isNotEmpty);
      expect(l10n.bestScore(42), contains('42'));
      expect(l10n.starsThisRun(7), contains('7'));
      expect(localizedSkinName(l10n, 'singularity'), isNotEmpty);
    }
  });
}
