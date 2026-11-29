import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class AuthDivider extends StatelessWidget {
  final String text;
  final bool uppercase;
  final Color textColor;

  const AuthDivider({
    super.key,
    required this.text,
    this.uppercase = false,
    this.textColor = AppColors.iceTextSlate,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(
            color: AppColors.checkboxBorder,
            thickness: 1.5,
            height: 1.5,
          ),
        ),
        Flexible(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              uppercase ? text.toUpperCase() : text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
                height: 1.4,
              ),
            ),
          ),
        ),
        const Expanded(
          child: Divider(
            color: AppColors.checkboxBorder,
            thickness: 1.5,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
