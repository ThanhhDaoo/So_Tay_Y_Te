import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Khung Lưu ý đặc biệt về tiền sử bệnh chuẩn Trợ năng cho người lớn tuổi:
/// Nền trắng sạch, bo góc 16px, viền rõ nét 1.5px, không đổ bóng mờ, cỡ chữ >= 16px.
class SpecialHistoryNoticeCard extends StatelessWidget {
  final String customNote;
  final List<String> allergies;
  final List<String> chronicConditions;
  final ValueChanged<String> onSaveNote;

  const SpecialHistoryNoticeCard({
    super.key,
    required this.customNote,
    required this.allergies,
    required this.chronicConditions,
    required this.onSaveNote,
  });

  String _effectiveDisplayNote() {
    if (customNote.trim().isNotEmpty) {
      return customNote.trim();
    }
    final parts = <String>[];
    if (allergies.isNotEmpty) {
      parts.add(
        'Dị ứng cần báo bác sĩ trước khi kê đơn: ${allergies.join(", ")}.',
      );
    }
    if (chronicConditions.isNotEmpty) {
      parts.add('Bệnh nền đang điều trị: ${chronicConditions.join(", ")}.');
    }
    if (parts.isEmpty) {
      return 'Chưa có lưu ý đặc biệt nào. Bấm nút bên dưới để lưu thông tin dị ứng thuốc, phẫu thuật cũ hoặc lời dặn quan trọng khi đi khám.';
    }
    return parts.join('\n');
  }

  Future<void> _openEditDialog(BuildContext context) async {
    final ctrl = TextEditingController(
      text: customNote.trim().isNotEmpty ? customNote.trim() : '',
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        title: const Text(
          'Lưu Ý Đặc Biệt Về Tiền Sử Bệnh',
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          autofocus: true,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextNavy,
            height: 1.45,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceLight,
            hintText:
                'VD: Dị ứng kháng sinh Penicillin, từng đặt stent mạch vành năm 2023, đang dùng thuốc chống đông máu...',
            hintStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
            contentPadding: const EdgeInsets.all(16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  final next = ctrl.text.trim();
                  Navigator.pop(ctx);
                  onSaveNote(next);
                },
                icon: const Icon(
                  Icons.check_rounded,
                  size: 22,
                  color: Colors.white,
                ),
                label: const Text(
                  'Lưu lưu ý',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.iceTextNavy,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  side: const BorderSide(
                    color: AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(
                  Icons.close_rounded,
                  size: 22,
                  color: AppColors.iceTextNavy,
                ),
                label: const Text(
                  'Đóng lại',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.iceCriticalBadge,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SvgPicture.asset(
                  'assets/icons/ic_prof_allergy_alert.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    AppColors.iceCriticalBadge,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'LƯU Ý ĐẶC BIỆT KHI KHÁM BỆNH',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceCriticalBadge,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.iceAllergyBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.iceAllergyBorder,
                width: 1.5,
              ),
            ),
            child: Text(
              _effectiveDisplayNote(),
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextNavy,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SeniorActionButton(
            label: customNote.trim().isEmpty
                ? 'Ghi chú lưu ý đặc biệt'
                : 'Chỉnh sửa lưu ý đặc biệt',
            icon: Icons.edit_outlined,
            variant: SeniorButtonVariant.secondaryOutline,
            onPressed: () => _openEditDialog(context),
          ),
        ],
      ),
    );
  }
}
