import 'dart:math';

import 'package:morpheusmath/features/math_training/data/composite_function_generators.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/composite_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수7(H-FN-28) 합성함수 연습 문항. 고정 문항(개정 Word 기반)과 파라미터 생성기를 섞는다.
/// 문제와 보기는 문어체(~다.)로 쓰고, 해설은 반말을 그대로 둔다.
abstract final class CompositeFunctionBank {
  static final PracticeBank _bank = PracticeBank(
    typeIds: [for (final t in CompositeFunctionPractice.types) t.id],
    parseTypeIds: CompositeFunctionPractice.parseTypeIds,
    fixed: _items,
    generate: (typeId, count, random) => CompositeGenerators.generate(
      typeId: typeId,
      count: count,
      random: random,
    ),
    tail: '※ 합성함수는 안쪽 함수부터 차례로 계산한다는 점을 떠올려.',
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
    'comp_value',
    'f(x)=2x−1, g(x)=x²+3일 때, (g∘f)(2)의 값은?',
    '12',
    ['7', '10', '13', '15'],
    '안쪽 f부터 계산',
    'f(2)=3이야. (g∘f)(2)=g(3)=9+3=12야. (f∘g)(2)=f(7)=13은 순서를 바꾼 값이야.',
  ),
  _f(
    'comp_value',
    'X={1,2,3}에서 X로의 함수 f, g가 f(1)=3, f(2)=1, f(3)=1, g(1)=2, g(2)=2, g(3)=3이다. (g∘f)(1)+(f∘g)(3)+(f∘f)(2)의 값은?',
    '7',
    ['5', '6', '8', '9'],
    '세 항을 따로 구해서 더함',
    '(g∘f)(1)=g(f(1))=g(3)=3이야. (f∘g)(3)=f(g(3))=f(3)=1이야. (f∘f)(2)=f(f(2))=f(1)=3이야. 합은 3+1+3=7이야.',
  ),
  _f(
    'comp_value',
    'f(x)=x−2, g(x)=3x, h(x)=x²−5일 때, (h∘g∘f)(4)의 값은?',
    '31',
    ['4', '13', '27', '139'],
    'f, g, h 순서로 안쪽부터 계산',
    '안쪽부터 구해. f(4)=2, g(2)=6, h(6)=36−5=31이야. g(4)=12, h(12)처럼 순서를 건너뛰면 틀려.',
  ),
  _f(
    'comp_value',
    'f(x)=ax+1 (a>0), g(x)=x²−2에 대하여 (g∘f)(1)=7일 때, (f∘g)(3)의 값은?',
    '15',
    ['7', '9', '13', '17'],
    '(g∘f)(1)로 a를 먼저 구함',
    '(g∘f)(1)=g(a+1)=(a+1)²−2=7이므로 (a+1)²=9이고 a+1=±3이야. a>0이므로 a=2야. f(x)=2x+1이고 g(3)=9−2=7이라서 (f∘g)(3)=f(7)=15야.',
  ),
  _f(
    'comp_expr',
    'f(x)=3x+1, g(x)=x−4일 때, (g∘f)(x)는?',
    '3x−3',
    ['3x−11', '3x+5', '3x−4', 'x−3'],
    'g의 x 자리에 f(x)를 넣음',
    'g(x)=x−4의 x 자리에 3x+1을 넣어. (g∘f)(x)=(3x+1)−4=3x−3이야. 3x−11은 f(g(x))=3(x−4)+1이라서 순서를 바꾼 결과야.',
  ),
  _f(
    'comp_expr',
    'f(x)=2x+1이고 (f∘g)(x)=6x−5일 때, g(2)의 값은?',
    '3',
    ['1', '5', '7', '9'],
    'f(g(x))에서 g(x)를 한 덩어리로 봄',
    '(f∘g)(x)=2g(x)+1=6x−5이므로 g(x)=3x−3이야. 그러니까 g(2)=3이야.',
  ),
  _f(
    'comp_expr',
    'f(x)=x+2이고 (g∘f)(x)=x²+4x+1일 때, g(5)의 값은?',
    '22',
    ['25', '20', '24', '26'],
    'f(x)=5가 되는 x를 찾음',
    'g(5)는 f(x)=5일 때 (g∘f)(x)의 값이야. x+2=5에서 x=3이야. 그러니까 g(5)=(g∘f)(3)=9+12+1=22야.',
  ),
  _f(
    'comp_expr',
    'f(x)=3x+1, g(x)=x²일 때, (g∘f)(x)는?',
    '(3x+1)²',
    ['3x²+1', '9x²+1', '3x+1', 'x²+3x+1'],
    'g의 x 자리에 f(x)를 괄호째 넣음',
    'g(x)=x²의 x 자리에 3x+1을 넣으면 (3x+1)²야. 3x²+1은 (f∘g)(x)이고 9x²+1은 가운데 항을 빠뜨린 결과야.',
  ),
  _f(
    'comp_domain_count',
    'f(x)=x+1 (정의역 {1,2,3}), g(x)=x² (정의역 {2,3,4})일 때, g∘f의 치역의 모든 원소의 합은?',
    '29',
    ['9', '14', '20', '30'],
    'f의 값이 g의 정의역 안에 있는지 확인',
    'f의 값은 2, 3, 4이고 모두 g의 정의역에 있어. g∘f의 값은 g(2)=4, g(3)=9, g(4)=16이야. 합은 29야.',
  ),
  _f(
    'comp_domain_count',
    'f(x)=x+a (정의역 {1,2,3})와 g (정의역 {x|2≤x≤6})에 대하여 g∘f가 정의되도록 하는 정수 a의 개수는?',
    '3',
    ['2', '4', '5', '6'],
    'f의 치역이 g의 정의역에 포함되어야 함',
    'f의 값 1+a, 2+a, 3+a가 모두 2 이상 6 이하여야 해. 1+a≥2에서 a≥1이고 3+a≤6에서 a≤3이야. 정수 a는 1, 2, 3으로 3개야.',
  ),
  _f(
    'comp_domain_count',
    'f(x)=x+3 (x≤0), f(x)=2x (x>0)일 때, (f∘f)(−4)+(f∘f)(1)의 값은?',
    '6',
    ['2', '4', '8', '10'],
    '안쪽 값이 어느 범위인지 보고 식을 고름',
    'f(−4)=−1이고 −1은 0 이하라서 f(−1)=2야. 그러니까 (f∘f)(−4)=2야. f(1)=2이고 2는 0보다 커서 f(2)=4야. 그러니까 (f∘f)(1)=4야. 합은 6이야.',
  ),
  _f(
    'comp_domain_count',
    'X={1,2,3}에서 X로의 함수 f 중 f(1)≠1이고 (f∘f)(1)=1인 것은 모두 몇 개인가?',
    '6',
    ['3', '4', '9', '12'],
    'f(1)의 값에 따라 나누어 셈',
    'f(1)=2이면 f(2)=1이어야 해. f(3)은 3가지라서 3개야. f(1)=3이면 f(3)=1이어야 해. f(2)는 3가지라서 3개야. 모두 3+3=6개야.',
  ),
  _f(
    'comp_order_compare',
    'f(x)=x+1, g(x)=2x일 때, (f∘g)(3)−(g∘f)(3)의 값은?',
    '−1',
    ['0', '1', '2', '3'],
    '두 순서를 각각 계산',
    'f(g(3))=f(6)=7이고 g(f(3))=g(4)=8이야. 차는 7−8=−1이야.',
  ),
  _f(
    'comp_order_compare',
    'f(x)=2x+1, g(x)=x²일 때, (g∘f)(1)−(f∘g)(1)의 값은?',
    '6',
    ['−6', '0', '3', '12'],
    '두 순서를 각각 계산',
    '(g∘f)(1)=g(3)=9야. (f∘g)(1)=f(1)=3이야. 그러니까 9−3=6이야. 순서를 바꿔 계산하면 부호가 반대로 나와.',
  ),
  _f(
    'comp_commute_const',
    'f(x)=x+a, g(x)=2x−1일 때, 모든 실수 x에 대하여 (f∘g)(x)=(g∘f)(x)가 되도록 하는 a의 값은?',
    '0',
    ['−1', '1', '2', '−2'],
    '두 합성식의 상수항을 비교',
    '(f∘g)(x)=2x−1+a이고 (g∘f)(x)=2(x+a)−1=2x+2a−1이야. 같으려면 a=2a이므로 a=0이야.',
  ),
  _f(
    'comp_commute_const',
    'f(x)=3x−2, g(x)=ax+b에 대하여 g(2)=5이고 f∘g=g∘f일 때, ab의 값은?',
    '−12',
    ['−4', '−3', '3', '12'],
    '상수항 조건과 g(2)=5를 연립',
    '(f∘g)(x)=3ax+3b−2이고 (g∘f)(x)=3ax−2a+b야. 상수항이 같으니까 3b−2=−2a+b에서 b=1−a야. g(2)=2a+b=5에 넣으면 a=4, b=−3이야. 그러니까 ab=−12야.',
  ),
  _f(
    'comp_table',
    'f(1)=2, f(2)=4, g(2)=5, g(4)=1일 때, (g∘f)(1)의 값은?',
    '5',
    ['1', '2', '3', '4'],
    '안쪽 함숫값을 먼저 읽음',
    'f(1)=2이고 g(2)=5야. 그러니까 (g∘f)(1)=5야.',
  ),
  _f(
    'comp_table',
    'f(1)=3, f(2)=1, f(3)=4, f(4)=2일 때, (f∘f)(1)+(f∘f)(2)의 값은?',
    '7',
    ['4', '5', '6', '8'],
    'f를 두 번 읽음',
    '(f∘f)(1)=f(f(1))=f(3)=4야. (f∘f)(2)=f(f(2))=f(1)=3이야. 합은 7이야. f(1)+f(2)=4는 합성하지 않은 값이야.',
  ),
  _f(
    'comp_repeat_basic',
    'f(x)=x+2일 때, (f∘f∘f)(1)의 값은?',
    '7',
    ['3', '4', '5', '6'],
    'f를 세 번 차례로 적용',
    '1→3→5→7로 가니까 (f∘f∘f)(1)=7이야.',
  ),
  _f(
    'comp_repeat_basic',
    'f(x)=2x+1일 때, (f∘f)(x)는?',
    '4x+3',
    ['4x+1', '2x+3', '4x+2', '2x+2'],
    'f(f(x))의 x 자리에 f(x)를 넣음',
    '(f∘f)(x)=f(2x+1)=2(2x+1)+1=4x+3이야.',
  ),
];