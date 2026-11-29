import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Hai nút thao tác nhanh xếp dọc rộng rãi 100% chiều ngang, cao 52px, chống cắt chữ trên màn hình 360px.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (emphasizePrimary)
          ElevatedButton.icon(
            onPressed: onAddPrescription,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 52),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              size: 24,
              color: Colors.white,
            ),
            label: const Text(
              'Thêm đơn thuốc mới',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Colors.white,
                height: 1.4,
              ),
            ),
          )
        else
          OutlinedButton.icon(
            onPressed: onAddPrescription,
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
              size: 24,
              color: AppColors.primary,
            ),
            label: const Text(
              'Thêm đơn thuốc mới',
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
        OutlinedButton.icon(
          onPressed: onScanOcr,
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
            Icons.document_scanner_outlined,
            size: 24,
            color: AppColors.primary,
          ),
          label: const Text(
            'Quét đơn thuốc bằng AI (OCR)',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
