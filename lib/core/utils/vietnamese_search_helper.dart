/// Tiện ích chuẩn hóa tiếng Việt có dấu / không dấu phục vụ tìm kiếm tức thì.
class VietnameseSearchHelper {
  VietnameseSearchHelper._();

  static const Map<String, String> _diacriticMap = {
    'à': 'a', 'á': 'a', 'ạ': 'a', 'ả': 'a', 'ã': 'a',
    'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ậ': 'a', 'ẩ': 'a', 'ẫ': 'a',
    'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ặ': 'a', 'ẳ': 'a', 'ẵ': 'a',
    'è': 'e', 'é': 'e', 'ẹ': 'e', 'ẻ': 'e', 'ẽ': 'e',
    'ê': 'e', 'ề': 'e', 'ế': 'e', 'ệ': 'e', 'ể': 'e', 'ễ': 'e',
    'ì': 'i', 'í': 'i', 'ị': 'i', 'ỉ': 'i', 'ĩ': 'i',
    'ò': 'o', 'ó': 'o', 'ọ': 'o', 'ỏ': 'o', 'õ': 'o',
    'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ộ': 'o', 'ổ': 'o', 'ỗ': 'o',
    'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ợ': 'o', 'ở': 'o', 'ỡ': 'o',
    'ù': 'u', 'ú': 'u', 'ụ': 'u', 'ủ': 'u', 'ũ': 'u',
    'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ự': 'u', 'ử': 'u', 'ữ': 'u',
    'ỳ': 'y', 'ý': 'y', 'ỵ': 'y', 'ỷ': 'y', 'ỹ': 'y',
    'đ': 'd',
  };

  /// Chuyển chuỗi về chữ thường không dấu, gom khoảng trắng thừa.
  static String normalize(String input) {
    final lower = input.trim().toLowerCase();
    if (lower.isEmpty) return '';
    final buffer = StringBuffer();
    for (int i = 0; i < lower.length; i++) {
      final ch = lower[i];
      buffer.write(_diacriticMap[ch] ?? ch);
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Trả về `true` nếu mọi từ khóa trong [query] đều xuất hiện trong [fields].
  static bool matchesQuery(String query, List<String?> fields) {
    final normalizedQuery = normalize(query);
    if (normalizedQuery.isEmpty) return true;
    final normalizedHaystack = normalize(
      fields.whereType<String>().where((s) => s.isNotEmpty).join(' '),
    );
    if (normalizedHaystack.isEmpty) return false;
    final tokens = normalizedQuery.split(' ').where((t) => t.isNotEmpty);
    for (final token in tokens) {
      if (!normalizedHaystack.contains(token)) {
        return false;
      }
    }
    return true;
  }
}
