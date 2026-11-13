import 'package:morpheusmath/features/science/data/science_fluid_format.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 부력(P-FL-03) 이론 노드의 「개념 문제」 13개(풀 9 · 생성형 4).
///
/// 연습 노드(`P-FL-03-P-n`)와 문항이 겹치지 않도록 따로 만든 문항이다.
/// 슬롯 id는 `P-FL-03-K-n`이며 연습·대결의 문항 목록에는 들어가지 않는다.
/// 쪽 배치: 1쪽 K-1·K-2 / 2쪽 K-3 / 3쪽 K-4·K-5 / 4쪽 K-6·K-7·K-8 /
/// 5쪽 K-9·K-10·K-11 / 6쪽 K-12·K-13. 요약 쪽에는 두지 않는다.
class ScienceBuoyancyCheckSources {
  ScienceBuoyancyCheckSources._();

  static final List<ScienceItemSource> all = [
    k1,
    k2,
    k3,
    k4,
    k5,
    k6,
    k7,
    k8,
    k9,
    k10,
    k11,
    k12,
    k13,
  ];

  // ---------------------------------------------------------------------------
  // 1쪽 · 무거운 배는 왜 물에 뜰까
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k1 = ScienceChoicePool(
    slotId: 'P-FL-03-K-1',
    question: '줄에 매단 돌을 물 밖에서 물속으로 옮기자 줄이 당기는 힘이 줄어들었다. 이때 돌에 일어난 일로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '돌이 받는 중력은 그대로인데 물이 돌을 위로 미는 부력이 새로 생겼다', note: '중력은 그대로이고 위로 미는 부력이 생겨 줄의 몫이 줄었다.'),
      ScienceChoiceCandidate(id: 'A2', text: '위로 향한 부력이 생겨서 줄이 맡던 몫을 물이 나누어서 받치게 되었다', note: '물이 위로 받치는 만큼 줄이 당길 힘이 줄어든다.'),
      ScienceChoiceCandidate(id: 'A3', text: '아래로 당기는 중력은 같은데 물이 돌을 위로 밀어 올리는 힘이 더해졌다', note: '아래 방향 중력은 같고 위로 미는 힘이 더해졌다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물속에 들어가면서 돌의 질량이 줄어들어 돌이 받는 중력도 그만큼 작아졌다', note: '돌을 물에 넣어도 질량은 그대로여서 중력도 그대로이다. 줄의 힘이 줄어든 것은 물이 위로 받치기 때문이다.', tag: '물속에서 질량이 줄어든다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '물이 돌의 위쪽을 아래로 눌러 주어서 줄이 해야 할 일이 그만큼 줄어들었다', note: '물이 돌을 아래로 누르면 줄이 더 세게 당겨야 한다. 줄의 힘이 줄었으니 물은 위로 받쳐 주고 있다.', tag: '물이 아래로 누른다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '돌이 물에 젖으면서 더 가벼운 물질로 바뀌어 돌이 받는 중력이 작아졌다', note: '돌이 물에 젖어도 같은 물질이어서 질량과 중력이 그대로이다. 더 가벼운 물질로 바뀌지는 않는다.', tag: '젖으면 물질이 바뀐다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D4', text: '물속에서는 중력이 전혀 작용하지 않아서 줄이 당기는 힘만 남게 되었다', note: '물속에서도 중력은 똑같이 아래로 작용한다. 중력이 사라지면 돌이 줄 없이도 떠다닐 것이다.', tag: '물속에서 중력이 사라진다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D5', text: '줄이 물에 닿아 늘어나면서 돌의 무게가 줄 전체로 퍼져 힘이 작아졌다', note: '줄이 늘어나서 힘이 퍼지는 것이 아니다. 돌의 무게 중 일부를 물이 위로 미는 부력이 받치는 것이다.', tag: '줄이 늘어난다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '돌 둘레의 물이 돌을 위로 밀면서 돌이 받는 중력도 같은 만큼 함께 줄었다', note: '물이 위로 미는 부력은 중력과 별개의 힘이다. 부력이 생겨도 돌의 중력은 줄지 않는다.', tag: '중력이 함께 줄어든다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D7', text: '돌이 가라앉는 물체인데도 스스로 뜨려고 하면서 줄에서 힘이 빠져나갔다', note: '돌은 스스로 뜨려고 하지 않는다. 물이 위로 미는 부력이 돌을 받쳐 줄의 몫이 줄어든다.', tag: '돌이 스스로 뜬다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '물과 줄이 서로 끌어당기는 힘이 생겨서 줄이 돌을 덜 당기게 되었다', note: '물과 줄 사이에는 끌어당기는 힘이 생기지 않는다. 줄의 힘이 줄어든 것은 물이 돌을 위로 미는 부력 때문이다.', tag: '물과 줄이 끌어당긴다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '물이 차가워서 돌이 줄어들며 질량이 작아졌고 그만큼 중력도 작아졌다', note: '물의 온도는 돌의 질량을 바꾸지 못한다. 돌의 질량과 중력은 그대로이다.', tag: '온도 탓으로 돌림', conflictsWith: ['A1', 'A3']),
    ],
  );

  static const ScienceChoicePool k2 = ScienceChoicePool(
    slotId: 'P-FL-03-K-2',
    question: '중력과 부력을 비교한 설명으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '중력은 지구가 물체를 아래로 당기고 부력은 액체가 위로 미는 힘이다', note: '중력은 아래로, 부력은 위로 작용하는 서로 다른 힘이다.'),
      ScienceChoiceCandidate(id: 'A2', text: '두 힘은 방향이 서로 반대여서 물속의 물체에서는 서로 맞서는 관계가 된다', note: '아래로 당기는 중력과 위로 미는 부력이 서로 맞선다.'),
      ScienceChoiceCandidate(id: 'A3', text: '물속에 있는 물체는 아래로 향한 중력과 위로 향한 부력을 함께 받는다', note: '중력은 어디서나 작용하고 물속에서는 부력도 함께 받는다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '부력은 중력과 같은 종류의 힘이어서 물속에 들어가면 중력이 부력으로 바뀐다', note: '중력은 지구가 당기는 힘이고 부력은 액체가 미는 힘이다. 서로 다른 힘이라 하나가 다른 것으로 바뀌지 않는다.', tag: '중력이 부력으로 바뀐다고 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D2', text: '부력은 물체를 아래로 당기는 힘이고 중력은 물체를 위로 밀어 올리는 힘이다', note: '반대로 말했다. 중력은 아래로 당기는 힘이고 부력은 위로 미는 힘이다.', tag: '방향을 거꾸로', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D3', text: '물속에서는 중력이 작용하지 않고 오직 부력만 물체에 작용하게 된다', note: '물속에서도 중력은 그대로 아래로 작용한다. 물속의 물체는 중력과 부력을 함께 받는다.', tag: '물속에서 중력이 사라진다고 착각', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D4', text: '부력은 가라앉는 물체에는 작용하지 않고 물에 뜨는 물체만 받는 힘이다', note: '가라앉는 물체도 물속에서는 부력을 받는다. 다만 부력이 중력보다 작아서 가라앉는다.', tag: '가라앉으면 부력이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '중력은 무거운 물체에만 작용하고 아주 가벼운 물체는 중력을 받지 않는다', note: '중력은 질량이 있는 모든 물체에 작용한다. 아주 가벼운 물체에도 중력은 작용한다.', tag: '가벼우면 중력이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '부력은 물체가 무거울수록 커지고 중력은 물체가 가벼울수록 더 커진다', note: '중력은 무거울수록 커진다. 부력은 물체의 무게가 아니라 밀어낸 액체의 무게로 정해진다.', tag: '무게와 힘의 관계를 거꾸로'),
      ScienceChoiceCandidate(id: 'D7', text: '중력은 액체가 물체를 위로 미는 힘이고 부력은 지구가 물체를 당기는 힘이다', note: '반대로 말했다. 지구가 물체를 당기는 힘이 중력이고 액체가 위로 미는 힘이 부력이다.', tag: '이름을 서로 바꿈', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D8', text: '부력과 중력은 같은 방향으로 작용하므로 둘을 합치면 힘이 더 커진다', note: '중력은 아래, 부력은 위로 방향이 반대이다. 반대 방향의 힘은 합쳐지지 않고 서로 맞선다.', tag: '방향이 같다고 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D9', text: '부력은 물체를 옆으로 미는 힘이어서 중력과 서로 직각을 이루며 작용한다', note: '부력은 옆이 아니라 위로 작용한다. 중력과 한 직선에서 서로 반대 방향이다.', tag: '방향을 옆으로 착각', conflictsWith: ['A1', 'A2']),
    ],
  );

  // ---------------------------------------------------------------------------
  // 2쪽 · 물이 위로 받쳐 주는 까닭
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k3 = ScienceChoicePool(
    slotId: 'P-FL-03-K-3',
    question: '물속에 잠긴 돌의 위쪽 면과 아래쪽 면이 물에게서 받는 힘을 비교한 것으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '아래쪽 면이 깊어서 위로 미는 힘이 위쪽 면이 받는 누르는 힘보다 크다', note: '깊을수록 물이 세게 누르므로 아래쪽 면이 받는 힘이 더 크다.'),
      ScienceChoiceCandidate(id: 'A2', text: '깊은 곳의 물이 더 세게 눌러서 아래에서 위로 밀어 올리는 힘이 더 크다', note: '깊이가 깊을수록 물이 세게 눌러 위로 미는 힘이 더 커진다.'),
      ScienceChoiceCandidate(id: 'A3', text: '위아래 두 힘의 차이가 위쪽으로 남게 되고 그 남는 힘이 곧 부력이 된다', note: '두 힘의 차이가 위로 남는 것이 부력이다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '위쪽 면과 아래쪽 면이 물에게서 받는 힘은 크기가 서로 똑같아서 남는 힘이 없다', note: '아래쪽 면이 더 깊어서 물이 미는 힘이 더 크다. 두 힘의 크기가 다르므로 위로 남는 힘이 생긴다.', tag: '위아래가 같다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '위쪽 면이 아래쪽 면보다 더 깊어서 물이 아래로 누르는 힘이 위로 미는 힘보다 크다', note: '더 깊은 쪽은 아래쪽 면이다. 위쪽 면은 수면에 더 가까워 물이 덜 세게 누른다.', tag: '깊이를 거꾸로', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '물은 위에서 아래로만 누를 뿐이고 아래에서 위로 미는 힘은 생기지 않는다', note: '물은 모든 방향에서 누른다. 그래서 돌의 아래쪽 면에는 물이 위로 미는 힘이 생긴다.', tag: '물은 위에서만 누른다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D4', text: '물이 돌의 옆면에서만 돌을 세게 눌러서 그 힘이 위로 남아 부력이 생긴다', note: '같은 깊이의 양옆에서 누르는 힘은 크기가 같고 방향이 반대라 서로 지워진다. 위아래의 차이가 부력이다.', tag: '옆면에서 부력이 생긴다고 착각', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D5', text: '돌이 무거울수록 아래쪽 면에서 물이 위로 미는 힘이 더 커져서 부력이 생긴다', note: '위로 미는 힘은 돌의 무게가 아니라 물의 깊이로 정해진다. 돌이 무겁다고 커지지 않는다.', tag: '무게가 부력을 정한다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '깊이가 깊어져도 물이 누르는 힘은 변하지 않고 어디에서나 똑같은 크기이다', note: '물속에서는 깊을수록 위에 있는 물이 많아 누르는 힘이 커진다. 깊이마다 힘이 다르다.', tag: '깊이와 압력이 무관하다고 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D7', text: '돌이 물에 잠기면 위로 미는 힘과 아래로 누르는 힘이 정확히 지워져 사라진다', note: '아래쪽 힘이 위쪽 힘보다 더 커서 완전히 지워지지 않는다. 남은 위쪽 힘이 부력이다.', tag: '두 힘이 지워진다고 착각', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D8', text: '부력은 물이 누르는 힘과는 관계가 없고 돌의 모양 때문에 저절로 생기는 힘이다', note: '부력은 모양 때문에 저절로 생기는 힘이 아니다. 깊이에 따른 누르는 힘의 차이에서 생긴다.', tag: '압력과 무관하다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D9', text: '아래쪽 면에서는 물이 돌을 끌어당겨서 그 끌어당기는 힘이 위로 작용한다', note: '물은 돌을 끌어당기지 않는다. 아래쪽에서 세게 눌러 돌을 밀어 올리는 힘이 부력이다.', tag: '끌어당긴다고 착각'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 3쪽 · 부력의 크기는 밀어낸 물의 무게
  // ---------------------------------------------------------------------------
  // K-4 · 잠긴 부피로 부력 읽기 (생성형)
  static const List<int> _k4Volumes = [100, 200, 300, 500, 150, 250, 400, 50, 350, 450];
  static String _k4Newton(int v) => '${fluidN(v / 100)} N';
  static final ScienceParamTemplate k4 = ScienceParamTemplate(
    slotId: 'P-FL-03-K-4',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k4Volumes.length)),
    ],
    question: (v) {
      final vol = _k4Volumes[v.n('k')];
      return '부피가 $vol cm³인 돌을 물에 완전히 잠기게 했다. 물 1 cm³의 질량을 1 g, 질량 100 g인 물체의 무게를 약 1 N으로 볼 때 돌이 받는 부력은 약 몇 N인가?';
    },
    correct: (v) => _k4Newton(_k4Volumes[v.n('k')]),
    explain: (v, right) {
      final vol = _k4Volumes[v.n('k')];
      return '완전히 잠긴 돌은 자기 부피와 같은 $vol cm³의 물을 밀어낸다. 그 물의 질량은 $vol g이고 무게는 약 $right이므로 부력도 약 $right이다.';
    },
    explainAllWrong: true,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '질량의 숫자를 그대로 N으로 씀',
        build: (v) => '${_k4Volumes[v.n('k')]} N',
        note: (v) => '100 g의 물이 약 1 N이다. 물의 질량 숫자를 그대로 N으로 쓸 수 없다.',
      ),
      ScienceWrongRule(
        tag: '환산을 10으로만 나눔',
        build: (v) => '${fluidN(_k4Volumes[v.n('k')] / 10)} N',
        note: (v) => '100 g이 약 1 N이므로 100으로 나눈다. 10으로만 나누면 값이 10배 크다.',
      ),
      ScienceWrongRule(
        tag: '환산을 1000으로 나눔',
        build: (v) => '${fluidN(_k4Volumes[v.n('k')] / 1000)} N',
        note: (v) => '100 g이 약 1 N이므로 100으로 나눈다. 1000으로 나누면 값이 10배 작다.',
      ),
      ScienceWrongRule(
        tag: '단위를 g으로 씀',
        build: (v) => '${_k4Volumes[v.n('k')]} g',
        note: (v) => '밀어낸 물의 질량은 g으로 나타내지만 부력은 힘이므로 N으로 나타낸다.',
      ),
    ],
  );

  static const ScienceChoicePool k5 = ScienceChoicePool(
    slotId: 'P-FL-03-K-5',
    question: '빈 페트병을 물에 눌러 넣을 때 손에 느껴지는 힘의 변화로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '잠긴 부분이 늘어날수록 밀어낸 물이 많아져 위로 미는 힘이 점점 커진다', note: '잠긴 부분이 클수록 밀어낸 물이 많아 부력이 커진다.'),
      ScienceChoiceCandidate(id: 'A2', text: '병이 완전히 잠기면 더 깊이 넣어도 밀어낸 물이 같아 미는 힘이 그대로다', note: '완전히 잠긴 뒤에는 밀어낸 물의 양이 같아 부력도 같다.'),
      ScienceChoiceCandidate(id: 'A3', text: '병이 물을 밀어낼수록 부력이 커져서 누르는 손이 점점 더욱 힘들어진다', note: '밀어낸 물의 무게만큼 부력이 커져 누르는 데 힘이 더 든다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '잠긴 부분이 늘어날수록 부력은 오히려 작아져서 누르기가 점점 더 쉬워진다', note: '잠긴 부분이 늘면 밀어내는 물이 많아져 부력은 커진다. 그래서 누르기가 점점 더 힘들어진다.', tag: '부력이 줄어든다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '병이 얼마나 잠겼는지와 상관없이 부력은 처음부터 끝까지 똑같은 크기이다', note: '잠긴 부분이 늘면 밀어낸 물의 양이 늘어 부력도 함께 커진다. 처음부터 끝까지 같지 않다.', tag: '잠긴 정도와 무관하다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '병이 완전히 잠긴 뒤에도 더 깊이 넣을수록 부력은 계속해서 점점 더 커진다', note: '병이 완전히 잠기면 밀어낸 물의 양이 더 늘지 않는다. 더 깊이 넣어도 부력은 그대로이다.', tag: '깊이에 비례한다고 착각', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D4', text: '병 속이 비어 있기 때문에 물에 잠겨도 병은 물을 전혀 밀어내지 못한다', note: '속이 비어도 병은 자기 부피만큼 자리를 차지해 물을 밀어낸다. 그만큼 부력이 생긴다.', tag: '빈 병은 물을 못 밀어낸다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D5', text: '병 안의 공기가 모두 빠져나가야만 부력이 생겨서 처음에는 힘이 들지 않는다', note: '병 속 공기가 빠지는 것과 상관없이 잠긴 부분의 부피만큼 부력이 생긴다.', tag: '공기가 빠져야 부력이 생긴다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D6', text: '누르는 손의 힘이 셀수록 병이 받는 부력도 손의 힘만큼 그대로 커지게 된다', note: '부력은 손의 힘이 아니라 밀어낸 물의 무게로 정해진다. 세게 눌러도 같은 만큼 잠기면 부력은 같다.', tag: '손의 힘이 부력을 정한다고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '병이 물에 닿는 순간 부력이 가장 크고 그 뒤로는 점점 작아지게 된다', note: '병이 물에 막 닿는 순간에는 밀어낸 물이 거의 없어 부력도 거의 없다. 잠길수록 커진다.', tag: '닿자마자 최대라고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D8', text: '병이 가벼울수록 병이 밀어내는 물이 적어져서 부력이 훨씬 작아지게 된다', note: '병이 가벼워도 잠긴 부피만큼 물을 밀어내 부력이 생긴다. 부력은 병의 무게가 아니라 잠긴 부피로 정해진다.', tag: '가벼우면 부력이 작다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '병을 눌렀을 때 물이 밖으로 넘쳐 나오지 않으면 부력은 전혀 생기지 않는다', note: '물이 넘치든 넘치지 않든 병은 잠긴 부피만큼 물을 밀어내며 그만큼 부력을 받는다.', tag: '넘쳐야 부력이 생긴다고 착각'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 4쪽 · 뜨고 가라앉는 조건은 밀도 비교
  // ---------------------------------------------------------------------------
  // K-6 · 같은 쇠공을 여러 액체에 잠기게 할 때 부력이 가장 큰 액체 (생성형)
  static const Map<String, double> _k6Density = {
    '에탄올': 0.79,
    '식용유': 0.92,
    '물': 1.0,
    '바닷물': 1.1,
    '진한 소금물': 1.2,
    '글리세린': 1.26,
    '수은': 13.6,
  };
  static const List<List<String>> _k6Sets = [
    ['수은', '물', '에탄올', '식용유'],
    ['수은', '글리세린', '물', '식용유'],
    ['글리세린', '진한 소금물', '물', '에탄올'],
    ['글리세린', '진한 소금물', '식용유', '바닷물'],
    ['바닷물', '물', '에탄올', '식용유'],
    ['수은', '진한 소금물', '바닷물', '에탄올'],
    ['글리세린', '진한 소금물', '물', '바닷물'],
    ['수은', '진한 소금물', '에탄올', '물'],
  ];

  /// 밀도가 큰 순서로 고른 [rank]번째 액체(0이 가장 큼)의 보기 글.
  static String _k6Text(ScienceParamValues v, int rank) {
    final names = [..._k6Sets[v.n('k')]]
      ..sort((a, b) => _k6Density[b]!.compareTo(_k6Density[a]!));
    final name = names[rank];
    return '$name(${fluidNd(_k6Density[name]!)} g/cm³)';
  }

  static ScienceWrongRule _k6Wrong(int rank, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) => _k6Text(v, rank),
        note: (v) {
          final names = [..._k6Sets[v.n('k')]]
            ..sort((a, b) => _k6Density[b]!.compareTo(_k6Density[a]!));
          final top = names[0];
          final me = names[rank];
          if (rank == 3) {
            return '네 액체 중 $me의 밀도가 가장 작다. 같은 부피에서 가장 가벼워 부력이 가장 작다.';
          }
          return '$me의 밀도(${fluidNd(_k6Density[me]!)})는 $top(${fluidNd(_k6Density[top]!)})보다 작다. 같은 부피일 때 $me의 무게는 $top보다 작아 부력이 더 작다.';
        },
      );
  static final ScienceParamTemplate k6 = ScienceParamTemplate(
    slotId: 'P-FL-03-K-6',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k6Sets.length)),
    ],
    question: (v) =>
        '크기가 같은 쇠공을 눌러서 다음 액체에 각각 완전히 잠기게 했다. 쇠공이 받는 부력이 가장 큰 액체는?',
    correct: (v) => _k6Text(v, 0),
    explain: (v, right) {
      final names = [..._k6Sets[v.n('k')]]
        ..sort((a, b) => _k6Density[b]!.compareTo(_k6Density[a]!));
      return '완전히 잠기면 밀어낸 액체의 부피는 모두 같고 부력은 그 액체의 무게와 같다. 같은 부피에서 가장 무거운 ${names[0]}에서 부력이 가장 크다.';
    },
    explainAllWrong: true,
    wrongRules: [
      _k6Wrong(1, '밀도 순서를 잘못 비교'),
      _k6Wrong(2, '밀도 순서를 잘못 비교'),
      _k6Wrong(3, '밀도가 작을수록 부력이 크다고 착각'),
    ],
  );

  static const ScienceChoicePool k7 = ScienceChoicePool(
    slotId: 'P-FL-03-K-7',
    question: '맹물에 가라앉아 있던 달걀이 소금을 충분히 녹인 물에서는 떠올랐다. 그 까닭으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '소금물은 같은 부피의 맹물보다 더 무거워서 달걀이 받는 부력이 더 커졌다', note: '소금물은 같은 부피에서 더 무거워 부력이 커진다.'),
      ScienceChoiceCandidate(id: 'A2', text: '소금물의 밀도가 달걀의 밀도보다 커져서 부력이 중력보다 더 커지게 되었다', note: '액체의 밀도가 달걀보다 커지면 부력이 중력을 이긴다.'),
      ScienceChoiceCandidate(id: 'A3', text: '달걀은 그대로인데 액체가 무거워져서 위로 받쳐 주는 힘이 더 세졌다', note: '달걀은 그대로이고 액체가 무거워져 부력이 세졌다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '소금이 달걀 껍데기에 달라붙어서 달걀 자체의 질량이 그만큼 줄어들었다', note: '소금이 붙는다고 달걀의 질량이 줄어들지는 않는다. 떠오르는 까닭은 소금물의 밀도가 커진 것이다.', tag: '달걀의 질량이 줄었다고 착각', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D2', text: '소금이 달걀을 위로 끌어올리는 힘을 따로 만들어 주어서 떠오르게 되었다', note: '소금이 위로 끌어올리는 힘을 따로 만드는 것이 아니다. 소금물의 밀도가 커져 부력이 커진 것이다.', tag: '소금이 힘을 만든다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '소금물은 같은 부피의 맹물보다 더 가벼워서 달걀이 더 쉽게 떠오르게 되었다', note: '소금이 녹으면 같은 부피의 물이 더 무거워진다. 소금물은 맹물보다 무거워서 달걀을 더 세게 받친다.', tag: '소금물이 더 가볍다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D4', text: '소금물에서는 중력이 약해져서 달걀이 받는 아래쪽 힘이 작아지게 되었다', note: '액체가 바뀌어도 달걀이 받는 중력은 그대로이다. 달라진 것은 위로 받치는 부력이다.', tag: '액체가 중력을 바꾼다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '달걀 속의 공기가 소금과 만나 부풀어서 달걀의 부피가 훨씬 커지게 되었다', note: '달걀이 부풀어 부피가 커지는 것이 아니다. 달걀은 그대로이고 액체의 밀도가 커진 것이다.', tag: '달걀이 부푼다고 착각', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D6', text: '소금이 녹으면서 물의 양이 늘어나 그 물이 달걀을 위로 밀어 올리게 되었다', note: '소금이 녹는다고 물이 달걀을 밀어 올릴 만큼 늘어나지는 않는다. 같은 부피의 물이 더 무거워진 것이 까닭이다.', tag: '물의 양 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D7', text: '소금물에서는 달걀이 밀어내는 물의 부피가 줄어들어 달걀이 가벼워졌다', note: '완전히 잠긴 달걀이 밀어내는 물의 부피는 같다. 달라진 것은 액체의 밀도이다.', tag: '밀어낸 부피가 줄었다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '소금물에서는 부력이 오히려 작아지지만 달걀이 가벼워져서 떠오르게 되었다', note: '소금물에서는 부력이 오히려 커진다. 달걀이 가벼워져서 뜨는 것이 아니다.', tag: '부력이 작아진다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D9', text: '소금알갱이가 달걀 아래쪽에 거품을 만들어서 그 거품이 달걀을 밀어 올렸다', note: '거품이 달걀을 밀어 올리는 것이 아니다. 소금물의 큰 밀도가 달걀을 띄운다.', tag: '거품이 띄운다고 착각'),
    ],
  );

  // K-8 · 떠 있는 물체의 부력 = 무게 (생성형)
  static const List<int> _k8Masses = [200, 300, 450, 150, 500, 250, 350, 120];
  static String _k8Newton(int m) => '${fluidN(m / 100)} N';
  static final ScienceParamTemplate k8 = ScienceParamTemplate(
    slotId: 'P-FL-03-K-8',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k8Masses.length)),
    ],
    question: (v) {
      final m = _k8Masses[v.n('k')];
      return '질량이 $m g인 나무토막이 물 위에 가만히 떠 있다. 질량 100 g인 물체의 무게를 약 1 N으로 볼 때 나무토막이 받는 부력은 약 몇 N인가?';
    },
    correct: (v) => _k8Newton(_k8Masses[v.n('k')]),
    explain: (v, right) {
      final m = _k8Masses[v.n('k')];
      return '가만히 떠 있으면 위로 미는 부력과 아래로 당기는 중력의 크기가 같다. 무게가 $m÷100=${fluidN(m / 100)} N이므로 부력도 약 $right이다.';
    },
    explainAllWrong: true,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '질량의 숫자를 그대로 N으로 씀',
        build: (v) => '${_k8Masses[v.n('k')]} N',
        note: (v) => '100 g이 약 1 N이다. 질량의 숫자를 그대로 N으로 쓸 수 없다.',
      ),
      ScienceWrongRule(
        tag: '환산을 10으로만 나눔',
        build: (v) => '${fluidN(_k8Masses[v.n('k')] / 10)} N',
        note: (v) => '10으로만 나눈 보기는 틀리다. 100 g이 약 1 N이므로 100으로 나눈다.',
      ),
      ScienceWrongRule(
        tag: '환산을 1000으로 나눔',
        build: (v) => '${fluidN(_k8Masses[v.n('k')] / 1000)} N',
        note: (v) => '1000으로 나눈 보기는 틀리다. 100 g이 약 1 N이다.',
      ),
      ScienceWrongRule(
        tag: '떠 있으면 부력이 없다고 착각',
        build: (v) => '0 N',
        note: (v) => '떠 있는 물체도 부력을 받는다. 부력의 크기가 물체의 무게와 같아서 0 N이 아니다.',
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 5쪽 · 속이 비면 뜰 수 있다
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k9 = ScienceChoicePool(
    slotId: 'P-FL-03-K-9',
    question: '꼭 뭉친 알루미늄 호일은 물에 가라앉는데, 같은 호일로 그릇 모양을 만들어 올리면 뜬다. 그 까닭으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '그릇 모양은 물에 잠기는 부분이 커서 밀어내는 물이 많아져 부력이 더 커진다', note: '잠긴 부분이 크면 밀어낸 물이 늘어 부력이 커진다.'),
      ScienceChoiceCandidate(id: 'A2', text: '질량은 같지만 부피가 커져서 호일 전체의 평균 밀도가 물보다 더 작아진다', note: '부피가 커지면 평균 밀도가 물보다 작아져 뜬다.'),
      ScienceChoiceCandidate(id: 'A3', text: '호일의 양은 그대로이고 모양만 바뀌어서 같은 무게를 더 큰 부력이 받친다', note: '모양을 바꾸면 밀어낸 물이 늘어 부력이 무게를 받친다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '그릇 모양으로 펴면 호일의 질량이 줄어들어 뭉쳤을 때보다 훨씬 가벼워진다', note: '모양을 바꿔도 호일의 질량은 그대로이다. 뜨는 까닭은 질량이 줄어서가 아니라 부피가 커져서이다.', tag: '모양이 질량을 바꾼다고 착각', conflictsWith: ['A2', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '그릇 모양이 되면 호일의 재료가 물보다 가벼운 다른 물질로 바뀌어 버린다', note: '호일 모양을 바꿔도 재료는 알루미늄 그대로이다. 재료의 밀도도 변하지 않는다.', tag: '재료가 바뀐다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '그릇 모양에서는 중력이 작용하지 않아서 호일을 아래로 당기는 힘이 사라진다', note: '모양과 상관없이 중력은 그대로 작용한다. 그릇 모양이어도 호일은 중력을 받는다.', tag: '그릇이면 중력이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '뭉친 호일에는 물이 스며들어 무거워지지만 그릇 모양에는 물이 스며들지 않는다', note: '두 모양의 차이는 물이 스며드는지가 아니다. 그릇 모양이 밀어내는 물의 양이 훨씬 많은 것이다.', tag: '스며듦 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D5', text: '뭉친 호일은 물을 전혀 밀어내지 못하고 그릇 모양만 물을 밀어낼 수 있다', note: '뭉친 호일도 자기 부피만큼 물을 밀어낸다. 다만 밀어낸 물이 그릇 모양보다 훨씬 적다.', tag: '뭉치면 물을 못 밀어낸다고 착각', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D6', text: '그릇 모양에서는 호일 안의 공기가 호일의 질량을 없애 주어서 훨씬 가벼워진다', note: '공기가 호일의 질량을 없애 주지는 않는다. 공기 때문에 부피가 커져 평균 밀도가 작아질 뿐이다.', tag: '공기가 질량을 없앤다고 착각', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D7', text: '그릇 모양이 되면 물의 밀도가 작아져서 호일이 상대적으로 가벼워지게 된다', note: '물의 밀도는 호일의 모양과 상관없이 그대로이다. 달라진 것은 호일 전체의 평균 밀도이다.', tag: '물의 밀도가 변한다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '뭉친 호일은 부력을 전혀 받지 않고 그릇 모양의 호일만 부력을 받게 된다', note: '뭉친 호일도 물속에서 부력을 받는다. 다만 부력이 무게보다 작아서 가라앉는다.', tag: '가라앉으면 부력이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '뭉친 호일은 알루미늄이고 그릇 모양은 다른 금속이 섞인 호일로 만들어져 있다', note: '두 모양 모두 같은 호일로 만들었으므로 재료는 같다. 달라진 것은 모양과 부피이다.', tag: '다른 재료라고 착각'),
    ],
  );

  // K-10 · 속이 빈 그릇의 평균 밀도 구하기 (생성형)
  static const List<List<int>> _k10Values = [
    [480, 600],
    [350, 500],
    [540, 600],
    [360, 800],
    [630, 700],
    [600, 800],
    [450, 500],
    [240, 300],
  ]; // 전체 질량 g, 전체 부피 cm³
  static final ScienceParamTemplate k10 = ScienceParamTemplate(
    slotId: 'P-FL-03-K-10',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k10Values.length)),
    ],
    question: (v) {
      final p = _k10Values[v.n('k')];
      return '속이 빈 쇠 그릇의 전체 질량이 ${p[0]} g이고 속이 빈 부분까지 합친 전체 부피가 ${p[1]} cm³이다. 이 그릇의 평균 밀도는?';
    },
    correct: (v) {
      final p = _k10Values[v.n('k')];
      return '${fluidN(p[0] / p[1])} g/cm³';
    },
    explain: (v, right) {
      final p = _k10Values[v.n('k')];
      return '평균 밀도는 전체 질량을 전체 부피로 나누어 구한다. ${p[0]}÷${p[1]}=${fluidN(p[0] / p[1])}이므로 평균 밀도는 $right이다.';
    },
    explainAllWrong: true,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '나눗셈을 거꾸로',
        build: (v) {
          final p = _k10Values[v.n('k')];
          return '${fluidN(p[1] / p[0])} g/cm³';
        },
        note: (v) => '부피÷질량으로 나누면 순서가 거꾸로이다. 평균 밀도는 질량÷부피이다.',
      ),
      ScienceWrongRule(
        tag: '쇠의 밀도를 그대로 씀',
        build: (v) => '7.9 g/cm³',
        note: (v) => '쇠의 밀도 7.9는 속이 꽉 찬 쇠의 값이다. 속이 빈 그릇은 빈 부분까지 합친 평균을 구한다.',
      ),
      ScienceWrongRule(
        tag: '질량을 그대로 밀도로 씀',
        build: (v) => '${_k10Values[v.n('k')][0]} g/cm³',
        note: (v) => '질량의 숫자는 g 단위의 질량이다. 밀도는 질량을 부피로 나누어 구한다.',
      ),
      ScienceWrongRule(
        tag: '물과 같다고 착각',
        build: (v) => '1.0 g/cm³',
        note: (v) => '물과 같다고 볼 근거가 없다. 질량÷부피로 직접 계산하면 1.0이 아니다.',
      ),
    ],
  );

  static const ScienceChoicePool k11 = ScienceChoicePool(
    slotId: 'P-FL-03-K-11',
    question: '잠수함이 탱크의 물을 압축 공기로 밀어내자 떠오르기 시작했다. 이때 바뀐 것으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '부피는 그대로이고 전체 질량이 줄어서 평균 밀도가 바닷물보다 작아졌다', note: '부피는 같고 질량이 줄어 평균 밀도가 작아졌다.'),
      ScienceChoiceCandidate(id: 'A2', text: '부력은 거의 그대로인데 잠수함이 가벼워져서 중력이 부력보다 더 작아졌다', note: '부력은 거의 그대로이고 중력이 부력보다 작아졌다.'),
      ScienceChoiceCandidate(id: 'A3', text: '탱크에 든 물이 줄어 잠수함 전체가 가벼워지면서 부력이 중력보다 커졌다', note: '가벼워져서 중력보다 부력이 더 커졌다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '잠수함의 부피가 크게 커져서 밀어내는 바닷물이 늘고 부력이 몇 배로 커졌다', note: '탱크의 물을 빼도 잠수함의 바깥 부피는 그대로이다. 그래서 부력은 거의 변하지 않는다.', tag: '부피가 커진다고 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D2', text: '바닷물의 밀도가 작아져서 같은 잠수함을 훨씬 더 쉽게 띄울 수 있게 되었다', note: '잠수함은 바닷물의 밀도를 바꿀 수 없다. 바뀌는 것은 잠수함 자신의 평균 밀도이다.', tag: '바닷물 밀도가 변한다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '탱크에 공기가 들어가자 잠수함에 작용하는 중력이 사라져서 위로 올라갔다', note: '중력은 사라지지 않는다. 탱크의 물이 줄어 잠수함의 질량이 줄었으므로 중력이 조금 작아졌을 뿐이다.', tag: '공기가 중력을 없앤다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '잠수함의 평균 밀도가 바닷물보다 커져서 부력이 중력을 이기게 되었다', note: '평균 밀도가 바닷물보다 커지면 오히려 가라앉는다. 떠오르려면 평균 밀도가 바닷물보다 작아져야 한다.', tag: '밀도 비교를 거꾸로', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D5', text: '압축 공기가 잠수함을 위로 밀어 올리는 힘을 따로 만들어 내서 올라갔다', note: '압축 공기가 위로 미는 힘을 따로 만드는 것이 아니다. 잠수함이 가벼워져 부력이 중력보다 커진 것이다.', tag: '공기가 직접 민다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '부력이 잠시 사라졌다가 다시 생기면서 그 힘으로 잠수함이 위로 올라갔다', note: '부력은 잠수함이 물속에 있는 동안 계속 작용한다. 사라졌다가 다시 생기는 힘이 아니다.', tag: '부력이 껐다 켜진다고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '탱크의 물을 빼자 잠수함의 부피가 줄어서 물에 잠긴 정도가 작아졌다', note: '완전히 잠긴 잠수함의 부피는 탱크의 물을 빼도 변하지 않는다. 달라지는 것은 질량이다.', tag: '부피가 줄어든다고 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D8', text: '잠수함의 질량은 그대로이고 부력만 훨씬 크게 늘어나서 위로 올라갔다', note: '탱크의 물을 빼면 질량이 줄고, 부피가 같아 부력은 거의 그대로이다. 질량이 그대로라는 말은 틀리다.', tag: '질량은 그대로 부력만 는다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D9', text: '탱크의 물이 빠지면서 잠수함의 밀도가 바닷물과 같아져 계속 올라갔다', note: '밀도가 같으면 부력과 중력이 같아 그 자리에 머문다. 계속 올라가려면 밀도가 더 작아야 한다.', tag: '밀도가 같으면 뜬다고 착각'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 6쪽 · 조심할 점
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k12 = ScienceChoicePool(
    slotId: 'P-FL-03-K-12',
    question: '‘무거우면 가라앉고 가벼우면 뜬다’는 말은 반쪽만 맞다. 그 까닭으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '쇠못은 가라앉고 커다란 통나무는 뜨듯이 질량이 아니라 밀도로 정해진다', note: '뜨고 가라앉음은 질량이 아니라 밀도로 정해진다.'),
      ScienceChoiceCandidate(id: 'A2', text: '같은 부피일 때의 질량인 밀도가 액체보다 큰지 작은지에 따라 갈리게 된다', note: '밀도를 액체와 비교하여 크면 가라앉고 작으면 뜬다.'),
      ScienceChoiceCandidate(id: 'A3', text: '질량이 아주 큰 물체도 밀도가 액체보다 작으면 얼마든지 뜰 수 있게 된다', note: '질량이 커도 밀도가 작으면 뜰 수 있다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '물체가 가벼울수록 부력이 항상 더 커져서 어떤 경우에도 반드시 뜨게 된다', note: '가벼워도 부피가 아주 작아 밀도가 크면 가라앉을 수 있다. 가벼움만으로는 정해지지 않는다.', tag: '가벼우면 항상 뜬다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '무거운 물체는 질량이 커서 어떤 액체에서도 예외 없이 반드시 가라앉게 된다', note: '질량이 커도 부피가 커서 밀도가 작으면 뜬다. 커다란 통나무나 배가 그 예이다.', tag: '무거우면 반드시 가라앉는다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '크기가 큰 물체일수록 부력이 작아져서 어떤 경우에도 무조건 가라앉게 된다', note: '크기가 클수록 밀어낸 물이 많아 부력이 커진다. 그러므로 크다고 무조건 가라앉지 않는다.', tag: '크면 가라앉는다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '모양이 둥근 물체만 뜨고 각진 물체는 질량과 상관없이 모두 가라앉게 된다', note: '모양이 아니라 평균 밀도로 정해진다. 속이 비어 있으면 각진 물체도 뜬다.', tag: '모양이 정한다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '물체의 색이 어두울수록 물을 더 많이 끌어당겨서 깊이 가라앉게 된다', note: '색은 뜨고 가라앉음과 관계가 없다. 물체와 액체의 밀도를 비교해야 한다.', tag: '색 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D6', text: '뜨는 물체만 물에게서 부력을 받고 가라앉는 물체는 부력을 받지 않는다', note: '가라앉는 물체도 물속에서는 부력을 받는다. 다만 부력이 중력보다 작을 뿐이다.', tag: '가라앉으면 부력이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '질량이 같은 물체끼리는 모양이 달라도 똑같이 뜨거나 똑같이 가라앉게 된다', note: '질량이 같아도 부피가 다르면 밀도가 달라 결과도 달라진다. 질량만으로는 정해지지 않는다.', tag: '질량이 같으면 결과도 같다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '물에 뜨는 물체는 질량이 거의 없고 가라앉는 물체만 질량을 가지고 있다', note: '뜨는 물체도 질량이 있다. 통나무나 배도 무겁지만 밀도가 물보다 작아서 뜬다.', tag: '뜨면 질량이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '물체가 놓인 깊이가 깊어질수록 물체가 더 무거워져서 가라앉게 되는 것이다', note: '깊이가 깊어진다고 물체의 질량이 늘어나지는 않는다. 가라앉는 까닭은 밀도 비교이다.', tag: '깊이 탓으로 돌림'),
    ],
  );

  static const ScienceChoicePool k13 = ScienceChoicePool(
    slotId: 'P-FL-03-K-13',
    question: '물속에 완전히 잠긴 잠수부가 더 깊이 내려갈수록 귀가 아파 온다. 이때에 대한 설명으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '깊을수록 물이 더 세게 누르지만 밀어낸 물의 양이 같아 부력은 그대로다', note: '깊이는 누르는 힘을 키울 뿐 밀어낸 물의 양은 같다.'),
      ScienceChoiceCandidate(id: 'A2', text: '귀가 아픈 것은 깊이에 따라 커진 물의 누르는 힘 탓이며 부력과 다르다', note: '귀가 아픈 까닭은 커진 누르는 힘이며 부력과는 다르다.'),
      ScienceChoiceCandidate(id: 'A3', text: '몸이 밀어낸 물의 양이 깊이와 상관없이 같으므로 몸이 받는 부력도 같다', note: '완전히 잠기면 밀어낸 물의 양이 같아 부력도 같다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '깊이 내려갈수록 부력도 같은 비율로 커져서 몸이 점점 더 잘 뜨게 된다', note: '완전히 잠긴 뒤에는 밀어낸 물의 양이 같아 깊어져도 부력은 커지지 않는다.', tag: '깊이에 따라 부력이 커진다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '깊이 내려갈수록 부력이 점점 작아져서 몸이 계속 아래로 가라앉게 된다', note: '완전히 잠긴 뒤에는 깊어져도 밀어낸 물의 양이 같아 부력은 줄지 않고 그대로이다.', tag: '깊이에 따라 부력이 작아진다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '귀가 아픈 것은 부력이 커졌기 때문이며 물이 누르는 힘은 변하지 않는다', note: '귀가 아픈 것은 깊이에 따라 커지는 물의 누르는 힘 때문이다. 부력은 커지지 않는다.', tag: '아픈 까닭을 부력으로 착각', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D4', text: '깊은 곳에서는 물의 밀도가 아주 커져서 몸이 받는 부력도 크게 달라진다', note: '물의 밀도는 깊어져도 거의 변하지 않는다. 그래서 부력도 거의 달라지지 않는다.', tag: '깊이에 따라 물의 밀도가 크게 변한다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '깊은 곳에서는 잠수부의 질량이 늘어나서 부력도 그에 따라 함께 늘어난다', note: '깊이가 깊다고 몸의 질량이 늘어나지는 않는다. 부력이 늘어나는 것도 아니다.', tag: '깊이가 질량을 바꾼다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '깊이 들어갈수록 중력이 커져서 부력이 이를 이기지 못하고 점점 줄어든다', note: '깊이에 따라 중력이 커지지는 않는다. 부력도 줄어들지 않는다.', tag: '깊이가 중력을 키운다고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '물이 누르는 힘은 깊이와 상관이 없고 귀가 아픈 것은 몸이 차가워져서이다', note: '물이 누르는 힘은 깊을수록 커지고, 그 때문에 귀가 아프다. 몸이 차가워져서가 아니다.', tag: '누르는 힘이 깊이와 무관하다고 착각', conflictsWith: ['A1', 'A2']),
      ScienceChoiceCandidate(id: 'D8', text: '부력은 수면 가까이에서만 생기고 깊은 곳에서는 물이 위로 받쳐 주지 못한다', note: '부력은 깊은 곳에서도 생긴다. 위아래 면이 받는 힘의 차이가 부력이기 때문이다.', tag: '깊은 곳에는 부력이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '귀가 아파 오면 몸이 밀어내는 물의 양이 줄어들어서 부력도 작아지게 된다', note: '귀가 아프다고 몸이 밀어내는 물의 양이 줄지 않는다. 그래서 부력도 작아지지 않는다.', tag: '아픔과 부력을 연결'),
    ],
  );
}
