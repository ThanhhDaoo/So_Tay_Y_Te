import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../viewmodel/vital_reports_state.dart';
import 'vital_chart_painter.dart';

/// Thẻ biểu đồ xu hướng sinh hiệu chuẩn Trợ năng (Accessibility):
/// Số liệu Cấp 1 (28-32px Bold), Tiêu đề Cấp 2 (20px SemiBold), Nội dung >= 16px,
/// toàn bộ căn lề trái, không đổ bóng mờ.
class VitalTelemetryChartCard extends StatelessWidget {
  final VitalReportsState state;
  final ValueChanged<VitalTimeframe> onSelectTimeframe;
  final VoidCallback? onRecordMetricTap;

  const VitalTelemetryChartCard({
    super.key,
    required this.state,
    required this.onSelectTimeframe,
    this.onRecordMetricTap,
  });

  bool get _isBmiMode =>
      state.selectedMetric == VitalMetricType.bmiAndWeight &&
      (state.latestUnit == 'kg/m²' ||
          (state.profileHeightCm != null && state.profileHeightCm! > 0));

  List<Widget> _buildMetricLegends() {
    switch (state.selectedMetric) {
      case VitalMetricType.bloodPressure:
        return [
          _buildLegendItem(
            color: AppColors.reportZoneGreen,
            label: 'Tối ưu (<120/80)',
          ),
          _buildLegendItem(
            color: AppColors.reportZoneYellow,
            label: 'Tiền THA (120–139)',
          ),
          _buildLegendItem(
            color: AppColors.reportZoneRed,
            label: 'Tăng HA (≥140/90)',
          ),
        ];
      case VitalMetricType.bloodGlucose:
        return [
          _buildLegendItem(
            color: AppColors.reportZoneGreen,
            label: 'Ổn định (3.9–5.5)',
          ),
          _buildLegendItem(
            color: AppColors.reportZoneYellow,
            label: 'Tiền ĐTĐ (5.6–6.9)',
          ),
          _buildLegendItem(
            color: AppColors.reportZoneRed,
            label: 'Cao (≥7.0 mmol/L)',
          ),
        ];
      case VitalMetricType.heartRate:
        return [
          _buildLegendItem(
            color: AppColors.reportZoneGreen,
            label: 'Bình thường (60–100)',
          ),
          _buildLegendItem(
            color: AppColors.reportZoneYellow,
            label: 'Nhịp chậm (<60)',
          ),
          _buildLegendItem(
            color: AppColors.reportZoneRed,
            label: 'Nhịp nhanh (>100)',
          ),
        ];
      case VitalMetricType.bmiAndWeight:
        if (_isBmiMode) {
          return [
            _buildLegendItem(
              color: AppColors.reportZoneGreen,
              label: 'Cân đối (18.5–22.9)',
            ),
            _buildLegendItem(
              color: AppColors.reportZoneYellow,
              label: 'Thừa cân (23–24.9)',
            ),
            _buildLegendItem(
              color: AppColors.reportZoneRed,
              label: 'Béo phì (≥25)',
            ),
          ];
        }
        return [
          _buildLegendItem(
            color: AppColors.reportZoneGreen,
            label: 'Theo dõi cân nặng (kg)',
          ),
        ];
    }
  }

  String get _metricDisplayTitle => switch (state.selectedMetric) {
        VitalMetricType.bloodPressure => 'Huyết Áp Động Mạch',
        VitalMetricType.bloodGlucose => 'Đường Huyết Lúc Đói',
        VitalMetricType.heartRate => 'Nhịp Tim Nghỉ Ngơi',
        VitalMetricType.bmiAndWeight => 'Chỉ Số BMI & Cân Nặng',
      };

  @override
  Widget build(BuildContext context) {
    return CleanCard(
      backgroundColor: AppColors.surfaceLight,
      padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Tiêu đề chỉ số căn lề trái
          Text(
            'CHỈ SỐ XU HƯỚNG (${state.latestUnit})',
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _metricDisplayTitle,
            textAlign: TextAlign.left,
            style: AppTypography.heading2.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Bộ chọn khung thời gian Tuần / Tháng dạng Segmented Pill Control
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTimeframeBtn(
                    label: 'Tuần',
                    isSelected: state.selectedTimeframe == VitalTimeframe.week,
                    onTap: () => onSelectTimeframe(VitalTimeframe.week),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildTimeframeBtn(
                    label: 'Tháng',
                    isSelected: state.selectedTimeframe == VitalTimeframe.month,
                    onTap: () => onSelectTimeframe(VitalTimeframe.month),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Điểm neo thị giác chính: Giá trị gần nhất (32px Bold) + Phân loại + Độ tuân thủ (28px Bold)
          InkWell(
            onTap: () => _showTelemetryMetricsSheet(context),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.iceBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đo gần nhất • ${state.latestTimestamp}',
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.iceTextSlate,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    children: [
                      Text(
                        state.latestValue,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.iceTextNavy,
                          height: 1.2,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          state.latestUnit,
                          textAlign: TextAlign.left,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.reportTealSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.latestClassification,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.reportTeal,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Text(
                          'Độ tuân thủ lịch đo định kỳ:',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.iceTextSlate,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.compliancePercent,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.reportTeal,
                          height: 1.25,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Chú giải vùng sinh lý cỡ chữ >= 15px theo đúng chỉ số đang chọn
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: _buildMetricLegends(),
          ),
          const SizedBox(height: 16),

          // 4. Khung Biểu đồ trực quan
          Container(
            height: 224,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            decoration: BoxDecoration(
              color: AppColors.iceBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: state.chartPoints.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.show_chart_rounded,
                            size: 40,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Chưa có số đo $_metricDisplayTitle trong hồ sơ',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.iceTextNavy,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Bấm "Ghi nhận chỉ số mới" bên dưới để bắt đầu vẽ biểu đồ theo dõi.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: AppColors.iceTextSlate,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Expanded(
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: VitalChartPainter(
                            points: state.chartPoints,
                            metric: state.selectedMetric,
                            isBmiMode: _isBmiMode,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 0, right: 48, top: 8),
                        child: state.chartPoints.length == 1
                            ? Center(
                                child: Text(
                                  state.chartPoints.first.dayLabel,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.reportTeal,
                                    height: 1.3,
                                  ),
                                ),
                              )
                            : Row(
                                children: state.chartPoints.map((point) {
                                  final flex = point.dayLabel.length > 3 ? 2 : 1;
                                  return Expanded(
                                    flex: flex,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 2),
                                        child: Text(
                                          point.dayLabel,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: point.isLatest
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: point.isLatest
                                                ? AppColors.reportTeal
                                                : AppColors.iceTextSlate,
                                            height: 1.3,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // 5. Hàng tóm tắt trung bình tháng + nút ghi nhận / mở chi tiết (>= 48px)
          Text(
            state.metricSummaryLine,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextNavy,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          if (onRecordMetricTap != null) ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onRecordMetricTap,
                icon: const Icon(Icons.add_circle_outline_rounded, size: 22),
                label: const Text(
                  'Ghi nhận chỉ số mới',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showTelemetryMetricsSheet(context),
              icon: SvgPicture.asset(
                'assets/icons/ic_report_summary_bp.svg',
                width: 20,
                height: 20,
              ),
              label: const Text(
                'Xem thống kê chi tiết',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  height: 1.4,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceLight,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                side: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTelemetryMetricsSheet(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.86,
        ),
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          bottomPadding + 24,
        ),
        decoration: const BoxDecoration(
          color: AppColors.iceBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: AppColors.softCardShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thống kê theo dõi sinh hiệu',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _metricDisplayTitle,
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
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text(
                    'Đóng',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(88, 48),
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
                ),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                child: CleanCard(
                  backgroundColor: AppColors.surfaceLight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KeyValueRow(
                        label: 'Lần đo gần nhất',
                        value: '${state.latestValue} ${state.latestUnit}',
                      ),
                      KeyValueRow(
                        label: 'Thời điểm ghi nhận',
                        value: state.latestTimestamp,
                      ),
                      KeyValueRow(
                        label: 'Phân loại lâm sàng',
                        value: state.latestClassification,
                      ),
                      KeyValueRow(
                        label: 'Tần suất theo dõi',
                        value: state.monitoringFrequency,
                      ),
                      KeyValueRow(
                        label: 'Khung giờ đo định kỳ',
                        value: state.monitoringSchedule,
                      ),
                      KeyValueRow(
                        label: 'Độ tuân thủ lịch đo',
                        value: state.compliancePercent,
                      ),
                      KeyValueRow(
                        label: 'Huyết áp trung bình tháng',
                        value: state.monthlyAverageBp,
                      ),
                      KeyValueRow(
                        label: 'Nhịp tim trung bình tháng',
                        value: state.monthlyAverageHeart,
                      ),
                      KeyValueRow(
                        label: 'Đường huyết trung bình',
                        value: state.monthlyAverageGlucose,
                      ),
                      KeyValueRow(
                        label: 'Cân nặng & Chiều cao',
                        value: state.latestWeightAndHeight,
                      ),
                      KeyValueRow(
                        label: 'Chỉ số BMI trung bình',
                        value: state.monthlyAverageBmi,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeframeBtn({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppColors.surfaceLight : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? AppColors.softCardShadow : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.heroBlueStart : AppColors.iceTextSlate,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
