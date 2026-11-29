import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';

/// Khối ghi chú lời dặn dược sĩ: nền trắng sạch, bo góc 16px, viền 1.5px, chữ >= 16px.
class RxPharmacistAdviceCard extends StatelessWidget {
  final String advice;

  const RxPharmacistAdviceCard({super.key, required this.advice});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.iceBorderCream, width: 1.5),
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              'assets/icons/ic_rx_pharmacist_bag.svg',
              width: 20,
              height: 20,
            ),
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
