import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';

class VitalConfidentialityNotice extends StatelessWidget {
  const VitalConfidentialityNotice({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.reportNoticeBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(
              'assets/icons/ic_report_shield_notice.svg',
              width: 22,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Dữ liệu xuất được mã hóa 256-bit chuẩn HIPAA/GDPR y tế. Bản in PDF có mã QR xác minh trực tiếp với cơ sở khám chữa bệnh.',
              textAlign: TextAlign.left,
              style: AppTypography.body.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 1.45,
                color: AppColors.iceTextNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
