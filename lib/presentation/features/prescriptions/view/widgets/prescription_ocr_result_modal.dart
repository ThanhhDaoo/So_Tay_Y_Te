import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/services/ocr_service.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class PrescriptionOcrResultModal extends StatefulWidget {
  final ValueChanged<ParsedPrescriptionResult>? onApplyResult;
  final OcrService? ocrService;

  const PrescriptionOcrResultModal({
    super.key,
    this.onApplyResult,
    this.ocrService,
  });

  static Future<void> show(
    BuildContext context, {
    ValueChanged<ParsedPrescriptionResult>? onApplyResult,
    OcrService? ocrService,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PrescriptionOcrResultModal(
        onApplyResult: onApplyResult,
        ocrService: ocrService,
      ),
    );
  }

  @override
  State<PrescriptionOcrResultModal> createState() =>
      _PrescriptionOcrResultModalState();
}

class _PrescriptionOcrResultModalState
    extends State<PrescriptionOcrResultModal> {
  late final OcrService _ocrService;
  bool _ownsOcrService = false;
  bool _isLoading = false;
  bool _showRawText = false;
  ParsedPrescriptionResult? _result;

  @override
  void initState() {
    super.initState();
    if (widget.ocrService != null) {
      _ocrService = widget.ocrService!;
    } else if (sl.isRegistered<OcrService>()) {
      _ocrService = sl<OcrService>();
    } else {
      _ocrService = OcrServiceImpl();
      _ownsOcrService = true;
    }
  }

  @override
  void dispose() {
    if (_ownsOcrService) {
      _ocrService.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAndProcess(ImageSource source) async {
    setState(() => _isLoading = true);
    try {
      final imagePath = await _ocrService.pickImage(source: source);
      if (imagePath != null && mounted) {
        final parsed = await _ocrService.processPrescriptionImage(imagePath);
        if (mounted) {
          setState(() {
            _result = parsed;
            _showRawText = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lỗi khi quét ảnh đơn thuốc: $e',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmRemoveMedicine(int index) async {
    if (_result == null || index < 0 || index >= _result!.medicines.length) {
      return;
    }
    final med = _result!.medicines[index];
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Xóa thuốc bóc tách?',
      message: 'Bạn có chắc muốn xóa "${med.name}" khỏi danh sách thuốc không?',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa đi',
    );
    if (confirmed && mounted && _result != null) {
      final updatedMeds = List<ParsedMedicineItem>.from(_result!.medicines)
        ..removeAt(index);
      setState(() {
        _result = ParsedPrescriptionResult(
          rawText: _result!.rawText,
          prescriptionType: _result!.prescriptionType,
          doctorName: _result!.doctorName,
          hospital: _result!.hospital,
          diagnosis: _result!.diagnosis,
          advice: _result!.advice,
          medicines: updatedMeds,
          imagePath: _result!.imagePath,
        );
      });
    }
  }

  void _showAddOrEditMedDialog({int? editIndex}) {
    if (_result == null) return;
    final existing = (editIndex != null &&
            editIndex >= 0 &&
            editIndex < _result!.medicines.length)
        ? _result!.medicines[editIndex]
        : null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final dosageCtrl =
        TextEditingController(text: existing?.dosage ?? '1 viên/lần');
    final instCtrl = TextEditingController(
      text: existing?.instruction ?? 'Ngày uống 2 lần sau ăn',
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
          existing != null
              ? 'Chỉnh Sửa Thuốc Bóc Tách'
              : 'Bổ Sung Thuốc Vào Đơn',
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
                label: 'Tên thuốc & hàm lượng',
              ),
              const SizedBox(height: 16),
              _buildDialogInputField(
                controller: dosageCtrl,
                label: 'Số lượng / Liều lượng',
              ),
              const SizedBox(height: 16),
              _buildDialogInputField(
                controller: instCtrl,
                label: 'Cách uống',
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
                  if (nameCtrl.text.trim().isEmpty) return;
                  final newItem = ParsedMedicineItem(
                    name: nameCtrl.text.trim(),
                    dosage: dosageCtrl.text.trim(),
                    instruction: instCtrl.text.trim(),
                  );
                  final updatedMeds =
                      List<ParsedMedicineItem>.from(_result!.medicines);
                  if (existing != null) {
                    updatedMeds[editIndex!] = newItem;
                  } else {
                    updatedMeds.add(newItem);
                  }
                  setState(() {
                    _result = ParsedPrescriptionResult(
                      rawText: _result!.rawText,
                      prescriptionType: _result!.prescriptionType,
                      doctorName: _result!.doctorName,
                      hospital: _result!.hospital,
                      diagnosis: _result!.diagnosis,
                      advice: _result!.advice,
                      medicines: updatedMeds,
                      imagePath: _result!.imagePath,
                    );
                  });
                  Navigator.pop(ctx);
                },
                icon: const Icon(
                  Icons.check_rounded,
                  size: 22,
                  color: Colors.white,
                ),
                label: Text(
                  existing != null ? 'Cập nhật thuốc' : 'Thêm thuốc',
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

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: AppColors.softCardShadow,
        ),
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Row kèm nút Đóng có chữ tiếng Việt rõ ràng
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.document_scanner_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Quét Toa Thuốc Bằng AI',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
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
            const SizedBox(height: 8),
            const Text(
              'Nhận diện tiếng Việt có dấu trên đơn thuốc bệnh viện, phòng khám & nhà thuốc, tự động bóc tách chẩn đoán, tên thuốc và liều uống.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),

            if (_isLoading) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.iceBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                        strokeWidth: 3,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Đang phân tích hình ảnh và bóc tách đơn thuốc...',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (_result == null) ...[
              // Xếp dọc 2 nút Chụp Camera (Primary) & Chọn Ảnh (Outlined) rộng 100%, cao 52px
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
                    onPressed: () => _pickAndProcess(ImageSource.camera),
                    icon: const Icon(
                      Icons.camera_alt_rounded,
                      size: 24,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Chụp Camera',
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
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      minimumSize: const Size(double.infinity, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _pickAndProcess(ImageSource.gallery),
                    icon: const Icon(
                      Icons.photo_library_rounded,
                      size: 24,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Chọn Ảnh',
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
            ] else ...[
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_result!.imagePath != null &&
                          File(_result!.imagePath!).existsSync()) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            height: 96,
                            width: double.infinity,
                            child: Image.file(
                              File(_result!.imagePath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.iceBackground,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.local_hospital_rounded,
                                    size: 22,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _result!.hospital ??
                                        'Cơ sở y tế (Chưa ghi trên đơn)',
                                    textAlign: TextAlign.left,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.iceTextNavy,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Chẩn đoán / Đơn thuốc: ${_result!.diagnosis ?? "Chưa nhận diện chẩn đoán"}',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.iceTextNavy,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bác sĩ kê đơn: ${_result!.doctorName ?? "Chưa rõ tên bác sĩ"}',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: AppColors.iceTextSlate,
                                height: 1.45,
                              ),
                            ),
                            if (_result!.advice != null &&
                                _result!.advice!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Lời dặn: ${_result!.advice!}',
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.iceTextSlate,
                                  height: 1.45,
                                ),
                              ),
                            ],
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(
                                height: 1,
                                thickness: 1.5,
                                color: AppColors.divider,
                              ),
                            ),
                            Text(
                              'Danh sách thuốc bóc tách (${_result!.medicines.length} loại):',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () => _showAddOrEditMedDialog(),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surfaceLight,
                                foregroundColor: AppColors.primary,
                                minimumSize: const Size(double.infinity, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                              label: const Text(
                                'Thêm thuốc vào đơn',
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
                            if (_result!.medicines.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.iceAllergyBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _result!.rawText.trim().isEmpty
                                      ? 'Không nhận diện được chữ trên ảnh đã chọn. Hãy chụp thẳng góc, đủ sáng vào tờ đơn thuốc hoặc bấm "Thêm thuốc vào đơn".'
                                      : 'Đã đọc được văn bản trên ảnh nhưng chưa thấy dòng thuốc chuẩn hàm lượng (mg/ml/viên). Bạn có thể xem văn bản gốc bên dưới hoặc bấm "Thêm thuốc vào đơn".',
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.iceCriticalBadge,
                                    height: 1.45,
                                  ),
                                ),
                              )
                            else
                              for (int idx = 0;
                                  idx < _result!.medicines.length;
                                  idx++) ...[
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: AppColors.softCardShadow,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${idx + 1}. ${_result!.medicines[idx].name} (${_result!.medicines[idx].dosage})',
                                        textAlign: TextAlign.left,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.iceTextNavy,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _result!.medicines[idx].instruction,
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
                                                    _showAddOrEditMedDialog(
                                                  editIndex: idx,
                                                ),
                                                style: OutlinedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.surfaceLight,
                                                  foregroundColor:
                                                      AppColors.primary,
                                                  minimumSize:
                                                      const Size(0, 48),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                                  side: const BorderSide(
                                                    color: AppColors.primary,
                                                    width: 1.5,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 20,
                                                  color: AppColors.primary,
                                                ),
                                                label: const Text(
                                                  'Sửa',
                                                  textAlign: TextAlign.center,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.primary,
                                                    height: 1.4,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: () =>
                                                    _confirmRemoveMedicine(idx),
                                                style: OutlinedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.surfaceLight,
                                                  foregroundColor:
                                                      AppColors.error,
                                                  minimumSize:
                                                      const Size(0, 48),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                                  side: const BorderSide(
                                                    color: AppColors.error,
                                                    width: 1.5,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      12,
                                                    ),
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
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.error,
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
                                if (idx < _result!.medicines.length - 1)
                                  const SizedBox(height: 16),
                              ],
                            if (_result!.rawText.trim().isNotEmpty) ...[
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: () => setState(
                                  () => _showRawText = !_showRawText,
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.surfaceLight,
                                  foregroundColor: AppColors.iceTextNavy,
                                  minimumSize: const Size(double.infinity, 48),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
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
                                icon: Icon(
                                  _showRawText
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 22,
                                  color: AppColors.primary,
                                ),
                                label: Text(
                                  _showRawText
                                      ? 'Ẩn văn bản gốc đọc từ ảnh'
                                      : 'Xem toàn bộ chữ đọc từ ảnh',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.iceTextNavy,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              if (_showRawText) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: AppColors.softCardShadow,
                                  ),
                                  child: Text(
                                    _result!.rawText,
                                    textAlign: TextAlign.left,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.iceTextSlate,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Xếp dọc 2 nút Lưu Vào Lịch Uống Thuốc (Primary) & Quét lại (Outlined) 100% chiều ngang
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
                    onPressed: (_result!.medicines.isEmpty &&
                            _result!.rawText.trim().isEmpty)
                        ? null
                        : () {
                            widget.onApplyResult?.call(_result!);
                            Navigator.pop(context);
                          },
                    icon: const Icon(
                      Icons.check_circle_rounded,
                      size: 22,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Lưu Vào Lịch Uống Thuốc',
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
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      minimumSize: const Size(double.infinity, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => setState(() => _result = null),
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 22,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Quét lại ảnh khác',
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
            ],
          ],
        ),
      ),
    );
  }
}
