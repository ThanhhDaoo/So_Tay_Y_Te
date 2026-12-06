import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../viewmodel/emergency_card_state.dart';

/// Thẻ Thông Tin Người Bệnh Cấp Cứu chuẩn Long Châu / Apple Medical ID:
/// - 1 thẻ trắng thống nhất, không lồng khung xám rối mắt
/// - Header xanh Sapphire hiển thị định danh người bệnh & nút Sửa gọn
/// - Dải 3 cột phẳng (Nhóm máu • Cân nặng • Chiều cao) tách bằng đường kẻ mảnh
/// - Các dòng thông tin hành chính & lâm sàng phân tách bằng divider 1px sắc nét
/// - Chỉ dùng nền cảnh báo đỏ dịu khi thực sự có dị ứng cần lưu ý.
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

  static const Color _hairline = Color(0xFFEEF2F6);

  @override
  Widget build(BuildContext context) {
    final p = state.patient;
    final hasBlood = p.bloodType.isNotEmpty && p.bloodType != '--';
    final hasAllergy =
        p.allergyItems.isNotEmpty || state.allergyWarning.isSevere;
    final isFamily = p.memberId != 'primary';
    final organText = p.organDonorStatus == 'ĐÃ ĐĂNG KÝ'
        ? 'Đã đăng ký'
        : 'Chưa đăng ký';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.heroOverlapShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header xanh Sapphire kiểu Thẻ Y Tế điện tử
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.heroBlueDeep,
                    AppColors.heroBlueStart,
                    AppColors.heroBlueEnd,
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          isFamily
                              ? 'THẺ Y TẾ • ${p.relationship.toUpperCase()}'
                              : 'THẺ Y TẾ CÁ NHÂN (ICE)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.9),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      if (!readOnlyLockMode && onEditTap != null)
                        Material(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            onTap: onEditTap,
                            borderRadius: BorderRadius.circular(999),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Chỉnh sửa',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.55),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: buildSafeAvatarImage(
                            imageSource: p.avatarAsset,
                            fallbackAsset:
                                'assets/images/img_patient_avatar.png',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.fullName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              p.demographics,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.88),
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 2. Dải 3 chỉ số sống còn phẳng (Nhóm máu | Cân nặng | Chiều cao)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _FlatVitalCell(
                        label: 'Nhóm máu',
                        value: hasBlood ? p.bloodType : 'Chưa rõ',
                        subLabel: hasBlood ? p.rhFactor : null,
                        valueColor:
                            hasBlood ? AppColors.error : AppColors.iceTextSlate,
                        isLarge: hasBlood,
                      ),
                    ),
                    const VerticalDivider(width: 1, thickness: 1, color: _hairline),
                    Expanded(
                      child: _FlatVitalCell(
                        label: 'Cân nặng',
                        value: p.weight,
                        subLabel: p.bmiText.isNotEmpty ? 'BMI ${p.bmiText.split(' ').first}' : null,
                        valueColor: AppColors.iceTextNavy,
                      ),
                    ),
                    const VerticalDivider(width: 1, thickness: 1, color: _hairline),
                    Expanded(
                      child: _FlatVitalCell(
                        label: 'Chiều cao',
                        value: p.height,
                        valueColor: AppColors.iceTextNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: _hairline),

            // 3. Dải cảnh báo DỊ ỨNG (nổi bật chỉ khi có dị ứng; gọn phẳng nếu an toàn)
            if (hasAllergy)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  color: AppColors.tonalCoralBg,
                  border: Border(
                    left: BorderSide(color: AppColors.error, width: 4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Dị ứng cần tránh',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (p.allergyItems.isNotEmpty)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: p.allergyItems
                            .map(
                              (item) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 15,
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
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
              )
            else
              _FlatInfoRow(
                label: 'Dị ứng',
                value: 'Không ghi nhận',
                valueColor: AppColors.reportTeal,
              ),
            const Divider(height: 1, thickness: 1, color: _hairline),

            // 4. Giấy tờ hành chính: CCCD & Thẻ BHYT
            _FlatCopyableRow(
              label: 'Số CCCD',
              value: p.cccdNumber,
              emptyText: 'Chưa cập nhật',
              canEdit: !readOnlyLockMode && onEditTap != null,
              onEditTap: onEditTap,
            ),
            const Divider(height: 1, thickness: 1, color: _hairline),
            _FlatCopyableRow(
              label: 'Thẻ BHYT',
              value: p.bhytNumber,
              subtitle: p.bhytFacility.isNotEmpty ? p.bhytFacility : null,
              emptyText: 'Chưa cập nhật',
              canEdit: !readOnlyLockMode && onEditTap != null,
              onEditTap: onEditTap,
            ),
            const Divider(height: 1, thickness: 1, color: _hairline),

            // 5. Bệnh nền mãn tính
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bệnh nền mãn tính',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextSlate,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (state.chronicConditions.isEmpty)
                    const Text(
                      'Không ghi nhận',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: state.chronicConditions
                          .map(
                            (c) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tonalBlueBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                c.title,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.heroBlueDeep,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),
            ),

            // 6. Thuốc đang dùng (chỉ hiện khi có)
            if (p.activeMedications.isNotEmpty) ...[
              const Divider(height: 1, thickness: 1, color: _hairline),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Thuốc đang sử dụng',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextSlate,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (int i = 0; i < p.activeMedications.length; i++) ...[
                      Text(
                        '• ${p.activeMedications[i]}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      if (i < p.activeMedications.length - 1)
                        const SizedBox(height: 3),
                    ],
                  ],
                ),
              ),
            ],

            // 7. Lưu ý đặc biệt (chỉ hiện khi có)
            if (p.specialHistoryNote.isNotEmpty) ...[
              const Divider(height: 1, thickness: 1, color: _hairline),
              Container(
                width: double.infinity,
                color: AppColors.iceAllergyBg,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lưu ý đặc biệt cho bác sĩ',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.amberAccent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.specialHistoryNote,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 1, thickness: 1, color: _hairline),

            // 8. Hiến tạng & Liên hệ khẩn cấp (ICE)
            _FlatInfoRow(
              label: 'Hiến tạng',
              value: organText,
            ),
            const Divider(height: 1, thickness: 1, color: _hairline),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Liên hệ khẩn cấp (ICE)',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          state.primaryContact.phone.isNotEmpty
                              ? state.primaryContact.phone
                              : state.primaryContact.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.iceTextNavy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.primaryContact.phone.isNotEmpty &&
                      onCallPrimary != null)
                    TextButton.icon(
                      onPressed: onCallPrimary,
                      icon: const Icon(Icons.call_rounded, size: 16),
                      label: const Text(
                        'Gọi',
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatVitalCell extends StatelessWidget {
  final String label;
  final String value;
  final String? subLabel;
  final Color valueColor;
  final bool isLarge;

  const _FlatVitalCell({
    required this.label,
    required this.value,
    this.subLabel,
    required this.valueColor,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isLarge ? 24 : 18.5,
              fontWeight: FontWeight.w800,
              color: valueColor,
              height: 1.15,
            ),
          ),
          if (subLabel != null && subLabel!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subLabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextSlate,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FlatInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _FlatInfoRow({
    required this.label,
    required this.value,
    this.valueColor = AppColors.iceTextNavy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlatCopyableRow extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final String emptyText;
  final bool canEdit;
  final VoidCallback? onEditTap;

  const _FlatCopyableRow({
    required this.label,
    required this.value,
    this.subtitle,
    required this.emptyText,
    this.canEdit = false,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  hasValue ? value : emptyText,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: hasValue ? 16 : 14.5,
                    fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
                    color: hasValue
                        ? AppColors.iceTextNavy
                        : AppColors.iceTextSlate,
                  ),
                ),
                if (hasValue && subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextSlate,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasValue) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: () async {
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
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(
                  Icons.copy_rounded,
                  size: 17,
                  color: AppColors.heroBlueStart,
                ),
              ),
            ),
          ] else if (canEdit && onEditTap != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: onEditTap,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Chỉnh sửa',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heroBlueStart,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
