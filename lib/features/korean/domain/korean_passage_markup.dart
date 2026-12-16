import 'dart:convert';

import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 밑줄·형광펜 한 칸. [sentenceNumber]는 지문 문장 목록의 1부터 번호다.
class KoreanPassageMark {
  const KoreanPassageMark({
    required this.sentenceNumber,
    required this.kind,
  });

  final int sentenceNumber;
  final String kind;

  bool get isUnderline => kind == 'underline';
  bool get isHighlight => kind == 'highlight';

  Map<String, dynamic> toJson() => {
        'sentenceNumber': sentenceNumber,
        'kind': kind,
      };

  static KoreanPassageMark? fromJson(Map<String, dynamic> json) {
    final number = (json['sentenceNumber'] as num?)?.toInt();
    final kind = (json['kind'] ?? '').toString();
    if (number == null || number < 1) return null;
    if (kind != 'underline' && kind != 'highlight') return null;
    return KoreanPassageMark(sentenceNumber: number, kind: kind);
  }
}

class KoreanPassageSentence {
  const KoreanPassageSentence({
    required this.number,
    required this.text,
    required this.paragraphIndex,
  });

  final int number;
  final String text;
  final int paragraphIndex;
}

class KoreanPassageParagraph {
  const KoreanPassageParagraph({
    required this.index,
    required this.label,
    required this.sentences,
  });

  final int index;
  final String label;
  final List<KoreanPassageSentence> sentences;

  String get text => sentences.map((s) => s.text).join(' ');
}

/// 지문을 문단·문장으로 나누고, 문장 번호는 출제 프롬프트의 문장 목록과 맞춘다.
class KoreanPassageDocument {
  const KoreanPassageDocument({
    required this.sourceText,
    required this.paragraphs,
    required this.sentences,
  });

  final String sourceText;
  final List<KoreanPassageParagraph> paragraphs;
  final List<KoreanPassageSentence> sentences;

  KoreanPassageSentence? sentenceByNumber(int number) {
    for (final sentence in sentences) {
      if (sentence.number == number) return sentence;
    }
    return null;
  }

  static const circled = [
    '①',
    '②',
    '③',
    '④',
    '⑤',
    '⑥',
    '⑦',
    '⑧',
    '⑨',
    '⑩',
    '⑪',
    '⑫',
    '⑬',
    '⑭',
    '⑮',
    '⑯',
    '⑰',
    '⑱',
    '⑲',
    '⑳',
  ];

  static String paragraphLabel(int index) {
    if (index >= 0 && index < circled.length) return circled[index];
    return '${index + 1}';
  }

  static String normalize(String value) =>
      value.replaceAll(RegExp(r'\s+'), ' ').trim();

  static KoreanPassageDocument parse(
    String raw, {
    KoreanPassageKind kind = KoreanPassageKind.nonfiction,
  }) {
    final sourceText = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final paragraphTexts = _splitParagraphs(sourceText);
    final segmentTexts = KoreanSentenceUtils.split(sourceText, kind);
    final sentences = <KoreanPassageSentence>[];
    final paragraphSentences = [
      for (var i = 0; i < paragraphTexts.length; i++)
        <KoreanPassageSentence>[],
    ];

    if (segmentTexts.isEmpty) {
      for (var i = 0; i < paragraphTexts.length; i++) {
        final sentence = KoreanPassageSentence(
          number: i + 1,
          text: paragraphTexts[i],
          paragraphIndex: i,
        );
        sentences.add(sentence);
        paragraphSentences[i].add(sentence);
      }
    } else {
      final used = <int>{};
      for (var i = 0; i < segmentTexts.length; i++) {
        final segment = segmentTexts[i];
        final needle = normalize(segment);
        var paragraphIndex = 0;
        var found = false;
        for (var p = 0; p < paragraphTexts.length; p++) {
          if (used.contains(p)) continue;
          if (normalize(paragraphTexts[p]).contains(needle)) {
            paragraphIndex = p;
            found = true;
            break;
          }
        }
        if (!found) {
          for (var p = 0; p < paragraphTexts.length; p++) {
            if (normalize(paragraphTexts[p]).contains(needle)) {
              paragraphIndex = p;
              break;
            }
          }
        }
        final sentence = KoreanPassageSentence(
          number: i + 1,
          text: segment,
          paragraphIndex: paragraphIndex,
        );
        sentences.add(sentence);
        if (paragraphIndex >= 0 && paragraphIndex < paragraphSentences.length) {
          paragraphSentences[paragraphIndex].add(sentence);
          if (normalize(paragraphTexts[paragraphIndex]) == needle) {
            used.add(paragraphIndex);
          }
        }
      }
      for (var p = 0; p < paragraphSentences.length; p++) {
        if (paragraphSentences[p].isNotEmpty) continue;
        if (paragraphTexts[p].trim().isEmpty) continue;
        final sentence = KoreanPassageSentence(
          number: sentences.length + 1,
          text: paragraphTexts[p],
          paragraphIndex: p,
        );
        sentences.add(sentence);
        paragraphSentences[p].add(sentence);
      }
    }

    final paragraphs = [
      for (var i = 0; i < paragraphTexts.length; i++)
        if (paragraphSentences[i].isNotEmpty)
          KoreanPassageParagraph(
            index: i,
            label: paragraphLabel(i),
            sentences: paragraphSentences[i],
          ),
    ];

    return KoreanPassageDocument(
      sourceText: sourceText,
      paragraphs: paragraphs,
      sentences: sentences,
    );
  }

  static List<String> _splitParagraphs(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const [];
    final List<String> parts;
    if (trimmed.contains(RegExp(r'\n\s*\n'))) {
      parts = trimmed.split(RegExp(r'\n\s*\n'));
    } else if (trimmed.contains('\n')) {
      parts = trimmed.split('\n');
    } else {
      parts = [trimmed];
    }
    return [
      for (final part in parts)
        if (part.trim().isNotEmpty) part.trim(),
    ];
  }
}

/// 문제 JSON에서 지문에 실제로 있는 근거 문장 번호만 모은다.
class KoreanEvidenceLocator {
  const KoreanEvidenceLocator._();

  static String normalize(String value) => KoreanPassageDocument.normalize(value);

  static List<int> sentenceNumbers({
    required Map<String, dynamic> question,
    required String sourceText,
    KoreanPassageKind kind = KoreanPassageKind.nonfiction,
  }) {
    final segments = KoreanSentenceUtils.split(sourceText, kind);
    if (segments.isEmpty || sourceText.trim().isEmpty) return const [];
    final found = <int>{};

    void addIfQuoteFound(String quote, int? claimedIndex) {
      final needle = normalize(quote);
      if (needle.isEmpty) return;
      final source = normalize(sourceText);
      if (!source.contains(needle)) return;
      for (var i = 0; i < segments.length; i++) {
        if (normalize(segments[i]).contains(needle)) {
          found.add(i + 1);
          return;
        }
      }
      if (claimedIndex != null &&
          claimedIndex >= 1 &&
          claimedIndex <= segments.length &&
          normalize(segments[claimedIndex - 1]).contains(needle)) {
        found.add(claimedIndex);
      }
    }

    final evidence = question['evidence'];
    if (evidence is List) {
      for (final item in evidence) {
        if (item is Map) {
          final quote = (item['quote'] ?? item['evidence'] ?? item['text'] ?? '')
              .toString();
          addIfQuoteFound(quote, (item['segmentIndex'] as num?)?.toInt());
        } else if (item is String) {
          addIfQuoteFound(item, null);
        }
      }
    } else if (evidence is String) {
      addIfQuoteFound(evidence, (question['evidenceSentenceIndex'] as num?)?.toInt());
    }

    final singleQuote = (question['evidenceQuote'] ?? '').toString();
    addIfQuoteFound(
      singleQuote,
      (question['evidenceSentenceIndex'] as num?)?.toInt(),
    );
    return found.toList()..sort();
  }

  static List<String> choiceReasons(Map<String, dynamic> question) {
    final raw = question['choiceReasons'] ??
        question['optionRationales'] ??
        question['distractorRationales'];
    if (raw is! List) return const [];
    return raw.map((e) => oneLine(e.toString())).toList();
  }

  static String oneLine(String raw) {
    final text = raw
        .replaceAll('\r\n', '\n')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join(' ');
    return text.trim();
  }
}

/// 지문별 필기를 SharedPreferences에 저장한다.
class KoreanPassageAnnotationStore {
  KoreanPassageAnnotationStore._();

  static const prefsKey = 'korean_passage_annotations_v1';

  static Future<List<KoreanPassageMark>> load(String passageId) async {
    if (passageId.isEmpty) return const [];
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const [];
      final entry = decoded[passageId];
      if (entry is! Map) return const [];
      final marks = entry['marks'];
      if (marks is! List) return const [];
      return marks
          .whereType<Map>()
          .map((item) => KoreanPassageMark.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .whereType<KoreanPassageMark>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> save(
    String passageId,
    List<KoreanPassageMark> marks,
  ) async {
    if (passageId.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> all = {};
    final raw = prefs.getString(prefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          all = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    if (marks.isEmpty) {
      all.remove(passageId);
    } else {
      all[passageId] = {
        'marks': [for (final mark in marks) mark.toJson()],
        'updatedAt': DateTime.now().toIso8601String(),
      };
    }
    await prefs.setString(prefsKey, jsonEncode(all));
  }
}
