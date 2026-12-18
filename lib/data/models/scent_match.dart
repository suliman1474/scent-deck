import 'deck_item_model.dart';
import 'fragrance_model.dart';

class ResolvedFragrance {
  const ResolvedFragrance({
    required this.item,
    required this.name,
    required this.brand,
    required this.concentration,
    required this.scentFamily,
    required this.accentHex,
    required this.topNotes,
    required this.middleNotes,
    required this.baseNotes,
    required this.occasions,
    required this.idealTempMinC,
    required this.idealTempMaxC,
    required this.projection,
  });

  final DeckItemModel item;
  final String name;
  final String brand;
  final String concentration;
  final String scentFamily;
  final String accentHex;
  final List<String> topNotes;
  final List<String> middleNotes;
  final List<String> baseNotes;
  final List<String> occasions;
  final int idealTempMinC;
  final int idealTempMaxC;
  final int projection;

  factory ResolvedFragrance.fromCatalog({
    required DeckItemModel item,
    required FragranceModel fragrance,
  }) {
    return ResolvedFragrance(
      item: item,
      name: fragrance.name,
      brand: fragrance.brand,
      concentration: fragrance.concentration,
      scentFamily: fragrance.scentFamily,
      accentHex: fragrance.accentHex,
      topNotes: fragrance.topNotes,
      middleNotes: fragrance.middleNotes,
      baseNotes: fragrance.baseNotes,
      occasions: fragrance.occasions,
      idealTempMinC: fragrance.idealTempMinC,
      idealTempMaxC: fragrance.idealTempMaxC,
      projection: fragrance.projection,
    );
  }

  factory ResolvedFragrance.fromCustom(DeckItemModel item) {
    return ResolvedFragrance(
      item: item,
      name: item.customName ?? 'Custom bottle',
      brand: item.customBrand ?? 'Custom',
      concentration: item.customConcentration ?? 'EDP',
      scentFamily: item.customScentFamily ?? 'Woody',
      accentHex: item.customAccentHex ?? '#D4AF37',
      topNotes: item.customTopNotes,
      middleNotes: item.customMiddleNotes,
      baseNotes: item.customBaseNotes,
      occasions: item.customOccasions.isEmpty
          ? const ['Casual']
          : item.customOccasions,
      idealTempMinC: item.customIdealTempMinC ?? 8,
      idealTempMaxC: item.customIdealTempMaxC ?? 26,
      projection: 3,
    );
  }
}

class ScentMatchResult {
  const ScentMatchResult({
    required this.fragrance,
    required this.score,
    required this.reason,
  });

  final ResolvedFragrance fragrance;
  final int score;
  final String reason;
}
