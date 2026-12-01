import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/input_validators.dart';
import '../../../../domain/entities/medical_event.dart';
import '../../../../domain/entities/medicine.dart';
import '../../../../domain/entities/prescription.dart';
import '../../../../domain/repositories/medical_record_repository.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../prescriptions/view/widgets/prescription_ocr_result_modal.dart';

class AddRecordScreen extends StatefulWidget {
  final MedicalEvent? recordToEdit;

  const AddRecordScreen({super.key, this.recordToEdit});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _facilityController;
  late final TextEditingController _doctorController;
  late final TextEditingController _diagnosisController;
  late final TextEditingController _symptomsController;
  late final TextEditingController _bpController;
  late final TextEditingController _hrController;
  late final TextEditingController _glucoseController;
  late final TextEditingController _weightController;

  late DateTime _selectedDate;
  late String _selectedSpecialty;
  final List<Medicine> _medicines = [];
  final List<String> _attachedFiles = [];
  final Uuid _uuid = const Uuid();
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  late bool _isVitalsExpanded;
  late bool _isPrescriptionExpanded;
  late bool _isAttachmentsExpanded;

  final List<String> _specialties = [
    'Tiêu hóa',
    'Khám tổng quát',
    'Tim mạch',
    'Tai mũi họng',
    'Hô hấp',
    'Cơ xương khớp',
    'Nhi khoa',
    'Da liễu',
    'Cấp cứu',
    'Tiêm chủng',
  ];

  @override
  void initState() {
    super.initState();
    final edit = widget.recordToEdit;
    _titleController = TextEditingController(text: edit?.title ?? '');
    _facilityController = TextEditingController(text: edit?.facilityName ?? '');
    _doctorController = TextEditingController(text: edit?.doctorName ?? '');
    _diagnosisController = TextEditingController(text: edit?.diagnosis ?? '');
    _symptomsController = TextEditingController(text: edit?.description ?? '');
    _bpController = TextEditingController(text: edit?.bloodPressure ?? '');
    _hrController = TextEditingController(text: edit?.heartRate ?? '');
    _glucoseController = TextEditingController(text: edit?.bloodGlucose ?? '');
    _weightController = TextEditingController(text: edit?.weight ?? '');

    _selectedDate = edit?.date ?? DateTime.now();
    _selectedSpecialty = edit?.department ?? 'Khám tổng quát';
    if (!_specialties.contains(_selectedSpecialty)) {
      _specialties.insert(0, _selectedSpecialty);
    }

    if (edit?.prescription?.medicines != null &&
        edit!.prescription!.medicines.isNotEmpty) {
      _medicines.addAll(edit.prescription!.medicines);
    }

    if (edit?.attachments != null && edit!.attachments.isNotEmpty) {
      _attachedFiles.addAll(edit.attachments);
    }

    _isVitalsExpanded = (_bpController.text.trim().isNotEmpty ||
        _hrController.text.trim().isNotEmpty ||
        _glucoseController.text.trim().isNotEmpty ||
        _weightController.text.trim().isNotEmpty);
    _isPrescriptionExpanded = _medicines.isNotEmpty;
    _isAttachmentsExpanded = _attachedFiles.isNotEmpty;

    for (final ctrl in [
      _titleController,
      _facilityController,
      _doctorController,
      _diagnosisController,
      _symptomsController,
      _bpController,
      _hrController,
      _glucoseController,
      _weightController,
    ]) {
      ctrl.addListener(_markDirty);
    }
  }

  void _markDirty() {
    if (!_hasUnsavedChanges && mounted) {
      setState(() => _hasUnsavedChanges = true);
    }
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_hasUnsavedChanges || _isSaving) return true;
    return SeniorConfirmDialog.show(
      context,
      title: 'Hủy thay đổi chưa lưu?',
      message:
          'Thông tin đợt khám và toa thuốc bạn đang nhập sẽ bị mất nếu thoát ngay bây giờ.',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa đi',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _facilityController.dispose();
    _doctorController.dispose();
    _diagnosisController.dispose();
    _symptomsController.dispose();
    _bpController.dispose();
    _hrController.dispose();
    _glucoseController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    setState(() => _isAttachmentsExpanded = true);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: AppColors.softCardShadow,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(
                      child: Text(
                        'Đính Kèm Tài Liệu / Hình Ảnh Bệnh Án',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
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
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _captureAndSaveImage(ImageSource.camera);
                  },
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    size: 24,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Chụp ảnh từ Camera',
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
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await _captureAndSaveImage(ImageSource.gallery);
                  },
                  icon: const Icon(
                    Icons.photo_library_outlined,
                    size: 24,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Chọn ảnh từ Thư viện máy',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _captureAndSaveImage(ImageSource source) async {
    AppRoutes.isExternalPickerActive = true;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (picked == null) return;

      final pickedFile = File(picked.path);
      final fileBytes = await pickedFile.length();
      if (fileBytes > 20 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Tệp ảnh vượt quá giới hạn 20MB. Vui lòng chọn ảnh nhẹ hơn.',
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      final appDir = await getApplicationDocumentsDirectory();
      final safeName = picked.name.replaceAll(RegExp(r'[^a-zA-Z0-9._\-]'), '_');
      final fileName =
          'med_${DateTime.now().millisecondsSinceEpoch}_$safeName';
      final permanentFile = await pickedFile.copy('${appDir.path}/$fileName');

      setState(() {
        _attachedFiles.add(permanentFile.path);
        _isAttachmentsExpanded = true;
        _hasUnsavedChanges = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Đã đính kèm ảnh tài liệu y tế thành công!',
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
            backgroundColor: AppColors.primary,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Không thể chọn ảnh: $e',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      AppRoutes.isExternalPickerActive = false;
    }
  }

  void _showAddMedicineDialog({int? editIndex}) {
    setState(() => _isPrescriptionExpanded = true);
    final existing =
        (editIndex != null && editIndex >= 0 && editIndex < _medicines.length)
            ? _medicines[editIndex]
            : null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final dosageCtrl =
        TextEditingController(text: existing?.dosage ?? '1 viên/lần');
    final freqCtrl = TextEditingController(
      text: existing?.frequency ?? '2 lần/ngày sau ăn',
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        title: Text(
          existing != null ? 'Chỉnh Sửa Thuốc Trong Toa' : 'Thêm Thuốc Vào Toa',
          textAlign: TextAlign.left,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.iceTextNavy,
            height: 1.4,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDialogInputField(
                controller: nameCtrl,
                label: 'Tên biệt dược / hàm lượng',
                hint: 'VD: Panadol Extra 500mg',
              ),
              const SizedBox(height: 16),
              _buildDialogInputField(
                controller: dosageCtrl,
                label: 'Liều lượng',
                hint: 'VD: 1 viên/lần',
              ),
              const SizedBox(height: 16),
              _buildDialogInputField(
                controller: freqCtrl,
                label: 'Cách dùng / Thời điểm (Sáng, Trưa, Tối)',
                hint: 'VD: Sáng 1 viên, Tối 1 viên sau ăn',
              ),
            ],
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
                  if (nameCtrl.text.trim().isNotEmpty) {
                    setState(() {
                      final med = Medicine(
                        id: existing?.id ?? _uuid.v4(),
                        name: nameCtrl.text.trim(),
                        dosage: dosageCtrl.text.trim().isNotEmpty
                            ? dosageCtrl.text.trim()
                            : 'Theo đơn',
                        frequency: freqCtrl.text.trim().isNotEmpty
                            ? freqCtrl.text.trim()
                            : 'Theo chỉ dẫn bác sĩ',
                        instructions: freqCtrl.text.trim(),
                      );
                      if (existing != null && editIndex != null) {
                        _medicines[editIndex] = med;
                      } else {
                        _medicines.add(med);
                      }
                      _isPrescriptionExpanded = true;
                      _hasUnsavedChanges = true;
                    });
                    Navigator.pop(ctx);
                  }
                },
                icon: const Icon(
                  Icons.check_rounded,
                  size: 22,
                  color: Colors.white,
                ),
                label: Text(
                  existing != null ? 'Lưu cập nhật thuốc' : 'Thêm vào toa thuốc',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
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

  Widget _buildDialogInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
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
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: AppColors.iceTextNavy,
            height: 1.45,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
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
      ],
    );
  }

  Future<void> _saveRecord() async {
    if (_isSaving) return;

    if (InputValidators.validateBloodPressure(_bpController.text) != null ||
        InputValidators.validateHeartRate(_hrController.text) != null) {
      setState(() => _isVitalsExpanded = true);
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    try {
      final repo = sl.isRegistered<MedicalRecordRepository>()
          ? sl<MedicalRecordRepository>()
          : null;

      final now = DateTime.now();
      final recordId = widget.recordToEdit?.id ?? _uuid.v4();

      Prescription? prescription;
      if (_medicines.isNotEmpty) {
        prescription = Prescription(
          id: widget.recordToEdit?.prescription?.id ?? _uuid.v4(),
          doctorName: _doctorController.text.trim(),
          hospital: _facilityController.text.trim(),
          issuedDate: _selectedDate,
          durationDays: widget.recordToEdit?.prescription?.durationDays ?? 14,
          status: widget.recordToEdit?.prescription?.status ?? 'active',
          medicines: _medicines,
          note: _diagnosisController.text.trim(),
        );
      }

      MedicalEventType eventType = MedicalEventType.generalCheckup;
      if (_selectedSpecialty == 'Cấp cứu') {
        eventType = MedicalEventType.emergency;
      } else if (_selectedSpecialty == 'Tiêm chủng') {
        eventType = MedicalEventType.vaccination;
      }

      final event = MedicalEvent(
        id: recordId,
        userId: widget.recordToEdit?.userId,
        memberId: widget.recordToEdit?.memberId ??
            AppSessionNotifier.instance.activeMemberId,
        title: _titleController.text.trim().isNotEmpty
            ? _titleController.text.trim()
            : 'Đợt khám $_selectedSpecialty',
        description: _symptomsController.text.trim(),
        date: _selectedDate,
        type: eventType,
        facilityName: _facilityController.text.trim(),
        doctorName: _doctorController.text.trim(),
        department: _selectedSpecialty,
        diagnosis: _diagnosisController.text.trim(),
        bloodPressure: _bpController.text.trim(),
        heartRate: _hrController.text.trim(),
        spo2: widget.recordToEdit?.spo2,
        temperature: widget.recordToEdit?.temperature,
        bloodGlucose: _glucoseController.text.trim(),
        weight: _weightController.text.trim(),
        prescription: prescription,
        attachments: _attachedFiles,
        hospitalFee: widget.recordToEdit?.hospitalFee,
        createdAt: widget.recordToEdit?.createdAt ?? now,
        updatedAt: now,
      );

      if (repo != null) {
        await repo.saveMedicalEvent(event);
      }

      if (!mounted) return;
      _hasUnsavedChanges = false;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.recordToEdit != null
                ? 'Đã cập nhật thành công đợt khám!'
                : 'Đã lưu thành công đợt khám mới vào Sổ Tay Y Tế!',
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Lỗi khi lưu đợt khám: $e',
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _scanPrescriptionOcr() {
    setState(() => _isPrescriptionExpanded = true);
    PrescriptionOcrResultModal.show(
      context,
      onApplyResult: (result) {
        setState(() {
          if (result.hospital != null &&
              result.hospital!.isNotEmpty &&
              _facilityController.text.isEmpty) {
            _facilityController.text = result.hospital!;
          }
          if (result.doctorName != null &&
              result.doctorName!.isNotEmpty &&
              _doctorController.text.isEmpty) {
            _doctorController.text = result.doctorName!;
          }
          if (result.diagnosis != null &&
              result.diagnosis!.isNotEmpty &&
              _diagnosisController.text.isEmpty) {
            _diagnosisController.text = result.diagnosis!;
            if (_titleController.text.isEmpty) {
              _titleController.text = 'Khám ${result.diagnosis!}';
            }
          }
          if (result.imagePath != null &&
              !_attachedFiles.contains(result.imagePath!)) {
            _attachedFiles.add(result.imagePath!);
            _isAttachmentsExpanded = true;
          }

          final newMeds = result.medicines.map((m) {
            return Medicine(
              id: _uuid.v4(),
              name: m.name,
              dosage: m.dosage,
              frequency: m.instruction,
              instructions: m.instruction,
            );
          }).toList();

          _medicines.addAll(newMeds);
          _isPrescriptionExpanded = true;
          _hasUnsavedChanges = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã bóc tách ${result.medicines.length} loại thuốc. Bấm vào nút Sửa thuốc nếu cần chỉnh lại!',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final isEdit = widget.recordToEdit != null;

    return PopScope(
      canPop: !_hasUnsavedChanges || _isSaving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _confirmDiscardIfNeeded();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.iceBackground,
        appBar: MedVaultGlassAppBar(
          title: isEdit ? 'Chỉnh Sửa Đợt Khám' : 'Thêm Đợt Khám Mới',
          onBack: () async {
            final shouldPop = await _confirmDiscardIfNeeded();
            if (shouldPop && context.mounted) {
              Navigator.pop(context);
            }
          },
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppLayoutTokens.screenPadding,
              16,
              AppLayoutTokens.screenPadding,
              bottomPadding + 32,
            ),
            children: [
              // Cụm 1: Thông tin cốt lõi bắt buộc
              SectionContainer(
                title: 'Thông Tin Cơ Sở Khám',
                icon: Icons.local_hospital_outlined,
                bottomSpacing: AppLayoutTokens.sectionGap,
                child: CleanCard(
                  padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputField(
                        controller: _titleController,
                        label: 'Tên đợt khám / Lý do đến khám *',
                        hint: 'VD: Khám Chuyên Khoa Tiêu Hóa',
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Vui lòng nhập lý do khám'
                            : null,
                      ),
                      const SizedBox(height: AppLayoutTokens.formFieldGap),
                      _buildInputField(
                        controller: _facilityController,
                        label: 'Cơ sở khám / Bệnh viện *',
                        hint: 'VD: Bệnh viện Vinmec, Bạch Mai...',
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Vui lòng nhập cơ sở khám'
                            : null,
                      ),
                      const SizedBox(height: AppLayoutTokens.formFieldGap),
                      const Text(
                        'Chuyên Khoa',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _specialties.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final spec = _specialties[index];
                            final isSelected = _selectedSpecialty == spec;
                            return ChoiceChip(
                              label: Text(spec),
                              selected: isSelected,
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                fontSize: 16,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                              selectedColor: AppColors.iceAccentCream,
                              backgroundColor: AppColors.surfaceLight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.checkboxBorder,
                                  width: 1.5,
                                ),
                              ),
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedSpecialty = spec;
                                    _hasUnsavedChanges = true;
                                  });
                                }
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppLayoutTokens.formFieldGap),
                      _buildInputField(
                        controller: _doctorController,
                        label: 'Bác sĩ điều trị',
                        hint: 'VD: BS. Trần Văn Hùng',
                      ),
                      const SizedBox(height: AppLayoutTokens.formFieldGap),
                      const Text(
                        'Ngày khám',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () async {
                          final today = DateTime.now();
                          final safeInitial = _selectedDate.isAfter(today)
                              ? today
                              : _selectedDate;
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: safeInitial,
                            firstDate: DateTime(1920),
                            lastDate: today,
                          );
                          if (picked != null) {
                            setState(() {
                              _selectedDate = picked;
                              _hasUnsavedChanges = true;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.checkboxBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.iceTextNavy,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.calendar_today_rounded,
                                    size: 20,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Chọn ngày',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Cụm 2: Chẩn đoán lâm sàng
              SectionContainer(
                title: 'Chẩn Đoán & Triệu Chứng',
                icon: Icons.assignment_outlined,
                bottomSpacing: AppLayoutTokens.sectionGap,
                child: CleanCard(
                  padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInputField(
                        controller: _diagnosisController,
                        label: 'Chẩn đoán xác định của bác sĩ *',
                        hint: 'VD: Viêm dạ dày mạn tính...',
                        maxLines: 2,
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Vui lòng nhập chẩn đoán'
                            : null,
                      ),
                      const SizedBox(height: AppLayoutTokens.formFieldGap),
                      _buildInputField(
                        controller: _symptomsController,
                        label: 'Triệu chứng & Ghi chú diễn tiến',
                        hint: 'Mô tả triệu chứng người bệnh gặp phải...',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),

              // Cụm 3: Dữ liệu bổ sung (Đóng/Mở rõ ràng có chữ)
              SectionContainer(
                title: 'Thông Tin Bổ Sung (Tùy Chọn)',
                subtitle:
                    'Bấm vào từng mục bên dưới để thêm sinh hiệu, toa thuốc hoặc ảnh chụp',
                icon: Icons.playlist_add_circle_outlined,
                bottomSpacing: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 3.1 Sinh hiệu
                    _buildCollapsibleModule(
                      title: 'Chỉ Số Sinh Hiệu Đo Được',
                      subtitle: (_bpController.text.isNotEmpty ||
                              _hrController.text.isNotEmpty ||
                              _glucoseController.text.isNotEmpty ||
                              _weightController.text.isNotEmpty)
                          ? 'Đã nhập chỉ số đo'
                          : 'Huyết áp, Nhịp tim, Đường huyết, Cân nặng',
                      icon: Icons.speed_outlined,
                      isExpanded: _isVitalsExpanded,
                      onToggle: () => setState(
                        () => _isVitalsExpanded = !_isVitalsExpanded,
                      ),
                      child: Visibility(
                        visible: _isVitalsExpanded,
                        maintainState: true,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputField(
                                controller: _bpController,
                                label: 'Huyết áp (mmHg)',
                                hint: 'VD: 120/80',
                                validator:
                                    InputValidators.validateBloodPressure,
                              ),
                              const SizedBox(height: 16),
                              _buildInputField(
                                controller: _hrController,
                                label: 'Nhịp tim (bpm)',
                                hint: 'VD: 72',
                                validator: InputValidators.validateHeartRate,
                              ),
                              const SizedBox(height: 16),
                              _buildInputField(
                                controller: _glucoseController,
                                label: 'Đường huyết lúc đói (mmol/L)',
                                hint: 'VD: 5.6',
                              ),
                              const SizedBox(height: 16),
                              _buildInputField(
                                controller: _weightController,
                                label: 'Cân nặng (kg)',
                                hint: 'VD: 62.5',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppLayoutTokens.cardGap),

                    // 3.2 Toa thuốc chỉ định
                    _buildCollapsibleModule(
                      title: 'Toa Thuốc Chỉ Định',
                      subtitle: _medicines.isNotEmpty
                          ? 'Đã thêm ${_medicines.length} loại thuốc'
                          : 'Quét đơn AI hoặc nhập tay',
                      icon: Icons.medication_outlined,
                      isExpanded: _isPrescriptionExpanded,
                      onToggle: () => setState(
                        () =>
                            _isPrescriptionExpanded = !_isPrescriptionExpanded,
                      ),
                      child: _isPrescriptionExpanded
                          ? Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.surfaceLight,
                                      foregroundColor: AppColors.primary,
                                      minimumSize:
                                          const Size(double.infinity, 52),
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
                                    onPressed: _scanPrescriptionOcr,
                                    icon: const Icon(
                                      Icons.document_scanner_outlined,
                                      size: 22,
                                      color: AppColors.primary,
                                    ),
                                    label: const Text(
                                      'Quét đơn thuốc bằng AI',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.surfaceLight,
                                      foregroundColor: AppColors.primary,
                                      minimumSize:
                                          const Size(double.infinity, 52),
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
                                    onPressed: () => _showAddMedicineDialog(),
                                    icon: const Icon(
                                      Icons.add_circle_outline_rounded,
                                      size: 22,
                                      color: AppColors.primary,
                                    ),
                                    label: const Text(
                                      'Thêm thuốc thủ công',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  if (_medicines.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    for (int idx = 0;
                                        idx < _medicines.length;
                                        idx++) ...[
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: AppColors.iceBackground,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _medicines[idx].name,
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
                                              '${_medicines[idx].dosage} • ${_medicines[idx].frequency}',
                                              textAlign: TextAlign.left,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w400,
                                                color: AppColors.iceTextSlate,
                                                height: 1.45,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            IntrinsicHeight(
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: [
                                                  Expanded(
                                                    child: OutlinedButton.icon(
                                                      onPressed: () =>
                                                          _showAddMedicineDialog(
                                                        editIndex: idx,
                                                      ),
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .surfaceLight,
                                                        foregroundColor:
                                                            AppColors.primary,
                                                        minimumSize:
                                                            const Size(0, 48),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 8,
                                                        ),
                                                        side: const BorderSide(
                                                          color:
                                                              AppColors.primary,
                                                          width: 1.5,
                                                        ),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            12,
                                                          ),
                                                        ),
                                                      ),
                                                      icon: const Icon(
                                                        Icons.edit_outlined,
                                                        size: 20,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                      label: const Text(
                                                        'Sửa thuốc',
                                                        textAlign:
                                                            TextAlign.center,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppColors.primary,
                                                          height: 1.4,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: OutlinedButton.icon(
                                                      onPressed: () async {
                                                        final confirmed =
                                                            await SeniorConfirmDialog
                                                                .show(
                                                          context,
                                                          title:
                                                              'Xóa thuốc khỏi toa?',
                                                          message:
                                                              'Bạn có chắc muốn xóa "${_medicines[idx].name}" khỏi toa thuốc này không?',
                                                          cancelLabel:
                                                              'Không, giữ lại',
                                                          confirmLabel:
                                                              'Có, xóa đi',
                                                        );
                                                        if (confirmed &&
                                                            mounted) {
                                                          setState(() {
                                                            _medicines
                                                                .removeAt(idx);
                                                            _hasUnsavedChanges =
                                                                true;
                                                          });
                                                        }
                                                      },
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .surfaceLight,
                                                        foregroundColor:
                                                            AppColors.error,
                                                        minimumSize:
                                                            const Size(0, 48),
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 8,
                                                        ),
                                                        side: const BorderSide(
                                                          color:
                                                              AppColors.error,
                                                          width: 1.5,
                                                        ),
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            12,
                                                          ),
                                                        ),
                                                      ),
                                                      icon: const Icon(
                                                        Icons
                                                            .delete_outline_rounded,
                                                        size: 20,
                                                        color: AppColors.error,
                                                      ),
                                                      label: const Text(
                                                        'Xóa',
                                                        textAlign:
                                                            TextAlign.center,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              AppColors.error,
                                                          height: 1.4,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (idx < _medicines.length - 1)
                                        const SizedBox(height: 16),
                                    ],
                                  ],
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(height: AppLayoutTokens.cardGap),

                    // 3.3 Tài liệu đính kèm
                    _buildCollapsibleModule(
                      title: 'Tài Liệu Đính Kèm',
                      subtitle: _attachedFiles.isNotEmpty
                          ? 'Đã đính kèm ${_attachedFiles.length} ảnh'
                          : 'Phiếu xét nghiệm, X-Quang, đơn thuốc',
                      icon: Icons.attach_file_outlined,
                      isExpanded: _isAttachmentsExpanded,
                      onToggle: () => setState(
                        () => _isAttachmentsExpanded = !_isAttachmentsExpanded,
                      ),
                      child: _isAttachmentsExpanded
                          ? Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: AppColors.surfaceLight,
                                      foregroundColor: AppColors.primary,
                                      minimumSize:
                                          const Size(double.infinity, 52),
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
                                    onPressed: _pickAttachment,
                                    icon: const Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 22,
                                      color: AppColors.primary,
                                    ),
                                    label: const Text(
                                      'Đính kèm ảnh từ máy / Camera',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  if (_attachedFiles.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    for (int idx = 0;
                                        idx < _attachedFiles.length;
                                        idx++) ...[
                                      _buildAttachedFileItem(
                                        _attachedFiles[idx],
                                      ),
                                      if (idx < _attachedFiles.length - 1)
                                        const SizedBox(height: 16),
                                    ],
                                  ],
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              // Primary Submit CTA duy nhất trên màn hình (52px, 100% width, bo góc 12px)
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveRecord,
                icon: _isSaving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 24,
                        color: Colors.white,
                      ),
                label: Text(
                  isEdit
                      ? 'Lưu Thay Đổi Đợt Khám'
                      : 'Lưu Đợt Khám Vào Sổ Y Tế',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachedFileItem(String filePath) {
    final name = filePath.split('/').last;
    final fileExists = File(filePath).existsSync();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 56,
              height: 56,
              color: AppColors.surfaceLight,
              child: fileExists
                  ? Image.file(File(filePath), fit: BoxFit.cover)
                  : (filePath.startsWith('assets/')
                      ? Image.asset(filePath, fit: BoxFit.cover)
                      : const Icon(
                          Icons.image_outlined,
                          color: AppColors.primary,
                          size: 28,
                        )),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              name,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.iceTextNavy,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await SeniorConfirmDialog.show(
                context,
                title: 'Xóa ảnh đính kèm?',
                message: 'Bạn có chắc muốn gỡ ảnh tài liệu này khỏi đợt khám?',
                cancelLabel: 'Không, giữ lại',
                confirmLabel: 'Có, xóa đi',
              );
              if (confirmed && mounted) {
                setState(() {
                  _attachedFiles.remove(filePath);
                  _hasUnsavedChanges = true;
                });
              }
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.surfaceLight,
              foregroundColor: AppColors.error,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: const BorderSide(color: AppColors.error, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.error,
            ),
            label: const Text(
              'Xóa',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsibleModule({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PastelIconBadge(
                    icon: icon,
                    iconColor: AppColors.primary,
                    backgroundColor: AppColors.iceAccentCream,
                    size: 46,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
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
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.checkboxBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isExpanded ? 'Thu gọn' : 'Mở ra',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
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
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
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
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
            errorMaxLines: 3,
            errorStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.error,
              height: 1.4,
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
