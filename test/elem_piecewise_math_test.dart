// 교과서식 구간함수 `f(x) = cases{식 | 조건 ; …}` 조판 검증.
//
// - 중괄호 깊이를 세는 파싱(분수 · 근호 · 집합 · 절댓값이 식 안에 있어도 줄 · 조건을 바르게 나눔)
// - 2줄 · 3줄 · 분수가 든 줄 화면, `f(x) =` 의 `=` 와 큰 중괄호 가운데 높이 맞춤, 좁은 화면에서 넘침 없음
// - 읽어 주기(스크린리더 · 음성)
// - 고1 함수 · 고2 극한과 연속 · 미분 문항의 구간함수가 모두 새 표기로 바뀌었는지
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_diff_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_limit_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_fn.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_diff.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_limit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_limit_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

const _two = '함수 f(x) = cases{2x + 1 | x < 1 ; x² + k | x ≥ 1}가 x = 1에서 연속일 때, 상수 k의 값은?';
const _three = '함수 f(x) = cases{x + a | x < −1 ; x² + bx | −1 ≤ x < 2 ; 3x − 2 | x ≥ 2}가 모든 실수 x에서 연속일 때';
const _frac = '함수 f(x) = cases{{x² − 1/x − 1} | x ≠ 1 ; k | x = 1}가 x = 1에서 연속일 때, 상수 k의 값은?';

Future<void> _pump(WidgetTester tester, String s, {double width = 700, double fontSize = 24}) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: elemMathText(s, key: const ValueKey('para'), style: TextStyle(fontSize: fontSize, color: Colors.black, height: 1.4)),
        ),
      ),
    ),
  ));
  await tester.pump();
}

/// 단원 문항(기본 트리 · 응용 · 심화 사다리)을 몇 벌 뽑아 글을 모은다.
List<String> _texts(ElemUnit unit, ElemAdvancedLadder ladder) {
  final out = <String>[];
  void take(ElemStage s) {
    for (var seed = 0; seed < 6; seed++) {
      for (final p in s.buildSet(Random(seed), count: 30)) {
        out
          ..add(p.prompt)
          ..add(p.explanation);
      }
    }
  }

  for (final t in unit.allTrees) {
    for (final s in t.stages) {
      take(s);
    }
  }
  final base = unit.trees.first;
  for (final step in ladder.steps) {
    take(ElemAdvanced.treeFor(base, step).stages.single);
    for (final screen in step.guideScreens) {
      for (final l in screen.lines) {
        out.add(l.text);
      }
    }
  }
  return out;
}

/// 예전 말로 풀어 쓴 구간함수(「x < 1에서 f(x) = …, x ≥ 1에서 f(x) = …」, 「x ≠ a에서 f(x) = …, f(a) = …」).
final _oldStyle = RegExp(
  r'(?:에서|일 때) [a-z]\(x\) = [^,]+, [^,]*(?:에서|일 때) [a-z]\(x\) = '
  r'|x ≠ −?\d+에서 f\(x\) = \{[^,]+\}, f\(−?\d+\) = ',
);

void main() {
  group('파싱', () {
    test('2줄 · 이름표', () {
      final segs = elemSplitPiecewise(_two);
      final c = segs.firstWhere((g) => g.cases != null).cases!;
      expect(c.label, 'f(x) =');
      expect([for (final r in c.rows) r.expr], ['2x + 1', 'x² + k']);
      expect([for (final r in c.rows) r.cond], ['x < 1', 'x ≥ 1']);
      expect(segs.first.text, '함수 ');
      expect(segs.last.text, '가 x = 1에서 연속일 때, 상수 k의 값은?');
    });

    test('3줄', () {
      final c = elemSplitPiecewise(_three).firstWhere((g) => g.cases != null).cases!;
      expect(c.rows.length, 3);
      expect(c.rows[1].expr, 'x² + bx');
      expect(c.rows[1].cond, '−1 ≤ x < 2');
    });

    test('식 안의 분수 · 근호 · 집합 · 절댓값 중괄호를 깊이로 건너뛴다', () {
      final c = elemSplitPiecewise(_frac).firstWhere((g) => g.cases != null).cases!;
      expect(c.rows.map((r) => r.expr), ['{x² − 1/x − 1}', 'k']);
      expect(c.rows.map((r) => r.cond), ['x ≠ 1', 'x = 1']);

      final rad = elemSplitPiecewise('f(x) = cases{{√{x + 3} − 2/x − 1} | x ≠ 1 ; {1/4} | x = 1}이다.')
          .firstWhere((g) => g.cases != null)
          .cases!;
      expect(rad.rows.map((r) => r.expr), ['{√{x + 3} − 2/x − 1}', '{1/4}']);

      final abs = elemSplitPiecewise('g(x) = cases{|x − 1| + {x/2} | x < 0 ; {x | x ≥ 0}의 원소 | x ≥ 0}')
          .firstWhere((g) => g.cases != null)
          .cases!;
      expect(abs.label, 'g(x) =');
      expect(abs.rows.map((r) => r.expr), ['|x − 1| + {x/2}', '{x | x ≥ 0}의 원소']);
      expect(abs.rows.map((r) => r.cond), ['x < 0', 'x ≥ 0']);
    });

    test('짝이 맞지 않거나 낱말 안의 cases는 보통 글', () {
      expect(elemHasPiecewise('f(x) = cases{x | x < 1 ; 2'), isFalse);
      expect(elemHasPiecewise('showcases{a | b}'), isFalse);
      expect(elemHasPiecewise('그냥 글 {1/2}'), isFalse);
      expect(elemHasMath('f(x) = cases{x | x < 1 ; 2 | x ≥ 1}'), isTrue);
    });

    test('고2 공용 도구 pieces · piecesAt', () {
      expect(pieces('f', [('x < 1', 'x + 2'), ('x ≥ 1', '−x + 1')]), 'f(x) = cases{x + 2 | x < 1 ; −x + 1 | x ≥ 1}');
      expect(piecesAt('f', 2, '{x² − 4/x − 2}', 'k'), 'f(x) = cases{{x² − 4/x − 2} | x ≠ 2 ; k | x = 2}');
    });

    test('읽어 주기', () {
      expect(elemSpokenMath('f(x) = cases{{1/2}x | x < 1 ; 3 | x ≥ 1}'), 'f(x)는 x < 1일 때 2분의 1x, x ≥ 1일 때 3');
      final spoken = elemSpeechText(_two);
      expect(spoken.contains('cases'), isFalse, reason: spoken);
      expect(spoken.contains('|'), isFalse, reason: spoken);
      expect(spoken.contains('때'), isTrue, reason: spoken);
    });
  });

  group('화면', () {
    testWidgets('2줄: 큰 중괄호 · 식 · (조건)', (tester) async {
      await _pump(tester, _two);
      expect(tester.takeException(), isNull);
      expect(find.byType(ElemPiecewiseView), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-cases-brace')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-cases-expr-0')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-cases-expr-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-cases-expr-2')), findsNothing);
      expect(find.text('(x < 1)', findRichText: true), findsOneWidget);
      expect(find.text('(x ≥ 1)', findRichText: true), findsOneWidget);
      // 두 줄은 위아래로 쌓이고, 조건 열은 왼쪽 끝이 맞는다.
      final e0 = tester.getRect(find.byKey(const ValueKey('elem-cases-expr-0')));
      final e1 = tester.getRect(find.byKey(const ValueKey('elem-cases-expr-1')));
      final c0 = tester.getRect(find.byKey(const ValueKey('elem-cases-cond-0')));
      final c1 = tester.getRect(find.byKey(const ValueKey('elem-cases-cond-1')));
      expect(e1.top, greaterThan(e0.bottom - 0.5));
      expect((c0.left - c1.left).abs(), lessThan(0.5));
      expect(c0.left, greaterThan(max(e0.right, e1.right)));
      // 중괄호는 두 줄 전체 높이를 덮는다.
      final brace = tester.getRect(find.byKey(const ValueKey('elem-cases-brace')));
      expect(brace.top, lessThanOrEqualTo(e0.top + 0.5));
      expect(brace.bottom, greaterThanOrEqualTo(e1.bottom - 0.5));
      expect(brace.left, lessThan(e0.left));
    });

    testWidgets('3줄: 중괄호가 더 길어진다', (tester) async {
      await _pump(tester, _two);
      final h2 = tester.getRect(find.byKey(const ValueKey('elem-cases-brace'))).height;
      await _pump(tester, _three);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('elem-cases-expr-2')), findsOneWidget);
      expect(find.text('(−1 ≤ x < 2)', findRichText: true), findsOneWidget);
      final h3 = tester.getRect(find.byKey(const ValueKey('elem-cases-brace'))).height;
      expect(h3, greaterThan(h2 * 1.3));
    });

    testWidgets('줄 안의 분수도 쌓은 분수로 조판', (tester) async {
      await _pump(tester, _frac);
      expect(tester.takeException(), isNull);
      final expr0 = find.byKey(const ValueKey('elem-cases-expr-0'));
      expect(find.descendant(of: expr0, matching: find.byType(ElemStackedFraction)), findsOneWidget);
      expect(find.text('(x ≠ 1)', findRichText: true), findsOneWidget);
      // 분수 줄이 더 높아도 각 줄의 조건은 그 줄 식의 가운데 높이에 있다.
      final e0 = tester.getRect(expr0);
      final c0 = tester.getRect(find.byKey(const ValueKey('elem-cases-cond-0')));
      expect((e0.center.dy - c0.center.dy).abs(), lessThan(1.0));
    });

    testWidgets('f(x) = 의 「=」 높이와 큰 중괄호 가운데 뾰족한 곳이 같다', (tester) async {
      for (final s in [_two, _three, _frac]) {
        await _pump(tester, s, fontSize: 26);
        expect(tester.takeException(), isNull);
        final label = tester.getRect(find.byKey(const ValueKey('elem-cases-label')));
        final brace = tester.getRect(find.byKey(const ValueKey('elem-cases-brace')));
        final view = tester.widget<Text>(find.byKey(const ValueKey('elem-cases-label')));
        final tp = TextPainter(text: TextSpan(text: 'f(x) =', style: view.style), textDirection: TextDirection.ltr)..layout();
        final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
        final size = view.style!.fontSize!;
        tp.dispose();
        final eqMid = label.top + baseline - size * 0.28;
        expect((eqMid - brace.center.dy).abs(), lessThan(1.0), reason: s);
        expect(label.right, lessThanOrEqualTo(brace.left + 0.5));
      }
    });

    testWidgets('좁은 화면 · 긴 식에서도 넘치지 않는다', (tester) async {
      const long = '함수 f(x) = cases{{x³ − 3x² + 2x − 7/x² − 4x + 13} + √{x² + 2x + 10} | x < −12345 ; '
          'x⁴ − 2x³ + 3x² − 4x + 5 − {1/x² + 1} | −12345 ≤ x < 67890 ; 3x − 2 | x ≥ 67890}가 모든 실수 x에서 연속일 때';
      for (final w in [160.0, 240.0, 360.0]) {
        await _pump(tester, long, width: w);
        expect(tester.takeException(), isNull, reason: 'width $w');
        final view = tester.getRect(find.byType(ElemPiecewiseView));
        final para = tester.getRect(find.byKey(const ValueKey('para')));
        expect(view.width, lessThanOrEqualTo(w + 0.5), reason: 'width $w');
        expect(view.right, lessThanOrEqualTo(para.right + 0.5), reason: 'width $w');
      }
    });

    testWidgets('실제 고2 문항 글이 그대로 그려진다', (tester) async {
      final def = pieces('f', [(xLt(1), '2x + 1'), (xGe(1), 'x² + k')]);
      await _pump(tester, '함수 $def에 대하여 ${limTo(1)} f(x)의 값이 존재하도록 하는 상수 k의 값은?', width: 420);
      expect(tester.takeException(), isNull);
      expect(find.byType(ElemPiecewiseView), findsOneWidget);
      expect(find.byType(ElemLimit), findsOneWidget);
    });
  });

  group('정적분 ∫_{a}{b} 위아래 쌓기', () {
    testWidgets('∫_{0}{2}: 위끝 2는 ∫ 위, 아래끝 0은 ∫ 아래에 작게', (tester) async {
      await _pump(tester, '∫_{0}{2} f(x) dx의 값은?', width: 400, fontSize: 24);
      expect(tester.takeException(), isNull);
      final box = find.byType(ElemIntegral);
      expect(box, findsOneWidget);
      final sign = tester.getRect(find.descendant(of: box, matching: find.text('∫')));
      final up = tester.getRect(find.descendant(of: box, matching: find.text('2', findRichText: true)));
      final low = tester.getRect(find.descendant(of: box, matching: find.text('0', findRichText: true)));
      expect(up.bottom, lessThanOrEqualTo(sign.top + 0.5));
      expect(low.top, greaterThanOrEqualTo(sign.bottom - 0.5));
      expect(up.height, lessThan(sign.height));
      expect(low.height, lessThan(sign.height));
      // 한 글줄에 이어 붙어 있다(적분 기호 뒤에 식이 같은 줄에 놓임).
      final para = tester.getRect(find.byKey(const ValueKey('para')));
      expect(tester.getRect(box).right, lessThan(para.right));
    });

    testWidgets('끝에 분수 · 구간함수와 함께 있어도 넘치지 않는다', (tester) async {
      await _pump(tester, '∫_{−1}{{1/2}} (2x + 1) dx = ∫_{0}{3} x² dx이고 f(x) = cases{x | x < 1 ; {1/x} | x ≥ 1}이다.', width: 360);
      expect(tester.takeException(), isNull);
      expect(find.byType(ElemIntegral), findsNWidgets(2));
      expect(find.byType(ElemPiecewiseView), findsOneWidget);
      expect(find.byType(ElemStackedFraction), findsNWidgets(2));
    });

    test('읽어 주기: 아래끝부터 위끝까지 적분', () {
      expect(elemSpokenMath('∫_{0}{2} f(x) dx'), '0부터 2까지 적분  f(x) dx');
      final spoken = elemSpeechText('∫_{0}{2} f(x) dx의 값은?');
      expect(spoken.contains('∫'), isFalse, reason: spoken);
      expect(spoken.contains('_'), isFalse, reason: spoken);
      expect(spoken.contains('0부터 2까지 적분'), isTrue, reason: spoken);
      final frac = elemSpeechText('∫_{1}{{1/2}} x dx');
      expect(frac.contains('2분의 1'), isTrue, reason: frac);
      expect(frac.contains('{'), isFalse, reason: frac);
    });
  });

  group('고등 문항 전환', () {
    test('고2 극한과 연속: 구간함수는 모두 cases 표기, 말로 풀어 쓴 정의 없음', () {
      final texts = _texts(unitH2Limit, h2LimitLadder);
      final cases = texts.where((t) => t.contains('cases{')).toList();
      expect(cases, isNotEmpty);
      for (final t in cases) {
        expect(elemHasPiecewise(t), isTrue, reason: t);
        for (final g in elemSplitPiecewise(t).where((g) => g.cases != null)) {
          expect(g.cases!.rows.length, inInclusiveRange(2, 3), reason: t);
          expect(g.cases!.rows.every((r) => r.cond.isNotEmpty), isTrue, reason: t);
        }
      }
      for (final t in texts) {
        expect(_oldStyle.hasMatch(t), isFalse, reason: t);
        expect(t.contains('인 함수 f(x)') && t.contains('cases{'), isFalse, reason: '「f(x) = cases{…}인 함수 f(x)」 겹침: $t');
      }
    });

    test('고2 미분 · 고1 함수: 구간함수 문항도 cases 표기', () {
      final diff = _texts(unitH2Diff, h2DiffLadder);
      expect(diff.any((t) => t.contains('cases{') && t.contains('미분가능')), isTrue);
      final fn = _texts(unitH1Fn, h1FnLadder);
      expect(fn.any((t) => t.contains('cases{') && t.contains('일대일대응')), isTrue);
      for (final t in [...diff, ...fn]) {
        expect(_oldStyle.hasMatch(t), isFalse, reason: t);
        if (t.contains('cases{')) expect(elemHasPiecewise(t), isTrue, reason: t);
      }
    });
  });
}
