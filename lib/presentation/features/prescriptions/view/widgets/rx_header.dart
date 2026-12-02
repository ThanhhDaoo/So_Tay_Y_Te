import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Header thương mại gọn gàng cho màn hình Đơn Thuốc & Lịch Uống.
class RxHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const RxHeader({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    return ClinicalFeatureHeader(
      title: 'Đơn Thuốc',
      subtitle: 'Lịch nhắc & Tuân thủ điều trị',
      gradientColors: const [
        Color(0xFF0B4F4A),
        Color(0xFF0E746D),
        Color(0xFF12948B),
      ],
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
