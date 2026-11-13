import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_levels.dart';

void main() {
  final g = MathProblemGenerator();

  test('레벨 목록: 복소수방정식1·2 순서', () {
    final titles = highComplexSkillLevels.map((l) => l.titleKo).toList();
    expect(titles, contains('복소수방정식1'));
    expect(titles, contains('복소수방정식2'));
    final i1 = titles.indexOf('복소수방정식1');
    final i2 = titles.indexOf('복소수방정식2');
    expect(i2, i1 + 1);
    expect(highComplexSkillLevels[i1].id, 'H-CPX-03');
    expect(highComplexSkillLevels[i2].id, 'H-CPX-11');
  });

  test('H-CPX-03 복소수방정식1 — 객관식·실수/순허수', () {
    final ps = g.generate('H-CPX-03', 12);
    expect(ps.length, 12);
    for (final p in ps) {
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(p.question.contains('1.'), isTrue);
      final q = p.question;
      expect(
        q.contains('실수') ||
            q.contains('순허수') ||
            q.contains('a') ||
            q.contains('b'),
        isTrue,
        reason: q,
      );
    }
  });

  test('H-CPX-11 복소수방정식2 — 객관식·등식 연립', () {
    final ps = g.generate('H-CPX-11', 15);
    expect(ps.length, 15);
    for (final p in ps) {
      expect(int.tryParse(p.answer), inInclusiveRange(1, 4));
      expect(p.question.contains('1.'), isTrue);
      expect(p.question.contains('4.'), isTrue);
      // 등식 형태 (= 복소수 또는 a+b 등)
      expect(
        p.question.contains('=') || p.question.contains('일 때'),
        isTrue,
        reason: p.question,
      );
      expect(p.explanation, isNotEmpty);
      // 해설에 실수/허수 분리 언급
      expect(
        p.explanation.contains('실수') ||
            p.explanation.contains('허수'),
        isTrue,
        reason: p.explanation,
      );
    }
  });
}
