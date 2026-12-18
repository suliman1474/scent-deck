import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/gold_cta_button.dart';
import '../../data/models/fragrance_model.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/deck_repository.dart';

Future<void> showAddBottleSheet(
  BuildContext context, {
  required bool toWishlist,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (ctx) => _AddBottleSheet(toWishlist: toWishlist),
  );
}

class _AddBottleSheet extends StatefulWidget {
  const _AddBottleSheet({required this.toWishlist});

  final bool toWishlist;

  @override
  State<_AddBottleSheet> createState() => _AddBottleSheetState();
}

class _AddBottleSheetState extends State<_AddBottleSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _searchController = TextEditingController();
  final _customName = TextEditingController();
  final _customBrand = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    _customName.dispose();
    _customBrand.dispose();
    super.dispose();
  }

  Future<void> _handleAddCatalog(FragranceModel fragrance) async {
    final deck = Get.find<DeckRepository>();
    final result = await deck.addFromCatalog(
      fragrance,
      toWishlist: widget.toWishlist,
    );
    if (!mounted) return;
    switch (result) {
      case DeckAddResult.added:
        Navigator.of(context).pop();
        Get.snackbar(
          'Added',
          fragrance.name,
          snackPosition: SnackPosition.BOTTOM,
        );
      case DeckAddResult.duplicate:
        Get.snackbar(
          'Already in deck',
          fragrance.name,
          snackPosition: SnackPosition.BOTTOM,
        );
      case DeckAddResult.capReached:
        Navigator.of(context).pop();
        Get.toNamed(AppRoutes.paywall);
    }
  }

  Future<void> _handleAddCustom() async {
    final name = _customName.text.trim();
    final brand = _customBrand.text.trim();
    if (name.isEmpty || brand.isEmpty) {
      Get.snackbar('Missing info', 'Enter a name and brand.');
      return;
    }
    final deck = Get.find<DeckRepository>();
    final result = await deck.addCustom(
      name: name,
      brand: brand,
      toWishlist: widget.toWishlist,
    );
    if (!mounted) return;
    if (result == DeckAddResult.capReached) {
      Navigator.of(context).pop();
      Get.toNamed(AppRoutes.paywall);
      return;
    }
    Navigator.of(context).pop();
    Get.snackbar('Added', name, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = Get.find<CatalogRepository>();
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 12.h),
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Text(
                widget.toWishlist ? 'Add to wishlist' : 'Add bottle',
                style: AppTextStyles.title(fontSize: 22),
              ),
            ),
            TabBar(
              controller: _tabs,
              indicatorColor: AppColors.goldPrimary,
              labelColor: AppColors.goldPrimary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: const [
                Tab(text: 'Search catalog'),
                Tab(text: 'Custom'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _CatalogTab(
                    searchController: _searchController,
                    results: catalog.search(_searchController.text),
                    onAdd: _handleAddCatalog,
                  ),
                  _CustomTab(
                    nameController: _customName,
                    brandController: _customBrand,
                    onAdd: _handleAddCustom,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogTab extends StatelessWidget {
  const _CatalogTab({
    required this.searchController,
    required this.results,
    required this.onAdd,
  });

  final TextEditingController searchController;
  final List<FragranceModel> results;
  final Future<void> Function(FragranceModel) onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(16.w),
          child: TextField(
            controller: searchController,
            decoration: const InputDecoration(
              hintText: 'Search name or brand',
              prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: results.length,
            separatorBuilder: (_, _) => Divider(color: AppColors.border, height: 1),
            itemBuilder: (context, index) {
              final f = results[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(f.name, style: AppTextStyles.body(fontWeight: FontWeight.w600)),
                subtitle: Text('${f.brand} · ${f.scentFamily}', style: AppTextStyles.label()),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AppColors.goldPrimary),
                  onPressed: () => onAdd(f),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CustomTab extends StatelessWidget {
  const _CustomTab({
    required this.nameController,
    required this.brandController,
    required this.onAdd,
  });

  final TextEditingController nameController;
  final TextEditingController brandController;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'Fragrance name'),
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: brandController,
            decoration: const InputDecoration(hintText: 'Brand'),
          ),
          SizedBox(height: 24.h),
          GoldCtaButton(label: 'Save custom bottle', onPressed: onAdd),
        ],
      ),
    );
  }
}