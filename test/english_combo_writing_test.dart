import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_access.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_bank.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_session.dart';
import 'package:morpheusmath/features/english_combo_writing/data/combo_writing_store.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_appeal.dart';
import 'package:morpheusmath/features/english_combo_writing/domain/combo_writing_models.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_basic_unit1.dart';
import 'package:morpheusmath/features/english_grammar/data/grammar_score_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

ComboWritingItem _item(String id) {
  for (final level in comboWritingLevels) {
    for (final item in level.items) {
      if (item.id == id) return item;
    }
  }
  throw StateError(id);
}

Map<String, int> _counts(Iterable<String> words) {
  final out = <String, int>{};
  for (final w in words) {
    out[w] = (out[w] ?? 0) + 1;
  }
  return out;
}

void main() {
  group('실전영작훈련 은행', () {
    test('A띠 다섯 조합, 조합마다 8문항 이상, id 고유', () {
      expect(comboWritingLevels.map((l) => l.id), [
        'E-CW-A-01',
        'E-CW-A-02',
        'E-CW-A-03',
        'E-CW-A-04',
        'E-CW-A-05',
      ]);
      final ids = <String>{};
      for (final level in comboWritingLevels) {
        expect(level.band, ComboWritingBand.combo2);
        expect(level.items.length, greaterThanOrEqualTo(8), reason: level.id);
        expect(level.roundSize, 6);
        expect(level.passCount, 5);
        for (final item in level.items) {
          expect(ids.add(item.id), isTrue, reason: item.id);
          expect(item.id.startsWith(level.id), isTrue);
          expect(item.levelId, level.id);
          expect(item.chunks.length, 2, reason: item.id);
          expect(
            item.chunks.map((c) => c.grammarId).toSet(),
            level.grammarIds.toSet(),
            reason: item.id,
          );
        }
      }
    });

    test('선수 연습 노드가 영문법훈련소에 실제로 있다', () {
      final known = grammarBasicUnit1Levels.map((l) => l.id).toSet();
      for (final level in comboWritingLevels) {
        for (final id in level.prereqLevelIds) {
          expect(known.contains(id), isTrue, reason: id);
          expect(id.endsWith('-P'), isTrue);
        }
      }
    });

    test('정답·인정 답은 카드로 만들 수 있고 모든 문법 슬롯을 채운다', () {
      for (final level in comboWritingLevels) {
        for (final item in level.items) {
          final cards = item.buildCards();
          final pool = _counts(cards.map((c) => c.text));
          for (final answer in item.acceptedTokenLists) {
            final need = _counts(answer);
            for (final e in need.entries) {
              expect(
                pool[e.key] ?? 0,
                greaterThanOrEqualTo(e.value),
                reason: '${item.id}: ${e.key}',
              );
            }
            final attempt = item.grade(answer);
            expect(attempt.sentenceCorrect, isTrue, reason: item.id);
            for (final c in item.chunks) {
              expect(
                c.matches(answer),
                isTrue,
                reason: '${item.id} ${c.id} $answer',
              );
            }
          }
        }
      }
    });

    test('함정 카드는 어떤 정답에도 쓰이지 않고, 세 묶음이 모두 있다', () {
      for (final level in comboWritingLevels) {
        for (final item in level.items) {
          final answerWords = {
            for (final a in item.acceptedTokenLists)
              for (final w in a) comboNormalizeToken(w),
          };
          expect(item.traps.length, greaterThanOrEqualTo(2), reason: item.id);
          for (final trap in item.traps) {
            expect(
              answerWords.contains(comboNormalizeToken(trap)),
              isFalse,
              reason: '${item.id}: $trap',
            );
          }
          final groups = item.shuffledGroups();
          expect(groups[ComboCardGroup.content], isNotEmpty, reason: item.id);
          expect(groups[ComboCardGroup.grammar], isNotEmpty, reason: item.id);
          expect(groups[ComboCardGroup.trap], isEmpty, reason: item.id);
          final mixed = <String>{
            for (final c in groups[ComboCardGroup.content]!) c.text,
            for (final c in groups[ComboCardGroup.grammar]!) c.text,
          };
          expect(mixed, containsAll(item.traps.toSet()), reason: item.id);
          final cards = item.buildCards();
          expect(
            cards.where((c) => c.group == ComboCardGroup.trap),
            isEmpty,
            reason: item.id,
          );
          final total = groups.values.fold<int>(0, (s, l) => s + l.length);
          expect(total, cards.length);
        }
      }
    });

    test('traps inherit the group they imitate', () {
      final a = _item('E-CW-A-01-01');
      final ga = {for (final c in a.buildCards()) c.text: c.group};
      expect(ga['stays'], ComboCardGroup.grammar);
      expect(ga['is'], ComboCardGroup.grammar);
      expect(ga['will'], ComboCardGroup.grammar);

      final b = _item('E-CW-A-02-01');
      final gb = {for (final c in b.buildCards()) c.text: c.group};
      expect(gb['leaves'], ComboCardGroup.grammar);
      expect(gb['for'], ComboCardGroup.grammar);
      expect(gb['arriving'], ComboCardGroup.grammar);

      final c = _item('E-CW-A-02-02');
      final gc = {for (final c in c.buildCards()) c.text: c.group};
      expect(gc['reads'], ComboCardGroup.grammar);
      expect(gc['improving'], ComboCardGroup.grammar);
      expect(gc['must'], ComboCardGroup.grammar);
    });

    test('traps are shuffled inside their group', () {
      final item = _item('E-CW-A-01-01');
      var sawNotLast = false;
      for (var i = 0; i < 50; i++) {
        final grammar = item.shuffledGroups(
          math.Random(i),
        )[ComboCardGroup.grammar]!;
        final trapIdx = [
          for (var k = 0; k < grammar.length; k++)
            if (item.traps.contains(grammar[k].text)) k,
        ];
        expect(trapIdx, isNotEmpty);
        if (trapIdx.last != grammar.length - 1) sawNotLast = true;
      }
      expect(sawNotLast, isTrue);
    });

    test('정답 영어는 대문자로 시작하고 마침표로 끝난다. 해설·힌트가 있다', () {
      for (final level in comboWritingLevels) {
        for (final item in level.items) {
          for (final s in [item.correct, ...item.accepted]) {
            expect(s[0], s[0].toUpperCase(), reason: s);
            expect(s.endsWith('.'), isTrue, reason: s);
            expect(s.contains('  '), isFalse, reason: s);
          }
          expect(item.explanation.length, greaterThan(40), reason: item.id);
          for (final c in item.chunks) {
            expect(c.hintKo, isNotEmpty);
            expect(c.failKo, isNotEmpty);
            expect(c.targets, isNotEmpty);
          }
        }
      }
    });
  });

  group('채점과 슬롯 피드백', () {
    test('대소문자·쉼표·끝 문장부호는 무시한다', () {
      final item = _item('E-CW-A-01-01');
      expect(
        item.acceptsText('he stayed up all night so he must be tired'),
        isTrue,
      );
      expect(
        item.acceptsText('He stayed up all night, so he must be tired!'),
        isTrue,
      );
    });

    test('시제만 흔들리면 「조동사는 맞았고, 시제가 흔들렸어요」', () {
      final item = _item('E-CW-A-01-01');
      final attempt = item.grade(
        'He stays up all night so he must be tired'.split(' '),
      );
      expect(attempt.sentenceCorrect, isFalse);
      expect(attempt.slotResults, {'c1': false, 'c2': true});
      final text = comboSlotFeedback(item, attempt);
      expect(text, contains('조동사는 맞았고, 시제가 흔들렸어요.'));
      expect(text, contains('stayed'));
    });

    test('목적을 for + -ing로 쓰면 to부정사 슬롯이 흔들린다', () {
      final item = _item('E-CW-A-02-01');
      final attempt = item.grade(
        'You should leave now for arriving on time'.split(' '),
      );
      expect(attempt.slotResults, {'c1': true, 'c2': false});
      expect(
        comboSlotFeedback(item, attempt),
        contains('조동사는 맞았고, to부정사가 흔들렸어요.'),
      );
    });

    test('두 슬롯이 맞아도 문장이 다르면 어순 안내', () {
      final item = _item('E-CW-A-01-08');
      final attempt = item.grade(
        'Mom is cooking soon so we can eat now'.split(' '),
      );
      expect(attempt.sentenceCorrect, isFalse);
      expect(comboSlotFeedback(item, attempt), contains('시제와 조동사는 맞게 썼어요'));
    });

    test('이 기기에서 AI가 인정한 답은 바로 정답이 된다', () {
      final item = _item('E-CW-A-02-01');
      const answer = 'You need to leave now to arrive on time';
      expect(item.grade(answer.split(' ')).sentenceCorrect, isFalse);
      expect(
        item.grade(answer.split(' '), extraAccepted: [answer]).sentenceCorrect,
        isTrue,
      );
    });

    test('이의 제기 인정은 모든 슬롯을 맞음으로 바꾼다', () {
      final item = _item('E-CW-A-02-01');
      final attempt = item
          .grade('You need to leave now to arrive on time'.split(' '))
          .acceptByAppeal();
      expect(attempt.sentenceCorrect, isTrue);
      expect(attempt.acceptedByAppeal, isTrue);
      expect(comboSlotFeedback(item, attempt), contains('AI 판정으로 정답'));
    });
  });

  group('별·입장료·선수', () {
    test('W7: 6/6=3별, 5/6=1별·통과, 4/6=0별', () {
      final level = comboWritingLevels.first;
      expect(comboStarsFor(correct: 6, total: 6), 3);
      expect(comboStarsFor(correct: 5, total: 6), 1);
      expect(comboStarsFor(correct: 4, total: 6), 0);
      expect(comboPassed(level, 5), isTrue);
      expect(comboPassed(level, 4), isFalse);
    });

    test('W5: 1·2단계 무료, 3단계부터 하늘별 3, 최고 3별이면 재입장 무료', () {
      ComboWritingLevel at(int n) => ComboWritingLevel(
        id: 'X-$n',
        number: n,
        band: ComboWritingBand.combo2,
        titleKo: '',
        subtitleKo: '',
        goalKo: '',
        grammarIds: const [],
        prereqLevelIds: const [],
        items: const [],
      );
      expect(
        comboEntryCost(level: at(1), bestStars: null, teacherTools: false),
        0,
      );
      expect(
        comboEntryCost(level: at(2), bestStars: null, teacherTools: false),
        0,
      );
      expect(
        comboEntryCost(level: at(3), bestStars: null, teacherTools: false),
        3,
      );
      expect(
        comboEntryCost(level: at(3), bestStars: 1, teacherTools: false),
        3,
      );
      expect(
        comboEntryCost(level: at(3), bestStars: 3, teacherTools: false),
        0,
      );
      expect(comboEntryCost(level: at(3), bestStars: 0, teacherTools: true), 0);
    });

    test('W6: 선수 연습 별이 모두 1개 이상이어야 열린다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mastery = LessonMasteryStore(prefs);
      final scores = GrammarScoreRepository(prefs);
      final store = ComboWritingStore(prefs);
      final level = comboWritingLevels.first;

      var plan = comboEntryPlan(
        level: level,
        store: store,
        mastery: mastery,
        scores: scores,
      );
      expect(plan.unlocked, isFalse);
      expect(plan.missing.length, 2);
      expect(plan.cost, 0);

      await mastery.recordBest(
        track: LessonTrack.enGrammar,
        chapterKey: lessonChapterKey(LessonTrack.enGrammar, 'E-GR-B-11-P'),
        stage: LessonStage.practice,
        stars: 1,
      );
      plan = comboEntryPlan(
        level: level,
        store: store,
        mastery: mastery,
        scores: scores,
      );
      expect(plan.missing.map((p) => p.levelId), ['E-GR-B-15-P']);

      // 별 기록 이전에 푼 사람: 문법 점수 기록으로 같은 공식을 적용한다.
      await scores.recordSession(levelId: 'E-GR-B-15-P', correct: 9, total: 10);
      plan = comboEntryPlan(
        level: level,
        store: store,
        mastery: mastery,
        scores: scores,
      );
      expect(plan.unlocked, isTrue);
    });

    test('선수 제목은 개념 노드 이름을 쓴다', () {
      expect(grammarLevelTitle('E-GR-B-15-P'), '31 조동사1');
    });
  });

  group('진도 저장', () {
    test('최고 별·첫 시도·인정 답안 후보', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ComboWritingStore(await SharedPreferences.getInstance());
      expect(store.bestStars('E-CW-A-01'), isNull);
      await store.recordBest('E-CW-A-01', 1);
      await store.recordBest('E-CW-A-01', 0);
      expect(store.bestStars('E-CW-A-01'), 1);
      await store.recordBest('E-CW-A-01', 3);
      expect(store.bestStars('E-CW-A-01'), 3);

      expect(store.isFirstTry('E-CW-A-01-01'), isTrue);
      await store.markSeen(['E-CW-A-01-01']);
      expect(store.isFirstTry('E-CW-A-01-01'), isFalse);

      final c = ComboAcceptedCandidate(
        itemId: 'E-CW-A-02-01',
        answer: 'You need to leave now to arrive on time',
        reason: '뜻이 같다',
        at: DateTime(2026, 11, 13),
      );
      await store.addCandidate(c);
      await store.addCandidate(c);
      expect(store.candidates().length, 1);
      expect(store.acceptedAnswersFor('E-CW-A-02-01'), [c.answer]);

      await store.addSlotResults([('tense', true), ('tense', false)]);
      expect(store.slotStats()['tense'], (correct: 1, total: 2));
    });

    test('한 판은 6문항, 처음 보는 문항을 먼저 뽑는다', () {
      final level = comboWritingLevels.first;
      final seen = level.items
          .take(level.items.length - 3)
          .map((i) => i.id)
          .toSet();
      final round = sampleComboRound(level, seenItemIds: seen);
      expect(round.length, 6);
      expect(round.map((i) => i.id).toSet().length, 6);
      for (final fresh in level.items.where((i) => !seen.contains(i.id))) {
        expect(round.contains(fresh), isTrue);
      }
    });
  });

  group('W11 이의 제기 판정', () {
    test('프롬프트에 문제·모범답안·학습자 답안·목표 문법이 들어간다', () {
      final item = _item('E-CW-A-02-01');
      final prompt = ComboWritingAppeal.buildPrompt(
        item: item,
        learnerAnswer: 'You need to leave now to arrive on time',
      );
      expect(prompt, contains(item.promptKo));
      expect(prompt, contains(item.correct));
      expect(prompt, contains('You need to leave now to arrive on time'));
      expect(prompt, contains('to부정사'));
      expect(prompt, contains('grammatical_not_target'));
    });

    test('세 가지 판정을 읽고, 이상한 응답은 null', () {
      final a = ComboWritingAppeal.parse(
        '```json\n{"verdict":"accepted","reason":"맞아요","shakyGrammar":[]}\n```',
      );
      expect(a?.verdict, ComboAppealVerdict.accepted);
      expect(a?.reason, '맞아요');
      final b = ComboWritingAppeal.parse(
        '{"verdict":"grammatical_not_target","reason":"to부정사 대신 so that","shakyGrammar":["inf"]}',
      );
      expect(b?.verdict, ComboAppealVerdict.grammaticalNotTarget);
      expect(b?.shakyGrammarIds, ['inf']);
      expect(
        ComboWritingAppeal.parse('{"verdict":"wrong","reason":"x"}')?.verdict,
        ComboAppealVerdict.wrong,
      );
      expect(ComboWritingAppeal.parse('{"verdict":"maybe"}'), isNull);
      expect(ComboWritingAppeal.parse('no json'), isNull);
    });
  });

  group('실전영작훈련 3~5단계', () {
    test('단계 번호와 문법 조합이 설계 순서와 같다', () {
      expect(comboWritingLevels.map((l) => l.number), [1, 2, 3, 4, 5]);
      final byId = {for (final l in comboWritingLevels) l.id: l};
      expect(byId['E-CW-A-03']!.grammarIds, ['perf', 'adv']);
      expect(byId['E-CW-A-04']!.grammarIds, ['pass', 'tense']);
      expect(byId['E-CW-A-05']!.grammarIds, ['perf', 'pass']);
      expect(byId['E-CW-A-03']!.prereqLevelIds, ['E-GR-B-11B-P']);
      expect(byId['E-CW-A-04']!.prereqLevelIds, ['E-GR-B-13-P', 'E-GR-B-11-P']);
      expect(byId['E-CW-A-05']!.prereqLevelIds, ['E-GR-B-11B-P', 'E-GR-B-13-P']);
    });

    test('새 문법 코드는 한글 이름으로 보인다', () {
      expect(ComboGrammar.byId('perf').nameKo, '현재완료');
      expect(ComboGrammar.byId('adv').nameKo, '시간 부사');
      expect(ComboGrammar.byId('pass').nameKo, '수동태');
      for (final level in comboWritingLevels) {
        for (final item in level.items) {
          for (final c in item.chunks) {
            expect(c.grammar.nameKo, isNot(c.grammarId), reason: item.id);
          }
        }
      }
    });

    test('3단계는 무료가 아니고, 현재완료 연습 별이 있어야 열린다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final mastery = LessonMasteryStore(prefs);
      final scores = GrammarScoreRepository(prefs);
      final store = ComboWritingStore(prefs);
      final level = comboWritingLevels.firstWhere((l) => l.id == 'E-CW-A-03');
      final locked = comboEntryPlan(
        level: level,
        store: store,
        mastery: mastery,
        scores: scores,
      );
      expect(locked.cost, greaterThan(0));
      if (!scores.unlockAll && !mastery.teacherToolsActive) {
        expect(locked.unlocked, isFalse);
      }
    });

    test('현재완료 수동 문항은 단순 과거 수동을 정답으로 받지 않는다', () {
      final item = _item('E-CW-A-05-01');
      expect(item.acceptsText('This letter has already been sent.'), isTrue);
      expect(item.acceptsText('This letter was already sent.'), isFalse);
      final attempt = item.grade(comboTokenize('This letter was already sent.'));
      expect(attempt.sentenceCorrect, isFalse);
    });
  });
}
