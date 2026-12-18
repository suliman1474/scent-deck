import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/weather_service.dart';
import '../../data/models/scent_match.dart';
import '../../core/utils/fragrance_resolver.dart';
import '../../core/utils/scent_matcher.dart';
import '../../core/widgets/gold_cta_button.dart';
import '../../core/widgets/procedural_bottle_widget.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/deck_repository.dart';

class WearTodayView extends StatefulWidget {
  const WearTodayView({super.key});

  @override
  State<WearTodayView> createState() => _WearTodayViewState();
}

class _WearTodayViewState extends State<WearTodayView> {
  static const occasions = [
    'Casual',
    'Office',
    'Date',
    'NightOut',
    'Formal',
    'Gym',
  ];

  String? _selectedOccasion;

  @override
  void initState() {
    super.initState();
    Get.find<WeatherService>().refreshFromLocation();
  }

  @override
  Widget build(BuildContext context) {
    final weather = Get.find<WeatherService>();
    final deck = Get.find<DeckRepository>();
    final catalog = Get.find<CatalogRepository>();
    return Obx(() {
      final snap = weather.snapshot.value;
      final ownedResolved = FragranceResolver.resolveOwned(deck.owned, catalog);
      final picks = ScentMatcher.topMatches(
        owned: ownedResolved,
        tempC: snap.tempC,
        humidityPercent: snap.humidityPercent,
        occasion: _selectedOccasion,
      );

      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wear Today', style: AppTextStyles.title(fontSize: 24)),
            SizedBox(height: 16.h),
            _WeatherCard(
              snap: snap,
              isLoading: weather.isLoading.value,
              onRefresh: weather.refreshFromLocation,
              onManual: () => _showManualWeather(weather),
            ),
            SizedBox(height: 20.h),
            Text('Occasion', style: AppTextStyles.body(fontWeight: FontWeight.w600)),
            SizedBox(height: 10.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: occasions.map((o) {
                final selected = _selectedOccasion == o;
                return ChoiceChip(
                  label: Text(o),
                  selected: selected,
                  onSelected: (_) => setState(() {
                    _selectedOccasion = selected ? null : o;
                  }),
                  selectedColor: AppColors.goldPrimary.withValues(alpha: 0.25),
                  labelStyle: AppTextStyles.label(
                    color: selected ? AppColors.goldPrimary : AppColors.textSecondary,
                  ),
                  side: BorderSide(
                    color: selected ? AppColors.goldPrimary : AppColors.border,
                  ),
                  backgroundColor: AppColors.surfaceElevated,
                );
              }).toList(),
            ),
            SizedBox(height: 24.h),
            if (ownedResolved.isEmpty)
              Text(
                'Add owned bottles to see picks.',
                style: AppTextStyles.body(color: AppColors.textSecondary),
              )
            else ...[
              Text('Top picks', style: AppTextStyles.title(fontSize: 20)),
              SizedBox(height: 12.h),
              ...picks.map((match) => _PickCard(match: match)),
            ],
          ],
        ),
      );
    });
  }

  Future<void> _showManualWeather(WeatherService weather) async {
    final tempController = TextEditingController(
      text: weather.snapshot.value.tempC.round().toString(),
    );
    final humidityController = TextEditingController(
      text: weather.snapshot.value.humidityPercent.toString(),
    );

    await Get.bottomSheet(
      Container(
        color: AppColors.surface,
        padding: EdgeInsets.fromLTRB(
          16.w,
          16.h,
          16.w,
          16.h + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Manual weather', style: AppTextStyles.title(fontSize: 20)),
            SizedBox(height: 12.h),
            TextField(
              controller: tempController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Temperature (°C)',
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: humidityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Humidity (%)',
              ),
            ),
            SizedBox(height: 16.h),
            GoldCtaButton(
              label: 'Apply',
              onPressed: () {
                final temp = double.tryParse(tempController.text.trim());
                final humidity = int.tryParse(humidityController.text.trim());
                if (temp == null || humidity == null) return;
                weather.setManual(tempC: temp, humidityPercent: humidity);
                Get.back();
              },
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );

    tempController.dispose();
    humidityController.dispose();
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({
    required this.snap,
    required this.isLoading,
    required this.onRefresh,
    required this.onManual,
  });

  final WeatherSnapshot snap;
  final bool isLoading;
  final VoidCallback onRefresh;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.thermostat, color: AppColors.goldPrimary, size: 22.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  snap.locationLabel ?? 'Weather',
                  style: AppTextStyles.body(fontWeight: FontWeight.w600),
                ),
              ),
              if (isLoading)
                SizedBox(
                  width: 18.w,
                  height: 18.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.goldPrimary),
                  onPressed: onRefresh,
                ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            '${snap.tempC.round()}°C · ${snap.humidityPercent}% humidity',
            style: AppTextStyles.display(fontSize: 26),
          ),
          if (snap.isManual)
            Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Text('Manual entry', style: AppTextStyles.label(fontSize: 11)),
            ),
          SizedBox(height: 12.h),
          GoldCtaButton(
            label: 'Enter weather manually',
            expanded: false,
            onPressed: onManual,
          ),
        ],
      ),
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({required this.match});

  final ScentMatchResult match;

  @override
  Widget build(BuildContext context) {
    final fragrance = match.fragrance;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ProceduralBottleWidget(
            accentHex: fragrance.accentHex,
            concentration: fragrance.concentration,
            width: 64.w,
            height: 88.h,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fragrance.name,
                  style: AppTextStyles.body(fontWeight: FontWeight.w700),
                ),
                Text(fragrance.brand, style: AppTextStyles.label()),
                SizedBox(height: 6.h),
                Text(
                  '${match.score}% · ${match.reason}',
                  style: AppTextStyles.label(
                    fontSize: 11,
                    color: AppColors.goldPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}