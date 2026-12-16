import 'dart:math';

import 'package:morpheusmath/features/english/domain/english_ai_json_utils.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_postprocess.dart';

/// 비문학 지문 나누기: 문단 · 문장 수.
abstract final class QuickNonfictionPassage {
  static final _sentenceEnd = RegExp(r'(?<=[.!?。…])\s+');

  /// 문장 목록(수 세기용).
  static List<String> sentences(String raw) => [
        for (final s in raw.split(_sentenceEnd))
          if (s.trim().isNotEmpty) s.trim(),
      ];

  /// 줄바꿈으로 문단을 나눈다. 문단이 하나뿐이면 문장 3개씩 묶어 문단으로 만든다.
  static List<String> paragraphs(String raw) {
    final text = raw.replaceAll('\r\n', '\n').trim();
    if (text.isEmpty) return const [];
    final byLine = [
      for (final p in text.split(RegExp(r'\n+')))
        if (p.trim().isNotEmpty) p.trim(),
    ];
    if (byLine.length >= 2) return byLine;
    final ss = sentences(text);
    if (ss.length < 2) return byLine;
    return [
      for (var i = 0; i < ss.length; i += 3) ss.sublist(i, min(i + 3, ss.length)).join(' '),
    ];
  }
}

/// 빠른 비문학 분석 결과 조립. 문항 해석·정답 균등 배치는 영어와 같은 코드를 쓴다.
abstract final class QuickNonfictionAiPostProcessor {
  static const _t = QuickEnglishAiPostProcessor.text;

  static QuickAiResult assemble({
    required QuickAiLevel level,
    required String title,
    required List<String> paragraphs,
    required Map<String, Map<String, dynamic>> parts,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final result = QuickAiResult(
      type: QuickAiOutputType.problemSet,
      level: level,
      title: title.trim().isEmpty ? QuickAiLabels.nonfiction.defaultTitle : title.trim(),
      subject: QuickAiSubject.nonfiction,
      sentences: [
        for (var i = 0; i < paragraphs.length; i++) QaSentence(no: i + 1, en: paragraphs[i].trim()),
      ],
    );

    _fillParagraphs(result, parts);

    final v = parts['vocab'] ?? const <String, dynamic>{};
    result.topic = _t(v['topic']);
    result.gist = _t(v['gist']);
    result.suggestedTitle = _t(v['title']);
    for (final f in EnglishAiJsonUtils.mapList(v['flow'])) {
      final content = _t(f['content']);
      if (content.isNotEmpty) result.flow.add(MapEntry(_t(f['stage']), content));
    }
    result.vocab.addAll(QuickEnglishAiPostProcessor.parseVocab(v['vocab']));
    final points = v['readingPoints'] ?? v['grammarPoints'];
    for (final g in (points is List ? points : const [])) {
      final t = g is Map ? _t(g.values.join(' · ')) : _t(g);
      if (t.isNotEmpty) result.grammarPoints.add(t);
    }

    result.questions.addAll(
      QuickEnglishAiPostProcessor.parseQuestions(
        parts['questions']?['questions'],
        advanced: false,
        notes: result.notes,
      ),
    );
    final adv = parts['advanced'];
    if (level == QuickAiLevel.high && adv != null) {
      for (final m in EnglishAiJsonUtils.mapList(adv['lexicon'])) {
        final w = _t(m['word']);
        if (w.isEmpty) continue;
        result.lexicon.add(QaLexicon(
          word: w,
          synonyms: _t(m['synonyms']),
          antonyms: _t(m['antonyms']),
          paraphrase: _t(m['paraphrase']),
        ));
      }
      for (final m in EnglishAiJsonUtils.mapList(adv['traps'])) {
        final p = _t(m['point']);
        if (p.isEmpty) continue;
        result.traps.add(QaTrap(point: p, trap: _t(m['trap']), tip: _t(m['tip'])));
      }
      result.advancedQuestions.addAll(
        QuickEnglishAiPostProcessor.parseQuestions(adv['questions'], advanced: true, notes: result.notes),
      );
    }
    QuickEnglishAiPostProcessor.balanceAnswers(result.questions, rnd, notes: result.notes);
    QuickEnglishAiPostProcessor.balanceAnswers(result.advancedQuestions, rnd, notes: result.notes);
    QuickEnglishAiPostProcessor.numberQuestions(result);
    return result;
  }

  /// 문단 분석을 [QaSentence]에 옮긴다: chunked=[역할] 핵심 문장, direct=핵심어, ko=요약, tip=독해 팁.
  static void _fillParagraphs(QuickAiResult result, Map<String, Map<String, dynamic>> parts) {
    final byNo = <int, Map<String, dynamic>>{};
    for (final e in parts.entries) {
      if (!e.key.startsWith('reading')) continue;
      for (final m in EnglishAiJsonUtils.mapList(e.value['paragraphs'])) {
        final no = int.tryParse(_t(m['no'])) ?? 0;
        if (no >= 1) byNo[no] = m;
      }
    }
    for (final s in result.sentences) {
      final m = byNo[s.no];
      if (m == null) {
        s.chunked = s.en.length > 80 ? '${s.en.substring(0, 80)}…' : s.en;
        result.notes.add('${s.no}문단 분석 누락 → 원문 앞부분으로 채움');
        continue;
      }
      final role = _t(m['role']);
      final key = _t(m['keySentence']);
      final body = key.isEmpty ? (s.en.length > 80 ? '${s.en.substring(0, 80)}…' : s.en) : key;
      s.chunked = role.isEmpty ? body : '[$role] $body';
      s.direct = _t(m['keywords']);
      s.ko = _t(m['summary']);
      s.tip = _t(m['tip']);
    }
  }
}
