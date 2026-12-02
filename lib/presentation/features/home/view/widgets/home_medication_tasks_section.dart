import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/daily_health_task.dart';
import '../../../../../domain/entities/medication_popup_reminder.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối Tiến độ thuốc & Việc cần làm hằng ngày phong cách Y tế thương mại:
/// Vòng tròn tiến độ sắc nét + nút Soft Tonal + checklist gọn gàng, dễ chạm.
class HomeMedicationTasksSection extends StatelessWidget {
  final TodayMedicationProgress medicationProgress;
  final List<DailyHealthTask> tasks;
  final VoidCallback onOpenMedicationPopup;
  final ValueChanged<DailyHealthTask> onToggleTask;
  final VoidCallback onAddCustomTask;

  const HomeMedicationTasksSection({
    super.key,
    required this.medicationProgress,
    required this.tasks,
    required this.onOpenMedicationPopup,
    required this.onToggleTask,
    required this.onAddCustomTask,
  });

  @override
  Widget build(BuildContext context) {
    final nextSlot = medicationProgress.nextPendingSlot;
    final isDoneAll = medicationProgress.ratio >= 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClinicalSectionHeaderRow(
          title: 'Tiến độ thuốc & Việc cần làm',
          actionLabel: 'Thêm việc',
          actionIcon: Icons.add_rounded,
          onActionTap: onAddCustomTask,
        ),
        const SizedBox(height: 12),
        SeniorCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            value: medicationProgress.ratio,
                            strokeWidth: 6,
                            backgroundColor: isDoneAll
                                ? AppColors.tonalTealBg
                                : AppColors.tonalBlueBg,
                            color: isDoneAll
                                ? AppColors.tealAccent
                                : AppColors.heroBlueStart,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Text(
                          '${medicationProgress.percent}%',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                            color: AppColors.iceTextNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tiến độ uống thuốc hôm nay',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Đã uống ${medicationProgress.fractionLabel}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            fontFeatures: [FontFeature.tabularFigures()],
                            color: AppColors.iceTextNavy,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              nextSlot != null
                                  ? Icons.access_time_filled_rounded
                                  : Icons.check_circle_rounded,
                              size: 15,
                              color: nextSlot != null
                                  ? AppColors.heroBlueStart
                                  : AppColors.tealAccent,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                nextSlot != null
                                    ? 'Cữ kế tiếp: ${nextSlot.slotTitle} • ${nextSlot.timeLabel}'
                                    : 'Đã hoàn thành đủ các cữ thuốc',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: nextSlot != null
                                      ? AppColors.heroBlueStart
                                      : AppColors.tealAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (medicationProgress.allSlots.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: medicationProgress.allSlots.map((slot) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: slot.isCompleted
                            ? AppColors.tonalTealBg
                            : AppColors.iceBackground,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            slot.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 14,
                            color: slot.isCompleted
                                ? AppColors.tealAccent
                                : AppColors.iceTextSlate,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${slot.slotTitle} (${slot.timeLabel})',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: slot.isCompleted
                                  ? AppColors.tealAccent
                                  : AppColors.iceTextSlate,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 14),
              ClinicalActionButton(
                label: nextSlot != null
                    ? 'Nhắc uống thuốc (${nextSlot.slotTitle})'
                    : 'Xem lại đơn thuốc hôm nay',
                icon: Icons.notifications_active_rounded,
                isPrimary: false,
                backgroundColor: isDoneAll
                    ? AppColors.tonalTealBg
                    : AppColors.tonalBlueBg,
                foregroundColor: isDoneAll
                    ? AppColors.tealAccent
                    : AppColors.heroBlueStart,
                onPressed: onOpenMedicationPopup,
              ),
            ],
          ),
        ),
        if (tasks.isNotEmpty) ...[
          const SizedBox(height: 12),
          SeniorCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < tasks.length; i++) ...[
                  _CleanChecklistRow(
                    task: tasks[i],
                    onTap: () => onToggleTask(tasks[i]),
                  ),
                  if (i < tasks.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.divider,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CleanChecklistRow extends StatelessWidget {
  final DailyHealthTask task;
  final VoidCallback onTap;

  const _CleanChecklistRow({
    required this.task,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    final statusText = done
        ? 'Đã xong'
        : (task.timeLabel != null && task.timeLabel!.isNotEmpty
            ? task.timeLabel!
            : 'Chờ làm');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done ? AppColors.tealAccent : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: done
                        ? AppColors.tealAccent
                        : AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: done
                            ? AppColors.iceTextSlate
                            : AppColors.iceTextNavy,
                        decoration: done ? TextDecoration.lineThrough : null,
                        height: 1.35,
                      ),
                    ),
                    if (task.subtitle != null &&
                        task.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        task.subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: done ? AppColors.tonalTealBg : AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: done ? AppColors.tealAccent : AppColors.heroBlueStart,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
