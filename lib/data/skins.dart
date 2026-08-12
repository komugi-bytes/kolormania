/// Ball skin catalog.
///
/// Skins are drawn on `Canvas`, never loaded from images — a skin is a small
/// bag of parameters the player component reads.
enum SkinStyle {
  /// Ball is simply the current gameplay color.
  plain,

  /// Radial glow halo in the current gameplay color.
  glow,

  /// Fading particle trail behind the ball.
  trail,

  /// Rotating two-tone ring around the ball.
  orbit,
}

class Skin {
  const Skin({
    required this.id,
    required this.name,
    required this.price,
    required this.style,
    this.intensity = 1.0,
  });

  /// Stable identifier — persisted in [ProgressRepository]. Never rename.
  final String id;
  final String name;

  /// Cost in stars. 0 for the default skin, which is owned from first launch.
  final int price;

  final SkinStyle style;

  /// Style-specific strength (glow radius multiplier, trail length, …).
  final double intensity;
}

/// Owned and equipped from first launch; must always exist in the catalog.
const Skin defaultSkin = Skin(
  id: 'classic',
  name: 'Classic',
  price: 0,
  style: SkinStyle.plain,
);

/// Every skin the shop can sell, cheapest first.
///
/// Prices are tuned against the earn rate of one star per obstacle gap: an
/// early run scores 10–25, so [_eclipse] lands after 2–3 runs (the shop has to
/// pay out early or it never gets opened again), while [_singularity] is a
/// multi-session goal even once the player is clearing 40+ per run. The curve
/// is roughly ×1.4 per step so every purchase feels like the next tier rather
/// than a grind extension.
const List<Skin> skinCatalog = <Skin>[
  defaultSkin,
  _eclipse,
  _ember,
  _comet,
  _halo,
  _satellite,
  _vapor,
  _pulse,
  _quasar,
  _singularity,
];

const Skin _eclipse = Skin(
  id: 'eclipse',
  name: 'Eclipse',
  price: 40,
  style: SkinStyle.plain,
  intensity: 0.55,
);

const Skin _ember = Skin(
  id: 'ember',
  name: 'Ember',
  price: 90,
  style: SkinStyle.glow,
  intensity: 0.8,
);

const Skin _comet = Skin(
  id: 'comet',
  name: 'Comet',
  price: 150,
  style: SkinStyle.trail,
  intensity: 0.8,
);

const Skin _halo = Skin(
  id: 'halo',
  name: 'Halo',
  price: 240,
  style: SkinStyle.glow,
  intensity: 1.2,
);

const Skin _satellite = Skin(
  id: 'satellite',
  name: 'Satellite',
  price: 340,
  style: SkinStyle.orbit,
  intensity: 0.8,
);

const Skin _vapor = Skin(
  id: 'vapor',
  name: 'Vapor',
  price: 460,
  style: SkinStyle.trail,
  intensity: 1.3,
);

const Skin _pulse = Skin(
  id: 'pulse',
  name: 'Pulse',
  price: 600,
  style: SkinStyle.glow,
  intensity: 1.7,
);

const Skin _quasar = Skin(
  id: 'quasar',
  name: 'Quasar',
  price: 800,
  style: SkinStyle.orbit,
  intensity: 1.5,
);

const Skin _singularity = Skin(
  id: 'singularity',
  name: 'Singularity',
  price: 1100,
  style: SkinStyle.trail,
  intensity: 2.0,
);

final Map<String, Skin> _catalogById = <String, Skin>{
  for (final Skin skin in skinCatalog) skin.id: skin,
};

/// Resolves a persisted skin id, falling back to [defaultSkin] for anything the
/// catalog no longer contains. A save written by an older build must never be
/// able to crash the player component, so this never returns null and never
/// throws.
Skin skinById(String id) => _catalogById[id] ?? defaultSkin;

/// Whether [id] names a skin that still exists — for the shop to hide stale
/// entries without having to compare against [defaultSkin] itself.
bool isKnownSkin(String id) => _catalogById.containsKey(id);
