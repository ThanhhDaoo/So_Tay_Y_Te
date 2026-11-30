import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class GuestModeCard extends StatelessWidget {
  final VoidCallback onContinueAsGuest;

  const GuestModeCard({
    super.key,
    required this.onContinueAsGuest,
  });

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      backgroundColor: AppColors.surfaceLight,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PastelIconBadge(
                svgAsset: 'assets/icons/ic_offline_bolt.svg',
                iconColor: AppColors.primary,
                backgroundColor: AppColors.iceAccentCream,
                size: 46,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dùng Chế độ Khách (Offline)',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Lưu cục bộ trên máy, không cần kết nối mạng.',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.iceTextSlate,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: onContinueAsGuest,
              icon: const Icon(
                Icons.person_outline_rounded,
                size: 22,
                color: AppColors.primary,
              ),
              label: const Text(
                'Vào nhanh không cần tài khoản',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
