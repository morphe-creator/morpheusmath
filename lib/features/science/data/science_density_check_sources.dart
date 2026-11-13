import 'package:morpheusmath/features/science/data/science_fluid_format.dart';
import 'package:morpheusmath/features/science/domain/science_choice_pool.dart';
import 'package:morpheusmath/features/science/domain/science_item_source.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_param_item.dart';

/// 밀도(P-FL-01) 이론 노드의 「개념 문제」 13개(풀 9 · 생성형 4).
///
/// 연습 노드(`P-FL-01-P-n`)와 문항이 겹치지 않도록 따로 만든 문항이다.
/// 슬롯 id는 `P-FL-01-K-n`이며 연습·대결의 문항 목록에는 들어가지 않는다.
/// 쪽 배치: 1쪽 K-1·K-2 / 2쪽 K-3 / 3쪽 K-4·K-5 / 4쪽 K-6·K-7 /
/// 5쪽 K-8·K-9 / 6쪽 K-10·K-11 / 7쪽 K-12·K-13.
class ScienceDensityCheckSources {
  ScienceDensityCheckSources._();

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
  // 1쪽 · 같은 부피로 비교기
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k1 = ScienceChoicePool(
    slotId: 'P-FL-01-K-1',
    question: '크기(부피)가 똑같은 나무 공과 쇠 공을 손에 하나씩 올려 보니 쇠 공이 훨씬 무겁게 느껴졌다. 그 까닭으로 가장 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피 안에 든 물질의 양이 쇠 쪽에 훨씬 더 많이 있어서', note: '크기가 같으므로 무게 차이는 같은 부피 안에 든 질량의 차이에서 나온다.'),
      ScienceChoiceCandidate(id: 'A2', text: '쇠는 나무보다 같은 부피에 든 입자가 더 무겁고 촘촘히 모여 있어서', note: '입자가 무겁고 촘촘할수록 같은 부피 안의 질량이 커진다.'),
      ScienceChoiceCandidate(id: 'A3', text: '쇠 공은 1 cm³ 안에 든 질량인 밀도가 나무 공보다 훨씬 커서', note: '같은 부피에서 질량이 클수록 밀도가 크고 더 무겁다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '쇠 공이 나무 공보다 부피가 훨씬 더 커서 그만큼 질량도 많아서', note: '문제에서 두 공의 크기(부피)가 같다고 했다. 부피가 같은데 쇠 공이 더 무거운 까닭을 부피 차이에서 찾을 수 없다.', tag: '부피가 다르다고 착각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '쇠 공은 겉이 더 매끄러워서 손바닥을 누르는 힘이 훨씬 커져서', note: '겉이 매끄러운 정도는 손에 느껴지는 무게와 관계가 없다. 무게는 안에 든 물질의 질량으로 정해진다.', tag: '겉모습 성질과 혼동'),
      ScienceChoiceCandidate(id: 'D3', text: '나무 공은 속이 완전히 비어 있어서 질량이 전혀 없다고 볼 수 있어서', note: '나무 공도 나무라는 물질로 이루어져 있어 질량이 있다. 쇠 공보다 작을 뿐 0은 아니다.', tag: '속이 비면 질량이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '크기가 같으면 질량도 반드시 같고 느낌만 사람마다 달라서 그렇게 보여서', note: '크기가 같아도 물질이 다르면 질량이 다르다. 쇠 공이 실제로 더 무거워서 무겁게 느껴진 것이다.', tag: '같은 크기는 같은 질량이라고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D5', text: '쇠 공이 놓인 곳에서는 지구가 쇠 공을 더 세게 끌어당기고 있어서', note: '두 공은 같은 손 위, 같은 곳에 있어 중력의 조건이 같다. 위치가 아니라 물질의 차이 때문이다.', tag: '위치 때문에 무게가 다르다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '쇠는 단단해서 같은 크기라도 질량이 저절로 더 늘어나게 되어서', note: '단단한 정도와 질량은 다른 성질이다. 단단하다고 해서 질량이 저절로 늘어나지는 않는다.', tag: '단단함과 질량 혼동'),
      ScienceChoiceCandidate(id: 'D7', text: '나무는 물에 뜨는 물질이라서 저울이 질량을 거의 읽지 못해서', note: '물에 뜨는 나무도 질량이 있어 저울로 잴 수 있다. 뜨는 것은 질량이 없어서가 아니라 밀도가 작아서이다.', tag: '뜨는 물질은 질량이 없다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '쇠 공을 올릴 때에만 손을 더 세게 쥐기 때문에 무거운 느낌이 나서', note: '손을 쥐는 세기는 느낌을 바꿀 뿐 공의 질량을 바꾸지 못한다. 실제로 쇠 공의 질량이 더 크다.', tag: '느낌 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D9', text: '쇠는 늘 온도가 낮은 물질이라서 같은 부피에서도 더 무겁게 느껴져서', note: '온도가 낮다고 같은 부피의 물체가 더 무거워지지는 않는다. 차이의 까닭은 같은 부피 안에 든 질량이다.', tag: '온도 탓으로 돌림'),
    ],
  );

  static const ScienceChoicePool k2 = ScienceChoicePool(
    slotId: 'P-FL-01-K-2',
    question: '밀도가 크다는 것이 의미하는 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피에 든 질량이 크다는 뜻이다', note: '밀도는 질량÷부피이다. 같은 부피 안에 질량이 많이 들어 있을수록 밀도가 크다.'),
      ScienceChoiceCandidate(id: 'A2', text: '1 cm³ 안에 든 질량이 크다는 뜻이다', note: '밀도는 1 cm³ 안에 든 질량이다. 그 값이 크면 같은 부피에서 더 무겁다.'),
      ScienceChoiceCandidate(id: 'A3', text: '부피를 똑같이 맞추면 질량이 더 크다는 뜻이다', note: '부피가 같을 때 질량이 큰 쪽이 밀도가 크다. 밀도는 부피 한 단위당 질량이다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '그 물체의 전체 질량이 다른 물체보다 크다는 뜻이다', note: '질량은 물체 전체의 양이다. 부피가 아주 크면 질량이 커도 밀도는 작을 수 있다.', tag: '전체 질량과 혼동', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '물체가 차지하는 공간의 크기가 더 크다는 뜻이다', note: '부피는 차지하는 공간의 크기이다. 밀도가 크면 오히려 같은 질량이 더 작은 부피에 들어 있다.', tag: '부피와 혼동'),
      ScienceChoiceCandidate(id: 'D3', text: '물에 넣으면 물보다 가벼워 반드시 물 위에 뜬다는 뜻이다', note: '물보다 밀도가 크면 같은 부피의 물보다 무거워 가라앉는다. 밀도가 크면 뜨기 어렵다.', tag: '뜨고 가라앉음을 반대로 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '물체가 매우 단단해서 힘을 줘도 잘 부서지지 않는다는 뜻이다', note: '단단한 정도는 밀도와 다른 성질이다. 말랑한 납도 밀도가 매우 크다.', tag: '단단함과 혼동'),
      ScienceChoiceCandidate(id: 'D5', text: '같은 부피에 들어 있는 질량이 오히려 작다는 뜻이다', note: '뜻이 반대이다. 같은 부피 안의 질량이 작으면 밀도가 작은 것이다.', tag: '밀도의 뜻을 반대로 이해', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D6', text: '질량이 같을 때 차지하는 부피가 더 크다는 뜻이다', note: '밀도가 크면 같은 질량이 더 작은 부피에 모여 있다. 부피가 크면 밀도는 작다.', tag: '밀도의 뜻을 반대로 이해'),
      ScienceChoiceCandidate(id: 'D7', text: '물체를 크게 만들수록 값이 점점 커지는 성질이라는 뜻이다', note: '같은 물질은 크게 만들어도 질량과 부피가 같은 비율로 늘어 밀도가 그대로이다.', tag: '크기에 따라 변한다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '물체를 이루는 입자 하나하나의 크기가 크다는 뜻이다', note: '밀도는 입자 한 개의 크기가 아니라 같은 부피 안에 든 질량으로 정해진다.', tag: '입자 크기와 혼동'),
      ScienceChoiceCandidate(id: 'D9', text: '물체의 색이 진하고 겉모습이 뚜렷하다는 뜻이다', note: '색은 밀도와 관계가 없다. 밀도는 질량을 부피로 나눈 값으로 정한다.', tag: '겉모습과 혼동'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 2쪽 · 질량과 부피
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k3 = ScienceChoicePool(
    slotId: 'P-FL-01-K-3',
    question: '부피에 대한 설명으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '1 mL는 1 cm³와 같은 부피를 나타낸다', note: '1 mL와 1 cm³는 이름만 다른 같은 부피이다.'),
      ScienceChoiceCandidate(id: 'A2', text: '1 L는 1000 mL와 같은 부피를 나타낸다', note: '1 L를 1000개로 나눈 한 칸이 1 mL이다.'),
      ScienceChoiceCandidate(id: 'A3', text: '반듯한 상자의 부피는 가로, 세로, 높이를 곱해서 구한다', note: '반듯한 물체는 세 길이를 곱해 부피를 구한다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '부피는 윗접시저울로 재며 g이나 kg으로 나타낸다', note: 'g과 kg은 질량의 단위이고 윗접시저울은 질량을 잰다. 부피는 눈금실린더 등으로 재고 mL, cm³, L로 나타낸다.', tag: '질량과 혼동'),
      ScienceChoiceCandidate(id: 'D2', text: '1 L는 100 mL와 같은 부피를 나타낸다', note: '1 L는 1000 mL이다. 100 mL는 1 L의 10분의 1밖에 되지 않는다.', tag: '단위 환산 오류', conflictsWith: ['A2']),
      ScienceChoiceCandidate(id: 'D3', text: '1 mL는 10 cm³와 같은 부피를 나타낸다', note: '1 mL는 1 cm³와 같다. 10 cm³는 10 mL에 해당한다.', tag: '단위 환산 오류', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D4', text: '돌처럼 울퉁불퉁한 물체는 부피를 구할 수 없고 질량만 잴 수 있다', note: '울퉁불퉁한 돌도 물에 넣으면 물이 올라간다. 오른 눈금의 차이로 부피를 구할 수 있다.', tag: '울퉁불퉁하면 부피를 못 잰다'),
      ScienceChoiceCandidate(id: 'D5', text: '물체를 무겁게 만들면 부피도 같은 비율로 반드시 늘어난다', note: '질량과 부피는 서로 다른 양이다. 같은 부피의 납과 솜의 질량이 다르듯 무겁다고 부피가 늘지는 않는다.', tag: '질량과 부피를 같은 것으로 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '반듯한 상자의 부피는 가로, 세로, 높이를 모두 더해서 구한다', note: '세 길이를 더하면 길이의 합이 될 뿐이다. 부피는 가로×세로×높이로 곱해서 구한다.', tag: '곱셈과 덧셈 혼동', conflictsWith: ['A3']),
      ScienceChoiceCandidate(id: 'D7', text: '부피는 장소가 바뀌면 달라지지만 질량은 달라지지 않는다', note: '부피도 질량처럼 장소가 바뀐다고 달라지지 않는다. 물체의 양과 모양이 같으면 어디서나 같다.', tag: '부피가 장소에 따라 변한다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '눈금실린더로는 물체의 질량을 직접 잴 수 있다', note: '눈금실린더는 부피를 재는 도구이다. 질량은 저울로 잰다.', tag: '도구 혼동'),
      ScienceChoiceCandidate(id: 'D9', text: '물에 잠긴 돌의 부피는 처음 물의 눈금과 같다', note: '돌이 잠기면 물의 눈금이 올라간다. 돌의 부피는 나중 눈금에서 처음 눈금을 뺀 값이다.', tag: '처음 눈금을 부피로 착각'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 3쪽 · 밀도 = 질량 ÷ 부피
  // ---------------------------------------------------------------------------
  // K-4 · 밀도와 질량으로 부피 구하기 (생성형)
  static const List<List<Object>> _k4Values = [
    ['철', 7.9, 158.0],
    ['철', 7.9, 39.5],
    ['알루미늄', 2.7, 81.0],
    ['알루미늄', 2.7, 13.5],
    ['구리', 9.0, 45.0],
    ['구리', 9.0, 180.0],
    ['납', 11.3, 113.0],
    ['금', 19.3, 96.5],
    ['수은', 13.6, 68.0],
  ]; // 물질, 밀도, 질량
  static double _k4Vol(List<Object> p) => (p[2] as double) / (p[1] as double);
  static final ScienceParamTemplate k4 = ScienceParamTemplate(
    slotId: 'P-FL-01-K-4',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k4Values.length)),
    ],
    question: (v) {
      final p = _k4Values[v.n('k')];
      return '${p[0]}(밀도 ${fluidNd(p[1] as double)} g/cm³) 조각의 질량이 ${fluidN(p[2] as double)} g이다. 이 조각의 부피는?';
    },
    correct: (v) => '${fluidN(_k4Vol(_k4Values[v.n('k')]))} cm³',
    explain: (v, right) {
      final p = _k4Values[v.n('k')];
      return '부피는 질량을 밀도로 나누어 구한다. ${fluidN(p[2] as double)}÷${fluidNd(p[1] as double)}=${fluidN(_k4Vol(p))}이므로 $right이다.';
    },
    explainAllWrong: true,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '곱셈으로 착각',
        build: (v) {
          final p = _k4Values[v.n('k')];
          return '${fluidN((p[1] as double) * (p[2] as double))} cm³';
        },
        note: (v) => '질량과 밀도를 곱하면 안 된다. 밀도는 질량÷부피이므로 부피는 질량을 밀도로 나누어 구한다.',
      ),
      ScienceWrongRule(
        tag: '나눗셈 거꾸로',
        build: (v) {
          final p = _k4Values[v.n('k')];
          return '${fluidN((p[1] as double) / (p[2] as double))} cm³';
        },
        note: (v) => '밀도÷질량으로 나누면 순서가 거꾸로이다. 부피는 질량을 밀도로 나누어 구한다.',
      ),
      ScienceWrongRule(
        tag: '질량을 그대로 부피로 씀',
        build: (v) {
          final p = _k4Values[v.n('k')];
          return '${fluidN(p[2] as double)} cm³';
        },
        note: (v) => '질량의 숫자를 그대로 쓰면 밀도가 1 g/cm³일 때만 맞다. 밀도로 나누어야 부피가 된다.',
      ),
      ScienceWrongRule(
        tag: '소수점 자리를 한 칸 틀림',
        build: (v) => '${fluidN(_k4Vol(_k4Values[v.n('k')]) * 10)} cm³',
        note: (v) => '계산 결과보다 10배 큰 값이다. 소수점 자리를 한 칸 잘못 옮기면 이런 값이 나온다.',
      ),
      ScienceWrongRule(
        tag: '소수점 자리를 반대로 한 칸 틀림',
        build: (v) => '${fluidN(_k4Vol(_k4Values[v.n('k')]) / 10)} cm³',
        note: (v) => '계산 결과보다 10배 작은 값이다. 소수점을 반대쪽으로 한 칸 잘못 옮기면 이런 값이 나온다.',
      ),
      ScienceWrongRule(
        tag: '뺄셈으로 착각',
        build: (v) {
          final p = _k4Values[v.n('k')];
          return '${fluidN((p[2] as double) - (p[1] as double))} cm³';
        },
        note: (v) => '질량과 밀도는 단위가 달라 뺄 수 없다. 뺄셈이 아니라 질량÷밀도로 구한다.',
      ),
    ],
  );

  // K-5 · 두 조각 중 밀도가 더 큰 쪽 (생성형, 표 문항)
  static const List<List<int>> _k5Values = [
    [24, 8, 36, 18],
    [45, 30, 40, 20],
    [60, 20, 90, 30],
    [50, 25, 36, 12],
    [28, 7, 60, 20],
    [54, 18, 70, 35],
    [35, 10, 28, 8],
    [48, 12, 72, 24],
  ]; // (가) 질량, (가) 부피, (나) 질량, (나) 부피
  static int _k5Answer(List<int> p) {
    final left = p[0] * p[3];
    final right = p[2] * p[1];
    if (left > right) return 0;
    if (left < right) return 1;
    return 2;
  }

  static const List<String> _k5Text = [
    '조각(가)가 밀도가 더 크다.',
    '조각(나)가 밀도가 더 크다.',
    '두 조각의 밀도가 같다.',
    '질량이 서로 달라서 밀도를 비교할 수 없다.',
  ];
  static ScienceWrongRule _k5Wrong(int slot, String tag) => ScienceWrongRule(
        tag: tag,
        alwaysInclude: true,
        build: (v) =>
            _k5Answer(_k5Values[v.n('k')]) == slot ? null : _k5Text[slot],
        note: (v) {
          final p = _k5Values[v.n('k')];
          final a = fluidN(p[0] / p[1]);
          final b = fluidN(p[2] / p[3]);
          if (slot == 3) return '부피가 달라도 질량÷부피로 밀도를 구하면 비교할 수 있다. 질량이 달라도 비교는 가능하다.';
          if (slot == 2) return '조각(가)의 밀도는 $a g/cm³, 조각(나)의 밀도는 $b g/cm³로 서로 다르다.';
          if (_k5Answer(p) == 2) return '두 조각의 밀도는 모두 $a g/cm³로 같다. 어느 쪽이 더 크다고 할 수 없다.';
          final mine = slot == 0 ? '가' : '나';
          final other = slot == 0 ? '나' : '가';
          final dm = slot == 0 ? a : b;
          final dn = slot == 0 ? b : a;
          return '조각($mine)의 밀도는 $dm g/cm³로 조각($other)의 $dn g/cm³보다 작다. 질량이 아니라 질량÷부피를 비교한다.';
        },
      );
  static final ScienceParamTemplate k5 = ScienceParamTemplate(
    slotId: 'P-FL-01-K-5',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k5Values.length)),
    ],
    question: (v) => '표는 두 조각 (가), (나)의 질량과 부피를 나타낸 것이다. 밀도가 더 큰 것은?',
    tables: (v) {
      final p = _k5Values[v.n('k')];
      return [
        ScienceTheoryTable(
          headers: const ['구분', '질량(g)', '부피(cm³)'],
          rows: [
            ['조각(가)', '${p[0]}', '${p[1]}'],
            ['조각(나)', '${p[2]}', '${p[3]}'],
          ],
        ),
      ];
    },
    correct: (v) => _k5Text[_k5Answer(_k5Values[v.n('k')])],
    explain: (v, right) {
      final p = _k5Values[v.n('k')];
      final a = fluidN(p[0] / p[1]);
      final b = fluidN(p[2] / p[3]);
      return '밀도는 질량÷부피이다. 조각(가)는 ${p[0]}÷${p[1]}=$a g/cm³, 조각(나)는 ${p[2]}÷${p[3]}=$b g/cm³이므로 $right';
    },
    explainAllWrong: true,
    wrongRules: [
      _k5Wrong(0, '질량만 보고 고름'),
      _k5Wrong(1, '질량만 보고 고름'),
      _k5Wrong(2, '같다고 착각'),
      _k5Wrong(3, '비교할 수 없다고 착각'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 4쪽 · 물질마다 다른 밀도
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k6 = ScienceChoicePool(
    slotId: 'P-FL-01-K-6',
    question: '물이 얼어 얼음이 될 때 일어나는 변화를 바르게 설명한 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '입자 수가 그대로여서 질량은 같고 부피만 늘어나 밀도가 조금 작아진다', note: '입자 수가 같으니 질량은 그대로이고, 부피만 늘어 밀도가 줄어든다.'),
      ScienceChoiceCandidate(id: 'A2', text: '질량은 변하지 않고 부피가 약 9 % 커져서 밀도가 약 0.92가 된다', note: '같은 질량을 더 큰 부피로 나누므로 밀도가 약 0.92로 작아진다.'),
      ScienceChoiceCandidate(id: 'A3', text: '같은 질량이 더 큰 부피로 퍼져서 얼음의 밀도가 물의 밀도보다 작아진다', note: '질량은 같고 부피가 커지면 1 cm³ 안의 질량이 줄어든다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '입자가 일부 사라져서 질량이 줄어들고 부피는 그대로여서 밀도가 작아진다', note: '물이 얼어도 입자는 사라지지 않아 질량은 그대로이다. 달라지는 것은 부피이다.', tag: '질량이 줄어든다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '얼음이 되면 입자가 새로 생겨서 질량이 늘고 그만큼 밀도가 커진다', note: '얼어도 입자가 새로 생기지 않아 질량은 늘지 않는다. 또 얼면 밀도는 커지지 않고 작아진다.', tag: '질량이 늘어난다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '질량도 부피도 전혀 변하지 않으므로 밀도도 조금도 변하지 않는다', note: '물이 얼면 부피가 약 9 % 늘어난다. 부피가 변하므로 질량÷부피인 밀도도 달라진다.', tag: '변화가 없다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D4', text: '얼면 입자가 더 촘촘히 모여서 부피가 줄어들고 그만큼 밀도가 커진다', note: '물이 얼면 입자가 규칙적으로 늘어서면서 사이가 벌어져 부피가 늘어난다. 그래서 밀도는 작아진다.', tag: '얼면 촘촘해진다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '질량은 그대로인데 부피가 약 9 % 줄어들어서 밀도가 약 1.1로 커진다', note: '물은 얼 때 부피가 줄지 않고 약 9 % 늘어난다. 그래서 밀도는 1.0보다 작은 약 0.92가 된다.', tag: '부피가 줄어든다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '부피는 그대로이고 질량만 약 9 % 늘어나서 밀도가 약 1.1로 커진다', note: '얼 때 늘어나는 것은 질량이 아니라 부피이다. 질량은 그대로이고 부피만 약 9 % 늘어난다.', tag: '질량과 부피를 바꿔 생각'),
      ScienceChoiceCandidate(id: 'D7', text: '얼면 입자 하나하나가 물일 때보다 가벼워져서 밀도가 작아진다', note: '입자 하나하나의 무게는 얼어도 그대로이다. 달라지는 것은 입자 사이의 간격, 곧 부피이다.', tag: '입자가 가벼워진다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '얼면 입자 하나하나가 더 무거워져서 같은 부피의 질량이 커진다', note: '입자 하나하나가 무거워지지는 않는다. 질량은 그대로이고 부피가 늘어 밀도가 작아진다.', tag: '입자가 무거워진다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '온도가 낮아질수록 모든 물질은 예외 없이 부피가 늘어 밀도가 작아진다', note: '대부분의 물질은 차가워지면 부피가 줄어 밀도가 커진다. 물이 얼 때만 예외적으로 부피가 늘어난다.', tag: '온도와 밀도의 관계를 거꾸로'),
    ],
  );

  // K-7 · 같은 부피의 두 물질 질량 차이 (생성형)
  static const List<List<Object>> _k7Values = [
    [10, '철', 7.9, '알루미늄', 2.7],
    [10, '구리', 9.0, '철', 7.9],
    [20, '철', 7.9, '물', 1.0],
    [10, '금', 19.3, '구리', 9.0],
    [5, '수은', 13.6, '철', 7.9],
    [20, '구리', 9.0, '알루미늄', 2.7],
    [10, '납', 11.3, '알루미늄', 2.7],
    [50, '물', 1.0, '얼음', 0.92],
  ]; // 부피, 큰 쪽 이름, 밀도, 작은 쪽 이름, 밀도
  static double _k7Mass(List<Object> p, int side) =>
      (p[0] as int) * (p[side == 0 ? 2 : 4] as double);
  static final ScienceParamTemplate k7 = ScienceParamTemplate(
    slotId: 'P-FL-01-K-7',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k7Values.length)),
    ],
    question: (v) {
      final p = _k7Values[v.n('k')];
      return '부피가 똑같이 ${p[0]} cm³인 ${p[1]}(밀도 ${fluidNd(p[2] as double)} g/cm³) 조각과 ${p[3]}(밀도 ${fluidNd(p[4] as double)} g/cm³) 조각이 있다. ${p[1]} 조각은 ${p[3]} 조각보다 몇 g 더 무거운가?';
    },
    correct: (v) {
      final p = _k7Values[v.n('k')];
      return '${fluidN(_k7Mass(p, 0) - _k7Mass(p, 1))} g';
    },
    explain: (v, right) {
      final p = _k7Values[v.n('k')];
      return '질량은 밀도×부피로 구한다. ${p[1]} 조각은 ${fluidN(_k7Mass(p, 0))} g, ${p[3]} 조각은 ${fluidN(_k7Mass(p, 1))} g이므로 $right 더 무겁다.';
    },
    explainAllWrong: true,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '밀도 차이를 질량 차이로 착각',
        build: (v) {
          final p = _k7Values[v.n('k')];
          return '${fluidN((p[2] as double) - (p[4] as double))} g';
        },
        note: (v) => '밀도의 차는 1 cm³당 질량의 차일 뿐이다. 부피를 곱해 질량의 차로 바꿔야 한다.',
      ),
      ScienceWrongRule(
        tag: '두 질량을 더함',
        build: (v) {
          final p = _k7Values[v.n('k')];
          return '${fluidN(_k7Mass(p, 0) + _k7Mass(p, 1))} g';
        },
        note: (v) => '두 질량을 더하면 합이 된다. 얼마나 더 무거운지는 큰 질량에서 작은 질량을 뺀 차이이다.',
      ),
      ScienceWrongRule(
        tag: '큰 쪽 질량만 씀',
        build: (v) {
          final p = _k7Values[v.n('k')];
          return '${fluidN(_k7Mass(p, 0))} g';
        },
        note: (v) => '큰 쪽 조각의 질량만 쓴 값이다. 더 무거운 정도는 두 질량의 차이로 구한다.',
      ),
      ScienceWrongRule(
        tag: '밀도의 몇 배를 질량으로 착각',
        build: (v) {
          final p = _k7Values[v.n('k')];
          return '${fluidN((p[2] as double) / (p[4] as double))} g';
        },
        note: (v) => '밀도를 나눈 값은 몇 배인지를 뜻할 뿐 g 단위의 질량 차이가 아니다.',
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 5쪽 · 밀도가 크면 왜 가라앉을까
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k8 = ScienceChoicePool(
    slotId: 'P-FL-01-K-8',
    question: '책상 위에 놓인 책은 중력을 받는데도 떨어지지 않고 가만히 있다. 그 까닭으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '아래로 당기는 중력과 책상이 위로 받치는 힘이 서로 같아서', note: '두 힘의 크기가 같고 방향이 반대라서 책이 가만히 있다.'),
      ScienceChoiceCandidate(id: 'A2', text: '책상이 책을 위로 받쳐 주어 아래로 향한 힘과 같은 크기가 되어서', note: '받치는 힘이 중력을 정확히 맞서고 있어서 책이 움직이지 않는다.'),
      ScienceChoiceCandidate(id: 'A3', text: '중력과 크기가 같은 위로 받치는 힘이 책에 함께 작용해서', note: '아래로 당기는 힘과 위로 받치는 힘이 같으면 가만히 있다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '책은 질량이 아주 작아서 지구가 책을 거의 끌어당기지 않아서', note: '질량이 작아도 지구는 모든 물체를 끌어당긴다. 책이 가만히 있는 것은 중력이 없어서가 아니다.', tag: '작으면 중력을 안 받는다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '책상이 책보다 밀도가 커서 책이 책상 속으로 들어가지 못해서', note: '밀도는 질량을 부피로 나눈 값일 뿐 책을 받치는 힘을 정하지 않는다. 가만히 있는 까닭은 받치는 힘이다.', tag: '밀도로 설명'),
      ScienceChoiceCandidate(id: 'D3', text: '책이 놓인 책상 위에서는 중력이 아래로 전혀 작용하지 않아서', note: '문제에서 책이 중력을 받는다고 했다. 책상 위에서도 중력은 아래로 똑같이 작용한다.', tag: '중력이 사라진다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D4', text: '책상이 책을 위로 받치는 힘이 중력보다 훨씬 더 크게 작용해서', note: '받치는 힘이 중력보다 훨씬 크면 책이 위로 튀어 오를 것이다. 가만히 있으니 두 힘의 크기가 같다.', tag: '받치는 힘이 더 크다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '책의 모양이 납작하고 넓어서 중력이 책을 아래로 끌지 못해서', note: '책의 모양은 중력이 작용하는 데 영향을 주지 않는다. 납작해도 중력은 똑같이 아래로 작용한다.', tag: '모양 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D6', text: '책은 움직이지 않고 가만히 있는 물체여서 아무 힘도 받지 않아서', note: '가만히 있어도 중력과 받치는 힘을 받는다. 두 힘이 서로 맞서 합이 0이 되어 가만히 있는 것이다.', tag: '정지하면 힘이 없다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D7', text: '책상이 책을 아래로 중력보다 더 세게 눌러 주기 때문에 멈춰 있어서', note: '책상은 책을 아래로 누르지 않고 위로 받친다. 아래로 더 세게 눌렀다면 책이 아래로 움직일 것이다.', tag: '받치는 힘의 방향을 거꾸로'),
      ScienceChoiceCandidate(id: 'D8', text: '공기가 책을 위에서 꾹 눌러 주어 책상에 딱 붙어 있어서', note: '공기가 누르는 힘은 중력과 맞서 책을 멈추게 하는 힘이 아니다. 책을 받치는 것은 책상이다.', tag: '공기 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D9', text: '받치는 힘은 중력보다 작지만 마찰 때문에 움직이지 못해서', note: '마찰은 옆으로 미끄러지는 것을 막는 힘이다. 위아래 방향에서는 받치는 힘과 중력이 같아서 멈춘다.', tag: '마찰로 설명'),
    ],
  );

  static const ScienceChoicePool k9 = ScienceChoicePool(
    slotId: 'P-FL-01-K-9',
    question: '물속 깊이 밀어 넣었다가 손을 뗀 나무토막이 위로 떠올랐다. 같은 부피의 물덩이와 비교하여 설명한 것으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '같은 부피의 물덩이보다 가벼운 나무토막이어서 중력이 더 작아서', note: '아래로 당기는 힘이 받치는 힘보다 작아서 위로 올라간다.'),
      ScienceChoiceCandidate(id: 'A2', text: '물이 받치는 힘은 그대로인데 나무토막의 중력이 그보다 더 작아서', note: '받치는 힘이 같은 자리에서 중력이 작으면 위로 밀려 올라간다.'),
      ScienceChoiceCandidate(id: 'A3', text: '나무토막의 밀도가 물보다 작아 위로 받치는 힘이 중력을 이겨서', note: '같은 부피의 물보다 가벼우면 받치는 힘이 더 커져 떠오른다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '나무토막은 중력을 받지 않는 물체라서 물이 쉽게 밀어 올려서', note: '나무토막도 중력을 받는다. 떠오르는 것은 중력이 없어서가 아니라 받치는 힘이 중력보다 커서이다.', tag: '나무는 중력을 안 받는다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '손을 떼는 순간 물이 나무토막을 위로 던지듯 세게 튕겨 올려서', note: '물이 나무토막을 던지듯 튕기는 것이 아니다. 물이 받치는 힘이 중력보다 커서 올라가는 것이다.', tag: '물이 던진다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '나무토막이 들어가면 그 자리에서 물이 받치는 힘이 모두 사라져 위로 올라가서', note: '물이 받치는 힘은 사라지지 않고 계속 작용한다. 그 힘이 나무토막의 중력보다 커서 올라간다.', tag: '받치는 힘이 사라진다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '나무토막이 같은 부피의 물덩이보다 더 무거워서 물이 받쳐 올려서', note: '같은 부피의 물보다 무거운 물체는 중력이 받치는 힘보다 커서 가라앉는다. 떠올랐으니 더 가볍다.', tag: '무거울수록 뜬다고 거꾸로 생각', conflictsWith: ['A1', 'A3']),
      ScienceChoiceCandidate(id: 'D5', text: '나무토막은 질량이 커서 물속에서 위를 향하는 힘이 더 커져서', note: '질량이 크면 중력도 커져서 오히려 가라앉기 쉽다. 위로 받치는 힘은 질량이 아니라 밀어낸 물로 정해진다.', tag: '질량이 크면 뜬다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '물속에서는 깊이가 깊어질수록 중력이 반대 방향으로 작용해서', note: '중력은 깊이와 상관없이 언제나 아래로 작용한다. 방향이 반대로 바뀌지 않는다.', tag: '물속 중력이 반대라고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '나무토막 속의 공기가 스스로 위로 밀어 올리는 힘을 만들어 내서', note: '나무토막 속 공기가 스스로 힘을 내는 것이 아니다. 같은 부피의 물보다 가벼운지, 곧 밀도 비교가 까닭이다.', tag: '공기가 스스로 힘을 낸다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '나무토막은 물보다 훨씬 단단해서 물이 뚫고 지나가지 못해서', note: '단단한 정도는 뜨고 가라앉음과 상관없다. 같은 부피의 물과 무게를 비교한 결과로 정해진다.', tag: '단단함 탓으로 돌림'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 6쪽 · 질량이 큰 것이 아니라 밀도가 큰 것
  // ---------------------------------------------------------------------------
  // K-10 · 같은 토막을 모아도 밀도는 그대로 (생성형)
  static const List<List<int>> _k10Pieces = [
    [18, 24],
    [36, 45],
    [15, 25],
    [27, 30],
    [21, 30],
  ]; // 한 개의 질량, 부피
  static const List<int> _k10Counts = [3, 4, 5, 6, 8];
  static final ScienceParamTemplate k10 = ScienceParamTemplate(
    slotId: 'P-FL-01-K-10',
    variables: [
      ScienceParamVariable.oneOf('k', fluidIndexes(_k10Pieces.length)),
      ScienceParamVariable.oneOf('n', _k10Counts),
    ],
    question: (v) {
      final p = _k10Pieces[v.n('k')];
      return '질량 ${p[0]} g, 부피 ${p[1]} cm³인 똑같은 나무토막 ${v.n('n')}개를 모두 묶어 한 덩어리로 만들었다. 이 덩어리 전체의 밀도는?';
    },
    correct: (v) {
      final p = _k10Pieces[v.n('k')];
      return '${fluidN(p[0] / p[1])} g/cm³';
    },
    explain: (v, right) {
      final p = _k10Pieces[v.n('k')];
      final n = v.n('n');
      return '같은 토막을 모으면 질량과 부피가 함께 $n배가 된다. ${p[0] * n}÷${p[1] * n}=${fluidN(p[0] / p[1])}이므로 $right 그대로다.';
    },
    explainAllWrong: true,
    mixNumberFormat: true,
    wrongRules: [
      ScienceWrongRule(
        tag: '개수만큼 커진다고 착각',
        build: (v) {
          final p = _k10Pieces[v.n('k')];
          return '${fluidN(p[0] / p[1] * v.n('n'))} g/cm³';
        },
        note: (v) => '질량과 부피가 함께 ${v.n('n')}배가 되므로 밀도는 그대로이다. 커지지 않는다.',
      ),
      ScienceWrongRule(
        tag: '부피만 늘었다고 착각',
        build: (v) {
          final p = _k10Pieces[v.n('k')];
          return '${fluidN(p[0] / (p[1] * v.n('n')))} g/cm³';
        },
        note: (v) => '부피만 늘어난 것이 아니라 질량도 같은 비율로 늘어난다. 그래서 밀도는 줄지 않는다.',
      ),
      ScienceWrongRule(
        tag: '전체 질량을 밀도로 씀',
        build: (v) {
          final p = _k10Pieces[v.n('k')];
          return '${p[0] * v.n('n')} g/cm³';
        },
        note: (v) => '전체 질량의 숫자는 g 단위의 질량이다. 밀도는 질량을 부피로 나눈 값이다.',
      ),
      ScienceWrongRule(
        tag: '전체 부피를 밀도로 씀',
        build: (v) {
          final p = _k10Pieces[v.n('k')];
          return '${p[1] * v.n('n')} g/cm³';
        },
        note: (v) => '전체 부피의 숫자는 cm³ 단위의 부피이다. 밀도는 질량을 부피로 나눈 값이다.',
      ),
    ],
  );

  static const ScienceChoicePool k11 = ScienceChoicePool(
    slotId: 'P-FL-01-K-11',
    question: '쇠못을 아주 많이 모아 크고 무거운 덩어리로 묶어도 물에 가라앉는다. 그 까닭으로 가장 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '양이 늘어도 밀도는 그대로이고 여전히 물보다 훨씬 더 크기 때문이다', note: '같은 물질을 모아도 밀도는 변하지 않아서 결과가 달라지지 않는다.'),
      ScienceChoiceCandidate(id: 'A2', text: '쇠는 같은 부피의 물보다 무거워서 많이 모아도 그대로이기 때문이다', note: '같은 부피끼리 비교한 결과는 모으는 양과 상관없다.'),
      ScienceChoiceCandidate(id: 'A3', text: '덩어리가 커진 만큼 물덩이도 무거워져 결과가 처음과 같기 때문이다', note: '쇠와 물덩이가 함께 늘어나므로 비교한 결과는 처음과 같다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '양이 많아질수록 쇠못의 밀도가 점점 커져서 더 잘 가라앉기 때문이다', note: '같은 물질은 양이 늘어도 밀도가 변하지 않는다. 쇠못 덩어리의 밀도는 쇠못 하나와 같다.', tag: '양이 늘면 밀도가 커진다고 착각', conflictsWith: ['A1']),
      ScienceChoiceCandidate(id: 'D2', text: '덩어리가 커질수록 물이 위로 받치는 힘이 줄어 아래로 눌리기 때문이다', note: '덩어리가 커지면 밀어내는 물도 많아져 받치는 힘이 커진다. 받치는 힘이 줄어들지는 않는다.', tag: '크기가 커지면 받치는 힘이 준다고 착각'),
      ScienceChoiceCandidate(id: 'D3', text: '쇠못끼리 서로 당기는 힘이 커져 물속으로 끌려 내려가기 때문이다', note: '못끼리 당기는 힘은 뜨고 가라앉는 일과 관계가 없다. 까닭은 쇠의 밀도가 물보다 큰 것이다.', tag: '못끼리 끌어당긴다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '무거운 물체는 크기와 상관없이 언제나 가라앉는다는 규칙 때문이다', note: '통나무처럼 무거워도 뜨는 물체가 있다. 뜨고 가라앉음은 질량이 아니라 밀도로 정해진다.', tag: '무거우면 가라앉는다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '쇠의 밀도는 물보다 작지만 덩어리의 질량이 커서 가라앉기 때문이다', note: '쇠의 밀도(약 7.9 g/cm³)는 물(약 1.0)보다 크다. 가라앉는 까닭은 질량이 아니라 이 밀도 차이이다.', tag: '질량이 크면 가라앉는다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '많이 모을수록 쇠못 하나하나가 물을 더 잘 빨아들이기 때문이다', note: '쇠는 물을 빨아들이지 않는다. 가라앉는 까닭은 쇠의 밀도가 물보다 크기 때문이다.', tag: '물을 흡수한다고 착각'),
      ScienceChoiceCandidate(id: 'D7', text: '덩어리가 클수록 지구가 더 세게 당겨 밀도가 늘어나기 때문이다', note: '덩어리가 커지면 중력은 커지지만 밀도는 변하지 않는다. 질량과 부피가 같은 비율로 늘기 때문이다.', tag: '중력이 밀도를 바꾼다고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '쇠못이 많아지면 주변 물의 밀도가 작아져서 가라앉기 때문이다', note: '쇠못을 더 넣어도 물의 밀도는 변하지 않는다. 밀도는 물질의 종류가 정하는 값이다.', tag: '물의 밀도가 변한다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '쇠못을 한데 묶으면 못 사이에 있던 공기가 모두 빠져나가기 때문이다', note: '못 사이의 공기가 빠져서 가라앉는 것이 아니다. 쇠 자체의 밀도가 물보다 커서 가라앉는다.', tag: '공기가 빠져서라고 착각'),
    ],
  );

  // ---------------------------------------------------------------------------
  // 7쪽 · 조심할 점
  // ---------------------------------------------------------------------------
  static const ScienceChoicePool k12 = ScienceChoicePool(
    slotId: 'P-FL-01-K-12',
    question: '철(밀도 7.9 g/cm³)은 물(약 1.0 g/cm³)에서는 가라앉지만 수은(13.6 g/cm³)에서는 뜬다. 같은 철이 다르게 행동하는 까닭으로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '뜨고 가라앉음은 물체와 액체의 밀도를 비교하여 정해지기 때문이다', note: '액체가 달라지면 비교하는 대상의 밀도가 달라져 결과도 달라진다.'),
      ScienceChoiceCandidate(id: 'A2', text: '철의 밀도는 물보다 크고 수은보다는 작아서 결과가 달라지기 때문이다', note: '7.9는 1.0보다 크지만 13.6보다 작아서 수은에서는 뜬다.'),
      ScienceChoiceCandidate(id: 'A3', text: '액체가 달라지면 같은 부피끼리 비교한 결과도 달라지기 때문이다', note: '같은 부피의 수은은 철보다 무거워 철을 위로 받쳐 올린다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '수은에 넣으면 철의 밀도가 물에 넣었을 때보다 저절로 작아지기 때문이다', note: '철의 밀도는 어떤 액체에 넣어도 7.9 g/cm³로 변하지 않는다. 달라지는 것은 비교하는 액체의 밀도이다.', tag: '액체가 물체의 밀도를 바꾼다고 착각'),
      ScienceChoiceCandidate(id: 'D2', text: '수은은 물보다 훨씬 차가운 액체여서 철이 더 가벼워지기 때문이다', note: '수은이 차갑다고 철이 가벼워지지 않는다. 온도가 아니라 철과 액체의 밀도를 비교한 결과로 정해진다.', tag: '온도 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D3', text: '철은 원래 어느 액체에서나 가라앉아야 하지만 수은만 특별한 힘으로 띄우기 때문이다', note: '특별한 힘은 없다. 수은의 밀도(13.6)가 철(7.9)보다 크기 때문에 철이 위로 받쳐져 뜬다.', tag: '철은 늘 가라앉는다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D4', text: '수은과 철은 같은 금속이라 서로 끌어당겨 위로 올라오기 때문이다', note: '금속끼리 끌어당겨 올라오는 것이 아니다. 수은이 철보다 밀도가 커서 철이 뜨는 것이다.', tag: '같은 금속끼리 끌린다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '수은 속에서는 철의 질량이 줄어들어 훨씬 가벼워지기 때문이다', note: '철의 질량은 어떤 액체 속에서도 그대로이다. 질량이 아니라 밀도 비교로 결과가 정해진다.', tag: '액체가 질량을 바꾼다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '액체의 양이 많을수록 그 속에 든 철이 더 쉽게 위로 올라가기 때문이다', note: '액체의 양이 많고 적음은 뜨고 가라앉음과 관계가 없다. 액체와 물체의 밀도 비교가 결과를 정한다.', tag: '액체의 양 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D7', text: '물체의 밀도가 아니라 액체의 색이 진할수록 물체가 뜨기 때문이다', note: '색은 뜨고 가라앉음과 관계가 없다. 물체와 액체의 밀도를 비교해야 한다.', tag: '색 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D8', text: '수은은 물보다 부피가 작아서 철이 눌려 위로 밀려나기 때문이다', note: '액체의 전체 부피가 아니라 밀도를 비교해야 한다. 같은 부피일 때 수은이 철보다 무겁다.', tag: '액체의 부피 탓으로 돌림'),
      ScienceChoiceCandidate(id: 'D9', text: '철은 단단해서 무거운 액체 위에서는 항상 미끄러져 뜨기 때문이다', note: '단단한 정도는 뜨고 가라앉음과 상관없다. 같은 부피일 때 수은이 철보다 무거워서 철이 뜬다.', tag: '단단함과 미끄러짐으로 설명'),
    ],
  );

  static const ScienceChoicePool k13 = ScienceChoicePool(
    slotId: 'P-FL-01-K-13',
    question: '쇠막대를 가열하자 부피가 조금 커졌다. 이때 쇠막대의 질량과 밀도 변화로 알맞은 것은?',
    corrects: [
      ScienceChoiceCandidate(id: 'A1', text: '질량은 그대로이고 부피가 늘어난 만큼 밀도 값은 조금 작아진다', note: '같은 질량을 더 큰 부피로 나누므로 밀도 값이 조금 줄어든다.'),
      ScienceChoiceCandidate(id: 'A2', text: '입자 수가 같아서 질량은 변하지 않고 밀도만 조금 줄어든다', note: '입자 수가 그대로니 질량은 같고 부피만 커져 밀도가 준다.'),
      ScienceChoiceCandidate(id: 'A3', text: '질량은 같고 부피만 커졌으므로 질량÷부피인 밀도가 조금 작아진다', note: '분모인 부피가 커졌으니 몫인 밀도는 작아진다.'),
    ],
    explainAllWrong: true,
    wrongs: [
      ScienceChoiceCandidate(id: 'D1', text: '질량도 부피와 같은 비율로 늘어나서 밀도는 전혀 변하지 않는다', note: '가열해도 질량은 늘지 않고 부피만 커진다. 그래서 질량÷부피인 밀도가 달라진다.', tag: '질량이 함께 는다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D2', text: '질량은 그대로이고 부피가 커졌으므로 밀도도 함께 조금 커진다', note: '질량은 그대로인데 부피가 커지면 1 cm³ 안의 질량이 줄어 밀도는 작아진다. 커지지 않는다.', tag: '부피가 커지면 밀도도 커진다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D3', text: '열을 받은 만큼 입자가 새로 생겨서 질량과 밀도가 모두 눈에 띄게 커진다', note: '열을 받아도 입자는 새로 생기지 않는다. 질량은 그대로이고 부피만 커진다.', tag: '열이 입자를 만든다고 착각'),
      ScienceChoiceCandidate(id: 'D4', text: '부피가 커진 만큼 질량이 거꾸로 줄어들어서 밀도가 조금 작아진다', note: '질량은 줄어들지 않는다. 밀도가 작아지는 까닭은 질량이 줄어서가 아니라 부피가 커서이다.', tag: '질량이 줄어든다고 착각'),
      ScienceChoiceCandidate(id: 'D5', text: '가열하면 입자가 서로 더 촘촘히 모여서 밀도가 아주 크게 커진다', note: '가열하면 입자가 더 활발히 움직여 사이가 조금 벌어지고 부피가 커진다. 촘촘해지는 것이 아니다.', tag: '가열하면 촘촘해진다고 착각'),
      ScienceChoiceCandidate(id: 'D6', text: '밀도는 물질의 고유한 값이어서 어떤 경우에도 절대 변하지 않는다', note: '밀도는 물질의 특성이지만, 온도가 달라져 부피가 변하면 그 값도 조금씩 달라진다.', tag: '밀도는 절대 변하지 않는다고 착각', conflictsWith: ['A1', 'A2', 'A3']),
      ScienceChoiceCandidate(id: 'D7', text: '쇠막대의 부피는 그대로이고 질량만 줄어들어서 밀도가 작아진다', note: '문제에서 부피가 조금 커졌다고 했다. 부피가 그대로라는 설명은 주어진 조건과 맞지 않는다.', tag: '부피가 그대로라고 착각'),
      ScienceChoiceCandidate(id: 'D8', text: '열에너지가 그대로 질량으로 쌓여서 질량이 늘고 밀도가 커진다', note: '열을 받아도 질량이 눈에 띄게 늘지 않는다. 쇠막대의 질량은 가열 전과 같다.', tag: '열이 질량을 늘린다고 착각'),
      ScienceChoiceCandidate(id: 'D9', text: '가열하면 입자 하나하나가 가벼워져서 밀도가 함께 작아진다', note: '가열해도 입자 하나의 무게는 그대로이다. 입자 사이만 조금 벌어져 부피가 커진다.', tag: '입자가 가벼워진다고 착각'),
    ],
  );
}
