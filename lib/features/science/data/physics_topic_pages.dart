import 'package:morpheusmath/features/science/data/force_kinds_pages.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 새로 심은 별의 개념 기본서. 장마다 DualPane. 공식 목록이 아니다.
class PhysicsTopicPages {
  PhysicsTopicPages._();

  static List<ScienceDualPage> forLevelId(String levelId) {
    return forTopic(PhysicsForest.topicIdOf(levelId));
  }

  static List<ScienceDualPage> forTopic(String topicId) {
    return switch (topicId) {
      'P-ME-C1-06' => netForce,
      'P-ME-C1-07' => compose,
      'P-ME-C2-01' => position,
      'P-ME-C2-02' => uniform,
      'P-ME-C2-04' => fall,
      'P-ME-C2-05' => xtRead,
      'P-ME-C2-06' => vtRead,
      'P-ME-EN-01' => work,
      'P-ME-EN-02' => kinetic,
      'P-ME-EN-03' => potential,
      'P-ME-EN-04' => mechanical,
      'P-FL-01' => density,
      'P-FL-02' => pressure,
      'P-FL-03' => buoyancy,
      'P-FL-04' => gas,
      'P-FL-05' => charles,
      'P-EM-01' => charge,
      'P-EM-02' => current,
      'P-EM-03' => ohm,
      'P-EM-04' => magnet,
      'P-EM-05' => electromagnet,
      'P-EM-06' => currentField,
      'P-WV-01' => lightStraight,
      'P-WV-02' => reflect,
      'P-WV-03' => wave,
      'P-TH-01' => temperature,
      'P-TH-02' => heatMove,
      'P-TH-03' => expand,
      _ => ForceKindsPages.forTopic(topicId),
    };
  }

  static const List<ScienceDualPage> netForce = [
    ScienceDualPage(
      title: '1. 남는 손이 알짜힘',
      points:
          '한 물체에 힘이 여러 개\n모두 합친 순 힘이 알짜힘\n이야기를 실제로 바꾸는 손\n합성에서 구한 그 한 줄',
      story:
          '은설이 상자를 밀 때도 지구는 아래로 당기고, 바닥은 붙잡는다. '
          '알짜힘은 ‘힘이 몇 개냐’가 아니라, 다 합쳐 마지막에 남는 한 손이다.',
      illustAsset: 'assets/science/concept/hall_box_push.png',
    ),
    ScienceDualPage(
      title: '2. 알짜힘이 0이면 왜 안 바뀌나',
      points:
          '남는 손이 없으면\n움직임을 바꿀 이유가 없음\n정지해 있거나\n이미 가던 빠르기·방향을 유지',
      story:
          '컨베이어 벨트 위 상자가 고르게 가는 것은, 미는 손과 막는 손이 같아서다. '
          '에스컬레이터도 같다. 힘이 하나도 없어서가 아니다. '
          '남는 손이 0이면 출발하지도, 빨라지지도, 꺾이지도 않는다.',
    ),
    ScienceDualPage(
      title: '3. 멈춰 있어도 힘은 있다',
      points:
          '지우개가 가만히 있어도\n중력이 아래로\n책상이 위로 받침\n두 손이 같아서 안 움직임',
      story:
          '책상 위 지우개는 힘이 없는 게 아니다. '
          '지구가 당기고 책상이 받친다. 크기가 같고 방향이 반대라 알짜힘이 0이다.',
    ),
    ScienceDualPage(
      title: '4. 나란하면 속력이 변한다',
      points:
          '알짜힘이 가는 방향과 나란하면\n속력만 변함\n같은 쪽이면 빨라짐\n반대면 느려짐',
      story:
          '경사면을 내려오는 수레, 떨어지는 사과는 힘과 가는 방향이 같다. 속력이 커진다. '
          '위로 던진 공이 올라갈 때, 브레이크를 밟은 자동차는 힘이 가는 방향과 반대라 속력이 작아진다. '
          '방향을 꺾는 손이 아니니 속력 이야기만 남는다. F=ma 이름은 아직이다.',
      illustAsset: 'assets/science/practice/net_force_three.png',
    ),
    ScienceDualPage(
      title: '5. 수직이면 방향만 변한다',
      points:
          '알짜힘이 가는 방향과 직각이면\n속력은 그대로\n방향만 꺾임\n선풍기 날개처럼 원을 그림',
      story:
          '힘이 옆에서 직각으로만 당기면, 빠르기를 더하거나 빼지 않고 길만 꺾는다. '
          '그래서 일정한 속력으로 원을 그릴 수 있다. 원의 중심 쪽으로 당기는 손이다. '
          '속력이 변한다고 단정하지 마라. 직각이면 방향의 이야기다.',
      illustAsset: 'assets/science/practice/net_force_three.png',
    ),
    ScienceDualPage(
      title: '6. 비스듬하면 둘 다 변한다',
      points:
          '알짜힘이 비스듬하면\n속력도 방향도 변함\n던져 올린 물체의 포물선\n한 손이 두 일을 같이 함',
      story:
          '힘에 나란한 조각은 속력을, 직각인 조각은 방향을 바꾼다. '
          '비스듬히 던진 공이 포물선을 그리는 까닭이다. '
          '왜 세 갈래로 나누냐면, 남는 손이 어느 쪽을 가리키느냐에 따라 바뀌는 이야기가 다르기 때문이다.',
      illustAsset: 'assets/science/practice/net_force_three.png',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 알짜힘 = 남는 순 힘\n'
          '② 0이면 정지 또는 등속\n'
          '③ 나란: 속력 / 수직: 방향 / 비스듬: 둘 다\n'
          '④ 힘이 없다고 0이 아니다',
      story: '공식 이름은 아직이다. 남는 손이 어느 쪽인지만 읽으면 된다.',
    ),
  ];

  static const List<ScienceDualPage> compose = [
    ScienceDualPage(
      title: '1. 같은 줄에서',
      points: '힘을 한 줄에 놓고\n같은 방향은 더하고\n반대는 빼\n그걸 합성이라 해',
      story: '화살표를 같은 줄에 그려 봐. 앞으로 3, 또 앞으로 2면 앞으로 5. 앞으로 3, 뒤로 2면 앞으로 1.',
      illustAsset: 'assets/science/practice/arrow_many.png',
    ),
    ScienceDualPage(
      title: '2. 같은 방향',
      points: '두 손이 같은 쪽\n세기가 더해짐\n방향은 그대로\n이야기가 커져',
      story: '은설과 흑설이 상자를 같이 밀면, 한 사람이 밀 때보다 이야기가 커져. 방향은 둘 다 앞이야.',
      illustAsset: 'assets/science/concept/both_push.png',
    ),
    ScienceDualPage(
      title: '3. 반대 방향',
      points: '마주 보면 깎임\n더 센 쪽 방향이 남아\n세기가 같으면 0\n평형과 맞닿아',
      story: '줄다리기처럼 마주 당기면, 센 쪽으로 조금 남아. 똑같으면 남는 손이 없어.',
      illustAsset: 'assets/science/concept/sd_box_oppose.jpg',
    ),
    ScienceDualPage(
      title: '3-2. 평형이 되려면',
      points:
          '두 힘의 크기가 같고\n방향이 반대이며\n한 줄에서 작용해야 함\n합력이 0 = 힘의 평형',
      story:
          '크기가 같아도 한 줄이 아니면 돌리려는 이야기가 남을 수 있다. '
          '그래서 평형의 조건은 셋이다. 같고, 반대고, 한 줄. '
          '공중에 멈춘 자석은 중력이 아래로, 아래 자석이 위로 미는 손이 같아서다. '
          '힘이 없어서 떠 있는 게 아니다.',
      illustAsset: 'assets/science/concept/tug_of_war.png',
    ),
    ScienceDualPage(
      title: '4. 숫자로만 잠깐',
      points: '4와 1이 같은 쪽\n합은 5\n4와 1이 반대면\n합은 3, 센 쪽',
      story: '숫자는 세기를 셀 때만. 제곱이나 어려운 식은 없어. 같은 줄에서 더하고 빼면 돼.',
      illustAsset: 'assets/science/practice/sd_force_12_5.png',
    ),
    ScienceDualPage(
      title: '5. 화살표로 다시',
      points: '긴 화살표가 센 힘\n합친 화살표 하나\n알짜힘과 같은 그림\n표시 별의 이웃',
      story: '힘의 표시에서 배운 화살표를, 이제 하나로 합쳐. 그 하나가 남는 이야기야.',
      illustAsset: 'assets/science/practice/force_12_4.png',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 같은 줄에서만 더하고 뺀다\n② 같은 쪽은 더하기\n③ 반대는 빼기, 센 쪽 방향\n④ 남으면 알짜힘, 0이면 평형',
      story: '비스듬한 합성은 뒤에서. 지금은 한 줄 화살표만.',
      illustAsset: 'assets/science/practice/sd_force_12_4.png',
    ),
    ScienceDualPage(
      title: '7. 숫자: 같은 방향',
      points: '같은 줄에서\n두 손이 같은 쪽이면\n세기를 더한다\n합성힘 = 12 N + 5 N',
      story: '은설이 12 N, 흑설이 같은 쪽으로 5 N. 남는 손은 17 N, 방향은 그대로 앞. 빼면 7이 나와 틀린다.',
      illustAsset: 'assets/science/practice/sd_force_12_5.png',
    ),
    ScienceDualPage(
      title: '8. 숫자: 반대 방향',
      points: '같은 줄에서\n두 손이 마주 보면\n센 쪽에서 약한 쪽을 뺀다\n합성힘 = 12 N − 4 N',
      story:
          '흑설 12 N 오른쪽, 은설 4 N 왼쪽. 남는 손은 8 N, 방향은 흑설 쪽. 더하면 16이 나와 틀린다. 세기가 같으면 0.',
      illustAsset: 'assets/science/practice/sd_force_12_4.png',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 같은 줄에서 같은 방향은 더한다\n'
          '② 반대 방향은 센 쪽에서 뺀다\n'
          '③ 남은 힘의 방향은 센 쪽이다\n'
          '④ 크기가 같으면 합성힘은 0이다',
      story:
          '힘의 합성은 여러 힘을 하나의 화살표로 바꾸어 읽는 방법이다. '
          '먼저 방향을 확인하고, 같은 방향이면 더하고 반대 방향이면 뺀다.',
      glossary: '합성힘: 여러 힘을 하나로 합쳐 나타낸 힘.',
      illustAsset: 'assets/science/practice/force_12_4.png',
    ),
  ];

  static const List<ScienceDualPage> position = [
    ScienceDualPage(
      title: '1. 어디 있나',
      points: '위치는 자리\n창가, 문 앞, 3번째 가로수\n‘여기’라는 말\n움직임보다 먼저',
      story: '은설의 차가 어느 가로수 옆에 있는지가 위치야. 움직이기 전에, 먼저 자리를 말해.',
    ),
    ScienceDualPage(
      title: '2. 얼마나 옮겼나',
      points: '이동은 자리의 변화\n시작에서 끝까지\n옮긴 거리\n방향이 붙어 있음',
      story: '첫 가로수에서 다섯 번째까지 갔다면, 그 사이가 이동이야. 자리와 옮긴 양은 다른 말이야.',
    ),
    ScienceDualPage(
      title: '3. 돌아와도',
      points: '한 바퀴 돌아\n같은 자리에 오면\n위치는 처음과 같음\n옮긴 길은 남아',
      story: '운동장을 한 바퀴 돌아 제자리에 서면, 위치는 처음이야. 그래도 몸은 길을 걸었어. 두 말을 섞지 마.',
    ),
    ScienceDualPage(
      title: '4. 창밖 가로수',
      points: '가로수가 스치면\n차가 자리를 옮긴 것\n박자는 나중 별\n지금은 자리만',
      story: '창밖으로 가로수가 지나가면, 차의 위치가 바뀐 거야. 얼마나 고른지는 등속·등가속 별에서.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '위치 → 이동 → 빠름\n지금은 앞 두 개\n낙하도 자리 이야기\n아래 쪽으로 옮김',
      story: '아래로 떨어지는 것도 자리가 아래로 옮는 일이야. 왜 아래인지는 중력 별과 이어져.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 위치 = 지금 어디\n② 이동 = 자리가 얼마나 바뀜\n③ 제자리로 돌아와도 걸은 길은 남음\n④ 빠르다는 말은 옆 별',
      story: '창밖 가로수가 스치면 위치가 바뀐 것이다.',
      illustAsset: 'assets/science/lab_car_side.png',
    ),
  ];

  static const List<ScienceDualPage> uniform = [
    ScienceDualPage(
      title: '1. 고른 박자',
      points: '같은 빠르기\n같은 방향\n가로수 간격이 고름\n그걸 등속이라 해',
      story: '은설의 차가 힘을 더 받지 않고 미끄러지면, 가로수가 같은 박자로 스쳐. 빨라지지도 느려지지도 않아.',
    ),
    ScienceDualPage(
      title: '2. 알짜힘이 없을 때',
      points: '남는 손이 없으면\n이야기를 안 바꿈\n이미 가던 그대로\n평형과 맞닿아',
      story: '알짜힘 별에서 본 평형이, 움직이는 장면으로 오면 등속이야. 정지 평형과 같은 가족이야.',
    ),
    ScienceDualPage(
      title: '3. 가로수 실험',
      points: '실험 차에서\n힘을 마찰과 맞추면\n박자가 고르게 남아\na를 0처럼',
      story: '가로수 실험에서 미는 힘과 마찰이 같으면, 속도가 불어나지 않아. 이미 가지고 있던 빠름만 남아.',
    ),
    ScienceDualPage(
      title: '4. 빨라지는 것과 구별',
      points: '박자가 점점 짧아지면\n등속이 아니야\n남는 손이 있는 자리\n옆 별: 등가속',
      story: '가로수가 점점 빨리 스치면, 이야기가 바뀌고 있는 거야. 그건 등가속 별의 장면.',
    ),
    ScienceDualPage(
      title: '5. 방향도 그대로',
      points: '빠르기만 같아도\n길이 꺾이면 등속 아님\n같은 방향까지\n한 세트',
      story: '원을 돌면 빠르기 숫자가 같아도 방향이 바뀌어. 지금은 곧은 길, 같은 방향만 등속이라 부를게.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 같은 빠르기 + 같은 방향\n② 남는 손이 없으면 고른 박자\n③ s = vt, v = s/t\n④ 길이 꺾이면 이 별의 등속가 아님',
      story: '손을 떼도 미끄러운 바닥에서는 이야기가 남을 수 있다.',
      illustAsset: 'assets/science/concept/eun_coast.png',
    ),
    ScienceDualPage(
      title: '7. 숫자: 빠르기',
      points: '고르게 갈 때\n빠르기 = 옮긴 거리 ÷ 시간\nv = s/t',
      story:
          '은설 차가 40 m를 5 s에 고르게 갔다. 40 ÷ 5 = 8. 빠르기는 8 m/s. 곱하면 200이 나와 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 거리',
      points: '고르게 갈 때\n거리 = 빠르기 × 시간\ns = vt',
      story: '흑설이 8 m/s로 5 s 동안 고르게 가면 8 × 5 = 40. 거리는 40 m. 더하면 13이 나와 틀린다.',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 등속은 빠르기와 방향이 일정하다\n'
          '② 빠르기 = 거리 ÷ 시간\n'
          '③ 거리 = 빠르기 × 시간\n'
          '④ 가로수 간격이 고르면 등속이다',
      story:
          '등속에서는 같은 시간 동안 같은 거리를 간다. '
          '빠르기·거리·시간 중 아는 두 값을 이용해 나머지 하나를 구한다.',
      glossary: '등속: 빠르기와 방향이 변하지 않는 운동.',
      illustAsset: 'assets/science/lab_car_side.png',
    ),
  ];

  static const List<ScienceDualPage> fall = [
    ScienceDualPage(
      title: '1. 놓는 순간',
      points: '손을 펴면\n자리가 아래로\n공도 지우개도\n같은 이야기',
      story: '흑설이 지우개를 놓으면 바닥으로 가. 누가 발로 찬 게 아니야. 중력 별의 손이 아래를 당겨.',
      illustAsset: 'assets/science/concept/heuk_drop.png',
    ),
    ScienceDualPage(
      title: '2. 아래로만',
      points: '가던 길이 아래\n박자가 점점 짧아질 수 있어\n남는 손이 아래\n등가속의 이웃',
      story: '공기 이야기를 잠시 접으면, 아래로 남는 손이 있어. 그래서 떨어지며 빨라질 수 있어.',
    ),
    ScienceDualPage(
      title: '3. 질량과 무게',
      points: '얼마나 있는지는 질량\n당기는 힘은 무게\n둘 다 낙하에 붙어\n중력 별과 같음',
      story: '무거운 책과 가벼운 종이, 공기만 빼면 같은 아래로 놓여. 당기는 힘은 달라도 자리의 방향은 같아.',
    ),
    ScienceDualPage(
      title: '4. 공기의 손',
      points: '종이처럼 넓으면\n공기가 막아\n장면이 달라 보여\n그래도 아래는 아래',
      story: '종이가 천천히 내려와도, 지구는 아래로 당기고 있어. 공기가 옆에서 이야기를 섞는 거야.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '중력, 움직임\n에너지의 높이\n나중에 위치에너지와 만남\n지금은 아래 자리',
      story: '높이 들었다가 놓으면, 자리의 이야기가 움직임으로 바뀌어. 에너지 강에서 다시 볼게.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 놓으면 아래 (중력)\n② 공기 없으면 질량과 무관하게 같이\n③ v = 10t, h = 5t² (g=10)\n④ 속력을 거리로 읽지 말 것',
      story: '에너지 별에서 높이의 일이 움직임의 일로 옮긴다.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 나중 속력',
      points: '가만히 놓고 떨어질 때\n나중 속력 = 10 × 시간\nv = gt, g = 10 N/kg',
      story: '흑설이 지우개를 놓고 2 s. 10 × 2 = 20. 나중 속력은 20 m/s. 5 × 2만 하면 10으로 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 떨어진 높이',
      points: '가만히 놓고 떨어질 때\n높이 = 5 × 시간²\nh = 5t² (½·10 이라서)',
      story:
          '같은 2 s면 5 × 2² = 5 × 4 = 20. 높이는 20 m. 5 × 2만 하거나 10 × 4를 쓰면 10이나 40으로 틀린다.',
    ),
  ];

  static const _xtUniform = ScienceMotionGraph(
    kind: ScienceMotionGraphKind.xt,
    acceleration: 0,
    initialVelocity: 8,
    timeS: 10,
    maxTimeS: 10,
  );
  static const _xtAccel = ScienceMotionGraph(
    kind: ScienceMotionGraphKind.xt,
    acceleration: 2,
    initialVelocity: 2,
    timeS: 8,
    maxTimeS: 8,
  );
  static const _xtRest = ScienceMotionGraph(
    kind: ScienceMotionGraphKind.xt,
    acceleration: 0,
    initialVelocity: 0,
    timeS: 8,
    maxTimeS: 8,
  );
  static const _vtUniform = ScienceMotionGraph(
    kind: ScienceMotionGraphKind.vt,
    acceleration: 0,
    initialVelocity: 8,
    timeS: 10,
    maxTimeS: 10,
  );
  static const _vtAccel = ScienceMotionGraph(
    kind: ScienceMotionGraphKind.vt,
    acceleration: 2,
    initialVelocity: 2,
    timeS: 8,
    maxTimeS: 8,
  );

  static const List<ScienceDualPage> xtRead = [
    ScienceDualPage(
      title: '1. 선은 그렸는데',
      points: '창가에 앉는다\n'
          '가로수가 창을 스친다\n'
          '종이에 선을 그렸는데\n'
          '창밖이 안 보이던 자리',
      story:
          '창가에 앉아 있다고 생각해 봐. 몸은 의자에 그대로인데, 바깥 가로수가 톡, 톡, 하고 스쳐 가. '
          '종이에 자리와 시간을 선으로 그려 두었어. 그런데 그 선만 보면 창밖이 안 보여. '
          '이 별은 그 선을 다시 창밖의 박자로 되돌리는 자리야. 공식 이름은 아직이야.',
    ),
    ScienceDualPage(
      title: '2. 가로수가 창을 스치는 박자',
      points: '가로수는 같은 간격\n'
          '박자가 빠르면 빠른 것\n'
          '박자가 느리면 느린 것\n'
          '지금은 그 박자를 선으로',
      story:
          '가로수는 일부러 같은 간격으로 심어 두었어. 창밖으로 톡, 톡, 톡. '
          '그 박자가 빨라지면, 같은 거리를 더 짧은 시간에 가는 거야. '
          '숫자는 아직 몰라도, 그 느낌은 이미 알고 있어. 이제 그 박자를 종이에 옮긴다.',
    ),
    ScienceDualPage(
      title: '3. 자리를 시간에 그리다',
      points: '가로 = 시간\n'
          '세로 = 지금 자리\n'
          '그걸 자리-시간 그래프\n'
          'x-t, 또는 s-t',
      story:
          '종이를 가로로 시간을, 세로로 지금 자리를 두자. '
          '창밖 가로수가 스칠 때마다 점이 위로 올라가. '
          '그 점들을 이으면 선이 된다. 그게 자리-시간 그림이야. '
          '실험 차의 위 칸에 있던 그 그림과 같아. 새 실험이 아니야.',
      illustAsset: 'assets/science/practice/st_linear.png',
      motionGraph: _xtUniform,
    ),
    ScienceDualPage(
      title: '4. 기울기가 지금 빠름',
      points: '선이 가파르면\n'
          '같은 시간에 자리를 많이 옮김\n'
          '기울기 = 지금 빠름\n'
          '가로수 박자가 촘촘함',
      story:
          '선이 완만하면 창밖이 천천히 스쳐. 가파르면 톡·톡·톡, 박자가 빨라. '
          '같은 시간 동안 세로가 얼마나 올라갔느냐가 지금 빠름이야. '
          '그걸 기울기라고 불러. 기울기가 속도다. '
          '선의 높이가 지금 자리이고, 기울기가 지금 얼마나 빠른지다. 두 말을 섞지 마.',
      glossary: '기울기: 가로(시간)가 한 칸 갈 때 세로(자리)가 얼마나 오르나.\n'
          '자리-시간에서 그 기울기가 지금 속력이다.',
      illustAsset: 'assets/science/practice/st_linear.png',
      motionGraph: _xtUniform,
    ),
    ScienceDualPage(
      title: '5. 곧은 오름선',
      points: '곧은 오름선 = 박자가 고름\n'
          '기울기가 그대로\n'
          '지금 빠름이 안 변함\n'
          '그게 등속',
      story:
          '가로수가 같은 박자면, 자리-시간 선은 곧은 오름선이야. '
          '기울기가 그대로라 지금 빠름이 안 변해. 등속. '
          '휘는 선이나 가로로 누운 선과 바꿔 읽지 마.',
      illustAsset: 'assets/science/practice/st_linear.png',
      motionGraph: _xtUniform,
    ),
    ScienceDualPage(
      title: '6. 휘는 선',
      points: '점점 가팔라짐\n'
          '박자가 촘촘해짐\n'
          '지금 빠름이 커지는 중\n'
          '등속의 곧은 선이 아님',
      story:
          '창밖 박자가 점점 촘촘해지면 선이 점점 가팔라져. 그게 휘는 선이야. '
          '옆 별 등가속의 장면. '
          '곧은 등속의 오름선으로 읽지 마. 기울기가 커지고 있으면 지금 빠름이 커지는 중이야.',
      illustAsset: 'assets/science/practice/st_accel.png',
      motionGraph: _xtAccel,
    ),
    ScienceDualPage(
      title: '7. 가로로 평평하면',
      points: '가로로 평평\n'
          '시간이 가도 자리 그대로\n'
          '기울기 0\n'
          '창밖이 안 스침(정지)',
      story:
          '선이 가로로 평평하면, 시간이 가도 자리가 안 바뀌어. '
          '창밖 가로수가 안 스쳐. 멈춰 있는 창이야. '
          '곧은 오름도, 휘는 선도 아니야. 기울기 0.',
      motionGraph: _xtRest,
    ),
    ScienceDualPage(
      title: '8. 숫자: 기울기 읽기',
      points: '고르게 8 m/s\n'
          '2 s 동안 자리 16 m\n'
          '기울기 = 16 ÷ 2\n'
          '= 8 m/s',
      story:
          '가로수가 같은 박자로 스쳐, 2 s 만에 자리가 16 m 올랐다. '
          '16 ÷ 2 = 8. 지금 빠름은 8 m/s. '
          '세로 숫자 16을 그대로 빠르기라 적으면 틀린다. 시간으로 나눠야 기울기다. '
          '5 s면 자리는 40 m. 40 ÷ 5 도 역시 8.',
      illustAsset: 'assets/science/practice/st_linear.png',
      motionGraph: _xtUniform,
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 가로=시간, 세로=자리\n'
          '② 기울기 = 지금 빠름\n'
          '③ 곧은 오름=등속, 평평=정지, 가팔라짐=빨라지는 중\n'
          '④ 높이와 기울기를 섞지 말 것',
      story:
          '선은 창밖의 박자를 종이에 옮긴 것이다. '
          '기울기를 가로수 스침으로 되돌리면, 이 별은 끝이다. 옆 별에서 속도-시간을 본다.',
      illustAsset: 'assets/science/practice/st_linear.png',
      motionGraph: _xtUniform,
    ),
  ];

  static const List<ScienceDualPage> vtRead = [
    ScienceDualPage(
      title: '1. 같은 차, 같은 창',
      points: '같은 창가\n'
          '같은 가로수\n'
          '자리를 그렸으면\n'
          '이번엔 빠름을 그린다',
      story:
          '아까 그 차다. 창가에 앉아 가로수가 스친다. '
          '자리-시간 선은 이미 그렸어. 그런데 지금 얼마나 빠른지는 그 선의 기울기로만 읽었지. '
          '이번엔 세로를 빠름으로 바꿔 보자. 같은 이야기의 다른 그림이야. 새 실험이 아니야.',
    ),
    ScienceDualPage(
      title: '2. 빠름을 시간에 그리다',
      points: '가로 = 시간\n'
          '세로 = 지금 빠름\n'
          '그걸 속도-시간 그래프\n'
          'v-t',
      story:
          '가로가 시간인 건 같아. 세로만 지금 빠름이야. '
          '창밖 박자가 고르면, 세로 숫자가 그대로라 선이 가로로 평평해. '
          '박자가 점점 빨라지면, 세로가 올라가며 선이 기운다. '
          '실험 차의 옆 칸에 있던 그 그림과 같아.',
      illustAsset: 'assets/science/practice/vt_uniform.png',
      motionGraph: _vtUniform,
    ),
    ScienceDualPage(
      title: '3. 기울기가 불어남',
      points: 'v-t 가파름 = 불어남\n'
          '평평하면 불어남 0\n'
          '기울기 = 가속도\n'
          '빠르기와 불어남을 가른다',
      story:
          '선이 가로로 평평하면, 이미 빠른데 더 빨라지지는 않아. 등속. 기울기 0. '
          '선이 오르면 매 초 같은 크기로 불어난다. 등가속. '
          '창밖이 빨리 스친다고 해서 꼭 더 빨라지고 있는 건 아니야. '
          '세로가 지금 빠름이고, 기울기가 그 빠름이 얼마나 불어나나다.',
      glossary: 'v-t 기울기: 가로(시간)가 한 칸 갈 때 세로(속력)가 얼마나 오르나.\n'
          '그게 가속도다. 자리-시간의 기울기(속력)와 다른 말.',
      illustAsset: 'assets/science/practice/vt_a2.png',
      motionGraph: _vtAccel,
    ),
    ScienceDualPage(
      title: '4. 아래 넓이가 간 거리',
      points: '선 아래 칸\n'
          '그 넓이가 옮긴 자리\n'
          '넓이 = 이동\n'
          '끝점 숫자를 거리로 읽지 마',
      story:
          '세로가 빠름이면, 그 빠름이 쌓인 시간이 간 거리야. '
          '그림에서 선 아래 칸의 넓이가 가로수 몇 그루를 지나왔는지다. '
          '끝점의 속력 숫자를 그대로 거리라 적으면 틀린다. 그건 지금 빠름이지, 간 자리가 아니야. '
          '고르게 8 m/s 로 5 s 이면 아래가 직사각형이라 8 × 5 = 40 m.',
      glossary: 'v-t 넓이: 속력×시간의 칸. 고르면 직사각형. 불어나면 아래 직사각형+위 삼각형.\n'
          '그 칸이 옮긴 자리다.',
      illustAsset: 'assets/science/practice/vt_uniform.png',
      motionGraph: _vtUniform,
    ),
    ScienceDualPage(
      title: '5. 고른 빠름과 불어나는 빠름',
      points: '평평한 v-t = 등속\n'
          '오르는 직선 = 등가속\n'
          '세로가 지금 빠름\n'
          '기울기가 불어남',
      story:
          '같은 창가다. 선이 가로로 평평하면 이미 빠른데 더 빨라지지는 않아. 등속. '
          '선이 곧게 오르면 매 초 같은 크기로 불어난다. 등가속. '
          '창밖이 빨리 스친다고 해서 꼭 더 빨라지고 있는 건 아니야.',
      illustAsset: 'assets/science/practice/vt_a2.png',
      motionGraph: _vtAccel,
    ),
    ScienceDualPage(
      title: '6. 숫자: 넓이 읽기',
      points: '아래 직사각형 2×8 = 16 m\n'
          '위 삼각형 (16×8)/2 = 64 m\n'
          '합 16+64 = 80 m\n'
          '끝속력×시간은 144',
      story:
          '창밖이 8 s 동안 점점 빨리 스쳤다. 처음엔 2 m/s. '
          '아래 칸을 한 덩어리로 세지 말고 쪼개 보자. '
          '처음부터 있던 빠름의 직사각형은 2×8=16 m. '
          '그 위, 불어난 빠름의 삼각형은 (16×8)/2=64 m. '
          '16+64=80 m. (2+18)/2×8 과 같은 80이다. '
          '18×8=144 는 칸을 큰 네모로만 센 함정이다.',
      illustAsset: 'assets/science/practice/vt_a2.png',
    ),
    ScienceDualPage(
      title: '7. 빨라지다가 고른 박자',
      points: '앞 칸 삼각형 24 m\n'
          '뒤 칸 직사각형 48 m\n'
          '합 72 m\n'
          '끝점 12를 거리로 읽지 마',
      story:
          '처음 4 s는 가로수가 점점 빨리 스치고, 그다음 4 s는 같은 박자야. '
          '앞 칸은 삼각형 ½×4×12=24 m. 뒤 칸은 직사각형 12×4=48 m. '
          '더하면 72 m. 12를 거리라 적거나 12×8=96 하면 칸을 안 센 것이다. '
          '같은 창밖을 직사각형+삼각형으로 세는 버릇이면, 사다리꼴 80도 16+64로 열린다.',
      illustAsset: 'assets/science/practice/vt_then_coast.png',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 가로=시간, 세로=빠름\n'
          '② 기울기 = 불어남(가속도)\n'
          '③ 아래 넓이 = 이동 (칸을 쪼개 센다)\n'
          '④ 끝속력을 거리로 읽지 말 것',
      story:
          '같은 창밖을 두 그림으로 읽는다. 자리-시간은 기울기가 빠름, 속도-시간은 넓이가 이동. '
          '사다리꼴 80은 16+64. 두 선을 바꿔 부르지 않으면 이 별은 끝이다.',
      illustAsset: 'assets/science/practice/vt_uniform.png',
      motionGraph: _vtUniform,
    ),
  ];

  static const List<ScienceDualPage> work = [
    ScienceDualPage(
      title: '1. 밀며 옮길 때',
      points: '힘이 닿고\n자리가 그 쪽으로 옮으면\n일이 생겼다고 해\n밀기만으로는 부족',
      story: '은설이 상자를 밀어 한 뼘 옮기면, 그때 일이 생겨. 힘만 주고 꿈쩍도 안 하면, 일은 아직이야.',
      illustAsset: 'assets/science/concept/hall_box_same.png',
    ),
    ScienceDualPage(
      title: '2. 안 움직이면',
      points: '벽을 세게 밀어도\n벽이 안 옮기면\n일은 0에 가까워\n힘들다고 일이 있는 건 아님',
      story: '벽에 손을 대고 밀면 팔은 아파도, 벽의 자리는 그대로야. 일의 말은 ‘옮김’이 있어야 해.',
    ),
    ScienceDualPage(
      title: '3. 방향이 맞을 때',
      points: '힘의 방향과\n옮기는 방향이 같으면\n일이 또렷해\n옆으로만 밀면 이야기가 약해',
      story: '앞으로 밀며 앞으로 가면 일이 분명해. 힘과 길이 어긋나면, 그 부분은 일이 작아.',
    ),
    ScienceDualPage(
      title: '4. 에너지 강으로',
      points: '일은 에너지로 흘러가\n움직임 속에 담기거나\n높이에 남거나\n옆 별들이 받아',
      story: '한 일은 사라지지 않고 다른 이름으로 남아. 운동에너지, 위치에너지 별이 그 강을 받아.',
    ),
    ScienceDualPage(
      title: '5. 열과도 만남',
      points: '문지르면 따뜻해\n일도 열 쪽으로 샐 수 있어\n다섯 나무의 강\n지금은 역학만',
      story: '손바닥을 비비면 일이 열의 느낌으로 남아. 열 나무와 여기서 살짝 악수해.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 일 = 힘이 그 쪽으로 자리를 옮김\n② 안 움직이면 W=0\n③ W=Fs, 단위 J\n④ 일은 에너지로 남는다',
      story: '팔이 아파도 벽이 안 옮기면 일이 아니다.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 일',
      points: '힘이 그 쪽으로 자리를 옮길 때\n일 = 힘 × 옮긴 거리\nW = Fs',
      story: '은설이 20 N으로 상자를 3 m 밀면 20 × 3 = 60. 일은 60 J. 더하면 23이 나와 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 안 움직이면',
      points: '힘이 있어도\n자리가 0이면 일도 0\nW = F × 0 = 0',
      story:
          '흑설이 벽을 20 N으로 밀어도 벽이 0 m면 20 × 0 = 0. 일은 0 J. 팔이 아파도 일이 생긴 게 아니야.',
    ),
  ];

  static const List<ScienceDualPage> kinetic = [
    ScienceDualPage(
      title: '1. 움직임 속 일',
      points: '가고 있는 것에는\n일이 들어 있어\n그걸 운동에너지라 해\n멈춰 있으면 이 칸은 비어',
      story: '굴러가는 공은 받을 때 손이 저려. 움직임 속에 일이 들어 있던 거야.',
    ),
    ScienceDualPage(
      title: '2. 더 빠르면',
      points: '같은 공이\n더 빨리 오면\n움직임 속 일이 커져\n박자가 급한 만큼',
      story: '살살 굴린 공과 세게 찬 공. 받는 느낌이 달라. 빠를수록 이 칸이 두꺼워.',
    ),
    ScienceDualPage(
      title: '3. 더 많이 있으면',
      points: '같은 빠르기라도\n얼마나 있는지가 크면\n움직임 속 일도 커져\n질량 이웃',
      story: '탁구공과 볼링공이 같은 빠르기로 온다고 상상해. 받는 쪽 이야기는 전혀 달라.',
    ),
    ScienceDualPage(
      title: '4. 일에서 온다',
      points: '밀어 빨리 만들면\n그 일이 움직임에 담김\n멈추게 하면\n그 일이 다시 손으로',
      story: '상자를 밀어 빨리 만드는 일이, 상자의 운동에너지가 돼. 받으면 그 일이 네 손으로 돌아와.',
    ),
    ScienceDualPage(
      title: '5. 제곱 기호는 안 씀',
      points: '빠름이 커지면\n일이 더 예민하게 커져\n구체적인 계산은 나중에\n지금은 느낌',
      story: '두 배로 빠르면 일이 두 배보다 더 커진다는 말만 기억해. 기호는 아직 칠판에 안 쓸게.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 가고 있음 안의 일\n② Ek=½mv²\n③ 속력 2배 → 에너지 4배\n④ 질량에 비례',
      story: '운동량 p=mv와 제곱을 섞지 않는다.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 운동에너지',
      points: '가고 있는 칸\n운동에너지 = ½ × 질량 × 속력²\nEk = ½ mv²',
      story:
          '은설 상자 4 kg가 5 m/s. ½ × 4 × 5² = ½ × 4 × 25 = 50. 답은 50 J. 제곱을 빼면 10, ½을 빼면 100으로 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 제곱을 잊지',
      points: '속력이 두 배면\n운동에너지는 네 배\n½ m (2v)² = 4 × ½ mv²',
      story:
          '같은 4 kg가 10 m/s면 ½ × 4 × 10² = 200 J. 5 m/s일 때 50 J의 네 배. 두 배인 100으로 적으면 틀린다.',
    ),
  ];

  static const List<ScienceDualPage> potential = [
    ScienceDualPage(
      title: '1. 높이 둔 자리',
      points: '선반 위 상자\n아직 안 떨어져도\n떨어질 자리가 남음\n그걸 위치에너지라 해',
      story: '흑설이 책을 선반에 올리면, 책은 가만히 있어도 아래로 갈 자리가 남아 있어.',
      illustAsset: 'assets/science/concept/shelf_book.png',
    ),
    ScienceDualPage(
      title: '2. 들어 올리는 일',
      points: '높이 드는 일이\n그 자리에 남겨져\n놓으면 움직임으로\n낙하 별과 만남',
      story: '책을 올릴 때 한 일이, 높이에 저장돼. 놓으면 그 일이 낙하의 움직임으로 바뀌어.',
    ),
    ScienceDualPage(
      title: '3. 더 높으면',
      points: '같은 책이\n더 높은 선반에 있으면\n남겨 둔 일이 커져\n바닥까지가 멀수록',
      story: '한 단과 세 단. 떨어질 이야기가 길어. 높이만큼 이 칸이 두꺼워.',
    ),
    ScienceDualPage(
      title: '4. 얼마나 있는지도',
      points: '같은 높이라도\n더 묵직하면\n남겨 둔 일이 커져\n중력의 이웃',
      story: '깃털과 사전을 같은 높이에 두면, 사전의 자리가 더 묵직해. 지구가 더 세게 당기니까.',
    ),
    ScienceDualPage(
      title: '5. 다른 높이 이야기',
      points: '용수철을 눌러 둔 것도\n자리의 일일 수 있어\n지금은 높이만\n탄성력 별과 악수',
      story: '눌러 둔 용수철도 ‘돌아갈 자리’가 있어. 오늘은 선반 높이만 붙잡을게.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① 높이 남겨 둔 일\n② Ep=mgh, g=10\n③ 높이·질량에 비례\n④ 놓으면 움직임 칸으로',
      story: '선반 책은 가만히 있어도 떨어질 자리가 남아 있다.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 위치에너지',
      points: '높이 칸\n위치에너지 = 질량 × 10 × 높이\nEp = mgh, g = 10 N/kg',
      story:
          '흑설이 2 kg 책을 5 m 올리면 2 × 10 × 5 = 100. 답은 100 J. g를 빼면 10, ½을 끼우면 50으로 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 높이만 두 배',
      points: '같은 질량이면\n높이가 두 배일 때\n위치에너지도 두 배\nEp = mgh',
      story:
          '같은 2 kg를 10 m에 두면 2 × 10 × 10 = 200 J. 5 m일 때 100 J의 두 배. 제곱해서 400으로 적으면 운동에너지와 섞인 거야.',
    ),
  ];

  static const List<ScienceDualPage> mechanical = [
    ScienceDualPage(
      title: '1. 두 칸이 한 강',
      points: '움직임 속 일\n높이 둔 일\n둘이 한 이야기\n역학적 에너지',
      story: '언덕 위 자전거는 높이 칸이 두껍고, 내려오면 움직임 칸이 두꺼워. 합은 비슷하게 남아.',
    ),
    ScienceDualPage(
      title: '2. 주고받음',
      points: '내려오면 높이↓ 움직임↑\n올라가면 반대\n사라지는 게 아니라\n칸이 바뀜',
      story: '은설이 완만한 언덕을 내려올 때, 페달을 안 밟아도 빨라져. 높이의 일이 움직임으로 옮긴 거야.',
    ),
    ScienceDualPage(
      title: '3. 새는 칸',
      points: '마찰이 있으면\n열이 조금 샘\n합이 조금 줄어 보여\n열 나무와 만남',
      story: '거친 길에서는 이야기가 따뜻함으로 조금 새. 그래서 에너지 강은 열 나무와도 이어져.',
    ),
    ScienceDualPage(
      title: '4. 다섯 나무의 중간',
      points: '힘역학의 일이 여기로\n열의 일도 여기로\n유체의 압력 일도\n강의 한가운데',
      story: '이 별은 맵의 허브야. 밀고, 데우고, 누르는 일이 여기 강으로 흘러들어.',
    ),
    ScienceDualPage(
      title: '5. 공식 이름은 뒤',
      points: '보존이라는 말은\n아직 크게 안 붙여\n주고받는 느낌만\n중등의 장면',
      story: '‘항상 같다’고 외우기보다, 언덕에서 칸이 오가는 그림을 남겨.',
    ),
    ScienceDualPage(
      title: '요약',
      points: '① PE와 KE가 한 강\n② 마찰 없으면 합이 남음\n③ 마찰이 일을 하면 합이 줄어듦\n④ mgh=½mv²로 바닥 속력을 읽는다',
      story: '언덕에서 파란 칸과 노란 칸이 오가는 그림을 남긴다.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 칸이 옮김',
      points: '마찰이 없으면\n높이 칸이 줄어든 만큼\n움직임 칸이 늘어남\nEp + Ek 합은 그대로',
      story:
          '언덕 위 Ep 100 J. 바닥에 닿을 때 높이는 0이라 Ep = 0, Ek = 100 J. 은설이 반만 남긴 50으로 적으면 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 중간 높이',
      points: '내려오는 중간에도\n두 칸의 합은 처음과 같음\nEk = 처음 Ep − 지금 Ep',
      story:
          '처음 100 J. 중간에 Ep가 40 J면 Ek는 60 J. 합은 100. 흑설이 40을 두 번 더해 140으로 적으면 틀린다.',
    ),
  ];
  static const List<ScienceDualPage> density = [
    ScienceDualPage(
      title: '1. 같은 칸, 다른 묵직함',
      points: '같은 크기인데\n어떤 건 손에서 묵직하고\n어떤 건 가벼워\n그 느낌이 밀도',
      story: '같은 컵에 물과 돌을 담근다고 상상해. 칸은 같은데 얼마나 빽빽한지가 달라. 그게 밀도야.',
    ),
    ScienceDualPage(
      title: '2. 같은 부피에서 질량',
      points: '밀도는\n같은 부피에서\n질량이 얼마나인지\n빽빽함의 뜻',
      story: '칸(부피)이 같으면, 들어 있는 질량이 큰 쪽이 밀도가 크다. 공식 이름보다 이 뜻이 먼저야.',
    ),
    ScienceDualPage(
      title: '3. 물보다',
      points: '물에 넣었을 때\n가라앉거나 뜨는 힌트\n부력 별의 이웃\n물질의 특성',
      story: '코르크는 물에 뜨고 쇠구슬은 가라앉아. 같은 물 칸보다 빽빽한지가 힌트야.',
    ),
    ScienceDualPage(
      title: '4. 민물과 바닷물',
      points: '민물 ρ=1.0\n바닷물 ρ=1.1\n같은 부피면 바닷물 질량이 더\n어느 물에 띄웠는지 먼저',
      story:
          '흑설의 배 실험은 민물 1.0과 바닷물 1.1을 고른다. 같은 배가 두 물에서 다르게 뜨는 까닭은, 같은 부피의 물이 밀어 주는 무게가 달라서야. 물을 말하지 않으면 전제가 비어 있어.',
    ),
    ScienceDualPage(
      title: '5. 기체도',
      points: '공기도 밀도가 있어\n같은 풍선에\n얼마나 넣었는지\n기체 별과 악수',
      story: '바람이 빠진 공과 빵빵한 공. 칸은 비슷해 보여도 안의 빽빽함이 달라.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '밀도 = 같은 부피에서 질량\n같은 칸, 다른 묵직함\n부력의 이웃\n물을 먼저 말하기',
      story: '밀도는 같은 부피에 질량이 얼마나 들어 있는지의 뜻이야. 공식 나열보다 이 한 줄을 남겨.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 밀도',
      points: '밀도 = 질량 ÷ 부피\nρ = m/V\n단위를 맞춘 뒤 나눈다',
      story:
          '은설이 20 g을 10 cm³에 담으면 20 ÷ 10 = 2. 밀도는 2 g/cm³. 곱하면 200, 더하면 30으로 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 같은 칸',
      points: '부피가 같으면\n질량이 두 배면 밀도도 두 배\nρ = m/V',
      story:
          '같은 10 cm³에 흑설이 40 g을 담으면 40 ÷ 10 = 4 g/cm³. 20 g일 때 2의 두 배. 부피를 빼먹고 40이라 쓰면 틀린다.',
    ),
  ];

  static const List<ScienceDualPage> pressure = [
    ScienceDualPage(
      title: '1. 왜 찌르는가',
      points:
          '압력 = 면적에 수직인 힘\n같은 힘을 면적으로 나눈 찌름\n힘↑ 압력↑\n면적↓ 압력↑',
      story:
          '은설이 손바닥으로 책상을 누르면 넓게 퍼지고, 손가락 끝으로 누르면 한 점이 아프다. '
          '미는 손의 크기가 같아도, 닿는 자리가 좁으면 그 자리가 더 세게 느낀다. 그 세기가 압력이다. '
          '방향은 면적에 수직이다. 비스듬히 스치는 손은 이 단원의 압력이 아니다.',
    ),
    ScienceDualPage(
      title: '2. 못과 널빤지',
      points:
          '같은 망치라도\n못 끝이 좁아 잘 들어감\n널빤지는 넓어 잘 안 들어감\n좁을수록 압력이 크다',
      story:
          '흑설이 같은 힘으로 못을 치면 끝이 좁아 나무에 박힌다. '
          '같은 손을 넓은 널빤지에 주면 나무가 거의 안 들어간다. '
          '힘이 사라진 게 아니다. 면적이 나눠 먹어서 한 칸이 약해진 것이다. '
          '눈 위에 눕으면 덜 빠지고 발끝으로 서면 푹 들어가는 것도 같은 이유다.',
      illustAsset: 'assets/science/practice/pressure_area.png',
    ),
    ScienceDualPage(
      title: '3. 기체는 벽에 부딪혀 민다',
      points:
          '눈에 안 보여도 입자가 있음\n입자가 벽을 치면 벽이 느낌\n그 느낌이 기체 압력\n빈 병도 공기로 차 있음',
      story:
          '닫힌 상자 안의 공기 입자는 사방으로 날아 벽에 부딪힌다. '
          '부딪힐 때마다 벽이 조금 밀린다. 그 되밀림이 기체 압력이다. '
          '풍선이 빵빵한 것은 고무가 마법이어서가 아니라, 안의 입자가 벽을 치기 때문이다.',
    ),
    ScienceDualPage(
      title: '4. 방향은 사방',
      points:
          '기체 압력은 한 쪽이 아님\n위·아래·옆 모두\n그 자리의 벽이 맞음\n액체의 깊이 압력은 이웃',
      story:
          '입자는 한 방향으로만 가지 않는다. 그래서 공은 사방으로 팽팽하다. '
          '물속 비닐봉지가 오므라드는 것도, 그 자리의 유체가 사방을 누르기 때문이다. '
          '액체는 위가 눌러 깊을수록 커지는 이웃이 있다. 오늘은 기체의 충돌을 먼저 남겨라.',
    ),
    ScienceDualPage(
      title: '5. 공기를 더 넣으면',
      points:
          '온도가 비슷할 때\n입자 수↑ → 충돌↑ → 압력↑\n축구공에 공기를 더 넣음\n벽이 더 자주 맞음',
      story:
          '은설이 축구공에 펌프질을 하면 공이 단단해진다. '
          '칸은 거의 같은데 안의 입자 수가 늘면, 벽이 더 자주 맞는다. 압력이 커진다. '
          '온도를 올리는 이야기는 샤를이다. 지금은 ‘같은 칸에 공기가 더 많다’만.',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 압력 = 면적에 수직인 힘\n'
          '② 힘↑·면적↓ → 압력↑\n'
          '③ 기체 압력 = 입자 충돌\n'
          '④ 입자 수↑ → 충돌↑ → 압력↑',
      story:
          '중1 6단원의 입구. Pa 나눗셈 숙제보다, 못과 축구공이 왜 다른지를 남겨라.',
    ),
  ];

  static const List<ScienceDualPage> buoyancy = [
    ScienceDualPage(
      title: '1. 물속에서 가벼워짐',
      points: '몸을 담그면\n지구는 아래로 당기는데\n물이 위로 밀어\n그 위가 부력',
      story: '흑설이 물에 들어가면 몸이 가벼워져. 중력이 사라진 게 아니야. 물이 위로 밀어 주는 거야.',
    ),
    ScienceDualPage(
      title: '2. 밀려난 물',
      points: '배가 자리를 차지하면\n그 칸의 물이 밀려남\n밀려난 물의 무게가\n위로 미는 힘',
      story: '욕조에 들어가면 물이 넘칠 듯 올라와. 네가 차지한 칸만큼 물이 밀려난 거야. 그 물의 무게가 부력이야.',
    ),
    ScienceDualPage(
      title: '3. 뜨는 조건',
      points:
          '뜬다: 부력 ≥ 배의 무게\n가라앉는다: 다 잠겨도 부력 < 배의 무게\n이 배: 빈 배+짐 최대 3\ng=10, 민물 1.0 / 바닷물 1.1',
      story:
          '짐이 늘면 배가 더 잠기며 밀려난 물을 늘려. 그래도 부족하면 가라앉아. 같은 짐이라도 어느 물인지에 따라 뜰 수 있고 가라앉을 수 있어. 물을 먼저 말해.',
    ),
    ScienceDualPage(
      title: '4. 밀도와 바닷물',
      points: '같은 부피에서\n바닷물 질량이 더 큼\n부력도 조금 더\n어느 물에 띄웠나',
      story:
          '바닷물 ρ=1.1, 민물 ρ=1.0. 같은 배가 바닷물에서 조금 더 잘 떠. ‘뜬다’고만 하고 물을 빼면 전제가 비어 있어.',
    ),
    ScienceDualPage(
      title: '5. 중력 이웃',
      points: '아래는 중력\n위는 부력\n남는 손이 아래면 가라앉음\n힘의 종류와 이어짐',
      story: '알짜힘이 아래면 더 잠기고, 둘이 같으면 그 높이에 떠. 힘의 평형이 물 위에서 보이는 거야.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '부력 = 밀려난 물의 무게\n뜨면 부력 ≥ 배의 무게\n실험 별에서 짐을 올리고 덜기\n제곱 기호 없음',
      story: '부력은 마법이 아니야. 밀려난 물이 위로 밀어 주는 손이야. 배 실험으로 가 봐.',
    ),
    ScienceDualPage(
      title: '7. 숫자: 부력',
      points: '민물을 전제로\n부력 = 밀도 × 부피 × 10\nFb = ρVg, ρ = 1000 kg/m³',
      story:
          '흑설이 민물에서 0.002 m³를 밀어내면 1000 × 0.002 × 10 = 20. 부력은 20 N. g를 빼면 2, 물을 빼면 전제가 비어 틀린다.',
    ),
    ScienceDualPage(
      title: '8. 숫자: 부피만 늘리면',
      points: '같은 민물이면\n밀어낸 칸이 두 배일 때\n부력도 두 배\nFb = ρVg',
      story:
          '같은 민물에서 0.004 m³면 1000 × 0.004 × 10 = 40 N. 0.002일 때 20의 두 배. 바닷물 숫자 1.1을 여기서 곱하면 전제가 바뀐다.',
    ),
  ];

  static const List<ScienceDualPage> gas = [
    ScienceDualPage(
      title: '1. 온도를 붙잡아 두고',
      points:
          '같은 공기 덩어리\n온도는 안 바꾸고\n칸만 쥐거나 늘림\n그 장면이 보일의 입구',
      story:
          '은설이 주사기 끝을 막고 피스톤만 민다. 안의 공기는 도망가지 못하고, 온도도 거의 그대로다. '
          '바뀌는 것은 칸의 크기와, 벽이 맞는 횟수다. '
          '온도까지 올리면 이야기가 섞인다. 오늘은 온도를 붙잡는다.',
    ),
    ScienceDualPage(
      title: '2. 칸이 줄면 벽에 더 자주',
      points:
          '같은 입자가 좁은 방에\n뛰는 빠르기는 비슷\n벽을 더 자주 침\n압력↑',
      story:
          '좁은 방에 같은 아이들이 같은 빠르기로 뛰어다니면 벽에 더 자주 부딪힌다. '
          '기체도 같다. 부피가 줄면 충돌이 잦아져 압력이 커진다. '
          '칸을 늘리면 충돌이 드물어져 압력이 작아진다. 시소처럼 반대다.',
    ),
    ScienceDualPage(
      title: '3. 산에서 과자봉지',
      points:
          '높이 올라가면 바깥 압력이 약해짐\n봉지 안은 거의 그대로\n안이 바깥보다 세게 밀어\n봉지가 부풀어 보임',
      story:
          '흑설이 과자봉지를 산에 가져가면 빵빵해 보인다. '
          '안의 공기가 갑자기 늘어난 게 아니다. 바깥 공기가 약해져, 안이 상대적으로 더 미는 것이다. '
          '헬륨 풍선이 하늘에서 커 보이는 것도 같은 시소다.',
    ),
    ScienceDualPage(
      title: '4. 잠수부 기포, 공기침대',
      points:
          '깊이 내려가면 바깥 압력이 커짐\n기포 칸이 줄어듦\n공기침대를 누르면 단단해짐\n바깥이 세면 안이 줄어든다',
      story:
          '물속에서 잠수부가 내뿜은 기포는 위로 가며 커진다. 깊은 곳의 압력이 커서 칸이 작았던 것이다. '
          '공기침대를 무릎으로 누르면 그 자리의 칸이 줄고 되미는 느낌이 커진다. '
          '모두 온도를 붙잡은 채, 압력과 부피가 반대로 가는 장면이다.',
    ),
    ScienceDualPage(
      title: '5. 이름이 보일인 이유',
      points:
          '온도가 일정할 때\n압력↑ 부피↓, 압력↓ 부피↑\n반비례의 느낌\nPV=일정 계산은 중1에서 안 함',
      story:
          '이 시소에 붙인 이름이 보일 법칙이다. '
          '족보처럼 두 숫자를 곱해 같다고 숙제하지 마라. 중1은 입자 장면이다. '
          '온도를 붙잡았다는 전제를 빼먹으면, 다음 별 샤를과 섞인다.',
    ),
    ScienceDualPage(
      title: '6. 그래프에서 x를 넣고 y를 읽다',
      points:
          '가로 = 부피, 입력 x\n세로 = 압력, 결과 y\n① 가로에서 고른다\n② 곡선까지 올라간다\n③ 세로를 읽는다\n가로가 커지면 세로는 작아진다',
      story:
          '은설이 주사기 칸을 가로축에 둔다. 그 자리에서 위로 올라가면 압력이 나온다. '
          '점 A는 가로 1 → 세로 4, 점 B는 가로 2 → 세로 2. '
          '칸이 넓어지니 충돌이 드물어 세로가 낮아진 것이다. '
          '곱 숙제가 아니라, 가로를 넣고 세로를 읽는 시소다.',
      illustAsset: 'assets/science/practice/boyle_pv.png',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 온도를 붙잡는다\n'
          '② 부피↓ → 충돌↑ → 압력↑\n'
          '③ 산 봉지·기포·주사기\n'
          '④ 이름: 보일. 곱 계산은 안 함',
      story:
          '쥐면 더 밀어 주는 기체. 숫자가 아니라 벽이 맞는 횟수를 남겨라.',
    ),
  ];

  static const List<ScienceDualPage> charles = [
    ScienceDualPage(
      title: '1. 뚜껑이 움직이는 통',
      points:
          '압력은 바깥과 같게 두고\n온도만 올린다\n입자가 세게 치면 뚜껑이 밀림\n칸이 넓어짐',
      story:
          '흑설이 피스톤이 미끄러지는 통에 공기를 넣고 데운다. '
          '뚜껑이 움직일 수 있으니, 안이 세게 밀면 칸이 넓어져 압력이 바깥과 다시 맞춰진다. '
          '오늘은 압력을 붙잡고, 온도와 부피만 본다.',
    ),
    ScienceDualPage(
      title: '2. 온도가 오르면 입자가 빨라진다',
      points:
          '온도↑ → 움직임↑\n같은 벽을 더 세게, 더 자주\n뚜껑이 있으면 칸이 늘어남\n압력은 비슷하게 남음',
      story:
          '열 나무에서 온도는 입자의 활기다. 활기가 커지면 충돌이 세다. '
          '칸이 고정이면 압력이 커지지만, 뚜껑이 열리면 칸이 늘어나 압력이 다시 맞춰진다. '
          '그래서 압력 일정일 때 온도가 오르면 부피가 커진다.',
    ),
    ScienceDualPage(
      title: '3. 따뜻한 풍선',
      points:
          '풍선을 따뜻한 물에\n안 입자가 활발\n고무가 밀려 부풀어\n식히면 쪼그라듦',
      story:
          '은설이 풍선을 따뜻한 물에 담그면 조금 더 팽팽해진다. '
          '공기를 더 넣은 게 아니다. 같은 공기가 더 세게 밀어 칸을 늘린 것이다. '
          '찬물에 넣으면 움직임이 둔해져 풍선이 한 숨 쉰다.',
    ),
    ScienceDualPage(
      title: '4. 식힌 페트병',
      points:
          '따뜻한 공기로 채운 뒤 뚜껑\n찬물에 담그면 안이 약해짐\n바깥이 눌러 병이 오므라듦\n온도↓ 부피↓',
      story:
          '뜨거운 물을 잠깐 담았다가 비우고 뚜껑을 닫은 페트병을 찬물에 넣으면 옆구리가 들어간다. '
          '안의 공기가 식어 미는 손이 약해지고, 바깥 공기가 다시 누른다. '
          '압력이 완전히 고정된 이상 실험은 아니지만, 온도가 부피를 밀어 내리는 장면으로 읽는다.',
    ),
    ScienceDualPage(
      title: '5. 이름이 샤를인 이유',
      points:
          '압력이 일정할 때\n온도↑ 부피↑, 온도↓ 부피↓\n같이 가는 느낌\n보일(온도 고정)과 전제가 다름',
      story:
          '이 같이 감에 붙인 이름이 샤를 법칙이다. '
          '무엇을 붙잡았는지를 먼저 말해라. 온도를 붙잡으면 보일, 압력을 붙잡으면 샤를. '
          '수식 숙제는 중1이 아니다. 입자 속력이 칸을 밀어 올리는 그림만.',
    ),
    ScienceDualPage(
      title: '6. 그래프에서 x를 넣고 y를 읽다',
      points:
          '가로 = 온도, 입력 x\n세로 = 부피, 결과 y\n① 가로에서 고른다\n② 직선까지 올라간다\n③ 세로를 읽는다\n가로가 커지면 세로도 커진다',
      story:
          '흑설이 따뜻한 정도를 가로축에 둔다. 그 자리에서 위로 올라가면 칸의 크기가 나온다. '
          '점 C는 가로 1 → 세로 1, 점 D는 가로 3 → 세로 3. '
          '활기가 커지니 뚜껑이 밀려 세로가 높아진 것이다. '
          '절대온도 곱이 아니라, 가로를 넣고 세로를 읽는 같이 감이다.',
      illustAsset: 'assets/science/practice/charles_vt.png',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 압력을 붙잡는다\n'
          '② 온도↑ → 속력↑ → 부피↑\n'
          '③ 따뜻한 풍선·식힌 병\n'
          '④ 이름: 샤를. 보일 전제와 구분',
      story:
          '데우면 자리가 필요해지는 기체. 전제를 빼먹으면 두 별이 한 말로 뭉개진다.',
    ),
  ];

  static const List<ScienceDualPage> charge = [
    ScienceDualPage(
      title: '1. 보이지 않는 밀고 당김',
      points: '문지른 풍선이\n머리카락을 당겨\n손에 안 닿아도\n전기의 입구',
      story: '흑설이 풍선을 스웨터에 문지르면 머리카락이 따라와. 손이 아닌 다른 밀고 당김이야.',
    ),
    ScienceDualPage(
      title: '2. 두 가지 성격',
      points: '같은 성격은 밀고\n다른 성격은 당김\n플러스와 마이너스\n이름보다 짝',
      story: '같은 풍선끼리 가까이 대면 밀어내. 다른 쪽으로 문지른 조각은 당겨. 짝이 있어.',
    ),
    ScienceDualPage(
      title: '3. 전하라는 말',
      points: '그 성격을 전하라 해\n움직이는 이야기 전에\n먼저 밀고 당김만\n전류 별은 다음',
      story: '전하는 ‘전기의 성격’이야. 전선을 흘러가기 전에, 풍선 장면만 잡아.',
    ),
    ScienceDualPage(
      title: '4. 닿지 않아도',
      points: '조금 떨어져 있어도\n밀고 당길 수 있어\n힘의 종류와 다른 나무\n전자기 입구',
      story: '중력처럼 눈에 안 보여도 손이 있어. 다만 지구가 아니라, 전하의 손이야.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '전류, 자기\n빛과도 멀리 이어짐\n지금은 풍선만\n학년 문 없음',
      story: '이 별은 전구가 안 켜지던 자리의 입구야. 다음 별에서 길이 열려.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '같은 것 밀고\n다른 것 당김\n전하의 손\n전류로 이어짐',
      story: '전기는 먼저 밀고 당김이야. 전선은 그다음 이야기.',
    ),
  ];

  static const List<ScienceDualPage> current = [
    ScienceDualPage(
      title: '1. 길이 열리면',
      points: '전하가 길을 따라 흐름\n그걸 전류라 해\n끊기면 전구는 어둠\n닫힌 길',
      story: '전선이 한 바퀴로 이어져야 전구가 켜져. 길이 끊기면 전하가 못 가.',
    ),
    ScienceDualPage(
      title: '2. 방향',
      points: '흐름에는 방향이 있어\n전지의 두 끝\n한쪽에서 다른 쪽\n화살표처럼',
      story: '전지도 방향이 있어. 길을 거꾸로 끼우면 이야기가 안 맞을 수 있어.',
    ),
    ScienceDualPage(
      title: '3. 세기의 느낌',
      points: '많이 흐르면 밝아\n적게 흐르면 희미\n세기는 나중에 숫자\n지금은 밝기',
      story: '같은 전구라도 흐르는 이야기의 세기에 따라 밝기가 달라. 그게 전류의 세기 느낌이야.',
    ),
    ScienceDualPage(
      title: '4. 물이 아님',
      points: '전선에서 물이 나오진 않아\n전하가 자리를 옮기는 이야기\n비유는 잠깐만\n섞어 버리지 않기',
      story: '호스 속 물처럼 상상할 수는 있어도, 실제로 액체가 흘러나오진 않아.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '전압·저항이 다음\n자기와도 만남\n전자석으로 이어짐\n전하 별에서 옴',
      story: '흐름이 생겼으니, 얼마나 밀어 주는지와 길이 얼마나 빽빽한지를 다음 별에서.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '전류 = 전하의 흐름\n닫힌 길이 필요\n끊기면 꺼짐\n전구의 자리',
      story: '전류는 전하가 길을 따라 가는 이야기야. 길이 열려 있어야 해.',
    ),
  ];
  static const List<ScienceDualPage> ohm = [
    ScienceDualPage(
      title: '1. 밀어 주는 높이',
      points: '전지는 전하를 밀어\n그 밀기의 높이가 전압\n같은 길이라도\n높이 다르면 흐름이 달라',
      story: '언덕이 높으면 물이 더 급하게 흐르듯, 전지가 더 세게 밀면 전류 이야기도 커져. 비유는 여기까지만.',
    ),
    ScienceDualPage(
      title: '2. 길의 빽빽함',
      points: '전선이 가늘거나 길면\n흐름이 힘들어져\n그걸 저항이라 해\n빽빽한 길',
      story: '좁은 복도로는 사람이 덜 지나. 저항이 크면 같은 밀기에도 전류가 줄어.',
    ),
    ScienceDualPage(
      title: '3. 세 이웃',
      points: '전압이 세면 전류 커짐\n저항이 크면 전류 작아짐\n같은 길에서만\n짧게',
      story: '밀기와 빽빽함과 흐름, 셋이 한 장면이야. 공식 이름을 외우기보다 이 세 방향을 기억해.',
    ),
    ScienceDualPage(
      title: '4. 전구가 희미할 때',
      points: '전지가 지쳤거나\n길이 너무 빽빽하거나\n흐름이 약해짐\n고장만은 아님',
      story: '불빛이 약하다고 전구만 탓하지 마. 미는 높이와 길의 빽빽함도 같이 봐.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '전류 별에서 왔고\n전자석으로 이어질 수 있어\n너무 세면 길가 따뜻해짐\n열 나무와 악수',
      story: '저항이 있는 길에서는 흐름의 일부가 따뜻함으로 남아. 에너지 강이 여기서도 보여.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '전압 = 밀기\n저항 = 빽빽함\n전류 = 흐름\n기호 목록 아님',
      story: '전압·저항은 전류를 더하고 줄이는 두 손이야. 제곱 기호는 쓰지 마.',
    ),
  ];

  static const List<ScienceDualPage> magnet = [
    ScienceDualPage(
      title: '1. 또 다른 손',
      points: '자석은 끌어당기고\n어떤 것은 밀어내\n전기와 다른 나무의 가지\n같은 숲',
      story: '냉장고 문은 자석이 잡아. 풍선의 전기와 느낌이 닮았지만, 다른 손이야.',
    ),
    ScienceDualPage(
      title: '2. 두 끝',
      points: 'N과 S\n같은 끝은 밀고\n다른 끝은 당김\n전하와 비슷한 짝',
      story: '막대자석의 같은 글자를 가까이 대면 밀어내. 다른 글자는 딱 붙어.',
    ),
    ScienceDualPage(
      title: '3. 나침반',
      points: '작은 자석이\n한 방향을 가리킴\n지구도 큰 이야기\n지금은 바늘만',
      story: '나침반 바늘이 한쪽으로 기우는 건, 주변에 자기 이야기가 있어서야.',
    ),
    ScienceDualPage(
      title: '4. 철만은 아님',
      points: '잘 붙는 것이 있고\n거의 안 붙는 것이 있어\n나무와 종이는 조용\n철이 또렷',
      story: '클립은 따라오고 지우개는 그대로야. 모든 물건이 자석 친구는 아니야.',
    ),
    ScienceDualPage(
      title: '5. 전류와 만남',
      points: '전류가 흐르면\n자기 이야기가 켜질 수 있어\n전자석, 전류와 자기장\n다음 별들',
      story: '전기와 자기가 남남이 아니야. 전선 옆에서 나침반이 돌아가면 두 나무가 악수한 거야.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: 'N·S\n같은 끝 밀고 다른 끝 당김\n나침반이 힌트\n전자석으로',
      story: '자기는 끌어당기고 밀어내는 또 하나의 손이야. 전류와 곧 만난다.',
    ),
  ];

  static const List<ScienceDualPage> electromagnet = [
    ScienceDualPage(
      title: '1. 잠시 자석',
      points: '전선을 감고\n전류를 켜면\n철못이 클립을 당김\n끄면 놓침',
      story: '흑설이 코일에 전류를 넣으면 못이 자석이 돼. 스위치를 끄면 마법이 꺼져.',
    ),
    ScienceDualPage(
      title: '2. 전류가 열쇠',
      points: '흐름이 있어야 켜짐\n끊기면 자기도 꺼짐\n막대자석과 다른 점\n켤 수 있는 손',
      story: '냉장고 자석은 항상 붙어 있어. 전자석은 길이 열릴 때만 일해.',
    ),
    ScienceDualPage(
      title: '3. 감은 횟수',
      points: '더 많이 감으면\n이야기가 진해질 수 있어\n세기도 전류에 기대\n느낌만',
      story: '같은 전지라도 감은 수가 많으면 클립을 더 당기기도 해. 숫자는 실험에서.',
    ),
    ScienceDualPage(
      title: '4. 생활 속',
      points: '초인종, 크레인\n잠시 집고 놓는 자리\n항상 붙을 필요는 없어\n끄면 안전',
      story: '고철을 집었다가 놓는 큰 자석은, 끌 수 있어서 쓸모가 있어.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '전류, 자기\n전류와 자기장으로 심화\n옴 별과도 맞닿음\n중등의 장면',
      story: '전자석은 전류와 자기가 한 물건이 된 자리야. 다음 별에서 전선 둘레를 봐.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '전류 켜면 자석\n끄면 꺼짐\n감을수록, 흐를수록\n공식 없음',
      story: '전자석은 ‘켤 수 있는 자석’이야. 막대자석과 구별해.',
    ),
  ];

  static const List<ScienceDualPage> currentField = [
    ScienceDualPage(
      title: '1. 전선 옆 나침반',
      points: '곧은 전선에 전류가 흐르면\n옆 나침반이 기울어\n흐름 둘레에 자기 이야기\n중등 심화',
      story: '은설이 전선을 나침반 가까이 두고 스위치를 켜면 바늘이 꿈틀해. 전류가 자기 손을 만든 거야.',
    ),
    ScienceDualPage(
      title: '2. 끄면 돌아옴',
      points: '흐름이 멈추면\n바늘이 제자리 쪽으로\n자기 이야기도 꺼짐\n전자석과 같은 가족',
      story: '스위치를 끄면 바늘이 한숨 돌려. 전류와 자기장은 같이 켜지고 같이 꺼져.',
    ),
    ScienceDualPage(
      title: '3. 둘레',
      points: '전선을 축처럼\n둘레에 이야기가 돎\n방향은 흐름을 따라\n지금은 기울기만',
      story: '동그란 화살표를 외우기보다, ‘옆이 기울어진다’는 장면만 남겨.',
    ),
    ScienceDualPage(
      title: '4. 코일이 되면',
      points: '감으면 이야기가 모여\n전자석이 또렷해짐\n한 가닥보다 진함\n이전 별과 이어짐',
      story: '한 가닥의 작은 손이, 감으면 모여서 못을 당기는 손이 돼.',
    ),
    ScienceDualPage(
      title: '5. 고등 문은 없음',
      points: '유도나 회전 역학은\n여기서 열지 않아\n나침반과 코일만\n잠긴 별은 나중에',
      story: '더 깊은 이름은 현대·고등 쪽에 잠가 두었어. 오늘은 전선과 바늘이면 충분해.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '전류 둘레에 자기\n끄면 같이 꺼짐\n코일이 모음\n심화지만 중등 장면',
      story: '전류와 자기장은 두 나무가 악수하는 별이야. 나침반이 증인이야.',
    ),
  ];

  static const List<ScienceDualPage> lightStraight = [
    ScienceDualPage(
      title: '1. 곧은 길',
      points: '빛은 곧게 와\n손과 벽 사이에\n그림자가 생기는 까닭\n빛의 입구',
      story: '손전등을 벽에 비추고 손을 넣으면 손 모양 그림자가 져. 빛이 손을 돌아 휘지 않아서야.',
    ),
    ScienceDualPage(
      title: '2. 막히면 그림자',
      points: '중간이 막히면\n뒤는 어두워\n곧은 길이 끊긴 자리\n밤의 옆모습',
      story: '나무 뒤에 서면 그늘이야. 빛이 나무를 뚫고 곧게 오지 못한 거야.',
    ),
    ScienceDualPage(
      title: '3. 작은 구멍',
      points: '작은 틈으로 들어온 빛\n곧은 줄처럼 보여\n먼지 속에서\n길을 볼 수 있어',
      story: '어두운 방 커튼 틈으로 햇살이 줄처럼 들어와. 그 줄이 곧아 보여.',
    ),
    ScienceDualPage(
      title: '4. 여러 방향',
      points: '전구는 여러 곧은 길을\n한꺼번에 보내\n각각은 그래도 곧아\n사방으로',
      story: '한 점에서 여러 화살표가 나가도, 한 화살표는 곧아. 꺾이는 이야기는 다음 별.',
    ),
    ScienceDualPage(
      title: '5. 이웃',
      points: '반사·굴절에서 꺾임\n파동 다리로 이어짐\n전자기 나무와도 멀리\n지금은 곧음만',
      story: '빛은 전자기 나무의 먼 가지이기도 해. 입구는 그림자야.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '빛은 곧게\n막히면 그림자\n틈새의 줄\n다음엔 튕기고 꺾임',
      story: '빛의 직진은 ‘곧은 길’이야. 그림자가 그 증인이야.',
    ),
  ];

  static const List<ScienceDualPage> reflect = [
    ScienceDualPage(
      title: '1. 튕김',
      points: '거울에 가면\n빛이 튕겨 돌아와\n얼굴을 보게 해\n반사',
      story: '흑설이 거울을 보면 흑설이 있어. 빛이 얼굴에서 거울로, 다시 눈으로 튕긴 거야.',
    ),
    ScienceDualPage(
      title: '2. 들어오는 각, 나가는 각',
      points: '비스듬히 들어가면\n비스듬히 나가\n곧게 치면 곧게 돌아와\n각도 이름은 짧게',
      story: '벽에 공을 던지듯, 들어가는 기울기와 나가는 기울기가 닮아. 어려운 기호는 생략.',
    ),
    ScienceDualPage(
      title: '3. 꺾임',
      points: '물컵 속 빨대가\n꺾여 보여\n다른 물질로 들어가면\n길이 살짝 꺾여 굴절',
      story: '물속의 빨대가 부러진 것처럼 보이는 건, 빛이 물에서 길을 꺾어서야. 빨대가 진짜 부러진 게 아니야.',
    ),
    ScienceDualPage(
      title: '4. 두 장면',
      points: '거울 = 튕김\n물·유리 = 꺾임\n둘 다 빛의 길\n직진의 이웃',
      story: '같은 빛인데 만남에 따라 튕기거나 꺾여. 두 말을 섞지 마.',
    ),
    ScienceDualPage(
      title: '5. 다리',
      points: '파동의 느낌으로 이어짐\n전자기 나무와도\n지금은 거울과 빨대만\n중등 장면',
      story: '더 깊은 이름(렌즈 공식)은 열지 않아. 눈에 보이는 두 장면이면 충분해.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '반사는 튕김\n굴절은 꺾임\n거울과 물컵\n직진 다음 별',
      story: '빛은 곧게 오다가, 거울에서 튕기고 물에서 꺾여.',
    ),
  ];

  static const List<ScienceDualPage> wave = [
    ScienceDualPage(
      title: '1. 줄의 출렁임',
      points: '줄을 위아래로\n흔들리면 출렁임이 감\n줄 자체는 통째로 안 감\n파동의 느낌',
      story: '은설이 줄 끝을 흔들면 마루가 달려가. 줄의 한 점은 주로 위아래야. 자리가 아니라 흔들림이 흘러.',
    ),
    ScienceDualPage(
      title: '2. 물결',
      points: '연못에 돌을 던지면\n동그라미가 퍼져\n물은 멀리 이사가 아님\n흔들림이 퍼짐',
      story: '나뭇잎은 주로 제자리에서 흔들려. 물결만 밖으로 가. 그게 파동의 핵심 느낌이야.',
    ),
    ScienceDualPage(
      title: '3. 다리',
      points: '역학의 줄·물결\n전기·자기의 빛\n두 나무를 잇는 다리\n새 나무를 안 만듦',
      story: '파동은 여섯 번째 큰 나무가 아니야. 힘역학과 전자기 사이에 놓은 다리지.',
    ),
    ScienceDualPage(
      title: '4. 빛도 출렁임?',
      points: '빛은 곧은 길이면서\n더 깊은 층에서는 출렁임\n지금은 느낌만\n잠긴 별로 미룸',
      story: '그림자와 거울만으로도 빛은 충분해. 출렁이는 빛은 나중에.',
    ),
    ScienceDualPage(
      title: '5. 소리도 이웃',
      points: '소리도 흔들림이 감\n오늘은 줄과 물결만\n열지 않은 문\n중등 다리',
      story: '소리를 크게 열면 나무가 바빠져. 다리 위에서는 줄만 밟자.',
    ),
    ScienceDualPage(
      title: '6. 한눈에',
      points: '흔들림이 흐름\n물질이 통째로 가지 않음\n역학·전자기 다리\n공식 없음',
      story: '파동은 ‘흔들림이 가는 것’이야. 이사하는 물이 아니야.',
    ),
  ];

  static const List<ScienceDualPage> temperature = [
    ScienceDualPage(
      title: '1. 온도는 입자의 활기',
      points:
          '차갑고 따뜻한 정도를 숫자로\n입자의 움직임이 활발한 정도\n온도가 높을수록 움직임이 활발\n손은 직전에 만진 것에 속기도 함',
      story:
          '은설이 컵을 잡으면 손이 먼저 안다. 그 느낌을 숫자로 적은 것이 온도다. '
          '온도가 높다는 말은, 그 물질을 이루는 입자가 더 활발히 움직인다는 말이다. '
          '손은 방금 만진 것에 속으니, 같은 물을 온도계가 더 덜 속고 말한다.',
    ),
    ScienceDualPage(
      title: '2. 활발하면 사이가 보통 멀어진다',
      points:
          '온도↑ → 움직임↑\n움직임이 커지면 사이가 보통 멀어짐\n가까워진다는 말은 식을 때\n비열·팽창으로 이어짐',
      story:
          '입자가 더 세게 흔들리면 서로 밀어내듯 사이가 멀어진다. 그래서 더워지면 부피가 늘어나는 쪽이 보통이다. '
          '뜨거운 물체가 식을 때에는 움직임이 둔해지고 사이가 다시 가까워진다. '
          '‘온도가 높을수록 입자가 가깝다’는 말은 뒤집힌 것이다.',
      illustAsset: 'assets/science/practice/heat_particles.png',
    ),
    ScienceDualPage(
      title: '3. 온도와 열은 다른 말',
      points:
          '온도 = 지금 여기의 상태\n열 = 옮겨 가는 에너지\n컵이 뜨거운 것과\n그 뜨거움이 손으로 가는 것',
      story:
          '흑설이 뜨거운 국과 찬 숟가락을 본다. '
          '국의 온도는 지금 국이 얼마나 뜨거운지다. '
          '열이 숟가락으로 옮기면 숟가락의 온도가 올라가고 국은 조금 식는다. '
          '상태의 말과 이동의 말을 한 단어로 두지 마라.',
    ),
    ScienceDualPage(
      title: '4. 왜 열평형으로 가나',
      points:
          '다른 온도의 두 물체가 닿으면\n뜨거운 쪽 → 차가운 쪽\n같아질 때까지 열이 흐름\n같아지면 더 흐를 이유가 없음',
      story:
          '온도가 다르면 입자의 활기가 다르다. 맞닿으면 활기가 이웃으로 전해진다. '
          '뜨거운 쪽은 둔해지고, 차가운 쪽은 활발해진다. '
          '두 온도가 같아지면 한쪽으로만 밀 이유가 사라진다. 그 상태가 열평형이다. '
          '평형이 되어서야 접촉식 온도계가 물체의 온도를 말할 수 있다.',
    ),
    ScienceDualPage(
      title: '5. 평형이 보이는 자리',
      points:
          '한약 팩을 뜨거운 물에\n냉장고 속 음식\n얼음 위 생선\n수박을 시원한 물에',
      story:
          '팩을 뜨거운 물에 넣으면 열이 팩으로 가 온도가 올라간다. '
          '냉장고는 음식에서 열을 빼 차갑게 만든다. '
          '생선을 얼음 위에 두면 열이 얼음 쪽으로 빠져 신선이 유지된다. '
          '모두 같아지려는 쪽으로 열이 일하는 자리다.',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 온도 = 입자 움직임의 활기\n'
          '② 보통 온도↑ 사이가 멀어짐\n'
          '③ 열은 이동, 온도는 상태\n'
          '④ 열평형 = 온도가 같아짐',
      story:
          '숫자의 공식 전에, 입자가 왜 그렇게 움직이는지를 남겨라.',
    ),
  ];

  static const List<ScienceDualPage> heatMove = [
    ScienceDualPage(
      title: '1. 왜 뜨거운 쪽에서만 가나',
      points:
          '활기가 많은 쪽에서 적은 쪽으로\n스스로 반대로는 잘 안 감\n차이가 줄어드는 방향\n평형을 향함',
      story:
          '찬 숟가락을 뜨거운 국에 담그면 숟가락이 따뜻해진다. '
          '국 입자의 활기가 숟가락 쪽으로 전해지기 때문이다. '
          '차가운 쪽이 알아서 뜨거운 쪽으로 열을 밀어 올리는 일은 이 단원에서 하지 않는다. '
          '방향이 있는 까닭은, 차이가 있어야 흐르기 때문이다.',
    ),
    ScienceDualPage(
      title: '2. 전도: 이웃에 차례로',
      points:
          '고체에서 흔들림이 이웃으로\n물질마다 빠르기가 다름\n금속이 빠르고 나무는 느림\n손잡이를 나무로 두는 이유',
      story:
          '고체는 입자가 자리를 지키고 흔들림만 옆 입자에게 넘긴다. 그게 전도다. '
          '금속은 이 넘김이 빨라 냄비 손잡이까지 금방 뜨거워진다. '
          '나무는 느려서 잡을 수 있다. '
          '같은 불이라도 길이 다르면 손에 닿는 때가 다르다.',
    ),
    ScienceDualPage(
      title: '3. 대류: 유체가 자리를 바꿈',
      points:
          '액체·기체가 움직이며 옮김\n뜨거운 쪽이 가벼워 올라감\n식은 쪽이 내려옴\n끓는 물의 위아래',
      story:
          '물과 공기는 입자 자리가 느슨해 덩어리째 움직일 수 있다. '
          '데워진 부분이 올라가 식고, 차가운 부분이 내려와 데워진다. 그 순환이 대류다. '
          '온풍기가 방을 데우는 것도, 국이 아래부터 끓는 것도 이 길이다. '
          '고체처럼 제자리 흔들림만으로는 설명이 안 된다.',
    ),
    ScienceDualPage(
      title: '4. 복사: 매질이 없어도',
      points:
          '전자기파로 떨어져 옮김\n진공에서도 가능\n햇볕이 얼굴을 달굼\n전도·대류가 못 하는 칸',
      story:
          '태양과 지구 사이에는 공기처럼 잇는 알갱이가 거의 없다. '
          '그런데도 얼굴이 따뜻해진다. 열이 빛처럼 공간을 건너온 것이다. 복사. '
          '캠프파이어 옆에서 얼굴만 그을리는 것도 이 길이다. '
          '맞닿지 않았고 바람이 없어도 옮길 수 있는 이유가 여기 있다.',
    ),
    ScienceDualPage(
      title: '5. 세 길을 가르다',
      points:
          '냄비 손잡이: 전도\n국이 위아래로: 대류\n햇볕: 복사\n한 냄비에도 길이 여럿일 수 있음',
      story:
          '은설이 냄비를 본다. 손잡이까지는 전도, '
          '국이 위아래로 섞이는 것은 대류, '
          '창가 햇볕은 복사다. '
          '이름을 먼저 외우지 말고, 무엇이 흔들림을 넘기는지·무엇이 자리를 바꾸는지·무엇이 공간을 건너는지 읽어라.',
      illustAsset: 'assets/science/practice/heat_three_paths.png',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 열은 뜨거운 쪽 → 차가운 쪽\n'
          '② 전도: 고체 이웃\n'
          '③ 대류: 유체 순환\n'
          '④ 복사: 매질 없이',
      story:
          '세 이름은 세 가지 일이 다르기 때문에 갈라진다. 무엇이 흔들리고 무엇이 건너는지가 길을 말한다.',
    ),
  ];

  static const List<ScienceDualPage> expand = [
    ScienceDualPage(
      title: '1. 같은 열인데 온도가 다른 이유',
      points:
          '열량 = 옮겨 간 열의 양\n질량이 크면 온도 변화가 작음\n물질마다 온도가 잘 안 오르는 정도가 다름\n그 정도가 비열(정성)',
      story:
          '같은 불을 켜도 물 한 컵과 물 한 솥은 온도가 오르는 빠르기가 다르다. 데울 알갱이가 많아서다. '
          '질량이 같아도 물질이 다르면 또 다르다. '
          '어떤 물질 1 kg의 온도를 1℃ 올리는 데 필요한 열의 양을 비열이라고 부른다. '
          '중1에서는 식을 계산하지 않는다. ‘물이 잘 안 변한다’는 성미만 남겨라.',
    ),
    ScienceDualPage(
      title: '2. 물이 큰 까닭',
      points:
          '물은 비열이 큼\n해안은 내륙보다 기온 변화가 작음\n냉각수·뚝배기\n프라이팬·얇은 관은 빨리 뜨거워짐',
      story:
          '바다는 잘 안 뜨거워지고 잘 안 식는다. 해안 기온이 내륙보다 부드러운 이유다. '
          '자동차 냉각수가 물인 것도, 엔진이 갑자기 끓지 말라고다. '
          '뚝배기는 오래 따뜻하고, 프라이팬은 빨리 뜨거워 음식을 익힌다. '
          '온도 변화가 작아야 하면 비열이 큰 쪽, 빨리 변해야 하면 작은 쪽을 고른다.',
    ),
    ScienceDualPage(
      title: '3. 왜 더우면 자리가 넓어지나',
      points:
          '온도↑ 움직임↑\n사이가 멀어짐\n길이·부피가 늘어남 = 열팽창\n식으면 수축',
      story:
          '입자가 더 세게 흔들리면 사이가 멀어진다. 그래서 온도가 올라가면 길이나 부피가 늘어난다. '
          '철길 틈은 여름에 기어서 이웃 레일과 부딪치지 말라고 남겨 둔 자리다. '
          '식으면 사이가 다시 가까워져 줄어든다.',
    ),
    ScienceDualPage(
      title: '4. 물질마다 늘어나는 정도가 다름',
      points:
          '고체보다 액체가 보통 더 늘어남\n에탄올이 물보다 잘 늘어남\n온도계 기둥\n풍선이 따뜻하면 팽팽',
      story:
          '고체는 자리가 묶여 조금, 액체는 더, 기체는 더 잘 넓어진다. '
          '같은 액체라도 에탄올이 물보다 잘 늘어나 온도계 기둥으로 쓰인다. '
          '뚜껑이 안 열릴 때 뚜껑에 뜨거운 물을 부으면, 뚜껑이 병보다 빨리 넓어져 느슨해진다.',
    ),
    ScienceDualPage(
      title: '5. 바이메탈이 휘는 이유',
      points:
          '팽창 정도가 다른 두 금속을 붙임\n더우면 잘 늘어나는 쪽이 바깥\n덜 늘어나는 쪽으로 휨\n온도 조절기에 씀',
      story:
          '두 금속을 붙여 데우면, 잘 늘어나는 쪽이 더 길어진다. '
          '붙어 있으니 직선으로 못 가고, 덜 늘어나는 금속 쪽으로 휜다. '
          '그래서 바이메탈이 스위치를 밀거나 당길 수 있다. '
          '휘는 마법이 아니라, 늘어남이 달라서 생기는 몸짓이다.',
      illustAsset: 'assets/science/practice/heat_bimetal.png',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 비열 큼 → 온도가 잘 안 변함(정성)\n'
          '② 물: 해안·냉각수·뚝배기\n'
          '③ 열팽창: 입자 사이가 멀어짐\n'
          '④ 바이메탈: 팽창 차이',
      story:
          'Q=cmΔT 계산은 하지 않는다. 물이 느리고 철이 늘어나는 일만 남겨라.',
    ),
  ];
}
