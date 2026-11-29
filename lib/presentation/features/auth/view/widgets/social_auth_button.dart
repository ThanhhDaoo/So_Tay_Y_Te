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
    this.fontSize = 16,
    this.letterSpacing = 0,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height < 52 ? 52.0 : height;
    final effectiveFontSize = fontSize < 16 ? 16.0 : fontSize;

    return SizedBox(
      width: double.infinity,
      height: effectiveHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceLight,
          foregroundColor: AppColors.iceTextNavy,
          side: const BorderSide(
            color: AppColors.checkboxBorder,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: iconWidth,
              height: iconHeight,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.iceTextNavy,
                  fontSize: effectiveFontSize,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
