import 'package:flutter/material.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../domain/entities/medical_event.dart';
import '../../../../../domain/repositories/medical_record_repository.dart';
import '../../../../common_widgets/layout/app_layout.dart';
import '../../../../common_widgets/senior_40plus/senior_ui_kit.dart';

class MedicalHistorySheet extends StatefulWidget {
  final String patientName;
  final List<String> chronicConditions;

  const MedicalHistorySheet({
    super.key,
    required this.patientName,
    this.chronicConditions = const [],
  });

  static void show(
    BuildContext context, {
    required String patientName,
    List<String> chronicConditions = const [],
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MedicalHistorySheet(
        patientName: patientName,
        chronicConditions: chronicConditions,
      ),
    );
  }

  @override
  State<MedicalHistorySheet> createState() => _MedicalHistorySheetState();
}

class _MedicalHistorySheetState extends State<MedicalHistorySheet> {
  List<MedicalEvent> _events = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      if (sl.isRegistered<MedicalRecordRepository>()) {
        final loaded =
            await sl<MedicalRecordRepository>().getMedicalTimeline();
        if (mounted) {
          setState(() {
            _events = loaded;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final hasHistory =
        _events.isNotEmpty || widget.chronicConditions.isNotEmpty;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.iceBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x0A1E293B),
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bệnh Sử Chi Tiết',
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
                        widget.patientName,
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.iceTextSlate,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text(
                    'Đóng',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceLight,
                    foregroundColor: AppColors.iceTextNavy,
                    minimumSize: const Size(92, 48),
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
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : !hasHistory
                    ? ListView(
                        padding: EdgeInsets.fromLTRB(
                          AppLayoutTokens.screenPadding,
                          24,
                          AppLayoutTokens.screenPadding,
                          24 + bottomPadding,
                        ),
                        children: [
                          const CleanCard(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PastelIconBadge(
                                  icon: Icons.history_edu_outlined,
                                  iconColor: AppColors.primary,
                                  backgroundColor: AppColors.iceAccentCream,
                                  size: 48,
                                  iconSize: 26,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Chưa Có Tiền Sử Bệnh Án',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.iceTextNavy,
                                    height: 1.4,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Hồ sơ của bạn chưa có lịch sử bệnh án hoặc phẫu thuật nào được ghi nhận trước đây.',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.iceTextSlate,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          AppLayoutTokens.screenPadding,
                          16,
                          AppLayoutTokens.screenPadding,
                          24 + bottomPadding,
                        ),
                        children: [
                          if (widget.chronicConditions.isNotEmpty) ...[
                            const Text(
                              'Bệnh nền mãn tính đang theo dõi',
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: widget.chronicConditions
                                  .map(
                                    (c) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceLight,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: AppColors.softCardShadow,
                                      ),
                                      child: Text(
                                        c,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.iceTextNavy,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 24),
                          ],
                          if (_events.isNotEmpty) ...[
                            Text(
                              'Lịch sử khám & điều trị (${_events.length} đợt)',
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.iceTextNavy,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            for (final e in _events)
                              CleanCard(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          '${e.date.day.toString().padLeft(2, "0")}/${e.date.month.toString().padLeft(2, "0")}/${e.date.year}',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                            height: 1.4,
                                          ),
                                        ),
                                        if (e.department != null &&
                                            e.department!.isNotEmpty)
                                          Text(
                                            e.department!,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.iceTextSlate,
                                              height: 1.4,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      e.diagnosis?.isNotEmpty == true
                                          ? e.diagnosis!
                                          : e.title,
                                      textAlign: TextAlign.left,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.iceTextNavy,
                                        height: 1.4,
                                      ),
                                    ),
                                    if (e.facilityName != null &&
                                        e.facilityName!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        '${e.facilityName}${e.doctorName != null && e.doctorName!.isNotEmpty ? " • BS. ${e.doctorName}" : ""}',
                                        textAlign: TextAlign.left,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.iceTextSlate,
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
