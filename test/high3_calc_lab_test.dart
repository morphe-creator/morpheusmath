// 고3 「미적분Ⅱ」(수열의 극한 · 여러 가지 미분법 · 여러 가지 적분법) 학습소 검증.
//
// - 단원 3개(h3-seqlim · h3-diff2 · h3-integ2): 소단원 × (개념 이해 · 연산 2) + 응용 트리, 등록(고3 코스 · 심화 사다리 Lv 2~4 · 선수 단원)
// - 개념 이해에 O/X(잘 모르겠다)와 5지선다가 섞여 있는지, O 비율 40~60%, 한 세트 안 중복 없음
// - 심화 Lv 2~4(응용 · 심화 Lv1 · 심화 Lv2)에 합답형 · 풀이 비교 · 발상 트리거 · 「왜 이렇게 풀까요?」가 있는지
// - 대단원 평가 하 · 중 · 상 20문항
// - 표기: 거듭제곱은 위첨자(식 지수만 ^{…}), 분수는 {a/b}, 음수 −, 근호는 √{…}, 내부 코드 없음, 조사
//   (모든 문항의 수학 검산은 H3_CALC_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_diff2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_integ2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_seqlim_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_calc_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_diff2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_integ2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_seqlim.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_choice_order.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

/// 숫자 끝소리 받침(0·1·3·6·7·8, 10의 배수는 「십」).
bool _digitBatchim(String digits) {
  final d = int.parse(digits[digits.length - 1]);
  if (d == 0) return true;
  return const {1, 3, 6, 7, 8}.contains(d);
}

/// 중괄호 묶음을 안쪽부터 모두 지운 뒤 /가 남아 있으면 안 된다.
String _stripFrac(String t) {
  var s = t;
  while (true) {
    final n = s.replaceAll(RegExp(r'\{[^{}]*\}'), '');
    if (n == s) return s;
    s = n;
  }
}

final _innerCode = RegExp(r'H3-|h3-|고3-(수열극한|미분법|적분법)|[A-Z]{2,}-\d');

String _want(String j, bool bat) => switch (j) {
      '이에요' || '예요' => bat ? '이에요' : '예요',
      '은' || '는' => bat ? '은' : '는',
      '을' || '를' => bat ? '을' : '를',
      '과' || '와' => bat ? '과' : '와',
      '이라' || '라' => bat ? '이라' : '라',
      _ => bat ? '이' : '가',
    };

void _checkText(String t, String where) {
  expect(t.replaceAll('^{', '').contains('^'), isFalse, reason: '$where: ^는 식 지수 ^{…}로만: $t');
  expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
  expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
  expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
  expect(_innerCode.hasMatch(t), isFalse, reason: '$where: 내부 코드가 학생 글에: $t');
  expect(t.contains('..'), isFalse, reason: '$where: 마침표 두 번: $t');
  expect(t.contains('+ −'), isFalse, reason: '$where: + − 겹침: $t');
  expect(t.contains('− −'), isFalse, reason: '$where: − − 겹침: $t');
  expect(t.contains('+ +'), isFalse, reason: '$where: + + 겹침: $t');
  expect(RegExp(r'[0-9]\*\*|x\^(?!\{)').hasMatch(t), isFalse, reason: '$where: 거듭제곱은 위첨자: $t');
  expect(RegExp(r'√(?!\{)').hasMatch(t), isFalse, reason: '$where: 근호는 √{…}: $t');
  expect(RegExp(r'[a-z]¹(?![⁰-⁹])').hasMatch(t.replaceAll('e¹', '')), isFalse, reason: '$where: 지수 1은 생략: $t');
  expect(RegExp(r'(^|[ (=−+×])1(x|ln |sin|cos|tan|eˣ)').hasMatch(t), isFalse, reason: '$where: 계수 1은 생략: $t');
  expect(RegExp(r'\b0x|\(\)|e\^\{[01]\}').hasMatch(t), isFalse, reason: '$where: 0x · 빈 괄호 · e^{0}: $t');
  expect(t.contains('A^c') || t.contains('Aᶜ'), isFalse, reason: where);
  expect(RegExp(r'(이에요|예요)[가-힣]').hasMatch(t), isFalse, reason: '$where: 어미 뒤 글자: $t');
  for (final m in RegExp(r'(?<![0-9.\-−/{^])(\d+)(이에요|예요)').allMatches(t)) {
    expect(m.group(2), _want(m.group(2)!, _digitBatchim(m.group(1)!)), reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{^])(\d+)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    expect(m.group(2), _want(m.group(2)!, _digitBatchim(m.group(1)!)), reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
  for (final m in RegExp(r'(\d)\)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    expect(m.group(2), _want(m.group(2)!, _digitBatchim(m.group(1)!)), reason: '$where: ${m.group(0)} (괄호 뒤 받침 조사): $t');
  }
}

void _checkShape(ElemProblem p, String where) {
  for (final t in [p.prompt, p.answer, p.explanation, ...?p.choices]) {
    _checkText(t, where);
  }
  expect(p.prompt.trim(), isNotEmpty, reason: where);
  expect(p.answer.trim(), isNotEmpty, reason: where);
  expect(p.explanation.trim(), isNotEmpty, reason: where);
  final c = p.choices;
  if (c == null) {
    expect(int.tryParse(p.answer), isNotNull, reason: '$where: 단답은 정수 키패드 입력: ${p.prompt} → ${p.answer}');
    expect(int.parse(p.answer), greaterThanOrEqualTo(0), reason: where);
    return;
  }
  expect(c.toSet().length, c.length, reason: '$where: 보기 중복 ${p.prompt} $c');
  expect(c.where((e) => e == p.answer).length, 1, reason: '$where: 정답이 보기에 정확히 한 번 ${p.prompt} $c / ${p.answer}');
  if (p.ox) {
    expect(c, ElemProblem.oxChoices, reason: where);
    expect(c, contains('잘 모르겠다'), reason: where);
    expect(p.answer == ElemProblem.oxO || p.answer == ElemProblem.oxX, isTrue, reason: where);
    expect(RegExp(r'다\.( \(단, [^()]*(\([^()]*\)[^()]*)*\))?$').hasMatch(p.prompt.trimRight()), isTrue, reason: '$where: O/X 문장은 ~다.: ${p.prompt}');
  } else {
    expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
    expect(c.contains(ElemProblem.oxUnsure), isFalse, reason: where);
    expect(RegExp(r'(은|는)\?( \(.*\))?$|모두 고르면\?$|옳은 것은\?$').hasMatch((p.prompt.contains('〈보기〉') ? p.prompt.split('\n').first : p.prompt.split('\n').last).trimRight()), isTrue, reason: '$where: 물음은 ~은?: ${p.prompt}');
    if (RegExp(r'^−?\{\d+/\d+\}$').hasMatch(p.answer)) {
      expect(p.prompt.contains('(기약분수로)') || p.prompt.contains('ㄱ.'), isTrue, reason: '$where: 분수 정답 표기 안내: ${p.prompt}');
    }
  }
}

void _noDuplicateStem(List<ElemProblem> set, String where) {
  final stems = [for (final p in set) '${p.prompt}#${elemFigureKey(p.figure)}'];
  expect(stems.toSet().length, stems.length, reason: '$where: 같은 문제가 두 번 나옴');
}

Map<String, Object?> _json(ElemProblem p, String unit, String stage, int seed) => {
      'unit': unit,
      'stage': stage,
      'seed': seed,
      'prompt': p.prompt,
      'answer': p.answer,
      'choices': p.choices,
      'ox': p.ox,
      'explanation': p.explanation,
      'figure': elemFigureKey(p.figure),
    };

final _units = <(ElemUnit, ElemAdvancedLadder, String)>[
  (unitH3SeqLim, h3SeqLimLadder, 'h3-seqlim'),
  (unitH3Diff2, h3Diff2Ladder, 'h3-diff2'),
  (unitH3Integ2, h3Integ2Ladder, 'h3-integ2'),
];

void main() {
  group('등록', () {
    test('단원 3개 · 고3 코스 2학기 · 사다리 Lv 2~4 · 선수 단원', () {
      expect([for (final (u, _, _) in _units) u.id], ['h3-seqlim', 'h3-diff2', 'h3-integ2']);
      expect([for (final (u, _, _) in _units) u.title], ['수열의 극한', '여러 가지 미분법', '여러 가지 적분법']);
      for (final (u, ladder, id) in _units) {
        expect(u.grade, 12, reason: id);
        expect(u.term, 2, reason: id);
        expect(u.achievementCodes.every((c) => c.startsWith('12미적Ⅱ-')), isTrue, reason: id);
        expect(u.achievementCodes.toSet().length, u.achievementCodes.length, reason: id);
        for (final t in u.trees) {
          expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2'], reason: t.id);
          expect(t.stages.first.kind, ElemStageKind.conceptCheck);
        }
        expect(ElemAdvancedRegistry.forUnit(id), same(ladder));
        expect(ElemAdvancedRegistry.forTree(u.trees.first.id), same(ladder));
        expect(ladder.levels, [1, 2, 3, 4], reason: '최상위 Lv 5는 steps 끝에 이어 붙인다');
        expect(ladder.steps.map((s) => s.level.labelForGrade(12)), ['응용', '심화 Lv1', '심화 Lv2']);
        expect(ladder.steps.map((s) => s.seconds), [80, 100, 120]);
        expect(ElemAdvancedRegistry.high, contains(ladder));
      }
      expect(ElemCourses.forGrade(12), same(high3Course));
      final ids = high3Course.units.map((u) => u.id).toList();
      expect(ids, containsAllInOrder(['h3-seqlim', 'h3-diff2', 'h3-integ2']), reason: '확률과 통계 뒤에 미적분Ⅱ(기하 단원은 그 뒤)');
      expect(ids.toSet().length, ids.length, reason: '단원 id 중복 없음');
      expect(ElemCourses.highGrades, [10, 11, 12]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      for (final id in ['h2-explog', 'h2-trig', 'h2-limit', 'h2-diff', 'h2-integ', 'h3-comb', 'h3-prob', 'h3-stat']) {
        expect(ElemAdvancedRegistry.forUnit(id), isNotNull, reason: '$id 사다리는 그대로');
      }
      // 진도 키(트리 · 단계 id)가 고등 모든 단원 사이에서 겹치지 않는다.
      final allStageIds = <String>[
        for (final g in [10, 11, 12])
          for (final u in ElemCourses.forGrade(g)!.units)
            for (final t in u.allTrees) ...[t.id, for (final s in t.stages) s.id],
      ];
      expect(allStageIds.toSet().length, allStageIds.length, reason: '진도 키 중복');
      expect(ElemPrereqMap.lowerUnits['h3-seqlim'], ['h2-seq', 'h2-limit']);
      expect(ElemPrereqMap.lowerUnits['h3-diff2'], ['h3-seqlim', 'h2-diff', 'h2-explog', 'h2-trig']);
      expect(ElemPrereqMap.lowerUnits['h3-integ2'], ['h3-diff2', 'h2-integ', 'h3-seqlim']);
      // h2-seq(고2 수열) 패키지가 없으면 그 선수 단원만 건너뛴다.
      final hasSeq = ElemPrereqMap.unitById('h2-seq') != null;
      expect(ElemPrereqMap.lowerOf('h3-seqlim').length, hasSeq ? 2 : 1);
      expect(ElemPrereqMap.lowerOf('h3-diff2').length, 4);
      expect(ElemPrereqMap.lowerOf('h3-integ2').length, 3);
    });
  });

  group('미적분Ⅱ 문항', () {
    var total = 0;

    void runStage(ElemStage stage, String where, {int seeds = 10}) {
      // H3_CALC_STRESS=숫자로 시드 수를 늘려 드문 경우까지 훑는다.
      final n = int.tryParse(Platform.environment['H3_CALC_STRESS'] ?? '') ?? seeds;
      for (var seed = 0; seed < n; seed++) {
        final set = stage.buildSet(Random(seed));
        expect(set.length, stage.questionCount, reason: '$where: 서로 다른 문항이 부족함(seed $seed)');
        _noDuplicateStem(set, '$where seed $seed');
        for (final p in set) {
          total++;
          _checkShape(p, where);
        }
      }
      final big = stage.buildSet(Random(99), count: 30);
      expect(big.length, 30, reason: '$where: 30문항 회');
      _noDuplicateStem(big, '$where 30');
    }

    test('소단원 · 응용 트리 문항 모양', () {
      expect(unitH3SeqLim.trees.map((t) => t.title), ['수열의 수렴과 발산', '등비수열의 극한', '급수', '등비급수']);
      expect(unitH3Diff2.trees.map((t) => t.title),
          ['지수 · 로그함수의 극한과 미분', '삼각함수의 덧셈정리 · 극한 · 미분', '몫 · 합성함수의 미분', '매개변수 · 음함수 · 역함수의 미분과 이계도함수', '도함수의 활용']);
      expect(unitH3Integ2.trees.map((t) => t.title), ['여러 가지 함수의 적분', '치환적분과 부분적분', '정적분과 급수의 합 · 넓이', '부피 · 속도와 거리']);
      for (final (u, _, _) in _units) {
        expect(u.applied.stages.length, 5, reason: '${u.id} 응용 5유형');
        for (final t in u.allTrees) {
          for (final s in t.stages) {
            runStage(s, s.id);
          }
        }
      }
    });

    test('개념 원고: 트리마다 인트로 + 5 Step, Step마다 조심할 점, O/X마다 잘 모르겠다, assets = docs', () {
      for (final (u, _, id) in _units) {
        for (final t in u.trees) {
          expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
        }
        final file = File('docs/elementary_concepts/$id.md');
        final asset = File('assets/elementary_concepts/$id.md');
        expect(asset.readAsStringSync(), file.readAsStringSync(), reason: 'assets 원고는 docs와 같아야 함');
        final md = file.readAsLinesSync();
        var unsure = 0, careful = 0, ox = 0;
        for (final line in md) {
          if (line.startsWith('반응 잘 모르겠다:')) unsure++;
          if (line.startsWith('호롱: 조심!')) careful++;
          if (line == '보기: O | X | 잘 모르겠다') ox++;
          if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#') || line.trim() == '---') continue;
          expect(line.replaceAll('^{', '').contains('^'), isFalse, reason: line);
          expect(_stripFrac(line).contains('/'), isFalse, reason: line);
          expect(_innerCode.hasMatch(line), isFalse, reason: line);
          expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(line), isFalse, reason: line);
          expect(RegExp(r'√(?!\{)').hasMatch(line), isFalse, reason: line);
          expect(line.startsWith('주의:'), isFalse, reason: line);
        }
        final n = u.trees.length;
        expect(md.where((l) => l.startsWith('## 인트로')).length, n, reason: '$id 트리마다 인트로');
        expect(md.where((l) => l.startsWith('## Step ')).length, 5 * n, reason: '$id 트리마다 5 Step');
        expect(careful, 5 * n, reason: '$id Step마다 조심할 점');
        expect(unsure, ox, reason: '$id O/X 물음마다 「잘 모르겠다」 반응');
        expect(ox, greaterThanOrEqualTo(n), reason: '$id 트리마다 O/X 물음');
        expect(md.where((l) => l.startsWith('@tree ')).map((l) => l.substring(6)).toList(), u.trees.map((t) => t.id).toList());
      }
    });

    test('심화 요령 원고: 글 모양', () {
      for (final (_, ladder, id) in _units) {
        for (final step in ladder.steps) {
          expect(step.guideScreens, isNotEmpty, reason: '$id Lv ${step.level.number} 요령');
          for (final line in step.guideSource.split('\n')) {
            expect(line.startsWith('주의:'), isFalse, reason: line);
            if (line.startsWith('@') || line.startsWith('#')) continue;
            _checkText(line, '$id Lv ${step.level.number} 요령');
          }
        }
      }
    });

    test('개념 이해: O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final (u, _, _) in _units) {
        for (final t in u.trees) {
          final set = t.stages.first.buildSet(Random(5), count: 20);
          expect(set.any((p) => p.ox && p.choices!.contains(ElemProblem.oxUnsure)), isTrue, reason: t.id);
          expect(set.any((p) => !p.ox && p.isChoice), isTrue, reason: t.id);
          var o = 0, ox = 0;
          for (var seed = 0; seed < 40; seed++) {
            for (final p in t.stages.first.buildSet(Random(seed), count: 20)) {
              if (!p.ox) continue;
              ox++;
              if (p.answer == ElemProblem.oxO) o++;
            }
          }
          final ratio = o / ox;
          expect(ratio, inInclusiveRange(0.4, 0.6), reason: '${t.id} O 비율 $ratio');
        }
      }
    });

    test('심화 Lv 2 · 3 · 4: 합답형 · 풀이 비교 · 발상 트리거 · 고난도 풀이 논의', () {
      for (final (u, ladder, id) in _units) {
        final base = u.trees.first;
        for (final step in ladder.steps) {
          final stage = ElemAdvanced.treeFor(base, step).stages.single;
          runStage(stage, '$id Lv ${step.level.number}');
          final set = stage.buildSet(Random(3), count: 30);
          final where = '$id Lv ${step.level.number}';
          expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue, reason: '$where 합답형');
          expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '$where 풀이 비교');
          expect(set.every((p) => p.explanation.contains('발상 트리거')), isTrue, reason: '$where 발상 트리거');
          expect(set.any((p) => p.explanation.contains('왜 이렇게 풀까요?') && p.explanation.contains('다른 풀이와 비교:') && p.explanation.contains('앞 개념 연결:')),
              isTrue, reason: '$where 고난도 풀이 논의');
          for (final p in set.where((p) => p.prompt.contains('풀이 1'))) {
            expect(p.explanation.contains('두 풀이 비교:'), isTrue, reason: '$where 두 풀이 비교');
          }
          for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
            expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
          }
        }
      }
    });

    test('풀이 비교: 옳은 풀이의 값만 정답과 같다', () {
      for (final (u, ladder, _) in _units) {
        final base = u.trees.first;
        for (final step in ladder.steps) {
          final stage = ElemAdvanced.treeFor(base, step).stages.single;
          for (var seed = 0; seed < 10; seed++) {
            for (final p in stage.buildSet(Random(seed), count: 30).where((p) => p.prompt.contains('풀이 1'))) {
              final ans = RegExp(r'답은 (.+?)(이에요|예요)\.').firstMatch(p.explanation)!.group(1)!;
              final lines = p.prompt.split('\n').where((l) => l.startsWith('풀이 ')).toList();
              expect(lines.length, 2, reason: p.prompt);
              for (final l in lines) {
                final last = RegExp(r'값은 (.+)이다\.$').firstMatch(l)!.group(1)!;
                final ok = p.answer == '두 풀이 모두 옳다.' || (p.answer == '풀이 1만 옳다.' && l.startsWith('풀이 1')) || (p.answer == '풀이 2만 옳다.' && l.startsWith('풀이 2'));
                expect(last == ans, ok, reason: '${p.answer}\n$l\n답 $ans');
              }
            }
          }
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final (u, ladder, id) in _units) {
        for (final d in ElemExamDifficulty.values) {
          for (var seed = 0; seed < 3; seed++) {
            final set = ElemUnitExam.build(u, ladder, d, Random(seed));
            expect(set.length, ElemUnitExam.questionCount, reason: '$id ${d.name}');
            expect(set.map((p) => p.key).toSet().length, set.length, reason: '$id ${d.name} 중복');
            _noDuplicateStem(set, '$id exam-${d.name}');
            for (final p in set) {
              _checkShape(p, '$id exam-${d.name}');
            }
          }
        }
      }
    });

    test('도구: e · ln · π 글과 값 보기 오름차순', () {
      expect(kePow(1, 1), 'e');
      expect(kePow(3, 2), '3e²');
      expect(kePow(-1, 1), '−e');
      expect(kePow(1, -2), '{1/e²}');
      expect(kePow(-3, -1), '−{3/e}');
      expect(kePow(5, 0), '5');
      expect(kLn(1, 2), 'ln 2');
      expect(kLn(3, 2), '3ln 2');
      expect(ePow('x'), 'eˣ');
      expect(ePow('2x'), 'e^{2x}');
      expect(piK(const Fr.c(1, 2)), '{π/2}');
      expect(piK(const Fr.c(3, 1)), '3π');
      expect(integ('0', 'π', 'sin x'), '∫_{0}{π} sin x dx');
      expect(integ('0', '1', 'eˣ'), '∫_{0}{1} eˣdx');
      for (var seed = 0; seed < 60; seed++) {
        final r = Random(seed);
        final p = valChoice(r, '값은?', rvKe(1, 1), [rvInt(1), rvInt(2), rvInt(3), rvLn(1, 2), RV('π', pi), rvKe(2, 1), RV('{1/e}', 1 / e)], '');
        final vals = {'1': 1.0, '2': 2.0, '3': 3.0, 'ln 2': log(2), 'π': pi, '2e': 2 * e, '{1/e}': 1 / e, 'e': e};
        final xs = [for (final c in p.choices!) vals[c]!];
        for (var i = 1; i < xs.length; i++) {
          expect(xs[i - 1] < xs[i], isTrue, reason: '${p.choices}');
        }
        // 화면에 낼 때 다시 정렬해도(정수 · 분수만 읽힘) 순서가 그대로다.
        expect(elemOrderChoices(p).choices, isNotNull);
      }
    });

    test('검산용 문항 내보내기(H3_CALC_DUMP가 있을 때만)', () {
      final path = Platform.environment['H3_CALC_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H3_CALC_SEEDS'] ?? '') ?? 30;
      final out = <Map<String, Object?>>[];
      for (final (u, ladder, id) in _units) {
        final base = u.trees.first;
        final stages = <(String, ElemStage)>[
          for (final t in u.allTrees)
            for (final s in t.stages) (s.id, s),
          for (final step in ladder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
        ];
        for (final (name, s) in stages) {
          for (var seed = 0; seed < seeds; seed++) {
            try {
              for (final p in s.buildSet(Random(seed), count: 30)) {
                out.add(_json(p, id, name, seed));
              }
            } catch (e) {
              out.add({'unit': id, 'stage': name, 'seed': seed, 'error': '$e'});
            }
          }
        }
        for (final d in ElemExamDifficulty.values) {
          for (var seed = 0; seed < 5; seed++) {
            for (final p in ElemUnitExam.build(u, ladder, d, Random(seed))) {
              out.add(_json(p, id, 'exam-${d.name}', seed));
            }
          }
        }
      }
      File(path).writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
    });

    tearDownAll(() {
      expect(total, greaterThan(0));
    });
  });
}
