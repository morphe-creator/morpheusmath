import 'dart:math';

import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart';

/// 무관한 문장 찾기 — 문장 DB(핵심 문장별 유사 문장·무관 문장)로 문항을 조립한다.
///
/// - 일반: 연속 원문 문장 사이에 무관한 문장 1개를 끼워 넣는다. 정답 위치는 ②~(마지막)에서
///   순열 균형으로 고정 규칙(시드)에 따라 정한다. 지문이 3문장만 되어도 동작(보기 ①~④).
/// - 고난도: 핵심 문장 k의 원문 2개 + 유사 문장 2개 + 무관 문장 1개(정답)를 ①~⑤로 번호 매긴다.
///   나머지 원문은 번호 없이 앞뒤 맥락으로 보인다.
class IrrelevantQuizBuilder {
  IrrelevantQuizBuilder._();

  static const question = '글의 흐름과 관계 없는 문장은?';
  static const minSentences = 3;

  /// [unrelated] = 문장 DB의 unrelated 섹션({keys:[{n,similar,unrelated}]}).
  static List<Map<String, dynamic>> build(
    List<String> sentences,
    Map<String, dynamic>? unrelated, {
    ProblemDifficulty difficulty = ProblemDifficulty.high,
    int count = 3,
    int seed = 0,
  }) {
    if (sentences.length < minSentences || count <= 0) return const [];
    final keys = [
      for (final k in (unrelated?['keys'] as List? ?? const []).whereType<Map>())
        {
          'n': (k['n'] as num).toInt(),
          'similar': [for (final s in (k['similar'] as List? ?? const [])) s.toString()],
          'unrelated': [for (final s in (k['unrelated'] as List? ?? const [])) s.toString()],
        },
    ];
    if (keys.isEmpty) return const [];
    if (difficulty == ProblemDifficulty.high) {
      final high = _high(sentences, keys, count, seed);
      if (high.isNotEmpty) return high;
    }
    return _normal(sentences, keys, count, seed);
  }

  static String _line(int markerIdx, String text) => '${SentenceDbBuilders.markers[markerIdx]} $text';

  static Map<String, dynamic> _item({
    required List<String> before,
    required List<String> numbered,
    required List<String> after,
    required int answer,
    required String inserted,
    required List<int> evidence,
    required String mode,
  }) {
    final lines = <String>[
      ...before,
      for (var i = 0; i < numbered.length; i++) _line(i, numbered[i]),
      ...after,
    ];
    final mark = SentenceDbBuilders.markers[answer];
    return {
      'question': question,
      'displayPassage': lines.join('\n'),
      'options': List<String>.from(SentenceDbBuilders.markers.take(numbered.length)),
      'correctIndex': answer,
      'explanation': '$mark 문장은 글의 주제와 관련이 없습니다. 나머지 문장은 지문의 같은 흐름 안에 있습니다. '
          '(근거: ${evidence.map((e) => '$e번').join(', ')} 문장)',
      'insertedSentence': inserted,
      'evidence': evidence,
      'mode': mode,
    };
  }

  static List<Map<String, dynamic>> _normal(
    List<String> s,
    List<Map<String, Object>> keys,
    int count,
    int seed,
  ) {
    final m = min(4, s.length); // 번호 매길 원문 수 (+무관 1 = 최대 ⑤)
    final starts = [for (var i = 0; i + m <= s.length; i++) i];
    final positions = AnswerBalancer.positions(
      count,
      seed: seed + 3,
      allowed: [for (var p = 1; p <= m; p++) p], // ①은 정답이 아니다
    );
    final out = <Map<String, dynamic>>[];
    final usedTexts = <String>{};
    for (var qi = 0; qi < count; qi++) {
      final start = starts[(qi * 2) % starts.length];
      // 창 안의 핵심 문장 DB를 우선, 없으면 전체에서 순환
      final inWindow = [
        for (final k in keys)
          if ((k['n'] as int) - 1 >= start && (k['n'] as int) - 1 < start + m) k,
      ];
      final pool = inWindow.isNotEmpty ? inWindow : keys;
      String? pick;
      for (var t = 0; t < pool.length * 2 && pick == null; t++) {
        final k = pool[(qi + t) % pool.length];
        for (final u in k['unrelated'] as List<String>) {
          if (!usedTexts.contains(u)) {
            pick = u;
            break;
          }
        }
      }
      pick ??= (pool[qi % pool.length]['unrelated'] as List<String>).first;
      usedTexts.add(pick);
      final p = positions[qi];
      final window = s.sublist(start, start + m);
      final numbered = [...window]..insert(p, pick);
      out.add(_item(
        before: s.sublist(0, start),
        numbered: numbered,
        after: s.sublist(start + m),
        answer: p,
        inserted: pick,
        evidence: [for (var i = start; i < start + m; i++) i + 1],
        mode: 'normal',
      ));
    }
    return out;
  }

  static List<Map<String, dynamic>> _high(
    List<String> s,
    List<Map<String, Object>> keys,
    int count,
    int seed,
  ) {
    final usable = [
      for (final k in keys)
        if ((k['similar'] as List<String>).length >= 2 && (k['unrelated'] as List<String>).isNotEmpty) k,
    ];
    if (usable.isEmpty) return const [];
    final n = min(count, usable.length);
    final positions = AnswerBalancer.positions(n, seed: seed + 9, allowed: const [1, 2, 3, 4]);
    final out = <Map<String, dynamic>>[];
    for (var qi = 0; qi < n; qi++) {
      final k = usable[qi];
      final idx = (k['n'] as int) - 1;
      final sim = k['similar'] as List<String>;
      final unrel = (k['unrelated'] as List<String>).first;
      // 번호 매길 4문장(원문 2 + 유사 2) — 원문은 지문 순서를 지킨다.
      final List<String> base;
      final int firstOrig;
      final int lastOrig;
      if (idx + 1 < s.length) {
        base = [s[idx], sim[0], sim[1], s[idx + 1]];
        firstOrig = idx;
        lastOrig = idx + 1;
      } else if (idx >= 1) {
        base = [s[idx - 1], s[idx], sim[0], sim[1]];
        firstOrig = idx - 1;
        lastOrig = idx;
      } else {
        continue;
      }
      final p = positions[qi];
      final numbered = [...base]..insert(p, unrel);
      out.add(_item(
        before: s.sublist(0, firstOrig),
        numbered: numbered,
        after: s.sublist(lastOrig + 1),
        answer: p,
        inserted: unrel,
        evidence: [firstOrig + 1, lastOrig + 1],
        mode: 'high',
      ));
    }
    return out;
  }
}