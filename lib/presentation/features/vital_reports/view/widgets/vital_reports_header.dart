import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class VitalReportsHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onBackTap;
  final bool showBackButton;

  const VitalReportsHeader({
    super.key,
    this.onProfileTap,
    this.onBackTap,
    this.showBackButton = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final canShowBack = showBackButton && Navigator.of(context).canPop();

    return Container(
      height: 72 + topPadding,
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        topPadding + 8,
        AppLayoutTokens.screenPadding,
        8,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A1E293B),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (canShowBack) ...[
            SeniorBackButton(
              onTap: onBackTap ?? () => Navigator.of(context).pop(),
              label: 'Quay lại',
            ),
            const SizedBox(width: 16),
          ] else ...[
            Image.asset(
              'assets/images/img_sotayyte_logo.png',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.local_hospital_rounded,
                color: AppColors.reportTeal,
                size: 28,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!canShowBack)
                  Text(
                    'SỔ TAY Y TẾ',
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.badge.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.3,
                    ),
                  ),
                Text(
                  'Báo Cáo Sinh Hiệu',
                  textAlign: TextAlign.left,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headerTitle.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (!canShowBack && onProfileTap != null) ...[
            const SizedBox(width: 8),
            Material(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: ListenableBuilder(
                            listenable: AppSessionNotifier.instance,
                            builder: (context, _) => buildSafeAvatarImage(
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
                        const SizedBox(width: 8),
                        const Text(
                          'Hồ sơ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
