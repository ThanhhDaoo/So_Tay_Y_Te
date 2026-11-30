import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../viewmodel/profile_state.dart';

class ProfileVitalsBentoGrid extends StatelessWidget {
  const ProfileVitalsBentoGrid({
    super.key,
    required this.profile,
  });

  final MemberMedicalProfile profile;

  @override
  Widget build(BuildContext context) {
    final rawHeight = profile.heightText.replaceAll(' cm', '').trim();
    final rawWeight = profile.weightText.replaceAll(' kg', '').trim();

    return SectionContainer(
      title: 'Chỉ số cơ thể',
      subtitle: 'Cập nhật: ${profile.vitalsUpdatedAt}',
      iconAsset: 'assets/icons/ic_prof_biometrics.svg',
      iconColor: AppColors.primary,
      bottomSpacing: 0,
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _VitalMetricCard(
                    label: 'Nhóm máu',
                    value: profile.bloodType,
                    unit: null,
                    note: profile.bloodNote,
                    valueColor: AppColors.iceDangerText,
                    iconAsset: 'assets/icons/ic_prof_blood_drop.svg',
                    iconColor: AppColors.iceDangerText,
                    iconBgColor: AppColors.iceDangerBg,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _VitalMetricCard(
                    label: 'Chỉ số BMI',
                    value: profile.bmiValue,
                    unit: 'kg/m²',
                    note: profile.bmiStatusLabel,
                    valueColor: AppColors.iceTextNavy,
                    iconAsset: 'assets/icons/ic_prof_biometrics.svg',
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.iceAccentCream,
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
                  child: _VitalMetricCard(
                    label: 'Chiều cao',
                    value: rawHeight.isEmpty ? '--' : rawHeight,
                    unit: 'cm',
                    note: 'Thể trạng cơ bản',
                    valueColor: AppColors.iceTextNavy,
                    iconAsset: 'assets/icons/ic_prof_height.svg',
                    iconColor: AppColors.primary,
                    iconBgColor: AppColors.iceAccentCream,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _VitalMetricCard(
                    label: 'Cân nặng',
                    value: rawWeight.isEmpty ? '--' : rawWeight,
                    unit: 'kg',
                    note: 'Theo dõi định kỳ',
                    valueColor: AppColors.iceTextNavy,
                    iconAsset: 'assets/icons/ic_prof_weight.svg',
                    iconColor: AppColors.reportTeal,
                    iconBgColor: AppColors.reportTealSoft,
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

class _VitalMetricCard extends StatelessWidget {
  const _VitalMetricCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.note,
    required this.valueColor,
    required this.iconAsset,
    required this.iconColor,
    required this.iconBgColor,
  });

  final String label;
  final String value;
  final String? unit;
  final String note;
  final Color valueColor;
  final String iconAsset;
  final Color iconColor;
  final Color iconBgColor;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PastelIconBadge(
                svgAsset: iconAsset,
                iconColor: iconColor,
                backgroundColor: iconBgColor,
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
                  height: 1.35,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: valueColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        height: 1.2,
                      ),
                    ),
                    if (unit != null) ...[
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          unit!,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                note,
                textAlign: TextAlign.left,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.iceTextSlate,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
