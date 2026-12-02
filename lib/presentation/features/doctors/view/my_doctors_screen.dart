import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/doctor_contact.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../viewmodel/doctors_viewmodel.dart';
import 'widgets/add_edit_doctor_sheet.dart';

class MyDoctorsScreen extends StatefulWidget {
  final DoctorsViewModel? viewModel;

  const MyDoctorsScreen({super.key, this.viewModel});

  @override
  State<MyDoctorsScreen> createState() => _MyDoctorsScreenState();
}

class _MyDoctorsScreenState extends State<MyDoctorsScreen> {
  late final DoctorsViewModel _viewModel;
  bool _ownsVm = false;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
    } else {
      _viewModel = DoctorsViewModel();
      _ownsVm = true;
    }
    _viewModel.addListener(_onVmChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onVmChanged);
    if (_ownsVm) _viewModel.dispose();
    super.dispose();
  }

  void _onVmChanged() {
    final msg = _viewModel.feedbackMessage;
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(msg, style: const TextStyle(fontSize: 16)),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      _viewModel.clearFeedback();
    }
  }

  void _openAddOrEdit([DoctorContact? doctor]) {
    AddEditDoctorSheet.show(
      context,
      existing: doctor,
      onSave: _viewModel.addOrUpdateDoctor,
    );
  }

  Future<void> _confirmDelete(DoctorContact doc) async {
    final confirmed = await SeniorConfirmDialog.show(
      context,
      title: 'Xóa bác sĩ khỏi danh bạ?',
      message:
          'Bạn có chắc muốn xóa thông tin ${doc.fullName} khỏi danh bạ bác sĩ không?',
      cancelLabel: 'Không, giữ lại',
      confirmLabel: 'Có, xóa đi',
    );
    if (confirmed && mounted) {
      await _viewModel.deleteDoctor(doc);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final doctors = _viewModel.doctors;

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: MedVaultGlassAppBar(
            title: 'Bác Sĩ Của Tôi',
            onBack: () => Navigator.pop(context),
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(
              AppLayoutTokens.screenPadding,
              16,
              AppLayoutTokens.screenPadding,
              bottomPad + 32,
            ),
            children: [
              ClinicalActionButton(
                label: 'Thêm bác sĩ đã khám',
                icon: Icons.person_add_alt_1_rounded,
                isPrimary: true,
                minHeight: 50,
                onPressed: () => _openAddOrEdit(),
              ),
              const SizedBox(height: 16),
              if (_viewModel.isLoading)
                SeniorCard(
                  padding: const EdgeInsets.all(20),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Đang tải danh bạ bác sĩ...',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextNavy,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (doctors.isEmpty)
                SeniorCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PastelIconBadge(
                        svgAsset: 'assets/icons/ic_doctor_bag.svg',
                        iconColor: AppColors.primary,
                        backgroundColor: AppColors.iceAccentCream,
                        size: 48,
                        iconSize: 24,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Chưa lưu bác sĩ nào',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Bấm nút "Thêm bác sĩ đã khám" ở trên để lưu số điện thoại, bệnh viện và lời dặn của bác sĩ.',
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
                )
              else
                for (int i = 0; i < doctors.length; i++) ...[
                  _DoctorEditorialCard(
                    doctor: doctors[i],
                    onCallNow: () => _viewModel.callDoctorNow(doctors[i]),
                    onEdit: () => _openAddOrEdit(doctors[i]),
                    onDelete: () => _confirmDelete(doctors[i]),
                  ),
                  if (i < doctors.length - 1) const SizedBox(height: 16),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _DoctorEditorialCard extends StatelessWidget {
  final DoctorContact doctor;
  final VoidCallback onCallNow;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DoctorEditorialCard({
    required this.doctor,
    required this.onCallNow,
    required this.onEdit,
    required this.onDelete,
  });

  Widget _buildDoctorAvatar() {
    ImageProvider? provider;
    final path = doctor.avatarPath;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('assets/')) {
        provider = AssetImage(path);
      } else if (!path.startsWith('http') && File(path).existsSync()) {
        provider = FileImage(File(path));
      }
    }
    if (provider == null) {
      return const PastelIconBadge(
        svgAsset: 'assets/icons/ic_doctor_bag.svg',
        iconColor: AppColors.primary,
        backgroundColor: AppColors.iceAccentCream,
        size: 64,
        iconSize: 28,
      );
    }
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.iceAccentCream,
        borderRadius: BorderRadius.circular(14),
        image: DecorationImage(image: provider, fit: BoxFit.cover),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SeniorCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDoctorAvatar(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (doctor.isPrimaryDoctor)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 5),
                        child: ClinicalStatusPill(
                          label: 'Bác sĩ theo dõi chính',
                          foregroundColor: AppColors.tealAccent,
                          backgroundColor: AppColors.tonalTealBg,
                          icon: Icons.verified_rounded,
                        ),
                      ),
                    Text(
                      doctor.fullName,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: AppColors.iceTextNavy,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClinicalStatusPill(
                      label: doctor.specialty,
                      foregroundColor: AppColors.heroBlueStart,
                      backgroundColor: AppColors.tonalBlueBg,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.local_hospital_rounded,
                size: 16,
                color: AppColors.iceTextSlate,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  doctor.hospitalName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.iceTextNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.phone_rounded,
                size: 16,
                color: AppColors.heroBlueStart,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  doctor.phoneNumber,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: AppColors.iceTextNavy,
                  ),
                ),
              ),
            ],
          ),
          if ((doctor.lastVisitNote != null &&
                  doctor.lastVisitNote!.trim().isNotEmpty) ||
              (doctor.lastVisitDate != null &&
                  doctor.lastVisitDate!.trim().isNotEmpty)) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.lastVisitDate != null &&
                            doctor.lastVisitDate!.trim().isNotEmpty
                        ? 'Khám gần nhất (${doctor.lastVisitDate})'
                        : 'Ghi chú khám gần nhất',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.heroBlueStart,
                    ),
                  ),
                  if (doctor.lastVisitNote != null &&
                      doctor.lastVisitNote!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      doctor.lastVisitNote!,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClinicalActionButton(
                  label: 'Gọi ngay • ${doctor.phoneNumber}',
                  icon: Icons.phone_in_talk_rounded,
                  isPrimary: true,
                  backgroundColor: AppColors.tealAccent,
                  foregroundColor: Colors.white,
                  minHeight: 48,
                  onPressed: onCallNow,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.tonalBlueBg,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(14),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.edit_rounded,
                      size: 20,
                      color: AppColors.heroBlueStart,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: AppColors.tonalCoralBg,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(14),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: AppColors.coralAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
