import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../viewmodel/documents_state.dart';

class DocumentFilterChips extends StatelessWidget {
  const DocumentFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onSelectCategory,
    this.onFilterTap,
  });

  final DocumentCategory selectedCategory;
  final ValueChanged<DocumentCategory> onSelectCategory;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'PHÂN LOẠI TÀI LIỆU',
              textAlign: TextAlign.left,
              style: AppTypography.heading2.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.iceTextNavy,
                letterSpacing: 0.2,
                height: 1.35,
              ),
            ),
            if (onFilterTap != null)
              Material(
                color: AppColors.tonalBlueBg,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: onFilterTap,
                  borderRadius: BorderRadius.circular(999),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/ic_doc_filter.svg',
                            width: 16,
                            height: 16,
                            colorFilter: const ColorFilter.mode(
                              AppColors.heroBlueStart,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Bộ lọc',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.heroBlueStart,
                              height: 1.3,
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
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: DocumentCategory.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = DocumentCategory.values[index];
              final isSelected = cat == selectedCategory;

              return Material(
                color: isSelected
                    ? AppColors.heroBlueStart
                    : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => onSelectCategory(cat),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: isSelected
                          ? null
                          : Border.all(
                              color: AppColors.divider,
                              width: 1,
                            ),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          cat == DocumentCategory.all
                              ? '${cat.label} (${cat.count})'
                              : cat.label,
                          style: AppTypography.body.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.iceTextNavy,
                            height: 1.3,
                          ),
                        ),
                        if (cat != DocumentCategory.all) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.22)
                                  : AppColors.tonalBlueBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${cat.count}',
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
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
