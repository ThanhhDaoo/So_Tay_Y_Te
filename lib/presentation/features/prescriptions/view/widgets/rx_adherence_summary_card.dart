import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Thẻ tóm tắt kế hoạch uống thuốc trong ngày phong cách Y tế hiện đại:
/// Vòng/thanh tiến độ Teal sắc nét, pill đếm cữ gọn gàng.
class RxAdherenceSummaryCard extends StatelessWidget {
  final String dayTitle;
  final String planSubtitle;
  final int completedCount;
  final int totalCount;
  final int adherencePercent;
  final String nextDoseHighlight;

  const RxAdherenceSummaryCard({
    super.key,
    required this.dayTitle,
    required this.planSubtitle,
    required this.completedCount,
    required this.totalCount,
    required this.adherencePercent,
    required this.nextDoseHighlight,
  });

  @override
  Widget build(BuildContext context) {
    final progressValue = (adherencePercent / 100.0).clamp(0.0, 1.0);
    final isAllDone = totalCount > 0 && completedCount >= totalCount;

    return CleanCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: AppColors.iceTextNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ClinicalStatusPill(
                label: '$completedCount/$totalCount cữ',
                foregroundColor:
                    isAllDone ? AppColors.tealAccent : AppColors.heroBlueStart,
                backgroundColor:
                    isAllDone ? AppColors.tonalTealBg : AppColors.tonalBlueBg,
                icon: isAllDone
                    ? Icons.check_circle_rounded
                    : Icons.medication_rounded,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$adherencePercent%',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color:
                      isAllDone ? AppColors.tealAccent : AppColors.heroBlueStart,
                  height: 1.15,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'tuân thủ lịch uống thuốc',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: AppColors.tonalTealBg,
              valueColor: AlwaysStoppedAnimation<Color>(
                isAllDone ? AppColors.tealAccent : AppColors.heroBlueStart,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            planSubtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isAllDone ? AppColors.tonalTealBg : AppColors.tonalBlueBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  isAllDone
                      ? Icons.verified_rounded
                      : Icons.access_time_filled_rounded,
                  size: 16,
                  color: isAllDone
                      ? AppColors.tealAccent
                      : AppColors.heroBlueStart,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    totalCount > 0
                        ? 'Cữ tiếp theo: $nextDoseHighlight'
                        : nextDoseHighlight,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isAllDone
                          ? AppColors.tealAccent
                          : AppColors.heroBlueStart,
                      height: 1.35,
                    ),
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
