import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/profile_state.dart';

class ProfilePatientHeroCard extends StatelessWidget {
  const ProfilePatientHeroCard({
    super.key,
    required this.profile,
    this.isPrimary = true,
    this.onEditTap,
    this.onDeleteTap,
    this.onPickAvatar,
  });

  final MemberMedicalProfile profile;
  final bool isPrimary;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onPickAvatar;

  @override
  Widget build(BuildContext context) {
    final cleanRegion = (profile.region.isNotEmpty &&
            !profile.region.contains('@') &&
            profile.region != 'Chưa cập nhật')
        ? profile.region
        : 'Chưa cập nhật';
    final hasIceContact =
        profile.contact.isNotEmpty && !profile.contact.contains('@');

    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.heroCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isPrimary
                  ? 'HỒ SƠ GỐC'
                  : 'THÀNH VIÊN • ${profile.relationship.toUpperCase()}',
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.iceBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: buildSafeAvatarImage(
                    imageSource: profile.heroImageAsset,
                    fallbackAsset:
                        'assets/images/img_profile_hero_portrait.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            profile.fullName,
                            textAlign: TextAlign.left,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.iceTextNavy,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SvgPicture.asset(
                          'assets/icons/ic_prof_verified_user.svg',
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mã hồ sơ: ${profile.recordCode}',
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ngày sinh: ${profile.dob}',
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
          if (onEditTap != null || onPickAvatar != null) ...[
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onEditTap != null)
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onEditTap,
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.heroBlueStart,
                        ),
                        label: const Text(
                          'Sửa thông tin',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.heroBlueStart,
                            height: 1.3,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.tonalBlueBg,
                          foregroundColor: AppColors.heroBlueStart,
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  if (onEditTap != null && onPickAvatar != null)
                    const SizedBox(width: 10),
                  if (onPickAvatar != null)
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onPickAvatar,
                        icon: const Icon(
                          Icons.photo_camera_outlined,
                          size: 18,
                          color: AppColors.iceTextNavy,
                        ),
                        label: const Text(
                          'Đổi ảnh',
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.iceTextNavy,
                            height: 1.3,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.iceBackground,
                          foregroundColor: AppColors.iceTextNavy,
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (!isPrimary && onDeleteTap != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: TextButton.icon(
                onPressed: onDeleteTap,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: AppColors.error,
                ),
                label: const Text(
                  'Xóa hồ sơ thành viên này',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                    height: 1.35,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.tonalCoralBg,
                  foregroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => _showAdministrativeDetailsSheet(
              context,
              cleanRegion: cleanRegion,
              hasIceContact: hasIceContact,
            ),
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${profile.bhytStatus} • $cleanRegion',
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextSlate,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Chi tiết',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.heroBlueStart,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.heroBlueStart,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAdministrativeDetailsSheet(
    BuildContext context, {
    required String cleanRegion,
    required bool hasIceContact,
  }) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          bottomPadding + 24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.iceBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Text(
                      'Thông tin hành chính & BHYT',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text(
                      'Đóng',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.tonalBlueBg,
                      foregroundColor: AppColors.heroBlueStart,
                      minimumSize: const Size(80, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                profile.fullName,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.iceTextSlate,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              CleanCard(
                child: Column(
                  children: [
                    KeyValueRow(label: 'Mã hồ sơ', value: profile.recordCode),
                    KeyValueRow(
                      label: 'Vai trò hồ sơ',
                      value: isPrimary ? 'Hồ sơ gốc' : profile.relationship,
                    ),
                    KeyValueRow(label: 'Ngày sinh', value: profile.dob),
                    KeyValueRow(label: 'Giới tính', value: profile.gender),
                    KeyValueRow(
                      label: 'Số CCCD',
                      value: profile.cccdNumber.isNotEmpty
                          ? profile.cccdNumber
                          : 'Chưa cập nhật',
                    ),
                    KeyValueRow(
                      label: 'Số thẻ BHYT',
                      value: profile.bhytNumber.isNotEmpty
                          ? profile.bhytNumber
                          : 'Chưa liên kết',
                    ),
                    if (profile.bhytFacility.isNotEmpty)
                      KeyValueRow(
                        label: 'Nơi ĐK KCB ban đầu',
                        value: profile.bhytFacility,
                      ),
                    KeyValueRow(label: 'Khu vực sinh sống', value: cleanRegion),
                    KeyValueRow(
                      label: 'Liên hệ khẩn cấp (ICE)',
                      value: hasIceContact ? profile.contact : 'Chưa cập nhật',
                    ),
                  ],
                ),
              ),
              if (onEditTap != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      onEditTap!();
                    },
                    icon: const Icon(Icons.edit_outlined, size: 22),
                    label: const Text(
                      'Chỉnh sửa thông tin hồ sơ',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
