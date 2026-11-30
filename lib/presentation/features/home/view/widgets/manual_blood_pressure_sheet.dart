import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/daily_vital_log.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Bảng nhập chỉ số huyết áp thủ công cỡ chữ lớn (30px Bold) với nút Giảm / Tăng rõ ràng.
class ManualBloodPressureSheet extends StatefulWidget {
  final int initialSystolic;
  final int initialDiastolic;
  final int initialPulse;
  final Future<void> Function(int sys, int dia, int pulse, String? note) onSave;

  const ManualBloodPressureSheet({
    super.key,
    this.initialSystolic = 124,
    this.initialDiastolic = 80,
    this.initialPulse = 72,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    DailyVitalLog? previousLog,
    required Future<void> Function(int sys, int dia, int pulse, String? note)
        onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ManualBloodPressureSheet(
        initialSystolic: previousLog?.systolic ?? 124,
        initialDiastolic: previousLog?.diastolic ?? 80,
        initialPulse: previousLog?.heartRate ?? 72,
        onSave: onSave,
      ),
    );
  }

  @override
  State<ManualBloodPressureSheet> createState() =>
      _ManualBloodPressureSheetState();
}

class _ManualBloodPressureSheetState extends State<ManualBloodPressureSheet> {
  late int _sys;
  late int _dia;
  late int _pulse;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sys = widget.initialSystolic;
    _dia = widget.initialDiastolic;
    _pulse = widget.initialPulse;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final eval = DailyVitalLog(
      id: 'preview',
      dateKey: '',
      measuredAt: DateTime.now(),
      systolic: _sys,
      diastolic: _dia,
      heartRate: _pulse,
      statusLevel: DailyVitalLog.evaluateLevel(_sys, _dia),
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: AppColors.softCardShadow,
      ),
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24 + bottomInset + bottomPad),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  child: Text(
                    'Cập Nhật Huyết Áp Hôm Nay',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SeniorLabeledIconButton(
                  icon: Icons.close_rounded,
                  label: 'Đóng',
                  color: AppColors.iceTextNavy,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SeniorNumberStepperField(
              label: 'Số trên • Tâm thu (SYS)',
              unit: 'mmHg',
              value: _sys,
              min: 70,
              max: 250,
              accentColor: AppColors.iceTextNavy,
              onChanged: (v) => setState(() => _sys = v),
            ),
            const SizedBox(height: 16),
            SeniorNumberStepperField(
              label: 'Số dưới • Tâm trương (DIA)',
              unit: 'mmHg',
              value: _dia,
              min: 40,
              max: 150,
              accentColor: AppColors.iceOliveDark,
              onChanged: (v) => setState(() => _dia = v),
            ),
            const SizedBox(height: 16),
            SeniorNumberStepperField(
              label: 'Nhịp tim (PULSE)',
              unit: 'nhịp/phút',
              value: _pulse,
              min: 35,
              max: 190,
              accentColor: AppColors.primary,
              onChanged: (v) => setState(() => _pulse = v),
            ),
            const SizedBox(height: 16),
            SeniorCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PastelIconBadge(
                    icon: Icons.monitor_heart_outlined,
                    iconColor: AppColors.primary,
                    backgroundColor: AppColors.iceAccentCream,
                    size: 44,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Đánh giá nhanh: ${eval.statusLabelVi} — ${eval.seniorAdviceVi}',
                      textAlign: TextAlign.left,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.iceTextNavy,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ghi chú thêm',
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
              controller: _noteCtrl,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: AppColors.iceTextNavy,
                height: 1.45,
              ),
              decoration: InputDecoration(
                hintText: 'VD: Đo buổi sáng trước ăn',
                hintStyle: const TextStyle(
                  fontSize: 16,
                  color: AppColors.iceTextSlate,
                ),
                filled: true,
                fillColor: AppColors.surfaceLight,
                contentPadding: const EdgeInsets.all(16),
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
            const SizedBox(height: 24),
            SeniorActionButton(
              label: 'Lưu vào hệ thống ($_sys/$_dia mmHg)',
              icon: Icons.check_circle_rounded,
              variant: SeniorButtonVariant.primary,
              minHeight: 52,
              onPressed: () async {
                if (_sys <= _dia) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Số trên (Tâm thu) cần lớn hơn số dưới (Tâm trương).',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  );
                  return;
                }
                final note = _noteCtrl.text.trim().isEmpty
                    ? null
                    : _noteCtrl.text.trim();
                Navigator.pop(context);
                await widget.onSave(_sys, _dia, _pulse, note);
              },
            ),
          ],
        ),
      ),
    );
  }
}
