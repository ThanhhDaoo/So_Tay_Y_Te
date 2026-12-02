import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';
import '../../viewmodel/paywall_state.dart';

class VaultPricingSelector extends StatelessWidget {
  const VaultPricingSelector({
    super.key,
    required this.selectedPlan,
    required this.onSelectPlan,
  });

  final PlanType selectedPlan;
  final ValueChanged<PlanType> onSelectPlan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PlanOptionCard(
          title: 'Gói Năm',
          badge: 'KHUYÊN DÙNG • TIẾT KIỆM 45%',
          price: '399.000 đ',
          originalPrice: '720.000 đ',
          suffix: '/năm',
          subtext: 'Chỉ khoảng ~33.000 đ/tháng (12 tháng)',
          isSelected: selectedPlan == PlanType.yearly,
          onTap: () => onSelectPlan(PlanType.yearly),
        ),
        const SizedBox(height: 16),
        _PlanOptionCard(
          title: PlanType.monthly.title,
          badge: PlanType.monthly.durationBadge,
          price: PlanType.monthly.price,
          suffix: PlanType.monthly.suffix,
          subtext: PlanType.monthly.subtext,
          isSelected: selectedPlan == PlanType.monthly,
          onTap: () => onSelectPlan(PlanType.monthly),
        ),
        const SizedBox(height: 16),
        _PlanOptionCard(
          title: PlanType.lifetime.title,
          badge: PlanType.lifetime.durationBadge,
          price: PlanType.lifetime.price,
          suffix: PlanType.lifetime.suffix,
          subtext: PlanType.lifetime.subtext,
          isSelected: selectedPlan == PlanType.lifetime,
          onTap: () => onSelectPlan(PlanType.lifetime),
        ),
      ],
    );
  }
}

class _PlanOptionCard extends StatelessWidget {
  const _PlanOptionCard({
    required this.title,
    required this.price,
    required this.subtext,
    required this.isSelected,
    required this.onTap,
    this.badge,
    this.originalPrice,
    this.suffix,
  });

  final String title;
  final String? badge;
  final String price;
  final String? originalPrice;
  final String? suffix;
  final String subtext;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.tonalBlueBg : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: isSelected
            ? Border.all(
                color: AppColors.heroBlueStart.withValues(alpha: 0.35),
                width: 1,
              )
            : null,
        boxShadow: isSelected ? null : AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badge != null && badge!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.heroBlueStart
                          : AppColors.tonalBlueBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? Colors.white
                            : AppColors.heroBlueStart,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 24,
                    color: isSelected
                        ? AppColors.heroBlueStart
                        : AppColors.iceTextSlate,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    price,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      fontFeatures: [FontFeature.tabularFigures()],
                      height: 1.25,
                    ),
                  ),
                  if (suffix != null && suffix!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        suffix!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextSlate,
                          height: 1.3,
                        ),
                      ),
                    ),
                  if (originalPrice != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        originalPrice!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.iceTextSlate,
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtext,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.iceTextSlate,
                  height: 1.45,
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
