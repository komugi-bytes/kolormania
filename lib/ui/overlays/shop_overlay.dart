import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../data/skins.dart';
import '../../game/color_switch_game.dart';
import '../../l10n/l10n.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// Screen 7: the skin shop.
///
/// One tap does the only sensible thing for the tile's state — buy an affordable
/// skin and equip it in the same gesture, equip an owned one, nothing at all for
/// one the player cannot afford. There is no confirmation step: the currency is
/// soft, the purchase is reversible by re-equipping, and a modal between a
/// player and the thing they just decided to buy is friction with no upside.
class ShopOverlay extends StatefulWidget {
  const ShopOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  State<ShopOverlay> createState() => _ShopOverlayState();
}

class _ShopOverlayState extends State<ShopOverlay> {
  ColorSwitchGame get _game => widget.game;

  Future<void> _select(Skin skin) async {
    final progress = _game.progress;
    if (!progress.ownedSkins.contains(skin.id)) {
      // spendStars is the authority on affordability: it returns false and
      // mutates nothing on an insufficient balance, so there is no window
      // between checking and spending.
      if (!await progress.spendStars(skin.price)) {
        return;
      }
      await progress.unlockSkin(skin.id);
    }
    await _game.equipSkin(skin);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final progress = _game.progress;
    final size = MediaQuery.sizeOf(context);
    final layout = AppResponsiveLayout.fromConstraints(
      BoxConstraints.tight(size),
    );
    final columns = switch (layout.windowClass) {
      AppWindowClass.compact => 3,
      AppWindowClass.medium => 5,
      AppWindowClass.expanded => 6,
    };
    return OverlayScrim(
      padding: layout.isCompact ? const EdgeInsets.all(16) : layout.pagePadding,
      alignment: Alignment.topCenter,
      child: OverlayPanel(
        maxWidth: layout.isCompact ? 420 : layout.contentMaxWidth,
        padding: EdgeInsets.all(layout.isCompact ? 18 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconActionButton(
                  icon: Icons.arrow_back_rounded,
                  semanticLabel: context.l10n.backToMenu,
                  onPressed: _game.toMenu,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(context.l10n.skins, style: AppType.title)),
                StarChip(count: progress.stars),
              ],
            ),
            const SizedBox(height: 16),
            // Explicitly bounded rather than `Flexible`. `OverlayPanel` lays
            // its child out as a non-flex column child, which means the child
            // is measured against an *unbounded* height — a shrink-wrapping
            // grid inside that takes its full intrinsic height and then
            // overflows the panel instead of scrolling.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: size.height * (layout.isCompact ? 0.6 : 0.72),
              ),
              child: GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: layout.isCompact ? 0.78 : 0.88,
                ),
                itemCount: skinCatalog.length,
                itemBuilder: (context, index) {
                  final skin = skinCatalog[index];
                  final owned = progress.ownedSkins.contains(skin.id);
                  return _SkinTile(
                    skin: skin,
                    variant: _game.variant,
                    owned: owned,
                    equipped: progress.equippedSkin == skin.id,
                    affordable: owned || progress.stars >= skin.price,
                    // Each tile gets its own gameplay colour so the grid reads
                    // as a set of balls, not a rainbow of unrelated things.
                    colorIndex: index % Palette.game.length,
                    onTap: () => _select(skin),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkinTile extends StatelessWidget {
  const _SkinTile({
    required this.skin,
    required this.variant,
    required this.owned,
    required this.equipped,
    required this.affordable,
    required this.colorIndex,
    required this.onTap,
  });

  final Skin skin;
  final GameVariant variant;
  final bool owned;
  final bool equipped;
  final bool affordable;
  final int colorIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border =
        equipped
            ? Palette.game[colorIndex]
            : Palette.textMuted.withValues(alpha: 0.18);

    return PressScale(
      // A locked, unaffordable tile is inert rather than silently failing: the
      // press-scale not firing is itself the feedback.
      onPressed: affordable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: Palette.bgBottom.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: equipped ? 2 : 1),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: SkinPreview(
                skin: skin,
                colorIndex: colorIndex,
                locked: !owned,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              localizedVariantSkinName(context.l10n, variant, skin.id),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppType.label.copyWith(
                color: owned ? Palette.text : Palette.textMuted,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            _TileFooter(
              skin: skin,
              owned: owned,
              equipped: equipped,
              affordable: affordable,
            ),
          ],
        ),
      ),
    );
  }
}

class _TileFooter extends StatelessWidget {
  const _TileFooter({
    required this.skin,
    required this.owned,
    required this.equipped,
    required this.affordable,
  });

  final Skin skin;
  final bool owned;
  final bool equipped;
  final bool affordable;

  @override
  Widget build(BuildContext context) {
    if (equipped) {
      return Text(
        context.l10n.equipped,
        style: AppType.label.copyWith(color: Palette.text, fontSize: 10),
      );
    }
    if (owned) {
      return Text(
        context.l10n.tapToWear,
        style: AppType.label.copyWith(fontSize: 10),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.star_rounded,
          size: 13,
          color: affordable ? Palette.game[2] : Palette.textMuted,
        ),
        const SizedBox(width: 3),
        Text(
          '${skin.price}',
          style: AppType.label.copyWith(
            fontSize: 11,
            color: affordable ? Palette.text : Palette.textMuted,
          ),
        ),
      ],
    );
  }
}
