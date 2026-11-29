import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/daily_health_task.dart';
import '../../../../../domain/entities/medication_popup_reminder.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khối Tiến độ thuốc & Việc cần làm hằng ngày:
/// Chữ lớn dễ đọc (>= 16px), căn lề trái, nút phụ Outlined giữ đúng quy tắc 60-30-10.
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

    return SeniorSectionBlock(
      title: 'Tiến độ thuốc & Việc cần làm',
      subtitle: 'Chạm vào từng việc bên dưới để đánh dấu hoàn thành',
      iconAsset: 'assets/icons/ic_rx_clock_schedule.svg',
      iconColor: AppColors.primary,
      trailing: SeniorLabeledIconButton(
        icon: Icons.add_rounded,
        label: 'Thêm việc',
        onTap: onAddCustomTask,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SeniorCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 64,
                            height: 64,
                            child: CircularProgressIndicator(
                              value: medicationProgress.ratio,
                              strokeWidth: 6,
                              backgroundColor: AppColors.iceAccentCream,
                              color: medicationProgress.ratio >= 1.0
                                  ? AppColors.reportTeal
                                  : AppColors.primary,
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Text(
                            '${medicationProgress.percent}%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                              color: AppColors.iceTextNavy,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tiến độ uống thuốc hôm nay',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: AppColors.iceTextSlate,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Đã uống ${medicationProgress.fractionLabel}',
                            textAlign: TextAlign.left,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                              color: AppColors.iceTextNavy,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            nextSlot != null
                                ? 'Cữ kế tiếp: ${nextSlot.slotTitle} • ${nextSlot.timeLabel}'
                                : 'Đã hoàn thành đủ các cữ thuốc trong ngày',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: nextSlot != null
                                  ? AppColors.primary
                                  : AppColors.reportTeal,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SeniorActionButton(
                  label: nextSlot != null
                      ? 'Nhắc uống thuốc (${nextSlot.slotTitle})'
                      : 'Xem lại đơn thuốc hôm nay',
                  icon: Icons.notifications_none_rounded,
                  variant: SeniorButtonVariant.secondaryOutline,
                  onPressed: onOpenMedicationPopup,
                ),
              ],
            ),
          ),
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 16),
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
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(
                          height: 1,
                          thickness: 1.5,
                          color: AppColors.divider,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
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
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: done ? AppColors.reportTeal : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: done
                          ? AppColors.reportTeal
                          : AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 20,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: done
                            ? AppColors.iceTextSlate
                            : AppColors.iceTextNavy,
                        decoration: done ? TextDecoration.lineThrough : null,
                        height: 1.4,
                      ),
                    ),
                    if (task.subtitle != null &&
                        task.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.subtitle!,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.45,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: done
                            ? AppColors.reportTealSoft
                            : AppColors.iceAccentCream,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: done
                              ? AppColors.reportTeal
                              : AppColors.iceBorderCream,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        statusText,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          color: done ? AppColors.reportTeal : AppColors.primary,
                          height: 1.4,
                        ),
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
