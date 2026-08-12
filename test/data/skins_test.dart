import 'package:colorfun/data/skins.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('skin catalog', () {
    test('leads with the default skin, which is free', () {
      expect(skinCatalog.first, same(defaultSkin));
      expect(defaultSkin.price, 0);
    });

    test('ids are unique', () {
      final Set<String> ids = skinCatalog.map((Skin s) => s.id).toSet();
      expect(ids.length, skinCatalog.length);
    });

    test('every purchasable skin costs something', () {
      final Iterable<Skin> paid = skinCatalog.skip(1);
      expect(paid, isNotEmpty);
      expect(paid.every((Skin s) => s.price > 0), isTrue);
    });

    test('prices are strictly ascending so the shop can render in order', () {
      for (int i = 1; i < skinCatalog.length; i++) {
        expect(
          skinCatalog[i].price,
          greaterThan(skinCatalog[i - 1].price),
          reason:
              '${skinCatalog[i].id} is not more expensive than '
              '${skinCatalog[i - 1].id}',
        );
      }
    });

    test('every style is represented', () {
      final Set<SkinStyle> styles =
          skinCatalog.map((Skin s) => s.style).toSet();
      expect(styles, SkinStyle.values.toSet());
    });

    test('intensity stays in a range the renderer can handle', () {
      expect(
        skinCatalog.every((Skin s) => s.intensity > 0 && s.intensity <= 2.0),
        isTrue,
      );
    });

    // Economy guard: one star per obstacle gap and an early run of 10-25 means
    // ~20 stars a run. If either end of the curve drifts out of these bounds
    // the shop stops being a reward and starts being a wall.
    test('the first purchase lands within about three runs', () {
      expect(skinCatalog[1].price, inInclusiveRange(30, 60));
    });

    test('the top skin stays a multi-session goal', () {
      expect(skinCatalog.last.price, greaterThanOrEqualTo(800));
    });

    test('the catalog is around ten entries', () {
      expect(skinCatalog.length, inInclusiveRange(8, 12));
    });
  });

  group('skinById', () {
    test('resolves every catalog id to its own entry', () {
      for (final Skin skin in skinCatalog) {
        expect(skinById(skin.id), same(skin));
      }
    });

    test('falls back to the default for an id the catalog dropped', () {
      expect(skinById('legacy_neon'), same(defaultSkin));
      expect(skinById(''), same(defaultSkin));
    });

    test('isKnownSkin distinguishes stale ids', () {
      expect(isKnownSkin(defaultSkin.id), isTrue);
      expect(isKnownSkin('legacy_neon'), isFalse);
    });
  });
}
