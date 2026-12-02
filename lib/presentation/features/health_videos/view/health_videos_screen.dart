import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../domain/entities/health_video.dart';
import '../../../common_widgets/layout/app_layout_tokens.dart';
import '../../../common_widgets/modern_clinical/clinical_ui_primitives.dart';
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
  late final TextEditingController _searchController;
  bool _ownsVm = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    if (widget.viewModel != null) {
      _viewModel = widget.viewModel!;
    } else {
      _viewModel = HealthVideosViewModel();
      _ownsVm = true;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsVm) _viewModel.dispose();
    super.dispose();
  }

  void _triggerSearch([String? preset]) {
    if (preset != null) {
      _searchController.text = preset;
      _searchController.selection = TextSelection.collapsed(
        offset: preset.length,
      );
      _viewModel.searchOnlineVideos(preset);
      return;
    }
    _viewModel.searchOnlineVideos(_searchController.text);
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
              // Thanh tìm kiếm bài tập + tra cứu trực tiếp trên YouTube / dán link YouTube
              SeniorCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onChanged: _viewModel.updateSearchQuery,
                            onSubmitted: (_) => _triggerSearch(),
                            style: const TextStyle(
                              fontSize: 15.5,
                              color: AppColors.iceTextNavy,
                              height: 1.35,
                            ),
                            decoration: InputDecoration(
                              hintText:
                                  'Tìm bài tập, tên bệnh hoặc dán link YouTube...',
                              hintStyle: const TextStyle(
                                fontSize: 14.5,
                                color: AppColors.iceTextSlate,
                              ),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 22,
                                color: AppColors.heroBlueStart,
                              ),
                              suffixIcon: _viewModel.searchQuery.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Xóa từ khóa',
                                      onPressed: () {
                                        _searchController.clear();
                                        _viewModel.clearSearch();
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 20,
                                        color: AppColors.iceTextSlate,
                                      ),
                                    )
                                  : null,
                              filled: true,
                              fillColor: AppColors.iceBackground,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.divider,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.heroBlueStart,
                                  width: 1.5,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        if (_viewModel.searchQuery.trim().isNotEmpty) ...[
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: _viewModel.isSearchingOnline
                                ? null
                                : () => _triggerSearch(),
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.heroBlueStart,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _viewModel.isSearchingOnline
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Tìm',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (int t = 0;
                              t <
                                  HealthVideosViewModel
                                      .quickSearchTopics.length;
                              t++) ...[
                            ActionChip(
                              avatar: const Icon(
                                Icons.travel_explore_rounded,
                                size: 15,
                                color: AppColors.heroBlueStart,
                              ),
                              label: Text(
                                HealthVideosViewModel.quickSearchTopics[t],
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.heroBlueStart,
                                ),
                              ),
                              backgroundColor: AppColors.tonalBlueBg,
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              onPressed: () => _triggerSearch(
                                HealthVideosViewModel.quickSearchTopics[t],
                              ),
                            ),
                            if (t <
                                HealthVideosViewModel
                                        .quickSearchTopics.length -
                                    1)
                              const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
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
              if (_viewModel.searchQuery.trim().isNotEmpty &&
                  !_viewModel.isSearchingOnline &&
                  !_viewModel.hasExecutedOnlineSearch) ...[
                ClinicalActionButton(
                  label: 'Tìm "${_viewModel.searchQuery.trim()}" trên YouTube',
                  icon: Icons.travel_explore_rounded,
                  isPrimary: true,
                  onPressed: () => _triggerSearch(),
                ),
                const SizedBox(height: 16),
              ],
              if (_viewModel.isSearchingOnline) ...[
                SeniorCard(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AppColors.heroBlueStart,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Đang tìm video hướng dẫn "${_viewModel.searchQuery.trim()}" trên YouTube...',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.iceTextNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ] else if (_viewModel.hasExecutedOnlineSearch) ...[
                if (_viewModel.searchStatusNote != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.tonalBlueBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _viewModel.searchStatusNote!,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.heroBlueStart,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (_viewModel.onlineSearchResults.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.ondemand_video_rounded,
                        size: 20,
                        color: AppColors.heroBlueStart,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kết quả tìm thấy (${_viewModel.onlineSearchResults.length} video)',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.iceTextNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0;
                      i < _viewModel.onlineSearchResults.length;
                      i++) ...[
                    _HealthVideoEditorialCard(
                      video: _viewModel.onlineSearchResults[i],
                      isFeaturedPrimary: i == 0,
                      onPlay: () =>
                          _openVideoPlayer(_viewModel.onlineSearchResults[i]),
                      onToggleSave: () =>
                          _viewModel.toggleSave(_viewModel.onlineSearchResults[i]),
                    ),
                    if (i < _viewModel.onlineSearchResults.length - 1)
                      const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 20),
                ],
              ],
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
              else if (videos.isEmpty && !_viewModel.hasExecutedOnlineSearch)
                SeniorCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chưa có bài tập khớp "${_viewModel.searchQuery.trim()}" trong sổ lưu trữ.',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.iceTextNavy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClinicalActionButton(
                        label: 'Tìm video "${_viewModel.searchQuery.trim()}" trên YouTube',
                        icon: Icons.travel_explore_rounded,
                        isPrimary: true,
                        onPressed: () => _triggerSearch(),
                      ),
                    ],
                  ),
                )
              else ...[
                if (_viewModel.hasExecutedOnlineSearch && videos.isNotEmpty) ...[
                  const Text(
                    'Trong Sổ đã lưu',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.iceTextNavy,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                for (int i = 0; i < videos.length; i++) ...[
                  _HealthVideoEditorialCard(
                    video: videos[i],
                    isFeaturedPrimary: i == 0 && !_viewModel.hasExecutedOnlineSearch,
                    onPlay: () => _openVideoPlayer(videos[i]),
                    onToggleSave: () => _viewModel.toggleSave(videos[i]),
                  ),
                  if (i < videos.length - 1) const SizedBox(height: 16),
                ],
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
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.heroBlueStart : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(999),
        border: selected
            ? null
            : Border.all(color: AppColors.divider, width: 1),
        boxShadow: selected ? null : AppColors.softCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.play_circle_outline_rounded,
                  size: 16,
                  color: selected ? Colors.white : AppColors.iceTextSlate,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.iceTextNavy,
                    height: 1.25,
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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 168,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.tonalBlueBg,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (video.thumbnailUrl.startsWith('http') &&
                    !(!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')))
                  Image.network(
                    video.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Center(
                      child: Icon(
                        Icons.ondemand_video_rounded,
                        size: 52,
                        color: AppColors.heroBlueStart,
                      ),
                    ),
                  )
                else if (video.thumbnailUrl.startsWith('assets/'))
                  Image.asset(video.thumbnailUrl, fit: BoxFit.cover)
                else
                  const Center(
                    child: Icon(
                      Icons.ondemand_video_rounded,
                      size: 52,
                      color: AppColors.heroBlueStart,
                    ),
                  ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.08),
                        Colors.black.withValues(alpha: 0.45),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  right: 10,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        video.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.heroBlueStart,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.heroBlueStart,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Xem hướng dẫn',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      video.durationLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            video.title,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: AppColors.iceTextNavy,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            video.instructorName,
            textAlign: TextAlign.left,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.heroBlueStart,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            video.description,
            textAlign: TextAlign.left,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w400,
              color: AppColors.iceTextSlate,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClinicalActionButton(
                  label: 'Mở bài tập này',
                  icon: Icons.play_circle_filled_rounded,
                  isPrimary: isFeaturedPrimary,
                  onPressed: onPlay,
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: video.isSaved
                    ? AppColors.tonalAmberBg
                    : AppColors.tonalBlueBg,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onToggleSave,
                  borderRadius: BorderRadius.circular(14),
                  child: Tooltip(
                    message: video.isSaved
                        ? 'Đã lưu bài tập'
                        : 'Lưu bài tập xem sau',
                    child: SizedBox(
                      width: 50,
                      height: 50,
                      child: Icon(
                        video.isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 22,
                        color: video.isSaved
                            ? AppColors.amberAccent
                            : AppColors.heroBlueStart,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
