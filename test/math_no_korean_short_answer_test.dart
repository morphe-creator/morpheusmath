import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/arithmetic_sequence_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_curriculum_gap_generator.dart';
import 'package:morpheusmath/features/math_training/data/elementary_foundation_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_set_proposition_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_geometry_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

final _hangul = RegExp(r'[가-힣]');

void _assertNoKoreanAnswer(MathProblem p, String id) {
  expect(
    _hangul.hasMatch(p.answer),
    isFalse,
    reason: '$id 정답에 한글이 있으면 필기로 입력할 수 없습니다: "${p.answer}"\n${p.question}',
  );
}

void main() {
  test('한글이 정답인 주관식을 만들지 않는다', () {
    final math = MathProblemGenerator();
    final ids = [
      'E-ANG-05',
      'E-DATA-06',
      'E-EX-15',
      'SEQ-27',
      'H-PR-05',
      'H-PROP-06',
      'H-PR-08',
      'M-GEO-13',
    ];
    for (final id in ids) {
      final ps = math.generate(id, 20);
      expect(ps, isNotEmpty, reason: id);
      for (final p in ps) {
        _assertNoKoreanAnswer(p, id);
      }
    }

    final seq = ArithmeticSequenceProblemGenerator().generate('SEQ-27', 12);
    expect(
      seq.every((p) => p.question.contains('1.') && p.question.contains('4.')),
      isTrue,
    );
    expect(seq.every((p) => int.tryParse(p.answer) != null), isTrue);

    final eq = ElementaryFoundationProblemGenerator().generate('E-EX-15', 8);
    expect(
      eq.every((p) => p.isOxQuiz && (p.answer == 'O' || p.answer == 'X')),
      isTrue,
    );

    ElementaryCurriculumGapGenerator().generate('E-ANG-05', 12);
    ElementaryCurriculumGapGenerator().generate('E-DATA-06', 12);
    HighCountingProblemGenerator().generate('H-PR-05', 20);
    HighSetPropositionGenerator().generate('H-PROP-06', 12);
    MiddleGeometryProblemGenerator().generate('M-GEO-13', 12);
  });
}
