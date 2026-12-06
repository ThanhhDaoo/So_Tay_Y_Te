import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/emergency_card_state.dart';

/// Thẻ Thông Tin Người Bệnh Cấp Cứu hợp nhất (1 thẻ nhìn rõ toàn bộ thông tin sống còn):
/// - Họ tên, ngày sinh/tuổi, giới tính
/// - Nhóm máu & Rh (nổi bật cỡ lớn)
/// - Cân nặng, Chiều cao, BMI
/// - Số CCCD & Số thẻ BHYT (+ nơi ĐK KCB ban đầu) có sao chép 1 chạm
/// - Cảnh báo Dị ứng (đầy đủ, không bị cắt)
/// - Bệnh nền mãn tính (đầy đủ danh sách)
/// - Thuốc đang dùng & Lưu ý đặc biệt
/// - Hiến tạng & Người liên hệ khẩn cấp (ICE)
class IceMedicalHandoverCard extends StatelessWidget {
  final EmergencyCardState state;
  final bool readOnlyLockMode;
  final VoidCallback? onEditTap;
  final VoidCallback? onCallPrimary;

  const IceMedicalHandoverCard({
    super.key,
    required this.state,
    this.readOnlyLockMode = false,
    this.onEditTap,
    this.onCallPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final patient = state.patient;
    final hasAllergy =
        patient.allergyItems.isNotEmpty || state.allergyWarning.isSevere;
    final hasBlood =
        patient.bloodType.isNotEmpty && patient.bloodType != '--';
    final isFamilyMember = patient.memberId != 'primary';

    return CleanCard(
      backgroundColor: AppColors.surfaceLight,
      borderColor: AppColors.heroBlueStart.withValues(alpha: 0.16),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header badge + nút sửa nhanh
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tonalCoralBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.medical_information_rounded,
                            size: 15,
                            color: AppColors.error,
                          ),
                          SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'THẺ CẤP CỨU Y TẾ',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.error,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isFamilyMember)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tonalBlueBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          patient.relationship.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.heroBlueStart,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (!readOnlyLockMode && onEditTap != null) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: onEditTap,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text(
                    'Sửa',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.tonalBlueBg,
                    foregroundColor: AppColors.heroBlueStart,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // 2. Định danh người bệnh: Ảnh + Họ tên + Giới tính/Tuổi + Mã hồ sơ
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: buildSafeAvatarImage(
                  imageSource: patient.avatarAsset,
                  fallbackAsset: 'assets/images/img_patient_avatar.png',
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.fullName,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: AppColors.iceTextNavy,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      patient.demographics,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                        height: 1.4,
                      ),
                    ),
                    if (patient.patientCode.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Mã hồ sơ: ${patient.patientCode}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.heroBlueStart,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Nhóm máu + Cân nặng + Chiều cao (tách ô rõ ràng, đọc trong 1 giây)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hasBlood ? AppColors.iceDangerBg : AppColors.tonalBlueBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasBlood
                    ? AppColors.error.withValues(alpha: 0.25)
                    : AppColors.heroBlueStart.withValues(alpha: 0.2),
                width: 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: hasBlood
                        ? AppColors.error
                        : AppColors.heroBlueStart,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.bloodtype_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NHÓM MÁU & YẾU TỐ RH',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: hasBlood
                              ? AppColors.iceDangerText
                              : AppColors.heroBlueStart,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            hasBlood ? patient.bloodType : 'Chưa rõ',
                            style: TextStyle(
                              fontSize: hasBlood ? 30 : 22,
                              fontWeight: FontWeight.w800,
                              color: hasBlood
                                  ? AppColors.error
                                  : AppColors.iceTextNavy,
                              height: 1.15,
                            ),
                          ),
                          if (hasBlood)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                patient.rhFactor,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.iceTextNavy,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _BiometricMetricTile(
                    icon: Icons.monitor_weight_outlined,
                    label: 'CÂN NẶNG',
                    value: patient.weight,
                    accentColor: AppColors.heroBlueStart,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _BiometricMetricTile(
                    icon: Icons.height_rounded,
                    label: 'CHIỀU CAO',
                    value: patient.height,
                    accentColor: AppColors.tealAccent,
                  ),
                ),
              ],
            ),
          ),
          if (patient.bmiText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Chỉ số BMI: ${patient.bmiText} • Hiến tạng: ${patient.organDonorStatus}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextSlate,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Hiến tạng: ${patient.organDonorStatus}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextSlate,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),

          // 4. Giấy tờ hành chính cấp cứu: Số CCCD & Số thẻ BHYT
          _SectionLabel(
            icon: Icons.badge_outlined,
            label: 'GIẤY TỜ ĐỊNH DANH & BẢO HIỂM',
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DocumentIdentityRow(
                  label: 'Số CCCD / CMND',
                  value: patient.cccdNumber,
                  emptyHint: 'Chưa cập nhật số CCCD',
                  canEdit: !readOnlyLockMode && onEditTap != null,
                  onEditTap: onEditTap,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
                _DocumentIdentityRow(
                  label: 'Số thẻ BHYT',
                  value: patient.bhytNumber,
                  subtitle: patient.bhytFacility.isNotEmpty
                      ? 'Nơi ĐK KCB: ${patient.bhytFacility}'
                      : null,
                  emptyHint: 'Chưa cập nhật thẻ BHYT',
                  canEdit: !readOnlyLockMode && onEditTap != null,
                  onEditTap: onEditTap,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. Cảnh báo DỊ ỨNG (toàn bộ, nổi bật)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: hasAllergy
                  ? AppColors.tonalCoralBg
                  : AppColors.reportTealSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasAllergy
                    ? AppColors.error.withValues(alpha: 0.35)
                    : AppColors.reportTeal.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      hasAllergy
                          ? Icons.warning_amber_rounded
                          : Icons.verified_user_outlined,
                      size: 21,
                      color: hasAllergy
                          ? AppColors.error
                          : AppColors.reportTeal,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hasAllergy
                            ? 'CẢNH BÁO DỊ ỨNG (KHÔNG ĐƯỢC DÙNG)'
                            : 'DỊ ỨNG THUỐC & DỊ NGUYÊN',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: hasAllergy
                              ? AppColors.error
                              : AppColors.reportTeal,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (hasAllergy) ...[
                  if (patient.allergyItems.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: patient.allergyItems
                          .map(
                            (item) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.error.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                item,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    )
                  else
                    Text(
                      state.allergyWarning.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                ] else
                  const Text(
                    'Chưa ghi nhận dị ứng thuốc, thực phẩm hay dị nguyên.',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 6. Bệnh nền mãn tính (toàn bộ danh sách)
          _SectionLabel(
            icon: Icons.favorite_border_rounded,
            label: 'BỆNH NỀN MÃN TÍNH (${state.chronicConditions.length})',
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: state.chronicConditions.isEmpty
                ? const Text(
                    'Chưa ghi nhận bệnh nền mãn tính.',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextSlate,
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: state.chronicConditions
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.heroBlueStart
                                    .withValues(alpha: 0.22),
                              ),
                            ),
                            child: Text(
                              c.title,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.iceTextNavy,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),

          // 7. Thuốc đang dùng & Lưu ý đặc biệt (nếu có)
          if (patient.activeMedications.isNotEmpty) ...[
            const SizedBox(height: 14),
            _SectionLabel(
              icon: Icons.medication_outlined,
              label:
                  'THUỐC ĐANG SỬ DỤNG (${patient.activeMedications.length})',
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.tonalBlueBg.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < patient.activeMedications.length; i++) ...[
                    Text(
                      '• ${patient.activeMedications[i]}',
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    if (i < patient.activeMedications.length - 1)
                      const SizedBox(height: 4),
                  ],
                ],
              ),
            ),
          ],

          if (patient.specialHistoryNote.isNotEmpty) ...[
            const SizedBox(height: 14),
            _SectionLabel(
              icon: Icons.note_alt_outlined,
              label: 'LƯU Ý ĐẶC BIỆT CHO NHÂN VIÊN Y TẾ',
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.iceAllergyBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.iceAllergyBorder),
              ),
              child: Text(
                patient.specialHistoryNote,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.45,
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // 8. Người thân liên hệ khẩn cấp (ICE) hiển thị rõ ngay trên thẻ
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.tonalBlueBg,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.contact_phone_outlined,
                    size: 20,
                    color: AppColors.heroBlueStart,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.primaryContact.label,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextSlate,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        state.primaryContact.phone.isNotEmpty
                            ? state.primaryContact.phone
                            : state.primaryContact.name,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.primaryContact.phone.isNotEmpty &&
                    onCallPrimary != null)
                  TextButton(
                    onPressed: onCallPrimary,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.heroBlueStart,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'Gọi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BiometricMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _BiometricMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.iceTextNavy,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionLabel({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.heroBlueStart),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.heroBlueStart,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _DocumentIdentityRow extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final String emptyHint;
  final bool canEdit;
  final VoidCallback? onEditTap;

  const _DocumentIdentityRow({
    required this.label,
    required this.value,
    this.subtitle,
    required this.emptyHint,
    this.canEdit = false,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextSlate,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                hasValue ? value : emptyHint,
                style: TextStyle(
                  fontSize: hasValue ? 18 : 15,
                  fontWeight: hasValue ? FontWeight.w800 : FontWeight.w500,
                  color: hasValue
                      ? AppColors.iceTextNavy
                      : AppColors.iceTextSlate,
                  letterSpacing: hasValue ? 0.5 : 0,
                ),
              ),
              if (hasValue && subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (hasValue)
          IconButton(
            tooltip: 'Sao chép $label',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('Đã sao chép $label: $value'),
                      backgroundColor: AppColors.primary,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              }
            },
            icon: const Icon(
              Icons.copy_rounded,
              size: 20,
              color: AppColors.heroBlueStart,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.tonalBlueBg,
              minimumSize: const Size(40, 40),
            ),
          )
        else if (canEdit && onEditTap != null)
          TextButton(
            onPressed: onEditTap,
            style: TextButton.styleFrom(
              backgroundColor: AppColors.tonalBlueBg,
              foregroundColor: AppColors.heroBlueStart,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            child: const Text(
              'Bổ sung',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}
