import 'dart:math';

import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';

/// 어휘 변형 「밑줄 N개」 형식 — 한 지문 안에서 단어 5개에 ①~⑤ 밑줄을 치고
/// 문맥상 쓰임이 적절하지 않은 것 하나를 고른다. (짧은 지문용; 긴 지문은 문장당 1개 방식 유지)
///
/// 한 문장에 밑줄이 2개 들어갈 수 있고, 밑줄은 지문 등장 순서대로 ①~⑤가 된다.
class VocabUnderlineNBuilder {
  VocabUnderlineNBuilder._();

  static const underlineCount = 5;
  static const question = '다음 글의 밑줄 친 부분 중, 문맥상 낱말의 쓰임이 적절하지 않은 것은?';
  static const markers = ['①', '②', '③', '④', '⑤'];

  /// [slots]: {sentenceIndex(0-based), span, synonyms:[String], antonym:String}
  static List<Map<String, dynamic>> build(
    List<String> sentences,
    List<Map<String, dynamic>> slots, {
    int count = 3,
    int seed = 0,
  }) {
    // 문장 안 위치가 겹치지 않는 슬롯만 사용
    final usable = <_Slot>[];
    final taken = <int, List<(int, int)>>{};
    for (final s in slots) {
      final si = (s['sentenceIndex'] as num?)?.toInt() ?? -1;
      if (si < 0 || si >= sentences.length) continue;
      final span = (s['span'] ?? '').toString();
      final syns = [for (final y in (s['synonyms'] as List? ?? const [])) y.toString()];
      final ant = (s['antonym'] ?? '').toString();
      final i = SentenceDb.indexOfSpan(sentences[si], span);
      if (i < 0 || syns.isEmpty || ant.isEmpty) continue;
      final range = (i, i + span.trim().length);
      final overlap = (taken[si] ?? const []).any((r) => range.$1 < r.$2 && r.$1 < range.$2);
      if (overlap) continue;
      taken.putIfAbsent(si, () => []).add(range);
      usable.add(_Slot(si, i, span.trim(), syns, ant));
    }
    if (usable.length < underlineCount || count <= 0) return const [];
    usable.sort((a, b) => a.si != b.si ? a.si.compareTo(b.si) : a.start.compareTo(b.start));

    final rnd = Random(seed);
    final positions = AnswerBalancer.positions(count, seed: seed + 17);
    final out = <Map<String, dynamic>>[];
    final usedCombos = <String>{};
    var guard = 0;
    while (out.length < count && guard++ < count * 30) {
      final order = List<int>.generate(usable.length, (i) => i)..shuffle(rnd);
      final chosen = <int>[];
      final perSentence = <int, int>{};
      for (final idx in order) {
        final si = usable[idx].si;
        if ((perSentence[si] ?? 0) >= 2) continue;
        chosen.add(idx);
        perSentence[si] = (perSentence[si] ?? 0) + 1;
        if (chosen.length == underlineCount) break;
      }
      if (chosen.length < underlineCount) break;
      chosen.sort();
      final combo = chosen.join(',');
      if (!usedCombos.add(combo)) continue;
      final trapPos = positions[out.length];
      final items = [for (final c in chosen) usable[c]];
      out.add(_make(sentences, items, trapPos, rnd));
    }
    return out;
  }

  static Map<String, dynamic> _make(
    List<String> sentences,
    List<_Slot> items,
    int trapPos,
    Random rnd,
  ) {
    final shown = <_Slot, String>{};
    for (var m = 0; m < items.length; m++) {
      final s = items[m];
      shown[s] = m == trapPos
          ? s.antonym
          : (rnd.nextBool() ? s.span : s.synonyms[rnd.nextInt(s.synonyms.length)]);
    }
    final spans = <Map<String, dynamic>>[];
    for (var si = 0; si < sentences.length; si++) {
      if (si > 0) spans.add({'t': '\n', 'u': false});
      final inSentence = [for (final s in items) if (s.si == si) s]
        ..sort((a, b) => a.start.compareTo(b.start));
      var pos = 0;
      final sent = sentences[si];
      for (final s in inSentence) {
        if (s.start > pos) spans.add({'t': sent.substring(pos, s.start), 'u': false});
        spans.add({'t': shown[s]!, 'u': true, 'm': markers[items.indexOf(s)]});
        pos = s.start + s.span.length;
      }
      if (pos < sent.length) spans.add({'t': sent.substring(pos), 'u': false});
    }
    final plain = spans.map((e) => e['t'].toString()).join();
    final trap = items[trapPos];
    return {
      'question': question,
      'displayPassage': plain,
      'passageSpans': spans,
      'options': List<String>.from(markers),
      'correctIndex': trapPos,
      'explanation': '밑줄 ${markers[trapPos]} "${trap.antonym}"(원문: ${trap.span})는 문맥상 적절하지 않습니다. '
          '나머지 밑줄은 원문 또는 문맥에 맞는 유의어입니다. (근거: ${trap.si + 1}번 문장)',
      'mode': 'underline_n',
      'windowStart': 0,
      'windowLength': sentences.length,
      'orderedSentenceIndices': [for (final s in items) s.si],
      'evidence': [trap.si + 1],
    };
  }
}

class _Slot {
  _Slot(this.si, this.start, this.span, this.synonyms, this.antonym);
  final int si;
  final int start;
  final String span;
  final List<String> synonyms;
  final String antonym;
}