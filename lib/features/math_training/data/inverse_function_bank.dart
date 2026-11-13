import 'dart:math';

import 'package:morpheusmath/features/math_training/data/inverse_function_generators.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/inverse_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수8(H-FN-29) 역함수 연습 문항. 고정 문항(개정 Word 기반)과 파라미터 생성기를 섞는다.
/// 문제와 보기는 문어체(~다.)로 쓰고, 해설은 반말을 그대로 둔다.
abstract final class InverseFunctionBank {
  static final PracticeBank _bank = PracticeBank(
    typeIds: [for (final t in InverseFunctionPractice.types) t.id],
    parseTypeIds: InverseFunctionPractice.parseTypeIds,
    fixed: _items,
    generate: (typeId, count, random) => InverseGenerators.generate(
      typeId: typeId,
      count: count,
      random: random,
    ),
    tail: '※ 역함수는 f(a)=b이면 f⁻¹(b)=a라는 점을 떠올려.',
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
    'inv_value_expr',
    'f(x)=5x−3일 때, f⁻¹(12)의 값은?',
    '3',
    ['−3', '95', '12', '57'],
    'f⁻¹(c)는 f(x)=c인 x의 값',
    'f⁻¹(12)는 f(x)=12인 x의 값이야. 5x−3=12에서 x=3이야. 그러니까 f⁻¹(12)=3이야.',
  ),
  _f(
    'inv_value_expr',
    '일차함수 f(x)=ax+b (a>0)에 대하여 f⁻¹(5)=2, f⁻¹(−1)=0일 때, f(3)의 값은?',
    '8',
    ['5', '6', '7', '9'],
    'f⁻¹(c)=d를 f(d)=c로 바꿔 읽음',
    'f⁻¹(5)=2에서 f(2)=5이고 f⁻¹(−1)=0에서 f(0)=−1이야. f(0)=b=−1이고 2a−1=5에서 a=3이야. f(x)=3x−1이라서 f(3)=8이야.',
  ),
  _f(
    'inv_value_expr',
    'f(x)=ax+3에 대하여 f⁻¹(−5)=2일 때, f⁻¹(11)의 값은?',
    '−2',
    ['−8', '−1', '2', '5'],
    'f⁻¹(c)=d를 f(d)=c로 바꿔 a를 구함',
    'f⁻¹(−5)=2에서 f(2)=−5이니까 2a+3=−5에서 a=−4야. f(x)=−4x+3이고 f(x)=11에서 x=−2야. 그러니까 f⁻¹(11)=−2야.',
  ),
  _f(
    'inv_value_expr',
    '일차함수 f에 대하여 f(2)=5, f⁻¹(11)=4일 때, f(0)의 값은?',
    '−1',
    ['1', '3', '−3', '5'],
    'f⁻¹(11)=4는 f(4)=11',
    'f⁻¹(11)=4에서 f(4)=11이야. f(x)=ax+b라 하면 2a+b=5, 4a+b=11이야. a=3, b=−1이라서 f(0)=−1이야.',
  ),
  _f(
    'inv_compose',
    'f(x)=2x+1, g(x)=x−3일 때, (g∘f⁻¹)(5)의 값은?',
    '−1',
    ['−3', '0', '2', '8'],
    '안쪽의 f⁻¹부터 계산',
    'f⁻¹(5)는 f(x)=5인 x라서 2야. (g∘f⁻¹)(5)=g(2)=−1이야. g(5)처럼 순서를 건너뛰면 틀려.',
  ),
  _f(
    'inv_compose',
    'f(x)=2x+1, g(x)=3x−2일 때, (f⁻¹∘g)(7)의 값은?',
    '9',
    ['7', '10', '13', '19'],
    'g를 먼저 적용하고 f⁻¹를 적용',
    'g(7)=19야. f⁻¹(19)는 f(x)=19인 x라서 2x+1=19에서 x=9야. 그러니까 (f⁻¹∘g)(7)=9야.',
  ),
  _f(
    'inv_compose',
    'f(x)=3x−1, g(x)=2x−1에 대하여 (f⁻¹∘g)(a)=4일 때, a의 값은?',
    '6',
    ['2', '4', '5', '12'],
    'f⁻¹(g(a))=4이면 g(a)=f(4)',
    '(f⁻¹∘g)(a)=f⁻¹(g(a))=4이면 g(a)=f(4)=11이야. 2a−1=11에서 a=6이야.',
  ),
  _f(
    'inv_compose',
    'f(x)=x+3, g(x)=2x일 때, (f⁻¹∘g∘f)(5)의 값은?',
    '13',
    ['8', '16', '10', '11'],
    'f, g, f⁻¹ 순서로 안쪽부터 계산',
    'f(5)=8, g(8)=16이야. f⁻¹(16)은 x+3=16인 x라서 13이야.',
  ),
  _f(
    'inv_graph_yx',
    'f(x)=2x−1일 때, y=f⁻¹(x)의 그래프가 점 (a, 3)을 지난다. a의 값은?',
    '5',
    ['1', '2', '3', '7'],
    'f⁻¹(a)=3은 f(3)=a',
    '점 (a, 3)이 y=f⁻¹(x)의 그래프 위에 있으면 f⁻¹(a)=3이야. 그러니까 a=f(3)=5야.',
  ),
  _f(
    'inv_graph_yx',
    'f(x)=2x−6의 그래프와 역함수 y=f⁻¹(x)의 그래프의 교점의 x좌표와 y좌표의 합은?',
    '12',
    ['6', '8', '10', '18'],
    '교점은 직선 y=x 위에 있음',
    '증가하는 함수와 그 역함수의 그래프는 직선 y=x에서 만나. 2x−6=x에서 x=6이야. 교점은 (6, 6)이라서 합은 12야.',
  ),
  _f(
    'inv_graph_yx',
    '정의역이 {x|x≥1}, 공역이 {y|y≥2}인 함수 f(x)=(x−1)²+2는 일대일대응이다. 이때 f⁻¹(3)의 값은?',
    '2',
    ['0', '1', '3', '4'],
    '정의역 쪽 갈래를 골라 x를 구함',
    'f⁻¹(3)은 f(x)=3인 x야. (x−1)²+2=3에서 (x−1)²=1이고 x−1=±1이야. 정의역이 x≥1이므로 x=2야.',
  ),
  _f(
    'inv_graph_yx',
    'f(x)=ax+b (a≠1)에 대하여 f=f⁻¹이고 f(3)=−1일 때, f(10)의 값은?',
    '−8',
    ['8', '−7', '−9', '12'],
    'f=f⁻¹이면 f(f(x))=x',
    'f(f(x))=a²x+ab+b=x에서 a²=1이고 a≠1이니까 a=−1이야. f(3)=−3+b=−1에서 b=2야. f(x)=−x+2라서 f(10)=−8이야.',
  ),
  _f(
    'inv_restrict_domain',
    'f(x)=x²의 정의역을 {x|x≥0}으로 할 때, f⁻¹(4)의 값은?',
    '2',
    ['−2', '4', '16', '0'],
    '정의역이 x≥0이라서 음수 쪽은 버림',
    'f⁻¹(4)는 f(x)=4인 x야. x²=4에서 x=±2이고 정의역이 x≥0이므로 x=2야.',
  ),
  _f(
    'inv_restrict_domain',
    '정의역이 {x|x≥2}, 공역이 {y|y≥1}인 함수 f(x)=x²−4x+5는 역함수를 갖는다. f⁻¹(5)의 값은?',
    '4',
    ['0', '2', '3', '6'],
    '꼭짓점의 x좌표 2를 기준으로 x≥2쪽만 씀',
    'f(x)=(x−2)²+1이야. f(x)=5에서 (x−2)²=4이고 x−2=±2야. 정의역이 x≥2이므로 x=4야.',
  ),
  _f(
    'inv_of_compose',
    'f(x)=2x, g(x)=x+3일 때, (f∘g)⁻¹(10)의 값은?',
    '2',
    ['1', '3', '4', '5'],
    '합성함수 f∘g의 식을 먼저 구함',
    '(f∘g)(x)=2(x+3)=2x+6이야. 2x+6=10에서 x=2야. 그러니까 (f∘g)⁻¹(10)=2야.',
  ),
  _f(
    'inv_of_compose',
    '두 일대일대응 f, g에 대하여 (f∘g)⁻¹와 같은 것은?',
    'g⁻¹∘f⁻¹',
    ['f⁻¹∘g⁻¹', 'f∘g⁻¹', 'g∘f⁻¹', 'g⁻¹∘f'],
    '되돌릴 때는 순서를 거꾸로 함',
    'f∘g는 g를 먼저 적용하고 f를 나중에 적용해. 되돌릴 때는 f⁻¹를 먼저, g⁻¹를 나중에 적용해야 해. 그래서 (f∘g)⁻¹=g⁻¹∘f⁻¹이야.',
  ),
  _f(
    'inv_swap',
    'f⁻¹(3)=2일 때, f(2)의 값은?',
    '3',
    ['2', '5', '1', '0'],
    'f⁻¹(b)=a이면 f(a)=b',
    'f⁻¹(3)=2는 f(2)=3과 같은 뜻이야. 그러니까 f(2)=3이야.',
  ),
  _f(
    'inv_swap',
    '일대일대응 f에 대하여 f(1)=4, f(2)=1, f(3)=2, f(4)=3일 때, f⁻¹(1)+f⁻¹(2)의 값은?',
    '5',
    ['3', '4', '6', '7'],
    '표를 거꾸로 읽어 f⁻¹의 값을 구함',
    'f(2)=1이므로 f⁻¹(1)=2이고 f(3)=2이므로 f⁻¹(2)=3이야. 합은 5야.',
  ),
];