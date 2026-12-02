import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../common_widgets/layout/clean_card.dart';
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
                  color: AppColors.reportTealSoft,
                  borderRadius: BorderRadius.circular(8),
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
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_report_a4_badge.svg',
                      width: 16,
                      height: 16,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Chuẩn A4',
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
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/ic_report_shield_heart.svg',
                  width: 22,
                  height: 20,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Báo Cáo Sinh Hiệu Lâm Sàng',
                      textAlign: TextAlign.left,
                      style: AppTypography.heading2.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.iceTextNavy,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Chọn chỉ số bên dưới để xem biểu đồ theo dõi:',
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
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Lưới 2x2 rộng rãi cho 4 chỉ số sinh hiệu — không bao giờ chật trên màn 360px
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMetricGridButton(
                    type: VitalMetricType.bloodPressure,
                    label: 'Huyết áp',
                    iconPath: 'assets/icons/ic_report_seg_bp.svg',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricGridButton(
                    type: VitalMetricType.bloodGlucose,
                    label: 'Đường huyết',
                    iconPath: 'assets/icons/ic_report_seg_glucose.svg',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMetricGridButton(
                    type: VitalMetricType.heartRate,
                    label: 'Nhịp tim',
                    iconPath: 'assets/icons/ic_report_seg_heart.svg',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricGridButton(
                    type: VitalMetricType.bmiAndWeight,
                    label: 'BMI & Cân',
                    iconPath: 'assets/icons/ic_report_seg_bmi.svg',
                  ),
                ),
              ],
            ),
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
    final fgColor = isSelected ? Colors.white : AppColors.iceTextNavy;

    return Material(
      color: isSelected ? AppColors.heroBlueStart : AppColors.iceBackground,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => onSelectMetric(type),
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  iconPath,
                  width: 19,
                  height: 19,
                  colorFilter: ColorFilter.mode(
                    isSelected ? Colors.white : AppColors.heroBlueStart,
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
                      fontSize: 15,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: fgColor,
                      height: 1.35,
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
