import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_limits.dart';
import '../../core/services/subscription_service.dart';
import '../models/deck_item_model.dart';
import '../models/fragrance_model.dart';

enum DeckAddResult { added, capReached, duplicate }

class DeckRepository extends GetxService {
  static const String storageKey = 'scent_deck_items_v1';

  final RxList<DeckItemModel> items = <DeckItemModel>[].obs;
  final RxnString selectedFamily = RxnString();
  final Uuid _uuid = const Uuid();

  int get ownedCount => items.where((i) => !i.isWishlist).length;

  List<DeckItemModel> get owned =>
      items.where((i) => !i.isWishlist).toList(growable: false);

  List<DeckItemModel> get wishlist =>
      items.where((i) => i.isWishlist).toList(growable: false);

  DeckItemModel? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<DeckRepository> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      items.assignAll(
        decoded
            .map((e) => DeckItemModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    }
    return this;
  }

  bool canAddOwned({bool? isPro}) {
    final pro = isPro ?? Get.find<SubscriptionService>().isPro.value;
    if (pro) return true;
    return ownedCount < AppLimits.freeOwnedBottleCap;
  }

  bool _hasCatalogEntry(String fragranceId, {required bool wishlist}) {
    return items.any(
      (i) => i.fragranceId == fragranceId && i.isWishlist == wishlist,
    );
  }

  Future<DeckAddResult> addFromCatalog(
    FragranceModel fragrance, {
    bool toWishlist = false,
  }) async {
    if (_hasCatalogEntry(fragrance.id, wishlist: toWishlist)) {
      return DeckAddResult.duplicate;
    }
    if (!toWishlist && !canAddOwned()) {
      return DeckAddResult.capReached;
    }
    items.add(
      DeckItemModel(
        id: _uuid.v4(),
        fragranceId: fragrance.id,
        isWishlist: toWishlist,
        addedAt: DateTime.now(),
      ),
    );
    await _persist();
    return DeckAddResult.added;
  }

  Future<DeckAddResult> addCustom({
    required String name,
    required String brand,
    String concentration = 'EDP',
    String scentFamily = 'Woody',
    String accentHex = '#D4AF37',
    bool toWishlist = false,
  }) async {
    if (!toWishlist && !canAddOwned()) {
      return DeckAddResult.capReached;
    }
    items.add(
      DeckItemModel(
        id: _uuid.v4(),
        fragranceId: 'custom',
        customName: name,
        customBrand: brand,
        customConcentration: concentration,
        customScentFamily: scentFamily,
        customAccentHex: accentHex,
        isWishlist: toWishlist,
        addedAt: DateTime.now(),
      ),
    );
    await _persist();
    return DeckAddResult.added;
  }

  Future<void> update(DeckItemModel item) async {
    final index = items.indexWhere((i) => i.id == item.id);
    if (index < 0) return;
    items[index] = item;
    await _persist();
  }

  Future<void> remove(String id) async {
    items.removeWhere((i) => i.id == id);
    await _persist();
  }

  Future<void> incrementWear(String id) async {
    final item = byId(id);
    if (item == null) return;
    await update(item.copyWith(wearCount: item.wearCount + 1));
  }

  Future<void> incrementCompliment(String id) async {
    final item = byId(id);
    if (item == null) return;
    await update(item.copyWith(complimentCount: item.complimentCount + 1));
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(storageKey, encoded);
  }
}