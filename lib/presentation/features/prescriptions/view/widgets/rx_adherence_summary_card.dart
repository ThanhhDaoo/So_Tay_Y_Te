import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Thẻ tóm tắt kế hoạch uống thuốc trong ngày:
/// Đồng bộ Sapphire Blue (Xanh ngọc chỉ dùng khi đã hoàn thành 100%),
/// bố cục vòng tròn tiến độ bên trái + thông tin bên phải gọn gàng.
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
    final accentColor =
        isAllDone ? AppColors.tealAccent : AppColors.heroBlueStart;
    final softBg = isAllDone ? AppColors.tonalTealBg : AppColors.tonalBlueBg;

    return CleanCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: progressValue,
                        strokeWidth: 6.5,
                        backgroundColor: AppColors.tonalBlueBg,
                        color: accentColor,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Text(
                      '$adherencePercent%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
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
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: AppColors.iceTextNavy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ClinicalStatusPill(
                          label: '$completedCount/$totalCount cữ',
                          foregroundColor: accentColor,
                          backgroundColor: softBg,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      planSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.iceTextSlate,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  isAllDone
                      ? Icons.verified_rounded
                      : Icons.access_time_filled_rounded,
                  size: 16,
                  color: accentColor,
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
                      color: accentColor,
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
