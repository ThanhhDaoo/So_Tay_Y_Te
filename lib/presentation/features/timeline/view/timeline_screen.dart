import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../routes/app_routes.dart';
import '../../emergency_card/view/widgets/ice_bottom_nav_bar.dart';
import '../../main_shell/view/main_shell_screen.dart';
import '../viewmodel/timeline_state.dart';
import '../viewmodel/timeline_viewmodel.dart';
import 'widgets/timeline_header.dart';
import 'widgets/timeline_record_card.dart';
import 'widgets/timeline_search_filter_bar.dart';
import 'widgets/timeline_sticky_fab.dart';
import 'widgets/timeline_vitals_bento.dart';

/// Màn hình Dòng Thời Gian Bệnh Án chuẩn Trợ năng cho người lớn tuổi (45-70 tuổi).
class TimelineScreen extends StatefulWidget {
  final bool showBottomNav;

  const TimelineScreen({super.key, this.showBottomNav = true});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late final TimelineViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = TimelineViewModel()..addListener(_onViewModelChanged);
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
    if (index == 0) return;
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

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        final records = state.filteredRecords;
        final activeYear =
            records.isNotEmpty ? records.first.year : DateTime.now().year;
        final showStickyFab = state.records.isNotEmpty;

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          body: Column(
            children: [
              TimelineHeader(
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
                        bottomPadding + (widget.showBottomNav ? 152 : 96),
                      ),
                      children: [
                        // Cụm 1: Tìm kiếm & Lọc nhanh
                        TimelineSearchFilterBar(
                          controller: _viewModel.searchController,
                          onSearchChanged: _viewModel.updateSearchQuery,
                          onFilterTap: () => _viewModel.notifyUser(
                            'Đang lọc theo: ${state.selectedFilterId}',
                          ),
                          filters: state.filters,
                          selectedFilterId: state.selectedFilterId,
                          onSelectFilter: _viewModel.selectFilter,
                        ),
                        const SizedBox(height: AppLayoutTokens.sectionGap),

                        // Cụm 2: Sinh hiệu mới nhất (2x2 Bento cỡ chữ lớn)
                        TimelineVitalsBento(
                          bloodPressure: state.latestBloodPressure,
                          heartRate: state.latestHeartRate,
                          spo2: state.latestSpo2,
                          bloodSugar: state.latestBloodSugar,
                          onViewReports: () => Navigator.pushNamed(
                            context,
                            AppRoutes.vitalReports,
                          ),
                        ),
                        const SizedBox(height: AppLayoutTokens.sectionGap),

                        // Cụm 3: Dòng thời gian bệnh án
                        SectionContainer(
                          title: 'Dòng thời gian bệnh án',
                          iconAsset: 'assets/icons/ic_timeline_history.svg',
                          bottomSpacing: 0,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              'Năm $activeYear',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                                height: 1.4,
                              ),
                            ),
                          ),
                          child: _buildChronologicalSpine(
                            records,
                            hasUnfilteredRecords: state.records.isNotEmpty,
                          ),
                        ),
                      ],
                    ),
                    if (showStickyFab)
                      Positioned(
                        right: AppLayoutTokens.screenPadding,
                        bottom: bottomPadding +
                            (widget.showBottomNav ? 80 : 16),
                        child: TimelineStickyFab(
                          onPressed: () async {
                            final res = await Navigator.pushNamed(
                              context,
                              AppRoutes.addRecord,
                            );
                            if (res == true) {
                              _viewModel.loadRecords();
                            }
                          },
                        ),
                      ),
                    if (widget.showBottomNav)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: IceBottomNavBar(
                          selectedIndex: 0,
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

  Widget _buildChronologicalSpine(
    List<TimelineRecordItem> records, {
    bool hasUnfilteredRecords = false,
  }) {
    if (records.isEmpty) {
      if (hasUnfilteredRecords) {
        return CleanCard(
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
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 28,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Không tìm thấy bệnh án phù hợp',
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
                'Không có đợt khám nào khớp với từ khóa hoặc bộ lọc hiện tại.',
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
                icon: const Icon(
                  Icons.filter_alt_off_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
                label: const Text(
                  'Xóa bộ lọc tìm kiếm',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
                onPressed: () {
                  _viewModel.searchController.clear();
                  _viewModel.updateSearchQuery('');
                  _viewModel.selectFilter('all');
                },
              ),
            ],
          ),
        );
      }
      return CleanCard(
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
              child: const Icon(
                Icons.medical_information_outlined,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Chưa Có Hồ Sơ Đợt Khám Nào',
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
              'Hãy thêm đợt khám đầu tiên để lưu trữ chẩn đoán, đơn thuốc và kết quả xét nghiệm.',
              textAlign: TextAlign.left,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextSlate,
                height: 1.45,
              ),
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
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                size: 22,
                color: Colors.white,
              ),
              label: const Text(
                'Thêm Đợt Khám Đầu Tiên',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              onPressed: () async {
                final res = await Navigator.pushNamed(
                  context,
                  AppRoutes.addRecord,
                );
                if (res == true) {
                  _viewModel.loadRecords();
                }
              },
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < records.length; i++) ...[
          if (i > 0 && records[i].year != records[i - 1].year) ...[
            const SizedBox(height: 8),
            _buildYearSeparator(records[i].year),
            const SizedBox(height: 16),
          ],
          TimelineRecordCard(
            record: records[i],
            onOpenDetail: () async {
              final res = await Navigator.pushNamed(
                context,
                AppRoutes.recordDetail,
                arguments: records[i].id,
              );
              if (res == true) {
                _viewModel.loadRecords();
              }
            },
            onViewAllDocs: () =>
                Navigator.pushNamed(context, AppRoutes.documents),
            onViewPrescription: () =>
                Navigator.pushNamed(context, AppRoutes.prescriptions),
          ),
          if (i < records.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildYearSeparator(int year) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
      ),
      child: Text(
        'Năm $year',
        textAlign: TextAlign.left,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.iceTextNavy,
          height: 1.4,
        ),
      ),
    );
  }
}
