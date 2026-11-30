import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 20단원 「변화율 비교 종합 [심화]」 개념 페이지.
abstract final class DerivativeUnit20TheoryP1 {
  static List<String> pages() => [
    _chat('1. 세 비교는 근거를 따로 확인해', [
      _s('원점 연결선이 더 크면 접선 기울기도 더 크다고 말할 수 있어?'),
      _t('그렇게 바로 이어지지는 않아. 원점 연결선은 f(t)/t, 접선은 f′(t), 두 점의 할선은 (f(b)−f(a))/(b−a)로 서로 다른 값이야. 같은 그림에 있어도 각 비교를 따로 계산해야 해.'),
      _s('같은 함수에서도 순서가 반대일 수 있어?'),
      _t('f(x)=x²+3에서 x=1, 2의 원점 연결선 기울기는 4와 7/2라 앞쪽이 커. 하지만 접선 기울기는 2와 4라 뒤쪽이 더 커. 한 비교가 다른 비교를 대신하지 못한다는 예야.'),
      _s('곡선이 y=x보다 위에 있으면 무엇까지 말할 수 있어?'),
      _t('t>0에서 f(t)>t라면 f(t)/t>1까지 말할 수 있어. f′(t)>1까지 바꾸려면 도함수 자료가 더 필요해. y=x는 기울기 1의 기준선이지 자동으로 곡선의 접선이 되는 선은 아니야.'),
      _fig('__DIAGRAM:der20_three_comparisons__', '원점 연결선·접선·할선의 기울기를 서로 다른 색으로 비교해.'),
      _key([
        '원점 연결선은 f(t)/t, 접선은 f′(t), 할선은 두 점의 차이야.',
        'a<b이면 b−a>0이므로 할선 부등호 방향이 유지돼.',
        'y=x는 기준선일 뿐, 접선 조건은 따로 확인해.',
      ]),
    ]),
    _ox(
      'f는 a, b에서 미분가능하고 0<a<b이다. f(a)>a, f(b)>b만으로 반드시 f′(a)<f′(b)라고 결론 내릴 수 있다.',
      false,
      '두 함숫값 조건은 원점 연결선의 기울기가 1보다 크다는 뜻일 뿐 접선 기울기의 순서를 정하지 못해. 예를 들어 f(x)=x+1에서는 두 미분계수가 같아.',
    ),
    _mc(
      '주어진 정보만으로 접선 기울기 순서가 보장되지 않음을 보이는 방법으로 가장 타당한 것은?',
      const [
        '모든 주어진 자료를 만족하지만 결론이 다른 두 함수를 검산한다.',
        '모양이 다른 그림 두 장만 그린다.',
        '자료 일부만 만족하는 두 함수를 쓴다.',
        '기울기 값을 임의로 정하고 가능하다고 한다.',
        '가정을 만족하는 함수 하나로 결론이 성립함을 보인다.',
      ],
      0,
      '반례는 원래 가정을 모두 만족해야 해. 같은 자료에서 결론이 달라지는 두 함수를 실제 값과 미분계수로 확인하면 정보 부족을 보일 수 있어.',
    ),
    _chat('2. 보장·정보 부족·모순을 구별해', [
      _s('함숫값과 접선 자료가 몇 개 있으면 나머지도 정해져?'),
      _t('자료를 더 줘도 충분하지 않을 수 있어. 같은 끝점 값과 같은 평균변화율을 가지면서 끝점의 접선 순서는 다른 두 함수가 있으면 그 순서는 보장되지 않아.'),
      _s('반례는 비슷하게 생기기만 하면 돼?'),
      _t('아니야. 모든 주어진 조건을 정확히 만족해야 해. 예를 들어 f=x²와 g=x²+2x(x−1)²은 0에서 0, 1에서 1이고 오른쪽 미분계수도 2지만 왼쪽 미분계수는 0과 2로 달라.'),
      _s('구간 전체의 도함수 조건이면 달라져?'),
      _t('연속·미분가능 조건이 있으면 평균값 정리로 내부 c에서 평균변화율=f′(c)를 얻어. 내부 모든 점에서 1<f′<2라면 평균도 반드시 1과 2 사이야. 주어진 평균이 그 범위를 벗어나면 정보 부족이 아니라 모순이야.'),
      _fig('__DIAGRAM:der20_counterexample_pair__', '끝점 자료는 같지만 왼쪽 접선의 기울기가 다른 두 함수를 비교해.'),
      _key([
        '반례는 주어진 조건을 전부 만족해야 해.',
        '구간 전체의 도함수 조건은 평균값 정리로 할선에 전달돼.',
        '평균이 도함수 범위 밖이면 조건을 만족하는 함수가 없어.',
      ]),
    ]),
    _ox(
      'a<b일 때 f(b)−f(a)>b−a와 (f(b)−f(a))/(b−a)<1은 서로 동치이다.',
      false,
      'b−a>0으로 나누므로 부등호 방향은 그대로야. 따라서 할선 기울기>1과 동치이지 <1로 뒤집히지 않아.',
    ),
    _ox(
      'a<b이고 f가 [a,b]를 포함하는 열린구간에서 미분가능할 때, 양끝점의 도함숫값이 모두 1보다 크다는 정보와 구간 내부 모든 점의 도함숫값이 1보다 크다는 정보는 서로 다르다.',
      true,
      '내부 전체의 조건은 평균값 정리에 사용할 수 있지만 양끝의 두 값만으로는 내부 전체를 제한할 수 없어.',
    ),
    _chat('3. 분모와 부호를 확인한 뒤 주장을 합쳐', [
      _s('둘 다 음수인 기울기는 부호만 보면 순서를 알 수 있어?'),
      _t('둘 다 음수라는 사실만으로 어느 쪽이 더 작은지는 몰라. 실제 크기가 더 필요해. 분모가 0이면 비 자체가 정의되지 않는다는 점도 먼저 확인해야 해.'),
      _s('접선의 절편으로 원점 연결선과 비교할 수 있어?'),
      _t('접점 t에서 접선이 y=mx+r이면 f(t)=mt+r이야. t≠0에서 f(t)/t=m+r/t이므로 입력 t의 부호에 따라 비교 방향이 달라져.'),
      _s('양의 절편이면 항상 원점 연결선이 더 커?'),
      _t('t>0이면 더 크지만 t<0이면 더 작아. 예를 들어 y=2x+3에서 t=−1의 원점 연결선 기울기는 −1이고, t=1에서는 5야. 접선 기울기 2와 비교 방향이 반대지.'),
      _fig('__DIAGRAM:der20_tangent_intercept__', '같은 양의 절편도 접점이 음수인지 양수인지에 따라 비교가 달라져.'),
      _key([
        '나누기 전에는 분모가 0인지 먼저 확인해.',
        '음수로 곱하거나 나누면 부등호 방향이 뒤집혀.',
        'f(t)=mt+r에서 f(t)/t=m+r/t를 직접 얻어 비교해.',
      ]),
    ]),
    _mc(
      '원점 연결선·접선 기울기를 결합하는 부등식에서 가장 먼저 확인할 것은?',
      const [
        '나누는 입력이나 기울기가 0인지, 음수로 곱하거나 나누는지 확인한다.',
        '음수 기울기를 모두 절댓값으로 바꾼다.',
        '접선 기울기와 원점 연결선 기울기를 같게 둔다.',
        '곡선이 위쪽이면 모든 비를 양수로 둔다.',
        '접선 기울기가 양수이면 원점 연결선 기울기도 양수라고 둔다.',
      ],
      0,
      '분모가 0이면 비가 정의되지 않고, 음수로 곱하거나 나누면 부등호가 뒤집혀. 식을 결합하기 전에 이 두 가지부터 확인해야 해.',
    ),
    _ox(
      'y=x가 비교 기준선으로 그려져 있어도 접점과 기울기 조건을 별도로 확인하지 않으면 그 선을 y=f(x)의 접선이라고 부를 수 없다.',
      true,
      '어떤 t에서 f(t)=t와 f′(t)=1을 함께 만족해야 y=x가 그 점의 접선이야. 기준선으로 그려졌다는 사실만으로는 부족해.',
    ),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) =>
      TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
  static TheoryChatTurn _fig(String ref, String caption) =>
      TheoryChatTurn.figure(ref, caption: caption);

  static String _ox(String stem, bool answer, String explanation) =>
      TheoryMcPage.encode(
        badge: '개념이해 OX',
        stem: stem,
        options: const ['O', 'X'],
        correctIndex: answer ? 0 : 1,
        left: '무엇이 주어진 정보이고 무엇이 결론인지 나눠 봐.',
        right: explanation,
        polish: false,
      );

  static String _mc(
    String stem,
    List<String> options,
    int answer,
    String explanation,
  ) => TheoryMcPage.encode(
    badge: '개념이해 객관식',
    stem: stem,
    options: options,
    correctIndex: answer,
    left: '분모의 부호와 각 기울기의 정의를 먼저 확인해.',
    right: explanation,
    polish: false,
  );
}
