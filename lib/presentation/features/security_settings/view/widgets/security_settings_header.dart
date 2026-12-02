import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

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
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final canPop = showBackButton && Navigator.of(context).canPop();

    return ClinicalFeatureHeader(
      title: 'Bảo Mật & Khóa',
      subtitle: 'Mã hóa dữ liệu, PIN & sao lưu',
      gradientColors: const [
        AppColors.heroBlueDeep,
        AppColors.heroBlueStart,
        AppColors.heroBlueEnd,
      ],
      onBack: canPop ? (onBackTap ?? () => Navigator.of(context).pop()) : null,
    );
  }
}
