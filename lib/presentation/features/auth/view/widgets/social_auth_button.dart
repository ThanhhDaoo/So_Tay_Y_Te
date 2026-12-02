import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';

class SocialAuthButton extends StatelessWidget {
  final String text;
  final String iconAsset;
  final double iconWidth;
  final double iconHeight;
  final Color backgroundColor;
  final Color textColor;
  final double height;
  final double fontSize;
  final double letterSpacing;
  final VoidCallback onPressed;

  const SocialAuthButton({
    super.key,
    required this.text,
    required this.iconAsset,
    this.iconWidth = 20,
    this.iconHeight = 20,
    this.backgroundColor = AppColors.surfaceLight,
    this.textColor = AppColors.iceTextNavy,
    this.height = 52,
    this.fontSize = 15.5,
    this.letterSpacing = 0,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height < 52 ? 52.0 : height;

    return Container(
      width: double.infinity,
      height: effectiveHeight,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  iconAsset,
                  width: iconWidth,
                  height: iconHeight,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
