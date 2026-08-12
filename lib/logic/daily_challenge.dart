/// A reproducible challenge shared by every player for one local calendar day.
class DailyChallenge {
  const DailyChallenge({
    required this.id,
    required this.seed,
    required this.targetScore,
    required this.targetHarvest,
    required this.targetPrecision,
    required this.targetRushClears,
    required this.targetShields,
    required this.targetCrowns,
    required this.targetOrbits,
  });

  final String id;
  final int seed;
  final int targetScore;
  final int targetHarvest;
  final int targetPrecision;
  final int targetRushClears;
  final int targetShields;
  final int targetCrowns;
  final int targetOrbits;

  factory DailyChallenge.forDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final id =
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';

    // FNV-1a is stable across platforms and Dart versions, unlike String.hashCode.
    var hash = 0x811c9dc5;
    for (final unit in id.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }

    return DailyChallenge(
      id: id,
      seed: hash,
      targetScore: 20 + hash % 11,
      targetHarvest: 10 + hash % 7,
      targetPrecision: 6 + hash % 5,
      targetRushClears: 5 + hash % 5,
      targetShields: 2 + hash % 3,
      targetCrowns: 2 + (hash ~/ 7) % 3,
      targetOrbits: 2 + (hash ~/ 11) % 3,
    );
  }

  factory DailyChallenge.today([DateTime? now]) =>
      DailyChallenge.forDate(now ?? DateTime.now());
}
