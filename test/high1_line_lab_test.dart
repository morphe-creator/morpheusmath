// 고1 2학기 「평면좌표와 직선의 방정식」 학습소 검증.
//
// - 소단원 5개 × (개념 이해 · 연산 2) + 응용 트리, 등록(코스 · 심화 사다리 · 선수 단원)
// - 개념 이해 단계에 O/X(잘 모르겠다 포함)와 5지선다가 섞여 있는지, 한 세트 안에 같은 문제(문장 + 그림)가 없는지
// - 심화 Lv 2~4에 합답형 · 풀이 비교 · 발상 트리거가 있는지
// - 대단원 평가 하 · 중 · 상 20문항(중복 없음)
// - ^ / 조사 / 음수 기호 / 내부 코드 없음, 몇몇 정답은 테스트가 따로 다시 계산
//   (모든 문항의 수학 검산은 H1_LINE_DUMP로 문항을 뽑아 Python 검산기로 따로 한다)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_line_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_line.dart';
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

/// 중괄호 묶음(분수 · 근호)을 안쪽부터 모두 지운 뒤 /가 남아 있으면 안 된다.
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
  RegExpMatch? x;
  bool hit(String pattern) {
    x = RegExp(pattern).firstMatch(s);
    return x != null;
  }

  int g(int i) => _n(x!.group(i)!);
  int ans() => _n(p.answer);
  final pt = '\\($_num, $_num\\)';

  if (hit('^원점과 점 $pt 사이의 거리는\\?')) {
    expect(ans() * ans(), g(1) * g(1) + g(2) * g(2), reason: s);
    return '원점거리';
  }
  if (hit('^두 점 A$pt, B$pt에 대하여 선분 AB를 (\\d+) : (\\d+)로 내분하는 점의 좌표를 \\(p, q\\)라 할 때, p \\+ q의 값은\\?')) {
    final m = g(5), n = g(6);
    expect(ans() * (m + n), m * (g(3) + g(4)) + n * (g(1) + g(2)), reason: s);
    return '내분점합';
  }
  if (hit('^세 점 A$pt, B$pt, C$pt를 꼭짓점으로 하는 삼각형 ABC의 무게중심의 좌표를 \\(p, q\\)라 하면 p \\+ q의 값은\\?')) {
    expect(ans() * 3, g(1) + g(2) + g(3) + g(4) + g(5) + g(6), reason: s);
    return '무게중심';
  }
  if (hit('^두 직선 (−?\\d*)x ([+−]) (\\d*)y(?: ([+−]) (\\d+))? = 0, (−?\\d*)x ([+−]) (\\d*)y(?: ([+−]) (\\d+))? = 0의 교점의 좌표를 \\(p, q\\)라 할 때, p \\+ q의 값은\\?')) {
    int co(String? t, [String? sign]) {
      final v = (t == null || t.isEmpty) ? 1 : (t == '−' ? -1 : _n(t));
      return sign == '−' ? -v : v;
    }

    final a1 = co(x!.group(1)), b1 = co(x!.group(3), x!.group(2)), c1 = x!.group(5) == null ? 0 : co(x!.group(5), x!.group(4));
    final a2 = co(x!.group(6)), b2 = co(x!.group(8), x!.group(7)), c2 = x!.group(10) == null ? 0 : co(x!.group(10), x!.group(9));
    final det = a1 * b2 - a2 * b1;
    final px = (b1 * c2 - b2 * c1) / det, py = (a2 * c1 - a1 * c2) / det;
    expect(px + py, closeTo(ans().toDouble(), 1e-9), reason: s);
    return '교점';
  }
  if (hit('^평행한 두 직선 .* 사이의 거리는\\?')) {
    return '평행선거리';
  }
  return null;
}

final _innerCode = RegExp(r'H1-|h1-|고1-직선|고1-함수|[A-Z]{2,}-\d');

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
    };

void main() {
  group('등록', () {
    test('단원 · 사다리 · 선수 단원 · 초등 등록 수는 그대로', () {
      expect(unitH1Line.id, 'h1-line');
      expect(unitH1Line.grade, 10);
      expect(unitH1Line.term, 2);
      expect(unitH1Line.title, '평면좌표와 직선의 방정식');
      expect(ElemCourses.forGrade(10)!.units.map((u) => u.id), containsAllInOrder(['h1-line', 'h1-set', 'h1-prop', 'h1-fn']));
      for (final t in unitH1Line.trees) {
        expect(t.stages.map((s) => s.id), ['${t.id}/check', '${t.id}/compute', '${t.id}/compute2']);
        expect(t.stages.first.kind, ElemStageKind.conceptCheck);
      }
      final ladder = ElemAdvancedRegistry.forUnit('h1-line');
      expect(ladder, same(h1LineLadder));
      expect(ElemAdvancedRegistry.forTree('고1-직선-01'), same(h1LineLadder));
      expect(ladder!.levels, [1, 2, 3, 4]);
      expect(ElemAdvancedRegistry.all.length, 24, reason: '초등 사다리 수는 그대로');
      expect(ElemAdvancedRegistry.high, contains(h1LineLadder));
      expect(ElemPrereqMap.lowerUnits['h1-line'], ['m2-pyth', 'm2-linfn', 'm2-similar']);
      expect(ElemPrereqMap.lowerOf('h1-line').length, 3, reason: '선수 단원 id가 모두 실제 단원');
    });
  });

  group('직선 단원 문항', () {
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

    test('소단원 5개 × (개념 이해 · 연산 2) + 응용 트리', () {
      expect(unitH1Line.trees.map((t) => t.id), ['고1-직선-01', '고1-직선-02', '고1-직선-03', '고1-직선-04', '고1-직선-05']);
      expect(unitH1Line.applied.id, '고1-직선-응용');
      for (final t in unitH1Line.allTrees) {
        expect(t.stages, isNotEmpty, reason: t.id);
        for (final s in t.stages) {
          runStage(s, s.id);
        }
      }
    });

    test('개념 화면(원고) 5개 트리 모두 있음 · 원고 글 모양', () {
      for (final t in unitH1Line.trees) {
        expect(t.screens, isNotEmpty, reason: '${t.id} 개념 원고');
      }
      final md = File('docs/elementary_concepts/h1-line.md').readAsLinesSync();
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
    });

    test('개념 이해 단계에는 O/X(잘 모르겠다)와 5지선다가 섞여 있다', () {
      for (final t in unitH1Line.trees) {
        final set = t.stages.first.buildSet(Random(5), count: 20);
        expect(set.any((p) => p.ox && p.choices!.contains(ElemProblem.oxUnsure)), isTrue, reason: t.id);
        expect(set.any((p) => !p.ox && p.isChoice), isTrue, reason: t.id);
      }
    });

    test('문제 그림에는 답을 알려 주는 직선 · 이름표가 없다', () {
      for (final t in unitH1Line.allTrees) {
        for (final s in t.stages) {
          for (final p in s.buildSet(Random(7), count: 30)) {
            final f = p.figure;
            if (f is ElemPlaneFigure) {
              // 그림에 그린 직선은 문제 글에 이미 식이 주어진 것뿐이어야 한다.
              if (f.lines.isNotEmpty || f.verticals.isNotEmpty || f.slopes.isNotEmpty) {
                expect(p.prompt.contains('직선') || p.prompt.contains('y = '), isTrue, reason: p.prompt);
              }
              for (final q in f.points) {
                expect(p.prompt.contains(q.$1), isTrue, reason: '그림의 점 ${q.$1}은 문제 글에 있는 점이어야 함: ${p.prompt}');
              }
            }
          }
        }
      }
    });

    test('심화 Lv 2 · 3 · 4: 합답형 · 풀이 비교 · 발상 트리거 포함', () {
      final base = unitH1Line.trees.first;
      for (final step in h1LineLadder.steps) {
        final tree = ElemAdvanced.treeFor(base, step);
        final stage = tree.stages.single;
        runStage(stage, 'Lv ${step.level.number}');
        expect(step.guideScreens, isNotEmpty, reason: 'Lv ${step.level.number} 요령');
        final set = stage.buildSet(Random(3), count: 30);
        expect(set.any((p) => p.prompt.contains('ㄱ.') && p.prompt.contains('ㄴ.') && p.prompt.contains('ㄷ.')), isTrue,
            reason: 'Lv ${step.level.number} 합답형');
      }
      final all = [
        for (final step in h1LineLadder.steps)
          ...ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(4), count: 30),
      ];
      expect(all.any((p) => p.prompt.contains('풀이 1') && p.prompt.contains('풀이 2')), isTrue, reason: '풀이 비교 문항');
      expect(all.any((p) => p.explanation.contains('발상 트리거')), isTrue, reason: '발상 트리거');
    });

    test('합답형 정답 조합은 ㄱ · ㄴ · ㄷ 꼴', () {
      final base = unitH1Line.trees.first;
      for (final step in h1LineLadder.steps) {
        final set = ElemAdvanced.treeFor(base, step).stages.single.buildSet(Random(8), count: 30);
        for (final p in set.where((p) => p.prompt.contains('ㄱ.'))) {
          expect(RegExp(r'^ㄱ(, ㄴ)?(, ㄷ)?$|^ㄴ(, ㄷ)?$|^ㄷ$').hasMatch(p.answer), isTrue, reason: p.answer);
        }
      }
    });

    test('대단원 평가 하 · 중 · 상 20문항', () {
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 4; seed++) {
          final set = ElemUnitExam.build(unitH1Line, h1LineLadder, d, Random(seed));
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

    test('검산용 문항 내보내기(H1_LINE_DUMP가 있을 때만)', () {
      final path = Platform.environment['H1_LINE_DUMP'];
      if (path == null || path.isEmpty) return;
      final out = <Map<String, Object?>>[];
      final base = unitH1Line.trees.first;
      final stages = <(String, ElemStage)>[
        for (final t in unitH1Line.allTrees)
          for (final s in t.stages) (s.id, s),
        for (final step in h1LineLadder.steps) ('Lv ${step.level.number}', ElemAdvanced.treeFor(base, step).stages.single),
      ];
      for (final (name, s) in stages) {
        for (var seed = 0; seed < 40; seed++) {
          try {
            for (final p in s.buildSet(Random(seed), count: 30)) {
              out.add(_json(p, name, seed));
            }
          } catch (e) {
            out.add({'stage': name, 'seed': seed, 'error': '$e'});
          }
        }
      }
      File(path).writeAsStringSync(const JsonEncoder.withIndent(null).convert(out));
    });

    tearDownAll(() {
      expect(total, greaterThan(0));
      expect(checked.keys.length, greaterThanOrEqualTo(3), reason: '$checked');
    });
  });
}
