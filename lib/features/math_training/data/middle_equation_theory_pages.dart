import 'package:morpheusmath/features/math_training/data/middle_quadratic_equation_theory_pages.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/concept_theory_style.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// 중등 방정식·부등식 개념 정리 (좌 요점 / 우 설명).
///
/// 방정식 = 저울 균형, 부등식 = 저울이 한쪽으로 기운 상태.
/// 밀도: 일차함수 · M-QUAD · M-PR 과 같게 — 의미 · 왜 · 짧은 유도 · 대화 예 · 실수.
/// 이차방정식은 [MiddleQuadraticEquationTheoryPages]로 위임.
class MiddleEquationTheoryPages {
  MiddleEquationTheoryPages._();

  static String d(String left, String right) =>
      DualPaneText.encode(left, right);

  // ignore: unused_element
  static List<String> _fp({
    required String whatTitle,
    required String whatLeft,
    required String whatRight,
    required String whyLeft,
    required String whyRight,
    required String exampleLeft,
    required String exampleRight,
    String? checkLeft,
    String? checkRight,
  }) => ConceptTheoryStyle.fourPage(
    whatTitle: whatTitle,
    whatLeft: whatLeft,
    whatRight: whatRight,
    whyLeft: whyLeft,
    whyRight: whyRight,
    exampleLeft: exampleLeft,
    exampleRight: exampleRight,
    checkLeft:
        checkLeft ??
        '【4. 점검】\n'
            '· 구하는 값이 무엇인가?\n'
            '· 저울(등식)이 유지되는가?\n'
            '· 검산할 수 있는가?',
    checkRight:
        checkRight ??
        '막히면 1페이지(의미)로 돌아가.',
  );

  /// 생성기에서 실제로 갈라지는 문제 유형과 개념 페이지의 예제를 맞춘다.
  /// 한 레벨에 유형이 여러 개면 유형마다 예제를 하나씩 둔다.
  static const Map<String, List<String>> exampleTypes = {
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
    'M-EQ-07': [
      'k÷(x−m)=n',
      'k÷(x+m)=n',
      '(x+a)÷(x+b)=c',
    ],
    'M-EQ-08': ['ax+by=c, dx+ey=f'],
    'M-EQ-09': [
      'k(x+y)=c, x−y=d',
      'k(x−y)=c, x+y=d',
      '2(x+y)+y=c, x−2y=d',
    ],
    'M-EQ-10': [
      'x÷2+y÷2=s, x−y=d',
      'x÷2+y÷3=s, x−y=d',
    ],
    'M-EQ-11': [
      '−k(x+m)=c',
      '−k(x−m)=c',
      '−(x+m)=c',
      '−k(ax+b)=c',
    ],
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
    'M-EQ-15': [
      'a:b=c:x',
      'a:x=b:c',
      'x:a=b:c',
      '분수 비례식',
    ],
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
    'M-INEQ-18': [
      '|x−a|<b',
      '|x−a|≤b',
      '|x−a|>b',
      '|x−a|≥b',
    ],
    'M-INEQ-19': [
      'a<x<b',
      'x>a, x≤b',
      '|2x−s|≥d',
      '두 조건의 교집합',
    ],
  };

  static String _exHeader(String levelId) {
    final types = exampleTypes[levelId] ?? const <String>[];
    return DualPaneText.encode(
      '【유형별 예제】\n'
      '${types.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join('\n')}',
      '이제 연산 문제에 나오는 모양을 하나씩 미리 풀어 보자.\n'
      '각 유형마다 예제가 한 문제씩 있어. 먼저 답을 골라 보고, 오른쪽 풀이에서 계산 흐름을 확인해 봐.',
      polish: false,
    );
  }

  static String _mc({
    required String stem,
    required List<String> options,
    required int correctIndex,
    required String left,
    required String right,
  }) {
    final balanced = _balanceChoices(stem, options, correctIndex);
    return TheoryMcPage.encode(
      badge: '개념이해',
      stem: stem,
      options: balanced.options,
      correctIndex: balanced.correctIndex,
      left: left,
      right: right,
      polish: false,
    );
  }

  static String _ox({
    required String stem,
    required bool isTrue,
    required String left,
    required String right,
  }) => TheoryMcPage.encode(
        badge: '개념이해 · OX',
        stem: stem,
        options: const ['O', 'X'],
        correctIndex: isTrue ? 0 : 1,
        left: left,
        right: right,
        polish: false,
      );

  static String _ex({
    required String type,
    required String stem,
    required List<String> options,
    required int correctIndex,
    required String left,
    required String right,
  }) {
    final balanced = _balanceChoices('$type $stem', options, correctIndex);
    return TheoryMcPage.encode(
      badge: '유형별 예제 · $type',
      stem: stem,
      options: balanced.options,
      correctIndex: balanced.correctIndex,
      left: left,
      right: right,
      polish: false,
    );
  }

  static ({List<String> options, int correctIndex}) _balanceChoices(
    String seed,
    List<String> options,
    int correctIndex,
  ) {
    if (options.length < 4) {
      return (options: List<String>.of(options), correctIndex: correctIndex);
    }
    var hash = 0;
    for (final rune in seed.runes) {
      hash = (hash * 31 + rune) & 0x7fffffff;
    }
    final shift = hash % options.length;
    final rotated = <String>[
      for (var i = 0; i < options.length; i++) options[(i + shift) % options.length],
    ];
    final rotatedIndex = (correctIndex - shift + options.length) % options.length;
    return (options: rotated, correctIndex: rotatedIndex);
  }

  static String _conceptCheck(String levelId) => switch (levelId) {
        'M-EQ-01' => _mc(
            stem: 'x+9=15의 해는?',
            options: ['4', '6', '9', '24'],
            correctIndex: 1,
            left: '양변에서 9를 빼면 돼.',
            right: 'x+9=15에서 양변에서 9를 빼면 x=6이야.',
          ),
        'M-EQ-02' => _mc(
            stem: '3x+5=20을 풀 때 가장 먼저 할 일은?',
            options: ['3으로 나누기', '5를 양변에 더하기', '양변에서 5 빼기', 'x를 제곱하기'],
            correctIndex: 2,
            left: '상수를 먼저 없애.',
            right: '먼저 양변에서 5를 빼서 3x=15를 만든 뒤, 3으로 나누면 x=5야.',
          ),
        'M-EQ-03' => _mc(
            stem: '5x+3=2x+12를 정리한 식은?',
            options: ['3x=9', '7x=15', '3x=15', '7x=9'],
            correctIndex: 0,
            left: 'x항과 상수항을 각각 모아.',
            right: '양변에서 2x를 빼고 3을 빼면 3x=9야.',
          ),
        'M-EQ-04' => _mc(
            stem: '3(x−2)=15를 풀 때 분배법칙을 적용하면?',
            options: ['3x−2=15', '3x−6=15', '3x+6=15', 'x−6=15'],
            correctIndex: 1,
            left: '3을 괄호 안의 두 항에 모두 곱해.',
            right: '3×x와 3×(−2)를 계산하면 3x−6=15야.',
          ),
        'M-EQ-05' => _mc(
            stem: '(x)/(3)+2=5를 풀 때 양변에 무엇을 하면 좋을까?',
            options: ['3을 더하기', '3을 곱하기', '2를 빼기', 'x를 제곱하기'],
            correctIndex: 1,
            left: '숫자 분모를 없애.',
            right: '양변에 3을 곱하면 x+6=15가 돼. 그다음 정수 방정식처럼 풀면 돼.',
          ),
        'M-EQ-06' => _mc(
            stem: '(2x−1)/(3)=5를 풀 때 가장 먼저 할 일은?',
            options: ['양변에 3을 곱하기', '−1만 3으로 나누기', 'x에 3을 곱하기', '분모를 0으로 두기'],
            correctIndex: 0,
            left: '분자 전체를 한 덩어리로 봐.',
            right: '양변에 3을 곱하면 2x−1=15가 돼. 분자 안의 두 항을 따로 처리하지 않아.',
          ),
        'M-EQ-07' => _mc(
            stem: '(6)/(x−1)=2를 풀 때 반드시 먼저 확인할 조건은?',
            options: ['x=0', 'x=1', 'x=2', 'x=6'],
            correctIndex: 1,
            left: '분모가 0이 되면 안 돼.',
            right: '분모 x−1이 0이 되는 x=1은 처음부터 제외해야 해. 이 조건을 적고 식을 풀어야 해.',
          ),
        'M-EQ-08' => _mc(
            stem: '연립방정식의 해가 되려면 어떻게 해야 할까?',
            options: ['첫째 식만 만족하면 돼', '둘째 식만 만족하면 돼', '두 식을 모두 만족해야 해', 'x만 구하면 돼'],
            correctIndex: 2,
            left: '두 조건을 동시에 확인해.',
            right: '연립방정식의 해는 두 식에 모두 대입했을 때 참이 되는 순서쌍이야.',
          ),
        'M-EQ-09' => _mc(
            stem: '2(x+y)를 전개한 식은?',
            options: ['2x+y', '2x+2y', 'x+2y', '2xy'],
            correctIndex: 1,
            left: '분배법칙으로 두 항에 모두 곱해.',
            right: '2가 x와 y에 각각 곱해져서 2x+2y가 돼.',
          ),
        'M-EQ-10' => _mc(
            stem: '(x)/(2)+(y)/(2)=3에서 분모를 없애려면?',
            options: ['x항에만 2를 곱하기', '양변 전체에 2를 곱하기', 'y만 2로 나누기', '양변에 3을 더하기'],
            correctIndex: 1,
            left: '식 전체를 같은 수로 바꿔.',
            right: '양변 전체에 2를 곱하면 x+y=6이 돼. 한 항에만 곱하면 등식이 달라져.',
          ),
        'M-EQ-11' => _mc(
            stem: '−3(x+2)를 전개한 식은?',
            options: ['−3x+6', '−3x−6', '3x−6', '3x+6'],
            correctIndex: 1,
            left: '음수도 괄호 안 모든 항에 곱해.',
            right: '−3×x와 −3×2를 계산하면 −3x−6이 돼.',
          ),
        'M-EQ-12' => _mc(
            stem: '3x+4=13에서 x=3을 대입하면 좌변은 얼마일까?',
            options: ['3', '4', '13', '15'],
            correctIndex: 2,
            left: 'x 대신 3을 넣어 계산해.',
            right: '3×3+4=9+4=13이야. 우변과 같으므로 x=3은 해가 맞아.',
          ),
        'M-EQ-13' => _mc(
            stem: '어떤 수의 3배에 2를 더하면 17이야. 식으로 알맞은 것은?',
            options: ['3x−2=17', 'x+3=17', '3x+2=17', '2x+3=17'],
            correctIndex: 2,
            left: '배수와 덧셈을 순서대로 옮겨.',
            right: '어떤 수를 x라 하면 3배는 3x, 2를 더하면 3x+2야.',
          ),
        'M-EQ-14' => _mc(
            stem: '3x+1=3x+1의 해는?',
            options: ['x=0', 'x=1', '모든 수', '해 없음'],
            correctIndex: 2,
            left: 'x를 정리한 뒤 남는 등식을 봐.',
            right: '양변에서 3x와 1을 없애면 0=0이야. 어떤 수를 넣어도 참이므로 모든 수가 해가 돼.',
          ),
        'M-EQ-15' => _mc(
            stem: '2:3=4:x에서 외항과 내항의 관계를 이용한 식은?',
            options: ['2×4=3x', '2x=3×4', '2×3=4x', '3x=2×4'],
            correctIndex: 1,
            left: '외항끼리, 내항끼리 곱해.',
            right: '외항은 2와 x, 내항은 3과 4라서 2x=3×4야.',
          ),
        'M-EQ-16' => _mc(
            stem: '연립방정식 x+y=5, x−y=1을 가감법으로 풀 때 가장 먼저 할 일은?',
            options: ['두 식을 더하기', 'x를 제곱하기', '한 식의 상수를 없애기', '분모를 만들기'],
            correctIndex: 0,
            left: '반대 부호의 y를 찾아.',
            right: '두 식을 더하면 +y와 −y가 사라져 2x=6이 돼. 그래서 먼저 더하면 돼.',
          ),
        'M-EQ-17' => _mc(
            stem: 'y=x+1, 2x+y=7에서 대입법으로 가장 먼저 할 일은?',
            options: ['y 자리에 x+1을 넣기', '두 식을 곱하기', 'x를 제곱하기', '분모를 통분하기'],
            correctIndex: 0,
            left: '고립된 y를 다른 식에 넣어.',
            right: '첫째 식에서 y=x+1이므로 둘째 식의 y 자리에 x+1을 넣으면 돼.',
          ),
        'M-EQ-18' => _mc(
            stem: '|x−3|=5의 해로 알맞은 것은?',
            options: ['x=8 또는 x=−2', 'x=5', 'x=3', '해 없음'],
            correctIndex: 0,
            left: '절댓값 안을 5와 −5로 나눠.',
            right: 'x−3=5 또는 x−3=−5이므로 x=8 또는 x=−2야.',
          ),
        'M-INEQ-01' => _mc(
            stem: 'x<2의 뜻으로 알맞은 것은?',
            options: ['x는 2보다 커', 'x는 2보다 작아', 'x는 2와 같아', 'x는 2 이상이야'],
            correctIndex: 1,
            left: '<는 오른쪽 수보다 작은 쪽이야.',
            right: 'x<2는 x가 2보다 작은 수라는 뜻이야.',
          ),
        'M-INEQ-02' => _mc(
            stem: '수직선에서 −1에 닫힌 동그라미를 그리고 왼쪽을 칠한 뜻은?',
            options: ['x>−1', 'x≥−1', 'x<−1', 'x≤−1'],
            correctIndex: 3,
            left: '닫힌 동그라미는 끝점을 포함해.',
            right: '왼쪽은 −1보다 작거나 같은 수라서 x≤−1이야.',
          ),
        'M-INEQ-03' => _mc(
            stem: 'x+3>7의 해는?',
            options: ['x>4', 'x<4', 'x≥4', 'x≤4'],
            correctIndex: 0,
            left: '양변에서 3을 빼.',
            right: 'x+3>7에서 양변에서 3을 빼면 x>4야. 더하고 빼기는 방향이 그대로야.',
          ),
        'M-INEQ-04' => _mc(
            stem: '3x<12의 해는?',
            options: ['x>4', 'x<4', 'x≥4', 'x≤4'],
            correctIndex: 1,
            left: '양수 3으로 나눠.',
            right: '양변을 양수 3으로 나누면 부등호가 그대로라서 x<4야.',
          ),
        'M-INEQ-05' => _mc(
            stem: '−2x<6의 해는?',
            options: ['x>−3', 'x<−3', 'x≥−3', 'x≤−3'],
            correctIndex: 0,
            left: '음수로 나누면 방향을 뒤집어.',
            right: '양변을 −2로 나누면 x>−3이야. 음수로 나눴으므로 <가 >로 바뀌어.',
          ),
        'M-INEQ-06' => _mc(
            stem: 'x−4≤1의 해는?',
            options: ['x≤5', 'x≥5', 'x<−3', 'x>−3'],
            correctIndex: 0,
            left: '상수항을 옮겨.',
            right: '양변에 4를 더하면 x≤5야. 더하고 빼는 동안 부등호 방향은 그대로야.',
          ),
        'M-INEQ-07' => _mc(
            stem: '−3x≥6의 해는?',
            options: ['x≥−2', 'x≤−2', 'x≥2', 'x≤2'],
            correctIndex: 1,
            left: '계수 −3은 음수야.',
            right: '양변을 −3으로 나누면 x≤−2야. 음수로 나눴으므로 ≥가 ≤로 바뀌어.',
          ),
        'M-INEQ-08' => _mc(
            stem: '2x−3≥5의 해는?',
            options: ['x≥4', 'x≤4', 'x>1', 'x<1'],
            correctIndex: 0,
            left: '상수를 먼저 옮긴 뒤 계수로 나눠.',
            right: '양변에 3을 더하면 2x≥8이고, 2로 나누면 x≥4야.',
          ),
        'M-INEQ-09' => _mc(
            stem: '3x+1>x+7의 해는?',
            options: ['x>3', 'x<3', 'x≥3', 'x≤3'],
            correctIndex: 0,
            left: 'x항을 한쪽으로 모아.',
            right: '양변에서 x와 1을 빼면 2x>6이야. 2로 나누면 x>3이 돼.',
          ),
        'M-INEQ-10' => _mc(
            stem: '3(x−1)<9의 해는?',
            options: ['x<4', 'x>4', 'x≤3', 'x≥3'],
            correctIndex: 0,
            left: '양수 계수로 나누고 상수를 옮겨.',
            right: '양변을 3으로 나누면 x−1<3이야. 양변에 1을 더하면 x<4야.',
          ),
        'M-INEQ-11' => _mc(
            stem: '(x)/(3)+1≥3의 해는?',
            options: ['x≥6', 'x≤6', 'x>2', 'x<2'],
            correctIndex: 0,
            left: '분모를 없애고 상수를 옮겨.',
            right: '양변에서 1을 빼면 (x)/(3)≥2야. 양변에 3을 곱하면 x≥6이 돼.',
          ),
        'M-INEQ-12' => _mc(
            stem: 'x≥4의 해를 수직선으로 나타내면?',
            options: ['4 열린 동그라미, 오른쪽', '4 닫힌 동그라미, 오른쪽', '4 열린 동그라미, 왼쪽', '4 닫힌 동그라미, 왼쪽'],
            correctIndex: 1,
            left: '≥는 포함하고 큰 쪽이야.',
            right: '4를 포함하므로 닫힌 동그라미, 4보다 큰 쪽이므로 오른쪽이야.',
          ),
        'M-INEQ-13' => _mc(
            stem: '수직선에서 5에 닫힌 동그라미를 그리고 왼쪽을 칠한 뜻은?',
            options: ['x>5', 'x≥5', 'x<5', 'x≤5'],
            correctIndex: 3,
            left: '닫힘은 포함, 왼쪽은 이하야.',
            right: '5를 포함하면서 5보다 작은 쪽이므로 x≤5야.',
          ),
        'M-INEQ-14' => _mc(
            stem: '2<x≤6을 만족하는 정수 x의 개수는?',
            options: ['2개', '3개', '4개', '5개'],
            correctIndex: 2,
            left: '정수만 차례로 적어 봐.',
            right: '정수는 3, 4, 5, 6이라서 모두 4개야. 2는 열린 끝이라 제외해.',
          ),
        'M-INEQ-15' => _mc(
            stem: 'x<9를 만족하는 가장 큰 정수는?',
            options: ['6', '7', '8', '9'],
            correctIndex: 2,
            left: '9는 포함되지 않아.',
            right: '9보다 작은 정수 중 가장 큰 수는 8이야.',
          ),
        'M-INEQ-16' => _mc(
            stem: '한 개에 300원인 물건을 예산 2,100원 이하로 살 때 최대 몇 개일까?',
            options: ['6개', '7개', '8개', '9개'],
            correctIndex: 1,
            left: '가격×개수≤예산으로 식을 세워.',
            right: '300x≤2100이야. 양변을 300으로 나누면 x≤7이므로 최대 7개야.',
          ),
        'M-INEQ-17' => _mc(
            stem: '기본요금 2,000원에 1개당 1,000원이 더해져. 총액이 8,000원보다 크려면 최소 몇 개가 필요할까?',
            options: ['6개', '7개', '8개', '9개'],
            correctIndex: 1,
            left: '고정비와 단가를 함께 식으로 써.',
            right: '2000+1000x>8000이야. 정리하면 x>6이므로 최소 7개야.',
          ),
        'M-INEQ-18' => _mc(
            stem: '|x−1|<4의 해는?',
            options: ['−3<x<5', 'x<−3 또는 x>5', '−3≤x≤5', 'x≤−3 또는 x≥5'],
            correctIndex: 0,
            left: '거리가 4보다 작으면 안쪽이야.',
            right: '1에서 왼쪽 4, 오른쪽 4까지의 열린 구간이라 −3<x<5야.',
          ),
        'M-INEQ-19' => _mc(
            stem: 'x>1이고 x≤4일 때 해는?',
            options: ['1<x≤4', '1≤x<4', 'x≤1 또는 x>4', 'x≥4'],
            correctIndex: 0,
            left: '두 조건이 겹치는 부분만 골라.',
            right: 'x>1과 x≤4를 동시에 만족하므로 1<x≤4야.',
          ),
        _ => _mc(
            stem: '등식의 양변에 같은 수를 더하면 등식은?',
            options: ['항상 참으로 유지돼', '항상 거짓이 돼', 'x만 바뀌어', '판단할 수 없어'],
            correctIndex: 0,
            left: '저울 양쪽을 똑같이 다루는 거야.',
            right: '양변에 같은 수를 더하거나 빼면 등식의 균형은 그대로 유지돼.',
          ),
      };

  /// 각 레벨의 개념 이해를 한 번 더 확인하는 OX 문항.
  /// 객관식 계산 문제와 겹치지 않도록 정의·절차·주의점을 묻는다.
  static String _conceptOx(String levelId) => switch (levelId) {
        'M-EQ-01' => _ox(
            stem: 'x+5=12에서 한쪽에만 5를 빼도 등식의 참·거짓은 유지돼.',
            isTrue: false,
            left: '등식은 양변을 똑같이 다뤄야 해.',
            right: '한쪽에만 5를 빼면 식이 달라져. 양변에서 모두 5를 빼야 x=7이라는 같은 등식이 유지돼.',
          ),
        'M-EQ-02' => _ox(
            stem: '3x+5=20에서 5를 없애려면 왼쪽에서만 5를 빼도 돼.',
            isTrue: false,
            left: '상수를 없앨 때도 양변을 함께 바꿔.',
            right: '왼쪽에서만 5를 빼면 등식이 깨져. 양변에서 5를 빼야 3x=15가 돼.',
          ),
        'M-EQ-03' => _ox(
            stem: '5x+3=2x+12를 풀 때 이항한 항의 부호는 바뀌지 않아.',
            isTrue: false,
            left: '항을 반대편으로 옮기면 부호가 바뀌어.',
            right: '2x를 왼쪽으로 옮기면 −2x가 되고, 3을 오른쪽으로 옮기면 −3이 돼. 이항할 때 부호를 그대로 두면 안 돼.',
          ),
        'M-EQ-04' => _ox(
            stem: '3(x−2)=15에서 3은 괄호 안의 x에만 곱하면 돼.',
            isTrue: false,
            left: '분배법칙은 괄호 안의 모든 항에 적용해.',
            right: '3은 x와 −2에 모두 곱해야 해. 전개하면 3x−6=15야.',
          ),
        'M-EQ-05' => _ox(
            stem: '(x)/(3)+2=5에서 분모 3을 없애려고 왼쪽에만 3을 곱해도 돼.',
            isTrue: false,
            left: '분모를 없앨 때도 양변 전체에 곱해.',
            right: '한쪽에만 3을 곱하면 등식이 달라져. 양변 전체에 3을 곱해야 x+6=15가 돼.',
          ),
        'M-EQ-06' => _ox(
            stem: '(2x−1)/(3)=5에서 양변에 3을 곱하면 2x−1=5가 돼.',
            isTrue: false,
            left: '분모를 없애면 오른쪽도 3배가 돼.',
            right: '양변에 3을 곱하면 왼쪽은 2x−1, 오른쪽은 15가 돼. 2x−1=5라고 하면 안 돼.',
          ),
        'M-EQ-07' => _ox(
            stem: '(6)/(x−1)=2에서 x=1은 분모 0이므로 해에서 제외해야 해.',
            isTrue: true,
            left: '분모가 0이면 식이 정의되지 않아.',
            right: 'x=1은 분모 조건에서 처음부터 제외해야 해.',
          ),
        'M-EQ-08' => _ox(
            stem: '연립방정식의 해는 두 식 중 하나만 참으로 만드는 순서쌍이야.',
            isTrue: false,
            left: '연립은 두 조건을 동시에 봐야 해.',
            right: '두 식 중 하나만 맞는 순서쌍은 연립방정식의 해가 아니야. 두 식을 모두 참으로 만들어야 해.',
          ),
        'M-EQ-09' => _ox(
            stem: '2(x+y)=10을 전개하면 2x+y=10이 돼.',
            isTrue: false,
            left: '괄호 안의 모든 항에 2를 곱해.',
            right: '2는 x와 y에 모두 곱해져 2x+2y가 돼. 2x+y로 쓰면 y에 2를 빠뜨린 거야.',
          ),
        'M-EQ-10' => _ox(
            stem: '분모가 있는 연립식은 한 식에만 최소공배수를 곱해도 정수식으로 바뀌어.',
            isTrue: false,
            left: '분모를 없애도 양변 전체를 똑같이 바꿔야 해.',
            right: '한 식의 한쪽에만 곱하면 등식이 달라져. 각 식의 양변 전체에 알맞은 최소공배수를 곱해야 해.',
          ),
        'M-EQ-11' => _ox(
            stem: '−3(x+2)를 전개하면 −3x+6이 돼.',
            isTrue: false,
            left: '음수도 괄호 안 모든 항에 곱해.',
            right: '−3×x와 −3×2이므로 −3x−6이야.',
          ),
        'M-EQ-12' => _ox(
            stem: '방정식의 해인지 확인하려면 구한 값을 원래 식에 대입해 양변을 비교해.',
            isTrue: true,
            left: '검산은 처음 식에 해를 넣는 일이야.',
            right: '원래 식의 양변이 같아지는지 확인해야 해.',
          ),
        'M-EQ-13' => _ox(
            stem: '어떤 수의 3배에 2를 더하면 3x−2로 나타내.',
            isTrue: false,
            left: '“더하면”은 더하기 기호야.',
            right: '어떤 수를 x라 하면 3배에 2를 더한 식은 3x+2야.',
          ),
        'M-EQ-14' => _ox(
            stem: '2x+3=2x+3처럼 정리 뒤 0=0이면 모든 수가 해가 될 수 있어.',
            isTrue: true,
            left: '항등식인지 확인해.',
            right: '어떤 수를 넣어도 참인 0=0이면 모든 수가 해가 돼.',
          ),
        'M-EQ-15' => _ox(
            stem: 'a:b=c:x에서는 외항과 내항의 곱이 같다는 교차곱을 쓸 수 있어.',
            isTrue: true,
            left: '비례식은 교차곱으로 바꿀 수 있어.',
            right: 'a:b=c:x이면 a×x=b×c로 정리할 수 있어.',
          ),
        'M-EQ-16' => _ox(
            stem: 'x+y=5, x−y=1은 두 식을 더하면 y가 사라져.',
            isTrue: true,
            left: '반대 부호의 y를 찾아.',
            right: '+y와 −y가 없어져 2x=6이 돼.',
          ),
        'M-EQ-17' => _ox(
            stem: 'y=x+1을 다른 식에 대입할 때 y 자리에 x+1을 넣어.',
            isTrue: true,
            left: '고립된 문자를 바꿔 넣어.',
            right: 'y와 같은 자리에 x+1을 넣는 게 대입법이야.',
          ),
        'M-EQ-18' => _ox(
            stem: '|x−3|=5는 x−3=5 하나만 풀면 돼.',
            isTrue: false,
            left: '절댓값은 양쪽 방향을 함께 봐.',
            right: 'x−3=5 또는 x−3=−5 두 경우를 모두 풀어야 해.',
          ),
        'M-INEQ-01' => _ox(
            stem: 'x>3은 x가 3보다 작거나 같다는 뜻이야.',
            isTrue: false,
            left: '>는 오른쪽 수보다 큰 쪽이야.',
            right: 'x>3은 x가 3보다 큰 수라는 뜻이야. 작거나 같다는 뜻은 x≤3이야.',
          ),
        'M-INEQ-02' => _ox(
            stem: '수직선에서 열린 동그라미는 경계값을 포함하지 않아.',
            isTrue: true,
            left: '열린 동그라미는 끝점을 비워 둬.',
            right: 'x>c, x<c처럼 경계값을 포함하지 않을 때 열린 동그라미를 써.',
          ),
        'M-INEQ-03' => _ox(
            stem: 'x+3>7에서 양변에서 3을 빼면 부등호 방향이 뒤집혀.',
            isTrue: false,
            left: '더하고 빼기는 부등호 방향을 바꾸지 않아.',
            right: '양변에서 3을 빼면 x>4야. 방향을 뒤집는 것은 음수를 곱하거나 나눌 때야.',
          ),
        'M-INEQ-04' => _ox(
            stem: '양수로 양변을 곱하거나 나누면 부등호 방향은 항상 뒤집혀.',
            isTrue: false,
            left: '양수와 음수를 구별해.',
            right: '양수로 곱하거나 나누면 방향은 그대로야. 음수로 곱하거나 나눌 때만 방향을 바꿔.',
          ),
        'M-INEQ-05' => _ox(
            stem: '음수로 양변을 곱하거나 나누면 부등호 방향을 바꿔야 해.',
            isTrue: true,
            left: '음수는 수직선에서 방향을 뒤집어.',
            right: '음수로 곱하거나 나눌 때는 <와 >, ≤와 ≥를 바꿔야 해.',
          ),
        'M-INEQ-06' => _ox(
            stem: 'x+3≥7에서 양변에서 3을 빼면 x>4야.',
            isTrue: false,
            left: '더하고 빼는 동안 부등호 모양은 그대로야.',
            right: 'x+3≥7에서 3을 빼면 x≥4야. ≥를 >로 바꾸면 경계값 4를 잘못 제외하게 돼.',
          ),
        'M-INEQ-07' => _ox(
            stem: '2x≥−4에서 양변을 2로 나누면 x≥−2야.',
            isTrue: true,
            left: '2는 양수야.',
            right: '양수 2로 나누므로 방향을 유지해 x≥−2가 돼.',
          ),
        'M-INEQ-08' => _ox(
            stem: '3x+1>13에서 상수 1을 없애면 3x>12야.',
            isTrue: true,
            left: '양변에서 1을 빼.',
            right: '3x+1>13에서 1을 빼면 3x>12야.',
          ),
        'M-INEQ-09' => _ox(
            stem: 'x항을 양변에서 모을 때에는 이항한 식을 정리한 뒤 부등호를 확인해야 해.',
            isTrue: true,
            left: '같은 종류의 항을 모아.',
            right: '이항 자체보다 마지막에 어떤 수로 나누는지가 방향에 중요해.',
          ),
        'M-INEQ-10' => _ox(
            stem: '괄호 앞의 양수로 양변을 나누면 부등호 방향은 바뀌지 않아.',
            isTrue: true,
            left: '나누는 수의 부호를 먼저 봐.',
            right: '양수로 곱하거나 나누면 부등호 방향은 그대로야.',
          ),
        'M-INEQ-11' => _ox(
            stem: '(x)/(3)+2≥5에서 양변에 3을 곱하면 x+6≥15야.',
            isTrue: true,
            left: '분모 3은 양수라 방향을 유지해.',
            right: '양변에 3을 곱하면 x+6≥15가 돼.',
          ),
        'M-INEQ-12' => _ox(
            stem: 'x≥4의 수직선은 4에 닫힌 동그라미와 오른쪽 영역이야.',
            isTrue: true,
            left: '이상은 경계값을 포함해.',
            right: '4를 포함하므로 닫힌 동그라미, 큰 수 쪽이므로 오른쪽이야.',
          ),
        'M-INEQ-13' => _ox(
            stem: '닫힌 동그라미는 경계값을 포함해.',
            isTrue: true,
            left: '닫힘은 그 수를 포함한다는 뜻이야.',
            right: '≤나 ≥에 해당하는 끝점은 닫힌 동그라미로 표시해.',
          ),
        'M-INEQ-14' => _ox(
            stem: '−1<x≤3의 정수해는 3개야.',
            isTrue: false,
            left: '정수만 하나씩 적어 봐.',
            right: '0, 1, 2, 3으로 모두 4개야. 따라서 3개라는 말은 틀려.',
          ),
        'M-INEQ-15' => _ox(
            stem: 'x<4의 최대 정수는 4야.',
            isTrue: false,
            left: '4는 포함되지 않아.',
            right: '4보다 작은 정수 중 가장 큰 수는 3이야.',
          ),
        'M-INEQ-16' => _ox(
            stem: '한 개에 200원인 물건을 예산 1,000원 이하로 사면 최대 5개까지 살 수 있어.',
            isTrue: true,
            left: '가격×개수≤예산으로 생각해.',
            right: '200x≤1000이므로 x≤5야. 개수는 정수라 최대 5개야.',
          ),
        'M-INEQ-17' => _ox(
            stem: '고정비가 있는 예산 문제는 고정비와 단가를 함께 식에 넣어.',
            isTrue: true,
            left: '전체 비용을 두 부분으로 나눠.',
            right: '고정비 + 단가×개수로 전체 비용을 나타내야 해.',
          ),
        'M-INEQ-18' => _ox(
            stem: '|x+1|≥2의 해는 x≤−3 또는 x≥1이야.',
            isTrue: true,
            left: '거리가 2 이상이면 기준점에서 바깥쪽이야.',
            right: '−1에서 거리가 2 이상인 두 구간이므로 x≤−3 또는 x≥1이야.',
          ),
        'M-INEQ-19' => _ox(
            stem: '두 부등식의 교집합은 두 조건을 동시에 만족하는 구간이야.',
            isTrue: true,
            left: '겹치는 부분만 남겨.',
            right: '연립부등식은 두 조건을 모두 만족해야 하므로 교집합을 찾아.',
          ),
        _ => _ox(
            stem: '등식의 양변에 같은 수를 더하면 등식의 균형은 유지돼.',
            isTrue: true,
            left: '저울 양쪽을 똑같이 다뤄.',
            right: '양변에 같은 연산을 하면 등식은 참을 유지해.',
          ),
      };

  static List<String> _examplesFor(String levelId) => switch (levelId) {
        'M-EQ-01' => [
            _ex(
              type: 'x+a=b',
              stem: 'x+7=12의 해는?',
              options: ['5', '7', '12', '19'],
              correctIndex: 0,
              left: '상수를 반대 연산으로 없애.',
              right: '① 양변에서 7을 빼면 x=12−7이야.\n'
                  '② 따라서 x=5야.\n'
                  '③ 검산하면 5+7=12로 맞아.',
            ),
            _ex(
              type: 'x−a=b',
              stem: 'x−4=9의 해는?',
              options: ['5', '9', '13', '−13'],
              correctIndex: 2,
              left: '−4를 없애려면 양변에 4를 더해.',
              right: 'x−4=9에서 양변에 4를 더하면 x=13이야.\n'
                  '검산하면 13−4=9로 맞아.',
            ),
          ],
        'M-EQ-02' => [
            _ex(
              type: 'ax+b=c',
              stem: '3x+5=20의 해는?',
              options: ['3', '5', '15', '25'],
              correctIndex: 1,
              left: '상수를 없앤 뒤 계수로 나눠.',
              right: '① 양변에서 5를 빼면 3x=15야.\n'
                  '② 양변을 3으로 나누면 x=5야.\n'
                  '③ 3×5+5=20으로 검산돼.',
            ),
            _ex(
              type: 'ax−b=c',
              stem: '4x−7=9의 해는?',
              options: ['2', '4', '9', '16'],
              correctIndex: 1,
              left: '먼저 7을 더하고 4로 나눠.',
              right: '① 양변에 7을 더하면 4x=16이야.\n'
                  '② 양변을 4로 나누면 x=4야.\n'
                  '③ 4×4−7=9로 검산돼.',
            ),
          ],
        'M-EQ-03' => [
            _ex(
              type: 'ax+b=cx+d',
              stem: '5x+3=2x+12의 해는?',
              options: ['2', '3', '5', '9'],
              correctIndex: 1,
              left: 'x항은 한쪽에, 상수항은 반대쪽에 모아.',
              right: '① 양변에서 2x를 빼면 3x+3=12야.\n'
                  '② 양변에서 3을 빼면 3x=9야.\n'
                  '③ 3으로 나누면 x=3이야.',
            ),
          ],
        'M-EQ-04' => [
            _ex(
              type: 'a(x+b)=c',
              stem: '3(x−2)=15의 해는?',
              options: ['3', '5', '7', '17'],
              correctIndex: 2,
              left: '괄호를 먼저 풀고 x를 남겨.',
              right: '① 분배법칙으로 3x−6=15야.\n'
                  '② 양변에 6을 더하면 3x=21이야.\n'
                  '③ 3으로 나누면 x=7이야.',
            ),
          ],
        'M-EQ-05' => [
            _ex(
              type: 'x÷a+b=c',
              stem: '(x)/(3)+2=5의 해는?',
              options: ['3', '6', '9', '12'],
              correctIndex: 2,
              left: '양변에 3을 곱해 분모를 없애.',
              right: '① 양변에 3을 곱하면 x+6=15야.\n'
                  '② 양변에서 6을 빼면 x=9야.\n'
                  '③ 검산하면 (9)/(3)+2=5로 맞아.',
            ),
            _ex(
              type: 'ax÷b=c',
              stem: '(2x)/(3)=4의 해는?',
              options: ['4', '6', '8', '12'],
              correctIndex: 1,
              left: '분모 3을 없앤 뒤 계수로 나눠.',
              right: '① 양변에 3을 곱하면 2x=12야.\n'
                  '② 양변을 2로 나누면 x=6이야.\n'
                  '③ (2×6)/(3)=4로 검산돼.',
            ),
            _ex(
              type: '0.5x+b=c',
              stem: '0.5x+3=7의 해는?',
              options: ['4', '6', '8', '10'],
              correctIndex: 2,
              left: '0.5는 2분의 1이야.',
              right: '① 양변에 2를 곱하면 x+6=14야.\n'
                  '② 양변에서 6을 빼면 x=8이야.\n'
                  '③ 0.5×8+3=7로 맞아.',
            ),
            _ex(
              type: '0.2x+b=c',
              stem: '0.2x+2=6의 해는?',
              options: ['10', '15', '20', '30'],
              correctIndex: 2,
              left: '0.2는 5분의 1이야.',
              right: '① 양변에 5를 곱하면 x+10=30이야.\n'
                  '② 양변에서 10을 빼면 x=20이야.\n'
                  '③ 0.2×20+2=6으로 맞아.',
            ),
            _ex(
              type: 'x÷a+x÷b=c',
              stem: '(x)/(2)+(x)/(3)=10의 해는?',
              options: ['6', '10', '12', '15'],
              correctIndex: 2,
              left: '분모 2와 3의 최소공배수 6을 곱해.',
              right: '① 양변에 6을 곱하면 3x+2x=60이야.\n'
                  '② 5x=60이므로 x=12야.\n'
                  '③ 12÷2+12÷3=6+4=10으로 검산돼.',
            ),
          ],
        'M-EQ-06' => [
            _ex(
              type: '(ax+b)÷c=d',
              stem: '(2x−1)/(3)=5의 해는?',
              options: ['5', '6', '8', '10'],
              correctIndex: 2,
              left: '분자 전체에 분모를 곱해.',
              right: '① 양변에 3을 곱하면 2x−1=15야.\n'
                  '② 양변에 1을 더하면 2x=16이야.\n'
                  '③ 2로 나누면 x=8이야.',
            ),
          ],
        'M-EQ-07' => [
            _ex(
              type: 'k÷(x−m)=n',
              stem: '(6)/(x−1)=2의 해는?',
              options: ['1', '2', '4', '6'],
              correctIndex: 2,
              left: 'x=1은 먼저 제외하고 풀어.',
              right: '① 분모 조건은 x≠1이야.\n'
                  '② 양변에 x−1을 곱하면 6=2(x−1)이야.\n'
                  '③ 2x=8이므로 x=4이고, 4≠1이라서 해가 돼.',
            ),
            _ex(
              type: 'k÷(x+m)=n',
              stem: '(4)/(x+2)=1의 해는?',
              options: ['−2', '0', '2', '4'],
              correctIndex: 2,
              left: '분모가 0이 되는 x=−2는 제외해.',
              right: '① 양변에 x+2를 곱하면 4=x+2야.\n'
                  '② 따라서 x=2야.\n'
                  '③ 2+2=4라서 원래 식도 맞아.',
            ),
            _ex(
              type: '(x+a)÷(x+b)=c',
              stem: '(x+4)/(x+2)=2의 해는?',
              options: ['−2', '0', '2', '4'],
              correctIndex: 1,
              left: '분모 조건과 식의 변형을 함께 봐.',
              right: '① x≠−2야.\n'
                  '② 양변에 x+2를 곱하면 x+4=2(x+2)=2x+4야.\n'
                  '③ x=0이고, 분모는 2라서 허용돼.',
            ),
          ],
        'M-EQ-08' => [
            _ex(
              type: 'ax+by=c, dx+ey=f',
              stem: '연립방정식 x+y=5, x−y=1의 해는?',
              options: ['(3, 2)', '(2, 3)', '(4, 1)', '(1, 4)'],
              correctIndex: 0,
              left: '두 식을 더해 y를 없애.',
              right: '① 두 식을 더하면 2x=6이야.\n'
                  '② x=3을 첫째 식에 넣으면 y=2야.\n'
                  '③ (3, 2)를 두 식에 넣으면 3+2=5, 3−2=1로 맞아.',
            ),
          ],
        'M-EQ-09' => [
            _ex(
              type: 'k(x+y)=c, x−y=d',
              stem: '2(x+y)=10, x−y=1의 해는?',
              options: ['(3, 2)', '(2, 3)', '(4, 1)', '(1, 4)'],
              correctIndex: 0,
              left: '먼저 괄호를 나누거나 펼쳐.',
              right: '① 첫째 식을 2로 나누면 x+y=5야.\n'
                  '② x+y=5와 x−y=1을 더하면 2x=6이야.\n'
                  '③ x=3, y=2야.',
            ),
            _ex(
              type: 'k(x−y)=c, x+y=d',
              stem: '2(x−y)=4, x+y=4의 해는?',
              options: ['(3, 1)', '(1, 3)', '(2, 2)', '(4, 0)'],
              correctIndex: 0,
              left: '첫째 식을 먼저 정리해.',
              right: '① 첫째 식을 2로 나누면 x−y=2야.\n'
                  '② x−y=2와 x+y=4를 더하면 2x=6이야.\n'
                  '③ x=3, y=1이야.',
            ),
            _ex(
              type: '2(x+y)+y=c, x−2y=d',
              stem: '2(x+y)+y=14, x−2y=0의 해는?',
              options: ['(4, 2)', '(2, 4)', '(3, 1)', '(5, 2)'],
              correctIndex: 0,
              left: '분배한 뒤 표준 연립으로 바꿔.',
              right: '① 2x+3y=14, x−2y=0이야.\n'
                  '② 둘째 식에서 x=2y야.\n'
                  '③ 대입하면 4y+3y=14라서 y=2, x=4야.',
            ),
          ],
        'M-EQ-10' => [
            _ex(
              type: 'x÷2+y÷2=s, x−y=d',
              stem: '(x)/(2)+(y)/(2)=3, x−y=2의 해는?',
              options: ['(4, 2)', '(2, 4)', '(3, 1)', '(5, 3)'],
              correctIndex: 0,
              left: '첫째 식 전체에 2를 곱해.',
              right: '① x+y=6, x−y=2가 돼.\n'
                  '② 두 식을 더하면 2x=8이야.\n'
                  '③ x=4, y=2야.',
            ),
            _ex(
              type: 'x÷2+y÷3=s, x−y=d',
              stem: '(x)/(2)+(y)/(3)=5, x−y=0의 해는?',
              options: ['(6, 6)', '(3, 3)', '(5, 5)', '(9, 9)'],
              correctIndex: 0,
              left: '분모 2와 3의 최소공배수 6을 곱해.',
              right: '① 3x+2y=30, x−y=0이야.\n'
                  '② x=y이므로 5x=30이야.\n'
                  '③ x=6, y=6이야.',
            ),
          ],
        'M-EQ-11' => [
            _ex(
              type: '−k(x+m)=c',
              stem: '−3(x+2)=−15의 해는?',
              options: ['−7', '−3', '3', '7'],
              correctIndex: 2,
              left: '음수를 포함해 분배한 뒤 풀어.',
              right: '① −3x−6=−15야.\n② 양변에 6을 더하면 −3x=−9야.\n③ −3으로 나누면 x=3이야.',
            ),
            _ex(
              type: '−k(x−m)=c',
              stem: '−4(x−3)=8의 해는?',
              options: ['−1', '1', '3', '5'],
              correctIndex: 1,
              left: '분배하고 상수를 옮겨.',
              right: '① −4x+12=8이야.\n② 양변에서 12를 빼면 −4x=−4야.\n③ x=1이야.',
            ),
            _ex(
              type: '−(x+m)=c',
              stem: '−(x−4)=6의 해는?',
              options: ['−2', '2', '4', '10'],
              correctIndex: 0,
              left: '괄호 안의 −도 부호를 바꿔.',
              right: '① −x+4=6이야.\n② 양변에서 4를 빼면 −x=2야.\n③ 양변을 −1로 나누면 x=−2야.',
            ),
            _ex(
              type: '−k(ax+b)=c',
              stem: '−2(3x+1)=−14의 해는?',
              options: ['1', '2', '3', '7'],
              correctIndex: 1,
              left: '먼저 −2를 두 항에 곱해.',
              right: '① −6x−2=−14야.\n② 양변에 2를 더하면 −6x=−12야.\n③ −6으로 나누면 x=2야.',
            ),
          ],
        'M-EQ-12' => [
            _ex(
              type: '좌변 값 계산',
              stem: '3x+4=13에서 x=3일 때 좌변의 값은?',
              options: ['3', '4', '13', '17'],
              correctIndex: 2,
              left: 'x=3을 원래 식에 넣어.',
              right: '3×3+4=9+4=13이야. 우변과 같으므로 해가 맞아.',
            ),
            _ex(
              type: '참·거짓 판정',
              stem: '5x−2=18에서 x=4는 해가 맞을까?',
              options: ['참', '거짓', '판단 불가', '둘 다 가능'],
              correctIndex: 0,
              left: '좌변과 우변을 각각 계산해.',
              right: '5×4−2=20−2=18이야. 우변과 같으므로 참이야.',
            ),
            _ex(
              type: '올바른 해 고르기',
              stem: '4x+1=13의 해로 알맞은 것은?',
              options: ['x=3', 'x=2', 'x=4', 'x=5'],
              correctIndex: 0,
              left: '각 보기를 원래 식에 대입해.',
              right: '4x=12이므로 x=3이야. 따라서 정답은 x=3이야.',
            ),
          ],
        'M-EQ-13' => [
            _ex(
              type: '배수와 덧셈',
              stem: '어떤 수의 3배에 2를 더하면 17이야. 어떤 수일까?',
              options: ['4', '5', '6', '7'],
              correctIndex: 1,
              left: '말을 식으로 옮겨.',
              right: '① 3x+2=17이야.\n② 3x=15이므로 x=5야.\n③ 5×3+2=17로 검산돼.',
            ),
            _ex(
              type: '배수와 뺄셈',
              stem: '어떤 수의 4배에서 3을 빼면 13이야. 어떤 수일까?',
              options: ['3', '4', '5', '6'],
              correctIndex: 1,
              left: '배수에서 빼는 식을 세워.',
              right: '4x−3=13이야. 양변에 3을 더하면 4x=16이므로 x=4야.',
            ),
            _ex(
              type: '어떤 수에 덧셈',
              stem: '어떤 수에 6을 더하면 10이야. 어떤 수일까?',
              options: ['2', '3', '4', '6'],
              correctIndex: 2,
              left: 'x+6=10으로 옮겨.',
              right: '양변에서 6을 빼면 x=4야.',
            ),
            _ex(
              type: '괄호가 있는 배수',
              stem: '어떤 수에 3을 더한 값의 2배가 14야. 어떤 수일까?',
              options: ['3', '4', '5', '7'],
              correctIndex: 1,
              left: '더한 값을 먼저 괄호로 묶어.',
              right: '2(x+3)=14야. 양변을 2로 나누면 x+3=7, 따라서 x=4야.',
            ),
            _ex(
              type: '연속하는 두 자연수',
              stem: '연속하는 두 자연수의 합이 25일 때 작은 수는?',
              options: ['11', '12', '13', '14'],
              correctIndex: 1,
              left: '작은 수를 x로 둬.',
              right: 'x+(x+1)=25야. 2x=24이므로 x=12야.',
            ),
            _ex(
              type: '합과 차',
              stem: '두 수의 합이 18이고 차가 4일 때 큰 수는?',
              options: ['7', '9', '11', '13'],
              correctIndex: 2,
              left: '큰 수와 작은 수를 각각 x, y로 둬.',
              right: '① x+y=18, x−y=4야.\n② 두 식을 더하면 2x=22야.\n③ 큰 수는 x=11이야.',
            ),
            _ex(
              type: '가격과 개수',
              stem: '한 개에 300원인 물건을 1,500원어치 샀어. 몇 개일까?',
              options: ['3개', '4개', '5개', '6개'],
              correctIndex: 2,
              left: '가격×개수=전체 금액이야.',
              right: '300x=1500이므로 양변을 300으로 나누면 x=5야.',
            ),
            _ex(
              type: '거리·속력',
              stem: '시속 4km로 20km를 가는 데 걸리는 시간은?',
              options: ['3시간', '4시간', '5시간', '6시간'],
              correctIndex: 2,
              left: '거리=속력×시간으로 식을 세워.',
              right: '4x=20이야. 양변을 4로 나누면 x=5시간이야.',
            ),
            _ex(
              type: '농도',
              stem: '10% 소금물 200g에 물을 xg 넣어 5% 소금물이 됐어. x는?',
              options: ['100g', '150g', '200g', '250g'],
              correctIndex: 2,
              left: '소금의 양은 그대로야.',
              right: '200×0.1=(200+x)×0.05야. 양변을 정리하면 x=200g이야.',
            ),
            _ex(
              type: '일',
              stem: 'A는 하루에 3개, B는 하루에 2개를 해. 둘이 함께 20개를 하려면 며칠이 걸릴까?',
              options: ['2일', '3일', '4일', '5일'],
              correctIndex: 2,
              left: '두 사람의 하루 작업량을 먼저 더해.',
              right: '하루에 3+2=5개를 하므로 5x=20이야. x=4일이야.',
            ),
            _ex(
              type: '나이',
              stem: '누나가 동생보다 4살 많고 두 사람의 나이 합이 24살이야. 동생의 나이는?',
              options: ['8살', '10살', '12살', '14살'],
              correctIndex: 1,
              left: '동생을 x살로 두고 누나를 x+4살로 나타내.',
              right: 'x+(x+4)=24야. 2x=20이므로 동생은 10살이야.',
            ),
          ],
        'M-EQ-14' => [
            _ex(
              type: '모든 수인 해',
              stem: '2x+3=2x+3의 해는?',
              options: ['x=0', 'x=3', '모든 수', '해 없음'],
              correctIndex: 2,
              left: 'x항을 없애고 남는 식을 봐.',
              right: '양변에서 2x+3을 빼면 0=0이야. 어떤 수를 넣어도 참이므로 모든 수가 해가 돼.',
            ),
            _ex(
              type: '해가 없는 식',
              stem: '2x+3=2x+5의 해는?',
              options: ['x=0', 'x=1', '모든 수', '해 없음'],
              correctIndex: 3,
              left: 'x항을 없애고 모순을 확인해.',
              right: '양변에서 2x를 빼면 3=5야. 항상 거짓이므로 해가 없어.',
            ),
          ],
        'M-EQ-15' => [
            _ex(
              type: 'a:b=c:x',
              stem: '2:3=4:x에서 x의 값은?',
              options: ['4', '6', '8', '12'],
              correctIndex: 1,
              left: '외항과 내항을 곱해.',
              right: '2x=3×4=12이므로 x=6이야.',
            ),
            _ex(
              type: 'a:x=b:c',
              stem: '3:x=6:10에서 x의 값은?',
              options: ['3', '5', '6', '10'],
              correctIndex: 1,
              left: '3×10=x×6이야.',
              right: '30=6x이므로 x=5야.',
            ),
            _ex(
              type: 'x:a=b:c',
              stem: 'x:4=3:2에서 x의 값은?',
              options: ['4', '6', '8', '12'],
              correctIndex: 1,
              left: 'x×2=4×3이야.',
              right: '2x=12이므로 x=6이야.',
            ),
            _ex(
              type: '분수 비례식',
              stem: '(3)/(5)=(6)/(x)에서 x의 값은?',
              options: ['8', '10', '12', '15'],
              correctIndex: 1,
              left: '분수도 교차곱으로 바꿔.',
              right: '3x=5×6=30이므로 x=10이야. x=0은 분모가 되므로 제외해.',
            ),
          ],
        'M-EQ-16' => [
            _ex(
              type: 'x+y=s, x−y=d',
              stem: '연립방정식 x+y=5, x−y=1의 해는?',
              options: ['(3, 2)', '(2, 3)', '(4, 1)', '(1, 4)'],
              correctIndex: 0,
              left: '두 식을 더해 y를 없애.',
              right: '① 더하면 2x=6이야.\n② x=3을 첫째 식에 넣으면 y=2야.\n③ 두 식에 넣어도 모두 참이야.',
            ),
            _ex(
              type: 'ax+b₁y=c₁, ax+b₂y=c₂',
              stem: '연립방정식 2x+3y=13, 2x+y=7의 해는?',
              options: ['(1, 4)', '(2, 3)', '(3, 2)', '(4, 1)'],
              correctIndex: 1,
              left: 'x의 계수가 같으니 빼서 x를 없애.',
              right: '① 첫째에서 둘째를 빼면 2y=6이야.\n② y=3을 둘째 식에 넣으면 2x+3=7이므로 x=2야.\n③ 해는 (2, 3)이야.',
            ),
            _ex(
              type: 'a₁x+by=c₁, a₂x−by=c₂',
              stem: '연립방정식 2x+y=7, 3x−y=3의 해는?',
              options: ['(1, 5)', '(2, 3)', '(3, 1)', '(4, −1)'],
              correctIndex: 1,
              left: 'y의 계수가 반대이니 더해.',
              right: '① 더하면 5x=10이야.\n② x=2를 첫째 식에 넣으면 y=3이야.\n③ 해는 (2, 3)이야.',
            ),
          ],
        'M-EQ-17' => [
            _ex(
              type: 'y=mx+k, ax+by=c',
              stem: '연립방정식 y=x+1, 2x+y=7의 해는?',
              options: ['(1, 2)', '(2, 3)', '(3, 4)', '(4, 5)'],
              correctIndex: 1,
              left: 'y=x+1을 둘째 식에 넣어.',
              right: '① 2x+(x+1)=7이야.\n② 3x=6이므로 x=2야.\n③ y=x+1=3이므로 해는 (2, 3)이야.',
            ),
            _ex(
              type: 'x=my+k, ax+by=c',
              stem: '연립방정식 x=2y+1, x+y=7의 해는?',
              options: ['(3, 4)', '(4, 3)', '(5, 2)', '(6, 1)'],
              correctIndex: 2,
              left: 'x=2y+1을 둘째 식에 넣어.',
              right: '① 2y+1+y=7이야.\n② 3y=6이므로 y=2야.\n③ x=2×2+1=5이므로 해는 (5, 2)야.',
            ),
            _ex(
              type: 'x+y=s, ax−y=d',
              stem: '연립방정식 x+y=9, 2x−y=6의 해는?',
              options: ['(4, 5)', '(5, 4)', '(6, 3)', '(7, 2)'],
              correctIndex: 1,
              left: '첫째 식에서 x=9−y로 나타내.',
              right: '① x=9−y를 둘째 식에 넣으면 2(9−y)−y=6이야.\n② 18−3y=6이므로 y=4야.\n③ x=5이므로 해는 (5, 4)야.',
            ),
          ],
        'M-EQ-18' => [
            _ex(
              type: '|x−a|=b (b>0)',
              stem: '|x−3|=5의 해는?',
              options: ['x=−2 또는 x=8', 'x=5', 'x=3', '해 없음'],
              correctIndex: 0,
              left: '절댓값 안을 5와 −5로 나눠.',
              right: '① x−3=5 또는 x−3=−5야.\n② 따라서 x=−2 또는 x=8이야.',
            ),
            _ex(
              type: '|x−a|=0',
              stem: '|x−4|=0의 해는?',
              options: ['x=−4', 'x=0', 'x=4', '해 없음'],
              correctIndex: 2,
              left: '절댓값이 0이면 안쪽도 0이야.',
              right: 'x−4=0이므로 x=4야. 절댓값이 0일 때는 해가 하나만 나와.',
            ),
            _ex(
              type: '|x−a|=b (b<0)',
              stem: '|x+2|=−3의 해는?',
              options: ['x=1', 'x=−5', 'x=1 또는 x=−5', '해 없음'],
              correctIndex: 3,
              left: '절댓값은 항상 0 이상이야.',
              right: '절댓값이 음수 −3과 같을 수는 없어. 따라서 해가 없어.',
            ),
            _ex(
              type: '|ax+b|=c',
              stem: '|2x−4|=6의 해는?',
              options: ['x=−1 또는 x=5', 'x=1 또는 x=5', 'x=−1', '해 없음'],
              correctIndex: 0,
              left: '안쪽을 6과 −6으로 나눠 풀어.',
              right: '① 2x−4=6 또는 2x−4=−6이야.\n② 각각 풀면 x=5 또는 x=−1이야.\n③ 작은 수부터 쓰면 x=−1 또는 x=5야.',
            ),
            _ex(
              type: '|x−a|=|x−b|',
              stem: '|x−1|=|x−5|의 해는?',
              options: ['x=1', 'x=3', 'x=5', '해 없음'],
              correctIndex: 1,
              left: '두 점에서 같은 거리를 찾는 문제야.',
              right: '1과 5의 가운데가 3이야. 실제로 |3−1|=|3−5|=2이므로 x=3이야.',
            ),
          ],
        'M-INEQ-01' => [
            _ex(
              type: 'x>c의 뜻',
              stem: 'x>3의 뜻으로 알맞은 것은?',
              options: ['x는 3보다 작아', 'x는 3보다 커', 'x는 3과 같아', 'x는 3 이하야'],
              correctIndex: 1,
              left: '>는 큰 쪽을 가리켜.',
              right: 'x>3은 x가 3보다 큰 수라는 뜻이야. 예를 들면 4, 5가 해가 돼.',
            ),
            _ex(
              type: 'x≤c의 뜻',
              stem: 'x≤−2의 뜻으로 알맞은 것은?',
              options: ['x는 −2보다 커', 'x는 −2 미만이야', 'x는 −2와 달라', 'x는 −2 이하야'],
              correctIndex: 3,
              left: '≤는 작거나 같은 쪽이야.',
              right: 'x≤−2는 x가 −2보다 작거나 같은 수라는 뜻이야. −2도 포함해.',
            ),
          ],
        'M-INEQ-02' => [
            _ex(
              type: '열린 동그라미·오른쪽',
              stem: '수직선에서 2에 열린 동그라미를 그리고 오른쪽을 칠한 뜻은?',
              options: ['x>2', 'x≥2', 'x<2', 'x≤2'],
              correctIndex: 0,
              left: '열림은 제외, 오른쪽은 큰 수야.',
              right: '열린 동그라미라서 2는 제외하고, 오른쪽이라 2보다 큰 수를 나타내. 따라서 x>2야.',
            ),
            _ex(
              type: '닫힌 동그라미·왼쪽',
              stem: '수직선에서 −1에 닫힌 동그라미를 그리고 왼쪽을 칠한 뜻은?',
              options: ['x>−1', 'x≥−1', 'x<−1', 'x≤−1'],
              correctIndex: 3,
              left: '닫힘은 포함, 왼쪽은 작은 수야.',
              right: '닫힌 동그라미라서 −1을 포함하고, 왼쪽이라 −1보다 작은 수를 나타내. 따라서 x≤−1이야.',
            ),
          ],
        'M-INEQ-03' => [
            _ex(
              type: 'x+a>b',
              stem: '부등식 x+3>7의 해는?',
              options: ['x>4', 'x<4', 'x≥4', 'x≤4'],
              correctIndex: 0,
              left: '양변에서 3을 빼.',
              right: '① 양변에서 3을 빼면 x>4야.\n② 4는 포함되지 않고, 5 같은 수가 해가 돼.',
            ),
          ],
        'M-INEQ-04' => [
            _ex(
              type: 'ax<c (a>0)',
              stem: '부등식 2x<8의 해는?',
              options: ['x>4', 'x<4', 'x≥4', 'x≤4'],
              correctIndex: 1,
              left: '양수 2로 양변을 나눠.',
              right: '양변을 2로 나누면 x<4야. 나누는 수가 양수라 부등호 방향은 그대로야.',
            ),
          ],
        'M-INEQ-05' => [
            _ex(
              type: 'ax<c (a<0)',
              stem: '부등식 −2x<6의 해는?',
              options: ['x>−3', 'x<−3', 'x≥−3', 'x≤−3'],
              correctIndex: 0,
              left: '음수 −2로 양변을 나눠.',
              right: '양변을 −2로 나누면 x>−3이야. 음수로 나눴으므로 부등호 방향을 뒤집어야 해.',
            ),
          ],
        'M-INEQ-06' => [
            _ex(
              type: 'x+a≥b',
              stem: '부등식 x−4≥1의 해는?',
              options: ['x≥5', 'x≤5', 'x>−3', 'x<−3'],
              correctIndex: 0,
              left: '양변에 4를 더해.',
              right: '① 양변에 4를 더하면 x≥5야.\n② 5는 포함되고, 6 같은 수도 해가 돼.',
            ),
          ],
        'M-INEQ-07' => [
            _ex(
              type: 'ax≥b',
              stem: '부등식 −4x≥8의 해는?',
              options: ['x≥−2', 'x≤−2', 'x≥2', 'x≤2'],
              correctIndex: 1,
              left: '음수 계수로 나눌 때 뒤집어.',
              right: '양변을 −4로 나누면 x≤−2야. 음수로 나눴으므로 ≥가 ≤로 바뀌어.',
            ),
          ],
        'M-INEQ-08' => [
            _ex(
              type: 'ax+b>c',
              stem: '부등식 2x−3≥5의 해는?',
              options: ['x≥4', 'x≤4', 'x>1', 'x<1'],
              correctIndex: 0,
              left: '상수를 옮긴 뒤 양수 계수로 나눠.',
              right: '① 양변에 3을 더하면 2x≥8이야.\n② 2로 나누면 x≥4야.',
            ),
          ],
        'M-INEQ-09' => [
            _ex(
              type: 'ax+b>cx+d',
              stem: '부등식 3x+1>x+7의 해는?',
              options: ['x>3', 'x<3', 'x≥3', 'x≤3'],
              correctIndex: 0,
              left: 'x항을 왼쪽에 모아.',
              right: '① 양변에서 x와 1을 빼면 2x>6이야.\n② 2로 나누면 x>3이야. 경계 3은 포함하지 않아.',
            ),
          ],
        'M-INEQ-10' => [
            _ex(
              type: 'a(x+b)<c',
              stem: '부등식 2(x−1)<8의 해는?',
              options: ['x<5', 'x>5', 'x≤4', 'x≥4'],
              correctIndex: 0,
              left: '양수 2로 나눈 뒤 상수를 옮겨.',
              right: '① 양변을 2로 나누면 x−1<4야.\n② 양변에 1을 더하면 x<5야.',
            ),
          ],
        'M-INEQ-11' => [
            _ex(
              type: 'x÷a+b≥c',
              stem: '(x)/(2)+1≥4의 해는?',
              options: ['x≥6', 'x≤6', 'x>3', 'x<3'],
              correctIndex: 0,
              left: '양변에서 1을 빼고 분모를 없애.',
              right: '① (x)/(2)≥3이야.\n② 양변에 양수 2를 곱하면 x≥6이야. 부등호 방향은 그대로야.',
            ),
          ],
        'M-INEQ-12' => [
            _ex(
              type: 'x≥c → 수직선',
              stem: 'x≥4의 해를 수직선으로 나타낸 것은?',
              options: ['4 열린 동그라미, 오른쪽', '4 닫힌 동그라미, 오른쪽', '4 열린 동그라미, 왼쪽', '4 닫힌 동그라미, 왼쪽'],
              correctIndex: 1,
              left: '≥는 끝점을 포함하고 큰 쪽이야.',
              right: '4를 포함하므로 닫힌 동그라미를 찍고, 큰 수가 있는 오른쪽을 칠해.',
            ),
            _ex(
              type: 'x<c → 수직선',
              stem: 'x<−3의 해를 수직선으로 나타낸 것은?',
              options: ['−3 닫힌 동그라미, 오른쪽', '−3 열린 동그라미, 오른쪽', '−3 열린 동그라미, 왼쪽', '−3 닫힌 동그라미, 왼쪽'],
              correctIndex: 2,
              left: '<는 끝점을 빼고 작은 쪽이야.',
              right: '−3은 포함하지 않으므로 열린 동그라미, 작은 수가 있는 왼쪽을 칠해.',
            ),
          ],
        'M-INEQ-13' => [
            _ex(
              type: '닫힌·왼쪽',
              stem: '수직선에서 5에 닫힌 동그라미를 그리고 왼쪽을 칠한 식은?',
              options: ['x>5', 'x≥5', 'x<5', 'x≤5'],
              correctIndex: 3,
              left: '닫힘과 왼쪽을 각각 읽어.',
              right: '닫힌 동그라미는 5를 포함하고, 왼쪽은 5보다 작은 수야. 따라서 x≤5야.',
            ),
            _ex(
              type: '열린·오른쪽',
              stem: '수직선에서 −2에 열린 동그라미를 그리고 오른쪽을 칠한 식은?',
              options: ['x>−2', 'x≥−2', 'x<−2', 'x≤−2'],
              correctIndex: 0,
              left: '열림은 제외하고 오른쪽은 큰 쪽이야.',
              right: '−2를 제외하면서 −2보다 큰 쪽이므로 x>−2야.',
            ),
          ],
        'M-INEQ-14' => [
            _ex(
              type: 'a<x≤b의 정수 개수',
              stem: '1<x≤4를 만족하는 정수 x의 개수는?',
              options: ['2개', '3개', '4개', '5개'],
              correctIndex: 1,
              left: '정수를 직접 나열해.',
              right: '1보다 크고 4 이하인 정수는 2, 3, 4야. 따라서 3개야.',
            ),
          ],
        'M-INEQ-15' => [
            _ex(
              type: 'x<c의 최대 정수',
              stem: 'x<5를 만족하는 가장 큰 정수는?',
              options: ['3', '4', '5', '6'],
              correctIndex: 1,
              left: '열린 끝 바로 안쪽의 정수를 찾아.',
              right: '5는 포함되지 않으므로 그보다 작은 정수 중 가장 큰 4가 답이야.',
            ),
            _ex(
              type: 'x>c의 최소 정수',
              stem: 'x>−2를 만족하는 가장 작은 정수는?',
              options: ['−3', '−2', '−1', '0'],
              correctIndex: 2,
              left: '−2는 제외하고 바로 큰 정수를 찾아.',
              right: '−2보다 큰 정수 중 가장 작은 수는 −1이야.',
            ),
          ],
        'M-INEQ-16' => [
            _ex(
              type: '단가와 예산',
              stem: '한 개에 200원인 물건을 예산 1,000원 이하로 살 때 최대 몇 개일까?',
              options: ['3개', '4개', '5개', '6개'],
              correctIndex: 2,
              left: '가격×개수≤예산으로 세워.',
              right: '① 200x≤1000이야.\n② 양변을 200으로 나누면 x≤5야.\n③ 개수는 정수라 최대 5개야.',
            ),
          ],
        'M-INEQ-17' => [
            _ex(
              type: '고정비와 초과 조건',
              stem: '기본요금 1,000원에 1개당 2,000원이 더해져. 총액이 7,000원보다 크려면 최소 몇 개가 필요할까?',
              options: ['3개', '4개', '5개', '6개'],
              correctIndex: 1,
              left: '고정비와 단가를 함께 식으로 써.',
              right: '① 1000+2000x>7000이야.\n② 2000x>6000이므로 x>3이야.\n③ 최소 정수는 4개야.',
            ),
          ],
        'M-INEQ-18' => [
            _ex(
              type: '|x−a|<b',
              stem: '|x−2|<3의 해는?',
              options: ['−1<x<5', 'x<−1 또는 x>5', '−1≤x≤5', 'x≤−1 또는 x≥5'],
              correctIndex: 0,
              left: '거리가 작으면 중심 안쪽이야.',
              right: '−3<x−2<3을 정리하면 −1<x<5야. 끝점은 포함하지 않아.',
            ),
            _ex(
              type: '|x−a|≤b',
              stem: '|x−2|≤3의 해는?',
              options: ['−1≤x≤5', '−1<x<5', 'x<−1 또는 x>5', 'x≤−1 또는 x≥5'],
              correctIndex: 0,
              left: '≤는 안쪽 끝점을 포함해.',
              right: '−3≤x−2≤3을 정리하면 −1≤x≤5야.',
            ),
            _ex(
              type: '|x−a|>b',
              stem: '|x−2|>3의 해는?',
              options: ['x<−1 또는 x>5', '−1<x<5', 'x≤−1 또는 x≥5', '−1≤x≤5'],
              correctIndex: 0,
              left: '거리가 크면 바깥 두 쪽이야.',
              right: 'x−2<−3 또는 x−2>3이므로 x<−1 또는 x>5야. 끝점은 제외해.',
            ),
            _ex(
              type: '|x−a|≥b',
              stem: '|x−2|≥3의 해는?',
              options: ['x≤−1 또는 x≥5', 'x<−1 또는 x>5', '−1≤x≤5', '−1<x<5'],
              correctIndex: 0,
              left: '≥는 바깥 끝점을 포함해.',
              right: 'x−2≤−3 또는 x−2≥3이므로 x≤−1 또는 x≥5야.',
            ),
          ],
        'M-INEQ-19' => [
            _ex(
              type: 'a<x<b',
              stem: '−1<x<4와 같은 뜻인 연립부등식은?',
              options: ['x>−1 그리고 x<4', 'x<−1 그리고 x>4', 'x>−1 또는 x<4', 'x≤−1 또는 x≥4'],
              correctIndex: 0,
              left: '가운데 구간은 두 조건을 동시에 만족해.',
              right: '−1보다 크고 4보다 작아야 하므로 x>−1 그리고 x<4야.',
            ),
            _ex(
              type: 'x>a, x≤b',
              stem: '연립부등식 x>1, x≤4의 해는?',
              options: ['1<x≤4', '1≤x<4', 'x≤1 또는 x>4', 'x≥4'],
              correctIndex: 0,
              left: '두 해 구간의 겹치는 부분을 찾아.',
              right: '두 조건을 동시에 만족하는 부분은 1<x≤4야.',
            ),
            _ex(
              type: '|2x−s|≥d',
              stem: '|2x−6|≥2의 해는?',
              options: ['x≤2 또는 x≥4', '2≤x≤4', '2<x<4', 'x≥2 그리고 x≤4'],
              correctIndex: 0,
              left: '절댓값 부등식을 두 바깥 조건으로 나눠.',
              right: '2x−6≤−2 또는 2x−6≥2야. 정리하면 x≤2 또는 x≥4야.',
            ),
            _ex(
              type: '두 조건의 교집합',
              stem: '연립부등식 x+1>4, 2x≤10의 해는?',
              options: ['3<x≤5', '3≤x<5', 'x≤3', 'x>5'],
              correctIndex: 0,
              left: '각 식을 푼 뒤 겹쳐.',
              right: '① x>3이야. ② x≤5야. 동시에 만족하면 3<x≤5야.',
            ),
          ],
        _ => const <String>[],
      };

  static List<String> _withConceptAndExamples(
    String levelId,
    List<String> pages,
  ) {
    if (!exampleTypes.containsKey(levelId)) return pages;
    return <String>[...
      pages,
      _conceptCheck(levelId),
      _conceptOx(levelId),
      _exHeader(levelId),
      ..._examplesFor(levelId),
    ];
  }

  static bool hasTheory(String levelId) {
    if (MiddleQuadraticEquationTheoryPages.hasTheory(levelId)) return true;
    if (levelId.startsWith('M-EQ-')) {
      final n = int.tryParse(levelId.substring(5));
      return n != null && n >= 1 && n <= 18;
    }
    if (levelId.startsWith('M-INEQ-')) {
      final n = int.tryParse(levelId.substring(7));
      return n != null && n >= 1 && n <= 19;
    }
    return false;
  }

  static String headerTitle(String levelId) {
    if (MiddleQuadraticEquationTheoryPages.hasTheory(levelId)) {
      return MiddleQuadraticEquationTheoryPages.headerTitle(levelId);
    }
    return switch (levelId) {
      'M-EQ-01' => '일차방정식 — x계수 없음',
      'M-EQ-02' => '일차방정식 — x계수 있음',
      'M-EQ-04' => '일차방정식 — 분배법칙',
      'M-EQ-11' => '일차방정식 — 괄호 앞 −상수',
      'M-EQ-03' => '일차방정식 — x항 양변',
      'M-EQ-05' => '일차방정식 — 분수·소수',
      'M-EQ-06' => '일차방정식 — 분자 다항',
      'M-EQ-07' => '일차방정식 — 분모 다항',
      'M-EQ-18' => '일차방정식 — 절댓값 일차방정식',
      'M-EQ-08' => '일차방정식 — 연립 1 (기본)',
      'M-EQ-16' => '일차방정식 — 연립 가감법',
      'M-EQ-17' => '일차방정식 — 연립 대입법',
      'M-EQ-09' => '일차방정식 — 연립 2 (괄호)',
      'M-EQ-10' => '일차방정식 — 연립 3 (분수)',
      'M-EQ-12' => '일차방정식 — 해 검산',
      'M-EQ-13' => '일차방정식 — 문장제',
      'M-EQ-14' => '일차방정식 — 특수해(무해·항등)',
      'M-EQ-15' => '일차방정식 — 비례식 방정식',
      'M-INEQ-01' => '부등식 — 부등호의 의미',
      'M-INEQ-02' => '부등식 — 수직선에서 해 읽기',
      'M-INEQ-03' => '부등식 — 양변 더하기·빼기',
      'M-INEQ-04' => '부등식 — 양수 곱·나누기',
      'M-INEQ-05' => '부등식 — 음수 곱·나누기',
      'M-INEQ-06' => '부등식 — x+a>b',
      'M-INEQ-07' => '부등식 — ax>b',
      'M-INEQ-08' => '부등식 — ax+b>c',
      'M-INEQ-09' => '부등식 — 양변 x',
      'M-INEQ-10' => '부등식 — 괄호',
      'M-INEQ-11' => '부등식 — 분수',
      'M-INEQ-12' => '부등식 — 해를 수직선으로',
      'M-INEQ-13' => '부등식 — 수직선 보고 식',
      'M-INEQ-18' => '부등식 — 절댓값 부등식',
      'M-INEQ-19' => '부등식 — 연립부등식',
      'M-INEQ-14' => '부등식 — 정수해의 개수',
      'M-INEQ-15' => '부등식 — 가장 큰·작은 정수해',
      'M-INEQ-16' => '부등식 — 최소·최대 조건',
      'M-INEQ-17' => '부등식 — 가격·개수 조건',
      _ => '개념 정리',
    };
  }

  static List<String> pagesFor(String levelId) {
    if (MiddleQuadraticEquationTheoryPages.hasTheory(levelId)) {
      return MiddleQuadraticEquationTheoryPages.pagesFor(levelId);
    }
    return switch (levelId) {
      'M-EQ-01' => _withConceptAndExamples('M-EQ-01', eq01),
      'M-EQ-02' => _withConceptAndExamples('M-EQ-02', eq02),
      'M-EQ-04' => _withConceptAndExamples('M-EQ-04', eq04),
      'M-EQ-11' => _withConceptAndExamples('M-EQ-11', eq11),
      'M-EQ-03' => _withConceptAndExamples('M-EQ-03', eq03),
      'M-EQ-05' => _withConceptAndExamples('M-EQ-05', eq05),
      'M-EQ-06' => _withConceptAndExamples('M-EQ-06', eq06),
      'M-EQ-07' => _withConceptAndExamples('M-EQ-07', eq07),
      'M-EQ-18' => _withConceptAndExamples('M-EQ-18', eq18),
      'M-EQ-08' => _withConceptAndExamples('M-EQ-08', eq08),
      'M-EQ-16' => _withConceptAndExamples('M-EQ-16', eq16),
      'M-EQ-17' => _withConceptAndExamples('M-EQ-17', eq17),
      'M-EQ-09' => _withConceptAndExamples('M-EQ-09', eq09),
      'M-EQ-10' => _withConceptAndExamples('M-EQ-10', eq10),
      'M-EQ-12' => _withConceptAndExamples('M-EQ-12', eq12),
      'M-EQ-13' => _withConceptAndExamples('M-EQ-13', eq13),
      'M-EQ-14' => _withConceptAndExamples('M-EQ-14', eq14),
      'M-EQ-15' => _withConceptAndExamples('M-EQ-15', eq15),
      'M-INEQ-01' => _withConceptAndExamples('M-INEQ-01', ineq01),
      'M-INEQ-02' => _withConceptAndExamples('M-INEQ-02', ineq02),
      'M-INEQ-03' => _withConceptAndExamples('M-INEQ-03', ineq03),
      'M-INEQ-04' => _withConceptAndExamples('M-INEQ-04', ineq04),
      'M-INEQ-05' => _withConceptAndExamples('M-INEQ-05', ineq05),
      'M-INEQ-06' => _withConceptAndExamples('M-INEQ-06', ineq06),
      'M-INEQ-07' => _withConceptAndExamples('M-INEQ-07', ineq07),
      'M-INEQ-08' => _withConceptAndExamples('M-INEQ-08', ineq08),
      'M-INEQ-09' => _withConceptAndExamples('M-INEQ-09', ineq09),
      'M-INEQ-10' => _withConceptAndExamples('M-INEQ-10', ineq10),
      'M-INEQ-11' => _withConceptAndExamples('M-INEQ-11', ineq11),
      'M-INEQ-12' => _withConceptAndExamples('M-INEQ-12', ineq12),
      'M-INEQ-13' => _withConceptAndExamples('M-INEQ-13', ineq13),
      'M-INEQ-18' => _withConceptAndExamples('M-INEQ-18', ineq18),
      'M-INEQ-19' => _withConceptAndExamples('M-INEQ-19', ineq19),
      'M-INEQ-14' => _withConceptAndExamples('M-INEQ-14', ineq14),
      'M-INEQ-15' => _withConceptAndExamples('M-INEQ-15', ineq15),
      'M-INEQ-16' => _withConceptAndExamples('M-INEQ-16', ineq16),
      'M-INEQ-17' => _withConceptAndExamples('M-INEQ-17', ineq17),
      _ => const [],
    };
  }

  // ═══════════════════════════════════════════════════════════
  // M-EQ-01 일차방정식 — x계수 없음
  // ═══════════════════════════════════════════════════════════

  static final eq01 = <String>[
    d(
      '【1. 시작】\n'
          '방정식 = \'저울 균형\'\n'
          '등식: 좌 = 우 (참)\n'
          '지금: x + a = b,  x − a = b\n'
          '한 줄: 저울을 맞추는 x를 찾는다',
      '방정식은 “어떤 수를 넣으면 등식이 참이 되나”를 묻는 말이야. 저울 양쪽에 같은 무게가 있으면 수평이 돼. 그 수평을 만드는 수가 x야.\n'
          '\n'
          '대화. “방정식이 뭐야?”\n'
          '— 저울이 평형을 이루게 하는 수를 찾는 일이야. 공식을 외우기 전에, 묻는 말이 그거야.\n'
          '\n'
          '구하는 값: 저울을 맞추는 x.',
    ),
    d(
      '【2. 정의 · 왜 양변에 같은 일인가】\n'
          '양변에 같은 연산을 하면\n'
          '등식은 참을 유지\n'
          '이항: x = b − a\n'
          '한 줄: 저울 양쪽을 똑같이 다루면 평형이 남는다',
      '왜 양변에 같은 일을 하나. 저울 한쪽에만 5를 내리면 기울어져. 양쪽에서 5를 빼야 평형을 유지한 채 x만 남아.\n'
          '\n'
          'x+5=12에서 양변 −5 → x=12−5. 한쪽에만 −5 하면 저울이 깨져.\n'
          '\n'
          '한 줄 목표: 등식을 유지한 채 x만 남기기.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'x + a = b\n'
          '양변 −a → x = b − a\n'
          'x − a = b\n'
          '양변 +a → x = b + a\n'
          '한 줄: 붙은 상수의 반대 연산으로 뗀다',
      '왜 빼면 상수가 떨어지나. x 옆에 +a가 붙어 있으면, 양쪽에서 a를 빼 그 자리를 비워. −a가 붙어 있으면 양쪽에서 a를 더해.\n'
          '\n'
          '이게 ‘이항’이야. 부호를 바꿔 반대편으로 옮긴다는 말은, 양변에 같은 일을 한 결과야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① x+5=12 → x=7\n'
          '② x−3=4 → x=7\n'
          '한 줄: 구한 x를 원래 식에 다시 올린다',
      '같이 풀어 보자.\n'
          '\n'
          '대화. “x+5=12면 x가 뭐야?”\n'
          '— 양변에서 5를 빼면 x=7. 검산은 저울에 다시 올리는 일이야. 7+5=12, 맞아.\n'
          '\n'
          '대화. “x−3=4는?”\n'
          '— 양변에 3을 더하면 x=7. 검산: 7−3=4. 같은 도착점 7이어도, 한 일은 반대야.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '한쪽에만 ± 하면 안 됨\n'
          '부호를 그대로 옮기면 안 됨\n'
          '검산을 원래 식이 아닌 변형 식에 하면 안 됨\n'
          '한 줄: 양쪽 똑같이, 검산은 처음 식에',
      '대화. “왼쪽에서만 5를 빼면 더 빠르지 않아?”\n'
          '— 그러면 저울이 기울어져. x=12가 돼 버려. 7이 정답인 이유를 검산으로 확인해.\n'
          '\n'
          '+5를 이항하면서 +5로 남기는 실수도 잦아. 양변에 −5를 한 것과 같으므로 부호가 바뀌어.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '방정식 = 저울 균형\n'
          '양변에 같은 일 → x만 남김\n'
          '검산 = 저울에 다시 올리기\n'
          '다음에: 계수로 나누기\n'
          '한 줄: 상수를 뗐으니 묶음을 나눈다',
      '여기서는 상수만 옮겨. 다음에 x 앞에 숫자(계수)가 붙으면, 상수를 치운 뒤 그 숫자로 나눠. 부등식에서는 같은 ±를 해도 방향을 유지해.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-02 일차방정식 — x계수 있음
  // ═══════════════════════════════════════════════════════════

  static final eq02 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '앞에서: 상수 이항\n'
          '지금: ax ± b = c\n'
          '→ ax = k → x = (k)/(a)\n'
          '한 줄: 상수를 옮겨 x항만 남긴 뒤 ÷a',
      '앞에서 상수를 떼어 x를 남겼어. 지금은 x가 a묶음이야. 저울에 x가 세 덩어리 있으면, 상수를 치운 뒤 묶음 수로 나눠.\n'
          '\n'
          '대화. “3x+4=13은 뭐가 달라?”\n'
          '— +4를 먼저 옮기는 일은 같아. 남는 3x=9를 3으로 나누는 한 단계가 붙어.',
    ),
    d(
      '【2. 정의 · 왜 ÷a 인가】\n'
          '양변 ÷ a\n'
          '= 양쪽을 같은 배율로 줄임\n'
          '→ 평형 유지\n'
          '한 줄: 묶음 수로 나누면 x 한 개가 남는다',
      '왜 계수로 나누나. 3x=9는 ‘x 세 묶음 = 9’야. 양쪽을 3으로 나누면 한 묶음 x=3이 돼. 한쪽만 나누면 저울이 깨져.\n'
          '\n'
          '이 루틴이 일차방정식의 ‘마무리 엔진’이야. 분배·양변 x·분수·연립도 정리하면 여기로 돌아와.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'ax + b = c\n'
          '양변 −b → ax = c−b\n'
      '양변 ÷a → x = (c−b)/(a)\n'
          '한 줄: 상수 먼저, 계수 나중',
      '왜 상수부터인가. 계수로 먼저 나누면 (ax+b)/(a) = (c)/(a)가 돼서 분수가 생겨. 상수를 먼저 치우면 ax만 남아 나누기가 한 번이야.\n'
          '\n'
          '답이 분수면 기약분수로 둬. 3x=4 → x=(4)/(3).',
    ),
    d(
      '【4. 대화 예제】\n'
          '3x+4=13\n'
          '① 3x=9\n'
          '② x=3\n'
          '검산: 3·3+4=13\n'
          '한 줄: 이항 후 ÷계수, 원래 식에 검산',
      '같이 마무리해 보자.\n'
          '\n'
          '대화. “3x+4=13, 어디부터?”\n'
          '— 양변 −4 → 3x=9. 양변 ÷3 → x=3.\n'
          '\n'
          '대화. “답이 맞는지 어떻게 알아?”\n'
          '— 저울에 다시 올려. 3·3+4=13. 좌와 우가 같으면 해가 돼.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '상수와 계수를 한 번에 섞으면 안 됨\n'
          '계수만 나누고 상수를 그대로 두면 안 됨\n'
          '음수 계수의 부호를 놓치면 안 됨\n'
          '한 줄: 두 단계를 나누고 검산한다',
      '대화. “3x+4=13이니까 x+4=13÷3 아니야?”\n'
          '— 한쪽만, 또는 항 일부만 나누면 평형이 깨져. 3x를 만든 뒤에 양쪽을 3으로 나눠.\n'
          '\n'
          '−2x=8에서 x=−4를 놓치면 부호가 남아. 양변 ÷(−2)까지가 마무리야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '계수 나누기 = 거의 모든 일차방정식의 마지막 단계\n'
          '상수 이동 → ÷계수\n'
          '다음에 분배·양변x·분수·연립\n'
          '한 줄: 어떤 길이든 마지막은 여기',
      '분배법칙, 양변에 x, 분수, 연립을 정리하면 다시 ax=k 꼴이 돼. 이 엔진만 단단하면 뒤 내용이 연결돼.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-04 일차방정식 — 분배법칙
  // ═══════════════════════════════════════════════════════════

  static final eq04 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 계수 나누기 → 지금\n'
          '막힘: 괄호\n'
          '다리: 분배\n'
          'a(x+b)=c → ax+ab=c → 계수 나누기\n'
          '한 줄: 묶음을 펼쳐 익숙한 꼴로',
      '앞에서 계수 나누기를 배웠어. 지금은 괄호가 가로막아. 먼저 전개해 ax±b=c로 만들면 계수 나누기로 돌아가.\n'
          '\n'
          '대화. “왜 괄호를 펼쳐?”\n'
          '— 저울 위 묶음 a개를 풀어서 펼치는 일이야. 펼친 뒤에는 아는 마무리야.',
    ),
    d(
      '【2. 정의 · 왜 분배인가】\n'
          'a(x+b)=ax+ab\n'
          '지름길: 양변÷a 후\n'
          'x+b=(c)/(a) → 이항\n'
          '한 줄: 펼치거나 먼저 나눠도 도착은 계수 나누기',
      '왜 분배하나. a가 괄호 안 모든 항에 곱해져야 묶음이 풀려. 한 항만 곱하면 평형이 깨져.\n'
          '\n'
          '지름길도 있어. 양변을 a로 먼저 나누면 괄호가 바로 풀려. 정수가 보일 때 빨라. 어느 길이든 도착지는 이항 + 계수 나누기야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '3(x+2)=15\n'
          'A: 3x+6=15 → 3x=9 → x=3\n'
          'B: x+2=5 → x=3\n'
          '한 줄: 두 길의 답이 같아야 한다',
      '왜 두 길이 만나나. 양변 ÷3은 분배 후 ÷3과 같은 평형 유지야. 검산으로 한 번만 확인하면 돼.\n'
          '\n'
          '3(3+2)=15. 저울이 맞아.',
    ),
    d(
      '【4. 대화 예제】\n'
          '3(x+2)=15\n'
          'B: 양변÷3 → x=3\n'
          'A: 분배 후 계수 나누기 → x=3\n'
          '한 줄: 검산은 원래 괄호 식에',
      '같이 두 길로 가 보자.\n'
          '\n'
          '대화. “무조건 분배해야 해?”\n'
          '— 아니야. 양변이 3의 배수로 보이면 먼저 ÷3이 짧아. 숫자가 지저분하면 분배 후 계수 나누기가 안전해.\n'
          '\n'
          '검산: 3(3+2)=15 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '괄호 안 한 항만 곱하면 안 됨\n'
          '분배 후 상수를 안 옮기면 안 됨\n'
          '계수 나누기로 안 돌아가면 안 됨\n'
          '한 줄: 모든 항에 곱하고 마무리 엔진으로',
      '대화. “3(x+2)=3x+2 아니야?”\n'
          '— +2에는 3이 안 갔어. 저울 한쪽 무게가 줄어들어. 3x+6이 맞아.\n'
          '\n'
          '펼친 뒤 3x+6=15에서 6을 그대로 두고 나누면 또 어긋나.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '분배 = 괄호를 계수 나누기로 보내는 다리\n'
          '다음에: 괄호 앞이 음수일 때 부호 전파\n'
          '한 줄: 펼쳤으니 이번엔 부호를 뒤집는다',
      '양수 분배는 여기까지야. 다음에 괄호 앞이 −이거나 −k이면, 괄호 안 모든 항의 부호가 바뀌어.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-11 일차방정식 — 괄호 앞 −상수
  // ═══════════════════════════════════════════════════════════

  static final eq11 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 분배법칙 → 지금\n'
          '−(x+m)=c\n'
          '−k(x±m)=c\n'
          '−(A+B)=−A−B\n'
          '한 줄: 분배는 같고 부호가 모든 항에 붙는다',
      '앞에서 a(x+b)를 펼쳤어. 지금은 괄호 앞이 마이너스야. 저울 한쪽 전체를 뒤집는 느낌이야.\n'
          '\n'
          '대화. “−만 다르면 되는 거 아냐?”\n'
          '— 첫 항만 바꾸면 평형이 깨져. −1이 괄호 안 모든 항에 곱해져.',
    ),
    d(
      '【2. 정의 · 왜 모든 항인가】\n'
          '−1을 분배\n'
          '→ 괄호 안 모든 항 부호 반전\n'
          '−(A−B)=−A+B\n'
          '한 줄: 안의 +는 −, −는 +',
      '왜 모든 항인가. −(x+1)은 (−1)·x + (−1)·1이야. 한 항만 −x+1로 두면 +1이 뒤집히지 않아.\n'
          '\n'
          '전개 후 → 상수 이동 → ÷계수 (계수 나누기). 부호 전파만 끝나면 아는 엔진이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '−2(x+1)=−10\n'
          '−2x−2=−10\n'
          '−2x=−8 → x=4\n'
          '한 줄: 두 항 모두 ×(−2) 후 계수 나누기',
      '왜 −2x−2인가. −2가 x에도 +1에도 곱해져. (−2)·1=−2.\n'
          '\n'
          '양변에 +2 → −2x=−8. 양변 ÷(−2) → x=4. 검산: −2(4+1)=−10.',
    ),
    d(
      '【4. 대화 예제】\n'
          '−2(x+1)=−10 → x=4\n'
          '−(x−3)=5 → −x+3=5 → x=−2\n'
          '한 줄: 안쪽 부호까지 말하고 검산한다',
      '같이 부호를 따라가 보자.\n'
          '\n'
          '대화. “−(x−3)=5면 −x−3=5 아니야?”\n'
          '— 괄호 안이 x−3이므로 −(x−3)=−x+3이야. 안의 빼기가 더하기로 바뀌어.\n'
          '\n'
          '−x+3=5 → −x=2 → x=−2. 검산: −(−2−3)=−(−5)=5 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '첫 항만 마이너스 하면 안 됨\n'
          '안의 −를 그대로 두면 안 됨\n'
          '음수 계수 나누기를 빼먹으면 안 됨\n'
          '한 줄: 모든 항 부호, 그다음 계수 나누기',
      '대화. “−2(x+1)은 −2x+1이지?”\n'
          '— +1에 −2가 안 갔어. −2x−2가 맞아.\n'
          '\n'
          '전개만 하고 −2x=−8에서 부호를 놓치면 x=8이 돼. ÷(−2)까지가 한 세트야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '실수 포인트: 부호 전파\n'
          '다음에: 양변에 x가 있을 때 모으기\n'
          '한 줄: 괄호를 펼쳤으니 x를 한쪽으로',
      '음수 분배 다음은, 좌·우 모두에 x가 있는 식이야. 같은 종류끼리 모아 다시 계수 나누기로 가.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-03 일차방정식 — x항 양변
  // ═══════════════════════════════════════════════════════════

  static final eq03 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 상수 옮기기~음수 분배 → 지금\n'
          'ax+b = cx+d\n'
          '같은 종류 항 모으기\n'
          '→ (a−c)x = d−b → 계수 나누기\n'
          '한 줄: x는 한쪽, 상수는 다른 쪽',
      '앞에서 한쪽만 x가 있는 식을 풀었어. 지금은 양변에 x가 있어. 저울 양쪽의 x 무게를 한쪽으로 모아.\n'
          '\n'
          '대화. “양쪽에 x가 있으면 어떡해?”\n'
          '— 같은 일을 해서 x끼리, 상수끼리 모아. 모인 뒤에는 아는 계수 나누기야.',
    ),
    d(
      '【2. 정의 · 왜 모으나】\n'
          '양변에 같은 것을 더·빼\n'
          '평형 유지 + x 계수 정리\n'
          '이동 감각은 상수 옮기기, 마무리는 계수 나누기\n'
          '한 줄: 양변 x = 이항의 확장',
      '왜 모으나. 5x와 3x가 양쪽에 있으면 차이를 한쪽에 남겨야 x의 묶음 수가 보여. 양변 −3x, 양변 −2처럼 같은 일을 하면 저울은 유지돼.\n'
          '\n'
          '모은 뒤 계수가 0이면 특수해로 가. 지금은 계수가 남는 경우야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '5x+2=3x+10\n'
          '양변 −3x → 2x+2=10\n'
          '양변 −2 → 2x=8 → x=4\n'
          '한 줄: x 이동 후 상수 이동 후 ÷계수',
      '왜 −3x부터인가. x를 먼저 한쪽에 모으면 남는 식이 익숙한 ax+b=c야. 순서를 바꿔 상수를 먼저 옮겨도 돼. 평형만 지키면 돼.',
    ),
    d(
      '【4. 대화 예제】\n'
          '5x+2=3x+10 → x=4\n'
          '검산: 좌 22, 우 22\n'
          '한 줄: 좌·우를 따로 계산해 저울을 본다',
      '같이 모아 보자.\n'
          '\n'
          '대화. “5x를 오른쪽으로 옮겨도 돼?”\n'
          '— 돼. 양변 −5x → 2=−2x+10 → 2x=8. 같은 답이야. 보통은 계수가 양수가 되게 큰 쪽을 남겨.\n'
          '\n'
          '검산: 5·4+2=22, 3·4+10=22 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          'x만 옮기고 부호를 안 바꾸면 안 됨\n'
          '한 항만 이동하면 안 됨\n'
          '모은 뒤 0=0 / 0=k 를 무시하면 안 됨\n'
          '한 줄: 양변에 같은 일, 계수 0이면 특수해',
      '대화. “5x+2=3x+10이니까 2x+2=10 에서 3x를 그냥 지워도 돼?”\n'
          '— 지우는 것이 아니라 양변에서 빼는 일이야. 오른쪽 3x가 0이 돼.\n'
          '\n'
          '계수가 모두 사라지고 0=2가 되면 해가 없어. 그 이야기는 특수해 단원에서 다뤄.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '양변 x = 이항의 확장\n'
          '※ 계수·상수가 모두 0이면 → 특수해\n'
          '다음에 분수·소수 방정식\n'
          '한 줄: 모았으니 이번엔 분모를 지운다',
      '정수는 여기까지 모을 수 있어. 다음에 분수·소수가 있으면 먼저 정수 저울로 바꾼 뒤 이 루틴으로 돌아와.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-05 일차방정식 — 분수·소수
  // ═══════════════════════════════════════════════════════════

  static final eq05 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 정수 방정식 → 분수·소수\n'
          '아이디어: 양변 × LCD\n'
          '→ 정수 방정식 → 계수 나누기~양변 모으기\n'
          '한 줄: 숫자 분모·소수점을 지우고 본론으로',
      '앞에서 정수 저울을 맞췄어. 지금은 (x)/(3), 0.5x처럼 숫자 분수·소수가 보여. 분자에 다항이 있거나 분모에 x가 있는 경우는 다음 레벨이야.\n'
          '\n'
          '대화. “분수면 새로운 공식이야?”\n'
          '— 아니야. 양쪽을 같은 배수로 키워 분모를 지워. 본론은 예전에 배운 기술이야.',
    ),
    d(
      '【2. 정의 · 왜 LCD인가】\n'
          '양변 × (같은 수) → 평형 유지\n'
          'LCD(최소공배수)를 곱하면 분모가 사라짐\n'
          '소수 0.5 등도 ×2, ×10으로 정수화\n'
          '한 줄: 저울 양쪽을 같은 배율로 키운다',
      '왜 같은 수를 곱하나. 한쪽만 곱하면 기울어져. LCD를 곱하면 모든 숫자 분모가 한 번에 사라져.\n'
          '\n'
          '0.5x+1=4는 ×2 하면 x+2=8이 돼. 소수점도 ‘분모 2, 10, 100’과 같은 일이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '(x)/(3) + 2 = 5\n'
          '양변 ×3 → x+6=15 → x=9\n'
          '0.5x+1=4\n'
          '양변 ×2 → x+2=8 → x=6\n'
          '한 줄: 곱한 뒤 정수 엔진으로',
      '왜 ×3인가. (x)/(3)의 분모가 3이므로 양변에 3을 곱하면 x가 정수 항이 돼. 2와 5에도 3이 곱해져야 평형이 유지돼. x+6=15.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① (x)/(3)+2=5 → x=9\n'
          '② 0.5x+1=4 → x=6\n'
          '한 줄: 검산은 원래 분수·소수 식에',
      '같이 정수로 바꾸자.\n'
          '\n'
          '대화. “(x)/(3)+2=5에서 3만 x에 곱하면 돼?”\n'
          '— 그러면 +2가 그대로여서 저울이 깨져. 양변 전체에 ×3이야.\n'
          '\n'
          '검산: (9)/(3)+2=5 ✓, 0.5·6+1=4 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '한 항만 곱하면 안 됨\n'
          '분자 다항·분모 x와 같은 레벨로 보면 안 됨\n'
          '소수 ×10을 일부 항에만 하면 안 됨\n'
          '한 줄: 숫자 분모만 지운다, 양변 전체',
      '대화. “이것도 분모에 x 있는 거랑 같지?”\n'
          '— 달라. 지금 분모는 3, 2처럼 숫자야. 분자에 (2x−1)이 있으면 다음 단원(분자 다항), 분모에 x가 있으면 그다음 단원(분모 ≠ 0 조건)이야.\n'
          '\n'
          '0.5x+1=4를 ×10 하면서 1만 빼먹으면 또 기울어져.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '분수·소수 정리 = 정수 방정식으로 가는 입구\n'
          '다음에 분자 다항 · 분모 미지수\n'
          '한 줄: 숫자 분모를 지웠으니 분자 덩어리를 본다',
      '여기서는 ‘숫자 분모·소수점’만 지워. 다음에 분자가 다항식이면 분모를 곱한 뒤 괄호가 남아.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-06 일차방정식 — 분자 다항
  // ═══════════════════════════════════════════════════════════

  static final eq06 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 숫자 분수 → 지금\n'
          '(ax±b)÷c = d\n'
          '×c → ax±b = cd → 계수 나누기\n'
          '한 줄: 분자는 덩어리, 분모만 벗긴다',
      '앞에서 (x)/(3)처럼 분자가 x 하나였어. 지금은 (2x−1)/(3)=5처럼 분자에 덧셈이 들어 있어. 분모는 여전히 숫자야. 분모에 x가 있는 경우는 다음이야.\n'
          '\n'
          '대화. “괄호가 위에 있으면 항마다 나눠?”\n'
          '— 아니야. 분자 전체를 한 덩어리로 보고 양변에 분모를 곱해.',
    ),
    d(
      '【2. 정의 · 왜 ×분모인가】\n'
          '양변 × 분모\n'
          '→ 분자 = 우변×분모\n'
          '한 줄: 분수 저울을 정수 저울로 바꾸는 한 방',
      '왜 통째로 곱하나. (2x−1)/(3)은 ‘덩어리 2x−1을 3으로 나눈 것’이야. 양변에 3을 곱하면 덩어리가 그대로 왼쪽에 남아.\n'
          '\n'
          '앞 단계(숫자 분수)와 같은 일이지만, 곱한 뒤에 괄호·이항이 한 번 더 있어.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '(2x−1)/(3)=5\n'
          '양변 ×3 → 2x−1=15\n'
          '2x=16 → x=8\n'
          '한 줄: ×분모 후 상수 이동 후 ÷계수',
      '왜 2x−1=15인가. 왼쪽 분모 3과 곱이 상쇄되고, 오른쪽 5·3=15야. 이후는 계수 나누기야.\n'
          '\n'
          '검산: (16−1)/(3)=5. 분자 전체를 한 번에 넣어.',
    ),
    d(
      '【4. 대화 예제】\n'
          '(2x−1)/(3)=5 → x=8\n'
          '(x+4)/(2)=5 → x+4=10 → x=6\n'
          '한 줄: 검산 때 분자를 먼저 계산한다',
      '같이 벗기자.\n'
          '\n'
          '대화. “(2x)/(3) − (1)/(3) =5로 쪼개도 돼?”\n'
          '— 나중 값은 같지만, 지금은 쪼개지 않는 편이 빨라. 덩어리×분모가 한 줄이야.\n'
          '\n'
          '검산: (2·8−1)/(3)=(15)/(3)=5 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '분자 중 한 항만 곱하면 안 됨\n'
          '분모를 한쪽에만 곱하면 안 됨\n'
          '분모에 x가 있는 문제와 섞으면 안 됨\n'
          '한 줄: 분자 통째, 분모는 숫자',
      '대화. “(2x−1)/(3)=5니까 2x−(1)/(3)=5 아니야?”\n'
          '— 괄호가 사라지면 1만 나뉘어. 저울이 바뀌어.\n'
          '\n'
          '여기서는 분모 조건을 묻지 않아. 분모가 3처럼 0이 아닌 숫자이기 때문이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '분자 다항 = 덩어리를 벗기는 일\n'
          '다음에: 분모에 x가 있는 경우 (분모 조건!)\n'
          '한 줄: 숫자 분모를 벗겼으니 금지 무게를 본다',
      '분모가 숫자면 곱하기만으로 충분해. 다음에 분모에 x가 들어가면, 그 분모를 0으로 만드는 수는 해가 될 수 없어.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-07 일차방정식 — 분모 다항
  // ═══════════════════════════════════════════════════════════

  static final eq07 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 숫자 분수·분자 다항 → 지금\n'
          '분모에 x\n'
          'k÷(x−m)=n\n'
          '×분모 + 분모 조건 x≠m\n'
          '한 줄: 금지 무게를 적고 분모를 벗긴다',
      '앞에서 분모는 3처럼 숫자였어. 지금은 (6)/(x−1)=2처럼 분모에 x가 있어. 저울에 ‘금지 무게’가 있는 경우야.\n'
          '\n'
          '대화. “그냥 양변에 (x−1) 곱하면 되지?”\n'
          '— x≠1일 때만 그 곱이 정당해. 구한 해가 1이면 버려야 해.',
    ),
    d(
      '【2. 정의 · 왜 분모 ≠ 0 조건인가】\n'
          '0으로 나눌 수 없음\n'
          '→ 분모가 0이 되는 값을 빼고 풀이\n'
          '양변 ×(x−m) 은 x≠m 일 때만 정당\n'
          '한 줄: 분모 0은 저울 자체가 없음',
      '왜 x≠m인가. 나눗셈의 분모가 0이면 식이 정의되지 않아. 없는 저울의 균형을 물을 수 없어.\n'
          '\n'
          '나온 답이 m이면 해가 아니야. 해 검산과 바로 연결돼.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '(6)/(x−1)=2, x≠1\n'
          '6=2(x−1)\n'
          '6=2x−2 → 2x=8 → x=4\n'
          '4≠1 ✓\n'
          '한 줄: 곱하기 → 계수 나누기 → 분모 조건 확인',
      '왜 6=2(x−1)인가. 양변에 (x−1)을 곱하면 왼쪽 분모가 상쇄돼. 오른쪽은 2(x−1)이야. 괄호를 펼친 뒤 계수 나누기야.\n'
          '\n'
          '4는 1이 아니므로 허용돼. 검산: (6)/(3)=2.',
    ),
    d(
      '【4. 대화 예제】\n'
          '(6)/(x−1)=2 → x=4\n'
          '(4)/(x+2)=1 → x=2 (x≠−2)\n'
          '한 줄: 답을 분모에 넣어 0인지 본다',
      '같이 금지 무게를 먼저 쓰자.\n'
          '\n'
          '대화. “답이 분모를 0으로 만들면?”\n'
          '— 그 수는 해가 아니야. 보기 중에 있어도 버려.\n'
          '\n'
          '(4)/(x+2)=1 → 4=x+2 → x=2. 2+2=4≠0 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '분모 조건을 안 적으면 안 됨\n'
          '답이 m인데 해라고 하면 안 됨\n'
          '분자 다항 레벨과 같은 문제로 보면 안 됨\n'
          '한 줄: 풀이 전에 x≠m, 풀이 후에 재확인',
      '대화. “앞 레벨이랑 똑같이 곱하면 되잖아.”\n'
          '— 곱하는 동작은 비슷해. 다른 점은 분모가 변한다는 거야. 숫자 3은 절대 0이 아니지만, x−1은 1에서 0이 돼.\n'
          '\n'
          '검산 없이 끝내면 가짜 해를 남겨.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '분모 다항 = ×분모 + 분모 조건\n'
          '다음에: 절댓값 일차방정식\n'
          '한 줄: 금지 무게를 봤으니 거리 두 점을 본다',
      '분수 줄기는 여기까지야. 숫자 분모 → 분자 다항 → 분모에 x. 다음은 |ax+b|=c처럼 거리가 같은 두 점이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-18 일차방정식 — 절댓값 일차방정식
  // ═══════════════════════════════════════════════════════════

  static final eq18 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '절댓값 일차방정식\n'
          '|ax+b| = c\n'
          'c>0: 안 = ±c\n'
          'c=0: 안 = 0\n'
          'c<0: 해 없음\n'
          '한 줄: 거리는 음수가 될 수 없다',
      '앞에서 한 줄 등식을 풀었어. 지금은 절댓값이 씌워져 있어. 절댓값은 0에서의 거리야.\n'
          '\n'
          '대화. “왜 식이 두 개야?”\n'
          '— 거리가 c이면 기준점의 왼쪽과 오른쪽에 점이 하나씩 있어. 방정식이 두 갈래로 갈라져.',
    ),
    d(
      '【2. 정의 · 왜 두 경우인가】\n'
          '|A|=c (c>0) ⇔ A=c 또는 A=−c\n'
          '|A|=|B| ⇔ A=B 또는 A=−B\n'
          '한 줄: 같은 거리인 점이 양쪽',
      '왜 ±인가. 수직선에서 원점(또는 기준점)으로부터 같은 거리인 점이 양쪽이야. 우변이 음수면 거리가 음수라서 불가능해. 우변이 0이면 그 점 하나뿐이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '|x−3|=5\n'
          'x−3=5 또는 x−3=−5\n'
          '→ x=8 또는 x=−2\n'
          '한 줄: 안을 +c, −c 로 나눠 각각 상수 옮기기',
      '왜 8과 −2인가. 3에서 오른쪽으로 5 → 8, 왼쪽으로 5 → −2야. 두 일차방정식으로 나눈 뒤 아는 엔진으로 풀어.\n'
          '\n'
          '|A|=|B|는 ‘두 점 사이 중점’ 또는 부호 반대 두 경우야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① |x−3|=5 → x=8 또는 −2\n'
          '② |x−1|=|x−5| → 중점 x=3\n'
          '한 줄: c의 부호를 먼저 말한다',
      '같이 거리를 읽자.\n'
          '\n'
          '대화. “|x−1|=|x−5|는 점이 두 개야?”\n'
          '— A=B이면 x−1=x−5 → 0=−4로 모순이야. A=−B이면 x−1=−(x−5) → 2x=6 → x=3이야. 두 점의 중점 하나야.\n'
          '\n'
          '|x|=−2는 해 없음. 거리가 음수일 수 없어.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          'c<0인데 두 경우를 풀면 안 됨\n'
          '한 경우만 풀고 끝내면 안 됨\n'
          '|A|=|B|를 A=B만 보면 안 됨\n'
          '한 줄: 우변 부호 → 경우의 수 → 각각 검산',
      '대화. “절댓값은 항상 답이 두 개지?”\n'
          '— c>0일 때만 두 개야. c=0이면 하나, c<0이면 없어.\n'
          '\n'
          '나온 답을 원래 절댓값 식에 넣어 거리가 맞는지 봐.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '|A|=c → 거리 c인 두 점\n'
          '다음에: 미지수 둘 → 연립방정식\n'
          '한 줄: 점 하나를 찾았으니 저울 두 개를 본다',
      '절댓값 방정식은 갈래를 나눈 뒤 일차방정식이야. 다음에 x, y 두 문자와 식 두 줄이 나와.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-08 일차방정식 — 연립 1 (기본)
  // ═══════════════════════════════════════════════════════════

  static final eq08 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: x 하나 → x, y 둘\n'
          'ax+by=c\n'
          'dx+ey=f\n'
          '한 문자 소거 → 남는 식은 일차방정식\n'
          '한 줄: 저울이 두 개, 미지수 두 개',
      '앞에서 x 하나를 맞췄어. 지금은 식이 두 줄, 모르는 수가 둘이야. 하나를 없애면 아는 일차방정식 루틴이야.\n'
          '\n'
          '대화. “왜 식이 두 개여야 해?”\n'
          '— 저울 하나로 x와 y를 동시에 정할 수 없어. 조건이 두 개여야 교점이 보통 하나야.',
    ),
    d(
      '【2. 정의 · 왜 소거인가】\n'
          '가감법·대입법 두 길이 있다\n'
          '두 식을 더·빼거나\n'
          '한 식을 다른 식에 넣으면 미지수 하나 소거\n'
          '한 줄: 한 문자를 없애 계수 나누기로',
      '왜 없애나. 문자가 하나 줄면 앞에서 배운 일차방정식이 돼. 가감법은 계수를 맞춰 더하거나 빼는 길, 대입법은 한 문자를 풀어 넣는 길이야.\n'
          '\n'
          '여기서는 ‘연립이 무엇인지’와 가장 쉬운 한 방(더하기)을 봐. 가감·대입의 선택은 다음 두 레벨에서 나눠.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'x+y=5\n'
          'x−y=1\n'
          '더하면 2x=6 → x=3\n'
          '대입하면 y=2\n'
          '한 줄: 반대 계수면 더해 한 문자가 사라진다',
      '왜 더하면 x만 남나. +y와 −y가 상쇄돼. 이게 가감의 씨앗이야. y가 이미 풀려 있으면 대입이 더 짧아. 둘 다 결과는 같아야 해.',
    ),
    d(
      '【4. 대화 예제】\n'
          'x+y=5, x−y=1\n'
          '→ x=3, y=2\n'
          '검산: 3+2=5, 3−2=1\n'
          '한 줄: 두 저울에 모두 다시 올린다',
      '같이 두 줄을 조작하자.\n'
          '\n'
          '대화. “하나만 검산하면 되지 않아?”\n'
          '— 한 식만 맞추고 다른 식을 어기는 쌍이 있어. 두 식 모두 맞아야 연립의 해가 돼.\n'
          '\n'
          '3+2=5, 3−2=1 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '한 식만 만족하는 값을 해라고 하면 안 됨\n'
          '소거 후 계수 나누기를 빼먹으면 안 됨\n'
          '가감과 대입을 같은 레벨의 전부로 보면 안 됨\n'
          '한 줄: 두 식 검산, 자세한 법은 가감법·대입법',
      '대화. “x=5, y=0도 첫째 식은 맞잖아.”\n'
          '— 둘째 식 5−0=5≠1이야. 연립은 동시에 참이어야 해.\n'
          '\n'
          '여기서는 기본 모양을 봐. 계수 맞춤은 가감법, 한 문자 고립은 대입법이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '연립 = 저울 두 개\n'
          '다음에: 가감법 집중 (계수 맞춤)\n'
          '한 줄: 더하기를 봤으니 계수를 맞춘다',
      '기본 꼴을 봤어. 다음에 계수가 바로 같지 않으면 몇 배를 해 맞춘 뒤 더하거나 빼.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-16 일차방정식 — 연립 가감법
  // ═══════════════════════════════════════════════════════════

  static final eq16 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '가감법\n'
          '① 한 문자 계수 맞춤\n'
          '② 더하거나 빼서 소거\n'
          '③ 남는 일차방정식\n'
          '④ 대입해 다른 문자\n'
          '한 줄: 한 문자가 사라지게 만든다',
      '앞에서 연립이 저울 두 개임을 봤어. 지금은 가감법만 집중해. 계수가 같거나 반대면 바로 더하거나 빼.\n'
          '\n'
          '대화. “대입법과 뭐가 달라?”\n'
          '— 가감은 ‘계수를 같게 만들어 없애기’야. 한 문자가 이미 y=…로 풀려 있으면 대입법이 더 짧아.',
    ),
    d(
      '【2. 정의 · 왜 더하고 빼나】\n'
          '같은 계수 → 빼면 0\n'
          '반대 계수 → 더하면 0\n'
          '계수가 다르면 배수로 맞춤\n'
          '한 줄: 맞춘 뒤 상쇄가 목표',
      '왜 배를 하나. 2x와 3x는 그대로 빼도 x가 남아. 6x와 6x로 맞추면 뺄 때 x가 사라져. 양변에 같은 수를 곱하므로 각 저울의 평형은 유지돼.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2x+y=7\n'
          '2x−y=1\n'
          '더하면 4x=8 → x=2\n'
          '2·2+y=7 → y=3\n'
          '한 줄: 반대 y → 더하기, 같은 2x → 빼기도 가능',
      '왜 더하기가 편한가. +y와 −y가 이미 반대야. x 계수가 같으므로 빼면 y가 남아. 어느 문자를 없앨지는 ‘맞추기 쉬운 쪽’이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '2x+y=7, 2x−y=1 → (2, 3)\n'
          '3x+2y=5, x−2y=1 → 더하면 4x=6\n'
          '한 줄: 맞출 문자 → 가감 → 되대입',
      '같이 맞춰 보자.\n'
          '\n'
          '대화. “둘 다 2x니까 빼면 y가 두 개 남는 거 아냐?”\n'
          '— (2x+y)−(2x−y)=2y야. 빼면 x가 사라지고 y가 남아. 더하면 y가 사라지고 x가 남아. 지금 식은 더하는 편이 짧아.\n'
          '\n'
          '검산: 4+3=7, 4−3=1 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '한 식만 몇 배 하면 안 됨 (항 일부만)\n'
          '빼는 방향의 부호를 놓치면 안 됨\n'
          '한 문자만 구하고 끝내면 안 됨\n'
          '한 줄: 식 전체 배수, 두 문자, 두 식 검산',
      '대화. “왼쪽만 2배 하면 되지?”\n'
          '— 한 식의 양변을 같이 2배 해야 그 저울이 유지돼. 좌변만 키우면 깨져.\n'
          '\n'
          'x만 구하고 y를 안 구하면 답이 아니야. 되대입까지가 가감법이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '계수 맞추기 쉬움 → 가감\n'
          '다음에: 대입법 (한 식을 다른 식에 넣기)\n'
          '한 줄: 맞춤을 했으니 이번엔 치환한다',
      '가감은 ‘계수 전쟁’이야. 한 문자가 이미 고립돼 있으면 다음 대입법이 편해. 결과는 같아야 해.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-17 일차방정식 — 연립 대입법
  // ═══════════════════════════════════════════════════════════

  static final eq17 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '대입법\n'
          '① 한 식을 x=… 또는 y=… 로\n'
          '② 다른 식에 넣기\n'
          '③ 일차방정식 풀기\n'
          '④ 되대입\n'
          '한 줄: 같은 값을 다른 저울에 넣는다',
      '앞에서 계수를 맞춰 더하고 뺐어. 지금은 한 문자를 풀어 다른 식에 통째로 넣어.\n'
          '\n'
          '대화. “언제 대입이 빨라?”\n'
          '— y=2x+1처럼 한 문자가 이미 고립돼 있을 때야. 계수만 같고 둘 다 묶여 있으면 가감법이 짧아.',
    ),
    d(
      '【2. 정의 · 왜 넣어도 되나】\n'
          '같은 값을 다른 저울에 넣음 → 평형 유지\n'
          '가감 vs 대입\n'
          '· 계수 맞추기 쉬움 → 가감\n'
          '· 한 문자 고립 쉬움 → 대입\n'
          '한 줄: 길은 달라도 쌍은 같아야 한다',
      '왜 치환이 정당한가. 첫째 저울이 ‘y는 x+1과 같다’고 말하면, 둘째 저울의 y 자리에 x+1을 올려도 무게가 같아.\n'
          '\n'
          '기본 연립이 ‘두 저울’을 보여 줬다면, 가감법은 맞춤, 대입법은 치환이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'y=x+1\n'
          '2x+y=7\n'
          '2x+(x+1)=7\n'
          '3x=6 → x=2, y=3\n'
          '한 줄: 넣는 자리에 괄호를 친다',
      '왜 괄호인가. y 자리에 x+1을 넣을 때 항이 두 개야. 괄호가 없으면 부호·계수가 옆 항과 섞여.\n'
          '\n'
          '구한 x를 첫째 식에 되대입해 y를 얻어.',
    ),
    d(
      '【4. 대화 예제】\n'
          'y=x+1, 2x+y=7 → (2, 3)\n'
          '검산: 2+1=3, 2·2+3=7\n'
          '한 줄: 치환 → 풀이 → 되대입 → 두 식 검산',
      '같이 넣어 보자.\n'
          '\n'
          '대화. “2x+y=7에 y=x+1을 넣으면 2x+x+1=7이지?”\n'
          '— 맞아. 괄호를 치면 2x+(x+1)=7과 같아. 3x=6 → x=2, y=3.\n'
          '\n'
          '검산: y=2+1=3, 4+3=7 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '치환 후 괄호를 빼먹으면 안 됨\n'
          '구한 한 문자만 쓰고 되대입 안 하면 안 됨\n'
          '가감이 편한 식을 억지로 대입하면 실수 남\n'
          '한 줄: 괄호·되대입·두 식',
      '대화. “둘 다 2x+3y=5 꼴인데 대입이 맞아?”\n'
          '— 가능은 해. 한 문자를 풀려면 나눗셈이 생겨 분수가 잘 나와. 그런 모양은 가감이 보통 깔끔해.\n'
          '\n'
          '넣으면서 2x+x+1을 2x+1로 줄이는 실수도 잦아.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '대입 = 고립된 문자를 다른 저울에\n'
          '다음에: 연립 + 괄호 / 분수\n'
          '한 줄: 두 법을 알았으니 겉모습을 정리한다',
      '가감과 대입을 골랐으면, 다음에 괄호나 분수가 붙은 연립을 먼저 표준 꼴로 만든 뒤 같은 엔진을 써.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-09 일차방정식 — 연립 2 (괄호)
  // ═══════════════════════════════════════════════════════════

  static final eq09 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 연립 + 괄호\n'
          '먼저 분배\n'
          '→ 가감 또는 대입\n'
          '한 줄: 겉보기만 복잡하고 엔진은 같다',
      '앞에서 가감·대입을 골랐어. 지금은 식에 괄호가 있어. 저울 위 묶음을 먼저 펼쳐.\n'
          '\n'
          '대화. “괄호 채로 더하면 안 돼?”\n'
          '— 가능해도 실수가 많아. 전개해 ax+by=c 표준 연립으로 만든 뒤 가감법이나 대입법으로 풀어.',
    ),
    d(
      '【2. 정의 · 왜 먼저 전개인가】\n'
          '분배 후 표준 연립 ax+by=c\n'
          '괄호를 남긴 채 소거하면 실수 많음\n'
          '한 줄: 전개 → 계수 정리 → 소거',
      '왜 펼치나. 2(x+1)+y=7은 아직 표준이 아니야. 2x+2+y=7 → 2x+y=5가 돼야 계수가 보여.\n'
          '\n'
          '부호 전파도 여기서 다시 써. −(x−y)는 모든 항이 뒤집혀.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2(x+1)+y=7\n'
          'x−y=1\n'
          '→ 2x+y=5\n'
          '더하면 3x=6 → x=2, y=1\n'
          '한 줄: 분배 한 줄 + 가감 한 줄',
      '왜 더하면 3x인가. 정리한 첫째 2x+y=5와 둘째 x−y=1을 더하면 y가 상쇄돼. 괄호를 먼저 없앤 덕분이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '2(x+1)+y=7, x−y=1 → (2, 1)\n'
          '검산: 2(3)+1=7, 2−1=1\n'
          '한 줄: 원래 괄호 식에 다시 넣는다',
      '같이 펼치자.\n'
          '\n'
          '대화. “2(x+1)+y=7을 2x+1+y=7로 쓰면?”\n'
          '— +1에 2가 안 갔어. 2x+2+y=7이 맞아.\n'
          '\n'
          '검산은 변형 식이 아니라 처음 괄호 식에 해.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '분배를 한 식만 하고 소거하면 안 됨\n'
          '괄호 앞 음수 부호 전파를 빼먹으면 안 됨\n'
          '검산을 전개한 식에만 하면 안 됨\n'
          '한 줄: 양 식 전개, 부호, 원래 식 검산',
      '대화. “둘째 식은 괄호가 없으니 그냥 더해도 되지?”\n'
          '— 둘째는 이미 표준이야. 첫째만 펼치면 돼. 다만 펼친 결과를 첫째 자리에 놓고 소거해야 해.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '연립+괄호 = 분배 후 가감·대입\n'
          '다음에: 연립 + 분수\n'
          '한 줄: 묶음을 펼쳤으니 분모를 지운다',
      '괄호를 벗겼으면 다음에 분수를 벗겨. LCD로 정수 연립을 만든 뒤 같은 소거를 해.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-10 일차방정식 — 연립 3 (분수)
  // ═══════════════════════════════════════════════════════════

  static final eq10 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 연립 + 분수\n'
          'LCD로 정수화\n'
          '→ 가감 또는 대입\n'
          '한 줄: 분수 정리 + 연립 엔진',
      '앞에서 괄호를 펼쳤어. 지금은 식에 분수가 있어. 분모를 없앤 뒤 소거해.\n'
          '\n'
          '대화. “식마다 분모가 다른데?”\n'
          '— 식마다 LCD를 곱해도 돼. 두 식을 같은 수로 맞출 필요는 없어. 각 저울만 정수면 돼.',
    ),
    d(
      '【2. 정의 · 왜 식마다 LCD인가】\n'
          '각 식(또는 공통) LCD\n'
          '양변 곱 → 정수 연립\n'
          '한 줄: 분수 저울을 정수 저울로',
      '왜 먼저 정수화하나. 분수인 채로 가감하면 통분이 겹쳐 실수가 나. 각 식의 양변에 그 식의 LCD를 곱하면 분수 방정식을 정수화하는 것과 같은 일이야.\n'
          '\n'
          '분모 조건은 분모가 숫자일 때는 문제없어. 분모에 문자가 있으면 분모가 0이 되는 값을 제외해.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '(x)/(2) + y = 3\n'
          'x − (y)/(2) = 1\n'
          '① ×2: x+2y=6\n'
          '② ×2: 2x−y=2\n'
          '한 줄: 두 줄을 정수로 만든 뒤 소거',
      '왜 둘 다 ×2인가. 첫째 분모 2, 둘째 분모 2야. 곱한 뒤 가감·대입으로 (예: x=2, y=2)를 얻고 원래 분수 식에 검산해.',
    ),
    d(
      '【4. 대화 예제】\n'
          '(x)/(2) + y = 3, x − (y)/(2) = 1\n'
          '정수화 후 예: x=2, y=2\n'
          '검산: 1+2=3, 2−1=1\n'
          '한 줄: 검산은 분수 원식에',
      '같이 지우자.\n'
          '\n'
          '대화. “첫째만 ×2 하고 둘째는 그대로 더하면?”\n'
          '— 둘째가 분수인 채로 섞여. 두 줄 모두 정수로 만든 뒤 소거해.\n'
          '\n'
          '(2)/(2)+2=3, 2−(2)/(2)=1 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '한 항만 곱하면 안 됨\n'
          '한 식만 정수화하고 소거하면 안 됨\n'
          '원래 분수 식 검산을 빼먹으면 안 됨\n'
          '한 줄: 식 전체 ×LCD, 두 식, 원식 검산',
      '대화. “(x)/(2)만 2배 하면 x가 되잖아.”\n'
          '— y와 3에도 2가 곱해져야 그 저울이 유지돼. x+2y=6.\n'
          '\n'
          '여기서는 ‘숫자 분모 연립’을 봐. 단항식 분모의 분모 조건 이야기는 분모에 x가 있는 방정식과 구분해.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '연립+분수 = 정수화 후 소거\n'
          '다음에: 해 검산 (전 구간 공통)\n'
          '한 줄: 풀었으니 저울에 다시 올린다',
      '분수 연립까지 풀 수 있으면, 다음에 검산만 따로 연습해. 모든 방정식의 마지막 습관이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-12 일차방정식 — 해 검산
  // ═══════════════════════════════════════════════════════════

  static final eq12 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 전 구간 공통\n'
          '구한 x를 원래 식에 대입\n'
          '좌 = 우 ?\n'
          '한 줄: 답을 저울에 다시 올린다',
      '앞에서 여러 길로 x를 구했어. 지금은 그 값이 진짜 해인지 확인하는 일만 해. 검산은 실수 방지 장치야.\n'
          '\n'
          '대화. “풀이 과정에서 이미 맞았잖아?”\n'
          '— 부호·분모 조건·이항을 한 번 빠뜨리면 과정은 그럴듯해도 답이 틀려. 원식이 최종 심판이야.',
    ),
    d(
      '【2. 정의 · 왜 원래 식인가】\n'
          '풀이 중 부호·분모 조건 실수 가능\n'
          '대입 한 방이 최종 심판\n'
          '한 줄: 변형 식이 아니라 처음 저울',
      '왜 원식인가. 풀이 중에 양변에 0을 곱하거나 분모를 없애면, 해가 늘거나 가짜 해가 생길 수 있어. 처음 식에 넣어야 ‘그 문제의 저울’을 시험해.\n'
          '\n'
          '참/거짓 문항, 보기 고르기도 같은 대입이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '방법\n'
          '① 대입\n'
          '② 좌·우 따로 계산\n'
          '③ 같으면 해\n'
          '한 줄: 좌와 우를 각각 숫자로',
      '왜 따로 계산하나. 좌=우를 한 줄로 이어서 다시 풀면 같은 실수를 반복해. 왼쪽 숫자와 오른쪽 숫자를 비교해.\n'
          '\n'
          '분모가 0이 되는지도 이 자리에서 봐.',
    ),
    d(
      '【4. 대화 예제】\n'
          '3x+4=13, x=3\n'
          '좌 9+4=13 = 우 ✓\n'
          'x=2이면 6+4=10 ≠ 13 → 오답\n'
          '한 줄: 맞는 값과 틀린 값을 나란히 본다',
      '같이 올리자.\n'
          '\n'
          '대화. “변형한 3x=9에 넣으면 더 쉽지 않아?”\n'
          '— 3x=9는 이미 −4를 한 식이야. 그 과정이 틀렸으면 검산이 속아. 처음 3x+4=13에 넣어.\n'
          '\n'
          '연립은 두 식 모두에 넣어.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '변형 식에만 대입하면 안 됨\n'
          '좌우를 다시 ‘풀면’ 안 됨\n'
          '분모 0을 안 보면 안 됨\n'
          '한 줄: 원식, 숫자 비교, 분모 조건',
      '대화. “답이 보기와 같으니 검산 생략해도 되지?”\n'
          '— 보기가 함정인 경우가 많아. 대입 10초가 점수야.\n'
          '\n'
          '특수해(0=0, 0=1)도 ‘아무 수 대입’으로 느낌이 와. 그 이야기는 14야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '검산 = 저울에 다시 올리기\n'
          '다음에: 문장제 (말 → 식)\n'
          '한 줄: 식을 믿을 수 있으니 말을 식으로 옮긴다',
      '숫자를 검산할 수 있으면, 다음에 문장을 식으로 번역한 뒤 같은 검산을 해.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-13 일차방정식 — 문장제
  // ═══════════════════════════════════════════════════════════

  static final eq13 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 문장 → 식\n'
          '번역 후 아는 풀이 선택\n'
          '한 줄: 말의 저울을 식의 저울로',
      '앞에서 식을 풀고 검산했어. 지금은 말이 먼저 주어져. 새 계산이 아니라 형태 인식 + 예전 루틴이야.\n'
          '\n'
          '대화. “문장제는 유형을 외워야 해?”\n'
          '— 키워드가 연산을 가리켜. 미지수를 정한 뒤 한 줄 등식으로 옮겨.',
    ),
    d(
      '【2. 정의 · 왜 번역인가】\n'
          '패턴\n'
          '~배 → ax\n'
          '더·빼 → ±\n'
          'k배 합 → k(x+a)\n'
          '합·차 → 연립\n'
          '한 줄: 무엇을 x로 둘지 한 줄로 적는다',
      '왜 먼저 x를 정하나. ‘어떤 수’가 두 번 다른 말로 나오면 같은 x인지 확인해야 해. 두 양이면 연립이야.\n'
          '\n'
          '번역이 틀리면 아무리 계수 나누기를 잘해도 다른 저울을 푸는 셈이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '3배에 2를 더하면 17\n'
          '3x+2=17\n'
          '3x=15 → x=5\n'
          '한 줄: 말 → 식 → 엔진 → 검산',
      '왜 3x+2인가. ‘3배’가 계수 3, ‘더하면’이 +2, ‘17’이 우변이야. 이후는 계수 나누기야.\n'
          '\n'
          '검산은 말로 되돌려. 5의 3배는 15, 더하기 2는 17이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '3배에 2를 더하면 17 → x=5\n'
          '합 10, 차 2 → 연립 (6, 4)\n'
          '한 줄: 한 양이면 일차, 두 양이면 연립',
      '같이 옮기자.\n'
          '\n'
          '대화. “합과 차가 나오면?”\n'
          '— x+y=10, x−y=2야. 가감법의 전형이야. 더하면 2x=12 → x=6, y=4야.\n'
          '\n'
          '검산: 말로 ‘합 10, 차 2’가 맞는지 봐.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '미지수 정의를 안 적으면 안 됨\n'
          '‘더하면’과 ‘더해진 것’을 섞으면 안 됨\n'
          '단위·누구의 값인지를 바꾸면 안 됨\n'
          '한 줄: x가 무엇인지 쓰고 말로 검산',
      '대화. “큰 수를 x로 두면 식이 달라지지 않아?”\n'
          '— 정의만 지키면 돼. 작은 수를 x로 두면 큰 수는 x+2처럼 달라져. 식을 정의에 맞춰.\n'
          '\n'
          '번역 후 숫자 검산만 하고 문장과 안 맞춰 보면 다른 문제를 푼 셈이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '문장제 = 번역 + 예전 엔진\n'
          '다음에: 특수해(무해·항등)\n'
          '한 줄: 말이 식이 됐으니, x가 사라지는 식을 본다',
      '한 줄 등식으로 옮길 수 있으면, 다음에 정리 후 x가 사라지고 0=0 또는 0=1만 남는 이야기를 봐.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-14 일차방정식 — 특수해(무해·항등)
  // ═══════════════════════════════════════════════════════════

  static final eq14 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 양변 x 모으기\n'
          '모은 뒤 특수 결과\n'
          '0 = 0 → 모든 수\n'
          '0 = k(≠0) → 해 없음\n'
          '한 줄: x가 사라지면 참·거짓만 남는다',
      '앞에서 양변의 x를 모았어. 가끔 x가 통째로 사라져.\n'
          '\n'
          '대화. “x가 없으면 틀린 문제 아니야?”\n'
          '— 아니야. 저울에 추를 정리했더니 빈 접시만 남은 상황이야. 빈=빈이면 언제든 균형, 빈=1이면 언제든 기울어져.',
    ),
    d(
      '【2. 정의 · 왜 0=0 / 0=1 인가】\n'
          '0=0: 어떤 x를 넣어도 저울 균형\n'
          '0=2: 어떤 x를 넣어도 기울어짐\n'
          '항등식 vs 모순식\n'
          '한 줄: 항상 참 / 항상 거짓',
      '왜 모든 수인가. 2x+3=2x+3은 양변을 같이 줄이면 0=0이야. 어떤 수를 넣어도 같은 무게야. 그래서 해가 모든 수(모든 실수)야.\n'
          '\n'
          '2x+3=2x+5는 0=2야. 빈 접시에 2가 올라 있어. 어떤 x로도 맞출 수 없어. 해 없음.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '① 2x+3=2x+3 → 0=0 → 모든 수\n'
          '② 2x+3=2x+5 → 0=2 → 해 없음\n'
          '한 줄: 정리 후 상수 등식만 판정',
      '왜 이항이 같은가. 양변 −2x −3을 하면 남는 것이 진실만 보여 줘. 풀이 과정은 양변 x 모으기와 같고, 마지막 한 줄의 읽기만 달라.\n'
          '\n'
          '답 표기: 모든 수 / 해 없음. x=0이라고 쓰면 안 돼.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① 2x+3=2x+3 → 모든 수\n'
          '② 2x+3=2x+5 → 해 없음\n'
          '한 줄: 아무 수를 넣어 보면 감이 온다',
      '같이 이야기를 읽자.\n'
          '\n'
          '대화. “0=0이면 x=0 아니야?”\n'
          '— 0=0은 ‘x에 대한 조건이 없다’는 뜻이야. 0을 넣어도 참, 7을 넣어도 참이야. 그래서 모든 수야.\n'
          '\n'
          '대화. “0=1인데 근의 공식으로 풀면?”\n'
          '— 일차에서는 공식이 없어. 모순이 보이면 멈춰.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '0=0을 x=0으로 쓰면 안 됨\n'
          '0=2를 0=0로 고치면 안 됨\n'
          '‘해가 없다’와 ‘x=0’을 섞으면 안 됨\n'
          '한 줄: 사라진 뒤 참이면 모든 수, 거짓이면 없음',
      '대화. “아무 수나 되니까 답을 안 써도 되지?”\n'
          '— ‘모든 수’라고 써야 해. 빈 칸은 해 없음과 구분이 안 돼.\n'
          '\n'
          '검산: ①에 4를 넣으면 11=11. ②에 4를 넣으면 11=13.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '특수해 = 정리 후 상수 등식 판정\n'
          '다음에: 비례식 방정식\n'
          '한 줄: 빈 저울을 봤으니 비를 한 줄 등식으로',
      'x가 남는 보통 해, 모든 수, 해 없음. 세 갈래를 구분하면 양변 x는 끝이야. 다음에 비 a:b=c:x를 교차곱으로 일차로 바꿔.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-EQ-15 일차방정식 — 비례식 방정식
  // ═══════════════════════════════════════════════════════════

  static final eq15 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 비와 방정식\n'
          'a:b = c:x\n'
          '외항 곱 = 내항 곱\n'
          'a·x = b·c → ax=k (계수 나누기)\n'
          '한 줄: 비도 결국 일차방정식',
      '앞에서 한 줄 등식을 풀었어. 지금은 비가 등식으로 주어져. 비례식도 교차곱하면 일차방정식이야.\n'
          '\n'
          '대화. “(a)/(b)=(c)/(x)랑 다른 거야?”\n'
          '— 같은 교차곱이야. 가:나=다:라와 분수 두 개의 같음은 한 이야기야.',
    ),
    d(
      '【2. 정의 · 왜 외항·내항인가】\n'
          '가 : 나 = 다 : 라\n'
          '→ 가×라 = 나×다\n'
          '한 줄: 저울에 비를 올려도 한 줄 등식',
      '왜 곱이 같나. (a)/(b)=(c)/(x)의 양변에 bx를 곱하면 ax=bc야. 바깥끼리, 안끼리 곱과 같아.\n'
          '\n'
          '분모가 0이 되면 비 자체가 없어. x≠0, 주어진 항 ≠0을 봐.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2:3 = 4:x\n'
          '2x=12 → x=6\n'
          '(3)/(5) = (6)/(x)\n'
          '3x=30 → x=10\n'
          '한 줄: 교차곱 후 계수 나누기',
      '왜 2x=12인가. 외항 2와 x, 내항 3과 4. 2·x=3·4야. 이후 ÷2는 계수를 나누는 거야.\n'
          '\n'
          '검산: (2)/(3)=(4)/(6). 기약하면 같은 비야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① 2:3 = 4:x → x=6\n'
          '② (3)/(5) = (6)/(x) → x=10\n'
          '한 줄: 위치만 확인하고 곱한다',
      '같이 교차하자.\n'
          '\n'
          '대화. “2:3=4:x에서 2·4=3x 아니야?”\n'
          '— 그건 앞 두 수의 곱과 뒤의 곱이야. 외항은 2와 x, 내항은 3과 4야. 2x=12.\n'
          '\n'
          '검산: (2)/(3)=(4)/(6) ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '외·내항 위치를 바꾸면 안 됨\n'
          '분모 0을 허용하면 안 됨\n'
          '기약하지 않은 채 다른 비로 보면 안 됨\n'
          '한 줄: 바깥×바깥, 안×안, 분모≠0',
      '대화. “비를 항만 섞어 써도 되지?”\n'
          '— 2:3=x:4로 위치가 바뀌면 식이 달라져. 주어진 순서를 그대로 교차해.\n'
          '\n'
          '답이 분수면 기약분수로 두면 돼.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '비례식 = 교차곱 → 계수 나누기\n'
          '일차방정식 줄기 마무리 근처\n'
          '한 줄: 비를 등식으로 바꿨으면 연습한다',
      '일차방정식 줄기는 저울 균형 → 정리 → 검산 → 특수해 → 비야. 연립은 저울 두 개, 절댓값은 거리 두 점이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 부등식 (저울이 한쪽으로 기운 상태 · 수직선 위 해 구간)
  // ═══════════════════════════════════════════════════════════

  // 부등식 시각: `__DIAGRAM:mineq_*` → quiz_screen TheoryInequalityNumberLine

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-01 부등식 — 부등호의 의미
  // ═══════════════════════════════════════════════════════════

  static final ineq01 = <String>[
    d(
      '【1. 시작】\n'
          '방정식 ↔ 부등식\n'
          '=  → 해는 \'수\'\n'
          '>,<,≥,≤ → 해는 \'구간\'\n'
          '부등식 = 저울이 한쪽으로 기운 상태\n'
          '한 줄: 기울어진 저울을 만족하는 x 전체',
      '방정식에서 익힌 이동·나누기를 그대로 쓰되, 음수를 곱·나눌 때 방향이 뒤집혀.\n'
          '\n'
          '대화. “부등식은 답이 여러 개야?”\n'
          '— 한 점이 아니라 구간이야. x>2는 2보다 큰 모든 수야. 구하는 값은 기운 저울을 만족하는 x 전체야.',
    ),
    d(
      '【2. 정의 · 왜 구간인가】\n'
          '> 보다 큼\n'
          '≥ 이상(포함)\n'
          '< 보다 작음 · ≤ 이하\n'
          '한 줄: 기호 뜻만 정확히, 해는 수직선 위 구간',
      '왜 점 하나가 아닌가. 저울이 오른쪽으로 기운 상태는 ‘이쪽이 더 무겁다’는 범위야. 수평(=)인 그 한 점만 해가 아니야.\n'
          '\n'
          '≥, ≤는 그 끝점(균형)을 포함해. >, <는 끝점을 빼.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'x>2 와 x=2 의 차이\n'
          '한 줄: 균형 한 점 vs 기운 반직선',
      'x=2: 점 하나 (저울 균형).\n'
          'x>2: 2보다 큰 모든 수 (기운 상태). 수직선에서 오른쪽으로 끝없이 가.\n'
          '\n'
          '방정식 루틴은 나중에 쓰되, 지금은 기호가 ‘구간’을 뜻한다는 것만 붙들어.',
    ),
    d(
      '【4. 대화 예제】\n'
          'x>2 : 점 하나가 아님\n'
          'x≥2 : 2를 포함\n'
          '한 줄: 끝점 포함 여부를 말로 말한다',
      '같이 구별하자.\n'
          '\n'
          '대화. “x>2에 2를 넣으면?”\n'
          '— 2>2는 거짓이야. 저울이 수평이라 부등식(기운 상태)이 아니야.\n'
          '\n'
          '대화. “x≥2는?”\n'
          '— 2도 되고, 3도 돼. 이상·이하는 끝을 넣어.',
    ),
    '__DIAGRAM:mineq_gt__',
    d(
      '【5. 자주 하는 실수】\n'
          '해를 한 숫자로만 쓰면 안 됨\n'
          '>와 ≥를 같은 말로 읽으면 안 됨\n'
          '방정식과 답의 형태를 섞으면 안 됨\n'
          '한 줄: 점인가 구간인가를 먼저 말한다',
      '대화. “x>2의 답이 3 아니야? 예가 3이잖아.”\n'
          '— 3은 해의 한 예야. 해 전체는 2보다 큰 모든 수야.\n'
          '\n'
          '다음에 수직선 그림과 연결해.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '부등식 = 기운 저울, 해 = 구간\n'
          '다음에 해 그래프 읽기에서 수직선 그림과 연결\n'
          '한 줄: 뜻을 알았으니 선 위에 칠한다',
      '기호 뜻을 말했으면, 다음에 ○/●와 화살로 같은 해를 그려.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-02 부등식 — 수직선에서 해 읽기
  // ═══════════════════════════════════════════════════════════

  static final ineq02 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 기호 → 그림\n'
          '> < → 열린 ○\n'
          '≥ ≤ → 닫힌 ●\n'
          '오른쪽 = 큰 수\n'
          '한 줄: 포함이면 ●, 미포함이면 ○',
      '앞에서 해가 구간임을 봤어. 지금은 그 구간을 수직선에 칠해.\n'
          '\n'
          '대화. “왜 동그라미가 두 가지야?”\n'
          '— 끝점이 해에 들어가면 ●, 안 들어가면 ○야. 기울어진 저울의 해를 선 위에 칠하는 언어야.',
    ),
    d(
      '【2. 정의 · 왜 ○/● 인가】\n'
          '끝점이 해에 들어가면 ●\n'
          '안 들어가면 ○\n'
          '화살 = 그 방향으로 계속\n'
          '한 줄: 그림이 포함 여부를 보여 준다',
      '왜 빈 원인가. x>2에서 2는 해가 아니므로 그 점을 비워 둬. x≥2는 2가 해이므로 채워.\n'
          '\n'
          '화살은 ‘그쪽으로 끝없이’야. 큰 수는 오른쪽, 작은 수는 왼쪽.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '① x>2 → 2에 ○, 오른쪽\n'
          '② x≤−1 → −1에 ●, 왼쪽\n'
          '한 줄: 끝점 + 포함 + 방향',
      '세 가지만 읽으면 그림이 완성돼. 끝점의 수, 포함 여부, 어느 쪽으로 칠할지야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① x>2\n'
          '② x≤−1\n'
          '한 줄: 말로 그린 뒤 그림과 맞춘다',
      '같이 칠하자.\n'
          '\n'
          '대화. “x≤−1은 오른쪽 아니야? 1이 더 크잖아.”\n'
          '— −1보다 작거나 같은 쪽이므로 왼쪽이야. 0, 1은 더 커서 해가 아니야.\n'
          '\n'
          '① 2에 ○, 오른쪽. ② −1에 ●, 왼쪽.',
    ),
    '__DIAGRAM:mineq_gt__',
    '__DIAGRAM:mineq_le__',
    d(
      '【5. 자주 하는 실수】\n'
          '○/● 를 반대로 쓰면 안 됨\n'
          '왼쪽·오른쪽을 크기와 반대로 보면 안 됨\n'
          '화살을 양쪽으로 그리면 안 됨\n'
          '한 줄: 끝점·포함·방향 세 가지',
      '대화. “음수니까 무조건 왼쪽?”\n'
          '— 끝점이 음수여도 x>−1이면 오른쪽(큰 쪽)이야. 부호가 아니라 부등호 방향이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '수직선 = 기운 저울의 그림 언어\n'
          '다음에: 양변 더하기·빼기 (방향 유지)\n'
          '한 줄: 그렸으니 상수를 옮겨 본다',
      '그림을 읽을 수 있으면, 다음에 방정식의 상수 옮기기처럼 양변에 ±를 해도 부등호가 유지됨을 봐.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-03 부등식 — 양변 더하기·빼기
  // ═══════════════════════════════════════════════════════════

  static final ineq03 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 방정식 상수 옮기기\n'
          '양변 +a, −a\n'
          '방향 그대로\n'
          '한 줄: 이동은 같고, 부등호는 유지',
      '앞에서 해를 수직선에 칠했어. 지금은 상수를 옮겨. 방정식과 같은 이동이야.\n'
          '\n'
          '대화. “더하면 방향이 바뀌지 않아?”\n'
          '— 아니야. 기운 저울 양쪽에 같은 무게를 더해도 기운 방향은 같아. 반전은 음수 곱에서만 일어나.',
    ),
    d(
      '【2. 정의 · 왜 방향이 유지되나】\n'
          '양변에 같은 수 ±\n'
          '→ 대소 관계 불변\n'
          '한 줄: 3<5 이면 3+2<5+2',
      '왜 유지되나. 두 수의 차만 같고 순서는 그대로야. 빼기도 같아. 3<5 → 3−1<5−1.\n'
          '\n'
          '저울 양쪽에 같은 추를 올리거나 내려도, 어느 쪽이 무거운지는 그대로야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'x+3>7\n'
          '양변 −3 → x>4\n'
          '수직선: 4에 ○, 오른쪽\n'
          '한 줄: 이항 후 기호를 그대로 쓴다',
      '왜 −3인가. x 옆의 +3을 떼는 일은 방정식과 같아. 기호 >는 따라와. 끝점 4는 포함하지 않아.',
    ),
    d(
      '【4. 대화 예제】\n'
          'x+3>7 → x>4\n'
          '한 줄: 옮긴 뒤 수직선으로 확인',
      '같이 옮기자.\n'
          '\n'
          '대화. “양변 −3 하면 x>4. 4를 넣으면 맞나?”\n'
          '— 4+3=7>7은 거짓이야. 그래서 ○야. 5를 넣으면 8>7로 참이야. 오른쪽이 맞아.',
    ),
    '__DIAGRAM:mineq_gt__',
    d(
      '【5. 자주 하는 실수】\n'
          '± 했는데 기호를 뒤집으면 안 됨\n'
          '한쪽만 더하면 안 됨\n'
          '끝점 포함을 바꾸면 안 됨\n'
          '한 줄: 같은 수 ±, 방향·포함 유지',
      '대화. “방정식에서 이항하면 부호가 바뀌니까 부등호도 바꾸면 되지?”\n'
          '— 항의 부호와 부등호 방향은 다른 이야기야. ±는 방향을 건드리지 않아. 뒤집기는 음수 곱에서만이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '양변 ± = 방향 유지\n'
          '다음에: 양수 곱·나누기\n'
          '한 줄: 추를 옮겼으니 양수 배율을 본다',
      '더하고 빼는 일은 방정식과 같아. 다음에 양수로 곱·나누면 여전히 방향이 유지돼. 음수는 그다음이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-04 부등식 — 양수 곱·나누기
  // ═══════════════════════════════════════════════════════════

  static final ineq04 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: ÷·× 양수\n'
          '방향 그대로\n'
          '(방정식 ÷a, a>0)\n'
          '한 줄: 양수로 나누면 부등호가 안 바뀐다',
      '앞에서 ±는 방향을 유지했어. 지금은 양수 배율이야. 기운 정도만 스케일이 바뀌어.\n'
          '\n'
          '대화. “나누면 항상 뒤집히는 거 아니야?”\n'
          '— 아니야. 그 스위치는 다음 레벨(음수)이야. 지금 나눈 수가 양수인지 먼저 봐.',
    ),
    d(
      '【2. 정의 · 왜 양수는 유지인가】\n'
          '양수 배는 대소 유지\n'
          '2<3 → 4<6\n'
          '한 줄: 양수 배율은 순서를 보존한다',
      '왜 2<3 → 4<6인가. 둘 다 2배로 키워도 더 작은 쪽이 여전히 작아. 수직선에서 두 점이 0의 같은 쪽에 있으면, 늘리거나 줄여도 좌우 순서가 같아.\n'
          '\n'
          '음수는 다음 레벨에서 좌우를 거울처럼 뒤집어. 지금과 그 레벨을 섞지 마.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2x≥8\n'
          '÷2 → x≥4\n'
          '수직선: 4에 ●, 오른쪽\n'
          '한 줄: 양수 2로 나눠 기호 유지',
      '왜 ●인가. ≥가 유지되므로 4가 포함돼. 2x=8인 균형점도 해가 돼.',
    ),
    d(
      '【4. 대화 예제】\n'
          '2x≥8 → x≥4\n'
          '5x<10 → x<2\n'
          '한 줄: 나눈 수가 +인지 말하고 유지',
      '같이 나누자.\n'
          '\n'
          '대화. “2x≥8에서 2로 나누면 x≥4. 4를 넣으면?”\n'
          '— 2·4=8≥8, 참. ●가 맞아.\n'
          '\n'
          '음수 계수 −2x≥8은 다음 레벨이야. 여기서 뒤집지 않아.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '양수인데 뒤집으면 안 됨\n'
          '나눈 수의 부호를 안 보면 안 됨\n'
          '≥의 ●를 ○로 바꾸면 안 됨\n'
          '한 줄: 양수면 유지, 포함은 기호 그대로',
      '대화. “부등식은 나누면 항상 뒤집는 거래.”\n'
          '— 반은 맞아. 음수일 때만이야. 이 레벨은 양수만 다뤄. 다음 05가 ‘왜 음수면 뒤집히나’야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '양수 ×÷ = 방향 유지\n'
          '다음에: 음수 곱·나누기 (방향 반전!)\n'
          '한 줄: 스케일을 봤으니 거울을 본다',
      '양수 배는 순서를 지켜. 다음에 음수를 곱하면 수직선이 뒤집혀 부등호가 따라 뒤집혀.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-05 부등식 — 음수 곱·나누기
  // ═══════════════════════════════════════════════════════════

  static final ineq05 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '핵심 · 새 스위치\n'
          '앞에서: 양수 ×÷ 는 방향 유지\n'
          '지금: 음수 ×÷ → 부등호 반전\n'
          '2<3 이지만 −2>−3\n'
          '한 줄: 부등식 = 등식 루틴 + 반전 스위치',
      '앞에서 양수로 나눠도 기호가 그대로였어. 지금은 음수를 곱하거나 나눠. 방정식에는 없는 ‘방향 반전’이야.\n'
          '\n'
          '대화. “왜 갑자기 기호를 바꾸는데?”\n'
          '— 기운 저울을 통째로 뒤집으면 어느 쪽이 무거운지가 바뀌어. 수직선에서는 0을 기준으로 좌우가 거울처럼 바뀌어.',
    ),
    d(
      '【2. 정의 · 왜 뒤집히나】\n'
          '음수 배는 수직선에서 좌우를 뒤집음\n'
          '작은 수가 큰 수 쪽으로 감\n'
          '그래서 부등호를 반드시 뒤집음\n'
          '한 줄: 거울에 비추면 왼쪽·오른쪽이 바뀐다',
      '왜 2<3인데 −2>−3인가. 2는 3보다 왼쪽(작음)이야. 둘 다 ×(−1)하면 0을 기준으로 뒤집혀 −2는 −3보다 오른쪽(큼)이야. 순서가 반대가 되므로 기호를 뒤집어.\n'
          '\n'
          '저울로 말하면, 왼쪽이 더 가벼웠는데 접시를 통째로 뒤집으면 가벼운 쪽이 반대편으로 가. 기운 방향이 바뀌어.\n'
          '\n'
          '양수 배는 이 거울이 없어. 음수일 때만 스위치가 켜져.',
    ),
    d(
      '【3. 짧은 유도】\n'
      '−2x < 6\n'
          '양변 ÷(−2)\n'
          '→ x > −3   (방향 반전!)\n'
          '수직선: −3에 ○, 오른쪽\n'
          '한 줄: 나눈 수가 음수면 기호를 뒤집는다',
      '왜 >로 바뀌나. 양변을 −2로 나누는 일은 각 변에 (−1)/(2)를 곱하는 일과 같아. −1이 들어가므로 거울이 한 번 적용돼.\n'
          '\n'
          '검산: x=0(>−3)을 넣으면 0<6 참이야. x=−4(<−3)를 넣으면 8<6 거짓이야. 뒤집지 않고 x<−3으로 두면 검산이 바로 실패해.',
    ),
    d(
      '【4. 대화 예제】\n'
          '−2x < 6 → x > −3\n'
          '한 줄: 한 값을 넣어 기울기를 확인한다',
      '같이 뒤집자.\n'
          '\n'
          '대화. “−2x<6을 −2x만 나누면 x<−3 아니야?”\n'
          '— 숫자만 나누고 기호를 그대로 두면, 거울을 안 본 거야. 정답은 x>−3이야.\n'
          '\n'
          '대화. “검산은 어떻게?”\n'
          '— 경계 근처에서 한 점을 넣어. −3보다 큰 0을 넣으면 참, 작은 −4를 넣으면 거짓이어야 해.',
    ),
    '__DIAGRAM:mineq_flip__',
    d(
      '【5. 자주 하는 실수】\n'
          '음수로 나누고 방향을 그대로 두면 안 됨\n'
          '양수 레벨과 같은 규칙으로 보면 안 됨\n'
          '검산 없이 외운 말만 쓰면 안 됨\n'
          '한 줄: 음수면 뒤집고, 한 점으로 확인',
      '대화. “부등식은 나누면 항상 뒤집는 거지?”\n'
          '— 아니야. 양수로 나누면 유지, 음수로 나누면 뒤집기야. 나눈 수의 부호가 스위치야.\n'
          '\n'
          '−x>2를 x>−2로 남기는 실수가 가장 흔해. 양변 ×(−1) → x<−2.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '음수 ×÷ = 부등호 뒤집기\n'
          '다음에: x+a>b 기본 풀이형\n'
          '한 줄: 스위치를 알았으니 기본형을 푼다',
      '부등식의 새 규칙은 이 한 장이야. 이후 레벨은 이항 + 이 스위치야. 기본형 x+a>b부터 다시 쌓아.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-06 부등식 — x+a>b
  // ═══════════════════════════════════════════════════════════

  static final ineq06 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 양변 ± + 기호\n'
          'x+a > b → x > b−a\n'
          '한 줄: 상수 이항만으로 끝나는 기본 풀이형',
      '앞에서 음수 스위치를 배웠어. 지금은 그 스위치가 필요 없는 기본형이야. 저울에서 상수 무게만 옮겨.\n'
          '\n'
          '대화. “왜 다시 덧셈이야?”\n'
          '— 풀이형을 하나씩 쌓아. 계수 나누기·음수 반전은 다음이야. 지금은 ±만.',
    ),
    d(
      '【2. 정의 · 왜 반전이 없나】\n'
          '양변 −a (방향 유지)\n'
          '방정식 상수 옮기기와 동일\n'
          '한 줄: ± 만으로는 반전 없음',
      '왜 기호가 그대로인가. 뒤집히는 건 음수를 곱하거나 나눌 때뿐이야. 상수를 더하고 빼는 일은 방향을 바꾸지 않아.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'x−4 ≤ 1\n'
          '양변 +4 → x ≤ 5\n'
          '수직선: 5에 ●, 왼쪽\n'
          '한 줄: 이항 후 기호·포함 유지',
      '왜 ●인가. ≤가 유지되므로 5가 포함돼. 왼쪽은 ‘5보다 작거나 같음’이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          'x−4 ≤ 1 → x ≤ 5\n'
          '한 줄: 경계 5를 넣어 포함을 확인',
      '같이 옮기자.\n'
          '\n'
          '대화. “5를 넣으면 5−4=1≤1, 맞네.”\n'
          '— 그래서 ●야. 6을 넣으면 2≤1이라 거짓이야. 화살은 왼쪽이야.',
    ),
    '__DIAGRAM:mineq_gt__',
    d(
      '【5. 자주 하는 실수】\n'
          '이항하면서 기호를 뒤집으면 안 됨\n'
          '○/● 를 기호와 다르게 쓰면 안 됨\n'
          '계수 나누기와 섞으면 안 됨\n'
          '한 줄: 이 레벨은 상수만 옮긴다',
      '대화. “x−4≤1이니까 부등식 뒤집어서 x≥5?”\n'
          '— ±에는 거울이 없어. x≤5야. 뒤집기는 다음에 계수 부호를 볼 때야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          'x+a>b = 상수 이동\n'
          '다음에: ax>b (계수 부호 주의)\n'
          '한 줄: 상수를 뗐으니 묶음 부호를 본다',
      '기본 이항 다음은 계수로 나누기야. a>0이면 그대로, a<0이면 뒤집기 스위치를 켜.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-07 부등식 — ax>b
  // ═══════════════════════════════════════════════════════════

  static final ineq07 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 양수·음수 곱셈\n'
          'ax > b\n'
          'a>0: 방향 유지\n'
          'a<0: 방향 반전\n'
          '한 줄: 계수 부호를 먼저 보고 나눈다',
      '앞에서 상수만 옮겼어. 지금은 ax>b야. 음수 계수 = 반전 스위치 ON이야.\n'
          '\n'
          '대화. “3x>12랑 −4x≥8이 같은 나눗셈이지?”\n'
          '— 나누는 동작은 같아. 부호가 달라. 먼저 a>0 / a<0을 표시해.',
    ),
    d(
      '【2. 정의 · 왜 a 부호가 전부인가】\n'
          '÷a 할 때 a의 부호가 전부\n'
          '양수 스케일 vs 음수 뒤집기\n'
          '한 줄: 양수 나누기와 음수 나누기를 한 줄에 모은 엔진',
      '왜 부호만 보나. 양수 배는 순서를 지키고, 음수 배는 거울이야. 이 레벨의 새 내용은 ‘계수를 보고 스위치를 고르는 일’이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '① 3x>12 → x>4\n'
          '② −4x≥8 → x≤−2 (반전!)\n'
          '한 줄: 양수는 유지, 음수는 뒤집기',
      '②에서 양변 ÷(−4). 8÷(−4)=−2이고 기호 ≥가 ≤로 뒤집혀.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① 3x>12 → x>4\n'
          '② −4x≥8 → x≤−2\n'
          '한 줄: 두 예를 나란히 부호로 구별',
      '같이 고르자.\n'
          '\n'
          '대화. “②를 안 뒤집으면 x≥−2 인데, 0을 넣어 볼까?”\n'
          '— −4·0=0≥8 거짓. 0은 해가 아니야. x≤−2가 맞아. 검산이 스위치를 확인해 줘.',
    ),
    '__DIAGRAM:mineq_flip__',
    d(
      '【5. 자주 하는 실수】\n'
          'a 부호를 안 보고 나누면 안 됨\n'
          '음수인데 유지하면 안 됨\n'
          '양수인데 뒤집으면 안 됨\n'
          '한 줄: 나누기 전에 +/− 표시',
      '대화. “계수가 음수면 답도 음수지?”\n'
          '— 아니야. −2x<6 → x>−3이야. 해가 양수도 포함해. 부호가 결정하는 것은 기호 방향이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          'ax>b = 부호 보고 ÷\n'
          '다음에: ax+b>c 혼합\n'
          '한 줄: 나눴으니 이항+나눗셈을 잇는다',
      '계수만 있는 꼴을 봤어. 다음에 상수가 붙으면 06 다음 07 순서야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-08 부등식 — ax+b>c
  // ═══════════════════════════════════════════════════════════

  static final ineq08 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 방정식 계수 나누기\n'
          'ax+b > c\n'
          '이항 후 ÷a (a<0 반전)\n'
          '한 줄: 부등식 버전의 계수 나누기',
      '앞에서 상수형과 계수형을 따로 했어. 지금은 한 식에 둘 다 있어.\n'
          '\n'
          '대화. “방정식이랑 뭐가 달라?”\n'
          '— 단계는 같아. 상수 이동 → 계수 나누기야. 다른 점은 나눌 때 부호를 본다는 거야.',
    ),
    d(
      '【2. 정의 · 왜 두 단계인가】\n'
          '① 양변 −b (유지)\n'
          '② 양변 ÷a (부호 보고 반전)\n'
          '한 줄: 두 단계를 나누면 실수가 줄어든다',
      '왜 한 번에 안 하나. 이항과 반전을 동시에 하면 어느 단계에서 기호가 바뀌었는지 몰라. 먼저 ±로 유지한 뒤, ÷에서만 스위치를 봐.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2x−3≥5\n'
          '2x≥8 → x≥4\n'
          '수직선: 4에 ●, 오른쪽\n'
          '한 줄: −3을 옮긴 뒤 양수 2로 나눔',
      '양변 +3(유지) → 2x≥8. 양변 ÷2(양수, 유지) → x≥4.',
    ),
    d(
      '【4. 대화 예제】\n'
          '2x−3≥5 → x≥4\n'
          '−2x+1<7 → −2x<6 → x>−3\n'
          '한 줄: 둘째는 이항 후 음수 나눗셈',
      '같이 두 단계를 말하자.\n'
          '\n'
          '대화. “−2x+1<7은 방정식처럼 풀면 돼?”\n'
          '— 양변 −1 → −2x<6. 여기까지 기호 그대로야. 그다음 ÷(−2)에서 뒤집혀 x>−3이 돼. 등식 루틴 + 반전이야.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '이항과 나눗셈을 한 줄에 섞으면 안 됨\n'
          '이항 후 계수 부호를 안 보면 안 됨\n'
          '수직선 해 구간을 안 그리면 놓침\n'
          '한 줄: 이동 유지, 나눗셈에서만 스위치',
      '대화. “−2x+1<7을 한 번에 x>…로 썼는데 부호가 헷갈려.”\n'
          '— 중간식 −2x<6을 적어. 검산도 원식에 한 점을 넣어.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          'ax+b>c = 이항 후 부호 보고 ÷\n'
          '다음에: 양변에 x가 있는 부등식\n'
          '한 줄: 한쪽에 x를 모은다',
      '한 변에만 x가 있는 혼합형은 여기까지야. 다음에 양변 x를 모아 같은 엔진으로 가.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-09 부등식 — 양변 x
  // ═══════════════════════════════════════════════════════════

  static final ineq09 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 방정식 양변 x 모으기\n'
          'ax+b > cx+d\n'
          '모으기 후 ÷ (음수 반전)\n'
          '한 줄: x끼리 한쪽, 상수 다른 쪽',
      '앞에서 한쪽에만 x가 있는 혼합형을 풀었어. 지금은 기운 저울 두 변에 x가 있어.\n'
          '\n'
          '대화. “모으면 끝이잖아?”\n'
          '— 모은 계수 부호에 따라 반전 여부가 결정돼. 모은 뒤에는 ax>b, ax+b>c와 같은 방법이야.',
    ),
    d(
      '【2. 정의 · 왜 모은 계수인가】\n'
          '양변 −cx, −b 등\n'
          '→ (a−c)x > d−b\n'
          '한 줄: 모은 계수 부호가 스위치',
      '왜 a−c를 보나. 양변에서 x를 옮기는 일은 ±라서 기호가 유지돼. 뒤집히는 순간은 그다음 ÷(a−c)야. a−c가 음수면 05야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '3x+1 > x+7\n'
          '2x>6 → x>3\n'
          '한 줄: 모으면 양수 계수, 유지',
      '양변 −x −1 → 2x>6. 2>0이므로 ÷2 해도 >.',
    ),
    d(
      '【4. 대화 예제】\n'
          '3x+1 > x+7 → x>3\n'
          'x+5 < 4x−1 → −3x<−6 → x>2\n'
          '한 줄: 둘째는 모인 계수가 음수',
      '같이 모으자.\n'
          '\n'
          '대화. “둘째는 왜 뒤집혀?”\n'
          '— x를 왼쪽으로 모으면 −3x야. 음수로 나누므로 기호가 뒤집혀. 4x를 한쪽에 남겨 3x>6 → x>2로 가도 같은 답이야. 양수 계수가 남게 모으면 편해.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          'x 계수 부호를 안 보면 안 됨\n'
          '모을 때 한 항만 옮기면 안 됨\n'
          '검산 없이 경계만 쓰면 안 됨\n'
          '한 줄: 모은 뒤 +/− , 경계 근처 대입',
      '대화. “경계 3을 넣으면 3·3+1=10, 3+7=10. 같은데 왜 x>3이야?”\n'
          '— 원식이 >라서 같은 점은 해가 아니야. 검산은 경계와 그 옆 점을 함께 봐.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '양변 x = 모은 뒤 08 엔진\n'
          '다음에: 괄호 있는 부등식\n'
          '한 줄: 모았으니 묶음을 펼친다',
      '양변 x를 모을 수 있으면, 다음에 괄호를 전개해 이 꼴로 만들어.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-10 부등식 — 괄호
  // ═══════════════════════════════════════════════════════════

  static final ineq10 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 방정식 분배법칙\n'
          '괄호 전개 후 부등식 루틴\n'
          '한 줄: 분배 → 이항 → ÷계수 (반전 주의)',
      '앞에서 양변 x를 모았어. 지금은 괄호가 있어. 먼저 풀어 익숙한 꼴로 만들어.\n'
          '\n'
          '대화. “양변÷2로 괄호를 먼저 없애도 돼?”\n'
          '— 나눈 수가 양수면 돼. 음수로 나누면 기호를 뒤집어야 해.',
    ),
    d(
      '【2. 정의 · 왜 분배가 먼저인가】\n'
          '분배는 등식·부등식 공통\n'
          '부호 전파 주의\n'
          '한 줄: −(x−1) 등은 모든 항 부호',
      '왜 펼치나. 계수가 숨으면 부호를 못 봐. 전개하면 ax+b>c나 양변 x 꼴이 돼. −(x−1)<3 → −x+1<3처럼 모든 항이 뒤집혀.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2(x−1)<8\n'
          '양변÷2 → x−1<4 → x<5\n'
          '한 줄: 양수 2로 나눠 유지 후 이항',
      '분배 경로: 2x−2<8 → 2x<10 → x<5. 같은 답이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '2(x−1)<8 → x<5\n'
          '−(x+2)≥4 → −x−2≥4 → x≤−6\n'
          '한 줄: 둘째는 부호 전파 후 음수 계수',
      '같이 펼치자.\n'
          '\n'
          '대화. “−(x+2)≥4를 −x+2≥4로 쓰면?”\n'
          '— +2에 마이너스가 안 갔어. −x−2≥4 → −x≥6 → x≤−6. 마지막 ÷(−1)에서 뒤집혀.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '분배 부호를 한 항만 하면 안 됨\n'
          '양변을 음수로 나누고 유지하면 안 됨\n'
          '마지막 반전을 빼먹으면 안 됨\n'
          '한 줄: 모든 항 전개, 마지막 부호',
      '대화. “2(x−1)<8을 2x−1<8로 썼어.”\n'
          '— −1에 2가 안 갔어. 등식 분배와 같은 실수야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '괄호 부등 = 전개 후 엔진\n'
          '다음에: 분수 부등식\n'
          '한 줄: 묶음을 펼쳤으니 분모를 지운다',
      '괄호 다음은 분수야. LCD를 곱할 때 그 수의 부호가 스위치야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-11 부등식 — 분수
  // ═══════════════════════════════════════════════════════════

  static final ineq11 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 방정식 숫자 분수\n'
          'LCD 정수화 후 부등식 루틴\n'
          '(음수 LCD면 반전!)\n'
          '한 줄: 정수를 만든 뒤 처리',
      '앞에서 괄호를 펼쳤어. 지금은 분수가 있어. 분수 방정식처럼 정수로 만들되, 곱한 수의 부호를 봐.\n'
          '\n'
          '대화. “분모가 음수면?”\n'
          '— 일부러 음수를 곱하면 뒤집어야 해. 보통 LCD는 양수로 잡아.',
    ),
    d(
      '【2. 정의 · 왜 LCD 부호인가】\n'
          '양변 × LCD\n'
          'LCD>0 → 유지\n'
          'LCD<0 → 반전\n'
          '한 줄: 곱하는 수가 음수면 스위치',
      '왜 양수 LCD를 권하나. 통분의 크기는 양수로 잡아도 분모가 사라져. 그러면 기호를 건드리지 않아 실수가 줄어들어.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '(x)/(2) + 1 ≤ 4\n'
          '×2 → x+2 ≤ 8 → x ≤ 6\n'
          '한 줄: 양수 2를 곱해 유지',
      '(x)/(2)의 분모 2. 양변 ×2는 양수 배야. 이후 상수 이항이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '(x)/(2) + 1 ≤ 4 → x ≤ 6\n'
          '한 줄: 검산은 원래 분수 식에',
      '같이 지우자.\n'
          '\n'
          '대화. “(x)/(2)만 2배 하면 되지?”\n'
          '— +1과 4에도 2가 곱해져야 저울(기운 상태)이 유지돼. x+2≤8.\n'
          '\n'
          '(6)/(2)+1=4≤4. 끝점 포함 ✓',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '곱한 수의 부호를 안 보면 안 됨\n'
          '한 항만 곱하면 안 됨\n'
          '음수 분모를 양수로 안 고치고 유지만 하면 안 됨\n'
          '한 줄: 양수 LCD를 쓰고 원식 검산',
      '대화. “양변에 −2를 곱하면 분모가 없어지잖아.”\n'
          '— 없어지지만 기호를 뒤집어야 해. 양수 2를 곱하는 편이 안전해.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '분수 부등 = 양수 LCD 후 엔진\n'
          '다음에: 해를 수직선으로\n'
          '한 줄: 풀었으니 그림으로 옮긴다',
      '풀이 엔진은 여기까지야. 다음에 구한 x>a 꼴을 수직선에 칠하는 연습이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-12 부등식 — 해를 수직선으로
  // ═══════════════════════════════════════════════════════════

  static final ineq12 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 풀이 결과 → 그림\n'
          '○/● + 화살\n'
          '기호 해 ↔ 수직선\n'
          '한 줄: 구한 x>a 꼴을 그림으로 옮긴다',
      '앞에서 식을 풀었어. 지금은 그 해를 수직선 위에 칠해. 다음에는 반대 방향(그림→식)을 해.\n'
          '\n'
          '대화. “이미 기호로 답이 있는데 왜 그려?”\n'
          '— 끝점 포함이 기호만 보면 헷갈려. 그림이 검산이야.',
    ),
    d(
      '【2. 정의 · 왜 식→그림인가】\n'
          '≥ ≤ → ● , > < → ○\n'
          '큰 쪽 오른쪽, 작은 쪽 왼쪽\n'
          '한 줄: 이 레벨은 번역 방향이 ‘식에서 그림’',
      '왜 방향을 말하나. 다음에는 그림을 보고 식을 골라. 지금은 가진 식이 출발점이야. 같은 ○라도 화살 방향이 다르면 다른 해가 돼.',
    ),
    d(
      '【3. 짧은 유도】\n'
          'x≥−1, x<3 을 그림으로\n'
          '−1에 ● 오른쪽, 3에 ○ 왼쪽\n'
          '한 줄: 나중에 연립이면 겹친 부분',
      '두 조건을 각각 칠하면, 그리고(교집합)는 겹친 색이야. 이 레벨은 한 조건씩 그리는 연습이 먼저야.',
    ),
    d(
      '【4. 대화 예제】\n'
          'x≥−1 → −1에 ●, 오른쪽\n'
          'x<3 → 3에 ○, 왼쪽\n'
          '한 줄: 끝점 숫자부터 찍고 포함·방향을 말한다',
      '같이 옮기자.\n'
          '\n'
          '대화. “x<3인데 3에 ●를 그리면?”\n'
          '— 3이 들어가 버려. 3<3은 거짓이므로 ○야.\n'
          '\n'
          '이 레벨은 ‘내가 푼 기호’가 입력이야. 그림만 보고 식을 고르는 일은 다음이야.',
    ),
    '__DIAGRAM:mineq_gt__',
    '__DIAGRAM:mineq_le__',
    '__DIAGRAM:mineq_interval__',
    d(
      '【5. 자주 하는 실수】\n'
          '○/● · 방향을 바꾸면 안 됨\n'
          '식 없이 감으로 칠하면 안 됨\n'
          '그림→식 문제와 출발점을 섞으면 안 됨\n'
          '한 줄: 기호를 먼저 쓰고 그대로 그린다',
      '대화. “그림이 있으니 식을 거꾸로 읽으면 되지?”\n'
          '— 그건 다음 레벨의 일이야. 지금은 풀이 결과를 그리는 한 방향만 연습해.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '식 → 수직선\n'
          '다음에: 그림 → 식 고르기\n'
          '한 줄: 칠했으니 이번엔 그림을 읽는다',
      '한 방향 번역을 했으면, 다음에 반대 번역을 해. 같은 ○/● 언어야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-13 부등식 — 수직선 보고 식
  // ═══════════════════════════════════════════════════════════

  static final ineq13 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 해 → 그래프의 반대\n'
          '수직선 보고 식 고르기\n'
          '●/○ · 방향 읽기\n'
          '한 줄: 그림을 기호로 번역한다',
      '앞에서 식을 그림으로 옮겼어. 지금은 출발이 그림이야.\n'
          '\n'
          '대화. “12랑 같은 거 아니야?”\n'
          '— 방향이 반대야. 식→그림은 기호가 있고 그림을 그려. 그림→식은 그림이 있고 기호를 골라.',
    ),
    d(
      '【2. 정의 · 왜 그림→식인가】\n'
          '끝점 수 + 포함 + 방향\n'
          '오른쪽 칠함 → > 또는 ≥\n'
          '왼쪽 칠함 → < 또는 ≤\n'
          '한 줄: 세 가지를 한 줄 기호로',
      '왜 세 가지인가. 끝점 숫자만 맞혀도 방향이 틀리면 다른 부등식이야. 포함만 틀려도 >와 ≥가 갈려.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '2에 ○, 오른쪽 칠함 → x>2\n'
          '−1에 ●, 왼쪽 → x≤−1\n'
          '한 줄: 본 것을 기호 한 줄로',
      '빈 원+오른쪽 = 보다 큼. 채운 원+왼쪽 = 이하. 끝점 숫자를 그대로 써.',
    ),
    d(
      '【4. 대화 예제】\n'
          '2에 ○, 오른쪽 → x>2\n'
          '−1에 ●, 왼쪽 → x≤−1\n'
          '한 줄: 보기 중 고를 때 세 가지를 체크',
      '같이 읽자.\n'
          '\n'
          '대화. “2에 ○, 오른쪽인데 x≥2를 고르면?”\n'
          '— 포함이 틀렸어. ○는 2를 빼므로 >야.\n'
          '\n'
          '대화. “같은 그림인데 x<2는?”\n'
          '— 방향이 반대야. 오른쪽이 큰 쪽이야.',
    ),
    '__DIAGRAM:mineq_le__',
    '__DIAGRAM:mineq_interval__',
    d(
      '【5. 자주 하는 실수】\n'
          '끝점 숫자를 잘못 읽으면 안 됨\n'
          '포함 여부를 무시하면 안 됨\n'
          '화살을 크기와 반대로 읽으면 안 됨\n'
          '한 줄: 숫자·○●·화살을 모두 본다',
      '대화. “왼쪽이니까 무조건 음수 해?”\n'
          '— 끝점이 5이고 왼쪽이면 x≤5처럼 양수도 많이 들어가. 화살은 부호가 아니라 대소야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '그림 → 기호 한 줄\n'
          '다음에: 절댓값 부등식\n'
          '한 줄: 반직선을 읽었으니 안쪽·바깥 구간을 본다',
      '수직선 양방향 번역이 끝나면, 다음에 |x−a|<b 처럼 안쪽 구간과 바깥 두 반직선을 그려.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-18 부등식 — 절댓값 부등식
  // ═══════════════════════════════════════════════════════════

  static final ineq18 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 절댓값 방정식\n'
          '|x−a|<b → 안쪽 구간\n'
          '|x−a|>b → 바깥 두 반직선\n'
          '≤ ≥ → 끝점 포함\n'
          '한 줄: 거리는 점 둘이 아니라 사이·바깥',
      '앞에서 반직선을 읽고 그렸어. 지금은 절댓값이 씌워져 있어. 방정식 |A|=b는 점 두 개, 부등식 |A|<b는 그 사이 구간이야.\n'
          '\n'
          '대화. “왜 안쪽과 바깥이 달라?”\n'
          '— 거리 비유야. a에서 b 미만이면 (a−b, a+b)이야. 거리 b 초과면 그 바깥 양쪽이야.',
    ),
    d(
      '【2. 정의 · 왜 안쪽/바깥인가】\n'
          '거리 < b → 기준점 근처\n'
          '거리 > b → 멀리 양쪽\n'
          '한 줄: ‘그리고’는 안쪽, ‘또는’은 바깥',
      '왜 ‘또는’인가. 바깥은 왼쪽 반직선과 오른쪽 반직선 두 조각이야. 한 줄 구간으로 못 이어. 안쪽은 한 토막이라 ‘그리고/한 줄 구간’이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '① |x−2|<3 → −1 < x < 5\n'
          '② |x−2|≥3 → x≤−1 또는 x≥5\n'
          '한 줄: 끝점 2±3, 안쪽은 사이',
      '2−3=−1, 2+3=5. < 이면 열린 사이. ≥ 이면 끝점을 포함한 바깥.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① |x−2|<3 → −1<x<5\n'
          '② |x−2|≥3 → x≤−1 또는 x≥5\n'
          '한 줄: 안쪽/바깥을 말로 먼저 고른다',
      '같이 거리를 읽자.\n'
          '\n'
          '대화. “|x−2|<3에 x=2를 넣으면 0<3, 맞지? 중심이 해야.”\n'
          '— 안쪽 구간은 중심을 포함해. 바깥형 |x−2|≥3에서 중심 2는 거리 0이라 해가 아니야.',
    ),
    '__DIAGRAM:mineq_abs_in__',
    '__DIAGRAM:mineq_abs_out__',
    d(
      '【5. 자주 하는 실수】\n'
          '안쪽/바깥을 바꾸면 안 됨\n'
          '끝점 포함을 빼먹으면 안 됨\n'
          '바깥을 한 줄 구간으로 쓰면 안 됨\n'
          '한 줄: <는 사이, >는 또는',
      '대화. “|x−2|≥3을 −1≤x≤5로 쓰면 안 돼?”\n'
          '— 그것은 안쪽이야. 바깥은 가운데가 빠져.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '|A|<b 안쪽, |A|>b 바깥\n'
          '다음에: 연립부등식 (두 조건을 동시에)\n'
          '한 줄: 한 거리 조건을 봤으니 두 조건을 겹친다',
      '절댓값 한 조건 다음은, 두 부등식을 동시에(그리고) 또는 둘 중 하나만(또는) 만족하는 구간이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-19 부등식 — 연립부등식
  // ═══════════════════════════════════════════════════════════

  static final ineq19 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연립부등식\n'
          '그리고 → 교집합 ∩\n'
          '또는 → 합집합 ∪\n'
          'a<x<b = (x>a)∩(x<b)\n'
          '한 줄: 두 저울 조건을 동시에 또는 하나만',
      '앞에서 한 조건의 구간을 그렸어. 지금은 조건이 두 개야.\n'
          '\n'
          '대화. “그리고랑 또는이 뭐가 달라?”\n'
          '— 그리고는 겹친 부분만, 또는은 칠한 것을 합친 부분이야. 수직선에서 색이 답을 보여 줘.',
    ),
    d(
      '【2. 정의 · 왜 겹침/합침인가】\n'
          '두 저울 조건을 동시에\n'
          '또는 둘 중 하나만\n'
          '한 줄: 수직선 위 칠한 부분의 겹침/합침이 답',
      '왜 각각 먼저 푸나. 각 부등식을 08 엔진으로 x>… 꼴로 만든 뒤, 그림에서 만나. 한 줄로 억지로 더하면 교·합이 사라져.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '① x>1, x≤4 → 1<x≤4\n'
          '② x≤0 또는 x≥3 → 가운데 (0,3) 제외\n'
          '한 줄: 그리고는 사이, 또는은 양쪽',
      '①은 겹친 토막이야. ②는 왼쪽 반직선과 오른쪽 반직선이야. 절댓값 바깥형과 그림이 비슷해.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① x>1 그리고 x≤4 → 1<x≤4\n'
          '② x≤0 또는 x≥3\n'
          '한 줄: 접속어를 먼저 표시한다',
      '같이 겹치자.\n'
          '\n'
          '대화. “1<x≤4에 1을 넣으면?”\n'
          '— x>1이라 1은 빠져. 4는 ≤라 들어가. 끝점이 양쪽에서 다를 수 있어.',
    ),
    '__DIAGRAM:mineq_closed_int__',
    '__DIAGRAM:mineq_abs_out__',
    d(
      '【5. 자주 하는 실수】\n'
          '그리고/또는 을 바꿔 읽으면 안 됨\n'
          '각각 풀지 않고 한 줄로 섞으면 안 됨\n'
          '겹침이 비었는데 구간을 쓰면 안 됨\n'
          '한 줄: 접속어 → 각각 풀기 → 그림',
      '대화. “x>5 그리고 x<2면 2<x<5 아니야?”\n'
          '— 겹치는 수가 없어. 해 없음이야. 큰 쪽·작은 쪽을 무조건 가운데로 끼우면 안 돼.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '연립부등 = 교집합 또는 합집합\n'
          '다음에: 정수해 개수·최대최소 활용\n'
          '한 줄: 실수 구간을 봤으니 격자점만 센다',
      '해 구간을 읽을 수 있으면, 다음에 그 위 정수만 세거나 가장 큰·작은 정수를 골라.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-14 부등식 — 정수해의 개수
  // ═══════════════════════════════════════════════════════════

  static final ineq14 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 해집합 → 정수만\n'
          '예) 1<x≤4\n'
          '정수: 2, 3, 4 → 3개\n'
          '한 줄: 해 구간 위 정수 점만 골라 센다',
      '앞에서 실수 해 구간을 그렸어. 지금은 그 위 격자점만 세.\n'
          '\n'
          '대화. “1<x≤4면 1부터 4까지 4개 아니야?”\n'
          '— 1은 열린 끝이라 세지 않아. 열린/닫힌 끝점을 조심해.',
    ),
    d(
      '【2. 정의 · 왜 격자점인가】\n'
          '실수 해 ⊂ 수직선\n'
          '정수 해 = 그 위 격자점\n'
          '한 줄: ● 끝점은 세고, ○ 끝점은 안 셈',
      '왜 끝이 중요한가. 개수가 끝점 하나로 달라져. 그림을 그리고 점을 찍는 편이 안전해.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '−2≤x<3 정수 개수\n'
          '−2, −1, 0, 1, 2 → 5개\n'
          '(3 미포함)\n'
          '한 줄: 나열하고 개수를 센다',
      '작은 구간은 나열이 검산이야. 공식보다 빠뜨리지 않는 게 우선이야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '−2≤x<3 → 5개\n'
          '1<x≤4 → 3개\n'
          '한 줄: 양 끝을 말로 포함/제외',
      '같이 찍자.\n'
          '\n'
          '대화. “0은 항상 세?”\n'
          '— 구간에 들어가면 세. −2≤x<3에는 0이 들어가. x>1에는 0이 없어.',
    ),
    '__DIAGRAM:mineq_closed_int__',
    d(
      '【5. 자주 하는 실수】\n'
          '끝점 포함 여부를 무시하면 안 됨\n'
          '음수 정수를 빠뜨리면 안 됨\n'
          '개구간을 닫힌 것처럼 세면 안 됨\n'
          '한 줄: 나열, 양 끝 재확인',
      '대화. “1부터 4까지니까 4−1=3, 끝.”\n'
          '— 공식처럼 빼기만 하면 포함이 사라져. 1<x≤4는 2,3,4야. 4−1=3이 우연히 맞을 뿐이야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '정수 개수 = 구간 위 격자점\n'
          '다음에: 가장 큰·작은 정수해\n'
          '한 줄: 셌으니 양 끝 정수를 고른다',
      '개수를 셀 수 있으면, 다음에 그 중 최대·최소만 물어.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-15 부등식 — 가장 큰·작은 정수해
  // ═══════════════════════════════════════════════════════════

  static final ineq15 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 정수해 중 가장 큰 / 작은 값\n'
          '한 줄: 구간 안 정수만 본 뒤 최대·최소',
      '앞에서 정수를 모두 셌어. 지금은 그 중 끝 값만 골라.\n'
          '\n'
          '대화. “개수를 안 세도 되지?”\n'
          '— 돼. 열린 끝 바로 안쪽, 닫힌 끝 그 점이 후보야.',
    ),
    d(
      '【2. 정의 · 왜 바로 안쪽인가】\n'
          'x<5 정수 → 4가 최대\n'
          'x≥−2 정수 → −2가 최소\n'
          '한 줄: 열린 끝 바로 안쪽, 닫힌 끝은 그 점',
      '왜 5가 아닌가. x<5는 5를 포함하지 않아. 가장 큰 정수는 4야. x≤5이면 5야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '① x<5 가장 큰 정수해 → 4\n'
          '② x≥−2 가장 작은 정수해 → −2\n'
          '한 줄: 포함이면 끝점, 아니면 한 칸 안',
      '반직선이 한쪽으로 열려 있으면 최대 또는 최소가 없을 수 있어. 그 경우는 ‘없다’야.',
    ),
    d(
      '【4. 대화 예제】\n'
          '① x<5 → 4\n'
          '② x≥−2 → −2\n'
          '한 줄: 최대를 묻는지 최소를 묻는지 표시',
      '같이 고르자.\n'
          '\n'
          '대화. “x>−2의 가장 작은 정수해는 −2 아니야?”\n'
          '— −2는 들어가지 않아. −1이야. ≥와 >를 섞으면 답이 한 칸 어긋나.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '개구간/폐구간을 안 보면 안 됨\n'
          '정수가 아닌 끝점을 답으로 쓰면 안 됨\n'
          '최대·최소 질문을 바꾸면 안 됨\n'
          '한 줄: 기호 한 글자가 답을 한 칸 옮긴다',
      '대화. “x<4.2 의 가장 큰 정수해는 4.2?”\n'
          '— 정수해만 골라. 4야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '가장 큰·작은 정수해 = 격자점의 끝\n'
          '다음에: 최소·최대 조건 문장\n'
          '한 줄: 골랐으니 말을 기호로 번역한다',
      '숫자 구간에서 끝을 고를 수 있으면, 다음에 ‘적어도/이하’ 같은 말을 부등호로 옮겨.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-16 부등식 — 최소·최대 조건
  // ═══════════════════════════════════════════════════════════

  static final ineq16 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 활용\n'
          '최소·최대 조건 → 부등식 세우기\n'
          '→ 풀이 · 정수 해석\n'
          '한 줄: 적어도 / 이하 / 초과를 기호로',
      '앞에서 정수 끝을 고르는 법을 봤어. 지금은 문장이 먼저야.\n'
          '\n'
          '대화. “적어도랑 초과가 뭐가 달라?”\n'
          '— 적어도 a는 ≥a (포함). 초과는 > (미포함). 번역이 틀리면 해가 전부 틀려.',
    ),
    d(
      '【2. 정의 · 왜 키워드인가】\n'
          '적어도 a → ≥a\n'
          '이하 → ≤\n'
          '초과 → >\n'
          '미만 → <\n'
          '한 줄: 키워드 표를 머릿속에',
      '왜 표인가. 말이 조금만 바뀌어도 끝점 포함이 바뀌어. ‘이상·이하’는 닫힘, ‘초과·미만’은 열림이야.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '키는 적어도 3개\n'
          'x≥3\n'
          '한 줄: 번역 후 수직선·정수 해석',
      '가능한 개수를 나열할 수 있어. 상한이 없으면 무한히 많을 수 있으니 문제의 다른 조건을 봐.',
    ),
    d(
      '【4. 대화 예제】\n'
          '적어도 3 → x≥3\n'
          '3 미만 → x<3\n'
          '한 줄: 같은 3인데 포함이 다르다',
      '같이 옮기자.\n'
          '\n'
          '대화. “적어도 3개면 x>3 아니야? 3개보다 많아야지.”\n'
          '— ‘적어도 3’은 3을 포함해. 3개도 돼. ‘3개 초과’가 x>3이야.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '키워드 → 기호를 바꾸면 안 됨\n'
          '정수 조건이 필요한데 실수로 끝내면 안 됨\n'
          '상한·하한을 빠뜨리면 안 됨\n'
          '한 줄: 말 한 줄을 기호 한 줄로 검산',
      '대화. “최대 10이면 x<10이지?”\n'
          '— 최대 10은 10을 포함하므로 x≤10이야. ‘10 미만’만 <야.',
    ),
    d(
      '【6. 한눈에 · 다음】\n'
          '조건 문장 = 키워드 번역\n'
          '다음에: 가격·개수 조건\n'
          '한 줄: 말을 옮겼으니 예산 저울을 세운다',
      '적어도/이하를 옮길 수 있으면, 다음에 단가·예산을 ax+b≤c 로 세워.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // M-INEQ-17 부등식 — 가격·개수 조건
  // ═══════════════════════════════════════════════════════════

  static final ineq17 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '연결: 가격·개수\n'
          '예산·재고 조건 → ax+b ≤ c 등\n'
          '한 줄: 문장제인데 답이 구간·정수',
      '앞에서 키워드를 기호로 옮겼어. 지금은 단가와 예산이 나와. 일차방정식 문장제와 비슷하지만 등식이 아니야.\n'
          '\n'
          '대화. “딱 맞게 사면 되지 않아?”\n'
          '— 예산 이하는 ‘그 이하 모두’야. 저울이 한쪽으로만 허용돼.',
    ),
    d(
      '【2. 정의 · 왜 부등식인가】\n'
          '예산 이하 = 저울이 한쪽으로만 허용\n'
          '개수는 보통 음이 아닌 정수\n'
          '한 줄: 등식이 아니라 기운 허용 범위',
      '왜 정수인가. 물건 개수는 −1개가 없고 보통 0,1,2,…야. 식을 푼 뒤 그 격자점만 남겨.',
    ),
    d(
      '【3. 짧은 유도】\n'
          '한 개 200원, 예산 1000원\n'
          '200x ≤ 1000\n'
          'x ≤ 5\n'
          '정수면 x=0,1,…,5\n'
          '한 줄: 세우고 풀고 정수로 자른다',
      '양변 ÷200(양수) → x≤5. 음이 아닌 정수 조건이 붙어.',
    ),
    d(
      '【4. 대화 예제】\n'
          '200x ≤ 1000 → x≤5\n'
          '정수 x=0,…,5\n'
          '한 줄: 최대 개수와 가능한 목록을 구분',
      '같이 세우자.\n'
          '\n'
          '대화. “최대 몇 개야?”\n'
          '— 5개야. 그것이 ‘가장 큰 정수해’가 돼. ‘가능한 개수를 모두’면 0부터 5까지 나열해.\n'
          '\n'
          '검산: 5개=1000원 이하, 6개=1200원 초과.',
    ),
    d(
      '【5. 자주 하는 실수】\n'
          '식을 등식으로만 세우면 안 됨\n'
          '음수 개수를 허용하면 안 됨\n'
          '고정비 b를 빠뜨리면 안 됨\n'
          '한 줄: ≤ 예산, x≥0 정수',
      '대화. “배송비 100원이 있으면 200x=1000으로 빼?”\n'
          '— 200x+100≤1000 → 200x≤900. 고정비는 상수항이야. 등식으로 깎으면 최대가 달라져.',
    ),
    d(
      '【6. 한눈에 · 정리】\n'
          '가격·개수 = 세우기 + 정수 해석\n'
          '부등식 줄기: 기운 저울 + 수직선 해 구간\n'
          '한 줄: 허용 범위를 식으로 남긴다',
      '부등식은 기운 저울이야. 음수 곱에서만 방향이 뒤집히고, 해는 구간이며, 활용은 그 위 정수야.',
    ),
  ];
}
