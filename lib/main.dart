import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'core/routes/app_pages.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/deck_repository.dart';
import 'core/services/subscription_service.dart';
import 'core/services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync(() => SubscriptionService().init());
  await Get.putAsync(() => CatalogRepository().init());
  await Get.putAsync(() => DeckRepository().init());
  Get.put(WeatherService());

  runApp(const ScentDeckApp());
}

class ScentDeckApp extends StatelessWidget {
  const ScentDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'ScentDeck',
          theme: AppTheme.dark,
          initialRoute: AppPages.initial,
          getPages: AppPages.routes,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}