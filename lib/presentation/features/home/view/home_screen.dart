import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../assistant/view/medical_assistant_sheet.dart';
import '../viewmodel/home_state.dart';
import '../viewmodel/home_viewmodel.dart';
import 'widgets/home_blood_pressure_card.dart';
import 'widgets/home_commercial_sections.dart';
import 'widgets/home_medication_tasks_section.dart';
import 'widgets/home_user_time_header.dart';
import 'widgets/manual_blood_pressure_sheet.dart';
import 'widgets/medication_reminder_popup.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectMainTab;
  final VoidCallback? onOpenAssistant;
  final HomeViewModel? viewModel;
  final bool enableAutoMedicationPopup;

  const HomeScreen({
    super.key,
    this.onSelectMainTab,
    this.onOpenAssistant,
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
                  fillColor: AppColors.iceBackground,
                  hintText: 'VD: Đo đường huyết',
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextSlate,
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
                    borderSide: const BorderSide(
                      color: AppColors.heroBlueStart,
                      width: 1.5,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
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
                  fillColor: AppColors.iceBackground,
                  hintText: 'VD: 09:00',
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    color: AppColors.iceTextSlate,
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
                    borderSide: const BorderSide(
                      color: AppColors.heroBlueStart,
                      width: 1.5,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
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

  void _openAssistant() {
    if (widget.onOpenAssistant != null) {
      widget.onOpenAssistant!();
    } else {
      MedicalAssistantSheet.show(
        context,
        onSwitchMainTab: widget.onSelectMainTab,
      );
    }
  }

  Future<void> _openBpScan() async {
    final saved = await Navigator.pushNamed(
      context,
      AppRoutes.scanBloodPressure,
    );
    if (saved == true) {
      _viewModel.loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.iceBackground,
            body: RefreshIndicator(
              color: AppColors.heroBlueStart,
              onRefresh: _viewModel.loadDashboard,
              child: ListView(
                padding: EdgeInsets.only(bottom: bottomPad + 104),
                children: [
                  // KHỐI 1: Hero Header chuyển sắc xanh Sapphire + Thanh AI + 4 Tiện ích nhanh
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
                    onOpenAssistant: _openAssistant,
                    onScanBp: _openBpScan,
                    onOpenTimeline: () => Navigator.pushNamed(
                      context,
                      AppRoutes.timeline,
                    ),
                    onOpenDoctors: () => Navigator.pushNamed(
                      context,
                      AppRoutes.myDoctors,
                    ),
                    onOpenReports: () => Navigator.pushNamed(
                      context,
                      AppRoutes.vitalReports,
                    ),
                    onAddRecord: () => Navigator.pushNamed(
                      context,
                      AppRoutes.addRecord,
                    ),
                    onOpenDocuments: () => Navigator.pushNamed(
                      context,
                      AppRoutes.documents,
                    ),
                    onOpenHealthVideos: () => Navigator.pushNamed(
                      context,
                      AppRoutes.healthVideos,
                    ),
                    onOpenNutrition: () => Navigator.pushNamed(
                      context,
                      AppRoutes.nutritionSupplements,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: AppLayoutTokens.horizontalScreenPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Banner Tư vấn & Quảng cáo Đối tác kiểu Long Châu ngay dưới thanh tiện ích
                        HomePromoCarouselSection(
                          onOpenPaywall: () => Navigator.pushNamed(
                            context,
                            AppRoutes.paywall,
                          ),
                          onOpenPrescriptions: () =>
                              widget.onSelectMainTab?.call(2),
                          onOpenDoctors: () => Navigator.pushNamed(
                            context,
                            AppRoutes.myDoctors,
                          ),
                          onOpenAssistant: _openAssistant,
                        ),
                        const SizedBox(height: 20),

                        // KHỐI 2: Huyết áp hằng ngày + Thước đo phân vùng màu
                        HomeBloodPressureCard(
                          comparison: state.bpComparison,
                          onOpenCharts: () => Navigator.pushNamed(
                            context,
                            AppRoutes.vitalReports,
                          ),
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
                          onScanMachine: _openBpScan,
                        ),
                        const SizedBox(height: 24),

                        // KHỐI 3: Tiến độ thuốc & Việc cần làm
                        HomeMedicationTasksSection(
                          medicationProgress: state.medicationProgress,
                          tasks: state.todayTasks,
                          onOpenMedicationPopup: () => _openMedicationPopup(),
                          onToggleTask: _viewModel.toggleTask,
                          onAddCustomTask: _showAddTaskDialog,
                        ),
                        const SizedBox(height: 24),

                        // KHỐI 4: Tổng quan sức khỏe dạng Bento Grid 2x2
                        _buildHealthOverviewBento(state.healthOverview),
                        const SizedBox(height: 24),

                        // KHỐI 6: Chăm sóc chủ động (Dải thẻ ngang hiện đại)
                        _buildCareProgramsStrip(),
                        const SizedBox(height: 24),

                        // KHỐI 7: Sản phẩm & Thiết bị Y tế gợi ý (Sẵn sàng thương mại hóa)
                        HomeCommercialShowcaseSection(
                          onOpenNutrition: () => Navigator.pushNamed(
                            context,
                            AppRoutes.nutritionSupplements,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // KHỐI 8: Cẩm nang sống khỏe mỗi ngày cho người cao tuổi
                        const HomeDailyHealthTipsSection(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHealthOverviewBento(HomeHealthOverviewSummary summary) {
    final hasAllergy = summary.allergies.isNotEmpty;
    final chronicText = summary.chronicConditions.isNotEmpty
        ? summary.chronicConditions.join(', ')
        : 'Ổn định • Chưa ghi nhận';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClinicalSectionHeaderRow(
          title: 'Tổng quan sức khỏe',
          actionLabel: 'Biểu đồ',
          onActionTap: () =>
              Navigator.pushNamed(context, AppRoutes.vitalReports),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _BentoInfoTile(
                  icon: Icons.water_drop_rounded,
                  iconColor: AppColors.coralAccent,
                  iconBg: AppColors.tonalCoralBg,
                  label: 'Nhóm máu',
                  value: summary.bloodType,
                  valueLarge: true,
                  subtitle: hasAllergy
                      ? 'Dị ứng: ${summary.allergies.first}'
                      : 'Chưa ghi nhận dị ứng',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoInfoTile(
                  icon: Icons.monitor_weight_rounded,
                  iconColor: AppColors.tealAccent,
                  iconBg: AppColors.tonalTealBg,
                  label: 'Thể trạng',
                  value: summary.bmiStatusText,
                  subtitle: summary.heightWeightText,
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
                child: _BentoInfoTile(
                  icon: Icons.health_and_safety_rounded,
                  iconColor: AppColors.indigoAccent,
                  iconBg: AppColors.tonalIndigoBg,
                  label: 'Bệnh nền theo dõi',
                  value: chronicText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoInfoTile(
                  icon: Icons.event_note_rounded,
                  iconColor: AppColors.heroBlueStart,
                  iconBg: AppColors.tonalBlueBg,
                  label: 'Khám gần nhất',
                  value: summary.latestCheckupSummary,
                ),
              ),
            ],
          ),
        ),
        if (hasAllergy) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.tonalCoralBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: SvgPicture.asset(
                    'assets/icons/ic_prof_allergy_alert.svg',
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppColors.coralAccent,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Dị ứng: ${summary.allergies.join(', ')} — Luôn báo bác sĩ trước khi nhận đơn.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceDangerText,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCareProgramsStrip() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ClinicalSectionHeaderRow(
          title: 'Chăm sóc & Hướng dẫn',
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 144,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              _HorizontalFeatureCard(
                title: 'Video sức khỏe',
                subtitle: 'Bài tập dưỡng sinh, khớp gối & thở',
                badge: 'Bài tập tại nhà',
                icon: Icons.play_circle_filled_rounded,
                gradientColors: const [
                  Color(0xFF0F766E),
                  Color(0xFF14B8A6),
                ],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.healthVideos,
                ),
              ),
              const SizedBox(width: 12),
              _HorizontalFeatureCard(
                title: 'Dinh dưỡng & Thuốc bổ',
                subtitle: 'Thực đơn nên ăn, nên kiêng & TPCN',
                badge: 'Gợi ý ăn uống',
                icon: Icons.spa_rounded,
                gradientColors: const [
                  AppColors.heroBlueStart,
                  AppColors.heroBlueEnd,
                ],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.nutritionSupplements,
                ),
              ),
              const SizedBox(width: 12),
              _HorizontalFeatureCard(
                title: 'Thẻ Cấp Cứu ICE',
                subtitle: 'Gọi người thân & 115 chỉ 1 chạm',
                badge: 'Khẩn cấp',
                icon: Icons.emergency_rounded,
                gradientColors: const [
                  Color(0xFFBE123C),
                  Color(0xFFE11D48),
                ],
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.emergencyCard,
                  arguments: true,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BentoInfoTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String? subtitle;
  final bool valueLarge;

  const _BentoInfoTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    this.subtitle,
    this.valueLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextSlate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: valueLarge ? 22 : 15,
              fontWeight: FontWeight.w700,
              color: AppColors.iceTextNavy,
              height: 1.25,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HorizontalFeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _HorizontalFeatureCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 236,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(icon, size: 24, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.35,
                        ),
                      ),
                    ],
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
