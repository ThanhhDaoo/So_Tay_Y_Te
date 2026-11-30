import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../common_widgets/layout/clean_card.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class ShareDoctorQuickAction extends StatelessWidget {
  const ShareDoctorQuickAction({
    super.key,
    this.onCreateQr,
  });

  final VoidCallback? onCreateQr;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PastelIconBadge(
                svgAsset: 'assets/icons/ic_doc_share_doctor.svg',
                iconColor: AppColors.primary,
                backgroundColor: AppColors.iceAccentCream,
                size: 48,
                iconSize: 22,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chia sẻ hồ sơ an toàn cho Bác sĩ',
                      textAlign: TextAlign.left,
                      style: AppTypography.heading2.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tạo liên kết có mật khẩu và thời hạn 24 giờ khi đi khám bệnh.',
                      textAlign: TextAlign.left,
                      style: AppTypography.body.copyWith(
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
            child: OutlinedButton.icon(
              onPressed: onCreateQr,
              icon: const Icon(
                Icons.qr_code_2_rounded,
                size: 22,
                color: AppColors.primary,
              ),
              label: const Text(
                'Tạo mã QR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                side: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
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
