import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../viewmodel/profile_state.dart';

class ProfileAllergyWarningCard extends StatelessWidget {
  const ProfileAllergyWarningCard({
    super.key,
    required this.allergies,
  });

  final List<AllergyItem> allergies;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      borderColor: allergies.isNotEmpty ? AppColors.iceDangerText : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PastelIconBadge(
                    svgAsset: 'assets/icons/ic_prof_allergy_alert.svg',
                    iconColor: AppColors.iceDangerText,
                    backgroundColor: AppColors.iceDangerBg,
                    size: 44,
                    iconSize: 22,
                  ),
                  SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      'Tiền sử Dị ứng',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${allergies.length} dị nguyên',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceDangerText,
                  height: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (allergies.isEmpty)
            const Text(
              'Chưa ghi nhận dị ứng thuốc hoặc thức ăn.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            )
          else
            for (int i = 0; i < allergies.length; i++) ...[
              _AllergyCompactRow(
                item: allergies[i],
                onTap: () => _showAllergyDetailSheet(context, allergies[i]),
              ),
              if (i < allergies.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  void _showAllergyDetailSheet(BuildContext context, AllergyItem item) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          bottomPadding + 24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.iceBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Cảnh báo dị ứng trước điều trị',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    label: const Text(
                      'Đóng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      foregroundColor: AppColors.iceTextNavy,
                      minimumSize: const Size(92, 48),
                      side: const BorderSide(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: item.isHighRisk
                      ? AppColors.iceDangerBg
                      : AppColors.iceAccentCream,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.severityLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: item.isHighRisk
                        ? AppColors.iceDangerText
                        : AppColors.primary,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CleanCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.includes != null && item.includes!.isNotEmpty) ...[
                      const Text(
                        'Nhóm dị nguyên bao gồm',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.includes!,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextNavy,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    const Text(
                      'Phản ứng ghi nhận',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.reaction,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: item.isHighRisk
                            ? AppColors.iceDangerText
                            : AppColors.iceTextNavy,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AllergyCompactRow extends StatelessWidget {
  const _AllergyCompactRow({
    required this.item,
    required this.onTap,
  });

  final AllergyItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        item.isHighRisk ? AppColors.iceDangerBg : AppColors.iceBackground;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: item.isHighRisk
                ? Border.all(color: AppColors.iceDangerText, width: 1.5)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(
                    item.iconAsset,
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(
                      item.isHighRisk
                          ? AppColors.iceDangerText
                          : AppColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: item.isHighRisk
                                ? AppColors.iceDangerText
                                : AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.reaction,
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
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.severityLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: item.isHighRisk
                            ? AppColors.iceDangerText
                            : AppColors.primary,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'Xem chi tiết',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            height: 1.4,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
