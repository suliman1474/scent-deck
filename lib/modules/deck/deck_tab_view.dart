import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_limits.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/routes/app_routes.dart';
import '../../core/services/subscription_service.dart';
import '../../core/utils/fragrance_resolver.dart';
import '../../core/widgets/gold_cta_button.dart';
import '../../core/widgets/procedural_bottle_widget.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/deck_repository.dart';
import '../home/home_controller.dart';
import 'add_bottle_sheet.dart';

class DeckTabView extends StatelessWidget {
  const DeckTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final deck = Get.find<DeckRepository>();
    final catalog = Get.find<CatalogRepository>();
    final subscription = Get.find<SubscriptionService>();
    final home = Get.find<HomeController>();

    return Obx(() {
      final selectedFamily = deck.selectedFamily.value;
      final owned = deck.owned;
      final families = ['All', ...catalog.families];

      final filtered = selectedFamily == null || selectedFamily == 'All'
          ? owned
          : owned.where((item) {
              final resolved = FragranceResolver.resolve(item, catalog);
              return resolved?.scentFamily == selectedFamily;
            }).toList();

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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'My Deck',
                              style: AppTextStyles.title(fontSize: 24),
                            ),
                          ),
                          Obx(() {
                            final pro = subscription.isPro.value;
                            final cap = pro
                                ? '∞'
                                : '${deck.ownedCount}/${AppLimits.freeOwnedBottleCap}';
                            return Text(cap, style: AppTextStyles.label());
                          }),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      GoldCtaButton(
                        label: 'Find what suits you',
                        icon: Icons.auto_awesome,
                        onPressed: () {
                          if (subscription.isPro.value) {
                            home.switchTab(1);
                          } else {
                            Get.toNamed(AppRoutes.paywall);
                          }
                        },
                      ),
                      SizedBox(height: 14.h),
                      SizedBox(
                        height: 36.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: families.length,
                          separatorBuilder: (_, _) => SizedBox(width: 8.w),
                          itemBuilder: (context, index) {
                            final family = families[index];
                            final active = (selectedFamily ?? 'All') == family;
                            return FilterChip(
                              label: Text(family),
                              selected: active,
                              onSelected: (_) {
                                deck.selectedFamily.value =
                                    family == 'All' ? null : family;
                              },
                              selectedColor:
                                  AppColors.goldPrimary.withValues(alpha: 0.25),
                              checkmarkColor: AppColors.goldPrimary,
                              labelStyle: AppTextStyles.label(
                                fontSize: 12,
                                color: active
                                    ? AppColors.goldPrimary
                                    : AppColors.textSecondary,
                              ),
                              side: BorderSide(
                                color: active
                                    ? AppColors.goldPrimary
                                    : AppColors.border,
                              ),
                              backgroundColor: AppColors.surfaceElevated,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Text(
                        'No bottles yet. Tap + to add from the catalog or create a custom bottle.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(color: AppColors.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 96.h),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16.h,
                      crossAxisSpacing: 12.w,
                      childAspectRatio: 0.72,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filtered[index];
                        final resolved =
                            FragranceResolver.resolve(item, catalog);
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
                              child: Column(
                                children: [
                                  Expanded(
                                    child: ProceduralBottleWidget(
                                      accentHex: resolved.accentHex,
                                      concentration: resolved.concentration,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    resolved.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.body(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    resolved.brand,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.label(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: filtered.length,
                    ),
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
              onPressed: () => showAddBottleSheet(context, toWishlist: false),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      );
    });
  }
}