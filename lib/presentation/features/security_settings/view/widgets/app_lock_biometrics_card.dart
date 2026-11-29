import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/security_settings_state.dart';

class AppLockBiometricsCard extends StatelessWidget {
  final SecuritySettingsState state;
  final ValueChanged<bool> onToggleBiometrics;
  final VoidCallback onChangePin;
  final ValueChanged<AutoLockTimeout> onSelectTimeout;
  final VoidCallback? onLockNow;

  const AppLockBiometricsCard({
    super.key,
    required this.state,
    required this.onToggleBiometrics,
    required this.onChangePin,
    required this.onSelectTimeout,
    this.onLockNow,
  });

  @override
  Widget build(BuildContext context) {
    return SectionContainer(
      title: 'Khóa Ứng Dụng & Sinh Trắc Học',
      iconAsset: 'assets/icons/ic_sec_app_lock_cat.svg',
      titleColor: AppColors.iceTextNavy,
      bottomSpacing: 0,
      trailing: onLockNow != null
          ? OutlinedButton.icon(
              onPressed: onLockNow,
              icon: const Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              label: const Text(
                'Khóa ngay',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(116, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                side: const BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            )
          : null,
      child: CleanCard(
        borderColor: AppColors.checkboxBorder,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Toggle Face ID / Vân tay
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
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
                    'assets/icons/ic_sec_face_id.svg',
                    width: 22,
                    height: 22,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Khóa bằng Face ID / Vân tay',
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
                        'Mở khóa nhanh khi mở ứng dụng',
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
                  value: state.isBiometricLockEnabled,
                  onChanged: onToggleBiometrics,
                  activeTrackColor: AppColors.primary,
                  activeThumbColor: Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 16),

            // 2. PIN Code Section + Outlined Button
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
                    'assets/icons/ic_sec_pin_code.svg',
                    width: 20,
                    height: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mã PIN bảo mật 6 chữ số',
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
                        'Trạng thái: ${state.maskedPin} • Dự phòng khi không dùng sinh trắc học',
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
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: onChangePin,
                icon: const Icon(
                  Icons.pin_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
                label: Text(
                  state.hasPinCode
                      ? 'Đổi mã PIN 6 chữ số'
                      : 'Thiết lập mã PIN 6 chữ số',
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
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 16),

            // 3. Auto-lock timer stacked cleanly for 360px
            const Text(
              'Tự động khóa ứng dụng',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTimeoutSegment(
                    label: 'TỨC THÌ',
                    isSelected:
                        state.autoLockTimeout == AutoLockTimeout.immediate,
                    onTap: () => onSelectTimeout(AutoLockTimeout.immediate),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTimeoutSegment(
                    label: 'SAU 1 PHÚT',
                    isSelected:
                        state.autoLockTimeout == AutoLockTimeout.oneMinute,
                    onTap: () => onSelectTimeout(AutoLockTimeout.oneMinute),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeoutSegment({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppColors.iceAccentCream : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.checkboxBorder,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.primary : AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
