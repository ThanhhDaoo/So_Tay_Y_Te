import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Header thương mại màu Đỏ San Hô (Crimson) cho màn hình Thẻ Cấp Cứu ICE.
class IceHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;
  final bool readOnlyLockMode;
  final VoidCallback? onBackToLock;

  const IceHeader({
    super.key,
    this.onProfileTap,
    this.readOnlyLockMode = false,
    this.onBackToLock,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    if (readOnlyLockMode) {
      final topPadding = MediaQuery.paddingOf(context).top;
      return Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 18),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF9F1239),
              Color(0xFFBE123C),
              Color(0xFFE11D48),
            ],
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        child: Row(
          children: [
            Material(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onBackToLock ?? () => Navigator.of(context).maybePop(),
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Quay lại khóa',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Cấp Cứu ICE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClinicalFeatureHeader(
      title: 'Cấp Cứu ICE',
      subtitle: 'Thẻ sinh tồn & Liên hệ khẩn cấp',
      gradientColors: const [
        Color(0xFF9F1239),
        Color(0xFFBE123C),
        Color(0xFFE11D48),
      ],
      onBack: canPop ? () => Navigator.of(context).pop() : null,
      trailing: (!canPop && onProfileTap != null)
          ? Material(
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
            )
          : null,
    );
  }
}
