import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/data/math_theory_pages_catalog.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/proposition_related_levels.dart';

List<int> _answersOf(List<MathProblem> problems) => [
      for (final p in problems) int.parse(p.answer),
    ];

bool _isPeriod4(List<int> a) {
  if (a.length < 8) return false;
  for (var i = 4; i < a.length; i++) {
    if (a[i] != a[i % 4]) return false;
  }
  return true;
}

int _pairRunCount(List<int> a) {
  var pairs = 0;
  for (var i = 0; i < a.length;) {
    var j = i + 1;
    while (j < a.length && a[j] == a[i]) {
      j++;
    }
    if (j - i >= 3) return 999;
    if (j - i == 2) pairs++;
    i = j;
  }
  return pairs;
}

void main() {
  group('H-EQ-05 이차부등식', () {
    test('개념에 절댓값 수직선(mineq_abs_out) 재사용이 없다', () {
      final pages = HighEquationTheoryPages.pagesFor('H-EQ-05');
      expect(pages, isNotEmpty);
      final joined = pages.join('\n');
      expect(joined.contains('mineq_abs_out'), isFalse);
      expect(
        joined.contains('heq_sign_chart') || joined.contains('mfn_roots'),
        isTrue,
      );
    });

    test('생성기가 ≤≥ · a<0 · 중근 · D<0 · 역구성을 섞어 낸다', () {
      final g = MathProblemGenerator();
      final problems = g.generate('H-EQ-05', 60);
      expect(problems.length, 60);
      final blob = problems.map((p) => p.question).join('\n');

      final hasLeGe = blob.contains('\u2264') || blob.contains('\u2265');
      expect(hasLeGe, isTrue, reason: '등호 포함 부등호');
      expect(
        blob.contains('-x\u00b2') || blob.contains('-x'),
        isTrue,
        reason: 'a<0 형태',
      );
      expect(blob.contains(')\u00b2') || RegExp(r'\(x').hasMatch(blob), isTrue);
      expect(
        blob.contains('해 없음') || blob.contains('모든 실수'),
        isTrue,
        reason: 'D=0/D<0 특수해',
      );
      expect(blob.contains('인 이차부등식은?'), isTrue, reason: '역구성');
    });

    test('정답 번호: 개수차≤1 · 3연속 없음 · 2연속≤2 · 주기4 아님 · 세트마다 다름', () {
      final g = MathProblemGenerator();
      final sequences = <String>[];
      for (var s = 0; s < 6; s++) {
        final problems = g.generate('H-EQ-05', 40);
        final answers = _answersOf(problems);
        expect(answers.length, 40);

        final counts = {for (var k = 1; k <= 4; k++) k: 0};
        for (final a in answers) {
          expect(a >= 1 && a <= 4, isTrue);
          counts[a] = counts[a]! + 1;
        }
        final vals = counts.values.toList()..sort();
        expect(vals.last - vals.first <= 1, isTrue, reason: '개수 쏠림 $counts');

        for (var i = 0; i + 2 < answers.length; i++) {
          expect(
            answers[i] == answers[i + 1] && answers[i + 1] == answers[i + 2],
            isFalse,
            reason: '3연속 ${answers.sublist(i, i + 3)} @ $i set=$s',
          );
        }
        expect(_pairRunCount(answers) <= 2, isTrue,
            reason: '2연속 과다 set=$s ${answers}');
        expect(_isPeriod4(answers), isFalse, reason: '주기4 set=$s $answers');

        sequences.add(answers.join(','));
      }
      expect(sequences.toSet().length >= 2, isTrue,
          reason: '세트마다 같은 정답열: $sequences');
    });

    test('정답 균형은 H-EQ-05에만 강제한다(H-EQ-06은 주기4 강제 없음)', () {
      // H-EQ-06 generate가 죽지 않고 문항을 내기만 하면 된다.
      final g = MathProblemGenerator();
      final p6 = g.generate('H-EQ-06', 12);
      expect(p6.length, 12);
      for (final p in p6) {
        final a = int.tryParse(p.answer);
        expect(a, isNotNull);
      }
    });
  });

  group('절댓값 부등식·방정식 선수 단원', () {
    test('H-EQ-06~10 · M-INEQ-18 · M-EQ-18 개념·레벨 존재', () {
      for (final id in [
        'H-EQ-06',
        'H-EQ-07',
        'H-EQ-08',
        'H-EQ-09',
        'H-EQ-10',
        'M-INEQ-18',
        'M-EQ-18',
      ]) {
        expect(findSkillLevel(id), isNotNull, reason: id);
        expect(MathTheoryPagesCatalog.hasTheory(id), isTrue, reason: id);
        expect(MathTheoryPagesCatalog.pagesFor(id), isNotEmpty, reason: id);
      }
      final eq06 = HighEquationTheoryPages.pagesFor('H-EQ-06').join();
      expect(eq06.contains('|x') || eq06.contains('거리'), isTrue);
      expect(eq06.contains('<') || eq06.contains('>'), isTrue);
    });
  });

  group('명제 바로가기 칩 대상', () {
    test('allTargetIds가 실제 레벨·개념과 연결된다', () {
      for (final id in PropositionRelatedLevels.allTargetIds) {
        expect(findSkillLevel(id), isNotNull, reason: id);
        expect(MathTheoryPagesCatalog.hasTheory(id), isTrue, reason: id);
      }
    });
  });
}