import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/health_video.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/senior_40plus/senior_ui_kit.dart';
import '../viewmodel/health_videos_viewmodel.dart';
import 'video_player_detail_screen.dart';

class HealthVideosScreen extends StatefulWidget {
  final HealthVideosViewModel? viewModel;

  const HealthVideosScreen({super.key, this.viewModel});

  @override
  State<HealthVideosScreen> createState() => _HealthVideosScreenState();
}

class _HealthVideosScreenState extends State<HealthVideosScreen> {
  late final HealthVideosViewModel _viewModel;
  bool _ownsVm = false;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
    } else {
      _viewModel = HealthVideosViewModel();
      _ownsVm = true;
    }
  }

  @override
  void dispose() {
    if (_ownsVm) _viewModel.dispose();
    super.dispose();
  }

  void _openVideoPlayer(HealthVideo video) {
    _viewModel.recordWatched(video);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VideoPlayerDetailScreen(
          video: video,
          onToggleSave: () => _viewModel.toggleSave(video),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final videos = _viewModel.videos;

        return Scaffold(
          backgroundColor: AppColors.iceBackground,
          appBar: MedVaultGlassAppBar(
            title: 'Video Sức Khỏe',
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (int idx = 0;
                        idx < HealthVideosViewModel.categories.length;
                        idx++) ...[
                      _CategoryFilterButton(
                        label: HealthVideosViewModel.categories[idx],
                        selected: HealthVideosViewModel.categories[idx] ==
                            _viewModel.selectedCategory,
                        onTap: () => _viewModel.selectCategory(
                          HealthVideosViewModel.categories[idx],
                        ),
                      ),
                      if (idx < HealthVideosViewModel.categories.length - 1)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_viewModel.isLoading)
                SeniorCard(
                  padding: const EdgeInsets.all(20),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Đang tải danh sách bài tập...',
                          textAlign: TextAlign.left,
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
                )
              else
                for (int i = 0; i < videos.length; i++) ...[
                  _HealthVideoEditorialCard(
                    video: videos[i],
                    isFeaturedPrimary: i == 0,
                    onPlay: () => _openVideoPlayer(videos[i]),
                    onToggleSave: () => _viewModel.toggleSave(videos[i]),
                  ),
                  if (i < videos.length - 1) const SizedBox(height: 16),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _CategoryFilterButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.iceAccentCream : AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.checkboxBorder,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.video_collection_outlined,
                  size: 18,
                  color: selected ? AppColors.primary : AppColors.iceTextSlate,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: selected ? AppColors.primary : AppColors.iceTextNavy,
                    height: 1.4,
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

class _HealthVideoEditorialCard extends StatelessWidget {
  final HealthVideo video;
  final bool isFeaturedPrimary;
  final VoidCallback onPlay;
  final VoidCallback onToggleSave;

  const _HealthVideoEditorialCard({
    required this.video,
    required this.isFeaturedPrimary,
    required this.onPlay,
    required this.onToggleSave,
  });

  @override
  Widget build(BuildContext context) {
    return SeniorCard(
      onTap: onPlay,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 184,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.iceAccentCream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.checkboxBorder, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (video.thumbnailUrl.startsWith('assets/'))
                  Image.asset(video.thumbnailUrl, fit: BoxFit.cover),
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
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
                        video.category,
                        textAlign: TextAlign.left,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.iceTextNavy,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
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
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Xem hướng dẫn',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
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
                      video.durationLabel,
                      style: const TextStyle(
                        color: AppColors.iceTextNavy,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            video.title,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.iceTextNavy,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            video.instructorName,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            video.description,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SeniorActionButton(
            label: 'Mở bài tập này',
            icon: Icons.play_circle_outline_rounded,
            variant: isFeaturedPrimary
                ? SeniorButtonVariant.primary
                : SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: onPlay,
          ),
          const SizedBox(height: 12),
          SeniorActionButton(
            label: video.isSaved ? 'Đã lưu bài tập' : 'Lưu bài tập xem sau',
            icon: video.isSaved
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            variant: SeniorButtonVariant.secondaryOutline,
            minHeight: 52,
            onPressed: onToggleSave,
          ),
        ],
      ),
    );
  }
}
