import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/english/domain/choice_quiz_builder.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_materializer.dart';

import 'fixtures/sentence_db_fake_ai.dart';

Map<String, dynamic> _db() {
  var db = <String, dynamic>{};
  for (final e in {
    SentenceDb.secGrammar: fakeGrammarJson,
    SentenceDb.secVocab: fakeVocabJson,
  }.entries) {
    final p = SentenceDbFetch.parse(e.key, e.value, fixtureSentences, db: db);
    if (p == null) throw StateError('section \ should parse');
    db = SentenceDb.withSection(db, fixtureSentences, e.key, p);
  }
  return db;
}

void main() {
  final db = _db();
  final gSec = SentenceDb.section(db, SentenceDb.secGrammar);
  final vSec = SentenceDb.section(db, SentenceDb.secVocab);

  List<String> optionsOf(Map<String, dynamic> q) => (q['options'] as List).cast<String>();
  List<int> wrongLetters(Map<String, dynamic> q) {
    final spans = (q['passageSpans'] as List).cast<Map>();
    return [
      for (var i = 0; i < spans.length; i++)
        if (spans[i]['m'] != null) i,
    ];
  }

  test('재료: 문법·어휘 슬롯이 일반 3곳/고난도 4곳 이상', () {
    expect(ChoiceQuizBuilder.canBuild(ChoiceQuizBuilder.grammar, fixtureSentences, gSec, ProblemDifficulty.normal), isTrue);
    expect(ChoiceQuizBuilder.canBuild(ChoiceQuizBuilder.vocab, fixtureSentences, vSec, ProblemDifficulty.normal), isTrue);
    expect(ChoiceQuizBuilder.canBuild(ChoiceQuizBuilder.grammar, fixtureSentences, null, ProblemDifficulty.high), isFalse);
  });

  for (final kind in [ChoiceQuizBuilder.grammar, ChoiceQuizBuilder.vocab]) {
    final sec = kind == ChoiceQuizBuilder.grammar ? gSec : vSec;

    test('$kind 일반: (A)(B)(C) 자리별 고르기 — 보기 5개 모두 다르고 정답 조합은 하나, 위치가 고르게', () {
      final qs = ChoiceQuizBuilder.build(
        kind: kind,
        sentences: fixtureSentences,
        section: sec,
        difficulty: ProblemDifficulty.normal,
        count: 10,
        seed: 11,
      );
      expect(qs.length, 10);
      final pos = <int>[];
      for (final q in qs) {
        final opts = optionsOf(q);
        expect(opts.length, 5);
        expect(opts.toSet().length, 5);
        for (final o in opts) {
          expect(o, allOf(contains('(A)'), contains('(B)'), contains('(C)')));
        }
        final c = q['correctIndex'] as int;
        pos.add(c);
        expect(q['mode'], ChoiceQuizBuilder.modeAb);
        // 지문에 (A)(B)(C)가 있고 각 자리는 「맞는 것 / 틀린 것」 두 낱말
        final spans = (q['passageSpans'] as List).cast<Map>().where((s) => s['m'] != null).toList();
        expect(spans.map((s) => s['m'].toString().trim()), ['(A)', '(B)', '(C)']);
        for (var i = 0; i < 3; i++) {
          final parts = spans[i]['t'].toString().split(' / ');
          expect(parts.length, 2);
          // 정답 보기는 자리마다 「맞는 쪽」을 고른 것: 원문에 그 낱말이 있다.
          final label = '(${ChoiceQuizBuilder.abLabels[i]}) ';
          final chosen = opts[c].split('   ').firstWhere((x) => x.startsWith(label)).substring(label.length);
          expect(parts.contains(chosen), isTrue);
          expect(fixtureSentences.join(' ').toLowerCase(), contains(chosen.toLowerCase()), reason: '정답 선택은 원문 표현이어야 함');
        }
        // 나머지 오답 보기는 정답과 적어도 한 자리가 다르다
        for (var i = 0; i < 5; i++) {
          if (i != c) expect(opts[i], isNot(opts[c]));
        }
        expect(q['explanation'].toString(), contains('(A)'));
      }
      // 정답 위치가 한쪽으로 몰리지 않는다 (10문항: 위치별 2개).
      for (var p = 0; p < 5; p++) {
        expect(pos.where((x) => x == p).length, inInclusiveRange(1, 3));
      }
    });

    test('$kind 고난도: 개수형·조합형 번갈아, 밑줄 4~7개, 정답 하나, 해설에 밑줄별 맞음/틀림', () {
      final qs = ChoiceQuizBuilder.build(
        kind: kind,
        sentences: fixtureSentences,
        section: sec,
        difficulty: ProblemDifficulty.high,
        count: 10,
        seed: 5,
      );
      expect(qs.length, greaterThanOrEqualTo(6));
      final modes = qs.map((q) => q['mode']).toSet();
      expect(modes, containsAll([ChoiceQuizBuilder.modeCount, ChoiceQuizBuilder.modeCombo]));
      for (final q in qs) {
        final opts = optionsOf(q);
        expect(opts.length, 5);
        expect(opts.toSet().length, 5);
        final under = wrongLetters(q).length;
        expect(under, inInclusiveRange(ChoiceQuizBuilder.minUnderlines, ChoiceQuizBuilder.maxUnderlines));
        final expl = q['explanation'].toString();
        final lines = expl.split('\n');
        // 헤드라인 + 밑줄마다 한 줄 (맞음/틀림)
        expect(lines.length, under + 1);
        final wrongLines = lines.where((l) => l.contains('→ 틀림')).length;
        final rightLines = lines.where((l) => l.contains('→ 맞음')).length;
        expect(wrongLines + rightLines, under);
        final c = q['correctIndex'] as int;
        if (q['mode'] == ChoiceQuizBuilder.modeCount) {
          // 보기는 연속한 개수, 정답 보기의 개수 == 해설의 틀림 줄 수
          final nums = opts.map((o) => int.parse(o.replaceAll('개', ''))).toList();
          for (var i = 1; i < 5; i++) {
            expect(nums[i], nums[i - 1] + 1);
          }
          expect(nums.first, greaterThanOrEqualTo(0));
          expect(nums.last, lessThanOrEqualTo(under));
          expect(nums[c], wrongLines);
          expect(nums[c], greaterThanOrEqualTo(1));
        } else {
          // 정답 조합의 글자 == 해설에서 틀림으로 표시된 글자
          final answerLetters = opts[c].split(', ').toSet();
          final wrongSet = {
            for (final l in lines)
              if (l.contains('→ 틀림')) RegExp(r'^\((\w)\)').firstMatch(l)!.group(1)!,
          };
          expect(answerLetters, wrongSet);
          // 다른 보기는 정답과 같은 조합이 아니다
          for (var i = 0; i < 5; i++) {
            if (i != c) expect(opts[i].split(', ').toSet(), isNot(wrongSet));
          }
        }
      }
      // 정답 위치 균형
      final pos = [for (final q in qs) q['correctIndex'] as int];
      for (var p = 0; p < 5; p++) {
        expect(pos.where((x) => x == p).length, lessThanOrEqualTo((qs.length / 5).ceil() + 1));
      }
    });

    test('$kind 고난도: 틀린 밑줄은 원문 표현이 아니라 DB가 검증한 틀린 변형이다', () {
      final qs = ChoiceQuizBuilder.build(
        kind: kind,
        sentences: fixtureSentences,
        section: sec,
        difficulty: ProblemDifficulty.high,
        count: 6,
        seed: 21,
      );
      final slots = (sec!['slots'] as List).cast<Map>();
      final allWrong = <String>{
        for (final s in slots)
          if (kind == ChoiceQuizBuilder.grammar)
            for (final w in (s['wrong'] as List).cast<Map>()) w['text'].toString().toLowerCase()
          else
            ((s['antonym'] as Map)['text']).toString().toLowerCase(),
      };
      for (final q in qs) {
        final lines = q['explanation'].toString().split('\n').where((l) => l.contains('→ 틀림'));
        for (final l in lines) {
          final shown = RegExp(r'"([^"]+)" → 틀림').firstMatch(l)!.group(1)!.toLowerCase();
          expect(allWrong.any((w) => w.contains(shown)), isTrue, reason: '틀린 밑줄 "$shown" 은 DB의 틀린 변형이어야 함');
        }
      }
    });
  }

  test('같은 시드는 같은 문제, 시드가 다르면 다른 문제', () {
    List<String> sig(int seed) => [
          for (final q in ChoiceQuizBuilder.build(
            kind: ChoiceQuizBuilder.grammar,
            sentences: fixtureSentences,
            section: gSec,
            difficulty: ProblemDifficulty.high,
            count: 4,
            seed: seed,
          ))
            '${q['displayPassage']}|${q['correctIndex']}',
        ];
    expect(sig(3), sig(3));
    expect(sig(3), isNot(sig(4)));
  });

  test('재료가 모자라면 만들 수 있는 만큼만(빈 목록 포함), 예외 없음', () {
    expect(
      ChoiceQuizBuilder.build(
        kind: ChoiceQuizBuilder.grammar,
        sentences: fixtureSentences,
        section: {'slots': const []},
        difficulty: ProblemDifficulty.high,
        count: 3,
      ),
      isEmpty,
    );
    expect(
      ChoiceQuizBuilder.build(
        kind: ChoiceQuizBuilder.vocab,
        sentences: fixtureSentences,
        section: null,
        difficulty: ProblemDifficulty.normal,
        count: 3,
      ),
      isEmpty,
    );
  });
}