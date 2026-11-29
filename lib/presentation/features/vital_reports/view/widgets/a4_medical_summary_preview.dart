import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/vital_reports_state.dart';

/// Thẻ tóm tắt Xuất Bệnh Án A4 Chuẩn Y Tế:
/// Toàn bộ cỡ chữ >= 14px - 20px dễ đọc cho người 45-70 tuổi,
/// căn lề trái nội dung lâm sàng (chỉ căn giữa quốc hiệu hành chính), viền 1.5px rõ nét.
class A4MedicalSummaryPreview extends StatelessWidget {
  final VitalReportsState state;

  const A4MedicalSummaryPreview({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: () => _showFullA4Modal(context),
      backgroundColor: AppColors.surfaceLight,
      borderColor: AppColors.checkboxBorder,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.iceDangerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.error,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/icons/ic_report_pdf_export_header.svg',
                  width: 24,
                  height: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Xuất Bệnh Án A4 Chuẩn Y Tế',
                      textAlign: TextAlign.left,
                      style: AppTypography.heading2.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hồ sơ ${state.dossierCode} • Chuẩn HL7 / FHIR',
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

          // Tóm tắt đầu tờ A4 cỡ chữ lớn >= 14px - 18px, không tràn 360px
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.divider),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/ic_report_medvault_seal.svg',
                      width: 18,
                      height: 18,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'HỆ THỐNG MEDVAULT EHR',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.reportTeal,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${state.patientName} • Máu ${state.patientBloodGroup}',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: state.hasSevereAllergy
                        ? AppColors.reportAllergyBannerBg
                        : AppColors.iceAccentCream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: state.hasSevereAllergy
                          ? AppColors.error
                          : AppColors.iceBorderCream,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    state.allergyBannerText,
                    textAlign: TextAlign.left,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: state.hasSevereAllergy
                          ? AppColors.reportAllergyTextRed
                          : AppColors.iceTextNavy,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Gồm ${state.activePrescriptions.length} đơn thuốc & ${state.recentEncounters.length} đợt khám gần nhất',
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showFullA4Modal(context),
              icon: const Icon(
                Icons.zoom_in_rounded,
                size: 22,
                color: AppColors.primary,
              ),
              label: const Text(
                'Xem bản A4',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 52),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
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
    );
  }

  void _showFullA4Modal(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.sizeOf(ctx).height * 0.88,
        decoration: const BoxDecoration(
          color: AppColors.iceBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          border: Border(
            top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bản Xem Trước Bệnh Án A4',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Vuốt hoặc chụm 2 ngón tay để phóng to trang in',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: AppColors.iceTextSlate,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, size: 20),
                    label: const Text(
                      'Đóng',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      foregroundColor: AppColors.iceTextNavy,
                      minimumSize: const Size(88, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      side: const BorderSide(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 0.9,
                maxScale: 2.8,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppLayoutTokens.screenPadding,
                    16,
                    AppLayoutTokens.screenPadding,
                    24 + bottomPadding,
                  ),
                  child: _FullA4SheetDocument(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FullA4SheetDocument extends StatelessWidget {
  final VitalReportsState state;

  const _FullA4SheetDocument({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
          // Quốc hiệu hành chính căn giữa
          const Center(
            child: Column(
              children: [
                Text(
                  'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  'Độc lập - Tự do - Hạnh phúc',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),

          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    'assets/icons/ic_report_medvault_seal.svg',
                    width: 18,
                    height: 18,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'HỆ THỐNG MEDVAULT EHR',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.reportTeal,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              Text(
                'Mã hồ sơ: ${state.dossierCode}',
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'TỔNG HỢP HỒ SƠ Y TẾ & SINH HIỆU LÂM SÀNG',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KeyValueRow(
                  label: 'Họ và tên',
                  value: state.patientName,
                  valueColor: AppColors.iceTextNavy,
                ),
                KeyValueRow(
                  label: 'Ngày sinh',
                  value: state.patientDob,
                  valueColor: AppColors.iceTextNavy,
                ),
                KeyValueRow(
                  label: 'Nhóm máu',
                  valueWidget: Text(
                    state.patientBloodGroup,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.reportZoneRed,
                      height: 1.3,
                    ),
                  ),
                ),
                KeyValueRow(
                  label: 'CCCD / BHYT',
                  value: state.patientNationalId,
                  valueColor: AppColors.iceTextNavy,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: state.hasSevereAllergy
                  ? AppColors.reportAllergyBannerBg
                  : AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: state.hasSevereAllergy
                    ? AppColors.error
                    : AppColors.iceBorderCream,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.hasSevereAllergy
                      ? 'CẢNH BÁO DỊ ỨNG THUỐC NGHIÊM TRỌNG'
                      : 'GHI NHẬN TIỀN SỬ DỊ ỨNG THUỐC / DỊ NGUYÊN',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: state.hasSevereAllergy
                        ? AppColors.reportZoneRed
                        : AppColors.primary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  state.allergyBannerText,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: state.hasSevereAllergy
                        ? AppColors.reportAllergyTextRed
                        : AppColors.iceTextNavy,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text(
            'ĐƠN THUỐC ĐANG DÙNG (${state.activePrescriptions.length})',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          for (final rx in state.activePrescriptions)
            KeyValueRow(
              label: '${rx.order} ${rx.name}',
              value: rx.dosage,
              labelColor: AppColors.iceTextNavy,
              valueColor: AppColors.iceTextSlate,
            ),
          const SizedBox(height: 24),

          const Text(
            'TÓM TẮT ĐỢT KHÁM GẦN NHẤT',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          for (final enc in state.recentEncounters)
            KeyValueRow(
              label: '${enc.date} • ${enc.diagnosis}',
              value: '${enc.facility} (${enc.resultBadge})',
              labelColor: AppColors.iceTextNavy,
              valueColor: AppColors.primary,
            ),
          const SizedBox(height: 24),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 16),

          Text(
            'Bác sĩ xác nhận: ${state.doctorName}',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.reportTeal,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            state.signatureSha256,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
