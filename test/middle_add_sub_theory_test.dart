import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_add_sub_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_number_theory_pages.dart';

void main() {
  group('중등 덧셈·뺄셈 개념정리 재구성', () {
    test('M-INT-01 정수로 표현하기 (수와 연산 맨 앞)', () {
      expect(MiddleNumberTheoryPages.hasTheory('M-INT-01'), isTrue);
      final pages = MiddleNumberTheoryPages.pagesFor('M-INT-01');
      expect(pages.length, greaterThanOrEqualTo(5));
      final j = pages.join();
      expect(j.contains('해발') || j.contains('해저'), isTrue);
      expect(j.contains('이익') || j.contains('손해'), isTrue);
      expect(j.contains('앞') || j.contains('뒤'), isTrue);
      expect(
        MiddleNumberTheoryPages.headerTitle('M-INT-01').contains('정수'),
        isTrue,
      );
    });

    test('M-ABS-01 절댓값이 정수 표현 다음', () {
      expect(MiddleNumberTheoryPages.hasTheory('M-ABS-01'), isTrue);
      final pages = MiddleNumberTheoryPages.pagesFor('M-ABS-01');
      expect(pages.length, greaterThanOrEqualTo(5));
      final j = pages.join();
      expect(j.contains('절댓값') || j.contains('|a|'), isTrue);
      expect(j.contains('거리') || j.contains('수직선'), isTrue);
      expect(
        MiddleNumberTheoryPages.headerTitle('M-ABS-01').contains('절댓값'),
        isTrue,
      );
    });

    test('M-ADD-01 절댓값 연결·부호 규칙 보강', () {
      final add = MiddleAddSubTheoryPages.pagesFor('M-ADD-01').join();
      expect(add.contains('절댓값'), isTrue);
      expect(add.contains('|') || add.contains('부호 정리'), isTrue);
      expect(add.contains('문제 시작') || add.contains('다음'), isTrue);
    });

    test('M-ADD-01~12 상세 페이지 (6장 이상, 차곡차곡)', () {
      for (var i = 1; i <= 12; i++) {
        final id = 'M-ADD-${i.toString().padLeft(2, '0')}';
        expect(MiddleNumberTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleNumberTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: id);
        expect(
          MiddleNumberTheoryPages.headerTitle(id).contains('덧셈'),
          isTrue,
        );
        final joined = pages.join();
        expect(
          joined.contains('문제 시작') || joined.contains('다음'),
          isTrue,
          reason: id,
        );
      }
    });

    test('M-SUB-01~11 상세 페이지', () {
      for (var i = 1; i <= 11; i++) {
        final id = 'M-SUB-${i.toString().padLeft(2, '0')}';
        expect(MiddleNumberTheoryPages.hasTheory(id), isTrue, reason: id);
        final pages = MiddleNumberTheoryPages.pagesFor(id);
        expect(pages.length, greaterThanOrEqualTo(5), reason: id);
        expect(
          MiddleNumberTheoryPages.headerTitle(id).contains('뺄셈'),
          isTrue,
        );
      }
    });

    test('덧셈1·뺄셈1이 서로 다른 핵심 메시지', () {
      final add = MiddleAddSubTheoryPages.pagesFor('M-ADD-01').join();
      final sub = MiddleAddSubTheoryPages.pagesFor('M-SUB-01').join();
      expect(add.contains('부호') || add.contains('절댓값'), isTrue);
      expect(sub.contains('반대수') || sub.contains('a − b'), isTrue);
      expect(add, isNot(equals(sub)));
    });

    test('무리수 덧셈 간단화·동류 키워드', () {
      final a9 = MiddleAddSubTheoryPages.pagesFor('M-ADD-09').join();
      expect(a9.contains('√50') || a9.contains('간단'), isTrue);
      final a8 = MiddleAddSubTheoryPages.pagesFor('M-ADD-08').join();
      expect(a8.contains('동류') || a8.contains('계수'), isTrue);
    });

    test('순환소수 레벨', () {
      final p = MiddleAddSubTheoryPages.pagesFor('M-ADD-12').join();
      expect(p.contains('순환') || p.contains('분수'), isTrue);
      expect(p.contains('방정식') || p.contains('10x'), isTrue);
    });
  });
}
