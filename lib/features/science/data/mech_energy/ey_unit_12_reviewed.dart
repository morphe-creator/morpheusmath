import 'package:morpheusmath/features/science/data/mech_energy/ey_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_unit_12.dart';

/// Hand-authored review additions kept separate from the Word generator output.
final reviewedEyUnit12 = EyUnit(
  topicId: eyUnit12.topicId,
  title: eyUnit12.title,
  sections: eyUnit12.sections,
  figures: eyUnit12.figures,
  conceptItems: eyUnit12.conceptItems,
  practiceItems: List.unmodifiable([
    ...eyUnit12.practiceItems,
    ..._springItems,
  ]),
);

const _springItems = [
  EyItem(
    id: 'T-16',
    kind: EyItemKind.type,
    label: 'T-16',
    stem:
        '같은 용수철(k=60 N/m)과 물체(m=0.30 kg)로 수평 진자와 연직 진자를 만들었다. 각자 평형에서 0.020 m 벗어난 곳(연직은 아래쪽)에서 정지 상태로 놓는다. 마찰, 공기 저항, 용수철의 질량은 무시하고 g=10 m/s²이다. 출발점에서 평형까지 운동 에너지 증가량은 수평과 연직에서 각각 얼마인가?',
    choices: [
      '0.012 J, 0.072 J',
      '0.012 J, 0.060 J',
      '0.012 J, 0.012 J',
      '0.060 J, 0.012 J',
      '0.012 J, 0.132 J',
    ],
    correctIndex: 2,
    solution:
        '수평에서는 탄성 퍼텐셜 에너지 ½×60×0.020²=0.012 J이 운동 에너지로 바뀌어요. 연직 평형의 늘어난 길이는 mg/k=0.050 m예요. 0.070 m에서 0.050 m로 돌아오면 탄성 퍼텐셜이 0.072 J 감소하지만 물체가 올라가면서 중력 퍼텐셜이 0.060 J 증가해요. 남은 0.012 J만 운동 에너지로 바뀌어요.',
    wrongReasons: [
      '연직의 0.072 J는 탄성 퍼텐셜 감소량이에요. 높아지면서 증가한 중력 퍼텐셜을 빼야 해요.',
      '0.060 J는 연직의 중력 퍼텐셜 증가분이에요. 운동 에너지에는 탄성 퍼텐셜의 변화도 함께 반영해요.',
      null,
      '수평에서는 높이가 일정해서 중력 퍼텐셜 변화가 없어요.',
      '연직 물체가 위로 이동하므로 중력 퍼텐셜 증가를 탄성 퍼텐셜 감소분에서 빼야 해요.',
    ],
  ),
  EyItem(
    id: 'T-17',
    kind: EyItemKind.type,
    label: 'T-17',
    stem:
        '질량 0.60 kg인 물체가 용수철 상수 120 N/m인 연직 용수철 끝에 연결되어 있다. 자연 길이에서 정지한 물체를 놓았다. 공기 저항 및 용수철의 질량은 무시하며 훅 법칙이 성립하고 g=10 m/s²이다. 가장 아래에서 자연 길이 기준 늘어난 길이와, 평형을 지날 때 운동 에너지는?',
    choices: [
      '0.050 m, 0.15 J',
      '0.10 m, 0.30 J',
      '0.10 m, 0.60 J',
      '0.10 m, 0.15 J',
      '0.050 m, 0.30 J',
    ],
    correctIndex: 3,
    solution:
        '평형에서는 kx₀=mg이므로 x₀=0.050 m예요. 자연 길이에서 정지하면 평형보다 0.050 m 위에서 출발해요. 그래서 아래쪽 끝은 자연 길이보다 0.10 m 늘어난 곳이에요. 평형까지 내려올 때 중력 퍼텐셜 0.30 J를 잃고 그중 ½×120×0.050²=0.15 J를 탄성 퍼텐셜로 저장해요. 남은 0.15 J가 운동 에너지예요.',
    wrongReasons: [
      '0.050 m는 평형에서의 늘어난 길이예요. 아래쪽 끝은 평형보다 그만큼 더 아래예요.',
      '0.30 J는 중력 퍼텐셜 감소량이에요. 용수철에 저장된 0.15 J를 빼요.',
      '출발에서 평형까지 내려간 거리는 0.050 m예요. 0.10 m는 처음에서 가장 아래까지의 거리예요.',
      null,
      '평형과 아래쪽 끝을 구별하고, 중력 퍼텐셜 감소량이 운동과 탄성 퍼텐셜로 나뉨을 확인해요.',
    ],
  ),
  EyItem(
    id: 'T-18',
    kind: EyItemKind.type,
    label: 'T-18',
    stem:
        '용수철 상수 100 N/m, 물체 질량 0.50 kg인 같은 모형 A(수평)와 B(연직)가 있다. 두 모형 모두 자연 길이에서 0.080 m 늘어난 곳에 정지 상태로 두었다가 놓는다. 마찰·공기 저항·용수철 질량은 무시하고 g=10 m/s²이다. 최대 속력 v_A:v_B와 주기 T_A:T_B는 각각?',
    choices: ['8:3, 1:1', '1:1, 1:1', '3:8, 1:1', '8:3, 8:3', '8:5, 1:1'],
    correctIndex: 0,
    solution:
        'A의 평형은 자연 길이이고, B의 평형은 자연 길이보다 mg/k=0.050 m 늘어난 곳이에요. 따라서 진폭은 0.080 m와 0.030 m예요. 두 모형의 각진동수는 모두 √(k/m)이므로 최대 속력은 진폭에 비례해 8:3, 주기는 1:1이에요.',
    wrongReasons: [
      null,
      '출발점의 늘어난 길이는 같지만 평형점이 달라 진폭도 달라요.',
      '수평 A가 평형에서 더 멀리 출발하므로 최대 속력도 더 커요.',
      '이상적인 용수철 진자의 주기에는 진폭이 들어가지 않아요.',
      '0.050 m는 B의 평형 늘어난 길이예요. 진폭은 0.080−0.050=0.030 m예요.',
    ],
  ),
];
