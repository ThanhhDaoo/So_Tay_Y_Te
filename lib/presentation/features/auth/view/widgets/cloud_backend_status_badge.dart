import 'package:flutter/material.dart';
import '../../../../../core/config/firebase_config.dart';
import '../../../../../core/config/supabase_config.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class CloudBackendStatusBadge extends StatelessWidget {
  const CloudBackendStatusBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final hasSupabase = SupabaseConfig.isConfigured;
    final hasFirebase = FirebaseConfig.isConfigured;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => _showBackendInfoDialog(context),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: (hasSupabase || hasFirebase)
                          ? AppColors.success
                          : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      hasSupabase
                          ? 'Supabase Cloud'
                          : hasFirebase
                              ? 'Firebase Auth'
                              : 'Local-First + Cloud Ready',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showBackendInfoDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceLight,
          surfaceTintColor: Colors.transparent,
          elevation: 6,
          shadowColor: const Color(0x1A1E293B),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              PastelIconBadge(
                icon: Icons.cloud_sync_rounded,
                iconColor: AppColors.primary,
                backgroundColor: AppColors.iceAccentCream,
                size: 44,
                iconSize: 22,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Kiến Trúc Đám Mây',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildServiceRow(
                  icon: Icons.storage_rounded,
                  name: 'Supabase PostgreSQL',
                  status: SupabaseConfig.isConfigured
                      ? 'Đang kết nối Cloud'
                      : 'Chế độ Local-First (SQLite)',
                  isOnline: SupabaseConfig.isConfigured,
                  description:
                      'Lưu trữ CSDL bệnh án, toa thuốc và các tệp đính kèm.',
                ),
                const Divider(height: 24, color: AppColors.divider),
                _buildServiceRow(
                  icon: Icons.verified_user_rounded,
                  name: 'Firebase Auth Engine',
                  status: FirebaseConfig.isConfigured
                      ? 'Firebase Production'
                      : 'Firebase Sandbox (Mã test 123456)',
                  isOnline: true,
                  description:
                      'Xử lý xác thực SMS OTP, Apple ID & Google Sign-In.',
                ),
                const Divider(height: 24, color: AppColors.divider),
                _buildServiceRow(
                  icon: Icons.shield_rounded,
                  name: 'Local-First SQLite Vault',
                  status: 'Bảo mật 100% thiết bị',
                  isOnline: true,
                  description:
                      'Mã hóa SHA-256 + Salt, truy cập tức thì khi mất mạng.',
                ),
              ],
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Đã hiểu',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildServiceRow({
    required IconData icon,
    required String name,
    required String status,
    required bool isOnline,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 22,
          color: isOnline ? AppColors.primary : AppColors.iceTextSlate,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isOnline ? AppColors.success : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                status,
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 15,
                  color: isOnline ? AppColors.primary : AppColors.iceTextSlate,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.iceTextSlate,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
