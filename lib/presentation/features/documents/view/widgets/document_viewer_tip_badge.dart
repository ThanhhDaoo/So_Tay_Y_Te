import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class DocumentViewerTipBadge extends StatelessWidget {
  const DocumentViewerTipBadge({
    super.key,
    required this.onDismiss,
  });

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.iceAccentCream,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PastelIconBadge(
            svgAsset: 'assets/icons/ic_doc_zoom_info.svg',
            iconColor: AppColors.primary,
            backgroundColor: AppColors.surfaceLight,
            size: 44,
            iconSize: 22,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: RichText(
              textAlign: TextAlign.left,
              text: TextSpan(
                style: AppTypography.body.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.iceTextNavy,
                  height: 1.45,
                ),
                children: const [
                  TextSpan(text: 'Trình xem hỗ trợ '),
                  TextSpan(
                    text: 'Phóng to 2 ngón tay',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  TextSpan(text: ' và xem rõ '),
                  TextSpan(
                    text: 'PDF đa trang',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.checkboxBorder,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.iceTextNavy,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Ẩn',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
