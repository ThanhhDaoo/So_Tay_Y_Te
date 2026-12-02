import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Hai nút thao tác nhanh đồng bộ Sapphire Blue + Soft Tonal, chữ vừa vặn 1-2 dòng gọn gàng.
class RxQuickActionsRow extends StatelessWidget {
  final VoidCallback onAddPrescription;
  final VoidCallback onScanOcr;
  final bool emphasizePrimary;

  const RxQuickActionsRow({
    super.key,
    required this.onAddPrescription,
    required this.onScanOcr,
    this.emphasizePrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClinicalActionButton(
              label: 'Thêm đơn thuốc mới',
              icon: Icons.add_circle_outline_rounded,
              isPrimary: emphasizePrimary,
              backgroundColor: emphasizePrimary
                  ? AppColors.heroBlueStart
                  : AppColors.tonalBlueBg,
              foregroundColor:
                  emphasizePrimary ? Colors.white : AppColors.heroBlueStart,
              onPressed: onAddPrescription,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClinicalActionButton(
              label: 'Quét toa thuốc (OCR)',
              icon: Icons.document_scanner_rounded,
              isPrimary: false,
              backgroundColor: AppColors.tonalBlueBg,
              foregroundColor: AppColors.heroBlueStart,
              onPressed: onScanOcr,
            ),
          ),
        ],
      ),
    );
  }
}
