import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.activeMemberName,
    required this.activeAvatarAsset,
    this.isViewingFamilyMember = false,
    this.primaryMemberName = '',
    this.onProfileTap,
  });

  final String activeMemberName;
  final String activeAvatarAsset;
  final bool isViewingFamilyMember;
  final String primaryMemberName;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return ClinicalFeatureHeader(
      title: 'Tài Khoản & Tiện Ích',
      subtitle: isViewingFamilyMember
          ? 'Đang xem: $activeMemberName'
          : activeMemberName,
      gradientColors: const [
        AppColors.heroBlueDeep,
        AppColors.heroBlueStart,
        AppColors.heroBlueEnd,
      ],
      onBack: canPop ? () => Navigator.of(context).maybePop() : null,
    );
  }
}
