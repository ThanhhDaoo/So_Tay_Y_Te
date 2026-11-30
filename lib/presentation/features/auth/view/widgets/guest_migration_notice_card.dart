import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class GuestMigrationNoticeCard extends StatelessWidget {
  const GuestMigrationNoticeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const CleanCard(
      padding: EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PastelIconBadge(
            svgAsset: 'assets/icons/ic_laptop_check.svg',
            iconColor: AppColors.primary,
            backgroundColor: AppColors.iceAccentCream,
            size: 44,
            iconSize: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Tự động đồng bộ dữ liệu Chế độ Khách',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Hồ sơ lưu ngoại tuyến trên máy sẽ gộp an toàn vào tài khoản mới.',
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
    );
  }
}
