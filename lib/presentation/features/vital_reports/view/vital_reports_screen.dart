import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../viewmodel/vital_reports_state.dart';
import '../viewmodel/vital_reports_viewmodel.dart';
import 'widgets/a4_medical_summary_preview.dart';
import 'widgets/clinical_context_header_card.dart';
import 'widgets/vital_confidentiality_notice.dart';
import 'widgets/vital_report_action_buttons.dart';
import 'widgets/vital_reports_header.dart';
import 'widgets/vital_telemetry_chart_card.dart';

class VitalReportsScreen extends StatefulWidget {
  final bool showBottomNav;

  const VitalReportsScreen({
    super.key,
    this.showBottomNav = true,
  });

  @override
  State<VitalReportsScreen> createState() => _VitalReportsScreenState();
}

class _VitalReportsScreenState extends State<VitalReportsScreen> {
  late final VitalReportsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = VitalReportsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _listenForNotifications(BuildContext context, VitalReportsState state) {
    if (state.notificationMessage != null) {
      final msg = state.notificationMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              msg,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.4,
              ),
            ),
            duration: const Duration(seconds: 3),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        _viewModel.clearNotification();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final state = _viewModel.state;
        _listenForNotifications(context, state);

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: VitalReportsHeader(
            onProfileTap: () {},
          ),
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              left: AppLayoutTokens.screenPadding,
              right: AppLayoutTokens.screenPadding,
              top: 16,
              bottom: widget.showBottomNav ? 96 : 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cụm 1: Ngữ cảnh báo cáo & Bộ chọn chỉ số sinh hiệu lưới 2x2
                ClinicalContextHeaderCard(
                  selectedMetric: state.selectedMetric,
                  onSelectMetric: _viewModel.selectMetric,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // Cụm 2: Biểu đồ xu hướng trực quan
                VitalTelemetryChartCard(
                  state: state,
                  onSelectTimeframe: _viewModel.selectTimeframe,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // Cụm 3: Thẻ tóm tắt Xuất Bệnh Án A4 & Cụm nút Xuất/In xếp dọc
                A4MedicalSummaryPreview(state: state),
                const SizedBox(height: AppLayoutTokens.cardGap),
                VitalReportActionButtons(
                  exportingAction: state.exportingAction,
                  onExportPdf: _viewModel.exportPdf,
                  onPrintAirPrint: _viewModel.printAirPrint,
                  onSendDoctor: _viewModel.sendDoctor,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),

                // Cụm 4: Ghi chú bảo mật HIPAA/GDPR
                const VitalConfidentialityNotice(),
              ],
            ),
          ),
        );
      },
    );
  }
}
