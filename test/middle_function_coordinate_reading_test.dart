import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/function_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_function_levels.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_graph_layout.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

void main() {
  final gen = FunctionProblemGenerator();

  List<String> _options(String question) {
    return question
        .split('\n')
        .where((line) => RegExp(r'^\d+\. ').hasMatch(line.trim()))
        .map((line) => line.replaceFirst(RegExp(r'^\s*\d+\. '), ''))
        .toList();
  }

  group('M-FN-29 좌표 읽기', () {
    test('원점으로부터 얼마나 떨어져 있나 유형이 없다', () {
      final ps = gen.generate('M-FN-29', 80);
      expect(ps.length, 80);
      expect(
        ps.any((p) => p.question.contains('얼마나 떨어져')),
        isFalse,
      );
    });

    test('(0, 0)은 원점이지 x축 위의 점이 아니다', () {
      final ps = gen.generate('M-FN-29', 80);
      final originQs = ps
          .where((p) => p.question.contains('점 (0, 0)'))
          .toList();
      expect(originQs, isNotEmpty);
      for (final p in originQs) {
        if (!p.question.contains('설명으로')) continue;
        final opts = _options(p.question);
        final ans = int.parse(p.answer.trim());
        expect(opts[ans - 1], '원점', reason: p.question);
        expect(p.explanation.contains('원점'), isTrue);
        expect(opts, contains('원점'));
      }
    });

    test('x축·y축 문항은 원점을 점으로 쓰지 않는다', () {
      final ps = gen.generate('M-FN-29', 80);
      for (final p in ps) {
        if (!p.question.contains('설명으로')) continue;
        final match = RegExp(r'점 \((-?\d+), (-?\d+)\)').firstMatch(p.question);
        expect(match, isNotNull, reason: p.question);
        final x = int.parse(match!.group(1)!);
        final y = int.parse(match.group(2)!);
        final opts = _options(p.question);
        final ans = int.parse(p.answer.trim());
        final chosen = opts[ans - 1];
        if (x == 0 && y == 0) {
          expect(chosen, '원점');
        } else if (y == 0) {
          expect(chosen, 'x축 위의 점');
        } else if (x == 0) {
          expect(chosen, 'y축 위의 점');
        }
      }
    });

    test('주관식 그래프는 문제 아래, 객관식 그래프는 오른쪽이다', () {
      final ps = gen.generate('M-FN-29', 24);
      final withGraph =
          ps.where((p) => p.functionExtras?.showGraph == true).toList();
      expect(withGraph, isNotEmpty);
      var sawKeypad = false;
      var sawMc = false;
      for (final p in withGraph) {
        final mc = multipleChoiceOptionCount(p) != null;
        if (mc) {
          sawMc = true;
          expect(functionGraphPrefersLeft(p), isFalse, reason: p.question);
          expect(functionGraphShowsOnRightTab(p), isTrue, reason: p.question);
        } else {
          sawKeypad = true;
          expect(functionGraphPrefersLeft(p), isTrue, reason: p.question);
          expect(functionGraphShowsOnRightTab(p), isFalse, reason: p.question);
        }
      }
      expect(sawKeypad, isTrue);
      expect(sawMc, isTrue);
    });

    test('y좌표 한 값은 직접입력이고 사분면은 객관식이다', () {
      final ps = gen.generate('M-FN-29', 80);
      final yOnly = ps.where((p) => p.question.contains('의 y좌표')).toList();
      expect(yOnly, isNotEmpty);
      for (final p in yOnly) {
        expect(multipleChoiceOptionCount(p), isNull, reason: p.question);
        expect(int.tryParse(p.answer.trim()), isNotNull);
      }
      final quad = ps.where((p) => p.question.contains('어느 사분면')).toList();
      expect(quad, isNotEmpty);
      for (final p in quad) {
        expect(multipleChoiceOptionCount(p), 4, reason: p.question);
      }
    });

    test('축까지 거리 문항은 절댓값이고 DualPane이다', () {
      final ps = gen.generate('M-FN-29', 80);
      final dist = ps.where((p) => p.question.contains('까지의 거리')).toList();
      expect(dist, isNotEmpty);
      for (final p in dist) {
        expect(int.parse(p.answer.trim()) >= 0, isTrue, reason: p.question);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(p.explanation.contains('절댓값') || p.explanation.contains('|'), isTrue);
      }
    });

    test('처음 5문제는 그래프가 있고 개념 DualPane 6페이지다', () {
      final ps = gen.generate('M-FN-29', 24);
      for (var i = 0; i < 5; i++) {
        expect(ps[i].functionExtras?.showGraph, isTrue, reason: '초반 $i');
        expect(
          functionGraphPrefersLeft(ps[i]) || functionGraphShowsOnRightTab(ps[i]),
          isTrue,
          reason: ps[i].question,
        );
      }
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-29');
      expect(pages.where((p) => !p.startsWith('__DIAGRAM:')).length, 6);
      expect(pages, contains('__DIAGRAM:mfn_quadrants__'));
      expect(pages, contains('__DIAGRAM:mfn_plot__'));
      for (final p in ps) {
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
      }
    });
  });

  group('M-FN-30 변화량 읽기', () {
    test('증가량만 묻는 표현을 쓰지 않고 DualPane이다', () {
      final ps = gen.generate('M-FN-30', 80);
      expect(ps.length, 80);
      for (final p in ps) {
        expect(p.question.contains('증가량'), isFalse, reason: p.question);
        expect(p.explanation.contains('≈'), isFalse, reason: p.explanation);
        expect(DualPaneText.tryParse(p.explanation), isNotNull, reason: p.question);
      }
      expect(ps.any((p) => p.question.contains('Δx')), isTrue);
    });

    test('정수 기울기는 직접입력, 분수는 객관식이다', () {
      final ps = gen.generate('M-FN-30', 80);
      final slopeQ = ps
          .where(
            (p) =>
                p.question.contains('기울기를 구하세요') ||
                p.question.contains('직선의 기울기는?'),
          )
          .toList();
      expect(slopeQ, isNotEmpty);
      final keypad = slopeQ.where((p) => multipleChoiceOptionCount(p) == null);
      final mc = slopeQ.where((p) => multipleChoiceOptionCount(p) != null);
      expect(keypad, isNotEmpty);
      expect(mc, isNotEmpty);
      for (final p in keypad) {
        expect(p.answer.contains('/'), isFalse, reason: p.question);
        expect(p.answer.contains('.'), isFalse, reason: p.answer);
      }
      for (final p in mc) {
        final opts = _options(p.question);
        expect(opts.any((o) => o.contains('/')), isTrue, reason: p.question);
      }
    });

    test('수직선은 기울기를 정의하지 않는다', () {
      final ps = gen.generate('M-FN-30', 80);
      final vert = ps.where((p) => p.question.contains('정의되지 않는다')).toList();
      expect(vert, isNotEmpty);
      for (final p in vert) {
        expect(p.answer, '4');
        expect(p.explanation.contains('무한'), isFalse);
      }
    });

    test('처음 5문제는 변화량 그래프가 있다', () {
      final ps = gen.generate('M-FN-30', 20);
      for (var i = 0; i < 5; i++) {
        expect(ps[i].functionExtras?.showGraph, isTrue, reason: '초반 $i');
      }
      final pages = MiddleFunctionLinearTheoryPages.pagesFor('M-FN-30');
      expect(pages.where((p) => !p.startsWith('__DIAGRAM:')).length, 6);
      expect(pages, contains('__DIAGRAM:mfn_slope__'));
    });
  });

  test('중등 함수 전 레벨에 의미 없는 거리 문항이 없다', () {
    for (final level in middleFunctionSkillLevels) {
      final ps = gen.generate(level.id, 24);
      if (ps.isEmpty) continue;
      expect(
        ps.any((p) => p.question.contains('얼마나 떨어져')),
        isFalse,
        reason: level.id,
      );
    }
  });
}
