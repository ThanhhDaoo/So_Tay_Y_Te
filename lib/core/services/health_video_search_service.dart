import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../domain/entities/health_video.dart';
import '../../presentation/features/health_videos/view/video_player_detail_screen.dart';
import '../utils/vietnamese_search_helper.dart';

typedef HtmlFetchCallback = Future<String> Function(Uri uri);

class HealthVideoSearchResponse {
  final List<HealthVideo> videos;
  final bool isFromLiveNetwork;
  final String? note;

  const HealthVideoSearchResponse({
    required this.videos,
    required this.isFromLiveNetwork,
    this.note,
  });
}

/// Dịch vụ tìm kiếm Video Y Khoa / Dưỡng sinh trực tiếp từ YouTube (không cần API key)
/// và hỗ trợ dán link YouTube bất kỳ từ bác sĩ, có fallback ngoại tuyến.
class HealthVideoSearchService {
  final HtmlFetchCallback? _customFetcher;

  HealthVideoSearchService({HtmlFetchCallback? fetcher})
      : _customFetcher = fetcher;

  static bool get _isTestEnv =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  static String youTubeThumbnailUrl(String videoId) =>
      'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';

  /// Kho bài tập dưỡng sinh & phục hồi chức năng tuyển chọn (dùng khi ngoại tuyến / lọc nhanh).
  static List<HealthVideo> get curatedFallbackVideos => [
        HealthVideo(
          id: 'yt_kpSkoXRrZnE',
          title: 'Bài tập Thở Chậm 4-7-8 giúp ổn định Huyết áp & Nhịp tim tại nhà',
          category: 'Tim mạch & Huyết áp',
          durationLabel: '10 phút',
          thumbnailUrl: youTubeThumbnailUrl('kpSkoXRrZnE'),
          videoUrl: 'https://www.youtube.com/watch?v=kpSkoXRrZnE',
          instructorName: 'Kênh Hướng dẫn Phục hồi chức năng',
          description:
              'Bài tập hít thở bằng cơ hoành nhẹ nhàng dành riêng cho người trung niên & cao tuổi, giúp thư giãn thành mạch và ổn định huyết áp.',
          keySteps: const [
            'Ngồi thẳng lưng thoải mái trên ghế có tựa, thả lỏng hai vai.',
            'Hít vào êm bằng mũi 4 giây, bụng phình nhẹ.',
            'Giữ hơi nhẹ 4–7 giây rồi thở ra chậm 6–8 giây.',
          ],
          createdAt: DateTime(2026, 1, 1),
        ),
        HealthVideo(
          id: 'yt__RvyXqO6MNU',
          title: '5 Động tác vận động Khớp Gối nhẹ nhàng giảm đau mỏi buổi sáng',
          category: 'Xương khớp',
          durationLabel: '14 phút',
          thumbnailUrl: youTubeThumbnailUrl('_RvyXqO6MNU'),
          videoUrl: 'https://www.youtube.com/watch?v=_RvyXqO6MNU',
          instructorName: 'Vật lý trị liệu Xương khớp',
          description:
              'Giúp tiết dịch khớp tự nhiên, giảm cứng khớp gối sau khi thức dậy mà không gây áp lực lên sụn khớp.',
          keySteps: const [
            'Ngồi vững trên ghế hoặc mép giường, hai chân chạm sàn.',
            'Duỗi thẳng từng chân song song mặt sàn 5 giây rồi hạ xuống.',
            'Xoa ấm hai lòng bàn tay, massage nhẹ quanh vùng gối.',
          ],
          createdAt: DateTime(2026, 1, 2),
        ),
        HealthVideo(
          id: 'yt_X3-gKPNyrTA',
          title: 'Thể dục Dưỡng sinh Cổ Vai Gáy phòng ngừa tê bì tay & hoa mắt',
          category: 'Dưỡng sinh & Hơi thở',
          durationLabel: '12 phút',
          thumbnailUrl: youTubeThumbnailUrl('X3-gKPNyrTA'),
          videoUrl: 'https://www.youtube.com/watch?v=X3-gKPNyrTA',
          instructorName: 'Dưỡng sinh & Y học cổ truyền',
          description:
              'Xoay mở khớp vai và kéo giãn vùng cổ chậm rãi giúp tăng tuần hoàn máu lên não và giảm đau mỏi vai gáy.',
          keySteps: const [
            'Xoay tròn hai khớp vai ra sau thật chậm 10 vòng.',
            'Nghiêng đầu nhẹ sang mỗi bên 10 giây, không xoay giật cổ.',
            'Đan hai tay vươn nhẹ qua đầu, mở lồng ngực hít thở đều.',
          ],
          createdAt: DateTime(2026, 1, 3),
        ),
        HealthVideo(
          id: 'yt_1ZYbU82GVz4',
          title: 'Thư giãn gân cơ & Nhạc thiền buổi tối giúp ngủ sâu tới sáng',
          category: 'Giấc ngủ',
          durationLabel: '15 phút',
          thumbnailUrl: youTubeThumbnailUrl('1ZYbU82GVz4'),
          videoUrl: 'https://www.youtube.com/watch?v=1ZYbU82GVz4',
          instructorName: 'Chăm sóc Giấc ngủ & Thần kinh',
          description:
              'Thực hiện trước khi đi ngủ 20 phút kết hợp ngâm chân nước ấm giúp an thần, dễ vào giấc ngủ.',
          keySteps: const [
            'Ngâm chân nước ấm khoảng 40°C trong 10 phút rồi lau khô.',
            'Nằm ngửa thoải mái, co duỗi nhẹ cổ chân 15 nhịp.',
            'Đặt tay lên bụng, thở êm đều và thả lỏng cơ mặt.',
          ],
          createdAt: DateTime(2026, 1, 4),
        ),
      ];

  /// Tìm video thực tế trên YouTube theo [query] (hoặc phân giải trực tiếp link YouTube).
  Future<HealthVideoSearchResponse> searchVideos(
    String query, {
    String? categoryHint,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return const HealthVideoSearchResponse(
        videos: [],
        isFromLiveNetwork: false,
      );
    }

    // 1. Nếu người dùng dán trực tiếp URL YouTube -> phân giải ngay video đó
    final directId = VideoPlayerDetailScreen.extractYouTubeId(trimmed);
    if (directId != null && directId.isNotEmpty) {
      final resolved = await _resolveDirectYouTubeUrl(
        directId,
        trimmed,
        categoryHint: categoryHint,
      );
      return HealthVideoSearchResponse(
        videos: [resolved],
        isFromLiveNetwork: true,
        note: 'Đã nhận diện liên kết YouTube bạn nhập.',
      );
    }

    // 2. Truy vấn tìm kiếm YouTube trực tuyến
    if (_customFetcher != null || !_isTestEnv) {
      try {
        final searchPhrase = _buildSearchPhrase(trimmed, categoryHint);
        final uri = Uri.https('www.youtube.com', '/results', {
          'search_query': searchPhrase,
        });
        final html = await (_customFetcher ?? _defaultFetch)(uri);
        final parsed = parseYouTubeSearchHtml(
          html,
          defaultCategory: (categoryHint != null && categoryHint != 'Tất cả')
              ? categoryHint
              : 'Tìm kiếm YouTube',
        );
        if (parsed.isNotEmpty) {
          return HealthVideoSearchResponse(
            videos: parsed,
            isFromLiveNetwork: true,
          );
        }
      } catch (e) {
        debugPrint('[HealthVideoSearchService] live search error: $e');
      }
    }

    // 3. Fallback lọc trong thư viện dự phòng nếu mất mạng / môi trường test
    final fallback = curatedFallbackVideos
        .where(
          (v) => VietnameseSearchHelper.matchesQuery(
            trimmed,
            [v.title, v.category, v.instructorName, v.description],
          ),
        )
        .toList();
    return HealthVideoSearchResponse(
      videos: fallback,
      isFromLiveNetwork: false,
      note: 'Đang hiển thị kết quả khớp từ thư viện ngoại tuyến.',
    );
  }

  String _buildSearchPhrase(String query, String? categoryHint) {
    final norm = VietnameseSearchHelper.normalize(query);
    if (norm.contains('bai tap') ||
        norm.contains('duong sinh') ||
        norm.contains('yoga') ||
        norm.contains('bac si') ||
        norm.contains('huong dan')) {
      return query;
    }
    if (categoryHint != null && categoryHint != 'Tất cả') {
      return '$query $categoryHint bài tập sức khỏe';
    }
    return '$query bài tập sức khỏe hướng dẫn';
  }

  Future<HealthVideo> _resolveDirectYouTubeUrl(
    String videoId,
    String rawUrl, {
    String? categoryHint,
  }) async {
    String title = 'Video hướng dẫn sức khỏe (YouTube)';
    String author = 'Kênh YouTube Sức khỏe';
    if (_customFetcher != null || !_isTestEnv) {
      try {
        final oembedUri = Uri.https('www.youtube.com', '/oembed', {
          'url': 'https://www.youtube.com/watch?v=$videoId',
          'format': 'json',
        });
        final jsonRaw = await (_customFetcher ?? _defaultFetch)(oembedUri);
        final data = jsonDecode(jsonRaw);
        if (data is Map<String, dynamic>) {
          final t = (data['title'] as String?)?.trim();
          final a = (data['author_name'] as String?)?.trim();
          if (t != null && t.isNotEmpty) title = t;
          if (a != null && a.isNotEmpty) author = a;
        }
      } catch (_) {}
    }
    final cat = (categoryHint != null && categoryHint != 'Tất cả')
        ? categoryHint
        : 'Dưỡng sinh & Hơi thở';
    return HealthVideo(
      id: 'yt_$videoId',
      title: title,
      category: cat,
      durationLabel: 'Video YouTube',
      thumbnailUrl: youTubeThumbnailUrl(videoId),
      videoUrl: rawUrl.startsWith('http')
          ? rawUrl
          : 'https://www.youtube.com/watch?v=$videoId',
      instructorName: author,
      description:
          'Video được thêm trực tiếp từ liên kết YouTube để theo dõi và lưu trong sổ.',
      keySteps: const [
        'Bấm Phát để xem toàn bộ hướng dẫn thực tế.',
        'Bấm Lưu vào sổ nếu muốn mở nhanh lại các lần sau.',
      ],
      createdAt: DateTime.now(),
    );
  }

  static Future<String> _defaultFetch(Uri uri) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36',
      );
      request.headers.set(HttpHeaders.acceptLanguageHeader, 'vi-VN,vi;q=0.9,en;q=0.8');
      final response = await request.close().timeout(const Duration(seconds: 10));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('HTTP ${response.statusCode}', uri: uri);
      }
      return await response.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }

  /// Trích xuất danh sách `HealthVideo` từ biến `ytInitialData` trong HTML tìm kiếm YouTube.
  static List<HealthVideo> parseYouTubeSearchHtml(
    String html, {
    String defaultCategory = 'Tìm kiếm YouTube',
    int maxItems = 12,
  }) {
    final match = RegExp(
      r'var\s+ytInitialData\s*=\s*(\{.*?\});\s*</script>',
      dotAll: true,
    ).firstMatch(html);
    if (match == null) return const [];

    try {
      final decoded = jsonDecode(match.group(1)!);
      if (decoded is! Map<String, dynamic>) return const [];

      final sectionContents = (((decoded['contents']
                      as Map<String, dynamic>?)?['twoColumnSearchResultsRenderer']
                  as Map<String, dynamic>?)?['primaryContents']
              as Map<String, dynamic>?)?['sectionListRenderer']?['contents'];
      if (sectionContents is! List) return const [];

      final results = <HealthVideo>[];
      final seenIds = <String>{};

      for (final section in sectionContents) {
        if (section is! Map<String, dynamic>) continue;
        final items = section['itemSectionRenderer']?['contents'];
        if (items is! List) continue;

        for (final entry in items) {
          if (entry is! Map<String, dynamic>) continue;
          final vr = entry['videoRenderer'];
          if (vr is! Map<String, dynamic>) continue;

          final videoId = (vr['videoId'] as String?)?.trim() ?? '';
          if (videoId.isEmpty || seenIds.contains(videoId)) continue;

          final runs = vr['title']?['runs'];
          String title = '';
          if (runs is List && runs.isNotEmpty) {
            title = runs
                .whereType<Map<String, dynamic>>()
                .map((r) => (r['text'] as String?) ?? '')
                .join()
                .trim();
          }
          if (title.isEmpty) continue;

          final lengthText =
              (vr['lengthText']?['simpleText'] as String?)?.trim();
          // Bỏ qua Livestream vô tận nếu muốn giữ thời lượng rõ ràng, hoặc gán 'Trực tuyến'
          final durationLabel =
              (lengthText != null && lengthText.isNotEmpty)
                  ? lengthText
                  : 'Video';

          String channel = 'Kênh YouTube';
          final ownerRuns = vr['ownerText']?['runs'];
          if (ownerRuns is List && ownerRuns.isNotEmpty) {
            final firstOwner = ownerRuns.first;
            if (firstOwner is Map<String, dynamic>) {
              final text = (firstOwner['text'] as String?)?.trim();
              if (text != null && text.isNotEmpty) channel = text;
            }
          }

          String snippet =
              'Video hướng dẫn thực tế tìm thấy trên YouTube. Bấm để xem chi tiết hoặc lưu vào Sổ bài tập.';
          final descRuns = vr['detailedMetadataSnippets'];
          if (descRuns is List && descRuns.isNotEmpty) {
            final snipRuns =
                (descRuns.first as Map<String, dynamic>?)?['snippetText']
                    ?['runs'];
            if (snipRuns is List) {
              final joined = snipRuns
                  .whereType<Map<String, dynamic>>()
                  .map((r) => (r['text'] as String?) ?? '')
                  .join()
                  .trim();
              if (joined.isNotEmpty) snippet = joined;
            }
          }

          seenIds.add(videoId);
          results.add(
            HealthVideo(
              id: 'yt_$videoId',
              title: title,
              category: defaultCategory,
              durationLabel: durationLabel,
              thumbnailUrl: youTubeThumbnailUrl(videoId),
              videoUrl: 'https://www.youtube.com/watch?v=$videoId',
              instructorName: channel,
              description: snippet,
              keySteps: const [
                'Khởi động nhẹ khớp cổ tay, vai và gối trong 1–2 phút trước khi tập.',
                'Thực hiện chậm rãi theo nhịp hướng dẫn, dừng ngay nếu thấy chóng mặt hoặc đau nhói.',
                'Bấm biểu tượng Lưu bên cạnh để giữ bài tập này trong Sổ Video cá nhân.',
              ],
              createdAt: DateTime.now(),
            ),
          );
          if (results.length >= maxItems) break;
        }
        if (results.length >= maxItems) break;
      }
      return results;
    } catch (e) {
      debugPrint('[HealthVideoSearchService] parse error: $e');
      return const [];
    }
  }
}
