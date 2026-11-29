import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/services/ocr_service.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/doctor_contact.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class AddEditDoctorSheet extends StatefulWidget {
  final DoctorContact? existing;
  final Future<void> Function({
    String? existingId,
    required String fullName,
    required String specialty,
    required String hospitalName,
    required String phoneNumber,
    String? avatarPath,
    String? lastVisitDate,
    String? lastVisitNote,
    bool isPrimaryDoctor,
  }) onSave;

  const AddEditDoctorSheet({
    super.key,
    this.existing,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    DoctorContact? existing,
    required Future<void> Function({
      String? existingId,
      required String fullName,
      required String specialty,
      required String hospitalName,
      required String phoneNumber,
      String? avatarPath,
      String? lastVisitDate,
      String? lastVisitNote,
      bool isPrimaryDoctor,
    }) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditDoctorSheet(
        existing: existing,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddEditDoctorSheet> createState() => _AddEditDoctorSheetState();
}

class _AddEditDoctorSheetState extends State<AddEditDoctorSheet> {
  static const List<String> _specialtyPresets = [
    'Tim mạch & Huyết áp',
    'Cơ xương khớp',
    'Nội tiết & Tiểu đường',
    'Tiêu hóa - Gan mật',
    'Thần kinh & Giấc ngủ',
    'Nội tổng quát',
  ];

  late final TextEditingController _nameCtrl;
  late final TextEditingController _specialtyCtrl;
  late final TextEditingController _hospitalCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _noteCtrl;
  String? _avatarPath;
  bool _isPrimary = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = DateTime.now();
    final defaultDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    _nameCtrl = TextEditingController(text: e?.fullName ?? '');
    _specialtyCtrl =
        TextEditingController(text: e?.specialty ?? 'Tim mạch & Huyết áp');
    _hospitalCtrl = TextEditingController(text: e?.hospitalName ?? '');
    _phoneCtrl = TextEditingController(text: e?.phoneNumber ?? '');
    _dateCtrl = TextEditingController(text: e?.lastVisitDate ?? defaultDate);
    _noteCtrl = TextEditingController(text: e?.lastVisitNote ?? '');
    _avatarPath = e?.avatarPath;
    _isPrimary = e?.isPrimaryDoctor ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specialtyCtrl.dispose();
    _hospitalCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDoctorAvatar() async {
    final ocr =
        sl.isRegistered<OcrService>() ? sl<OcrService>() : OcrServiceImpl();
    final picked = await ocr.pickImage(source: ImageSource.gallery);
    if (picked != null && mounted) {
      setState(() => _avatarPath = picked);
    }
  }

  Widget _buildAvatarPreview() {
    ImageProvider? img;
    if (_avatarPath != null && _avatarPath!.isNotEmpty) {
      if (_avatarPath!.startsWith('assets/')) {
        img = AssetImage(_avatarPath!);
      } else if (File(_avatarPath!).existsSync()) {
        img = FileImage(File(_avatarPath!));
      }
    }
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.iceAccentCream,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.iceBorderCream, width: 1.5),
            image: img != null
                ? DecorationImage(image: img, fit: BoxFit.cover)
                : null,
          ),
          alignment: Alignment.center,
          child: img == null
              ? const Icon(
                  Icons.medical_services_rounded,
                  size: 30,
                  color: AppColors.primary,
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SeniorActionButton(
            label: 'Chọn ảnh đại diện bác sĩ',
            icon: Icons.photo_library_rounded,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: _pickDoctorAvatar,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset + bottomPad),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.existing != null
                        ? 'Cập Nhật Thông Tin Bác Sĩ'
                        : 'Thêm Bác Sĩ Đã Khám',
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SeniorLabeledIconButton(
                  icon: Icons.close_rounded,
                  label: 'Đóng',
                  color: AppColors.iceTextNavy,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAvatarPreview(),
            const SizedBox(height: 16),
            _SeniorField(
              controller: _nameCtrl,
              label: 'Họ tên bác sĩ (Bắt buộc) *',
              hint: 'VD: PGS.TS.BS Nguyễn Văn An',
              icon: Icons.badge_rounded,
            ),
            const SizedBox(height: 16),
            const Text(
              'Chọn nhanh chuyên khoa:',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _specialtyPresets.map((sp) {
                final active = _specialtyCtrl.text.trim() == sp;
                return Material(
                  color: active
                      ? AppColors.iceAccentCream
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _specialtyCtrl.text = sp),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: active
                                ? AppColors.primary
                                : AppColors.checkboxBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          sp,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: active
                                ? AppColors.primary
                                : AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _SeniorField(
              controller: _specialtyCtrl,
              label: 'Chuyên khoa *',
              hint: 'VD: Nội Tim mạch',
              icon: Icons.local_hospital_rounded,
            ),
            const SizedBox(height: 16),
            _SeniorField(
              controller: _hospitalCtrl,
              label: 'Bệnh viện / Phòng khám *',
              hint: 'VD: Bệnh viện Đại học Y Dược',
              icon: Icons.apartment_rounded,
            ),
            const SizedBox(height: 16),
            _SeniorField(
              controller: _phoneCtrl,
              label: 'Số điện thoại liên hệ *',
              hint: 'VD: 0903 128 456',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            _SeniorField(
              controller: _dateCtrl,
              label: 'Ngày khám gần nhất',
              hint: 'VD: 15/10/2026',
              icon: Icons.event_rounded,
            ),
            const SizedBox(height: 16),
            _SeniorField(
              controller: _noteCtrl,
              label: 'Ghi chú lần khám gần nhất',
              hint: 'VD: Hẹn tái khám sau 3 tháng, duy trì thuốc huyết áp...',
              icon: Icons.notes_rounded,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.checkboxBorder,
                  width: 1.5,
                ),
              ),
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                title: const Text(
                  'Đặt làm Bác sĩ theo dõi chính',
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                value: _isPrimary,
                activeThumbColor: AppColors.primary,
                onChanged: (v) => setState(() => _isPrimary = v),
              ),
            ),
            const SizedBox(height: 24),
            SeniorActionButton(
              label: 'Lưu vào danh bạ bác sĩ',
              icon: Icons.check_circle_rounded,
              variant: SeniorButtonVariant.primary,
              minHeight: 52,
              onPressed: () async {
                if (_nameCtrl.text.trim().isEmpty ||
                    _phoneCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Vui lòng nhập đầy đủ Họ tên và Số điện thoại bác sĩ.',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  );
                  return;
                }
                Navigator.pop(context);
                await widget.onSave(
                  existingId: widget.existing?.id,
                  fullName: _nameCtrl.text,
                  specialty: _specialtyCtrl.text.trim().isEmpty
                      ? 'Nội tổng quát'
                      : _specialtyCtrl.text,
                  hospitalName: _hospitalCtrl.text.trim().isEmpty
                      ? 'Phòng khám chuyên khoa'
                      : _hospitalCtrl.text,
                  phoneNumber: _phoneCtrl.text,
                  avatarPath: _avatarPath,
                  lastVisitDate: _dateCtrl.text,
                  lastVisitNote: _noteCtrl.text,
                  isPrimaryDoctor: _isPrimary,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SeniorField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;

  const _SeniorField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextNavy,
            height: 1.45,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 16,
              color: AppColors.iceTextSlate,
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
            prefixIcon: Icon(icon, size: 24, color: AppColors.primary),
            contentPadding: const EdgeInsets.all(16),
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
