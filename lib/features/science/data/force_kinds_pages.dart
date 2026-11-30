import 'package:morpheusmath/features/science/data/force_kinds_cycle1.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 힘의 종류 개념 기본서. 장마다 DualPane. 공식 목록이 아니다.
class ForceKindsPages {
  ForceKindsPages._();

  static List<ScienceDualPage> forLevelId(String levelId) {
    return forTopic(ForceKindsCycle1.topicIdOf(levelId));
  }

  static List<ScienceDualPage> forTopic(String topicId) {
    return switch (topicId) {
      'P-ME-C1-01' => feel,
      'P-ME-C1-02' => gravity,
      'P-ME-C1-03' => elastic,
      'P-ME-C1-04' => friction,
      'P-ME-C1-05' => arrows,
      _ => const [],
    };
  }

  static const List<ScienceDualPage> feel = [
    ScienceDualPage(
      title: '1. 손을 대 보면',
      points:
          '상자를 밀다 만 손\n'
          '닿는 자리에서\n'
          '뭔가 바뀌려 해\n'
          '그 느낌이 힘',
      story:
          '은설이 복도 상자를 밀다 손을 거뒀어. '
          '손은 떠났는데, 그 순간 상자가 살짝 움직이려 했지. '
          '공식 이름은 아직 없어도 돼. '
          '손이 닿아 움직임을 바꾸려던 그 느낌을, 힘이라고 부를게.',
      illustAsset: 'assets/science/concept/eun_push.webp',
    ),
    ScienceDualPage(
      title: '2. 밀기와 당기기',
      points:
          '힘은 밀거나 당김\n'
          '방향이 있어\n'
          '세기도 있어\n'
          '숫자보다 장면이 먼저',
      story:
          '문을 밀면 열리고, 서랍을 당기면 나와. '
          '같은 ‘힘’인데 방향이 다르면 이야기가 달라져. '
          '세게 밀면 더 크게 바뀌고, 약하게 밀면 조금만 바뀌어. '
          '먼저 장면을 잡고, 구체적인 계산은 나중에.',
      illustAsset: 'assets/science/concept/eun_pull.webp',
    ),
    ScienceDualPage(
      title: '3. 움직임이 바뀔 때',
      points:
          '멈춰 있던 것이 출발\n'
          '가던 것이 느려짐\n'
          '방향이 꺾임\n'
          '빠름이 불어남',
      story:
          '힘이 하는 일은 ‘움직임을 바꾸는 것’이야. '
          '가만히 있던 공을 굴리거나, 굴러가던 공을 손으로 막거나, '
          '가던 길을 옆으로 밀면 방향이 꺾여. '
          '움직임이 그대로면, 그 순간에는 이야기를 바꾸는 힘이 없던 거야.',
    ),
    ScienceDualPage(
      title: '4. 멈춰 있던 것을',
      points:
          '정지해 있던 상자\n'
          '밀면 움직이기 시작\n'
          '출발도 힘의 일\n'
          '손의 방향이 가는 방향',
      story:
          '복도 끝 상자는 원래 가만히 있어. '
          '은설이 앞으로 밀면 그때부터 앞으로 가려 하지. '
          '출발은 마법이 아니야. 멈춰 있던 움직임을 깨는 힘이 있었던 거야.',
    ),
    ScienceDualPage(
      title: '5. 멈추게 할 때도',
      points:
          '굴러오던 공\n'
          '손으로 받으면 느려짐\n'
          '멈추는 것도 힘\n'
          '반대쪽으로 막음',
      story:
          '굴러오던 공을 받으면, 손은 공의 가는 길과 반대로 막아. '
          '그래서 공이 느려지고, 이윽고 멈춰. '
          '힘을 준다고 해서 늘 더 빨라지는 건 아니야. 멈추게 하는 힘도 힘이야.',
    ),
    ScienceDualPage(
      title: '6. 길을 꺾는 힘',
      points:
          '옆으로 살짝 밀면\n'
          '가던 길이 꺾여\n'
          '방향이 바뀌는 것도\n'
          '움직임이 바뀐 것',
      story:
          '앞으로만 굴러가던 구슬을 손가락으로 옆에서 툭. '
          '속도의 숫자를 몰라도, 길은 분명 꺾였어. '
          '힘의 방향이 움직임의 방향을 틀 수 있어. '
          '그래서 힘에는 언제나 ‘어느 쪽’이 붙어 다녀.',
    ),
    ScienceDualPage(
      title: '7. 힘이 안 보일 때',
      points:
          '이미 가고 있으면\n'
          '더 안 밀어도\n'
          '한동안 그대로일 수 있어\n'
          '이어서 배울 내용: 움직임',
      story:
          '얼음 위에서 살짝 밀면, 손을 떼도 한동안 미끄러져. '
          '그때는 이야기를 더 바꾸려는 손이 없는 거야. '
          '이미 가지고 있던 움직임이 남는 장면. '
          '그 이야기는 나중에 ‘움직임’에서 다시 만날게.',
    ),
    ScienceDualPage(
      title: '8. 서로 미는 손',
      points:
          '은설이 상자를 밀면\n'
          '상자도 은설을 민다\n'
          '손은 언제나 짝\n'
          '이 짝을 작용·반작용이라고 부른다',
      story:
          '복도 상자를 밀 때, 손바닥이 아픈 건 상자가 손을 밀고 있어서야. '
          '은설 → 상자, 상자 → 은설. 두 손이 한 장면의 짝이다. '
          '이 짝을 작용·반작용이라고 부른다. 서로 반대쪽으로 밀고 당기는 손이다. '
          '크기를 식으로 푸는 칸은 아직 아니야. 지금은 이름과 장면만 보면 돼.',
      illustAsset: 'assets/science/concept/both_push.webp',
    ),
    ScienceDualPage(
      title: '9. 모양도 바꾼다',
      points:
          '힘은 움직임만 바꾸는 게 아님\n점토를 누르면 납작해짐\n용수철을 늘이면 길이가 변함\n운동 상태 또는 모양, 또는 둘 다',
      story:
          '과학에서 힘은 ‘운동 상태나 모양을 변하게 하는 원인’이다. '
          '상자 출발은 운동이고, 스펀지를 누르는 것은 모양이다. '
          '둘 중 하나만 바꿔도 힘이 일한 것이다.',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 힘은 밀거나 당김\n'
          '② 방향과 세기가 있음\n'
          '③ 출발·정지·꺾임 또는 모양을 바꿈\n'
          '④ 손의 짝 = 작용·반작용',
      story:
          '서로 미는 손의 이름을 작용·반작용이라고 부른다. '
          '크기를 식으로 푸는 것은 아직이다. 장면만 남기면 중력·탄성·마찰이 열린다.',
    ),
  ];

  static const List<ScienceDualPage> gravity = [
    ScienceDualPage(
      title: '1. 아래로 가는 까닭',
      points:
          '손을 놓으면\n'
          '아래로 떨어져\n'
          '공도, 연필도\n'
          '같은 아래',
      story:
          '흑설이 지우개를 놓으면 바닥으로 떨어져. '
          '공이든 책이든, 놓는 순간 이야기는 아래야. '
          '누가 발로 차는 게 아닌데. 눈에 안 보여도 아래로 당기는 힘이 있어.',
      illustAsset: 'assets/science/concept/gravity_drop_sd.webp',
    ),
    ScienceDualPage(
      title: '2. 서로 당기는 힘',
      points:
          '질량이 있으면 서로 당김\n'
          '그 힘이 너무 작아서\n'
          '지구·달 정도여야 느껴짐\n'
          '친구와는 안 느껴짐',
      story:
          '중력은 서로 질량이 있으면 당기는 힘이야. '
          '하지만 너무 작은 힘이라서, 지구나 달 정도 돼야 서로 당기는 힘이 느껴져. '
          '따라서 옆에 있는 친구와 당기는 힘은 느껴지지 않아. '
          '주변에 질량이 없는, 아무 존재도 없는 우주 공간에서는 떨어진다는 개념이 없어. '
          '대신 달에서는 지구보다 작지만 꽤 큰 질량이 있어서 당기는 힘을 느낄 수 있어. '
          '반대로 지구보다 더 무거운 행성에 간다면, 우리는 서 있는 것도 힘들 수도 있지.',
      illustAsset: 'assets/science/concept/gravity_friends_sd.webp',
    ),
    ScienceDualPage(
      title: '3. 우주에서는',
      points:
          '주변에 질량이 없으면\n'
          '당김을 못 느낌\n'
          '떨어진다는 말이 없음\n'
          '중력이 거의 없어 무게는 거의 0',
      story:
          '은설과 흑설이 아무 행성도 없는 자리에 떠 있어. '
          '아래가 없으니 떨어질 곳이 없어. '
          '질량은 그대로지만 중력에 의한 힘이 거의 없으므로 무게는 거의 0이야.',
      illustAsset: 'assets/science/concept/gravity_space_sd.webp',
    ),
    ScienceDualPage(
      title: '4. 질량과 무게',
      points:
          '질량은 kg, 무게는 N\n'
          'W = mg, g = 10\n'
          '질량은 안 변함\n'
          '무게는 행성마다, 우주에서 0',
      story:
          '질량은 얼마나 있는지, 물건 그 자체야. 단위는 kg. 장소를 옮겨도 그대로. '
          '무게는 행성이 그걸 얼마나 세게 당기냐야. 힘이니까 N이고, 방향은 아래. '
          '우주에서는 당김이 안 느껴지니 무게가 0이야. '
          '저울이 눌러 주는 숫자도, 사실은 이 당김을 읽고 있는 거야.',
    ),
    ScienceDualPage(
      title: '5. 두 말을 섞지 말기',
      points:
          '질량은 본질적인 양\n'
          '무게는 당기는 힘\n'
          '같은 가방이어도\n'
          '말은 둘이야',
      story:
          '같은 물병을 들고 있어도, ‘얼마나 있는지’와 ‘얼마나 무겁게 느껴지나’는 다른 질문이야. '
          '손에 느껴지는 당김이 무게고, 병 안에 물이 얼마나 있는지가 질량이야. '
          '흑설이 ‘무거워’라고 하면, 대개 당기는 힘을 말한 거야.',
    ),
    ScienceDualPage(
      title: '5-2. 저울이 다른 까닭',
      points:
          '윗접시저울: 질량을 비교\n앉은뱅이저울: 누르는 힘(무게)\n장소가 바뀌면 무게 저울 숫자가 달라질 수 있음\n질량은 그대로',
      story:
          '윗접시저울은 양쪽을 비교해 ‘얼마나 있는지’를 본다. '
          '앉은뱅이저울은 눌리는 힘을 읽으니 무게에 가깝다. '
          '달에 가져가면 앉은뱅이 숫자는 작아져도, 돌이 얼마나 있는지는 그대로다.',
    ),
    ScienceDualPage(
      title: '6. 달은 더 약하게',
      points:
          '물체의 질량은 그대로\n'
          '달의 질량이 작아 당김이 약함\n'
          '그래서 가볍게 느껴짐\n'
          '높이 뛸 수 있음',
      story:
          '본질적인 양인 물체의 질량은 그대로였지만, 달의 질량이 작아서 당기는 힘이 약해. '
          '그래서 가볍게 느껴지고 높이 뛸 수 있어. '
          '‘가벼워졌다’는 당김이 약해졌다는 말이지, 돌이 줄어든 게 아니야.',
      illustAsset: 'assets/science/concept/gravity_moon_sd.webp',
    ),
    ScienceDualPage(
      title: '7. 힘을 주면 빨라진다',
      points:
          '속도: 시간당 얼마나 가나\n'
          '가속도: 시간당 얼마나 빨라지나\n'
          '힘이 있으면\n'
          '가속도가 생긴다',
      story:
          '속도는 한 시간에 얼마나 많은 거리를 가느냐야. '
          '가속도는 한 시간에 얼마나 많이 빨라지느냐야. '
          '힘을 주면 그냥 가는 게 아니라, 점점 빨라지는 이야기가 붙어. 그걸 가속도라고 해.',
      illustAsset: 'assets/science/concept/gravity_accel_sd.webp',
    ),
    ScienceDualPage(
      title: '8. 중력가속도',
      points:
          '중력도 힘이라서\n'
          '가속도를 만듦\n'
          '그 가속도를\n'
          '중력가속도라고 함',
      story:
          '손을 놓은 지우개는 같은 빠르기로 가지 않아. 아래로 갈수록 속도가 점점 빨라져. '
          '중력이 만드는 그 빨라짐을 중력가속도라고 해. '
          '여기서는 g = 10 N/kg 로 세. W = mg 의 g가 바로 그 이야기야.',
      illustAsset: 'assets/science/concept/gravity_accel_sd.webp',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 질량 있는 것끼리 당김. 아주 작아서 지구·달 정도여야 느껴짐\n'
          '② 질량 kg, 무게 N. 질량은 변하지 않고 무게는 중력에 따라 달라진다\n'
          '③ 달에선 무게가 지구의 6분의 1. 3 kg면 30 N ÷ 6 = 5 N으로 훨씬 가볍게 느껴짐\n'
          '④ 힘이 있으면 가속도. 중력이 만드는 가속도가 중력가속도. 속도가 점점 빨라짐',
      story:
          '질량과 무게를 혼동하지 않으면 이 단원은 끝이다. '
          '질량은 kg, 무게는 N이며 무게는 중력에 따라 달라진다. '
          '중력이 거의 없는 곳에서는 무게도 거의 0이야.',
    ),
  ];

  static const List<ScienceDualPage> elastic = [
    ScienceDualPage(
      title: '1. 늘이면',
      points:
          '고무줄을 늘이면\n'
          '원래 길이로\n'
          '돌아가려 해\n'
          '손이 그걸 느껴',
      story:
          '은설이 고무줄을 양쪽으로 늘이면, 손가락이 가운데로 당겨져. '
          '고무줄이 ‘돌아가고 싶다’고 손을 잡아당기는 거야. '
          '그 되돌리려는 힘이 탄성력이야.',
      illustAsset: 'assets/science/concept/eun_elastic.webp',
    ),
    ScienceDualPage(
      title: '2. 누르면',
      points:
          '스펀지를 누르면\n'
          '펴지려 해\n'
          '용수철을 눌러도\n'
          '밀어 올려',
      story:
          '늘이는 것만 탄성이 아니야. '
          '스펀지를 누르면 다시 부풀어 오르려 하고, 용수철을 눌러도 손을 밀어. '
          '찌그러뜨린 쪽과 반대 방향으로, 모양을 되돌리려 해.',
    ),
    ScienceDualPage(
      title: '3. 되돌리는 방향',
      points:
          '늘인 반대쪽으로\n'
          '누른 반대쪽으로\n'
          '변형을 취소하려는 힘\n'
          '방향이 분명함',
      story:
          '오른쪽으로 늘이면 왼쪽·가운데로 잡아당기고, '
          '아래로 누르면 위로 밀어. '
          '탄성력의 방향은 ‘네가 바꾼 모양을 취소하는 쪽’이야. '
          '그래서 화살표를 그리면, 변형과 반대야.',
    ),
    ScienceDualPage(
      title: '4. 많이 바꾸면',
      points:
          '조금 늘이면 약하게\n'
          '많이 늘이면 세게\n'
          '세기도 장면으로 느껴\n'
          '숫자는 정수로만',
      story:
          '고무줄을 살짝 당기면 손가락이 약하게 조여. '
          '더 많이 당기면 더 세게 되돌아가려 하지. '
          '같은 줄인데도, 얼마나 모양을 바꿨느냐에 세기가 따라가. '
          '용수철이 늘어난 길이가 2배가 되면 탄성력도 2배가 된다. 길이에 비례한다. '
          'F=−kx 이름은 아직 부르지 않아도 된다.',
    ),
    ScienceDualPage(
      title: '5. 용수철과 고무줄',
      points:
          '둘 다 탄성\n'
          '모양을 바꿨다 되돌림\n'
          '문이 닫히는 스프링도\n'
          '같은 이야기',
      story:
          '실험실 용수철이든 머리끈이든, 이야기는 같아. '
          '모양을 바꿨더니 원래를 찾으려 손을 민다. '
          '문 뒤 스프링이 문을 닫는 것도, 눌렸던 용수철이 펴지려는 힘이야.',
    ),
    ScienceDualPage(
      title: '6. 손을 놓으면',
      points:
          '잡고 있으면 팽팽\n'
          '손을 놓으면 돌아감\n'
          '돌아가는 동안에도\n'
          '힘이 이야기를 바꿈',
      story:
          '늘인 채로 잡고 있으면, 손은 계속 반대로 당겨져. '
          '손을 놓으면 고무줄이 줄어들며 움직임을 만들어. '
          '탄성력도 움직임을 바꾸는 힘이야. ‘힘의 느낌’과 이어져.',
    ),
    ScienceDualPage(
      title: '7. 부러지면',
      points:
          '너무 늘이면 끊김\n'
          '끊기면 되돌리지 못함\n'
          '그때는 탄성이 끝난 것\n'
          '모든 물건이 탄성은 아님',
      story:
          '고무줄을 끝없이 늘일 수는 없어. 끊기면 되돌아갈 모양이 사라져. '
          '찰흙처럼 눌러도 그대로인 것도 있어. '
          '탄성은 ‘모양을 바꿨다가 되찾을 수 있을 때’의 힘이야.',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 늘이거나 누르면 원래 모양으로\n'
          '② 방향은 변형의 반대\n'
          '③ 많이 바꿀수록 더 세다\n'
          '④ 끊기면 탄성이 끝난다',
      story: '용수철 숫자(k)는 뒤에서. 지금은 되돌리는 방향만 남긴다.',
    ),
  ];

  static const List<ScienceDualPage> friction = [
    ScienceDualPage(
      title: '1. 미끄러움을 막는 손',
      points:
          '바닥과 맞닿은 곳\n'
          '미끄러지려 하면\n'
          '반대로 잡아 줌\n'
          '그게 마찰력',
      story:
          '책상을 손바닥으로 밀면, 손이 잘 안 가는 느낌이 있어. '
          '바닥이 미끄러움을 붙잡는 거야. '
          '그 붙잡는 힘을 마찰력이라고 해.',
    ),
    ScienceDualPage(
      title: '2. 반대 방향',
      points:
          '미끄러지는 쪽의\n'
          '반대쪽으로 작용\n'
          '앞으로 밀면 뒤로\n'
          '방향을 먼저 봐',
      story:
          '은설이 상자를 앞으로 밀면, 바닥 마찰은 뒤로 잡아. '
          '그래서 미끄러운 얼음보다 카펫에서 더 세게 밀어야 해. '
          '마찰력의 첫 규칙은 방향이야. 미끄러움의 반대.',
      illustAsset: 'assets/science/concept/eun_friction.webp',
    ),
    ScienceDualPage(
      title: '3. 멈추게도 하고',
      points:
          '굴러가던 공이\n'
          '잔디에서 느려짐\n'
          '마찰이 움직임을 줄임\n'
          '정지도 힘의 일',
      story:
          '복도에서 굴린 공이 천천히 멈추는 건, 바닥이 살짝살짝 반대쪽으로 잡아채서야. '
          '‘힘의 느낌’에서 본 ‘멈추게 하는 힘’이 여기에도 있어. '
          '마찰은 이미 가던 이야기를 잦아들게 할 수 있어.',
    ),
    ScienceDualPage(
      title: '4. 걷게도 하고',
      points:
          '발을 뒤로 밀면\n'
          '바닥이 앞으로 붙잡아\n'
          '그래서 몸이 나가\n'
          '마찰이 없으면 미끄러짐',
      story:
          '걸을 때 발은 바닥을 뒤로 밀어. '
          '바닥이 발을 앞으로 붙잡아 주니까 몸이 나가지. '
          '얼음 위에서 헛디디는 건, 그 붙잡음이 약해서야. '
          '마찰이 있어야 걸을 수 있어.',
    ),
    ScienceDualPage(
      title: '5. 나쁘기만 한 게 아니야',
      points:
          '멈추게도 하고\n'
          '걷게도 하고\n'
          '글씨도 쓰게 함\n'
          '없애야 할 적만은 아님',
      story:
          '마찰을 ‘방해’로만 부르면 장면이 반쪽이야. '
          '연필이 종이에 글씨를 남기는 것도 마찰이고, '
          '신발 밑창이 너를 서 있게 하는 것도 마찰이야. '
          '필요할 때도, 줄이고 싶을 때도 있어.',
    ),
    ScienceDualPage(
      title: '6. 거친 바닥, 매끈한 바닥',
      points:
          '거칠면 더 세게 붙잡음\n'
          '매끈하면 덜 붙잡음\n'
          '같은 상자여도\n'
          '바닥이 이야기를 바꿈',
      story:
          '같은 상자를 카펫 위에서 밀 때와 윤이 나는 복도에서 밀 때는 달라. '
          '바닥이 거칠수록 미끄러움을 더 세게 막아. '
          '같은 바닥이어도 상자가 무거울수록 마찰이 크다. 눌러 붙는 손이 세져서다. '
          '숫자는 정수 느낌으로만. 지금은 거칠기와 무게가 세기를 가른다고 기억해.',
    ),
    ScienceDualPage(
      title: '7. 움직이기 시작할 때',
      points:
          '가만히 있을 때도\n'
          '밀려 하면 붙잡아 둠\n'
          '어느 순간 미끄러지기 시작\n'
          '시작을 막는 손',
      story:
          '상자를 약하게 밀면 꿈쩍도 안 할 때가 있어. '
          '마찰이 출발을 붙잡고 있는 거야. '
          '더 세게 밀면 그때야 미끄러지기 시작해. '
          '마찰은 이미 가는 것만 막는 게 아니라, 가려는 것도 붙잡아.',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 미끄러움의 반대 방향\n'
          '② 멈추게도 하고 걷게도 함\n'
          '③ 거칠수록, 무거울수록 세다\n'
          '④ 출발을 막기도 함',
      story: '나쁘기만 한 손이 아니다. 가로수 실험의 마찰 칸에서 다시 만난다.',
    ),
  ];

  static const List<ScienceDualPage> arrows = [
    ScienceDualPage(
      title: '1. 화살표 하나',
      points:
          '힘은 눈에 잘 안 보임\n'
          '그래서 화살표로 그림\n'
          '시작점은 힘이 닿는 곳\n'
          '끝은 가는 쪽',
      story:
          '밀고 당기는 손은 보여도, 중력은 잘 안 보여. '
          '그래서 그림에 화살표를 그려. '
          '시작은 힘이 닿는 자리, 끝은 그 힘이 가리키는 쪽이야.',
      illustAsset: 'assets/science/practice/arrow_one.webp',
    ),
    ScienceDualPage(
      title: '2. 길이가 크기',
      points:
          '긴 화살표 = 센 힘\n'
          '짧은 화살표 = 약한 힘\n'
          '길이를 정확히 그려야\n'
          '크기를 비교할 수 있음',
      story:
          '같은 아래여도, 긴 화살표는 더 세게 당긴다는 뜻이야. '
          '3 과 6 처럼 정수로만 생각하면 돼. '
          '길이가 정확하게 표현되면 크기를 정확히 비교할 수 있다.',
      illustAsset: 'assets/science/practice/arrow_length.webp',
    ),
    ScienceDualPage(
      title: '3. 끝이 방향',
      points:
          '화살표 끝이 가리키는 쪽\n'
          '그게 힘의 방향\n'
          '길이만 같고\n'
          '방향이 다르면 다른 힘',
      story:
          '오른쪽으로 민 것과 왼쪽으로 민 것은, 길이가 같아도 다른 이야기야. '
          '끝만 보면 방향을 읽을 수 있어. '
          '‘힘의 느낌’에서 말한 ‘어느 쪽’이 여기 화살표 끝이야.',
      illustAsset: 'assets/science/practice/arrow_dir.webp',
    ),
    ScienceDualPage(
      title: '4. 중력과 반대로 미는 힘',
      points:
          '물체에 작용하는 중력\n'
          '화살표 → 아래(지구 중심)\n'
          '지면이 밀어 주는 힘\n'
          '그 반대 방향',
      story:
          '우리는 중력이 어디에나 있다고 하지만 움직이지 않아. '
          '그 이유는 반대 방향으로 지면이 우리를 밀고 있기 때문이야. '
          '중력이 있어도 우리는 움직이지 않아. '
          '대신 바닥이 없으면 중력만 남아서 떨어지게 돼.',
      illustAsset: 'assets/science/practice/arrow_gravity_ground.webp',
    ),
    ScienceDualPage(
      title: '5. 여러 화살표',
      points:
          '한 물체에 여러 힘\n'
          '동시에 잡아당기면\n'
          '시작과 끝을 이어서\n'
          '남는 화살표를 읽는다',
      story:
          '한 물체를 서로 동시에 잡아당기면 어떻게 될까? '
          '어디로 가는지 알고 싶다면 모든 화살표의 시작과 끝점을 연결하면 알 수 있어.',
      illustAsset: 'assets/science/practice/arrow_many.webp',
    ),
    ScienceDualPage(
      title: '요약',
      points:
          '① 길이 = 세기\n'
          '② 끝 = 방향\n'
          '③ 시작 = 힘이 닿는 자리\n'
          '④ 시작과 끝을 이으면 남는 힘을 안다',
      story:
          '힘의 단위는 N이다. '
          '운동 법칙과 만유인력 법칙을 정리한 뉴턴의 업적을 기리며 N을 힘의 단위로 쓰기로 했어.',
      glossary:
          'N (뉴턴): 힘의 단위.\n'
          '운동 법칙과 만유인력 법칙을 정리한 아이작 뉴턴의 이름을 붙였다.',
      illustAsset: 'assets/science/practice/force_12_4.webp',
    ),
  ];
}
