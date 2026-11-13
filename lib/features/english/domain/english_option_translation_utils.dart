/// 영문 선지(title/text) → 한국어 해석 매핑.
class EnglishOptionTranslationUtils {
  EnglishOptionTranslationUtils._();

  static String textKeyForItem(Map<String, String> item) =>
      item.containsKey('title') ? 'title' : 'text';

  static Map<String, String> translationMap(
    Iterable<Map<String, String>> items,
  ) {
    final map = <String, String>{};
    for (final item in items) {
      final key = (item[textKeyForItem(item)] ?? '').trim();
      final translation = (item['translation'] ?? '').trim();
      if (key.isNotEmpty && translation.isNotEmpty) {
        map[key] = translation;
      }
    }
    return map;
  }

  static List<String> forOptions(
    List<String> options,
    Iterable<Map<String, String>> pools,
  ) {
    final map = translationMap(pools);
    return [
      for (final option in options) map[option.trim()] ?? '',
    ];
  }
}