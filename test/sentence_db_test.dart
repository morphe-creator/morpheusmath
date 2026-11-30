import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/services/passage_typo_fix.dart';
import 'package:morpheusmath/features/english/domain/answer_balancer.dart';
import 'package:morpheusmath/features/english/domain/ai_problem_bank_utils.dart';
import 'package:morpheusmath/features/english/domain/grammar_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/irrelevant_quiz_builder.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_materializer.dart';
import 'package:morpheusmath/features/english/domain/vocab_transform_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/vocab_underline_n_builder.dart';
import 'package:morpheusmath/features/english/domain/writing_card_quiz_utils.dart';
import 'package:morpheusmath/features/english/domain/writing_card_rules.dart';

import 'fixtures/real_chunk_responses.dart';
import 'fixtures/sentence_db_fake_ai.dart';

Map<String, dynamic> _fullDb() {
  var db = <String, dynamic>{};
  final raws = {
    SentenceDb.secContent: fakeContentJson,
    SentenceDb.secTitles: fakeTitlesJson,
    SentenceDb.secGrammar: fakeGrammarJson,
    SentenceDb.secVocab: fakeVocabJson,
    SentenceDb.secUnrelated: fakeUnrelatedJson,
    SentenceDb.secChunks: fakeChunksJson,
  };
  for (final e in raws.entries) {
    final p = SentenceDbFetch.parse(e.key, e.value, fixtureSentences, db: db);
    expect(p, isNotNull, reason: 'section ${e.key} should parse');
    db = SentenceDb.withSection(db, fixtureSentences, e.key, p!);
  }
  return db;
}

List<int> _positions(List<Map<String, dynamic>> qs) =>
    [for (final q in qs) (q['correctIndex'] as num).toInt()];

void main() {
  late final Map<String, dynamic> db;
  setUpAll(() {
    db = _fullDb();
  });

  group('오타 자동 교정', () {
    test('명백한 오타(복수형)는 고치고 원래→수정 기록을 남긴다', () {
      const passage = 'We want these neighbourhood more green. Parks help a lot.';
      final (text, fixes) = PassageTypoFixUtils.apply(passage, [
        {'original': 'these neighbourhood', 'fixed': 'these neighbourhoods', 'reason': '복수형', 'confidence': 'high'},
      ]);
      expect(text, contains('these neighbourhoods more green'));
      expect(fixes, hasLength(1));
      expect(fixes.first.original, 'these neighbourhood');
      expect(fixes.first.fixed, 'these neighbourhoods');
      expect(PassageTypoFixUtils.summary(fixes), contains('→'));
      expect(PassageTypoFix.fromJson(fixes.first.toJson())!.fixed, 'these neighbourhoods');
    });

    test('의미·문체가 바뀌는 수정, 확신 낮음, 여러 곳 일치는 고치지 않는다', () {
      const passage = 'The big dog ran home. The big dog sat.';
      final (t1, f1) = PassageTypoFixUtils.apply(passage, [
        {'original': 'big', 'fixed': 'large', 'reason': '문체', 'confidence': 'high'},
      ]);
      expect(t1, passage);
      expect(f1, isEmpty);
      final (t2, f2) = PassageTypoFixUtils.apply('I like teh music.', [
        {'original': 'teh', 'fixed': 'the', 'confidence': 'low'},
      ]);
      expect(t2, 'I like teh music.');
      expect(f2, isEmpty);
      final (t3, f3) = PassageTypoFixUtils.apply(passage, [
        {'original': 'dog', 'fixed': 'dig', 'confidence': 'high'},
      ]);
      expect(t3, passage, reason: 'dog appears twice -> ambiguous -> untouched');
      expect(f3, isEmpty);
    });

    test('AI가 이미 고쳐서 보낸 본문은 기록만 남긴다', () {
      final (text, fixes) = PassageTypoFixUtils.apply('I like the music.', [
        {'original': 'teh', 'fixed': 'the', 'confidence': 'high'},
      ]);
      expect(text, 'I like the music.');
      expect(fixes, hasLength(1));
    });
  });

  group('DB 검증기 (잘못된 항목은 버린다)', () {
    test('원문에 없는 span은 거절, 범위 밖 번호는 span이 한 문장에만 있으면 그 문장 번호로 바로잡는다', () {
      final r = SentenceDb.parseGrammar({
        'slots': [
          {'n': 2, 'gid': 'G07', 'span': 'not in the sentence', 'correct': 'not in the sentence', 'wrong': [{'text': 'x', 'type': 't'}]},
          {'n': 99, 'gid': 'G07', 'span': 'that residents can harvest', 'correct': 'that residents can harvest', 'wrong': [{'text': 'what residents can harvest', 'type': 't'}]},
        ],
      }, fixtureSentences);
      expect(r['kept'], 1);
      expect(r['rejected'], 1);
      expect(((r['slots'] as List).single as Map)['n'], 2);
    });

    test('허용 목록 밖 gid와 의심 문장 슬롯은 거절', () {
      final r = SentenceDb.parseGrammar({
        'slots': [
          {'n': 2, 'gid': 'G99', 'span': 'that residents can harvest', 'correct': 'that residents can harvest', 'wrong': [{'text': 'what residents can harvest', 'type': 't'}]},
          {'n': 3, 'gid': 'G01', 'span': 'Neighbors who work together often develop', 'correct': 'Neighbors who work together often develop', 'wrong': [{'text': 'Neighbors who work together often develops', 'type': 't'}]},
        ],
        'suspicious': [3],
      }, fixtureSentences);
      expect(r['kept'], 0);
      expect(r['suspicious'], [3]);
    });

    test('정답과 같은 wrong, 무관 문장이 지문과 겹치면 거절', () {
      final g = SentenceDb.parseGrammar({
        'slots': [
          {'n': 2, 'gid': 'G07', 'span': 'that residents can harvest', 'correct': 'that residents can harvest', 'wrong': [{'text': 'that residents can harvest', 'type': 't'}]},
        ],
      }, fixtureSentences);
      expect(g['kept'], 0);
      final u = SentenceDb.parseUnrelated({
        'keys': [
          {'n': 2, 'similar': ['Fresh vegetables from the gardens are shared among nearby families.', 'Residents pick tomatoes from the community plots every week.'], 'unrelated': ['Urban gardens provide fresh vegetables that residents harvest during summer.']},
        ],
      }, fixtureSentences);
      expect(u['kept'], 0, reason: 'unrelated sentence overlaps the passage');
    });

    test('핵심 문장은 최대 10개로 제한', () {
      final keys = [
        for (var i = 1; i <= 8; i++)
          {
            'n': i,
            'similar': ['Local volunteers share harvest tips on weekends in the garden.', 'Community members exchange seeds and tools at the garden gate.'],
            'unrelated': ['Penguins huddle together to survive freezing polar winds.'],
          },
      ];
      final r = SentenceDb.parseUnrelated({'keys': keys}, fixtureSentences);
      expect((r['keys'] as List).length, lessThanOrEqualTo(10));
    });
  });

  group('답 위치·O/X 균형', () {
    test('positions: 위치가 고르게 분산되고 같은 번호가 3번 이상 연속하지 않는다', () {
      for (final count in [5, 8, 10, 15, 20]) {
        for (var seed = 0; seed < 25; seed++) {
          final p = AnswerBalancer.positions(count, seed: seed);
          expect(p, hasLength(count));
          final counts = List<int>.filled(5, 0);
          for (final x in p) {
            counts[x]++;
          }
          final spread = counts.reduce((a, b) => a > b ? a : b) - counts.reduce((a, b) => a < b ? a : b);
          expect(spread, lessThanOrEqualTo(1), reason: 'count=$count seed=$seed $p');
          for (var i = 2; i < p.length; i++) {
            expect(p[i] == p[i - 1] && p[i] == p[i - 2], isFalse, reason: '3 in a row: $p');
          }
        }
      }
    });

    test('O/X: 비율 40~60%, OXOX 같은 규칙 패턴 없음', () {
      for (final good in [3, 6, 10, 14]) {
        for (final bad in [4, 8, 12, 20]) {
          for (var seed = 0; seed < 30; seed++) {
            final mixed = AnswerBalancer.mixTf<int>(
              List<int>.generate(good, (i) => i),
              List<int>.generate(bad, (i) => 100 + i),
              seed: seed,
            );
            final seq = [for (final m in mixed) m.$2];
            if (seq.length < 4) continue;
            final ratio = AnswerBalancer.trueRatio(seq);
            expect(ratio, inInclusiveRange(0.4, 0.6), reason: 'good=$good bad=$bad seed=$seed ratio=$ratio');
            expect(AnswerBalancer.isRegularPattern(seq), isFalse, reason: 'regular pattern: $seq');
          }
        }
      }
    });

    test('isRegularPattern은 OXOX·OOXX·정렬 패턴을 잡는다', () {
      expect(AnswerBalancer.isRegularPattern([true, false, true, false, true, false]), isTrue);
      expect(AnswerBalancer.isRegularPattern([true, true, false, false, true, true, false, false]), isTrue);
      expect(AnswerBalancer.isRegularPattern([true, true, true, true, false, false, false, false]), isTrue);
      expect(AnswerBalancer.isRegularPattern([true, false, false, true, false, true, true, false]), isFalse);
    });
  });

  group('내용 일치 (문장별 4단계 DB)', () {
    for (final isKo in [true, false]) {
      for (final diff in ProblemDifficulty.values) {
        test('정답 1개·위치 균형·근거 번호 유효 (ko=$isKo, $diff)', () {
          final bank = SentenceDbBuilders.contentBank(
            SentenceDb.section(db, SentenceDb.secContent)!,
            fixtureSentences,
            isKorean: isKo,
            difficulty: diff,
            seed: 11,
            questionCount: 6,
          );
          final qs = (bank['questions'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
          expect(qs.length, greaterThanOrEqualTo(4));
          for (final q in qs) {
            final options = (q['options'] as List).cast<String>();
            expect(options.length, 5);
            expect(options.toSet().length, 5, reason: 'options must be distinct');
            final ci = q['correctIndex'] as int;
            expect(ci, inInclusiveRange(0, 4));
            final ev = (q['evidence'] as List).cast<int>();
            expect(ev, isNotEmpty);
            for (final n in ev) {
              expect(n, inInclusiveRange(1, fixtureSentences.length));
            }
          }
          final counts = List<int>.filled(5, 0);
          for (final p in _positions(qs)) {
            counts[p]++;
          }
          expect(counts.reduce((a, b) => a > b ? a : b), lessThanOrEqualTo((qs.length / 5).ceil() + 1));
        });
      }
    }

    test('고난도는 같은 주제의 변형(ontopic) 오답을 쓴다', () {
      final bank = SentenceDbBuilders.contentBank(
        SentenceDb.section(db, SentenceDb.secContent)!,
        fixtureSentences,
        isKorean: false,
        difficulty: ProblemDifficulty.high,
        seed: 3,
        questionCount: 6,
      );
      final levels = [
        for (final m in (bank['incorrect'] as List).whereType<Map>()) m['level'],
      ];
      expect(levels, contains('ontopic'));
      expect(levels, contains('lexswap'));
      expect(levels, contains('different'));
    });

    test('내용 일치 O/X: 비율 40~60%, 같은 문장의 원문·변형을 한 번에 섞지 않음', () {
      final bank = SentenceDbBuilders.contentBank(
        SentenceDb.section(db, SentenceDb.secContent)!,
        fixtureSentences,
        isKorean: false,
        seed: 5,
      );
      final tf = SentenceDbBuilders.contentTf(bank, seed: 5);
      expect(tf, isNotEmpty);
      final ratio = AnswerBalancer.trueRatio([for (final t in tf) t.$2]);
      expect(ratio, inInclusiveRange(0.4, 0.6));
      expect(AnswerBalancer.isRegularPattern([for (final t in tf) t.$2]), isFalse);
    });
  });

  group('주제 찾기 (제목 후보 DB)', () {
    test('정답 1개, main 제목은 오답으로 쓰이지 않고, O/X 균형', () {
      final bank = SentenceDbMaterializer.bank('title_en', db, fixtureSentences, seed: 9) as Map<String, dynamic>;
      final mains = {
        for (final t in (SentenceDb.section(db, SentenceDb.secTitles)!['titles'] as List).whereType<Map>())
          if (t['role'] == 'main') t['en'].toString(),
      };
      final qs = (bank['questions'] as List).whereType<Map>().toList();
      expect(qs, isNotEmpty);
      for (final q in qs) {
        final options = (q['options'] as List).cast<String>();
        final ci = q['correctIndex'] as int;
        expect(mains.contains(options[ci]), isTrue);
        for (var i = 0; i < options.length; i++) {
          if (i != ci) expect(mains.contains(options[i]), isFalse, reason: 'a main title leaked as a distractor');
        }
      }
      final tf = SentenceDbBuilders.titleTf(bank, seed: 2);
      final seq = [for (final t in tf) t.$2];
      expect(AnswerBalancer.trueRatio(seq), inInclusiveRange(0.4, 0.6));
      expect(AnswerBalancer.isRegularPattern(seq), isFalse);
    });
  });

  group('문법 (슬롯 DB → 문자열 치환)', () {
    test('원문을 치환해 만든 문장이 원문과 다르고, 정답은 틀린 곳 1개', () {
      final bank = SentenceDbMaterializer.bank('grammar', db, fixtureSentences, seed: 4);
      expect(GrammarQuizUtils.hasBankData(bank, fixtureSentences), isTrue);
      final qs = GrammarQuizUtils.buildQuestions(fixtureSentences, bank, maxCount: 4);
      expect(qs, isNotEmpty);
      for (final q in qs) {
        expect((q['options'] as List).length, 5);
        expect(q['correctIndex'], inInclusiveRange(0, 4));
        final shown = q['displayPassage'].toString();
        // 표시된 문장 중 하나라도 원문 그대로가 아닌 틀린 문장이 있어야 한다.
        final wrongForms = ['what residents', 'develops', 'come from', 'converting', 'show what', 'remain the', 'could transforming'];
        expect(wrongForms.any(shown.contains), isTrue, reason: shown);
      }
      expect(_positions(qs).toSet().length, greaterThan(1));
    });

    test('의심 문장(suspicious)은 슬롯이 버려지고 skipSentences에 기록', () {
      final g = SentenceDb.parseGrammar({
        'slots': [
          {'n': 2, 'gid': 'G07', 'span': 'that residents can harvest', 'correct': 'that residents can harvest', 'wrong': [{'text': 'what residents can harvest', 'type': 't'}]},
        ],
        'suspicious': [{'n': 4, 'reason': 'typo?'}],
      }, fixtureSentences);
      expect(g['suspicious'], [4]);
      final bank = SentenceDbBuilders.grammarBank(g, fixtureSentences);
      expect(bank['skipSentences'], [3]);
    });
  });

  group('어휘 (문장당 2~3개 반의어 슬롯)', () {
    test('문장당 슬롯 3개까지 허용, 4번째는 거절', () {
      final spans = ['Urban', 'gardens', 'popular', 'increasingly'];
      final r = SentenceDb.parseVocab({
        'slots': [
          for (final s in spans)
            {
              'n': 1,
              'span': s,
              'pos': 'adj',
              'synonyms': [{'text': 'x$s', 'ko': 'k'}],
              'antonym': {'text': 'y$s', 'ko': 'k'},
            },
        ],
      }, fixtureSentences);
      expect(r['kept'], 3);
    });

    test('프롬프트가 문장당 2~3개 반의어 슬롯을 요청한다', () {
      final p = SentenceDbFetch.prompt(SentenceDb.secVocab, fixtureSentences);
      expect(p, contains('2~3개'));
      expect(p, contains('반의어'));
    });

    test('문장 수가 충분하면 문장별 방식: 정답(반의어) 1개, 위치 균형, 같은 문장도 다른 슬롯을 돌려 쓴다', () {
      final bank = SentenceDbMaterializer.bank('vocab_transform', db, fixtureSentences);
      expect((bank['sentenceVariants'] as List).length, greaterThan(fixtureSentences.length));
      final qs = VocabTransformQuizUtils.buildQuestions(fixtureSentences, bank, maxCount: 4);
      expect(qs.length, greaterThanOrEqualTo(3));
      for (final q in qs) {
        expect(q['mode'], isNull);
        expect((q['options'] as List).length, 5);
        final underlined = [for (final s in (q['passageSpans'] as List).whereType<Map>()) if (s['u'] == true) s];
        expect(underlined.length, 5);
      }
      final targetSets = {
        for (final q in qs) [for (final s in (q['passageSpans'] as List).whereType<Map>()) if (s['u'] == true) s['t']].join('|'),
      };
      expect(targetSets.length, greaterThan(1), reason: 'different slots/windows per question');
    });

    test('아주 짧은 지문(3문장)은 「밑줄 N개」로 보충: 한 지문에 밑줄 5개, 틀린 것 1개', () {
      final bank = SentenceDbMaterializer.bank('vocab_transform', db, fixtureSentences);
      final short = fixtureSentences.take(3).toList();
      final qs = VocabTransformQuizUtils.buildQuestions(short, bank, maxCount: 3);
      expect(qs, isNotEmpty);
      for (final q in qs) {
        expect(q['mode'], 'underline_n');
        expect((q['options'] as List).length, VocabUnderlineNBuilder.underlineCount);
        final spans = (q['passageSpans'] as List).whereType<Map>().toList();
        expect(spans.where((s) => s['u'] == true).length, VocabUnderlineNBuilder.underlineCount);
      }
    });
  });

  group('작문 카드 (낱말 카드)', () {
    const father = 'He is a good father to his children.';
    final fatherCards = ['He', 'is', 'a', 'good', 'father', 'to', 'his', 'children'];

    Map<String, dynamic> parse1(
      String sentence,
      List<String> parts,
      List<Map<String, dynamic>> traps, {
      List<String>? log,
      bool? orderFixed,
    }) =>
        SentenceDb.parseChunks({
          'chunks': [
            {'n': 1, 'parts': parts, 'ko': '힌트', 'order_fixed': orderFixed ?? true, 'distractors': traps},
          ],
        }, [sentence], log: log);

    TrapVerdict chk(List<String> parts, int i, String trap, {String? type, String prefix = ''}) =>
        WritingCardRules.trapCheck(
          parts: parts,
          baseIdx: i,
          trap: trap,
          aiType: type,
          sentence: '$prefix ${parts.join(' ')}'.trim(),
          prefix: prefix,
        );

    test('father 예시: 카드는 관사까지 낱말 하나씩 8개, 함정은 낱말 하나 + grammar_point', () {
      final log = <String>[];
      final r = parse1(father, fatherCards, [
        {'text': 'were', 'base': 'is', 'type': '수일치', 'grammar_point': '주어-동사 수일치'},
        {'text': 'an', 'base': 'a', 'type': '관사', 'grammar_point': '관사 a/an'},
        {'text': 'child', 'base': 'children', 'type': '수일치', 'grammar_point': '명사 수'},
        {'text': 'mother', 'base': 'father', 'type': '단어오용', 'grammar_point': '다른 의미'},
        {'text': 'for', 'base': 'to', 'type': '전치사', 'grammar_point': '전치사'},
      ], log: log);
      expect(r['kept'], 1, reason: log.join('\n'));
      final it = (r['chunks'] as List).cast<Map>().single;
      expect(it['parts'], fatherCards); // 관사 a 도 카드 하나, 마침표는 카드에 붙지 않는다
      expect(it['en'], 'He is a good father to his children');
      final traps = (it['distractors'] as List).cast<Map>();
      expect(traps.map((d) => d['text']).toList(), ['were', 'an', 'mother']); // 문법 먼저, 의미 함정은 마지막 1개
      expect(traps.every((d) => WritingCardRules.words(d['text'].toString()).length == 1), isTrue);
      expect(traps.every((d) => d['grammar_point'].toString().isNotEmpty), isTrue);
      expect(traps.firstWhere((d) => d['text'] == 'were')['base'], 'is');
      // 증명할 수 없는 child(his child 도 맞는 문장), 짝이 아닌 for 는 이유와 함께 버려진다.
      expect(log.any((l) => l.contains('"child"') && l.contains('분명히 틀렸다고 확인할 수 없는')), isTrue, reason: log.join('\n'));
      expect(log.any((l) => l.contains('"for"') && l.contains('제외')), isTrue);
    });

    test('카드 세는 기준: 공백 단위 낱말 1개 = 카드 1개, 바깥 구두점은 뗀다, 낱말 안 아포스트로피·하이픈·슬래시는 유지', () {
      final t = WritingCardRules.sentenceTokens("Don't stop, low-income families and/or (very) poor.");
      expect([for (final x in t) x.card], ["Don't", 'stop', 'low-income', 'families', 'and/or', 'very', 'poor']);
      expect(t[1].breakAfter, isTrue); // 쉼표 → 이어지지 않음
      expect(t[5].breakBefore, isTrue); // 괄호 → 이어지지 않음
      final s = "Don't stop, low-income families and/or (very) poor.";
      expect(s.substring(t.last.cs, t.last.ce), 'poor');
      // 정답 비교는 카드를 공백으로 이은 것과 원문 구간(구두점 무시)으로 한다.
      expect(WritingCardQuizUtils.answersMatch(fatherCards.join(' '), 'He is a good father to his children.'), isTrue);
    });

    test('카드 개수: 6~15개만, 낱말 하나가 아닌 카드·끝이 덜 끝난 구는 거절', () {
      expect(WritingCardRules.wordCardsProblem(fatherCards), isNull);
      expect(WritingCardRules.wordCardsProblem(['He', 'is', 'a', 'good', 'father']), contains('5개'));
      expect(WritingCardRules.wordCardsProblem([for (var i = 0; i < 16; i++) 'word$i']), contains('16개'));
      expect(WritingCardRules.wordCardsProblem(['He', 'is', 'a', 'good father', 'to', 'his']), contains('낱말 하나가 아님'));
      expect(WritingCardRules.wordCardsProblem(['He', 'is', 'a', 'good', 'father', 'to', 'the']), contains('끝'));
      expect(WritingCardRules.wordCardsProblem(['benefit', 'from', 'the', 'new', 'park', 'access', 'to']), isNull); // 짝 전치사로 끝나는 구는 허용
    });

    test('정답 순서가 하나가 아닌 구성은 거절: 옮길 수 있는 부사, A or B 나열, 이웃한 전치사구', () {
      expect(WritingCardRules.orderProblem(fatherCards), isNull);
      expect(WritingCardRules.orderProblem(['the', 'residents', 'may', 'only', 'be', 'able', 'to', 'live']), contains('부사'));
      expect(WritingCardRules.orderProblem(['the', 'exclusion', 'or', 'displacement', 'of', 'the', 'poor']), contains('나열'));
      expect(WritingCardRules.orderProblem(['people', 'live', 'in', 'cities', 'during', 'the', 'summer']), contains('전치사구'));
      expect(WritingCardRules.orderProblem(['plants', 'in', 'crowded', 'areas', 'can', 'reduce', 'the', 'temperature', 'of', 'buildings']), isNull);
    });

    test('파서: 범위 안 쉼표·카드 5개·카드 16개·order_fixed=false 는 이유와 함께 버린다', () {
      final log = <String>[];
      var r = SentenceDb.parseChunks({
        'chunks': [
          {'n': 1, 'parts': ['The', 'creation', 'of', 'new', 'high-quality', 'green', 'spaces'], 'ko': 'k', 'distractors': []},
        ],
      }, ['The creation of new, high-quality green spaces can increase attractiveness.'], log: log);
      expect(r['kept'], 0);
      expect(log.single, contains('구두점'));
      log.clear();
      r = parse1(father, ['He', 'is', 'a', 'good', 'father'], [], log: log);
      expect(r['kept'], 0);
      expect(log.single, contains('5개'));
      log.clear();
      r = parse1(father, fatherCards, [{'text': 'were', 'base': 'is', 'type': '수일치'}], orderFixed: false, log: log);
      expect(r['kept'], 0);
      expect(log.single, contains('order_fixed'));
    });

    test('파서: 증명된 문법 함정이 하나도 없으면(의미 함정만) 버리고, 의미 함정은 1개까지', () {
      final log = <String>[];
      var r = parse1(father, fatherCards, [
        {'text': 'mother', 'base': 'father', 'type': '단어오용'},
        {'text': 'child', 'base': 'children', 'type': '수일치'},
      ], log: log);
      expect(r['kept'], 0);
      expect(log.last, contains('증명된 문법 함정이 없음'));
      r = parse1(father, fatherCards, [
        {'text': 'were', 'base': 'is', 'type': '수일치'},
        {'text': 'mother', 'base': 'father', 'type': '단어오용'},
        {'text': 'brother', 'base': 'father', 'type': '단어오용'},
      ], log: log);
      final traps = ((r['chunks'] as List).single['distractors'] as List).cast<Map>();
      expect(traps.where((d) => d['type'] == '단어오용').length, 1);
    });

    test('구 단위 응답 살리기: 구로 나눈 parts 는 낱말로 쪼개고, 구 함정에서 바뀐 낱말 하나를 함정으로 쓴다', () {
      final log = <String>[];
      final r = parse1(
        'Studies show that plants in crowded areas can reduce the temperature of nearby buildings.',
        ['plants in crowded areas', 'can reduce', 'the temperature', 'of nearby buildings'],
        [
          {'text': 'can reduces', 'base': 'can reduce', 'type': '동사형태', 'why': 'x'},
          {'text': 'can reducing', 'base': 'can reduce', 'type': '동사형태', 'why': 'x'},
          {'text': 'on crowded areas', 'base': 'in crowded areas', 'type': '전치사', 'why': 'x'},
          {'text': 'a temperature', 'base': 'the temperature', 'type': '관사', 'why': 'x'},
        ],
        log: log,
      );
      expect(r['kept'], 1, reason: log.join('\n'));
      final it = (r['chunks'] as List).single as Map;
      expect(it['parts'], ['plants', 'in', 'crowded', 'areas', 'can', 'reduce', 'the', 'temperature', 'of', 'nearby', 'buildings']);
      final traps = (it['distractors'] as List).cast<Map>();
      expect(traps.map((d) => d['text']).toList(), ['reduces', 'reducing']); // 낱말 하나
      expect(traps.every((d) => d['base'] == 'reduce'), isTrue);
      expect(traps.first['grammar_point'], contains('동사원형'));
      expect(log.where((l) => l.contains('"on crowded areas"')).single, contains('제외')); // in→on 은 맞을 수 있다
    });

    test('낱말 함정 증명 규칙: 수일치, 짝 전치사, to부정사·동명사, 조동사+be, 관계사, a/an', () {
      // 수일치
      expect(chk(fatherCards, 1, 'were').kind, '수일치');
      expect(chk(['This', 'results', 'in', 'the', 'exclusion', 'of', 'residents'], 1, 'result', prefix: '').problem, isNull);
      expect(chk(['people', 'who', 'were', 'intended', 'to', 'benefit', 'from'], 2, 'was').point, contains('관계절'));
      expect(chk(['neighbors', 'who', 'work', 'together', 'often', 'develop', 'friendships'], 2, 'works').problem, isNull);
      // 수가 모호한 주어/가정법은 증명하지 않는다
      expect(chk(['the', 'data', 'are', 'clear', 'and', 'simple', 'enough'], 2, 'is').problem, isNotNull);
      expect(chk(['I', 'were', 'rich', 'enough', 'to', 'buy', 'it'], 1, 'was', prefix: 'If').problem, isNotNull);
      // 전치사 짝
      expect(chk(['to', 'benefit', 'from', 'the', 'services', 'in', 'parks'], 2, 'of').point, contains('전치사 짝'));
      expect(chk(['people', 'depend', 'on', 'green', 'spaces', 'for', 'rest'], 2, 'of').problem, isNull);
      expect(chk(['people', 'live', 'in', 'green', 'spaces', 'near', 'rivers'], 2, 'on').problem, isNotNull); // 바꿔도 되는 전치사
      expect(chk(fatherCards, 5, 'for').problem, isNotNull);
      // to부정사/동명사, 조동사
      expect(chk(['afford', 'to', 'live', 'in', 'a', 'similar', 'area'], 2, 'living', prefix: 'may be able to').kind, '동사형태');
      expect(chk(['can', 'reduce', 'the', 'temperature', 'of', 'nearby', 'buildings'], 1, 'reduces').kind, '동사형태');
      expect(chk(['it', 'may', 'be', 'too', 'late', 'to', 'act'], 2, 'is').problem, isNull);
      expect(chk(['have', 'been', 'promoted', 'as', 'improving', 'the', 'wellbeing'], 4, 'improve', prefix: 'projects').point, contains('동명사'));
      expect(chk(['by', 'using', 'the', 'new', 'green', 'space', 'often'], 1, 'use').problem, isNotNull); // use 는 명사도 된다
      // a/an
      expect(chk(fatherCards, 2, 'an').kind, '관사');
      expect(chk(['an', 'old', 'park', 'near', 'the', 'river', 'bank'], 0, 'a').kind, '관사');
      // 의미 함정: AI 가 의미 함정이라 한 것만, 같은 어근·기능어·원문에 이미 있는 낱말은 안 받는다.
      expect(chk(fatherCards, 4, 'mother').problem, isNotNull);
      expect(chk(fatherCards, 4, 'mother', type: '단어오용').kind, '단어오용');
      expect(chk(fatherCards, 4, 'mother', type: '단어오용').point, contains('의미'));
      expect(chk(fatherCards, 4, 'fathers').kind, '수일치'); // a good fathers: 한정사-명사 수
      expect(chk(fatherCards, 3, 'goody', type: '단어오용').problem, isNotNull); // 같은 어근
      expect(chk(fatherCards, 5, 'with', type: '단어오용').problem, isNotNull); // 기능어
    });

    test('프롬프트: 낱말 카드·함정 낱말·grammar_point·의미 함정 1개·father 예시를 요구한다', () {
      final p = SentenceDbFetch.prompt(SentenceDb.secChunks, fixtureSentences);
      for (final s in ['낱말 하나씩', '6~15개', 'grammar_point', 'He', 'father', 'children', 'child', 'mother', '유의어', 'order_fixed', '분명히 틀린']) {
        expect(p, contains(s), reason: s);
      }
    });

    test('가짜 DB: 4항목 전부 낱말 카드 6~15개, 함정도 낱말 하나, grammar_point 기록', () {
      final sec = SentenceDb.section(db, SentenceDb.secChunks)!;
      final items = (sec['chunks'] as List).cast<Map>();
      expect(items.length, 4);
      expect(sec['v'], SentenceDb.chunksVersion);
      for (final it in items) {
        final cards = (it['parts'] as List).cast<String>();
        expect(cards.length, inInclusiveRange(6, 15));
        expect(cards.every((c) => WritingCardRules.words(c).length == 1), isTrue);
        expect(WritingCardRules.orderProblem(cards), isNull);
        for (final d in (it['distractors'] as List).cast<Map>()) {
          expect(WritingCardRules.words(d['text'].toString()).length, 1);
          expect(d['grammar_point'].toString(), isNotEmpty);
        }
      }
      final qs = SentenceDbBuilders.writingCardItems(sec, fixtureSentences);
      expect(qs.length, 4);
      for (final q in qs) {
        expect((q['correct_cards'] as List).length, q['blank_count']);
        expect(q['prompt_display'].toString(), contains('___'));
        expect((q['distractor_points'] as List).isNotEmpty, isTrue);
        expect(q['explanation'].toString(), contains('←'));
      }
    });

    test('실기기 응답(2026-11-29) 6건: 응답별 통과 수와 항목별 거절 이유', () {
      final expected = <String, int>{
        'chunks1-3#1': 2, 'chunks1-3#2': 2, 'chunks1-3#3': 1,
        'chunks4-6#1': 1, 'chunks4-6#2': 2, 'chunks4-6#3': 0,
      };
      var kept = 0;
      final allLogs = <String>[];
      final passedTraps = <String>[];
      for (final e in realChunkResponses.entries) {
        final local = e.key.startsWith('chunks1-3') ? realChunkSentences.sublist(0, 3) : realChunkSentences.sublist(3, 6);
        final log = <String>[];
        final r = SentenceDb.parseChunks(jsonDecode(e.value) as Map<String, dynamic>, local, log: log);
        expect(r['kept'], expected[e.key], reason: '${e.key}\n${log.join('\n')}');
        kept += r['kept'] as int;
        allLogs.addAll(['== ${e.key} (통과 ${r['kept']})', ...log]);
        for (final it in (r['chunks'] as List).cast<Map>()) {
          final cards = (it['parts'] as List).cast<String>();
          expect(cards.length, inInclusiveRange(6, 15));
          expect(cards.every((c) => WritingCardRules.words(c).length == 1), isTrue);
          expect(WritingCardRules.orderProblem(cards), isNull);
          for (final d in (it['distractors'] as List).cast<Map>()) {
            passedTraps.add(d['text'].toString());
            expect(WritingCardRules.words(d['text'].toString()).length, 1);
            expect(d['grammar_point'].toString(), isNotEmpty);
          }
          // 이어 붙이면 원문 구간
          expect(WritingCardRules.norm(cards.join(' ')), WritingCardRules.norm(it['en'].toString()));
        }
      }
      // ignore: avoid_print
      print(allLogs.join('\n'));
      expect(kept, 8);
      final joined = allLogs.join('\n');
      for (final reason in const [
        '낱말 카드 17개(허용 6~15)', '낱말 카드 16개(허용 6~15)', '낱말 카드 21개(허용 6~15)', '낱말 카드 26개(허용 6~15)',
        '낱말 카드 5개(허용 6~15)', '낱말 카드 4개(허용 6~15)', // 카드 개수
        '구두점이 끼어', '"exclusion or displacement"는 앞뒤를 바꿔도 되는 나열', '위치를 옮겨도 되는 부사(only)', // 순서·범위
        '증명된 문법 함정이 없음', '분명히 틀렸다고 확인할 수 없는 교체(households→household)', // 함정
        '같은 어근이면 형태 함정으로 써야 함', '카드를 원문에서 못 찾음',
      ]) {
        expect(joined, contains(reason), reason: reason);
      }
      // 문장이 성립할 수 있는 교체(유의어·시제·수 교체)는 통과하지 않는다.
      for (final bad in const ['developed', 'inclusion', 'improved', 'household', 'resident', 'ones']) {
        expect(passedTraps.contains(bad), isFalse, reason: bad);
      }
      expect(passedTraps, containsAll(['has', 'creates', 'was']));
    });

    test('저장된 청크를 다시 검증해도 같은 결과(재현성)', () {
      final sec = SentenceDb.section(db, SentenceDb.secChunks)!;
      final again = SentenceDb.parseChunks({'chunks': sec['chunks']}, fixtureSentences);
      expect(again['chunks'], sec['chunks']);
    });

    test('작문 카드만 무효화(cardVersion 4): 옛 청크 섹션·옛 뱅크는 낡은 것, 다른 유형은 그대로', () {
      expect(SentenceDb.chunksVersion, 4);
      Map<String, dynamic> withChunks(Map<String, dynamic> section) => {
            ...db,
            'sections': {...(db['sections'] as Map), SentenceDb.secChunks: section},
          };
      // v 없음(옛 형식), v=3(어구 카드) 모두 무효, 다른 유형은 그대로
      for (final oldDb in [
        withChunks({'chunks': [{'n': 2, 'en': 'that residents can harvest', 'ko': '힌트', 'distractors': [{'text': 'x', 'type': 'y'}]}]}),
        withChunks({'v': 3, 'chunks': [{'n': 2, 'en': 'x', 'ko': 'y', 'parts': ['a b c', 'd e'], 'distractors': []}]}),
      ]) {
        expect(SentenceDbMaterializer.hasSectionsFor('writing_card', oldDb), isFalse);
        for (final k in ['title_ko', 'content_ko', 'grammar', 'vocab_transform', 'irrelevant_sentence']) {
          expect(SentenceDbMaterializer.hasSectionsFor(k, oldDb), isTrue, reason: k);
        }
      }
      expect(SentenceDbMaterializer.hasSectionsFor('writing_card', db), isTrue);
      // 옛 단어 단위 뱅크(cardVersion 없음)·어구 카드 뱅크(cardVersion 3)
      final hash = SentenceDb.hashOf(fixtureSentences);
      final oldBank = [
        {'bankVersion': 2, 'sentenceHash': hash, 'sentenceCount': fixtureSentences.length, 'correct_cards': ['often', 'develop', 'stronger'], 'target': 'often develop stronger'},
      ];
      final v3Bank = [
        {'bankVersion': 2, 'cardVersion': 3, 'sentenceHash': hash, 'sentenceCount': fixtureSentences.length, 'correct_cards': ['plants in crowded areas', 'can reduce', 'the temperature'], 'target': 'x'},
      ];
      expect(SentenceDb.isStaleCardBank(oldBank), isTrue);
      expect(SentenceDb.isStaleCardBank(v3Bank), isTrue);
      expect(SentenceDb.isCurrent(oldBank, fixtureSentences), isFalse);
      // 새 뱅크는 최신, 같은 bankVersion 의 다른 뱅크는 영향 없음
      final fresh = SentenceDbMaterializer.bank('writing_card', db, fixtureSentences);
      expect(SentenceDb.isCurrent(fresh, fixtureSentences), isTrue);
      expect(SentenceDb.isStaleCardBank(fresh), isFalse);
      expect(((fresh as List).first as Map)['cardVersion'], 4);
      expect(SentenceDb.bankVersion, 2);
      expect(SentenceDb.isCurrent(SentenceDbMaterializer.bank('content_ko', db, fixtureSentences, seed: 1), fixtureSentences), isTrue);
      // 편집 저장으로 스탬프가 빠져도 cardVersion 을 이어 붙인다.
      final stripped = [
        for (final e in fresh)
          {for (final kv in (e as Map).entries) if (!{'bankVersion', 'sentenceHash', 'sentenceCount', 'cardVersion'}.contains(kv.key)) kv.key: kv.value},
      ];
      final merged = SentenceDb.keepStamps({'writing_card': fresh}, {'writing_card': stripped});
      expect(SentenceDb.isCurrent(merged!['writing_card'], fixtureSentences), isTrue);
    });

    test('DB 편집 「AI 추가」 항목도 낱말 카드 규칙으로 거른다', () {
      Map<String, dynamic> item(List<String> cards, List<String> d) => {
            'source_sentence': 'Studies show that plants in crowded areas can reduce the temperature of nearby buildings.',
            'prefix_en': 'Studies show that',
            'suffix_en': '',
            'target': cards.join(' '),
            'correct_cards': cards,
            'distractors': d,
            'prompt_display': 'x',
          };
      final cards = ['plants', 'in', 'crowded', 'areas', 'can', 'reduce', 'the', 'temperature', 'of', 'nearby', 'buildings'];
      expect(WritingCardQuizUtils.validatePhraseItem(item(cards, ['reduces', 'reducing', 'a', 'can reduces']))!['distractors'], ['reduces', 'reducing']);
      // 어구 카드(낱말이 아닌 카드), 카드 5개, 함정이 하나도 증명되지 않는 항목은 거절
      expect(WritingCardQuizUtils.validatePhraseItem(item(['plants in crowded areas', 'can reduce', 'the temperature', 'of nearby buildings'], ['reduces'])), isNull);
      expect(WritingCardQuizUtils.validatePhraseItem(item(['plants', 'in', 'crowded', 'areas', 'can'], ['reduces'])), isNull);
      expect(WritingCardQuizUtils.validatePhraseItem(item(cards, ['areas', 'nearby'])), isNull);
    });
  });  group('무관한 문장 찾기', () {
    test('일반: 원문 사이에 무관 문장 1개, 정답 위치는 ①이 아니고 균형, 같은 시드는 같은 결과', () {
      final u = SentenceDb.section(db, SentenceDb.secUnrelated);
      final a = IrrelevantQuizBuilder.build(fixtureSentences, u, difficulty: ProblemDifficulty.normal, count: 3, seed: 5);
      final b = IrrelevantQuizBuilder.build(fixtureSentences, u, difficulty: ProblemDifficulty.normal, count: 3, seed: 5);
      expect(a, isNotEmpty);
      expect(a.map((e) => e['displayPassage']).toList(), b.map((e) => e['displayPassage']).toList());
      for (final q in a) {
        expect(q['mode'], 'normal');
        final inserted = q['insertedSentence'].toString();
        final shown = q['displayPassage'].toString();
        expect(inserted.isNotEmpty, isTrue);
        expect(RegExp(RegExp.escape(inserted)).allMatches(shown).length, 1);
        final opts = (q['options'] as List).cast<String>();
        final ci = q['correctIndex'] as int;
        expect(ci, greaterThanOrEqualTo(1));
        expect(shown, contains('${opts[ci]} $inserted'));
        // 원문 문장은 모두 그대로 남아 있다.
        for (final s in fixtureSentences) {
          expect(shown, contains(s));
        }
      }
    });

    test('고난도: 원문 2 + 유사 2 + 무관 1, 정답 1개', () {
      final u = SentenceDb.section(db, SentenceDb.secUnrelated);
      final qs = IrrelevantQuizBuilder.build(fixtureSentences, u, difficulty: ProblemDifficulty.high, count: 3, seed: 8);
      expect(qs, isNotEmpty);
      for (final q in qs) {
        expect(q['mode'], 'high');
        expect((q['options'] as List).length, 5);
        final lines = q['displayPassage'].toString().split('\n').where((l) => RegExp(r'^[①②③④⑤]').hasMatch(l)).toList();
        expect(lines.length, 5);
        final ci = q['correctIndex'] as int;
        expect(lines[ci], contains(q['insertedSentence'].toString()));
        final fromPassage = lines.where((l) => fixtureSentences.any((s) => l.contains(s))).length;
        expect(fromPassage, 2);
      }
    });

    test('짧은 지문(3문장)에서도 일반 방식으로 동작', () {
      final short = fixtureSentences.take(3).toList();
      final u = SentenceDb.parseUnrelated({
        'keys': [
          {
            'n': 2,
            'similar': ['Fresh vegetables from the gardens are shared among the families nearby.', 'Residents pick tomatoes and beans from the community plots every week.'],
            'unrelated': ['The new smartphone has a longer battery life than the old model.'],
          },
        ],
      }, short);
      expect(u['kept'], 1);
      final qs = IrrelevantQuizBuilder.build(short, u, difficulty: ProblemDifficulty.normal, count: 2, seed: 1);
      expect(qs, isNotEmpty);
      expect(qs.first['correctIndex'], greaterThanOrEqualTo(1));
    });

    test('2문장 이하는 만들지 않는다', () {
      final qs = IrrelevantQuizBuilder.build(fixtureSentences.take(2).toList(), SentenceDb.section(db, SentenceDb.secUnrelated), seed: 1);
      expect(qs, isEmpty);
    });
  });

  group('구버전/낡은 뱅크 · DB 캐시', () {
    test('구버전(스탬프 없음) 뱅크는 낡은 것으로 보고, 예외 없이 처리한다', () {
      final legacy = {'questions': [{'question': 'q', 'options': ['a', 'b'], 'correctIndex': 0}], 'good': [1], 'bad': [1]};
      expect(SentenceDb.isVersioned(legacy), isFalse);
      expect(SentenceDb.isCurrent(legacy, fixtureSentences), isFalse);
      expect(SentenceDb.isCurrent([legacy], fixtureSentences), isFalse);
      expect(SentenceDb.isCurrent(null, fixtureSentences), isFalse);
      expect(SentenceDb.isCurrent('garbage', fixtureSentences), isFalse);
      expect(AiProblemBankUtils.hasBankData('title_ko', legacy), isTrue, reason: 'legacy data stays readable');
    });

    test('신버전 뱅크는 같은 문장일 때만 최신, 문장이 바뀌면 낡음', () {
      final bank = SentenceDbMaterializer.bank('content_en', db, fixtureSentences, seed: 1);
      expect(SentenceDb.isCurrent(bank, fixtureSentences), isTrue);
      final changed = [...fixtureSentences]..[2] = 'A completely different sentence appears here now.';
      expect(SentenceDb.isCurrent(bank, changed), isFalse);
      final list = SentenceDbMaterializer.bank('writing_card', db, fixtureSentences);
      expect(SentenceDb.isCurrent(list, fixtureSentences), isTrue);
      // 문장이 뒤에 추가되어도(앞부분 동일) 최신으로 본다 — 저장한 문장 수까지만 비교.
      expect(SentenceDb.isCurrent(bank, [...fixtureSentences, 'One more sentence was appended later on.']), isTrue);
    });

    test('DB는 한 번만 받아 섹션별로 캐시: 필요한 섹션이 있으면 AI 호출이 필요 없다', () {
      final dbMap = db;
      for (final key in SentenceDb.sectionsForType.keys) {
        expect(SentenceDbMaterializer.hasSectionsFor(key, dbMap), isTrue, reason: key);
      }
      // 내용일치 한글/영문은 같은 섹션을 쓴다 → 한 번 받으면 둘 다 만들 수 있다.
      expect(SentenceDb.sectionsForType['content_ko'], SentenceDb.sectionsForType['content_en']);
      // 문장이 바뀌면 DB는 새로 시작한다.
      final changed = [...fixtureSentences]..[0] = 'A brand new first sentence replaces the old one.';
      expect(SentenceDb.currentDb({SentenceDb.bankKey: dbMap}, changed), isNull);
      expect(SentenceDb.currentDb({SentenceDb.bankKey: dbMap}, fixtureSentences), isNotNull);
    });

    test('모든 유형을 DB에서 조립할 수 있다', () {
      for (final key in ['title_ko', 'title_en', 'content_ko', 'content_en', 'grammar', 'vocab_transform', 'writing_card', 'irrelevant_sentence']) {
        expect(SentenceDbMaterializer.bank(key, db, fixtureSentences, seed: 1), isNotNull, reason: key);
      }
      expect(SentenceDbMaterializer.bank('unknown', db, fixtureSentences), isNull);
    });
  });

  group('별 정책', () {
    test('세트 하늘 별 비용은 연습 1회 비용과 같고 양수', () {
      expect(StarEconomy.englishAiSetBlueCost, StarEconomy.lessonAttemptCost);
      expect(StarEconomy.englishAiSetBlueCost, greaterThan(0));
    });
  });

  group('청크 요청(긴 지문)', () {
    test('범위: 5문장 이하는 한 번, 그 이상은 5문장 이하로 고르게, 주제·무관은 항상 한 번', () {
      expect(SentenceDbFetch.ranges(SentenceDb.secGrammar, 5), [(0, 5)]);
      expect(SentenceDbFetch.ranges(SentenceDb.secGrammar, 6), [(0, 3), (3, 6)]);
      expect(SentenceDbFetch.ranges(SentenceDb.secTitles, 12), [(0, 12)]);
      expect(SentenceDbFetch.ranges(SentenceDb.secUnrelated, 12), [(0, 12)]);
      for (final total in [6, 8, 11, 15, 20]) {
        final r = SentenceDbFetch.ranges(SentenceDb.secVocab, total);
        expect(r.first.$1, 0);
        expect(r.last.$2, total);
        for (var i = 0; i < r.length; i++) {
          expect(r[i].$2 - r[i].$1, lessThanOrEqualTo(5), reason: 'total=$total');
          if (i > 0) expect(r[i].$1, r[i - 1].$2);
        }
      }
    });

    test('청크 응답은 청크 안 번호로 검증하고 전체 번호로 되돌린 뒤 합친다', () {
      final sents = fixtureSentences; // 8문장 → (0,4), (4,8)
      final ranges = SentenceDbFetch.ranges(SentenceDb.secGrammar, sents.length);
      expect(ranges, [(0, 4), (4, 8)]);
      final all = (fakeGrammarJson['slots'] as List).cast<Map<String, dynamic>>();
      Map<String, dynamic> chunkJson(int start, int end) => {
            'slots': [
              for (final s in all)
                if ((s['n'] as int) > start && (s['n'] as int) <= end)
                  {...s, 'n': (s['n'] as int) - start},
            ],
            'suspicious': <dynamic>[],
          };
      final parts = <Map<String, dynamic>>[];
      for (final (s, e) in ranges) {
        final p = SentenceDbFetch.parseRange(SentenceDb.secGrammar, chunkJson(s, e), sents, s, e);
        expect(p, isNotNull);
        for (final slot in (p!['slots'] as List)) {
          expect((slot as Map)['n'], inInclusiveRange(s + 1, e));
          expect(SentenceDb.containsSpan(sents[(slot['n'] as int) - 1], slot['span'] as String), isTrue);
        }
        parts.add(p);
      }
      final merged = SentenceDbFetch.merge(SentenceDb.secGrammar, parts);
      expect(merged, isNotNull);
      expect((merged!['slots'] as List).length, all.length);
      expect(merged['kept'], all.length);
    });

    test('빈 청크 응답은 null, 합친 통과가 최소 미만이면 merge 도 null (문법 최소 2)', () {
      final sents = fixtureSentences;
      expect(
        SentenceDbFetch.parseRange(SentenceDb.secGrammar, {'slots': <dynamic>[]}, sents, 0, 4),
        isNull,
      );
      final one = SentenceDbFetch.parseRange(
        SentenceDb.secGrammar,
        {
          'slots': [
            {
              'n': 2,
              'gid': 'G07',
              'span': 'that residents can harvest',
              'correct': 'that residents can harvest',
              'wrong': [
                {'text': 'what residents can harvest', 'type': '관계사'},
              ],
              'allowed': <dynamic>[],
              'note': 'x',
            },
          ],
        },
        sents,
        0,
        4,
      );
      expect(one, isNotNull);
      expect(SentenceDbFetch.merge(SentenceDb.secGrammar, [one!]), isNull);
      expect(SentenceDbFetch.minKept(SentenceDb.secGrammar), 2);
      expect(SentenceDbFetch.merge(SentenceDb.secGrammar, [one, one]), isNotNull);
    });

    test('문법 프롬프트는 문장마다 슬롯을 요구하고 청크 프롬프트는 청크 문장만 번호를 새로 매긴다', () {
      final p = SentenceDbFetch.promptRange(SentenceDb.secGrammar, fixtureSentences, 4, 8);
      expect(p, contains('60% 이상'));
      expect(p, contains('1. ${fixtureSentences[4]}'));
      expect(p, isNot(contains(fixtureSentences[0])));
      final fb = SentenceDbFetch.promptRange(SentenceDb.secGrammar, fixtureSentences, 0, 4, feedback: '※ 다시');
      expect(fb, endsWith('※ 다시'));
    });
  });

  group('실기기 실제 AI 응답(문법) 회귀', () {
    const urban = <String>[
      'Currently, urban regeneration projects in degraded areas have been promoted as improving the wellbeing of residents and solving environmental injustice problems.',
      'However, such environmental improvements in ethnic communities and/or low-income households can create an urban green space paradox.',
      'The creation of new, high-quality green spaces can increase attractiveness, making these neighbourhoods more desirable.',
      'By contrast, the cost of housing can rise, and residents may not be able to afford the rent.',
      "This results in the exclusion or displacement of the poor neighbourhood's residents, who were intended to benefit from the ecosystem services provided by the new green space.",
      'In turn, the residents may only be able to afford to live in a similar degraded neighbourhood to the one they left, with low access to green infrastructure.',
    ];
    Map<String, dynamic> slot(int n, String span, String wrong, {List<String> allowed = const []}) => {
          'n': n,
          'gid': 'G01',
          'span': span,
          'correct': span,
          'wrong': [
            {'text': wrong, 'type': '수일치'},
          ],
          'allowed': allowed,
          'note': 'x',
        };

    test('7단어 span 은 바뀌는 부분 중심으로 줄여 통과시킨다 (예전엔 6단어 초과로 전부 탈락)', () {
      final r = SentenceDb.parseGrammar({
        'slots': [
          slot(1, 'projects in degraded areas have been promoted', 'projects in degraded areas has been promoted'),
        ],
      }, urban);
      expect(r['kept'], 1);
      final s = (r['slots'] as List).single as Map;
      expect(s['span'], 'areas have been');
      expect(((s['wrong'] as List).single as Map)['text'], 'areas has been');
      expect(SentenceDb.containsSpan(urban[0], s['span'] as String), isTrue);
    });

    test('AI가 문장 번호를 틀리게 붙여도 span 이 한 문장에만 있으면 바로잡는다', () {
      final r = SentenceDb.parseGrammar({
        'slots': [
          slot(2, 'making these neighbourhoods more desirable', 'make these neighbourhoods more desirable'),
        ],
      }, urban);
      expect(r['kept'], 1);
      expect(((r['slots'] as List).single as Map)['n'], 3);
    });

    test('바뀌는 부분이 없거나 허용 표현과 같으면 여전히 버린다', () {
      final r = SentenceDb.parseGrammar({
        'slots': [
          slot(6, 'to afford to live', 'to afford living', allowed: ['to afford living']),
          slot(4, 'residents may not be able to afford', 'residents may not be able to afford'),
        ],
      }, urban);
      expect(r['kept'], 0);
    });

    test('청크 1~3 / 4~6 실제 응답이 합쳐 최소(2) 이상 통과한다', () {
      final c1 = SentenceDbFetch.parseRange(SentenceDb.secGrammar, {
        'slots': [
          slot(1, 'projects in degraded areas have been promoted', 'projects in degraded areas has been promoted'),
          slot(2, 'can create an urban green space paradox', 'can creates an urban green space paradox'),
        ],
      }, urban, 0, 3);
      final c2 = SentenceDbFetch.parseRange(SentenceDb.secGrammar, {
        'slots': [
          slot(1, 'residents may not be able to afford', 'residents may not able to afford'),
          slot(2, 'who were intended to benefit', 'which were intended to benefit', allowed: ['that were intended to benefit']),
        ],
      }, urban, 3, 6);
      expect(c1, isNotNull);
      expect(c2, isNotNull);
      final merged = SentenceDbFetch.merge(SentenceDb.secGrammar, [c1!, c2!]);
      expect(merged, isNotNull);
      for (final s in (merged!['slots'] as List)) {
        final m = s as Map;
        expect(SentenceDb.containsSpan(urban[(m['n'] as int) - 1], m['span'] as String), isTrue, reason: '$m');
      }
      final ns = [for (final s in (merged['slots'] as List)) (s as Map)['n'] as int];
      expect(ns.toSet().length, ns.length, reason: '번호 $ns');
    });

    test('실기기에서 나온 정답 2개짜리 오답(조동사 교체, 전치사 앞 명사 수)은 버린다', () {
      final r = SentenceDb.parseGrammar({
        'slots': [
          slot(2, 'environmental improvements in', 'environmental improvement in'),
          slot(4, 'may not be able to afford', 'might not be able to afford'),
          slot(1, 'have been promoted as', 'has been promoted as'),
        ],
      }, urban);
      expect(r['kept'], 1);
      expect(((r['slots'] as List).single as Map)['n'], 1);
    });
  });
}