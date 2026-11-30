import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../viewmodel/timeline_state.dart';

/// Thẻ hiển thị một đợt khám / tiêm chủng trên Dòng Thời Gian Bệnh Án:
/// Bo góc 16px, viền 1.5px rõ nét, không đổ bóng mờ, cỡ chữ >= 16px, nút bấm >= 48px có nhãn chữ.
class TimelineRecordCard extends StatelessWidget {
  final TimelineRecordItem record;
  final VoidCallback onOpenDetail;
  final VoidCallback? onViewPrescription;
  final VoidCallback? onViewAllDocs;

  const TimelineRecordCard({
    super.key,
    required this.record,
    required this.onOpenDetail,
    this.onViewPrescription,
    this.onViewAllDocs,
  });

  bool get _hasSecondaryDetails =>
      (record.diagnosis != null &&
          (record.diagnosis!.description?.trim().isNotEmpty ?? false)) ||
      record.attachedDocs.isNotEmpty ||
      record.prescription != null ||
      record.vaccines.isNotEmpty ||
      record.hospitalFee != null;

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      onTap: onOpenDetail,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDateAndStatusRow(),
          const SizedBox(height: 8),
          Text(
            record.title,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          _buildFacilityLine(),
          if (record.diagnosis != null &&
              record.diagnosis!.title.trim().isNotEmpty &&
              record.diagnosis!.title.trim() != record.title.trim()) ...[
            const SizedBox(height: 8),
            Text(
              record.diagnosis!.title,
              textAlign: TextAlign.left,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextNavy,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 16),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildDateAndStatusRow() {
    final (badgeBg, badgeText) = switch (record.statusStyle) {
      TimelineStatusStyle.highlightCream => (
        AppColors.iceAccentCream,
        AppColors.primary,
      ),
      TimelineStatusStyle.neutralSoft => (
        AppColors.iceBackground,
        AppColors.iceTextSlate,
      ),
      TimelineStatusStyle.mutedChip => (
        AppColors.iceAccentCream,
        AppColors.iceTextNavy,
      ),
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: record.spineDotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                record.dateLabel,
                textAlign: TextAlign.left,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            record.statusLabel,
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: badgeText,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFacilityLine() {
    final hasSubtitle = record.facilitySubtitle.trim().isNotEmpty;
    final displayText = hasSubtitle
        ? '${record.facilityName} • ${record.facilitySubtitle}'
        : record.facilityName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: SvgPicture.asset(
            record.facilityIconAsset,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(
              AppColors.iceTextSlate,
              BlendMode.srcIn,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            displayText,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (record.prescription != null ||
            record.attachedDocs.isNotEmpty ||
            record.vaccines.isNotEmpty ||
            _hasSecondaryDetails) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (record.prescription != null)
                _RecordActionOutlineButton(
                  icon: Icons.medication_outlined,
                  label: 'Toa thuốc',
                  onTap: onViewPrescription ?? onOpenDetail,
                ),
              if (record.attachedDocs.isNotEmpty)
                _RecordActionOutlineButton(
                  icon: Icons.attach_file_rounded,
                  label: '${record.attachedDocs.length} tài liệu',
                  onTap: onViewAllDocs ?? onOpenDetail,
                ),
              if (record.vaccines.isNotEmpty)
                _RecordActionOutlineButton(
                  icon: Icons.vaccines_outlined,
                  label: '${record.vaccines.length} mũi tiêm',
                  onTap: () => _showQuickSummarySheet(context),
                ),
              if (_hasSecondaryDetails)
                _RecordActionOutlineButton(
                  icon: Icons.visibility_outlined,
                  label: 'Xem nhanh',
                  onTap: () => _showQuickSummarySheet(context),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        OutlinedButton.icon(
          onPressed: onOpenDetail,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surfaceLight,
            foregroundColor: AppColors.primary,
            minimumSize: const Size(double.infinity, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(
            Icons.arrow_forward_rounded,
            size: 20,
            color: AppColors.primary,
          ),
          label: const Text(
            'Xem chi tiết bệnh án',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  void _showQuickSummarySheet(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          bottomPadding + 24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.iceBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.dateLabel,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        record.title,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(0, 48),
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
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.iceTextNavy,
                  ),
                  label: const Text(
                    'Đóng',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CleanCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KeyValueRow(
                            label: 'Cơ sở y tế',
                            value: record.facilityName,
                          ),
                          if (record.facilitySubtitle.trim().isNotEmpty)
                            KeyValueRow(
                              label: 'Khoa / Bác sĩ',
                              value: record.facilitySubtitle,
                            ),
                          KeyValueRow(
                            label: 'Trạng thái',
                            value: record.statusLabel,
                          ),
                          if (record.hospitalFee != null)
                            KeyValueRow(
                              label: 'Viện phí',
                              value: record.hospitalFee!,
                              valueWeight: FontWeight.w700,
                            ),
                        ],
                      ),
                    ),
                    if (record.diagnosis != null) ...[
                      const SizedBox(height: 16),
                      CleanCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.diagnosis!.sectionTitle,
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextSlate,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              record.diagnosis!.title,
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            if (record.diagnosis!.description != null &&
                                record.diagnosis!.description!
                                    .trim()
                                    .isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                record.diagnosis!.description!,
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  height: 1.45,
                                  color: AppColors.iceTextSlate,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (record.prescription != null) ...[
                      const SizedBox(height: 16),
                      CleanCard(
                        onTap: () {
                          Navigator.pop(ctx);
                          (onViewPrescription ?? onOpenDetail)();
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const PastelIconBadge(
                                  svgAsset:
                                      'assets/icons/ic_prescription_pill.svg',
                                  iconColor: AppColors.primary,
                                  backgroundColor: AppColors.iceAccentCream,
                                  size: 44,
                                  iconSize: 22,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        record.prescription!.title,
                                        textAlign: TextAlign.left,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.iceTextNavy,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        record.prescription!.subtitle,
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
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                (onViewPrescription ?? onOpenDetail)();
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surfaceLight,
                                foregroundColor: AppColors.primary,
                                minimumSize: const Size(double.infinity, 48),
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.medication_outlined,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              label: const Text(
                                'Xem đơn thuốc',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (record.vaccines.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      CleanCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vắc xin đã tiêm',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            for (int i = 0; i < record.vaccines.length; i++) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: SvgPicture.asset(
                                      'assets/icons/ic_vaccine_shield.svg',
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      record.vaccines[i],
                                      textAlign: TextAlign.left,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.iceTextNavy,
                                        height: 1.45,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (i < record.vaccines.length - 1)
                                const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (record.attachedDocs.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      CleanCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tài liệu đính kèm (${record.attachedDocs.length})',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 112,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: record.attachedDocs.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 16),
                                itemBuilder: (context, index) {
                                  final doc = record.attachedDocs[index];
                                  return SizedBox(
                                    width: 128,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Container(
                                            height: 76,
                                            width: 128,
                                            color: AppColors.iceBackground,
                                            child: _buildDocImage(
                                              doc.imageAsset,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          doc.title,
                                          textAlign: TextAlign.left,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.iceTextNavy,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                (onViewAllDocs ?? onOpenDetail)();
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surfaceLight,
                                foregroundColor: AppColors.primary,
                                minimumSize: const Size(double.infinity, 48),
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.folder_open_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              label: const Text(
                                'Mở kho tài liệu',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  onOpenDetail();
                },
                icon: const Icon(
                  Icons.open_in_new_rounded,
                  size: 22,
                  color: Colors.white,
                ),
                label: const Text(
                  'Mở Hồ Sơ Bệnh Án Đầy Đủ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover);
    }
    try {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    } catch (_) {}
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(path, fit: BoxFit.cover);
    }
    return const Center(
      child: Icon(
        Icons.description_outlined,
        color: AppColors.primary,
        size: 28,
      ),
    );
  }
}

class _RecordActionOutlineButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _RecordActionOutlineButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceLight,
        foregroundColor: AppColors.iceTextNavy,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: Icon(icon, size: 20, color: AppColors.primary),
      label: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.iceTextNavy,
          height: 1.4,
        ),
      ),
    );
  }
}
