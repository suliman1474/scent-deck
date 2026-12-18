import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle display({
    double fontSize = 32,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
      height: 1.15,
    );
  }

  static TextStyle title({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
      height: 1.2,
    );
  }

  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
      height: 1.35,
    );
  }

  static TextStyle label({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.textSecondary,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize.sp,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0.3,
      height: 1.3,
    );
  }
}
