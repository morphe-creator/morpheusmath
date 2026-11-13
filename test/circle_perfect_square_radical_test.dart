import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_problem_generator.dart';

/// √1, √4, √9, √16… 처럼 근호 안이 완전제곱수인 표기는 원 관련 문항에서 금지.
void main() {
  bool perfectSq(int n) {
    if (n < 0) return false;
    for (var i = 0; i * i <= n; i++) {
      if (i * i == n) return true;
    }
    return false;
  }

  final underRe = RegExp(r'√(\d+)');
  final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);

  const circleLevels = [
    'H-GEO-40',
    'H-GEO-41',
    'H-GEO-42',
    'H-GEO-43',
    'H-GEO-44',
    'H-GEO-45',
    'H-GEO-46',
    'H-GEO-47',
    'H-GEO-48',
    'H-GEO-49',
  ];

  test('원의 방정식 관련 문항: 완전제곱수 근호(√1,√4,√9…) 미사용', () {
    final gen = HighGeometryProblemGenerator();

    for (final level in circleLevels) {
      final problems = gen.generate(level, 40);
      for (final p in problems) {
        final texts = <String>[p.question, p.answer, p.explanation];
        for (final t in texts) {
          for (final m in underRe.allMatches(t)) {
            final under = int.parse(m.group(1)!);
            expect(
              perfectSq(under),
              isFalse,
              reason: '완전제곱 근호 √$under 발견 ($level)\n$t',
            );
          }
        }
        for (final m in optionLine.allMatches(p.question)) {
          final opt = m.group(2)!;
          for (final um in underRe.allMatches(opt)) {
            final under = int.parse(um.group(1)!);
            expect(
              perfectSq(under),
              isFalse,
              reason: '보기 완전제곱 근호 √$under ($level)\n${p.question}',
            );
          }
        }
      }
    }
  });
}
