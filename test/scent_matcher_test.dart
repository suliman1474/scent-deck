import 'package:flutter_test/flutter_test.dart';
import 'package:scent_deck/core/utils/scent_matcher.dart';
import 'package:scent_deck/data/models/deck_item_model.dart';
import 'package:scent_deck/data/models/scent_match.dart';

ResolvedFragrance _fragrance({
  required String id,
  required String family,
  int min = 10,
  int max = 28,
  List<String> occasions = const ['Casual'],
}) {
  final item = DeckItemModel(
    id: 'deck-$id',
    fragranceId: id,
    addedAt: DateTime(2024, 1, 1),
  );
  return ResolvedFragrance(
    item: item,
    name: id,
    brand: 'Test',
    concentration: 'EDP',
    scentFamily: family,
    accentHex: '#D4AF37',
    topNotes: const [],
    middleNotes: const [],
    baseNotes: const [],
    occasions: occasions,
    idealTempMinC: min,
    idealTempMaxC: max,
    projection: 3,
  );
}

void main() {
  test('ideal temperature scores 50 before occasion bonus', () {
    final owned = [
      _fragrance(id: 'a', family: 'Woody'),
    ];

    final results = ScentMatcher.topMatches(
      owned: owned,
      tempC: 20,
      humidityPercent: 40,
      occasion: 'Casual',
    );

    expect(results, hasLength(1));
    expect(results.first.score, 85);
    expect(results.first.reason, contains('Ideal temperature'));
    expect(results.first.reason, contains('Casual'));
  });

  test('humid heat boosts Fresh and penalizes Gourmand', () {
    final owned = [
      _fragrance(id: 'fresh', family: 'Fresh'),
      _fragrance(id: 'gourmand', family: 'Gourmand'),
    ];

    final results = ScentMatcher.topMatches(
      owned: owned,
      tempC: 28,
      humidityPercent: 80,
    );

    final fresh = results.firstWhere((r) => r.fragrance.scentFamily == 'Fresh');
    final gourmand =
        results.firstWhere((r) => r.fragrance.scentFamily == 'Gourmand');

    expect(fresh.score, greaterThan(gourmand.score));
    expect(fresh.reason, contains('Humid heat'));
    expect(gourmand.reason, contains('Heavy Gourmand'));
  });

  test('returns at most two matches sorted by score', () {
    final owned = [
      _fragrance(id: '1', family: 'Woody', min: 18, max: 22),
      _fragrance(id: '2', family: 'Fresh', min: 18, max: 22),
      _fragrance(id: '3', family: 'Amber', min: 18, max: 22),
    ];

    final results = ScentMatcher.topMatches(
      owned: owned,
      tempC: 20,
      humidityPercent: 50,
    );

    expect(results.length, lessThanOrEqualTo(2));
    expect(results[0].score, greaterThanOrEqualTo(results[1].score));
  });

  test('scores are clamped between 0 and 100', () {
    final owned = [
      _fragrance(id: 'cold', family: 'Woody', min: 30, max: 35),
    ];

    final results = ScentMatcher.topMatches(
      owned: owned,
      tempC: 0,
      humidityPercent: 50,
    );

    expect(results.first.score, greaterThanOrEqualTo(0));
    expect(results.first.score, lessThanOrEqualTo(100));
  });
}