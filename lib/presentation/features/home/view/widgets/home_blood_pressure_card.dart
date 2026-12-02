import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/daily_vital_log.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối Huyết áp hằng ngày chuẩn Y tế thương mại:
/// - Số đo nổi bật + Pill trạng thái + Thước đo phân vùng màu trực quan
/// - So sánh gọn 2 cột "Hôm nay" và "Hôm qua"
/// - 2 nút hành động đặt ngang (Primary + Soft Tonal, không viền cứng).
class HomeBloodPressureCard extends StatelessWidget {
  final YesterdayTodayBpComparison comparison;
  final VoidCallback onUpdateManual;
  final VoidCallback onScanMachine;
  final VoidCallback? onOpenCharts;

  const HomeBloodPressureCard({
    super.key,
    required this.comparison,
    required this.onUpdateManual,
    required this.onScanMachine,
    this.onOpenCharts,
  });

  (Color fg, Color bg) _statusBadgeColors(BloodPressureLevel? level) {
    if (level == null) {
      return (AppColors.iceTextSlate, AppColors.surfaceWarm);
    }
    switch (level) {
      case BloodPressureLevel.normal:
        return (AppColors.reportTeal, AppColors.tonalTealBg);
      case BloodPressureLevel.elevated:
        return (AppColors.iceCriticalBadge, AppColors.tonalAmberBg);
      case BloodPressureLevel.highStage1:
      case BloodPressureLevel.highStage2:
        return (AppColors.iceDangerText, AppColors.tonalCoralBg);
      case BloodPressureLevel.low:
        return (AppColors.heroBlueStart, AppColors.tonalBlueBg);
    }
  }

  double? _gaugePosition(DailyVitalLog? log) {
    if (log == null) return null;
    switch (log.statusLevel) {
      case BloodPressureLevel.low:
        return 0.10;
      case BloodPressureLevel.normal:
        final ratio = ((log.systolic - 95) / 35).clamp(0.0, 1.0);
        return 0.22 + ratio * 0.26;
      case BloodPressureLevel.elevated:
        return 0.63;
      case BloodPressureLevel.highStage1:
        return 0.80;
      case BloodPressureLevel.highStage2:
        return 0.92;
    }
  }

  @override
  Widget build(BuildContext context) {
    final yesterday = comparison.yesterday;
    final today = comparison.today;
    final focusLog = today ?? yesterday;
    final (statusFg, statusBg) = _statusBadgeColors(focusLog?.statusLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClinicalSectionHeaderRow(
          title: 'Huyết áp hằng ngày',
          actionLabel: onOpenCharts != null ? 'Biểu đồ' : null,
          onActionTap: onOpenCharts,
        ),
        const SizedBox(height: 12),
        SeniorCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dòng trên: Trạng thái tổng quan + Nhãn ngày
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      today != null
                          ? 'Chỉ số đo hôm nay'
                          : (yesterday != null
                              ? 'Chỉ số đo gần nhất'
                              : 'Chưa có số đo hôm nay'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextSlate,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ClinicalStatusPill(
                    label: focusLog?.statusLabelVi ?? 'Chưa đo',
                    foregroundColor: statusFg,
                    backgroundColor: statusBg,
                    icon: focusLog != null
                        ? Icons.favorite_rounded
                        : Icons.schedule_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Thước đo phân vùng màu trực quan
              ClinicalBpZoneGaugeBar(
                normalizedPosition: _gaugePosition(focusLog),
                markerColor: statusFg,
              ),
              const SizedBox(height: 14),

              // Hai ô so sánh Hôm nay & Hôm qua gọn gàng
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _BpMetricBox(
                        titleLabel: 'Hôm nay',
                        log: today,
                        emptyHint: 'Chưa đo',
                        badgeColors: _statusBadgeColors(today?.statusLevel),
                        isToday: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BpMetricBox(
                        titleLabel: 'Hôm qua',
                        log: yesterday,
                        emptyHint: 'Chưa có',
                        badgeColors: _statusBadgeColors(yesterday?.statusLevel),
                        isToday: false,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Dòng nhận xét ngắn gọn
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.tips_and_updates_rounded,
                        size: 18,
                        color: AppColors.heroBlueStart,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        comparison.comparisonSummaryVi,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Hai nút hành động nằm ngang gọn, dễ bấm
              Row(
                children: [
                  Expanded(
                    child: ClinicalActionButton(
                      label: 'Cập nhật huyết áp',
                      icon: Icons.edit_rounded,
                      isPrimary: true,
                      onPressed: onUpdateManual,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClinicalActionButton(
                      label: 'Chụp ảnh máy đo (Scan)',
                      icon: Icons.document_scanner_rounded,
                      isPrimary: false,
                      onPressed: onScanMachine,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isToday ? const Color(0xFFF8FAFF) : AppColors.iceBackground,
        borderRadius: BorderRadius.circular(14),
        border: isToday
            ? Border.all(
                color: AppColors.heroBlueStart.withValues(alpha: 0.14),
                width: 1,
              )
            : null,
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
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.heroBlueStart
                          : AppColors.dotMuted,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      titleLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: isToday
                            ? AppColors.heroBlueStart
                            : AppColors.iceTextSlate,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (log != null) ...[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        log!.formattedBp,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          fontFeatures: [FontFeature.tabularFigures()],
                          color: AppColors.iceTextNavy,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 3),
                        child: Text(
                          'mmHg',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (log!.heartRate != null && log!.heartRate! > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Nhịp tim: ${log!.heartRate} l/p',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      fontFeatures: [FontFeature.tabularFigures()],
                      color: AppColors.iceTextSlate,
                    ),
                  ),
                ],
              ] else ...[
                const Text(
                  '-- / --',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dotMuted,
                    height: 1.2,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: log != null ? bg : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              log != null ? log!.statusLabelVi : emptyHint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: log != null ? fg : AppColors.iceTextSlate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
