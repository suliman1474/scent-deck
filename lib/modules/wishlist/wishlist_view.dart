import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/fragrance_resolver.dart';
import '../../core/widgets/procedural_bottle_widget.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/deck_repository.dart';
import '../deck/add_bottle_sheet.dart';

class WishlistView extends StatelessWidget {
  const WishlistView({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = Get.find<DeckRepository>();
    final catalog = Get.find<CatalogRepository>();

    return Obx(() {
      final items = deck.wishlist;

      return Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Wishlist', style: AppTextStyles.title(fontSize: 24)),
                      SizedBox(height: 6.h),
                      Text(
                        'Bottles you want to try or buy.',
                        style: AppTextStyles.body(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'Nothing on your wishlist yet.',
                      style: AppTextStyles.body(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 96.h),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final resolved = FragranceResolver.resolve(item, catalog);
                      if (resolved == null) return const SizedBox.shrink();

                      return Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14.r),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14.r),
                          onTap: () => Get.toNamed(
                            AppRoutes.bottleDetail,
                            arguments: item.id,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(12.w),
                            child: Row(
                              children: [
                                ProceduralBottleWidget(
                                  accentHex: resolved.accentHex,
                                  concentration: resolved.concentration,
                                  width: 56.w,
                                  height: 76.h,
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        resolved.name,
                                        style: AppTextStyles.body(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        resolved.brand,
                                        style: AppTextStyles.label(),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
          Positioned(
            right: 16.w,
            bottom: 16.h,
            child: FloatingActionButton(
              backgroundColor: AppColors.goldPrimary,
              foregroundColor: AppColors.background,
              onPressed: () => showAddBottleSheet(context, toWishlist: true),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      );
    });
  }
}