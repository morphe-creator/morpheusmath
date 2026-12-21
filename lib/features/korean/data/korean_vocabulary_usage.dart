import 'package:flutter/services.dart';

/// UTF-8 tab-separated override file. Original lessons remain the source of
/// IDs, definitions, progression and grading.
class KoreanVocabularyUsage {
  KoreanVocabularyUsage._(this.nonfiction, this.senses);
  static const asset = 'assets/words/korean_vocabulary_usage.txt';

  final Map<String, String> nonfiction;
  final Map<(String, int), String> senses;

  static Future<KoreanVocabularyUsage>? _cached;
  static KoreanVocabularyUsage? _current;
  static KoreanVocabularyUsage? get current => _current;
  static Future<KoreanVocabularyUsage> load() =>
      _cached ??= _load().then((loaded) => _current = loaded);

  static Future<KoreanVocabularyUsage> _load() async {
    try {
      return parse(await rootBundle.loadString(asset));
    } catch (_) {
      // Do not block opening existing lessons on a missing/malformed override.
      return KoreanVocabularyUsage._(const {}, const {});
    }
  }

  static KoreanVocabularyUsage parse(String source) {
    final nonfiction = <String, String>{};
    final senses = <(String, int), String>{};
    final lines = source.replaceFirst('\uFEFF', '').split(RegExp(r'\r?\n'));
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final parts = line.split('\t').map((part) => part.trim()).toList();
      Never invalid() => throw FormatException('예문 TXT ${i + 1}행 형식 오류');
      if (parts.length != 4 || parts.any((part) => part.isEmpty)) invalid();
      final key = parts[1];
      final index = int.tryParse(parts[2]);
      final sentence = parts[3];
      if (index == null || visible(sentence) == null) invalid();
      switch (parts.first) {
        case 'n':
          if (index != 0 ||
              !RegExp(r'^[a-z]+(?:-[a-z]+)+$').hasMatch(key) ||
              nonfiction.containsKey(key))
            invalid();
          nonfiction[key] = sentence;
        case 't':
          if (index < 1 ||
              !RegExp(r'^[^|]+\|[0-9]+$').hasMatch(key) ||
              senses.containsKey((key, index)))
            invalid();
          senses[(key, index)] = sentence;
        default:
          invalid();
      }
    }
    return KoreanVocabularyUsage._(
      Map.unmodifiable(nonfiction),
      Map.unmodifiable(senses),
    );
  }

  /// Hide known generated definition-only phrases, without altering stored
  /// glossary definitions or rewriting authored sentences.
  static String? visible(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty ||
        text.startsWith('이 글에서는 ‘') ||
        text.endsWith('글에서 뜻을 확인하는 낱말이다.') ||
        text.startsWith('책이나 대화에서 ‘') ||
        (text.startsWith('문장에서 ‘') && text.endsWith('뜻으로 쓰였어.')) ||
        text.endsWith('상황을 설명할 때 사용하는 말이야.') ||
        text.endsWith('모습이나 상태를 나타내는 말이야.') ||
        RegExp(r'^‘[^’]+’[은는] ‘[^’]+’[이라는]*\s*뜻이다\.$').hasMatch(text)) {
      return null;
    }
    return text;
  }
}
