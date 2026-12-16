import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_final_assessment.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

/// 새 수학 학습소(초 · 중 · 고) 한 세션 안 문항 중복 방지 검증.
///
/// 원인: 예전 중복 판정 키([ElemProblem.key])는 보기 묶음까지 비교해서, 글 · 답 · 그림이 같고
/// 오답 보기만 다르게 섞인 문항이 서로 다른 문항으로 통과했다. 학생에게는 같은 문제가 한 세션에 두 번 보였다.
const _seeds = [1, 2, 3, 4];

ElemProblem _quiz(Random r, int n) {
  // 문제 글 · 답은 n으로 정해지고, 오답 보기만 무작위로 바뀐다(옛 판정이 놓치던 꼴).
  final wrong = <String>{};
  while (wrong.length < 3) {
    final w = '${r.nextInt(900) + 100}';
    if (w != '$n') wrong.add(w);
  }
  return ElemProblem(
    prompt: '$n + 1 = ?',
    answer: '${n + 1}',
    explanation: '',
    choices: ([...wrong, '${n + 1}']..shuffle(r)),
  );
}

ElemStage _stage(ElemGen gen) => ElemStage(
      id: 't',
      kind: ElemStageKind.compute,
      title: 't',
      seconds: 10,
      typeId: 't',
      gen: gen,
    );

void _expectNoDup(String label, List<ElemProblem> set) {
  final keys = <String>{};
  final seen = <String>{};
  for (final p in set) {
    expect(keys.add(p.key), isTrue, reason: '$label: 완전히 같은 문항 ${p.prompt}');
    expect(seen.add(p.sessionKey), isTrue, reason: '$label: 같은 문항 ${p.prompt} (답 ${p.answer})');
  }
}

void main() {
  group('공통 엔진', () {
    test('오답 보기만 다른 같은 문항은 한 세션에 한 번만 나온다', () {
      for (final sd in _seeds) {
        // 같은 문항 40가지 중에서 뽑는다(보기는 무작위).
        final stage = _stage((r, i) => _quiz(r, r.nextInt(40)));
        for (final n in [10, 20, 30]) {
          final set = stage.buildSet(Random(sd), count: n);
          expect(set.length, n);
          _expectNoDup('seed $sd n $n', set);
        }
      }
    });

    test('옛 키는 오답 보기만 다른 문항을 서로 다른 문항으로 봤다(원인 재현)', () {
      final a = ElemProblem(prompt: '3 + 4 = ?', answer: '7', explanation: '', choices: const ['7', '6', '8']);
      final b = ElemProblem(prompt: '3 + 4 = ?', answer: '7', explanation: '', choices: const ['7', '5', '9']);
      expect(a.key == b.key, isFalse);
      expect(a.sessionKey == b.sessionKey, isTrue);
      final dedup = ElemSessionDedup();
      expect(dedup.tryAdd(a), isTrue);
      expect(dedup.tryAdd(b), isFalse);
      expect(dedup.tryAdd(a, maxShown: 3), isFalse, reason: '완전히 같은 문항은 늘 거절');
      expect(dedup.tryAdd(b, maxShown: 2), isTrue, reason: '가짓수 부족 때만 보기가 다른 같은 문항을 되풀이');
    });

    test('글만으로 문제가 정해지지 않는 비교형은 보기가 문제 내용이다', () {
      final a = ElemProblem(prompt: '더 큰 수는?', answer: '0.7', explanation: '', choices: const ['0.7', '0.2']);
      final b = ElemProblem(prompt: '더 큰 수는?', answer: '0.7', explanation: '', choices: const ['0.7', '0.5']);
      expect(a.sessionKey == b.sessionKey, isFalse);
    });

    test('가짓수가 모자란 단계는 끝나고(무한 루프 없음) 되풀이를 고르게 나눈다', () {
      final stage = _stage((r, i) => _quiz(r, r.nextInt(3)));
      final sw = Stopwatch()..start();
      final set = stage.buildSet(Random(7), count: 30);
      expect(sw.elapsedMilliseconds < 5000, isTrue);
      expect(set.length, 30);
      final keys = <String>{};
      final shown = <String, int>{};
      for (final p in set) {
        expect(keys.add(p.key), isTrue, reason: '완전히 같은 문항은 없어야 한다');
        shown[p.sessionKey] = (shown[p.sessionKey] ?? 0) + 1;
      }
      final counts = shown.values.toList()..sort();
      expect(counts.last - counts.first <= 1, isTrue, reason: '되풀이는 고르게: $counts');
    });

    test('생성기가 한 문항뿐이어도 멈추고 모자란 대로 돌려준다', () {
      final one = ElemProblem(prompt: '1 + 1 = ?', answer: '2', explanation: '');
      final set = _stage((r, i) => one).buildSet(Random(1), count: 20);
      expect(set.length, 1);
    });

    test('대단원 평가: 가짓수가 모자란 사다리도 20문항으로 끝나고, 넉넉하면 겹침이 없다', () {
      final unit = ElemCourses.forGrade(5)!.units.first;
      ElemAdvancedLadder ladder(int pool) => ElemAdvancedLadder(
            unitId: unit.id,
            treeId: unit.trees.first.id,
            steps: [
              for (final lv in [2, 3, 4])
                ElemAdvancedStep(
                  level: ElemAdvancedLevel.of(lv)!,
                  title: 't',
                  summary: 's',
                  typeTitles: const [],
                  seconds: 10,
                  gen: (r, i) => ElemAdvancedItem(_quiz(r, lv * 1000 + r.nextInt(pool))),
                ),
            ],
          );
      for (final d in ElemExamDifficulty.values) {
        final tiny = ElemUnitExam.build(unit, ladder(2), d, Random(5));
        expect(tiny.length, ElemUnitExam.questionCount);
        final big = ElemUnitExam.build(unit, ladder(500), d, Random(5));
        expect(big.length, ElemUnitExam.questionCount);
        // 심화 칸 문항(Lv 2~)은 겹치지 않는다.
        _expectNoDup('exam big ${d.id}', [for (final p in big) if (p.prompt.contains(' + 1 = ?')) p]);
      }
    });
  });

  group('실제 단원 세션 (초1~고2 새 학습소 전체)', () {
    test('소단원 단계 · 총괄평가 · 심화 · 옆가지 · 대단원 평가에서 한 세션 중복 0건', () {
      var sessions = 0;
      for (final g in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) {
        final course = ElemCourses.forGrade(g);
        if (course == null) continue;
        for (final u in course.units) {
          for (final tree in u.allTrees) {
            for (final st in tree.stages) {
              for (final n in [10, 20, 30]) {
                for (final sd in _seeds) {
                  final set = st.buildSet(Random(sd), count: n);
                  expect(set.length, n, reason: '${tree.id}/${st.id} n=$n 문항 수');
                  _expectNoDup('${tree.id}/${st.id} n=$n seed=$sd', set);
                  sessions++;
                }
              }
            }
            if (ElemFinalAssessment.exists(tree)) {
              final fin = ElemFinalAssessment.treeFor(tree).stages.first;
              for (final n in [10, 20, 30]) {
                for (final sd in _seeds) {
                  final set = fin.buildSet(Random(sd), count: n);
                  expect(set.length, n, reason: '${tree.id}/final n=$n 문항 수');
                  _expectNoDup('${tree.id}/final n=$n seed=$sd', set);
                  sessions++;
                }
              }
            }
          }
          final lad = ElemAdvancedRegistry.forUnit(u.id);
          if (lad == null) continue;
          final base = u.trees.first;
          final stages = <ElemStage>[
            for (final s in lad.steps) ElemAdvanced.treeFor(base, s).stages.first,
            for (final b in lad.branches) ElemAdvanced.treeForBranch(base, b).stages.first,
          ];
          for (final st in stages) {
            for (final n in [10, 20, 30]) {
              for (final sd in _seeds) {
                final set = st.buildSet(Random(sd), count: n);
                expect(set.length, n, reason: '${st.id} n=$n 문항 수');
                _expectNoDup('${st.id} n=$n seed=$sd', set);
                sessions++;
              }
            }
          }
          for (final d in ElemExamDifficulty.values) {
            for (final sd in _seeds) {
              final set = ElemUnitExam.build(u, lad, d, Random(sd));
              expect(set.length, ElemUnitExam.questionCount, reason: '${u.id}/exam-${d.id}');
              _expectNoDup('${u.id}/exam-${d.id} seed=$sd', set);
              sessions++;
            }
          }
        }
      }
      expect(sessions > 3000, isTrue);
    });
  });
}