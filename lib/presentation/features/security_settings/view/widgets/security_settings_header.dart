import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class SecuritySettingsHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onBackTap;
  final bool showBackButton;

  const SecuritySettingsHeader({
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
    final canPop = showBackButton && Navigator.of(context).canPop();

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
          if (canPop) ...[
            SeniorBackButton(
              onTap: onBackTap ?? () => Navigator.of(context).pop(),
              label: 'Quay lại',
            ),
            const SizedBox(width: 12),
          ] else ...[
            Image.asset(
              'assets/images/img_sotayyte_logo.png',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.local_hospital_rounded,
                color: AppColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
          ],
          const Expanded(
            child: Text(
              'Bảo Mật & Khóa',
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
          ),
        ],
      ),
    );
  }
}
