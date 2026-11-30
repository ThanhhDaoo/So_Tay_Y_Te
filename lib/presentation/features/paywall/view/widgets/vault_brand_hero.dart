import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class VaultBrandHero extends StatelessWidget {
  const VaultBrandHero({super.key});

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.heroCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PastelIconBadge(
                svgAsset: 'assets/icons/ic_vault_shield_crest.svg',
                iconColor: AppColors.primary,
                backgroundColor: AppColors.iceAccentCream,
                size: 48,
                iconSize: 24,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.iceAccentCream,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/ic_vault_hipaa_lock.svg',
                        width: 14,
                        height: 16,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primary,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: Text(
                          'CHUẨN AN TOÀN Y KHOA HIPAA',
                          textAlign: TextAlign.left,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Nâng Cấp Sổ Tay Y Tế Pro',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Đồng bộ đám mây mã hóa đầu cuối & quản lý trọn vẹn sức khỏe cả gia đình.',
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
