import 'package:morpheusmath/features/math_training/domain/theory_chat_page.dart';
import 'package:morpheusmath/features/math_training/domain/theory_mc_page.dart';

/// Word 14단원 「그래프와 실근의 개수」 개념 페이지.
abstract final class DerivativeUnit14TheoryP1 {
  static List<String> pages() => [
    _chat('1. 방정식을 교점의 x값으로 읽어', [
      _s('f(x)=k의 실근이 왜 그래프의 교점이야?'),
      _t('곡선 y=f(x)와 수평선 y=k 위에 동시에 놓인 점은 f(x)=k를 만족해. 따라서 서로 다른 실근 수는 서로 다른 교점의 x좌표 개수와 같아.'),
      _s('수평선이 곡선에 닿기만 해도 실근이야?'),
      _t('맞아. 접점도 방정식을 만족해. 중복도는 여러 번일 수 있지만 같은 x좌표는 한 번만 세어.'),
      _fig('__DIAGRAM:der14_intersection_meaning__', '가로지르는 교점과 접점 모두 실근으로 세어.'),
      _key(['교점의 서로 다른 x좌표를 세어.', '접점도 포함하지만 같은 위치를 여러 번 세지 않아.', '엄격한 증가는 최대 한 번을 뜻하고, 존재에는 연속성과 y값 조건이 더 필요해.']),
    ]),
    _ox('곡선 y=f(x)가 수평선 y=k와 접하고 가로지르지 않으면 그 교점은 f(x)=k의 실근에서 제외한다.', false, '접점도 f(x)=k를 만족하므로 실근에 포함해.'),
    _mc('f가 [a,b]에서 연속이고 엄격히 증가하며 f(a)<k<f(b)일 때 f(x)=k의 [a,b] 안의 서로 다른 실근 수는?', const ['0개', '정확히 1개', '2개', '적어도 2개', '1개 또는 2개'], 1, '연속성이 존재를, 엄격한 증가가 유일성을 보장해 정확히 1개야.'),
    _ox('방정식 f(x)=0에서는 실근 양옆에서 f(x)의 부호가 바뀌지 않아도 실근이 존재할 수 있다.', true, 'x²=0의 0처럼 접하는 이중근은 양옆 부호가 같아도 실근이야.'),
    _chat('2. 삼차함수의 극값 y값에서 개수가 바뀌어', [
      _s('왜 두 극값 사이의 수평선은 삼차함수와 세 번 만나?'),
      _t('극대와 극소가 하나씩 있는 삼차함수는 세 단조 가지로 나뉘어. 수평선이 두 극값 사이에 있으면 각 가지에서 연속성과 엄격한 증감으로 교점이 하나씩 생겨.'),
      _s('수평선이 극값과 같으면?'),
      _t('극점에서 접하는 위치 하나와 다른 가지의 교점 하나, 모두 2개야. 접점의 중복도를 서로 다른 위치로 더하지 않아.'),
      _fig('__DIAGRAM:der14_cubic_levels__', '극솟값 m과 극댓값 M 사이에서는 3개, 경계에서는 2개야.'),
      _key(['m<k<M이면 3개야.', 'k=m 또는 k=M이면 2개야.', 'k<m 또는 k>M이면 1개야.']),
    ]),
    _ox('극대와 극소가 하나씩 있는 삼차함수에서 y=k가 한 극값과 같으면 f(x)=k의 서로 다른 실근은 3개이다.', false, '접점은 중근이지만 서로 다른 위치 하나이므로 전체는 2개야.'),
    _mc('삼차함수 f(x)=ax³+bx²+cx+d에서 a<0일 때 양 끝 방향은?', const ['왼쪽 아래·오른쪽 위', '양쪽 모두 위', '양쪽 모두 아래', '왼쪽 위·오른쪽 아래', '극값을 알아야 정할 수 있음'], 3, '최고차항 계수가 음수이므로 왼쪽은 위, 오른쪽은 아래로 뻗어.'),
    _chat('3. 수평으로 지나가는 삼차함수는 따로 봐', [
      _s('도함수가 0인 점이 있으면 항상 극값이야?'),
      _t('아니야. h(x)=(x−1)³−2는 x=1에서 접선이 수평이지만 계속 증가해. 수평으로 지나가는 점은 극값이 아니야.'),
      _s('삼중근은 서로 다른 실근 세 개야?'),
      _t('삼중근은 같은 인수가 세 번 있다는 뜻이야. 서로 다른 x좌표는 하나이므로 한 개로 세어.'),
      _fig('__DIAGRAM:der14_monotone_cubic__', '수평 접선을 가지면서도 계속 증가하거나 감소할 수 있어.'),
      _key(['삼차함수라고 항상 극값이 있는 것은 아니야.', '전체 단조인 삼차함수는 모든 수평선과 한 번만 만나.', '중복도와 서로 다른 위치의 개수를 구별해.']),
    ]),
    _ox('곡선 y=x³은 원점에서 x축을 가로지르지만 x³=0의 서로 다른 실근은 0 하나이다.', true, '0은 삼중근이지만 서로 다른 위치는 하나야.'),
    _chat('4. 제한 구간과 비교할 직선을 확인해', [
      _s('구간을 나누어 센 교점은 모두 더해?'),
      _t('먼저 제한 구간에 들어오는 x만 남겨. 열린 끝점은 제외하고 닫힌 끝점은 포함해. 같은 접점이 두 구간의 경계여도 한 번만 세어.'),
      _s('도함수 그래프만 알면 원함수의 실근 수도 정해져?'),
      _t('극점의 x좌표와 증감은 알 수 있지만 원함수의 세로 위치는 알 수 없어. 함숫값 하나가 더 필요할 수 있어.'),
      _s('기울어진 직선과의 교점은 어떻게 봐?'),
      _t('y=f(x)와 y=mx+n의 교점은 차이함수 f(x)−(mx+n)=0의 실근이야. 수평선용 극값 표를 그대로 쓰지 않아.'),
      _fig('__DIAGRAM:der14_line_intersections__', '기울어진 직선과는 차이함수의 영점을 세어.'),
      _key(['끝점 포함 여부를 먼저 확인해.', '도함수만으로 원함수의 세로 위치를 단정하지 않아.', '곡선과 직선의 교점은 두 식의 차를 0으로 놓아.']),
    ]),
    _ox('제한 구간의 열린 끝점인 해는 제외하고, 포함되는 한 접점이 두 단조 구간의 공통 경계여도 서로 다른 실근 하나로 센다.', true, '구간 포함 여부와 중복도는 따로 확인하고 같은 x좌표는 한 번만 세어.'),
    _ox('도함수 그래프 전체를 알면 원함수의 함숫값 정보가 없어도 f(x)=0의 서로 다른 실근 수가 언제나 결정된다.', false, '원함수를 위아래로 옮겨도 도함수는 같지만 x축과의 교점 수는 달라질 수 있어.'),
  ];

  static String _chat(String title, List<TheoryChatTurn> turns) => TheoryChatPage.encode(title: title, turns: turns);
  static TheoryChatTurn _s(String text) => TheoryChatTurn.student(text);
  static TheoryChatTurn _t(String text) => TheoryChatTurn.teacher(text);
  static TheoryChatTurn _key(List<String> lines) => TheoryChatTurn.key(lines);
  static TheoryChatTurn _fig(String ref, String caption) => TheoryChatTurn.figure(ref, caption: caption);

  static String _ox(String stem, bool answer, String explanation) => TheoryMcPage.encode(
    badge: '개념이해 OX',
    stem: stem,
    options: const ['O', 'X'],
    correctIndex: answer ? 0 : 1,
    left: '교점의 위치와 중복도, 구간 조건을 구별해 봐.',
    right: explanation,
    polish: false,
  );

  static String _mc(String stem, List<String> options, int answer, String explanation) => TheoryMcPage.encode(
    badge: '개념이해 객관식',
    stem: stem,
    options: options,
    correctIndex: answer,
    left: '연속성과 증감, 양 끝 방향을 함께 확인해 봐.',
    right: explanation,
    polish: false,
  );
}
