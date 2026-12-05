// 생성 파일: tool/prereq.py g3u19 로 content/g3u19_prereq.md 에서 만든다. 손으로 고치지 말고 원고를 고친 뒤 다시 실행.
// ignore_for_file: lines_longer_than_80_chars

import '../../template/math_style.dart';
import '../g1_u05_force.dart' show g1u05;
import '../g2_u14_electricity.dart' show g2u14;

/// 단원 들어가기 전 연관 개념 O/X (6문장 · 60 % 이상이면 통과).
final g3u19Prereq = MathPrereq(
  items: const [
    MathPrereqItem(statement: '같은 시간 동안 더 먼 거리를 이동한 물체가 더 빠르다.', isTrue: true, explain: '속력은 단위 시간 동안 이동한 거리라서, 같은 시간에 더 멀리 가면 더 빨라요.', conceptId: 'speed_def'),
    MathPrereqItem(statement: '속력의 단위로 m/s, km/h를 쓰며, 둘 다 「거리 ÷ 시간」의 단위이다.', isTrue: true, explain: 'm/s는 1초에 몇 m, km/h는 1시간에 몇 km를 가는지 나타내요.', conceptId: 'speed_def'),
    MathPrereqItem(statement: '중력은 지구가 물체를 지구 중심 쪽으로 끌어당기는 힘이다.', isTrue: true, explain: '중력은 늘 지구 중심 쪽, 곧 연직 아래로 작용해요.', conceptId: 'gravity'),
    MathPrereqItem(statement: '질량이 1 kg인 물체의 무게는 1 N이다.', isTrue: false, explain: '지구에서 질량 1 kg인 물체의 무게는 약 9.8 N이에요.', conceptId: 'gravity'),
    MathPrereqItem(statement: '마찰력은 물체의 운동을 방해하는 방향으로 작용한다.', isTrue: true, explain: '마찰력은 움직이거나 움직이려는 방향과 반대로 작용해요.', conceptId: 'friction'),
    MathPrereqItem(statement: '전기 에너지는 다른 형태의 에너지로 바뀔 수 없다.', isTrue: false, explain: '전기 에너지는 전등에서 빛에너지, 전열기에서 열에너지, 선풍기에서 운동 에너지로 바뀌어요.', conceptId: 'energy_change'),
  ],
  concepts: [
    MathPrereqConcept(id: 'speed_def', unitLabel: '초등 5 「물체의 운동」', name: '속력', review: const [
      '초등학교에서 배운 속력을 떠올려 볼게요.',
      '속력은 이동 거리를 걸린 시간으로 나눈 값이에요. 100 m를 20초에 가면 5 m/s예요.',
      '같은 시간이면 멀리 간 쪽이, 같은 거리면 짧은 시간에 간 쪽이 더 빨라요.',
    ]),
    MathPrereqConcept(id: 'gravity', unitLabel: '중1 「힘의 작용」', name: '중력과 무게', review: const [
      '중1 「힘의 작용」에서 배운 중력과 무게를 다시 볼게요.',
      '중력은 지구가 물체를 끌어당기는 힘이고, 그 크기를 무게라고 해요. 단위는 N(뉴턴)이에요.',
      '지구에서 질량 1 kg인 물체의 무게는 약 9.8 N이에요. 질량은 장소와 관계없지만 무게는 장소에 따라 달라져요.',
    ], linkLabel: '중1 「힘의 작용」 개념정리 전체 보기', linkUnit: () => g1u05),
    MathPrereqConcept(id: 'friction', unitLabel: '중1 「힘의 작용」', name: '마찰력', review: const [
      '중1 「힘의 작용」에서 배운 마찰력을 떠올려 볼게요.',
      '바닥에서 미는 상자는 마찰력 때문에 잘 미끄러지지 않고, 밀기를 멈추면 서서히 멈춰요.',
      '이번 단원에서는 마찰이 운동 에너지를 열에너지로 바꾸는 모습을 봐요.',
    ], linkLabel: '중1 「힘의 작용」 개념정리 전체 보기', linkUnit: () => g1u05),
    MathPrereqConcept(id: 'energy_change', unitLabel: '중2 「전기와 자기」', name: '에너지 전환', review: const [
      '중2 「전기와 자기」에서 배운 에너지 전환을 떠올려 볼게요.',
      '전기 에너지는 빛 · 열 · 소리 · 운동 에너지로 바뀌어요.',
      '에너지는 모양이 바뀔 뿐 전체 양은 그대로예요. 이번 단원에서는 위치 에너지와 운동 에너지 사이의 전환을 봐요.',
    ], linkLabel: '중2 「전기와 자기」 개념정리 전체 보기', linkUnit: () => g2u14),
  ],
);
