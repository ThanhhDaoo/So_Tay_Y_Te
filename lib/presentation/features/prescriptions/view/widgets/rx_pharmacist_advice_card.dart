import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/clean_card.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối ghi chú lời dặn dược sĩ: nền trắng sạch, bo góc 16px, đổ bóng siêu mịn, chữ >= 16px.
class RxPharmacistAdviceCard extends StatelessWidget {
  final String advice;

  const RxPharmacistAdviceCard({super.key, required this.advice});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PastelIconBadge(
            svgAsset: 'assets/icons/ic_rx_pharmacist_bag.svg',
            iconColor: AppColors.primary,
            backgroundColor: AppColors.iceAccentCream,
            size: 44,
            iconSize: 22,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lời dặn dược sĩ',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  advice,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 1.45,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
