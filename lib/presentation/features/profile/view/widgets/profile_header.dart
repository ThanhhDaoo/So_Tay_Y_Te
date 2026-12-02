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
    this.onOpenAssistant,
  });

  final String activeMemberName;
  final String activeAvatarAsset;
  final bool isViewingFamilyMember;
  final String primaryMemberName;
  final VoidCallback? onProfileTap;
  final VoidCallback? onOpenAssistant;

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
      trailing: onOpenAssistant != null
          ? Material(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onOpenAssistant,
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Trợ lý AI',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
