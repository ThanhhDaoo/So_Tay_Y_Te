import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../viewmodel/home_state.dart';
import '../viewmodel/home_viewmodel.dart';
import 'widgets/home_blood_pressure_card.dart';
import 'widgets/home_medication_tasks_section.dart';
import 'widgets/home_user_time_header.dart';
import 'widgets/manual_blood_pressure_sheet.dart';
import 'widgets/medication_reminder_popup.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectMainTab;
  final HomeViewModel? viewModel;
  final bool enableAutoMedicationPopup;

  const HomeScreen({
    super.key,
    this.onSelectMainTab,
    this.viewModel,
    this.enableAutoMedicationPopup = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel;
  bool _ownsViewModel = false;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
    } else {
      _viewModel = HomeViewModel();
      _ownsViewModel = true;
    }
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted) return;
    final state = _viewModel.state;

    final msg = state.feedbackMessage;
    if (msg != null && msg.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              msg,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      _viewModel.clearFeedback();
    }

    if (widget.enableAutoMedicationPopup &&
        state.shouldAutoPromptMedication &&
        state.medicationProgress.nextPendingSlot != null) {
      final reminder = state.medicationProgress.nextPendingSlot!;
      _viewModel.markAutoPromptHandled();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _openMedicationPopup(reminderSlotId: reminder.slotId);
      });
    }
  }

  void _openMedicationPopup({String? reminderSlotId}) {
    final progress = _viewModel.state.medicationProgress;
    if (progress.allSlots.isEmpty) {
      widget.onSelectMainTab?.call(2);
      return;
    }
    final target = (reminderSlotId != null
            ? progress.allSlots
                .where((s) => s.slotId == reminderSlotId)
                .firstOrNull
            : null) ??
        progress.nextPendingSlot ??
        progress.allSlots.first;

    MedicationReminderPopup.show(
      context,
      reminder: target,
      onMarkTaken: () => _viewModel.markPopupMedicationTaken(target),
      onSnoozeLater: () => _viewModel.snoozePopupMedication(target),
    );
  }

  Future<void> _showAddTaskDialog() async {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '09:00');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Thêm Việc Cần Làm',
          textAlign: TextAlign.left,
          style: TextStyle(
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
              const Text(
                'Tên công việc',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleCtrl,
                autofocus: true,
                style: const TextStyle(
                  fontSize: 17,
                  color: AppColors.iceTextNavy,
                  height: 1.45,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  hintText: 'VD: Đo đường huyết',
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextSlate,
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Giờ nhắc',
                textAlign: TextAlign.left,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.iceTextNavy,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: timeCtrl,
                style: const TextStyle(
                  fontSize: 17,
                  color: AppColors.iceTextNavy,
                  height: 1.45,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  hintText: 'VD: 09:00',
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextSlate,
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SeniorActionButton(
                label: 'Thêm việc',
                icon: Icons.add_task_rounded,
                variant: SeniorButtonVariant.primary,
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) return;
                  Navigator.pop(ctx);
                  _viewModel.addCustomTask(
                    title,
                    timeLabel: timeCtrl.text.trim(),
                  );
                },
              ),
              const SizedBox(height: 12),
              SeniorActionButton(
                label: 'Đóng lại',
                icon: Icons.close_rounded,
                variant: SeniorButtonVariant.secondaryOutline,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: const MedVaultGlassAppBar(
            title: 'Sổ Tay Y Tế',
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _viewModel.loadDashboard,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppLayoutTokens.screenPadding,
                16,
                AppLayoutTokens.screenPadding,
                bottomPad + 144,
              ),
              children: [
                // KHỐI 1: Header thông tin bệnh nhân & thời gian thực
                HomeUserTimeHeader(
                  fullName: state.fullName,
                  ageLabel: state.ageLabel,
                  genderLabel: state.genderLabel,
                  avatarPath: state.avatarPath,
                  onOpenEmergencyCard: () => Navigator.pushNamed(
                    context,
                    AppRoutes.emergencyCard,
                    arguments: true,
                  ),
                  onTapProfile: () => widget.onSelectMainTab?.call(3),
                ),
                const SizedBox(height: SeniorTokens.sectionGap),

                // KHỐI 2: Huyết áp hằng ngày (Ưu tiên số 1)
                HomeBloodPressureCard(
                  comparison: state.bpComparison,
                  onUpdateManual: () {
                    ManualBloodPressureSheet.show(
                      context,
                      previousLog: state.bpComparison.today ??
                          state.bpComparison.yesterday,
                      onSave: (sys, dia, pulse, note) =>
                          _viewModel.saveManualBloodPressure(
                        systolic: sys,
                        diastolic: dia,
                        heartRate: pulse,
                        note: note,
                      ),
                    );
                  },
                  onScanMachine: () async {
                    final saved = await Navigator.pushNamed(
                      context,
                      AppRoutes.scanBloodPressure,
                    );
                    if (saved == true) {
                      _viewModel.loadDashboard();
                    }
                  },
                ),

                // KHỐI 3: Việc cần làm & Tiến độ uống thuốc
                HomeMedicationTasksSection(
                  medicationProgress: state.medicationProgress,
                  tasks: state.todayTasks,
                  onOpenMedicationPopup: () => _openMedicationPopup(),
                  onToggleTask: _viewModel.toggleTask,
                  onAddCustomTask: _showAddTaskDialog,
                ),

                // KHỐI 4: Tổng quan sức khỏe chung
                _buildHealthOverviewBlock(state.healthOverview),

                // KHỐI 5: Lưới Tiện ích sức khỏe (2 cột rộng rãi, tự co giãn chiều cao)
                SeniorSectionBlock(
                  title: 'Tiện ích chăm sóc sức khỏe',
                  subtitle: 'Chạm vào từng mục để mở trang chuyên biệt',
                  icon: Icons.grid_view_rounded,
                  iconColor: AppColors.primary,
                  bottomSpacing: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: SeniorBigGridCard(
                                title: 'Hồ sơ bệnh án',
                                subtitle: 'Tiền sử, lưu ý đặc biệt & đợt khám',
                                icon: Icons.assignment_outlined,
                                svgAsset:
                                    'assets/icons/ic_timeline_history.svg',
                                accentColor: AppColors.primary,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.timeline,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SeniorBigGridCard(
                                title: 'Bác sĩ của tôi',
                                subtitle: 'Danh bạ bác sĩ khám & gọi trực tiếp',
                                icon: Icons.medical_services_outlined,
                                svgAsset: 'assets/icons/ic_doctor_bag.svg',
                                accentColor: AppColors.reportTeal,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.myDoctors,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: SeniorBigGridCard(
                                title: 'Video sức khỏe',
                                subtitle: 'Bài tập dưỡng sinh, khớp gối & thở',
                                icon: Icons.play_circle_outline_rounded,
                                accentColor: AppColors.primary,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.healthVideos,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SeniorBigGridCard(
                                title: 'Dinh dưỡng & Thuốc bổ',
                                subtitle: 'Thực đơn nên ăn, nên kiêng & TPCN',
                                icon: Icons.spa_outlined,
                                accentColor: AppColors.reportTeal,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.nutritionSupplements,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHealthOverviewBlock(HomeHealthOverviewSummary summary) {
    return SeniorSectionBlock(
      title: 'Tổng quan sức khỏe',
      subtitle: 'Thông số cơ thể & bệnh lý đang theo dõi',
      iconAsset: 'assets/icons/ic_vitals_pulse.svg',
      iconColor: AppColors.primary,
      trailing: SeniorLabeledIconButton(
        icon: Icons.insights_rounded,
        label: 'Biểu đồ',
        onTap: () => Navigator.pushNamed(context, AppRoutes.vitalReports),
      ),
      child: SeniorCard(
        padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const PastelIconBadge(
                    icon: Icons.water_drop_rounded,
                    iconColor: AppColors.iceDangerText,
                    backgroundColor: AppColors.iceDangerBg,
                    size: 46,
                    iconSize: 24,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Nhóm máu',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          summary.bloodType,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.iceTextNavy,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            KeyValueRow(
              label: 'Thể trạng',
              value: summary.bmiStatusText,
            ),
            KeyValueRow(
              label: 'Chiều cao • Cân nặng',
              value: summary.heightWeightText,
            ),
            KeyValueRow(
              label: 'Bệnh nền theo dõi',
              value: summary.chronicConditions.isNotEmpty
                  ? summary.chronicConditions.join(', ')
                  : 'Ổn định • Chưa ghi nhận',
            ),
            if (summary.allergies.isNotEmpty)
              KeyValueRow(
                label: 'Cảnh báo dị ứng',
                value: summary.allergies.join(', '),
                valueColor: AppColors.iceDangerText,
                valueWeight: FontWeight.w700,
              ),
            KeyValueRow(
              label: 'Khám gần nhất',
              value: summary.latestCheckupSummary,
            ),
            if (summary.allergies.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.iceDangerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.iceDangerText,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: SvgPicture.asset(
                        'assets/icons/ic_prof_allergy_alert.svg',
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(
                          AppColors.iceDangerText,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Luôn thông báo tiền sử dị ứng cho bác sĩ trước khi nhận đơn.',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceDangerText,
                          height: 1.45,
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
    );
  }
}
