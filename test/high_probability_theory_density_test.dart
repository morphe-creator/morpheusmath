import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_probability_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_counting_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_probability_levels.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';

int _gcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = x % y;
    x = y;
    y = t;
  }
  return x;
}

void main() {
  group('H-PR 기본서 밀도', () {
    test('01~11: 6쪽 이상 · dual · 앞에서/예/반례·다음', () {
      for (final level in highProbabilitySkillLevels) {
        final id = level.id;
        expect(HighCountingProbabilityTheoryPages.hasTheory(id), isTrue);
        final pages = HighCountingProbabilityTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(6), reason: id);
        for (final p in pages) {
          expect(DualPaneText.tryParse(p), isNotNull, reason: '$id page');
        }
        final j = pages.join('\n');
        expect(j.contains('앞에서'), isTrue, reason: id);
        expect(j.contains('예') || j.contains('예제'), isTrue, reason: id);
        expect(j.contains('반례') || j.contains('실수'), isTrue, reason: id);
        expect(j.contains('다음'), isTrue, reason: id);
      }
    });

    test('핵심 단원 다이어그램 마커', () {
      const need = {
        'H-PR-01': ['pr_tree', 'pr_path'],
        'H-PR-07': ['venn_complement'],
        'H-PR-08': ['venn_union'],
        'H-PR-09': ['pr_twoway'],
        'H-PR-11': ['pr_binomial'],
      };
      need.forEach((id, ids) {
        final j = HighCountingProbabilityTheoryPages.pagesFor(id).join('\n');
        for (final d in ids) {
          expect(j.contains('__DIAGRAM:$d'), isTrue, reason: '$id $d');
        }
      });
    });

    test('오른쪽 설명에서 다이어그램 토큰 분리', () {
      const raw = '원을 조건으로 자릅니다.\n분모는 B입니다.\n\n__DIAGRAM:pr_twoway__';
      final split = TheoryDiagramMarker.extract(raw);
      expect(split.marker, '__DIAGRAM:pr_twoway__');
      expect(split.prose.contains('분모는 B'), isTrue);
      expect(split.prose.contains('__DIAGRAM'), isFalse);
      expect(TheoryDiagramMarker.isSubstantialProse(split.prose), isTrue);
    });
  });

  group('H-PE·H-CB 다이어그램·밀도', () {
    test('순열 핵심 마커', () {
      final pe01 = HighPermutationTheoryPages.pagesFor('H-PE-01').join();
      expect(pe01.contains('__DIAGRAM:pe_ordered'), isTrue);
      final pe06 = HighPermutationTheoryPages.pagesFor('H-PE-06').join();
      expect(pe06.contains('__DIAGRAM:pe_neighbor'), isTrue);
      expect(
        HighPermutationTheoryPages.pagesFor('H-PE-01').length,
        greaterThanOrEqualTo(5),
      );
    });

    test('조합 핵심 마커', () {
      final cb01 = HighCombinationTheoryPages.pagesFor('H-CB-01').join();
      expect(cb01.contains('__DIAGRAM:cb_select'), isTrue);
      expect(
        HighCombinationTheoryPages.pagesFor('H-CB-05').join().contains('C('),
        isTrue,
      );
    });
  });

  group('H-PR 생성기 06~11', () {
    final gen = HighCountingProblemGenerator();

    test('각 레벨 생성 · 비지 않음 · 기약분수', () {
      for (var n = 6; n <= 11; n++) {
        final id = 'H-PR-${n.toString().padLeft(2, '0')}';
        final ps = gen.generate(id, 20);
        expect(ps.length, greaterThanOrEqualTo(8), reason: id);
        for (final p in ps) {
          expect(p.answer.trim(), isNotEmpty, reason: id);
          expect(p.explanation.trim(), isNotEmpty, reason: id);
          if (!p.answer.contains('/')) continue;
          final bits = p.answer.split('/');
          expect(bits.length, 2, reason: '${p.answer} ${p.question}');
          final top = int.parse(bits[0]);
          final bottom = int.parse(bits[1]);
          expect(bottom, greaterThan(1), reason: p.answer);
          expect(_gcd(top, bottom), 1, reason: p.answer);
        }
      }
    });

    test('합·곱에 나누어 세기·빼기 유형', () {
      var cases = 0, sub = 0;
      for (final id in ['H-PR-01', 'H-PR-02', 'H-PR-05']) {
        for (final p in gen.generate(id, 40)) {
          if (p.explanation.contains('나누어 세기')) cases++;
          if (p.explanation.contains('빼기')) sub++;
        }
      }
      expect(cases, greaterThan(0));
      expect(sub, greaterThan(0));
    });
  });
}
