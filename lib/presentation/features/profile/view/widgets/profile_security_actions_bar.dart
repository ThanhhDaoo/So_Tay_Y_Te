import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class ProfileSecurityActionsBar extends StatelessWidget {
  const ProfileSecurityActionsBar({
    super.key,
    required this.isEditLocked,
    required this.onToggleLock,
    required this.onExportPdf,
    required this.onShareEmergency,
  });

  final bool isEditLocked;
  final VoidCallback onToggleLock;
  final VoidCallback onExportPdf;
  final VoidCallback onShareEmergency;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CleanCard(
          padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PastelIconBadge(
                    svgAsset: 'assets/icons/ic_prof_hipaa_lock.svg',
                    iconColor: AppColors.primary,
                    backgroundColor: AppColors.iceAccentCream,
                    size: 44,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bảo vệ chỉnh sửa hồ sơ',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEditLocked
                              ? 'Hồ sơ đang được khóa để tránh bấm nhầm.'
                              : 'Đang mở khóa cho phép cập nhật thông tin.',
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
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: onToggleLock,
                  icon: Icon(
                    isEditLocked
                        ? Icons.lock_open_rounded
                        : Icons.lock_outline_rounded,
                    size: 22,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    isEditLocked
                        ? 'Mở khóa để chỉnh sửa'
                        : 'Khóa chỉnh sửa hồ sơ',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _OutlinedGridActionButton(
                  label: 'Xuất PDF',
                  iconAsset: 'assets/icons/ic_prof_export_pdf.svg',
                  onTap: onExportPdf,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OutlinedGridActionButton(
                  label: 'Thẻ khẩn cấp',
                  iconAsset: 'assets/icons/ic_prof_share_qr.svg',
                  onTap: onShareEmergency,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OutlinedGridActionButton extends StatelessWidget {
  const _OutlinedGridActionButton({
    required this.label,
    required this.iconAsset,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceLight,
        foregroundColor: AppColors.iceTextNavy,
        minimumSize: const Size(double.infinity, 56),
        side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconAsset,
            width: 22,
            height: 22,
            colorFilter: const ColorFilter.mode(
              AppColors.primary,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
