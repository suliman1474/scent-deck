import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../models/fragrance_model.dart';

class CatalogRepository extends GetxService {
  final RxList<FragranceModel> fragrances = <FragranceModel>[].obs;
  final RxBool isLoaded = false.obs;

  Future<CatalogRepository> init() async {
    final raw = await rootBundle.loadString('assets/data/fragrances.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['fragrances'] as List<dynamic>)
        .map((e) => FragranceModel.fromJson(e as Map<String, dynamic>))
        .toList();
    fragrances.assignAll(list);
    isLoaded.value = true;
    return this;
  }

  List<FragranceModel> get all => fragrances;

  FragranceModel? byId(String id) {
    for (final f in fragrances) {
      if (f.id == id) return f;
    }
    return null;
  }

  List<String> get families {
    final set = <String>{};
    for (final f in fragrances) {
      set.add(f.scentFamily);
    }
    final sorted = set.toList()..sort();
    return sorted;
  }

  List<FragranceModel> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<FragranceModel>.from(fragrances);
    return fragrances.where((f) {
      return f.name.toLowerCase().contains(q) ||
          f.brand.toLowerCase().contains(q) ||
          f.scentFamily.toLowerCase().contains(q);
    }).toList();
  }
}