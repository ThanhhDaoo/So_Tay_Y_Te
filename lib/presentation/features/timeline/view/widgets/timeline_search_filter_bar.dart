import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../viewmodel/timeline_state.dart';

/// Thanh tìm kiếm bệnh án và dải nút lọc nhanh theo danh mục (bo góc 12px, viền 1.5px, chữ >= 16px).
class TimelineSearchFilterBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterTap;
  final List<TimelineFilterCategory> filters;
  final String selectedFilterId;
  final ValueChanged<String> onSelectFilter;

  const TimelineSearchFilterBar({
    super.key,
    required this.controller,
    required this.onSearchChanged,
    required this.onFilterTap,
    required this.filters,
    required this.selectedFilterId,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 50),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.divider,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 22,
                      color: AppColors.heroBlueStart,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        onChanged: onSearchChanged,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Tìm bệnh án, bác sĩ, bệnh viện...',
                          hintStyle: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onFilterTap,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.tonalBlueBg,
                foregroundColor: AppColors.heroBlueStart,
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: SvgPicture.asset(
                'assets/icons/ic_filter_tune.svg',
                width: 17,
                height: 17,
                colorFilter: const ColorFilter.mode(
                  AppColors.heroBlueStart,
                  BlendMode.srcIn,
                ),
              ),
              label: const Text(
                'Lọc',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.heroBlueStart,
                  height: 1.35,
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
            itemCount: filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = filters[index];
              final isSelected = item.id == selectedFilterId;
              final bgColor = isSelected
                  ? AppColors.heroBlueStart
                  : AppColors.surfaceLight;
              final textColor = isSelected
                  ? Colors.white
                  : (item.isDangerText
                      ? AppColors.error
                      : AppColors.iceTextNavy);

              return Material(
                color: bgColor,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () => onSelectFilter(item.id),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: isSelected
                          ? null
                          : Border.all(color: AppColors.divider, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.dotColor != null) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : item.dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                        ],
                        Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                            height: 1.3,
                          ),
                        ),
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
