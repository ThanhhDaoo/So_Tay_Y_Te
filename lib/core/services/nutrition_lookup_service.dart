import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../domain/entities/nutrition_item.dart';
import '../di/injection_container.dart';
import '../utils/vietnamese_search_helper.dart';
import 'medical_assistant_service.dart';

typedef LookupHttpCallback = Future<String> Function(Uri uri,
    {Map<String, String>? headers, String? body});

class NutritionLookupResult {
  final List<NutritionGuideline> guidelines;
  final List<DietarySupplement> supplements;
  final Map<String, String> sourceUrls;
  final String? sourceNote;
  final bool isFromLiveNetwork;

  const NutritionLookupResult({
    this.guidelines = const [],
    this.supplements = const [],
    this.sourceUrls = const {},
    this.sourceNote,
    this.isFromLiveNetwork = false,
  });

  bool get isEmpty => guidelines.isEmpty && supplements.isEmpty;
}

/// Dịch vụ tra cứu Dinh dưỡng & Thực phẩm chức năng cho người Việt:
/// 1. Thư viện kiến thức dinh dưỡng lâm sàng mở rộng (Tim mạch, Tiểu đường, Gout, Xương khớp, Gan, Dạ dày, Thận).
/// 2. Hỗ trợ tra cứu trực tuyến qua Gemini AI (nếu đã cài API Key) hoặc Wikipedia Tiếng Việt REST API.
class NutritionLookupService {
  final LookupHttpCallback? _customRequester;
  final MedicalAssistantService? assistantService;

  NutritionLookupService({
    LookupHttpCallback? requester,
    this.assistantService,
  }) : _customRequester = requester;

  static bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Kho tra cứu dinh dưỡng lâm sàng chuẩn hóa (lọc nhanh không cần mạng).
  static List<NutritionGuideline> get clinicalKnowledgeGuidelines => [
        NutritionGuideline(
          id: 'kb_eat_diabetes_guava',
          type: NutritionRuleType.shouldEat,
          healthTag: 'Đường huyết',
          foodName: 'Ổi, Bưởi, Táo xanh & Thanh long ít ngọt',
          recommendedAmount: '150g–200g / ngày, ăn nguyên múi',
          benefitOrRisk:
              'Chỉ số đường huyết (GI) thấp, giàu Vitamin C và chất xơ hòa tan làm chậm hấp thu đường sau ăn.',
          iconKey: 'fruit',
          createdAt: DateTime(2026, 1, 1),
        ),
        NutritionGuideline(
          id: 'kb_eat_diabetes_beans',
          type: NutritionRuleType.shouldEat,
          healthTag: 'Đường huyết',
          foodName: 'Đậu đen, Đậu lăng, Đậu gà & Hạt chia',
          recommendedAmount: '50g–80g hạt nấu chín / ngày',
          benefitOrRisk:
              'Đạm thực vật kết hợp chất xơ giúp ổn định đường huyết lúc đói và giảm đề kháng Insulin.',
          iconKey: 'grain',
          createdAt: DateTime(2026, 1, 2),
        ),
        NutritionGuideline(
          id: 'kb_avoid_diabetes_juice',
          type: NutritionRuleType.shouldAvoid,
          healthTag: 'Đường huyết',
          foodName: 'Nước ép trái cây đóng chai, Trà sữa, Bánh kẹo ngọt',
          recommendedAmount: 'Kiêng tối đa',
          benefitOrRisk:
              'Đường tinh luyện hấp thu tức thời gây tăng vọt đường máu và biến chứng vi mạch.',
          iconKey: 'sugar_warn',
          createdAt: DateTime(2026, 1, 3),
        ),
        NutritionGuideline(
          id: 'kb_eat_gout_cherry',
          type: NutritionRuleType.shouldEat,
          healthTag: 'Xương khớp',
          foodName: 'Nước lọc đủ 2 lít, Rau cần tây, Dưa leo, Quả anh đào/Dâu',
          recommendedAmount: '2 lít nước / ngày + 300g rau thanh nhiệt',
          benefitOrRisk:
              'Tăng đào thải Acid Uric qua thận, giúp làm dịu khớp sưng đau và phòng cơn Gout cấp.',
          iconKey: 'water',
          createdAt: DateTime(2026, 1, 4),
        ),
        NutritionGuideline(
          id: 'kb_avoid_gout_purine',
          type: NutritionRuleType.shouldAvoid,
          healthTag: 'Xương khớp',
          foodName: 'Hải sản vỏ cứng (Tôm hùm, Cua), Thịt bò đỏ, Lòng nội tạng',
          recommendedAmount: 'Hạn chế nghiêm ngặt khi đang tăng Acid Uric',
          benefitOrRisk:
              'Giàu nhân Purin chuyển hóa thành tinh thể Urat lắng đọng tại khớp gây sưng đau dữ dội (Gout).',
          iconKey: 'purine_warn',
          createdAt: DateTime(2026, 1, 5),
        ),
        NutritionGuideline(
          id: 'kb_eat_bp_garlic_olive',
          type: NutritionRuleType.shouldEat,
          healthTag: 'Huyết áp & Tim mạch',
          foodName: 'Dầu ô liu nguyên chất, Quả bơ, Tỏi đen & Hạt óc chó',
          recommendedAmount: '1–2 thìa dầu ô liu + 3–4 hạt óc chó / ngày',
          benefitOrRisk:
              'Chất béo không bão hòa đơn giúp giãn mạch nhẹ, giảm Cholesterol xấu (LDL) và bảo vệ tim.',
          iconKey: 'heart',
          createdAt: DateTime(2026, 1, 6),
        ),
        NutritionGuideline(
          id: 'kb_eat_stomach_turmeric',
          type: NutritionRuleType.shouldEat,
          healthTag: 'Huyết áp & Tim mạch',
          foodName: 'Nghệ vàng, Chuối chín, Đu đủ chín, Khoai tây luộc mềm',
          recommendedAmount: 'Ăn mềm, chia 4–5 bữa nhỏ trong ngày',
          benefitOrRisk:
              'Giúp bao phủ niêm mạc dạ dày, trung hòa axit dịch vị và giảm đầy hơi, trào ngược.',
          iconKey: 'leaf',
          createdAt: DateTime(2026, 1, 7),
        ),
        NutritionGuideline(
          id: 'kb_avoid_stomach_spicy',
          type: NutritionRuleType.shouldAvoid,
          healthTag: 'Huyết áp & Tim mạch',
          foodName: 'Cà phê đặc lúc đói, Ớt tiêu cay, Dưa cà muối chua',
          recommendedAmount: 'Tránh ăn khi đói hoặc vào buổi tối',
          benefitOrRisk:
              'Kích thích tiết axit dạ dày quá mức, dễ gây đau thượng vị, ợ chua và co thắt tim nhẹ.',
          iconKey: 'warn',
          createdAt: DateTime(2026, 1, 8),
        ),
        NutritionGuideline(
          id: 'kb_eat_sleep_lotus',
          type: NutritionRuleType.shouldEat,
          healthTag: 'Huyết áp & Tim mạch',
          foodName: 'Hạt sen nấu chè ít đường, Trà hoa cúc, Sữa ấm trước ngủ',
          recommendedAmount: '1 cốc nhỏ trước ngủ 45–60 phút',
          benefitOrRisk:
              'Cung cấp Tryptophan và chất an thần tự nhiên giúp thư giãn thần kinh và ngủ sâu giấc.',
          iconKey: 'sleep',
          createdAt: DateTime(2026, 1, 9),
        ),
      ];

  /// Kho tra cứu Thực phẩm chức năng / Thuốc bổ phổ biến (kèm lưu ý tương tác thuốc).
  static List<DietarySupplement> get clinicalKnowledgeSupplements => [
        DietarySupplement(
          id: 'kb_sup_coq10',
          productName: 'Coenzyme Q10 (CoQ10) 100mg',
          category: 'Hỗ trợ Tim mạch & Năng lượng',
          benefits:
              'Tăng năng lượng cơ tim, hỗ trợ người lớn tuổi đang dùng thuốc mỡ máu nhóm Statin giảm đau mỏi cơ.',
          dosageGuide: 'Uống 1 viên/ngày trong hoặc ngay sau bữa ăn có chất béo.',
          usageStatus: SupplementUsageStatus.reference,
          cautionNote:
              'Tham khảo bác sĩ nếu đang dùng thuốc chống đông máu Warfarin hoặc thuốc hạ áp mạnh.',
          createdAt: DateTime(2026, 1, 1),
        ),
        DietarySupplement(
          id: 'kb_sup_curcumin',
          productName: 'Nano Curcumin (Tinh chất Nghệ) + Piperin',
          category: 'Bảo vệ Dạ dày & Chống viêm',
          benefits:
              'Giảm viêm loét dạ dày tá tràng, hỗ trợ giảm đau khớp mạn tính nhờ cơ chế kháng viêm tự nhiên.',
          dosageGuide: 'Uống 1–2 viên trước bữa ăn sáng/tối 30 phút với nước ấm.',
          usageStatus: SupplementUsageStatus.reference,
          cautionNote:
              'Không dùng quá liều trước khi phẫu thuật 2 tuần hoặc khi đang bị tắc nghẽn đường mật.',
          createdAt: DateTime(2026, 1, 2),
        ),
        DietarySupplement(
          id: 'kb_sup_cordyceps',
          productName: 'Đông Trùng Hạ Thảo (Cordyceps)',
          category: 'Bồi bổ Hô hấp & Phục hồi sức khỏe',
          benefits:
              'Hỗ trợ tăng sức đề kháng, giảm mệt mỏi cho người mới ốm dậy hoặc người lớn tuổi suy nhược.',
          dosageGuide: 'Dùng buổi sáng hoặc trưa sau ăn theo liều ghi trên nhãn sản phẩm.',
          usageStatus: SupplementUsageStatus.reference,
          cautionNote:
              'Người mắc bệnh tự miễn hoặc chuẩn bị phẫu thuật nên hỏi ý kiến bác sĩ điều trị.',
          createdAt: DateTime(2026, 1, 3),
        ),
        DietarySupplement(
          id: 'kb_sup_magnesium',
          productName: 'Magnesium B6 (Magie + Vitamin B6)',
          category: 'Thần kinh, Giấc ngủ & Giảm chuột rút',
          benefits:
              'Giúp thư giãn cơ bắp, giảm chuột rút bắp chân về đêm và cải thiện chất lượng giấc ngủ.',
          dosageGuide: 'Uống 1 viên vào buổi tối sau bữa ăn.',
          usageStatus: SupplementUsageStatus.reference,
          cautionNote:
              'Người suy thận nặng cần hỏi ý kiến bác sĩ chuyên khoa Thận trước khi bổ sung Magie.',
          createdAt: DateTime(2026, 1, 4),
        ),
        DietarySupplement(
          id: 'kb_sup_lutein',
          productName: 'Lutein & Zeaxanthin + Vitamin A',
          category: 'Bảo vệ Thị lực & Điểm vàng',
          benefits:
              'Lọc ánh sáng xanh, hỗ trợ giảm khô mắt, mờ mắt và phòng thoái hóa điểm vàng tuổi già.',
          dosageGuide: 'Uống 1 viên/ngày ngay sau bữa ăn trưa.',
          usageStatus: SupplementUsageStatus.reference,
          cautionNote: 'Không tự ý dùng gộp nhiều viên tổng hợp chứa Vitamin A liều cao.',
          createdAt: DateTime(2026, 1, 5),
        ),
        DietarySupplement(
          id: 'kb_sup_birdnest',
          productName: 'Yến Sào Chưng Không Đường / Ít Đường',
          category: 'Phục hồi Thể trạng',
          benefits:
              'Cung cấp axit amin dễ tiêu hóa giúp người lớn tuổi ăn ngon miệng và nhanh hồi phục sau ốm.',
          dosageGuide: 'Dùng 1 hũ (70ml) cách ngày, tốt nhất vào buổi sáng hoặc tối trước ngủ 1 giờ.',
          usageStatus: SupplementUsageStatus.reference,
          cautionNote:
              'Người bệnh tiểu đường cần chọn loại 100% không đường hoặc dùng đường ăn kiêng.',
          createdAt: DateTime(2026, 1, 6),
        ),
      ];

  /// Tìm kiếm tức thì trong thư viện Y khoa cục bộ (hỗ trợ tiếng Việt không dấu & từ khóa bệnh).
  NutritionLookupResult searchLocalCatalog(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const NutritionLookupResult();
    }

    final matchedGuidelines = clinicalKnowledgeGuidelines
        .where(
          (g) => VietnameseSearchHelper.matchesQuery(
            trimmed,
            [g.foodName, g.healthTag, g.recommendedAmount, g.benefitOrRisk],
          ),
        )
        .toList();

    final matchedSupplements = clinicalKnowledgeSupplements
        .where(
          (s) => VietnameseSearchHelper.matchesQuery(
            trimmed,
            [s.productName, s.category, s.benefits, s.dosageGuide, s.cautionNote],
          ),
        )
        .toList();

    return NutritionLookupResult(
      guidelines: matchedGuidelines,
      supplements: matchedSupplements,
      isFromLiveNetwork: false,
    );
  }

  /// Tra cứu trực tuyến món ăn / bệnh lý / thực phẩm chức năng qua Gemini AI, Web Y Khoa (DuckDuckGo) hoặc Wikipedia Tiếng Việt.
  Future<NutritionLookupResult> searchOnline(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const NutritionLookupResult();

    // 1. Thử tra cứu thông minh qua Gemini API nếu người dùng đã nhập khóa API
    final geminiKey = await _resolveGeminiKey();
    if (geminiKey.isNotEmpty && (_customRequester != null || !_isTestEnv)) {
      try {
        final aiRes = await _queryGeminiNutrition(trimmed, geminiKey);
        if (!aiRes.isEmpty) return aiRes;
      } catch (e) {
        debugPrint('[NutritionLookupService] Gemini lookup fallback: $e');
      }
    }

    // 2. Tra cứu Web Y Khoa trực tuyến (hỗ trợ cả câu hỏi tự nhiên tiếng Việt không cần API key)
    if (_customRequester != null || !_isTestEnv) {
      try {
        final webRes = await _queryWebMedicalSearch(trimmed);
        if (!webRes.isEmpty) return webRes;
      } catch (e) {
        debugPrint('[NutritionLookupService] web medical lookup error: $e');
      }
    }

    // 3. Fallback Wikipedia Tiếng Việt REST API cho danh từ/thuật ngữ đơn
    if (_customRequester != null || !_isTestEnv) {
      try {
        final wikiRes = await _queryVietnameseWikipedia(trimmed);
        if (!wikiRes.isEmpty) return wikiRes;
      } catch (e) {
        debugPrint('[NutritionLookupService] Wikipedia lookup error: $e');
      }
    }

    return searchLocalCatalog(trimmed);
  }

  Future<NutritionLookupResult> _queryWebMedicalSearch(String query) async {
    final requester = _customRequester ?? _defaultGet;
    final uri = Uri.https('lite.duckduckgo.com', '/lite/', {'q': query});
    final html = await requester(uri);
    return parseWebSearchHtml(html, query: query);
  }

  /// Trích xuất kết quả tra cứu y khoa thực tế từ trang HTML tìm kiếm nhẹ (lọc bỏ quảng cáo).
  static NutritionLookupResult parseWebSearchHtml(
    String html, {
    String query = '',
    int maxItems = 5,
  }) {
    final rowMatches = RegExp(
      r'''<a[^>]*href=["']([^"']+)["'][^>]*class=["']result-link["'][^>]*>(.*?)</a>.*?<td[^>]*class=["']result-snippet["'][^>]*>(.*?)</td>''',
      dotAll: true,
      caseSensitive: false,
    ).allMatches(html);

    if (rowMatches.isEmpty) {
      return const NutritionLookupResult();
    }

    final guidelines = <NutritionGuideline>[];
    final supplements = <DietarySupplement>[];
    final sourceUrls = <String, String>{};
    final seenUrls = <String>{};
    final now = DateTime.now();
    final normQuery = VietnameseSearchHelper.normalize(query);
    final isSupplementQuery = normQuery.contains('thuoc') ||
        normQuery.contains('vien') ||
        normQuery.contains('thuc pham chuc nang') ||
        normQuery.contains('bo nao') ||
        normQuery.contains('vitamin') ||
        normQuery.contains('omega') ||
        normQuery.contains('canxi') ||
        normQuery.contains('ginkgo') ||
        normQuery.contains('collagen') ||
        normQuery.contains('glucosamine');

    for (final m in rowMatches) {
      final rawHref = _unescapeHtml(m.group(1) ?? '');
      if (rawHref.contains('y.js') ||
          rawHref.contains('aclick') ||
          rawHref.contains('duckduckgo-help-pages')) {
        continue;
      }

      final cleanUrl = _unwrapDuckDuckGoUrl(rawHref);
      if (cleanUrl.isEmpty ||
          !cleanUrl.startsWith('http') ||
          seenUrls.contains(cleanUrl)) {
        continue;
      }

      final title = _stripTagsAndClean(m.group(2) ?? '');
      final snippet = _stripTagsAndClean(m.group(3) ?? '');
      if (title.isEmpty || snippet.isEmpty) continue;

      seenUrls.add(cleanUrl);
      final domain = Uri.tryParse(cleanUrl)?.host.replaceFirst('www.', '') ?? 'Web Y khoa';
      final normSnip = VietnameseSearchHelper.normalize(snippet);
      final healthTag = _inferHealthTag(normQuery, normSnip);

      if (isSupplementQuery) {
        final id = 'web_sup_${supplements.length}_${now.millisecondsSinceEpoch}';
        supplements.add(
          DietarySupplement(
            id: id,
            productName: title,
            category: 'Nguồn $domain',
            benefits: snippet,
            dosageGuide: 'Xem hướng dẫn chi tiết từ bài viết nguồn ($domain)',
            usageStatus: SupplementUsageStatus.reference,
            cautionNote: 'Thông tin tham khảo từ $domain — hỏi ý kiến bác sĩ trước khi dùng.',
            createdAt: now,
          ),
        );
        sourceUrls[id] = cleanUrl;
      } else {
        final isAvoid = normSnip.contains('tuyet doi khong') ||
            normSnip.contains('nen kieng') ||
            normSnip.contains('han che an') ||
            normSnip.contains('khong nen an') ||
            normSnip.contains('purin rat cao');
        final id = 'web_nut_${guidelines.length}_${now.millisecondsSinceEpoch}';
        guidelines.add(
          NutritionGuideline(
            id: id,
            type: isAvoid
                ? NutritionRuleType.shouldAvoid
                : NutritionRuleType.shouldEat,
            healthTag: healthTag,
            foodName: title,
            recommendedAmount: 'Nguồn: $domain',
            benefitOrRisk: snippet,
            iconKey: isAvoid ? 'warn' : 'info',
            createdAt: now,
          ),
        );
        sourceUrls[id] = cleanUrl;
      }

      if (guidelines.length + supplements.length >= maxItems) break;
    }

    final hasAny = guidelines.isNotEmpty || supplements.isNotEmpty;
    return NutritionLookupResult(
      guidelines: guidelines,
      supplements: supplements,
      sourceUrls: sourceUrls,
      isFromLiveNetwork: hasAny,
      sourceNote: hasAny
          ? 'Kết quả tra cứu y khoa trực tuyến — bấm "Xem bài viết" để đọc chi tiết.'
          : null,
    );
  }

  static String _unwrapDuckDuckGoUrl(String href) {
    final normalized = href.startsWith('//') ? 'https:$href' : href;
    final parsed = Uri.tryParse(normalized);
    if (parsed != null && parsed.queryParameters.containsKey('uddg')) {
      return parsed.queryParameters['uddg'] ?? normalized;
    }
    return normalized;
  }

  static String _inferHealthTag(String normQuery, String normSnip) {
    final joined = '$normQuery $normSnip';
    if (joined.contains('tieu duong') || joined.contains('duong huyet') || joined.contains('dai thao duong')) {
      return 'Đường huyết';
    }
    if (joined.contains('gout') || joined.contains('gut') || joined.contains('xuong') || joined.contains('khop')) {
      return 'Xương khớp';
    }
    return 'Huyết áp & Tim mạch';
  }

  static String _stripTagsAndClean(String raw) {
    final noTags = raw.replaceAll(RegExp(r'<[^>]+>'), ' ');
    return _unescapeHtml(noTags).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _unescapeHtml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#x27;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&nbsp;', ' ');
  }

  Future<String> _resolveGeminiKey() async {
    try {
      final svc = assistantService ??
          (sl.isRegistered<MedicalAssistantService>()
              ? sl<MedicalAssistantService>()
              : null);
      if (svc == null) return '';
      return (await svc.getConfiguredApiKey()).trim();
    } catch (_) {
      return '';
    }
  }

  Future<NutritionLookupResult> _queryGeminiNutrition(
    String query,
    String apiKey,
  ) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
    );
    final payload = jsonEncode({
      'system_instruction': {
        'parts': [
          {
            'text':
                'Bạn là chuyên gia dinh dưỡng y khoa Việt Nam. Khi người dùng hỏi về một thực phẩm, món ăn, bệnh lý hoặc thực phẩm chức năng, hãy trả về DUY NHẤT một JSON hợp lệ (không markdown) theo mẫu:\n'
                '{"guidelines":[{"type":"should_eat"|"should_avoid","healthTag":"Huyết áp & Tim mạch"|"Xương khớp"|"Đường huyết","foodName":"...","recommendedAmount":"...","benefitOrRisk":"..."}],"supplements":[{"productName":"...","category":"...","benefits":"...","dosageGuide":"...","cautionNote":"..."}]}\n'
                'Trả về tối đa 2 mục ngắn gọn, dễ hiểu cho người lớn tuổi 45-75 tuổi.',
          },
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': 'Tra cứu dinh dưỡng / thực phẩm chức năng cho từ khóa: "$query"'},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.2,
        'maxOutputTokens': 1024,
      },
    });

    final requester = _customRequester ?? _defaultPost;
    final body = await requester(
      uri,
      headers: {
        HttpHeaders.contentTypeHeader: 'application/json; charset=utf-8',
        'x-goog-api-key': apiKey,
      },
      body: payload,
    );

    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final text = (((decoded['candidates'] as List?)?.first
                as Map<String, dynamic>?)?['content']?['parts'] as List?)
            ?.first?['text']
        ?.toString();
    if (text == null || text.trim().isEmpty) {
      return const NutritionLookupResult();
    }
    return parseGeminiJson(text);
  }

  Future<NutritionLookupResult> _queryVietnameseWikipedia(String query) async {
    final requester = _customRequester ?? _defaultGet;
    final searchUri = Uri.https('vi.wikipedia.org', '/w/api.php', {
      'action': 'opensearch',
      'search': query,
      'limit': '3',
      'namespace': '0',
      'format': 'json',
    });
    final searchBody = await requester(searchUri);
    final decoded = jsonDecode(searchBody);
    if (decoded is! List || decoded.length < 2) {
      return const NutritionLookupResult();
    }
    final titles = decoded[1];
    if (titles is! List || titles.isEmpty) {
      return const NutritionLookupResult();
    }

    final guidelines = <NutritionGuideline>[];
    final now = DateTime.now();

    for (final rawTitle in titles.take(2)) {
      final pageTitle = rawTitle.toString().trim();
      if (pageTitle.isEmpty) continue;
      final summaryUri = Uri.https(
        'vi.wikipedia.org',
        '/api/rest_v1/page/summary/${Uri.encodeComponent(pageTitle.replaceAll(' ', '_'))}',
      );
      try {
        final summaryRaw = await requester(summaryUri);
        final summaryMap = jsonDecode(summaryRaw) as Map<String, dynamic>;
        final extract = (summaryMap['extract'] as String?)?.trim() ?? '';
        final displayTitle =
            (summaryMap['title'] as String?)?.trim() ?? pageTitle;
        if (extract.isEmpty) continue;

        final shortExtract = extract.length > 260
            ? '${extract.substring(0, 257).trim()}...'
            : extract;
        guidelines.add(
          NutritionGuideline(
            id: 'wiki_${VietnameseSearchHelper.normalize(displayTitle).replaceAll(' ', '_')}',
            type: NutritionRuleType.shouldEat,
            healthTag: 'Huyết áp & Tim mạch',
            foodName: displayTitle,
            recommendedAmount: 'Tham khảo bách khoa dinh dưỡng / hỏi bác sĩ',
            benefitOrRisk: shortExtract,
            iconKey: 'info',
            createdAt: now,
          ),
        );
      } catch (_) {}
    }

    return NutritionLookupResult(
      guidelines: guidelines,
      isFromLiveNetwork: guidelines.isNotEmpty,
      sourceNote: guidelines.isNotEmpty
          ? 'Thông tin tổng hợp từ Wikipedia Tiếng Việt (tham khảo).'
          : null,
    );
  }

  static NutritionLookupResult parseGeminiJson(String rawText) {
    final cleaned = rawText
        .replaceAll(RegExp(r'```json\s*', caseSensitive: false), '')
        .replaceAll('```', '')
        .trim();
    final startIdx = cleaned.indexOf('{');
    final endIdx = cleaned.lastIndexOf('}');
    if (startIdx == -1 || endIdx <= startIdx) {
      return const NutritionLookupResult();
    }

    try {
      final map =
          jsonDecode(cleaned.substring(startIdx, endIdx + 1)) as Map<String, dynamic>;
      final now = DateTime.now();

      final guidelines = <NutritionGuideline>[];
      final rawG = map['guidelines'];
      if (rawG is List) {
        for (int i = 0; i < rawG.length; i++) {
          final item = rawG[i];
          if (item is! Map<String, dynamic>) continue;
          final food = (item['foodName'] as String?)?.trim() ?? '';
          if (food.isEmpty) continue;
          final typeStr = (item['type'] as String?) ?? 'should_eat';
          guidelines.add(
            NutritionGuideline(
              id: 'ai_nut_${now.millisecondsSinceEpoch}_$i',
              type: typeStr == 'should_avoid'
                  ? NutritionRuleType.shouldAvoid
                  : NutritionRuleType.shouldEat,
              healthTag:
                  (item['healthTag'] as String?)?.trim() ?? 'Huyết áp & Tim mạch',
              foodName: food,
              recommendedAmount:
                  (item['recommendedAmount'] as String?)?.trim() ?? 'Vừa phải',
              benefitOrRisk: (item['benefitOrRisk'] as String?)?.trim() ?? '',
              createdAt: now,
            ),
          );
        }
      }

      final supplements = <DietarySupplement>[];
      final rawS = map['supplements'];
      if (rawS is List) {
        for (int i = 0; i < rawS.length; i++) {
          final item = rawS[i];
          if (item is! Map<String, dynamic>) continue;
          final name = (item['productName'] as String?)?.trim() ?? '';
          if (name.isEmpty) continue;
          supplements.add(
            DietarySupplement(
              id: 'ai_sup_${now.millisecondsSinceEpoch}_$i',
              productName: name,
              category:
                  (item['category'] as String?)?.trim() ?? 'Thực phẩm bổ sung',
              benefits: (item['benefits'] as String?)?.trim() ?? '',
              dosageGuide: (item['dosageGuide'] as String?)?.trim() ??
                  'Dùng theo hướng dẫn nhà sản xuất hoặc bác sĩ.',
              usageStatus: SupplementUsageStatus.reference,
              cautionNote: (item['cautionNote'] as String?)?.trim(),
              createdAt: now,
            ),
          );
        }
      }

      return NutritionLookupResult(
        guidelines: guidelines,
        supplements: supplements,
        isFromLiveNetwork: guidelines.isNotEmpty || supplements.isNotEmpty,
        sourceNote: 'Tra cứu tổng hợp bởi Trợ lý AI Dinh dưỡng.',
      );
    } catch (_) {
      return const NutritionLookupResult();
    }
  }

  static Future<String> _defaultGet(
    Uri uri, {
    Map<String, String>? headers,
    String? body,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'SoTayYTe/1.0 (https://sotayyte.vn)',
      );
      headers?.forEach(request.headers.set);
      final response = await request.close().timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      return await response.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }

  static Future<String> _defaultPost(
    Uri uri, {
    Map<String, String>? headers,
    String? body,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.postUrl(uri);
      headers?.forEach(request.headers.set);
      if (body != null) request.add(utf8.encode(body));
      final response = await request.close().timeout(const Duration(seconds: 18));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      return await response.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }
}
