import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 등가속 · 가로수 개념 기본서 — 짧은 이중 장(8~10). 한 화면에 쌓지 않고 넘긴다.
class CartConceptPages {
  CartConceptPages._();

  static List<ScienceDualPage> pages({
    required double forceN,
    required double massKg,
    required double frictionN,
    required double acceleration,
    required double initialVelocity,
  }) {
    final f = CartKinematics.formatNumber(forceN);
    final m = CartKinematics.formatNumber(massKg);
    final fr = CartKinematics.formatNumber(frictionN);
    final a = CartKinematics.formatNumber(acceleration);
    final v0 = CartKinematics.formatNumber(initialVelocity);
    final net = CartKinematics.formatNumber(forceN - frictionN);
    final aHalf = CartKinematics.formatNumber(acceleration / 2);
    final vAt2 = CartKinematics.formatNumber(initialVelocity + acceleration * 2);
    final sAt2 = CartKinematics.formatNumber(
      initialVelocity * 2 + 0.5 * acceleration * 4,
    );
    final noAccel = acceleration <= 0;
    final coasting = noAccel && initialVelocity > 0;

    return [
      const ScienceDualPage(
        title: '1. 창문에 앉았다',
        points: '창가에 앉는다\n'
            '가로수·전봇대가\n'
            '창밖으로 스친다\n'
            '나는 자리에 그대로\n'
            '바깥이 흘러간다',
        story: '눈을 감고, 버스나 기차 창가에 앉아 있다고 생각해 봐. '
            '몸은 의자에 붙어 있는데, 바깥 가로수랑 전봇대가 스쳐 지나가. '
            '화면 속 자동차가 가운데에 가만히 있는 것도 그 느낌이야. '
            '움직이는 건 길옆 풍경이야.',
      ),
      const ScienceDualPage(
        title: '2. 같은 간격, 다른 박자',
        points: '가로수는 같은 간격\n'
            '박자가 빠르면 빠른 것\n'
            '박자가 느리면 느린 것\n'
            '그게 속도라는 느낌',
        story: '가로수는 일부러 같은 간격으로 심어 두었어. '
            '창밖으로 톡, 톡, 톡. '
            '그 박자가 빨라지면, 같은 거리를 더 짧은 시간에 가는 거야. '
            '숫자는 아직 몰라도, 그 느낌은 이미 알고 있어. 그게 속도야.',
      ),
      const ScienceDualPage(
        title: '3. 매 초 같이 불어나면',
        points: '매 초 속도가\n'
            '같은 크기로 늘어남\n'
            '그걸 등가속이라고 해\n'
            '박자가 점점 촘촘해짐',
        story: '처음엔 톡…… 톡…… 하다가, 조금 뒤엔 톡·톡·톡. '
            '같은 간격인데 박자가 점점 빨라지면, 매 초 같은 만큼 더 빨라지고 있는 거야. '
            '그래서 이름에 ‘등’이 들어가. 같이, 같은 크기로 불어난다는 뜻이야.',
      ),
      const ScienceDualPage(
        title: '4. 처음 속도',
        points: '버스가 이미\n'
            '달리고 있을 수 있어\n'
            '그때의 빠름 = 초기속도\n'
            '슬라이더 이름: 초기속도',
        story: '신호등에서만 출발하는 게 아니야. '
            '이미 달리던 버스 창가에 앉을 수도 있지. '
            '그때는 처음부터 가로수가 스치고 있어. '
            '그 ‘이미 가지고 있던 빠름’이 초기속도야. 0이 아닐 수 있어.',
      ),
      const ScienceDualPage(
        title: '5. 힘이 없으면 등속',
        points: '더 밀어 주지 않으면\n'
            '속도는 그대로\n'
            '가로수 박자도 그대로\n'
            '그게 등속',
        story: '이미 달리고 있는데 더 밀어 주지 않으면? '
            '가로수 박자가 빨라지지도, 느려지지도 않아. 톡·톡·톡, 한결같지. '
            '속도는 있는데 불어나지는 않는 거야. 등속. '
            '창밖이 일정한 리듬으로 흘러가.',
      ),
      const ScienceDualPage(
        title: '6. 힘을 주면, 질량',
        points: '앞으로 미는 힘 F\n'
            '반대쪽 마찰 f\n'
            '알짜힘 = F − f\n'
            '무거우면 덜 빨라짐',
        story: '엑셀을 밟듯 힘을 주면 박자가 점점 빨라져. '
            '그런데 같은 힘인데 차가 무거우면, 그 불어남이 둔해져. '
            '가방을 가득 든 채 달리면 잘 안 빨라지는 것과 같아. '
            '마찰이 힘보다 크거나 같으면, 더 밀어 주지 못한 거야.',
      ),
      ScienceDualPage(
        title: '7. 지금 숫자로 대화',
        points: '지금 F = $f N\n'
            '지금 m = $m kg\n'
            '지금 f = $fr N\n'
            '지금 v0 = $v0 m/s\n'
            '지금 a = $a m/s²',
        story: coasting
            ? '슬라이더를 그대로 읽어 보자. 미는 힘 $f N, 질량 $m kg, 마찰 $fr N. '
                '알짜힘은 $f − $fr = $net N 이라 가속도는 0 이야. '
                '그런데 초기속도가 $v0 m/s 이니, 가로수는 일정한 박자로 스쳐. 등속이야.'
            : noAccel
                ? '슬라이더를 그대로 읽어 보자. 미는 힘 $f N, 질량 $m kg, 마찰 $fr N. '
                    '알짜힘은 $net N 이라 가속도는 0 이고, 초기속도도 0 이야. '
                    '가로수는 꿈쩍하지 않아. 멈춰 있으면 힘이 상쇄될 때 계속 멈춰 있어.'
                : '슬라이더를 그대로 읽어 보자. 미는 힘 $f N, 질량 $m kg, 마찰 $fr N, '
                    '초기속도 $v0 m/s. '
                    '알짜힘 $net N 을 질량 $m 으로 나누면 a = $a m/s². '
                    '질량만 두 배로 바꾸면 a 는 약 $aHalf m/s² 로 줄어들어. '
                    '가로수 박자가 빨라지는 속도도 그만큼 천천히.',
      ),
      const ScienceDualPage(
        title: '8. 두 단어를 섞지 말기',
        points: '속도 = 지금 얼마나 빠른가\n'
            '가속도 = 그 빠름이\n'
            '얼마나 불어나나\n'
            '이미 빨라도\n'
            '안 불어나면 a = 0',
        story: '창밖이 빨리 스친다고 해서 꼭 더 빨라지고 있는 건 아니야. '
            '이미 고속버스면 박자는 빠르지만, 속도가 그대로면 가속도는 0 이야. '
            '반대로 천천히 출발해도 매 초 불어나면 가속도는 있는 거야. '
            '빠르기와 불어남을 바꿔 부르지 마.',
      ),
      const ScienceDualPage(
        title: '9. 한눈에',
        points: 'v = v0 + a t\n'
            'x = v0 t + ½ a t²\n'
            '공식 이름은 여기서만\n'
            'v-t 는 직선\n'
            'x-t 는 점점 가파른 곡선',
        story: '처음 속도에서 출발해서, 매 초 a 만큼 더하면 지금 속도야. '
            '간 거리는 그 속도들이 쌓인 자리야. '
            '식 이름은 이 장에서만 부를게. '
            '실험에서 시작을 누르면, 가로수가 이 이야기대로 흘러가.',
      ),
      const ScienceDualPage(
        title: '10. 숫자: 나중 속력',
        points: '등가속일 때\n'
            '나중 속력 = 처음 속력 + 가속도×시간\n'
            'v = v0 + at\n'
            '슬라이더가 지저분하면 이 정수를 써',
        story: '은설 차. 처음 2 m/s, 가속도 3 m/s², 시간 4 s. '
            '2 + 3×4 = 14. 나중 속력은 14 m/s. '
            '곱하지 않고 2+3+4=9로 더하면 틀린다.',
      ),
      ScienceDualPage(
        title: '11. 숫자: 지금 슬라이더',
        points: '지금 v0 = $v0 m/s\n'
            '지금 a = $a m/s²\n'
            '시간 2 s로 보면\n'
            's = v0 t + ½ at²',
        story: '흑설이 지금 슬라이더를 그대로 읽는다. 2 s 뒤 속력은 $v0 + $a × 2 = $vAt2 m/s. '
            '간 거리는 $v0 × 2 + ½ × $a × 2² = $sAt2 m. '
            'a가 0이면 속력은 $v0 그대로, 거리는 $v0 × 2 만 남는다.',
      ),
      ScienceDualPage(
        title: '요약',
        points: '① 알짜힘이 있으면 가속도\n'
            '② 질량이 클수록 같은 힘에서 덜 변함\n'
            '③ 속도는 지금 빠르기, 가속도는 빠르기의 변화\n'
            '④ v = v₀ + at, x = v₀t + ½at²',
        story: '수레의 운동은 힘·질량·처음 속도로 결정된다. '
            '슬라이더에서 바꾼 값이 속도와 이동 거리에 어떻게 남는지 확인하면 된다.',
        glossary: '등가속도: 같은 시간마다 속도가 같은 양만큼 변하는 운동.',
      ),
    ];
  }
}
