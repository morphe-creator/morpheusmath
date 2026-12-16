import 'dart:math';

import 'package:morpheusmath/features/english/domain/english_ai_json_utils.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_question_builder.dart';

/// 파트 하나의 파싱 결과.
class QuickAiParsedPart {
  const QuickAiParsedPart({this.data, this.problem, this.soft = false});

  final Map<String, dynamic>? data;

  /// 실패 이유(재요청 안내에 쓴다). 성공이면 null.
  final String? problem;

  /// JSON 은 멀쩡하지만 문항 검사에 걸린 경우. 다시 요청하되, 끝내 안 되면 이 [data] 를 쓰고
  /// 조립 단계에서 고치거나 앱이 만든 문항으로 바꾼다.
  final bool soft;

  bool get ok => data != null && problem == null;
}

/// AI 응답 JSON → [QuickAiResult] 조립 + 코드 자동 검수.
///
/// - JSON 앞뒤 설명·코드블록 제거, 일부 키 누락 방어
/// - 객관식 ①~⑤ 정답 위치 균등 재배치 + 해설 속 보기 번호 동기화
/// - 문항 번호 연속 부여, 배점 표기 제거
abstract final class QuickEnglishAiPostProcessor {
  static const markers = QaQuestion.markers;

  // ───────────── 파싱 ─────────────

  static QuickAiParsedPart parsePart(String raw, QuickAiPartSpec spec) {
    if (raw.trim().isEmpty) {
      return const QuickAiParsedPart(problem: '빈 응답');
    }
    final decoded = EnglishAiJsonUtils.decode(raw);
    Map<String, dynamic>? map;
    if (decoded is Map) {
      map = Map<String, dynamic>.from(decoded);
    } else if (decoded is List && spec.requiredKeys.length == 1) {
      map = {spec.requiredKeys.first: decoded};
    }
    if (map == null) {
      return const QuickAiParsedPart(problem: 'JSON 객체를 찾지 못함');
    }
    var obj = map;
    // 흔한 감싸기: {"data": {...}} / {"result": {...}}
    for (final wrap in const ['data', 'result', 'output']) {
      final inner = obj[wrap];
      if (inner is Map &&
          spec.requiredKeys.any((k) => !obj.containsKey(k)) &&
          spec.requiredKeys.every(inner.containsKey)) {
        obj = Map<String, dynamic>.from(inner);
        break;
      }
    }
    final missing = <String>[
      for (final k in spec.requiredKeys)
        if (!_hasContent(obj[k])) k,
    ];
    if (missing.isNotEmpty) {
      return QuickAiParsedPart(problem: '필수 키 누락: ${missing.join(', ')}');
    }
    if (spec.isReading) {
      final want = spec.sentenceEnd - spec.sentenceStart;
      final got = EnglishAiJsonUtils.mapList(obj[spec.requiredKeys.first]).length;
      if (want > 0 && got * 2 < want) {
        return QuickAiParsedPart(problem: '문장 분석이 $want개 중 $got개뿐');
      }
    }
    if (spec.sentences.length >= 2 && obj['questions'] != null) {
      final hard = questionProblems(obj['questions'], spec.sentences, advanced: spec.key == 'advanced');
      if (hard.isNotEmpty) {
        return QuickAiParsedPart(data: obj, problem: '문항 검사 실패 — ${hard.join(' / ')}', soft: true);
      }
    }
    return QuickAiParsedPart(data: obj);
  }

  /// 영어 문항 JSON 을 원문으로 지어 보고, 그대로 쓸 수 없는(hard) 문제만 돌려준다.
  static List<String> questionProblems(dynamic raw, List<String> sentences, {bool advanced = false}) {
    final issues = <QaIssue>[];
    _questions(raw, advanced: advanced, notes: <String>[], sentences: sentences, random: Random(0), issues: issues);
    return [for (final i in issues) if (i.hard) i.toString()];
  }

  // ───────────── 비문학 빠른 분석과 함께 쓰는 공용 해석기 ─────────────

  /// 문항 JSON 목록 → [QaQuestion] (보기 5개 · 정답 번호 검사 포함).
  static List<QaQuestion> parseQuestions(
    dynamic raw, {
    required bool advanced,
    required List<String> notes,
  }) =>
      _questions(raw, advanced: advanced, notes: notes);

  /// 어휘 JSON 목록 → [QaVocab] (중복 제거).
  static List<QaVocab> parseVocab(dynamic raw) => _vocab(raw);

  /// JSON 값을 한 줄 글로(목록이면 쉼표로 이음).
  static String text(dynamic v) => _s(v);

  static bool _hasContent(dynamic v) {
    if (v == null) return false;
    if (v is List) return v.isNotEmpty;
    if (v is Map) return v.isNotEmpty;
    return v.toString().trim().isNotEmpty;
  }

  static String _s(dynamic v) {
    if (v == null) return '';
    if (v is List) return v.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).join(', ');
    return v.toString().trim();
  }

  static final _scoreRe = RegExp(r'\s*[\[(（]\s*\d+(?:\.\d+)?\s*점\s*[\])）]');

  /// [2점] (3점) 같은 배점 표기를 지운다.
  static String stripScore(String text) => text.replaceAll(_scoreRe, '').trim();

  static final _prefixRe = RegExp(r'^\s*(?:\(?[A-Ea-e1-5][.)]|\([A-Ea-e1-5]\))\s+');

  /// 보기 앞 번호(①, A., 1)) 제거. 번호만 있는 보기는 그대로 둔다.
  static String stripChoicePrefix(String raw) {
    var t = raw.trim();
    for (final m in markers) {
      if (t.startsWith(m) && t.length > m.length) {
        return t.substring(m.length).trim();
      }
    }
    final m = _prefixRe.firstMatch(t);
    if (m != null && m.end < t.length) t = t.substring(m.end).trim();
    return t;
  }

  static bool isMarkerOnly(List<String> options) =>
      options.isNotEmpty && options.every((o) => markers.contains(o.trim()));

  /// 지문 표지와 묶여 있거나(①~⑤) 모의고사 고정 순서인(순서 배열) 보기 — 정답 위치를 옮기지 않는다.
  static bool isFixedOptions(List<String> options) =>
      isMarkerOnly(options) ||
      (options.length == 5 && List.generate(5, (i) => options[i] == QuickAiQuestionBuilder.orderOptions[i]).every((e) => e));

  /// "3", "③", "(3)", 3 → 0~4. 실패 시 -1.
  static int parseAnswerIndex(dynamic raw, List<String> options) {
    if (raw is int) return (raw >= 1 && raw <= 5) ? raw - 1 : -1;
    if (raw is num) return parseAnswerIndex(raw.toInt(), options);
    final t = _s(raw);
    if (t.isEmpty) return -1;
    for (var i = 0; i < markers.length; i++) {
      if (t.contains(markers[i])) return i;
    }
    final d = RegExp(r'[1-5]').firstMatch(t);
    if (d != null && t.length <= 6) return int.parse(d.group(0)!) - 1;
    // 보기 본문을 그대로 답으로 쓴 경우
    final idx = options.indexWhere((o) => o.trim() == t);
    return idx;
  }

  // ───────────── 조립 ─────────────

  static QuickAiResult assemble({
    required QuickAiOutputType type,
    required QuickAiLevel level,
    required String title,
    required List<String> sentences,
    required Map<String, Map<String, dynamic>> parts,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final result = QuickAiResult(
      type: type,
      level: level,
      title: title.trim().isEmpty ? 'English Passage' : title.trim(),
      sentences: [
        for (var i = 0; i < sentences.length; i++)
          QaSentence(no: i + 1, en: sentences[i].trim()),
      ],
    );

    _fillReading(result, parts);

    if (type == QuickAiOutputType.problemSet) {
      final v = parts['vocab'] ?? const <String, dynamic>{};
      result.topic = _s(v['topic']);
      result.gist = _s(v['gist']);
      result.suggestedTitle = _s(v['title']);
      for (final f in EnglishAiJsonUtils.mapList(v['flow'])) {
        final stage = _s(f['stage']);
        final content = _s(f['content']);
        if (content.isNotEmpty) result.flow.add(MapEntry(stage, content));
      }
      result.vocab.addAll(_vocab(v['vocab']));
      for (final g in (v['grammarPoints'] is List ? v['grammarPoints'] as List : const [])) {
        final t = g is Map ? _s(g.values.join(' · ')) : _s(g);
        if (t.isNotEmpty) result.grammarPoints.add(t);
      }

      result.questions.addAll(
        _questions(
          parts['questions']?['questions'],
          advanced: false,
          notes: result.notes,
          sentences: sentences,
          random: rnd,
        ),
      );
      final adv = parts['advanced'];
      if (level == QuickAiLevel.high && adv != null) {
        for (final m in EnglishAiJsonUtils.mapList(adv['lexicon'])) {
          final w = _s(m['word']);
          if (w.isEmpty) continue;
          result.lexicon.add(QaLexicon(
            word: w,
            synonyms: _s(m['synonyms']),
            antonyms: _s(m['antonyms']),
            paraphrase: _s(m['paraphrase']),
          ));
        }
        for (final m in EnglishAiJsonUtils.mapList(adv['traps'])) {
          final p = _s(m['point']);
          if (p.isEmpty) continue;
          result.traps.add(QaTrap(point: p, trap: _s(m['trap']), tip: _s(m['tip'])));
        }
        result.advancedQuestions.addAll(
          _questions(adv['questions'], advanced: true, notes: result.notes, sentences: sentences, random: rnd),
        );
      }
      balanceAnswers(result.questions, rnd, notes: result.notes);
      balanceAnswers(result.advancedQuestions, rnd, notes: result.notes);
      numberQuestions(result);
    } else {
      final v = parts['wb_vocab'] ?? const <String, dynamic>{};
      result.vocab.addAll(_vocab(v['vocab']));
      _buildWorkbook(result, parts, rnd);
    }
    return result;
  }

  static void _fillReading(
    QuickAiResult result,
    Map<String, Map<String, dynamic>> parts,
  ) {
    final byNo = <int, Map<String, dynamic>>{};
    for (final entry in parts.entries) {
      if (!entry.key.startsWith('reading')) continue;
      for (final m in EnglishAiJsonUtils.mapList(entry.value['sentences'])) {
        final no = int.tryParse(_s(m['no'])) ?? 0;
        if (no >= 1) byNo[no] = m;
      }
    }
    for (final s in result.sentences) {
      final m = byNo[s.no];
      if (m == null) {
        s.chunked = s.en;
        result.notes.add('${s.no}번 문장 분석 누락 → 원문으로 채움');
        continue;
      }
      final chunked = _s(m['chunked']);
      s.chunked = chunked.isEmpty ? s.en : chunked;
      s.direct = _s(m['direct']);
      s.ko = _s(m['ko']);
      s.tip = _s(m['tip']);
    }
  }

  static List<QaVocab> _vocab(dynamic raw) {
    final out = <QaVocab>[];
    final seen = <String>{};
    for (final m in EnglishAiJsonUtils.mapList(raw)) {
      final w = _s(m['word']);
      if (w.isEmpty || !seen.add(w.toLowerCase())) continue;
      out.add(QaVocab(
        word: w,
        pron: _s(m['pron']),
        pos: _s(m['pos']),
        meaning: _s(m['meaning']),
        tip: _s(m['tip']),
        example: _s(m['example']),
        synonyms: _s(m['synonyms']),
        antonyms: _s(m['antonyms']),
      ));
    }
    return out;
  }

  static List<QaQuestion> _questions(
    dynamic raw, {
    required bool advanced,
    required List<String> notes,
    List<String> sentences = const [],
    Random? random,
    List<QaIssue>? issues,
  }) {
    final rnd = random ?? Random(0);
    final sink = issues ?? <QaIssue>[];
    // 영어 빠른 분석: 원문이 있으면 객관식 지문을 원문 사본으로 다시 짓고 검사한다(비문학은 원문 없음 → 예전 그대로).
    final english = sentences.length >= 2;
    final holes = <(int, String)>[];
    final out = <QaQuestion>[];
    for (final m in EnglishAiJsonUtils.mapList(raw)) {
      var kind = _s(m['kind']).toLowerCase();
      final rawOptions = m['options'] is List
          ? (m['options'] as List).map((e) => _s(e)).where((e) => e.isNotEmpty).toList()
          : <String>[];
      if (kind.isEmpty) kind = rawOptions.length >= 4 ? 'mc' : 'short';
      if (!const {'mc', 'short', 'ox', 'order', 'writing'}.contains(kind)) {
        kind = rawOptions.length >= 4 ? 'mc' : 'writing';
      }
      final stem = stripScore(_s(m['stem']));
      if (stem.isEmpty) continue;
      final section = _s(m['section']).isEmpty
          ? (advanced ? '심화 문제' : '변형 문제')
          : _s(m['section']);
      final q = QaQuestion(
        section: section,
        kind: kind,
        stem: stem,
        passage: stripScore(_s(m['passage'])),
        explanation: _s(m['explanation']),
        advanced: advanced,
      );
      if (english && kind == 'mc') {
        q.type = QuickAiQuestionBuilder.typeOf(m, stem);
        if (q.type == 'insert' || q.type == 'order') {
          // 삽입 · 순서는 앱이 원문으로 전부 짓는다(AI 지문 · 보기 · 정답은 쓰지 않는다).
          var why = _s(m['why']);
          var ok = false;
          if (q.type == 'order') {
            ok = QuickAiQuestionBuilder.buildOrder(q, sentences, rnd, why: why);
          } else {
            final ins = m['insert'];
            var g = (ins is Map ? int.tryParse(_s(ins['sentence'])) ?? 0 : 0) - 1;
            if (g < 1 || g >= sentences.length) {
              sink.add(QaIssue(_cut(stem), '삽입할 문장 번호(insert.sentence)가 없어 앱이 연결어 문장을 골랐음', hard: false));
              g = QuickAiQuestionBuilder.pickInsertSentence(sentences);
              why = '';
            }
            ok = QuickAiQuestionBuilder.buildInsert(q, sentences, g, rnd, why: why);
          }
          if (!ok) {
            sink.add(QaIssue(_cut(stem), '지문이 짧아 ${q.type == 'order' ? '순서' : '삽입'} 문항을 만들 수 없음'));
            holes.add((out.length, section));
            continue;
          }
          out.add(q);
          continue;
        }
      }
      if (kind == 'mc') {
        var opts = rawOptions.map(stripChoicePrefix).toList();
        if (opts.length > 5) opts = opts.sublist(0, 5);
        if (opts.length != 5) {
          notes.add('보기 ${opts.length}개 객관식 제외: ${_cut(stem)}');
          if (english) holes.add((out.length, section));
          continue;
        }
        final idx = parseAnswerIndex(m['answer'] ?? m['answerIndex'], opts);
        if (idx < 0 || idx > 4) {
          notes.add('정답 번호 불명 객관식 제외: ${_cut(stem)}');
          if (english) holes.add((out.length, section));
          continue;
        }
        q.options = opts;
        q.answerIndex = idx;
        q.answer = markers[idx];
        if (english) {
          final built = QuickAiQuestionBuilder.rebuild(q, m, sentences, sink);
          final left = built ? QuickAiQuestionBuilder.check(q, sentences: sentences) : const <String>[];
          for (final e in left) {
            sink.add(QaIssue(_cut(stem), e));
          }
          if (!built || left.isNotEmpty) {
            holes.add((out.length, section));
            continue;
          }
        }
      } else {
        q.answer = _s(m['answer']);
        if (kind == 'ox') {
          final a = q.answer.toUpperCase();
          q.answer = a.contains('X') || a.contains('×') || a.contains('F') ? 'X' : 'O';
        }
      }
      out.add(q);
    }
    if (english) {
      final used = {for (final q in out) q.type};
      var shift = 0;
      for (final (pos, section) in holes) {
        final f = QuickAiQuestionBuilder.fallback(section, used, sentences, rnd, advanced: advanced);
        if (f == null) {
          notes.add('검사를 통과하지 못한 객관식 1개를 뺐음(대신할 문항 없음)');
          continue;
        }
        used.add(f.type);
        out.insert(min(pos + shift, out.length), f);
        shift++;
        notes.add('검사를 통과하지 못한 객관식 → 앱이 원문으로 만든 ${f.type == 'order' ? '글의 순서' : '문장 삽입'} 문항으로 바꿈');
      }
      for (final i in sink) {
        notes.add('문항 검사 · ${i.hard ? '' : '(고침) '}$i');
      }
    }
    return out;
  }

  static String _cut(String s) => s.length > 24 ? '${s.substring(0, 24)}…' : s;

  /// 객관식 정답 위치를 ①~⑤ 고르게 다시 놓는다.
  ///
  /// 번호만 있는 보기(밑줄·삽입 문항)는 지문 표지와 묶여 있어 옮기지 않고,
  /// 그 정답도 개수 세기에 넣는다. 해설 속 ①~⑤도 같은 순열로 바꾼다.
  static void balanceAnswers(
    List<QaQuestion> questions,
    Random random, {
    List<String>? notes,
  }) {
    final mcs = questions.where((q) => q.isMc && q.options.length == 5).toList();
    if (mcs.isEmpty) return;
    final counts = List<int>.filled(5, 0);
    for (final q in mcs) {
      if (isFixedOptions(q.options)) counts[q.answerIndex]++;
    }
    int? prev;
    for (final q in mcs) {
      if (isFixedOptions(q.options)) {
        prev = q.answerIndex;
        continue;
      }
      final minCount = counts.reduce(min);
      var candidates = [
        for (var i = 0; i < 5; i++)
          if (counts[i] == minCount) i,
      ];
      if (candidates.length > 1 && prev != null) {
        final noRepeat = candidates.where((c) => c != prev).toList();
        if (noRepeat.isNotEmpty) candidates = noRepeat;
      }
      final target = candidates[random.nextInt(candidates.length)];
      if (target != q.answerIndex) {
        _moveAnswer(q, target);
        notes?.add('정답 위치 재배치 → ${markers[target]}: ${_cut(q.stem)}');
      }
      counts[target]++;
      prev = target;
    }
  }

  static void _moveAnswer(QaQuestion q, int target) {
    final old = q.answerIndex;
    final correct = q.options[old];
    final othersIdx = [for (var i = 0; i < 5; i++) if (i != old) i];
    final newOrder = <int>[...othersIdx]..insert(target, old);
    // newOrder[newPos] = oldPos
    final oldToNew = List<int>.filled(5, 0);
    for (var n = 0; n < 5; n++) {
      oldToNew[newOrder[n]] = n;
    }
    q.options = [for (final o in newOrder) q.options[o]];
    assert(q.options[target] == correct);
    q.answerIndex = target;
    q.answer = markers[target];
    q.explanation = remapMarkers(q.explanation, oldToNew);
  }

  /// 해설 속 ①~⑤를 [oldToNew] 순열대로 바꾼다(동시 치환).
  static String remapMarkers(String text, List<int> oldToNew) {
    if (text.isEmpty) return text;
    final buf = StringBuffer();
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      final i = markers.indexOf(ch);
      buf.write(i >= 0 ? markers[oldToNew[i]] : ch);
    }
    return buf.toString();
  }

  /// 기본 → 심화 순서로 1번부터 이어서 번호를 붙인다.
  static void numberQuestions(QuickAiResult result) {
    var n = 1;
    for (final q in result.allQuestions) {
      q.number = n++;
    }
  }

  /// 어순 배열 덩어리를 섞는다(원래 순서와 같으면 다시 섞는다).
  static List<String> shuffleChunks(List<String> chunks, Random random) {
    final list = [...chunks];
    if (list.length < 2) return list;
    for (var attempt = 0; attempt < 8; attempt++) {
      list.shuffle(random);
      var same = true;
      for (var i = 0; i < list.length; i++) {
        if (list[i] != chunks[i]) {
          same = false;
          break;
        }
      }
      if (!same) return list;
    }
    return [...chunks.sublist(1), chunks.first];
  }

  // ───────────── 워크북 ─────────────

  static String step5Title(QuickAiLevel level) => level == QuickAiLevel.low
      ? '내용 일치 O/X 점검'
      : '어법·어휘 오류 찾아 고치기';

  static void _buildWorkbook(
    QuickAiResult result,
    Map<String, Map<String, dynamic>> parts,
    Random rnd,
  ) {
    final level = result.level;
    final drill = parts['wb_drill'] ?? const <String, dynamic>{};
    final build = parts['wb_build'] ?? const <String, dynamic>{};

    QaWorkbookStep step(int n, String title, String inst, List<QaWorkbookItem> items) {
      for (var i = 0; i < items.length; i++) {
        items[i].number = i + 1;
      }
      return QaWorkbookStep(step: n, title: title, instruction: inst, items: items);
    }

    List<QaWorkbookItem> simple(dynamic raw, {bool ox = false}) => [
          for (final m in EnglishAiJsonUtils.mapList(raw))
            if (stripScore(_s(m['text'])).isNotEmpty)
              QaWorkbookItem(
                prompt: stripScore(_s(m['text'])),
                answer: ox
                    ? (_s(m['answer']).toUpperCase().contains('X') ? 'X' : 'O')
                    : _s(m['answer']),
                explanation: _s(m['explanation']),
              ),
        ];

    result.workbookSteps
      ..add(step(
        1,
        '본문 한줄 해석',
        '끊어 읽기(/) 순서대로 직독직해를 확인한 뒤, 해석 칸을 가리고 소리 내어 해석해 보세요.',
        [
          for (final s in result.sentences)
            QaWorkbookItem(prompt: s.chunked, sub: s.direct, answer: s.ko),
        ],
      ))
      ..add(step(
        2,
        '핵심 단어·숙어 테스트',
        '왼쪽은 영어 → 우리말, 오른쪽은 우리말 → 영어로 직접 써 보세요.',
        [
          for (final v in result.vocab)
            QaWorkbookItem(prompt: v.word, sub: v.synonyms, answer: v.meaning),
        ],
      ))
      ..add(step(
        3,
        '본문 빈칸 채우기',
        switch (level) {
          QuickAiLevel.low => '첫 글자 힌트를 보고 빈칸에 알맞은 단어를 쓰세요.',
          QuickAiLevel.mid => '본문의 핵심 어휘·문법 표현을 빈칸에 쓰세요.',
          QuickAiLevel.high => '빈칸에 들어갈 구문·절을 본문 그대로 쓰세요.',
        },
        simple(drill['step3']),
      ))
      ..add(step(
        4,
        '어법·어휘 양자택일',
        '[A / B] 중 문맥과 어법에 맞는 것을 골라 ○ 하세요.',
        simple(drill['step4']),
      ))
      ..add(step(
        5,
        step5Title(level),
        level == QuickAiLevel.low
            ? '본문 내용과 일치하면 O, 일치하지 않으면 X에 ○ 하세요.'
            : level == QuickAiLevel.mid
                ? '각 문장에서 어법·어휘상 틀린 부분 하나를 찾아 밑줄 긋고 바르게 고치세요.'
                : '틀린 부분을 모두 찾아 고치세요. 틀린 곳이 없으면 "없음"이라고 쓰세요.',
        simple(drill['step5'], ox: level == QuickAiLevel.low),
      ));

    final s6 = <QaWorkbookItem>[];
    for (final m in EnglishAiJsonUtils.mapList(build['step6'])) {
      final chunks = m['chunks'] is List
          ? (m['chunks'] as List).map(_s).where((e) => e.isNotEmpty).toList()
          : <String>[];
      final answer = _s(m['answer']);
      if (chunks.length < 2 || answer.isEmpty) continue;
      s6.add(QaWorkbookItem(
        prompt: _s(m['ko']),
        sub: _s(m['condition']),
        chunks: shuffleChunks(chunks, rnd),
        answer: answer,
      ));
    }
    result.workbookSteps
      ..add(step(
        6,
        '핵심 문장 어순 배열',
        switch (level) {
          QuickAiLevel.low => '우리말에 맞게 덩어리(3~4개)를 바르게 배열하세요.',
          QuickAiLevel.mid => '우리말에 맞게 덩어리(5~7개)를 바르게 배열하세요.',
          QuickAiLevel.high => '우리말에 맞게 단어를 배열하세요. 조건이 있으면 어형을 바꾸세요.',
        },
        s6,
      ))
      ..add(step(
        7,
        '핵심 문장 통영작',
        '우리말 해석을 보고 본문 문장을 영어로 완성하세요.',
        [
          for (final m in EnglishAiJsonUtils.mapList(build['step7']))
            if (_s(m['ko']).isNotEmpty && _s(m['answer']).isNotEmpty)
              QaWorkbookItem(
                prompt: _s(m['ko']),
                sub: _s(m['hint']),
                answer: _s(m['answer']),
              ),
        ],
      ));
  }
}
