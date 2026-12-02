import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Hệ thống Typography cỡ lớn chuẩn Trợ năng (Accessibility) cho người lớn tuổi (45-70 tuổi):
/// - Cấp 1 (Số liệu / chỉ số sức khỏe): 28px - 32px, Bold (w700)
/// - Cấp 2 (Tiêu đề màn hình / thẻ): 20px - 24px, SemiBold (w600)
/// - Cấp 3 (Nội dung / nhãn mô tả): 16px - 18px, Regular/Medium (w400/w500), không nhỏ dưới 14px, không nét mảnh (w300)
/// - Màu chữ tối đậm tương phản cao, line-height 1.4 - 1.5.
class AppTypography {
  static const String fontFamily = 'TimesNewRoman';
  static const List<String> fontFamilyFallback = ['Times New Roman', 'serif'];
  static const List<FontFeature> tabularNums = [FontFeature.tabularFigures()];

  static const TextStyle vitalDisplay = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.3,
    fontFeatures: tabularNums,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle heading1 = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle headerTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle ctaLarge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: Colors.white,
  );

  static const TextStyle heading2 = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle heading3 = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle labelSemiBold = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.45,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle labelSmallSemiBold = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.iceTextNavy,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.iceTextSlate,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.primary,
  );
}
