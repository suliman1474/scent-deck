import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scent_deck/core/services/subscription_service.dart';
import 'package:scent_deck/core/services/weather_service.dart';
import 'package:scent_deck/data/repositories/catalog_repository.dart';
import 'package:scent_deck/data/repositories/deck_repository.dart';
import 'package:scent_deck/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Get.deleteAll(force: true);
    await Get.putAsync(() => SubscriptionService().init());
    await Get.putAsync(() => CatalogRepository().init());
    await Get.putAsync(() => DeckRepository().init());
    Get.put(WeatherService());
  });

  tearDown(() async {
    await Get.deleteAll(force: true);
  });

  testWidgets('shows ScentDeck home with tabs', (tester) async {
    await tester.pumpWidget(const ScentDeckApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('ScentDeck'), findsOneWidget);
    expect(find.text('My Deck'), findsWidgets);
    expect(find.text('Wear Today'), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
  });
}