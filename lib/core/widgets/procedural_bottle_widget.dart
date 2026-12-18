import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

class ProceduralBottleWidget extends StatelessWidget {
  const ProceduralBottleWidget({
    super.key,
    required this.accentHex,
    required this.concentration,
    this.width,
    this.height,
    this.showLabel = false,
    this.name,
    this.brand,
  });

  final String accentHex;
  final String concentration;
  final double? width;
  final double? height;
  final bool showLabel;
  final String? name;
  final String? brand;

  Color get _accent {
    final hex = accentHex.replaceFirst('#', '');
    if (hex.length == 6) {
      return Color(int.parse('FF$hex', radix: 16));
    }
    return AppColors.goldPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final w = width ?? 88.w;
    final h = height ?? 120.h;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: w,
          height: h,
          child: CustomPaint(
            painter: _BottlePainter(
              accent: _accent,
              concentration: concentration,
            ),
          ),
        ),
        if (showLabel && name != null) ...[
          SizedBox(height: 8.h),
          Text(
            name!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          if (brand != null)
            Text(
              brand!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label(fontSize: 11),
              textAlign: TextAlign.center,
            ),
        ],
      ],
    );
  }
}

class _BottlePainter extends CustomPainter {
  _BottlePainter({required this.accent, required this.concentration});

  final Color accent;
  final String concentration;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final capH = h * 0.16;
    final neckH = h * 0.06;
    final bodyTop = capH + neckH;
    final bodyH = h - bodyTop - h * 0.04;

    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, 0, w * 0.44, capH),
      Radius.circular(w * 0.04),
    );
    final capPaint = Paint()
      ..shader = LinearGradient(
        colors: [accent.withValues(alpha: 0.95), accent.withValues(alpha: 0.55)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(capRect.outerRect);
    canvas.drawRRect(capRect, capPaint);

    final capStroke = Paint()
      ..color = AppColors.platinum.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(capRect, capStroke);

    final neckRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.38, capH, w * 0.24, neckH),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(
      neckRect,
      Paint()..color = AppColors.surfaceElevated,
    );
    canvas.drawRRect(neckRect, capStroke);

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, bodyTop, w * 0.72, bodyH),
      Radius.circular(w * 0.12),
    );
    final bodyFill = Paint()
      ..shader = LinearGradient(
        colors: [
          accent.withValues(alpha: 0.22),
          AppColors.surface,
          accent.withValues(alpha: 0.12),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, bodyFill);

    final bodyOutline = Paint()
      ..color = accent.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRRect(bodyRect, bodyOutline);

    final highlight = Paint()
      ..color = AppColors.platinum.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(w * 0.24, bodyTop + bodyH * 0.08),
      Offset(w * 0.24, bodyTop + bodyH * 0.82),
      highlight,
    );

    final labelPainter = TextPainter(
      text: TextSpan(
        text: _shortConcentration(concentration),
        style: TextStyle(
          color: AppColors.background,
          fontSize: w * 0.11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: capRect.width);
    labelPainter.paint(
      canvas,
      Offset(
        capRect.left + (capRect.width - labelPainter.width) / 2,
        capRect.top + (capRect.height - labelPainter.height) / 2,
      ),
    );
  }

  String _shortConcentration(String value) {
    final upper = value.toUpperCase();
    if (upper.length <= 4) return upper;
    return upper.substring(0, 4);
  }

  @override
  bool shouldRepaint(covariant _BottlePainter oldDelegate) {
    return oldDelegate.accent != accent ||
        oldDelegate.concentration != concentration;
  }
}