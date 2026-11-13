import 'dart:math';

/// 직독직해(directReading) 청크 정규화 — 암기 연습소용.
/// "전체문장" 등 placeholder·문장 전체 1덩어리 응답을 실제 구/절 단위로 보정.
class DirectReadingUtils {
  static final _placeholderPattern = RegExp(
    r'^(전체문장|전체\s*문장|문장\s*전체|전체문장\s*해석|전체|'
    r'whole\s*sentence|entire\s*sentence|full\s*sentence|'
    r'complete\s*sentence|the\s*whole\s*sentence|\.\.\.)$',
    caseSensitive: false,
  );

  static String _normalize(String s) =>
      s.replaceAll(RegExp(r'[^\w\s가-힣]'), '').replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();

  static bool isPlaceholderChunk(String chunk, [String? translation]) {
    final c = chunk.trim();
    final t = (translation ?? '').trim();
    if (c.isEmpty) return true;
    if (_placeholderPattern.hasMatch(c) || _placeholderPattern.hasMatch(t)) return true;
    if (c.contains('전체문장') || t.contains('전체문장')) return true;
    return false;
  }

  static bool isWholeSentenceChunk(String chunk, String sentence) {
    final nc = _normalize(chunk);
    final ns = _normalize(sentence);
    if (nc.isEmpty || ns.isEmpty) return false;
    return nc == ns || (nc.length > 10 && ns.contains(nc) && nc.length >= ns.length * 0.85);
  }

  static List<Map<String, dynamic>> normalizeChunks(
    String sentence,
    List<dynamic> raw, {
    String? koreanSentence,
  }) {
    final cleaned = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final chunk = (m['chunk'] ?? '').toString().trim();
      final translation = (m['translation'] ?? '').toString().trim();
      if (chunk.isEmpty) continue;
      if (isPlaceholderChunk(chunk, translation)) continue;
      cleaned.add({
        'chunk': chunk,
        'translation': translation.isNotEmpty ? translation : chunk,
      });
    }

    // 문장 전체와 동일한 청크만 여러 개이거나, 1개뿐이면 재분할
    final nonWhole = cleaned.where((m) => !isWholeSentenceChunk(m['chunk'].toString(), sentence)).toList();
    if (nonWhole.length >= 2) {
      return _mergeAdjacentDuplicates(nonWhole, sentence);
    }

    return _autoSplit(sentence, koreanSentence);
  }

  static List<Map<String, dynamic>> _mergeAdjacentDuplicates(
    List<Map<String, dynamic>> chunks,
    String sentence,
  ) {
    final out = <Map<String, dynamic>>[];
    for (final m in chunks) {
      final chunk = m['chunk'].toString();
      if (isWholeSentenceChunk(chunk, sentence) && out.isNotEmpty) continue;
      if (out.isNotEmpty && out.last['chunk'] == chunk) continue;
      out.add(m);
    }
    return out.length >= 2 ? out : _autoSplit(sentence, null);
  }

  static List<Map<String, dynamic>> _autoSplit(String sentence, String? koreanSentence) {
    final punctParts = _splitByPunctuation(sentence);
    if (punctParts.length >= 2) {
      final koParts = (koreanSentence != null && koreanSentence.trim().isNotEmpty)
          ? _splitByPunctuation(koreanSentence)
          : null;
      return List.generate(punctParts.length, (i) {
        final eng = punctParts[i];
        String translation = eng;
        if (koParts != null && koParts.isNotEmpty) {
          if (koParts.length == punctParts.length) {
            translation = koParts[i];
          } else {
            translation = _sliceKoreanProportional(koreanSentence!, i, punctParts.length);
          }
        }
        return {'chunk': eng, 'translation': translation};
      });
    }
    return _splitByWordGroups(sentence, koreanSentence);
  }

  static List<String> _splitByPunctuation(String text) {
    final parts = text.split(
      RegExp(
        r'\s*(?:,|;|—|–|:|\band\b|\bbut\b|\bwhich\b|\bwho\b|\bwhom\b|\bwhose\b|\bwhen\b|\bwhere\b|\bthat\b|\bbecause\b|\balthough\b|\bwhile\b|\bif\b)\s+',
        caseSensitive: false,
      ),
    );
    return parts.map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
  }

  static String _sliceKoreanProportional(String ko, int index, int total) {
    final chars = ko.trim();
    if (chars.isEmpty || total <= 0) return ko;
    final len = chars.length;
    final start = (index * len / total).round();
    final end = ((index + 1) * len / total).round();
    if (start >= end) return chars.substring(min(start, len - 1));
    return chars.substring(start, min(end, len));
  }

  static List<Map<String, dynamic>> _splitByWordGroups(String sentence, String? koreanSentence) {
    final words = sentence.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) {
      return [{'chunk': sentence, 'translation': koreanSentence ?? sentence}];
    }

    final targetChunks = words.length <= 5 ? 2 : words.length <= 10 ? 3 : min(4, (words.length / 3).ceil());
    final size = (words.length / targetChunks).ceil();
    final result = <Map<String, dynamic>>[];

    for (var i = 0; i < words.length; i += size) {
      final end = min(i + size, words.length);
      final eng = words.sublist(i, end).join(' ');
      String translation = eng;
      if (koreanSentence != null && koreanSentence.trim().isNotEmpty) {
        final koWords = koreanSentence.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
        if (koWords.isNotEmpty) {
          final koStart = (i * koWords.length / words.length).round();
          final koEnd = min(((end) * koWords.length / words.length).round(), koWords.length);
          if (koEnd > koStart) {
            translation = koWords.sublist(koStart, koEnd).join(' ');
          } else {
            translation = _sliceKoreanProportional(koreanSentence, result.length, targetChunks);
          }
        }
      }
      result.add({'chunk': eng, 'translation': translation});
    }

    if (result.length >= 2) return result;

    if (words.length >= 2) {
      final mid = words.length ~/ 2;
      final eng1 = words.sublist(0, mid).join(' ');
      final eng2 = words.sublist(mid).join(' ');
      String t1 = eng1;
      String t2 = eng2;
      if (koreanSentence != null && koreanSentence.trim().isNotEmpty) {
        t1 = _sliceKoreanProportional(koreanSentence, 0, 2);
        t2 = _sliceKoreanProportional(koreanSentence, 1, 2);
      }
      return [
        {'chunk': eng1, 'translation': t1},
        {'chunk': eng2, 'translation': t2},
      ];
    }

    return [{'chunk': sentence, 'translation': koreanSentence ?? sentence}];
  }

  static bool hasUsableChunks(String sentence, List<dynamic> raw, {String? koreanSentence}) {
    return normalizeChunks(sentence, raw, koreanSentence: koreanSentence).length >= 2;
  }
}