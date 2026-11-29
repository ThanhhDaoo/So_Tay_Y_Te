import 'package:flutter/material.dart';
import '../../../../../core/config/supabase_config.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/security_settings_state.dart';

class CloudSyncCard extends StatelessWidget {
  final SecuritySettingsState state;
  final VoidCallback onSyncNow;
  final ValueChanged<bool> onToggleAutoSync;

  const CloudSyncCard({
    super.key,
    required this.state,
    required this.onSyncNow,
    required this.onToggleAutoSync,
  });

  @override
  Widget build(BuildContext context) {
    final isConfigured = SupabaseConfig.isConfigured;

    return SectionContainer(
      title: 'Đồng Bộ Đám Mây Supabase',
      icon: Icons.cloud_sync_rounded,
      iconColor: AppColors.primary,
      titleColor: AppColors.iceTextNavy,
      bottomSpacing: 0,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isConfigured ? AppColors.reportTealSoft : AppColors.iceAllergyBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isConfigured
                ? AppColors.reportTeal
                : AppColors.iceAllergyBorder,
            width: 1.5,
          ),
        ),
        child: Text(
          isConfigured ? 'RLS SECURE' : 'OFFLINE-FIRST',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isConfigured
                ? AppColors.reportTeal
                : AppColors.iceCriticalBadge,
            height: 1.35,
          ),
        ),
      ),
      child: CleanCard(
        borderColor: AppColors.checkboxBorder,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.reportTealSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.reportTeal,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.storage_rounded,
                    size: 22,
                    color: AppColors.reportTeal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cơ Sở Dữ Liệu Đám Mây PostgreSQL',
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
                        'Lần đồng bộ gần nhất: ${state.cloudSyncTimeLabel}',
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tự Động Đồng Bộ 2 Chiều',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tự cập nhật khi có kết nối mạng',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch(
                  value: state.isAutoCloudSyncEnabled,
                  onChanged: onToggleAutoSync,
                  activeTrackColor: AppColors.primary,
                  activeThumbColor: Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: state.isSyncingCloud ? null : onSyncNow,
                icon: state.isSyncingCloud
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.sync_rounded, size: 22),
                label: Text(
                  state.isSyncingCloud
                      ? 'Đang Đồng Bộ Đám Mây...'
                      : 'Đồng Bộ Ngay (2 Chiều)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                    height: 1.4,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
