import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../viewmodel/security_settings_state.dart';

class BackupRestoreCard extends StatelessWidget {
  final SecuritySettingsState state;
  final VoidCallback onExportBackup;
  final VoidCallback onRestoreBackup;

  const BackupRestoreCard({
    super.key,
    required this.state,
    required this.onExportBackup,
    required this.onRestoreBackup,
  });

  @override
  Widget build(BuildContext context) {
    final isExporting =
        state.currentOperation == SecurityOperation.exportingBackup;
    final isRestoring =
        state.currentOperation == SecurityOperation.restoringBackup;

    return SectionContainer(
      title: 'Sao Lưu & Khôi Phục Dữ Liệu',
      iconAsset: 'assets/icons/ic_sec_backup_cat.svg',
      titleColor: AppColors.iceTextNavy,
      bottomSpacing: 0,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.reportTealSoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'FREE & PRO',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.reportTeal,
            height: 1.35,
          ),
        ),
      ),
      child: CleanCard(
        padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PastelIconBadge(
                  svgAsset: 'assets/icons/ic_sec_backup_package.svg',
                  iconColor: AppColors.reportTeal,
                  backgroundColor: AppColors.reportTealSoft,
                  size: 44,
                  iconSize: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tệp gói tin mã hóa độc lập',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sao lưu gần nhất: ${state.lastBackupTime} (${state.lastBackupSize})',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed:
                    (isExporting || isRestoring) ? null : onExportBackup,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: isExporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.download_outlined,
                        size: 22,
                        color: AppColors.primary,
                      ),
                label: const Text(
                  'Xuất Tệp Dự Phòng (.sotayyte)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed:
                    (isExporting || isRestoring) ? null : onRestoreBackup,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.iceTextNavy,
                  side: const BorderSide(
                    color: AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: isRestoring
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.restore_page_outlined,
                        size: 22,
                        color: AppColors.iceTextNavy,
                      ),
                label: const Text(
                  'Khôi phục từ tệp có sẵn',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
