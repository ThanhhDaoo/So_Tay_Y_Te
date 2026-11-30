import 'package:flutter/material.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Thanh tiêu đề nền trắng sạch sẽ, viền 1.5px rõ nét (không dùng kính mờ hay bóng đổ)
/// của màn hình Dòng Thời Gian Bệnh Án.
class TimelineHeader extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const TimelineHeader({super.key, this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.of(context).canPop();

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        topPadding + 8,
        AppLayoutTokens.screenPadding,
        16,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canPop) ...[
            SeniorBackButton(
              onTap: () => Navigator.of(context).maybePop(),
              label: 'Quay lại',
            ),
            const SizedBox(height: 12),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/img_sotayyte_logo.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sổ Tay Y Tế',
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                    Text(
                      'Dòng Thời Gian',
                      textAlign: TextAlign.left,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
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
                          ListenableBuilder(
                            listenable: AppSessionNotifier.instance,
                            builder: (context, _) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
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
          ),
        ],
      ),
    );
  }
}
