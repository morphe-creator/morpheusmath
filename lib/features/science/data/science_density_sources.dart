import 'package:morpheusmath/features/science/data/science_fluid_format.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 밀도(P-FL-01) 연습의 풀형·생성형 틀. 승인된 시범 초안(2026-10-03)을 옮겼다.
///
/// 슬롯 id는 `physics_topic_practice.dart`의 같은 문항 id와 같다(그 자리를 이 소스가 채운다).
class ScienceDensitySources {
  ScienceDensitySources._();

  static final List<ScienceItemSource> all = [
    pool1,
    gen1,
    pool3,
    pool5,
    pool7,
    gen2,
    pool10,
    pool11,
    gen3,
    gen4,
    pool14,
    pool15,
    pool16,
    gen5,
    pool19,
    pool20,
  ];

  // ===========================================================================
  // 보기 풀 (개념·이유 문제). 정답 후보 3 × 오답 후보 풀에서 정답 1 + 오답 3을 뽑는다.
  // ===========================================================================

  // 문제 1 · D-P1 밀도의 뜻
  static const ScienceChoicePool pool1 = ScienceChoicePool(
    slotId: 'P-FL-01-P-1',
    question: '밀도를 가장 알맞게 설명한 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피 안에 물질이 얼마나 많이 들어 있는지를 나타낸 값', note: '밀도는 크기를 똑같이 맞추고 비교하려고 만든 값이다. 질량을 부피로 나누므로 1 cm³ 안에 든 질량을 뜻한다.'),
      ScienceChoiceCandidate(id: 'A2', text: '1 cm³ 크기의 칸 하나에 들어 있는 물질의 질량', note: '질량을 부피로 나눈 값은 부피 1 cm³당 질량이다. 그래서 밀도는 1 cm³ 하나에 든 질량으로 읽는다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물질이 빽빽하게 채워진 정도를 질량÷부피로 나타낸 값', note: '빽빽한 정도를 비교하려면 부피를 같게 맞춰야 한다. 그래서 질량을 부피로 나눈 값을 밀도로 쓴다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물체를 이루는 물질의 전체 양을 모두 합쳐 나타낸 값', note: '이것은 질량이다. 밀도는 부피를 같게 맞춰 비교한 값이다.', tag: '질량과 혼동'),
      ScienceChoiceCandidate(id: 'D2', text: '물체가 놓인 공간에서 차지하는 크기를 나타낸 값', note: '이것은 부피다. 밀도에는 부피와 질량이 모두 쓰인다.', tag: '부피와 혼동'),
      ScienceChoiceCandidate(id: 'D3', text: '지구가 물체를 아래로 끌어당기는 힘의 세기를 나타낸 값', note: '이것은 중력(무게)이다. 밀도는 힘이 아니다.', tag: '중력(무게)과 혼동'),
      ScienceChoiceCandidate(id: 'D4', text: '물체를 저울에 올렸을 때 눈금이 가리키는 값의 크기', note: '저울로 재는 값은 질량이다. 크기가 다른 물체끼리는 이것만으로 빽빽함을 알 수 없다.', tag: '저울 눈금 = 질량'),
      ScienceChoiceCandidate(id: 'D5', text: '물체의 크기가 커질수록 함께 커지는 무게의 정도', note: '밀도는 크기가 커져도 같은 물질이면 그대로다.', tag: '밀도는 크기에 비례', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D6', text: '물에 뜨는 물질과 가라앉는 물질을 가르는 이름', note: '밀도로 뜨고 가라앉음을 짐작할 뿐, 밀도가 그 이름은 아니다.', tag: '결과와 혼동'),
      ScienceChoiceCandidate(id: 'D7', text: '부피를 질량으로 나누어 얻는, 1 g의 물질이 차지하는 크기', note: '밀도는 질량÷부피다. 거꾸로 나누면 뜻이 달라진다.', tag: '나눗셈을 거꾸로', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D8', text: '질량과 부피를 곱해서 얻는, 크기와 무게를 합친 값', note: '곱하면 크기와 무게가 함께 커질 뿐 빽빽함을 알 수 없다.', tag: '곱셈으로 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '눈으로 본 색과 단단함을 비교하여 물질을 가르는 특징', note: '색과 단단함은 겉모습이고, 밀도는 재어서 얻는 숫자다.', tag: '겉모습 성질과 혼동'),
      ScienceChoiceCandidate(id: 'D10', text: '물질이 얼마나 단단하고 잘 부서지지 않는지 나타내는 정도의 값', note: '단단한 정도와 빽빽한 정도는 서로 다르다.', tag: '단단함과 혼동'),
      ScienceChoiceCandidate(id: 'D11', text: '물질을 이루는 입자 한 개가 지닌 무게를 그대로 나타내는 값', note: '입자 한 개가 아니라 같은 부피 안에 든 전체 질량이다.', tag: '입자 하나의 무게로 착각'),
      ScienceChoiceCandidate(id: 'D12', text: '물질을 눌렀을 때 부피가 얼마나 줄어드는지를 나타내는 값', note: '눌려 줄어드는 정도가 아니라 같은 부피 안에 든 질량이다.', tag: '압축되는 정도와 혼동'),
    ],
  );

  // 문제 3 · D-P2 질량과 부피를 재는 방법
  static const ScienceChoicePool pool3 = ScienceChoicePool(
    slotId: 'P-FL-01-P-3',
    question: '울퉁불퉁한 돌의 밀도를 구하려고 한다. 질량과 부피를 재는 방법으로 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '질량은 윗접시저울로 재고, 부피는 물에 넣기 전후의 눈금 차이로 구한다', note: '저울은 물질의 양(질량)을 재고, 울퉁불퉁한 돌의 부피는 밀려 오른 물의 양으로 구한다.'),
      ScienceChoiceCandidate(id: 'A2', text: '저울로 질량을 읽고, 돌이 밀어 올린 물의 부피를 돌의 부피로 쓴다', note: '돌이 차지한 자리만큼 물이 밀려 오르므로 오른 눈금이 곧 돌의 부피이고, 이 값으로 질량을 나눈다.'),
      ScienceChoiceCandidate(id: 'A3', text: '질량은 저울로 재고, 눈금실린더의 눈금이 늘어난 만큼을 부피로 본다', note: '부피는 눈금이 늘어난 만큼이다. 이 값으로 질량을 나누면 밀도를 얻으며, 모양이 울퉁불퉁해도 같다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '질량은 눈금실린더로 재고, 부피는 윗접시저울로 잰 값을 그대로 쓴다', note: '눈금실린더는 부피, 윗접시저울은 질량을 잰다.', tag: '도구를 거꾸로', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D2', text: '돌을 넣은 뒤 눈금실린더에 나타난 눈금 전체를 돌의 부피로 읽는다', note: '처음 물의 눈금을 빼야 돌의 부피만 남는다.', tag: '나중 눈금 전체를 부피로', conflictsWith: ['A2', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '돌을 넣기 전에 눈금실린더에 있던 물의 눈금을 돌의 부피로 쓴다', note: '처음 눈금은 물만의 부피다. 돌과는 관계가 없다.', tag: '처음 눈금을 부피로'),
      ScienceChoiceCandidate(id: 'D4', text: '모양이 울퉁불퉁하면 부피를 잴 수 없으니 질량만으로 구한다고 본다', note: '물을 이용하면 모양이 불규칙해도 부피를 잴 수 있다.', tag: '부피를 못 잰다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '저울에 올린 돌의 눈금을 g이 아닌 cm³ 단위로 바꿔 읽어 부피로 쓴다', note: '저울 눈금은 질량이고 단위도 g이다. 부피로 바꿔 읽을 수 없다.', tag: '질량 눈금을 부피로 읽음'),
      ScienceChoiceCandidate(id: 'D6', text: '자로 돌의 가장 긴 곳의 길이를 재어 그 값을 그대로 부피로 쓴다', note: '길이는 cm이고 부피는 cm³다. 가장 긴 길이는 부피가 아니다.', tag: '길이를 부피로'),
      ScienceChoiceCandidate(id: 'D7', text: '물이 든 눈금실린더의 무게가 늘어난 만큼을 돌의 부피로 쓴다', note: '무게의 차이는 질량이다. 부피가 아니다.', tag: '질량 차이를 부피로'),
      ScienceChoiceCandidate(id: 'D8', text: '돌을 물 위에 띄워 가라앉는 정도를 보고 그 값을 부피로 정한다', note: '가라앉는 정도는 밀도와 관련이 있을 뿐 부피 값이 아니다.', tag: '가라앉는 정도를 부피로'),
      ScienceChoiceCandidate(id: 'D9', text: '질량은 윗접시저울로 재고, 부피는 자로 가로·세로·높이를 재어 곱해 구한다', note: '울퉁불퉁한 돌은 가로·세로·높이를 곱할 수 없다. 물을 이용한다.', tag: '규칙 모양 방법을 쓴다'),
      ScienceChoiceCandidate(id: 'D10', text: '돌을 넣은 눈금실린더의 눈금에서 저울로 잰 돌의 질량을 빼서 부피를 구한다', note: '질량(g)은 부피(cm³)에서 뺄 수 없다. 처음과 나중 눈금의 차가 부피다.', tag: '질량과 부피를 섞는다'),
      ScienceChoiceCandidate(id: 'D11', text: '돌을 물에 넣어 눈금이 늘어난 만큼을 읽고 그 값을 돌의 질량으로 쓴다', note: '늘어난 눈금은 부피다. 질량은 저울로 따로 잰다.', tag: '부피 눈금을 질량으로'),
    ],
  );

  // 문제 5 · D-P3 쪼개도 변하지 않는 밀도
  static const ScienceChoicePool pool5 = ScienceChoicePool(
    slotId: 'P-FL-01-P-5',
    question: '밀도가 7.9 g/cm³인 철덩이를 똑같이 반으로 잘랐더니 한 조각의 밀도가 처음과 같았다. 그 까닭으로 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '질량과 부피가 함께 반이 되어 질량÷부피의 값이 그대로여서', note: '밀도는 질량÷부피인데 둘이 같은 비율로 줄었다. 나눈 값이 같으니 밀도도 그대로다.'),
      ScienceChoiceCandidate(id: 'A2', text: '조각이 작아져도 1 cm³ 안에 든 철의 질량은 그대로여서', note: '같은 철이면 1 cm³에 든 질량이 같다. 양이 줄어도 1 cm³당 질량은 그대로이므로 밀도도 같다.'),
      ScienceChoiceCandidate(id: 'A3', text: '철 입자가 놓인 촘촘한 정도가 자르기 전후에 달라지지 않아서', note: '자른다고 입자가 가벼워지거나 흩어지지 않는다. 같은 크기에 든 질량이 같으니 밀도도 같다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '질량이 줄어든 만큼 부피가 늘어나 서로 상쇄되어서', note: '자르면 부피도 줄어든다. 늘어나는 것은 없다.', tag: '질량↓ 부피↑로 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D2', text: '부피는 그대로고 질량만 반이 되지만 밀도는 규칙상 안 변해서', note: '부피도 반이 되기 때문에 변하지 않는 것이다.', tag: '규칙으로 외움', conflictsWith: ['A1', 'D1']),
      ScienceChoiceCandidate(id: 'D3', text: '쪼갠 직후에만 같고 시간이 지나면 조금씩 달라지게 되어서', note: '시간이 지난다고 달라지지 않는다.', tag: '시간에 따라 변한다'),
      ScienceChoiceCandidate(id: 'D4', text: '철은 자른 뒤에도 겉의 색이 같아서 밀도도 같다고 하기 때문에', note: '밀도는 색이 아니라 질량÷부피로 정해진다.', tag: '색과 밀도를 연결'),
      ScienceChoiceCandidate(id: 'D5', text: '밀도는 물체 전체가 아닌 표면의 한 점만 보고 정해지기 때문에', note: '밀도는 같은 부피 안에 든 질량이다. 표면만의 값이 아니다.', tag: '표면만 본다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '조각 하나의 무게가 처음 철덩이의 무게와 같게 유지되어서', note: '반으로 자르면 질량도 반이 된다.', tag: '질량이 그대로라고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '밀도는 질량과 부피 중에서 부피만 가지고 정해지기 때문에', note: '질량도 함께 쓰인다. 한쪽만으로는 정해지지 않는다.', tag: '부피만 본다'),
      ScienceChoiceCandidate(id: 'D8', text: '잘린 조각은 가벼워진 만큼 철 입자도 가벼워졌기 때문에', note: '입자 자체는 그대로이고 개수만 줄었다.', tag: '입자가 가벼워진다', conflictsWith: ['A3']),
    ],
  );

  // 문제 7 · D-P4 물질마다 밀도가 다른 까닭
  static const ScienceChoicePool pool7 = ScienceChoicePool(
    slotId: 'P-FL-01-P-7',
    question: '철, 알루미늄, 금의 밀도는 서로 다르다. 물질마다 밀도가 다른 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피에 든 입자의 무게와 수가 물질마다 달라서', note: '밀도는 같은 부피 안의 질량이다. 입자가 무겁고 촘촘할수록 질량이 커 밀도가 크다.'),
      ScienceChoiceCandidate(id: 'A2', text: '입자 하나의 무게와 입자가 놓인 촘촘함이 물질마다 달라서', note: '금 입자는 알루미늄 입자보다 무겁다. 입자의 무게와 촘촘함이 달라 1 cm³당 질량도 달라진다.'),
      ScienceChoiceCandidate(id: 'A3', text: '같은 부피에 들어가는 입자 전체의 무게가 물질마다 달라서', note: '같은 크기에 든 입자 전체의 무게가 곧 밀도다. 그 값이 물질마다 다르다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '지구가 끌어당기는 정도가 물질마다 서로 다르게 정해져서', note: '지구는 질량에 비례해 당길 뿐 물질을 가려 당기지 않는다.', tag: '중력 세기가 다르다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '물질마다 눈으로 보이는 색깔이 서로 다르게 나타나서', note: '색은 밀도의 원인이 아니다.', tag: '색과 혼동'),
      ScienceChoiceCandidate(id: 'D3', text: '물질마다 온도를 재는 눈금이 서로 다르게 정해져 있어서', note: '온도는 밀도의 원인이 아니다.', tag: '온도와 혼동'),
      ScienceChoiceCandidate(id: 'D4', text: '단단한 물질일수록 입자 하나가 항상 더 가벼워지기 때문에', note: '단단하다고 입자가 가벼운 것은 아니다.', tag: '단단함과 혼동'),
      ScienceChoiceCandidate(id: 'D5', text: '물체의 크기가 클수록 입자 사이가 더 가까워지기 때문에', note: '크기가 달라도 같은 물질이면 밀도는 같다.', tag: '크기와 혼동'),
      ScienceChoiceCandidate(id: 'D6', text: '같은 부피에서는 모든 물질의 질량이 같고 입자 수만 달라서', note: '같은 부피에서 질량이 다르기 때문에 밀도가 다르다.', tag: '질량이 같다고 착각', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D7', text: '고체는 입자가 모두 같은 종류여서 상태에 따라서만 달라져서', note: '같은 고체끼리도 철과 알루미늄은 다르다.', tag: '상태로만 정해진다', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D8', text: '저울의 눈금이 물질에 따라 다르게 읽히기 때문에', note: '저울 눈금은 물질이 아니라 질량을 읽는다.', tag: '측정 도구 탓'),
      ScienceChoiceCandidate(id: 'D9', text: '철은 자석에 붙고 금은 붙지 않듯 자석에 붙는 성질이 달라서', note: '자석에 붙는지는 밀도와 관계가 없다.', tag: '자석에 붙는 성질 탓'),
      ScienceChoiceCandidate(id: 'D10', text: '물질을 처음 만들 때 받은 열의 양이 물질마다 서로 달라서', note: '밀도는 입자의 종류와 촘촘함으로 정해진다. 만드는 과정과는 관계가 없다.', tag: '만들 때 받은 열 탓'),
    ],
  );

  // 문제 10 · D-P5 얼음이 물에 뜨는 까닭
  static const ScienceChoicePool pool10 = ScienceChoicePool(
    slotId: 'P-FL-01-P-10',
    question: '얼음이 물 위에 뜨는 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '얼면서 부피가 약 9 % 늘어 같은 부피의 물보다 가벼워져서', note: '물이 얼 때 질량은 그대로이고 부피만 늘어 밀도가 약 0.92로 작아진다. 같은 부피에서 얼음이 더 가볍다.'),
      ScienceChoiceCandidate(id: 'A2', text: '얼음의 밀도가 물의 밀도보다 작아 같은 부피에서 더 가벼워서', note: '얼음은 같은 부피의 물보다 가벼워 물이 위로 받치는 힘이 중력보다 크다. 그래서 뜬다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물이 얼 때 질량은 같고 부피만 늘어나 밀도가 작아져서', note: '같은 질량을 더 큰 부피로 나누니 밀도가 작아진다. 그래서 얼음이 물에 뜬다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물이 얼면서 질량이 줄어들어 얼음이 같은 부피의 물보다 가벼워져서', note: '얼어도 입자 수는 같아 질량은 그대로다.', tag: '질량이 줄어든다', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '얼음은 고체여서 물속에서는 중력을 거의 받지 않기 때문에', note: '얼음도 중력을 받는다. 물이 더 세게 받칠 뿐이다.', tag: '고체는 중력이 없다'),
      ScienceChoiceCandidate(id: 'D3', text: '얼음을 이루는 입자가 물 입자보다 훨씬 가벼워지기 때문에', note: '입자는 그대로이고 놓인 모양만 성글어진다.', tag: '입자가 가벼워진다'),
      ScienceChoiceCandidate(id: 'D4', text: '얼음 속에 갇힌 공기 방울이 얼음 전체를 위로 끌어올려 주기 때문에', note: '공기 방울은 일부일 뿐, 얼음 자체의 밀도가 원인이다.', tag: '공기 방울 탓'),
      ScienceChoiceCandidate(id: 'D5', text: '얼음은 부피가 커서 부피가 큰 물체는 항상 물에 뜨기 때문에', note: '큰 쇠덩이도 가라앉는다. 부피만으로는 정해지지 않는다.', tag: '부피가 크면 뜬다'),
      ScienceChoiceCandidate(id: 'D6', text: '물이 얼면서 입자의 개수가 줄어들어 얼음이 더 가벼워졌기 때문에', note: '입자 수는 그대로다.', tag: '입자 수가 준다', conflictsWith: ['A1', 'A3', 'D1']),
      ScienceChoiceCandidate(id: 'D7', text: '얼음이 차가워서 물이 얼음을 위로 밀어 올려 주기 때문에', note: '온도 자체가 원인이 아니라 밀도 차이가 원인이다.', tag: '차가워서 뜬다', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D8', text: '얼음의 넓적한 모양이 물의 표면 위에 걸쳐지기 때문에', note: '같은 모양이어도 밀도가 크면 가라앉는다.', tag: '모양 탓'),
    ],
  );

  // 문제 11 · D-P6 액체가 층을 이루는 까닭
  static const ScienceChoicePool pool11 = ScienceChoicePool(
    slotId: 'P-FL-01-P-11',
    question: '병에 물을 붓고 그 위에 식용유를 부었더니 식용유가 위에 층을 이루었다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피로 비교하면 식용유가 물보다 가벼워 위로 올라가서', note: '식용유(약 0.92)는 물(1.0)보다 밀도가 작다. 같은 부피에서 가벼운 쪽이 위에 자리를 잡는다.'),
      ScienceChoiceCandidate(id: 'A2', text: '식용유의 밀도가 물보다 작아 물이 아래로 내려가며 층이 나뉘어서', note: '밀도가 큰 물이 아래로 내려가고 작은 식용유가 위로 밀려 올라 층이 생긴다.'),
      ScienceChoiceCandidate(id: 'A3', text: '무거운 물은 아래로 내려가고 가벼운 식용유는 밀려 올라와서', note: '같은 부피끼리 비교해 무거운 물이 아래에 놓이면 더는 움직이지 않아 식용유가 위에 층을 이룬다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '식용유를 담은 병이 물을 담은 병보다 항상 질량이 더 작아서', note: '병 하나의 식용유가 물 한 컵보다 질량이 클 수도 있다.', tag: '질량과 밀도 혼동', conflictsWith: ['A2', 'A1']),
      ScienceChoiceCandidate(id: 'D2', text: '식용유의 부피가 물의 부피보다 더 커서 위로 밀려나게 되어서', note: '부피만으로는 정해지지 않는다. 같은 부피로 견줘야 한다.', tag: '부피가 크면 뜬다'),
      ScienceChoiceCandidate(id: 'D3', text: '식용유는 지구가 거의 끌어당기지 않아서 아래로 내려가지 못해서', note: '식용유도 중력을 받는다.', tag: '기름은 중력을 안 받는다'),
      ScienceChoiceCandidate(id: 'D4', text: '식용유 입자가 물 입자 사이에 끼어들지 못하고 물 표면에 달라붙어서', note: '달라붙음이 아니라 밀도 차이로 위아래가 정해진다.', tag: '달라붙어서 뜬다'),
      ScienceChoiceCandidate(id: 'D5', text: '식용유가 물보다 항상 따뜻해서 위로 올라가는 성질이 있기 때문에', note: '온도가 같아도 식용유는 위에 뜬다.', tag: '온도 탓'),
      ScienceChoiceCandidate(id: 'D6', text: '식용유를 마지막에 부을 때 누르는 힘 때문에 위쪽에 올라가서', note: '먼저 부었어도 밀도가 작은 쪽이 위에 놓인다.', tag: '붓는 순서 탓'),
      ScienceChoiceCandidate(id: 'D7', text: '식용유가 눈에 잘 띄지 않아 위로 올라간 것처럼 보이기 때문에', note: '실제로 위에 층이 생긴 것이다.', tag: '착시로 이해'),
      ScienceChoiceCandidate(id: 'D8', text: '식용유는 물보다 끈적하게 흘러서 아래로 가라앉지 못하고 위에 머물러서', note: '끈적한 정도가 아니라 밀도가 작아서 위에 뜬다.', tag: '끈적여서 위에 있다'),
    ],
  );

  // 문제 14 · D-P9 질량이 큰 것과 밀도가 큰 것
  static const ScienceChoicePool pool14 = ScienceChoicePool(
    slotId: 'P-FL-01-P-14',
    question: '크고 가벼운 스티로폼 덩어리와 작은 납덩이를 비교한 설명으로 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '스티로폼의 질량이 더 커도 같은 부피로 비교하면 납이 빽빽하다', note: '밀도는 같은 부피로 맞추어 비교한 값이다. 스티로폼이 커서 질량이 클 수는 있어도 밀도는 납이 훨씬 크다.'),
      ScienceChoiceCandidate(id: 'A2', text: '납덩이가 작아도 1 cm³ 안에 든 질량은 스티로폼보다 훨씬 많다', note: '작은 납덩이도 같은 부피로 맞추면 납이 더 무겁다. 그래서 밀도는 납이 더 크다.'),
      ScienceChoiceCandidate(id: 'A3', text: '스티로폼은 커서 무거워 보이지만 같은 부피의 납보다 가볍다', note: '부피를 같게 놓고 비교하면 납이 더 무겁다. 밀도는 납이 스티로폼보다 크다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '스티로폼 덩어리가 납덩이보다 훨씬 크므로 밀도도 스티로폼이 더 크다', note: '크기가 커도 입자가 듬성듬성하면 밀도는 작다.', tag: '크기=밀도'),
      ScienceChoiceCandidate(id: 'D2', text: '납덩이가 스티로폼 덩어리보다 훨씬 작으므로 밀도도 납이 더 작다', note: '작아도 빽빽하면 밀도가 크다.', tag: '작으면 밀도도 작다'),
      ScienceChoiceCandidate(id: 'D3', text: '두 물체 중에서 질량이 큰 쪽이 밀도도 반드시 더 크게 나온다', note: '질량은 크기에 따라 커질 뿐 밀도와는 다르다.', tag: '질량=밀도'),
      ScienceChoiceCandidate(id: 'D4', text: '부피가 큰 쪽이 같은 부피 안에 든 질량도 더 많이 가지고 있다', note: '크기가 커도 1 cm³당 질량은 작을 수 있다.', tag: '부피=빽빽함'),
      ScienceChoiceCandidate(id: 'D5', text: '둘 다 고체여서 밀도가 서로 같으므로 비교할 수가 없다', note: '고체끼리도 밀도는 물질마다 다르다.', tag: '고체끼리는 같다'),
      ScienceChoiceCandidate(id: 'D6', text: '무게는 저울로 잴 수 있지만 밀도는 눈으로만 비교할 수 있다', note: '질량과 부피를 재면 밀도를 구할 수 있다.', tag: '잴 수 없다'),
      ScienceChoiceCandidate(id: 'D7', text: '스티로폼과 납덩이는 같은 g/cm³로 재면 밀도가 서로 똑같이 나온다', note: '밀도는 물질마다 다르다. 같은 부피에서 질량이 크게 다르다.', tag: '둘의 밀도가 같다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '스티로폼은 너무 커서 질량과 부피를 재어 보아도 밀도를 구할 수 없다', note: '크기가 커도 질량과 부피를 재면 밀도를 구할 수 있다.', tag: '큰 물체는 밀도를 못 구한다', conflictsWith: ['D6']),
      ScienceChoiceCandidate(id: 'D9', text: '스티로폼은 속에 공기가 많아 밀도를 말할 수 없고 납만 밀도를 가진다', note: '공기가 든 물체도 질량÷부피로 밀도를 구한다.', tag: '공기가 든 물체는 밀도가 없다', conflictsWith: ['D8']),
    ],
  );

  // 문제 15 · D-P11 통나무는 뜨고 쇠못은 가라앉는 까닭
  static const ScienceChoicePool pool15 = ScienceChoicePool(
    slotId: 'P-FL-01-P-15',
    question: '큰 통나무는 물에 뜨는데 작은 쇠못은 물에 가라앉는다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '통나무는 같은 부피의 물보다 가볍고 쇠못은 같은 부피의 물보다 무거워서', note: '가라앉는지는 질량이 아니라 같은 부피일 때의 무게, 곧 밀도가 정한다. 나무는 물보다 밀도가 작아 뜨고 철(7.9)은 커서 가라앉는다.'),
      ScienceChoiceCandidate(id: 'A2', text: '나무는 밀도가 물보다 작고 철은 밀도가 물보다 커서 크기와 상관이 없다', note: '크기가 커져도 그 자리의 물덩이도 같은 비율로 무거워져 비교한 결과는 같다. 그래서 큰 통나무는 뜨고 작은 쇠못은 가라앉는다.'),
      ScienceChoiceCandidate(id: 'A3', text: '질량이 아니라 같은 부피일 때의 질량인 밀도가 물보다 큰지 작은지가 정하므로', note: '질량이 큰 통나무도 같은 부피의 물보다는 가볍고, 질량이 작은 쇠못도 같은 부피의 물보다는 무겁다. 밀도 비교가 결과를 정한다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '통나무는 크기가 커서 물을 많이 밀어내지만 쇠못은 너무 작아서 밀어내지 못해서', note: '크기가 커도 밀도가 크면 가라앉는다. 작은 나무 조각도 물에 뜬다.', tag: '크기가 크면 뜬다'),
      ScienceChoiceCandidate(id: 'D2', text: '통나무는 질량이 커서 물이 더 세게 받쳐 주고 쇠못은 질량이 작아 받쳐 주지 못해서', note: '뜨는지는 질량의 크기가 아니라 같은 부피로 비교한 밀도로 정해진다.', tag: '질량이 클수록 뜬다'),
      ScienceChoiceCandidate(id: 'D3', text: '쇠못은 끝이 뾰족해서 물을 뚫고 내려가고 통나무는 뭉툭해서 물 위에 걸려서', note: '뾰족한 모양이 아니라 밀도가 원인이다. 같은 쇠도 속이 빈 배 모양이면 뜬다.', tag: '모양 탓'),
      ScienceChoiceCandidate(id: 'D4', text: '통나무는 물과 같은 종류의 물질이어서 서로 끌어당겨 물 위에 머물러서', note: '나무는 물과 다른 물질이고, 밀도가 물보다 작아서 뜬다.', tag: '같은 종류끼리 끌어당긴다'),
      ScienceChoiceCandidate(id: 'D5', text: '쇠못은 단단해서 물속으로 파고들고 통나무는 물렁해서 물이 받쳐 주어서', note: '단단한 정도는 뜨고 가라앉음과 관계없다. 단단한 얼음도 물에 뜬다.', tag: '단단함 탓'),
      ScienceChoiceCandidate(id: 'D6', text: '물체가 클수록 물이 받치는 힘이 커져서 쇠도 크게 만들면 반드시 뜨게 되어서', note: '쇠 덩어리는 아무리 크게 만들어도 같은 부피의 물보다 무겁다. 속이 비어야 뜰 수 있다.', tag: '크게 만들면 뜬다', conflictsWith: ['D1']),
      ScienceChoiceCandidate(id: 'D7', text: '쇠못은 물에 닿는 면이 아주 작아서 물이 위로 받쳐 줄 수 있는 힘이 거의 생기지 않아서', note: '닿는 넓이가 아니라 같은 부피의 물보다 무거운지가 결과를 정한다.', tag: '닿는 면이 작다'),
      ScienceChoiceCandidate(id: 'D8', text: '통나무는 가라앉는 속도가 아주 느려서 뜨는 것처럼 보이고 쇠못은 빨리 가라앉아서', note: '통나무는 느리게 가라앉는 것이 아니라 물보다 밀도가 작아 실제로 뜬다.', tag: '가라앉는 속도 차이'),
    ],
  );

  // 문제 16 · D-P10 공기의 밀도
  static const ScienceChoicePool pool16 = ScienceChoicePool(
    slotId: 'P-FL-01-P-16',
    question: '공기의 밀도(약 0.0012 g/cm³)는 물의 밀도(약 1 g/cm³)보다 훨씬 작다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '기체는 입자 사이가 아주 멀어 같은 크기에 든 입자가 적어서', note: '입자가 듬성듬성해 같은 부피에 든 입자 수가 적다. 그래서 1 cm³당 질량이 아주 작다.'),
      ScienceChoiceCandidate(id: 'A2', text: '같은 크기에 든 공기 입자의 수가 물 입자 수보다 훨씬 적어서', note: '공기는 입자 수가 적어 같은 크기에 든 질량이 작다. 그래서 밀도가 작다.'),
      ScienceChoiceCandidate(id: 'A3', text: '공기는 입자가 흩어져 있어 같은 부피의 질량이 작아서', note: '흩어진 입자는 같은 부피에 든 질량이 작다. 밀도는 그 질량이므로 아주 작다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '공기 입자는 눈에 보이지 않을 만큼 작아서 무게가 아예 없어서', note: '보이지 않아도 공기에는 질량이 있다.', tag: '안 보이면 무게가 없다'),
      ScienceChoiceCandidate(id: 'D2', text: '공기는 지구가 거의 끌어당기지 않아서 가볍게 떠다니기 때문에', note: '공기도 중력을 받는다.', tag: '공기는 중력이 없다'),
      ScienceChoiceCandidate(id: 'D3', text: '공기 입자는 서로 붙어 있어서 한 덩어리처럼 가벼워지기 때문에', note: '기체 입자는 서로 멀리 떨어져 있다.', tag: '입자가 붙어 있다'),
      ScienceChoiceCandidate(id: 'D4', text: '공기는 항상 위로 올라가려는 성질을 타고나기 때문에', note: '위로 가려는 성질이 있어서가 아니다. 입자가 적어서다.', tag: '위로 가려는 성질'),
      ScienceChoiceCandidate(id: 'D5', text: '공기는 부피가 일정하지 않아서 질량을 재는 것이 불가능해서', note: '공기도 질량을 잴 수 있다.', tag: '질량을 못 잰다'),
      ScienceChoiceCandidate(id: 'D6', text: '공기 입자는 물 입자보다 크기가 훨씬 커서 더 가볍기 때문에', note: '입자가 커서 가벼운 것이 아니다.', tag: '입자 크기 탓'),
      ScienceChoiceCandidate(id: 'D7', text: '공기 입자는 서로 세게 밀어내며 흩어져 입자 하나가 가벼워져서', note: '입자가 가벼워진 것이 아니라 같은 크기에 든 입자 수가 적다.', tag: '밀어내는 힘 탓'),
      ScienceChoiceCandidate(id: 'D8', text: '공기는 눈에 보이지 않아서 공간을 차지하는 부피가 없다고 보아서', note: '공기도 공간을 차지해 부피가 있다. 같은 크기에 든 질량이 작을 뿐이다.', tag: '부피가 없다', conflictsWith: ['D1']),
    ],
  );

  // 문제 19 · D-P7 소금물 속의 달걀
  static const ScienceChoicePool pool19 = ScienceChoicePool(
    slotId: 'P-FL-01-P-19',
    question: '맹물에 가라앉아 있던 달걀이 소금을 충분히 녹이자 떠올랐다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '소금이 녹아 물의 밀도가 커져 같은 부피에서 달걀보다 무거워져서', note: '달걀은 그대로이고 액체가 달라졌다. 소금물의 밀도가 달걀보다 커지면 달걀이 위로 밀려 올라 뜬다.'),
      ScienceChoiceCandidate(id: 'A2', text: '소금물의 밀도가 달걀보다 커져 달걀을 받치는 힘이 커져서', note: '소금물이 같은 부피의 달걀보다 무거워지면 위로 받치는 힘이 중력을 이겨 달걀이 뜬다.'),
      ScienceChoiceCandidate(id: 'A3', text: '소금이 녹아 질량은 늘고 부피는 거의 그대로여서 물의 밀도가 커져서', note: '밀도는 질량÷부피다. 소금이 녹아 질량만 늘었으니 물의 밀도가 커지고, 달걀보다 커지면 떠오른다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '소금 때문에 달걀이 가벼워져서 달걀의 밀도가 작아졌기 때문에', note: '달걀은 그대로다. 달라진 것은 액체다.', tag: '달걀이 변했다', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D2', text: '소금을 녹이자 물의 부피가 줄어들어 물이 더 가벼워졌기 때문에', note: '소금물은 더 무거워졌다. 부피는 거의 그대로다.', tag: '부피가 줄면 가벼워진다', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D3', text: '달걀이 소금을 흡수하면서 달걀의 질량이 줄어들었기 때문에', note: '달걀의 질량은 거의 그대로다.', tag: '질량이 줄었다'),
      ScienceChoiceCandidate(id: 'D4', text: '소금 알갱이가 달걀 아래에 가득 쌓여 달걀을 받쳐 올렸기 때문에', note: '소금은 물에 녹아 퍼진다. 쌓여서 받치지 않는다.', tag: '알갱이가 받친다'),
      ScienceChoiceCandidate(id: 'D5', text: '소금을 넣으면 달걀이 받는 중력이 약해져서 위로 떠오르기 때문에', note: '중력은 변하지 않는다.', tag: '중력이 약해진다'),
      ScienceChoiceCandidate(id: 'D6', text: '소금이 달걀 껍데기를 얇게 만들어서 달걀이 가벼워졌기 때문에', note: '껍데기는 거의 변하지 않고, 변한 것은 액체다.', tag: '껍데기 탓'),
      ScienceChoiceCandidate(id: 'D7', text: '소금을 녹일 때 물이 차가워져서 달걀을 위로 더 세게 밀어 올리기 때문에', note: '온도가 아니라 소금물의 밀도가 커진 것이 이유다.', tag: '물이 차가워진다'),
      ScienceChoiceCandidate(id: 'D8', text: '소금을 많이 녹이면 물의 부피가 크게 늘어나 달걀을 위로 밀어 올려서', note: '소금이 녹아도 부피는 거의 그대로이고, 질량이 늘어 밀도가 커진다.', tag: '부피가 늘어서 뜬다', conflictsWith: ['D2']),
      ScienceChoiceCandidate(id: 'D9', text: '소금이 녹으면서 생긴 작은 기포가 달걀에 붙어 달걀을 위로 끌어올려서', note: '기포가 아니라 소금물의 밀도가 커진 것이 이유다.', tag: '기포 탓'),
    ],
  );

  // 문제 20 · D-P8 밀도가 크면 가라앉는 까닭
  static const ScienceChoicePool pool20 = ScienceChoicePool(
    slotId: 'P-FL-01-P-20',
    question: '물속 100 cm³ 물덩이가 있던 자리에 같은 부피의 쇠구슬을 대신 넣었더니 쇠구슬이 가라앉았다. 그 까닭으로 가장 알맞은 것은?',
    explainWrongCount: 1,
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피의 물덩이보다 무거워 중력이 받치는 힘보다 커서', note: '주변 물이 받치는 힘은 물덩이일 때와 같다. 쇠구슬은 더 무거워 아래로 당기는 힘이 더 크다.'),
      ScienceChoiceCandidate(id: 'A2', text: '받치는 힘은 같은데 쇠구슬이 더 무거워 당기는 힘이 커서', note: '같은 자리의 받치는 힘은 변함이 없다. 쇠구슬의 중력이 더 커서 아래로 내려간다.'),
      ScienceChoiceCandidate(id: 'A3', text: '같은 자리에서 쇠구슬의 밀도가 물보다 커 중력이 이겨서', note: '밀도가 크다는 말은 같은 부피에서 더 무겁다는 뜻이다. 그래서 중력이 받치는 힘을 이긴다.'),
    ],
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '쇠구슬이 들어가면 주변 물이 위로 받치는 힘이 사라져서', note: '주변 물은 그대로여서 받치는 힘도 그대로다.', tag: '받치는 힘이 사라진다'),
      ScienceChoiceCandidate(id: 'D2', text: '쇠구슬이 물덩이보다 커서 물을 더 많이 밀어내기 때문에', note: '크기와 모양이 같게 놓은 비교다.', tag: '크기가 다르다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '쇠구슬은 중력을 받지만 물덩이는 중력을 받지 않아서', note: '물덩이도 중력을 받는다. 그래서 받치는 힘이 있는 것이다.', tag: '물덩이는 중력이 없다'),
      ScienceChoiceCandidate(id: 'D4', text: '쇠구슬이 있으면 받치는 힘이 두 배가 되어 눌려 내려가서', note: '받치는 힘은 변하지 않는다.', tag: '받치는 힘이 배가 된다'),
      ScienceChoiceCandidate(id: 'D5', text: '물이 쇠구슬을 위에서 누르기만 하고 아래에서는 안 받쳐서', note: '물은 아래에서 위로도 받친다.', tag: '위에서 누르는 힘만 본다'),
      ScienceChoiceCandidate(id: 'D6', text: '쇠는 고체라서 물이 아래에서 받쳐 줄 수 없기 때문에', note: '나무토막도 고체지만 물이 받쳐 뜬다.', tag: '고체는 받칠 수 없다'),
      ScienceChoiceCandidate(id: 'D7', text: '쇠구슬이 있던 자리의 물이 사라져서 주변 물이 받치는 힘이 줄어서', note: '같은 크기라서 받치는 힘은 물덩이일 때와 같다. 줄어들지 않는다.', tag: '받치는 힘이 줄어든다', conflictsWith: ['D1']),
      ScienceChoiceCandidate(id: 'D8', text: '쇠구슬은 모양이 둥글어서 물이 아래에서 받쳐 주는 면이 줄어들어서', note: '같은 크기와 모양으로 놓은 비교이므로 모양 때문이 아니다.', tag: '둥근 모양 탓'),
    ],
  );

  // ===========================================================================
  // 생성형 틀 (값만 바꿔 반복). 정답·오답·해설은 값에서 계산한다.
  // ===========================================================================

  // 문제 2 · D-G1 밀도 구하기(질량·부피 → 밀도)
  static const List<List<int>> _g1Values = [[60, 20], [45, 15], [84, 12], [27, 10], [54, 20], [92, 100], [30, 40], [200, 160], [96, 8], [36, 48]];
  static final ScienceParamTemplate gen1 = ScienceParamTemplate(
    slotId: 'P-FL-01-P-2',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g1Values.length)),
    ],
    question: (v) {
      final p = _g1Values[v.n('k')];
      return '질량이 ${p[0]} g이고 부피가 ${p[1]} cm³인 조각의 밀도는?';
    },
    correct: (v) {
      final p = _g1Values[v.n('k')];
      return '${fluidN(p[0] / p[1])} g/cm³';
    },
    explain: (v, right) {
      final p = _g1Values[v.n('k')];
      final r = fluidN(p[0] / p[1]);
      return '밀도는 1 cm³ 안의 질량이므로 질량을 부피로 나눈다. ${p[0]}÷${p[1]}=$r이므로 $r g/cm³이다. 1 cm³마다 $r g씩 들어 있다는 뜻이다.';
    },
    explainWrongCount: 0,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '더하기로 착각',
        alwaysInclude: true,
        build: (v) {
          final p = _g1Values[v.n('k')];
          return '${p[0] + p[1]} g/cm³';
        },
        note: (v) => '더하기로 착각',
      ),
      ScienceWrongRule(
        tag: '곱하기로 착각',
        alwaysInclude: true,
        build: (v) {
          final p = _g1Values[v.n('k')];
          return '${p[0] * p[1]} g/cm³';
        },
        note: (v) => '곱하기로 착각',
      ),
      ScienceWrongRule(
        tag: '나눗셈 거꾸로',
        alwaysInclude: true,
        build: (v) {
          final p = _g1Values[v.n('k')];
          return '${fluidApprox(p[1] / p[0])} g/cm³';
        },
        note: (v) => '나눗셈 거꾸로',
      ),
    ],
  );

  // 문제 8 · D-G2 눈금실린더로 부피를 재어 밀도 구하기
  static const List<List<int>> _g2Values = [[50, 70, 60], [40, 65, 50], [60, 90, 81], [25, 45, 158], [30, 55, 100], [45, 60, 12], [50, 80, 270]]; // a(처음 눈금), b(나중 눈금), m(질량)
  static final ScienceParamTemplate gen2 = ScienceParamTemplate(
    slotId: 'P-FL-01-P-8',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g2Values.length)),
    ],
    question: (v) {
      final p = _g2Values[v.n('k')];
      return '질량이 ${p[2]} g인 돌을 눈금실린더의 물에 완전히 잠기게 넣었다. 표는 돌을 넣기 전과 넣은 뒤의 눈금이다. 이 돌의 밀도는?';
    },
    tables: (v) {
      final p = _g2Values[v.n('k')];
      return [
        ScienceTheoryTable(
          headers: const ['장면', '눈금(mL)'],
          rows: [
            ['물만 들어 있을 때', '${p[0]}'],
            ['돌을 넣은 뒤', '${p[1]}'],
          ],
        ),
      ];
    },
    correct: (v) {
      final p = _g2Values[v.n('k')];
      return '${fluidApprox(p[2] / (p[1] - p[0]))} g/cm³';
    },
    explain: (v, right) {
      final p = _g2Values[v.n('k')];
      final vol = p[1] - p[0];
      final r = fluidApprox(p[2] / vol);
      return '돌의 부피는 물이 밀려 오른 만큼이라 ${p[1]}−${p[0]}=$vol mL, 곧 $vol cm³이다. ${p[2]}÷$vol=$r이므로 $r g/cm³이다. 눈금 전체가 아니라 오른 만큼이 부피다.';
    },
    explainWrongCount: 0,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '처음 눈금으로 나눔',
        build: (v) {
          final p = _g2Values[v.n('k')];
          return '${fluidApprox(p[2] / p[0])} g/cm³';
        },
        note: (v) => '처음 눈금으로 나눔',
      ),
      ScienceWrongRule(
        tag: '나중 눈금으로 나눔',
        build: (v) {
          final p = _g2Values[v.n('k')];
          return '${fluidApprox(p[2] / p[1])} g/cm³';
        },
        note: (v) => '나중 눈금으로 나눔',
      ),
      ScienceWrongRule(
        tag: '나눗셈 거꾸로',
        alwaysInclude: true,
        build: (v) {
          final p = _g2Values[v.n('k')];
          return '${fluidApprox((p[1] - p[0]) / p[2])} g/cm³';
        },
        note: (v) => '나눗셈 거꾸로',
      ),
      ScienceWrongRule(
        tag: '눈금 차이를 밀도로 답함',
        build: (v) {
          final p = _g2Values[v.n('k')];
          return '${p[1] - p[0]} g/cm³';
        },
        note: (v) => '눈금 차이를 밀도로 답함',
      ),
    ],
  );

  // 문제 12 · D-G3 질량·부피로 뜨고 가라앉음 판정
  static const List<List<Object>> _g3Values = [[85, 100, '물'], [85, 100, '에탄올'], [270, 100, '물'], [790, 100, '수은'], [100, 100, '물'], [30, 40, '물'], [96, 80, '물'], [45, 50, '식용유']]; // 질량, 부피, 액체
  static const Map<String, double> _g3Liquid = {
    '물': 1.0,
    '에탄올': 0.79,
    '식용유': 0.92,
    '수은': 13.6,
  };
  static const Map<String, String> _g3Text = {
    'up': '액체 위로 떠오른다',
    'down': '바닥까지 가라앉는다',
    'stay': '액체 속 중간에 머문다',
    'x': '밀도만으로는 알 수 없다',
  };
  static String _g3Result(ScienceParamValues v) {
    final p = _g3Values[v.n('k')];
    final r = (p[0] as int) / (p[1] as int);
    final rl = _g3Liquid[p[2] as String]!;
    return r < rl - 1e-9 ? 'up' : (r > rl + 1e-9 ? 'down' : 'stay');
  }

  static ScienceWrongRule _g3Wrong(String kind, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) => _g3Result(v) == kind ? null : _g3Text[kind],
        note: (v) => tag,
      );

  static final ScienceParamTemplate gen3 = ScienceParamTemplate(
    slotId: 'P-FL-01-P-12',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g3Values.length)),
    ],
    question: (v) {
      final p = _g3Values[v.n('k')];
      final rl = _g3Liquid[p[2] as String]!;
      return '질량 ${p[0]} g, 부피 ${p[1]} cm³인 물체를 ${p[2]}(밀도 ${fluidNd(rl)} g/cm³)에 조심스럽게 완전히 잠기게 넣었다가 가만히 놓았다. 물체는 어떻게 될까?';
    },
    correct: (v) => _g3Text[_g3Result(v)]!,
    explain: (v, right) {
      final p = _g3Values[v.n('k')];
      final liq = p[2] as String;
      final r = (p[0] as int) / (p[1] as int);
      final rl = _g3Liquid[liq]!;
      final cmp = switch (_g3Result(v)) {
        'up' => '작아서 같은 부피의 $liq보다 가벼워 뜬다',
        'down' => '커서 같은 부피의 $liq보다 무거워 가라앉는다',
        _ => '같아서 두 힘이 같아 그 자리에 머문다',
      };
      return '뜨고 가라앉음은 밀도를 비교하여 안다. 물체의 밀도는 ${p[0]}÷${p[1]}=${fluidN(r)} g/cm³로, $liq(${fluidNd(rl)})보다 $cmp.';
    },
    explainWrongCount: 0,
    wrongRules: [
      _g3Wrong('up', '뜨는 쪽으로 착각'),
      _g3Wrong('down', '가라앉는 쪽으로 착각'),
      _g3Wrong('stay', '머문다고 착각'),
      _g3Wrong('x', '판단 불가로 착각'),
    ],
  );

  // 문제 13 · D-G4 같은 질량·같은 부피 비교
  static const List<List<Object>> _g4Values = [['질량', '철', 7.9, '알루미늄', 2.7], ['부피', '구리', 9.0, '납', 11.3], ['질량', '금', 19.3, '구리', 9.0], ['질량', '에탄올', 0.79, '물', 1.0], ['부피', '얼음', 0.92, '물', 1.0], ['부피', '수은', 13.6, '철', 7.9]]; // 조건, A, ρA, B, ρB
  static String _g4Small(List<Object> p) =>
      (p[2] as double) < (p[4] as double) ? p[1] as String : p[3] as String;
  static String _g4Big(List<Object> p) =>
      (p[2] as double) < (p[4] as double) ? p[3] as String : p[1] as String;
  static String _g4Answer(List<Object> p) =>
      p[0] == '질량' ? '${_g4Small(p)} 덩어리' : '${_g4Big(p)} 덩어리';
  static ScienceWrongRule _g4Wrong(int slot, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) {
          final p = _g4Values[v.n('k')];
          final opts = ['${p[1]} 덩어리', '${p[3]} 덩어리', '두 덩어리가 서로 같다', '밀도만으로는 비교할 수 없다'];
          return opts[slot] == _g4Answer(p) ? null : opts[slot];
        },
        note: (v) => tag,
      );
  static final ScienceParamTemplate gen4 = ScienceParamTemplate(
    slotId: 'P-FL-01-P-13',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g4Values.length)),
    ],
    question: (v) {
      final p = _g4Values[v.n('k')];
      final a = '${p[1]} 덩어리(${fluidNd(p[2] as double)} g/cm³)';
      final b = '${p[3]} 덩어리(${fluidNd(p[4] as double)} g/cm³)';
      return p[0] == '질량'
          ? '질량이 같은 $a와 $b가 있다. 부피가 더 큰 쪽은?'
          : '부피가 같은 $a와 $b가 있다. 질량이 더 큰 쪽은?';
    },
    correct: (v) => _g4Answer(_g4Values[v.n('k')]),
    explain: (v, right) {
      final p = _g4Values[v.n('k')];
      final small = _g4Small(p);
      final big = _g4Big(p);
      return p[0] == '질량'
          ? '부피=질량÷밀도라서 질량이 같으면 밀도가 작은 쪽의 부피가 크다. $small이 $big보다 밀도가 작으므로 $small 덩어리의 부피가 더 크다.'
          : '질량=밀도×부피라서 부피가 같으면 밀도가 큰 쪽이 무겁다. $big이 $small보다 밀도가 크므로 $big 덩어리의 질량이 더 크다.';
    },
    explainWrongCount: 0,
    wrongRules: [
      _g4Wrong(0, '방향을 거꾸로 적용'),
      _g4Wrong(1, '방향을 거꾸로 적용'),
      _g4Wrong(2, '같다고 착각'),
      _g4Wrong(3, '비교 불가로 착각'),
    ],
  );

  // 문제 18 · D-G5 표에서 같은 물질 찾기
  // 값 세트: 조각 가·나·다·라의 [질량, 부피] 넷, 같은 물질인 두 조각의 번호.
  static const List<List<List<int>>> _g5Pieces = [[[40, 10], [54, 20], [30, 30], [24, 6]], [[18, 20], [36, 30], [27, 30], [50, 20]], [[45, 15], [48, 12], [60, 20], [32, 16]], [[79, 10], [54, 20], [158, 20], [36, 30]]];
  static const List<List<int>> _g5Answer = [[0, 3], [0, 2], [0, 2], [0, 2]];
  static const List<String> _g5Names = ['조각(가)', '조각(나)', '조각(다)', '조각(라)'];
  static String _g5Pair(List<int> q) => '${_g5Names[q[0]]}와 ${_g5Names[q[1]]}';
  static List<List<int>> _g5Wrongs(int k) {
    final p = _g5Pieces[k];
    final answer = _g5Answer[k];
    final pairs = <List<int>>[];
    for (var i = 0; i < 4; i++) {
      for (var j = i + 1; j < 4; j++) {
        if (i == answer[0] && j == answer[1]) continue;
        pairs.add([i, j]);
      }
    }
    final order = [for (var n = 0; n < pairs.length; n++) n]..sort((x, y) {
        final a = pairs[x];
        final b = pairs[y];
        final c1 = (p[a[0]][0] - p[a[1]][0]).abs().compareTo((p[b[0]][0] - p[b[1]][0]).abs());
        if (c1 != 0) return c1;
        final c2 = (p[a[0]][1] - p[a[1]][1]).abs().compareTo((p[b[0]][1] - p[b[1]][1]).abs());
        if (c2 != 0) return c2;
        return x.compareTo(y);
      });
    return [for (final n in order.take(3)) pairs[n]];
  }

  static ScienceWrongRule _g5Wrong(int rank) => ScienceWrongRule(
        tag: '질량·부피가 비슷한 쌍을 고름',
        alwaysInclude: true,
        build: (v) => _g5Pair(_g5Wrongs(v.n('k'))[rank]),
        note: (v) => '질량·부피가 비슷한 쌍을 고름',
      );
  static final ScienceParamTemplate gen5 = ScienceParamTemplate(
    slotId: 'P-FL-01-P-18',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_g5Pieces.length)),
    ],
    question: (v) => '네 조각의 질량과 부피를 재어 표에 적었다. 같은 물질로 만들어졌을 가능성이 가장 큰 두 조각은?',
    tables: (v) {
      final p = _g5Pieces[v.n('k')];
      return [
        ScienceTheoryTable(
          headers: const ['조각', '질량(g)', '부피(cm³)'],
          rows: [
            for (var i = 0; i < 4; i++) [_g5Names[i], '${p[i][0]}', '${p[i][1]}'],
          ],
        ),
      ];
    },
    correct: (v) => _g5Pair(_g5Answer[v.n('k')]),
    explain: (v, right) {
      final k = v.n('k');
      final p = _g5Pieces[k];
      final dens = [for (final x in p) fluidApprox(x[0] / x[1])];
      final list = [for (var i = 0; i < 4; i++) '${_g5Names[i]} ${dens[i]}'].join(', ');
      return '같은 물질이면 밀도(질량÷부피)가 같다. $list이므로 ${_g5Pair(_g5Answer[k])}가 같아 같은 물질일 가능성이 가장 크다.';
    },
    explainWrongCount: 0,
    wrongRules: [_g5Wrong(0), _g5Wrong(1), _g5Wrong(2)],
  );

}
