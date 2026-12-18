import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/services/subscription_service.dart';
import '../../core/widgets/gold_cta_button.dart';

class PaywallView extends StatelessWidget {
  const PaywallView({super.key});

  @override
  Widget build(BuildContext context) {
    final subscription = Get.find<SubscriptionService>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Get.back(),
        ),
        title: const Text('ScentDeck Pro'),
      ),
      body: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Go Pro',
              style: AppTextStyles.display(fontSize: 36),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Unlimited bottles, full Wear Today guidance, and no ads.',
              style: AppTextStyles.body(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            _FeatureRow(text: 'Unlimited owned bottles (free cap: 10)'),
            _FeatureRow(text: '"Find what suits you" smart routing'),
            _FeatureRow(text: 'Ad-free experience'),
            const Spacer(),
            Obx(() {
              final pro = subscription.isPro.value;
              if (pro) {
                return GoldCtaButton(
                  label: 'You are Pro',
                  onPressed: () => Get.back(),
                );
              }
              return Column(
                children: [
                  GoldCtaButton(
                    label: 'Unlock Pro (debug)',
                    onPressed: () async {
                      await subscription.setPro(true);
                      Get.back();
                      Get.snackbar('Pro enabled', 'Debug unlock applied');
                    },
                  ),
                  SizedBox(height: 12.h),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Maybe later',
                      style: AppTextStyles.body(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppColors.goldPrimary, size: 20.sp),
          SizedBox(width: 10.w),
          Expanded(child: Text(text, style: AppTextStyles.body())),
        ],
      ),
    );
  }
}