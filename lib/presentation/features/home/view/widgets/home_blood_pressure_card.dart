import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/daily_vital_log.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối Huyết áp hằng ngày (Ưu tiên số 1):
/// Hiển thị lưới 2 cột "Hôm nay" và "Hôm qua" trên nền xám ấm dịu mắt (không viền cứng),
/// chữ số 30px Bold dùng FittedBox tránh tràn trên màn 360px.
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

  (Color fg, Color bg) _statusBadgeColors(
    BloodPressureLevel? level,
  ) {
    if (level == null) {
      return (
        AppColors.iceTextSlate,
        AppColors.surfaceLight,
      );
    }
    switch (level) {
      case BloodPressureLevel.normal:
        return (
          AppColors.reportTeal,
          AppColors.reportTealSoft,
        );
      case BloodPressureLevel.elevated:
        return (
          AppColors.iceCriticalBadge,
          AppColors.iceAllergyBg,
        );
      case BloodPressureLevel.highStage1:
      case BloodPressureLevel.highStage2:
        return (
          AppColors.iceDangerText,
          AppColors.iceDangerBg,
        );
      case BloodPressureLevel.low:
        return (
          AppColors.primary,
          AppColors.iceAccentCream,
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
        padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _BpMetricBox(
                      titleLabel: 'Hôm nay',
                      log: today,
                      emptyHint: 'Chưa đo hôm nay',
                      badgeColors: _statusBadgeColors(today?.statusLevel),
                      isToday: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _BpMetricBox(
                      titleLabel: 'Hôm qua',
                      log: yesterday,
                      emptyHint: 'Chưa ghi nhận',
                      badgeColors: _statusBadgeColors(yesterday?.statusLevel),
                      isToday: false,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PastelIconBadge(
                    icon: Icons.info_outline_rounded,
                    iconColor: AppColors.primary,
                    backgroundColor: AppColors.iceAccentCream,
                    size: 44,
                    iconSize: 22,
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
  final (Color fg, Color bg) badgeColors;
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
    final (fg, bg) = badgeColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isToday ? AppColors.primary : AppColors.dotMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      titleLabel,
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            isToday ? AppColors.primary : AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (log != null) ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        log!.formattedBp,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          fontFeatures: [FontFeature.tabularFigures()],
                          color: AppColors.iceTextNavy,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text(
                          'mmHg',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (log!.heartRate != null && log!.heartRate! > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Nhịp tim: ${log!.heartRate} l/p',
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: AppColors.iceTextSlate,
                      height: 1.35,
                    ),
                  ),
                ],
              ] else ...[
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '-- / --',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.iceTextSlate,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: log != null ? bg : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              log != null ? log!.statusLabelVi : emptyHint,
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: log != null ? fg : AppColors.iceTextSlate,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
