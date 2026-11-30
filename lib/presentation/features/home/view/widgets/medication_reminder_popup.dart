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
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 6,
        shadowColor: const Color(0x1A1E293B),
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
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PastelIconBadge(
                  svgAsset: 'assets/icons/ic_rx_med_bottle.svg',
                  iconColor: AppColors.primary,
                  backgroundColor: AppColors.iceAccentCream,
                  size: 48,
                  iconSize: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Đến giờ uống thuốc theo đơn',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Nhắc Uống Thuốc • ${reminder.slotTitle}',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Khung giờ: ${reminder.timeLabel}',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Divider(
              height: 1,
              thickness: 1,
              color: AppColors.divider,
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < reminder.medicines.length; i++) ...[
                    _MedCleanRow(medicine: reminder.medicines[i]),
                    if (i < reminder.medicines.length - 1)
                      const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SeniorActionButton(
                  label: 'Đã uống xong cữ này',
                  icon: Icons.check_rounded,
                  variant: SeniorButtonVariant.primary,
                  minHeight: 52,
                  onPressed: onMarkTaken,
                ),
                const SizedBox(height: 12),
                SeniorActionButton(
                  label: 'Nhắc lại sau (15 phút)',
                  icon: Icons.snooze_outlined,
                  variant: SeniorButtonVariant.secondaryOutline,
                  minHeight: 52,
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/icons/ic_prescription_pill.svg',
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    AppColors.primary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formLabel(medicine.visualType),
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            medicine.name,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Liều dùng: ${medicine.dosage}',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.reportTeal,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            medicine.mealInstruction,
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
    );
  }
}
