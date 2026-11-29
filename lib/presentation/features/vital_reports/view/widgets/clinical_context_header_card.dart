import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../viewmodel/vital_reports_state.dart';

/// Thẻ ngữ cảnh báo cáo lâm sàng & Bộ chọn chỉ số lưới 2x2 rộng rãi (chống tràn 360px).
class ClinicalContextHeaderCard extends StatelessWidget {
  final VitalMetricType selectedMetric;
  final ValueChanged<VitalMetricType> onSelectMetric;

  const ClinicalContextHeaderCard({
    super.key,
    required this.selectedMetric,
    required this.onSelectMetric,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.checkboxBorder,
          width: 1.5,
        ),
      ),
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
                  color: AppColors.reportTealSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.reportTeal,
                    width: 1.5,
                  ),
                ),
                child: const Text(
                  'WHO Clinical Grade',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.reportTeal,
                    height: 1.4,
                  ),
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
                  border: Border.all(
                    color: AppColors.iceBorderCream,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_report_a4_badge.svg',
                      width: 18,
                      height: 18,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Chuẩn A4',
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
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.iceAccentCream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.iceBorderCream,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/ic_report_shield_heart.svg',
                  width: 24,
                  height: 22,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Báo Cáo Sinh Hiệu Lâm Sàng',
                      textAlign: TextAlign.left,
                      style: AppTypography.heading2.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Chọn chỉ số bên dưới để xem biểu đồ theo dõi:',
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

          // Lưới 2x2 rộng rãi cho 4 chỉ số sinh hiệu — không bao giờ chật trên màn 360px
          Row(
            children: [
              Expanded(
                child: _buildMetricGridButton(
                  type: VitalMetricType.bloodPressure,
                  label: 'Huyết áp',
                  iconPath: 'assets/icons/ic_report_seg_bp.svg',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricGridButton(
                  type: VitalMetricType.bloodGlucose,
                  label: 'Đường huyết',
                  iconPath: 'assets/icons/ic_report_seg_glucose.svg',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetricGridButton(
                  type: VitalMetricType.heartRate,
                  label: 'Nhịp tim',
                  iconPath: 'assets/icons/ic_report_seg_heart.svg',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricGridButton(
                  type: VitalMetricType.bmiAndWeight,
                  label: 'BMI & Cân',
                  iconPath: 'assets/icons/ic_report_seg_bmi.svg',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricGridButton({
    required VitalMetricType type,
    required String label,
    required String iconPath,
  }) {
    final isSelected = selectedMetric == type;
    final fgColor = isSelected ? AppColors.primary : AppColors.iceTextNavy;

    return Material(
      color: isSelected ? AppColors.iceAccentCream : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => onSelectMetric(type),
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  iconPath,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    fgColor,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: fgColor,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
