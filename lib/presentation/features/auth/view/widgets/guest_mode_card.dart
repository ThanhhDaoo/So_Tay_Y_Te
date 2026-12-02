import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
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
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PastelIconBadge(
                svgAsset: 'assets/icons/ic_offline_bolt.svg',
                iconColor: AppColors.tealAccent,
                backgroundColor: AppColors.tonalTealBg,
                size: 42,
                iconSize: 20,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dùng Chế độ Khách (Offline)',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.iceTextNavy,
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Lưu cục bộ trên máy, không cần mạng.',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.iceTextSlate,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClinicalActionButton(
            label: 'Vào nhanh không cần tài khoản',
            icon: Icons.person_outline_rounded,
            isPrimary: false,
            backgroundColor: AppColors.tonalTealBg,
            foregroundColor: AppColors.tealAccent,
            onPressed: onContinueAsGuest,
          ),
        ],
      ),
    );
  }
}
