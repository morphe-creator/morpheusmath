import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_combination_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/high_permutation_theory_pages.dart';

void main() {
  group('고등 순열 개념정리 커버리지·연관', () {
    test('H-PE-01~16 전부 이론 있음', () {
      for (var n = 1; n <= 16; n++) {
        final id = 'H-PE-${n.toString().padLeft(2, '0')}';
        expect(HighPermutationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighPermutationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        expect(
          HighPermutationTheoryPages.headerTitle(id),
          isNot(equals('순열 — 개념 정리')),
          reason: id,
        );
      }
    });

    test('각 순열 이론에 연결·예제·다음 표현', () {
      for (var n = 1; n <= 16; n++) {
        final id = 'H-PE-${n.toString().padLeft(2, '0')}';
        final j = HighPermutationTheoryPages.pagesFor(id).join('\n');
        expect(
          j.contains('연결') || j.contains('앞에서') || j.contains('지금'),
          isTrue,
          reason: '$id needs organic link',
        );
        expect(j.contains('예제'), isTrue, reason: id);
        expect(
          j.contains('다음에') || j.contains('쓰이나'),
          isTrue,
          reason: '$id needs next link',
        );
      }
    });

    test('조건 순열은 이전 도구와의 접근 차이를 명시', () {
      final pe05 = HighPermutationTheoryPages.pagesFor('H-PE-05').join();
      expect(pe05.contains('사이') && pe05.contains('접근'), isTrue);
      final pe06 = HighPermutationTheoryPages.pagesFor('H-PE-06').join();
      expect(
        pe06.contains('덩어리') || pe06.contains('보수'),
        isTrue,
      );
      final pe07 = HighPermutationTheoryPages.pagesFor('H-PE-07').join();
      expect(pe07.contains('복합') || pe07.contains('분해'), isTrue);
    });

    test('원순열·중복·같은 것은 일렬 순열과의 차이를 언급', () {
      final pe09 = HighPermutationTheoryPages.pagesFor('H-PE-09').join();
      expect(pe09.contains('(n−1)!') || pe09.contains('(n-1)!'), isTrue);
      final pe10 = HighPermutationTheoryPages.pagesFor('H-PE-10').join();
      expect(pe10.contains('n^r') || pe10.contains('중복'), isTrue);
      final pe11 = HighPermutationTheoryPages.pagesFor('H-PE-11').join();
      expect(pe11.contains('k!') || pe11.contains('같은'), isTrue);
    });
  });

  group('고등 조합 개념정리 커버리지·연관', () {
    test('H-CB-01~13 전부 이론 있음', () {
      for (var n = 1; n <= 13; n++) {
        final id = 'H-CB-${n.toString().padLeft(2, '0')}';
        expect(HighCombinationTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = HighCombinationTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(3), reason: id);
        expect(
          HighCombinationTheoryPages.headerTitle(id),
          isNot(equals('조합 — 개념 정리')),
          reason: id,
        );
      }
    });

    test('각 조합 이론에 연결·예제·다음 표현', () {
      for (var n = 1; n <= 13; n++) {
        final id = 'H-CB-${n.toString().padLeft(2, '0')}';
        final j = HighCombinationTheoryPages.pagesFor(id).join('\n');
        expect(
          j.contains('연결') || j.contains('앞에서') || j.contains('지금'),
          isTrue,
          reason: '$id needs organic link',
        );
        expect(j.contains('예제'), isTrue, reason: id);
        expect(
          j.contains('다음에') || j.contains('쓰이나'),
          isTrue,
          reason: '$id needs next link',
        );
      }
    });

    test('조합은 순열과의 구분·접근 차이를 명시', () {
      final cb01 = HighCombinationTheoryPages.pagesFor('H-CB-01').join();
      expect(
        cb01.contains('순열') && (cb01.contains('순서') || cb01.contains('구분')),
        isTrue,
      );
      final cb03 = HighCombinationTheoryPages.pagesFor('H-CB-03').join();
      expect(
        cb03.contains('포함') || cb03.contains('제외'),
        isTrue,
      );
      final cb05 = HighCombinationTheoryPages.pagesFor('H-CB-05').join();
      expect(
        cb05.contains('중복') && (cb05.contains('nHr') || cb05.contains('C(')),
        isTrue,
      );
    });

    test('확률 연계는 분자·분모 구조를 명시', () {
      final pe15 = HighPermutationTheoryPages.pagesFor('H-PE-15').join();
      expect(pe15.contains('확률') && pe15.contains('전체'), isTrue);
      final cb12 = HighCombinationTheoryPages.pagesFor('H-CB-12').join();
      expect(cb12.contains('확률') && cb12.contains('전체'), isTrue);
    });
  });
}
