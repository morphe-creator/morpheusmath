import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

import 'mid2_geo_test_kit.dart';

// 중2 피타고라스 정리: 화면 글의 수만 읽어 세 변의 관계를 직접 계산해 정답을 대조한다.
// (생성기의 표를 쓰지 않는다. 제곱근은 완전제곱수일 때만 허용 — 제곱근은 중3이라 답은 언제나 자연수.)

dynamic _plan(ElemTree t) => t.screens.map((s) => s.lessonPlan).whereType<Object>().first;

int _sq(num v) {
  final r = sqrt(v).round();
  if (r * r != v) throw '완전제곱수 아님: $v';
  return r;
}

/// 글 속의 자연수(지수 ^{2} 와 직각 표시 90° 는 뺀다).
List<int> _nums(String p) => [
      for (final m in RegExp(r'\d+').allMatches(p.replaceAll(RegExp(r'\^\{\d+\}'), '').replaceAll(RegExp(r'= 90°'), ''))) int.parse(m[0]!),
    ];

String _kind(int a, int b, int c) {
  final s = [a, b, c]..sort();
  final l = s[2] * s[2], r = s[0] * s[0] + s[1] * s[1];
  return l < r ? '예각삼각형' : l == r ? '직각삼각형' : '둔각삼각형';
}

List<int> _xs(int a, int b, bool obtuse) => [
      for (var x = b + 1; x < a + b; x++)
        if (obtuse ? x * x > a * a + b * b : x * x < a * a + b * b) x,
    ];

String? _verify(ElemProblem p) {
  final t = p.prompt, n = _nums(t);
  bool has(String s) => t.contains(s);
  if (has('직각삼각형 ABC에서 BC =') && has('AB의 길이는')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('직각삼각형 ABC에서 AB =') && has('AC^{2} = □에서')) return '${n[0] * n[0] - n[1] * n[1]}';
  if (has('직각삼각형 ABC에서 AB =') && has('BC =') && has('AC의 길이는')) return '${_sq(n[0] * n[0] - n[1] * n[1])}';
  if (has('직각삼각형 ABC에서 AB =') && has('AC =') && has('넓이')) {
    final a = _sq(n[0] * n[0] - n[1] * n[1]);
    return '${a * n[1] ~/ 2}';
  }
  if (has('직각삼각형 ABC에서 AB =') && has('둘레')) return '${n[0] + n[1] + _sq(n[0] * n[0] - n[1] * n[1])}';
  if (has('변 BC, AC 위의 정사각형의 넓이가')) return has('변 AB의 길이는') ? '${_sq(n[0] + n[1])}' : '${n[0] + n[1]}';
  if (has('변 AB, AC 위의 정사각형의 넓이가')) return '${n[0] - n[1]}';
  if (has('수선의 발을 D') && has('BD =')) return '${_sq(n[0] * n[0] - n[1] * n[1] + n[2] * n[2])}';
  if (has('수선의 발을 D') && has('AD =')) return '${_sq(n[0] * n[0] - n[2] * n[2]) + _sq(n[1] * n[1] - n[2] * n[2])}';
  if (has('직각삼각형일까요?')) return _kind(n[0], n[1], n[2]) == '직각삼각형' ? '직각삼각형이다' : '직각삼각형이 아니다';
  if (has('크기가 °인 각은?') || has('크기가 90°인 각은?')) {
    // AB, BC, CA 순서
    final m = [n[0], n[1], n[2]].reduce(max);
    expect(_kind(n[0], n[1], n[2]), '직각삼각형', reason: t);
    return m == n[0] ? '∠C' : m == n[1] ? '∠A' : '∠B';
  }
  if (has('직각삼각형이고 x cm가 가장 긴 변')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('직각삼각형이고 가장 긴 변의 길이가')) return '${_sq(n[2] * n[2] - n[0] * n[0])}';
  if (has('어떤 삼각형일까요?')) return _kind(n[0], n[1], n[2]);
  if (has('∠C에 대한 설명')) {
    final l = n[2] * n[2], r = n[0] * n[0] + n[1] * n[1];
    return l < r ? '∠C의 크기는 90°보다 작다' : l == r ? '∠C의 크기는 90°이다' : '∠C의 크기는 90°보다 크다';
  }
  if (has('보다 클 때, 자연수 x')) {
    final a = n[0], b = n[1];
    expect(n[2], b, reason: t);
    final xs = _xs(a, b, has('둔각삼각형'));
    if (has('개수')) return '${xs.length}';
    if (has('가장 작은')) return '${xs.first}';
    if (has('가장 큰')) return '${xs.last}';
    if (has('모두 더하면')) return '${xs.fold<int>(0, (s, x) => s + x)}';
  }
  if (has('직사각형 ABCD의 대각선 AC의 길이는')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('대각선 AC의 길이가') && has('직사각형 ABCD의 넓이')) return '${n[1] * _sq(n[0] * n[0] - n[1] * n[1])}';
  if (has('이등변삼각형 ABC의 꼭짓점 A에서')) return '${_sq(n[0] * n[0] - (n[1] ~/ 2) * (n[1] ~/ 2))}';
  if (has('이등변삼각형 ABC의 넓이')) return '${n[1] * _sq(n[0] * n[0] - (n[1] ~/ 2) * (n[1] ~/ 2)) ~/ 2}';
  if (has('마름모 ABCD의 한 변')) return '${_sq(n[0] * n[0] ~/ 4 + n[1] * n[1] ~/ 4)}';
  if (has('마름모 ABCD의 둘레')) return '${4 * _sq(n[0] * n[0] ~/ 4 + n[1] * n[1] ~/ 4)}';
  if (has('∠B = 90°인 사다리꼴')) return '${_sq(pow(n[1] - n[0], 2) + n[2] * n[2])}';
  if (has('등변사다리꼴')) {
    final leg = n[0], top = n[1], bot = n[2];
    expect((bot - top).isEven, isTrue, reason: t);
    final h = _sq(leg * leg - pow((bot - top) ~/ 2, 2));
    return has('넓이') ? '${(top + bot) * h ~/ 2}' : '$h';
  }
  if (has('사다리를 벽에')) return '${_sq(n[0] * n[0] - n[1] * n[1])}';
  if (has('공원')) return '${n[0] + n[1] - _sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('깃대')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('직육면체의 대각선 AG의 길이는')) return '${_sq(n[0] * n[0] + n[1] * n[1] + n[2] * n[2])}';
  if (has('직육면체의 대각선 AG의 길이가')) return '${_sq(n[2] * n[2] - n[0] * n[0] - n[1] * n[1])}';
  if (has('원뿔의 높이')) return '${_sq(n[1] * n[1] - n[0] * n[0])}';
  if (has('원뿔의 모선')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('정사각뿔')) {
    expect(n[0].isEven, isTrue);
    return '${_sq(pow(n[0] ~/ 2, 2) + n[1] * n[1])}';
  }
  if (has('모서리 BF를 지나')) return '${_sq(pow(n[0] + n[1], 2) + n[2] * n[2])}';
  if (has('한 바퀴 감아')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('바퀴 감아')) return '${_sq(pow(n[0] * n[2], 2) + n[1] * n[1])}';
  if (has('반 바퀴')) {
    expect(n[0].isEven, isTrue);
    return '${_sq(pow(n[0] ~/ 2, 2) + n[1] * n[1])}';
  }
  if (has('직선 l에서 점 A까지')) return '${_sq(n[2] * n[2] + pow(n[0] + n[1], 2))}';
  if (has('∠B = ∠D = 90°인 사각형')) return '${_sq(n[0] * n[0] + n[1] * n[1] - n[2] * n[2])}';
  if (has('직각을 낀 두 변의 길이가')) return '${_sq(n[0] * n[0] + n[1] * n[1])}';
  if (has('빗변의 길이가') && has('나머지 한 변')) return '${_sq(n[0] * n[0] - n[1] * n[1])}';
  return '?';
}

void main() {
  test('피타고라스 정리: 단원 · 트리 · 성취기준 · 기존 레벨 연결(M-GEO-36 · 67은 제곱근, 82는 잠금이라 연결하지 않음)', () {
    final units = {for (final u in ElemCourses.forGrade(8)!.units) u.id: u};
    final u = units['m2-pyth']!;
    expect(u.title, '피타고라스 정리');
    expect(u.term, 2);
    expect(u.trees.map((t) => t.id), ['중2-피타고라스-01', '중2-피타고라스-02', '중2-피타고라스-03', '중2-피타고라스-04']);
    expect(u.applied.id, '중2-피타고라스-응용');
    expect(u.achievementCodes, ['9수03-15']);
    final mine = [for (final t in u.allTrees) ...t.legacyLevelIds];
    expect(mine.toSet(), {'M-GEO-34', 'M-GEO-35'});
    expect(mine.toSet().length, mine.length);
    final others = {
      for (final g in [7, 8])
        for (final o in ElemCourses.forGrade(g)!.units)
          if (o.id != 'm2-pyth') for (final t in o.allTrees) ...t.legacyLevelIds
    };
    expect(mine.where(others.contains), isEmpty);
    for (final t in u.trees) {
      expect(t.stages.length, 2, reason: t.id);
      expect(t.screens.length, inInclusiveRange(4, 8), reason: t.id);
    }
    expect(u.applied.stages.length, 5);
    expect(ElemPrereqMap.lowerOf('m2-pyth').map((e) => e.label), ['중2 도형의 닮음', '중2 삼각형의 성질']);
  });

  test('정답 전수 대조: 화면 글의 수로 세 변의 관계를 직접 계산한다', () {
    final bad = <String>[];
    var count = 0;
    for (final (s, p) in unitProblems('m2-pyth', 4)) {
      count++;
      expect(p.isCorrect(p.answer), isTrue, reason: '${s.id} ${p.prompt}');
      if (p.isChoice) {
        expect(p.choices, contains(p.answer));
        expect(p.choices!.toSet().length, p.choices!.length, reason: '${s.id} ${p.choices}');
      } else {
        expect(RegExp(r'^\d{1,4}$').hasMatch(p.answer), isTrue, reason: '${s.id} 자연수 답 ${p.answer}');
      }
      String? want;
      try {
        want = _verify(p);
      } catch (e) {
        want = '검산 오류 $e';
      }
      if (want != p.answer) bad.add('${s.id}: ${p.prompt} => ${p.answer} (검산 $want)');
    }
    expect(count, greaterThan(1000));
    expect(bad, isEmpty, reason: '${bad.length}개\n${bad.take(12).join('\n')}');
  });

  test('세트 안에 같은 문항이 없다(10 · 20 · 30문제)', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-pyth');
    for (final t in u.allTrees) {
      for (final s in t.stages) {
        for (final n in ElemStage.countOptions) {
          for (var seed = 0; seed < 8; seed++) {
            final set = s.buildSet(Random(seed * 31 + n), count: n);
            expect(set.length, n, reason: '${s.id} $n문제');
            expect(set.map((p) => p.key).toSet().length, n, reason: '${s.id} $n문제 중복');
            expect(set.map((p) => '${p.prompt}|${p.choices}').toSet().length, n, reason: '${s.id} $n문제 글 중복');
          }
        }
      }
    }
  });

  test('수는 깔끔하게: 자연수 길이 · 넓이, 제곱근 기호 없음, 화면 글과 조사', () {
    for (final (s, p) in unitProblems('m2-pyth', 3)) {
      final shown = [p.prompt, p.explanation, ...?p.choices];
      final all = shown.join(' | ');
      expect(RegExp(r'null|NaN|Infinity|Instance of|  |−-|\d\.\d|√').hasMatch(all), isFalse, reason: '${s.id}: $all');
      for (final t in shown) {
        expect(numJosa(t.replaceAllMapped(RegExp(r'\{(\d+)/\d+\}'), (m) => m[1]!)), isNull, reason: '${s.id} 수 뒤 조사: $t');
      }
      expect(RegExp(r'M-GEO|M2-PYT|중2-피타고라스').hasMatch(all), isFalse, reason: '내부 코드');
    }
  });

  test('그림: 고르기 · 자연수 x 세기 · 시간 단축 말고는 모두 그림이 있고, 실제 모양과 맞는다', () {
    var n = 0;
    for (final (s, p) in unitProblems('m2-pyth', 3)) {
      final textOnly = s.id.endsWith('speed') || p.isChoice || p.prompt.contains('자연수');
      if (!p.isChoice) expect(p.figure != null, !textOnly, reason: '${s.id} ${p.prompt}');
      final f = p.figure;
      if (f == null) continue;
      // 원기둥 겉면 최단 거리: 문제는 원기둥 겨냥도, 펼친 그림(풀이)은 채점 뒤 해설 그림(2026-11-30).
      if (f is ElemSolidFigure) {
        expect(p.prompt, contains('원기둥'), reason: '${s.id} ${p.prompt}');
        expect(p.solutionFigure, isA<ElemGeoFigure>(), reason: '${s.id} ${p.prompt}');
        expect(geoFigureProblem(p.solutionFigure! as ElemGeoFigure), isNull, reason: '해설 ${s.id} ${p.prompt}');
        n++;
        continue;
      }
      expect(f, isA<ElemGeoFigure>());
      expect(geoFigureProblem(f as ElemGeoFigure), isNull, reason: '${s.id} ${p.prompt}');
      if (!p.isChoice) {
        expect(f.sideLabels.any((a) => RegExp('^${p.answer} c?m\$').hasMatch(a.$3) && !p.prompt.contains('${p.answer} ')), isFalse,
            reason: '${s.id} 답이 그림에: ${p.prompt}');
      }
      n++;
    }
    expect(n, greaterThan(700));
  });

  test('개념 원고: 트리마다 왜 그런지 대화 · 오개념 · 확인 문제 · 그림이 모두 맞는다', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-pyth');
    var whys = 0;
    for (final t in u.trees) {
      final steps = [for (final st in _plan(t).steps) st].where((st) => !st.isIntro).toList();
      expect(steps.length, 6, reason: t.id);
      final beats = [for (final st in steps) ...st.beats];
      expect(beats.any((b) => b.student == true), isTrue, reason: '${t.id} 대화');
      expect(steps.any((st) => (st.title as String).contains('오개념')), isTrue, reason: t.id);
      whys += steps.where((st) => (st.title as String).contains('왜 그런지')).length;
      for (final st in steps) {
        final figs = [for (final b in st.beats) if (b.figure is ElemGeoFigure) b.figure as ElemGeoFigure];
        expect(figs, isNotEmpty, reason: '${t.id} ${st.title} 그림');
        for (final f in figs) {
          expect(geoFigureProblem(f), isNull, reason: '${t.id} ${st.title}');
        }
        expect(st.beats.where((b) => b.prompt != null).length, 1, reason: '${t.id} ${st.title} 확인 문제');
      }
    }
    expect(whys, greaterThanOrEqualTo(12));
  });

  test('무리수 예고: 01 트리 Step 4 칠판에만 근호 √{2} · √{5}, 읽기는 「루트」, 문제 답에는 √ 없음', () {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-pyth');
    final boards = [
      for (final t in u.trees)
        for (final st in _plan(t).steps)
          for (final b in st.beats)
            if ('${b.boardExpr}${b.boardWork}${b.boardRule}'.contains('√')) (t.id, st.title as String, '${b.boardExpr}${b.boardWork}${b.boardRule}'),
    ];
    expect(boards.length, 1, reason: '$boards');
    expect(boards.single.$1, '중2-피타고라스-01');
    expect(boards.single.$3, contains('√{2}'));
    expect(boards.single.$3, contains('√{5}'));
    expect(elemSpeechText(boards.single.$3), contains('루트 2'));
    for (final (_, p) in unitProblems('m2-pyth', 2)) {
      expect('${p.answer}${p.prompt}${p.explanation}${p.choices}'.contains('√'), isFalse);
    }
  });

  test('읽어주기: 제곱 · 기호를 우리말로, 어색한 기호 없이', () {
    expect(elemSpeechText('AB^{2} = BC^{2} + AC^{2}'), 'AB의 제곱은 BC의 제곱 더하기 AC의 제곱');
    final weird = RegExp(r'[\\{}^…/=<>≤≥∠△°□∽⊥√]|  |,\s*,|괄호');
    final bad = <String>[];
    for (final (_, p) in unitProblems('m2-pyth', 2)) {
      for (final t in [p.prompt, ...?p.choices]) {
        final spoken = elemSpeechText(t);
        if (weird.hasMatch(spoken)) bad.add('$t → $spoken');
      }
    }
    expect(bad, isEmpty, reason: bad.take(10).join('\n'));
  });

  testWidgets('무리수 예고 칠판: √{2} · √{5}가 윗줄 있는 근호(ElemRadical)로 그려진다', (tester) async {
    final u = ElemCourses.forGrade(8)!.units.firstWhere((u) => u.id == 'm2-pyth');
    final board = [
      for (final st in _plan(u.trees.first).steps)
        for (final b in st.beats)
          if (b.boardExpr.contains('√')) b.boardExpr as String,
    ].single;
    expect(elemHasMath(board), isTrue);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: elemMathText(board, style: const TextStyle(fontSize: 22))))));
    expect(find.byType(ElemRadical), findsNWidgets(2));
    expect(find.byKey(const ValueKey('elem-radical-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('elem-radical-5')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
