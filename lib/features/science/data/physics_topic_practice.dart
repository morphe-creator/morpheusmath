import 'package:morpheusmath/features/science/data/force_kinds_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 새로 심은 별의 짧은 연습. 정수는 보기 숫자에만.
class PhysicsTopicPractice {
  PhysicsTopicPractice._();

  static List<SciencePredictItem> forLevelId(String levelId) {
    return forTopic(PhysicsForest.topicIdOf(levelId));
  }

  static List<SciencePredictItem> forTopic(String topicId) {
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
      _ => ForceKindsPractice.forTopic(topicId),
    };
  }

  static const List<SciencePredictItem> netForce = [
    SciencePredictItem(
      id: 'P-ME-C1-06-P-1',
      question: '알짜힘에 가까운 말은?',
      choices: [
        '모든 힘을 합한 알짜힘',
        '힘이 하나도 없는 상태',
        '질량의 다른 이름',
        '온도의 다른 이름',
      ],
      correctIndex: 0,
      why: '힘이 여러 개여도 마지막에 남는 한 줄이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-2',
      question: '알짜힘이 0일 때 물체에 가까운 말은?',
      choices: [
        '정지해 있거나 일정한 운동을 유지한다',
        '반드시 힘이 하나도 없다',
        '반드시 속력이 커진다',
        '힘과 질량이 한 말이다',
      ],
      correctIndex: 0,
      why: '컨베이어처럼 고르게 가도 알짜힘은 0일 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-3',
      question: '책상 위 지우개가 가만히 있는 까닭은?',
      choices: [
        '중력과 받힘이 같아서',
        '힘이 없어서',
        '마찰만 있어서',
        '질량이 없어서',
      ],
      correctIndex: 0,
      why: '힘은 있다. 남는 힘이 없을 뿐이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-4',
      question: '떨어지는 사과처럼 힘과 운동 방향이 같으면?',
      choices: ['속력이 커진다', '속력만 작아진다', '방향만 꺾인다', '반드시 멈춘다'],
      correctIndex: 0,
      why: '나란하고 같은 쪽이면 속력이 증가한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-5',
      question: '브레이크를 밟은 자동차처럼 힘이 가는 방향과 반대면?',
      choices: ['속력이 작아진다', '속력이 커진다', '방향만 변한다', '질량이 줄어든다'],
      correctIndex: 0,
      why: '나란하되 반대면 속력이 감소한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-6',
      question: '알짜힘이 운동 방향과 수직이면 가까운 변화는?',
      choices: [
        '속력 유지·방향 변화',
        '속력만 커진다',
        '반드시 멈춘다',
        '질량이 바뀐다',
      ],
      correctIndex: 0,
      why: '선풍기 날개처럼 원을 그릴 수 있다. 직각은 길만 꺾는다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-7',
      question: '비스듬히 던진 공이 포물선을 그리는 까닭에 가까운 것은?',
      choices: [
        '힘이 운동 방향과 비스듬해서',
        '알짜힘이 0이라서',
        '힘이 수직이라 속력만 변해서',
        '힘과 질량이 한 말이라서',
      ],
      correctIndex: 0,
      why: '비스듬한 손은 나란한 일과 직각인 일을 같이 한다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-8',
      question: '알짜힘이 남는데 움직임이 전혀 안 바뀐다면?',
      choices: [
        '어색하다. 남는 힘은 운동을 바꾼다',
        '항상 정상이다',
        '질량이 늘어난 것이다',
        '온도가 0인 것이다',
      ],
      correctIndex: 0,
      why: '남는 힘이 있으면 출발하거나 빨라지거나 느려지거나 길이 꺾인다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-9',
      question: '컨베이어 위 상자가 고르게 간다. 이 장면의 알짜힘에 가까운 말은?',
      choices: [
        '힘이 하나도 없다',
        '미는 힘과 막는 힘이 같아 남는 힘이 0이다',
        '반드시 속력이 커지고 있다',
        '힘과 질량이 한 말이다',
      ],
      correctIndex: 1,
      why: '힘이 없어서가 아니다. 남는 힘이 0이면 이미 가던 박자가 유지된다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-10',
      question: '알짜힘이 0일 때 반드시 맞는 말은?',
      choices: [
        '반드시 멈춰 있다',
        '반드시 힘이 하나도 없다',
        '정지 또는 등속이다',
        '반드시 방향만 꺾인다',
      ],
      correctIndex: 2,
      why: '0이면 출발하지도 빨라지지도 꺾이지도 않는다. 정지와 등속이 한 가족이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-11',
      question: '책상 위 지우개에 힘이 있느냐는 물음에 가까운 답은?',
      choices: [
        '힘이 없어서 가만히 있다',
        '중력만 있고 받힘은 없다',
        '알짜힘이 커서 멈춰 있다',
        '중력과 받힘이 있어 알짜힘이 0이다',
      ],
      correctIndex: 3,
      why: '힘이 없다고 0이 아니다. 두 손이 같아서 안 움직인다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-12',
      question: '경사면을 내려오는 수레처럼 힘과 가는 방향이 같으면?',
      choices: [
        '속력이 커진다',
        '방향만 꺾인다',
        '반드시 멈춘다',
        '알짜힘이 0이다',
      ],
      correctIndex: 0,
      why: '나란하고 같은 쪽이면 속력 이야기만 남는다. F=ma 이름은 아직이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-13',
      question: '위로 던진 공이 올라갈 때 속력이 작아지는 까닭은?',
      choices: [
        '알짜힘이 0이라서',
        '힘이 가는 방향과 운동이 반대라서',
        '힘이 직각이라 방향만 꺾여서',
        '질량이 줄어들어서',
      ],
      correctIndex: 1,
      why: '나란하되 반대면 속력이 감소한다. 방향을 꺾는 손이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-14',
      question: '선풍기 날개처럼 일정한 속력으로 원을 그릴 때 알짜힘에 가까운 말은?',
      choices: [
        '가는 방향과 나란해 속력만 커진다',
        '알짜힘이 0이라 원이 된다',
        '직각이라 속력은 그대로고 방향만 변한다',
        '비스듬해 속력만 작아진다',
      ],
      correctIndex: 2,
      why: '직각이면 빠르기를 더하거나 빼지 않고 길만 꺾는다. 원의 중심 쪽으로 당기는 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-15',
      question: '알짜힘이 운동 방향과 비스듬하면?',
      choices: [
        '속력만 변한다',
        '방향만 변한다',
        '둘 다 안 변한다',
        '속력도 방향도 변한다',
      ],
      correctIndex: 3,
      why: '나란한 조각은 속력을, 직각인 조각은 방향을 바꾼다. 포물선이 그 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-16',
      question: '다음 중 알짜힘이 0인 장면이 아닌 것은?',
      choices: [
        '에스컬레이터처럼 고르게 올라가는 사람',
        '책상 위 가만히 있는 지우개',
        '브레이크를 밟아 느려지는 자동차',
        '미는 힘과 마찰이 같은 컨베이어 상자',
      ],
      correctIndex: 2,
      why: '느려지는 것은 남는 힘이 가는 방향과 반대인 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-17',
      question: '남는 힘이 어느 쪽을 가리키느냐에 따라 바뀌는 이야기가 다른 까닭은?',
      choices: [
        '힘과 질량이 한 말이라서',
        '나란·수직·비스듬에 따라 달라서',
        '힘이 없으면 항상 빨라져서',
        '합성은 한 줄이 아니라서',
      ],
      correctIndex: 1,
      why: '세 갈래로 나누는 이유는 남는 힘의 방향이 다르기 때문이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-18',
      question: '알짜힘에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '여러 힘을 합쳐 마지막에 남는 순 힘이다',
        '0이면 정지 또는 등속이다',
        '힘이 하나도 없어야만 0이다',
        '합성에서 구한 그 한 줄이다',
      ],
      correctIndex: 2,
      why: '힘이 여러 개여도 남는 힘이 없으면 0이다. 힘이 없다고 0이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-19',
      question: '직각으로만 당기는 힘이 있을 때 속력이 변한다고 단정하면?',
      choices: [
        '맞다. 힘은 항상 속력을 바꾼다',
        '맞다. 원이면 속력이 커진다',
        '틀리다. 직각이면 방향의 이야기다',
        '질량이 바뀐다는 뜻이다',
      ],
      correctIndex: 2,
      why: '옆에서 직각이면 빠르기는 그대로다. 속력이 변한다고 단정하지 마라.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-20',
      question: '이 단원에서 F=ma를 먼저 쓰는 태도에 가까운 평가는?',
      choices: [
        '꼭 필요한 첫 단계이다',
        '아직이다. 남는 힘이 어느 쪽인지만 읽으면 된다',
        '비열 계산과 같다',
        '보일 법칙의 곱셈과 같다',
      ],
      correctIndex: 1,
      why: '공식 이름은 아직이다. 움직임이 왜 바뀌는지만 남긴다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-21',
      question: '은설이 상자를 밀 때 지구는 아래로, 바닥은 받친다. 알짜힘은?',
      choices: [
        '힘의 개수와 같다. 손이 세 개라서',
        '다 합쳐 마지막에 남는 한 손이다',
        '항상 중력과 같다',
        '항상 0이다',
      ],
      correctIndex: 1,
      why: '몇 개냐가 아니라, 이야기를 실제로 바꾸는 손이 알짜힘이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-22',
      question: '같은 속력으로 원이 아닌 곧은 길을 고르게 가면 알짜힘에 가까운 것은?',
      choices: [
        '남는 힘이 0에 가깝다',
        '중심 쪽으로 직각인 손이 있다',
        '반드시 비스듬한 손이 있다',
        '속력이 커지는 손이 있다',
      ],
      correctIndex: 0,
      why: '곧은 길의 등속은 평형과 같은 가족이다. 원을 그리는 직각 손과는 다르다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-23',
      question: '비스듬히 던진 공이 포물선을 그리는 장면을 수직 손으로만 읽으면?',
      choices: [
        '맞다. 속력은 그대로다',
        '맞다. 알짜힘이 0이다',
        '부족하다. 나란한 힘도 속력을 바꾼다',
        '힘과 질량이 한 말이라서 맞다'
      ],
      correctIndex: 2,
      why: '비스듬한 손은 두 일을 같이 한다. 직각만 보면 속력 이야기가 빠진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-24',
      question: '알짜힘이 가는 방향과 나란할 때 바뀌는 것은?',
      choices: [
        '방향',
        '질량',
        '온도와 비열',
        '속력. 힘의 방향에 따라 커지거나 작아진다',
      ],
      correctIndex: 3,
      why: '나란한 손은 속력 이야기다. 꺾는 손은 수직일 때다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-25',
      question: '그림에서 ①처럼 힘과 운동이 같은 쪽이면?',
      choices: [
        '속력이 커진다',
        '방향만 꺾인다',
        '반드시 멈춘다',
        '알짜힘이 0이다',
      ],
      correctIndex: 0,
      why: '①은 나란하고 같은 쪽. 속력 이야기다. F=ma 이름은 아직이다.',
      imageAsset: 'assets/science/practice/net_force_three_numbers.webp',
      whyPoints:
          '① 나란 → 속력\n'
          '② 수직 → 방향만\n'
          '③ 비스듬 → 둘 다',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-26',
      question: '그림에서 ②처럼 힘이 운동과 직각이면?',
      choices: [
        '속력만 커진다',
        '속력은 그대로이고 방향이 변한다',
        '반드시 멈춘다',
        '질량이 바뀐다',
      ],
      correctIndex: 1,
      why: '②는 수직. 선풍기 날개처럼 원을 그릴 수 있다.',
      imageAsset: 'assets/science/practice/net_force_three_numbers.webp',
      whyPoints:
          '① 나란 → 속력\n'
          '② 수직 → 방향만\n'
          '③ 비스듬 → 둘 다',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-27',
      question: '그림에서 ③처럼 힘이 비스듬하면?',
      choices: [
        '속력만 변한다',
        '방향만 변한다',
        '속력도 방향도 변한다',
        '알짜힘이 0이다',
      ],
      correctIndex: 2,
      why: '③은 비스듬. 나란한 조각은 속력을, 직각인 조각은 방향을 바꾼다.',
      imageAsset: 'assets/science/practice/net_force_three_numbers.webp',
      whyPoints:
          '① 나란 → 속력\n'
          '② 수직 → 방향만\n'
          '③ 비스듬 → 둘 다',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-06-P-28',
      question: '그림의 세 칸을 한 일로 묶으면 안 되는 까닭은?',
      choices: [
        '힘과 운동의 각도가 달라서',
        '모두 알짜힘이 0이라서',
        '모두 F=ma로 먼저 풀어서',
        '힘이 없어서',
      ],
      correctIndex: 0,
      why: '나란·수직·비스듬을 한 말로 두지 마라. 남는 힘이 어느 쪽인지가 갈래다.',
      imageAsset: 'assets/science/practice/net_force_three_numbers.webp',
      whyPoints:
          '① 나란 → 속력\n'
          '② 수직 → 방향만\n'
          '③ 비스듬 → 둘 다',
    ),
  ];

  static const List<SciencePredictItem> compose = [
    SciencePredictItem(
      id: 'P-ME-C1-07-P-G1',
      question: '그림에서 흑설이 상자를 오른쪽 12 N으로, 은설이 왼쪽 4 N으로 민다. 알짜힘은?',
      choices: ['8 N →', '16 N →', '8 N ←', '4 N ←'],
      correctIndex: 0,
      why:
          '줄다리기처럼 반대 손은 뺀다. 같은 쪽으로 더하면 안 된다.\n'
          '12-4=8 N, 오른쪽. 16은 두 힘을 더한 함정이다.',
      sceneAsset: 'assets/science/practice/sd_force_12_4.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-G2',
      question:
          '흑설이 상자를 오른쪽으로 12 N, 은설이 왼쪽으로 4 N으로 민다. 옳은 것만을 고른 것은?\n'
          'ㄱ. 알짜힘은 8 N 오른쪽이다.\n'
          'ㄴ. 두 힘을 그냥 더하면 알짜힘이다.\n'
          'ㄷ. 은설의 4 N이 더 크다.',
      choices: ['ㄱ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why:
          '반대 방향은 빼야 한다. ㄴ은 16 N으로 가는 함정이고, ㄷ은 작은 손을 큰 손으로 본 것이다.\n'
          'ㄱ만 옳다. 12-4=8 N 오른쪽.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-1',
      question: '은설이 12 N, 흑설이 같은 쪽으로 5 N으로 상자를 민다. 상자에 작용하는 합성힘은?',
      choices: ['17 N', '7 N', '12 N', '60 N'],
      correctIndex: 0,
      why: '같은 쪽은 더한다. 12+5=17 N. 빼면 7로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-2',
      question: '흑설이 상자를 앞쪽으로 12 N으로 밀고, 은설이 뒤쪽에서 5 N으로 민다. 상자에 남는 합성힘은?',
      choices: ['7 N', '17 N', '5 N', '60 N'],
      correctIndex: 0,
      why: '반대는 뺀다. 12−5=7 N, 흑설 쪽. 더하면 17로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-3',
      question: '줄다리기처럼 8 N과 8 N이 같은 줄에서 마주 본다. 이때 합성힘은?',
      choices: ['0 N', '16 N', '8 N', '64 N'],
      correctIndex: 0,
      why: '세기가 같아 마주 보면 0 N. 더하면 16으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-4',
      question: '은설과 흑설이 상자를 같은 방향으로 각각 15 N과 3 N으로 민다. 상자에 작용하는 합성힘은?',
      choices: ['18 N', '12 N', '45 N', '5 N'],
      correctIndex: 0,
      why: '15+3=18 N. 빼면 12, 곱하면 45로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-5',
      question: '상자를 앞쪽으로 10 N, 뒤쪽으로 4 N으로 같은 줄에서 민다. 남는 합성힘은?',
      choices: ['6 N', '14 N', '40 N', '4 N'],
      correctIndex: 0,
      why: '10−4=6 N, 앞쪽. 더하면 14로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-6',
      question: '두 힘이 평형을 이루려면?',
      choices: [
        '크기가 같고 방향이 반대이며 한 줄에서 작용한다',
        '크기만 같으면 된다',
        '방향만 같으면 된다',
        '반드시 세 힘이어야 한다',
      ],
      correctIndex: 0,
      why: '같고, 반대고, 한 줄이어야 합력이 0이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-7',
      question: '앞으로 3, 또 앞으로 2를 같은 줄에 놓으면 남는 힘은?',
      choices: [
        '뒤로 1',
        '앞으로 5',
        '앞으로 1',
        '0',
      ],
      correctIndex: 1,
      why: '같은 방향은 더한다. 3+2=5, 방향은 그대로 앞.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-8',
      question: '앞으로 3, 뒤로 2를 같은 줄에 놓으면 남는 힘은?',
      choices: [
        '앞으로 5',
        '뒤로 5',
        '앞으로 1',
        '0',
      ],
      correctIndex: 2,
      why: '반대는 뺀다. 3−2=1, 더 센 앞쪽. 더하면 5로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-9',
      question: '은설과 흑설이 상자를 같이 같은 쪽으로 밀면?',
      choices: [
        '한 사람이 밀 때보다 이야기가 작아진다',
        '방향이 반대가 된다',
        '합성힘이 0이 된다',
        '세기가 더해지고 방향은 그대로다',
      ],
      correctIndex: 3,
      why: '두 손이 같은 쪽이면 이야기가 커진다. 방향은 둘 다 앞이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-10',
      question: '줄다리기처럼 마주 당길 때 남는 힘의 방향은?',
      choices: [
        '더 센 쪽',
        '항상 약한 쪽',
        '항상 위',
        '질량이 큰 쪽',
      ],
      correctIndex: 0,
      why: '마주 보면 깎인다. 세기가 같으면 남는 힘이 없다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-11',
      question: '공중에 멈춘 자석이 떠 있는 까닭에 가까운 것은?',
      choices: [
        '힘이 없어서',
        '아래 중력과 위로 미는 힘이 같아서',
        '합성이 한 줄이 아니라서',
        '알짜힘이 아래로 커서',
      ],
      correctIndex: 1,
      why: '힘이 없어서 떠 있는 게 아니다. 두 손이 같아 합력이 0이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-12',
      question: '크기가 같아도 한 줄이 아니면 평형의 조건에서 빠지는 까닭은?',
      choices: [
        '힘과 질량이 한 말이라서',
        '온도가 달라서',
        '돌리려는 이야기가 남을 수 있어서',
        '같은 쪽이면 항상 0이라서',
      ],
      correctIndex: 2,
      why: '평형의 조건은 셋이다. 같고, 반대고, 한 줄.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-13',
      question: '같은 줄에서 4와 1이 같은 쪽이면 합성힘은?',
      choices: [
        '3, 센 쪽',
        '0, 평형',
        '4, 같은 방향',
        '5, 같은 방향',
      ],
      correctIndex: 3,
      why: '같은 쪽은 더하기. 빼면 3으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-14',
      question: '같은 줄에서 4와 1이 반대면 합성힘은?',
      choices: [
        '3, 센 쪽',
        '5, 같은 방향',
        '4, 같은 방향',
        '0, 평형',
      ],
      correctIndex: 0,
      why: '반대는 빼기. 더하면 5로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-15',
      question: '힘의 합성에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '같은 줄에서 같은 쪽은 더한다',
        '같은 줄에서 반대는 뺀다',
        '비스듬한 두 힘도 지금 바로 제곱으로 합친다',
        '남으면 알짜힘, 0이면 평형이다',
      ],
      correctIndex: 2,
      why: '비스듬한 합성은 뒤에서. 지금은 한 줄 화살표만.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-16',
      question: '긴 화살표와 짧은 화살표를 같은 줄에서 합치면?',
      choices: [
        '짧은 쪽 방향의 화살표 하나',
        '두 화살표가 그대로 남는다',
        '합친 화살표 하나. 긴 쪽이 센 힘이다',
        '질량의 화살표가 된다',
      ],
      correctIndex: 2,
      why: '힘의 표시에서 배운 화살표를 하나로 합친 그 하나가 남는 이야기다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-17',
      question: '은설 9 N, 흑설이 같은 쪽으로 6 N. 합성힘은?',
      choices: [
        '3 N',
        '15 N',
        '54 N',
        '9 N',
      ],
      correctIndex: 1,
      why: '같은 쪽은 더한다. 9+6=15 N. 빼면 3으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-18',
      question: '오른쪽 15 N, 왼쪽 7 N이 같은 줄에서 만난다. 남는 힘은?',
      choices: [
        '22 N 오른쪽',
        '7 N 왼쪽',
        '8 N 오른쪽',
        '15 N 왼쪽',
      ],
      correctIndex: 2,
      why: '반대는 뺀다. 15−7=8 N, 오른쪽. 더하면 22로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-19',
      question: '20 N과 20 N이 같은 줄에서 마주 보면?',
      choices: [
        '합성힘 0. 평형이다',
        '40 N',
        '20 N 위',
        '질량이 40이 된다',
      ],
      correctIndex: 0,
      why: '세기가 같아 마주 보면 남는 힘이 없다. 더하면 40으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-20',
      question: '합성이 알짜힘과 맞닿는 지점으로 알맞은 것은?',
      choices: [
        '화살표를 여러 개 남겨 두는 것',
        '한 줄로 합쳐 남는 힘이 알짜힘이 되는 것',
        '수직이면 속력만 읽는 것',
        'F=ma로 바로 곱하는 것',
      ],
      correctIndex: 1,
      why: '합성에서 구한 그 한 줄이 알짜힘이다. 힘의 표시와 이어진다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-21',
      question: '평형의 세 조건 중 빠진 것을 고르면?',
      choices: [
        '크기만 같고 방향은 같아도 된다',
        '크기가 같고 방향이 반대이며 한 줄',
        '세 힘이 꼭 필요하다',
        '질량이 같으면 된다',
      ],
      correctIndex: 1,
      why: '크기만 같으면 부족하다. 반대와 한 줄이 같이 있어야 합력이 0이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-22',
      question: '같은 줄이 아닌 두 힘을 지금 더하고 빼면?',
      choices: [
        '알맞은 방법이다',
        '어색하다. 지금은 나란한 힘만 한 줄로 합친다',
        '원의 속력이 나온다',
        '비열이 나온다',
      ],
      correctIndex: 1,
      why: '같은 줄에서만 더하고 뺀다. 비스듬한 경우는 나중에 배운다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-23',
      question: '흑설 11 N 앞, 은설 4 N 같은 쪽 앞. 합성힘은?',
      choices: [
        '7 N 앞',
        '44 N 앞',
        '4 N 뒤',
        '15 N 앞',
      ],
      correctIndex: 3,
      why: '같은 쪽은 더한다. 11+4=15 N, 앞. 빼면 7로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C1-07-P-24',
      question: '앞 14 N과 뒤 9 N이 한 줄에서 만난다. 남는 이야기는?',
      choices: [
        '23 N 앞',
        '5 N 앞',
        '14 N 뒤',
        '9 N 뒤',
      ],
      correctIndex: 1,
      why: '반대는 빼기, 센 쪽 방향. 14−9=5 N 앞. 더하면 23으로 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> position = [
    SciencePredictItem(
      id: 'P-ME-C2-01-P-1',
      question: '은설 차가 지금 세 번째 가로수 옆에 서 있다. 이 ‘어디’에 가까운 말은?',
      choices: ['위치', '이동', '부력', '속력'],
      correctIndex: 0,
      why: '위치는 어디 있는지다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-01-P-2',
      question: '첫 가로수에서 다섯 번째 가로수까지 자리가 옮긴 사이는 무엇이라 하는가?',
      choices: ['이동', '온도', '전하', '질량'],
      correctIndex: 0,
      why: '이동은 자리가 얼마나 옮겼는지다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-01-P-3',
      question: '가로수길을 한 바퀴 돌아 처음 자리로 돌아왔다. 이때 위치는?',
      choices: ['처음과 같다', '반드시 더 높아졌다', '이동만 0이다', '부력이 커졌다'],
      correctIndex: 0,
      why: '위치는 처음과 같다. 걸은 길은 따로 있다.',
    ),
  ];

  static const List<SciencePredictItem> uniform = [
    SciencePredictItem(
      id: 'P-ME-C2-02-P-G1',
      question: '가로수가 같은 박자로 스쳐 s=8t (m, s)이다. t=2 s에서 위치는?',
      choices: ['16 m', '8 m', '4 m', '10 m'],
      correctIndex: 0,
      why:
          '고르게 가면 자리는 빠르기×시간이다. 8×2=16 m. '
          't만 적거나 제곱하면 등가속 함정이다.',
      imageAsset: 'assets/science/practice/st_linear.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-P-G2',
      question:
          '같은 등속 s-t 직선에서 옳은 것만을 고른 것은?\n'
          'ㄱ. t=2 s일 때 위치는 16 m이다.\n'
          'ㄴ. 자리-시간 그래프는 곧은 직선이다.\n'
          'ㄷ. t=4 s일 때 위치는 32 m이다.',
      choices: ['ㄱ, ㄴ, ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄷ'],
      correctIndex: 0,
      why: 'v=8 m/s로 고르면 s=8t라 2 s→16 m, 4 s→32 m이고 그래프는 직선이다.',
      imageAsset: 'assets/science/practice/st_linear.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-P-1',
      question: '가로수길에서 은설 차가 40 m를 5 s 동안 고르게 갔다. 이때 빠르기는?',
      choices: ['8 m/s', '200 m/s', '45 m/s', '35 m/s'],
      correctIndex: 0,
      why: 'v=s/t. 40÷5=8 m/s. 곱하면 200으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-P-2',
      question: '가로수길에서 흑설이 8 m/s로 5 s 동안 고르게 간다. 움직인 거리는?',
      choices: ['40 m', '13 m', '1.6 m', '80 m'],
      correctIndex: 0,
      why: 's=vt. 8×5=40 m. 더하면 13, 나누면 1.6으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-P-3',
      question: '은설 차가 60 m를 4 s 동안 고르게 갔다. 이때 빠르기는?',
      choices: ['15 m/s', '240 m/s', '64 m/s', '56 m/s'],
      correctIndex: 0,
      why: '60÷4=15 m/s. 곱하면 240으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-P-4',
      question: '흑설 차가 12 m/s로 3 s 동안 고르게 간다. 움직인 거리는?',
      choices: ['36 m', '15 m', '4 m', '9 m'],
      correctIndex: 0,
      why: '12×3=36 m. 더하면 15로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-02-P-5',
      question: '가로수 20 m가 4 s 동안 같은 박자로 스쳤다. 이때 빠르기는?',
      choices: ['5 m/s', '80 m/s', '24 m/s', '16 m/s'],
      correctIndex: 0,
      why: '20÷4=5 m/s. 곱하면 80으로 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> fall = [
    SciencePredictItem(
      id: 'P-ME-C2-04-P-G1',
      question: '창밖 빗방울처럼 가만히 놓은 지우개의 속력을 v-t로 그렸다. t=3 s 속력은? (g=10)',
      choices: ['30 m/s', '10 m/s', '3 m/s', '15 m/s'],
      correctIndex: 0,
      why:
          '가만히 놓으면 속력이 매 초 10씩 불어난다. 시각 3을 속력으로 적으면 안 된다.\n'
          'v=gt=10×3=30 m/s. 15는 5×3 함정이다.',
      imageAsset: 'assets/science/practice/vt_fall_g10.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-G2',
      question: '같은 지우개 낙하에서, t=2 s 동안 떨어진 거리는? (h=5t²)',
      choices: ['20 m', '40 m', '10 m', '30 m'],
      correctIndex: 0,
      why:
          '속력 그래프의 끝점 20을 거리로 읽으면 안 된다. 떨어진 칸은 넓이, h=5t²이다.\n'
          '5×2²=5×4=20 m. 40은 10×4, 10은 5×2만 곱한 함정이다.',
      imageAsset: 'assets/science/practice/vt_fall_g10.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-G3',
      question:
          '창밖처럼 가만히 놓은 지우개 v-t에서 옳은 것만을 고른 것은?\n'
          'ㄱ. t=3 s 속력은 30 m/s이다.\n'
          'ㄴ. 그래프 기울기는 10 m/s²이다.\n'
          'ㄷ. t=3 s 이동 거리는 30 m이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why:
          '기울기는 속력이 불어나는 빠르기라 g=10이다. 거리는 끝속력 30이 아니라 넓이 5×3²=45 m다.\n'
          'ㄱ과 ㄴ만 옳다. ㄷ은 속력을 거리로 읽은 함정이다.',
      imageAsset: 'assets/science/practice/vt_fall_g10.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-1',
      question: '옥상에서 흑설이 지우개를 가만히 놓고 2 s가 지났다. g=10 N/kg일 때 나중 속력은?',
      choices: ['20 m/s', '10 m/s', '4 m/s', '40 m/s'],
      correctIndex: 0,
      why: 'v=gt. 10×2=20 m/s. 5×2만 하면 10으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-2',
      question: '같은 지우개를 가만히 놓고 2 s 동안 떨어뜨렸다. h=5t²일 때 떨어진 높이는?',
      choices: ['20 m', '10 m', '40 m', '4 m'],
      correctIndex: 0,
      why: '5×2²=5×4=20 m. 5×2만 하면 10, 10×4면 40으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-3',
      question: '창밖에서 지우개를 가만히 놓고 3 s가 지났다. g=10 N/kg일 때 나중 속력은?',
      choices: ['30 m/s', '15 m/s', '9 m/s', '45 m/s'],
      correctIndex: 0,
      why: '10×3=30 m/s. 5×3이면 15로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-4',
      question: '가만히 놓은 지우개가 4 s 동안 떨어졌다. h=5t²일 때 떨어진 높이는?',
      choices: ['80 m', '20 m', '40 m', '160 m'],
      correctIndex: 0,
      why: '5×4²=5×16=80 m. t만 곱하면 20, 10×16이면 160으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-04-P-5',
      question: '지우개를 가만히 놓고 1 s가 지났다. 나중 속력과 떨어진 높이로 맞는 것은? (g=10, h=5t²)',
      choices: ['10 m/s, 5 m', '10 m/s, 10 m', '5 m/s, 5 m', '10 m/s, 1 m'],
      correctIndex: 0,
      why: 'v=10×1=10 m/s, h=5×1²=5 m. 높이에 t를 그대로 쓰면 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> xtRead = [
    SciencePredictItem(
      id: 'P-ME-C2-05-P-G1',
      question: '가로수가 같은 박자로 스쳐 s=8t (m, s)이다. t=2 s에서 위치는?',
      choices: ['16 m', '8 m', '4 m', '10 m'],
      correctIndex: 0,
      why:
          '고르게 가면 자리는 빠르기×시간이다. 8×2=16 m. '
          't만 적거나 세로 끝점을 시각으로만 읽으면 안 된다.',
      imageAsset: 'assets/science/practice/st_linear.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-G2',
      question:
          '같은 자리-시간 직선에서 옳은 것만을 고른 것은?\n'
          'ㄱ. t=2 s일 때 위치는 16 m이다.\n'
          'ㄴ. 기울기는 8 m/s이다.\n'
          'ㄷ. 세로 값 16이 곧 속력이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄷ'],
      correctIndex: 0,
      why: '2 s에 자리 16 m, 기울기 8이 빠름이다. ㄷ은 세로 값을 속력으로 읽은 함정.',
      imageAsset: 'assets/science/practice/st_linear.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-G3',
      question: '자리-시간 모양과 창밖 짝이 맞는 것은?',
      choices: [
        '곧은 오름=등속, 가로 평평=정지, 가팔라짐=빨라지는 중',
        '곧은 오름=정지, 가로 평평=등속, 가팔라짐=낙하만',
        '가팔라짐=등속, 곧은 오름=정지',
        '가로 평평=빨라지는 중, 곧은 오름=질량',
      ],
      correctIndex: 0,
      why: '곧으면 박자가 고르고, 평평하면 창밖이 안 스친다. 가팔라지면 지금 빠름이 커진다.',
      imageAsset: 'assets/science/practice/st_linear.webp',
      sceneAsset: 'assets/science/practice/st_quad.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-G4',
      question: '이 자리-시간 선의 모양에 가까운 창밖은?',
      choices: ['점점 가팔라짐 — 가로수 박자가 촘촘해진다', '곧은 오름 — 박자가 한결같다', '가로로 평평 — 멈춰 있음', '세로 끝점이 속력이다'],
      correctIndex: 0,
      why: '선이 점점 가파르면 지금 빠름이 커진다. 등속의 곧은 선으로 읽지 마.',
      imageAsset: 'assets/science/practice/st_accel.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-1',
      question: '자리-시간 그래프에서 선의 기울기에 가까운 말은?',
      choices: ['지금 빠름(속력)', '지금 자리', '질량', '온도'],
      correctIndex: 0,
      why: '세로가 자리다. 기울기는 같은 시간에 자리가 얼마나 올랐는지, 곧 지금 빠름이다.',
      imageAsset: 'assets/science/practice/st_linear.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-2',
      question: '자리-시간 선이 가로로 평평하다. 창밖은?',
      choices: ['가로수가 안 스친다(멈춰 있음)', '박자가 점점 빨라진다', '반드시 등가속이다', '질량이 0 이다'],
      correctIndex: 0,
      why: '시간이 가도 자리가 안 바뀌면 기울기 0. 멈춰 있으면 창밖이 스치지 않는다.',
      imageAsset: 'assets/science/practice/st_rest.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-3',
      question: '자리-시간 선이 점점 가팔라진다. 가로수 박자는?',
      choices: ['점점 촘촘해진다(빨라지는 중)', '한결같다', '즉시 멈춘다', '질량이 줄어든다'],
      correctIndex: 0,
      why: '기울기가 커지면 지금 빠름이 커진다. 곧은 등속 선이 아니다.',
      imageAsset: 'assets/science/practice/st_quad.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-4',
      question: '4 s 동안 자리가 32 m 올랐고 선이 곧다. 기울기(빠름)는?',
      choices: ['8 m/s', '32 m/s', '4 m/s', '36 m/s'],
      correctIndex: 0,
      why: '32÷4=8 m/s. 세로 32를 그대로 빠르기라 적으면 틀린다.',
      imageAsset: 'assets/science/practice/st_linear.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-5',
      question: '가로수 간격 10 m가 2 s마다 같은 박자로 스쳤다. 자리-시간 기울기는?',
      choices: ['5 m/s', '10 m/s', '2 m/s', '20 m/s'],
      correctIndex: 0,
      why: '10÷2=5 m/s. 곱하면 20, 간격만 적으면 10으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-05-P-6',
      question: '자리-시간에서 선의 높이(세로 값)가 말해 주는 것은?',
      choices: ['지금 어디(위치)', '지금 빠름', '가속도', '넓이=이동'],
      correctIndex: 0,
      why: '세로는 자리다. 빠름은 기울기다. 넓이는 v-t 별의 말.',
    ),
  ];

  static const List<SciencePredictItem> vtRead = [
    SciencePredictItem(
      id: 'P-ME-C2-06-P-G1',
      question: '고르게 8 m/s인 v-t에서 t=5 s 동안 옮긴 자리는? (아래 넓이)',
      choices: ['40 m', '8 m', '5 m', '13 m'],
      correctIndex: 0,
      why: '평평한 선의 아래 칸은 직사각형. 8×5=40 m. 끝속력 8을 거리로 읽으면 안 된다.',
      imageAsset: 'assets/science/practice/vt_uniform.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-G2',
      question: '처음 2 m/s, 기울기 2 m/s²인 v-t. t=8 s에서 속력은?',
      choices: ['18 m/s', '16 m/s', '8 m/s', '2 m/s'],
      correctIndex: 0,
      why: '2+2×8=18 m/s. 빼기만 하면 16, 시각 8을 속력으로 적으면 안 된다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-G3',
      question:
          '이 v-t에서 옳은 것만을 고른 것은?\n'
          'ㄱ. 앞 칸(0~4 s)은 삼각형 24 m이다.\n'
          'ㄴ. 뒤 칸(4~8 s)은 직사각형 48 m이다.\n'
          'ㄷ. 끝점 12가 곧 옮긴 거리 12 m이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄷ'],
      correctIndex: 0,
      why: '½×4×12=24, 12×4=48, 합 72 m. ㄷ은 끝속력을 거리로 읽었다.',
      imageAsset: 'assets/science/practice/vt_then_coast.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-G4',
      question: '처음 2 m/s, 8 s 뒤 18 m/s인 v-t. 아래 칸을 직사각형+삼각형으로 세면?',
      choices: ['16 m + 64 m = 80 m', '18×8 = 144 m', '2×8 = 16 m만', '18 m'],
      correctIndex: 0,
      why: '아래 2×8=16(직사각형)과 불어난 (16×8)/2=64(삼각형)를 더하면 80. 18×8=144는 칸을 네모로만 센 함정.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-1',
      question: '속도-시간 그래프에서 선의 기울기에 가까운 말은?',
      choices: ['불어남(가속도)', '지금 자리', '아래 넓이', '질량'],
      correctIndex: 0,
      why: '세로가 빠름이다. 기울기는 그 빠름이 얼마나 불어나나, 곧 가속도다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-2',
      question: '속도-시간 그래프에서 선 아래 넓이에 가까운 말은?',
      choices: ['옮긴 자리(이동)', '지금 빠름', '가속도', '질량'],
      correctIndex: 0,
      why: '빠름이 쌓인 시간이 간 거리다. 끝점 숫자를 거리로 읽지 마라.',
      imageAsset: 'assets/science/practice/vt_uniform.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-3',
      question: 'v-t 가 가로로 평평하다. 이 움직임은?',
      choices: ['등속(불어남 0)', '점점 빨라짐', '반드시 정지', '낙하만'],
      correctIndex: 0,
      why: '세로가 그대로면 빠름이 안 불어난다. 이미 빨라도 가속도는 0.',
      imageAsset: 'assets/science/practice/vt_uniform.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-4',
      question: 'v-t 끝점이 18 m/s이다. 옮긴 자리를 18 m라 하면?',
      choices: ['어색하다. 끝점은 지금 빠름, 자리는 아래 넓이', '항상 맞다', '질량이 18이라서다', '기울기가 18이라서다'],
      correctIndex: 0,
      why: '세로 끝은 지금 속력이다. 칸의 넓이가 이동이다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-5',
      question: '이 v-t 선의 모양에 가까운 움직임은?',
      choices: ['가로로 평평 — 등속(불어남 0)', '오르는 직선 — 등가속', '점점 가팔라지는 x-t', '끝점이 이동 거리'],
      correctIndex: 0,
      why: '세로가 그대로면 빠름이 안 불어난다. 이미 빨라도 가속도는 0.',
      imageAsset: 'assets/science/practice/vt_uniform.webp',
    ),
    SciencePredictItem(
      id: 'P-ME-C2-06-P-6',
      question: '이 v-t 선의 모양에 가까운 움직임은?',
      choices: ['오르는 직선 — 빨라지는 중(등가속)', '가로로 평평 — 등속', '가로로 평평 — 정지', '끝점 18이 이동 거리'],
      correctIndex: 0,
      why: '세로가 올라가는 직선이면 매 초 같은 크기로 불어난다. 평평한 등속이 아니다.',
      imageAsset: 'assets/science/practice/vt_a2.webp',
    ),
  ];

  static const List<SciencePredictItem> work = [
    SciencePredictItem(
      id: 'P-ME-EN-01-P-1',
      question: '복도에서 은설이 20 N으로 상자를 힘의 방향으로 3 m 밀었다. 한 일은?',
      choices: ['60 J', '23 J', '17 J', '6 J'],
      correctIndex: 0,
      why: 'W=Fs. 20×3=60 J. 더하면 23으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-P-2',
      question: '흑설이 벽을 20 N으로 밀었지만 벽은 0 m만큼만 움직였다. 한 일은?',
      choices: ['0 J', '20 J', '60 J', '100 J'],
      correctIndex: 0,
      why: '안 움직이면 W=F×0=0 J. 힘 숫자만 일로 적으면 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-P-3',
      question: '은설이 상자를 15 N으로 힘의 방향으로 4 m 밀었다. 한 일은?',
      choices: ['60 J', '19 J', '11 J', '4 J'],
      correctIndex: 0,
      why: '15×4=60 J. 더하면 19로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-P-4',
      question: '흑설이 상자를 10 N으로 힘의 방향으로 8 m 밀었다. 한 일은?',
      choices: ['80 J', '18 J', '2 J', '40 J'],
      correctIndex: 0,
      why: '10×8=80 J. 반만 곱하면 40으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-01-P-5',
      question: '상자에 5 N을 주었는데 상자가 꿈쩍도 하지 않았다. 한 일은?',
      choices: ['0 J', '5 J', '50 J', '25 J'],
      correctIndex: 0,
      why: 's=0이면 W=0 J. 힘만 일로 부르면 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> kinetic = [
    SciencePredictItem(
      id: 'P-ME-EN-02-P-1',
      question: '질량 4 kg인 상자가 5 m/s로 복도를 간다. 이때 운동E는?',
      choices: ['50 J', '20 J', '10 J', '100 J'],
      correctIndex: 0,
      why: '½×4×5²=50 J. 제곱을 빼면 20, ½을 빼면 100으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-P-2',
      question: '질량 2 kg인 상자가 10 m/s로 간다. 이때 운동E는?',
      choices: ['100 J', '20 J', '200 J', '10 J'],
      correctIndex: 0,
      why: '½×2×10²=100 J. ½mv만 하면 10, mv²이면 200으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-P-3',
      question: '질량 6 kg인 상자가 4 m/s로 간다. 이때 운동E는?',
      choices: ['48 J', '24 J', '96 J', '12 J'],
      correctIndex: 0,
      why: '½×6×16=48 J. ½을 빼면 96, 제곱을 빼면 12로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-P-4',
      question: '질량 1 kg인 상자가 8 m/s로 간다. 이때 운동E는?',
      choices: ['32 J', '8 J', '64 J', '16 J'],
      correctIndex: 0,
      why: '½×1×64=32 J. ½을 빼면 64, 제곱을 빼면 8로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-02-P-5',
      question: '질량 3 kg인 상자가 복도에 멈춰 있다. 이때 운동E는?',
      choices: ['0 J', '3 J', '15 J', '30 J'],
      correctIndex: 0,
      why: 'v=0이면 ½mv²=0 J. 질량을 일로 적으면 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> potential = [
    SciencePredictItem(
      id: 'P-ME-EN-03-P-1',
      question: '질량 2 kg인 책을 선반 5 m 높이에 두었다. g=10 N/kg일 때 위치E는?',
      choices: ['100 J', '10 J', '50 J', '20 J'],
      correctIndex: 0,
      why: '위치E=mgh. 2×10×5=100 J. g를 빼면 10, ½을 끼우면 50으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-P-2',
      question: '질량 3 kg인 책을 4 m 높이로 올렸다. g=10 N/kg일 때 위치E는?',
      choices: ['120 J', '12 J', '60 J', '7 J'],
      correctIndex: 0,
      why: '3×10×4=120 J. 더하면 7, ½이면 60으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-P-3',
      question: '질량 5 kg인 상자를 2 m 높이로 올렸다. g=10 N/kg일 때 위치E는?',
      choices: ['100 J', '10 J', '50 J', '7 J'],
      correctIndex: 0,
      why: '5×10×2=100 J. g를 빼면 10으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-P-4',
      question: '질량 1 kg인 책을 10 m 높이로 올렸다. g=10 N/kg일 때 위치E는?',
      choices: ['100 J', '10 J', '50 J', '11 J'],
      correctIndex: 0,
      why: '1×10×10=100 J. 질량과 높이를 더하면 11로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-03-P-5',
      question: '질량 4 kg인 상자가 바닥(높이 0)에 있다. 이때 위치E는?',
      choices: ['0 J', '4 J', '40 J', '80 J'],
      correctIndex: 0,
      why: 'h=0이면 위치E=0 J. 질량을 일로 적으면 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> mechanical = [
    SciencePredictItem(
      id: 'P-ME-EN-04-P-G1',
      question:
          '선반 A에 둔 책의 위치에너지가 100 J, 운동에너지가 0 J이다. 마찰 없이 중간 B를 지나 바닥 C까지 미끄러질 때, C에서 운동에너지는?',
      choices: ['100 J', '50 J', '0 J', '150 J'],
      correctIndex: 0,
      why:
          '마찰이 없으면 역학적 에너지 합은 그대로다. A에서 위치에너지 100 J + 운동에너지 0 J = 100 J.\n'
          'C는 바닥이라 위치에너지 0 J, 그래서 운동에너지 100 J. 50 J은 중간 B만 본 함정이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-P-G2',
      question:
          '선반 A에서 중간 B를 지나 바닥 C까지 내려가는 책(A에서 위치에너지 100 J, 운동에너지 0 J, 마찰 없음). 옳은 것만을 고른 것은?\n'
          'ㄱ. A에서 운동에너지는 0 J이다.\n'
          'ㄴ. B에서 위치에너지+운동에너지 합은 50 J이다.\n'
          'ㄷ. C에서 운동에너지는 100 J이다.',
      choices: ['ㄱ, ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why:
          '선반에서 막 떠나면 움직임은 아직 0이다. B는 50과 50이라 합이 100이다.\n'
          'ㄱ과 ㄷ만 옳다. ㄴ은 한쪽 막대만 합으로 본 함정이다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-P-1',
      question: '언덕 위에 둔 책의 위치E가 100 J, 운동E가 0 J이다. 마찰 없이 바닥에 닿을 때 운동E는?',
      choices: ['100 J', '50 J', '0 J', '200 J'],
      correctIndex: 0,
      why: '높이 칸이 0이 되면 움직임 칸이 100 J. 반만 남기면 50으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-P-2',
      question:
          '처음 위치E가 100 J, 운동E가 0 J인 책이 미끄러진다. 중간에서 위치E가 40 J이면 운동E는? 마찰은 없다.',
      choices: ['60 J', '40 J', '140 J', '100 J'],
      correctIndex: 0,
      why: '합 100. 100−40=60 J. 40을 더하면 140으로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-P-3',
      question: '출발할 때 위치E와 운동E의 합이 80 J이다. 마찰이 없다면 끝에서 역학적 에너지 합은?',
      choices: ['80 J', '40 J', '0 J', '160 J'],
      correctIndex: 0,
      why: '마찰 없으면 합은 그대로 80 J. 두 배로 적으면 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-P-4',
      question: '위치E가 70 J인 높이에서 책을 바닥으로 내려보냈다. 마찰이 없다면 바닥에서 운동E는?',
      choices: ['70 J', '35 J', '0 J', '140 J'],
      correctIndex: 0,
      why: '위치E 70 → 운동E 70 J. 반이면 35로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-ME-EN-04-P-5',
      question: '처음 역학적 에너지가 90 J이다. 중간에서 위치E 30 J, 운동E 50 J이다. 마찰이 있다면 샌 일은?',
      choices: ['10 J', '80 J', '0 J', '140 J'],
      correctIndex: 0,
      why: '합이 80이라 10 J이 열로 샜다. 30+50을 더해 140으로 보면 틀린다.',
    ),
  ];

  static const List<SciencePredictItem> density = [
    SciencePredictItem(
      id: 'P-FL-01-P-1',
      question: '밀도를 가장 알맞게 설명한 것은?',
      choices: [
        '물체가 놓인 공간에서 차지하는 크기를 나타낸 값',
        '같은 부피 안에 물질이 얼마나 많이 들어 있는지를 나타낸 값',
        '부피를 질량으로 나누어 얻는, 1 g의 물질이 차지하는 크기',
        '물질이 얼마나 단단하고 잘 부서지지 않는지 나타내는 정도의 값',
      ],
      correctIndex: 1,
      why: '밀도는 크기를 똑같이 맞추고 비교하려고 만든 값이다. 질량을 부피로 나누므로 1 cm³ 안에 든 질량을 뜻한다. 이것은 부피다. 밀도에는 부피와 질량이 모두 쓰인다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-2',
      question: '질량이 60 g이고 부피가 20 cm³인 조각의 밀도는?',
      choices: [
        '80 g/cm³',
        '3 g/cm³',
        '1200 g/cm³',
        '약 0.33 g/cm³',
      ],
      correctIndex: 1,
      why: '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. 60÷20=3이므로 3 g/cm³이다. 1 cm³마다 3 g씩 들어 있다는 뜻이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-3',
      question: '울퉁불퉁한 돌의 밀도를 구하려고 한다. 질량과 부피를 재는 방법으로 알맞은 것은?',
      choices: [
        '질량은 윗접시저울로 재고, 부피는 물에 넣기 전후의 눈금 차이로 구한다',
        '돌을 물에 넣어 눈금이 늘어난 만큼을 읽고 그 값을 돌의 질량으로 쓴다',
        '저울에 올린 돌의 눈금을 g이 아닌 cm³ 단위로 바꿔 읽어 부피로 쓴다',
        '돌을 넣기 전에 눈금실린더에 있던 물의 눈금을 돌의 부피로 쓴다',
      ],
      correctIndex: 0,
      why: '저울은 물질의 양(질량)을 재고, 울퉁불퉁한 돌의 부피는 밀려 오른 물의 양으로 구한다. 처음 눈금은 물만의 부피다. 돌과는 관계가 없다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-4',
      question: '물 2 L의 질량은 약 얼마인가? (물의 밀도 약 1 g/cm³, 1 L = 1000 cm³)',
      choices: [
        '약 2 g',
        '약 0.2 kg',
        '약 2 kg',
        '약 20 kg',
      ],
      correctIndex: 2,
      why: '물은 1 cm³마다 약 1 g이다. 2 L는 2000 cm³이므로 질량은 약 2000 g, 곧 약 2 kg이다. 물 1 L가 약 1 kg인 셈이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-5',
      question: '밀도가 7.9 g/cm³인 철덩이를 똑같이 반으로 잘랐더니 한 조각의 밀도가 처음과 같았다. 그 까닭으로 알맞은 것은?',
      choices: [
        '철은 자른 뒤에도 겉의 색이 같아서 밀도도 같다고 하기 때문에',
        '쪼갠 직후에만 같고 시간이 지나면 조금씩 달라지게 되어서',
        '질량과 부피가 함께 반이 되어 질량÷부피의 값이 그대로여서',
        '밀도는 질량과 부피 중에서 부피만 가지고 정해지기 때문에',
      ],
      correctIndex: 2,
      why: '밀도는 질량÷부피인데 둘이 같은 비율로 줄었다. 나눈 값이 같으니 밀도도 그대로다. 시간이 지난다고 달라지지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-6',
      question: '꿀(약 1.4 g/cm³), 물(1.0 g/cm³), 식용유(약 0.92 g/cm³)를 섞이지 않게 차례로 부어 병 속에 세 층을 만들었다. 아래부터 순서대로 알맞은 것은?',
      choices: [
        '꿀 – 물 – 식용유',
        '물 – 꿀 – 식용유',
        '식용유 – 물 – 꿀',
        '꿀 – 식용유 – 물',
      ],
      correctIndex: 0,
      why: '같은 부피로 비교하면 무거운 쪽이 아래에 자리를 잡는다. 밀도가 1.4 > 1.0 > 0.92이므로 아래부터 꿀, 물, 식용유다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-7',
      question: '철, 알루미늄, 금의 밀도는 서로 다르다. 물질마다 밀도가 다른 까닭으로 가장 알맞은 것은?',
      choices: [
        '저울의 눈금이 물질에 따라 다르게 읽히기 때문에',
        '물체의 크기가 클수록 입자 사이가 더 가까워지기 때문에',
        '단단한 물질일수록 입자 하나가 항상 더 가벼워지기 때문에',
        '같은 부피의 칸에 든 입자의 무게와 수가 물질마다 달라서',
      ],
      correctIndex: 3,
      why: '밀도는 같은 부피 안의 질량이다. 입자가 무겁고 촘촘할수록 질량이 커 밀도가 크다. 단단하다고 입자가 가벼운 것은 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-8',
      question: '질량이 60 g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?',
      tables: [
        ScienceTheoryTable(
          headers: ['장면', '눈금(mL)'],
          rows: [
            ['물만 들어 있을 때', '50'],
            ['돌을 넣은 뒤', '70'],
          ],
        ),
      ],
      choices: [
        '약 0.33 g/cm³',
        '약 0.86 g/cm³',
        '3 g/cm³',
        '1.2 g/cm³',
      ],
      correctIndex: 2,
      why: '돌의 부피는 물이 밀려 오른 만큼이라 70−50=20 mL, 곧 20 cm³이다. 60÷20=3이므로 3 g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-9',
      question: '가로 4 cm, 세로 5 cm, 높이 2 cm인 직육면체 모양의 물체가 있다. 질량이 120 g일 때 이 물체의 밀도는?',
      choices: [
        '6 g/cm³',
        '3 g/cm³',
        '10.9 g/cm³',
        '0.33 g/cm³',
      ],
      correctIndex: 1,
      why: '밀도를 구하려면 부피가 먼저 필요하다. 부피는 4×5×2=40 cm³이고 120÷40=3이므로 3 g/cm³이다. 1 cm³마다 3 g이 든 셈이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-10',
      question: '얼음이 물 위에 뜨는 까닭으로 가장 알맞은 것은?',
      choices: [
        '얼음은 고체여서 물속에서는 중력을 거의 받지 않기 때문에',
        '물이 얼 때 질량은 같고 부피만 늘어나 밀도가 작아져서',
        '얼음이 차가워서 물이 얼음을 위로 밀어 올려 주기 때문에',
        '얼음의 넓적한 모양이 물의 표면 위에 걸쳐지기 때문에',
      ],
      correctIndex: 1,
      why: '같은 질량을 더 큰 부피로 나누니 밀도가 작아진다. 그래서 얼음이 물에 뜬다. 얼음도 중력을 받는다. 물이 더 세게 받칠 뿐이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-11',
      question: '병에 물을 붓고 그 위에 식용유를 부었더니 식용유가 위에 층을 이루었다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '식용유가 물보다 항상 따뜻해서 위로 올라가는 성질이 있기 때문에',
        '식용유는 물보다 끈적하게 흘러서 아래로 가라앉지 못하고 위에 머물러서',
        '식용유가 눈에 잘 띄지 않아 위로 올라간 것처럼 보이기 때문에',
        '같은 부피로 비교하면 식용유가 물보다 가벼워 위로 올라가서',
      ],
      correctIndex: 3,
      why: '식용유(약 0.92)는 물(1.0)보다 밀도가 작다. 같은 부피에서 가벼운 쪽이 위에 자리를 잡는다. 온도가 같아도 식용유는 위에 뜬다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-12',
      question: '질량 85 g, 부피 100 cm³인 물체를 물(밀도 1.0 g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?',
      choices: [
        '액체 속 중간에 머문다',
        '밀도만으로는 알 수 없다',
        '바닥까지 가라앉는다',
        '액체 위로 떠오른다',
      ],
      correctIndex: 3,
      why: '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 85÷100=0.85 g/cm³로, 물(1.0)보다 작아서 같은 부피의 물보다 가벼워 뜬다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-13',
      question: '질량이 같은 철 덩어리(7.9 g/cm³)와 알루미늄 덩어리(2.7 g/cm³)가 있다. 부피가 더 큰 쪽은?',
      choices: [
        '알루미늄 덩어리',
        '두 덩어리가 서로 같다',
        '철 덩어리',
        '밀도만으로는 비교할 수 없다',
      ],
      correctIndex: 0,
      why: '부피=질량÷밀도라서 질량이 같으면 밀도가 작은 쪽의 부피가 크다. 알루미늄이 철보다 밀도가 작으므로 알루미늄 덩어리의 부피가 더 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-14',
      question: '크고 가벼운 스티로폼 덩어리와 작은 납덩이를 비교한 설명으로 알맞은 것은?',
      choices: [
        '납덩이가 스티로폼 덩어리보다 훨씬 작으므로 밀도도 납이 더 작다',
        '부피가 큰 쪽이 같은 부피 안에 든 질량도 더 많이 가지고 있다',
        '납덩이가 작아도 1 cm³ 안에 든 질량은 스티로폼보다 훨씬 많다',
        '스티로폼은 속에 공기가 많아 밀도를 말할 수 없고 납만 밀도를 가진다',
      ],
      correctIndex: 2,
      why: '작은 납덩이도 같은 부피로 맞추면 납이 더 무겁다. 그래서 밀도는 납이 더 크다. 작아도 빽빽하면 밀도가 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-15',
      question: '큰 통나무는 물에 뜨는데 작은 쇠못은 물에 가라앉는다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '질량이 아니라 같은 부피일 때의 질량인 밀도가 물보다 큰지 작은지가 정하므로',
        '쇠못은 단단해서 물속으로 파고들고 통나무는 물렁해서 물이 받쳐 주어서',
        '통나무는 크기가 커서 물을 많이 밀어내지만 쇠못은 너무 작아서 밀어내지 못해서',
        '통나무는 가라앉는 속도가 아주 느려서 뜨는 것처럼 보이고 쇠못은 빨리 가라앉아서',
      ],
      correctIndex: 0,
      why: '질량이 큰 통나무도 같은 부피의 물보다는 가볍고, 질량이 작은 쇠못도 같은 부피의 물보다는 무겁다. 밀도 비교가 결과를 정한다. 크기가 커도 밀도가 크면 가라앉는다. 작은 나무 조각도 물에 뜬다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-16',
      question: '공기의 밀도(약 0.0012 g/cm³)는 물의 밀도(약 1 g/cm³)보다 훨씬 작다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '기체는 입자 사이가 아주 멀어 같은 크기에 든 입자가 적어서',
        '공기는 눈에 보이지 않아서 공간을 차지하는 부피가 없다고 보아서',
        '공기는 부피가 일정하지 않아서 질량을 재는 것이 불가능해서',
        '공기는 지구가 거의 끌어당기지 않아서 가볍게 떠다니기 때문에',
      ],
      correctIndex: 0,
      why: '입자가 듬성듬성해 같은 부피의 칸에 든 입자 수가 적다. 그래서 1 cm³당 질량이 아주 작다. 공기도 중력을 받는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-17',
      question: '물 100 mL와 식용유 100 mL를 각각 저울에 올렸다. 물의 밀도가 1.0 g/cm³, 식용유가 약 0.92 g/cm³일 때 알맞은 것은?',
      choices: [
        '물 약 100 g, 식용유 약 108.7 g',
        '둘 다 약 100 g',
        '물 약 92 g, 식용유 약 100 g',
        '물 약 100 g, 식용유 약 92 g',
      ],
      correctIndex: 3,
      why: '1 mL는 1 cm³이므로 질량은 밀도×부피다. 물은 1.0×100=100 g, 식용유는 0.92×100=92 g이다. 같은 부피에서 식용유가 더 가볍다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-18',
      question: '네 조각의 질량과 부피를 재어 표에 적었다. 같은 물질로 만들어졌을 가능성이 가장 큰 두 조각은?',
      tables: [
        ScienceTheoryTable(
          headers: ['조각', '질량(g)', '부피(cm³)'],
          rows: [
            ['조각(가)', '40', '10'],
            ['조각(나)', '54', '20'],
            ['조각(다)', '30', '30'],
            ['조각(라)', '24', '6'],
          ],
        ),
      ],
      choices: [
        '조각(다)와 조각(라)',
        '조각(가)와 조각(라)',
        '조각(가)와 조각(나)',
        '조각(가)와 조각(다)',
      ],
      correctIndex: 1,
      why: '같은 물질이면 밀도(질량÷부피)가 같다. 조각(가) 4, 조각(나) 2.7, 조각(다) 1, 조각(라) 4이므로 조각(가)와 조각(라)가 같아 같은 물질일 가능성이 가장 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-19',
      question: '맹물에 가라앉아 있던 달걀이 소금을 충분히 녹이자 떠올랐다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '달걀이 소금을 흡수하면서 달걀의 질량이 줄어들었기 때문에',
        '소금물의 밀도가 달걀보다 커져 달걀을 받치는 힘이 커져서',
        '소금을 많이 녹이면 물의 부피가 크게 늘어나 달걀을 위로 밀어 올려서',
        '소금 때문에 달걀이 가벼워져서 달걀의 밀도가 작아졌기 때문에',
      ],
      correctIndex: 1,
      why: '소금물이 같은 부피의 달걀보다 무거워지면 위로 받치는 힘이 중력을 이겨 달걀이 뜬다. 달걀은 그대로다. 달라진 것은 액체다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-20',
      question: '물속 100 cm³ 물덩이가 있던 자리에 같은 부피의 쇠구슬을 대신 넣었더니 쇠구슬이 가라앉았다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '쇠구슬은 모양이 둥글어서 물이 아래에서 받쳐 주는 면이 줄어들어서',
        '받치는 힘은 같은데 쇠구슬이 더 무거워 당기는 힘이 커서',
        '쇠구슬은 중력을 받지만 물덩이는 중력을 받지 않아서',
        '쇠구슬이 있으면 받치는 힘이 두 배가 되어 눌려 내려가서',
      ],
      correctIndex: 1,
      why: '같은 자리의 받치는 힘은 변함이 없다. 쇠구슬의 중력이 더 커서 아래로 내려간다. 물덩이도 중력을 받는다. 그래서 받치는 힘이 있는 것이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-21',
      question: '알루미늄(2.7 g/cm³) 조각의 질량이 135 g이다. 이 조각과 부피가 같은 구리(9.0 g/cm³) 조각의 질량은?',
      choices: [
        '40.5 g',
        '364.5 g',
        '1215 g',
        '450 g',
      ],
      correctIndex: 3,
      why: '같은 부피로 비교려면 먼저 부피부터 구한다. 알루미늄은 135÷2.7=50 cm³이고, 구리 50 cm³의 질량은 9.0×50=450 g이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-22',
      question: '어떤 금속 조각의 질량이 38.6 g, 부피가 2.0 cm³였다. 이 조각을 금(19.3 g/cm³)이라고 해도 되는지에 대한 설명으로 가장 알맞은 것은?',
      choices: [
        '밀도가 금과 같아 금일 가능성은 크지만 밀도만으로 단정하지는 못한다',
        '밀도가 금과 같으므로 다른 확인 없이 반드시 금이라고 해도 된다',
        '밀도는 조각의 크기에 따라 달라지므로 어떤 금속인지 가릴 수 없다',
        '밀도가 19.3으로 너무 커서 금이 아닌 다른 금속이라고 보아야 한다',
      ],
      correctIndex: 0,
      why: '38.6÷2.0=19.3 g/cm³로 금과 같다. 다만 텅스텐도 약 19.3이라 밀도가 같은 다른 물질이 있을 수 있어 다른 성질도 확인해야 한다.',
    ),
    SciencePredictItem(
      id: 'P-FL-01-P-23',
      question: '어떤 물질로 만든 세 조각을 재어 표에 적었다. 이 물질에 대해 옳게 말한 것은?',
      tables: [
        ScienceTheoryTable(
          headers: ['조각', '질량(g)', '부피(cm³)'],
          rows: [
            ['조각(가)', '8', '10'],
            ['조각(나)', '16', '20'],
            ['조각(다)', '24', '30'],
          ],
        ),
      ],
      choices: [
        '부피가 커질수록 밀도도 함께 커진다',
        '밀도가 0.8 g/cm³로 일정하며, 물에 넣으면 뜰 것이다',
        '질량이 커질수록 밀도도 함께 커진다',
        '밀도가 0.8 g/cm³로 일정하며, 물에 넣으면 가라앉을 것이다',
      ],
      correctIndex: 1,
      why: '8÷10, 16÷20, 24÷30이 모두 0.8이므로 밀도는 0.8 g/cm³로 일정하다. 0.8은 물의 1.0보다 작아 같은 부피에서 물보다 가벼우니 뜬다.',
    ),
  ];

  static const List<SciencePredictItem> pressure = [
    SciencePredictItem(
      id: 'P-FL-02-P-1',
      question: '압력에 가까운 말은?',
      choices: [
        '면적에 수직인 힘, 같은 힘을 면적으로 나눈 세기',
        '질량의 다른 이름',
        '온도의 다른 이름',
        '부피의 다른 이름',
      ],
      correctIndex: 0,
      why: '찌르는 세기. 스치는 손은 압력이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-2',
      question: '같은 힘으로 닿는 면적이 반이 되면 압력은?',
      choices: ['두 배가 된다', '반도 된다', '그대로다', '0이 된다'],
      correctIndex: 0,
      why: '면적이 나눠 먹는다. 좁을수록 한 칸이 세다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-3',
      question: '같은 망치로 못과 널빤지를 칠 때, 나무가 더 잘 들어가는 쪽은?',
      choices: [
        '끝이 좁은 못. 압력이 커서',
        '넓은 널빤지. 힘이 더 커서',
        '둘 다 같다. 힘이 같으니까',
        '널빤지가 더 무거워서',
      ],
      correctIndex: 0,
      why: '힘은 같아도 면적이 좁으면 압력이 크다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-4',
      question: '기체 압력을 입자로 말하면?',
      choices: [
        '입자가 벽에 부딪혀 미는 힘',
        '입자의 색깔이 벽을 칠하는 손',
        '기체가 한 방향으로만 흘러 아래만 누르는 손',
        '면적이 넓을수록 한 칸이 더 세지는 손',
      ],
      correctIndex: 0,
      why: '눈에 안 보여도 벽이 맞는 횟수와 세기가 압력이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-5',
      question: '닫힌 공 안의 기체 압력 방향으로 알맞은 것은?',
      choices: [
        '사방. 위·아래·옆의 벽이 모두 맞는다',
        '아래만',
        '위만',
        '중력과 같은 한 줄만',
      ],
      correctIndex: 0,
      why: '입자는 한 방향으로만 가지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-6',
      question: '축구공에 공기를 더 넣으면(온도가 비슷할 때) 단단해지는 까닭은?',
      choices: [
        '입자 수가 늘어 벽 충돌이 잦아져 압력이 커져서',
        '공의 칸이 무한대로 커져서',
        '입자 수는 그대로인데 온도만 내려서',
        '면적이 넓어져 한 칸이 약해져서',
      ],
      correctIndex: 0,
      why: '같은 칸에 공기가 더 많다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-7',
      question: '눈 위에서 발끝으로 서면 푹 들어가고 누우면 덜 빠지는 까닭은?',
      choices: [
        '같은 몸무게라도 닿는 면적이 좁으면 압력이 커서',
        '누우면 힘이 사라져서',
        '발끝이 널빤지보다 넓어서',
        '눈의 입자가 벽을 안 쳐서',
      ],
      correctIndex: 0,
      why: '못과 널빤지와 같은 이야기.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-8',
      question: '미는 힘만 커지고 면적은 그대로이면 압력은?',
      choices: ['커진다', '반드시 0', '반드시 반', '면적이 된다'],
      correctIndex: 0,
      why: '힘↑ 압력↑. 면적↓일 때도 압력↑.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-9',
      question: '바닥에 100 N을 넓이 0.02 m²에 고르게 준다. 압력은?',
      choices: ['5000 Pa', '2 Pa', '50 Pa', '98 Pa'],
      correctIndex: 0,
      why: '뜻을 숫자로 읽으면 힘÷면적. 100÷0.02=5000 Pa. 곱하면 2로 틀린다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-10',
      question: '같은 100 N을 주는데 닿는 넓이가 0.02 m²에서 0.01 m²로 줄었다. 압력은?',
      choices: ['10000 Pa', '5000 Pa', '2500 Pa', '100 Pa'],
      correctIndex: 0,
      why: '넓이가 절반이면 압력은 두 배.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-11',
      question: '은설이 같은 힘으로 손바닥과 손가락 끝으로 책상을 누른다. 더 아픈 쪽은?',
      choices: [
        '손바닥. 면적이 넓어서',
        '손가락 끝. 닿는 자리가 좁아 압력이 커서',
        '둘 다 같다. 힘이 같으니까',
        '질량이 큰 쪽',
      ],
      correctIndex: 1,
      why: '미는 힘이 같아도 좁으면 그 자리가 더 세게 느낀다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-12',
      question: '손을 비스듬히 스쳐 책상을 문지르는 장면은?',
      choices: [
        '압력이다. 힘이 있으니까',
        '기체 충돌과 같다',
        '면적에 수직이 아니라서 압력이 아니다',
        '비열의 정의다',
      ],
      correctIndex: 2,
      why: '압력의 방향은 면적에 수직이다. 스치는 손은 빼라.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-13',
      question: '풍선이 빵빵한 까닭에 가까운 입자 말은?',
      choices: [
        '고무가 마법이라서',
        '안의 입자가 벽을 치기 때문',
        '고무가 스스로 공기를 만들어서',
        '바깥 공기가 안으로 못 들어와서 압력이 0이라서',
      ],
      correctIndex: 1,
      why: '눈에 안 보여도 입자가 벽에 부딪혀 되민다. 그 느낌이 기체 압력이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-14',
      question: '닫힌 빈 병에 가까운 말은?',
      choices: [
        '공기로 차 있다. 입자가 벽을 친다',
        '진짜 비어 압력이 없다',
        '전류가 흐른다',
        '질량이 무한대다',
      ],
      correctIndex: 0,
      why: '빈 병도 공기로 차 있다. 기체 압력의 입구다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-15',
      question: '물속 비닐봉지가 오므라드는 장면에 가까운 것은?',
      choices: [
        '위만 눌러서',
        '봉지의 질량이 0이라서',
        '그 자리의 유체가 사방을 눌러서',
        '샤를처럼 온도가 올라서',
      ],
      correctIndex: 2,
      why: '기체·액체 압력은 한 쪽이 아니다. 그 자리의 벽이 맞는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-16',
      question: '압력에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '면적에 수직인 힘의 세기이다',
        '힘↑·면적↓이면 압력↑이다',
        '기체는 입자 충돌로 벽을 민다',
        '온도를 붙잡은 부피·압력 시소와 같은 말이다',
      ],
      correctIndex: 3,
      why: '보일 시소는 다른 개념이다. 오늘은 못과 축구공이 왜 다른지다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-17',
      question: '축구공이 단단해진 이유를 온도를 올린 탓으로만 읽으면?',
      choices: [
        '맞는 해석이다',
        '이웃 샤를 쪽으로 샌 말이다. 오늘은 같은 칸에 입자 수가 늘었는지다',
        '보일 법칙의 곱셈이다',
        '비열 계산이다',
      ],
      correctIndex: 1,
      why: '펌프질은 공기를 더 넣는 장면이다. 데우는 이야기는 샤를 법칙이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-18',
      question: '같은 힘을 넓은 널빤지에 주면 나무가 거의 안 들어가는 까닭은?',
      choices: [
        '힘이 사라져서',
        '면적이 나눠 먹어 한 칸이 약해져서',
        '온도가 낮아서',
        '못 끝보다 압력이 커서',
      ],
      correctIndex: 1,
      why: '힘이 사라진 게 아니다. 넓으면 압력이 작다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-19',
      question: '닫힌 상자 안 기체 압력이 ‘아래만’이라는 말에 가까운 평가는?',
      choices: [
        '맞다. 중력과 한 줄이라서',
        '맞다. 액체와 같다',
        '틀리다. 입자는 사방으로 날아 위·옆도 맞는다',
        '비열의 정의다',
      ],
      correctIndex: 2,
      why: '공은 사방으로 팽팽하다. 한 방향만 남기지 마라.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-20',
      question: '바람 빠진 축구공에 가까운 입자 말은?',
      choices: [
        '칸은 비슷한데 입자 수가 줄어 충돌이 드물어진다',
        '부피가 무한대가 된다',
        '중력이 꺼진다',
        '온도가 반드시 0이다',
      ],
      correctIndex: 0,
      why: '입자 수↓ → 충돌↓ → 압력↓. 빵빵한 공의 반대 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-21',
      question: '깊을수록 커지는 액체 압력을 기체 충돌과 한 말로 두면?',
      choices: [
        '정확한 요약이다',
        '이웃을 끌어온 거야. 오늘은 기체가 벽에 부딪히는 일부터 봐',
        '보일 법칙의 정의다',
        '비열의 정의다',
      ],
      correctIndex: 1,
      why: '액체의 깊이 압력은 이웃이야. 사방 충돌이랑 한 말로 보면 안 돼.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-22',
      question: '같은 몸무게로 눈 위에 누우면 덜 빠지는 까닭은?',
      choices: [
        '눈이 단단해져서',
        '발이 사라져서',
        '닿는 면적이 넓어 압력이 작아져서',
        '눈이 전류를 흘려서',
      ],
      correctIndex: 2,
      why: '발끝으로 서면 좁아 푹 들어간다. 못과 널빤지와 같다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-23',
      question: '바닥에 50 N을 넓이 0.01 m²에 고르게 준다. 압력은?',
      choices: [
        '5 Pa',
        '50 Pa',
        '500 Pa',
        '5000 Pa',
      ],
      correctIndex: 3,
      why: '힘÷면적. 50÷0.01=5000 Pa. 곱하면 0.5 쪽으로 흐른다.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-24',
      question: '같은 넓이 0.05 m²에 힘을 20 N에서 40 N으로 늘리면 압력은?',
      choices: [
        '그대로다',
        '두 배가 된다',
        '반이 된다',
        '0이 된다',
      ],
      correctIndex: 1,
      why: '면적이 그대로면 힘↑ 압력↑. 20÷0.05=400 Pa, 40÷0.05=800 Pa.',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-25',
      question: '같은 힘으로 뾰족한 못 끝과 넓은 널빤지를 나무에 눌렀다. 못 끝이 나무에 잘 들어가는 까닭은?',
      choices: [
        '같은 힘을 좁은 끝에 모아 압력이 커서',
        '힘이 더 커서',
        '면적이 넓어서',
        '온도가 낮아서',
      ],
      correctIndex: 0,
      why: '못은 면적이 작다. 힘이 같아도 면적이 작으면 압력이 크다.',
      whyPoints:
          '못: 면적 작음 → 압력 큼\n'
          '널빤지: 면적 큼 → 압력 작음',
    ),
    SciencePredictItem(
      id: 'P-FL-02-P-26',
      question: '같은 힘으로 눌렀을 때 넓은 널빤지가 나무에 잘 안 들어가는 까닭은?',
      choices: [
        '힘이 사라져서',
        '같은 힘을 넓은 면에 나눠 압력이 작아서',
        '못보다 힘이 약해서',
        '온도가 낮아서',
      ],
      correctIndex: 1,
      why: '널빤지는 면적이 넓다. 힘이 사라진 게 아니다.',
      whyPoints:
          '못: 면적 작음 → 압력 큼\n'
          '널빤지: 면적 큼 → 압력 작음',
    ),
  ];

  static const List<SciencePredictItem> buoyancy = [
    SciencePredictItem(
      id: 'P-FL-03-P-1',
      question: '부력을 가장 알맞게 설명한 것은?',
      choices: [
        '물속에서 물체가 지닌 질량을 줄여 가볍게 만드는 힘',
        '지구가 물체를 물속의 아래쪽으로 끌어당기는 힘의 크기',
        '물 같은 액체가 잠긴 물체를 위로 밀어 올리는 힘',
        '공기가 물체를 위에서 아래로 눌러 물속에 밀어 넣는 힘',
      ],
      correctIndex: 2,
      why: '물속에서 몸이 가벼워지는 것은 물이 위로 밀어 주는 힘 때문이다. 이 힘의 이름이 부력이다. 그것은 중력이다. 부력은 그에 맞서 위로 미는 힘이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-2',
      question: '수만 톤짜리 쇠배는 물에 뜨는데, 손톱만 한 쇠못은 물에 던지면 가라앉는다. 이 수수께끼에서 알 수 있는 것으로 가장 알맞은 것은?',
      choices: [
        '쇠못처럼 물에 가라앉는 물체는 물이 주는 부력을 조금도 받지 못한다',
        '쇠못은 너무 작아서 물이 위로 밀어 올리는 힘이 거의 생기지 않는다',
        '같은 쇠로 만든 물체는 크기와 모양이 달라도 늘 같은 결과가 나온다',
        '무거워도 물에 뜨는 물체가 있고 가벼워도 가라앉는 물체가 있다',
      ],
      correctIndex: 3,
      why: '쇠배는 무거워도 뜨고 쇠못은 가벼워도 가라앉는다. 이 두 사례로 무게와 결과가 곧바로 이어지지 않음을 알 수 있다. 가라앉는 물체도 부력을 받는다. 중력보다 작을 뿐이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-3',
      question: '가만히 있는 물에 잠긴 물체가 받는 부력의 방향은?',
      choices: [
        '가장 가까운 벽 쪽의 옆 방향',
        '물체 둘레의 사방으로 향하는 방향',
        '물체의 움직임과 상관없이 늘 위쪽',
        '물체 크기에 따라 달라지는 방향',
      ],
      correctIndex: 2,
      why: '가만히 있는 물에서 부력은 물체의 움직임과 상관없이 위쪽이다. 물이 아래 면을 더 세게 밀기 때문이다. 수평 방향 힘은 서로 상쇄되고 부력은 위쪽이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-4',
      question: '물속에서 몸이 가벼워진 느낌이 드는 까닭으로 가장 알맞은 것은?',
      choices: [
        '물속에서는 몸을 이루는 물질의 질량이 줄어들어 가벼워진 것이어서',
        '물이 몸을 사방에서 똑같이 눌러 모든 힘이 서로 상쇄되어서',
        '물속에서는 몸을 느끼는 감각이 둔해져서 가볍다고 느낄 뿐이어서',
        '중력은 그대로이지만 위쪽을 향한 부력이 몸을 받쳐 주고 있어서',
      ],
      correctIndex: 3,
      why: '몸에 중력과 부력이 함께 작용해 아래로 남는 힘이 줄어든다. 그래서 가벼운 느낌이 든다. 질량은 변하지 않는다. 위로 미는 힘이 더해질 뿐이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-5',
      question: '용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?',
      tables: [
        ScienceTheoryTable(
          headers: ['장면', '저울 눈금(N)'],
          rows: [
            ['공기 중', '5'],
            ['물속에 완전히 잠겼을 때', '3'],
          ],
        ),
      ],
      choices: [
        '3 N',
        '2 N',
        '8 N',
        '5 N',
      ],
      correctIndex: 1,
      why: '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 5−3=2이므로 부력은 2 N이다. 눈금이 줄어든 만큼이 부력이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-6',
      question: '빈 페트병의 뚜껑을 닫고 물에 눌러 넣었다. 병이 물속으로 더 많이 잠길수록 손이 더 힘들어지는 까닭으로 알맞은 것은?',
      choices: [
        '병이 잠길수록 병 자체의 질량이 늘어나 중력이 점점 커지기 때문이다',
        '잠기는 부분이 늘어 밀어낸 물이 많아져 부력이 커지기 때문이다',
        '깊은 곳일수록 지구가 병을 더 세게 끌어당겨 아래로 누르기 때문이다',
        '병 속의 공기가 물에 녹아들어 병이 점점 무거워지기 때문이다',
      ],
      correctIndex: 1,
      why: '손은 부력에 맞서 병을 눌러야 한다. 잠긴 부분이 커질수록 밀어낸 물이 많아져 부력이 커지므로 더 큰 힘이 든다. 완전히 잠기면 부력은 더 커지지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-7',
      question: '물속에 눈에 보이지 않는 경계로 둘러싼 물덩이를 생각하면, 이 물덩이는 가라앉지도 떠오르지도 않고 가만히 있다. 그 까닭으로 알맞은 것은?',
      choices: [
        '주변의 물이 물덩이를 위로 밀지 않고 옆에서만 눌러 잡고 있어서',
        '물덩이가 가벼워서 주변의 물이 아래로 눌러도 못 움직여서',
        '물덩이 주변의 물이 모두 정지해 있어서 아무 힘도 작용하지 않아서',
        '아래로 당기는 중력과 주변 물이 위로 받치는 힘이 서로 맞서서',
      ],
      correctIndex: 3,
      why: '두 힘의 크기가 같고 방향이 반대다. 합치면 0이라 물덩이는 움직이지 않는다. 가볍고 무거움이 아니라 두 힘의 균형이 이유다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-8',
      question: '물속에 완전히 잠긴 물체가 받는 부력의 크기와 같은 것은?',
      choices: [
        '물체가 담긴 그릇 속 물 전체의 무게',
        '물에 넣기 전 공기 중에서 잰 물체의 질량',
        '물체의 무게에 밀어낸 물의 무게를 더한 값',
        '물체의 부피와 같은 부피의 물덩이의 무게',
      ],
      correctIndex: 3,
      why: '부력은 물체의 부피만큼의 물이 지닌 무게와 같다. 물체가 무거운지는 상관없다. 밀어낸 물만 본다. 그릇 전체가 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-9',
      question: '물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?',
      tables: [
        ScienceTheoryTable(
          headers: ['힘', '방향', '크기(N)'],
          rows: [
            ['중력', '아래쪽', '5'],
            ['부력', '위쪽', '3'],
          ],
        ),
      ],
      choices: [
        '아래로 가라앉으며, 합친 힘은 아래쪽 8 N이다',
        '그 자리에 머물며, 합친 힘은 0 N이다',
        '위로 떠오르며, 합친 힘은 위쪽 2 N이다',
        '아래로 가라앉으며, 합친 힘은 아래쪽 2 N이다',
      ],
      correctIndex: 3,
      why: '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 2 N만 남는다. 남는 힘이 아래쪽이라 물체는 아래로 가라앉는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-10',
      question: '물속에 잠긴 물체를 가만히 놓았더니 물 위로 떠올랐다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '물체의 모양이 길쭉해서 물이 아래에서만 받치기 때문에',
        '같은 자리의 물덩이보다 물체가 가벼워 받치는 힘이 남아서',
        '물체 안의 공기가 물을 아래로 밀어내서 가벼워져서',
        '수면이 물체를 위에서 끌어당기는 힘이 작용해서',
      ],
      correctIndex: 1,
      why: '같은 자리의 받치는 힘은 물덩이일 때와 같다. 물체가 가벼우니 위로 힘이 남아 뜬다. 물체의 밀도가 작은 것이 이유다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-11',
      question: '코르크(0.2 g/cm³) 재질의 작은 물체를 물(1.0 g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?',
      choices: [
        '물 위로 떠오른다',
        '질량을 알아야 판단할 수 있다',
        '바닥까지 가라앉는다',
        '물속 중간에 머문다',
      ],
      correctIndex: 0,
      why: '뜨고 가라앉음은 밀도를 비교하여 안다. 코르크의 밀도 0.2가 물의 1.0보다 작아 같은 부피의 물보다 가볍다. 부력이 중력보다 커서 뜬다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-12',
      question: '물속 바닥에 가라앉아 있는 돌에 대한 설명으로 알맞은 것은?',
      choices: [
        '바닥이 돌을 받쳐 주는 힘이 곧 부력이므로 부력은 바닥이 주는 힘이다',
        '물속에서 돌이 가볍게 느껴지는 것은 느낌일 뿐 위로 미는 힘은 없다',
        '위로 미는 부력이 있지만 돌의 무게보다 작아서 가라앉은 것이다',
        '돌이 무거워 물을 밀어내지 못하므로 부력이 생기지 않는다',
      ],
      correctIndex: 2,
      why: '부력이 무게보다 작으면 가라앉는다. 부력이 없는 것이 아니라 작을 뿐이다. 돌이 있는 자리의 물은 밀려난다. 무게와 상관없다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-13',
      question: '쇠로 만든 커다란 배가 물에 뜨는 까닭으로 가장 알맞은 것은?',
      choices: [
        '배 속의 공기가 쇠를 위로 밀어 올려 주어 쇠가 가라앉지 않아서',
        '배 속이 대부분 공기로 차 있어서 같은 부피의 물보다 가벼워서',
        '배 밑바닥이 물을 빨아들이며 위로 끌어올리는 힘이 있어서',
        '엔진이 물을 계속 아래로 밀어내며 배를 위로 띄우기 때문에',
      ],
      correctIndex: 1,
      why: '쇠 벽 안쪽이 빈 공간이라 전체 질량에 비해 부피가 아주 크다. 그래서 평균 밀도가 물보다 작다. 배는 물을 빨아들이지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-14',
      question: '알루미늄 호일 한 장을 꼭 뭉쳐 물에 넣으면 가라앉고, 같은 호일로 그릇 모양을 만들어 올리면 뜬다. 달라진 점으로 알맞은 것은?',
      choices: [
        '호일을 펼치면서 호일의 질량이 줄어들어 중력이 작아졌기 때문이다',
        '그릇 모양이 되면서 호일이 물에 뜨는 다른 물질로 바뀌었기 때문이다',
        '펼친 모양이 물을 더 많이 밀어내 부력이 호일의 무게와 같아졌다',
        '그릇 모양이 되면 물이 호일을 위에서 누르는 힘이 모두 사라진다',
      ],
      correctIndex: 2,
      why: '질량과 재질은 그대로다. 그릇 모양은 같은 호일로도 훨씬 많은 물을 밀어낼 수 있어 부력이 커지고, 그것이 호일의 무게와 같아지면 뜬다. 평균 밀도가 작아진 것이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-15',
      question: '잠수함이 물속으로 가라앉으려고 할 때 하는 일로 알맞은 것은?',
      choices: [
        '선체 전체를 부풀려 몸체의 부피를 크게 늘려 놓는다',
        '탱크의 물을 압축 공기로 내보내 몸체를 가볍게 만든다',
        '중력이 약한 더 깊은 곳으로 먼저 이동해 놓고 내려간다',
        '물탱크를 채워 같은 부피의 바닷물보다 더 무겁게 만든다',
      ],
      correctIndex: 3,
      why: '같은 부피의 바닷물보다 무거워지면 부력보다 중력이 커진다. 부피는 그대로이고 무게만 늘었다. 탱크를 비우면 가벼워져 떠오른다. 가라앉으려면 채워야 한다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-16',
      question: '사해에서는 수영을 못 해도 몸이 물 위에 쉽게 뜬다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '사해 물의 밀도(약 1.2)가 몸보다 커서 몸이 가라앉지 않아서',
        '소금이 피부를 통해 몸속으로 들어가 몸의 밀도가 크게 작아져서',
        '사해에서는 지구의 중력이 약해서 몸이 가볍게 느껴져서',
        '사해는 물이 얕아서 물 아래 바닥이 몸을 받쳐 주기 때문에',
      ],
      correctIndex: 0,
      why: '몸의 밀도는 물과 비슷하다. 사해 물이 더 무거우니 부력이 몸의 무게를 넘어 떠오른다. 사해라고 중력이 약하지 않다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-17',
      question: '물에 떠 있는 배에 짐을 더 실었더니 배가 조금 더 잠겼다. 그 까닭으로 가장 알맞은 것은?',
      choices: [
        '짐이 늘어난 만큼 중력이 더 세져 부력을 이겨 버려서',
        '배가 무거워지면 물이 배를 아래로 누르는 힘이 커지기 때문에',
        '배가 이미 가라앉기 시작한 것이라 곧 완전히 잠기게 되어서',
        '무게가 늘어난 만큼 부력도 커져야 해서 잠기는 부분이 늘어서',
      ],
      correctIndex: 3,
      why: '부력은 밀어낸 물의 무게다. 잠기는 부분이 늘어야 부력이 커져 늘어난 무게와 같아진다. 물이 아래로 누르는 힘이 커지는 것이 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-18',
      question: '맹물에 소금을 조금씩 녹이자 바닥에 있던 달걀이 떠올라 컵 중간에 멈춰 떠 있다. 이때 달걀이 받는 힘에 대한 설명으로 알맞은 것은?',
      choices: [
        '달걀의 무게와 위로 받치는 부력이 같아 서로 맞서고 있다',
        '부력은 사라지고 중력만 남아 달걀이 아주 천천히 가라앉는 중이다',
        '부력이 중력보다 더 커서 달걀이 계속 위쪽으로 올라가는 중이다',
        '소금물이 달걀을 옆에서 세게 눌러 달걀이 움직이지 못하고 있다',
      ],
      correctIndex: 0,
      why: '움직이지 않으니 아래로 당기는 중력과 위로 미는 부력이 같다. 소금물의 밀도가 달걀과 같아졌다는 뜻이다. 소금을 더 녹이면 밀도가 커져 달걀이 위로 올라간다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-19',
      question: '빙산은 바다에 떠 있지만 보이는 부분은 일부이고 대부분이 물속에 잠겨 있다. 그 까닭으로 알맞은 것은? (얼음 약 0.92 g/cm³, 바닷물 약 1.1 g/cm³)',
      choices: [
        '얼음은 물속에서 위로 밀려 올라가므로 위쪽 일부만 남기 때문이다',
        '얼음은 바닷물보다 무거워 대부분 가라앉다가 위쪽만 남은 것이다',
        '얼음은 바닷물과 밀도가 같아서 어느 깊이에서나 머물기 때문이다',
        '얼음이 바닷물보다 조금만 가벼워서 대부분이 잠겨야 뜰 수 있기 때문이다',
      ],
      correctIndex: 3,
      why: '뜬 얼음은 부력이 무게와 같아야 하고, 부력은 잠긴 부분이 밀어낸 물의 무게다. 얼음의 밀도가 바닷물의 밀도에 가까워서 부피의 대부분이 잠겨야 한다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-20',
      question: '공을 물속에 완전히 잠기게 한 뒤 더 깊이 내려 보냈다. 공이 받는 부력은?',
      choices: [
        '깊어질수록 작아진다. 깊은 곳은 중력이 약해지기 때문이다',
        '달라지지 않는다. 같은 부피의 물덩이 무게는 깊이가 달라도 같다',
        '깊어질수록 작아진다. 위에서 눌러서 위로 밀지 못하기 때문이다',
        '깊어질수록 사라진다. 공이 물속 깊이 들어가면 부력이 없어진다',
      ],
      correctIndex: 1,
      why: '깊은 곳이든 얕은 곳이든 공의 부피만큼의 물이 지닌 무게는 같다. 그래서 부력도 같다. 깊이 몇 m로 중력은 달라지지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-21',
      question: '물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?',
      tables: [
        ScienceTheoryTable(
          headers: ['물체', '부피(cm³)', '질량(g)'],
          rows: [
            ['A', '50', '400'],
            ['B', '100', '100'],
          ],
        ),
      ],
      choices: [
        '표만으로는 알 수 없다',
        'A가 더 크다',
        'B가 더 크다',
        '두 물체가 같다',
      ],
      correctIndex: 2,
      why: '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 B의 부력이 더 크다. 질량은 상관없다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-22',
      question: '얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 790 g, 속 빈 부분까지 합친 전체 부피가 1000 cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?',
      choices: [
        '바닥까지 가라앉는다',
        '물속 중간에 머문다',
        '물 위에 떠오른다',
        '그릇 속을 알아야 판단할 수 있다',
      ],
      correctIndex: 2,
      why: '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. 790÷1000=0.79 g/cm³이고 물의 1.0보다 작아 같은 부피의 물보다 가벼우니 뜬다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-23',
      question: '같은 질량의 왕관과 순금 덩어리를 각각 물이 가득 찬 그릇에 넣어 넘친 물을 모았더니 왕관 쪽에서 물이 더 많이 넘쳤다. 이에 대한 설명으로 알맞은 것은?',
      choices: [
        '왕관의 밀도가 순금보다 커서 같은 질량인데도 물이 더 많이 넘쳤다',
        '왕관의 부피가 더 커서 밀도가 작으니 다른 금속이 섞였을 수 있다',
        '질량이 같으면 밀어내는 물의 양도 같아야 하므로 왕관은 순금이다',
        '왕관 속에 물이 더 많이 스며들어 그릇에서 넘치는 물이 늘어났다',
      ],
      correctIndex: 1,
      why: '넘친 물의 부피는 물체가 밀어낸 물, 곧 물체의 부피와 같다. 질량이 같은데 부피가 큰 왕관은 밀도(질량÷부피)가 순금보다 작으니 가벼운 금속이 섞였을 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-FL-03-P-24',
      question: '열기구가 하늘로 떠오르는 까닭으로 가장 알맞은 것은?',
      choices: [
        '데운 공기가 퍼져 전체의 평균 밀도가 바깥 공기보다 작아져서',
        '열을 받으면 풍선 속 공기에 작용하는 중력이 사라지기 때문에',
        '데운 공기는 위로 올라가려는 성질이 있어 풍선을 끌고 올라가기 때문에',
        '공기는 물과 달라서 물체를 위로 밀어 올리는 힘을 전혀 주지 않아서',
      ],
      correctIndex: 0,
      why: '데운 공기는 같은 부피 안의 양이 줄어 가벼워진다. 열기구 전체가 바깥 공기보다 가벼워져 뜬다. 공기도 물체를 위로 밀지만, 보통은 작아서 느끼지 못한다.',
    ),
  ];
  static const List<SciencePredictItem> gas = [
    SciencePredictItem(
      id: 'P-FL-04-P-1',
      question: '주사기 끝을 막고 피스톤을 누르면(온도가 비슷할 때)?',
      choices: [
        '칸이 줄고 벽 충돌이 잦아져 압력이 커진다',
        '입자 수가 늘어난다',
        '온도가 반드시 두 배가 된다',
        '질량이 0이 된다',
      ],
      correctIndex: 0,
      why: '같은 공기가 좁은 방에 갇힌다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-2',
      question: '온도를 붙잡았을 때 기체의 부피와 압력은?',
      choices: [
        '시소처럼 반대. 칸이 줄면 압력이 커진다',
        '항상 같이 커지기만 한다',
        '질량과 같은 말이다',
        '전류와 같은 말이다',
      ],
      correctIndex: 0,
      why: '보일. 전제는 온도가 일정한 것이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-3',
      question: '과자봉지를 산에 가져가면 부풀어 보이는 까닭은?',
      choices: [
        '바깥 압력이 약해져 안이 상대적으로 더 밀어서',
        '과자가 공기를 새로 만들어서',
        '산이 온도를 0으로 내려서',
        '입자 수가 산에 올라가며 늘어나서',
      ],
      correctIndex: 0,
      why: '안의 공기가 갑자기 늘어난 게 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-4',
      question: '잠수부가 깊은 곳에서 내뿜은 기포가 위로 가며 커지는 까닭은?',
      choices: [
        '바깥 압력이 작아져 기포 칸이 넓어져서',
        '물이 기포의 입자 수를 늘려서',
        '깊은 곳일수록 온도가 반드시 0이라서',
        '기포가 샤를처럼 압력을 붙잡아서',
      ],
      correctIndex: 0,
      why: '깊은 곳일수록 바깥이 세게 눌러 칸이 작았다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-5',
      question: '공기침대를 무릎으로 누르면 그 자리가 단단해지는 입자 말은?',
      choices: [
        '칸이 줄어 같은 입자가 벽을 더 자주 친다',
        '입자 수가 늘어난다',
        '온도가 반드시 올라서 샤를이 된다',
        '면적이 넓어져 압력이 사라진다',
      ],
      correctIndex: 0,
      why: '쥐면 더 밀어 준다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-6',
      question: '헬륨 풍선이 높이 올라가며 커 보이는 장면에 가까운 것은?',
      choices: [
        '바깥 압력이 약해져 안이 밀어 부피가 커진다',
        '헬륨의 질량이 늘어난다',
        '풍선이 전류를 만든다',
        '온도가 반드시 0이다',
      ],
      correctIndex: 0,
      why: '산 과자봉지와 같은 시소.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-7',
      question: '보일 법칙의 전제로 알맞은 것은?',
      choices: [
        '온도가 일정하다',
        '압력이 일정하다',
        '입자 수가 늘었다',
        '부피가 무한대다',
      ],
      correctIndex: 0,
      why: '압력을 붙잡는 쪽은 샤를이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-8',
      question: '온도가 일정할 때 주사기 속 공기를 꾹 누르면 압력이 커지는 까닭은?',
      choices: [
        '공기 입자의 수가 늘어나서',
        '좁아진 공간에서 입자가 벽에 더 자주 부딪혀서',
        '입자 하나하나가 커져서',
        '입자가 더 빨리 움직여서',
      ],
      correctIndex: 1,
      why: '입자의 수와 속력은 그대로인데 공간이 좁아지면 같은 벽에 부딪히는 횟수가 늘어난다. 그래서 벽을 미는 힘, 곧 압력이 커진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-9',
      question: '주사기 끝을 막고 피스톤만 밀 때 그대로인 것은?',
      choices: [
        '칸의 크기',
        '안의 공기 덩어리와 거의 온도',
        '벽이 맞는 횟수',
        '압력',
      ],
      correctIndex: 1,
      why: '도망가지 못하고 온도도 거의 그대로다. 바뀌는 것은 칸과 충돌이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-10',
      question: '같은 입자가 넓은 방으로 가면(온도가 비슷할 때) 압력은?',
      choices: [
        '커진다. 충돌이 잦아져서',
        '입자 수가 늘어난다',
        '작아진다. 충돌이 드물어져서',
        '온도가 반드시 두 배가 된다',
      ],
      correctIndex: 2,
      why: '칸을 늘리면 시소의 반대쪽이다. 부피↑ 압력↓.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-11',
      question: '좁은 방에 같은 아이들이 같은 빠르기로 뛰면 벽에 더 자주 부딪힌다. 이 비유가 가리키는 것은?',
      choices: [
        '샤를. 압력을 붙잡는다',
        '비열. 물이 잘 안 변한다',
        '복사. 공간을 건넌다',
        '보일. 칸이 줄면 충돌이 잦아 압력이 커진다',
      ],
      correctIndex: 3,
      why: '뛰는 빠르기는 비슷하다. 온도를 붙잡은 채 방만 좁힌다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-12',
      question: '산에서 과자봉지가 부푸는 것을 ‘안의 공기가 늘어났다’고 하면?',
      choices: [
        '틀린 말에 가깝다. 바깥 압력이 약해진 것이다',
        '맞다. 입자 수가 늘었다',
        '맞다. 과자가 질량을 늘렸다',
        '샤를의 정의다',
      ],
      correctIndex: 0,
      why: '안은 거의 그대로다. 바깥이 약해져 안이 상대적으로 더 민다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-13',
      question: '깊은 물속 기포가 작은 까닭은?',
      choices: [
        '물이 기포의 질량을 늘려서',
        '바깥 압력이 커서 칸이 줄어 있어서',
        '온도가 0이라서',
        '전류가 흘러서',
      ],
      correctIndex: 1,
      why: '깊이 내려가면 바깥이 세다. 위로 가며 커지는 반대 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-14',
      question: '풍선을 따뜻한 물에 담가 부푸는 장면을 보일로 읽으면?',
      choices: [
        '맞다. 온도가 일정해서',
        '맞다. 칸을 쥐어서',
        '어색하다. 압력을 붙잡고 온도가 칸을 민 샤를 장면이다',
        '비열 계산이다',
      ],
      correctIndex: 2,
      why: '무엇을 붙잡았는지를 먼저 말해라. 데우면 샤를, 쥐면 보일.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-15',
      question: '주사기 끝을 막고 피스톤을 잡아당기면(온도가 비슷할 때)?',
      choices: [
        '입자 수가 늘어난다',
        '칸이 늘고 충돌이 드물어져 압력이 작아진다',
        '온도가 반드시 0이다',
        '질량이 0이 된다',
      ],
      correctIndex: 1,
      why: '누르기의 반대. 부피↑ 압력↓. 같은 공기가 넓은 방에 있다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-16',
      question: '보일 법칙에서 온도까지 같이 올리면?',
      choices: [
        '이야기가 샤를과 섞인다. 오늘은 온도를 붙잡는다',
        '핵심이 더 또렷해진다',
        'PV 곱 계산이 필요해진다',
        '비열이 0이 된다',
      ],
      correctIndex: 0,
      why: '전제를 빼먹으면 샤를 법칙과 한 말로 뭉개진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-17',
      question: '공기침대를 데워서 단단해진 것과 무릎으로 눌러 단단해진 것을 가르면?',
      choices: [
        '둘 다 보일',
        '둘 다 샤를',
        '데움은 온도 이야기, 누름은 칸이 줄어 충돌이 잦아진 보일',
        '둘 다 비열',
      ],
      correctIndex: 2,
      why: '쥐면 더 밀어 주는 기체가 보일이다. 데우면 전제가 바뀐다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-18',
      question: '온도가 일정할 때 압력이 작아지면 부피는?',
      choices: [
        '반드시 0',
        '커진다. 시소의 반대쪽',
        '질량이 된다',
        '전류가 된다',
      ],
      correctIndex: 1,
      why: '압력↓ 부피↑. 산 봉지·하늘 헬륨 풍선이 그 시소다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-19',
      question: '다음 중 보일 장면이 아닌 것은?',
      choices: [
        '끝을 막은 주사기를 누름',
        '산에 가져간 과자봉지',
        '따뜻한 물에 담근 풍선',
        '무릎으로 누른 공기침대',
      ],
      correctIndex: 2,
      why: '따뜻한 풍선은 샤를에 가깝다. 보일은 온도를 붙잡고 칸을 쥐거나 바깥 압력이 바뀌는 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-20',
      question: '피스톤을 눌러도 안의 입자 수는?',
      choices: [
        '늘어난다',
        '거의 그대로다. 끝이 막혀 도망가지 못해서',
        '0이 된다',
        '온도가 된다',
      ],
      correctIndex: 1,
      why: '같은 공기가 좁은 방에 갇힌다. 입자 수가 는 축구공 펌프와 구별하라.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-21',
      question: '이 시소에 붙인 이름이 보일인 이유로 알맞은 것은?',
      choices: [
        '압력이 일정해서',
        '온도가 일정할 때 압력과 부피가 반대로 가서',
        '비열이 커서',
        '복사가 없어서',
      ],
      correctIndex: 1,
      why: '반비례의 느낌.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-22',
      question: '높은 산에 올라가면 과자 봉지가 빵빵하게 부풀어요. 까닭은?',
      choices: [
        '봉지 속 공기 입자가 늘어서',
        '봉지 속이 더 뜨거워져서',
        '봉지가 얇아져서',
        '바깥에서 누르는 공기의 압력이 낮아져 속 공기가 더 팽창해서',
      ],
      correctIndex: 3,
      why: '높은 곳은 위에 있는 공기가 적어 바깥 압력이 낮다. 눌러 주는 힘이 약해진 만큼 속 공기의 부피가 커진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-23',
      question: '바깥이 세면 안 기체의 칸은?',
      choices: [
        '늘어난다',
        '입자 수가 늘어난다',
        '온도가 무한대가 된다',
        '줄어든다. 기포·공기침대가 그 장면이다',
      ],
      correctIndex: 3,
      why: '바깥이 세면 안이 줄어든다. 온도를 붙잡은 채 반대로 간다.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-24',
      question: '뚜껑이 움직이는 통을 데워 칸이 넓어지는 실험을 보일로 부르면?',
      choices: [
        '맞다. 부피가 커져서',
        '어색하다. 압력을 붙잡고 온도가 칸을 민 샤를이다',
        '맞다. 온도가 일정해서',
        '비열의 정의다',
      ],
      correctIndex: 1,
      why: '전제가 다르다. 온도를 붙잡으면 보일, 압력을 붙잡으면 샤를.',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-25',
      question: '압력을 세로축(결과 y)에 놓은 보일 법칙 그래프에서, 가로축(입력 x)이 나타내는 것은?',
      choices: [
        '부피',
        '온도',
        '입자 수',
        '비열',
      ],
      correctIndex: 0,
      why:
          '가로에서 칸의 크기를 고른 뒤, 점선을 따라 올라가 세로에서 압력을 읽는다. '
          '온도는 붙잡아 둔 전제라 축이 아니다.',
      whyPoints:
          '① 가로축에서 값을 고른다 (입력 x)\n'
          '② 그 자리에서 그래프까지 올라간다\n'
          '③ 세로축에서 결과를 읽는다 (출력 y)\n'
          '이 그래프 가로 = 부피, 세로 = 압력',
      imageAsset: 'assets/science/practice/boyle_pv_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-26',
      question: '점 A에서 가로가 1일 때, 세로(결과 y)는?',
      choices: ['4', '1', '2', '3'],
      correctIndex: 0,
      why:
          '가로 1에서 위로 올라가면 점 A, 왼쪽 세로를 읽으면 4다. '
          '칸이 좁으니 충돌이 잦아 압력이 크다.',
      whyPoints:
          '① 가로에서 1을 고른다\n'
          '② 점선을 따라 점 A까지 올라간다\n'
          '③ 세로를 읽으면 4\n'
          '곱을 계산하는 일이 아니라 x를 넣고 y를 읽는 일이다',
      imageAsset: 'assets/science/practice/boyle_pv_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-27',
      question: '점 B에서 가로가 2일 때, 세로(결과 y)는?',
      choices: ['4', '1', '2', '3'],
      correctIndex: 2,
      why:
          '가로 2에서 올라가면 점 B, 세로는 2다. '
          'A(가로 1, 세로 4)보다 칸이 넓어 충돌이 드물다.',
      whyPoints:
          '① 가로에서 2를 고른다\n'
          '② 점 B까지 올라간다\n'
          '③ 세로를 읽으면 2',
      imageAsset: 'assets/science/practice/boyle_pv_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-28',
      question: '점 A에서 점 B로 가로(부피)가 커지면 세로(압력)는?',
      choices: [
        '작아진다. 시소처럼 반대',
        '같이 커진다',
        '반드시 0이 된다',
        '온도가 세로가 된다',
      ],
      correctIndex: 0,
      why:
          '가로 1→2로 커질 때 세로 4→2로 작아진다. '
          '온도를 붙잡은 채 칸이 넓어지면 벽이 덜 맞는다. 보일.',
      whyPoints:
          '① A의 가로 1을 넣고 세로 4를 읽는다\n'
          '② B의 가로 2를 넣고 세로 2를 읽는다\n'
          '③ 가로가 커지면 세로가 작아진다',
      imageAsset: 'assets/science/practice/boyle_pv_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-29',
      question: '가로가 부피, 세로가 압력인 이 그래프가 보일 법칙 장면인 까닭으로 알맞은 것은?',
      choices: [
        '온도가 일정하고, 부피가 커지면 압력이 작아져서',
        '압력이 일정하고 온도와 부피가 같이 가서',
        '가로가 온도라서',
        '직선으로 올라가서',
      ],
      correctIndex: 0,
      why:
          '온도를 붙잡아 두고 부피만 바꾼 장면이다. 곡선이 오른쪽 아래로 내려간다. '
          '샤를은 압력 일정, 오른쪽 위로 올라가는 직선이다.',
      whyPoints:
          '① 전제(무엇을 붙잡았나)를 먼저 읽는다\n'
          '② 가로에 무엇을 넣나 본다\n'
          '③ 세로가 반대로 가는지 같이 가는지 본다',
      imageAsset: 'assets/science/practice/boyle_pv_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-04-P-30',
      question: '점선이 가로에서 점까지, 점에서 세로까지 그어진 까닭은?',
      choices: [
        '입력 x를 고르고 결과 y를 읽도록 길을 보여 주려고',
        '온도를 바꾸려고',
        '입자 수를 세려고',
        'PV 곱을 계산시키려고',
      ],
      correctIndex: 0,
      why:
          '곡선 공식보다 길을 먼저 남긴다. '
          '가로 → 올라간다 → 세로. 그 길이 점선이다.',
      whyPoints:
          '① 가로축 = 넣는 값 x\n'
          '② 세로축 = 나오는 값 y\n'
          '③ 점선은 그 둘을 잇는 읽기 길이다',
      imageAsset: 'assets/science/practice/boyle_pv_plain.webp',
    ),
  ];

  static const List<SciencePredictItem> charles = [
    SciencePredictItem(
      id: 'P-FL-05-P-1',
      question: '샤를 법칙의 전제로 알맞은 것은?',
      choices: [
        '압력이 일정하다',
        '온도가 일정하다',
        '입자 수가 늘었다',
        '부피가 0이다',
      ],
      correctIndex: 0,
      why: '온도를 붙잡는 쪽은 보일.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-2',
      question: '압력이 같을 때 온도를 높이면 기체 부피는?',
      choices: [
        '커진다. 입자가 세게 밀어 칸이 필요해서',
        '반드시 0이 된다',
        '질량이 된다',
        '전류가 된다',
      ],
      correctIndex: 0,
      why: '온도↑ 속력↑ 부피↑.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-3',
      question: '풍선을 따뜻한 물에 담그면 조금 팽팽해지는 까닭은?',
      choices: [
        '같은 공기가 더 활발히 밀어 칸이 넓어져서',
        '공기를 펌프가 더 넣어서',
        '고무의 질량이 늘어서',
        '바깥 압력이 산처럼 약해져서',
      ],
      correctIndex: 0,
      why: '넣은 공기가 늘어난 게 아니다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-4',
      question: '따뜻한 공기로 채운 페트병을 찬물에 넣으면 오므라드는 입자 말은?',
      choices: [
        '안 입자가 둔해져 미는 힘이 약해지고 바깥이 눌러서',
        '물이 병의 질량을 0으로 만들어서',
        '전류가 흘러서',
        '보일처럼 온도가 일정해서',
      ],
      correctIndex: 0,
      why: '온도↓ 부피↓.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-5',
      question: '피스톤이 움직이는 통을 데울 때 칸이 넓어지는 까닭은?',
      choices: [
        '입자가 빨라져 뚜껑을 밀고, 압력이 바깥과 다시 맞춰져서',
        '입자 수가 늘어나서',
        '온도가 일정해서',
        '부피가 질량이라서',
      ],
      correctIndex: 0,
      why: '뚜껑이 열리니 압력을 붙잡을 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-6',
      question: '온도와 부피가 같이 가는 이 법칙의 이름은?',
      choices: ['샤를', '보일', '비열', '부력'],
      correctIndex: 0,
      why: '압력 일정. 보일 시소와 전제가 다르다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-7',
      question: '보일 법칙과 샤를 법칙을 가르는 기준으로 알맞은 것은?',
      choices: [
        '무엇을 붙잡았는지. 온도인지 압력인지',
        '기체의 색깔',
        '학년 이름',
        '질량이 0인지',
      ],
      correctIndex: 0,
      why: '전제를 빼먹으면 두 법칙이 한 말로 뭉개진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-8',
      question: '압력이 일정할 때 풍선을 따뜻한 곳으로 옮기면 부푸는 까닭은?',
      choices: [
        '입자가 빨라져 벽을 더 세게 밀어서',
        '입자가 늘어나서',
        '입자가 커져서',
        '입자가 서로 끌어당겨서',
      ],
      correctIndex: 0,
      why: '따뜻해지면 입자가 빨라져 풍선 벽을 더 세게 밀고, 풍선은 압력이 같아질 때까지 커진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-9',
      question: '피스톤이 미끄러지는 통을 데울 때 붙잡는 것은?',
      choices: [
        '온도',
        '압력. 뚜껑이 밀려 바깥과 다시 맞춰진다',
        '입자 수와 부피',
        '비열',
      ],
      correctIndex: 1,
      why: '뚜껑이 움직일 수 있으니 안이 세게 밀면 칸이 넓어진다. 오늘은 온도와 부피만.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-10',
      question: '칸이 고정된 닫힌 통을 데우면 가까운 말은?',
      choices: [
        '샤를 쪽 설명. 부피가 늘어난다',
        '보일 쪽 설명. 온도가 일정하다',
        '압력이 커지기 쉽다. 뚜껑이 없어 칸이 못 늘어나서',
        '입자 수가 늘어난다',
      ],
      correctIndex: 2,
      why: '칸이 고정이면 활기가 압력으로 남는다. 샤를은 뚜껑이 열려 칸이 늘어나는 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-11',
      question: '풍선을 찬물에 넣으면?',
      choices: [
        '공기를 뺀 것과 같다',
        '고무의 질량이 준다',
        '보일처럼 온도가 그대로라서',
        '움직임이 둔해져 풍선이 한 숨 쉰다',
      ],
      correctIndex: 3,
      why: '같은 공기가 약하게 민다. 온도↓ 부피↓.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-12',
      question: '뜨거운 물을 담았다가 비우고 뚜껑을 닫은 페트병을 찬물에 넣는 장면의 이름은?',
      choices: [
        '샤를에 가까운 온도·부피 이야기',
        '보일. 온도가 일정해서',
        '비열 계산',
        '부력',
      ],
      correctIndex: 0,
      why: '안의 공기가 식어 미는 힘이 약해지고 바깥이 누른다. 온도가 부피를 밀어 내린다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-13',
      question: '주사기 끝을 막고 피스톤만 누르는 장면을 샤를로 읽으면?',
      choices: [
        '맞다. 부피가 줄어서',
        '어색하다. 온도를 붙잡고 칸을 쥔 보일 장면이다',
        '맞다. 압력이 일정해서',
        '복사다',
      ],
      correctIndex: 1,
      why: '무엇을 붙잡았는지를 먼저 말해라. 쥐면 보일, 데우면 샤를.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-14',
      question: '온도가 오르면 입자가 빨라진다. 뚜껑이 있을 때 부피가 커지는 까닭은?',
      choices: [
        '입자 수가 늘어나서',
        '같은 벽을 더 세게 밀어 칸이 늘어나고 압력이 다시 맞춰져서',
        '온도가 일정해서',
        '부피가 줄어서',
      ],
      correctIndex: 1,
      why: '활기가 커지면 충돌이 세다. 뚜껑이 열리면 칸이 그 손을 받아 준다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-15',
      question: '다음 중 샤를 장면이 아닌 것은?',
      choices: [
        '풍선을 따뜻한 물에',
        '식힌 페트병이 오므라듦',
        '피스톤 통을 데워 칸이 넓어짐',
        '산에 가져간 과자봉지',
      ],
      correctIndex: 3,
      why: '산 봉지는 바깥 압력이 약해진 보일 시소다. 샤를은 온도가 칸을 민다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-16',
      question: '따뜻한 풍선이 팽팽해진 것을 ‘공기를 더 넣었다’고 하면?',
      choices: [
        '틀린 말에 가깝다. 같은 공기가 더 세게 밀어 칸을 늘린 것이다',
        '맞다. 입자 수가 늘었다',
        '맞다. 보일처럼 쥐어서',
        '비열의 정의다',
      ],
      correctIndex: 0,
      why: '넣은 공기가 늘어난 게 아니다. 활기가 칸을 민다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-17',
      question: '온도와 부피가 같이 가는 느낌의 전제는?',
      choices: [
        '온도가 일정하다',
        '입자 수가 늘었다',
        '압력이 일정하다',
        '부피가 0이다',
      ],
      correctIndex: 2,
      why: '같이 감에 붙인 이름이 샤를이다. 보일 시소와 전제가 다르다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-18',
      question: '열 나무에서 온도는 입자의 활기다. 샤를 법칙과 이어지는 지점은?',
      choices: [
        '활기가 커지면 충돌이 세져 뚜껑이 있는 칸이 늘어난다',
        '온도가 일정해진다',
        'PV 곱 계산이 필요해진다',
        '전도만 남는다',
      ],
      correctIndex: 0,
      why: '온도↑ → 속력↑ → 부피↑. 입자 속력이 칸을 밀어 올린다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-19',
      question: '샤를 법칙에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '압력을 붙잡는다',
        '온도↑ 부피↑, 온도↓ 부피↓',
        '온도를 붙잡고 칸을 쥐는 시소다',
        '풍선·페트병이 장면이다',
      ],
      correctIndex: 2,
      why: '온도를 붙잡는 시소는 보일. 전제를 빼먹으면 두 법칙이 뭉개진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-20',
      question: '식힌 병이 오므라드는 것을 보일처럼 ‘온도가 일정해서’라고 하면?',
      choices: [
        '맞다',
        '어색하다. 온도가 내려 부피가 줄어든 장면이다',
        '비열 계산이다',
        'F=ma다',
      ],
      correctIndex: 1,
      why: '페트병은 이상 실험은 아니지만, 온도가 부피를 밀어 내리는 그림으로 읽는다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-21',
      question: '이 같이 감에 붙인 이름이 샤를인 이유로 알맞은 것은?',
      choices: [
        '부피와 압력이 반대로 가서',
        '압력이 일정할 때 온도와 부피가 같이 가서',
        '입자 수가 늘어서',
        '면적이 좁아서',
      ],
      correctIndex: 1,
      why: '이름보다 전제가 먼저다. 압력을 붙잡았는지 말해라.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-22',
      question: '찌그러진 탁구공을 뜨거운 물에 넣으면 펴지는 까닭은?',
      choices: [
        '공의 껍질이 녹아서',
        '공 속 기체 입자가 줄어서',
        '공 속 기체 입자가 빨라져 안쪽 벽을 더 세게 밀어서',
        '바깥 공기가 공 속으로 들어와서',
      ],
      correctIndex: 2,
      why: '공은 막혀 있어 입자 수는 그대로다. 온도가 올라 입자가 빨라지면 안쪽에서 미는 힘이 커져 찌그러진 곳이 펴진다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-23',
      question: '데우면 자리가 필요해지는 기체. 이 한 줄이 가리키는 것은?',
      choices: [
        '보일',
        '비열',
        '샤를',
        '부력',
      ],
      correctIndex: 2,
      why: '압력이 비슷하게 남으려면 칸이 넓어져야 한다.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-24',
      question: '은설이 풍선을 따뜻한 물에 담근다. 넣은 공기는 그대로다. 팽팽해지는 까닭은?',
      choices: [
        '펌프가 더 넣어서',
        '같은 공기가 더 활발히 밀어 고무가 밀려서',
        '바깥 압력이 산처럼 약해져서',
        '질량이 늘어서',
      ],
      correctIndex: 1,
      why: '공기를 더 넣은 게 아니다. 산 봉지(보일)와 데운 풍선(샤를)을 가르라.',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-25',
      question: '부피를 세로축(결과 y)에 놓은 샤를 법칙 그래프에서, 가로축(입력 x)이 나타내는 것은?',
      choices: [
        '부피',
        '온도',
        '압력',
        '비열',
      ],
      correctIndex: 1,
      why:
          '가로에서 따뜻한 정도를 고른 뒤, 점선을 따라 올라가 세로에서 칸의 크기를 읽는다. '
          '압력은 붙잡아 둔 전제라 축이 아니다.',
      whyPoints:
          '① 가로축에서 값을 고른다 (입력 x)\n'
          '② 그 자리에서 그래프까지 올라간다\n'
          '③ 세로축에서 결과를 읽는다 (출력 y)\n'
          '이 그래프 가로 = 온도, 세로 = 부피',
      imageAsset: 'assets/science/practice/charles_vt_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-26',
      question: '점 C에서 가로가 1일 때, 세로(결과 y)는?',
      choices: ['3', '4', '2', '1'],
      correctIndex: 3,
      why:
          '가로 1에서 위로 올라가면 점 C, 세로를 읽으면 1이다. '
          '활기가 작아 뚜껑을 조금만 민다.',
      whyPoints:
          '① 가로에서 1을 고른다\n'
          '② 점 C까지 올라간다\n'
          '③ 세로를 읽으면 1',
      imageAsset: 'assets/science/practice/charles_vt_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-27',
      question: '점 D에서 가로가 3일 때, 세로(결과 y)는?',
      choices: ['1', '2', '3', '4'],
      correctIndex: 2,
      why:
          '가로 3에서 올라가면 점 D, 세로는 3이다. '
          'C보다 따뜻하니 입자가 세게 밀어 칸이 넓다.',
      whyPoints:
          '① 가로에서 3을 고른다\n'
          '② 점 D까지 올라간다\n'
          '③ 세로를 읽으면 3',
      imageAsset: 'assets/science/practice/charles_vt_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-28',
      question: '점 C에서 점 D로 가로(온도)가 커지면 세로(부피)는?',
      choices: [
        '작아진다. 보일 시소',
        '커진다. 같이 간다',
        '반드시 0이 된다',
        '압력이 세로가 된다',
      ],
      correctIndex: 1,
      why:
          '가로 1→3으로 커질 때 세로 1→3으로 커진다. '
          '압력을 붙잡은 채 활기가 칸을 밀어 올린다. 샤를.',
      whyPoints:
          '① C의 가로 1을 넣고 세로 1을 읽는다\n'
          '② D의 가로 3을 넣고 세로 3을 읽는다\n'
          '③ 가로가 커지면 세로도 커진다',
      imageAsset: 'assets/science/practice/charles_vt_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-29',
      question: '가로가 온도, 세로가 부피인 이 그래프가 샤를 법칙 장면인 까닭으로 알맞은 것은?',
      choices: [
        '온도가 일정하고 부피와 압력이 반대로 가서',
        '압력이 일정하고, 온도가 오르면 부피도 커져서',
        '가로가 부피라서',
        '곡선으로 내려가서',
      ],
      correctIndex: 1,
      why:
          '압력을 붙잡아 두고 온도만 바꾼 장면이다. 직선이 오른쪽 위로 올라간다. '
          '보일은 온도 일정, 오른쪽 아래로 내려가는 곡선이다.',
      whyPoints:
          '① 전제(무엇을 붙잡았나)를 먼저 읽는다\n'
          '② 가로에 무엇을 넣나 본다\n'
          '③ 세로가 같이 가는지 반대로 가는지 본다',
      imageAsset: 'assets/science/practice/charles_vt_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-FL-05-P-30',
      question: '가로 2에서 세로를 읽으면?',
      choices: ['4', '1', '2', '0'],
      correctIndex: 2,
      why:
          '가로 2를 고르고 직선까지 올라가면, 세로는 2다. '
          'C(1,1)와 D(3,3) 사이. 절대온도 곱이 아니라 x를 넣고 y를 읽는 일이다.',
      whyPoints:
          '① 가로에서 2를 고른다\n'
          '② 직선까지 올라간다\n'
          '③ 세로를 읽으면 2',
      imageAsset: 'assets/science/practice/charles_vt_plain.webp',
    ),
  ];

  static const List<SciencePredictItem> charge = [
    SciencePredictItem(
      id: 'P-EM-01-P-1',
      question: '문지른 풍선이 머리카락을 당긴다. 이 장면의 입구로 알맞은 말은?',
      choices: ['전하의 밀고 당김', '낙하만', '팽창만'],
      correctIndex: 0,
      why: '전기의 첫 장면은 밀고 당김이다.',
    ),
    SciencePredictItem(
      id: 'P-EM-01-P-2',
      question: '전하의 성격이 같은 것끼리 가까이 두면 어떻게 되는가?',
      choices: ['민다', '항상 당긴다', '그림자가 된다'],
      correctIndex: 0,
      why: '같은 것은 밀고 다른 것은 당긴다.',
    ),
    SciencePredictItem(
      id: 'P-EM-01-P-3',
      question: '이 별을 읽은 다음으로 가장 자연스럽게 열리는 이웃은?',
      choices: ['전류', '상대론', '돌림힘'],
      correctIndex: 0,
      why: '전하 다음에 흐름이 열린다.',
    ),
  ];

  static const List<SciencePredictItem> current = [
    SciencePredictItem(
      id: 'P-EM-02-P-1',
      question: '손전등 전구가 켜지려면 어떤 길이 있어야 하는가?',
      choices: ['전하가 흐를 닫힌 길', '학년 클리어', '거울만 있음'],
      correctIndex: 0,
      why: '길이 끊기면 전류가 못 간다.',
    ),
    SciencePredictItem(
      id: 'P-EM-02-P-2',
      question: '전류라는 말에 가장 가까운 장면은?',
      choices: ['전하가 길을 따라 흐름', '밀려난 물의 무게', '곧은 그림자'],
      correctIndex: 0,
      why: '전류는 흐름이다.',
    ),
    SciencePredictItem(
      id: 'P-EM-02-P-3',
      question: '닫혀 있던 전선을 한곳에서 끊으면 전하의 흐름은?',
      choices: ['흐름이 멈춘다', '밀도가 두 배가 된다', '낙하가 시작된다'],
      correctIndex: 0,
      why: '끊긴 길은 어둠이다.',
    ),
  ];

  static const List<SciencePredictItem> ohm = [
    SciencePredictItem(
      id: 'P-EM-03-P-G1',
      question: '손전등 회로에서 전압과 전류를 찍었더니 V=2I 직선이다. 저항은?',
      choices: ['2 Ω', '4 Ω', '8 Ω', '0.5 Ω'],
      correctIndex: 0,
      why:
          '빽빽한 길이 저항이다. 한 점의 V나 I만 보면 안 되고, V를 I로 나눈다.\n'
          '예: 8÷4=2 Ω. 8은 전압, 0.5는 I/V를 뒤집은 함정이다.',
      imageAsset: 'assets/science/practice/vi_ohm2.webp',
    ),
    SciencePredictItem(
      id: 'P-EM-03-P-G2',
      question:
          '손전등 V-I 직선에서 옳은 것만을 고른 것은?\n'
          'ㄱ. 직선의 기울기가 저항이다.\n'
          'ㄴ. I=4 A일 때 V=8 V이다.\n'
          'ㄷ. 저항은 8 Ω이다.',
      choices: ['ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      correctIndex: 0,
      why:
          '기울기 V/I가 저항이다. V=2I이므로 I=4면 V=8이고 R=2다.\n'
          'ㄱ과 ㄴ만 옳다. ㄷ은 전압 숫자를 저항으로 읽은 함정이다.',
      imageAsset: 'assets/science/practice/vi_ohm2.webp',
    ),
    SciencePredictItem(
      id: 'P-EM-03-P-1',
      question: '회로에서 전압에 가장 가까운 느낌은?',
      choices: ['전하를 밀어 주는 높이', '가로수 간격', '선반 높이의 책만'],
      correctIndex: 0,
      why: '전지는 밀어 주는 높이다.',
    ),
    SciencePredictItem(
      id: 'P-EM-03-P-2',
      question: '같은 전압인데 저항이 커지면 전류는 어떻게 되는가?',
      choices: ['같은 밀기에도 흐름이 줄어든다', '항상 더 밝아진다', '중력이 커진다'],
      correctIndex: 0,
      why: '빽빽한 길은 흐름을 줄인다.',
    ),
    SciencePredictItem(
      id: 'P-EM-03-P-3',
      question: '전압·저항·전류를 한 묶음으로 말할 때 알맞은 세 이웃은?',
      choices: ['전압·저항·전류', 'N·S·그림자', '위치·이동·현대'],
      correctIndex: 0,
      why: '밀기와 빽빽함과 흐름이다.',
    ),
  ];

  static const List<SciencePredictItem> magnet = [
    SciencePredictItem(
      id: 'P-EM-04-P-1',
      question: '막대자석의 같은 끝을 서로 가까이 대면 어떻게 되는가?',
      choices: ['민다', '무조건 붙는다', '전류가 물이 된다'],
      correctIndex: 0,
      why: '같은 극은 민다.',
    ),
    SciencePredictItem(
      id: 'P-EM-04-P-2',
      question: '나침반 바늘이 기울어지는 것은 주변에 어떤 이야기가 있다는 힌트인가?',
      choices: ['주변에 자기 이야기', '온도가 0', '부피가 무한'],
      correctIndex: 0,
      why: '작은 자석이 자기 손을 느낀다.',
    ),
    SciencePredictItem(
      id: 'P-EM-04-P-3',
      question: '자기 별을 읽은 다음으로 가장 자연스럽게 열리는 이웃은?',
      choices: ['전자석', '상대론', '회전역학'],
      correctIndex: 0,
      why: '전류가 잠시 자석이 되는 별이 있다.',
    ),
  ];

  static const List<SciencePredictItem> electromagnet = [
    SciencePredictItem(
      id: 'P-EM-05-P-1',
      question: '철못을 감은 코일에 전류를 켜면 철못은 어떻게 행동할 수 있는가?',
      choices: ['철못이 자석처럼 행동할 수 있다', '항상 그림자가 사라진다', '배가 뜬다'],
      correctIndex: 0,
      why: '전자석은 켤 수 있는 자석이다.',
    ),
    SciencePredictItem(
      id: 'P-EM-05-P-2',
      question: '전자석의 스위치를 끄면 자기 이야기는 어떻게 되는가?',
      choices: ['자기 이야기도 꺼지기 쉽다', '학년이 오른다', '밀도가 음수가 된다'],
      correctIndex: 0,
      why: '흐름이 없으면 전자석도 꺼진다.',
    ),
    SciencePredictItem(
      id: 'P-EM-05-P-3',
      question: '전자석이 막대자석과 다른 점은?',
      choices: ['켜고 끌 수 있다', 'N과 S가 없다', '힘을 못 준다'],
      correctIndex: 0,
      why: '전자석은 전류가 열쇠다.',
    ),
  ];

  static const List<SciencePredictItem> currentField = [
    SciencePredictItem(
      id: 'P-EM-06-P-1',
      question: '곧은 전선 옆에 둔 나침반이 기울면 무엇을 읽어야 하는가?',
      choices: ['전류 둘레에 자기 이야기가 있다', '배가 침몰한다', '빛이 학년이 된다'],
      correctIndex: 0,
      why: '전류와 자기장의 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-EM-06-P-2',
      question: '전선의 전류를 끄면 나침반 바늘은 어떻게 되기 쉬운가?',
      choices: ['제자리 쪽으로 돌아가기 쉽다', '영원히 돈다', '질량이 된다'],
      correctIndex: 0,
      why: '흐름과 자기 이야기는 같이 꺼진다.',
    ),
    SciencePredictItem(
      id: 'P-EM-06-P-3',
      question: '이 별에서 지금은 열지 않는 더 깊은 문은?',
      choices: ['더 깊은 유도나 회전', '나침반', '코일'],
      correctIndex: 0,
      why: '중등 심화는 바늘과 코일이면 충분하다.',
    ),
  ];

  static const List<SciencePredictItem> lightStraight = [
    SciencePredictItem(
      id: 'P-WV-01-P-1',
      question: '손전등을 비출 때 손 그림자가 생기는 까닭은?',
      choices: ['빛이 곧게 오다가 손이 막아서', '빛이 손을 돌아 휘어서', '부력이 그림자라서'],
      correctIndex: 0,
      why: '빛의 직진이다.',
    ),
    SciencePredictItem(
      id: 'P-WV-01-P-2',
      question: '커튼 틈으로 들어온 햇살 줄이 곧아 보이는 것은 무엇의 힌트인가?',
      choices: ['빛은 곧은 길', '전류가 물이다', '온도가 위치다'],
      correctIndex: 0,
      why: '틈새로 곧은 길이 보인다.',
    ),
    SciencePredictItem(
      id: 'P-WV-01-P-3',
      question: '이 별을 읽은 다음으로 가장 자연스럽게 열리는 이웃은?',
      choices: ['반사·굴절', '돌림힘', '현대만'],
      correctIndex: 0,
      why: '곧은 다음엔 튕기고 꺾인다.',
    ),
  ];

  static const List<SciencePredictItem> reflect = [
    SciencePredictItem(
      id: 'P-WV-02-P-1',
      question: '거울에서 자기 얼굴을 보는 것은 빛이 어떻게 해서인가?',
      choices: ['빛이 튕겨 돌아와서', '배가 떠서', '저항이 0이라서'],
      correctIndex: 0,
      why: '반사는 튕김이다.',
    ),
    SciencePredictItem(
      id: 'P-WV-02-P-2',
      question: '물컵 속 빨대가 꺾여 보이는 것은 빛이 어떻게 해서인가?',
      choices: ['빛이 물에서 길을 꺾어서', '빨대가 항상 부러져서', '중력이 옆이라서'],
      correctIndex: 0,
      why: '굴절은 꺾임이다. 빨대는 그대로다.',
    ),
    SciencePredictItem(
      id: 'P-WV-02-P-3',
      question: '반사와 굴절을 한 줄로 가르면 어떻게 말할 수 있는가?',
      choices: ['튕김과 꺾임', '학년과 클리어', 'N과 그림자'],
      correctIndex: 0,
      why: '거울은 튕기고 물은 꺾는다.',
    ),
  ];

  static const List<SciencePredictItem> wave = [
    SciencePredictItem(
      id: 'P-WV-03-P-1',
      question: '줄의 마루가 옆으로 달려갈 때 줄 위의 한 점은 어떻게 움직이는가?',
      choices: ['주로 위아래로 흔들린다', '줄 전체가 이사한다', '학년이 된다'],
      correctIndex: 0,
      why: '흔들림이 흐른다. 물질이 통째로 가지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-WV-03-P-2',
      question: '파동 별이 이 숲에서 맡은 역할은?',
      choices: ['역학과 전자기 사이의 다리', '고2 전용 문', '유체 실험실만'],
      correctIndex: 0,
      why: '새 나무를 만들지 않고 다리로 둔다.',
    ),
    SciencePredictItem(
      id: 'P-WV-03-P-3',
      question: '연못 위 나뭇잎이 흔들릴 때 가장 가까운 그림은?',
      choices: ['제자리에서 흔들리고 물결만 퍼짐', '나뭇잎이 멀리 이사함', '밀도가 사라짐'],
      correctIndex: 0,
      why: '물결은 흔들림이 퍼지는 것이다.',
    ),
  ];

  static const List<SciencePredictItem> temperature = [
    SciencePredictItem(
      id: 'P-TH-01-P-1',
      question: '온도가 높다는 입자 말에 가까운 것은?',
      choices: [
        '입자의 움직임이 활발하다',
        '입자 사이가 항상 더 가깝다',
        '입자가 전하를 띤다',
        '전하가 흐른다',
      ],
      correctIndex: 0,
      why: '온도는 입자 움직임의 활기다. 사이가 가까운 쪽은 식을 때다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-25',
      question: '그림에서 오른쪽이 왼쪽과 다른 점에 가까운 것은?',
      choices: [
        '더워서 입자 사이가 멀어졌다',
        '입자가 사라져 질량이 줄었다',
        '사이가 더 가까워졌다',
        '열이 차가워졌다',
      ],
      correctIndex: 0,
      why: '온도가 오르면 움직임이 활발해져 사이가 보통 멀어진다.',
      imageAsset: 'assets/science/practice/heat_particles_plain.webp',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-2',
      question: '온도와 열을 한 줄로 가르면?',
      choices: [
        '온도는 상태, 열은 옮겨 가는 에너지',
        '같은 말',
        '열만 숫자이고 온도는 이동',
        '둘 다 입자 수',
      ],
      correctIndex: 0,
      why: '컵이 뜨거운 것과, 그 뜨거움이 손으로 가는 것은 다르다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-3',
      question: '열평형에 가까운 상태는?',
      choices: [
        '맞닿은 두 물체의 온도가 같아진 상태',
        '한쪽만 계속 뜨거워지는 상태',
        '열이 차가운 쪽에서 뜨거운 쪽으로만 가는 상태',
        '두 물체가 닿지 않은 상태',
      ],
      correctIndex: 0,
      why: '같아지면 더 흐를 이유가 없다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-4',
      question: '뜨거운 물체와 차가운 물체가 닿을 때 열이 가는 방향은?',
      choices: [
        '뜨거운 쪽에서 차가운 쪽으로',
        '차가운 쪽에서 뜨거운 쪽으로',
        '항상 위로',
        '질량이 큰 쪽으로',
      ],
      correctIndex: 0,
      why: '활기가 많은 쪽에서 적은 쪽으로 전해진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-5',
      question: '열평형이 된 뒤 뜨거운 쪽 입자에 가까운 말은?',
      choices: [
        '처음보다 움직임이 둔해진다',
        '더 활발해지기만 한다',
        '사이가 무조건 멀어진다',
        '사라진다',
      ],
      correctIndex: 0,
      why: '열을 내주니 활기가 줄고, 사이는 보통 가까워진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-6',
      question: '접촉식 온도계가 물체 온도를 말할 수 있는 까닭은?',
      choices: [
        '닿아 열평형을 이루면 온도계의 온도가 물체와 같아져서',
        '빛을 복사해서',
        '질량을 재서',
        '전류가 흘러서',
      ],
      correctIndex: 0,
      why: '평형이 되어야 같은 말을 한다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-7',
      question: '냉장고 속 음식이 차가워지는 장면에 가까운 것은?',
      choices: [
        '음식에서 열이 빠져 온도가 낮아진다',
        '음식이 열을 만들어 차가워진다',
        '입자 수가 0이 된다',
        '복사가 없어져서이다',
      ],
      correctIndex: 0,
      why: '같아지려는 쪽으로 열이 일한다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-8',
      question: '온도가 높을수록 입자 사이가 가깝다는 말에 가까운 평가는?',
      choices: [
        '뒤집힌 말이다. 보통은 온도가 오르면 사이가 멀어진다',
        '항상 맞다',
        '비열의 정의다',
        '복사의 정의다',
      ],
      correctIndex: 0,
      why: '활발이 커지면 사이가 멀어져 팽창한다. 가까워지는 쪽은 식을 때다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-9',
      question: '은설이 뜨거운 국에 찬 숟가락을 담근다. 숟가락이 따뜻해지는 것은?',
      choices: [
        '국의 온도가 숟가락으로 이사한다',
        '열이 국에서 숟가락으로 옮겨 간다',
        '숟가락이 열을 만들어 낸다',
        '입자 수가 늘어난다',
      ],
      correctIndex: 1,
      why: '온도는 지금 국이 얼마나 뜨거운지다. 열이 옮기면 숟가락은 오르고 국은 조금 식는다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-10',
      question: '온도에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '입자의 활기를 숫자로 적은 것이다',
        '높을수록 움직임이 활발하다',
        '열과 같은 말이다',
        '손은 직전에 만진 것에 속을 수 있다',
      ],
      correctIndex: 2,
      why: '상태의 말과 이동의 말을 한 단어로 두지 마라.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-11',
      question: '뜨거운 물체가 식을 때 입자 사이에 가까운 말은?',
      choices: [
        '사이가 더 멀어진다',
        '비열이 0이 된다',
        '움직임이 둔해져 사이가 보통 가까워진다',
        '복사가 멈춘다',
      ],
      correctIndex: 2,
      why: '가까워진다는 말은 식을 때다. 더워지면 사이가 보통 멀어진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-12',
      question: '맞닿아 온도가 같아져 열이 더 흐를 이유가 없는 상태를 무엇이라 하는가?',
      choices: [
        '전도',
        '비열',
        '열팽창',
        '열평형',
      ],
      correctIndex: 3,
      why: '두 온도가 같아지면 한쪽으로만 밀 이유가 사라진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-13',
      question: '한약 팩을 뜨거운 물에 넣으면?',
      choices: [
        '팩이 열을 만들어 뜨거워진다',
        '열이 물에서 팩으로 가 팩 온도가 올라간다',
        '물의 입자 수가 늘어난다',
        '온도가 열과 같은 말이다',
      ],
      correctIndex: 1,
      why: '같아지려는 쪽으로 열이 일하는 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-14',
      question: '생선을 얼음 위에 두는 까닭에 가까운 것은?',
      choices: [
        '생선에서 열이 얼음 쪽으로 빠져 차가워지려고',
        '얼음이 생선의 질량을 줄이려고',
        '복사가 생선만 데우려고',
        '비열을 계산하려고',
      ],
      correctIndex: 0,
      why: '열이 차가운 쪽으로 빠져 신선이 유지된다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-15',
      question: '수박을 시원한 물에 담그면?',
      choices: [
        '수박이 열을 만들어 차가워진다',
        '입자 수가 0이 된다',
        '대류가 멈춘다',
        '열이 수박에서 물로 가 수박 온도가 내려간다',
      ],
      correctIndex: 3,
      why: '뜨거운 쪽에서 차가운 쪽으로. 수박이 식을 때까지 열이 일한다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-16',
      question: '은설이 찬 물을 만지다 미지근한 물을 만지면 뜨겁게 느끼기도 한다. 이 장면이 말하는 것은?',
      choices: [
        '손은 직전에 만진 것에 속기도 해서 온도계가 덜 속는다',
        '온도는 손의 기분이다',
        '열이 차가운 쪽으로 안 간다',
        '질량이 온도다',
      ],
      correctIndex: 0,
      why: '같은 물을 온도계가 더 덜 속고 말한다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-17',
      question: '온도가 다른 두 물체가 닿아 열이 흐르는 입자 까닭은?',
      choices: [
        '전도라는 이름 때문',
        '입자의 활기가 달라 이웃으로 전해지니까',
        '대류만 있어서',
        '샤를 법칙 때문에',
      ],
      correctIndex: 1,
      why: '뜨거운 쪽은 둔해지고 차가운 쪽은 활발해진다. 그 길의 이름(전도)은 따로 배운다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-18',
      question: '열평형이 되면 열이 한쪽으로만 흐르지 않는 까닭은?',
      choices: [
        '질량이 늘어서',
        '복사가 없어서',
        '온도가 같아 한쪽으로 밀 이유가 없어서',
        '입자가 사라져서',
      ],
      correctIndex: 2,
      why: '같아지면 더 흐를 이유가 없다. 그때 온도계가 물체의 온도를 말할 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-19',
      question: '다음 중 열평형이 보이는 장면이 아닌 것은?',
      choices: [
        '냉장고 속 음식',
        '얼음 위 생선',
        '뜨거운 물에 넣은 팩',
        '질량을 재는 저울',
      ],
      correctIndex: 3,
      why: '팩·냉장고·생선·수박은 같아지려는 쪽의 장면이다. 저울은 질량을 재는 장면이라 열평형과 다르다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-20',
      question: '흑설이 같은 물을 손과 온도계로 읽는다. 더 덜 속는 쪽은?',
      choices: [
        '손. 직감이 정확해서',
        '온도계. 평형이 되면 숫자로 말하기 때문에',
        '둘 다 전류를 재서',
        '비열이 없는 쪽',
      ],
      correctIndex: 1,
      why: '평형이 되어야 같은 말을 한다. 손은 방금 만진 것에 속는다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-21',
      question: '더워져 부피가 늘어나는 쪽이 보통인 입자 까닭은?',
      choices: [
        '움직임이 커져 사이가 보통 멀어져서',
        '입자 수가 늘어서',
        '사이가 가까워져서',
        '열이 온도라서',
      ],
      correctIndex: 0,
      why: '열팽창과 이어진다. ‘온도가 높을수록 입자가 가깝다’는 뒤집힌 말이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-22',
      question: '국의 온도와 국에서 숟가락으로 가는 열을 한 단어로 두면?',
      choices: [
        '정확한 요약이다',
        '비열의 정의다',
        '상태의 말과 이동의 말을 섞은 것이다',
        '복사의 정의다',
      ],
      correctIndex: 2,
      why: '컵이 뜨거운 것과, 그 뜨거움이 손으로 가는 것은 다르다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-23',
      question: '온도가 낮다는 입자 말에 가까운 것은?',
      choices: [
        '사이가 항상 더 멀다',
        '입자 수가 무한이다',
        '전하가 흐른다',
        '움직임이 둔하다',
      ],
      correctIndex: 3,
      why: '온도는 활기다. 낮으면 둔하고, 식으면 사이가 보통 가까워진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-01-P-24',
      question: '맞아질 때까지 열이 흐른 뒤의 두 물체에 가까운 말은?',
      choices: [
        '온도가 같아져 열평형이다',
        '한쪽만 계속 뜨겁다',
        '입자가 멈춰서',
        'Q=cmΔT를 계산해야 한다',
      ],
      correctIndex: 0,
      why: '숫자가 아니라, 입자가 왜 그렇게 움직이는지를 남긴다.',
    ),
  ];

  static const List<SciencePredictItem> heatMove = [
    SciencePredictItem(
      id: 'P-TH-02-P-1',
      question: '열이 옮기는 방향으로 알맞은 것은?',
      choices: [
        '뜨거운 쪽에서 덜 뜨거운 쪽으로',
        '항상 아래에서 위로',
        '차가운 쪽에서 뜨거운 쪽으로',
        '질량이 작은 쪽으로',
      ],
      correctIndex: 0,
      why: '차이가 줄어드는 방향이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-2',
      question: '금속 막대 한쪽을 가열하면 다른 쪽이 뜨거워지는 길은?',
      choices: ['전도', '대류', '복사', '광합성'],
      correctIndex: 0,
      why: '고체에서 이웃 입자로 흔들림이 차례로 간다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-3',
      question: '냄비 손잡이를 나무로 두는 까닭에 가까운 것은?',
      choices: [
        '나무는 전도가 느려 손을 덜 데인다',
        '나무가 복사해서',
        '나무가 대류를 막아서',
        '나무의 비열이 0이라서',
      ],
      correctIndex: 0,
      why: '같은 불이라도 길이 다르면 손에 닿는 때가 다르다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-4',
      question: '끓는 물에서 위아래가 섞이는 길에 가까운 것은?',
      choices: ['대류', '전도', '반사', '삼투'],
      correctIndex: 0,
      why: '유체가 자리를 바꾸며 순환한다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-5',
      question: '햇볕이 얼굴을 달구는 길은?',
      choices: ['복사', '전도', '대류', '삼투'],
      correctIndex: 0,
      why: '공간을 건너온다. 맞닿지 않아도 된다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-6',
      question: '진공에서도 가능한 열의 이동은?',
      choices: ['복사', '전도', '대류', '대류와 전도'],
      correctIndex: 0,
      why: '매질이 없어도 전자기파로 건넌다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-7',
      question: '온풍기가 방을 데우는 주된 길에 가까운 것은?',
      choices: ['데워진 공기가 움직이며 옮기는 대류', '방 벽의 전도', '진공에서만 일어나는 복사', '비열 계산'],
      correctIndex: 0,
      why: '기체가 자리를 바꾼다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-8',
      question: '세 길을 가르는 기준으로 알맞은 것은?',
      choices: [
        '이웃 흔들림인지, 유체가 움직이는지, 공간을 건너는지',
        '온도의 숫자 크기',
        '냄비의 색깔',
        '학년 이름',
      ],
      correctIndex: 0,
      why: '일이 달라서 이름이 갈린다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-9',
      question: '찬 숟가락을 뜨거운 국에 담그면 숟가락이 따뜻해지는 주된 길에 가까운 것은?',
      choices: [
        '대류. 국이 숟가락 속을 순환해서',
        '고체 이웃으로 흔들림이 전해지는 전도',
        '진공에서 일어나는 복사',
        '비열 계산',
      ],
      correctIndex: 1,
      why: '국 입자의 활기가 숟가락 쪽으로 전해진다. 차가운 쪽이 알아서 밀어 올리지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-10',
      question: '전도에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '고체에서 흔들림이 이웃으로 간다',
        '금속이 빠르고 나무는 느리다',
        '입자가 덩어리째 자리를 바꾸며 순환한다',
        '냄비 손잡이까지 뜨거워지는 길이다',
      ],
      correctIndex: 2,
      why: '자리를 바꾸는 순환은 대류다. 전도는 제자리 흔들림의 넘김이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-11',
      question: '같은 불인데 금속 손잡이가 나무보다 빨리 뜨거운 까닭은?',
      choices: [
        '금속의 비열이 0이라서',
        '나무가 복사해서',
        '금속은 이웃 넘김이 빨라서',
        '대류가 금속만 지나가서',
      ],
      correctIndex: 2,
      why: '길이 다르면 손에 닿는 때가 다르다. 그래서 손잡이를 나무로 둔다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-12',
      question: '고체에서 전도가 일어날 때 입자가 하는 일은?',
      choices: [
        '자리를 지키고 흔들림만 옆에게 넘긴다',
        '덩어리째 올라갔다 내려온다',
        '진공으로 건너간다',
        '입자 수가 늘어난다',
      ],
      correctIndex: 0,
      why: '고체는 자리가 묶여 있다. 유체처럼 순환하지 않는다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-13',
      question: '캠프파이어 옆에서 맞닿지 않았는데 얼굴만 그을리는 길은?',
      choices: [
        '전도',
        '대류',
        '삼투',
        '복사',
      ],
      correctIndex: 3,
      why: '바람이 없어도 공간을 건너온다. 햇볕과 같은 길이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-14',
      question: '태양과 지구 사이에 잇는 알갱이가 거의 없는데 얼굴이 따뜻해지는 까닭은?',
      choices: [
        '전도가 진공에서 빨라서',
        '열이 빛처럼 공간을 건너와서',
        '대류가 우주를 순환해서',
        '비열이 0이라서',
      ],
      correctIndex: 1,
      why: '복사. 전도·대류가 못 하는 칸이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-15',
      question: '국이 아래부터 끓으며 위아래가 섞이는 길은?',
      choices: [
        '전도',
        '반사',
        '대류. 데워진 부분이 올라가고 차가운 부분이 내려온다',
        '복사',
      ],
      correctIndex: 2,
      why: '물과 공기는 입자 자리가 느슨해 덩어리째 움직일 수 있다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-16',
      question: '냄비 바닥에서 손잡이까지 뜨거워지는 길의 이름은?',
      choices: [
        '전도',
        '대류',
        '복사',
        '열팽창',
      ],
      correctIndex: 0,
      why: '고체 이웃으로 차례로. 국이 섞이는 대류, 창가 햇볕 복사와 가르라.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-17',
      question: '창으로 들어온 햇볕이 은설의 팔을 달구는 길의 이름은?',
      choices: [
        '전도',
        '대류',
        '복사',
        '보일',
      ],
      correctIndex: 2,
      why: '이름을 먼저 외우지 말고, 무엇이 공간을 건너는지 읽어라.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-18',
      question: '한 냄비 장면에 세 길이 같이 있을 수 있느냐는 물음에 가까운 답은?',
      choices: [
        '없다. 이름은 하나씩이다',
        '있다. 바닥→손잡이는 전도, 국은 대류, 창가 햇볕은 복사',
        '비열만 있다',
        '진공만 있다',
      ],
      correctIndex: 1,
      why: '한 장면에도 길이 여럿일 수 있다. 일이 다르면 이름이 갈린다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-19',
      question: '차가운 쪽이 알아서 뜨거운 쪽으로 열을 밀어 올리는 일은?',
      choices: [
        '맞는 설명이다',
        '대류의 정의다',
        '일어나지 않는다. 차이와 반대 방향이다',
        '열평형의 정의다',
      ],
      correctIndex: 2,
      why: '방향이 있는 까닭은, 차이가 있어야 흐르기 때문이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-20',
      question: '대류가 되려면 가까운 조건은?',
      choices: [
        '고체처럼 자리가 묶여 있어야 한다',
        '액체나 기체처럼 덩어리가 움직일 수 있어야 한다',
        '진공이 필수다',
        'Q=cmΔT를 계산해야 한다',
      ],
      correctIndex: 1,
      why: '온풍기가 방을 데우는 것도 기체가 자리를 바꾸는 길이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-21',
      question: '나무가 손잡이로 쓰이는 것을 ‘비열이 커서’로만 읽으면?',
      choices: [
        '맞는 해석이다',
        '팽창의 성미로 샌 말이다. 오늘은 전도가 느린 길이다',
        '복사의 정의다',
        '샤를의 정의다',
      ],
      correctIndex: 1,
      why: '다른 개념을 끌어오지 마라. 손잡이는 넘김이 느린 전도의 장면이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-22',
      question: '진공에서 전도나 대류가 되느냐는 물음에 가까운 답은?',
      choices: [
        '둘 다 잘 된다',
        '전도만 된다',
        '대류만 된다',
        '잇는 알갱이가 없어 어렵고, 복사는 가능하다',
      ],
      correctIndex: 3,
      why: '매질이 없어도 전자기파로 건넌다. 그게 복사를 가른 이유다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-23',
      question: '다음 짝 중 알맞지 않은 것은?',
      choices: [
        '금속 막대 가열 — 전도',
        '끓는 물의 위아래 — 대류',
        '햇볕이 얼굴 — 복사',
        '철길 틈 — 대류',
      ],
      correctIndex: 3,
      why: '철길 틈은 열팽창이다. 세 길은 옮기는 일이 다르다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-24',
      question: '스스로 차가운 쪽에서 뜨거운 쪽으로만 열이 가는 말에 가까운 평가는?',
      choices: [
        '뒤집힌 말이다. 뜨거운 쪽에서 덜 뜨거운 쪽으로 간다',
        '항상 맞다',
        '비열의 정의다',
        '바이메탈의 정의다',
      ],
      correctIndex: 0,
      why: '평형을 향한다. 차이가 줄어드는 방향이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-25',
      question: '그림에서 ①이 가리키는 길에 가까운 것은?',
      choices: [
        '전도. 고체인 손잡이로 흔들림이 차례로 간다',
        '대류. 국이 위아래로 섞인다',
        '복사. 햇볕이 공간을 건넌다',
        '비열 계산',
      ],
      correctIndex: 0,
      why: '①은 손잡이다. 금속은 빠르고 나무는 느리다.',
      imageAsset: 'assets/science/practice/heat_three_paths_numbers.webp',
      whyPoints:
          '① 전도 (손잡이)\n'
          '② 대류 (국)\n'
          '③ 복사 (햇볕)',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-26',
      question: '그림에서 ②가 가리키는 길에 가까운 것은?',
      choices: [
        '전도. 손잡이가 뜨거워진다',
        '대류. 데워진 국이 자리를 바꾸며 순환한다',
        '복사. 태양이 공간을 건넌다',
        '열팽창',
      ],
      correctIndex: 1,
      why: '②는 국 안의 순환이다. 고체 이웃 넘김이 아니다.',
      imageAsset: 'assets/science/practice/heat_three_paths_numbers.webp',
      whyPoints:
          '① 전도 (손잡이)\n'
          '② 대류 (국)\n'
          '③ 복사 (햇볕)',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-27',
      question: '그림에서 ③이 가리키는 길에 가까운 것은?',
      choices: [
        '전도',
        '대류',
        '복사. 맞닿지 않아도 공간을 건넌다',
        '비열',
      ],
      correctIndex: 2,
      why: '③은 햇볕이다. 진공에서도 가능한 길.',
      imageAsset: 'assets/science/practice/heat_three_paths_numbers.webp',
      whyPoints:
          '① 전도 (손잡이)\n'
          '② 대류 (국)\n'
          '③ 복사 (햇볕)',
    ),
    SciencePredictItem(
      id: 'P-TH-02-P-28',
      question: '그림의 냄비에서 세 길이 같이 있는 까닭은?',
      choices: [
        '손잡이는 고체, 국은 유체, 햇볕은 공간을 건너서',
        '모두 전도라서',
        '모두 대류라서',
        '비열을 계산해서',
      ],
      correctIndex: 0,
      why: '한 냄비에도 일이 다르면 길이 여럿이다. 이름을 먼저 외우지 마라.',
      imageAsset: 'assets/science/practice/heat_three_paths_numbers.webp',
      whyPoints:
          '① 전도 (손잡이)\n'
          '② 대류 (국)\n'
          '③ 복사 (햇볕)',
    ),
  ];

  static const List<SciencePredictItem> expand = [
    SciencePredictItem(
      id: 'P-TH-03-P-1',
      question: '비열이 크다는 말에 가까운 것은?',
      choices: [
        '같은 열을 받아도 온도가 잘 안 변한다',
        '온도가 잘 오른다',
        '열이 복사만 한다',
        '입자가 없다',
      ],
      correctIndex: 0,
      why: '1 kg을 1℃ 올리는 데 열이 더 필요하다는 성미. 숫자보다 성질로 읽는다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-2',
      question: '해안이 내륙보다 기온 변화가 작은 까닭에 가까운 것은?',
      choices: [
        '물의 비열이 커서 잘 안 뜨거워지고 잘 안 식어서',
        '바다가 전도해서',
        '공기가 진공이라서',
        '철길 틈 때문에',
      ],
      correctIndex: 0,
      why: '물이 기온을 부드럽게 만든다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-3',
      question: '뚝배기는 오래 따뜻하고 프라이팬은 빨리 뜨거워지는 까닭은?',
      choices: [
        '뚝배기 쪽이 비열이 크고, 팬 쪽이 작아서',
        '뚝배기가 복사해서',
        '팬이 열을 받지 않아서',
        '물이 없어서이다',
      ],
      correctIndex: 0,
      why: '온도 변화가 작아야 하면 비열이 큰 쪽을 고른다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-4',
      question: '자동차 냉각수로 물을 쓰는 까닭에 가까운 것은?',
      choices: [
        '비열이 커 엔진이 갑자기 뜨거워지는 것을 막으려고',
        '물이 전도가 없어서',
        '물이 팽창하지 않아서',
        'Q=cmΔT를 계산하려고',
      ],
      correctIndex: 0,
      why: '잘 안 변하는 성미를 쓰는 것이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-5',
      question: '여름 철길에 틈을 남기는 까닭은?',
      choices: [
        '더워지면 레일이 늘어날 자리를 주려고',
        '그림자를 넣으려고',
        '대류를 만들려고',
        '비열을 줄이려고',
      ],
      correctIndex: 0,
      why: '열팽창. 입자 사이가 멀어져 길어진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-6',
      question: '온도가 오르면 부피가 늘어나는 입자 말은?',
      choices: [
        '움직임이 활발해져 사이가 멀어진다',
        '입자가 사라진다',
        '사이가 무조건 가까워진다',
        '열이 차가워진다',
      ],
      correctIndex: 0,
      why: '팽창의 이유. 1강의 뒤집힌 말과 연결한다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-7',
      question: '뜨거운 금속 뚜껑이 잘 안 열릴 때 뚜껑에 뜨거운 물을 부으면 열기 쉬운 이유는?',
      choices: [
        '뚜껑이 병보다 빨리 팽창해서 느슨해진다',
        '병이 먼저 줄어들어서',
        '뚜껑의 비열이 0이라서',
        '복사가 멈춰서',
      ],
      correctIndex: 0,
      why: '같은 열에도 먼저 넓어지는 쪽이 있다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-8',
      question: '바이메탈이 휘는 까닭은?',
      choices: [
        '두 금속의 열팽창 정도가 달라서',
        '비열이 0이라서',
        '전도가 없어서',
        '진공이라서',
      ],
      correctIndex: 0,
      why: '잘 늘어나는 쪽이 더 길어져, 덜 늘어나는 쪽으로 휜다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-9',
      question: '같은 불을 켜도 물 한 컵과 물 한 솥의 온도가 오르는 빠르기가 다른 까닭은?',
      choices: [
        '솥이 복사해서',
        '데울 알갱이가 많아서 솥 쪽 온도 변화가 작아서',
        '컵의 질량이 0이라서',
        '전도가 없어서',
      ],
      correctIndex: 1,
      why: '열량은 옮겨 간 열의 양이다. 질량이 크면 온도 변화가 작다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-10',
      question: '어떤 물질 1 kg의 온도를 1℃ 올리는 데 필요한 열의 양을 무엇이라 하는가?',
      choices: [
        '압력',
        '열평형',
        '비열',
        '알짜힘',
      ],
      correctIndex: 2,
      why: '‘물이 잘 안 변한다’는 성미로 읽는다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-11',
      question: '질량이 같은 물과 식용유에 같은 불로 같은 시간 열을 줬더니 식용유가 더 뜨거워졌어요. 까닭은?',
      choices: [
        '식용유가 열을 더 많이 받아서',
        '물은 온도를 올리는 데 더 많은 열이 필요해서',
        '물이 열을 받지 않아서',
        '식용유 입자가 더 무거워서',
      ],
      correctIndex: 1,
      why: '받은 열은 같은데 식용유의 온도가 더 올랐다면, 물은 같은 온도를 올리는 데 더 많은 열이 드는 물질이다. 이 성질을 비열이라 하고, 계산식은 상급 학년에서 다룬다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-12',
      question: '온도계 기둥에 에탄올을 쓰는 까닭에 가까운 것은?',
      choices: [
        '에탄올이 물보다 잘 늘어나서',
        '에탄올이 전도가 없어서',
        '에탄올의 비열이 0이라서',
        '복사가 멈춰서',
      ],
      correctIndex: 0,
      why: '같은 액체라도 늘어나는 정도가 다르다. 잘 늘어나는 쪽이 기둥으로 읽히기 쉽다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-13',
      question: '같은 온도 상승에서 늘어나기 쉬운 순으로 가까운 것은?',
      choices: [
        '고체 > 액체 > 기체',
        '셋이 항상 같다',
        '고체보다 액체가, 액체보다 기체가 보통 더 잘 넓어진다',
        '기체는 줄어들기만 한다',
      ],
      correctIndex: 2,
      why: '고체는 자리가 묶여 조금, 액체는 더, 기체는 더 잘 넓어진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-14',
      question: '식으면 길이·부피에 가까운 말은?',
      choices: [
        '더 늘어난다',
        '입자 수가 늘어난다',
        '사이가 다시 가까워져 줄어든다',
        '비열이 0이 된다',
      ],
      correctIndex: 2,
      why: '열팽창의 반대가 수축이다. 움직임이 둔해지면 사이가 좁아진다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-15',
      question: '바이메탈을 데울 때 잘 늘어나는 금속 쪽에 가까운 말은?',
      choices: [
        '더 짧아져 안쪽이 된다',
        '사라져 비열이 된다',
        '전도가 멈춘다',
        '더 길어져 바깥으로 밀린다',
      ],
      correctIndex: 3,
      why: '붙어 있으니 직선으로 못 가고, 덜 늘어나는 금속 쪽으로 휜다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-16',
      question: '온도 조절기에 바이메탈을 쓰는 까닭은?',
      choices: [
        '휘어 스위치를 밀거나 당길 수 있어서',
        '비열이 0이라서',
        '진공이 필요해서',
        'Q=cmΔT를 계산하려고',
      ],
      correctIndex: 0,
      why: '휘는 마법이 아니라, 늘어남이 달라서 생기는 몸짓이다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-17',
      question: '비열에 대한 설명으로 알맞지 않은 것은?',
      choices: [
        '크면 같은 열에도 온도가 잘 안 변한다',
        '물은 해안 기온을 부드럽게 만든다',
        '냉각수·뚝배기는 물이 큰 성미를 쓴다',
        '온도가 오르면 입자 사이가 가까워진다는 말이다',
      ],
      correctIndex: 3,
      why: '사이가 멀어지는 쪽은 열팽창이다. 비열은 온도가 잘 안 변하는 성미다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-18',
      question: '음식을 빨리 익히려면 가까운 선택은?',
      choices: [
        '비열이 큰 뚝배기',
        '비열이 작은 프라이팬처럼 온도가 빨리 오르는 쪽',
        '진공이 필수인 쪽',
        '전도가 없는 쪽',
      ],
      correctIndex: 1,
      why: '온도 변화가 작아야 하면 큰 쪽, 빨리 변해야 하면 작은 쪽을 고른다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-19',
      question: '여름 철길이 늘어나는 것을 전도로 읽으면?',
      choices: [
        '맞는 해석이다',
        '손잡이(전도)의 길로 샌 말이다. 오늘은 입자 사이가 멀어져 길어진 팽창이다',
        '대류의 정의다',
        '샤를의 정의다',
      ],
      correctIndex: 1,
      why: '다른 개념을 끌어오지 마라. 틈은 이웃 레일과 부딪치지 말라고 남긴 자리다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-20',
      question: '온도가 올라 길이·부피가 늘어나는 일을 무엇이라 하는가?',
      choices: [
        '비열',
        '열평형',
        '열팽창',
        '복사',
      ],
      correctIndex: 2,
      why: '움직임↑ 사이가 멀어짐. 식으면 수축.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-21',
      question: '뚜껑에 뜨거운 물을 부으면 병이 아니라 뚜껑이 먼저 느슨해지기 쉬운 까닭은?',
      choices: [
        '병이 먼저 줄어들어서',
        '같은 열에도 뚜껑이 병보다 빨리 넓어져서',
        '중력이 꺼져서',
        '복사가 멈춰서',
      ],
      correctIndex: 1,
      why: '물질마다 늘어나는 정도가 다르다. 먼저 넓어지는 쪽이 있다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-22',
      question: '물이 기온·엔진을 부드럽게 만드는 한 줄은?',
      choices: [
        '비열이 커서 잘 안 뜨거워지고 잘 안 식는다',
        '팽창하지 않는다',
        '전도가 없다',
        '입자 사이가 항상 가깝다',
      ],
      correctIndex: 0,
      why: '해안·냉각수·뚝배기가 그 성미를 쓰는 자리다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-23',
      question: '바이메탈이 휘는 것을 마법이라고 하면?',
      choices: [
        '맞다',
        '비열이 0이라서 맞다',
        '틀리다. 두 금속의 늘어남이 달라 덜 늘어나는 쪽으로 휜다',
        '진공이라서 맞다',
      ],
      correctIndex: 2,
      why: '팽창 차이다. 잘 늘어나는 쪽이 바깥으로 밀린다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-24',
      question: '해안 기온이 부드러운 것과 철길 틈을 한 말로 섞으면?',
      choices: [
        '정확한 요약이다. 둘 다 비열이다',
        '어색하다. 해안은 비열, 틈은 열팽창이다',
        '둘 다 복사다',
        '둘 다 대류다',
      ],
      correctIndex: 1,
      why: '물이 느린 성미와, 철이 늘어나는 일을 가르라.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-25',
      question: '노란 금속과 회색 금속을 붙인 바이메탈을 가열하면 노란 쪽이 바깥으로 휜다. 그 까닭은?',
      choices: [
        '노란 쪽이 더 잘 늘어나서, 덜 늘어나는 회색 쪽으로 휘기 때문에',
        '회색 쪽이 사라져서',
        '비열을 계산해서',
        '복사가 멈춰서',
      ],
      correctIndex: 0,
      why: '잘 늘어나는 쪽이 바깥이다. 덜 늘어나는 쪽으로 휜다.',
    ),
    SciencePredictItem(
      id: 'P-TH-03-P-26',
      question: '붙여 만든 바이메탈이 차가울 때 곧은 까닭은?',
      choices: [
        '두 금속의 길이가 아직 비슷해서',
        '열이 복사만 해서',
        '질량이 없어서',
        '대류가 없어서',
      ],
      correctIndex: 0,
      why: '붙어 있어도 늘어남 차이가 작으면 휘지 않는다. 더워져야 차이가 난다.',
    ),
  ];
}
