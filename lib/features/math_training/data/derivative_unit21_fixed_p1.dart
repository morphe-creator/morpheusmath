import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 21단원 B-01~B-07, T-01~T-03 고정 문항.
abstract final class DerivativeUnit21FixedP1 {
  static final List<MathProblem> all = <MathProblem>[
    _q(
      'd19_fix_formula',
      'q(x)=(x+1)/(x−2), x≠2이다. 학생이 분자의 두 항을 거꾸로 빼서 q′(x)=((x+1)−(x−2))/(x−2)²이라고 썼다. 올바른 교정은?',
      const [
        '분자를 (x−2)−(x+1)로 고쳐 −3/(x−2)²로 쓴다.',
        '분자 순서는 맞으므로 그대로 둔다.',
        '분모만 x−2로 바꾸어 3/(x−2)로 쓴다.',
        '두 도함수만 나누어 1로 쓴다.',
        '분자의 두 항을 더하여 (2x−1)/(x−2)²로 쓴다.',
      ],
      'q′(x)=((x−2)−(x+1))/(x−2)²=−3/(x−2)²이야. 정의역 x≠2도 그대로 남아.',
    ),
    _q(
      'd19_table_value',
      '한 점 x=2에서 f=1, f′=3, g=−2, g′=2이다. q=f/g일 때 q′(2)는?',
      const ['−2', '2', '3', '4', '−8'],
      'q′(2)=(3×(−2)−1×2)/(−2)²=−8/4=−2야.',
    ),
    _q(
      'd19_domain_cancel',
      'F(x)=(x²−1)/(x−1)는 원래 몫이 정의되는 실수에서만 정의하고, G(x)=x+1은 실수 전체에서 정의한다. 옳은 설명은?',
      const [
        'x≠1에서 F′(x)=1이지만 F′(1)은 정의되지 않고, G′(1)=1은 별도 함수의 값이다.',
        'F′(1)=1이다. 약분하면 제외점이 없어지기 때문이다.',
        'F는 모든 실수에서 G와 같은 함수이다.',
        'x≠1에서도 F′(x)=0이다.',
        'F(1)이 없으므로 모든 x에서 F′(x)가 정의되지 않는다.',
      ],
      'x≠1에서만 F(x)=x+1이야. F(1)이 없으므로 F′(1)도 없고, G는 그 점까지 따로 정의한 별도 함수야.',
    ),
    _q(
      'd19_table_value',
      'f(a)=0, f′(a)=3, g(a)=−2이고 g′(a)의 수치는 주어지지 않았다. q=f/g일 때 q′(a)는?',
      const ['−3/2', '0', '3/2', 'g′(a)를 알아야만 정할 수 있다.', '−3'],
      'q′(a)=(3×(−2)−0×g′(a))/(−2)²=−6/4=−3/2이야. 0과 곱해지는 g′(a)의 수치는 필요하지 않아.',
    ),
    _q(
      'd19_reciprocal_special',
      'f(x)=x+2, g(x)=x²+1, q=f/g이다. q′(0)은?',
      const ['1', '0', '정의되지 않음', '2', '−2'],
      'f(0)=2, f′(0)=1, g(0)=1, g′(0)=0이므로 q′(0)=(1×1−2×0)/1²=1이야.',
    ),
    _q(
      'd19_const_cond',
      '실수 상수 a에 대하여 q(x)=(ax+1)/(x+2), x≠−2이다. q′(0)=3/4일 때 a는?',
      const ['2', '−1', '1', '3', '4'],
      'q′(0)=(2a−1)/4이므로 (2a−1)/4=3/4에서 a=2야.',
    ),
    _q(
      'd19_reciprocal_special',
      'q(x)=3/x, x≠0일 때 q′(x)는?',
      const ['−3/x²', '3/x²', '−3/x', '3', '1/x²'],
      '분자 3의 도함수는 0이므로 q′(x)=(0×x−3×1)/x²=−3/x²이야. x<0이어도 x²은 양수라 미분계수는 음수야.',
    ),
    _q(
      'd19_point_derivative',
      'q(x)=(x²+3x)/(x²+1)일 때 q′(1)은?',
      const ['1/2', '2', '−1/2', '5/2', '1'],
      'f(1)=4, f′(1)=5, g(1)=2, g′(1)=2이므로 q′(1)=(5×2−4×2)/2²=1/2이야.',
    ),
    _q(
      'd19_point_derivative',
      'q(x)=(x−1)³/(x²+1)일 때 q′(1)은?',
      const ['0', '1/2', '1', '−1/2', '3'],
      '분자 f(x)=(x−1)³은 f(1)=0, f′(1)=0이야. 따라서 q′(1)=(0×2−0×2)/4=0이야.',
    ),
    _q(
      'd19_point_derivative',
      '다항함수 f가 lim_{x→2}(f(x)−4)/(x−2)=3을 만족한다. q(x)=f(x)/x일 때 q′(2)는?',
      const ['1/2', '3', '2', '−1/2', '1'],
      '극한에서 f(2)=4, f′(2)=3을 읽어. q′(2)=(3×2−4×1)/2²=1/2이야.',
    ),
  ];

  static MathProblem _q(
    String typeId,
    String stem,
    List<String> options,
    String explanation,
  ) => MathProblem(
    question: '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
    answer: '1',
    explanation: explanation,
    multipleChoiceGridLayout: true,
    practiceTypeId: typeId,
  );
}
