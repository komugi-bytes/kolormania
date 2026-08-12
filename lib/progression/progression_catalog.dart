import '../app/game_variant.dart';
import 'content/core_flavor_content.dart';
import 'content/extended_flavor_content.dart';
import 'progression_content.dart';

final Map<GameVariant, FlavorProgressionContent> flavorProgressionCatalog = {
  ...coreFlavorProgressionContent,
  ...extendedFlavorProgressionContents,
};

FlavorProgressionContent progressionContentFor(GameVariant variant) =>
    flavorProgressionCatalog[variant]!;
