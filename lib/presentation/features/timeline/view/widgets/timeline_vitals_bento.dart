import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Lưới Bento 2x2 hiển thị các chỉ số sinh hiệu mới nhất:
/// Số liệu Cấp 1 (28px Bold), nhãn 16px, bo góc 16px, viền 1.5px rõ nét.
class TimelineVitalsBento extends StatelessWidget {
  const TimelineVitalsBento({
    super.key,
    this.onViewReports,
    this.bloodPressure,
    this.heartRate,
    this.spo2,
    this.bloodSugar,
  });

  final VoidCallback? onViewReports;
  final String? bloodPressure;
  final String? heartRate;
  final String? spo2;
  final String? bloodSugar;

  @override
  Widget build(BuildContext context) {
    final hasBp = bloodPressure != null && bloodPressure!.trim().isNotEmpty;
    final bpText = hasBp ? bloodPressure! : '--/--';
    final bpNote = hasBp ? 'Đo gần nhất' : 'Chưa ghi nhận';

    final hasHr = heartRate != null && heartRate!.trim().isNotEmpty;
    final hrText = hasHr ? heartRate! : '--';
    final hrNote = hasHr ? 'Nhịp tim nghỉ' : 'Chưa ghi nhận';

    final hasSpo2 = spo2 != null && spo2!.trim().isNotEmpty;
    final spo2Text = hasSpo2 ? spo2! : '--';
    final spo2Note = hasSpo2 ? 'Oxy máu ổn định' : 'Chưa ghi nhận';

    final hasBs = bloodSugar != null && bloodSugar!.trim().isNotEmpty;
    final bsText = hasBs ? bloodSugar! : '--';
    final bsNote = hasBs ? 'Đường huyết đói' : 'Chưa ghi nhận';

    return SectionContainer(
      title: 'Sinh hiệu mới nhất',
      iconAsset: 'assets/icons/ic_vitals_pulse.svg',
      bottomSpacing: 0,
      trailing: onViewReports != null
          ? OutlinedButton.icon(
              onPressed: onViewReports,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                side: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(
                Icons.assessment_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              label: const Text(
                'Xem báo cáo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _VitalMetricTile(
                    label: 'Huyết áp',
                    iconAsset: 'assets/icons/ic_blood_pressure.svg',
                    accentColor: AppColors.reportTeal,
                    value: bpText,
                    unit: 'mmHg',
                    statusText: bpNote,
                    isRecorded: hasBp,
                    onTap: onViewReports,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _VitalMetricTile(
                    label: 'Nhịp tim',
                    iconAsset: 'assets/icons/ic_heart_rate.svg',
                    accentColor: AppColors.primary,
                    value: hrText,
                    unit: 'bpm',
                    statusText: hrNote,
                    isRecorded: hasHr,
                    onTap: onViewReports,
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
                  child: _VitalMetricTile(
                    label: 'SpO2',
                    iconAsset: 'assets/icons/ic_spo2_lungs.svg',
                    accentColor: AppColors.accent,
                    value: spo2Text,
                    unit: '%',
                    statusText: spo2Note,
                    isRecorded: hasSpo2,
                    onTap: onViewReports,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _VitalMetricTile(
                    label: 'Đường huyết',
                    iconAsset: 'assets/icons/ic_blood_glucose.svg',
                    accentColor: AppColors.iceCriticalBadge,
                    value: bsText,
                    unit: 'mg/dL',
                    statusText: bsNote,
                    isRecorded: hasBs,
                    onTap: onViewReports,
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

class _VitalMetricTile extends StatelessWidget {
  final String label;
  final String iconAsset;
  final Color accentColor;
  final String value;
  final String unit;
  final String statusText;
  final bool isRecorded;
  final VoidCallback? onTap;

  const _VitalMetricTile({
    required this.label,
    required this.iconAsset,
    required this.accentColor,
    required this.value,
    required this.unit,
    required this.statusText,
    required this.isRecorded,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PastelIconBadge(
            svgAsset: iconAsset,
            iconColor: accentColor,
            size: 44,
            iconSize: 22,
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: isRecorded
                        ? AppColors.iceTextNavy
                        : AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  unit,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isRecorded
                      ? AppColors.primary
                      : AppColors.checkboxBorder,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusText,
                  textAlign: TextAlign.left,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isRecorded ? FontWeight.w600 : FontWeight.w400,
                    color: isRecorded
                        ? AppColors.primary
                        : AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
