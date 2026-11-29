import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'app_layout_tokens.dart';

/// Thẻ giao diện chuẩn Sổ Tay Y Tế:
/// - Bo góc thống nhất 16px
/// - Padding 16px - 20px theo hệ 8pt Grid
/// - Viền rõ nét 1.5px tương phản cao, loại bỏ đổ bóng mờ và gradient nhân tạo.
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
    this.showBorder = true,
    this.borderRadius = AppLayoutTokens.cardRadius,
    this.onTap,
    this.boxShadow,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    final decoration = BoxDecoration(
      color: backgroundColor,
      borderRadius: radius,
      border: showBorder
          ? Border.all(
              color: borderColor ?? AppColors.checkboxBorder,
              width: 1.5,
            )
          : null,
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
