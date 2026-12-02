import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/medication_popup_reminder.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Popup nhắc uống thuốc chuẩn Modern Healthcare UI cho người lớn tuổi:
/// Bề mặt trắng sạch, bo góc 16px, đổ bóng siêu mịn, icon nền pastel, không viền cứng,
/// 1 nút Primary CTA "Đã uống xong cữ này" và 1 nút Outlined "Nhắc lại sau (15 phút)".
class MedicationReminderPopup extends StatelessWidget {
  final MedicationPopupReminder reminder;
  final VoidCallback onMarkTaken;
  final VoidCallback onSnoozeLater;

  const MedicationReminderPopup({
    super.key,
    required this.reminder,
    required this.onMarkTaken,
    required this.onSnoozeLater,
  });

  static Future<void> show(
    BuildContext context, {
    required MedicationPopupReminder reminder,
    required VoidCallback onMarkTaken,
    required VoidCallback onSnoozeLater,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 8,
        shadowColor: const Color(0x1E0F172A),
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        child: MedicationReminderPopup(
          reminder: reminder,
          onMarkTaken: () {
            Navigator.of(ctx).pop();
            onMarkTaken();
          },
          onSnoozeLater: () {
            Navigator.of(ctx).pop();
            onSnoozeLater();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.heroBlueDeep,
                  AppColors.heroBlueStart,
                  AppColors.heroBlueEnd,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Khung giờ: ${reminder.timeLabel}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: onSnoozeLater,
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: SvgPicture.asset(
                        'assets/icons/ic_rx_med_bottle.svg',
                        width: 22,
                        height: 22,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nhắc Uống Thuốc • ${reminder.slotTitle}',
                            textAlign: TextAlign.left,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Đến giờ uống thuốc theo đơn',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.88),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < reminder.medicines.length; i++) ...[
                    _MedCleanRow(medicine: reminder.medicines[i]),
                    if (i < reminder.medicines.length - 1)
                      const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SeniorActionButton(
                  label: 'Đã uống xong cữ này',
                  icon: Icons.check_circle_outline_rounded,
                  variant: SeniorButtonVariant.primary,
                  minHeight: 50,
                  onPressed: onMarkTaken,
                ),
                const SizedBox(height: 10),
                SeniorActionButton(
                  label: 'Nhắc lại sau (15 phút)',
                  icon: Icons.snooze_rounded,
                  variant: SeniorButtonVariant.softTonal,
                  minHeight: 48,
                  onPressed: onSnoozeLater,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MedCleanRow extends StatelessWidget {
  final PopupMedicineDetail medicine;

  const _MedCleanRow({required this.medicine});

  String _formLabel(PillVisualType type) {
    switch (type) {
      case PillVisualType.capsule:
        return 'Viên nang';
      case PillVisualType.sachet:
        return 'Gói uống';
      case PillVisualType.syrupBottle:
        return 'Dung dịch';
      case PillVisualType.tablet:
        return 'Viên nén';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.divider.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_prescription_pill.svg',
                      width: 15,
                      height: 15,
                      colorFilter: const ColorFilter.mode(
                        AppColors.heroBlueStart,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formLabel(medicine.visualType),
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.heroBlueStart,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.tonalTealBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Liều dùng: ${medicine.dosage}',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.reportTeal,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            medicine.name,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            medicine.mealInstruction,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
