import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _VitalMetricCard(
                  label: 'Chỉ số BMI',
                  value: profile.bmiValue,
                  unit: 'kg/m²',
                  note: profile.bmiStatusLabel,
                  valueColor: AppColors.iceTextNavy,
                  iconAsset: 'assets/icons/ic_prof_biometrics.svg',
                  iconColor: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _VitalMetricCard(
                  label: 'Cân nặng',
                  value: rawWeight.isEmpty ? '--' : rawWeight,
                  unit: 'kg',
                  note: 'Theo dõi định kỳ',
                  valueColor: AppColors.iceTextNavy,
                  iconAsset: 'assets/icons/ic_prof_weight.svg',
                  iconColor: AppColors.primary,
                ),
              ),
            ],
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
  });

  final String label;
  final String value;
  final String? unit;
  final String note;
  final Color valueColor;
  final String iconAsset;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                iconAsset,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(
                  iconColor,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.left,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 4,
            children: [
              Text(
                value,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  height: 1.25,
                ),
              ),
              if (unit != null)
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
          ),
          const SizedBox(height: 8),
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
    );
  }
}
