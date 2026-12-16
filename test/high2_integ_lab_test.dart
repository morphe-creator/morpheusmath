// 고2 2학기 「적분」 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(고2 코스 · 심화 사다리 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~4에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - ^ / 조사 / 음수 기호 / 내부 코드 없음, 몇몇 정답은 테스트가 따로 다시 계산
//   (모든 문항의 수학 검산은 H2_INTEG_DUMP로 문항을 뽑아 Python(sympy) 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_integ_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

/// 숫자 끝소리 받침(0·1·3·6·7·8, 10의 배수는 「십」).
bool _digitBatchim(String digits) {
  final d = int.parse(digits[digits.length - 1]);
  if (d == 0) return true;
  return const {1, 3, 6, 7, 8}.contains(d);
}

/// 중괄호 묶음(분수 · 근호 · 극한 기호)을 안쪽부터 모두 지운 뒤 /가 남아 있으면 안 된다.
String _stripFrac(String t) {
  var s = t;
  while (true) {
    final n = s.replaceAll(RegExp(r'\{[^{}]*\}'), '');
    if (n == s) return s;
    s = n;
  }
}

/// 몇몇 유형의 정답을 테스트가 다시 계산한다. 맞춘 유형 이름(없으면 null).
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  // 위로 쏘아 올린 물체의 최고 높이: h₀ + {v₀²/20}
  final m = RegExp(r'^(지면에서|지면으로부터 높이가 (\d+)인 곳에서) 똑바로 위로 쏘아 올린 물체의 t초 후의 속도가 v\(t\) = (\d+) − 10t일 때, 이 물체가 도달하는 최고 높이는\?').firstMatch(s);
  if (m != null) {
    final h0 = m.group(2) == null ? 0 : int.parse(m.group(2)!);
    final v0 = int.parse(m.group(3)!);
    expect(p.answer, '${h0 + v0 * v0 ~/ 20}', reason: s);
    return '최고 높이';
  }
  // 곡선 y = −x² + c²과 x축으로 둘러싸인 넓이 같은 단순 정적분은 Python 검산기가 맡는다.
  return null;
}

final _innerCode = RegExp(r'H2-|h2-|고2-극한|고2-미분|고2-적분|[A-Z]{2,}-\d');

void _checkText(String t, String where) {
  expect(t.contains('^'), isFalse, reason: '$where: ^ 대신 위첨자를 써야 함: $t');
  expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
  expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
  expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
  expect(t.contains('풀이: 풀이'), isFalse, reason: where);
  expect(t.contains('함의'), isFalse, reason: '$where: 교과서 용어만: $t');
  expect(_innerCode.hasMatch(t), isFalse, reason: '$where: 내부 코드가 학생 글에: $t');
  expect(t.contains('..'), isFalse, reason: '$where: 마침표 두 번: $t');
  expect(t.contains('+ −'), isFalse, reason: '$where: + − 겹침: $t');
  expect(t.contains('− −'), isFalse, reason: '$where: − − 겹침: $t');
  // 좌표 · 괄호 뒤 조사는 괄호 바로 앞 숫자의 받침으로 고른다.
  for (final m in RegExp(r'(\d)\)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) {
      '은' || '는' => bat ? '은' : '는',
      '을' || '를' => bat ? '을' : '를',
      '과' || '와' => bat ? '과' : '와',
      _ => bat ? '이' : '가',
    };
    expect(j, want, reason: '$where: ${m.group(0)} (괄호 뒤 받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(이에요|예요)').allMatches(t)) {
    final want = _digitBatchim(m.group(1)!) ? '이에요' : '예요';
    expect(m.group(2), want, reason: '$where: ${m.group(0)} (받침 조사): $t');
  }
  for (final m in RegExp(r'(?<![0-9.\-−/{])(\d+)(은|는|을|를|이|가|과|와)(?![가-힣])').allMatches(t)) {
    final bat = _digitBatchim(m.group(1)!);
    final j = m.group(2)!;
    final want = switch (j) {
      '은' || '는' => bat ? '은' : '는',
      '을' || '를' => bat ? '을' : '를',
      '과' || '와' => bat ? '과' : '와',
      _ => bat ? '이' : '가',
    };
    expect(j, want, reason: '$where: ${m.group(0)} (받침 조사): $t');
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
  } else {
    expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
    expect(c.contains(ElemProblem.oxUnsure), isFalse, reason: where);
    // 분수 정답이면 문제에 (기약분수로)를 밝힌다.
    if (RegExp(r'^−?\{\d+/\d+\}$').hasMatch(p.answer)) {
      expect(p.prompt.contains('기약분수') || p.prompt.contains('ㄱ.'), isTrue, reason: '$where: 분수 정답 표기 안내: ${p.prompt}');
    }
  }
}

/// 한 세트 안에서 같은 문제(문장 + 그림)가 두 번 나오면 안 된다.
void _noDuplicateStem(List<ElemProblem> set, String where) {
  final stems = [for (final p in set) '${p.prompt}#${elemFigureKey(p.figure)}'];
  expect(stems.toSet().length, stems.length, reason: '$where: 같은 문제가 두 번 나옴');
}

Map<String, Object?> _json(ElemProblem p, String stage, int seed) => {
      'stage': stage,
      'seed': seed,
      'prompt': p.prompt,
      'answer': p.answer,
      'choices': p.choices,
      'ox': p.ox,
      'explanation': p.explanation,
      'figure': elemFigureKey(p.figure),
    };

void main() {
  group('등록', () {
    test('단원 · 고2 코스 · 사다리 · 선수 단원 · 초등 등록 수는 그대로', () {
      expect(unitH2Integ.id, 'h2-integ');
      expect(unitH2Integ.grade, 11);
      expect(unitH2Integ.term, 2);
      expect(unitH2Integ.title, '적분');
      expect(ElemCourses.forGrade(11), same(high2Course));
      expect(high2Course.units.map((u) => u.id), ['h2-explog', 'h2-trig', 'h2-seq', 'h2-limit', 'h2-diff', 'h2-integ', 'h2-absfn']);
      expect(ElemCourses.highGrades, [10, 11, 12]);
      for (final t in unitH2Integ.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h2-integ');
      expect(ladder, same(h2IntegLadder));
      expect(ElemAdvancedRegistry.forTree('고2-적분-01'), same(h2IntegLadder));
      expect(ladder!.levels, [1, 2, 3, 4]);
      expect(ElemAdvancedRegistry.forUnit('h2-limit'), isNotNull, reason: '극한 사다리는 그대로');
      expect(ElemAdvancedRegistry.forUnit('h2-diff'), isNotNull, reason: '미분 사다리는 그대로');
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h2IntegLadder));
      expect(ElemPrereqMap.lowerUnits['h2-integ'], ['h2-diff', 'h2-limit']);
      expect(ElemPrereqMap.lowerOf('h2-integ').length, 2, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('적분 단원 문항', () {
    final checked = <String, int>{};
    var total = 0;

    void runStage(ElemStage stage, String where, {int seeds = 12}) {
      for (var seed = 0; seed < seeds; seed++) {
        final set = stage.buildSet(Random(seed));
        expect(set.length, stage.questionCount, reason: '$where: 서로 다른 문항이 부족함(seed $seed)');
        _noDuplicateStem(set, '$where seed $seed');
        for (final p in set) {
          total++;
          _checkShape(p, where);
          final kind = _recheck(p);
          if (kind != null) checked[kind] = (checked[kind] ?? 0) + 1;
        }
      }
      final big = stage.buildSet(Random(99), count: 30);
      expect(big.length, 30, reason: '$where: 30문항 회');
      _noDuplicateStem(big, '$where 30');
    }

    test('소단원 6개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH2Integ.trees.map((t) => t.id), ['고2-적분-01', '고2-적분-02', '고2-적분-03', '고2-적분-04', '고2-적분-05', '고2-적분-06']);
      expect(unitH2Integ.applied.id, '고2-적분-응용');
      for (final t in unitH2Integ.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 6개 트리 모두 있음 · 원고 글 모양', () {
      for (final t in unitH2Integ.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final md = File('docs/elementary_concepts/h2-integ.md').readAsLinesSync();
      var unsure = 0;
      for (final line in md) {
        if (line.startsWith('반응 잘 모르겠다:')) unsure++;
        if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#') || line.trim() == '---') continue;
        expect(line.contains('^'), isFalse, reason: line);
        expect(_stripFrac(line).contains('/'), isFalse, reason: line);
        expect(line.contains('함의'), isFalse, reason: line);
        expect(_innerCode.hasMatch(line), isFalse, reason: line);
        expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(line), isFalse, reason: line);
      }
      expect(unsure, greaterThanOrEqualTo(5), reason: '원고 O/X 물음마다 「잘 모르겠다」 반응');
      expect(md.where((l) => l.startsWith('## 인트로')).length, 6, reason: '트리마다 인트로');
      expect(md.where((l) => l.startsWith('## Step ')).length, 36, reason: '트리마다 6 Step');
    });

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있고 O 비율은 40~60%', () {
      for (final t in unitH2Integ.trees) {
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
    });

    test('문제 그림은 문제 글이 가리키는 그래프뿐이다', () {
      for (final t in unitH2Integ.allTrees) {
        for (final s in t.stages) {
          for (final p in s.buildSet(Random(7), count: 30)) {
            final f = p.figure;
            if (f is ElemPlaneFigure) {
              expect(p.prompt.contains('그래프'), isTrue, reason: p.prompt);
              expect(f.points, isEmpty, reason: '그래프 문제 그림에 이름표 점 없음: ${p.prompt}');
              expect(f.lines.isEmpty && f.verticals.isEmpty && f.slopes.isEmpty, isTrue, reason: p.prompt);
              expect(f.curves, isNotEmpty, reason: '속도 그래프: ${p.prompt}');
              expect(f.caption, contains('속도'), reason: p.prompt);
            }
          }
        }
      }
    });

    test('심화 Lv 2 · 3 · 4: 합답형 · 풀이 비교 · 발상 트리거 포함', () {
      final base = unitH2Integ.trees.first;
      for (final step in h2IntegLadder.steps) {
        final tree = ElemAdvanced.treeFor(base, step);
        final stage = tree.stages.single;
        runStage(stage, 'Lv ${step.level.number}');
        expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
        final set = stage.buildSet(Random(3), count: 30);
        expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue,
            reason: 'Lv ${step.level.number} 합답형');
        expect(set.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: 'Lv ${step.level.number} 풀이 비교');
        expect(set.every((p) => p.explanation.contains('발상 트리거')), isTrue, reason: 'Lv ${step.level.number} 발상 트리거');
      }
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH2Integ.trees.first;
      for (final step in h2IntegLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH2Integ, h2IntegLadder, d, Random(seed));
          expect(set.length, ElemUnitExam.questionCount, reason: d.name);
          expect(ElemUnitExam.questionCount, 20);
          expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
          _noDuplicateStem(set, 'exam-${d.name}');
          for (final p in set) {
            _checkShape(p, 'exam-${d.name}');
            _recheck(p);
          }
        }
      }
    });

    test('검산용 문항 내보내기(H2_INTEG_DUMP가 있을 때만)', () {
      final path = Platform.environment['H2_INTEG_DUMP'];
      if (path == null || path.isEmpty) return;
      final seeds = int.tryParse(Platform.environment['H2_INTEG_SEEDS'] ?? '') ?? 40;
      final out = <Map<String, Object?>>[];
      final base = unitH2Integ.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH2Integ.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h2IntegLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
      ];
      for (final (name, s) in stages) {
        for (var seed = 0; seed < seeds; seed++) {
          try {
            for (final p in s.buildSet(Random(seed), count: 30)) {
              out.add(_json(p, name, seed));
            }
          } catch (e) {
            out.add({'stage': name, 'seed': seed, 'error': '$e'});
          }
        }
      }
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 10; seed++) {
          for (final p in ElemUnitExam.build(unitH2Integ, h2IntegLadder, d, Random(seed))) {
            out.add(_json(p, 'exam-${d.name}', seed));
          }
        }
      }
      File(path).writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
    });

    tearDownAll(() {
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(1), reason: '$checked');
    });
  });
}
