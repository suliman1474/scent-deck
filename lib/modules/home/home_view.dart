import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/widgets/ad_banner_placeholder.dart';
import '../deck/deck_tab_view.dart';
import '../wear_today/wear_today_view.dart';
import '../wishlist/wishlist_view.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 4.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('ScentDeck', style: AppTextStyles.display(fontSize: 28)),
              ),
            ),
            const AdBannerPlaceholder(),
            Expanded(
              child: Obx(
                () => IndexedStack(
                  index: controller.tabIndex.value,
                  children: const [
                    DeckTabView(),
                    WearTodayView(),
                    WishlistView(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        return Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
            color: AppColors.background,
          ),
          child: BottomNavigationBar(
            currentIndex: controller.tabIndex.value,
            onTap: controller.switchTab,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_rounded),
                label: 'My Deck',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.wb_sunny_outlined),
                label: 'Wear Today',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border),
                label: 'Wishlist',
              ),
            ],
          ),
        );
      }),
    );
  }
}