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
        OutlinedButton.icon(
          onPressed: onAddMedicine,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surfaceLight,
            foregroundColor: AppColors.primary,
            minimumSize: const Size(double.infinity, 52),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(
            Icons.add_circle_outline_rounded,
            size: 22,
            color: AppColors.primary,
          ),
          label: const Text(
            'Thêm thuốc vào toa',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              height: 1.4,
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
                                child: OutlinedButton.icon(
                                  onPressed: () => onEditMedicine!(idx),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.surfaceLight,
                                    foregroundColor: AppColors.primary,
                                    minimumSize: const Size(0, 48),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    side: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  label: const Text(
                                    'Sửa thuốc',
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                            ],
                            Expanded(
                              child: OutlinedButton.icon(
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
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.surfaceLight,
                                  foregroundColor: AppColors.error,
                                  minimumSize: const Size(0, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  side: const BorderSide(
                                    color: AppColors.error,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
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
