import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/health_video.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';

/// Trình phát Video sức khỏe trực quan cho người lớn tuổi (45-70 tuổi):
/// Bỏ thanh trượt Slider ẩn, thay bằng các nút bấm vật lý rõ ràng (Tạm dừng / Phát tiếp, lưới 2 cột Lùi 15 giây / Tiến 15 giây),
/// nền thẻ trắng sạch đổ bóng siêu mịn, bo góc 16px, không viền cứng trên Card.
class VideoPlayerDetailScreen extends StatefulWidget {
  final HealthVideo video;
  final VoidCallback? onToggleSave;

  const VideoPlayerDetailScreen({
    super.key,
    required this.video,
    this.onToggleSave,
  });

  @override
  State<VideoPlayerDetailScreen> createState() =>
      _VideoPlayerDetailScreenState();
}

class _VideoPlayerDetailScreenState extends State<VideoPlayerDetailScreen> {
  Timer? _playbackTimer;
  bool _isPlaying = true;
  late bool _isSaved;
  late int _totalSeconds;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.video.isSaved;
    final mins = int.tryParse(
          widget.video.durationLabel.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        10;
    _totalSeconds = (mins * 60).clamp(60, 3600);
    _startTimer();
  }

  void _startTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isPlaying) return;
      setState(() {
        if (_elapsedSeconds < _totalSeconds) {
          _elapsedSeconds++;
        } else {
          _isPlaying = false;
        }
      });
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  String _formatClock(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get _activeStepIndex {
    if (widget.video.keySteps.isEmpty) return 0;
    final progress = _elapsedSeconds / _totalSeconds;
    return (progress * widget.video.keySteps.length)
        .floor()
        .clamp(0, widget.video.keySteps.length - 1);
  }

  Future<void> _openExternalStream() async {
    final rawUrl = widget.video.videoUrl.trim();
    if (rawUrl.isEmpty) return;
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) return;

    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Không thể mở trình phát ngoài. Mời bác tập theo trình hướng dẫn trực tiếp trên màn hình.',
              style: TextStyle(fontSize: 16),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final v = widget.video;
    final ratio = (_elapsedSeconds / _totalSeconds).clamp(0.0, 1.0);
    final currentStepText = v.keySteps.isNotEmpty
        ? v.keySteps[_activeStepIndex]
        : v.description;

    return Scaffold(
      backgroundColor: AppColors.iceBackground,
      appBar: MedVaultGlassAppBar(
        title: 'Trình Phát Bài Tập',
        onBack: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppLayoutTokens.screenPadding,
          16,
          AppLayoutTokens.screenPadding,
          bottomPad + 32,
        ),
        children: [
          // KHUNG TRÌNH PHÁT VIDEO CỠ LỚN
          SeniorCard(
            padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 224,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundDark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (v.thumbnailUrl.startsWith('assets/'))
                        Opacity(
                          opacity: 0.45,
                          child: Image.asset(
                            v.thumbnailUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _isPlaying
                                            ? Icons.graphic_eq_rounded
                                            : Icons.pause_circle_filled_rounded,
                                        color: _isPlaying
                                            ? AppColors.reportTeal
                                            : AppColors.iceCriticalBadge,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _isPlaying
                                            ? 'Đang phát'
                                            : 'Đang tạm dừng',
                                        style: TextStyle(
                                          color: _isPlaying
                                              ? AppColors.reportTeal
                                              : AppColors.iceCriticalBadge,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${_formatClock(_elapsedSeconds)} / ${_formatClock(_totalSeconds)}',
                                    style: const TextStyle(
                                      color: AppColors.iceTextNavy,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                currentStepText,
                                textAlign: TextAlign.left,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.iceTextNavy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Thanh tiến trình hiển thị trực quan (không bắt kéo trượt nhỏ)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 10,
                    backgroundColor: AppColors.divider,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),

                // Nút hành động chính (Primary CTA duy nhất trên màn hình)
                SeniorActionButton(
                  label: _isPlaying ? 'Tạm dừng' : 'Phát tiếp',
                  icon: _isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  variant: SeniorButtonVariant.primary,
                  minHeight: 52,
                  onPressed: () => setState(() => _isPlaying = !_isPlaying),
                ),
                const SizedBox(height: 12),

                // 2 nút bấm vật lý rõ ràng dạng lưới 2 cột thay cho thao tác kéo tua
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _PlayerOutlineBtn(
                          icon: Icons.replay_10_rounded,
                          label: 'Lùi 15 giây',
                          onTap: () => setState(() {
                            _elapsedSeconds =
                                (_elapsedSeconds - 15).clamp(0, _totalSeconds);
                          }),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _PlayerOutlineBtn(
                          icon: Icons.forward_10_rounded,
                          label: 'Tiến 15 giây',
                          onTap: () => setState(() {
                            _elapsedSeconds =
                                (_elapsedSeconds + 15).clamp(0, _totalSeconds);
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SeniorActionButton(
            label: 'Mở xem Video gốc toàn màn hình',
            icon: Icons.open_in_new_rounded,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: _openExternalStream,
          ),
          const SizedBox(height: 12),
          SeniorActionButton(
            label: _isSaved
                ? 'Đã lưu vào Video yêu thích'
                : 'Lưu bài tập này để xem lại',
            icon: _isSaved
                ? Icons.bookmark_added_rounded
                : Icons.bookmark_add_outlined,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: () {
              setState(() => _isSaved = !_isSaved);
              widget.onToggleSave?.call();
            },
          ),
          const SizedBox(height: 24),

          // Thông tin chi tiết & Các bước tập chữ to căn lề trái
          SeniorCard(
            padding: const EdgeInsets.all(AppLayoutTokens.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.iceAccentCream,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${v.category} • Thời lượng: ${v.durationLabel}',
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  v.title,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.iceTextNavy,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hướng dẫn: ${v.instructorName}',
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  v.description,
                  textAlign: TextAlign.left,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.iceTextSlate,
                    height: 1.45,
                  ),
                ),
                if (v.keySteps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Hướng dẫn từng bước dễ tập theo:',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.iceTextNavy,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < v.keySteps.length; i++) ...[
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(
                        bottom: i < v.keySteps.length - 1 ? 12 : 0,
                      ),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: i == _activeStepIndex
                            ? AppColors.reportTealSoft
                            : AppColors.iceBackground,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PastelIconBadge(
                            icon: i == _activeStepIndex
                                ? Icons.play_arrow_rounded
                                : Icons.check_circle_outline_rounded,
                            iconColor: i == _activeStepIndex
                                ? AppColors.reportTeal
                                : AppColors.primary,
                            backgroundColor: AppColors.surfaceLight,
                            size: 44,
                            iconSize: 22,
                            isCircle: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              v.keySteps[i],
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
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerOutlineBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PlayerOutlineBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
