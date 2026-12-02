import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../viewmodel/emergency_card_state.dart';

/// Cụm 3 nút gọi khẩn cấp:
/// 1 nút chính Primary full-width (Người thân ICE) + 2 nút phụ 2 cột (Tổng đài 115 & Bác sĩ).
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
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _OutlinedIceCallButton(
                  label: hotline115.label,
                  title: hotline115.name,
                  actionLabel: 'Gọi 115',
                  accentColor: AppColors.error,
                  iconAsset: 'assets/icons/ic_siren_115.svg',
                  onTap: onCall115,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _OutlinedIceCallButton(
                  label: doctorContact.label,
                  title: doctorContact.phone.isNotEmpty
                      ? '${doctorContact.name} • ${doctorContact.phone}'
                      : doctorContact.name,
                  actionLabel: 'Gọi bác sĩ',
                  accentColor: AppColors.heroBlueStart,
                  iconAsset: 'assets/icons/ic_doctor_bag.svg',
                  onTap: onCallDoctor,
                ),
              ),
            ],
          ),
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
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.heroBlueStart,
            AppColors.heroBlueEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.heroOverlapShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      'assets/icons/ic_ice_phone_call.svg',
                      width: 21,
                      height: 21,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.label,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          contact.phone.isNotEmpty
                              ? '${contact.name} • ${contact.phone}'
                              : contact.name,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.phone_in_talk_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Gọi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
    final pastelBg = accentColor == AppColors.error
        ? AppColors.tonalCoralBg
        : AppColors.tonalBlueBg;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    PastelIconBadge(
                      svgAsset: iconAsset,
                      iconColor: accentColor,
                      backgroundColor: pastelBg,
                      size: 42,
                      iconSize: 19,
                    ),
                    const Spacer(),
                    Icon(
                      Icons.call_outlined,
                      size: 19,
                      color: accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      textAlign: TextAlign.left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.iceTextNavy,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: pastelBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        actionLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: accentColor,
                          height: 1.25,
                        ),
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
