import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/clean_card.dart';

/// Banner thông báo chế độ cấp cứu khẩn cấp ICE ở đầu nội dung:
/// Nền trắng sạch, bo góc 16px, đổ bóng siêu mịn.
class IceEmergencyBanner extends StatelessWidget {
  const IceEmergencyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.iceDangerBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emergency_outlined,
                      size: 18,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'CHẾ ĐỘ CẤP CỨU',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.iceAccentCream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_ice_bolt.svg',
                      width: 14,
                      height: 16,
                      colorFilter: const ColorFilter.mode(
                        AppColors.primary,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'TRUY CẬP NHANH',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'THẺ Y TẾ KHẨN CẤP (ICE)',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Hồ sơ tóm tắt dành cho nhân viên y tế và người ứng cứu khẩn cấp.',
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
    );
  }
}
