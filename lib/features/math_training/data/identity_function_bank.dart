import 'dart:math';

import 'package:morpheusmath/features/math_training/data/identity_function_generators.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/identity_function_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 함수6(H-FN-27) 항등함수 연습 문항. 고정 문항(개정 Word 기반)과 파라미터 생성기를 섞는다.
/// 문제와 보기는 문어체(~다.)로 쓰고, 해설은 반말을 그대로 둔다.
abstract final class IdentityFunctionBank {
  static final PracticeBank _bank = PracticeBank(
    typeIds: [for (final t in IdentityFunctionPractice.types) t.id],
    parseTypeIds: IdentityFunctionPractice.parseTypeIds,
    fixed: _items,
    generate: (typeId, count, random) => IdentityGenerators.generate(
      typeId: typeId,
      count: count,
      random: random,
    ),
    tail: '※ 항등함수는 모든 원소가 자기 자신으로 간다는 점을 떠올려.',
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
  // ── 항등함수 판정과 계수 결정 ───────────────────────────
  _f(
    'id_judge_coeff',
    'f(x)=(a−1)x+(b−4) (정의역과 공역은 실수 전체)가 항등함수일 때, a+b의 값은?',
    '6',
    ['2', '4', '5', '8'],
    'x의 계수=1, 상수항=0',
    '항등함수이면 f(x)=x야. a−1=1에서 a=2이고 b−4=0에서 b=4야. 그러니까 a+b=6이야. a−1=0으로 놓으면 상수함수 조건이라서 틀려.',
  ),
  _f(
    'id_judge_coeff',
    '〈보기〉에서 항등함수인 것만을 있는 대로 고른 것은?\n〈보기〉\nㄱ. f(x)=x (정의역과 공역은 실수 전체)\nㄴ. f(x)=|x| (정의역과 공역은 실수 전체)\nㄷ. f(x)=(x²−x)/(x−1) (정의역과 공역은 {x|x≠1})',
    'ㄱ, ㄷ',
    ['ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'],
    '정의역과 공역이 같고 f(x)=x인지',
    'ㄱ은 f(x)=x야. ㄴ은 f(−1)=1≠−1이라 아니야. ㄷ은 x(x−1)/(x−1)=x이고 정의역과 공역이 같아서 항등함수야.',
  ),
  _f(
    'id_judge_coeff',
    'X={2,3}에서 X로의 함수 f(x)=x²−ax+b가 항등함수일 때, a+b의 값은?',
    '10',
    ['6', '8', '12', '14'],
    'f(2)=2, f(3)=3',
    'f(2)=2에서 4−2a+b=2이고 f(3)=3에서 9−3a+b=3이야. 연립하면 a=4, b=6이야. 그러니까 a+b=10이야.',
  ),
  _f(
    'id_judge_coeff',
    '정의역이 X={0,1,2}인 함수 f(x)=x³+ax²+bx+c가 X에서 X로의 항등함수일 때, f(3)의 값은?',
    '9',
    ['3', '6', '12', '15'],
    'f(0)=0, f(1)=1, f(2)=2',
    'f(x)−x=x(x−1)(x−2)야. 그러니까 f(x)=x³−3x²+3x이고 f(3)=27−27+9=9야.',
  ),
  _f(
    'id_judge_coeff',
    'X={1,2,3}에서 X로의 대응 중 항등함수인 것은?',
    '1→1, 2→2, 3→3',
    ['1→2, 2→3, 3→1', '1→3, 2→2, 3→1', '1→1, 2→1, 3→1', '1→2, 2→1, 3→3'],
    '모든 원소가 자기 자신으로',
    '모든 원소가 자기 자신에 대응하는 것이 항등함수야.',
  ),
  _f(
    'id_judge_coeff',
    'X={1,2}에서 Y={1,2,3}으로의 함수 f(x)=x에 대한 설명으로 옳은 것은?',
    '일대일함수이지만 항등함수는 아니다',
    ['항등함수이다', '상수함수이다', '일대일대응이다', '함수가 아니다'],
    '정의역과 공역이 다르다',
    '서로 다른 값으로 가서 일대일함수야. 공역에 3이 남아서 항등함수도 일대일대응도 아니야.',
  ),
  // ── 항등함수와 함수의 개수 ─────────────────────────────
  _f(
    'id_count',
    'X={1,2,3,4}에서 X로의 항등함수 f에 대하여 f(1)+f(2)+f(3)+f(4)의 값은?',
    '10',
    ['4', '6', '16', '24'],
    'f(x)=x',
    '항등함수라서 f(x)=x야. 1+2+3+4=10이야.',
  ),
  _f(
    'id_count',
    'X={1,2,3,4}에서 X로의 함수 f 중 f(1)=1, f(2)=2인 것은 모두 몇 개인가?',
    '16',
    ['4', '8', '12', '64'],
    '정해진 원소는 1가지',
    'f(1), f(2)는 정해졌고 f(3), f(4)는 각각 4가지야. 4×4=16개야.',
  ),
  _f(
    'id_count',
    'X={1,2,3}에서 X로의 일대일대응 f 중 f(x)=x인 x가 적어도 하나 있는 것은 모두 몇 개인가?',
    '4',
    ['2', '3', '5', '6'],
    '전체 − 하나도 없는 것',
    '일대일대응은 3!=6개야. f(x)=x인 x가 하나도 없는 것은 2개라서 6−2=4개야.',
  ),
  _f(
    'id_count',
    'X={1,2,3,4}에서 X로의 함수 f 중 f(1)=1이고 f(2)≠2인 것은 모두 몇 개인가?',
    '48',
    ['16', '24', '36', '64'],
    '정해진 원소와 아닌 원소의 선택지',
    'f(1)=1이 정해져. f(2)는 1, 3, 4의 3가지야. f(3), f(4)는 각각 4가지야. 1×3×4×4=48개야.',
  ),
  _f(
    'id_count',
    'X={1,2,3}에서 X로의 함수 f 중 f(1)=1인 것은 모두 몇 개인가?',
    '9',
    ['3', '6', '18', '27'],
    'f(1)은 1가지',
    'f(1)=1이 정해지고 f(2), f(3)은 각각 3가지야. 1×3×3=9개야.',
  ),
  _f(
    'id_count',
    'X={1,2,3,4}에서 X로의 항등함수는 모두 몇 개인가?',
    '1',
    ['4', '6', '12', '24'],
    '모든 원소가 자기 자신',
    '모든 원소가 자기 자신으로 가는 대응은 하나뿐이야. 원소의 개수와 상관없이 1개야.',
  ),
  // ── 항등함수와 합성 ─────────────────────────────────────
  _f(
    'id_compose',
    'f(x)=3x−2이고 I는 항등함수일 때, (f∘I)(4)+(I∘f)(4)의 값은?',
    '20',
    ['4', '8', '10', '14'],
    '항등함수는 합성해도 그대로',
    '(f∘I)(4)=f(4)=10이고 (I∘f)(4)=I(10)=10이야. 합은 20이야.',
  ),
  _f(
    'id_compose',
    'f(x)=ax+b에 대하여 f∘f가 항등함수이고 f(1)=3이다. f가 항등함수가 아닐 때, f(5)의 값은?',
    '−1',
    ['−5', '1', '3', '9'],
    'f∘f=I이면 a=1,b=0 또는 a=−1',
    'f가 항등함수가 아니라서 a=−1이야. f(1)=−1+b=3에서 b=4야. f(x)=−x+4이고 f(5)=−1이야.',
  ),
  _f(
    'id_compose',
    '일차함수 f에 대하여 f∘f가 항등함수인 것만을 〈보기〉에서 있는 대로 고른 것은?\n〈보기〉\nㄱ. f(x)=−x\nㄴ. f(x)=2x\nㄷ. f(x)=−x+1',
    'ㄱ, ㄷ',
    ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'],
    'f(f(x))를 직접 구한다',
    'ㄱ은 f(f(x))=x야. ㄴ은 f(f(x))=4x라 아니야. ㄷ은 −(−x+1)+1=x야.',
  ),
  _f(
    'id_compose',
    'X={1,2}에서 X로의 함수 f(x)=x²+ax+b에 대하여 f∘f가 항등함수이고 f는 항등함수가 아닐 때, ab의 값은?',
    '−20',
    ['20', '−10', '10', '−5'],
    'f(1)=2, f(2)=1',
    'f가 항등함수가 아니니까 1과 2를 서로 바꿔. f(1)=1+a+b=2, f(2)=4+2a+b=1이야. 연립하면 a=−4, b=5야. 그러니까 ab=−20이야.',
  ),
  _f(
    'id_compose',
    'f(x)=ax+3 (a≠1)에 대하여 f∘f가 항등함수일 때, a의 값은?',
    '−1',
    ['−3', '0', '1', '3'],
    'a²=1이고 3a+3=0',
    'f(f(x))=a²x+3a+3이 x와 같으니까 a²=1이고 3a+3=0이야. a=−1이야.',
  ),
  // ── 항등함수와 합성 성질 ────────────────────────────────
  _f(
    'id_compose_property',
    'I가 항등함수일 때, 임의의 함수 f에 대하여 옳은 것은?',
    'f∘I=I∘f=f이다',
    ['f∘I=I이다', 'I∘f=I이다', 'f가 일대일일 때만 f∘I=f이다', 'f가 상수함수일 때만 I∘f=f이다'],
    'I(x)=x',
    'I(x)=x라서 f(I(x))=f(x)이고 I(f(x))=f(x)야. 그러니까 f∘I=I∘f=f야.',
  ),
  _f(
    'id_compose_property',
    'f∘f가 항등함수일 때, 옳은 것은?',
    'f가 항등함수가 아닐 수 있다',
    ['f는 반드시 항등함수이다', 'f는 항상 상수함수이다', 'f는 일대일함수가 아니다', 'f(x)=x만 가능하다'],
    '반례 f(x)=−x',
    'f(x)=−x이면 f∘f는 항등함수이지만 f는 항등함수가 아니야.',
  ),
  _f(
    'id_compose_property',
    '항등함수에 대한 설명으로 옳은 것은?',
    '일대일대응이다',
    ['상수함수이다', '일대일함수가 아니다', '치역이 공역보다 작다', '정의역과 공역이 달라도 된다'],
    '각 원소가 자기 자신으로',
    '항등함수는 서로 다른 원소가 서로 다른 값으로 가고 모든 원소가 선택돼. 그래서 일대일대응이야.',
  ),
  _f(
    'id_compose_property',
    'I가 항등함수일 때, (I∘f∘I)(x)와 같은 것은?',
    'f(x)',
    ['x', 'f(f(x))', 'f(x)+x', '2f(x)'],
    'I는 있어도 없어도 같다',
    'I를 모두 지우면 f(x)만 남아.',
  ),
  // ── 두 번 합성하면 항등인 함수 ──────────────────────────
  _f(
    'id_ff_identity',
    'f(x)=3−x일 때, (f∘f)(2)의 값은?',
    '2',
    ['1', '3', '0', '−1'],
    'f(f(x))=x',
    'f(2)=1이고 f(1)=2야. 그러니까 (f∘f)(2)=2야.',
  ),
  _f(
    'id_ff_identity',
    'f(x)=ax+b에 대하여 f∘f가 항등함수이고 f(2)=5이다. f가 항등함수가 아닐 때, f(10)의 값은?',
    '−3',
    ['7', '−7', '3', '5'],
    'a=−1',
    'a=−1이야. f(2)=−2+b=5에서 b=7이야. f(x)=−x+7이라서 f(10)=−3이야.',
  ),
  _f(
    'id_ff_identity',
    'f(x)=ax+b에 대하여 f∘f가 항등함수이고 f(4)=−1이다. f가 항등함수가 아닐 때, f(7)의 값은?',
    '−4',
    ['4', '3', '−3', '7'],
    'a=−1',
    'a=−1이야. f(4)=−4+b=−1에서 b=3이야. f(x)=−x+3이라서 f(7)=−4야.',
  ),
  _f(
    'id_ff_identity',
    'f(x)=ax+b에서 f∘f가 항등함수이고 f가 항등함수가 아닐 때, a의 값은?',
    '−1',
    ['1', '0', '2', '−2'],
    'a²=1이고 항등함수 제외',
    'a²=1이라 a=1 또는 a=−1이야. a=1이면 b=0이어야 항등함수라서, 항등함수가 아니면 a=−1이야.',
  ),
  _f(
    'id_ff_identity',
    'X={1,2,3}에서 X로의 일대일대응 f 중 f∘f가 항등함수인 것은 모두 몇 개인가?',
    '4',
    ['2', '3', '5', '6'],
    '서로 바꾸는 원소의 쌍',
    '모두 자기 자신으로 가는 것 1개와, 두 원소만 서로 바꾸는 것 3개야. 그러니까 4개야.',
  ),
];