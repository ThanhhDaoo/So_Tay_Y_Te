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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tonalCoralBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emergency_outlined,
                      size: 16,
                      color: AppColors.error,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'CHẾ ĐỘ CẤP CỨU',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                        height: 1.3,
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
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_ice_bolt.svg',
                      width: 13,
                      height: 15,
                      colorFilter: const ColorFilter.mode(
                        AppColors.heroBlueStart,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'TRUY CẬP NHANH',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.heroBlueStart,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'THẺ Y TẾ KHẨN CẤP (ICE)',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Hồ sơ tóm tắt dành cho nhân viên y tế và người ứng cứu khẩn cấp.',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
