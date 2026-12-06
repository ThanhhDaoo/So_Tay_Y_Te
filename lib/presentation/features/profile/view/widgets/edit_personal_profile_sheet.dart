import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/input_validators.dart';
import '../../../../../core/widgets/safe_avatar_image.dart';
import '../../../../common_widgets/layout/app_layout_tokens.dart';

class EditPersonalProfileSheet extends StatefulWidget {
  final String initialFullName;
  final String? initialDob;
  final String? initialGender;
  final String? initialBloodType;
  final String? initialHeight;
  final String? initialWeight;
  final String? initialEmergencyContact;
  final String? initialAllergies;
  final String? initialChronicConditions;
  final String? initialOrganDonor;
  final String? initialRegion;
  final String? initialAvatarUrl;
  final String? initialCccdNumber;
  final String? initialBhytNumber;
  final String? initialBhytFacility;
  final String? sheetTitle;
  final VoidCallback? onPickAvatar;
  final Future<void> Function(String newAvatarPath)? onAvatarChanged;
  final Future<void> Function({
    required String fullName,
    String? dateOfBirth,
    String? gender,
    String? bloodType,
    String? height,
    String? weight,
    String? emergencyContact,
    String? allergies,
    String? chronicConditions,
    String? organDonor,
    String? region,
    String? avatarUrl,
    String? cccdNumber,
    String? bhytNumber,
    String? bhytFacility,
  }) onSave;

  const EditPersonalProfileSheet({
    super.key,
    this.sheetTitle,
    required this.initialFullName,
    this.initialDob,
    this.initialGender,
    this.initialBloodType,
    this.initialHeight,
    this.initialWeight,
    this.initialEmergencyContact,
    this.initialAllergies,
    this.initialChronicConditions,
    this.initialOrganDonor,
    this.initialRegion,
    this.initialAvatarUrl,
    this.initialCccdNumber,
    this.initialBhytNumber,
    this.initialBhytFacility,
    this.onPickAvatar,
    this.onAvatarChanged,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    String? sheetTitle,
    required String initialFullName,
    String? initialDob,
    String? initialGender,
    String? initialBloodType,
    String? initialHeight,
    String? initialWeight,
    String? initialEmergencyContact,
    String? initialAllergies,
    String? initialChronicConditions,
    String? initialOrganDonor,
    String? initialRegion,
    String? initialAvatarUrl,
    String? initialCccdNumber,
    String? initialBhytNumber,
    String? initialBhytFacility,
    VoidCallback? onPickAvatar,
    Future<void> Function(String newAvatarPath)? onAvatarChanged,
    required Future<void> Function({
      required String fullName,
      String? dateOfBirth,
      String? gender,
      String? bloodType,
      String? height,
      String? weight,
      String? emergencyContact,
      String? allergies,
      String? chronicConditions,
      String? organDonor,
      String? region,
      String? avatarUrl,
      String? cccdNumber,
      String? bhytNumber,
      String? bhytFacility,
    }) onSave,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditPersonalProfileSheet(
        sheetTitle: sheetTitle,
        initialFullName: initialFullName,
        initialDob: initialDob,
        initialGender: initialGender,
        initialBloodType: initialBloodType,
        initialHeight: initialHeight,
        initialWeight: initialWeight,
        initialEmergencyContact: initialEmergencyContact,
        initialAllergies: initialAllergies,
        initialChronicConditions: initialChronicConditions,
        initialOrganDonor: initialOrganDonor,
        initialRegion: initialRegion,
        initialAvatarUrl: initialAvatarUrl,
        initialCccdNumber: initialCccdNumber,
        initialBhytNumber: initialBhytNumber,
        initialBhytFacility: initialBhytFacility,
        onPickAvatar: onPickAvatar,
        onAvatarChanged: onAvatarChanged,
        onSave: onSave,
      ),
    );
  }

  @override
  State<EditPersonalProfileSheet> createState() =>
      _EditPersonalProfileSheetState();
}

class _EditPersonalProfileSheetState extends State<EditPersonalProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _iceContactCtrl;
  late final TextEditingController _allergiesCtrl;
  late final TextEditingController _conditionsCtrl;
  late final TextEditingController _regionCtrl;
  late final TextEditingController _cccdCtrl;
  late final TextEditingController _bhytCtrl;
  late final TextEditingController _bhytFacilityCtrl;

  late String _gender;
  late String _bloodType;
  DateTime? _selectedDob;
  late String _organDonor;
  String? _currentAvatar;
  bool _isSaving = false;
  int _activeTabIndex = 0;

  final _genderOptions = const [
    'Chưa rõ',
    'Nam',
    'Nữ',
    'Khác',
  ];

  final _bloodOptions = const [
    'Chưa rõ',
    'O+',
    'A+',
    'B+',
    'AB+',
    'O-',
    'A-',
    'B-',
    'AB-',
  ];

  final _organDonorOptions = const [
    'CHƯA ĐĂNG KÝ',
    'ĐÃ ĐĂNG KÝ',
  ];

  String _sanitizeInitialMetric(String? raw, String unit) {
    final cleaned = (raw ?? '').replaceAll(unit, '').trim();
    if (cleaned.isEmpty ||
        cleaned == '--' ||
        cleaned == 'Chưa rõ' ||
        cleaned == 'Chưa cập nhật' ||
        cleaned == 'Chưa có') {
      return '';
    }
    return cleaned;
  }

  @override
  void initState() {
    super.initState();
    final rawName = widget.initialFullName.trim();
    _nameCtrl = TextEditingController(
      text: rawName == 'Chưa cập nhật' ? '' : rawName,
    );
    _heightCtrl = TextEditingController(
      text: _sanitizeInitialMetric(widget.initialHeight, ' cm'),
    );
    _weightCtrl = TextEditingController(
      text: _sanitizeInitialMetric(widget.initialWeight, ' kg'),
    );
    final rawIce = widget.initialEmergencyContact?.trim() ?? '';
    final initialIceClean = (!rawIce.contains('@')) ? rawIce : '';
    _iceContactCtrl = TextEditingController(text: initialIceClean);
    _allergiesCtrl = TextEditingController(text: widget.initialAllergies ?? '');
    _conditionsCtrl = TextEditingController(
      text: widget.initialChronicConditions ?? '',
    );
    final rawReg = widget.initialRegion?.trim() ?? '';
    final initialRegionClean =
        (!rawReg.contains('@') && rawReg != 'Chưa cập nhật') ? rawReg : '';
    _regionCtrl = TextEditingController(text: initialRegionClean);
    _cccdCtrl = TextEditingController(
      text: widget.initialCccdNumber?.trim() ?? '',
    );
    _bhytCtrl = TextEditingController(
      text: widget.initialBhytNumber?.trim() ?? '',
    );
    _bhytFacilityCtrl = TextEditingController(
      text: widget.initialBhytFacility?.trim() ?? '',
    );

    final rawGender = widget.initialGender?.trim() ?? 'Chưa rõ';
    _gender = _genderOptions.contains(rawGender) ? rawGender : 'Chưa rõ';

    final rawBlood = widget.initialBloodType?.trim() ?? 'Chưa rõ';
    _bloodType = _bloodOptions.contains(rawBlood) ? rawBlood : 'Chưa rõ';

    if (widget.initialDob != null && widget.initialDob!.isNotEmpty) {
      final parts = widget.initialDob!.split(RegExp(r'[\/\-]'));
      if (parts.length == 3) {
        if (parts[0].length == 4) {
          _selectedDob = DateTime.tryParse(
            '${parts[0]}-${parts[1].padLeft(2, "0")}-${parts[2].padLeft(2, "0")}',
          );
        } else {
          _selectedDob = DateTime.tryParse(
            '${parts[2]}-${parts[1].padLeft(2, "0")}-${parts[0].padLeft(2, "0")}',
          );
        }
      }
    }

    final rawDonor =
        widget.initialOrganDonor?.trim().toUpperCase() ?? 'CHƯA ĐĂNG KÝ';
    _organDonor =
        _organDonorOptions.contains(rawDonor) ? rawDonor : 'CHƯA ĐĂNG KÝ';
    _currentAvatar = widget.initialAvatarUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _iceContactCtrl.dispose();
    _allergiesCtrl.dispose();
    _conditionsCtrl.dispose();
    _regionCtrl.dispose();
    _cccdCtrl.dispose();
    _bhytCtrl.dispose();
    _bhytFacilityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(1965, 1, 1),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _submit() async {
    final isTab0Invalid = _nameCtrl.text.trim().isEmpty ||
        InputValidators.validateHeightCm(_heightCtrl.text) != null ||
        InputValidators.validateWeightKg(_weightCtrl.text) != null ||
        InputValidators.validateCccd(_cccdCtrl.text) != null;
    final isTab1Invalid =
        InputValidators.validateBhyt(_bhytCtrl.text) != null ||
        InputValidators.validateEmergencyContact(_iceContactCtrl.text) != null;

    if (isTab0Invalid && _activeTabIndex != 0) {
      setState(() => _activeTabIndex = 0);
    } else if (!isTab0Invalid && isTab1Invalid && _activeTabIndex != 1) {
      setState(() => _activeTabIndex = 1);
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      String? dobStr;
      if (_selectedDob != null) {
        dobStr =
            '${_selectedDob!.year}-${_selectedDob!.month.toString().padLeft(2, '0')}-${_selectedDob!.day.toString().padLeft(2, '0')}';
      }

      await widget.onSave(
        fullName: _nameCtrl.text.trim(),
        dateOfBirth: dobStr,
        gender: _gender,
        bloodType: _bloodType,
        height: _heightCtrl.text.trim(),
        weight: _weightCtrl.text.trim(),
        emergencyContact: _iceContactCtrl.text.trim(),
        allergies: _allergiesCtrl.text.trim(),
        chronicConditions: _conditionsCtrl.text.trim(),
        organDonor: _organDonor,
        region: (!_regionCtrl.text.trim().contains('@'))
            ? (_regionCtrl.text.trim().isNotEmpty
                ? _regionCtrl.text.trim()
                : 'Chưa cập nhật')
            : 'Chưa cập nhật',
        avatarUrl: _currentAvatar,
        cccdNumber: _cccdCtrl.text.trim().replaceAll(RegExp(r'[\s.\-]+'), ''),
        bhytNumber: _bhytCtrl.text
            .trim()
            .replaceAll(RegExp(r'[\s.\-]+'), '')
            .toUpperCase(),
        bhytFacility: _bhytFacilityCtrl.text.trim(),
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã cập nhật thông tin hồ sơ thành công!'),
            backgroundColor: AppColors.heroBlueStart,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi cập nhật: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handlePickAvatar() async {
    await pickAndSaveAvatar(
      context,
      onAvatarSaved: (localPath) async {
        setState(() {
          _currentAvatar = localPath;
        });
        if (widget.onAvatarChanged != null) {
          await widget.onAvatarChanged!(localPath);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        12,
        AppLayoutTokens.screenPadding,
        viewInsets.bottom + bottomPadding + 16,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.90,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.sheetTitle ?? 'Cập Nhật Thông Tin Cá Nhân',
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextNavy,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Tự động đồng bộ vào Thẻ Cấp Cứu Khẩn Cấp (ICE).',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.iceTextSlate,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: AppColors.iceBackground,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.iceTextSlate,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SheetTabButton(
                      label: '1. Cá nhân',
                      isSelected: _activeTabIndex == 0,
                      onTap: () => setState(() => _activeTabIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _SheetTabButton(
                      label: '2. Y tế & ICE',
                      isSelected: _activeTabIndex == 1,
                      onTap: () => setState(() => _activeTabIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: IndexedStack(
                  index: _activeTabIndex,
                  children: [
                    _buildPersonalAndPhysicalTab(),
                    _buildMedicalAndIceTab(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.heroBlueStart,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                  shadowColor: Colors.transparent,
                ),
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text(
                        'Lưu Thay Đổi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalAndPhysicalTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.tonalBlueBg,
                border: Border.all(
                  color: AppColors.heroBlueStart.withValues(alpha: 0.2),
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: buildSafeAvatarImage(
                  imageSource: _currentAvatar ?? '',
                  fallbackAsset: 'assets/images/img_profile_avatar.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 46,
                child: TextButton.icon(
                  onPressed: _handlePickAvatar,
                  icon: const Icon(
                    Icons.photo_camera_outlined,
                    size: 19,
                    color: AppColors.heroBlueStart,
                  ),
                  label: const Text(
                    'Đổi ảnh đại diện',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.heroBlueStart,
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
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildLabel('Họ và tên *'),
        TextFormField(
          controller: _nameCtrl,
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'Vui lòng nhập họ tên' : null,
          decoration: _inputDeco(hint: 'VD: Nguyễn Thu Trang'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 14),
        _buildLabel('Ngày sinh'),
        InkWell(
          onTap: _pickDob,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.divider,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedDob != null
                      ? '${_selectedDob!.day.toString().padLeft(2, '0')}/${_selectedDob!.month.toString().padLeft(2, '0')}/${_selectedDob!.year}'
                      : 'Chạm để chọn ngày sinh',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextNavy,
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 19,
                  color: AppColors.heroBlueStart,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _buildLabel('Giới tính'),
        _buildDropdownBox(
          value: _genderOptions.contains(_gender) ? _gender : 'Chưa rõ',
          items: _genderOptions,
          onChanged: (v) {
            if (v != null) setState(() => _gender = v);
          },
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Chiều cao (cm)'),
                  TextFormField(
                    controller: _heightCtrl,
                    keyboardType: TextInputType.number,
                    validator: InputValidators.validateHeightCm,
                    decoration: _inputDeco(hint: 'VD: 165'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Cân nặng (kg)'),
                  TextFormField(
                    controller: _weightCtrl,
                    keyboardType: TextInputType.number,
                    validator: InputValidators.validateWeightKg,
                    decoration: _inputDeco(hint: 'VD: 58'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildLabel('Số CCCD / CMND'),
        TextFormField(
          controller: _cccdCtrl,
          keyboardType: TextInputType.number,
          validator: InputValidators.validateCccd,
          decoration: _inputDeco(hint: 'VD: 001084012345 (12 số)'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 16),
        _buildLabel('Khu vực sinh sống / Tỉnh thành'),
        TextFormField(
          controller: _regionCtrl,
          decoration: _inputDeco(hint: 'VD: TP. Hồ Chí Minh, Hà Nội...'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildMedicalAndIceTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Nhóm máu'),
        _buildDropdownBox(
          value: _bloodOptions.contains(_bloodType) ? _bloodType : 'Chưa rõ',
          items: _bloodOptions,
          onChanged: (v) {
            if (v != null) setState(() => _bloodType = v);
          },
        ),
        const SizedBox(height: 16),
        _buildLabel('Số thẻ Bảo hiểm y tế (BHYT)'),
        TextFormField(
          controller: _bhytCtrl,
          textCapitalization: TextCapitalization.characters,
          validator: InputValidators.validateBhyt,
          decoration: _inputDeco(hint: 'VD: DN4010123456789 hoặc 0123456789'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 16),
        _buildLabel('Nơi ĐK KCB ban đầu (BHYT)'),
        TextFormField(
          controller: _bhytFacilityCtrl,
          decoration: _inputDeco(hint: 'VD: BV Đa khoa Trung ương...'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 16),
        _buildLabel('Đăng ký hiến tạng'),
        Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.iceBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          alignment: Alignment.centerLeft,
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _organDonorOptions.contains(_organDonor)
                  ? _organDonor
                  : 'CHƯA ĐĂNG KÝ',
              isExpanded: true,
              iconEnabledColor: AppColors.heroBlueStart,
              items: const [
                DropdownMenuItem(
                  value: 'CHƯA ĐĂNG KÝ',
                  child: Text(
                    'Chưa đăng ký',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ),
                DropdownMenuItem(
                  value: 'ĐÃ ĐĂNG KÝ',
                  child: Text(
                    'Đã đăng ký',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _organDonor = v);
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildLabel('Người thân liên hệ khẩn cấp (ICE)'),
        TextFormField(
          controller: _iceContactCtrl,
          validator: InputValidators.validateEmergencyContact,
          decoration: _inputDeco(hint: 'VD: Con trai - 0988 123 456'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 16),
        _buildLabel('Dị ứng thuốc & dị nguyên'),
        TextFormField(
          controller: _allergiesCtrl,
          maxLines: 2,
          decoration: _inputDeco(hint: 'VD: Penicillin, Aspirin, hải sản...'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 16),
        _buildLabel('Bệnh nền mãn tính'),
        TextFormField(
          controller: _conditionsCtrl,
          maxLines: 2,
          decoration: _inputDeco(
            hint: 'VD: Tăng huyết áp, Tiểu đường, Đau khớp...',
          ),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: AppColors.iceTextNavy,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDropdownBox({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 50),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      alignment: Alignment.centerLeft,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          iconEnabledColor: AppColors.heroBlueStart,
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        textAlign: TextAlign.left,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: AppColors.iceTextNavy,
          height: 1.35,
        ),
      ),
    );
  }

  InputDecoration _inputDeco({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 15, color: AppColors.iceTextSlate),
      filled: true,
      fillColor: AppColors.iceBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.divider,
          width: 1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.divider,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.heroBlueStart, width: 1.5),
      ),
    );
  }
}

class _SheetTabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SheetTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.heroBlueStart : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.iceTextSlate,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}
