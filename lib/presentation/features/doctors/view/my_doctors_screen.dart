import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/doctor_contact.dart';
import '../../../common_widgets/layout/app_layout.dart';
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
              SeniorActionButton(
                label: 'Thêm bác sĩ đã khám',
                icon: Icons.person_add_alt_1_outlined,
                variant: SeniorButtonVariant.primary,
                minHeight: 52,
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
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.iceAccentCream,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.iceBorderCream,
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: SvgPicture.asset(
                          'assets/icons/ic_doctor_bag.svg',
                          width: 24,
                          height: 24,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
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
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.iceAccentCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.iceBorderCream, width: 1.5),
        image: provider != null
            ? DecorationImage(image: provider, fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: provider == null
          ? SvgPicture.asset(
              'assets/icons/ic_doctor_bag.svg',
              width: 26,
              height: 26,
              colorFilter: const ColorFilter.mode(
                AppColors.primary,
                BlendMode.srcIn,
              ),
            )
          : null,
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
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (doctor.isPrimaryDoctor)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.reportTealSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.reportTeal,
                              width: 1.5,
                            ),
                          ),
                          child: const Text(
                            'Bác sĩ theo dõi chính',
                            textAlign: TextAlign.left,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.reportTeal,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    Text(
                      doctor.fullName,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.iceTextNavy,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.iceAccentCream,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.iceBorderCream,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        doctor.specialty,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 15,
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
          ),
          const SizedBox(height: 16),
          KeyValueRow(
            label: 'Cơ sở y tế',
            value: doctor.hospitalName,
          ),
          KeyValueRow(
            label: 'Điện thoại',
            value: doctor.phoneNumber,
            valueWeight: FontWeight.w700,
          ),
          if ((doctor.lastVisitNote != null &&
                  doctor.lastVisitNote!.trim().isNotEmpty) ||
              (doctor.lastVisitDate != null &&
                  doctor.lastVisitDate!.trim().isNotEmpty)) ...[
            const SizedBox(height: 8),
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
                  Text(
                    doctor.lastVisitDate != null &&
                            doctor.lastVisitDate!.trim().isNotEmpty
                        ? 'Ghi chú khám gần nhất (${doctor.lastVisitDate})'
                        : 'Ghi chú khám gần nhất',
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                  if (doctor.lastVisitNote != null &&
                      doctor.lastVisitNote!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      doctor.lastVisitNote!,
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.iceTextNavy,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          SeniorActionButton(
            label: 'Gọi ngay • ${doctor.phoneNumber}',
            icon: Icons.phone_in_talk_outlined,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: onCallNow,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CardOutlineBtn(
                  icon: Icons.edit_outlined,
                  label: 'Chỉnh sửa',
                  color: AppColors.primary,
                  borderColor: AppColors.checkboxBorder,
                  onTap: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CardOutlineBtn(
                  icon: Icons.delete_outline_rounded,
                  label: 'Xóa',
                  color: AppColors.iceDangerText,
                  borderColor: AppColors.iceDangerText,
                  onTap: onDelete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardOutlineBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color borderColor;
  final VoidCallback onTap;

  const _CardOutlineBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: color,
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
}
