import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';

/// Thẻ tóm tắt kế hoạch uống thuốc trong ngày:
/// Tỷ lệ tuân thủ hiển thị cỡ chữ Cấp 1 (30px Bold), căn lề trái, viền rõ nét 1.5px.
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

    return CleanCard(
      borderColor: AppColors.checkboxBorder,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                dayTitle,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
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
                child: Text(
                  '$completedCount/$totalCount cữ',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$adherencePercent%',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'tuân thủ lịch uống thuốc',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: AppColors.rxProgressTrack,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            planSubtitle,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            totalCount > 0
                ? 'Cữ tiếp theo: $nextDoseHighlight'
                : nextDoseHighlight,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
