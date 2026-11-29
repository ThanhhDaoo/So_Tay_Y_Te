import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../viewmodel/emergency_card_state.dart';

/// Cụm 3 nút gọi khẩn cấp xếp dọc 100% chiều ngang (chống tràn 360px):
/// 1 nút chính Primary (Người thân ICE) + 2 nút phụ Outlined (Tổng đài 115 & Bác sĩ).
class IceCallActionsSection extends StatelessWidget {
  final EmergencyContactInfo primaryContact;
  final EmergencyContactInfo doctorContact;
  final EmergencyContactInfo hotline115;
  final VoidCallback onCallPrimary;
  final VoidCallback onCallDoctor;
  final VoidCallback onCall115;

  const IceCallActionsSection({
    super.key,
    required this.primaryContact,
    required this.doctorContact,
    required this.hotline115,
    required this.onCallPrimary,
    required this.onCallDoctor,
    required this.onCall115,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PrimaryIceCallButton(
          contact: primaryContact,
          onTap: onCallPrimary,
        ),
        const SizedBox(height: 12),
        _OutlinedIceCallButton(
          label: hotline115.label,
          title: hotline115.name,
          actionLabel: 'Gọi 115',
          accentColor: AppColors.error,
          iconAsset: 'assets/icons/ic_siren_115.svg',
          onTap: onCall115,
        ),
        const SizedBox(height: 12),
        _OutlinedIceCallButton(
          label: doctorContact.label,
          title: doctorContact.phone.isNotEmpty
              ? '${doctorContact.name} • ${doctorContact.phone}'
              : doctorContact.name,
          actionLabel: 'Gọi bác sĩ',
          accentColor: AppColors.primary,
          iconAsset: 'assets/icons/ic_doctor_bag.svg',
          onTap: onCallDoctor,
        ),
      ],
    );
  }
}

class _PrimaryIceCallButton extends StatelessWidget {
  final EmergencyContactInfo contact;
  final VoidCallback onTap;

  const _PrimaryIceCallButton({
    required this.contact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.icePrimaryCall,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryDark,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    'assets/icons/ic_ice_phone_call.svg',
                    width: 22,
                    height: 22,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.label,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        contact.phone.isNotEmpty
                            ? '${contact.name} • ${contact.phone}'
                            : contact.name,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.phone_in_talk_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Gọi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedIceCallButton extends StatelessWidget {
  final String label;
  final String title;
  final String actionLabel;
  final Color accentColor;
  final String iconAsset;
  final VoidCallback onTap;

  const _OutlinedIceCallButton({
    required this.label,
    required this.title,
    required this.actionLabel,
    required this.accentColor,
    required this.iconAsset,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: accentColor,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accentColor == AppColors.error
                        ? AppColors.iceDangerBg
                        : AppColors.iceAccentCream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: accentColor,
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    iconAsset,
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(
                      accentColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: accentColor,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.call_outlined,
                      size: 20,
                      color: accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      actionLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
