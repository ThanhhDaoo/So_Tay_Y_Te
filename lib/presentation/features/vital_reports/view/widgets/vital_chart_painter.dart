import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../viewmodel/vital_reports_state.dart';

class VitalChartPainter extends CustomPainter {
  final List<VitalChartPoint> points;
  final VitalMetricType metric;
  final bool isBmiMode;

  const VitalChartPainter({
    required this.points,
    this.metric = VitalMetricType.bloodPressure,
    this.isBmiMode = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final double width = size.width;
    final double height = size.height;
    const double topPad = 28.0;
    const double botPad = 16.0;
    final double chartHeight = height - topPad - botPad;
    const double rightMargin = 48.0;
    final double chartWidth = width - rightMargin;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final config = _resolveMetricAxisConfig();

    double getY(double val) {
      final norm = ((val - config.minVal) / (config.maxVal - config.minVal))
          .clamp(0.0, 1.0);
      return height - botPad - (norm * chartHeight);
    }

    // 1. Vùng màu nền sinh lý theo từng loại chỉ số
    final zoneRedPaint = Paint()
      ..color = AppColors.reportZoneRed.withValues(alpha: 0.06);
    final zoneYellowPaint = Paint()
      ..color = AppColors.reportZoneYellow.withValues(alpha: 0.07);
    final zoneGreenPaint = Paint()
      ..color = AppColors.reportZoneGreen.withValues(alpha: 0.06);

    final double yHigh = getY(config.highThreshold);
    final double yMid = getY(config.midThreshold);
    final double yLow = getY(config.lowThreshold);

    if (metric == VitalMetricType.bloodPressure) {
      canvas.drawRect(Rect.fromLTRB(0, topPad, chartWidth, yHigh), zoneRedPaint);
      canvas.drawRect(Rect.fromLTRB(0, yHigh, chartWidth, yMid), zoneYellowPaint);
      canvas.drawRect(
        Rect.fromLTRB(0, yMid, chartWidth, height - botPad),
        zoneGreenPaint,
      );
    } else if (metric == VitalMetricType.heartRate) {
      canvas.drawRect(Rect.fromLTRB(0, topPad, chartWidth, yHigh), zoneRedPaint);
      canvas.drawRect(Rect.fromLTRB(0, yHigh, chartWidth, yLow), zoneGreenPaint);
      canvas.drawRect(
        Rect.fromLTRB(0, yLow, chartWidth, height - botPad),
        zoneYellowPaint,
      );
    } else if (metric == VitalMetricType.bloodGlucose ||
        (metric == VitalMetricType.bmiAndWeight && isBmiMode)) {
      canvas.drawRect(Rect.fromLTRB(0, topPad, chartWidth, yHigh), zoneRedPaint);
      canvas.drawRect(Rect.fromLTRB(0, yHigh, chartWidth, yMid), zoneYellowPaint);
      canvas.drawRect(Rect.fromLTRB(0, yMid, chartWidth, yLow), zoneGreenPaint);
      canvas.drawRect(
        Rect.fromLTRB(0, yLow, chartWidth, height - botPad),
        zoneYellowPaint,
      );
    } else {
      // Cân nặng thô (khi chưa có chiều cao để tính BMI)
      canvas.drawRect(
        Rect.fromLTRB(0, topPad, chartWidth, height - botPad),
        zoneGreenPaint,
      );
    }

    // 2. Đường ngưỡng đứt nét & nhãn trục Y bên phải
    _drawThresholdLine(
      canvas: canvas,
      y: yHigh,
      width: chartWidth,
      label: config.highLabel,
      color: config.showRiskColors ? AppColors.reportZoneRed : AppColors.iceTextSlate,
      labelX: chartWidth + 8,
    );
    _drawThresholdLine(
      canvas: canvas,
      y: yMid,
      width: chartWidth,
      label: config.midLabel,
      color: config.showRiskColors ? AppColors.accent : AppColors.primary,
      labelX: chartWidth + 8,
    );
    _drawThresholdLine(
      canvas: canvas,
      y: yLow,
      width: chartWidth,
      label: config.lowLabel,
      color: AppColors.primaryDark,
      labelX: chartWidth + 8,
    );

    // 3. Tọa độ các điểm đo
    final int count = points.length;
    final List<Offset> primaryOffsets = [];
    final List<Offset> secondaryOffsets = [];
    final bool drawSecondary = metric == VitalMetricType.bloodPressure;

    for (int i = 0; i < count; i++) {
      final double x = count == 1
          ? chartWidth / 2
          : (i * (chartWidth / (count - 1)));
      final yPrimary = getY(points[i].resolvedPrimary);
      primaryOffsets.add(Offset(x, yPrimary));

      final sec = points[i].resolvedSecondary;
      if (drawSecondary && sec != null) {
        secondaryOffsets.add(Offset(x, getY(sec)));
      }
    }

    // 4. Đường biểu diễn chính
    _drawSmoothCurve(
      canvas: canvas,
      offsets: primaryOffsets,
      strokeColor: AppColors.reportTeal,
      strokeWidth: 3.0,
    );

    // 5. Đường biểu diễn phụ (chỉ cho Huyết áp tâm trương)
    if (drawSecondary && secondaryOffsets.length == primaryOffsets.length) {
      _drawSmoothCurve(
        canvas: canvas,
        offsets: secondaryOffsets,
        strokeColor: AppColors.primary,
        strokeWidth: 2.5,
      );
    }

    // 6. Các nút điểm đo & Callout giá trị gần nhất
    for (int i = 0; i < count; i++) {
      final isLast = points[i].isLatest;
      final primaryCenter = primaryOffsets[i];

      canvas.drawCircle(
        primaryCenter,
        isLast ? 6.5 : 5.0,
        Paint()..color = AppColors.surfaceLight,
      );
      canvas.drawCircle(
        primaryCenter,
        isLast ? 5.0 : 3.5,
        Paint()..color = AppColors.reportTeal,
      );

      if (drawSecondary && i < secondaryOffsets.length) {
        final diaCenter = secondaryOffsets[i];
        canvas.drawCircle(
          diaCenter,
          isLast ? 6.0 : 4.5,
          Paint()..color = AppColors.surfaceLight,
        );
        canvas.drawCircle(
          diaCenter,
          isLast ? 4.5 : 3.0,
          Paint()..color = AppColors.primary,
        );
      }

      if (isLast) {
        _drawCalloutBadge(
          canvas: canvas,
          anchor: primaryCenter,
          maxWidth: chartWidth,
          text: points[i].resolvedCallout,
        );
      }
    }
  }

  _MetricAxisConfig _resolveMetricAxisConfig() {
    double minSeen = double.infinity;
    double maxSeen = double.negativeInfinity;
    for (final p in points) {
      minSeen = math.min(minSeen, p.resolvedPrimary);
      maxSeen = math.max(maxSeen, p.resolvedPrimary);
      if (metric == VitalMetricType.bloodPressure && p.resolvedSecondary != null) {
        minSeen = math.min(minSeen, p.resolvedSecondary!);
        maxSeen = math.max(maxSeen, p.resolvedSecondary!);
      }
    }
    if (!minSeen.isFinite) minSeen = 0;
    if (!maxSeen.isFinite) maxSeen = 100;

    switch (metric) {
      case VitalMetricType.bloodPressure:
        final lo = math.min(60.0, minSeen - 8.0);
        final hi = math.max(160.0, maxSeen + 10.0);
        return _MetricAxisConfig(
          minVal: lo,
          maxVal: hi,
          highThreshold: 140,
          midThreshold: 120,
          lowThreshold: 80,
          highLabel: '140',
          midLabel: '120',
          lowLabel: '80',
        );
      case VitalMetricType.bloodGlucose:
        final lo = math.min(3.0, (minSeen - 0.5).clamp(1.0, 3.0));
        final hi = math.max(10.0, maxSeen + 1.0);
        return _MetricAxisConfig(
          minVal: lo,
          maxVal: hi,
          highThreshold: 7.0,
          midThreshold: 5.6,
          lowThreshold: 3.9,
          highLabel: '7.0',
          midLabel: '5.6',
          lowLabel: '3.9',
        );
      case VitalMetricType.heartRate:
        final lo = math.min(45.0, minSeen - 6.0);
        final hi = math.max(120.0, maxSeen + 10.0);
        return _MetricAxisConfig(
          minVal: lo,
          maxVal: hi,
          highThreshold: 100,
          midThreshold: 80,
          lowThreshold: 60,
          highLabel: '100',
          midLabel: '80',
          lowLabel: '60',
        );
      case VitalMetricType.bmiAndWeight:
        if (isBmiMode) {
          final lo = math.min(15.0, minSeen - 1.5);
          final hi = math.max(30.0, maxSeen + 2.0);
          return _MetricAxisConfig(
            minVal: lo,
            maxVal: hi,
            highThreshold: 25.0,
            midThreshold: 23.0,
            lowThreshold: 18.5,
            highLabel: '25.0',
            midLabel: '23.0',
            lowLabel: '18.5',
          );
        } else {
          final lo = (minSeen - 5.0).clamp(20.0, 250.0);
          final hi = math.max(lo + 10.0, maxSeen + 5.0);
          final mid = (lo + hi) / 2;
          return _MetricAxisConfig(
            minVal: lo,
            maxVal: hi,
            highThreshold: hi - 2.0,
            midThreshold: mid,
            lowThreshold: lo + 2.0,
            highLabel: (hi - 2.0).toStringAsFixed(0),
            midLabel: mid.toStringAsFixed(0),
            lowLabel: (lo + 2.0).toStringAsFixed(0),
            showRiskColors: false,
          );
        }
    }
  }

  void _drawThresholdLine({
    required Canvas canvas,
    required double y,
    required double width,
    required String label,
    required Color color,
    required double labelX,
  }) {
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double startX = 0;
    while (startX < width) {
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX + dashWidth, y),
        linePaint,
      );
      startX += dashWidth + dashSpace;
    }

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(labelX, y - (textPainter.height / 2)));
  }

  void _drawSmoothCurve({
    required Canvas canvas,
    required List<Offset> offsets,
    required Color strokeColor,
    required double strokeWidth,
  }) {
    if (offsets.length < 2) return;

    final path = Path();
    path.moveTo(offsets[0].dx, offsets[0].dy);

    for (int i = 0; i < offsets.length - 1; i++) {
      final p0 = offsets[i];
      final p1 = offsets[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final paint = Paint()
      ..color = strokeColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  void _drawCalloutBadge({
    required Canvas canvas,
    required Offset anchor,
    required double maxWidth,
    required String text,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final badgeWidth = textPainter.width + 16;
    final badgeHeight = textPainter.height + 8;
    final rawLeft = anchor.dx - (badgeWidth / 2);
    final clampedLeft =
        rawLeft.clamp(0.0, (maxWidth - badgeWidth).clamp(0.0, maxWidth));
    final top = (anchor.dy - badgeHeight - 10).clamp(0.0, 200.0);

    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(clampedLeft, top, badgeWidth, badgeHeight),
      const Radius.circular(8),
    );

    canvas.drawRRect(
      badgeRect,
      Paint()..color = AppColors.primary,
    );

    textPainter.paint(
      canvas,
      Offset(
        badgeRect.left + 8,
        badgeRect.top + 4,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant VitalChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.metric != metric ||
        oldDelegate.isBmiMode != isBmiMode;
  }
}

class _MetricAxisConfig {
  final double minVal;
  final double maxVal;
  final double highThreshold;
  final double midThreshold;
  final double lowThreshold;
  final String highLabel;
  final String midLabel;
  final String lowLabel;
  final bool showRiskColors;

  const _MetricAxisConfig({
    required this.minVal,
    required this.maxVal,
    required this.highThreshold,
    required this.midThreshold,
    required this.lowThreshold,
    required this.highLabel,
    required this.midLabel,
    required this.lowLabel,
    this.showRiskColors = true,
  });
}
