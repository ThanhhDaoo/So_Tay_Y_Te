import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Nút nổi tạo nhanh đợt khám mới: cao 52px, bo góc 12px, không đổ bóng mờ.
class TimelineStickyFab extends StatelessWidget {
  final VoidCallback onPressed;

  const TimelineStickyFab({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: const Icon(
        Icons.add_circle_outline_rounded,
        size: 24,
        color: Colors.white,
      ),
      label: const Text(
        'Thêm đợt khám',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.4,
        ),
      ),
    );
  }
}
