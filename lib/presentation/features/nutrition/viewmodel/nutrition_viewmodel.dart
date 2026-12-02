import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/nutrition_lookup_service.dart';
import '../../../../core/services/user_session_manager.dart';
import '../../../../core/utils/vietnamese_search_helper.dart';
import '../../../../data/datasources/local/elder_care_local_datasource.dart';
import '../../../../data/repositories/elder_care_repository_impl.dart';
import '../../../../domain/entities/nutrition_item.dart';
import '../../../../domain/repositories/elder_care_repository.dart';

class NutritionViewModel extends ChangeNotifier {
  static const List<String> healthTags = [
    'Tất cả',
    'Huyết áp & Tim mạch',
    'Xương khớp',
    'Đường huyết',
  ];

  static const List<String> quickSearchTopics = [
    'Tiểu đường',
    'Bệnh Gout',
    'Dạ dày',
    'CoQ10',
    'Đông trùng hạ thảo',
  ];

  final ElderCareRepository? _customRepo;
  final NutritionLookupService _lookupService;
  final Uuid _uuid = const Uuid();

  List<NutritionGuideline> _guidelines = const [];
  List<DietarySupplement> _supplements = const [];
  List<NutritionGuideline> _onlineGuidelines = const [];
  List<DietarySupplement> _onlineSupplements = const [];
  Map<String, String> _onlineSourceUrls = const {};
  String _selectedHealthTag = 'Tất cả';
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSearchingOnline = false;
  bool _hasExecutedOnlineSearch = false;
  String? _searchSourceNote;
  String? _feedbackMessage;

  List<NutritionGuideline> get shouldEatList => _guidelines
      .where((g) => g.isShouldEat && _matchesGuideline(g))
      .toList();

  List<NutritionGuideline> get shouldAvoidList => _guidelines
      .where((g) => !g.isShouldEat && _matchesGuideline(g))
      .toList();

  List<DietarySupplement> get supplements =>
      _supplements.where(_matchesSupplement).toList();

  /// Kết quả từ Thư viện Dinh dưỡng Y Khoa (chỉ hiện khi người dùng nhập từ khóa).
  List<NutritionGuideline> get catalogGuidelines {
    if (_searchQuery.trim().isEmpty) return const [];
    final savedNames =
        _guidelines.map((g) => VietnameseSearchHelper.normalize(g.foodName)).toSet();
    final catalog = _lookupService.searchLocalCatalog(_searchQuery).guidelines;
    return catalog.where((g) {
      if (savedNames.contains(VietnameseSearchHelper.normalize(g.foodName))) {
        return false;
      }
      if (_selectedHealthTag != 'Tất cả' && g.healthTag != _selectedHealthTag) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Kết quả thực phẩm chức năng từ Thư viện Y Khoa (khi nhập từ khóa).
  List<DietarySupplement> get catalogSupplements {
    if (_searchQuery.trim().isEmpty) return const [];
    final savedNames =
        _supplements.map((s) => VietnameseSearchHelper.normalize(s.productName)).toSet();
    return _lookupService
        .searchLocalCatalog(_searchQuery)
        .supplements
        .where((s) =>
            !savedNames.contains(VietnameseSearchHelper.normalize(s.productName)))
        .toList();
  }

  List<NutritionGuideline> get onlineGuidelines => _onlineGuidelines;
  List<DietarySupplement> get onlineSupplements => _onlineSupplements;
  Map<String, String> get onlineSourceUrls => _onlineSourceUrls;
  String? sourceUrlFor(String itemId) => _onlineSourceUrls[itemId];
  String get selectedHealthTag => _selectedHealthTag;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isSearchingOnline => _isSearchingOnline;
  bool get hasExecutedOnlineSearch => _hasExecutedOnlineSearch;
  String? get searchSourceNote => _searchSourceNote;
  String? get feedbackMessage => _feedbackMessage;

  bool _matchesGuideline(NutritionGuideline g) {
    return VietnameseSearchHelper.matchesQuery(
      _searchQuery,
      [g.foodName, g.healthTag, g.recommendedAmount, g.benefitOrRisk],
    );
  }

  bool _matchesSupplement(DietarySupplement s) {
    return VietnameseSearchHelper.matchesQuery(
      _searchQuery,
      [s.productName, s.category, s.benefits, s.dosageGuide, s.cautionNote],
    );
  }

  NutritionViewModel({
    ElderCareRepository? repository,
    NutritionLookupService? lookupService,
  })  : _customRepo = repository,
        _lookupService = lookupService ?? NutritionLookupService() {
    loadData();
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

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final repo = _resolveRepo();
      if (repo != null) {
        final mid = AppSessionNotifier.instance.activeMemberId;
        _guidelines = await repo.getNutritionGuidelines(
          memberId: mid,
          healthTag: _selectedHealthTag,
        );
        _supplements = await repo.getSupplements(memberId: mid);
      }
    } catch (e) {
      debugPrint('[NutritionViewModel] loadData error: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectHealthTag(String tag) async {
    if (_selectedHealthTag == tag) return;
    _selectedHealthTag = tag;
    await loadData();
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      _onlineGuidelines = const [];
      _onlineSupplements = const [];
      _onlineSourceUrls = const {};
      _hasExecutedOnlineSearch = false;
      _searchSourceNote = null;
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _onlineGuidelines = const [];
    _onlineSupplements = const [];
    _onlineSourceUrls = const {};
    _hasExecutedOnlineSearch = false;
    _isSearchingOnline = false;
    _searchSourceNote = null;
    notifyListeners();
  }

  Future<void> searchOnline([String? overrideQuery]) async {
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
    _searchSourceNote = null;
    notifyListeners();

    try {
      final result = await _lookupService.searchOnline(q);
      _onlineGuidelines = result.guidelines;
      _onlineSupplements = result.supplements;
      _onlineSourceUrls = result.sourceUrls;
      _searchSourceNote = result.sourceNote ??
          (result.isEmpty &&
                  catalogGuidelines.isEmpty &&
                  catalogSupplements.isEmpty
              ? 'Không tìm thấy mục nào khớp "$q". Bạn có thể bấm "Thêm món ăn bác sĩ dặn dò" để tự ghi chú.'
              : null);
    } catch (e) {
      debugPrint('[NutritionViewModel] searchOnline error: $e');
      _searchSourceNote =
          'Không thể tra cứu trực tuyến lúc này. Đang dùng dữ liệu ngoại tuyến.';
    } finally {
      _isSearchingOnline = false;
      notifyListeners();
    }
  }

  Future<void> saveSuggestedGuideline(NutritionGuideline item) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final saved = NutritionGuideline(
      id: 'nut_${_uuid.v4()}',
      memberId: AppSessionNotifier.instance.activeMemberId,
      type: item.type,
      healthTag: item.healthTag,
      foodName: item.foodName,
      recommendedAmount: item.recommendedAmount,
      benefitOrRisk: item.benefitOrRisk,
      iconKey: item.iconKey,
      createdAt: DateTime.now(),
    );
    await repo.saveNutritionGuideline(saved);
    await loadData();
    _feedbackMessage = 'Đã lưu "${item.foodName}" vào Sổ dinh dưỡng cá nhân!';
    notifyListeners();
  }

  Future<void> saveSuggestedSupplement(DietarySupplement item) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final saved = DietarySupplement(
      id: 'sup_${_uuid.v4()}',
      memberId: AppSessionNotifier.instance.activeMemberId,
      productName: item.productName,
      category: item.category,
      benefits: item.benefits,
      dosageGuide: item.dosageGuide,
      usageStatus: SupplementUsageStatus.reference,
      cautionNote: item.cautionNote,
      createdAt: DateTime.now(),
    );
    await repo.saveSupplement(saved);
    await loadData();
    _feedbackMessage =
        'Đã lưu "${item.productName}" vào mục Thực phẩm chức năng!';
    notifyListeners();
  }

  Future<void> addCustomNutritionNote({
    required bool isShouldEat,
    required String foodName,
    required String amount,
    required String reason,
  }) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final item = NutritionGuideline(
      id: 'nut_${_uuid.v4()}',
      memberId: AppSessionNotifier.instance.activeMemberId,
      type: isShouldEat
          ? NutritionRuleType.shouldEat
          : NutritionRuleType.shouldAvoid,
      healthTag: _selectedHealthTag == 'Tất cả'
          ? 'Huyết áp & Tim mạch'
          : _selectedHealthTag,
      foodName: foodName.trim(),
      recommendedAmount: amount.trim(),
      benefitOrRisk: reason.trim(),
      createdAt: DateTime.now(),
    );
    await repo.saveNutritionGuideline(item);
    await loadData();
    _feedbackMessage = 'Đã lưu thêm ghi chú dinh dưỡng mới!';
    notifyListeners();
  }

  Future<void> addOrUpdateSupplement({
    String? existingId,
    required String productName,
    required String category,
    required String benefits,
    required String dosageGuide,
    required SupplementUsageStatus status,
    String? cautionNote,
    String? imagePath,
  }) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final item = DietarySupplement(
      id: existingId ?? 'sup_${_uuid.v4()}',
      memberId: AppSessionNotifier.instance.activeMemberId,
      productName: productName.trim(),
      category: category.trim(),
      imagePath: imagePath,
      benefits: benefits.trim(),
      dosageGuide: dosageGuide.trim(),
      usageStatus: status,
      cautionNote: cautionNote?.trim(),
      createdAt: DateTime.now(),
    );
    await repo.saveSupplement(item);
    await loadData();
    _feedbackMessage =
        'Đã lưu thực phẩm chức năng "${item.productName}" thành công!';
    notifyListeners();
  }

  Future<void> toggleSupplementStatus(DietarySupplement item) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    final nextStatus = item.isUsingNow
        ? SupplementUsageStatus.reference
        : SupplementUsageStatus.usingNow;
    await repo.saveSupplement(item.copyWith(usageStatus: nextStatus));
    await loadData();
    _feedbackMessage = nextStatus == SupplementUsageStatus.usingNow
        ? 'Đã chuyển "${item.productName}" sang nhóm Đang dùng.'
        : 'Đã chuyển "${item.productName}" sang nhóm Tham khảo.';
    notifyListeners();
  }

  Future<void> deleteSupplement(DietarySupplement item) async {
    final repo = _resolveRepo();
    if (repo == null) return;
    await repo.deleteSupplement(item.id);
    await loadData();
    _feedbackMessage = 'Đã xóa "${item.productName}".';
    notifyListeners();
  }

  void clearFeedback() {
    if (_feedbackMessage == null) return;
    _feedbackMessage = null;
    notifyListeners();
  }
}
