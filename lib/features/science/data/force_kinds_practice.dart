import 'package:morpheusmath/features/science/data/force_kinds_cycle1.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 힘의 종류 연습 — OX · 짧은 객관식. 정수는 보기 숫자에만.
class ForceKindsPractice {
  ForceKindsPractice._();

  static List<SciencePredictItem> forLevelId(String levelId) {
    return forTopic(ForceKindsCycle1.topicIdOf(levelId));
  }

  static List<SciencePredictItem> forTopic(String topicId) {
    return switch (topicId) {
      'P-ME-C1-01' => feel,
      'P-ME-C1-02' => gravity,
      'P-ME-C1-03' => elastic,
      'P-ME-C1-04' => friction,
      'P-ME-C1-05' => arrows,
      _ => const [],
    };
  }

  static const List<SciencePredictItem> feel = [
    SciencePredictItem(
      id: 'P-ME-C1-01-P-1',
      question: '은설이 복도에서 나무 상자를 밀고 있다. 이 장면에서 힘에 가장 가까운 말은?',
      choices: [
        '밀거나 당기는 것',
        '물건이 얼마나 있는지',
        '시계가 몇 시를 가리키는지',
        '온도가 몇 도인지',
      ],
      correctIndex: 0,
      why: '상자를 미는 장면이 힘이다. '
          '힘은 밀거나 당기는 이야기다. '
          '얼마나 있는지는 질량이고, 시각은 힘과 다른 말이다.',
      sceneAsset: 'assets/science/concept/eun_push.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-2',
      question: '멈춰 있던 상자를 앞으로 밀었더니 움직이기 시작했다. 힘이 한 일은?',
      choices: [
        '색깔을 바꾼 일',
        '움직임을 바꾼 일',
        '질량을 없앤 일',
        '시각을 바꾼 일',
      ],
      correctIndex: 1,
      why: '출발은 멈춰 있던 움직임을 깨는 일이다. '
          '힘이 하는 일의 핵심은 움직임을 바꾸는 것이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-3',
      question: '굴러오던 공을 손으로 받아 멈췄다. 이것도 힘일까?',
      choices: [
        '아니. 힘은 빨라지게만 한다',
        '아니. 손은 힘이 아니다',
        '맞아. 멈추게 하는 것도 힘이다',
        '질량만 바뀐다',
      ],
      correctIndex: 2,
      why: '힘이라고 해서 늘 더 빨라지는 것은 아니다. '
          '느려지거나 멈추게 하는 것도 움직임을 바꾸는 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-4',
      question: '은설이 상자를 밀 때, 손바닥이 아픈 이유는?',
      choices: [
        '상자가 손을 밀기 때문이다',
        '힘의 방향이 없다',
        '질량이 0 이라서다',
        '중력만 있다',
      ],
      correctIndex: 0,
      why: '밀면 상대도 민다. 상자가 손을 밀어서 손바닥이 아프다. '
          '한 쪽만 있는 손은 없다.',
      sceneAsset: 'assets/science/concept/eun_push.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-5',
      question: '줄을 당겨 상자를 가까이 끌어온다. 이 힘은?',
      choices: ['당기기', '밀기만 해당', '온도', '그림자'],
      correctIndex: 0,
      why: '힘에는 밀기와 당기기가 있다. 줄은 당기는 힘이다.',
      sceneAsset: 'assets/science/concept/eun_pull.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-6',
      question: '구슬을 옆에서 툭 쳐서 길이 꺾였다. 힘이 바꾼 것은?',
      choices: ['방향', '질량', '색깔', '시각'],
      correctIndex: 0,
      why: '움직임이 바뀌는 일에는 출발·정지·꺾임이 있다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-7',
      question: '얼음 위에서 살짝 밀고 손을 뗐다. 한동안 미끄러지는 까닭에 가까운 말은?',
      choices: [
        '이미 가진 움직임이 남는다',
        '손이 계속 붙어 있다',
        '움직임이 혼자 바뀌어서다',
        '질량이 늘어났다',
      ],
      correctIndex: 0,
      why: '이야기를 더 바꾸는 손이 없으면, 이미 가던 이야기가 한동안 남는다.',
      sceneAsset: 'assets/science/concept/eun_coast.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-8',
      question: '세게 밀면 약하게 밀 때보다?',
      choices: ['이야기가 더 크게 바뀐다', '방향만 바뀐다', '질량이 줄어든다', '힘이 사라진다'],
      correctIndex: 0,
      why: '세기(크기)가 있으면 같은 방향에서도 바뀌는 정도가 다르다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-9',
      question: '흑설이 점토를 손바닥으로 눌렀더니 납작해졌다. 힘이 바꾼 것은?',
      choices: ['색깔', '모양', '질량의 이름', '시각'],
      correctIndex: 1,
      why: '점토가 납작해진 장면이다. '
          '힘은 움직임뿐 아니라 모양도 바꾼다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-10',
      question: '은설이 교실 문을 밀고, 바로 이어서 서랍을 당긴다. 두 장면에 가까운 말은?',
      choices: [
        '온도가 바뀐다',
        '질량이 사라진다',
        '밀기와 당기기',
        '힘은 한 방향뿐이다',
      ],
      correctIndex: 2,
      why: '문은 밀고 서랍은 당긴다. '
          '같은 힘이라는 말이어도 방향이 다르면 이야기가 달라진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-11',
      question: '멈춰 있던 축구공을 발로 찼더니 앞으로 빨라졌다. 힘이 한 일은?',
      choices: [
        '질량을 없앤 일',
        '색깔을 바꾼 일',
        '시각을 바꾼 일',
        '움직임을 빠르게 바꾼 일',
      ],
      correctIndex: 3,
      why: '가만히 있던 공이 빨라진 장면이다. '
          '출발과 빨라짐도 움직임을 바꾸는 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-12',
      question: '흑설이 상자만 바라보고 손은 대지 않았다. 상자가 그대로다. 가까운 말은?',
      choices: [
        '손이 닿지 않아 힘이 작용하지 않는다',
        '보기만 해도 힘이다',
        '생각은 중력이다',
        '시선이 탄성력이다',
      ],
      correctIndex: 0,
      why: '바라보기만 한 장면이다. '
          '힘은 밀거나 당길 때의 이야기다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-13',
      question: '은설이 벽을 밀었더니 손바닥이 아프다. 손바닥이 아픈 이유는?',
      choices: [
        '벽은 힘이 없다',
        '벽도 손을 밀기 때문이다',
        '질량이 바뀌었다',
        '방향이 사라졌다',
      ],
      correctIndex: 1,
      why: '벽을 밀면 벽도 손을 민다. 그 손이 손바닥을 눌러 아프다. '
          '한 쪽만 있는 손은 없다.',
      sceneAsset: 'assets/science/concept/eun_push.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-14',
      question: '복도에서 공을 굴린 뒤 손을 뗐다. 공이 한동안 가는 장면에 가까운 말은?',
      choices: [
        '손이 계속 공을 밀고 있다',
        '움직임이 혼자 바뀌어서다',
        '이미 가진 움직임이 한동안 남는다',
        '질량이 늘어났다',
      ],
      correctIndex: 2,
      why: '손을 뗀 뒤에도 공이 한동안 간다. '
          '이야기를 더 바꾸는 손이 없으면, 이미 가던 이야기가 남는다.',
      sceneAsset: 'assets/science/concept/eun_coast.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-15',
      question: '같은 교실 문을 약하게 밀 때와 세게 밀 때, 다른 것은?',
      choices: [
        '문의 질량',
        '문의 색깔',
        '문의 이름',
        '힘의 세기',
      ],
      correctIndex: 3,
      why: '같은 문, 같은 방향이어도 세게 밀면 더 크게 열린다. '
          '세기가 바뀌는 정도를 가른다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-16',
      question: '운동장에서 은설이 줄다리기 줄을 잡아당긴다. 이 장면의 힘은?',
      choices: ['당기기', '온도', '그림자', '시각'],
      correctIndex: 0,
      why: '줄을 잡아당기는 장면이다. '
          '힘에는 밀기와 당기기가 있다.',
      sceneAsset: 'assets/science/concept/eun_pull.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-17',
      question: '스펀지를 손가락으로 눌러 움푹 들어가게 했다. 힘이 한 일에 가까운 말은?',
      choices: [
        '질량을 없앤 일',
        '모양을 바꾼 일',
        '시각을 바꾼 일',
        '전하를 만든 일',
      ],
      correctIndex: 1,
      why: '스펀지가 움푹 들어간 장면이다. '
          '움직임이 아니어도 모양이 바뀌면 힘이 일한 것이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-18',
      question: '굴러오던 공을 받지 않고 그냥 두면, 그 순간 은설의 손은?',
      choices: [
        '공을 세게 밀고 있다',
        '공을 당기고 있다',
        '공에 닿지 않아 힘이 없다',
        '질량을 바꾸고 있다',
      ],
      correctIndex: 2,
      why: '받지 않은 장면이다. '
          '손이 공에 닿지 않으면, 은설의 밀고 당기는 힘은 그 순간에 없다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-19',
      question: '은설이 수레를 앞으로 밀 때, 수레가 은설을 뒤로 미는 짝이 있다. 한 쪽만 있는 힘은?',
      choices: [
        '앞쪽에 있다',
        '위쪽에 있다',
        '질량 쪽에 있다',
        '없다. 손은 언제나 짝이다',
      ],
      correctIndex: 3,
      why: '수레를 밀면 수레도 손을 민다. '
          '혼자는 없다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-20',
      question: '가방 끈을 당겨 어깨 쪽으로 끌어온다. 이 장면에 가까운 말은?',
      choices: ['당기는 힘이다', '온도이다', '그림자이다', '시각이다'],
      correctIndex: 0,
      why: '끈을 잡아 끌어오는 장면이다. '
          '당기기도 힘이다.',
      sceneAsset: 'assets/science/concept/eun_pull.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-21',
      question: '멈춰 있던 수레를 살짝 밀었더니 바퀴가 돌기 시작했다. 출발은?',
      choices: [
        '마법이다',
        '멈춰 있던 움직임을 깨는 힘이다',
        '질량이 사라진 것이다',
        '온도가 한 일이다',
      ],
      correctIndex: 1,
      why: '가만히 있던 수레가 움직이기 시작한 장면이다. '
          '출발도 힘의 일이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-22',
      question: '흑설이 굴러가던 베개를 손으로 막아 느려지게 했다. 이것도 힘일까?',
      choices: [
        '아니. 힘은 출발만 한다',
        '아니. 베개는 힘이 아니다',
        '맞아. 느려지게 하는 것도 힘이다',
        '질량만 바뀐다',
      ],
      correctIndex: 2,
      why: '베개를 막아 느려진 장면이다. '
          '힘이라고 해서 늘 빨라지는 것은 아니다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-23',
      question: '앞으로 가던 수레를 손잡이에서 옆으로 밀었더니 길이 꺾였다. 힘이 바꾼 것은?',
      choices: ['질량', '색깔', '시각', '가는 방향'],
      correctIndex: 3,
      why: '수레의 길이 꺾인 장면이다. '
          '방향이 바뀌는 것도 움직임이 바뀐 것이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-01-P-24',
      question: '과학에서 힘이 일한 장면으로 알맞은 것은?',
      choices: [
        '운동이 바뀌거나 모양이 바뀐 장면',
        '시계가 가리키는 숫자가 바뀐 장면',
        '이름만 바뀐 장면',
        '색깔만 바뀐 장면',
      ],
      correctIndex: 0,
      why: '상자 출발은 운동이고, 점토를 누르는 것은 모양이다. '
          '둘 중 하나만 바뀌어도 힘이 일한 것이다.',
    ),
  ];

  static const List<SciencePredictItem> gravity = [
    SciencePredictItem(
      id: 'P-ME-C1-02-P-1',
      question: '손을 놓으면 지우개가 아래로 떨어지는 까닭은?',
      choices: [
        '지구가 아래로 당기니까',
        '공기가 위로 미니까',
        '지우개가 가벼워서 떠오르다가 지쳐서',
        '질량이 없어서',
      ],
      correctIndex: 0,
      why: '지구가 지우개를 자기 쪽으로 당긴다. 그 힘이 중력이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-2',
      question: '‘얼마나 있는지’에 더 가까운 말은?',
      choices: [
        '무게',
        '질량',
        '속도',
        '온도',
      ],
      correctIndex: 1,
      why: '질량은 물건이 얼마나 있는지의 이야기다. '
          '무게는 지구가 당기는 힘이고, 속도는 지금 얼마나 빠른가다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-3',
      question: '같은 돌을 달에 가져갔다. 어떤 말이 맞니?',
      choices: [
        '질량은 그대로, 무게는 작아진다',
        '돌이 사라져 질량이 0 이 된다',
        '당기는 힘은 그대로이고, 얼마나 있는지만 줄어든다',
        '둘 다 0 이 된다',
      ],
      correctIndex: 0,
      why: '물체의 질량은 그대로다. '
          '달의 질량이 작아서 당기는 힘이 약해 무게만 작아진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-4',
      question: '손을 놓은 지우개가 아래로 가는 장면의 힘은?',
      choices: ['중력', '탄성력', '부력만', '마찰만'],
      correctIndex: 0,
      why: '지구가 아래로 당긴다. 그 손이 중력이다.',
      sceneAsset: 'assets/science/concept/gravity_drop_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-5',
      question: '무게의 단위로 가까운 것은?',
      choices: ['N (힘)', 'kg (얼마나 있는지)', 'm/s', '℃'],
      correctIndex: 0,
      why: '무게는 당기는 힘이므로 N. kg는 질량.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-6',
      question: '같은 물병을 교실과 운동장에서 들었다. 질량은?',
      choices: ['거의 같다', '운동장에서 0', '교실에서만 있다', '무게와 반드시 같다'],
      correctIndex: 0,
      why: '얼마나 있는지는 자리를 옮겨도 그대로다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-7',
      question: '저울이 눌러 주는 숫자에 더 가까운 말은?',
      choices: ['무게(당김)', '속력', '전하', '온도'],
      correctIndex: 0,
      why: '저울은 지구가 얼마나 세게 당기는지를 읽는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-8',
      question: '질량과 무게를 한 말로 섞으면 안 되는 까닭은?',
      choices: [
        '질량은 양, 무게는 힘이라서',
        '둘 다 속도라서',
        '둘 다 색깔이라서',
        '단위가 없어서',
      ],
      correctIndex: 0,
      why: '질량 kg, 무게 N. 달은 무게만 작아진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-9',
      question: '질량 3 kg인 상자의 무게는? (g=10)',
      choices: ['30 N', '3 N', '13 N', '10 N'],
      correctIndex: 0,
      why: 'W = mg = 3 × 10 = 30 N. 무게는 힘이라 N.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-10',
      question: '저울이 4 kg이라고 읽힌 가방의 무게는? (g=10)',
      choices: ['40 N', '4 N', '14 N', '0 N'],
      correctIndex: 0,
      why: '저울 숫자는 질량에 가깝다. 무게는 4 × 10 = 40 N.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-11',
      question: '은설이 제자리에서 점프했다가 다시 땅으로 내려온다. 까닭은?',
      choices: [
        '공기가 발로 차서',
        '지구가 아래로 당기니까',
        '질량이 사라져서',
        '온도가 내려가서',
      ],
      correctIndex: 1,
      why: '점프해도 다시 내려오는 장면이다. '
          '지구가 아래로 당긴다. 그 손이 중력이다.',
      sceneAsset: 'assets/science/concept/gravity_drop_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-12',
      question: '수도를 틀면 물이 아래로 흐른다. 이 장면에 가까운 힘은?',
      choices: ['탄성력', '마찰력', '중력', '전하'],
      correctIndex: 2,
      why: '물이 아래로 흐르는 장면이다. '
          '지구가 물을 자기 쪽으로 당긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-13',
      question: '질량의 단위로 가까운 것은?',
      choices: ['N (힘)', 'm/s', '℃', 'kg (얼마나 있는지)'],
      correctIndex: 3,
      why: '얼마나 있는지의 단위가 kg 이다. '
          'N 은 당기는 힘, 무게의 단위다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-14',
      question: '질량 5 kg인 가방의 무게는? (g=10)',
      choices: ['50 N', '5 N', '15 N', '10 N'],
      correctIndex: 0,
      why: '가방이 5 kg 있는 장면이다. '
          'W = mg = 5 × 10 = 50 N. 무게는 힘이라 N.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-15',
      question: '같은 책을 달에 가져가 앉은뱅이저울에 올렸다. 가까운 말은?',
      choices: [
        '책이 사라져 질량이 0 이 된다',
        '누르는 힘(무게)이 작아져 숫자가 작아진다',
        '질량이 커진다',
        '중력이 반대가 된다',
      ],
      correctIndex: 1,
      why: '달이 더 약하게 당기는 장면이다. '
          '앉은뱅이저울은 눌리는 힘을 읽으니, 숫자는 작아져도 책이 얼마나 있는지는 그대로다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-16',
      question: '윗접시저울로 돌과 추를 비교한다. 이 저울이 더 가까이 읽는 것은?',
      choices: ['속력', '온도', '질량', '색깔'],
      correctIndex: 2,
      why: '양쪽을 비교하는 장면이다. '
          '윗접시저울은 ‘얼마나 있는지’를 본다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-17',
      question: '무게 화살표의 방향으로 알맞은 것은?',
      choices: ['옆', '위', '앞', '아래'],
      correctIndex: 3,
      why: '지구가 당기는 장면이다. '
          '무게는 힘이니까 방향이 있다. 늘 아래.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-18',
      question: '질량 2 kg인 물의 무게는? (g=10)',
      choices: ['20 N', '2 N', '12 N', '10 N'],
      correctIndex: 0,
      why: '물이 2 kg 있는 장면이다. '
          'W = mg = 2 × 10 = 20 N.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-19',
      question: '흑설이 물병을 들고 ‘무거워’라고 했다. 손에 느껴지는 쪽에 가까운 말은?',
      choices: [
        '병의 색깔',
        '병의 무게',
        '시각',
        '전하',
      ],
      correctIndex: 1,
      why: '손에 당김이 느껴지는 장면이다. '
          '‘무거워’는 대개 당기는 힘, 무게를 말한 것이다. 병 안에 물이 얼마나 있는지는 질량이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-20',
      question: '같은 지우개를 달에 가져갔다. 지우개가 얼마나 있는지는?',
      choices: [
        '0 이 된다',
        '두 배가 된다',
        '그대로다',
        '무게와 같은 숫자가 된다',
      ],
      correctIndex: 2,
      why: '지우개를 달로 옮긴 장면이다. '
          '얼마나 있는지는 그대로고, 달이 당기는 힘이 약해 무게만 작아진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-21',
      question: '책상 위 책이 가만히 있어도 중력은?',
      choices: [
        '꺼져 있다',
        '옆으로 있다',
        '질량이 0 이라서 없다',
        '아래로 당기고 있다',
      ],
      correctIndex: 3,
      why: '책이 책상에 놓인 장면이다. '
          '가만히 있어도 지구는 아래로 당긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-22',
      question: '질량 6 kg인 상자의 무게는? (g=10)',
      choices: ['60 N', '6 N', '16 N', '10 N'],
      correctIndex: 0,
      why: '상자가 6 kg 있는 장면이다. '
          'W = mg = 6 × 10 = 60 N.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-23',
      question: '무게가 80 N인 짐의 질량은? (g=10)',
      choices: ['80 kg', '8 kg', '10 kg', '800 kg'],
      correctIndex: 1,
      why: '저울이 80 N 을 읽은 장면이다. '
          'W = mg 이므로 m = 80 ÷ 10 = 8 kg.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-24',
      question: '손을 놓으면 깃털도 지우개도 아래로 간다. 공통인 힘은?',
      choices: ['탄성력', '마찰력', '중력', '부력'],
      correctIndex: 2,
      why: '놓는 순간 둘 다 아래인 장면이다. '
          '지구가 자기 쪽으로 당긴다.',
      sceneAsset: 'assets/science/concept/gravity_drop_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-25',
      question: '그림에서 지구와 달의 돌이 같은 점은?',
      choices: [
        '질량 2 kg은 그대로다',
        '무게 화살표 길이가 같다',
        '무게가 둘 다 20 N이다',
        '달이 더 세게 당긴다',
      ],
      correctIndex: 0,
      why: '얼마나 있는지는 자리를 옮겨도 같다. 당김만 약해진다.',
      imageAsset: 'assets/science/practice/gravity_mass_weight.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-26',
      question: '그림에서 달 쪽 화살표가 짧은 까닭은?',
      choices: [
        '질량이 줄어서',
        '달이 당기는 힘이 약해 무게가 작아져서',
        '돌이 사라져서',
        'g=10이 달에서 더 커서',
      ],
      correctIndex: 1,
      why: '무게는 당기는 힘이다. 질량 2 kg은 그대로, W=mg의 g가 작아진 셈이다.',
      imageAsset: 'assets/science/practice/gravity_mass_weight.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-27',
      question: '옆에 있는 친구와 서로 당기는 힘이 안 느껴지는 까닭은?',
      choices: [
        '질량이 없어서',
        '힘이 너무 작아서. 지구·달 정도여야 느껴진다',
        '중력은 달에만 있어서',
        '무게의 단위가 kg라서',
      ],
      correctIndex: 1,
      why: '질량이 있으면 서로 당긴다. '
          '그 힘이 너무 작아서 지구나 달 정도 돼야 느껴진다.',
      sceneAsset: 'assets/science/concept/gravity_friends_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-28',
      question: '주변에 아무 행성도 없는 우주에서 가까운 말은?',
      choices: [
        '중력이 거의 없어 무게가 거의 0에 가깝다',
        '질량이 0이 된다',
        '무게가 지구와 같다',
        '아래가 생겨 떨어진다',
      ],
      correctIndex: 0,
      why: '주변 천체의 중력이 거의 없어 중력에 의한 힘을 거의 받지 않는다. '
          '질량은 그대로이고 무게는 거의 0에 가깝다.',
      sceneAsset: 'assets/science/concept/gravity_space_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-29',
      question: '질량 3 kg인 돌을 달에 가져갔다. 달에서 무게는? (달의 g는 약 10/6)',
      choices: ['30 N', '3 N', '5 N', '10 N'],
      correctIndex: 2,
      why: '질량 3 kg은 그대로다. '
          '달에서는 3 × 10/6 = 5 N. 지구 30 N보다 훨씬 가볍게 느껴진다.',
      sceneAsset: 'assets/science/concept/gravity_moon_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-30',
      question: '힘을 주면 생기는 것은?',
      choices: ['가속도', '질량이 사라짐', '온도만', '색깔'],
      correctIndex: 0,
      why: '힘을 주면 시간당 빨라지는 정도, 가속도가 생긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-31',
      question: '중력이 만드는 가속도를 부르는 말은?',
      choices: ['중력가속도', '질량', '탄성력', '마찰'],
      correctIndex: 0,
      why: '중력도 힘이라서 가속도를 만든다. 그 가속도가 중력가속도다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-32',
      question: '속도와 가속도를 가르면?',
      choices: [
        '속도는 시간당 거리, 가속도는 시간당 빨라짐',
        '둘 다 질량이다',
        '둘 다 kg이다',
        '가속도만 색깔이다',
      ],
      correctIndex: 0,
      why: '속도는 시간당 얼마나 가나. 가속도는 시간당 얼마나 빨라지나. '
          '손을 놓은 지우개는 속도가 점점 커진다.',
      sceneAsset: 'assets/science/concept/gravity_accel_sd.jpg',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-33',
      question: '지구보다 질량이 훨씬 큰 행성에 가면?',
      choices: [
        '질량이 0이 된다',
        '당김이 세져 서 있는 것도 힘들 수 있다',
        '무게가 0이다',
        '중력이 사라진다',
      ],
      correctIndex: 1,
      why: '행성의 질량이 크면 당기는 힘이 세다. 물체의 질량은 그대로다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-02-P-34',
      question: '우주에서 무게는?',
      choices: ['0', '지구와 같은 N', '질량과 같은 kg', '무한대'],
      correctIndex: 0,
      why: '중력에 의한 힘이 거의 없으므로 무게는 거의 0에 가깝다. 질량은 그대로다.',
      sceneAsset: 'assets/science/concept/gravity_space_sd.jpg',
    ),
  ];

  static const List<SciencePredictItem> elastic = [
    SciencePredictItem(
      id: 'P-ME-C1-03-P-1',
      question: '고무줄을 오른쪽으로 늘이면, 탄성력은 어느 쪽으로 잡아당길까?',
      choices: [
        '더 오른쪽',
        '늘인 반대쪽, 줄어드는 쪽',
        '위쪽만',
        '아래쪽만',
      ],
      correctIndex: 1,
      why: '탄성력은 바꾼 모양을 취소하는 쪽이다. '
          '늘였으면 줄어드는 쪽으로 잡아당긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-2',
      question: '용수철을 아래로 눌렀다. 손이 느끼는 탄성력은?',
      choices: [
        '아래로 더 누른다',
        '옆으로 밀어 낸다',
        '위로 밀어 올린다',
        '질량 쪽으로 간다',
      ],
      correctIndex: 2,
      why: '눌러 찌그러뜨리면 펴지려 한다. 방향은 누른 반대, 위다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-3',
      question: '같은 고무줄을 조금 늘일 때와 많이 늘일 때, 세기는?',
      choices: [
        '많이 늘일수록 더 세게 되돌아가려 한다',
        '늘인 길이와 상관없다',
        '조금 늘일 때가 더 세다',
        '질량이 0 이 된다',
      ],
      correctIndex: 0,
      why: '모양을 더 많이 바꿀수록, 되돌아가려는 손도 더 세다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-4',
      question: '은설이 고무줄을 양옆으로 늘인다. 탄성력의 방향은?',
      choices: ['줄어드는 쪽(가운데)', '더 바깥', '아래만', '질량 쪽'],
      correctIndex: 0,
      why: '변형을 취소하는 쪽이다.',
      sceneAsset: 'assets/science/concept/eun_elastic.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-5',
      question: '고무줄이 끊어졌다. 탄성은?',
      choices: ['되돌릴 모양이 없어 끝난다', '더 세진다', '중력으로 바뀐다', '질량이 0 이 된다'],
      correctIndex: 0,
      why: '끊기면 되돌아갈 모양이 사라진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-6',
      question: '용수철과 머리끈의 공통점은?',
      choices: ['모양을 바꿨다 되돌리려 한다', '둘 다 중력이다', '둘 다 부력이다', '방향이 없다'],
      correctIndex: 0,
      why: '둘 다 탄성의 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-7',
      question: '스펀지를 아래로 누르면 손이 느끼는 탄성력은?',
      choices: ['위로 밀어 올린다', '더 아래로', '옆으로만', '0 이다'],
      correctIndex: 0,
      why: '누른 반대, 위다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-8',
      question: '잡고 있던 늘인 줄을 놓으면?',
      choices: ['줄어들며 움직임을 만든다', '질량이 변한다', '움직임이 혼자 바뀐다', '방향이 없어진다'],
      correctIndex: 0,
      why: '탄성력도 움직임을 바꾸는 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-9',
      question: '같은 용수철을 1만큼 늘일 때보다 2만큼 늘이면, 되돌아가려는 세기는?',
      choices: ['그대로다', '약 2배가 된다', '0 이 된다', '질량이 된다'],
      correctIndex: 1,
      why: '두 배로 늘인 장면이다. '
          '늘어난 길이가 2배가 되면 되돌아가려는 손도 2배가 된다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-10',
      question: '고무줄을 왼쪽으로 늘였다. 탄성력은 어느 쪽인가?',
      choices: ['더 왼쪽', '아래', '늘인 반대, 줄어드는 쪽', '질량 쪽'],
      correctIndex: 2,
      why: '왼쪽으로 늘인 장면이다. '
          '탄성력은 바꾼 모양을 취소하는 쪽, 줄어드는 쪽이다.',
      sceneAsset: 'assets/science/concept/eun_elastic.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-11',
      question: '점토를 눌러 납작하게 만들었더니 손을 떼도 그대로다. 탄성은?',
      choices: [
        '더 세다',
        '중력으로 바뀐다',
        '질량이 0 이다',
        '되찾을 모양이 아니어서 이 장면의 탄성은 아니다',
      ],
      correctIndex: 3,
      why: '손을 떼도 납작한 장면이다. '
          '탄성은 모양을 바꿨다가 되찾을 수 있을 때의 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-12',
      question: '문이 닫힐 때 문 뒤 스프링이 문을 잡아당긴다. 이 힘은?',
      choices: ['탄성력', '중력', '부력', '전하'],
      correctIndex: 0,
      why: '눌렸던 스프링이 문을 닫는 장면이다. '
          '모양을 되돌리려는 손이 탄성력이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-13',
      question: '같은 고무줄을 조금 늘일 때 세기가 1이었다. 세 배 늘이면?',
      choices: ['그대로 1', '약 3', '0', '질량'],
      correctIndex: 1,
      why: '세 배로 늘인 장면이다. '
          '모양을 더 많이 바꿀수록 되돌아가려는 손도 그만큼 세다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-14',
      question: '용수철을 위에서 아래로 눌렀다. 탄성력의 방향은?',
      choices: ['더 아래', '옆', '위, 눌러 찌그러뜨린 반대', '질량 방향'],
      correctIndex: 2,
      why: '위에서 누른 장면이다. '
          '찌그러뜨린 쪽과 반대, 위로 밀어 올린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-15',
      question: '늘인 고무줄을 놓지 않고 잡고 있다. 손이 느끼는 것은?',
      choices: [
        '아무 일도 없다',
        '움직임이 혼자 바뀐다',
        '질량이 변한다',
        '줄어들려는 당김이 계속된다',
      ],
      correctIndex: 3,
      why: '늘인 채로 잡고 있는 장면이다. '
          '손은 계속 반대로 당겨진다.',
      sceneAsset: 'assets/science/concept/eun_elastic.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-16',
      question: '흑설이 트램펄린을 발로 누르면 다시 밀어 올린다. 가까운 힘은?',
      choices: ['탄성력', '색깔', '시각', '전하'],
      correctIndex: 0,
      why: '발로 눌러 움푹 들어간 뒤 밀어 올리는 장면이다. '
          '모양을 되돌리려는 손이 탄성력이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-17',
      question: '머리끈을 늘였다가 손을 놓으면?',
      choices: [
        '질량이 변한다',
        '원래 길이에 가깝게 줄어든다',
        '움직임이 혼자 바뀐다',
        '방향이 없어진다',
      ],
      correctIndex: 1,
      why: '늘였던 머리끈을 놓은 장면이다. '
          '원래 모양을 찾으려 줄어든다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-18',
      question: '용수철을 살짝 누를 때와 깊게 누를 때, 손이 느끼는 세기는?',
      choices: [
        '깊게 누를수록 약하다',
        '누른 깊이와 상관없다',
        '깊게 누를수록 더 세게 밀어 올린다',
        '항상 0 이다',
      ],
      correctIndex: 2,
      why: '깊게 누른 장면일수록 손이 더 세게 밀린다. '
          '모양을 더 많이 바꿀수록 되돌리는 손도 세다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-19',
      question: '용수철이 너무 늘어 영영 늘어난 채로 남았다. 탄성은?',
      choices: [
        '더 세졌다',
        '중력으로 바뀌었다',
        '질량이 0 이다',
        '되돌아갈 모양이 무너져 탄성이 끝난 쪽에 가깝다',
      ],
      correctIndex: 3,
      why: '영영 늘어진 장면이다. '
          '되돌아갈 모양이 사라지면 탄성이 끝난다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-20',
      question: '활시위를 뒤로 당기면 화살이 나가는 쪽은?',
      choices: [
        '시위가 줄어들며 앞쪽으로 미는 탄성',
        '질량이 사라진 힘',
        '온도',
        '그림자',
      ],
      correctIndex: 0,
      why: '시위를 놓아 줄어드는 장면이다. '
          '되돌리는 손이 화살을 앞으로 민다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-21',
      question: '같은 줄이 2 cm 늘 때 당김이 4였다. 4 cm 늘면 당김에 가까운 수는?',
      choices: ['2', '8', '4', '0'],
      correctIndex: 1,
      why: '늘인 길이가 2배가 된 장면이다. '
          '되돌아가려는 손도 2배, 4의 두 배는 8.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-22',
      question: '스펀지는 눌렀다 놓으면 부풀어 오르고, 점토는 납작한 채로 남는다. 탄성이 있는 쪽은?',
      choices: ['점토', '둘 다 중력', '스펀지', '둘 다 없다'],
      correctIndex: 2,
      why: '스펀지만 모양을 되찾는 장면이다. '
          '점토처럼 눌러도 그대로인 것은 이 별의 탄성이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-23',
      question: '침대 매트리스를 앉아서 움푹 들어가게 했다. 매트리스가 하는 일은?',
      choices: [
        '더 아래로 끌어당긴다',
        '질량을 없앤다',
        '중력을 끈다',
        '눌러진 반대, 위로 밀어 올린다',
      ],
      correctIndex: 3,
      why: '앉아 움푹 들어간 장면이다. '
          '매트리스는 찌그러진 반대, 위로 밀어 올린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-03-P-24',
      question: '은설이 용수철을 위로 잡아 늘였다. 탄성력은?',
      choices: ['아래로, 줄어드는 쪽', '더 위', '옆', '질량 쪽'],
      correctIndex: 0,
      why: '위로 잡아 늘인 장면이다. '
          '변형을 취소하는 쪽은 아래, 줄어드는 쪽이다.',
      sceneAsset: 'assets/science/concept/eun_elastic.png',
    ),
  ];

  static const List<SciencePredictItem> friction = [
    SciencePredictItem(
      id: 'P-ME-C1-04-P-1',
      question: '그림처럼 은설이 낡은 바닥에서 상자를 앞으로 밀고 있다. 바닥 마찰력의 방향은?',
      choices: [
        '앞쪽, 밀어 주는 쪽',
        '뒤쪽, 미끄러움의 반대',
        '위쪽, 하늘로',
        '질량 쪽',
      ],
      correctIndex: 1,
      why: '마찰력은 미끄러지려는 쪽의 반대로 붙잡는다. '
          '앞으로 밀면 바닥은 뒤로 잡아챈다.',
      sceneAsset: 'assets/science/concept/eun_friction.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-2',
      question: '마찰이 전혀 없는 얼음 위에서 걸으려면?',
      choices: [
        '더 잘 걷힌다. 마찰은 방해만 하니까',
        '헛디디기 쉽다. 발이 바닥을 붙잡지 못하니까',
        '중력도 사라진다',
        '질량이 늘어난다',
      ],
      correctIndex: 1,
      why: '걸을 때 바닥이 발을 앞으로 붙잡아 줘야 한다. '
          '마찰이 없으면 미끄러져 걷기 어렵다. 나쁘기만 한 힘이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-3',
      question: '같은 상자를 카펫과 매끈한 복도에서 민다. 어느 쪽이 더 세게 붙잡을까?',
      choices: [
        '카펫',
        '매끈한 복도',
        '둘 다 0',
        '질량이 큰 쪽',
      ],
      correctIndex: 0,
      why: '거친 바닥이 미끄러움을 더 세게 막는다. '
          '매끈한 복도는 붙잡음이 약하다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-4',
      question: '상자를 앞으로 밀 때 바닥이 붙잡는 방향은?',
      choices: ['뒤', '앞', '위', '질량 방향'],
      correctIndex: 0,
      why: '미끄러움의 반대다.',
      sceneAsset: 'assets/science/concept/eun_friction.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-5',
      question: '연필이 종이에 글씨를 남기는 것도?',
      choices: ['마찰의 장면이다', '중력만이다', '부력이다', '전하만이다'],
      correctIndex: 0,
      why: '맞닿아 미끄러움을 붙잡는 손이 글씨를 남긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-6',
      question: '약하게 밀어도 상자가 꿈쩍 안 할 때 마찰은?',
      choices: ['출발을 붙잡고 있다', '이미 0 이다', '위쪽으로만 있다', '질량을 없앤다'],
      correctIndex: 0,
      why: '가려는 것도 붙잡는다. 더 세게 밀면 그때 미끄러진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-7',
      question: '마찰을 방해로만 부르면?',
      choices: ['걷기·글씨 장면이 빠진다', '항상 맞다', '중력이 설명된다', '부력이 설명된다'],
      correctIndex: 0,
      why: '멈추게도 하고 걷게도 한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-8',
      question: '같은 상자를 얼음과 카펫에서 민다. 더 세게 붙잡는 쪽은?',
      choices: ['카펫', '얼음', '둘 다 0', '질량이 큰 쪽'],
      correctIndex: 0,
      why: '거친 면이 더 세게 막는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-9',
      question: '같은 카펫 위에 가벼운 빈 상자와 책 가득 상자를 민다. 더 세게 붙잡는 쪽은?',
      choices: [
        '빈 상자',
        '책 가득 상자',
        '둘 다 0',
        '질량이 없는 쪽',
      ],
      correctIndex: 1,
      why: '같은 바닥인데 책 가득 상자가 더 안 가는 장면이다. '
          '무거울수록 눌러 붙는 손이 세져 마찰이 크다.',
      sceneAsset: 'assets/science/concept/eun_friction.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-10',
      question: '걸을 때 발이 바닥을 뒤로 민다. 바닥 마찰이 발을 붙잡는 방향은?',
      choices: ['뒤', '아래', '앞', '질량 방향'],
      correctIndex: 2,
      why: '발을 뒤로 미는 장면이다. '
          '바닥이 발을 앞으로 붙잡아 주니까 몸이 나간다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-11',
      question: '복도에서 굴린 공이 잔디로 들어가자 금방 느려졌다. 까닭은?',
      choices: [
        '움직임이 혼자 바뀌어서',
        '질량이 0 이라서',
        '탄성이 없어서',
        '잔디가 미끄러움을 더 세게 붙잡아서',
      ],
      correctIndex: 3,
      why: '잔디에서 공이 잦아드는 장면이다. '
          '거친 잔디가 미끄러움을 더 세게 막는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-12',
      question: '운동화 밑창이 거친 까닭에 가까운 말은?',
      choices: [
        '바닥을 더 세게 붙잡아 미끄러지지 않게',
        '질량을 없애려고',
        '중력을 끄려고',
        '색깔을 바꾸려고',
      ],
      correctIndex: 0,
      why: '거친 밑창이 바닥에 붙잡는 장면이다. '
          '거칠수록 미끄러움을 더 세게 막는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-13',
      question: '같은 무게의 상자를 사포 같은 거친 판과 윤이 나는 판에서 민다. 더 세게 붙잡는 쪽은?',
      choices: ['윤이 나는 판', '거친 판', '둘 다 0', '무게와 상관없는 쪽'],
      correctIndex: 1,
      why: '무게는 같고 바닥만 다른 장면이다. '
          '거친 판이 미끄러움을 더 세게 붙잡는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-14',
      question: '은설이 책장을 약하게 밀었더니 꿈쩍도 안 한다. 더 세게 밀자 그때야 움직였다. 마찰은?',
      choices: [
        '이미 0 이었다',
        '위쪽으로 있었다',
        '출발을 막다가 움직이면 작아진다',
        '질량을 없앴다',
      ],
      correctIndex: 2,
      why: '약하게 밀 때는 꿈쩍도 안 한 장면이다. '
          '마찰은 가려는 것도 붙잡는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-15',
      question: '신발 밑창이 서서 미끄러지지 않게 하는 것도 마찰이다. 마찰을 방해로만 부르면?',
      choices: [
        '항상 맞다',
        '중력이 설명된다',
        '부력이 설명된다',
        '서서 걷는 장면이 빠진다',
      ],
      correctIndex: 3,
      why: '서서 미끄러지지 않는 장면이다. '
          '마찰은 멈추게도 하고 걷게도 한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-16',
      question: '마찰의 세기를 가르는 두 가지에 가까운 것은?',
      choices: [
        '바닥의 거칠기와 물건의 무게',
        '색깔과 시각',
        '온도와 전하',
        '이름과 부피',
      ],
      correctIndex: 0,
      why: '거친 바닥, 무거운 상자 장면이 붙잡음을 키운다. '
          '지금은 거칠기와 무게가 세기를 가른다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-17',
      question: '얼음 위에서 같은 상자를 밀면 카펫보다 잘 미끄러진다. 까닭은?',
      choices: [
        '질량이 작아져서',
        '얼음이 더 매끈해 붙잡음이 약해서',
        '움직임이 혼자 바뀌어서',
        '무게가 0 이라서',
      ],
      correctIndex: 1,
      why: '얼음에서 잘 미끄러지는 장면이다. '
          '매끈하면 덜 붙잡는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-18',
      question: '지우개로 글씨를 지울 때도 종이와 맞닿아 문지른다. 이 장면도?',
      choices: ['중력이다', '부력이다', '마찰의 장면이다', '전하이다'],
      correctIndex: 2,
      why: '지우개가 종이를 문지르는 장면이다. '
          '맞닿아 미끄러움을 붙잡는 손이 글씨를 지운다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-19',
      question: '같은 거친 바닥에서 빈 가방과 책 넣은 가방을 민다. 붙잡음이 더 센 쪽은?',
      choices: [
        '빈 가방',
        '둘 다 0',
        '색깔이 진한 쪽',
        '책 넣은 가방. 무거울수록 세다',
      ],
      correctIndex: 3,
      why: '바닥은 같고 가방만 무거운 장면이다. '
          '눌러 붙는 손이 세져 마찰이 크다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-20',
      question: '자전거 브레이크를 잡으면 바퀴가 느려진다. 가까운 힘은?',
      choices: ['마찰', '탄성', '부력', '전하'],
      correctIndex: 0,
      why: '패드가 바퀴를 붙잡는 장면이다. '
          '미끄러움의 반대로 잡아 움직임을 줄인다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-21',
      question: '문짝 경첩에 기름을 쳤더니 덜 뻑뻑하다. 기름이 한 일은?',
      choices: [
        '질량을 없앤 일',
        '맞닿은 면의 마찰을 줄인 일',
        '중력을 끈 일',
        '무게를 두 배로 한 일',
      ],
      correctIndex: 1,
      why: '기름 친 뒤 문이 부드러워진 장면이다. '
          '매끈해지면 붙잡음이 약해진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-22',
      question: '운동장 얼음판에서 헛디딘 까닭에 가까운 말은?',
      choices: [
        '중력이 없어서',
        '질량이 0 이라서',
        '바닥이 발을 못 붙잡아서',
        '탄성력이 없어서',
      ],
      correctIndex: 2,
      why: '얼음에서 발이 미끄러진 장면이다. '
          '걸으려면 바닥이 발을 앞으로 붙잡아 줘야 한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-23',
      question: '앞으로 미끄러지던 상자가 점점 느려진다. 바닥 마찰의 방향은?',
      choices: ['앞', '위', '질량 방향', '뒤. 미끄러움의 반대'],
      correctIndex: 3,
      why: '앞으로 가던 상자가 느려지는 장면이다. '
          '바닥은 뒤쪽으로 붙잡는다.',
      sceneAsset: 'assets/science/concept/eun_friction.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-04-P-24',
      question: '무거운 상자를 거친 카펫에서 밀 때 붙잡음이 큰 까닭은?',
      choices: [
        '거칠고 무거워서',
        '색깔 때문에',
        '시각 때문에',
        '이름이 길어서',
      ],
      correctIndex: 0,
      why: '거친 카펫 위 무거운 상자 장면이다. '
          '거칠기와 무게가 같이 붙잡음을 키운다.',
    ),
  ];

  static const List<SciencePredictItem> arrows = [
    SciencePredictItem(
      id: 'P-ME-C1-05-P-1',
      question: '힘 화살표에서 길이가 말해 주는 것은?',
      choices: [
        '힘의 세기',
        '힘의 색깔',
        '물건의 질량',
        '시각',
      ],
      correctIndex: 0,
      why: '긴 화살표는 센 힘, 짧은 화살표는 약한 힘이다. '
          '길이가 정확하게 표현되면 크기를 정확히 비교할 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-2',
      question: '화살표 끝이 말해 주는 것은?',
      choices: [
        '힘이 닿기 시작한 시각',
        '힘의 방향',
        '가로수 간격',
        '질량의 이름',
      ],
      correctIndex: 1,
      why: '끝이 가리키는 쪽이 힘의 방향이다. 길이가 같아도 방향이 다르면 다른 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-3',
      question: '같은 방향으로 그린 화살표 두 개, 길이가 2 와 6 이다. 더 센 힘은?',
      choices: [
        '길이 2',
        '길이 6',
        '둘 다 같다. 방향이 같으니까',
        '질량이 큰 쪽',
      ],
      correctIndex: 1,
      why: '방향이 같아도 길이가 더 긴 쪽이 더 센 힘이다. 6 이 2 보다 세다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-4',
      question: '화살표 시작점이 말해 주는 것은?',
      choices: ['힘이 닿는 자리', '질량', '시각', '온도'],
      correctIndex: 0,
      why: '시작은 손이 닿는 곳, 끝은 방향이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-5',
      question: '아래 화살표와 옆 화살표가 길이가 같다. 같은 힘인가?',
      choices: ['아니다. 방향이 다르면 다른 힘이다', '같다. 길이만 보면 된다', '질량이 같다', '둘 다 0 이다'],
      correctIndex: 0,
      why: '길이는 세기, 끝은 방향. 둘 다 읽어야 한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-6',
      question: '한 상자에 화살표가 여러 개일 수 있나?',
      choices: ['있다. 힘이 여러 개일 수 있다', '하나여야만 한다', '중력만 그린다', '마찰은 그리지 않는다'],
      correctIndex: 0,
      why: '한 물체에 화살표가 여러 개일 수 있다. '
          '어디로 가는지 알려면 시작과 끝을 잇는다.',
      imageAsset: 'assets/science/practice/arrow_many.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-7',
      question: '긴 화살표와 짧은 화살표, 같은 방향. 더 센 쪽은?',
      choices: ['긴 쪽', '짧은 쪽', '같다', '질량 쪽'],
      correctIndex: 0,
      why: '길이가 크기다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-8',
      question: '힘의 표시에서 꼭 읽어야 할 두 가지는?',
      choices: ['세기(길이)와 방향(끝)', '색깔과 시각', '온도와 전하', '질량과 부피'],
      correctIndex: 0,
      why: '화살표의 두 약속이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-9',
      question: '상자 그림에 지구가 당기는 힘을 그리려면 화살표 끝은?',
      choices: ['옆', '아래', '위', '앞'],
      correctIndex: 1,
      why: '지구가 상자를 당기는 장면이다. '
          '끝은 힘의 방향, 아래다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-10',
      question: '은설이 상자를 오른쪽으로 민다. 미는 힘 화살표의 끝은?',
      choices: ['왼쪽', '아래', '오른쪽', '위'],
      correctIndex: 2,
      why: '오른쪽으로 미는 장면이다. '
          '화살표 끝이 가리키는 쪽이 힘의 방향이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-11',
      question: '상자가 앞으로 미끄러질 때 마찰 화살표의 끝은?',
      choices: ['앞', '위', '질량 쪽', '뒤. 미끄러움의 반대'],
      correctIndex: 3,
      why: '앞으로 미끄러지는 장면이다. '
          '마찰은 반대쪽, 뒤다. 끝이 그 방향을 말한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-12',
      question: '은설의 손이 상자 옆면을 밀 때, 그 힘 화살표의 시작점은?',
      choices: ['손이 닿는 옆면', '하늘', '시계', '질량의 이름'],
      correctIndex: 0,
      why: '손이 옆면에 닿는 장면이다. '
          '시작점은 힘이 닿는 자리, 끝은 방향이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-13',
      question: '같은 아래 화살표 길이가 3 과 9 이다. 더 센 당김은?',
      choices: ['길이 3', '길이 9', '같다. 방향이 같으니까', '질량 쪽'],
      correctIndex: 1,
      why: '둘 다 아래여도 길이가 다른 장면이다. '
          '긴 화살표가 더 센 힘이다. 9 가 3 보다 세다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-14',
      question: '화살표를 빨강으로 그렸다고 해서 힘이 더 센가?',
      choices: [
        '그렇다. 색깔이 크기다',
        '그렇다. 빨강이 힘이다',
        '아니다. 세기는 길이로 읽는다',
        '질량이 빨강이다',
      ],
      correctIndex: 2,
      why: '색깔만 다른 화살표 장면이다. '
          '긴 화살표가 센 힘이고, 색깔은 세기를 말하지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-15',
      question: '길이가 같은 화살표가 오른쪽과 왼쪽을 가리킨다. 같은 힘인가?',
      choices: [
        '같다. 길이만 보면 된다',
        '질량이 같다',
        '둘 다 0 이다',
        '아니다. 방향이 다르면 다른 힘이다',
      ],
      correctIndex: 3,
      why: '길이는 같고 방향만 반대인 장면이다. '
          '방향이 다르면 다른 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-16',
      question: '상자 하나에 아래(중력)·옆(미는 힘)·반대(마찰) 화살표를 같이 그려도 되나?',
      choices: [
        '된다. 힘이 여러 개일 수 있다',
        '아래만 그려야 한다',
        '옆만 그려야 한다',
        '하나면 충분하다',
      ],
      correctIndex: 0,
      why: '상자 하나에 힘이 여러 개일 수 있다. '
          '시작과 끝을 이으면 남는 힘을 안다.',
      imageAsset: 'assets/science/practice/arrow_many.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-17',
      question: '화살표에서 시작점과 끝을 한 줄로 가르면?',
      choices: [
        '시작은 색깔, 끝은 질량',
        '시작은 닿는 자리, 끝은 방향',
        '둘 다 온도',
        '둘 다 시각',
      ],
      correctIndex: 1,
      why: '화살표 하나를 읽는 장면이다. '
          '시작은 손이 닿는 곳, 끝은 가는 쪽이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-18',
      question: '둘 다 아래를 가리키는데 한쪽은 길고 한쪽은 짧다. 다른 것은?',
      choices: ['방향', '질량', '세기', '색깔의 약속'],
      correctIndex: 2,
      why: '같은 아래, 다른 길이인 장면이다. '
          '길이가 세기를 말한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-19',
      question: '길이만 같고 끝을 그리지 않은 선은?',
      choices: [
        '힘을 다 말한 것이다',
        '질량이다',
        '온도이다',
        '방향이 빠져 힘 화살표가 아니다',
      ],
      correctIndex: 3,
      why: '끝 없는 선만 있는 장면이다. '
          '힘에는 언제나 어느 쪽이 붙어 다닌다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-20',
      question: '같은 방향 화살표 길이가 4 와 8 이다. 더 센 쪽은?',
      choices: ['길이 8', '길이 4', '같다', '질량 쪽'],
      correctIndex: 0,
      why: '방향은 같고 길이만 다른 장면이다. '
          '8 이 4 보다 세다. 길이가 크기다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-21',
      question: '중력 화살표를 그릴 때 시작점으로 가까운 곳은?',
      choices: ['교실 시계', '그 물건이 있는 자리', '창밖 가로수', '칠판 제목'],
      correctIndex: 1,
      why: '물건에 중력을 그리는 장면이다. '
          '시작은 힘이 닿는 자리, 그 물건이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-22',
      question: '한 물체를 여러 방향으로 동시에 당길 때, 가는 쪽을 알려면?',
      choices: [
        '무조건 하나만 남긴다',
        '마찰은 지운다',
        '모든 화살표의 시작과 끝을 잇는다',
        '길이를 무시한다',
      ],
      correctIndex: 2,
      why: '어디로 가는지 알고 싶다면 모든 화살표의 시작과 끝점을 연결하면 된다.',
      imageAsset: 'assets/science/practice/arrow_many.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-23',
      question: '힘의 단위로 가까운 것은?',
      choices: ['℃', 'kg', '시각', 'N'],
      correctIndex: 3,
      why: '힘의 단위는 N이다. '
          '운동 법칙과 만유인력 법칙을 정리한 뉴턴의 업적을 기리며 N을 힘의 단위로 쓴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-24',
      question: '힘 화살표의 길이를 정확하게 그리는 까닭은?',
      choices: [
        '크기를 정확히 비교할 수 있어서',
        '색깔을 맞추려고',
        '질량을 재려고',
        '시각을 맞추려고',
      ],
      correctIndex: 0,
      why: '길이가 정확하게 표현되면 크기를 정확히 비교할 수 있다. '
          '대충 그리면 어느 쪽이 센지 읽기 어렵다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-25',
      question: '아래 긴 화살표와 옆 짧은 화살표가 있다. 읽는 순서로 알맞은 것은?',
      choices: [
        '길이와 끝을 둘 다 본다',
        '색깔만 본다',
        '시각만 본다',
        '이름만 본다',
      ],
      correctIndex: 0,
      why: '아래와 옆이 섞인 장면이다. '
          '길이는 세기, 끝은 방향. 둘 다 읽어야 한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-26',
      question: '중력이 있는데도 바닥에 서서 움직이지 않는 이유는?',
      choices: [
        '중력이 없어서',
        '지면이 반대 방향으로 밀고 있어서',
        '질량이 0 이라서',
        '힘에는 방향이 없어서',
      ],
      correctIndex: 1,
      why: '중력은 아래(지구 중심)로 당긴다. '
          '지면이 그 반대 방향으로 밀어서 움직이지 않는다.',
      imageAsset: 'assets/science/practice/arrow_gravity_ground.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-27',
      question: '서 있던 바닥이 없어지면?',
      choices: [
        '그대로 떠 있다',
        '질량이 사라진다',
        '중력만 남아 떨어진다',
        '방향이 없어진다',
      ],
      correctIndex: 2,
      why: '바닥이 없으면 지면이 미는 힘이 사라진다. '
          '중력만 남아서 떨어지게 된다.',
      imageAsset: 'assets/science/practice/arrow_gravity_ground.png',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-05-P-28',
      question: '힘의 단위를 N이라고 쓰는 까닭으로 가까운 것은?',
      choices: [
        '온도의 이름을 빌려서',
        '운동 법칙과 만유인력 법칙을 정리한 뉴턴의 업적을 기리려고',
        '질량의 단위라서',
        '색깔을 맞추려고',
      ],
      correctIndex: 1,
      why: '힘의 단위는 N이다. '
          '운동 법칙과 만유인력 법칙을 정리한 뉴턴의 업적을 기리며 그렇게 부르기로 했다.',
    ),
  ];
}
