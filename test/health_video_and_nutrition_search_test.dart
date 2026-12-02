import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:so_tay_y_te/core/di/injection_container.dart';
import 'package:so_tay_y_te/core/services/health_video_search_service.dart';
import 'package:so_tay_y_te/core/services/nutrition_lookup_service.dart';
import 'package:so_tay_y_te/core/utils/vietnamese_search_helper.dart';
import 'package:so_tay_y_te/data/datasources/local/elder_care_local_datasource.dart';
import 'package:so_tay_y_te/data/repositories/elder_care_repository_impl.dart';
import 'package:so_tay_y_te/domain/entities/daily_health_task.dart';
import 'package:so_tay_y_te/domain/entities/daily_vital_log.dart';
import 'package:so_tay_y_te/domain/entities/doctor_contact.dart';
import 'package:so_tay_y_te/domain/entities/health_video.dart';
import 'package:so_tay_y_te/domain/entities/nutrition_item.dart';
import 'package:so_tay_y_te/domain/repositories/elder_care_repository.dart';
import 'package:so_tay_y_te/presentation/features/health_videos/view/health_videos_screen.dart';
import 'package:so_tay_y_te/presentation/features/health_videos/viewmodel/health_videos_viewmodel.dart';
import 'package:so_tay_y_te/presentation/features/nutrition/view/nutrition_supplements_screen.dart';
import 'package:so_tay_y_te/presentation/features/nutrition/viewmodel/nutrition_viewmodel.dart';

class _InMemoryElderDataSource implements ElderCareLocalDataSource {
  final List<HealthVideo> _videos = [];
  final List<NutritionGuideline> _nutrition = [];
  final List<DietarySupplement> _supplements = [];

  @override
  Future<List<HealthVideo>> getHealthVideos({String? category}) async {
    if (category == null || category == 'Tất cả') {
      return List.unmodifiable(_videos);
    }
    return _videos.where((v) => v.category == category).toList();
  }

  @override
  Future<void> upsertHealthVideo(HealthVideo video) async {
    _videos.removeWhere((v) => v.id == video.id);
    _videos.add(video);
  }

  @override
  Future<void> toggleSaveVideo(String videoId, bool isSaved) async {
    final idx = _videos.indexWhere((v) => v.id == videoId);
    if (idx != -1) {
      _videos[idx] = _videos[idx].copyWith(isSaved: isSaved);
    }
  }

  @override
  Future<void> markVideoWatched(String videoId) async {}

  @override
  Future<List<NutritionGuideline>> getNutritionGuidelines({
    String? userId,
    required String memberId,
    String? healthTag,
  }) async {
    if (healthTag == null || healthTag == 'Tất cả') {
      return List.unmodifiable(_nutrition);
    }
    return _nutrition.where((g) => g.healthTag == healthTag).toList();
  }

  @override
  Future<void> upsertNutritionGuideline(NutritionGuideline item) async {
    _nutrition.removeWhere((g) => g.id == item.id);
    _nutrition.add(item);
  }

  @override
  Future<List<DietarySupplement>> getSupplements({
    String? userId,
    required String memberId,
  }) async =>
      List.unmodifiable(_supplements);

  @override
  Future<void> upsertSupplement(DietarySupplement item) async {
    _supplements.removeWhere((s) => s.id == item.id);
    _supplements.add(item);
  }

  @override
  Future<void> deleteSupplement(String supplementId) async {
    _supplements.removeWhere((s) => s.id == supplementId);
  }

  @override
  Future<DailyVitalLog?> getLatestVitalForDate({
    String? userId,
    required String memberId,
    required String dateKey,
  }) async =>
      null;

  @override
  Future<List<DailyVitalLog>> getRecentVitalLogs({
    String? userId,
    required String memberId,
    int limit = 14,
  }) async =>
      const [];

  @override
  Future<void> upsertVitalLog(DailyVitalLog log) async {}

  @override
  Future<List<DailyHealthTask>> getTasksForDate({
    String? userId,
    required String memberId,
    required String dateKey,
  }) async =>
      const [];

  @override
  Future<void> upsertTask(DailyHealthTask task) async {}

  @override
  Future<void> toggleTaskStatus(String taskId, bool completed) async {}

  @override
  Future<void> markTasksCompletedByCategory({
    String? userId,
    required String memberId,
    required String dateKey,
    required HealthTaskCategory category,
  }) async {}

  @override
  Future<void> syncMedicationSlotTaskStatus({
    String? userId,
    required String memberId,
    required String dateKey,
    required String slotId,
    required bool completed,
  }) async {}

  @override
  Future<void> deleteTask(String taskId) async {}

  @override
  Future<String> getSpecialHistoryNote({
    String? userId,
    required String memberId,
  }) async =>
      '';

  @override
  Future<void> saveSpecialHistoryNote({
    String? userId,
    required String memberId,
    required String note,
  }) async {}

  @override
  Future<List<DoctorContact>> getDoctors({
    String? userId,
    required String memberId,
  }) async =>
      const [];

  @override
  Future<void> upsertDoctor(DoctorContact doctor) async {}

  @override
  Future<void> deleteDoctor(String doctorId) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VietnameseSearchHelper & Live Search Services', () {
    test('VietnameseSearchHelper matches diacritic and non-diacritic tokens', () {
      expect(
        VietnameseSearchHelper.matchesQuery(
          'tieu duong',
          ['Ổi, Bưởi & Thanh long tốt cho người Tiểu Đường'],
        ),
        isTrue,
      );
      expect(
        VietnameseSearchHelper.matchesQuery(
          'gout hai san',
          ['Hải sản vỏ cứng gây tăng cơn Gout cấp'],
        ),
        isTrue,
      );
      expect(
        VietnameseSearchHelper.matchesQuery(
          'khớp gối',
          ['Bài tập thở 4-7-8'],
        ),
        isFalse,
      );
    });

    test('HealthVideoSearchService parses live ytInitialData JSON properly', () {
      final sampleYtJson = {
        'contents': {
          'twoColumnSearchResultsRenderer': {
            'primaryContents': {
              'sectionListRenderer': {
                'contents': [
                  {
                    'itemSectionRenderer': {
                      'contents': [
                        {
                          'videoRenderer': {
                            'videoId': 'ieR1U3jRO2k',
                            'title': {
                              'runs': [
                                {'text': '15 Phút Vận Động Cho Người Huyết Áp Cao'}
                              ],
                            },
                            'lengthText': {'simpleText': '15:20'},
                            'ownerText': {
                              'runs': [
                                {'text': 'Bác sĩ Ngọc Official'}
                              ],
                            },
                          },
                        },
                      ],
                    },
                  },
                ],
              },
            },
          },
        },
      };
      final html =
          '<html><script>var ytInitialData = ${jsonEncode(sampleYtJson)};</script></html>';

      final parsed = HealthVideoSearchService.parseYouTubeSearchHtml(
        html,
        defaultCategory: 'Tim mạch & Huyết áp',
      );
      expect(parsed, hasLength(1));
      expect(parsed.first.title, '15 Phút Vận Động Cho Người Huyết Áp Cao');
      expect(parsed.first.durationLabel, '15:20');
      expect(parsed.first.instructorName, 'Bác sĩ Ngọc Official');
      expect(
        parsed.first.thumbnailUrl,
        'https://i.ytimg.com/vi/ieR1U3jRO2k/hqdefault.jpg',
      );
      expect(
        parsed.first.videoUrl,
        'https://www.youtube.com/watch?v=ieR1U3jRO2k',
      );
    });

    test('NutritionLookupService queries catalog & parses Gemini/Wikipedia responses',
        () async {
      final localGout = NutritionLookupService().searchLocalCatalog('gout');
      expect(localGout.guidelines.isNotEmpty, isTrue);

      final aiParsed = NutritionLookupService.parseGeminiJson('''
      ```json
      {
        "guidelines": [
          {
            "type": "should_eat",
            "healthTag": "Đường huyết",
            "foodName": "Bông cải xanh hấp",
            "recommendedAmount": "150g mỗi bữa",
            "benefitOrRisk": "Giàu chất xơ giúp ổn định đường huyết"
          }
        ],
        "supplements": []
      }
      ```
      ''');
      expect(aiParsed.guidelines, hasLength(1));
      expect(aiParsed.guidelines.first.foodName, 'Bông cải xanh hấp');

      final wikiService = NutritionLookupService(
        requester: (uri, {headers, body}) async {
          if (uri.path.contains('api.php')) {
            return jsonEncode([
              'tổ yến',
              ['Tổ yến'],
              [''],
              ['https://vi.wikipedia.org/wiki/T%E1%BB%95_y%E1%BA%BFn'],
            ]);
          }
          return jsonEncode({
            'title': 'Tổ yến',
            'extract':
                'Tổ yến giàu protein và các axit amin thiết yếu cho người cần phục hồi sức khỏe.',
          });
        },
      );
      final wikiRes = await wikiService.searchOnline('tổ yến');
      expect(wikiRes.isFromLiveNetwork, isTrue);
      expect(wikiRes.guidelines.first.foodName, 'Tổ yến');

      const sampleWebHtml = '''
      <table>
        <tr><td><a rel="nofollow" href="//duckduckgo.com/l/?uddg=https%3A%2F%2Fduckduckgo.com%2Fy.js%3Fad_domain%3Debay.com&rut=1" class="result-link">Ad Link</a></td></tr>
        <tr><td class="result-snippet">Buy now!</td></tr>
        <tr><td><a rel="nofollow" href="//duckduckgo.com/l/?uddg=https%3A%2F%2Fwww.vinmec.com%2Fvie%2Fbai-viet%2Fbi-benh-tieu-duong-an-xoai-duoc-khong-vi&amp;rut=abc" class="result-link">Bị bệnh tiểu đường ăn xoài được không? - Vinmec</a></td></tr>
        <tr><td class="result-snippet">Người bệnh đái tháo đường vẫn có thể ăn khoảng 100g xoài tươi với khẩu phần hợp lý.</td></tr>
        <tr><td><a rel="nofollow" href="//duckduckgo.com/l/?uddg=https%3A%2F%2Ftamanhhospital.vn%2Fbenh-gut-canh-cua&amp;rut=def" class="result-link">Bệnh gút có ăn được canh cua không?</a></td></tr>
        <tr><td class="result-snippet">Cua đồng chứa lượng purin rất cao nên người bệnh tuyệt đối không được ăn trong giai đoạn cấp.</td></tr>
      </table>
      ''';
      final webParsed = NutritionLookupService.parseWebSearchHtml(
        sampleWebHtml,
        query: 'tiểu đường ăn xoài được không',
      );
      expect(webParsed.isFromLiveNetwork, isTrue);
      expect(webParsed.guidelines, hasLength(2));
      expect(webParsed.guidelines.first.foodName, contains('Vinmec'));
      expect(webParsed.guidelines.first.isShouldEat, isTrue);
      expect(
        webParsed.sourceUrls[webParsed.guidelines.first.id],
        'https://www.vinmec.com/vie/bai-viet/bi-benh-tieu-duong-an-xoai-duoc-khong-vi',
      );
      expect(webParsed.guidelines.last.isShouldEat, isFalse);
    });
  });

  group('UI Search Integration Tests', () {
    late ElderCareRepository repo;

    setUp(() async {
      await sl.reset();
      repo = ElderCareRepositoryImpl(
        localDataSource: _InMemoryElderDataSource(),
      );
    });

    tearDown(() async {
      await sl.reset();
    });

    testWidgets('HealthVideosScreen searches YouTube & saves searched video',
        (tester) async {
      final sampleYtJson = {
        'contents': {
          'twoColumnSearchResultsRenderer': {
            'primaryContents': {
              'sectionListRenderer': {
                'contents': [
                  {
                    'itemSectionRenderer': {
                      'contents': [
                        {
                          'videoRenderer': {
                            'videoId': 'DeqaQGMwnfI',
                            'title': {
                              'runs': [
                                {'text': 'Yoga Cho Người Tăng Huyết Áp'}
                              ],
                            },
                            'lengthText': {'simpleText': '21:29'},
                            'ownerText': {
                              'runs': [
                                {'text': 'Sức Khỏe Gia Đình'}
                              ],
                            },
                          },
                        },
                      ],
                    },
                  },
                ],
              },
            },
          },
        },
      };
      final searchSvc = HealthVideoSearchService(
        fetcher: (_) async =>
            '<html><script>var ytInitialData = ${jsonEncode(sampleYtJson)};</script></html>',
      );
      final vm = HealthVideosViewModel(repository: repo, searchService: searchSvc);

      await tester.pumpWidget(
        MaterialApp(home: HealthVideosScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'huyết áp');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tìm'));
      await tester.pumpAndSettle();

      expect(find.text('Yoga Cho Người Tăng Huyết Áp'), findsOneWidget);
      expect(find.text('Sức Khỏe Gia Đình'), findsOneWidget);

      final saveIcon = find.byIcon(Icons.bookmark_border_rounded).first;
      await tester.ensureVisible(saveIcon);
      await tester.pumpAndSettle();
      await tester.tap(saveIcon);
      await tester.pumpAndSettle();

      final savedVideos = await repo.getHealthVideos();
      expect(savedVideos.any((v) => v.id == 'yt_DeqaQGMwnfI'), isTrue);
    });

    testWidgets('NutritionSupplementsScreen searches catalog & saves items',
        (tester) async {
      final vm = NutritionViewModel(repository: repo);
      await tester.pumpWidget(
        MaterialApp(home: NutritionSupplementsScreen(viewModel: vm)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'gout');
      await tester.pumpAndSettle();

      expect(find.textContaining('Thư viện Y Khoa gợi ý'), findsOneWidget);
      final saveNutBtn = find.text('Lưu vào Sổ của tôi').first;
      await tester.ensureVisible(saveNutBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveNutBtn);
      await tester.pumpAndSettle();

      final saved = await repo.getNutritionGuidelines(memberId: 'primary');
      expect(saved.isNotEmpty, isTrue);
    });
  });
}
