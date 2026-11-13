import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';
import 'package:morpheusmath/features/math_training/domain/linear_problem_types.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  final gen = FunctionProblemGenerator();

  test('일차함수 트리 모든 레벨에 유형이 있다', () {
    for (final id in middleLinearFunctionLevelIds) {
      expect(linearProblemTypesFor(id), isNotEmpty, reason: id);
    }
  });

  group('M-FN-06 Lv4 기울기', () {
    test('주관식·처음 5문제만 변화량 그래프·분수 답', () {
      final ps = gen.generate('M-FN-06', 20);
      expect(ps.length, 20);
      for (var i = 0; i < ps.length; i++) {
        final p = ps[i];
        expect(p.functionExtras?.kind, FunctionQuizKind.slopeFromGraph);
        expect(functionGraphShowsOnRightTab(p), isFalse);
        expect(p.question.contains('x 증가량'), isFalse);
        expect(p.question.contains('y 증가량'), isFalse);
        expect(
          RegExp(r'^-?\d+(/\d+)?$').hasMatch(p.answer.trim()),
          isTrue,
          reason: p.answer,
        );
        if (i < 5) {
          expect(functionGraphPrefersLeft(p), isTrue, reason: '초반 $i');
          expect(p.functionExtras!.showGraph, isTrue);
          expect(p.functionExtras!.showDeltaHints, isTrue);
          expect(p.functionExtras!.latticePoints, hasLength(2));
          expect(p.functionExtras!.showLatticeDots, isTrue);
          expect(p.functionExtras!.showPointCoordinates, isTrue);
        } else {
          expect(functionGraphPrefersLeft(p), isFalse, reason: '후반 $i');
          expect(p.functionExtras!.showGraph, isFalse);
          expect(p.functionExtras!.showDeltaHints, isFalse);
          expect(p.functionExtras!.latticePoints, isEmpty);
        }
      }
    });

    test('개념·해설에 변화량을 델타와 병기하고 (-1/2)x를 쓰지 않는다', () {
      final ps = gen.generate('M-FN-06', 20);
      expect(
        ps.any((p) => p.explanation.contains('y의 변화량')),
        isTrue,
      );
      expect(
        ps.any((p) => p.explanation.contains('x의 변화량')),
        isTrue,
      );
      for (final p in ps) {
        expect(p.explanation.contains(RegExp(r'\(-?\d+/\d+\)x')), isFalse,
            reason: p.explanation);
      }
    });

    test('분수 기울기 포함 가능', () {
      final ps = gen.generate('M-FN-06', 40);
      final hasFrac = ps.any((p) => p.answer.contains('/'));
      expect(hasFrac, isTrue);
    });

    test('개념 DualPane 6페이지·식·변화량 유형', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-06');
      expect(pages.where((p) => !p.startsWith('__DIAGRAM:')).length, greaterThanOrEqualTo(6));
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle('M-FN-06').contains('변화'),
        isTrue,
      );
      final ps = gen.generate('M-FN-06', 24);
      expect(ps.any((p) => p.question.contains('y=−3x+5') || p.question.contains('y=-3x+5')), isTrue);
      expect(ps.any((p) => p.question.contains('5−2x') || p.question.contains('5-2x')), isTrue);
      expect(ps.any((p) => p.question.contains('증가할 때')), isTrue);
      expect(ps.any((p) => p.question.contains('평행') || p.question.contains('4x+3')), isTrue);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
      }
    });

    test('표준 생성기를 거쳐도 고등 원-직선 거리 팁이 끼지 않는다', () {
      final ps = MathProblemGenerator().generate('M-FN-06', 12);
      for (final p in ps) {
        expect(p.explanation.contains('중심과 직선'), isFalse, reason: p.explanation);
        expect(p.explanation.contains('라디안'), isFalse);
      }
    });
  });

  group('M-FN-07 Lv5 절편(식)', () {
    test('그래프 없음·붙여 쓴 분수 금지·DualPane', () {
      final ps = gen.generate('M-FN-07', 20);
      expect(ps.length, 20);
      for (final p in ps) {
        expect(p.functionExtras?.kind, FunctionQuizKind.interceptFromEquation);
        expect(functionGraphPrefersLeft(p), isFalse);
        expect(functionGraphShowsOnRightTab(p), isFalse);
        expect(p.question.contains(RegExp(r'-?\d+/\d+x')), isFalse,
            reason: p.question);
        expect(p.question.contains(RegExp(r'\(-?\d+/\d+\)x')), isFalse,
            reason: p.question);
        expect(usesInterceptSequentialInput(p), isTrue);
        expect(p.explanation.contains('<<<LEFT>>>') || DualPaneText.tryParse(p.explanation) != null, isTrue);
      }
    });

    test('개념 DualPane 8페이지', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-07');
      expect(
        pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
        greaterThanOrEqualTo(7),
      );
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle('M-FN-07').contains('절편'),
        isTrue,
      );
    });

    test('유형 집중학습은 해당 유형만', () {
      final ys = gen.generate('M-FN-07', 8, typeId: 'y_int');
      expect(ys, isNotEmpty);
      for (final p in ys) {
        expect(p.question.contains('y절편'), isTrue, reason: p.question);
        expect(isSingleInterceptSequential(p), isTrue);
      }
      final xs = gen.generate('M-FN-07', 8, typeId: 'x_int');
      for (final p in xs) {
        expect(p.question.contains('x절편'), isTrue);
      }
      final both = gen.generate('M-FN-07', 6, typeId: 'both');
      for (final p in both) {
        expect(isDualInterceptSequential(p), isTrue);
      }
    });
  });

  group('M-FN-08 Lv6 절편(그래프)', () {
    test('개념 DualPane과 그래프·객관식 유형', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-08');
      expect(
        pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
        greaterThanOrEqualTo(7),
      );
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle('M-FN-08').contains('그래프'),
        isTrue,
      );
      final gen = FunctionProblemGenerator();
      final ps = gen.generate('M-FN-08', 18);
      expect(ps.length, 18);
      expect(ps.any((p) => p.question.contains('y절편')), isTrue);
      expect(ps.any((p) => p.question.contains('x절편')), isTrue);
      expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
      expect(ps.any((p) => p.question.contains('한 칸')), isTrue);
      for (final p in ps) {
        expect(p.functionExtras?.kind, FunctionQuizKind.lineInterceptSingle);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(p.explanation.contains('중심과 직선'), isFalse);
      }
    });

    test('유형 집중학습 원점·두 절편', () {
      final gen = FunctionProblemGenerator();
      final origin = gen.generate('M-FN-08', 6, typeId: 'origin');
      expect(origin, isNotEmpty);
      for (final p in origin) {
        expect(p.question.contains('원점'), isTrue);
        expect(p.question.contains('\n1.'), isTrue);
      }
      final both = gen.generate('M-FN-08', 6, typeId: 'both_mc');
      for (final p in both) {
        expect(p.question.contains('x절편'), isTrue);
        expect(p.question.contains('y절편'), isTrue);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
    });
  });

  group('M-FN-09 Lv7 일차함수 식', () {
    test('개념 DualPane 6페이지·두 점으로 식', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-09');
      expect(
        pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
        greaterThanOrEqualTo(6),
      );
      expect(pages, contains('__DIAGRAM:mfn_linear__'));
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle('M-FN-09').contains('기울기'),
        isTrue,
      );
    });

    test('객관식 DualPane · 고등 용어 없음', () {
      final ps = gen.generate('M-FN-09', 18);
      expect(ps.length, 18);
      expect(ps.any((p) => p.question.contains('/')), isTrue);
      expect(ps.any((p) => p.question.contains('(0, 0)')), isTrue);
      expect(ps.any((p) => p.question.contains('그래프의 두 점')), isTrue);
      for (final p in ps) {
        expect(p.functionExtras?.kind, FunctionQuizKind.linearFromTwoPoints);
        expect(p.question.contains('\n1.'), isTrue);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.explanation.contains('중심과 직선'), isFalse);
        expect(p.explanation.contains('라디안'), isFalse);
        expect(functionGraphShowsOnRightTab(p), isTrue);
        expect(p.functionExtras!.graphPoint1, isNotNull);
        expect(p.functionExtras!.graphPoint2, isNotNull);
      }
    });

    test('유형 집중학습 원점·y축·검산', () {
      final origin = gen.generate('M-FN-09', 8, typeId: 'origin');
      expect(origin, isNotEmpty);
      for (final p in origin) {
        expect(p.question.contains('(0, 0)'), isTrue, reason: p.question);
      }
      final yAxis = gen.generate('M-FN-09', 8, typeId: 'y_axis');
      for (final p in yAxis) {
        expect(p.question.contains('(0,'), isTrue, reason: p.question);
      }
      final check = gen.generate('M-FN-09', 6, typeId: 'check');
      for (final p in check) {
        expect(p.question.contains('모두 지나는'), isTrue);
      }
    });

    test('표준 생성기를 거쳐도 DualPane 번호가 유지된다', () {
      final ps = MathProblemGenerator().generate('M-FN-09', 10);
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(p.explanation.contains('중심과 직선'), isFalse);
        final idx = int.parse(p.answer);
        expect(p.explanation.contains('정답: $idx'), isTrue, reason: p.explanation);
      }
    });
  });

  group('M-FN-10 Lv8 절편→기울기', () {
    test('개념 DualPane 8페이지', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-10');
      expect(
        pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
        greaterThanOrEqualTo(8),
      );
      expect(pages, contains('__DIAGRAM:mfn_intercepts__'));
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle('M-FN-10').contains('절편'),
        isTrue,
      );
    });

    test('정수 직접입력·분수 객관식 DualPane · 고등 용어 없음', () {
      final ps = gen.generate('M-FN-10', 22);
      expect(ps.length, 22);
      expect(ps.any((p) => p.question.contains('\n1.')), isTrue);
      expect(ps.any((p) => !p.question.contains('\n1.')), isTrue);
      for (final p in ps) {
        expect(p.functionExtras?.kind, FunctionQuizKind.slopeFromIntercepts);
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
        expect(p.explanation.contains('좌하향'), isFalse);
        expect(p.explanation.contains('중심과 직선'), isFalse);
        expect(p.explanation.contains('라디안'), isFalse);
        expect(p.question.contains('x절편 0') || p.question.contains('x절편이 0'), isFalse);
        expect(p.functionExtras!.xIntercept, isNot(0));
        expect(p.functionExtras!.yIntercept, isNot(0));
      }
    });

    test('유형 집중학습 정수·분수·두 점·방향', () {
      final ints = gen.generate('M-FN-10', 8, typeId: 'int_pos');
      expect(ints, isNotEmpty);
      for (final p in ints) {
        expect(p.question.contains('\n1.'), isFalse, reason: p.question);
        expect(int.tryParse(p.answer), isNotNull);
        expect(int.parse(p.answer), greaterThan(0));
      }
      final fracs = gen.generate('M-FN-10', 8, typeId: 'frac_pos');
      expect(fracs, isNotEmpty);
      for (final p in fracs) {
        expect(p.question.contains('\n1.'), isTrue);
        expect(p.question.contains('/'), isTrue);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      }
      final two = gen.generate('M-FN-10', 6, typeId: 'two_point');
      for (final p in two) {
        expect(p.explanation.contains('두 점'), isTrue);
      }
      final dir = gen.generate('M-FN-10', 6, typeId: 'direction');
      for (final p in dir) {
        expect(
          p.question.contains('우상향') || p.question.contains('우하향'),
          isTrue,
          reason: p.question,
        );
      }
    });
  });

  group('M-FN-11 Lv9 절편→일차함수', () {
    test('개념 DualPane 8페이지', () {
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-11');
      expect(
        pages.where((p) => !p.startsWith('__DIAGRAM:')).length,
        greaterThanOrEqualTo(8),
      );
      expect(pages, contains('__DIAGRAM:mfn_intercepts__'));
      expect(
        MiddleFunctionLinearTheoryPages.headerTitle('M-FN-11').contains('절편'),
        isTrue,
      );
    });

    test('식 전체 객관식 DualPane · 순차 입력 아님', () {
      final ps = gen.generate('M-FN-11', 24);
      expect(ps.length, 24);
      for (final p in ps) {
        expect(p.functionExtras?.kind, FunctionQuizKind.linearFromIntercepts);
        expect(p.question.contains('\n1.'), isTrue, reason: p.question);
        expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
        expect(isLinearEquationSequential(p), isFalse);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(p.explanation.contains('좌하향'), isFalse);
        expect(p.explanation.contains('중심과 직선'), isFalse);
        expect(p.explanation.contains('라디안'), isFalse);
        expect(p.functionExtras!.xIntercept, isNot(0));
        expect(p.functionExtras!.yIntercept, isNot(0));
        expect(functionGraphShowsOnRightTab(p), isTrue);
      }
    });

    test('유형 집중학습 부호·검산·기울기 1', () {
      final bothPos = gen.generate('M-FN-11', 6, typeId: 'both_pos');
      expect(bothPos, isNotEmpty);
      for (final p in bothPos) {
        expect(p.functionExtras!.xIntercept, greaterThan(0));
        expect(p.functionExtras!.yIntercept, greaterThan(0));
      }
      final unit = gen.generate('M-FN-11', 6, typeId: 'unit');
      for (final p in unit) {
        expect(p.functionExtras!.slopeNumerator!.abs(), 1);
        expect(p.functionExtras!.slopeDenominator, 1);
      }
      final check = gen.generate('M-FN-11', 6, typeId: 'check');
      for (final p in check) {
        expect(p.explanation.contains('검산'), isTrue);
      }
      final dir = gen.generate('M-FN-11', 6, typeId: 'direction');
      for (final p in dir) {
        expect(
          p.question.contains('우상향') || p.question.contains('우하향'),
          isTrue,
          reason: p.question,
        );
      }
    });
  });

  group('채점 호환', () {
    test('절편 숫자만 입력도 허용', () {
      expect(
        functionAnswersEqual(
          'x:3',
          '3',
          FunctionQuizKind.interceptFromEquation,
        ),
        isTrue,
      );
      expect(
        functionAnswersEqual(
          'y:-2',
          '-2',
          FunctionQuizKind.interceptFromEquation,
        ),
        isTrue,
      );
    });

    test('기울기 분수 동치', () {
      expect(
        functionAnswersEqual('1/2', '1/2', FunctionQuizKind.slopeFromGraph),
        isTrue,
      );
      expect(
        functionAnswersEqual('2/4', '1/2', FunctionQuizKind.slopeFromGraph),
        isTrue,
      );
    });
  });
}
