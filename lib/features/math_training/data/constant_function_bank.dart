import 'dart:math';

import 'package:morpheusmath/features/math_training/data/constant_function_generators.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/constant_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수5(H-FN-26) 상수함수 연습 문항. 고정 문항(개정 Word 기반)과 파라미터 생성기를 섞는다.
/// 문제와 보기는 문어체(~다.)로 쓰고, 해설은 반말을 그대로 둔다.
abstract final class ConstantFunctionBank {
  static final PracticeBank _bank = PracticeBank(
    typeIds: [for (final t in ConstantFunctionPractice.types) t.id],
    parseTypeIds: ConstantFunctionPractice.parseTypeIds,
    fixed: _items,
    generate: (typeId, count, random) => ConstantGenerators.generate(
      typeId: typeId,
      count: count,
      random: random,
    ),
    tail: '※ 상수함수는 정의역의 모든 원소가 같은 값 하나로 간다는 점을 떠올려.',
  );

  static List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) => _bank.round(count: count, typeId: typeId, random: random);

  static List<MathProblem> fixedPoolForAudit() => _bank.fixedPoolForAudit();

  static Map<String, int> modeCountsForAudit(String typeId, Random random) =>
      _bank.modeCountsForAudit(typeId, random);
}

PracticeItem _f(
  String typeId,
  String stem,
  String correct,
  List<String> wrong,
  String left,
  String right,
) => PracticeItem.of(
  typeId: typeId,
  stem: stem,
  correct: correct,
  wrong: wrong,
  left: left,
  right: right,
);

final _items = <PracticeItem>[
  // ── 상수함수 판정과 계수 결정 ───────────────────────────
  _f(
    'const_judge_coeff',
    'f(x)=(a+2)x+5 (정의역은 실수 전체)가 상수함수일 때, a의 값은?',
    '−2',
    ['2', '0', '5', '−5'],
    'x의 계수 a+2=0',
    '상수함수이면 x의 계수가 0이어야 해. a+2=0에서 a=−2이고 이때 f(x)=5야.',
  ),
  _f(
    'const_judge_coeff',
    'f(x)=(a−2)x²+(a+b)x+6 (정의역은 실수 전체)이 상수함수일 때, a−b의 값은?',
    '4',
    ['0', '2', '−4', '6'],
    'x²의 계수=0, x의 계수=0',
    'x²의 계수와 x의 계수가 모두 0이야. a−2=0에서 a=2이고 a+b=0에서 b=−2야. 그러니까 a−b=4야.',
  ),
  _f(
    'const_judge_coeff',
    'f(x)=(ax+b)/(x−2) (x≠2)가 상수함수이고 f(0)=−3일 때, ab의 값은?',
    '−18',
    ['18', '−9', '9', '−6'],
    'f(0)=b/(−2)=−3',
    'f(0)=b/(−2)=−3에서 b=6이야. 분자 ax+6이 x−2의 상수배이면 −2a=6이라서 a=−3이야. 그러니까 ab=−18이야.',
  ),
  _f(
    'const_judge_coeff',
    '〈보기〉에서 상수함수인 것만을 있는 대로 고른 것은? (단, 정의역은 각 식이 정의되는 실수 전체이다.)\n〈보기〉\nㄱ. f(x)=(3x+6)/(x+2) (x≠−2)\nㄴ. f(x)=(x²−1)/(x−1) (x≠1)\nㄷ. f(x)=x²−(x−1)²−2x',
    'ㄱ, ㄷ',
    ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'],
    '식을 정리해 x가 남는지 본다',
    'ㄱ은 3(x+2)/(x+2)=3이야. ㄴ은 x+1이라 변해. ㄷ은 x²−x²+2x−1−2x=−1이야. 그러니까 ㄱ, ㄷ이야.',
  ),
  _f(
    'const_judge_coeff',
    'f(x)=0 (정의역은 실수 전체)에 대한 설명으로 옳은 것은?',
    '상수함수이다',
    ['일차함수이다', '함수가 아니다', '일대일함수이다', '치역이 실수 전체이다'],
    '모든 x에서 값이 0',
    '모든 x에서 값이 0으로 일정해서 상수함수야. 치역은 {0}이야.',
  ),
  _f(
    'const_judge_coeff',
    '다음 중 상수함수인 것은? (단, 정의역은 실수 전체이다.)',
    'f(x)=−5',
    ['f(x)=x', 'f(x)=2x', 'f(x)=x²', 'f(x)=|x|'],
    'x에 관계없이 값이 같은 것',
    'x가 변해도 값이 변하지 않는 것은 f(x)=−5뿐이야.',
  ),
  // ── 상수함수의 개수 ─────────────────────────────────────
  _f(
    'const_count',
    'X={1,2,3}에서 Y={1,2,3,4,5}로의 상수함수는 모두 몇 개인가?',
    '5',
    ['3', '8', '15', '125'],
    '값 하나를 고르는 방법',
    '상수함수는 Y의 원소 하나를 고르면 정해져. n(Y)=5라서 5개야. 15는 곱한 값이야.',
  ),
  _f(
    'const_count',
    'X={a,b,c}에서 Y={1,2,3,4,5,6}로의 함수 중 치역의 원소의 개수가 1인 것은 모두 몇 개인가?',
    '6',
    ['3', '9', '18', '216'],
    '치역의 원소가 1개이면 상수함수',
    '치역의 원소가 1개이면 모든 원소가 같은 값으로 가니까 상수함수야. Y의 원소가 6개라서 6개야.',
  ),
  _f(
    'const_count',
    'X={1,2,3}에서 Y={1,2,3,4}로의 함수 f 중 f(1)=f(2)이고 상수함수가 아닌 것은 모두 몇 개인가?',
    '12',
    ['4', '16', '8', '64'],
    'f(1)=f(2)인 함수 − 상수함수',
    'f(1)=f(2)인 함수는 4×4=16개야. 이 중 상수함수가 4개라서 16−4=12개야.',
  ),
  _f(
    'const_count',
    'X={1,2,3}에서 Y={−3,−2,−1,0,1,2,3,4}로의 상수함수 f 중 f(1)²−3f(2)−4≤0을 만족하는 것은 모두 몇 개인가?',
    '6',
    ['4', '5', '7', '8'],
    '상수 c가 조건을 만족하는 개수',
    '상수함수라서 f(1)=f(2)=c야. c²−3c−4≤0에서 (c−4)(c+1)≤0이라 −1≤c≤4야. Y의 원소 중 −1, 0, 1, 2, 3, 4가 해당해서 6개야.',
  ),
  // ── 상수함수와 합성 ─────────────────────────────────────
  _f(
    'const_compose',
    'f(x)=2, g(x)=x²+a에 대하여 f∘g=g∘f일 때, 상수 a의 값은?',
    '−2',
    ['2', '0', '−4', '6'],
    'f∘g=2, g∘f=g(2)',
    '(f∘g)(x)=2이고 (g∘f)(x)=g(2)=4+a야. 같으니까 4+a=2에서 a=−2야.',
  ),
  _f(
    'const_compose',
    '두 함수 f, g에 대하여 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\n〈보기〉\nㄱ. f가 상수함수이면 g∘f는 상수함수이다.\nㄴ. g가 상수함수이면 g∘f는 상수함수이다.\nㄷ. g∘f가 상수함수이면 f는 상수함수이다.',
    'ㄱ, ㄴ',
    ['ㄱ', 'ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
    '상수함수가 합성에 들어 있는 위치',
    'f(x)=c이면 (g∘f)(x)=g(c)로 상수야. g(x)=c이면 g(f(x))=c로 상수야. 하지만 g∘f가 상수여도 f가 상수라는 보장은 없어.',
  ),
  _f(
    'const_compose',
    'f는 상수함수이고 f(1)=3이다. 함수 g(x)=x²+ax+b에 대하여 g(0)=−3이고 f∘g=g∘f일 때, g(4)의 값은?',
    '9',
    ['5', '7', '11', '13'],
    'f(x)=3이므로 g(3)=3',
    'f(x)=3이라서 f∘g=3이고 g∘f=g(3)이야. g(3)=3이야. b=−3이고 9+3a−3=3에서 a=−1이야. 그러니까 g(4)=16−4−3=9야.',
  ),
  _f(
    'const_compose',
    'f∘g가 상수함수일 때, 옳은 것은?',
    'f와 g가 모두 상수함수일 필요는 없다',
    [
      'f와 g는 모두 상수함수이다',
      'g는 반드시 상수함수이다',
      'f는 반드시 상수함수이다',
      'g∘f도 항상 상수함수이다',
    ],
    '반례를 찾는다',
    'f가 상수함수이기만 해도 f∘g는 상수함수야. 그래서 g가 상수함수가 아니어도 돼. g∘f는 f가 상수일 때만 보장돼.',
  ),
  // ── 상수함수와 일대일 관계 ──────────────────────────────
  _f(
    'const_vs_oto',
    '정의역이 {1,2,3}인 상수함수 f에 대한 설명으로 옳은 것은?',
    '일대일함수가 아니다',
    [
      '항상 일대일함수이다',
      '치역이 한 점이므로 일대일함수이다',
      '공역이 한 점일 때만 일대일함수이다',
      '일대일대응이다',
    ],
    '서로 다른 x의 함숫값',
    '서로 다른 원소 1, 2가 같은 값으로 가. 그래서 일대일함수가 아니야.',
  ),
  _f(
    'const_vs_oto',
    '정의역의 원소가 1개뿐인 함수 f에 대한 설명으로 옳은 것은?',
    '상수함수이면서 일대일함수이다',
    [
      '일대일함수가 아니다',
      '상수함수가 아니다',
      '치역의 원소가 둘이다',
      '항상 일대일대응이다',
    ],
    '정의역의 원소가 1개',
    '원소가 하나뿐이면 모든 x(하나)가 같은 값이라 상수함수야. 서로 다른 두 원소를 고를 수 없어서 일대일함수야. 공역이 크면 일대일대응은 아니야.',
  ),
  _f(
    'const_vs_oto',
    '상수함수 f:X→Y가 일대일함수일 때, n(X)의 값은?',
    '1',
    ['0', '2', '3', '4'],
    '상수함수이면서 일대일',
    '정의역의 원소가 둘 이상이면 상수함수는 일대일이 아니야. 그래서 n(X)=1이야.',
  ),
  _f(
    'const_vs_oto',
    'X={1,2,3}에서 Y={a,b,c}로의 대응 중 상수함수인 것은?',
    '1→a, 2→a, 3→a',
    [
      '1→a, 2→b, 3→c',
      '1→a, 2→a, 3→b',
      '1→b, 2→c, 3→a',
      '1→c, 2→b, 3→a',
    ],
    '모든 원소가 같은 값',
    '1, 2, 3이 모두 a로 가는 대응이 상수함수야.',
  ),
  // ── 모든 x에서 함숫값이 같게 하는 계수 ───────────────────
  _f(
    'const_coeff_all',
    'f(x)=ax²+bx+3이 모든 실수 x에서 f(x)=3일 때, a+b의 값은?',
    '0',
    ['3', '1', '−1', '2'],
    'x², x의 계수가 모두 0',
    '모든 x에서 f(x)=3이면 x에 관한 항이 사라져야 해. a=0, b=0이라서 a+b=0이야.',
  ),
  _f(
    'const_coeff_all',
    'f(x)=(a−3)x²+(b+2)x+4가 상수함수일 때, a+b의 값은?',
    '1',
    ['−1', '3', '5', '−5'],
    'x², x의 계수가 모두 0',
    'a−3=0에서 a=3이고 b+2=0에서 b=−2야. 그러니까 a+b=1이야.',
  ),
  _f(
    'const_coeff_all',
    'f(x)=ax²+bx+c가 상수함수일 때, 옳은 것은?',
    'a=0이고 b=0이다',
    ['a=0이다', 'b=0이다', 'a+b=0이다', 'c=0이다'],
    'x에 관한 항의 계수',
    'x에 관한 항이 하나라도 남으면 x에 따라 값이 변해. a와 b가 모두 0이야.',
  ),
  _f(
    'const_coeff_all',
    'f(x)=(a+1)x²+(b−4)x+2가 모든 실수 x에서 f(x)=2일 때, ab의 값은?',
    '−4',
    ['4', '3', '−3', '5'],
    'x², x의 계수가 모두 0',
    'a+1=0에서 a=−1이고 b−4=0에서 b=4야. 그러니까 ab=−4야.',
  ),
  // ── 합성 결과가 상수인 값 구하기 ────────────────────────
  _f(
    'const_compose_value',
    'f(x)=2, g(x)=x+1일 때, (f∘g)(5)의 값은?',
    '2',
    ['1', '5', '6', '7'],
    '바깥 함수 f가 상수함수',
    '(f∘g)(5)=f(g(5))=f(6)이야. f는 어떤 값이 들어와도 2야.',
  ),
  _f(
    'const_compose_value',
    'f(x)=4, g(x)=2x+1일 때, (g∘f)(5)의 값은?',
    '9',
    ['4', '11', '13', '21'],
    '안쪽 함수 f가 먼저 4를 만든다',
    '(g∘f)(5)=g(f(5))=g(4)=2×4+1=9야. (f∘g)(5)였다면 4야.',
  ),
  _f(
    'const_compose_value',
    'f(x)=2, g(x)=x²−3x+1일 때, (g∘f)(5)+(f∘g)(5)의 값은?',
    '1',
    ['−1', '2', '3', '11'],
    '(g∘f)(5)=g(2), (f∘g)(5)=2',
    '(g∘f)(5)=g(2)=4−6+1=−1이고 (f∘g)(5)=2야. 그러니까 합은 1이야.',
  ),
  _f(
    'const_compose_value',
    'f(x)=−3, g(x)=x²+1일 때, (f∘g)(2)−(g∘f)(2)의 값은?',
    '−13',
    ['7', '13', '−7', '−10'],
    '(f∘g)(2)=−3, (g∘f)(2)=g(−3)',
    '(f∘g)(2)=−3이고 (g∘f)(2)=g(−3)=10이야. 그러니까 −3−10=−13이야.',
  ),
];