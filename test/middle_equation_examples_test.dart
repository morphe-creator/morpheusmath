import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/middle_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

void main() {
  const expectedTypes = <String, List<String>>{
    'M-EQ-01': ['x+a=b', 'x−a=b'],
    'M-EQ-02': ['ax+b=c', 'ax−b=c'],
    'M-EQ-03': ['ax+b=cx+d'],
    'M-EQ-04': ['a(x+b)=c'],
    'M-EQ-05': [
      'x÷a+b=c',
      'ax÷b=c',
      '0.5x+b=c',
      '0.2x+b=c',
      'x÷a+x÷b=c',
    ],
    'M-EQ-06': ['(ax+b)÷c=d'],
    'M-EQ-07': ['k÷(x−m)=n', 'k÷(x+m)=n', '(x+a)÷(x+b)=c'],
    'M-EQ-08': ['ax+by=c, dx+ey=f'],
    'M-EQ-09': [
      'k(x+y)=c, x−y=d',
      'k(x−y)=c, x+y=d',
      '2(x+y)+y=c, x−2y=d',
    ],
    'M-EQ-10': ['x÷2+y÷2=s, x−y=d', 'x÷2+y÷3=s, x−y=d'],
    'M-EQ-11': ['−k(x+m)=c', '−k(x−m)=c', '−(x+m)=c', '−k(ax+b)=c'],
    'M-EQ-12': ['좌변 값 계산', '참·거짓 판정', '올바른 해 고르기'],
    'M-EQ-13': [
      '배수와 덧셈',
      '배수와 뺄셈',
      '어떤 수에 덧셈',
      '괄호가 있는 배수',
      '연속하는 두 자연수',
      '합과 차',
      '가격과 개수',
      '거리·속력',
      '농도',
      '일',
      '나이',
    ],
    'M-EQ-14': ['모든 수인 해', '해가 없는 식'],
    'M-EQ-15': ['a:b=c:x', 'a:x=b:c', 'x:a=b:c', '분수 비례식'],
    'M-EQ-16': [
      'x+y=s, x−y=d',
      'ax+b₁y=c₁, ax+b₂y=c₂',
      'a₁x+by=c₁, a₂x−by=c₂',
    ],
    'M-EQ-17': [
      'y=mx+k, ax+by=c',
      'x=my+k, ax+by=c',
      'x+y=s, ax−y=d',
    ],
    'M-EQ-18': [
      '|x−a|=b (b>0)',
      '|x−a|=0',
      '|x−a|=b (b<0)',
      '|ax+b|=c',
      '|x−a|=|x−b|',
    ],
    'M-INEQ-01': ['x>c의 뜻', 'x≤c의 뜻'],
    'M-INEQ-02': ['열린 동그라미·오른쪽', '닫힌 동그라미·왼쪽'],
    'M-INEQ-03': ['x+a>b'],
    'M-INEQ-04': ['ax<c (a>0)'],
    'M-INEQ-05': ['ax<c (a<0)'],
    'M-INEQ-06': ['x+a≥b'],
    'M-INEQ-07': ['ax≥b'],
    'M-INEQ-08': ['ax+b>c'],
    'M-INEQ-09': ['ax+b>cx+d'],
    'M-INEQ-10': ['a(x+b)<c'],
    'M-INEQ-11': ['x÷a+b≥c'],
    'M-INEQ-12': ['x≥c → 수직선', 'x<c → 수직선'],
    'M-INEQ-13': ['닫힌·왼쪽', '열린·오른쪽'],
    'M-INEQ-14': ['a<x≤b의 정수 개수'],
    'M-INEQ-15': ['x<c의 최대 정수', 'x>c의 최소 정수'],
    'M-INEQ-16': ['단가와 예산'],
    'M-INEQ-17': ['고정비와 초과 조건'],
    'M-INEQ-18': ['|x−a|<b', '|x−a|≤b', '|x−a|>b', '|x−a|≥b'],
    'M-INEQ-19': ['a<x<b', 'x>a, x≤b', '|2x−s|≥d', '두 조건의 교집합'],
  };

  test('M-EQ-01~18·M-INEQ-01~19는 개념이해와 유형별 예제를 모두 가진다', () {
    expect(MiddleEquationTheoryPages.exampleTypes, equals(expectedTypes));

    for (final entry in expectedTypes.entries) {
      final pages = MiddleEquationTheoryPages.pagesFor(entry.key);
      final parsed = pages
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .toList();

      final concepts = parsed
          .where((p) => p.badge.startsWith('개념이해'))
          .toList();
      expect(concepts, hasLength(2), reason: entry.key);
      expect(
        concepts.where((p) => p.options.length == 4),
        hasLength(1),
        reason: '${entry.key} concept multiple choice',
      );
      expect(
        concepts.where((p) => p.options.length == 2),
        hasLength(1),
        reason: '${entry.key} concept OX',
      );
      final examples = parsed
          .where((p) => p.badge.startsWith('유형별 예제 · '))
          .toList();
      expect(examples.length, equals(entry.value.length), reason: entry.key);
      expect(
        examples.map((p) => p.badge.substring('유형별 예제 · '.length)).toList(),
        equals(entry.value),
        reason: entry.key,
      );

      final conceptIndex = pages.indexWhere((raw) {
        final page = TheoryMcPage.tryParse(raw);
        return page?.badge.startsWith('개념이해') ?? false;
      });
      final exampleHeaderIndex = pages.indexWhere(
        (raw) => raw.contains('【유형별 예제】'),
      );
      expect(conceptIndex, greaterThanOrEqualTo(0), reason: entry.key);
      expect(exampleHeaderIndex, greaterThan(conceptIndex), reason: entry.key);
      expect(
        pages.join('\n'),
        isNot(matches(RegExp(r'습니다|(?<!아)니다|세요'))),
        reason: '${entry.key} informal tone',
      );

      for (final page in [...parsed]) {
        expect(
          page.options.length == 2 || page.options.length == 4,
          isTrue,
          reason: '${entry.key} choice count',
        );
        expect(page.options.toSet().length, page.options.length,
            reason: '${entry.key} duplicate options');
        expect(
          page.correctIndex,
          inInclusiveRange(0, page.options.length - 1),
          reason: entry.key,
        );
        expect(page.explanation, isNotEmpty, reason: entry.key);
      }
    }
  });

  test('유형별 예제의 계산 정답을 직접 검산한다', () {
    final expected = <String, String>{
      'M-EQ-01': '5|13',
      'M-EQ-02': '5|4',
      'M-EQ-03': '3',
      'M-EQ-04': '7',
      'M-EQ-05': '9|6|8|20|12',
      'M-EQ-06': '8',
      'M-EQ-07': '4|2|0',
      'M-EQ-08': '(3, 2)',
      'M-EQ-09': '(3, 2)|(3, 1)|(4, 2)',
      'M-EQ-10': '(4, 2)|(6, 6)',
      'M-EQ-11': '3|1|−2|2',
      'M-EQ-12': '13|참|x=3',
      'M-EQ-13': '5|4|4|4|12|11|5개|5시간|200g|4일|10살',
      'M-EQ-14': '모든 수|해 없음',
      'M-EQ-15': '6|5|6|10',
      'M-EQ-16': '(3, 2)|(2, 3)|(2, 3)',
      'M-EQ-17': '(2, 3)|(5, 2)|(5, 4)',
      'M-EQ-18': 'x=−2 또는 x=8|x=4|해 없음|x=−1 또는 x=5|x=3',
      'M-INEQ-01': 'x는 3보다 커|x는 −2 이하야',
      'M-INEQ-02': 'x>2|x≤−1',
      'M-INEQ-03': 'x>4',
      'M-INEQ-04': 'x<4',
      'M-INEQ-05': 'x>−3',
      'M-INEQ-06': 'x≥5',
      'M-INEQ-07': 'x≤−2',
      'M-INEQ-08': 'x≥4',
      'M-INEQ-09': 'x>3',
      'M-INEQ-10': 'x<5',
      'M-INEQ-11': 'x≥6',
      'M-INEQ-12': '4 닫힌 동그라미, 오른쪽|−3 열린 동그라미, 왼쪽',
      'M-INEQ-13': 'x≤5|x>−2',
      'M-INEQ-14': '3개',
      'M-INEQ-15': '4|−1',
      'M-INEQ-16': '5개',
      'M-INEQ-17': '4개',
      'M-INEQ-18': '−1<x<5|−1≤x≤5|x<−1 또는 x>5|x≤−1 또는 x≥5',
      'M-INEQ-19': 'x>−1 그리고 x<4|1<x≤4|x≤2 또는 x≥4|3<x≤5',
    };

    for (final entry in expected.entries) {
      final answers = entry.value.split('|');
      final examples = MiddleEquationTheoryPages.pagesFor(entry.key)
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>()
          .where((p) => p.badge.startsWith('유형별 예제 · '))
          .toList();
      expect(examples.length, answers.length, reason: entry.key);
      for (var i = 0; i < examples.length; i++) {
        expect(examples[i].options[examples[i].correctIndex], answers[i],
            reason: '${entry.key} example ${i + 1}');
      }
    }
  });

  test('개념·유형별 4지선다 정답 위치가 한 자리에 몰리지 않는다', () {
    final counts = [0, 0, 0, 0];
    for (final levelId in MiddleEquationTheoryPages.exampleTypes.keys) {
      final pages = MiddleEquationTheoryPages.pagesFor(levelId)
          .map(TheoryMcPage.tryParse)
          .whereType<TheoryMcPage>();
      for (final page in pages) {
        if (page.options.length == 4) counts[page.correctIndex]++;
      }
    }
    final spread = counts.reduce((a, b) => a > b ? a : b) -
        counts.reduce((a, b) => a < b ? a : b);
    expect(counts.every((count) => count > 0), isTrue, reason: '$counts');
    expect(spread, lessThanOrEqualTo(12), reason: '$counts');
  });
}
