import 'package:get/get.dart';

import '../../modules/deck/bottle_detail_view.dart';
import '../../modules/home/home_binding.dart';
import '../../modules/home/home_view.dart';
import '../../modules/onboarding/paywall_view.dart';
import 'app_routes.dart';

abstract final class AppPages {
  static const initial = AppRoutes.home;

  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.bottleDetail,
      page: () => const BottleDetailView(),
    ),
    GetPage(
      name: AppRoutes.paywall,
      page: () => const PaywallView(),
    ),
  ];
}