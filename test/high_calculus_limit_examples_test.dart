import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_limit_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 고등 극한 개념정리 끝의 【유형별 예제】 검사.
/// [generatorTypes] 는 high_calculus_problem_generator.dart 의 레벨별 분기
/// (index % N) 에서 나오는 연산 문제 유형 목록이다. 같은 내용을 내는 분기는 하나로 묶었다.
/// 생성기에 유형을 추가하면 여기에도 추가해야 하고, 그러면 예제가 없어서 실패한다.
const Map<String, List<String>> generatorTypes = {
    'H-LIM-01': [
      '이어진 점 대입',
      'x→±∞ (수평점근선)',
      'x→p± (수직점근선)',
    ],
    'H-LIM-02': [
      'x→±∞ (최고차 계수 비)',
      'x→p± (부호 판단)',
    ],
    'H-LIM-03': [
      '시작점 함숫값',
      '내부 점 함숫값',
      '시작점 우극한',
      '시작점 좌극한',
      '시작점 양측 극한',
      '내부 점 양측 극한',
    ],
    'H-LIM-04': [
      '연속함수 극한값',
      '함숫값',
      '좌·우극한 공통값',
    ],
    'H-LIM-05': [
      '좌극한 읽기',
      '우극한 읽기',
      '양측 극한 판단',
      '극한 + 함숫값',
      '좌극한 + 우극한',
      '두 점 극한의 합',
      '극한 존재 여부',
      '극한과 함숫값 설명',
    ],
    'H-LIM-06': [
      'f(g(x)) 연속점',
      'f(g(x)) 구멍',
      'f(g(x)) 점프',
      'g(f(x))',
      '합성 준비: 안쪽 극한',
      '합성 준비: 바깥 극한',
    ],
    'H-LIM-07': [
      '유리 g, x→±∞',
      '유리 g, 연속점',
      '유리 g, 수직점근선',
      '이차 g, 꼭짓점',
      '이차 g, 일반 점',
      '합성 준비: 꼭짓점 lim g',
      '무리 g, 시작점 우극한',
      '무리 g, 시작점 양측',
      '무리 g, 내부 점',
    ],
    'H-LIM-08': [
      '|x+c| 꼭짓점',
      '(|x−c|)/(x−c) 한쪽 극한',
      'f(|x−c|)',
      '|g(x)|',
      'g(|x|)',
      '연속점에서 |x+c|',
      '(|x−c|)/(x−c) 양측 극한',
      '(|x|)/x 설명',
    ],
    'H-LIM-09': [
      '무리식 √(ax²+…)/x',
      '미정계수 a+b',
      '같은 차수',
      '분모 차수가 큼',
      '분자 차수가 큼',
    ],
    'H-LIM-10': [
      'x²−a² 인수분해',
      '공통 일차인수 (부호 주의)',
      'x³−1 인수분해',
      '이차/이차 약분',
      '극한이 존재하는 a',
      '극한값이 주어진 a+b',
      '무리 미정계수 a+b',
      '(√(x+a)−b)/(x−c) 유리화',
      '(x−c)/(√(x+a)−b) 유리화',
      '(√(x+a)−b)/(x²−cx) 유리화',
      '(√(x+p)−√(q−x))/(x−c) 유리화',
    ],
    'H-LIM-11': [
      '√(x+p)−√(x+q)',
      '√(x²+ax+b)−x',
      'x→−∞, √(x²+…)+x',
      '√(n²x²+ax)−nx',
    ],
    'H-LIM-12': [
      '0·∞ 꼴 → 유한값',
      '겉보기만 0·∞ → 0',
      '0·∞ 꼴 → ±∞',
      '겉보기 형태 판단',
      '흔한 실수 판단',
    ],
    'H-LIM-13': [
      '양 끝 극한이 같음',
      '양 끝 극한이 다름',
      'x→∞ 상수 조임',
      '정리의 결론',
      '절댓값 조임',
      '다항식 조임',
      '정리를 쓸 수 있는 상황',
    ],
    'H-LIM-14': [
      '합의 극한',
      '차의 극한',
      '상수배의 극한',
      '곱의 극한',
      '몫의 극한',
      '사칙연산 옳은 설명',
      '분모 극한이 0인 몫',
      '반례: 각각 없어도 합은 존재',
      '공식을 바로 쓸 수 있는 것',
    ],
    'H-LIM-15': [
      'sin x / x',
      'tan x / x',
      'sin kx / x',
      'sin ax / sin bx',
      '(1−cos x)/x²',
      '단위 (라디안)',
      'x / sin x',
      '(1−cos x)/x',
      '(1−cos kx)/x²',
      'tan kx / x',
      '대입 실수 판단',
    ],
};

void main() {
  const prefix = '유형별 예제 · ';
  for (final entry in generatorTypes.entries) {
    final level = entry.key;
    final types = entry.value;
    test('$level 개념정리 끝에 유형별 예제가 유형마다 하나씩 있다', () {
      final pages = HighCalculusLimitTheoryPages.pagesFor(level);
      expect(HighCalculusLimitTheoryPages.exampleTypes[level], types,
          reason: '이론 파일 exampleTypes 와 생성기 유형 목록이 달라');

      final headerIdx = pages.indexWhere((p) => p.contains('【유형별 예제】'));
      expect(headerIdx, greaterThanOrEqualTo(0), reason: '【유형별 예제】 머리 페이지 없음');
      final tail = pages.sublist(headerIdx + 1);
      expect(tail.length, types.length, reason: '예제 페이지는 개념정리 맨 끝에 유형 수만큼');

      final badges = <String>[];
      for (final p in tail) {
        final mc = TheoryMcPage.tryParse(p);
        expect(mc, isNotNull, reason: '예제는 선택형 페이지여야 해');
        expect(mc!.badge.startsWith(prefix), isTrue, reason: mc.badge);
        expect(mc.correctIndex, inInclusiveRange(0, mc.options.length - 1));
        expect(mc.options.toSet().length, mc.options.length,
            reason: '보기 중복: ${mc.badge}');
        expect(mc.explanation.trim(), isNotEmpty);
        badges.add(mc.badge.substring(prefix.length).trim());
      }
      for (final t in types) {
        expect(badges.where((b) => b == t).length, 1, reason: '유형 예제 누락/중복: $t');
      }
    });
  }

  test('예제 유형 표가 H-LIM-01~15 를 모두 덮는다', () {
    expect(generatorTypes.keys.toList(),
        [for (var n = 1; n <= 15; n++) 'H-LIM-${n.toString().padLeft(2, '0')}']);
  });
}
