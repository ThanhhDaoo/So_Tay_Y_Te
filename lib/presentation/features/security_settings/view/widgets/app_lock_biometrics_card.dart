import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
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
          ? Material(
              color: AppColors.tonalBlueBg,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: onLockNow,
                borderRadius: BorderRadius.circular(999),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 38),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: AppColors.heroBlueStart,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Khóa ngay',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.heroBlueStart,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
      child: CleanCard(
        padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Toggle Face ID / Vân tay
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const PastelIconBadge(
                  svgAsset: 'assets/icons/ic_sec_face_id.svg',
                  iconColor: AppColors.primary,
                  backgroundColor: AppColors.iceAccentCream,
                  size: 44,
                  iconSize: 22,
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
                const PastelIconBadge(
                  svgAsset: 'assets/icons/ic_sec_pin_code.svg',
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
              height: 50,
              child: TextButton.icon(
                onPressed: onChangePin,
                icon: const Icon(
                  Icons.pin_outlined,
                  size: 20,
                  color: AppColors.heroBlueStart,
                ),
                label: Text(
                  state.hasPinCode
                      ? 'Đổi mã PIN 6 chữ số'
                      : 'Thiết lập mã PIN 6 chữ số',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heroBlueStart,
                    height: 1.35,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.tonalBlueBg,
                  foregroundColor: AppColors.heroBlueStart,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 16),

            // 3. Auto-lock timer dạng Segmented Pill Control
            const Text(
              'Tự động khóa ứng dụng',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTimeoutSegment(
                      label: 'TỨC THÌ',
                      isSelected:
                          state.autoLockTimeout == AutoLockTimeout.immediate,
                      onTap: () => onSelectTimeout(AutoLockTimeout.immediate),
                    ),
                  ),
                  const SizedBox(width: 4),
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
      color: isSelected ? AppColors.surfaceLight : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? AppColors.softCardShadow : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color:
                  isSelected ? AppColors.heroBlueStart : AppColors.iceTextSlate,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}
