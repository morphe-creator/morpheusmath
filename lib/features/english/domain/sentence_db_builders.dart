import 'dart:math';

import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';

/// 문제 난이도 (일반 / 고난도). 앱 난이도 선택(고등 = 고난도)에서 정해진다.
enum ProblemDifficulty { normal, high }

/// 문장 DB → 기존 뱅크 형식(제목·내용일치·문법 풀·어휘 변형·작문 카드)으로 만드는 조립기.
///
/// AI는 데이터만 주고, 보기 구성·정답 위치·O/X 배열은 모두 여기(앱)에서 정한다.
/// 뱅크 항목의 값은 기존 코드(Map 문자열 캐스팅)와 호환되도록 문자열로 저장한다.
class SentenceDbBuilders {
  SentenceDbBuilders._();

  static const markers = ['①', '②', '③', '④', '⑤'];

  static String _evStr(List<int> ev) => ev.join(',');

  static List<int> parseEvidence(dynamic v) => v
      .toString()
      .split(RegExp(r'[,\s]+'))
      .map(int.tryParse)
      .whereType<int>()
      .toList();

  static String _evText(List<int> ev) =>
      ev.isEmpty ? '' : '근거: ${ev.map((e) => '$e번').join(', ')} 문장';

  // ═════════════════════════ 내용 일치 ═════════════════════════

  /// 문장 DB의 content 섹션 → content_ko / content_en 뱅크.
  /// 반환: {correct, incorrect, questions}  (값은 문자열 Map, questions는 완성 문항)
  static Map<String, dynamic> contentBank(
    Map<String, dynamic> content,
    List<String> sentences, {
    required bool isKorean,
    ProblemDifficulty difficulty = ProblemDifficulty.high,
    int seed = 0,
    int questionCount = 10,
  }) {
    final correct = <_Stmt>[];
    final incorrect = <_Stmt>[];

    String clip(String s) => s.length > 90 ? '${s.substring(0, 90)}…' : s;

    for (final e in (content['entries'] as List? ?? const []).whereType<Map>()) {
      final n = (e['n'] as num).toInt();
      final original = sentences[n - 1];
      final oko = (e['original_ko'] ?? '').toString();
      void addC(String en, String ko, String level) {
        final text = isKorean ? ko : en;
        if (text.trim().isEmpty) return;
        correct.add(_Stmt(
          n: n,
          level: level,
          text: text,
          translation: isKorean ? '' : ko,
          explanation: level == 'original'
              ? '$n번 문장 "${clip(original)}"의 내용과 일치합니다.'
              : '$n번 문장과 같은 의미를 다르게 표현한 문장입니다.',
        ));
      }

      addC(original, oko, 'original');
      for (final p in (e['paraphrase'] as List? ?? const []).whereType<Map>()) {
        addC(p['en'].toString(), (p['ko'] ?? '').toString(), 'paraphrase');
      }
      void addI(Map v, String level, String why) {
        final en = v['en'].toString();
        final ko = (v['ko'] ?? '').toString();
        final text = isKorean ? ko : en;
        if (text.trim().isEmpty) return;
        incorrect.add(_Stmt(
          n: n,
          level: level,
          text: text,
          translation: isKorean ? '' : ko,
          explanation: why,
        ));
      }

      for (final v in (e['lexswap'] as List? ?? const []).whereType<Map>()) {
        addI(v, 'lexswap',
            '$n번 문장의 "${v['from']}"이(가) "${v['to']}"(으)로 바뀌어 의미가 달라졌습니다.');
      }
      for (final v in (e['ontopic'] as List? ?? const []).whereType<Map>()) {
        addI(v, 'ontopic',
            '주제는 같지만 $n번 문장의 "${v['from']}" 부분이 "${v['to']}"(으)로 바뀌어 지문과 다릅니다.');
      }
      for (final v in (e['different'] as List? ?? const []).whereType<Map>()) {
        final kind = (v['kind'] ?? 'opposite').toString();
        final why = switch (kind) {
          'unsupported' => '지문에서 근거를 찾을 수 없는 내용입니다. (가장 가까운 근거: $n번 문장)',
          'off_topic' => '지문의 주제와 관련 없는 내용입니다. (비교 문장: $n번)',
          _ => '$n번 문장의 내용과 반대이거나 다른 내용입니다.',
        };
        addI(v, 'different', why);
      }
    }

    Map<String, String> toMap(_Stmt s) => {
          'text': s.text,
          if (s.translation.isNotEmpty) 'translation': s.translation,
          'explanation': s.explanation,
          'evidence': _evStr([s.n]),
          'level': s.level,
          'sentence': '${s.n}',
        };

    final questions = _contentQuestions(
      correct,
      incorrect,
      isKorean: isKorean,
      difficulty: difficulty,
      seed: seed,
      count: questionCount,
    );
    return {
      'correct': [for (final s in correct) toMap(s)],
      'incorrect': [for (final s in incorrect) toMap(s)],
      'questions': questions,
    };
  }

  static int _rank(String level, ProblemDifficulty d) {
    if (d == ProblemDifficulty.high) {
      return switch (level) { 'ontopic' => 0, 'lexswap' => 1, _ => 3 };
    }
    return switch (level) { 'different' => 0, 'lexswap' => 1, 'ontopic' => 2, _ => 3 };
  }

  static List<Map<String, dynamic>> _contentQuestions(
    List<_Stmt> correct,
    List<_Stmt> incorrect, {
    required bool isKorean,
    required ProblemDifficulty difficulty,
    required int seed,
    required int count,
  }) {
    if (correct.isEmpty || incorrect.isEmpty) return const [];
    final rnd = Random(seed);
    final out = <Map<String, dynamic>>[];
    final positions = AnswerBalancer.positions(count, seed: seed + 11);
    final usedAnswer = <String>{};

    List<_Stmt> pickDistinct(
      List<_Stmt> pool,
      int need,
      Set<int> excludeN, {
      required bool rankByDifficulty,
    }) {
      final scored = [
        for (final s in pool)
          if (!excludeN.contains(s.n))
            (s, (rankByDifficulty ? _rank(s.level, difficulty) : 0) + rnd.nextDouble() * 1.5),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      final picked = <_Stmt>[];
      final seenN = <int>{};
      final seenText = <String>{};
      for (final (s, _) in scored) {
        if (seenN.contains(s.n) || seenText.contains(SentenceDb.normText(s.text))) continue;
        seenN.add(s.n);
        seenText.add(SentenceDb.normText(s.text));
        picked.add(s);
        if (picked.length >= need) break;
      }
      return picked;
    }

    var attempts = 0;
    while (out.length < count && attempts < count * 4) {
      final qi = out.length;
      attempts++;
      final askCorrect = qi % 2 == 0;
      final answerPool = askCorrect ? correct : incorrect;
      final other = askCorrect ? incorrect : correct;
      // 아직 정답으로 안 쓴 문장 우선
      final fresh = [
        for (final s in answerPool)
          if (!usedAnswer.contains('${s.n}:${s.level}')) s,
      ];
      final candidates = fresh.isEmpty ? answerPool : fresh;
      final ranked = [
        for (final s in candidates)
          (s, (askCorrect ? 0 : _rank(s.level, difficulty)) + rnd.nextDouble() * 2.0),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      _Stmt? answer;
      List<_Stmt> distractors = const [];
      for (final (cand, _) in ranked) {
        final ds = pickDistinct(other, 4, {cand.n}, rankByDifficulty: askCorrect);
        if (ds.length == 4) {
          answer = cand;
          distractors = ds;
          break;
        }
      }
      if (answer == null) break;
      usedAnswer.add('${answer.n}:${answer.level}');
      final pos = positions[qi];
      final opts = List<_Stmt>.from(distractors)..shuffle(rnd);
      opts.insert(pos, answer);
      final stem = isKorean
          ? (askCorrect ? '지문의 내용과 일치하는 것은?' : '지문의 내용과 일치하지 않는 것은?')
          : (askCorrect
              ? 'Which of the following is consistent with the passage?'
              : 'Which of the following is NOT consistent with the passage?');
      out.add({
        'question': stem,
        'options': [for (final s in opts) s.text],
        'correctIndex': pos,
        'explanation': '${answer.explanation} (${_evText([answer.n])})',
        'isAskingCorrect': askCorrect,
        'evidence': [answer.n],
        'level': answer.level,
        if (!isKorean) 'optionTranslations': [for (final s in opts) s.translation],
      });
    }
    return out;
  }

  /// 내용 일치 O/X: 일치(O)·불일치(X) 진술을 40~60% 비율로 골라 순서까지 정한다.
  /// 반환: (text, isTrue, explanation)
  static List<(String, bool, String)> contentTf(
    Map<String, dynamic> bank, {
    int seed = 0,
    int maxTotal = 20,
  }) {
    List<Map<String, dynamic>> l(dynamic v) => (v as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    // 한 문장에서 O 1개·X 1개까지만 (같은 문장의 원문·유의문 중복 방지)
    List<Map<String, dynamic>> onePerSentence(List<Map<String, dynamic>> src, Random rnd) {
      final shuffled = List<Map<String, dynamic>>.from(src)..shuffle(rnd);
      final seen = <String>{};
      return [
        for (final s in shuffled)
          if (seen.add((s['sentence'] ?? s['text']).toString())) s,
      ];
    }

    final rnd = Random(seed);
    final goods = onePerSentence(l(bank['correct']), rnd);
    final bads = onePerSentence(l(bank['incorrect']), rnd);
    final mixed = AnswerBalancer.mixTf<Map<String, dynamic>>(goods, bads, seed: seed, maxTotal: maxTotal);
    return [
      for (final (m, isO) in mixed)
        (m['text'].toString(), isO, '${m['explanation'] ?? ''} (${_evText(parseEvidence(m['evidence'] ?? ''))})'.trim()),
    ];
  }

  // ═════════════════════════ 제목 ═════════════════════════

  /// 제목 후보 → title_ko / title_en 뱅크 {good, bad, questions}.
  static Map<String, dynamic> titleBank(
    Map<String, dynamic> titles, {
    required bool isKorean,
    int seed = 0,
    int questionCount = 8,
  }) {
    final items = (titles['titles'] as List? ?? const []).whereType<Map>().toList();
    Map<String, String> toMap(Map t) => {
          'title': (isKorean ? t['ko'] : t['en']).toString(),
          if (!isKorean) 'translation': (t['ko'] ?? '').toString(),
          'reason': '${t['reason'] ?? ''} (${_evText(parseEvidence((t['evidence'] as List? ?? const []).join(',')))})'.trim(),
          'role': t['role'].toString(),
          'evidence': (t['evidence'] as List? ?? const []).join(','),
        };
    final good = [for (final t in items) if (t['role'] == 'main') toMap(t)];
    final bad = [for (final t in items) if (t['role'] != 'main') toMap(t)];
    final rnd = Random(seed);
    final positions = AnswerBalancer.positions(questionCount, seed: seed + 5);
    final questions = <Map<String, dynamic>>[];
    if (good.isNotEmpty && bad.length >= 4) {
      final goods = List<Map<String, String>>.from(good)..shuffle(rnd);
      for (var qi = 0; qi < questionCount; qi++) {
        final answer = goods[qi % goods.length];
        // 오답: role이 서로 다른 것부터
        final pool = List<Map<String, String>>.from(bad)..shuffle(rnd);
        final picked = <Map<String, String>>[];
        final roles = <String>{};
        for (final b in pool) {
          if (roles.add(b['role']!)) picked.add(b);
          if (picked.length == 4) break;
        }
        for (final b in pool) {
          if (picked.length == 4) break;
          if (!picked.contains(b)) picked.add(b);
        }
        // 정답과 거의 같은 표현은 제외
        picked.removeWhere((b) => SentenceDb.overlapRatio(b['title']!, answer['title']!) > 0.9 && SentenceDb.wordCount(b['title']!) > 2);
        if (picked.length < 4) continue;
        final pos = positions[qi];
        picked.shuffle(rnd);
        final opts = List<Map<String, String>>.from(picked)..insert(pos, answer);
        questions.add({
          'question': isKorean
              ? '지문의 가장 적절한 제목은?'
              : 'Which of the following is the most appropriate title for the passage?',
          'options': [for (final o in opts) o['title']],
          'correctIndex': pos,
          'explanation': answer['reason'],
          'evidence': parseEvidence(answer['evidence'] ?? ''),
          if (!isKorean) 'optionTranslations': [for (final o in opts) o['translation'] ?? ''],
        });
      }
    }
    return {'good': good, 'bad': bad, 'questions': questions};
  }

  /// 제목 O/X: (text, isTrue, reason).
  static List<(String, bool, String)> titleTf(
    Map<String, dynamic> bank, {
    int seed = 0,
    int maxTotal = 20,
  }) {
    List<Map<String, dynamic>> l(dynamic v) => (v as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final mixed = AnswerBalancer.mixTf<Map<String, dynamic>>(
      l(bank['good']),
      l(bank['bad']),
      seed: seed,
      maxTotal: maxTotal,
    );
    return [
      for (final (m, isO) in mixed)
        ((m['title'] ?? m['text']).toString(), isO, (m['reason'] ?? '').toString()),
    ];
  }

  // ═════════════════════════ 문법 ═════════════════════════

  /// 문법 슬롯 → 기존 문법 풀(pool) 형식. 문장은 span 치환으로 앱이 만든다.
  static Map<String, dynamic> grammarBank(
    Map<String, dynamic> grammar,
    List<String> sentences,
  ) {
    final pool = <Map<String, dynamic>>[];
    for (final s in (grammar['slots'] as List? ?? const []).whereType<Map>()) {
      final n = (s['n'] as num).toInt();
      final original = sentences[n - 1];
      final span = s['span'].toString();
      for (final w in (s['wrong'] as List? ?? const []).whereType<Map>()) {
        final wrongText = w['text'].toString();
        final wrongSentence = SentenceDb.replaceSpan(original, span, wrongText);
        if (wrongSentence == null || SentenceDb.normText(wrongSentence) == SentenceDb.normText(original)) continue;
        final type = (w['type'] ?? s['gid']).toString();
        final note = (s['note'] ?? '').toString();
        pool.add({
          'sentenceIndex': n - 1,
          'wrongSentence': wrongSentence,
          'correctPhrase': span,
          'errorPhrase': wrongText,
          'explanation': '[$type] ${note.isEmpty ? '"$span"이(가) 맞는 표현이며 "$wrongText"은(는) 문법상 틀립니다.' : note}',
          'gid': s['gid'].toString(),
          'errorType': type,
        });
      }
    }
    final selected = {for (final p in pool) p['sentenceIndex'] as int}.toList()..sort();
    final skip = [for (final n in (grammar['suspicious'] as List? ?? const [])) (n as num).toInt() - 1];
    return {'pool': pool, 'selectedIndices': selected, 'skipSentences': skip, 'questions': const []};
  }

  // ═════════════════════════ 어휘 변형 ═════════════════════════

  /// 어휘 슬롯 → 기존 sentenceVariants(문장당 첫 슬롯) + 전체 슬롯(slots, 밑줄 N개 유형용).
  static Map<String, dynamic> vocabBank(
    Map<String, dynamic> vocab,
    List<String> sentences,
  ) {
    final slots = <Map<String, dynamic>>[];
    final entries = <Map<String, dynamic>>[];
    for (final s in (vocab['slots'] as List? ?? const []).whereType<Map>()) {
      final n = (s['n'] as num).toInt();
      final original = sentences[n - 1];
      final span = s['span'].toString();
      final variants = <Map<String, dynamic>>[];
      // 유의어는 가장 확실한 첫 번째만 쓴다(둘째는 어색한 경우가 있어 '적절하지 않은 것'이 둘이 되곤 했다).
      for (final y in (s['synonyms'] as List? ?? const []).whereType<Map>().take(1)) {
        final sent = SentenceDb.replaceSpan(original, span, y['text'].toString());
        if (sent == null) continue;
        variants.add({
          'sentence': sent,
          'originalWord': span,
          'replacementWord': y['text'].toString(),
          'replacementType': 'synonym',
          'contextuallyAppropriate': true,
        });
      }
      final ant = s['antonym'] as Map? ?? const {};
      final antSent = SentenceDb.replaceSpan(original, span, (ant['text'] ?? '').toString());
      if (variants.isEmpty || antSent == null) continue;
      variants.add({
        'sentence': antSent,
        'originalWord': span,
        'replacementWord': ant['text'].toString(),
        'replacementType': 'antonym',
        'contextuallyAppropriate': false,
      });
      slots.add({
        'sentenceIndex': n - 1,
        'span': span,
        'synonyms': [for (final y in (s['synonyms'] as List).whereType<Map>().take(1)) y['text'].toString()],
        'antonym': ant['text'].toString(),
        'pos': (s['pos'] ?? '').toString(),
        if (s['lookalike'] is Map) 'lookalike': (s['lookalike'] as Map)['text'].toString(),
      });
      // 슬롯마다 항목 1개 (같은 문장 번호가 여러 번 나올 수 있다 — 출제 때 돌려 쓴다).
      entries.add({
        'sentenceIndex': n - 1,
        'original': original,
        'targetWord': span,
        'variants': variants,
      });
    }
    final list = [...entries]
      ..sort((a, b) => (a['sentenceIndex'] as int).compareTo(b['sentenceIndex'] as int));
    return {'sentenceVariants': list, 'slots': slots, 'questions': const []};
  }

  // ═════════════════════════ 작문 카드 ═════════════════════════

  /// 청크(낱말 카드) → 작문 카드 문항. 카드 하나 = 낱말 하나 = 빈칸 하나. 함정 카드(낱말 하나)는 앱이 검증한 것만 쓴다.
  static List<Map<String, dynamic>> writingCardItems(
    Map<String, dynamic> chunks,
    List<String> sentences,
  ) {
    // 저장된 값도 지금 규칙으로 다시 검증한다 (규칙이 바뀌어도 낡은 함정이 새어 나가지 않게).
    final checked = SentenceDb.parseChunks({'chunks': chunks['chunks']}, sentences);
    final out = <Map<String, dynamic>>[];
    for (final c in (checked['chunks'] as List? ?? const []).whereType<Map>()) {
      final n = (c['n'] as num).toInt();
      final sentence = sentences[n - 1];
      final en = c['en'].toString();
      final i = SentenceDb.indexOfSpan(sentence, en);
      if (i < 0) continue;
      final target = sentence.substring(i, i + en.trim().length);
      final prefix = sentence.substring(0, i).trim();
      final suffix = sentence.substring(i + en.trim().length).trim();
      final cards = [for (final p in (c['parts'] as List)) p.toString()];
      final blanks = List<String>.filled(cards.length, '___').join(' ');
      final hint = c['ko'].toString();
      final display = [
        if (prefix.isNotEmpty) prefix,
        blanks,
        if (suffix.isNotEmpty) suffix,
      ].join(' ');
      final traps = (c['distractors'] as List).whereType<Map>().toList();
      out.add({
        'source_sentence': sentence,
        'prompt_display': '$display\n(힌트) $hint',
        'localized_hint': hint,
        'prefix_en': prefix,
        'suffix_en': suffix,
        'target': target,
        'correct_cards': cards,
        'blank_count': cards.length,
        'distractors': [for (final d in traps) d['text'].toString()],
        'distractor_points': [
          for (final d in traps) {'text': d['text'], 'base': d['base'], 'type': d['type'], 'grammar_point': d['grammar_point']},
        ],
        'explanation': '정답: "$target" ($n번 문장). 함정 카드: ${[for (final d in traps) '${d['text']}←${d['base']}(${d['grammar_point']}: ${d['why']})'].join(', ')}',
        'evidence': [n],
      });
    }
    return out;
  }
}
class _Stmt {
  _Stmt({
    required this.n,
    required this.level,
    required this.text,
    required this.translation,
    required this.explanation,
  });
  final int n;
  final String level;
  final String text;
  final String translation;
  final String explanation;
}