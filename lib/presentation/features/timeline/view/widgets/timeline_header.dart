import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Header thương mại gọn gàng cho màn hình Dòng Thời Gian Bệnh Án.
class TimelineHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const TimelineHeader({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return ClinicalFeatureHeader(
      title: 'Dòng Thời Gian',
      subtitle: 'Lịch sử khám & Chỉ số qua từng năm',
      gradientColors: const [
        AppColors.heroBlueDeep,
        AppColors.heroBlueStart,
        AppColors.heroBlueEnd,
      ],
      onBack: canPop ? () => Navigator.of(context).maybePop() : null,
      trailing: Material(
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
                      imageSource: AppSessionNotifier.instance.avatarUrl ?? '',
                      fallbackAsset: 'assets/images/img_profile_avatar.png',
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
    );
  }
}
