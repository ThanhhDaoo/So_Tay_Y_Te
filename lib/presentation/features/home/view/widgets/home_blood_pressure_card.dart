import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/daily_vital_log.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối Huyết áp hằng ngày (Ưu tiên số 1):
/// Hiển thị tách bạch "Hôm qua" và "Hôm nay" với chữ số 30px Bold, viền 1.5px, không tràn trên màn 360px.
class HomeBloodPressureCard extends StatelessWidget {
  final YesterdayTodayBpComparison comparison;
  final VoidCallback onUpdateManual;
  final VoidCallback onScanMachine;

  const HomeBloodPressureCard({
    super.key,
    required this.comparison,
    required this.onUpdateManual,
    required this.onScanMachine,
  });

  (Color fg, Color bg, Color border) _statusBadgeColors(
    BloodPressureLevel? level,
  ) {
    if (level == null) {
      return (
        AppColors.iceTextSlate,
        AppColors.iceBackground,
        AppColors.checkboxBorder,
      );
    }
    switch (level) {
      case BloodPressureLevel.normal:
        return (
          AppColors.reportTeal,
          AppColors.reportTealSoft,
          AppColors.reportTeal,
        );
      case BloodPressureLevel.elevated:
        return (
          AppColors.iceCriticalBadge,
          AppColors.iceAllergyBg,
          AppColors.iceAllergyBorder,
        );
      case BloodPressureLevel.highStage1:
      case BloodPressureLevel.highStage2:
        return (
          AppColors.iceDangerText,
          AppColors.iceDangerBg,
          AppColors.iceDangerText,
        );
      case BloodPressureLevel.low:
        return (
          AppColors.primary,
          AppColors.iceAccentCream,
          AppColors.iceBorderCream,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final yesterday = comparison.yesterday;
    final today = comparison.today;

    return SeniorSectionBlock(
      title: 'Huyết áp hằng ngày',
      subtitle: 'So sánh chỉ số hôm qua và cập nhật hôm nay',
      iconAsset: 'assets/icons/ic_blood_pressure.svg',
      iconColor: AppColors.primary,
      child: SeniorCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BpMetricBox(
              titleLabel: 'Hôm nay',
              log: today,
              emptyHint: 'Chưa đo hôm nay',
              badgeColors: _statusBadgeColors(today?.statusLevel),
              isToday: true,
            ),
            const SizedBox(height: 16),
            _BpMetricBox(
              titleLabel: 'Hôm qua',
              log: yesterday,
              emptyHint: 'Chưa ghi nhận',
              badgeColors: _statusBadgeColors(yesterday?.statusLevel),
              isToday: false,
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.checkboxBorder,
                  width: 1.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 22,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      comparison.comparisonSummaryVi,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.iceTextNavy,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SeniorActionButton(
              label: 'Cập nhật huyết áp',
              icon: Icons.edit_outlined,
              variant: SeniorButtonVariant.primary,
              onPressed: onUpdateManual,
            ),
            const SizedBox(height: 12),
            SeniorActionButton(
              label: 'Chụp ảnh máy đo (Scan)',
              icon: Icons.document_scanner_outlined,
              variant: SeniorButtonVariant.secondaryOutline,
              onPressed: onScanMachine,
            ),
          ],
        ),
      ),
    );
  }
}

class _BpMetricBox extends StatelessWidget {
  final String titleLabel;
  final DailyVitalLog? log;
  final String emptyHint;
  final (Color fg, Color bg, Color border) badgeColors;
  final bool isToday;

  const _BpMetricBox({
    required this.titleLabel,
    required this.log,
    required this.emptyHint,
    required this.badgeColors,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final (fg, bg, badgeBorder) = badgeColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday ? AppColors.primary : AppColors.checkboxBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titleLabel,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isToday ? AppColors.primary : AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          if (log != null) ...[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  log!.formattedBp,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: AppColors.iceTextNavy,
                    height: 1.3,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Text(
                    'mmHg',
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
            if (log!.heartRate != null && log!.heartRate! > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Nhịp tim: ${log!.heartRate} lần/phút',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  fontFeatures: [FontFeature.tabularFigures()],
                  color: AppColors.iceTextSlate,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: badgeBorder, width: 1.5),
              ),
              child: Text(
                log!.statusLabelVi,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  height: 1.4,
                ),
              ),
            ),
          ] else ...[
            const Text(
              '-- / --',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: AppColors.iceTextSlate,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
              ),
              child: Text(
                emptyHint,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.iceTextSlate,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
