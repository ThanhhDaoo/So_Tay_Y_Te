import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'app_layout_tokens.dart';

/// Thẻ giao diện Modern Healthcare UI (kiểu Apple Health):
/// - Không khung viền cứng trên Card thông thường (tách lớp bằng nền ấm #F6F6F4 + Card trắng #FFFFFF + bóng siêu mịn 5% blur 16px)
/// - Padding thoáng 20px, bo góc 16px
/// - Chỉ hiển thị viền khi truyền màu cảnh báo ngữ nghĩa riêng (VD: thẻ cấp cứu / dị ứng đỏ).
class CleanCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color backgroundColor;
  final Color? borderColor;
  final bool showBorder;
  final double borderRadius;
  final VoidCallback? onTap;
  final List<BoxShadow>? boxShadow;
  final Gradient? gradient;

  const CleanCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppLayoutTokens.cardPadding),
    this.margin,
    this.backgroundColor = AppColors.surfaceLight,
    this.borderColor,
    this.showBorder = false,
    this.borderRadius = AppLayoutTokens.cardRadius,
    this.onTap,
    this.boxShadow,
    this.gradient,
  });

  bool get _hasSemanticBorder {
    if (showBorder) return true;
    if (borderColor == null) return false;
    return borderColor != AppColors.checkboxBorder &&
        borderColor != AppColors.iceCardBorder &&
        borderColor != AppColors.divider &&
        borderColor != AppColors.secCardBorder &&
        borderColor != AppColors.reportBorderLight;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final effectiveShadow = boxShadow ?? AppColors.softCardShadow;

    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: radius,
      border: _hasSemanticBorder
          ? Border.all(
              color: borderColor ?? AppColors.primary,
              width: 1.5,
            )
          : null,
      boxShadow: effectiveShadow,
    );

    Widget content = Padding(
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: content,
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: margin,
      decoration: decoration,
      child: content,
    );
  }
}
