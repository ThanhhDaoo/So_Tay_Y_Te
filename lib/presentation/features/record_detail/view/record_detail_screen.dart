import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/pdf_report_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/medical_event.dart';
import '../../../../domain/entities/medicine.dart';
import '../../../../domain/entities/prescription.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../domain/repositories/auth_repository.dart';
import '../../../../domain/repositories/medical_record_repository.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../add_record/view/add_record_screen.dart';

class RecordDetailScreen extends StatefulWidget {
  final String recordId;
  final PdfReportService? pdfReportService;
  final MedicalRecordRepository? repository;

  const RecordDetailScreen({
    super.key,
    required this.recordId,
    this.pdfReportService,
    this.repository,
  });

  @override
  State<RecordDetailScreen> createState() => _RecordDetailScreenState();
}

class _RecordDetailScreenState extends State<RecordDetailScreen> {
  late MedicalEvent _event;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEvent();
  }

  MedicalEvent _createFallbackEvent() {
    if (widget.recordId == 'REC-2024-0418' || widget.recordId == 'sample') {
      return MedicalEvent(
        id: 'REC-2024-0418',
        title: 'Viêm dạ dày & Trào ngược dạ dày thực quản (GERD Độ A)',
        description:
            'Đau âm ỉ vùng thượng vị sau ăn, ợ chua nhiều về đêm. Xét nghiệm vi khuẩn HP dương tính.',
        date: DateTime(2024, 4, 18, 9, 30),
        type: MedicalEventType.generalCheckup,
        facilityName: 'Bệnh viện Đa khoa Quốc tế Vinmec Central Park',
        doctorName: 'BS. Trần Văn Hùng',
        department: 'Khoa Tiêu hóa - Gan mật • Phòng khám VIP 3',
        diagnosis: 'Viêm dạ dày & Trào ngược dạ dày thực quản (GERD Độ A)',
        bloodPressure: '120/78',
        heartRate: '72',
        spo2: '98',
        temperature: '36.8',
        prescription: Prescription(
          id: 'RX-2024-089',
          doctorName: 'BS. Trần Văn Hùng',
          hospital: 'Bệnh viện Đa khoa Quốc tế Vinmec Central Park',
          issuedDate: DateTime(2024, 4, 18),
          durationDays: 14,
          medicines: const [
            Medicine(
              id: 'm1',
              name: 'Nexium Mups 40mg',
              dosage: '40mg • 1 viên/ngày',
              frequency: 'Trước ăn sáng 30p',
            ),
            Medicine(
              id: 'm2',
              name: 'Amoxicillin 500mg',
              dosage: '500mg • 2 viên/ngày',
              frequency: 'Sau ăn no',
            ),
            Medicine(
              id: 'm3',
              name: 'Clarithromycin 500mg',
              dosage: '500mg • 2 viên/ngày',
              frequency: 'Sau ăn no',
            ),
            Medicine(
              id: 'm4',
              name: 'Gaviscon Dual Action',
              dosage: '1 gói • 3 lần/ngày',
              frequency: 'Sau ăn trưa/tối',
            ),
          ],
        ),
        attachments: const [
          'assets/images/img_doc_endoscopy.png',
          'assets/images/img_doc_blood_test.png',
          'assets/images/img_doc_xray.png',
        ],
      );
    }
    return MedicalEvent(
      id: widget.recordId.isNotEmpty ? widget.recordId : 'REC-CHUA-CO',
      title: 'Hồ sơ đợt khám',
      description: 'Chưa có thông tin diễn tiến bệnh.',
      date: DateTime.now(),
      type: MedicalEventType.generalCheckup,
      facilityName: 'Chưa cập nhật cơ sở khám',
      doctorName: 'Chưa cập nhật bác sĩ',
      department: 'Khám tổng quát',
      diagnosis: 'Chưa cập nhật chẩn đoán',
      bloodPressure: null,
      heartRate: null,
      prescription: null,
      attachments: const [],
    );
  }

  Future<void> _loadEvent() async {
    setState(() => _isLoading = true);
    try {
      final repo = widget.repository ??
          (sl.isRegistered<MedicalRecordRepository>()
              ? sl<MedicalRecordRepository>()
              : null);
      if (repo != null && widget.recordId.isNotEmpty) {
        final loaded = await repo.getMedicalEventById(widget.recordId);
        if (loaded != null) {
          setState(() {
            _event = loaded;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (_) {}

    setState(() {
      _event = _createFallbackEvent();
      _isLoading = false;
    });
  }

  Future<UserProfile?> _loadCurrentPatientProfile() async {
    if (!sl.isRegistered<AuthRepository>()) return null;
    try {
      final authRepo = sl<AuthRepository>();
      final session = await authRepo.getActiveSession();
      if (session == null) {
        return await authRepo.getCurrentUser();
      }
      final details = await authRepo.getUserProfileDetails(session.id);
      final rawAllergies = details?['allergies']?.toString().trim() ?? '';
      final rawConditions =
          details?['chronic_conditions']?.toString().trim() ?? '';
      final allergyList = rawAllergies.isNotEmpty
          ? rawAllergies
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList()
          : const <String>[];
      final conditionList = rawConditions.isNotEmpty
          ? rawConditions
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList()
          : const <String>[];
      final emergency = details?['emergency_contact']?.toString().trim();

      return UserProfile(
        id: session.id,
        fullName: session.fullName,
        dateOfBirth: session.dateOfBirth != null
            ? DateTime.tryParse(session.dateOfBirth!)
            : null,
        bloodType: session.bloodType,
        allergies: allergyList,
        chronicConditions: conditionList,
        emergencyContact: (emergency != null &&
                emergency.isNotEmpty &&
                !emergency.contains('@'))
            ? emergency
            : (!session.primaryContact.contains('@')
                ? session.primaryContact
                : null),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _exportPdf(BuildContext context) async {
    final pdfService = widget.pdfReportService ??
        (sl.isRegistered<PdfReportService>()
            ? sl<PdfReportService>()
            : PdfReportServiceImpl());
    try {
      final profile = await _loadCurrentPatientProfile();
      await pdfService.printRecord(record: _event, patientProfile: profile);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lỗi xuất PDF: $e',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        );
      }
    }
  }

  Future<void> _sharePdf(BuildContext context) async {
    final pdfService = widget.pdfReportService ??
        (sl.isRegistered<PdfReportService>()
            ? sl<PdfReportService>()
            : PdfReportServiceImpl());
    try {
      final profile = await _loadCurrentPatientProfile();
      await pdfService.shareRecordPdf(record: _event, patientProfile: profile);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Lỗi chia sẻ PDF: $e',
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
        );
      }
    }
  }

  Future<void> _onEdit() async {
    final res = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddRecordScreen(recordToEdit: _event),
      ),
    );
    if (res == true) {
      _loadEvent();
    }
  }

  Future<void> _onDelete() async {
    final confirm = await SeniorConfirmDialog.show(
      context,
      title: 'Xác nhận xóa bệnh án?',
      message:
          'Bạn có chắc chắn muốn xóa hồ sơ đợt khám này? Dữ liệu sau khi xóa sẽ không thể khôi phục lại.',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa đi',
    );

    if (!confirm || !mounted) return;

    try {
      final repo = widget.repository ??
          (sl.isRegistered<MedicalRecordRepository>()
              ? sl<MedicalRecordRepository>()
              : null);
      if (repo != null) {
        await repo.deleteMedicalEvent(_event.id);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Đã xóa thành công đợt khám khỏi sổ y tế.',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Không thể xóa đợt khám: $e',
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showImagePreview(
    BuildContext context,
    String title,
    String imagePath,
  ) {
    final isAsset = imagePath.startsWith('assets/');
    final file = File(imagePath);

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppColors.softCardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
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
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(ctx).pop(),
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
              ),
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                child: InteractiveViewer(
                  minScale: 0.9,
                  maxScale: 3.0,
                  child: isAsset
                      ? Image.asset(
                          imagePath,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              _buildImageError(),
                        )
                      : (file.existsSync()
                          ? Image.file(
                              file,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildImageError(),
                            )
                          : _buildImageError()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      height: 220,
      color: AppColors.iceBackground,
      alignment: Alignment.center,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_not_supported_outlined,
            size: 40,
            color: AppColors.iceTextSlate,
          ),
          SizedBox(height: 8),
          Text(
            'Không thể hiển thị hình ảnh này',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.iceBackground,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final medicines = _event.prescription?.medicines ?? [];
    final attachments = _event.attachments;
    final formattedDate =
        '${_event.date.day.toString().padLeft(2, '0')}/${_event.date.month.toString().padLeft(2, '0')}/${_event.date.year}';
    final doctorLabel =
        _event.doctorName != null && _event.doctorName!.isNotEmpty
            ? (_event.doctorName!.startsWith('BS')
                ? _event.doctorName!
                : 'BS. ${_event.doctorName}')
            : 'Chưa cập nhật bác sĩ';

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      appBar: MedVaultGlassAppBar(
        title: 'Chi Tiết Bệnh Án',
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          32 + bottomPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          // Hàng nút phụ Tải PDF & Chia sẻ rộng rãi 2 cột, cao 48px, không cắt chữ trên 360px
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _exportPdf(context),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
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
                    icon: const Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Tải PDF',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                    onPressed: () => _sharePdf(context),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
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
                    icon: const Icon(
                      Icons.share_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Chia sẻ',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cụm 1: Thẻ Tổng quan Đợt khám & Cơ sở điều trị
          CleanCard(
            padding: const EdgeInsets.all(AppLayoutTokens.heroCardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Ngày khám: $formattedDate',
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        height: 1.4,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.iceBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${_event.id.toUpperCase()}',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _event.title,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                KeyValueRow(
                  label: 'Cơ sở y tế',
                  value: (_event.facilityName != null &&
                          _event.facilityName!.isNotEmpty)
                      ? _event.facilityName!
                      : 'Chưa cập nhật cơ sở khám',
                ),
                if (_event.department != null && _event.department!.isNotEmpty)
                  KeyValueRow(
                    label: 'Chuyên khoa',
                    value: _event.department!,
                  ),
                KeyValueRow(
                  label: 'Bác sĩ điều trị',
                  value: doctorLabel,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppLayoutTokens.sectionGap),

          // Cụm 2: Chẩn đoán lâm sàng & Diễn tiến
          SectionContainer(
            title: 'Chẩn Đoán & Diễn Tiến Lâm Sàng',
            icon: Icons.health_and_safety_outlined,
            bottomSpacing: AppLayoutTokens.sectionGap,
            child: CleanCard(
              padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (_event.diagnosis != null &&
                            _event.diagnosis!.trim().isNotEmpty)
                        ? _event.diagnosis!.trim()
                        : _event.title,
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
                    (_event.description != null &&
                            _event.description!.trim().isNotEmpty)
                        ? _event.description!.trim()
                        : 'Chưa có ghi chú triệu chứng / diễn tiến lâm sàng.',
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
          ),

          // Cụm 3: Chỉ số sinh hiệu lưới 2x2 cỡ chữ 28px Bold
          SectionContainer(
            title: 'Chỉ Số Sinh Hiệu Đo Lúc Khám',
            icon: Icons.monitor_heart_outlined,
            bottomSpacing: AppLayoutTokens.sectionGap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildVitalTile(
                          label: 'Huyết áp',
                          value: (_event.bloodPressure != null &&
                                  _event.bloodPressure!.trim().isNotEmpty)
                              ? _event.bloodPressure!.trim()
                              : '--',
                          unit: 'mmHg',
                          icon: Icons.monitor_heart_outlined,
                          accent: AppColors.reportTeal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildVitalTile(
                          label: 'Nhịp tim',
                          value: (_event.heartRate != null &&
                                  _event.heartRate!.trim().isNotEmpty)
                              ? _event.heartRate!.trim()
                              : '--',
                          unit: 'bpm',
                          icon: Icons.favorite_border_rounded,
                          accent: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildVitalTile(
                          label: 'SpO2 (Oxy máu)',
                          value: (_event.spo2 != null &&
                                  _event.spo2!.trim().isNotEmpty)
                              ? _event.spo2!.trim()
                              : '--',
                          unit: '%',
                          icon: Icons.air_rounded,
                          accent: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildVitalTile(
                          label: 'Nhiệt độ cơ thể',
                          value: (_event.temperature != null &&
                                  _event.temperature!.trim().isNotEmpty)
                              ? _event.temperature!.trim()
                              : '--',
                          unit: '°C',
                          icon: Icons.thermostat_rounded,
                          accent: AppColors.iceCriticalBadge,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Cụm 4: Toa thuốc điều trị ngoại trú
          SectionContainer(
            title: _event.prescription?.durationDays != null
                ? 'Toa Thuốc Điều Trị Ngoại Trú (${_event.prescription!.durationDays} Ngày)'
                : 'Toa Thuốc Điều Trị Ngoại Trú',
            icon: Icons.medication_outlined,
            bottomSpacing: AppLayoutTokens.sectionGap,
            child: CleanCard(
              padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
              child: medicines.isEmpty
                  ? const Text(
                      'Chưa có toa thuốc chỉ định cho đợt khám này.',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: AppColors.iceTextSlate,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.45,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < medicines.length; i++) ...[
                          _buildMedicationItem(
                            stt: '${i + 1}',
                            name: medicines[i].name,
                            dosage: medicines[i].dosage,
                            duration: medicines[i].frequency,
                          ),
                          if (i < medicines.length - 1)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                            ),
                        ],
                      ],
                    ),
            ),
          ),

          // Cụm 5: Tài liệu & Kết quả cận lâm sàng
          SectionContainer(
            title:
                'Tài Liệu & Kết Quả Cận Lâm Sàng (${attachments.length})',
            icon: Icons.folder_open_outlined,
            bottomSpacing: 24,
            child: CleanCard(
              padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
              child: attachments.isEmpty
                  ? const Text(
                      'Chưa có tài liệu đính kèm.',
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: AppColors.iceTextSlate,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.45,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < attachments.length; i++) ...[
                          _buildAttachmentRow(
                            context: context,
                            title: attachments[i].split('/').last,
                            subtitle: 'Bấm để phóng to hình ảnh',
                            imagePath: attachments[i],
                          ),
                          if (i < attachments.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
            ),
          ),

          // Nhóm nút thao tác cuối trang xếp dọc 100% chiều ngang, cao 52px
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Primary CTA duy nhất (10% màu chủ đạo)
              ElevatedButton.icon(
                onPressed: () => _exportPdf(context),
                icon: const Icon(
                  Icons.print_rounded,
                  size: 22,
                  color: Colors.white,
                ),
                label: const Text(
                  'Xuất Bản PDF',
                  textAlign: TextAlign.center,
                  style: TextStyle(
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
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
                label: const Text(
                  'Chỉnh sửa đợt khám',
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
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 22,
                  color: AppColors.error,
                ),
                label: const Text(
                  'Xóa bệnh án này',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                    height: 1.4,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  foregroundColor: AppColors.error,
                  minimumSize: const Size(double.infinity, 52),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  side: const BorderSide(color: AppColors.error, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalTile({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
    required Color accent,
  }) {
    final hasValue = value != '--';
    return CleanCard(
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PastelIconBadge(
                icon: icon,
                iconColor: accent,
                size: 44,
                iconSize: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.left,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: hasValue
                        ? AppColors.iceTextNavy
                        : AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  unit,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextSlate,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentRow({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String imagePath,
  }) {
    final isAsset = imagePath.startsWith('assets/');
    final file = File(imagePath);

    return InkWell(
      onTap: () => _showImagePreview(context, title, imagePath),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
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
                child: isAsset
                    ? Image.asset(
                        imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                          Icons.image_outlined,
                          color: AppColors.primary,
                        ),
                      )
                    : (file.existsSync()
                        ? Image.file(
                            file,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.image_outlined,
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(
                            Icons.image_outlined,
                            color: AppColors.primary,
                          )),
              ),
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
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppColors.iceTextSlate,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary, width: 1.5),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.zoom_in_rounded, size: 20, color: AppColors.primary),
                  SizedBox(width: 4),
                  Text(
                    'Xem',
                    style: TextStyle(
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
    );
  }

  Widget _buildMedicationItem({
    required String stt,
    required String name,
    required String dosage,
    required String duration,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.iceAccentCream,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            stt,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                textAlign: TextAlign.left,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$dosage • $duration',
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
    );
  }
}
