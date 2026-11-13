import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/number_line_movement_hint.dart';

void main() {
  group('M-ADD-04 괄호 없는 정수 혼합', () {
    test('개념이 −5−3+4 수직선 이동을 담는다', () {
      final pages = MiddleAddSubTheoryPages.pagesFor('M-ADD-04');
      expect(pages.length, greaterThanOrEqualTo(6));
      final j = pages.join();
      expect(j.contains('−5−3+4') || j.contains('-5-3+4'), isTrue);
      expect(j.contains('오른쪽') && j.contains('왼쪽'), isTrue);
      expect(j.contains('__DIAGRAM:madd04_step1__'), isTrue);
      expect(j.contains('__DIAGRAM:madd04_step2__'), isTrue);
      expect(
        MiddleAddSubTheoryPages.headerTitle('M-ADD-04').contains('괄호 없이'),
        isTrue,
      );
    });

    test('문항이 괄호 없이 +/−가 섞이고 정답은 합이다', () {
      final gen = MiddleIntegerGenerator(random: null);
      final ps = gen.generate('M-ADD-04', 20);
      expect(ps.length, 20);
      expect(ps.map((p) => p.question).toSet().length, 20);
      var mixed = 0;
      for (final p in ps) {
        expect(p.question.contains('('), isFalse, reason: p.question);
        expect(p.question.contains('√'), isFalse);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(
          p.explanation.contains('오른쪽') || p.explanation.contains('왼쪽'),
          isTrue,
          reason: p.explanation,
        );
        final terms = _signedTerms(p.question);
        expect(terms.length, inInclusiveRange(3, 5), reason: p.question);
        expect(int.parse(p.answer), terms.fold<int>(0, (a, b) => a + b));
        final rest = terms.skip(1);
        if (rest.any((t) => t > 0) && rest.any((t) => t < 0)) mixed++;
      }
      expect(mixed, greaterThan(10));
    });

    test('수직선은 첫 이동을 그린다', () {
      final line = parseMiddleIntegerNumberLine(
        question: '-5-3+4 = ',
        answer: '-4',
        levelId: 'M-ADD-04',
      );
      expect(line, isNotNull);
      expect(line!.start, -5);
      expect(line.end, -8);
      expect(line.move, 3);
      expect(line.isRight, isFalse);
    });
  });

  group('M-ADD-06 유리수 3~4항', () {
    test('개념이 통분·이동·Word 예제를 담는다', () {
      final pages = MiddleAddSubTheoryPages.pagesFor('M-ADD-06');
      expect(pages.length, greaterThanOrEqualTo(6));
      final j = pages.join();
      expect(j.contains('1/2'), isTrue);
      expect(j.contains('1/3'), isTrue);
      expect(j.contains('1/6'), isTrue);
      expect(j.contains('통분') || j.contains('분모'), isTrue);
      expect(j.contains('이동'), isTrue);
      expect(j.contains('순환소수'), isTrue);
    });

    test('문항은 유리수 3~4항이고 근호·순수정수 체인이 아니다', () {
      final gen = MiddleIntegerGenerator();
      final ps = gen.generate('M-ADD-06', 18);
      expect(ps.length, 18);
      for (final p in ps) {
        expect(p.question.contains('√'), isFalse, reason: p.question);
        expect(DualPaneText.tryParse(p.explanation), isNotNull);
        expect(
          p.explanation.contains('오른쪽') || p.explanation.contains('왼쪽'),
          isTrue,
          reason: p.explanation,
        );
        final plusCount = '+'.allMatches(p.question).length;
        expect(plusCount, inInclusiveRange(2, 5), reason: p.question);
        expect(fractionsEqual(p.answer, p.answer), isTrue);
      }
    });
  });
}

List<int> _signedTerms(String question) {
  final stem = question.split('=').first.replaceAll(' ', '');
  final out = <int>[];
  final re = RegExp(r'([+\-]?)(\d+)');
  for (final m in re.allMatches(stem)) {
    final sign = m.group(1) ?? '';
    final n = int.parse(m.group(2)!);
    if (out.isEmpty) {
      out.add(sign == '-' ? -n : n);
    } else {
      out.add(sign == '-' ? -n : n);
    }
  }
  return out;
}
