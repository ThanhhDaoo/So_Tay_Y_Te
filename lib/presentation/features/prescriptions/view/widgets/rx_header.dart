import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Header đồng bộ Sapphire Blue thương mại cho màn hình Đơn Thuốc & Lịch Uống.
class RxHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onOpenAssistant;

  const RxHeader({
    super.key,
    this.onProfileTap,
    this.onOpenAssistant,
  });

  @override
  Widget build(BuildContext context) {
    return ClinicalFeatureHeader(
      title: 'Đơn Thuốc',
      subtitle: 'Lịch nhắc & Tuân thủ điều trị',
      gradientColors: const [
        AppColors.heroBlueDeep,
        AppColors.heroBlueStart,
        AppColors.heroBlueEnd,
      ],
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onOpenAssistant != null) ...[
            Material(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onOpenAssistant,
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'AI',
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
            ),
            const SizedBox(width: 8),
          ],
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: onProfileTap,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(5, 5, 11, 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListenableBuilder(
                      listenable: AppSessionNotifier.instance,
                      builder: (context, _) => ClipOval(
                        child: buildSafeAvatarImage(
                          imageSource:
                              AppSessionNotifier.instance.avatarUrl ?? '',
                          fallbackAsset:
                              'assets/images/img_profile_avatar.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Hồ sơ',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
