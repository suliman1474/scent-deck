import '../../data/models/scent_match.dart';

class ScentMatcher {
  const ScentMatcher._();

  static const Set<String> _humidHeatBoostFamilies = {'Fresh', 'Aromatic'};
  static const Set<String> _humidHeatPenaltyFamilies = {
    'Gourmand',
    'Oud',
    'Amber',
  };

  static List<ScentMatchResult> topMatches({
    required List<ResolvedFragrance> owned,
    required double tempC,
    required int humidityPercent,
    String? occasion,
  }) {
    final scored = <ScentMatchResult>[];

    for (final fragrance in owned) {
      var score = 0.0;
      final parts = <String>[];

      if (tempC >= fragrance.idealTempMinC && tempC <= fragrance.idealTempMaxC) {
        score += 50;
        parts.add('Ideal temperature');
      } else {
        final diff = tempC < fragrance.idealTempMinC
            ? fragrance.idealTempMinC - tempC
            : tempC - fragrance.idealTempMaxC;
        score -= 4 * diff;
        parts.add('Temperature ${tempC.round()}°C outside ideal range');
      }

      final trimmedOccasion = occasion?.trim();
      if (trimmedOccasion != null &&
          trimmedOccasion.isNotEmpty &&
          fragrance.occasions.contains(trimmedOccasion)) {
        score += 35;
        parts.add('Matches $trimmedOccasion');
      }

      if (tempC >= 25 && humidityPercent >= 70) {
        final family = fragrance.scentFamily;
        if (_humidHeatBoostFamilies.contains(family)) {
          score += 15;
          parts.add('Humid heat suits $family');
        } else if (_humidHeatPenaltyFamilies.contains(family)) {
          score -= 20;
          parts.add('Heavy $family in humid heat');
        }
      }

      final clamped = score.clamp(0, 100).round();
      scored.add(
        ScentMatchResult(
          fragrance: fragrance,
          score: clamped,
          reason: parts.isEmpty ? 'General fit' : parts.join(' · '),
        ),
      );
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    if (scored.length <= 2) return scored;
    return scored.sublist(0, 2);
  }
}