import 'package:morpheusmath/features/science/data/science_fluid_format.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 부력(P-FL-03) 연습의 풀형·생성형 틀. 승인된 시범 초안(2026-10-03)을 옮겼다.
///
/// 슬롯 id는 `physics_topic_practice.dart`의 같은 문항 id와 같다(그 자리를 이 소스가 채운다).
class ScienceBuoyancySources {
  ScienceBuoyancySources._();

  static final List<ScienceItemSource> all = [
    pool1,
    pool2,
    pool3,
    pool4,
    gen3,
    pool7,
    pool8,
    gen1,
    pool10,
    gen2,
    pool12,
    pool13,
    pool15,
    pool16,
    pool17,
    pool20,
    gen4,
    gen5,
    pool24,
  ];

  // ===========================================================================
  // 보기 풀 (개념·이유 문제). 정답 후보 3 × 오답 후보 풀에서 정답 1 + 오답 3을 뽑는다.
  // ===========================================================================

  // 문제 1 · B-P1 부력의 뜻
  static const ScienceChoicePool pool1 = ScienceChoicePool(
    slotId: 'P-FL-03-P-1',
    question: '부력을 가장 알맞게 설명한 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '물 같은 액체가 잠긴 물체를 위로 밀어 올리는 힘', note: '물속에서 몸이 가벼워지는 것은 물이 위로 밀어 주는 힘 때문이다. 이 힘의 이름이 부력이다.'),
      ScienceChoiceCandidate(id: 'A2', text: '액체가 물체를 아래에서 위로 받쳐 올려 주는 힘', note: '물이나 기름 같은 액체는 잠긴 물체를 위로 받친다. 중력에 맞서는 이 힘이 부력이다.'),
      ScienceChoiceCandidate(id: 'A3', text: '중력과 반대 방향인 위쪽으로 액체가 주는 힘', note: '부력은 중력과 반대로 위를 향한다. 중력은 사라지지 않고 두 힘이 함께 작용한다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '지구가 물체를 물속의 아래쪽으로 끌어당기는 힘의 크기', note: '그것은 중력이다. 부력은 그에 맞서 위로 미는 힘이다.', tag: '중력과 혼동', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D2', text: '물이 물체를 옆쪽으로 밀어 멀리 흘려보내는 힘의 크기', note: '부력은 옆이 아니라 위쪽으로 작용한다.', tag: '방향 혼동'),
      ScienceChoiceCandidate(id: 'D3', text: '물속에서 물체가 지닌 질량을 줄여 가볍게 만드는 힘', note: '질량은 변하지 않고, 위로 미는 힘이 맞설 뿐이다.', tag: '질량이 줄어든다'),
      ScienceChoiceCandidate(id: 'D4', text: '물체 안쪽에서 생겨나 물에 가라앉지 않게 하는 힘', note: '부력은 물이 물체에 주는 힘이지 물체 안의 힘이 아니다.', tag: '물체 속 힘'),
      ScienceChoiceCandidate(id: 'D5', text: '물체가 물 위에 떠 있을 때에만 새로 생겨나는 힘', note: '가라앉은 물체도 부력을 받는다.', tag: '뜰 때만 있다'),
      ScienceChoiceCandidate(id: 'D6', text: '공기가 물체를 위에서 아래로 눌러 물속에 밀어 넣는 힘', note: '부력은 아래가 아니라 위로 향한다.', tag: '방향 혼동'),
      ScienceChoiceCandidate(id: 'D7', text: '물이 물체를 자석처럼 수면 쪽으로 세게 끌어당기는 힘', note: '물은 자석처럼 당기지 않고 아래에서 받쳐 민다.', tag: '끌어당긴다는 오해'),
      ScienceChoiceCandidate(id: 'D8', text: '물체가 물을 아래로 밀어낼 때 물체가 얻게 되는 에너지', note: '부력은 에너지가 아니라 힘이다.', tag: '에너지로 혼동'),
    ],
  );

  // 문제 2 · B-P14 배 수수께끼 확인
  static const ScienceChoicePool pool2 = ScienceChoicePool(
    slotId: 'P-FL-03-P-2',
    question: '수만 톤짜리 쇠배는 물에 뜨는데, 손톱만 한 쇠못은 물에 던지면 가라앉는다. 이 수수께끼에서 알 수 있는 것으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '뜨는지는 무게만이 아니라 부력과 중력의 겨루기로 정해진다', note: '무거운 배도 뜨고 가벼운 못도 가라앉는다. 무게만이 아니라 위로 미는 부력과 아래로 당기는 중력의 겨루기가 결과를 정한다.'),
      ScienceChoiceCandidate(id: 'A2', text: '무거운 쇠배도 물에 뜰 수 있어서 무게만으로는 결과를 알 수 없다', note: '수만 톤의 배가 뜨는 것을 보면 무겁다고 반드시 가라앉는 것은 아니다. 뜨고 가라앉는 것은 무게 하나로 정해지지 않는다.'),
      ScienceChoiceCandidate(id: 'A3', text: '무거워도 물에 뜨는 물체가 있고 가벼워도 가라앉는 물체가 있다', note: '쇠배는 무거워도 뜨고 쇠못은 가벼워도 가라앉는다. 이 두 사례로 무게와 결과가 곧바로 이어지지 않음을 알 수 있다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물체가 무거울수록 물 위에 더 잘 뜨는 것이 언제나 성립한다', note: '무거운 돌은 가라앉는다. 무게 하나로는 정해지지 않는다.', tag: '무거울수록 뜬다'),
      ScienceChoiceCandidate(id: 'D2', text: '물체가 가벼울수록 물 위에 더 잘 뜨는 것이 언제나 성립한다', note: '가벼운 쇠못은 가라앉았다. 이 수수께끼와도 맞지 않는다.', tag: '가벼울수록 뜬다'),
      ScienceChoiceCandidate(id: 'D3', text: '쇠못처럼 물에 가라앉는 물체는 물이 주는 부력을 조금도 받지 못한다', note: '가라앉는 물체도 부력을 받는다. 중력보다 작을 뿐이다.', tag: '가라앉으면 부력이 없다', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D4', text: '같은 쇠로 만든 물체는 크기와 모양이 달라도 늘 같은 결과가 나온다', note: '같은 쇠로 만들어도 쇠배는 뜨고 쇠못은 가라앉았다.', tag: '같은 재료면 같은 결과'),
      ScienceChoiceCandidate(id: 'D5', text: '물은 물체를 위로 밀지 않고 아래로 누르기만 해서 무거운 쪽이 이긴다', note: '물은 잠긴 물체를 위로 민다. 그 부력이 중력과 겨룬다.', tag: '물은 위로 밀지 않는다', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D6', text: '쇠못은 너무 작아서 물이 위로 밀어 올리는 힘이 거의 생기지 않는다', note: '작은 물체도 물속에 잠기면 부력을 받는다.', tag: '작으면 부력이 없다', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D7', text: '물체가 크기만 크면 무게와 상관없이 물에 뜨게 되어 있다', note: '큰 쇠덩이도 가라앉는다. 크기 하나로도 정해지지 않는다.', tag: '크면 뜬다'),
      ScienceChoiceCandidate(id: 'D8', text: '수만 톤짜리 쇠배는 실제로는 무게가 거의 없어서 물에 뜨는 것이다', note: '수만 톤의 무거운 물체다. 가벼워서 뜨는 것이 아니다.', tag: '배는 사실 가볍다'),
    ],
  );

  // 문제 3 · B-P2 부력의 방향
  static const ScienceChoicePool pool3 = ScienceChoicePool(
    slotId: 'P-FL-03-P-3',
    question: '가만히 있는 물에 잠긴 물체가 받는 부력의 방향은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '중력과 반대로 향하는 위쪽', note: '부력은 아래로 당기는 중력에 맞서 물체를 받치는 힘이라서, 깊이와 상관없이 위쪽을 향한다.'),
      ScienceChoiceCandidate(id: 'A2', text: '물체의 움직임과 상관없이 늘 위쪽', note: '가만히 있는 물에서 부력은 물체의 움직임과 상관없이 위쪽이다. 물이 아래 면을 더 세게 밀기 때문이다.'),
      ScienceChoiceCandidate(id: 'A3', text: '지구 중심에서 멀어지는 위 방향', note: '부력은 중력과 정반대인 위 방향이다. 물속 깊이 들어가도 부력의 방향은 달라지지 않는다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '가라앉는 방향과 같은 아래쪽', note: '아래는 중력의 방향이다. 부력은 그 반대다.', tag: '중력과 혼동'),
      ScienceChoiceCandidate(id: 'D2', text: '가장 가까운 벽 쪽의 옆 방향', note: '수평 방향 힘은 서로 상쇄되고 부력은 위쪽이다.', tag: '옆으로 민다는 오해'),
      ScienceChoiceCandidate(id: 'D3', text: '물체를 처음 던진 사람의 방향', note: '던진 방향은 부력과 관계가 없다.', tag: '던진 방향이라는 오해'),
      ScienceChoiceCandidate(id: 'D4', text: '밀도가 큰 쪽을 향하는 방향', note: '부력은 밀도의 방향이 아니라 중력의 반대 방향이다.', tag: '밀도 방향으로 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '물체가 움직이는 방향과 같은 방향', note: '가라앉는 물체에서도 부력은 위쪽이다.', tag: '움직이는 쪽과 같다', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D6', text: '물이 흘러가는 쪽으로 향하는 방향', note: '부력은 물의 흐름과 관계없이 위쪽이다.', tag: '물 흐름 방향으로 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '물체 크기에 따라 달라지는 방향', note: '크기가 달라도 방향은 위쪽이다. 달라지는 것은 크기다.', tag: '크기에 따라 바뀐다'),
      ScienceChoiceCandidate(id: 'D8', text: '물체 둘레의 사방으로 향하는 방향', note: '사방에서 밀어도 그 합인 부력은 위쪽이다.', tag: '모든 방향이라는 오해'),
      ScienceChoiceCandidate(id: 'D9', text: '물체의 무거운 부분이 향하는 방향', note: '무거운 쪽이 어디든 부력은 위쪽이다.', tag: '무거운 쪽으로 향한다'),
    ],
  );

  // 문제 4 · B-P3 물속에서 몸이 가벼워지는 까닭
  static const ScienceChoicePool pool4 = ScienceChoicePool(
    slotId: 'P-FL-03-P-4',
    question: '물속에서 몸이 가벼워진 느낌이 드는 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '물이 몸을 위로 밀어 올려 아래로 당기는 힘의 일부에 맞서서', note: '중력은 그대로인데 위로 미는 부력이 더해진다. 그만큼 몸을 드는 데 힘이 덜 든다.'),
      ScienceChoiceCandidate(id: 'A2', text: '중력은 그대로이지만 위쪽을 향한 부력이 몸을 받쳐 주고 있어서', note: '몸에 중력과 부력이 함께 작용해 아래로 남는 힘이 줄어든다. 그래서 가벼운 느낌이 든다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물이 위로 받치는 만큼 몸을 들어 올리는 데 드는 힘이 줄어서', note: '받치는 힘이 있으니 들어 올릴 때 필요한 힘이 줄어든다. 물체의 질량은 그대로다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물속에서는 중력이 약해져서 몸을 아래로 끌어당기는 힘이 줄어서', note: '중력은 물속에서도 똑같다.', tag: '중력이 약해진다'),
      ScienceChoiceCandidate(id: 'D2', text: '물속에서는 몸을 이루는 물질의 질량이 줄어들어 가벼워진 것이어서', note: '질량은 변하지 않는다. 위로 미는 힘이 더해질 뿐이다.', tag: '질량이 줄어든다'),
      ScienceChoiceCandidate(id: 'D3', text: '물이 몸을 아래로 끌어당기던 힘이 사라지면서 가벼워져서', note: '물은 아래로 당기지 않는다. 위로 밀어 준다.', tag: '물이 당기는 힘이 사라짐', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D4', text: '물이 몸을 사방에서 똑같이 눌러 모든 힘이 서로 상쇄되어서', note: '깊은 아래쪽을 물이 더 세게 밀어 위로 힘이 남는다.', tag: '모든 힘이 상쇄'),
      ScienceChoiceCandidate(id: 'D5', text: '몸속에 들어 있던 공기가 물속에서 빠져나가 저절로 가벼워져서', note: '몸속 공기는 거의 빠지지 않는다.', tag: '몸속 공기 탓'),
      ScienceChoiceCandidate(id: 'D6', text: '물속에서는 지구와의 거리가 멀어져 지구가 당기는 힘이 줄어서', note: '물속이라고 지구와의 거리가 달라지지 않는다.', tag: '거리가 멀어진다'),
      ScienceChoiceCandidate(id: 'D7', text: '물에 닿은 몸이 물을 끌어당겨 물과 몸의 무게를 나누어 가져서', note: '물이 무게를 나눠 가지는 것이 아니라 위로 밀어 준다.', tag: '물과 무게를 나눈다'),
      ScienceChoiceCandidate(id: 'D8', text: '물속에서는 몸을 느끼는 감각이 둔해져서 가볍다고 느낄 뿐이어서', note: '실제로 위로 미는 부력이 있어서 가벼워지는 것이다.', tag: '느낌일 뿐이다'),
    ],
  );

  // 문제 7 · B-P4 물덩이가 가만히 있는 까닭
  static const ScienceChoicePool pool7 = ScienceChoicePool(
    slotId: 'P-FL-03-P-7',
    question: '물속에 눈에 보이지 않는 경계로 둘러싼 물덩이를 생각하면, 이 물덩이는 가라앉지도 떠오르지도 않고 가만히 있다. 그 까닭으로 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '주변의 물이 위로 받치는 힘이 물덩이가 받는 중력과 같아서', note: '물덩이도 무게가 있어 중력을 받는다. 가만히 있으니 위로 받치는 힘이 그와 같다.'),
      ScienceChoiceCandidate(id: 'A2', text: '아래로 당기는 중력과 주변 물이 위로 받치는 힘이 서로 맞서서', note: '두 힘의 크기가 같고 방향이 반대다. 합치면 0이라 물덩이는 움직이지 않는다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물덩이가 받는 중력만큼 주변의 물이 위로 받쳐 주고 있어서', note: '주변 물이 받치는 힘이 중력만큼이라 두 힘이 맞서 움직이지 않는다. 이 받치는 힘이 부력이다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물덩이는 물로 이루어져 있어서 중력을 받지 않아서', note: '물도 질량이 있어 중력을 받는다.', tag: '물은 중력이 없다'),
      ScienceChoiceCandidate(id: 'D2', text: '주변의 물이 위로 받치는 힘이 중력보다 조금 더 커서', note: '더 크면 물덩이는 떠오른다. 둘이 같아야 가만히 있다.', tag: '받치는 힘이 더 크다', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '물덩이가 가벼워서 주변의 물이 아래로 눌러도 못 움직여서', note: '가볍고 무거움이 아니라 두 힘의 균형이 이유다.', tag: '가벼워서 안 움직인다'),
      ScienceChoiceCandidate(id: 'D4', text: '물덩이 위쪽의 물만 누르고 아래쪽에서는 아무도 받치지 않아서', note: '아래쪽 물이 더 세게 위로 밀어 받친다.', tag: '위에서만 누른다'),
      ScienceChoiceCandidate(id: 'D5', text: '물덩이 주변의 물이 모두 정지해 있어서 아무 힘도 작용하지 않아서', note: '힘이 없는 것이 아니라 두 힘이 같아 합이 0이다.', tag: '가만있으면 힘이 없다'),
      ScienceChoiceCandidate(id: 'D6', text: '물덩이는 물과 같은 물질이라 서로 힘을 주고받지 않아서', note: '같은 물질끼리도 서로 밀고 받친다.', tag: '같은 물질은 힘이 없다'),
      ScienceChoiceCandidate(id: 'D7', text: '주변의 물이 아래로 누르는 힘이 중력보다 더 크게 작용해서', note: '아래로 더 크면 물덩이는 내려간다.', tag: '위가 아닌 아래로 눌러 안 움직인다', conflictsWith: ['D2']),
      ScienceChoiceCandidate(id: 'D8', text: '주변의 물이 물덩이를 위로 밀지 않고 옆에서만 눌러 잡고 있어서', note: '주변 물은 아래에서 더 세게 위로 받쳐 준다.', tag: '옆에서만 누른다'),
    ],
  );

  // 문제 8 · B-P5 부력의 크기
  static const ScienceChoicePool pool8 = ScienceChoicePool(
    slotId: 'P-FL-03-P-8',
    question: '물속에 완전히 잠긴 물체가 받는 부력의 크기와 같은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '물체가 밀어내어 자리를 비켜 준 물의 무게', note: '부력은 물체 자리에 있던 물덩이가 받던 중력과 같다. 그 물덩이가 곧 밀려난 물이다.'),
      ScienceChoiceCandidate(id: 'A2', text: '물체 자리에 있던 물덩이가 받던 중력', note: '물체를 그 자리에 넣어도 받치는 힘은 같다. 그래서 부력은 그 물덩이의 무게와 같다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물체의 부피와 같은 부피의 물덩이의 무게', note: '부력은 물체의 부피만큼의 물이 지닌 무게와 같다. 물체가 무거운지는 상관없다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물체 자신이 공기 중에서 갖는 무게', note: '물체의 무게는 부력과 달라서 가라앉거나 뜬다.', tag: '물체 무게와 같다', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D2', text: '물체가 담긴 그릇 속 물 전체의 무게', note: '밀어낸 물만 본다. 그릇 전체가 아니다.', tag: '그릇 속 물 전체'),
      ScienceChoiceCandidate(id: 'D3', text: '물체의 밀도를 g/cm³로 나타낸 값', note: '밀도와 부력은 서로 다른 양이다.', tag: '밀도 값과 같다'),
      ScienceChoiceCandidate(id: 'D4', text: '물체가 물속에 잠겨 있는 깊이를 잰 값', note: '완전히 잠기면 깊이와 상관없다.', tag: '깊이와 같다'),
      ScienceChoiceCandidate(id: 'D5', text: '물체의 질량과 물의 질량을 더한 합', note: '부력은 질량의 합이 아니라 밀어낸 물의 무게다.', tag: '질량을 더한다'),
      ScienceChoiceCandidate(id: 'D6', text: '물에 넣기 전 공기 중에서 잰 물체의 질량', note: '물체의 질량이나 무게와 부력은 다른 값이다.', tag: '공기 중 값'),
      ScienceChoiceCandidate(id: 'D7', text: '물체가 밀어내어 비켜 준 물의 부피를 잰 값', note: '밀어낸 물의 부피가 아니라 그 물의 무게와 같다.', tag: '부피와 무게를 혼동'),
      ScienceChoiceCandidate(id: 'D8', text: '물체의 무게에 밀어낸 물의 무게를 더한 값', note: '부력은 밀어낸 물의 무게와 같다. 물체의 무게를 더하지 않는다.', tag: '무게를 더한다'),
    ],
  );

  // 문제 10 · B-P6 물체가 뜨는 까닭
  static const ScienceChoicePool pool10 = ScienceChoicePool(
    slotId: 'P-FL-03-P-10',
    question: '물속에 잠긴 물체를 가만히 놓았더니 물 위로 떠올랐다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피의 물보다 가벼워 부력이 중력보다 커서', note: '물체가 같은 부피의 물덩이보다 가벼우면 받치는 힘이 남는다. 그 힘이 위로 물체를 밀어 올린다.'),
      ScienceChoiceCandidate(id: 'A2', text: '물체의 밀도가 물보다 작아 위로 미는 힘이 더 커서', note: '밀도가 작다는 것은 같은 부피에서 더 가볍다는 뜻이다. 그래서 부력이 중력을 이긴다.'),
      ScienceChoiceCandidate(id: 'A3', text: '같은 자리의 물덩이보다 물체가 가벼워 받치는 힘이 남아서', note: '같은 자리의 받치는 힘은 물덩이일 때와 같다. 물체가 가벼우니 위로 힘이 남아 뜬다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물체의 질량이 작아서 물이 받치는 힘이 더 크게 작용해서', note: '질량이 작아도 부피가 더 작거나 같으면 가라앉을 수 있다.', tag: '질량과 밀도 혼동', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D2', text: '물체의 부피가 커서 물이 더 많이 받쳐 주기 때문에', note: '큰 쇠덩이도 가라앉는다. 같은 부피로 견줘야 한다.', tag: '부피가 크면 뜬다'),
      ScienceChoiceCandidate(id: 'D3', text: '물체가 물속에서는 중력을 받지 않게 되어서', note: '중력은 물속에서도 그대로다.', tag: '중력이 없어진다'),
      ScienceChoiceCandidate(id: 'D4', text: '물체 안의 공기가 물을 아래로 밀어내서 가벼워져서', note: '물체의 밀도가 작은 것이 이유다.', tag: '공기가 밀어낸다'),
      ScienceChoiceCandidate(id: 'D5', text: '부력과 중력이 항상 같은 크기라서 위로 올라가서', note: '같으면 그 자리에 머문다. 부력이 더 커야 뜬다.', tag: '항상 같다'),
      ScienceChoiceCandidate(id: 'D6', text: '수면이 물체를 위에서 끌어당기는 힘이 작용해서', note: '수면이 당기는 것이 아니라 부력이 중력보다 큰 것이다.', tag: '수면이 끌어당긴다'),
      ScienceChoiceCandidate(id: 'D7', text: '물체의 모양이 길쭉해서 물이 아래에서만 받치기 때문에', note: '모양이 아니라 같은 부피일 때의 무게가 이유다.', tag: '모양 탓'),
      ScienceChoiceCandidate(id: 'D8', text: '물체가 단단해서 물에 부딪히면 위로 튕겨 올라가기 때문에', note: '단단함이 아니라 같은 부피의 물보다 가벼운지가 이유다.', tag: '단단해서 튕겨 오른다'),
      ScienceChoiceCandidate(id: 'D9', text: '물체의 겉이 매끄러워서 물이 물체를 위쪽으로 미끄러뜨려서', note: '겉의 매끄러움이 아니라 같은 부피일 때의 무게가 이유다.', tag: '매끄러워서 미끄러진다'),
    ],
  );

  // 문제 12 · B-P7 가라앉은 물체와 부력
  static const ScienceChoicePool pool12 = ScienceChoicePool(
    slotId: 'P-FL-03-P-12',
    question: '물속 바닥에 가라앉아 있는 돌에 대한 설명으로 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '부력을 받지만 돌의 무게보다 작아서 바닥이 나머지를 받친다', note: '돌은 부력을 받는다. 그 크기가 무게보다 작아서 가라앉고, 모자란 만큼은 바닥이 받쳐 준다.'),
      ScienceChoiceCandidate(id: 'A2', text: '위로 미는 부력이 있지만 돌의 무게보다 작아서 가라앉은 것이다', note: '부력이 무게보다 작으면 가라앉는다. 부력이 없는 것이 아니라 작을 뿐이다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물속의 돌이 가볍게 들리는 것은 부력이 돌을 받치기 때문이다', note: '가라앉은 돌도 부력을 받아 물 밖에서보다 가볍게 들린다. 다만 부력이 무게보다 작다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '가라앉았으므로 부력은 전혀 받지 않고 중력만 받는 상태이다', note: '가라앉은 돌도 밀어낸 물의 무게만큼 부력을 받는다.', tag: '부력이 없다', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '부력이 중력보다 커서 돌이 바닥에 꾹 눌려 있는 상태이다', note: '부력이 더 크면 돌은 떠오른다.', tag: '부력이 더 크다'),
      ScienceChoiceCandidate(id: 'D3', text: '바닥에 닿으면 부력의 방향이 위쪽에서 아래쪽으로 바뀌게 된다', note: '부력은 늘 위쪽이다.', tag: '방향이 바뀐다'),
      ScienceChoiceCandidate(id: 'D4', text: '물이 돌을 위에서 누르기만 할 뿐 아래에서는 전혀 밀지 않는다', note: '아래 면이 더 깊어 위로 미는 힘이 더 세다.', tag: '위에서만 누른다'),
      ScienceChoiceCandidate(id: 'D5', text: '돌이 무거워 물을 밀어내지 못하므로 부력이 생기지 않는다', note: '돌이 있는 자리의 물은 밀려난다. 무게와 상관없다.', tag: '밀어내지 못한다'),
      ScienceChoiceCandidate(id: 'D6', text: '가라앉은 돌에는 부력과 중력이 둘 다 사라지고 바닥만 작용한다', note: '중력과 부력은 그대로 작용한다.', tag: '모든 힘이 사라진다'),
      ScienceChoiceCandidate(id: 'D7', text: '물속에서 돌이 가볍게 느껴지는 것은 느낌일 뿐 위로 미는 힘은 없다', note: '실제로 위로 미는 부력이 있어 물 밖보다 가볍게 들린다.', tag: '가벼워진 것은 느낌', conflictsWith: ['A3', 'D1']),
      ScienceChoiceCandidate(id: 'D8', text: '바닥이 돌을 받쳐 주는 힘이 곧 부력이므로 부력은 바닥이 주는 힘이다', note: '부력은 물이 주는 힘이다. 바닥이 받치는 힘은 따로 있다.', tag: '바닥이 주는 힘이 부력'),
    ],
  );

  // 문제 13 · B-P9 쇠로 만든 배가 뜨는 까닭
  static const ScienceChoicePool pool13 = ScienceChoicePool(
    slotId: 'P-FL-03-P-13',
    question: '쇠로 만든 커다란 배가 물에 뜨는 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '속이 비어 있어 배 전체의 평균 밀도가 물보다 작아서', note: '쇠 덩어리는 가라앉지만 배는 속이 대부분 공기라 전체를 한 덩어리로 보면 같은 부피의 물보다 가볍다.'),
      ScienceChoiceCandidate(id: 'A2', text: '배 속이 대부분 공기로 차 있어서 같은 부피의 물보다 가벼워서', note: '쇠 벽 안쪽이 빈 공간이라 전체 질량에 비해 부피가 아주 크다. 그래서 평균 밀도가 물보다 작다.'),
      ScienceChoiceCandidate(id: 'A3', text: '넓게 잠겨 밀어낸 물의 무게가 배의 무게와 같아져서', note: '넓은 모양이라 밀어낼 수 있는 물의 양이 많다. 그 무게가 배의 무게와 같아지면 뜬다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '배에 쓰인 쇠가 물보다 밀도가 작은 특별한 쇠로 만들어져서', note: '쇠는 물보다 밀도가 훨씬 크다. 속이 빈 모양이 비결이다.', tag: '쇠 밀도가 물보다 작다'),
      ScienceChoiceCandidate(id: 'D2', text: '쇠는 바닷물 위에서는 지구가 당기는 힘을 거의 받지 않아서', note: '쇠도 중력을 받는다.', tag: '중력이 없어진다'),
      ScienceChoiceCandidate(id: 'D3', text: '배가 크면 부력이 중력보다 항상 크게 작용하기 때문에', note: '큰 쇠덩이도 가라앉는다. 속이 비어 있는지가 중요하다.', tag: '크면 무조건 뜬다', conflictsWith: ['A3', 'A1', 'A2']),
      ScienceChoiceCandidate(id: 'D4', text: '배 밑바닥이 물을 빨아들이며 위로 끌어올리는 힘이 있어서', note: '배는 물을 빨아들이지 않는다.', tag: '물을 빨아들인다'),
      ScienceChoiceCandidate(id: 'D5', text: '쇠가 물에 닿으면 가벼운 물질로 성질이 바뀌어서', note: '쇠가 물에서 다른 물질로 바뀌지 않는다.', tag: '쇠가 변한다'),
      ScienceChoiceCandidate(id: 'D6', text: '엔진이 물을 계속 아래로 밀어내며 배를 위로 띄우기 때문에', note: '엔진이 꺼진 배도 뜬다.', tag: '엔진이 띄운다'),
      ScienceChoiceCandidate(id: 'D7', text: '배의 쇠는 물이 쇠를 위에서 눌러 아래로 가라앉히지 못해서', note: '물은 위에서도 누르지만 아래에서 더 세게 밀기에 위로 힘이 남는다.', tag: '물이 누르지 않는다'),
      ScienceChoiceCandidate(id: 'D8', text: '배 속의 공기가 쇠를 위로 밀어 올려 주어 쇠가 가라앉지 않아서', note: '공기가 밀어 올리는 것이 아니라 속이 비어 전체의 평균 밀도가 작아진다.', tag: '공기가 쇠를 밀어 올린다'),
      ScienceChoiceCandidate(id: 'D9', text: '배 바닥이 넓어서 쇠의 무게가 물 위에 넓게 퍼져 줄어들기 때문에', note: '넓게 퍼져도 무게는 그대로다. 더 많은 물을 밀어내 부력이 커지는 것이다.', tag: '무게가 퍼져서 줄어든다', conflictsWith: ['A3']),
    ],
  );

  // 문제 15 · B-P10 잠수함이 가라앉는 방법
  static const ScienceChoicePool pool15 = ScienceChoicePool(
    slotId: 'P-FL-03-P-15',
    question: '잠수함이 물속으로 가라앉으려고 할 때 하는 일로 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '탱크에 바닷물을 가득 채워 잠수함 전체의 무게를 늘린다', note: '무게가 늘면 평균 밀도가 커진다. 같은 부피의 바닷물보다 무거워지면 중력이 부력보다 커져 가라앉는다.'),
      ScienceChoiceCandidate(id: 'A2', text: '탱크에 물을 넣어 평균 밀도가 바닷물보다 더 커지게 한다', note: '평균 밀도가 바닷물보다 커지면 중력이 부력을 이긴다. 그래서 잠수함이 내려간다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물탱크를 채워 같은 부피의 바닷물보다 더 무겁게 만든다', note: '같은 부피의 바닷물보다 무거워지면 부력보다 중력이 커진다. 부피는 그대로이고 무게만 늘었다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '탱크의 물을 압축 공기로 내보내 몸체를 가볍게 만든다', note: '탱크를 비우면 가벼워져 떠오른다. 가라앉으려면 채워야 한다.', tag: '탱크를 비운다'),
      ScienceChoiceCandidate(id: 'D2', text: '선체 전체를 부풀려 몸체의 부피를 크게 늘려 놓는다', note: '부피가 커지면 부력이 커져 떠오른다.', tag: '부피를 키운다'),
      ScienceChoiceCandidate(id: 'D3', text: '탱크에 공기를 더 채워 평균 밀도를 크게 높여 놓는다', note: '공기를 채우면 가벼워져 떠오른다.', tag: '공기를 채운다'),
      ScienceChoiceCandidate(id: 'D4', text: '중력이 약한 더 깊은 곳으로 먼저 이동해 놓고 내려간다', note: '깊이 때문에 중력이 약해지지 않는다.', tag: '깊은 곳은 중력이 약하다'),
      ScienceChoiceCandidate(id: 'D5', text: '프로펠러로 바닷물을 위로 밀어 올려서 몸체를 눌러 내린다', note: '프로펠러는 앞으로 나아가는 데 쓰인다.', tag: '프로펠러가 누른다'),
      ScienceChoiceCandidate(id: 'D6', text: '선체 겉의 쇠를 얇게 벗겨 내서 가벼운 몸체로 바꿔 놓는다', note: '가벼워지면 더 잘 뜬다. 가라앉는 방법이 아니다.', tag: '쇠를 벗겨 가볍게'),
      ScienceChoiceCandidate(id: 'D7', text: '잠수함 안의 사람들이 모두 아래층으로 내려가 무게의 중심을 낮춘다', note: '사람이 움직여도 전체 무게와 부피는 그대로라 평균 밀도가 같다.', tag: '무게 중심을 낮춘다'),
      ScienceChoiceCandidate(id: 'D8', text: '선체를 아래쪽으로 기울여 중력을 더 세게 받게 방향을 바꾼다', note: '중력의 세기는 방향과 상관없다. 평균 밀도가 커져야 가라앉는다.', tag: '방향 때문에 중력이 커진다'),
    ],
  );

  // 문제 16 · B-P11 사해에서 몸이 쉽게 뜨는 까닭
  static const ScienceChoicePool pool16 = ScienceChoicePool(
    slotId: 'P-FL-03-P-16',
    question: '사해에서는 수영을 못 해도 몸이 물 위에 쉽게 뜬다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '소금이 많이 녹아 물의 밀도가 커서 부력이 커져서', note: '사해 물은 같은 부피에서 보통 물보다 훨씬 무겁다. 그만큼 몸을 받치는 부력이 커서 쉽게 뜬다.'),
      ScienceChoiceCandidate(id: 'A2', text: '사해 물의 밀도(약 1.2)가 몸보다 커서 몸이 가라앉지 않아서', note: '몸의 밀도는 물과 비슷하다. 사해 물이 더 무거우니 부력이 몸의 무게를 넘어 떠오른다.'),
      ScienceChoiceCandidate(id: 'A3', text: '소금물은 같은 부피에서 더 무거워 몸을 받치는 힘이 커서', note: '밀어낸 물이 같아도 소금물이 더 무거워 부력이 커진다. 그래서 몸이 물 위로 올라온다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '사해에서는 지구의 중력이 약해서 몸이 가볍게 느껴져서', note: '사해라고 중력이 약하지 않다.', tag: '중력이 약하다'),
      ScienceChoiceCandidate(id: 'D2', text: '소금이 피부를 통해 몸속으로 들어가 몸의 밀도가 크게 작아져서', note: '소금이 몸속으로 들어가 가벼워지지 않는다.', tag: '소금이 몸을 가볍게 함'),
      ScienceChoiceCandidate(id: 'D3', text: '사해의 물이 매우 차가워서 몸이 오그라들어 가벼워지기 때문에', note: '온도가 아니라 소금물의 밀도가 이유다.', tag: '물이 차가워서 뜬다'),
      ScienceChoiceCandidate(id: 'D4', text: '소금 알갱이가 몸 아래에 두껍게 가득 쌓여 몸을 받쳐 올려서', note: '소금은 녹아 있고 쌓여서 받치지 않는다.', tag: '소금이 쌓여 받친다'),
      ScienceChoiceCandidate(id: 'D5', text: '사해는 물이 얕아서 물 아래 바닥이 몸을 받쳐 주기 때문에', note: '사해는 깊고, 바닥이 받쳐서 뜨는 것이 아니다.', tag: '물이 얕다'),
      ScienceChoiceCandidate(id: 'D6', text: '사해의 물은 보통의 물보다 같은 부피에서 질량이 작아서', note: '사해 물이 더 무겁다.', tag: '물이 더 가볍다', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D7', text: '사해의 물은 소금 때문에 끈적해져서 몸이 아래로 내려가지 못해서', note: '끈적임이 아니라 소금물의 밀도가 커 부력이 커진 것이다.', tag: '끈적여서 못 가라앉는다'),
      ScienceChoiceCandidate(id: 'D8', text: '몸이 짠 물을 흡수해서 크게 부풀어 올라 부피가 커져 가벼워져서', note: '몸은 짠 물을 흡수해 부풀지 않는다. 물의 밀도가 커진 것이 이유다.', tag: '몸이 부푼다', conflictsWith: ['D2']),
    ],
  );

  // 문제 17 · B-P12 짐을 실은 배가 더 잠기는 까닭
  static const ScienceChoicePool pool17 = ScienceChoicePool(
    slotId: 'P-FL-03-P-17',
    question: '물에 떠 있는 배에 짐을 더 실었더니 배가 조금 더 잠겼다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '무거워진 배를 받치려면 훨씬 더 많은 물을 밀어내야 해서', note: '부력이 배의 무게와 같아야 뜬다. 무거워지면 밀어낸 물이 더 많아야 해서 더 잠긴다.'),
      ScienceChoiceCandidate(id: 'A2', text: '무게가 늘어난 만큼 부력도 커져야 해서 잠기는 부분이 늘어서', note: '부력은 밀어낸 물의 무게다. 잠기는 부분이 늘어야 부력이 커져 늘어난 무게와 같아진다.'),
      ScienceChoiceCandidate(id: 'A3', text: '무거워진 배의 무게와 같도록 더 잠겨 밀어낸 물이 늘어서', note: '뜬 배의 부력은 배의 무게와 같다. 짐이 늘었으니 더 잠겨 부력을 키운다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '짐의 무게 때문에 부력이 사라져 배가 아래로 내려가서', note: '부력은 사라지지 않고 잠기는 부분이 늘어 더 커진다.', tag: '부력이 사라진다'),
      ScienceChoiceCandidate(id: 'D2', text: '배가 무거워지면 물이 배를 아래로 누르는 힘이 커지기 때문에', note: '물이 아래로 누르는 힘이 커지는 것이 아니다.', tag: '물이 더 누른다'),
      ScienceChoiceCandidate(id: 'D3', text: '짐을 싣는 순간 물의 밀도가 작아져서 부력이 약해졌기 때문에', note: '물의 밀도는 변하지 않는다.', tag: '물의 밀도가 변한다'),
      ScienceChoiceCandidate(id: 'D4', text: '짐 때문에 배의 부피가 줄어들어 물속으로 더 깊이 들어가서', note: '배의 부피는 거의 그대로다.', tag: '부피가 줄어든다'),
      ScienceChoiceCandidate(id: 'D5', text: '짐이 늘어난 만큼 중력이 더 세져 부력을 이겨 버려서', note: '무게가 늘 뿐 중력의 세기가 세지는 것이 아니고, 더 잠겨 균형을 이룬다.', tag: '중력이 세진다', conflictsWith: ['D1']),
      ScienceChoiceCandidate(id: 'D6', text: '배가 이미 가라앉기 시작한 것이라 곧 완전히 잠기게 되어서', note: '더 잠기는 것은 새로 균형을 찾는 것이다.', tag: '가라앉는 중이다'),
      ScienceChoiceCandidate(id: 'D7', text: '짐을 실으면 배 전체의 평균 밀도가 작아져서 더 깊이 들어가서', note: '짐을 실으면 무게가 늘어 평균 밀도가 커진다. 그래서 더 잠긴다.', tag: '짐을 실으면 밀도가 작아진다'),
      ScienceChoiceCandidate(id: 'D8', text: '짐을 실으면 배 바닥에서 물이 받쳐 주는 넓이가 줄어 더 내려가서', note: '배의 바닥 넓이는 그대로다. 더 잠겨 밀어낸 물이 늘어난다.', tag: '받치는 넓이가 줄어든다'),
    ],
  );

  // 문제 20 · B-P8 깊이와 부력
  static const ScienceChoicePool pool20 = ScienceChoicePool(
    slotId: 'P-FL-03-P-20',
    question: '공을 물속에 완전히 잠기게 한 뒤 더 깊이 내려 보냈다. 공이 받는 부력은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '처음과 같다. 밀어낸 물의 양이 그대로이기 때문이다', note: '완전히 잠긴 공이 밀어내는 물은 공의 부피만큼으로 깊이와 상관없다. 그래서 부력도 그대로다.'),
      ScienceChoiceCandidate(id: 'A2', text: '달라지지 않는다. 같은 부피의 물덩이 무게는 깊이가 달라도 같다', note: '깊은 곳이든 얕은 곳이든 공의 부피만큼의 물이 지닌 무게는 같다. 그래서 부력도 같다.'),
      ScienceChoiceCandidate(id: 'A3', text: '변하지 않는다. 공의 부피만큼 물을 밀어내는 것은 같기 때문이다', note: '부력은 밀어낸 물의 무게이고 그 양은 공의 부피로 정해진다. 깊이는 상관이 없다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '깊어질수록 커진다. 위에서 누르는 물이 더 많아지기 때문이다', note: '깊을수록 위아래에서 누르는 힘이 함께 커져 차이는 거의 같다.', tag: '깊을수록 커진다'),
      ScienceChoiceCandidate(id: 'D2', text: '깊어질수록 작아진다. 물이 더 차가워져서 힘이 줄기 때문이다', note: '온도가 아니라 밀어낸 물의 양이 부력을 정한다.', tag: '깊을수록 작아진다'),
      ScienceChoiceCandidate(id: 'D3', text: '깊어질수록 커진다. 깊은 곳의 물이 더 무겁게 변하기 때문이다', note: '물의 밀도는 깊이에 따라 거의 달라지지 않는다.', tag: '깊은 물이 무거워진다', conflictsWith: ['D1']),
      ScienceChoiceCandidate(id: 'D4', text: '깊어질수록 작아진다. 깊은 곳은 중력이 약해지기 때문이다', note: '깊이 몇 m로 중력은 달라지지 않는다.', tag: '깊으면 중력이 약해짐', conflictsWith: ['D2']),
      ScienceChoiceCandidate(id: 'D5', text: '깊어질수록 작아진다. 공이 물에 눌려 부피가 크게 줄기 때문이다', note: '단단한 공의 부피는 거의 변하지 않는다.', tag: '부피가 줄어든다'),
      ScienceChoiceCandidate(id: 'D6', text: '깊어질수록 사라진다. 공이 물속 깊이 들어가면 부력이 없어진다', note: '완전히 잠겨도 부력은 계속 작용한다.', tag: '깊으면 부력이 없다'),
      ScienceChoiceCandidate(id: 'D7', text: '깊어질수록 커진다. 깊이만큼 더 많은 양의 물을 밀어내기 때문이다', note: '밀어낸 물의 양은 공의 부피로 정해져 깊이가 달라도 그대로다.', tag: '깊이만큼 더 밀어낸다'),
      ScienceChoiceCandidate(id: 'D8', text: '깊어질수록 작아진다. 위에서 눌러서 위로 밀지 못하기 때문이다', note: '위아래에서 누르는 힘이 함께 커져 그 차이인 부력은 거의 같다.', tag: '위에서 눌러 작아진다', conflictsWith: ['D1']),
    ],
  );

  // 문제 24 · B-P13 열기구가 뜨는 까닭 (조건부)
  static const ScienceChoicePool pool24 = ScienceChoicePool(
    slotId: 'P-FL-03-P-24',
    question: '열기구가 하늘로 떠오르는 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '데운 공기가 퍼져 전체의 평균 밀도가 바깥 공기보다 작아져서', note: '데운 공기는 같은 부피 안의 양이 줄어 가벼워진다. 열기구 전체가 바깥 공기보다 가벼워져 뜬다.'),
      ScienceChoiceCandidate(id: 'A2', text: '데워져 가벼워진 공기 덕분에 바깥 공기보다 더 가벼워져서', note: '공기도 같은 부피의 공기 덩이 무게만큼 위로 받친다. 열기구가 그보다 가벼워지면 위로 떠오른다.'),
      ScienceChoiceCandidate(id: 'A3', text: '같은 부피의 바깥 공기보다 전체가 가벼워 부력이 중력보다 커서', note: '공기 속에서도 부력이 있다. 열기구 전체의 무게가 그 부력보다 작아지면 위로 올라간다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '공기는 물과 달라서 물체를 위로 밀어 올리는 힘을 전혀 주지 않아서', note: '공기도 물체를 위로 밀지만, 보통은 작아서 느끼지 못한다.', tag: '공기에는 부력이 없다'),
      ScienceChoiceCandidate(id: 'D2', text: '풍선 안에서 타는 불꽃이 풍선을 직접 위로 밀어 올리기 때문에', note: '불꽃은 공기를 데울 뿐 풍선을 직접 밀지 않는다.', tag: '불꽃이 밀어 올린다'),
      ScienceChoiceCandidate(id: 'D3', text: '열을 받으면 풍선 속 공기에 작용하는 중력이 사라지기 때문에', note: '열을 받아도 중력은 그대로다.', tag: '열이 중력을 없앤다'),
      ScienceChoiceCandidate(id: 'D4', text: '데운 공기는 질량이 완전히 없어져서 풍선이 가벼워지기 때문에', note: '데운 공기도 질량이 있다. 같은 부피 안의 양이 줄 뿐이다.', tag: '데우면 질량이 없다'),
      ScienceChoiceCandidate(id: 'D5', text: '풍선이 위로 떠오르는 것은 바람이 아래에서 불어 올리기 때문에', note: '바람이 없어도 열기구는 뜬다.', tag: '바람이 띄운다'),
      ScienceChoiceCandidate(id: 'D6', text: '풍선이 커서 바깥 공기가 풍선을 위로 끌어당겨 주기 때문에', note: '공기는 끌어당기지 않고 아래에서 받쳐 민다.', tag: '공기가 끌어당긴다'),
      ScienceChoiceCandidate(id: 'D7', text: '데운 공기는 위로 올라가려는 성질이 있어 풍선을 끌고 올라가기 때문에', note: '위로 가려는 성질이 아니라 풍선 전체가 바깥 공기보다 가벼워지기 때문이다.', tag: '위로 가려는 성질'),
      ScienceChoiceCandidate(id: 'D8', text: '열기구의 천이 얇고 가벼워서 공기를 데우지 않아도 바깥 공기보다 가벼워서', note: '천만이 아니라 데운 공기까지 합친 전체의 평균 밀도가 중요하다.', tag: '천이 가벼워서'),
    ],
  );

  // ===========================================================================
  // 생성형 틀 (값만 바꿔 반복). 정답·오답·해설은 값에서 계산한다.
  // ===========================================================================

  // 문제 9 · B-G1 중력·부력 화살표 읽기(도형 값은 지문에 글로)
  static const List<List<int>> _g1Values = [[5, 3], [3, 5], [6, 2], [2, 6], [4, 4], [7, 4], [3, 7], [5, 5]]; // 중력 N, 부력 N
  static String _g1Move(int g, int b) =>
      g > b ? '아래로 가라앉으며' : '위로 떠오르며';
  static final ScienceParamTemplate gen1 = ScienceParamTemplate(
    slotId: 'P-FL-03-P-9',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g1Values.length)),
    ],
    question: (v) => '물속의 물체가 받는 두 힘을 표에 나타냈다. 이 순간 물체의 움직임과 두 힘을 합친 힘으로 알맞은 것은?',
    tables: (v) {
      final p = _g1Values[v.n('k')];
      return [
        ScienceTheoryTable(
          headers: const ['힘', '방향', '크기(N)'],
          rows: [
            ['중력', '아래쪽', '${p[0]}'],
            ['부력', '위쪽', '${p[1]}'],
          ],
        ),
      ];
    },
    correct: (v) {
      final g = _g1Values[v.n('k')][0];
      final b = _g1Values[v.n('k')][1];
      if (g == b) return '그 자리에 머물며, 합친 힘은 0 N이다';
      final dir = g > b ? '아래' : '위';
      return '${_g1Move(g, b)}, 합친 힘은 $dir쪽 ${(g - b).abs()} N이다';
    },
    explain: (v, right) {
      final g = _g1Values[v.n('k')][0];
      final b = _g1Values[v.n('k')][1];
      if (g == b) {
        return '두 힘은 크기가 같고 방향이 반대라 합치면 0이다. 합친 힘이 0이므로 물체는 움직이지 않고 그 자리에 머문다.';
      }
      final d = (g - b).abs();
      final dir = g > b ? '아래' : '위';
      final result = dir == '아래' ? '아래로 가라앉는다' : '위로 떠오른다';
      return '중력과 부력은 방향이 반대라 서로 맞서서 큰 쪽에서 작은 쪽을 뺀 $d N만 남는다. 남는 힘이 $dir쪽이라 물체는 $result.';
    },
    explainWrongCount: 0,
    wrongRules: [
      ScienceWrongRule(
        tag: '큰 힘의 방향을 거꾸로 판단(같을 때는 부력만 보고 판단)',
        alwaysInclude: true,
        build: (v) {
          final g = _g1Values[v.n('k')][0];
          final b = _g1Values[v.n('k')][1];
          if (g == b) return '위로 떠오르며, 합친 힘은 위쪽 $b N이다';
          final opp = g > b ? '위' : '아래';
          final moveOpp = g > b ? '위로 떠오르며' : '아래로 가라앉으며';
          return '$moveOpp, 합친 힘은 $opp쪽 ${(g - b).abs()} N이다';
        },
        note: (v) => '큰 힘의 방향을 거꾸로 판단(같을 때는 부력만 보고 판단)',
      ),
      ScienceWrongRule(
        tag: '두 힘을 더함(같을 때는 중력만 보고 판단)',
        alwaysInclude: true,
        build: (v) {
          final g = _g1Values[v.n('k')][0];
          final b = _g1Values[v.n('k')][1];
          if (g == b) return '아래로 가라앉으며, 합친 힘은 아래쪽 $g N이다';
          final dir = g > b ? '아래' : '위';
          return '${_g1Move(g, b)}, 합친 힘은 $dir쪽 ${g + b} N이다';
        },
        note: (v) => '두 힘을 더함(같을 때는 중력만 보고 판단)',
      ),
      ScienceWrongRule(
        tag: '화살표가 달라도 균형이라 착각(같을 때는 두 힘을 더함)',
        alwaysInclude: true,
        build: (v) {
          final g = _g1Values[v.n('k')][0];
          final b = _g1Values[v.n('k')][1];
          if (g == b) return '위로 떠오르며, 합친 힘은 위쪽 ${g + b} N이다';
          return '그 자리에 머물며, 합친 힘은 0 N이다';
        },
        note: (v) => '화살표가 달라도 균형이라 착각(같을 때는 두 힘을 더함)',
      ),
    ],
  );

  // 문제 11 · B-G2 밀도 두 값으로 뜨고 가라앉음 판정
  static const List<List<Object>> _g2Values = [['코르크', 0.2, '물'], ['철', 7.9, '물'], ['철', 7.9, '수은'], ['얼음', 0.92, '물'], ['얼음', 0.92, '에탄올'], ['알루미늄', 2.7, '물'], ['납', 11.3, '수은'], ['금', 19.3, '수은'], ['어떤 플라스틱', 1.0, '물'], ['구리', 9.0, '수은'], ['얼음', 0.92, '바닷물']]; // 물체, 물체 밀도, 액체
  static const Map<String, double> _g2Liquid = {
    '물': 1.0,
    '수은': 13.6,
    '에탄올': 0.79,
    '바닷물': 1.1,
  };
  static String _g2Result(ScienceParamValues v) {
    final p = _g2Values[v.n('k')];
    final ro = p[1] as double;
    final rl = _g2Liquid[p[2] as String]!;
    return ro < rl - 1e-9 ? 'up' : (ro > rl + 1e-9 ? 'down' : 'stay');
  }

  static String _g2Text(String kind, String liq) => switch (kind) {
        'up' => '$liq 위로 떠오른다',
        'down' => '바닥까지 가라앉는다',
        'stay' => liq == '물' ? '물속 중간에 머문다' : '$liq 속 중간에 머문다',
        _ => '질량을 알아야 판단할 수 있다',
      };
  static ScienceWrongRule _g2Wrong(String kind, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) => _g2Result(v) == kind
            ? null
            : _g2Text(kind, _g2Values[v.n('k')][2] as String),
        note: (v) => tag,
      );
  static final ScienceParamTemplate gen2 = ScienceParamTemplate(
    slotId: 'P-FL-03-P-11',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g2Values.length)),
    ],
    question: (v) {
      final p = _g2Values[v.n('k')];
      final rl = _g2Liquid[p[2] as String]!;
      return '${p[0]}(${fluidNd(p[1] as double)} g/cm³) 재질의 작은 물체를 ${p[2]}(${fluidNd(rl)} g/cm³) 속에 완전히 잠기게 한 뒤 가만히 놓았다. 어떻게 될까?';
    },
    correct: (v) => _g2Text(_g2Result(v), _g2Values[v.n('k')][2] as String),
    explain: (v, right) {
      final p = _g2Values[v.n('k')];
      final liq = p[2] as String;
      final rl = _g2Liquid[liq]!;
      final tail = switch (_g2Result(v)) {
        'up' => '작아 같은 부피의 $liq보다 가볍다. 부력이 중력보다 커서 뜬다',
        'down' => '커서 같은 부피의 $liq보다 무겁다. 중력이 부력보다 커서 가라앉는다',
        _ => '같아 부력과 중력이 같다. 그래서 그 자리에 머문다',
      };
      return '뜨고 가라앉음은 밀도를 비교하여 안다. ${p[0]}의 밀도 ${fluidNd(p[1] as double)}가 $liq의 ${fluidNd(rl)}보다 $tail.';
    },
    explainWrongCount: 0,
    wrongRules: [
      _g2Wrong('up', '뜨는 쪽으로 착각'),
      _g2Wrong('down', '가라앉는 쪽으로 착각'),
      _g2Wrong('stay', '머문다고 착각'),
      _g2Wrong('x', '질량이 필요하다고 착각'),
    ],
  );

  // 문제 5 · B-G3 용수철저울 눈금으로 부력 읽기(도형 값은 지문에 글로)
  static const List<List<int>> _g3Values = [[5, 3], [8, 5], [6, 2], [9, 4], [10, 7], [7, 2], [12, 9]]; // 공기 중 N, 물속 N
  static ScienceWrongRule _g3Wrong(String tag, String Function(int a, int b) text) =>
      ScienceWrongRule(
        tag: tag,
        build: (v) {
          final p = _g3Values[v.n('k')];
          return text(p[0], p[1]);
        },
        note: (v) => tag,
      );
  static final ScienceParamTemplate gen3 = ScienceParamTemplate(
    slotId: 'P-FL-03-P-5',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g3Values.length)),
    ],
    question: (v) => '용수철저울에 물체를 매달아 공기 중에서와 물속에 완전히 잠기게 담갔을 때의 눈금을 표에 나타냈다. 물이 물체를 위로 미는 힘(부력)은?',
    tables: (v) {
      final p = _g3Values[v.n('k')];
      return [
        ScienceTheoryTable(
          headers: const ['장면', '저울 눈금(N)'],
          rows: [
            ['공기 중', '${p[0]}'],
            ['물속에 완전히 잠겼을 때', '${p[1]}'],
          ],
        ),
      ];
    },
    correct: (v) {
      final p = _g3Values[v.n('k')];
      return '${p[0] - p[1]} N';
    },
    explain: (v, right) {
      final p = _g3Values[v.n('k')];
      final d = p[0] - p[1];
      return '물이 위로 받쳐 주는 만큼 저울 눈금이 줄어든다. 줄어든 값은 ${p[0]}−${p[1]}=$d이므로 부력은 $d N이다. 눈금이 줄어든 만큼이 부력이다.';
    },
    explainWrongCount: 0,
    mixNumberFormat: true,
    wrongRules: [
      _g3Wrong('물속 눈금을 그대로 읽음', (a, b) => '$b N'),
      _g3Wrong('공기 중 눈금을 그대로 읽음', (a, b) => '$a N'),
      _g3Wrong('두 눈금을 더함', (a, b) => '${a + b} N'),
      _g3Wrong('눈금의 비를 부력으로 씀', (a, b) => '${fluidN(b / a)} N'),
      _g3Wrong('두 눈금의 평균을 구함', (a, b) => '${fluidN((a + b) / 2)} N'),
    ],
  );

  // 문제 21 · B-G4 부피·질량 표로 부력 크기 비교
  static const List<List<List<int>>> _g4Values = [[[50, 400], [100, 100]], [[100, 790], [100, 270]], [[30, 300], [20, 400]], [[200, 20], [10, 90]], [[60, 60], [60, 540]], [[40, 36], [25, 200]]]; // [A(부피,질량), B(부피,질량)]
  static const Map<String, String> _g4Text = {
    'A': 'A가 더 크다',
    'B': 'B가 더 크다',
    'eq': '두 물체가 같다',
    'x': '표만으로는 알 수 없다',
  };
  static String _g4Result(List<List<int>> p) =>
      p[0][0] == p[1][0] ? 'eq' : (p[0][0] > p[1][0] ? 'A' : 'B');
  static ScienceWrongRule _g4Wrong(String kind, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) => _g4Result(_g4Values[v.n('k')]) == kind ? null : _g4Text[kind],
        note: (v) => tag,
      );
  static final ScienceParamTemplate gen4 = ScienceParamTemplate(
    slotId: 'P-FL-03-P-21',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g4Values.length)),
    ],
    question: (v) => '물체 A, B를 같은 물에 완전히 잠기게 했다. 표를 보고 받는 부력이 더 큰 쪽을 고르면?',
    tables: (v) {
      final p = _g4Values[v.n('k')];
      return [
        ScienceTheoryTable(
          headers: const ['물체', '부피(cm³)', '질량(g)'],
          rows: [
            ['A', '${p[0][0]}', '${p[0][1]}'],
            ['B', '${p[1][0]}', '${p[1][1]}'],
          ],
        ),
      ];
    },
    correct: (v) => _g4Text[_g4Result(_g4Values[v.n('k')])]!,
    explain: (v, right) {
      final p = _g4Values[v.n('k')];
      switch (_g4Result(p)) {
        case 'eq':
          return '두 물체의 부피가 ${p[0][0]} cm³로 같아 밀어낸 물의 양이 같다. 질량이 달라도 부력은 같다.';
        case 'A':
          return '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 A의 부력이 더 크다. 질량은 상관없다.';
        default:
          return '부력은 밀어낸 물의 무게이고, 완전히 잠기면 밀어낸 물의 양은 부피로 정해진다. 부피가 큰 B의 부력이 더 크다. 질량은 상관없다.';
      }
    },
    explainWrongCount: 0,
    wrongRules: [
      _g4Wrong('A', '질량·부피 혼동(A로 착각)'),
      _g4Wrong('B', '질량·부피 혼동(B로 착각)'),
      _g4Wrong('eq', '질량이 다르면 부력도 다르다고 착각 / 같다고 착각'),
      _g4Wrong('x', '질량이 필요하다고 착각'),
    ],
  );

  // 문제 22 · B-G5 속 빈 그릇의 평균 밀도로 판정
  static const List<List<int>> _g5Values = [[790, 1000], [790, 200], [500, 500], [300, 400], [600, 450], [79, 100], [1200, 1000]]; // 전체 질량 g, 전체 부피 cm³
  static String _g5Result(ScienceParamValues v) {
    final p = _g5Values[v.n('k')];
    final r = p[0] / p[1];
    return r < 1 - 1e-9 ? 'up' : (r > 1 + 1e-9 ? 'down' : 'stay');
  }

  static const Map<String, String> _g5Text = {
    'up': '물 위에 떠오른다',
    'down': '바닥까지 가라앉는다',
    'stay': '물속 중간에 머문다',
    'x': '그릇 속을 알아야 판단할 수 있다',
  };
  static ScienceWrongRule _g5Wrong(String kind, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) => _g5Result(v) == kind ? null : _g5Text[kind],
        note: (v) => tag,
      );
  static final ScienceParamTemplate gen5 = ScienceParamTemplate(
    slotId: 'P-FL-03-P-22',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g5Values.length)),
    ],
    question: (v) {
      final p = _g5Values[v.n('k')];
      return '얇은 철판으로 속이 빈 그릇을 만들었더니 전체 질량이 ${p[0]} g, 속 빈 부분까지 합친 전체 부피가 ${p[1]} cm³이다. 이 그릇을 물(1.0 g/cm³)에 조용히 놓으면?';
    },
    correct: (v) => _g5Text[_g5Result(v)]!,
    explain: (v, right) {
      final p = _g5Values[v.n('k')];
      final tail = switch (_g5Result(v)) {
        'up' => '작아 같은 부피의 물보다 가벼우니 뜬다',
        'down' => '커서 같은 부피의 물보다 무거우니 가라앉는다',
        _ => '같아 두 힘이 같으니 그 자리에 머문다',
      };
      return '속이 빈 그릇은 전체를 한 덩어리로 본 평균 밀도로 판단한다. ${p[0]}÷${p[1]}=${fluidN(p[0] / p[1])} g/cm³이고 물의 1.0보다 $tail.';
    },
    explainWrongCount: 0,
    wrongRules: [
      _g5Wrong('up', '뜨는 쪽으로 착각'),
      _g5Wrong('down', '가라앉는 쪽으로 착각'),
      _g5Wrong('stay', '머문다고 착각'),
      _g5Wrong('x', '판단 불가로 착각'),
    ],
  );

}
