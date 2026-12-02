import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/medicine.dart';
import '../../../../common_widgets/layout/clean_card.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class MedicineInputList extends StatelessWidget {
  final List<Medicine> medicines;
  final VoidCallback onAddMedicine;
  final ValueChanged<int>? onEditMedicine;
  final ValueChanged<int>? onRemoveMedicine;

  const MedicineInputList({
    super.key,
    required this.medicines,
    required this.onAddMedicine,
    this.onEditMedicine,
    this.onRemoveMedicine,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Danh sách thuốc kê đơn',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: onAddMedicine,
          style: TextButton.styleFrom(
            backgroundColor: AppColors.tonalBlueBg,
            foregroundColor: AppColors.heroBlueStart,
            minimumSize: const Size(double.infinity, 50),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(
            Icons.add_circle_outline_rounded,
            size: 20,
            color: AppColors.heroBlueStart,
          ),
          label: const Text(
            'Thêm thuốc vào toa',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.heroBlueStart,
              height: 1.35,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (medicines.isEmpty)
          const CleanCard(
            padding: EdgeInsets.all(20),
            child: Text(
              'Chưa có loại thuốc nào được thêm.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int idx = 0; idx < medicines.length; idx++) ...[
                CleanCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PastelIconBadge(
                            icon: Icons.medication_outlined,
                            iconColor: AppColors.primary,
                            backgroundColor: AppColors.iceAccentCream,
                            size: 44,
                            iconSize: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  medicines[idx].name,
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.iceTextNavy,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${medicines[idx].dosage} • ${medicines[idx].frequency}',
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
                      const SizedBox(height: 16),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (onEditMedicine != null) ...[
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () => onEditMedicine!(idx),
                                  style: TextButton.styleFrom(
                                    backgroundColor: AppColors.tonalBlueBg,
                                    foregroundColor: AppColors.heroBlueStart,
                                    minimumSize: const Size(0, 46),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: AppColors.heroBlueStart,
                                  ),
                                  label: const Text(
                                    'Sửa thuốc',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.heroBlueStart,
                                      height: 1.3,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: TextButton.icon(
                                onPressed: () async {
                                  final confirmed =
                                      await SeniorConfirmDialog.show(
                                    context,
                                    title: 'Xóa thuốc khỏi toa?',
                                    message:
                                        'Bạn có chắc muốn xóa "${medicines[idx].name}" khỏi danh sách thuốc kê đơn không?',
                                    cancelLabel: 'Không, giữ lại',
                                    confirmLabel: 'Có, xóa đi',
                                  );
                                  if (confirmed) {
                                    onRemoveMedicine?.call(idx);
                                  }
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.tonalCoralBg,
                                  foregroundColor: AppColors.error,
                                  minimumSize: const Size(0, 46),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: AppColors.error,
                                ),
                                label: const Text(
                                  'Xóa',
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (idx < medicines.length - 1) const SizedBox(height: 16),
              ],
            ],
          ),
      ],
    );
  }
}
