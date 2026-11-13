import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_linear_theory_pages.dart';
import 'package:morpheusmath/features/math_training/data/middle_function_quadratic_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/function_skill_tree.dart';

void main() {
  test('M-FN-12~28·38 모두 개념 정리 보유', () {
    for (final id in middleQuadraticFunctionLevelIds) {
      expect(
        MiddleFunctionQuadraticTheoryPages.hasTheory(id),
        isTrue,
        reason: id,
      );
      final pages = MiddleFunctionQuadraticTheoryPages.pagesFor(id);
      expect(pages, isNotEmpty, reason: id);
      expect(pages.length, greaterThanOrEqualTo(3), reason: '$id page count');
      for (final p in pages) {
        expect(p.trim(), isNotEmpty, reason: id);
      }
      final title = MiddleFunctionQuadraticTheoryPages.headerTitle(id);
      expect(title.contains('이차함수'), isTrue, reason: title);
    }
  });

  test('비이차 함수 레벨은 hasTheory false', () {
    expect(MiddleFunctionQuadraticTheoryPages.hasTheory('M-FN-03'), isFalse);
    expect(MiddleFunctionQuadraticTheoryPages.hasTheory('M-FN-11'), isFalse);
    expect(MiddleFunctionQuadraticTheoryPages.hasTheory('M-QUAD-01'), isFalse);
    expect(MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-01'), isEmpty);
  });

  test('Lv1·꼭짓점형·활용 핵심 키워드', () {
    final p12 = MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-12').join();
    expect(p12.contains('ax²'), isTrue);
    expect(p12.contains('이차방정식') || p12.contains('방정식'), isTrue);
    final p16 = MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-16').join();
    expect(p16.contains('q') || p16.contains('위아래'), isTrue);
    final p18 = MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-18').join();
    expect(p18.contains('꼭짓점'), isTrue);
    final p28 = MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-28').join();
    expect(p28.contains('활용') || p28.contains('최대'), isTrue);
  });

  final formalEnding = RegExp(
    r'(습니다|입니다|됩니다|합니다|ㅂ니다|해요|돼요|예요|이에요|세요|봅시다|합시다)(?![가-힣])',
  );

  test('이차함수 설명은 일차함수 개념정리와 같은 비격식 대화체(반말)·2단 구성이다', () {
    for (final id in middleQuadraticFunctionLevelIds) {
      final pages = MiddleFunctionQuadraticTheoryPages.pagesFor(id)
          .where((p) => !p.startsWith('__DIAGRAM:'))
          .toList();
      final joined = pages.join('\n');
      expect(joined, contains('【핵심정리】'), reason: id);
      expect(joined, contains('【이해하기】'), reason: id);
      // 습니다체·해요체 종결이 섞이지 않는다.
      expect(formalEnding.firstMatch(joined)?.group(0), isNull, reason: id);
      // 반말 종결(…야. …돼. …봐.)로 설명한다.
      expect(RegExp(r'(야|돼|봐|해|어|아|여)[.!\n]').hasMatch(joined), isTrue,
          reason: id);
      expect(joined.contains('극값'), isFalse, reason: id);
      expect(joined.contains('½'), isFalse, reason: id);
    }
  });

  test('일차함수 개념정리도 비격식 대화체(반말)로 쓴다', () {
    const ids = [
      'M-FN-01', 'M-FN-02', 'M-FN-03', 'M-FN-04', 'M-FN-05', 'M-FN-06',
      'M-FN-07', 'M-FN-08', 'M-FN-09', 'M-FN-10', 'M-FN-11', 'M-FN-29',
      'M-FN-30', 'M-FN-31', 'M-FN-32', 'M-FN-33', 'M-FN-34', 'M-FN-35',
      'M-FN-36', 'M-FN-37', 'M-FN-39', 'M-FN-40', 'M-FN-41', 'M-FN-42',
      'M-FN-47',
    ];
    for (final id in ids) {
      final joined = MiddleFunctionLinearTheoryPages.pagesFor(id)
          .where((p) => !p.startsWith('__DIAGRAM:'))
          .join('\n');
      if (joined.isEmpty) continue;
      expect(formalEnding.firstMatch(joined)?.group(0), isNull, reason: id);
    }
  });

  test('일반형을 꼭짓점형으로 바꾸는 개념을 포함한다', () {
    final pages = MiddleFunctionQuadraticTheoryPages.pagesFor('M-FN-20').join('\n');
    expect(pages, contains('일반형 → 꼭짓점형'));
    expect(pages, contains('a(x+b/(2a))²'));
    expect(pages, contains('완전제곱'));
    expect(pages, contains('꼭짓점은 (3,−4)'));
  });
}
