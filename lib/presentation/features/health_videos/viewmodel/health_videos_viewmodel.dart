import 'package:flutter/foundation.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/health_video_search_service.dart';
import '../../../../core/utils/vietnamese_search_helper.dart';
import '../../../../data/datasources/local/elder_care_local_datasource.dart';
import '../../../../data/repositories/elder_care_repository_impl.dart';
import '../../../../domain/entities/health_video.dart';
import '../../../../domain/repositories/elder_care_repository.dart';

class HealthVideosViewModel extends ChangeNotifier {
  static const List<String> categories = [
    'Tất cả',
    'Tim mạch & Huyết áp',
    'Xương khớp',
    'Dưỡng sinh & Hơi thở',
    'Giấc ngủ',
  ];

  static const List<String> quickSearchTopics = [
    'Hạ huyết áp',
    'Đau khớp gối',
    'Đau vai gáy',
    'Ngủ ngon',
    'Tiểu đường',
  ];

  final ElderCareRepository? _customRepo;
  final HealthVideoSearchService _searchService;

  List<HealthVideo> _videos = const [];
  List<HealthVideo> _onlineSearchResults = const [];
  String _selectedCategory = 'Tất cả';
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSearchingOnline = false;
  bool _hasExecutedOnlineSearch = false;
  String? _searchStatusNote;

  List<HealthVideo> get videos {
    if (_searchQuery.trim().isEmpty) return _videos;
    return _videos
        .where(
          (v) => VietnameseSearchHelper.matchesQuery(
            _searchQuery,
            [v.title, v.category, v.instructorName, v.description],
          ),
        )
        .toList();
  }

  List<HealthVideo> get onlineSearchResults => _onlineSearchResults;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isSearchingOnline => _isSearchingOnline;
  bool get hasExecutedOnlineSearch => _hasExecutedOnlineSearch;
  String? get searchStatusNote => _searchStatusNote;

  HealthVideosViewModel({
    ElderCareRepository? repository,
    HealthVideoSearchService? searchService,
  })  : _customRepo = repository,
        _searchService = searchService ?? HealthVideoSearchService() {
    loadVideos();
  }

  ElderCareRepository? _resolveRepo() {
    if (_customRepo != null) return _customRepo;
    if (sl.isRegistered<ElderCareRepository>()) {
      return sl<ElderCareRepository>();
    }
    if (sl.isRegistered<DatabaseHelper>()) {
      return ElderCareRepositoryImpl(
        localDataSource:
            ElderCareLocalDataSourceImpl(databaseHelper: sl<DatabaseHelper>()),
      );
    }
    return null;
  }

  Future<void> loadVideos() async {
    _isLoading = true;
    notifyListeners();
    try {
      final repo = _resolveRepo();
      if (repo != null) {
        _videos = await repo.getHealthVideos(category: _selectedCategory);
      }
    } catch (e) {
      debugPrint('[HealthVideosViewModel] loadVideos error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      _onlineSearchResults = const [];
      _hasExecutedOnlineSearch = false;
      _searchStatusNote = null;
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _onlineSearchResults = const [];
    _hasExecutedOnlineSearch = false;
    _isSearchingOnline = false;
    _searchStatusNote = null;
    notifyListeners();
  }

  Future<void> searchOnlineVideos([String? overrideQuery]) async {
    final q = (overrideQuery ?? _searchQuery).trim();
    if (overrideQuery != null) {
      _searchQuery = overrideQuery;
    }
    if (q.isEmpty) {
      clearSearch();
      return;
    }

    _isSearchingOnline = true;
    _hasExecutedOnlineSearch = true;
    _searchStatusNote = null;
    notifyListeners();

    try {
      final res = await _searchService.searchVideos(
        q,
        categoryHint: _selectedCategory,
      );
      final savedByUrl = {
        for (final v in _videos)
          if (v.isSaved) v.videoUrl.trim(): v,
      };
      _onlineSearchResults = res.videos.map((item) {
        final existing = savedByUrl[item.videoUrl.trim()];
        if (existing != null) {
          return item.copyWith(isSaved: true);
        }
        return item;
      }).toList();
      _searchStatusNote = res.note ??
          (_onlineSearchResults.isEmpty
              ? 'Không tìm thấy video phù hợp cho "$q". Bạn có thể thử từ khóa ngắn hơn hoặc dán link YouTube.'
              : null);
    } catch (e) {
      debugPrint('[HealthVideosViewModel] searchOnlineVideos error: $e');
      _searchStatusNote =
          'Không thể tải kết quả trực tuyến lúc này. Bạn vẫn có thể xem các video đã lưu.';
    } finally {
      _isSearchingOnline = false;
      notifyListeners();
    }
  }

  Future<void> selectCategory(String category) async {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    await loadVideos();
  }

  Future<void> toggleSave(HealthVideo video) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final existsLocally = _videos.any((v) => v.id == video.id);
    if (existsLocally) {
      await repo.toggleSaveVideo(video.id, !video.isSaved);
    } else {
      await repo.saveHealthVideo(video.copyWith(isSaved: true));
    }
    await loadVideos();

    if (_onlineSearchResults.isNotEmpty) {
      _onlineSearchResults = _onlineSearchResults
          .map((item) => item.id == video.id
              ? item.copyWith(isSaved: !video.isSaved)
              : item)
          .toList();
      notifyListeners();
    }
  }

  Future<void> recordWatched(HealthVideo video) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final existsLocally = _videos.any((v) => v.id == video.id);
    if (existsLocally) {
      await repo.markVideoWatched(video.id);
      await loadVideos();
    }
  }
}
