import 'dart:convert';

/// AI가 JSON 앞뒤에 설명·마크다운을 붙여도 생산소가 결과를 회수할 수 있게 한다.
class EnglishAiJsonUtils {
  EnglishAiJsonUtils._();

  static dynamic decode(String raw) {
    final text = raw
        .replaceFirst(RegExp(r'^\s*```(?:json)?\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*```\s*$', caseSensitive: false), '')
        .trim();
    try {
      return jsonDecode(text);
    } catch (_) {}

    for (var start = 0; start < text.length; start++) {
      final first = text[start];
      if (first != '{' && first != '[') continue;
      final end = _balancedEnd(text, start);
      if (end < 0) continue;
      try {
        return jsonDecode(text.substring(start, end + 1));
      } catch (_) {}
    }
    return null;
  }

  static Map<String, dynamic>? object(String raw) {
    final value = decode(raw);
    if (value is! Map) return null;
    return Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> mapList(dynamic value) {
    if (value is! List) return [];
    return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  static int _balancedEnd(String text, int start) {
    final stack = <String>[];
    var quoted = false;
    var escaped = false;
    for (var i = start; i < text.length; i++) {
      final c = text[i];
      if (quoted) {
        if (escaped) {
          escaped = false;
        } else if (c == '\\') {
          escaped = true;
        } else if (c == '"') {
          quoted = false;
        }
        continue;
      }
      if (c == '"') {
        quoted = true;
      } else if (c == '{' || c == '[') {
        stack.add(c);
      } else if (c == '}' || c == ']') {
        if (stack.isEmpty) return -1;
        final open = stack.removeLast();
        if ((open == '{' && c != '}') || (open == '[' && c != ']')) return -1;
        if (stack.isEmpty) return i;
      }
    }
    return -1;
  }
}
