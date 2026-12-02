import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

class PaywallHeader extends StatelessWidget {
  const PaywallHeader({
    super.key,
    this.onBack,
    this.onProfileTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return ClinicalFeatureHeader(
      title: 'Gói Vault Pro',
      subtitle: 'Mở rộng hồ sơ gia đình & OCR thông minh',
      gradientColors: const [
        AppColors.heroBlueDeep,
        AppColors.heroBlueStart,
        AppColors.heroBlueEnd,
      ],
      onBack: onBack ?? () => Navigator.of(context).maybePop(),
    );
  }
}
