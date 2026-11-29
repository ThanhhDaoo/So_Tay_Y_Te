import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';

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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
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
                      color: AppColors.iceAccentCream,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.iceBorderCream,
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/icons/ic_prof_hipaa_lock.svg',
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        AppColors.primary,
                        BlendMode.srcIn,
                      ),
                    ),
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
        _OutlinedFullWidthActionButton(
          label: 'Xuất tóm tắt bệnh án (PDF)',
          iconAsset: 'assets/icons/ic_prof_export_pdf.svg',
          onTap: onExportPdf,
        ),
        const SizedBox(height: 12),
        _OutlinedFullWidthActionButton(
          label: 'Chia sẻ Thẻ Cấp Cứu (ICE)',
          iconAsset: 'assets/icons/ic_prof_share_qr.svg',
          onTap: onShareEmergency,
        ),
      ],
    );
  }
}

class _OutlinedFullWidthActionButton extends StatelessWidget {
  const _OutlinedFullWidthActionButton({
    required this.label,
    required this.iconAsset,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceLight,
          foregroundColor: AppColors.iceTextNavy,
          side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 20,
              height: 20,
              colorFilter: const ColorFilter.mode(
                AppColors.primary,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
