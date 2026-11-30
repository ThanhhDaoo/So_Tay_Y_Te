import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class AuthHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;

  const AuthHeader({
    super.key,
    this.onBack,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.canPop(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        topPadding + 8,
        AppLayoutTokens.screenPadding,
        12,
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
              onTap: onBack ?? () => Navigator.maybePop(context),
              label: 'Quay lại',
            ),
            const SizedBox(width: 12),
          ] else ...[
            Image.asset(
              'assets/images/img_sotayyte_logo.png',
              width: 32,
              height: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
          ],
          const Expanded(
            child: Text(
              'Sổ Tay Y Tế',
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
