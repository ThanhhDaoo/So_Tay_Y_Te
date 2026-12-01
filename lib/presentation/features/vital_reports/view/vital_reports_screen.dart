import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../common_widgets/layout/app_layout.dart';
import '../../../routes/app_routes.dart';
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
  final VitalReportsViewModel? viewModel;

  const VitalReportsScreen({
    super.key,
    this.showBottomNav = true,
    this.viewModel,
  });

  @override
  State<VitalReportsScreen> createState() => _VitalReportsScreenState();
}

class _VitalReportsScreenState extends State<VitalReportsScreen> {
  late final VitalReportsViewModel _viewModel;
  bool _ownsViewModel = false;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
    } else {
      _viewModel = VitalReportsViewModel();
      _ownsViewModel = true;
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _listenForNotifications(BuildContext context, VitalReportsState state) {
    if (state.notificationMessage != null) {
      final msg = state.notificationMessage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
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

  Future<void> _openQuickVitalInputSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QuickVitalInputSheet(
        selectedMetric: _viewModel.state.selectedMetric,
        initialWeightKg: _viewModel.state.profileWeightKg,
        initialHeightCm: _viewModel.state.profileHeightCm,
        onSaveGlucose: (val, isMgDl) =>
            _viewModel.recordBloodGlucose(value: val, isMgDl: isMgDl),
        onSaveBmi: (w, h) =>
            _viewModel.recordWeightAndHeight(weightKg: w, heightCm: h),
        onSaveBpHr: (sys, dia, hr) =>
            _viewModel.recordBloodPressureAndHeartRate(
              systolic: sys,
              diastolic: dia,
              heartRate: hr,
            ),
      ),
    );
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
            onProfileTap: () {
              Navigator.pushNamed(context, AppRoutes.profile);
            },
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
                ClinicalContextHeaderCard(
                  selectedMetric: state.selectedMetric,
                  onSelectMetric: _viewModel.selectMetric,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),
                VitalTelemetryChartCard(
                  state: state,
                  onSelectTimeframe: _viewModel.selectTimeframe,
                  onRecordMetricTap: _openQuickVitalInputSheet,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),
                A4MedicalSummaryPreview(state: state),
                const SizedBox(height: AppLayoutTokens.cardGap),
                VitalReportActionButtons(
                  exportingAction: state.exportingAction,
                  onExportPdf: _viewModel.exportPdf,
                  onPrintAirPrint: _viewModel.printAirPrint,
                  onSendDoctor: _viewModel.sendDoctor,
                ),
                const SizedBox(height: AppLayoutTokens.sectionGap),
                const VitalConfidentialityNotice(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickVitalInputSheet extends StatefulWidget {
  final VitalMetricType selectedMetric;
  final double? initialWeightKg;
  final double? initialHeightCm;
  final Future<void> Function(double value, bool isMgDl) onSaveGlucose;
  final Future<void> Function(double weightKg, double? heightCm) onSaveBmi;
  final Future<void> Function(int sys, int dia, int? hr) onSaveBpHr;

  const _QuickVitalInputSheet({
    required this.selectedMetric,
    this.initialWeightKg,
    this.initialHeightCm,
    required this.onSaveGlucose,
    required this.onSaveBmi,
    required this.onSaveBpHr,
  });

  @override
  State<_QuickVitalInputSheet> createState() => _QuickVitalInputSheetState();
}

class _QuickVitalInputSheetState extends State<_QuickVitalInputSheet> {
  late final TextEditingController _sysCtrl;
  late final TextEditingController _diaCtrl;
  late final TextEditingController _hrCtrl;
  late final TextEditingController _glucoseCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;

  bool _isMgDl = false;
  bool _isSaving = false;
  String? _errMsg;

  @override
  void initState() {
    super.initState();
    _sysCtrl = TextEditingController();
    _diaCtrl = TextEditingController();
    _hrCtrl = TextEditingController();
    _glucoseCtrl = TextEditingController();
    _weightCtrl = TextEditingController(
      text: widget.initialWeightKg?.toStringAsFixed(1) ?? '',
    );
    _heightCtrl = TextEditingController(
      text: widget.initialHeightCm?.toStringAsFixed(0) ?? '',
    );
  }

  @override
  void dispose() {
    _sysCtrl.dispose();
    _diaCtrl.dispose();
    _hrCtrl.dispose();
    _glucoseCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final selected = widget.selectedMetric;

    if (selected == VitalMetricType.bloodGlucose) {
      final val = double.tryParse(
        _glucoseCtrl.text.trim().replaceAll(',', '.'),
      );
      if (val == null || val <= 0 || val > 600) {
        setState(() => _errMsg = 'Vui lòng nhập giá trị đường huyết hợp lệ.');
        return;
      }
      setState(() => _isSaving = true);
      await widget.onSaveGlucose(val, _isMgDl);
      if (mounted) Navigator.pop(context);
      return;
    }

    if (selected == VitalMetricType.bmiAndWeight) {
      final w = double.tryParse(
        _weightCtrl.text.trim().replaceAll(',', '.'),
      );
      final h = double.tryParse(
        _heightCtrl.text.trim().replaceAll(',', '.'),
      );
      if (w == null || w < 15 || w > 300) {
        setState(() => _errMsg = 'Vui lòng nhập cân nặng hợp lệ (15–300 kg).');
        return;
      }
      if (_heightCtrl.text.trim().isNotEmpty && (h == null || h < 50 || h > 250)) {
        setState(() => _errMsg = 'Chiều cao hợp lệ từ 50 đến 250 cm.');
        return;
      }
      setState(() => _isSaving = true);
      await widget.onSaveBmi(w, h);
      if (mounted) Navigator.pop(context);
      return;
    }

    final sys = int.tryParse(_sysCtrl.text.trim());
    final dia = int.tryParse(_diaCtrl.text.trim());
    final hr = int.tryParse(_hrCtrl.text.trim());
    if (sys == null || dia == null || sys < 50 || sys > 280 || dia < 30 || dia > 180) {
      setState(() => _errMsg = 'Vui lòng nhập đúng chỉ số Tâm thu / Tâm trương.');
      return;
    }
    setState(() => _isSaving = true);
    await widget.onSaveBpHr(sys, dia, hr);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final selected = widget.selectedMetric;

    final String sheetTitle = switch (selected) {
      VitalMetricType.bloodPressure => 'Ghi Nhận Huyết Áp & Nhịp Tim',
      VitalMetricType.heartRate => 'Ghi Nhận Nhịp Tim & Huyết Áp',
      VitalMetricType.bloodGlucose => 'Ghi Nhận Đường Huyết',
      VitalMetricType.bmiAndWeight => 'Cập Nhật Cân Nặng & Chiều Cao',
    };

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppLayoutTokens.screenPadding,
        20,
        AppLayoutTokens.screenPadding,
        bottomInset + bottomPad + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: AppColors.softCardShadow,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sheetTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 26),
                  tooltip: 'Đóng',
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (selected == VitalMetricType.bloodGlucose) ...[
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('mmol/L (Việt Nam)', style: TextStyle(fontSize: 15)),
                      selected: !_isMgDl,
                      onSelected: (_) => setState(() => _isMgDl = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('mg/dL', style: TextStyle(fontSize: 15)),
                      selected: _isMgDl,
                      onSelected: (_) => setState(() => _isMgDl = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _glucoseCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: _isMgDl
                      ? 'Đường huyết lúc đói (mg/dL)'
                      : 'Đường huyết lúc đói (mmol/L)',
                  hintText: _isMgDl ? 'VD: 102' : 'VD: 5.6',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ] else if (selected == VitalMetricType.bmiAndWeight) ...[
              TextField(
                controller: _weightCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Cân nặng hiện tại (kg)',
                  hintText: 'VD: 62.5',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _heightCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Chiều cao (cm)',
                  hintText: 'VD: 165',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _sysCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Tâm thu (mmHg)',
                        hintText: 'VD: 120',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _diaCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Tâm trương (mmHg)',
                        hintText: 'VD: 80',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _hrCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  labelText: 'Nhịp tim (bpm - không bắt buộc)',
                  hintText: 'VD: 72',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
            if (_errMsg != null) ...[
              const SizedBox(height: 10),
              Text(
                _errMsg!,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.reportAllergyTextRed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isSaving ? null : _submit,
                child: const Text(
                  'Lưu chỉ số vào Sổ Y Tế',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
