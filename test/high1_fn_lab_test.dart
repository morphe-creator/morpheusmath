// 고1 2학기 「함수」 학습소 검증.
//
// - 소단원 6개 × (개념 이해 · 연산 2) + 응용 트리, 등록(코스 · 심화 사다리 · 선수 단원)
// - 개념 이해 단계에 O/X와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~4에 합답형 · 풀이 비교가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - ^ / 조사 / 음수 기호 / 「높이」 · 「함의」 · 내부 코드 없음, 몇몇 정답은 테스트가 따로 다시 계산
//   (모든 문항의 수학 검산은 따로 Python 검산기로 한다)
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';

int _n(String s) => int.parse(s.replaceAll('−', '-'));

const _num = r'(−?\d+)';

/// 숫자 끝소리 받침(0·1·3·6·7·8, 10의 배수는 「십」).
bool _digitBatchim(String digits) {
  final d = int.parse(digits[digits.length - 1]);
  if (d == 0) return true;
  return const {1, 3, 6, 7, 8}.contains(d);
}

/// 중괄호 묶음(분수 · 근호 · 집합)을 안쪽부터 모두 지운 뒤 /가 남아 있으면 안 된다.
String _stripFrac(String t) {
  var s = t;
  while (true) {
    final n = s.replaceAll(RegExp(r'\{[^{}]*\}'), '');
    if (n == s) return s;
    s = n;
  }
}

int _divisors(int n) {
  n = n.abs();
  var c = 0;
  for (var d = 1; d <= n; d++) {
    if (n % d == 0) c++;
  }
  return c;
}

/// 몇몇 유형의 정답을 테스트가 다시 계산한다. 맞춘 유형 이름(없으면 null).
String? _recheck(ElemProblem p) {
  final s = p.prompt;
  RegExpMatch? x;
  bool hit(String pattern) {
    x = RegExp(pattern).firstMatch(s);
    return x != null;
  }

  int g(int i) => _n(x!.group(i)!);
  int ans() => _n(p.answer);

  if (hit('^x \\+ \\{1/x\\} = $_num일 때, x² \\+ \\{1/x²\\}의 값은\\?')) {
    expect(ans(), g(1) * g(1) - 2, reason: s);
    return '역수제곱합';
  }
  if (hit('^x − \\{1/x\\} = $_num일 때, x² \\+ \\{1/x²\\}의 값은\\?')) {
    expect(ans(), g(1) * g(1) + 2, reason: s);
    return '역수제곱차';
  }
  if (hit('^x \\+ \\{1/x\\} = $_num일 때, x³ \\+ \\{1/x³\\}의 값은\\?')) {
    expect(ans(), g(1) * g(1) * g(1) - 3 * g(1), reason: s);
    return '역수세제곱';
  }
  if (hit('^함수 y = (−?)\\{$_num/x(?: [−+] \\d+)?\\}(?: [−+] \\d+)?의 그래프 위의 점 중에서 x좌표와 y좌표가 모두 정수인 점의 개수는\\?')) {
    expect(ans(), 2 * _divisors(g(2)), reason: s);
    return '격자점';
  }
  if (hit('^√\\{x \\+ $_num\\} \\+ √\\{$_num − x\\}의 값이 실수가 되도록 하는 정수 x의 개수는\\?')) {
    expect(ans(), g(1) + g(2) + 1, reason: s);
    return '무리식정수';
  }
  if (hit('^√\\{x \\+ $_num\\} \\+ \\{1/√\\{$_num − x\\}\\}의 값이 실수가 되도록 하는 정수 x의 개수는\\?')) {
    expect(ans(), g(1) + g(2), reason: s);
    return '무리식분모';
  }
  if (hit('^함수 y = \\{k/x − $_num\\} \\+ $_num의 그래프가 제3사분면을 지나지 않도록 하는 자연수 k의 개수는\\?')) {
    expect(ans(), g(1) * g(2), reason: s);
    return '제3사분면';
  }
  if (hit('^X = \\{x \\| 0 ≤ x ≤ $_num\\}에서 X로의 함수')) {
    expect(ans(), 3 + g(1), reason: s);
    return '감소교점';
  }
  return null;
}

final _innerCode = RegExp(r'H1-|h1-|고1-함수|[A-Z]{2,}-\d');

void _checkText(String t, String where) {
  expect(t.contains('^'), isFalse, reason: '$where: ^ 대신 위첨자를 써야 함: $t');
  expect(_stripFrac(t).contains('/'), isFalse, reason: '$where: /는 {a/b} 분수로만: $t');
  expect(RegExp(r'\((은|는|이|을|를|과|와)\)').hasMatch(t), isFalse, reason: '$where: 조사 자리표시 남음: $t');
  expect(RegExp(r'(^|[^0-9A-Za-z])-\d').hasMatch(t), isFalse, reason: '$where: 음수는 −로: $t');
  expect(t.contains('중4'), isFalse, reason: where);
  expect(t.contains('풀이: 풀이'), isFalse, reason: where);
  expect(t.contains('높이'), isFalse, reason: '$where: 「높이」 대신 「y값」: $t');
  expect(t.contains('함의'), isFalse, reason: '$where: 교과서 용어만: $t');
  expect(_innerCode.hasMatch(t), isFalse, reason: '$where: 내부 코드가 학생 글에: $t');
  expect(t.contains('..'), isFalse, reason: '$where: 마침표 두 번: $t');
  expect(RegExp(r'[ᶜ∅]예요').hasMatch(t), isFalse, reason: '$where: ᶜ · ∅ 뒤는 이에요: $t');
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
    expect(p.answer == ElemProblem.oxO || p.answer == ElemProblem.oxX, isTrue, reason: where);
  } else {
    expect(p.isOx, isFalse);
    expect(c.length, 5, reason: '$where: 5지선다 ${p.prompt} $c');
    expect(c.contains(ElemProblem.oxUnsure), isFalse, reason: where);
  }
}

/// 한 세트 안에서 같은 문제(문장 + 그림)가 두 번 나오면 안 된다.
void _noDuplicateStem(List<ElemProblem> set, String where) {
  final stems = [for (final p in set) '${p.prompt}#${elemFigureKey(p.figure)}'];
  expect(stems.toSet().length, stems.length, reason: '$where: 같은 문제가 두 번 나옴');
}

void main() {
  group('등록', () {
    test('단원 · 사다리 · 선수 단원 · 초등 등록 수는 그대로', () {
      expect(unitH1Fn.id, 'h1-fn');
      expect(unitH1Fn.grade, 10);
      expect(unitH1Fn.term, 2);
      expect(unitH1Fn.title, '함수');
      expect(ElemCourses.forGrade(10)!.units.map((u) => u.id), containsAllInOrder(['h1-set', 'h1-prop', 'h1-fn']));
      for (final t in unitH1Fn.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h1-fn');
      expect(ladder, same(h1FnLadder));
      expect(ElemAdvancedRegistry.forTree('고1-함수-01'), same(h1FnLadder));
      expect(ladder!.levels, [1, 2, 3, 4]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h1FnLadder));
      expect(ElemPrereqMap.lowerUnits['h1-fn'], ['h1-set', 'm3-quadfn', 'm3-radical']);
      expect(ElemPrereqMap.lowerOf('h1-fn').length, 3, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('함수 단원 문항', () {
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

    test('소단원 12개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH1Fn.trees.map((t) => t.id), [
        '고1-함수-01', '고1-함수-02', '고1-함수-03',
        '고1-함수-07', '고1-함수-08', '고1-함수-09', '고1-함수-10', '고1-함수-11',
        '고1-함수-12', '고1-함수-13', '고1-함수-14', '고1-함수-15',
      ]);
      expect(unitH1Fn.applied.id, '고1-함수-응용');
      for (final t in unitH1Fn.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 12개 트리 모두 있음 · 원고 글 모양', () {
      for (final t in unitH1Fn.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final md = File('docs/elementary_concepts/h1-fn.md').readAsLinesSync();
      for (final line in md) {
        if (line.startsWith('그림:') || line.startsWith('@') || line.startsWith('#') || line.trim() == '---') continue;
        expect(line.contains('^'), isFalse, reason: line);
        expect(_stripFrac(line).contains('/'), isFalse, reason: line);
        expect(line.contains('높이'), isFalse, reason: line);
        expect(line.contains('함의'), isFalse, reason: line);
        expect(_innerCode.hasMatch(line), isFalse, reason: line);
      }
    });

    test('개념 이해 단계에는 O/X와 5지선다가 섞여 있다', () {
      for (final t in unitH1Fn.trees) {
        final set = t.stages.first.buildSet(Random(5), count: 20);
        expect(set.any((p) => p.ox), isTrue, reason: t.id);
        expect(set.any((p) => !p.ox && p.isChoice), isTrue, reason: t.id);
      }
    });

    test('문제 그림에는 답을 알려 주는 보조선이 없다', () {
      for (final t in unitH1Fn.allTrees) {
        for (final s in t.stages) {
          for (final p in s.buildSet(Random(7), count: 30)) {
            final f = p.figure;
            if (f is ElemPlaneFigure) {
              for (final c in f.curves) {
                // 무리함수 시작점 · 유리함수 점근선은 문제 글에 이미 주어진 정보일 때만 켠다.
                if (c.kind == ElemPlaneCurveKind.rational && c.asymptotes) {
                  expect(p.prompt.contains('점근선'), isTrue, reason: p.prompt);
                }
                if (c.kind == ElemPlaneCurveKind.root && c.startDot) {
                  expect(p.prompt.contains('시작'), isTrue, reason: p.prompt);
                }
              }
            }
          }
        }
      }
    });

    test('심화 Lv 2 · 3 · 4: 합답형 · 풀이 비교 포함', () {
      final base = unitH1Fn.trees.first;
      for (final step in h1FnLadder.steps) {
        final tree = ElemAdvanced.treeFor(base, step);
        final stage = tree.stages.single;
        runStage(stage, 'Lv ${step.level.number}');
        expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
        final set = stage.buildSet(Random(3), count: 30);
        expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue,
            reason: 'Lv ${step.level.number} 합답형');
      }
      final all = [
        for (final step in h1FnLadder.steps)
          ...ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(4), count: 30),
      ];
      expect(all.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '풀이 비교 문항');
      expect(all.any((p) => p.explanation.contains('발상 트리거')), isTrue, reason: '발상 트리거');
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH1Fn.trees.first;
      for (final step in h1FnLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH1Fn, h1FnLadder, d, Random(seed));
          expect(set.length, ElemUnitExam.questionCount, reason: d.name);
          expect(set.map((p) => p.key).toSet().length, set.length, reason: '${d.name} 중복');
          _noDuplicateStem(set, 'exam-${d.name}');
          for (final p in set) {
            _checkShape(p, 'exam-${d.name}');
            _recheck(p);
          }
        }
      }
    });

    tearDownAll(() {
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(6), reason: '$checked');
    });
  });
}
