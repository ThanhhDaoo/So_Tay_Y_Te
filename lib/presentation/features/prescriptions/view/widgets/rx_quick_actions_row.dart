import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';

/// Hai nút thao tác nhanh xếp 2 cột cân đối, không viền 1.5px cứng, chống tràn ở 360px.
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
                  ? AppColors.tealAccent
                  : AppColors.tonalTealBg,
              foregroundColor:
                  emphasizePrimary ? Colors.white : AppColors.tealAccent,
              onPressed: onAddPrescription,
            ),
          ),
          const SizedBox(width: 12),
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
