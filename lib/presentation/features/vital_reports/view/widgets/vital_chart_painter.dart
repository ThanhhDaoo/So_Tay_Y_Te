import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../viewmodel/vital_reports_state.dart';

class VitalChartPainter extends CustomPainter {
  final List<VitalChartPoint> points;
  final double minVal;
  final double maxVal;

  const VitalChartPainter({
    required this.points,
    this.minVal = 60,
    this.maxVal = 160,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final double width = size.width;
    final double height = size.height;
    const double topPad = 28.0;
    const double botPad = 16.0;
    final double chartHeight = height - topPad - botPad;
    const double rightMargin = 44.0;
    final double chartWidth = width - rightMargin;

    double getY(double val) {
      final norm = (val - minVal) / (maxVal - minVal);
      return height - botPad - (norm * chartHeight);
    }

    final double y140 = getY(140);
    final double y120 = getY(120);
    final double y80 = getY(80);

    // 1. Vùng màu nền sinh lý nhẹ nhàng
    final zoneRedPaint = Paint()
      ..color = AppColors.reportZoneRed.withValues(alpha: 0.06);
    final zoneYellowPaint = Paint()
      ..color = AppColors.reportZoneYellow.withValues(alpha: 0.07);
    final zoneGreenPaint = Paint()
      ..color = AppColors.reportZoneGreen.withValues(alpha: 0.06);

    canvas.drawRect(Rect.fromLTRB(0, topPad, chartWidth, y140), zoneRedPaint);
    canvas.drawRect(Rect.fromLTRB(0, y140, chartWidth, y120), zoneYellowPaint);
    canvas.drawRect(
      Rect.fromLTRB(0, y120, chartWidth, height - botPad),
      zoneGreenPaint,
    );

    // 2. Đường ngưỡng đứt nét và chỉ số >= 14px rõ nét
    _drawThresholdLine(
      canvas: canvas,
      y: y140,
      width: chartWidth,
      label: '140',
      color: AppColors.reportZoneRed,
      labelX: chartWidth + 8,
    );

    _drawThresholdLine(
      canvas: canvas,
      y: y120,
      width: chartWidth,
      label: '120',
      color: AppColors.accent,
      labelX: chartWidth + 8,
    );

    _drawThresholdLine(
      canvas: canvas,
      y: y80,
      width: chartWidth,
      label: '80',
      color: AppColors.primaryDark,
      labelX: chartWidth + 8,
    );

    // 3. Tọa độ điểm đo
    final int count = points.length;
    final double stepX = chartWidth / (count > 1 ? count - 1 : 1);

    final List<Offset> systolicOffsets = [];
    final List<Offset> diastolicOffsets = [];

    for (int i = 0; i < count; i++) {
      final x = i * stepX;
      final ySys = getY(points[i].systolic.toDouble());
      final yDia = getY(points[i].diastolic.toDouble());
      systolicOffsets.add(Offset(x, ySys));
      diastolicOffsets.add(Offset(x, yDia));
    }

    // 4. Đường biểu diễn Tâm thu
    _drawSmoothCurve(
      canvas: canvas,
      offsets: systolicOffsets,
      strokeColor: AppColors.reportTeal,
      strokeWidth: 3.0,
    );

    // 5. Đường biểu diễn Tâm trương
    _drawSmoothCurve(
      canvas: canvas,
      offsets: diastolicOffsets,
      strokeColor: AppColors.primary,
      strokeWidth: 2.5,
    );

    // 6. Các nút điểm đo rõ nét cho người lớn tuổi
    for (int i = 0; i < count; i++) {
      final isLast = points[i].isLatest;

      final sysCenter = systolicOffsets[i];
      canvas.drawCircle(
        sysCenter,
        isLast ? 6.5 : 5.0,
        Paint()..color = AppColors.surfaceLight,
      );
      canvas.drawCircle(
        sysCenter,
        isLast ? 5.0 : 3.5,
        Paint()..color = AppColors.reportTeal,
      );

      final diaCenter = diastolicOffsets[i];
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

      if (isLast) {
        _drawCalloutBadge(
          canvas: canvas,
          anchor: sysCenter,
          maxWidth: chartWidth,
          text: '${points[i].systolic}/${points[i].diastolic}',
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
    final rawLeft = anchor.dx - badgeWidth + 8;
    final clampedLeft = rawLeft.clamp(0.0, (maxWidth - badgeWidth).clamp(0.0, maxWidth));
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
    return oldDelegate.points != points;
  }
}
