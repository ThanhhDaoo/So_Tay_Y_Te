import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class AuthAmbientBackground extends StatelessWidget {
  const AuthAmbientBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(color: AppColors.iceBackground);
  }
}
