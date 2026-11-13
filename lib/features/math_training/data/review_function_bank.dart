import 'dart:math';

import 'package:morpheusmath/features/math_training/data/review_function_generators.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/review_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// H-FN-30 함수 일반 종합 연습 문항. 고정 문항(개정 Word 기반)과 파라미터 생성기를 섞는다.
/// 문제와 보기는 문어체(~다.)로 쓰고, 해설은 반말을 그대로 둔다.
abstract final class ReviewFunctionBank {
  static final PracticeBank _bank = PracticeBank(
    typeIds: [for (final t in ReviewFunctionPractice.types) t.id],
    parseTypeIds: ReviewFunctionPractice.parseTypeIds,
    fixed: _items,
    generate: (typeId, count, random) => ReviewGenerators.generate(
      typeId: typeId,
      count: count,
      random: random,
    ),
    tail: '※ 판정은 함수인지, 일대일인지, 치역과 공역이 같은지 순서로 살펴본다는 점을 떠올려.',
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
  _f(
    'rev_judge_view',
    '다음 설명 중 옳지 않은 것만을 있는 대로 고른 것은?\n'
        'ㄱ. 일대일대응은 일대일함수이다.\n'
        'ㄴ. 일대일함수는 일대일대응이다.\n'
        'ㄷ. 항등함수는 일대일대응이다.',
    'ㄴ',
    ['ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'],
    '일대일대응은 일대일함수이면서 치역과 공역이 같음',
    '일대일대응은 일대일함수이면서 치역과 공역이 같은 함수라서 ㄱ은 옳아. 일대일함수는 치역이 공역보다 작을 수 있어서 일대일대응이 아닐 수 있어. 그러니까 ㄴ은 옳지 않아. 항등함수는 f(x)=x라서 일대일대응이야. ㄷ도 옳아.',
  ),
  _f(
    'rev_judge_view',
    '정의역과 공역이 모두 실수 전체일 때, 다음 함수 중 일대일대응인 것만을 있는 대로 고른 것은?\n'
        'ㄱ. f(x)=−x+2\n'
        'ㄴ. g(x)=x²\n'
        'ㄷ. h(x)=x',
    'ㄱ, ㄷ',
    ['ㄱ', 'ㄷ', 'ㄴ', 'ㄱ, ㄴ'],
    '일차함수는 기울기가 0이 아니면 일대일대응',
    'f는 기울기가 0이 아닌 일차함수라서 일대일대응이야. g는 g(1)=g(−1)이라서 일대일함수가 아니야. h는 항등함수라서 일대일대응이야. 그러니까 ㄱ, ㄷ이야.',
  ),
  _f(
    'rev_judge_view',
    '정의역과 공역이 모두 실수 전체인 함수 중 일대일대응인 것은?',
    'y=−2x+4',
    ['y=x²+1', 'y=−x²', 'y=7', 'y=x²−2x'],
    '판정 순서: 함수, 일대일, 치역=공역',
    'y=−2x+4는 기울기가 0이 아니라서 일대일대응이야. y=x²+1은 f(1)=f(−1)이고, y=−x²도 같은 값을 두 번 가져서 일대일이 아니야. y=7은 상수함수고, y=x²−2x는 f(0)=f(2)야.',
  ),
  _f(
    'rev_judge_view',
    'X={1, 2, 3}에서 Y={1, 2, 3, 4}로의 일대일함수의 개수는?',
    '24',
    ['6', '12', '64', '81'],
    '서로 다른 값을 차례로 고름',
    'f(1)은 4가지, f(2)는 겹치지 않게 3가지, f(3)은 2가지야. 4×3×2=24개야.',
  ),
  _f(
    'rev_judge_view',
    'X={1, 2, 3}에서 Y={1, 2, 3, 4}로의 일대일함수 f 중 f(1)=2인 것의 개수는?',
    '6',
    ['4', '8', '12', '24'],
    'f(1)을 정하고 나머지를 차례로 고름',
    'f(1)=2로 정해졌어. f(2)는 남은 3개 중 하나이고 f(3)은 그중 2개 중 하나야. 3×2=6개야.',
  ),
  _f(
    'rev_comp_inv',
    'f(x)=x+2, g(x)=3x일 때, (f∘g)(1)의 값은?',
    '5',
    ['3', '4', '6', '9'],
    '안쪽 g부터 계산',
    '(f∘g)(1)=f(g(1))이야. g(1)=3이고 f(3)=5라서 5야. 9는 순서를 바꾼 (g∘f)(1)의 값이야.',
  ),
  _f(
    'rev_comp_inv',
    'f(x)=2x+1, g(x)=x−3일 때, (g∘f)(2)의 값은?',
    '2',
    ['−1', '0', '4', '6'],
    '안쪽 f부터 계산',
    'f(2)=5이고 g(5)=2야. 그러니까 (g∘f)(2)=2야.',
  ),
  _f(
    'rev_comp_inv',
    'f(x)=2x+a에 대하여 (f∘f)(1)=13일 때, 상수 a의 값은?',
    '3',
    ['2', '4', '5', '9'],
    '(f∘f)(1)=f(f(1))을 a로 나타냄',
    'f(1)=2+a이고 f(2+a)=2(2+a)+a=4+3a야. 4+3a=13에서 a=3이야.',
  ),
  _f(
    'rev_comp_inv',
    'f(x)=2x+1, g(x)=ax+b에 대하여 f∘g=g∘f이고 g(1)=5일 때, g(2)의 값은?',
    '8',
    ['5', '6', '7', '9'],
    '두 합성함수의 식을 비교',
    '(f∘g)(x)=2ax+2b+1이고 (g∘f)(x)=2ax+a+b야. 두 식이 같으니까 2b+1=a+b에서 a=b+1이야. g(1)=a+b=5라서 b=2, a=3이야. g(2)=3×2+2=8이야.',
  ),
  _f(
    'rev_cond_count',
    '일차함수 f(x)=ax+b에 대하여 f(1)=3, f(2)=5일 때, f(3)의 값은?',
    '7',
    ['6', '8', '9', '11'],
    '두 조건으로 a, b를 구함',
    'a+b=3, 2a+b=5를 연립하면 a=2, b=1이야. f(x)=2x+1이라서 f(3)=7이야.',
  ),
  _f(
    'rev_cond_count',
    '정의역이 {x|1≤x≤3}이고 공역이 {y|2≤y≤8}인 일차함수 f(x)=ax+b (a<0)가 일대일대응일 때, a+b의 값은?',
    '8',
    ['−1', '3', '5', '14'],
    '감소하면 양 끝 값이 반대로 짝지어짐',
    'a<0이라서 f는 감소해. f(1)=8이고 f(3)=2야. a+b=8, 3a+b=2를 연립하면 a=−3, b=11이야. 그러니까 a+b=8이야.',
  ),
  _f(
    'rev_cond_count',
    'X={0, 1, 2}에서 Y={0, 1, 2, 3}으로의 함수 f 중 f(0)<f(1)<f(2)인 것의 개수는?',
    '4',
    ['3', '6', '12', '24'],
    '값이 크기 순서로 놓이는 경우를 셈',
    '세 값이 서로 다르고 크기 순서가 정해져 있어. Y에서 서로 다른 3개를 고르면 작은 것부터 f(0), f(1), f(2)로 정해져. 4개 중 3개를 고르는 경우라서 4개야.',
  ),
  _f(
    'rev_cond_count',
    'X={1, 2, 3, 4}에서 X로의 일대일대응 f 중 f(1)<f(2)인 것의 개수는?',
    '12',
    ['6', '8', '16', '24'],
    '크기 비교는 절반씩',
    '일대일대응의 전체 개수는 4!=24야. f(1)<f(2)인 경우와 f(1)>f(2)인 경우의 개수가 같아. 그러니까 24÷2=12개야.',
  ),
  _f(
    'rev_cond_count',
    'X={1, 2, 3, 4}에서 X로의 일대일대응 f 중 f(1)=2이고 f(2)≠1인 것의 개수는?',
    '4',
    ['2', '6', '8', '12'],
    '조건에 맞게 값을 차례로 정함',
    'f(1)=2이면 나머지 f(2), f(3), f(4)는 {1, 3, 4}를 일대일로 대응해. 이 경우의 수는 3!=6이야. 이 중 f(2)=1인 경우는 f(3), f(4)가 {3, 4}를 대응하는 2가지야. 6−2=4개야.',
  ),
  _f(
    'rev_inv_of_comp',
    'f(x)=x−1, g(x)=3x일 때, (g∘f)⁻¹(6)의 값은?',
    '3',
    ['1', '2', '4', '5'],
    '(g∘f)(x)를 구한 뒤 역함수를 구함',
    '(g∘f)(x)=3(x−1)=3x−3이야. 역함수는 x와 y를 바꿔서 (x+3)/3이야. (6+3)/3=3이야.',
  ),
  _f(
    'rev_inv_of_comp',
    'f(x)=x+2, g(x)=2x−1일 때, (g∘f)⁻¹(7)의 값은?',
    '2',
    ['0', '1', '3', '5'],
    '(g∘f)⁻¹(7)은 (g∘f)(x)=7인 x',
    '(g∘f)(x)=g(x+2)=2x+3이야. (g∘f)⁻¹(7)은 2x+3=7인 x라서 2야.',
  ),
  _f(
    'rev_unknown',
    'f가 역함수를 갖고 f(2)=5일 때, f⁻¹(5)의 값은?',
    '2',
    ['0', '5', '7', '10'],
    'f(a)=b이면 f⁻¹(b)=a',
    'f(2)=5이면 역함수의 정의에 따라 f⁻¹(5)=2야.',
  ),
  _f(
    'rev_unknown',
    '일차함수 f(x)=ax+b (a>0)에 대하여 f⁻¹(5)=1이고 (f∘f)(0)=9일 때, f(4)의 값은?',
    '11',
    ['9', '10', '12', '13'],
    'f⁻¹(5)=1은 f(1)=5',
    'f⁻¹(5)=1이면 f(1)=5라서 a+b=5야. (f∘f)(0)=f(b)=ab+b=9야. b=5−a를 넣으면 (5−a)(a+1)=9에서 a²−4a+4=0이라 a=2야. b=3이고 f(x)=2x+3이라서 f(4)=11이야.',
  ),
  _f(
    'rev_unknown',
    '일차함수 f(x)=ax+b (a>0)에 대하여 f⁻¹(9)=2이고 (f∘f)(0)=5일 때, f(3)의 값은?',
    '13',
    ['9', '11', '12', '14'],
    'f⁻¹(9)=2는 f(2)=9',
    'f⁻¹(9)=2이면 f(2)=9라서 2a+b=9야. (f∘f)(0)=f(b)=ab+b=5야. b=9−2a를 넣으면 (9−2a)(a+1)=5에서 2a²−7a−4=0이라 (2a+1)(a−4)=0이야. a>0이라서 a=4이고 b=1이야. f(3)=13이야.',
  ),
  _f(
    'rev_meet_yx',
    'f(x)=2x−1의 그래프와 직선 y=x의 교점의 x좌표는?',
    '1',
    ['0', '2', '−1', '3'],
    '교점에서는 f(x)=x',
    '교점은 f(x)=x인 점이야. 2x−1=x에서 x=1이야.',
  ),
  _f(
    'rev_meet_yx',
    'f(x)=x²−2x+2의 그래프와 직선 y=x가 서로 다른 두 점에서 만날 때, 두 교점의 x좌표의 합은?',
    '3',
    ['2', '−3', '−2', '6'],
    'f(x)=x의 두 근을 이용',
    'f(x)=x에서 x²−3x+2=0이야. 서로 다른 두 실근이 교점의 x좌표라서 근과 계수의 관계로 합은 3이야.',
  ),
  _f(
    'rev_meet_yx',
    'f(x)=x²+x+3의 그래프와 직선 y=x의 교점의 개수는?',
    '0',
    ['1', '2', '3', '4'],
    'f(x)=x의 실근의 개수를 판별식으로 구함',
    'f(x)=x에서 x²+3=0이야. x²=−3이라서 실근이 없어. 그래서 교점은 0개야.',
  ),
];