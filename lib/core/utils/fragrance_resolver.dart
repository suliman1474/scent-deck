import '../../data/models/deck_item_model.dart';
import '../../data/models/scent_match.dart';
import '../../data/repositories/catalog_repository.dart';

class FragranceResolver {
  const FragranceResolver._();

  static ResolvedFragrance? resolve(
    DeckItemModel item,
    CatalogRepository catalog,
  ) {
    if (item.isCustom) {
      return ResolvedFragrance.fromCustom(item);
    }
    final fragrance = catalog.byId(item.fragranceId);
    if (fragrance == null) return null;
    return ResolvedFragrance.fromCatalog(item: item, fragrance: fragrance);
  }

  static List<ResolvedFragrance> resolveOwned(
    Iterable<DeckItemModel> owned,
    CatalogRepository catalog,
  ) {
    final resolved = <ResolvedFragrance>[];
    for (final item in owned) {
      final r = resolve(item, catalog);
      if (r != null) resolved.add(r);
    }
    return resolved;
  }
}