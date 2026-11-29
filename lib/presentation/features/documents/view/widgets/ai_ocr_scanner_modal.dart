import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/services/ocr_service.dart';
import '../../../../../core/services/user_session_manager.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/medical_event.dart';
import '../../../../../domain/entities/medicine.dart';
import '../../../../../domain/entities/prescription.dart';
import '../../../../../domain/repositories/medical_record_repository.dart';
import '../../../../routes/app_routes.dart';
import '../../viewmodel/documents_state.dart';
import '../../viewmodel/documents_viewmodel.dart';

class AiOcrScannerModal extends StatefulWidget {
  final VoidCallback onScanComplete;
  final OcrService? ocrService;
  final DocumentsViewModel? documentsViewModel;

  const AiOcrScannerModal({
    super.key,
    required this.onScanComplete,
    this.ocrService,
    this.documentsViewModel,
  });

  static void show(
    BuildContext context, {
    required VoidCallback onScanComplete,
    OcrService? ocrService,
    DocumentsViewModel? documentsViewModel,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AiOcrScannerModal(
        onScanComplete: onScanComplete,
        ocrService: ocrService,
        documentsViewModel: documentsViewModel,
      ),
    );
  }

  @override
  State<AiOcrScannerModal> createState() => _AiOcrScannerModalState();
}

class _AiOcrScannerModalState extends State<AiOcrScannerModal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final OcrService _ocrService;
  bool _ownsOcrService = false;
  bool _isProcessing = false;
  bool _isDone = false;
  bool _isSaving = false;
  ParsedPrescriptionResult? _scannedResult;
  String? _scannedImagePath;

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
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      _animController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    if (_ownsOcrService) {
      _ocrService.dispose();
    }
    _animController.dispose();
    super.dispose();
  }

  Future<void> _triggerCapture({
    ImageSource source = ImageSource.camera,
  }) async {
    setState(() => _isProcessing = true);

    try {
      AppRoutes.isExternalPickerActive = true;
      final String? imagePath;
      try {
        imagePath = await _ocrService.pickImage(source: source);
      } finally {
        AppRoutes.isExternalPickerActive = false;
      }
      if (imagePath == null) {
        if (mounted) {
          setState(() => _isProcessing = false);
        }
        return;
      }

      final parsed = await _ocrService.processPrescriptionImage(imagePath);
      if (mounted) {
        setState(() {
          _scannedImagePath = imagePath;
          _scannedResult = parsed;
          _isProcessing = false;
          _isDone = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Không thể phân tích ảnh: $e',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveAndClose() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final res = _scannedResult;
      const uuid = Uuid();
      bool savedAsMedicalEvent = false;

      if (res != null &&
          res.medicines.isNotEmpty &&
          _scannedImagePath != null &&
          sl.isRegistered<MedicalRecordRepository>()) {
        try {
          final now = DateTime.now();
          final meds = res.medicines.map((item) {
            return Medicine(
              id: uuid.v4(),
              name: item.name,
              dosage: item.dosage,
              frequency: item.instruction,
            );
          }).toList();

          final event = MedicalEvent(
            id: uuid.v4(),
            memberId: AppSessionNotifier.instance.activeMemberId,
            title: res.diagnosis != null && res.diagnosis!.isNotEmpty
                ? 'Đơn thuốc: ${res.diagnosis}'
                : 'Đơn thuốc quét từ ảnh',
            description: res.advice,
            date: now,
            type: MedicalEventType.generalCheckup,
            facilityName: res.hospital,
            doctorName: res.doctorName,
            diagnosis: res.diagnosis,
            prescription: Prescription(
              id: uuid.v4(),
              doctorName: res.doctorName ?? 'Bác sĩ kê đơn',
              hospital: res.hospital,
              issuedDate: now,
              medicines: meds,
              note: res.advice,
            ),
            attachments: [_scannedImagePath!],
            createdAt: now,
            updatedAt: now,
          );
          await sl<MedicalRecordRepository>().saveMedicalEvent(event);
          savedAsMedicalEvent = true;
        } catch (_) {}
      }

      if (!savedAsMedicalEvent &&
          widget.documentsViewModel != null &&
          _scannedImagePath != null) {
        final findings = (res != null && res.medicines.isNotEmpty)
            ? res.medicines
                .map(
                  (m) => {
                    'label': m.name,
                    'value': '${m.dosage} • ${m.instruction}',
                    'status': 'Đã bóc tách',
                  },
                )
                .toList()
            : <Map<String, String>>[
                {
                  'label': 'Chẩn đoán / Nội dung',
                  'value': res?.diagnosis?.isNotEmpty == true
                      ? res!.diagnosis!
                      : (res?.rawText.trim().isNotEmpty == true
                          ? res!.rawText.trim().split('\n').first
                          : 'Đã lưu ảnh chụp gốc'),
                  'status': 'Hoàn tất',
                },
              ];

        await widget.documentsViewModel!.addDocument(
          title: res?.diagnosis != null && res!.diagnosis!.isNotEmpty
              ? 'Đơn thuốc: ${res.diagnosis}'
              : 'Toa thuốc quét bằng AI OCR',
          category: DocumentCategory.prescriptions,
          filePath: _scannedImagePath!,
          hospital:
              res?.hospital?.isNotEmpty == true ? res!.hospital : 'Cơ sở y tế',
          findings: findings,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onScanComplete();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _buildExtractedSummaryText() {
    final r = _scannedResult;
    if (r == null) return 'Chưa có dữ liệu quét.';
    final lines = <String>[];
    if (r.hospital != null && r.hospital!.isNotEmpty) {
      lines.add('• Cơ sở y tế: ${r.hospital}');
    }
    if (r.diagnosis != null && r.diagnosis!.isNotEmpty) {
      lines.add('• Chẩn đoán / Loại đơn: ${r.diagnosis}');
    }
    if (r.doctorName != null && r.doctorName!.isNotEmpty) {
      lines.add('• Bác sĩ kê đơn: ${r.doctorName}');
    }
    if (r.medicines.isNotEmpty) {
      for (final m in r.medicines) {
        lines.add('• Thuốc: ${m.name} (${m.dosage}) — ${m.instruction}');
      }
    } else if (r.rawText.trim().isNotEmpty) {
      final preview = r.rawText
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .take(5)
          .join('\n');
      lines.add('• Nội dung đọc được:\n$preview');
    } else {
      lines.add(
        '• Không phát hiện chữ rõ nét trên ảnh. Hãy bấm "Quét lại" và chụp thẳng góc, đủ ánh sáng.',
      );
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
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
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                bottom: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.document_scanner_outlined,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'AI OCR Scanner Pro',
                    textAlign: TextAlign.left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                  onPressed: () => Navigator.pop(context),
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

          // Scanner Viewport / Extracted Result
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isDone ? AppColors.success : AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _isDone
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.reportTealSoft,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.success,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.success,
                                      size: 24,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Trích Xuất Thành Công (100%)',
                                        textAlign: TextAlign.left,
                                        style: TextStyle(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 18,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _buildExtractedSummaryText(),
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                  color: AppColors.iceTextNavy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_scannedImagePath != null &&
                                File(_scannedImagePath!).existsSync())
                              Image.file(
                                File(_scannedImagePath!),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              )
                            else
                              Image.asset(
                                'assets/images/img_doc_blood_test.png',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            Container(
                              color: AppColors.surfaceDark.withValues(
                                alpha: 0.45,
                              ),
                            ),
                            Positioned.fill(
                              child: AnimatedBuilder(
                                animation: _animController,
                                builder: (context, _) {
                                  return Align(
                                    alignment: Alignment(
                                      0,
                                      (_animController.value * 2) - 1.0,
                                    ),
                                    child: Container(
                                      height: 3,
                                      color: AppColors.primaryLight,
                                    ),
                                  );
                                },
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.all(16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.checkboxBorder,
                                  width: 1.5,
                                ),
                              ),
                              child: const Text(
                                'Đặt thẳng toa thuốc hoặc phiếu xét nghiệm ở nơi đủ ánh sáng rồi bấm nút bên dưới.',
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.iceTextNavy,
                                  height: 1.45,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),

          // Control footer — xếp dọc 100% chiều ngang chống tràn trên màn 360px
          Container(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPadding),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              border: Border(
                top: BorderSide(color: AppColors.checkboxBorder, width: 1.5),
              ),
            ),
            child: _isDone
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveAndClose,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.archive_outlined,
                                size: 22,
                                color: Colors.white,
                              ),
                        label: Text(
                          _isSaving ? 'Đang lưu...' : 'Lưu Vào Kho Tài Liệu',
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
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          minimumSize: const Size(double.infinity, 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _isDone = false;
                          _scannedResult = null;
                          _scannedImagePath = null;
                        }),
                        icon: const Icon(
                          Icons.refresh_rounded,
                          size: 22,
                          color: AppColors.iceTextNavy,
                        ),
                        label: const Text(
                          'Quét lại',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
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
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _isProcessing
                            ? null
                            : () => _triggerCapture(source: ImageSource.camera),
                        icon: _isProcessing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt_outlined,
                                size: 22,
                                color: Colors.white,
                              ),
                        label: Text(
                          _isProcessing ? 'Đang quét...' : 'Chụp Quét',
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
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          minimumSize: const Size(double.infinity, 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _isProcessing
                            ? null
                            : () =>
                                _triggerCapture(source: ImageSource.gallery),
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 22,
                          color: AppColors.primary,
                        ),
                        label: const Text(
                          'Chọn từ album',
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
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
