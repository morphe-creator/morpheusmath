import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 16단원 「속도·가속도와 미분 종합」 개념 페이지.
abstract final class DerivativeUnit16TheoryP1 {
  static List<String> pages() => [
    _chat('1. 위치 속도 가속도를 구별해', [
      _s('원점에 있으면 잠깐 멈춘 거야?'), _t('아니야. 위치 s(t)=0은 원점에 있다는 뜻이고, 정지는 속도 v(t)=0인지로 판단해. 원점을 지나 움직일 수도 있어.'),
      _s('속도와 가속도는 어떻게 구해?'), _t('속도는 위치의 순간변화율 v=s′이고, 가속도는 속도의 순간변화율 a=v′=s′′이야. 위치를 차례로 두 번 미분한 셈이야.'),
      _s('속력은 속도와 같아?'), _t('속력은 방향을 빼고 빠르기만 나타내므로 |v|야. 속도는 음수일 수 있지만 속력은 음수가 아니야.'),
      _fig('__DIAGRAM:der16_motion_quantities__', '위치의 기울기는 속도, 속도의 기울기는 가속도야.'),
      _key(['s=0과 v=0을 구별해.', 'v=s′, a=v′=s′′이야.', '속력은 |v|이고 단위도 구별해.']),
    ]),
    _ox('수직선 운동에서 어떤 시각의 위치가 0이면 그 시각의 속도도 반드시 0이다.', false, '원점을 지나 움직일 수 있으므로 위치 0만으로 정지를 판단할 수 없어.'),
    _mc('위치가 m, 시간이 s 단위인 위치·시간 그래프에서 순간속도를 바르게 나타낸 것은?', const ['그 점의 위치값, 단위 m', '원점까지 거리, 단위 m', '접선 기울기, 단위 m/s²', '접선 기울기, 단위 m/s', '원점 연결선 기울기, 단위 m/s'], 3, '순간속도는 위치 그래프의 접선 기울기이고 단위는 m/s야.'),
    _chat('2. 정지와 방향 전환을 구별해', [
      _s('속도가 0이면 항상 방향을 바꿔?'), _t('아니야. 정지는 v=0이고 방향 전환은 그 시각 양쪽에서 속도 부호가 바뀌는 경우야.'),
      _s('중근에서는 어떻게 돼?'), _t('(t−a)²처럼 짝수 중근이면 양쪽 부호가 같을 수 있어. 잠깐 멈춘 뒤 같은 방향으로 계속 가는 거야.'),
      _s('관측 범위의 끝시각은?'), _t('끝시각 뒤가 주어지지 않았다면 양쪽 부호 변화를 확인할 수 없어. 범위 안의 정지와 내부 방향 전환을 따로 세어.'),
      _fig('__DIAGRAM:der16_direction_change__', '속도 0인 점의 양쪽 부호가 바뀌는지 확인해.'),
      _key(['정지는 v=0이야.', '방향 전환은 전후 속도 부호 변화야.', '시간 범위와 끝시각을 확인해.']),
    ]),
    _ox('0≤t≤4에서 v(t)=(t−2)²인 점은 2초에서 정지하지만 운동 방향은 바뀌지 않는다.', true, '2초 양쪽에서 속도가 모두 양수이므로 같은 양의 방향으로 움직여.'),
    _chat('3. 가속도와 속력 증가를 구별해', [
      _s('가속도가 양수이면 양의 방향으로 빨라져?'), _t('가속도 양수는 속도값이 커진다는 뜻이야. 속도가 음수에서 0 쪽으로 커지면 여전히 음의 방향이고 속력은 오히려 줄어.'),
      _s('속력 증가는 어떻게 판단해?'), _t('v가 0이 아닌 구간에서 v와 a의 부호가 같으면 속력이 커지고, 반대면 줄어.'),
      _s('속도 그래프만으로 무엇을 알 수 있어?'), _t('그래프의 y값 절댓값으로 속력을, 접선 기울기로 가속도를 알 수 있어. 위치 좌표 자체는 몰라도 돼.'),
      _fig('__DIAGRAM:der16_speed_acceleration__', 'v와 a의 부호를 함께 보고 속력 변화를 판단해.'),
      _key(['방향은 v의 부호로 봐.', 'va>0이면 속력 증가, va<0이면 감소야.', '속도 그래프의 기울기는 가속도야.']),
    ]),
    _ox('가속도가 양수인 구간에서는 속도의 부호와 관계없이 반드시 양의 방향으로 움직인다.', false, '가속도는 속도값의 변화 방향이고 운동 방향은 속도의 부호로 정해.'),
    _mc('속도가 0이 아닌 구간에서 음의 방향으로 움직이며 속력이 감소하는 부호 조합은?', const ['v>0, a>0', 'v<0, a<0', 'v<0, a>0', 'v>0, a<0', 'v<0, a=0'], 2, 'v<0이면 음의 방향이고 a>0이면 속도가 0 쪽으로 커져 |v|는 감소해.'),
    _ox('속도·시간 그래프의 값과 접선 기울기로 위치 좌표 없이도 그때의 속력과 가속도를 알 수 있다.', true, '속력은 |v|이고 가속도는 속도 그래프의 접선 기울기야.'),
    _chat('4. 변위와 이동거리를 구별해', [
      _s('갔다가 돌아오면 이동한 것도 0이야?'), _t('끝 위치와 처음 위치가 같으면 변위는 0이지만 지나온 거리는 남아. 이동거리는 구간별 위치 변화의 절댓값을 더해.'),
      _s('평균속도는 어떻게 구해?'), _t('평균속도는 변위를 걸린 시간으로 나눈 값이야. 이동거리 나누기 시간이나 처음·끝 순간속도의 평균과는 달라.'),
      _s('방향을 여러 번 바꾸면?'), _t('속도 0인 내부 시각 중 부호가 바뀌는 점을 모두 찾아 구간을 나누고 각 위치 차의 절댓값을 합해.'),
      _fig('__DIAGRAM:der16_displacement_distance__', '왕복에서는 변위가 상쇄되어도 이동거리는 남아.'),
      _key(['변위는 끝 위치−처음 위치야.', '총 이동거리는 구간별 위치 차의 절댓값 합이야.', '평균속도는 변위/걸린 시간이야.']),
    ]),
    _ox('양의 시간이 걸린 운동에서 처음과 끝의 위치가 같으면 중간에 움직였더라도 평균속도는 0이다.', true, '변위가 0이므로 변위를 시간으로 나눈 평균속도도 0이야.'),
    _ox('어떤 운동에서나 평균속도는 처음과 끝의 순간속도를 산술평균한 값으로 정의한다.', false, '평균속도의 정의는 전체 변위를 전체 시간으로 나눈 값이야.'),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) => TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
  static TheoryChatTurn _fig(String ref, String caption) => TheoryChatTurn.figure(ref, caption: caption);
  static String _ox(String stem, bool answer, String explanation) => TheoryMcPage.encode(badge: '개념이해 OX', stem: stem, options: const ['O','X'], correctIndex: answer ? 0 : 1, left: '그래프의 축과 단위, 속도 부호를 확인해 봐.', right: explanation, polish: false);
  static String _mc(String stem, List<String> options, int answer, String explanation) => TheoryMcPage.encode(badge: '개념이해 객관식', stem: stem, options: options, correctIndex: answer, left: '위치·속도·가속도·속력의 역할을 구별해 봐.', right: explanation, polish: false);
}
