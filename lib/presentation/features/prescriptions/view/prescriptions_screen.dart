import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../../../routes/app_routes.dart';
import '../../assistant/view/medical_assistant_sheet.dart';
import '../../emergency_card/view/widgets/ice_bottom_nav_bar.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../viewmodel/prescriptions_state.dart';
import '../viewmodel/prescriptions_viewmodel.dart';
import 'widgets/prescription_ocr_result_modal.dart';
import 'widgets/rx_active_plan_card.dart';
import 'widgets/rx_adherence_summary_card.dart';
import 'widgets/rx_dose_slot_card.dart';
import 'widgets/rx_header.dart';
import 'widgets/rx_pharmacist_advice_card.dart';
import 'widgets/rx_quick_actions_row.dart';

/// Màn hình Quản Lý Toa Thuốc & Lịch Uống đồng bộ Sapphire Blue:
/// - Khi chưa có đơn thuốc: gộp thành Empty Hero Card gọn, không lặp thông tin trống 3 lần
/// - Khi có đơn thuốc: Vòng tiến độ tuân thủ + Lịch từng cữ + Tác vụ nhắc chuông gọn phía dưới.
class PrescriptionsScreen extends StatefulWidget {
  final bool showBottomNav;
  final PrescriptionsViewModel? viewModel;
  final VoidCallback? onOpenAssistant;

  const PrescriptionsScreen({
    super.key,
    this.showBottomNav = true,
    this.viewModel,
    this.onOpenAssistant,
  });

  @override
  State<PrescriptionsScreen> createState() => _PrescriptionsScreenState();
}

class _PrescriptionsScreenState extends State<PrescriptionsScreen> {
  late final PrescriptionsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = (widget.viewModel ?? PrescriptionsViewModel())
      ..addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_onViewModelChanged)
      ..dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    final message = _viewModel.state.lastActionMessage;
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
          backgroundColor: AppColors.heroBlueStart,
          behavior: SnackBarBehavior.floating,
        ),
      );
    _viewModel.clearActionMessage();
  }

  void _onNavTabSelected(int index) {
    if (index == 2) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
  }

  void _openOcrModal() {
    PrescriptionOcrResultModal.show(
      context,
      onApplyResult: (result) async {
        await _viewModel.saveOcrPrescription(result);
      },
    );
  }

  void _openAssistant() {
    if (widget.onOpenAssistant != null) {
      widget.onOpenAssistant!();
    } else {
      MedicalAssistantSheet.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final now = DateTime.now();

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        final firstDueIndex = state.slots.indexWhere(
          (s) => s.status == DoseSlotStatus.dueSoon,
        );
        final isEmpty = state.slots.isEmpty;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: AppColors.iceBackground,
            body: Column(
              children: [
                RxHeader(
                  onProfileTap: () =>
                      Navigator.pushNamed(context, AppRoutes.profile),
                  onOpenAssistant: _openAssistant,
                ),
                Expanded(
                  child: Stack(
                    children: [
                      ListView(
                        padding: EdgeInsets.fromLTRB(
                          AppLayoutTokens.screenPadding,
                          16,
                          AppLayoutTokens.screenPadding,
                          bottomPadding + (widget.showBottomNav ? 100 : 32),
                        ),
                        children: [
                          if (isEmpty) ...[
                            // Trạng thái chưa có đơn thuốc: Gọn 1 khối tập trung + 2 CTA rõ ràng
                            _buildEmptyHeroCard(now),
                            const SizedBox(height: 16),
                            _buildTestReminderCard(),
                            const SizedBox(height: 12),
                            CleanCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Dọn thông báo nhắc lịch cũ',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.iceTextNavy,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Nếu bạn từng đặt lịch nhắc cũ trên thiết bị, chạm để tắt toàn bộ chuông tồn đọng.',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: AppColors.iceTextSlate,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ClinicalActionButton(
                                    label: 'Hủy sạch chuông thông báo cũ',
                                    icon: Icons.notifications_off_outlined,
                                    isPrimary: false,
                                    onPressed: _viewModel.clearAllReminders,
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            // Trạng thái đang có đơn thuốc: Dashboard tuân thủ + Lịch từng cữ
                            RxAdherenceSummaryCard(
                              dayTitle: state.dayTitle,
                              planSubtitle: state.planSubtitle,
                              completedCount: state.completedCount,
                              totalCount: state.totalCount,
                              adherencePercent: state.adherencePercent,
                              nextDoseHighlight: state.nextDoseHighlight,
                            ),
                            const SizedBox(height: 14),
                            RxQuickActionsRow(
                              emphasizePrimary: firstDueIndex == -1,
                              onAddPrescription: () => Navigator.pushNamed(
                                context,
                                AppRoutes.addRecord,
                              ),
                              onScanOcr: _openOcrModal,
                            ),
                            const SizedBox(height: 10),
                            _buildTestReminderCard(),
                            const SizedBox(height: 20),

                            // Tiêu đề Section gọn — không bị cắt chữ '...'
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Lịch nhắc thuốc hôm nay',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                      color: AppColors.iceTextNavy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ClinicalStatusPill(
                                  label: '${now.day}/${now.month}',
                                  foregroundColor: AppColors.heroBlueStart,
                                  backgroundColor: AppColors.tonalBlueBg,
                                  icon: Icons.calendar_today_rounded,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int i = 0;
                                    i < state.slots.length;
                                    i++) ...[
                                  RxDoseSlotCard(
                                    slot: state.slots[i],
                                    emphasizePrimary: i == firstDueIndex,
                                    onMarkTaken: () => _viewModel
                                        .markDoseTaken(state.slots[i].id),
                                    onSnooze: () => _viewModel
                                        .snoozeDose(state.slots[i].id),
                                  ),
                                  if (i < state.slots.length - 1)
                                    const SizedBox(
                                      height: AppLayoutTokens.cardGap,
                                    ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 20),

                            if (state.activePlan != null)
                              RxActivePlanCard(
                                plan: state.activePlan!,
                                pharmacistAdvice: state.pharmacistAdvice,
                                onDetailTap: () => _viewModel.notifyUser(
                                  'Đang xem chi tiết đơn thuốc: ${state.activePlan!.title}',
                                ),
                              )
                            else if (state.pharmacistAdvice != null)
                              RxPharmacistAdviceCard(
                                advice: state.pharmacistAdvice!,
                              ),
                          ],
                        ],
                      ),
                      if (widget.showBottomNav)
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: IceBottomNavBar(
                            selectedIndex: 2,
                            onSelectTab: _onNavTabSelected,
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

  Widget _buildEmptyHeroCard(DateTime now) {
    return CleanCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.tonalBlueBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.medication_rounded,
                  size: 28,
                  color: AppColors.heroBlueStart,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hôm nay, ${now.day}/${now.month}/${now.year}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.heroBlueStart,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Chưa Có Đơn Thuốc Nào',
                      style: TextStyle(
                        fontSize: 18.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: AppColors.iceTextNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Thêm toa thuốc mới hoặc chụp ảnh đơn thuốc bác sĩ để app tự động chia cữ Sáng • Trưa • Tối và nhắc uống đúng giờ.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          RxQuickActionsRow(
            emphasizePrimary: true,
            onAddPrescription: () =>
                Navigator.pushNamed(context, AppRoutes.addRecord),
            onScanOcr: _openOcrModal,
          ),
        ],
      ),
    );
  }

  Widget _buildTestReminderCard() {
    return CleanCard(
      onTap: _viewModel.testSendInstantReminder,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: const Row(
        children: [
          PastelIconBadge(
            icon: Icons.notifications_active_rounded,
            iconColor: AppColors.heroBlueStart,
            backgroundColor: AppColors.tonalBlueBg,
            size: 40,
            iconSize: 20,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Bấm để thử chuông báo thức uống thuốc ngay lập tức',
              textAlign: TextAlign.left,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.iceTextNavy,
                height: 1.35,
              ),
            ),
          ),
          SizedBox(width: 8),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColors.iceTextSlate,
          ),
        ],
      ),
    );
  }
}
