import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../routes/app_routes.dart';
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

/// Màn hình Quản Lý Toa Thuốc & Lịch Uống chuẩn Trợ năng cho người lớn tuổi (45-70 tuổi).
class PrescriptionsScreen extends StatefulWidget {
  final bool showBottomNav;
  final PrescriptionsViewModel? viewModel;

  const PrescriptionsScreen({
    super.key,
    this.showBottomNav = true,
    this.viewModel,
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
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    _viewModel.clearActionMessage();
  }

  void _onNavTabSelected(int index) {
    if (index == 1) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MainShellScreen(initialIndex: index),
      ),
    );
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

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          body: Column(
            children: [
              RxHeader(
                onProfileTap: () =>
                    Navigator.pushNamed(context, AppRoutes.profile),
              ),
              Expanded(
                child: Stack(
                  children: [
                    ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppLayoutTokens.screenPadding,
                        16,
                        AppLayoutTokens.screenPadding,
                        bottomPadding + (widget.showBottomNav ? 104 : 32),
                      ),
                      children: [
                        // Cụm 1: Tóm tắt tuân thủ & Thao tác nhanh
                        RxAdherenceSummaryCard(
                          dayTitle: state.dayTitle,
                          planSubtitle: state.planSubtitle,
                          completedCount: state.completedCount,
                          totalCount: state.totalCount,
                          adherencePercent: state.adherencePercent,
                          nextDoseHighlight: state.nextDoseHighlight,
                        ),
                        const SizedBox(height: AppLayoutTokens.cardGap),
                        RxQuickActionsRow(
                          emphasizePrimary: firstDueIndex == -1,
                          onAddPrescription: () =>
                              Navigator.pushNamed(context, AppRoutes.addRecord),
                          onScanOcr: () {
                            PrescriptionOcrResultModal.show(
                              context,
                              onApplyResult: (result) async {
                                await _viewModel.saveOcrPrescription(result);
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Material(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            onTap: _viewModel.testSendInstantReminder,
                            borderRadius: BorderRadius.circular(12),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 52),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.checkboxBorder,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.notifications_active_outlined,
                                      size: 22,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Bấm để thử chuông báo thức uống thuốc ngay lập tức',
                                        textAlign: TextAlign.left,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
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
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppLayoutTokens.sectionGap),

                        // Cụm 2: Lịch nhắc thuốc hôm nay
                        SectionContainer(
                          title: 'Lịch nhắc thuốc hôm nay',
                          iconAsset: 'assets/icons/ic_rx_clock_schedule.svg',
                          bottomSpacing: AppLayoutTokens.sectionGap,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.checkboxBorder,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              'Ngày ${now.day}/${now.month}/${now.year}',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextSlate,
                                height: 1.4,
                              ),
                            ),
                          ),
                          child: state.slots.isEmpty
                              ? CleanCard(
                                  borderColor: AppColors.checkboxBorder,
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: AppColors.iceAccentCream,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppColors.iceBorderCream,
                                            width: 1.5,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(
                                          Icons.notifications_off_outlined,
                                          size: 28,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Chưa Có Đơn Thuốc Nào',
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
                                        'Bạn chưa có lịch nhắc uống thuốc đang hoạt động. Mọi thông báo nhắc lịch cũ đã được tắt.',
                                        textAlign: TextAlign.left,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.iceTextSlate,
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      OutlinedButton.icon(
                                        onPressed: _viewModel.clearAllReminders,
                                        icon: const Icon(
                                          Icons.notifications_off_outlined,
                                          size: 22,
                                          color: AppColors.primary,
                                        ),
                                        label: const Text(
                                          'Hủy sạch chuông thông báo cũ',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                            height: 1.4,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.surfaceLight,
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
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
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
                        ),

                        // Cụm 3: Đơn thuốc đang điều trị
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
                    ),
                    if (widget.showBottomNav)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: IceBottomNavBar(
                          selectedIndex: 1,
                          onSelectTab: _onNavTabSelected,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
