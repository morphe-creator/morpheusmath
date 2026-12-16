// 단원 원고: 생명과학Ⅰ · 신경계와 항상성 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(중추 · 말초 신경계, 음성 피드백) → ② Step(자율 신경 작용 표 · 혈당 그래프) → ③ 실전 → ④ 확장(체온 조절)
import 'kit.dart';

const _symp = ['동공 확대', '심장 박동 촉진', '소화 운동 억제', '기관지 확장'];
const _para = ['동공 축소', '심장 박동 억제', '소화 운동 촉진', '방광 수축'];

/// 자율 신경 A~D : mask 비트 = 교감 신경
TableSpec _auto(int mask, {bool sol = false, int ask = 0}) => TableSpec([
      ['신경', '작용', if (sol) '구분'],
      for (var i = 0; i < 4; i++)
        ['ABCD'[i], (mask >> i) & 1 == 1 ? _symp[i] : _para[i], if (sol) ((mask >> i) & 1 == 1 ? '교감' : '부교감')],
    ], colFlex: sol ? const [2, 6, 3] : const [2, 6], hiRows: sol ? {for (var i = 0; i < 4; i++) if (((mask >> i) & 1 == 1) == (ask == 0)) i + 1: kGreen} : const {}, caption: '자율 신경 A ~ D 가 각 기관에 작용한 결과');

/// 식후 혈당 그래프 : 최고 peak (mg/dL) 시각 tp, 회복까지 back (분)
GraphSpec _sugar(int peak, int tp, int back, {bool sol = false, int? peak2}) => GraphSpec(
      tMax: 240,
      vMax: 240,
      tStep: 30,
      vStep: 20,
      grid: sol,
      tTicks: [tp.toDouble(), (tp + back).toDouble()],
      vTicks: [100, peak.toDouble(), if (peak2 != null) peak2.toDouble()],
      vTitle: '혈당 (mg/dL)',
      tTitle: '식후 시간 (분)',
      shapes: [
        GLine([(0, 100), (tp * .5, 100 + (peak - 100) * .7), (tp.toDouble(), peak.toDouble()), (tp + back * .5, 100 + (peak - 100) * .45), (tp + back.toDouble(), 100), (240, 100)], kGreen, w: 3.6),
        if (peak2 != null) GLine([(0, 120), (tp * .5, 120 + (peak2 - 120) * .7), (tp + 30.0, peak2.toDouble()), (240, 140)], kRed, w: 3.6),
        if (sol) GLine([(tp.toDouble(), 0), (tp.toDouble(), peak.toDouble())], kOrange, w: 1.8, dashed: true),
        if (sol) GLine([(tp + back.toDouble(), 0), (tp + back.toDouble(), 100)], kBlue, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(tp + back / 2, peak * .85, '인슐린 작용 구간', color: kBlue, boxed: true, size: 13)] : const [],
      caption: peak2 == null ? '정상인의 식사 후 혈당 변화' : '(가) 초록 · (나) 빨강',
    );

final homeostasisUnit = UnitSpec(
  area: SciArea.life,
  badge: '생명1-03',
  title: '신경계와 항상성',
  conceptTitle: '개념 · 몸의 자동 조절 장치',
  conceptHint: '중추 · 말초 신경계의 구조, 교감 · 부교감의 길항 작용, 호르몬의 음성 피드백으로 항상성을 유지해요.',
  deepLabel: '생명과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.thermostat_rounded, '보일러 온도 조절기\n목표 온도 유지'), (Icons.directions_run_rounded, '달리기 후\n심장이 빨라짐'), (Icons.bakery_dining_rounded, '빵 먹은 뒤\n혈당이 다시 내려옴')], caption: '항상성 = 몸 안 환경을 일정하게')],
      explain: '보일러 조절기는 방이 추우면 켜지고, 목표 온도에 닿으면 **스스로 꺼져요**. 결과가 원인을 억제하는 이 방식을 **음성 피드백**이라고 해요. 우리 몸도 똑같아서 빵을 먹어 혈당이 오르면 인슐린이 혈당을 내리고, 정상이 되면 인슐린 분비가 줄어요. 지휘자는 **간뇌의 시상 하부**이고, 신호는 **자율 신경**과 **호르몬** 두 길로 전해져요.',
      explainShort: '결과가 원인을 억제 = **음성 피드백**. 지휘자는 **시상 하부**, 전달은 자율 신경 · 호르몬.',
      say: '보일러가 목표 온도에서 꺼지는 것처럼, 혈당이 정상으로 돌아오면 인슐린 분비는 어떻게 될까요?',
      sayShort: '혈당이 정상이 되면 인슐린 분비는?',
      reply: '줄어들어요. 음성 피드백이에요',
      then: '맞아요! 먼저 신호를 전하는 신경계의 구조부터 볼게요.',
    ),
    learnScreen(
      more: true,
      [FlowSpec(const [FlowNode('중추 신경계', sub: '뇌 · 척수', icon: Icons.psychology_rounded), FlowNode('말초 신경계', sub: '체성 · 자율 신경', icon: Icons.device_hub_rounded), FlowNode('자율 신경', sub: '교감 ↔ 부교감 (길항)', icon: Icons.compare_arrows_rounded)], edges: ['연결', '내장 조절'], hi: {2}, title: '신경계의 구조')],
      intro: '신경계는 **중추**(뇌 · 척수)와 **말초**로 나뉘어요.',
      points: ['간뇌(시상 하부) : 체온 · 혈당 · 삼투압 조절 중추', '연수 : 심장 박동 · 호흡 조절, 중간뇌 : 동공 반사', '교감 신경 : 긴장 상태 (동공 확대, 심장 박동 촉진)', '부교감 신경 : 안정 상태 → 한 기관에 **반대로** 작용 (길항)'],
      tone: kGreen,
    ),
    learnScreen(
      [_sugar(160, 30, 90, sol: true)],
      intro: '혈당은 이자의 두 호르몬이 **길항**적으로 조절해요.',
      points: ['인슐린(β세포) : 포도당 → 글리코젠 저장, 혈당 **↓**', '글루카곤(α세포) : 글리코젠 → 포도당, 혈당 **↑**', '식후 혈당 ↑ → 인슐린 분비 ↑ → 혈당 정상', '정상이 되면 인슐린 분비 ↓ (**음성 피드백**)'],
      tone: kGreen,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.nightlight_round, '오래 굶은 상태'), (Icons.water_drop_rounded, '혈당 ↓')], caption: '어떤 호르몬이 나올까?')],
      ask: '오래 굶어 혈당이 떨어지면 이자에서 어떤 호르몬이 더 많이 나올까요?',
      reply: '글루카곤이요. 저장된 글리코젠을 포도당으로 바꿔요',
      confirm: '정답! 글루카곤은 간의 **글리코젠을 분해**해 혈당을 올려요. 인슐린과 반대 방향이라 둘은 **길항 관계**예요.',
      summary: '교감 ↔ 부교감 · 인슐린 ↔ 글루카곤 · 음성 피드백',
    ),
  ],
  steps: [
    StepSpec(title: '교감 신경과 부교감 신경', kind: '자율 신경 작용 표', icon: Icons.compare_arrows_rounded, hint: '긴장(싸우거나 도망치기)에 맞는 작용이면 교감, 휴식 · 소화에 맞으면 부교감이에요.', dialogue: [
      dataExplain(
        [_auto(5, sol: true)],
        explain: '자율 신경은 **자동차의 가속 페달과 브레이크**예요. 사나운 개를 만났을 때처럼 긴장하면 교감 신경이 가속 페달을 밟아 동공을 키우고 심장을 빨리 뛰게 하며, 당장 필요 없는 소화는 **멈춰요**. 식사 후 쉴 때는 부교감 신경이 브레이크를 밟아 심장을 늦추고 소화를 **촉진**해요. 표에서 A(동공 확대)와 C(소화 운동 억제)는 긴장 상태에 맞으니 **교감 신경**, B · D 는 휴식 상태에 맞으니 부교감 신경이에요. 한 기관에 두 신경이 반대로 작용하는 것을 **길항 작용**이라고 해요.',
        explainShort: '긴장 = 가속(교감), 휴식 = 브레이크(부교감). A · C 는 **교감**, B · D 는 **부교감**.',
        key: ['교감 : 긴장 · 소화 억제', '부교감 : 안정 · 소화 촉진'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_auto(5, sol: true)],
        ask: '시험 직전 긴장해서 가슴이 두근거릴 때, 소화 기관의 운동은 어떻게 될까요?',
        askShort: '긴장해서 두근거릴 때 소화 운동은?',
        opts: [
          q('촉진된다', '소화 촉진은 **부교감** 신경의 작용이에요. 긴장 상태에서는 교감 신경이 우세해요.', s: '부교감의 작용이에요'),
          q('억제된다', '정답! 두근거림은 **교감 신경**이 우세하다는 신호예요. 교감 신경은 에너지를 근육과 심장에 몰아 주려고 소화 운동을 **억제**해요. 그래서 긴장하면 입이 마르고 속이 더부룩해요.', ok: true),
          q('변화 없다', '소화 기관도 자율 신경의 지배를 받아요. 교감 · 부교감 중 우세한 쪽에 따라 **변해요**.', s: '자율 신경의 지배를 받아요'),
          q('체성 신경이 조절한다', '체성 신경은 골격근을 **의지대로** 움직이는 신경이에요. 소화 기관은 자율 신경이 조절해요.', s: '체성 = 골격근 담당'),
        ],
      ),
    ], rule: rule([R('mk', 1, 14), R('a', 0, 1)], {'mk': 5, 'a': 0}, (p) {
      final mk = p['mk']!, a = p['a']!;
      final ans = a == 0 ? mk : (~mk) & 15;
      final (choices, idx) = setChoices(ans);
      final who = a == 0 ? '교감 신경' : '부교감 신경';
      return pi(
        stem: '표는 자율 신경 A ~ D 가 기관에 작용한 결과이다. A ~ D 중 **$who** 만을 있는 대로 고른 것은?',
        q: [_auto(mk)],
        sol: [_auto(mk, sol: true, ask: a)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: '각 작용이 **긴장 상태**(교감)에 맞는지, **휴식 상태**(부교감)에 맞는지 따져요.',
        steps: [
          [for (var i = 0; i < 2; i++) '${'ABCD'[i]} ${(mk >> i) & 1 == 1 ? '교감' : '부교감'}'].join(' · '),
          [for (var i = 2; i < 4; i++) '${'ABCD'[i]} ${(mk >> i) & 1 == 1 ? '교감' : '부교감'}'].join(' · '),
          '정답 = **${choices[idx]}**  → 정답',
        ],
        trap: '소화 운동은 **부교감**이 촉진, 교감이 억제해요. 심장과 반대라 헷갈리기 쉬워요.',
      );
    })),
    StepSpec(title: '혈당 조절 그래프', kind: '혈당 그래프', icon: Icons.show_chart_rounded, hint: '최고점과 정상(100 mg/dL)으로 돌아온 시각을 눈금에서 읽어요.', dialogue: [
      dataExplain(
        [_sugar(160, 30, 90, sol: true)],
        explain: '혈당 그래프는 **밀물과 썰물**처럼 읽으면 돼요. 식사로 포도당이 흡수되면 혈당이 밀물처럼 올라 30분에 **160 mg/dL** 로 최고가 돼요. 이 높은 혈당을 이자의 β세포가 감지해 **인슐린**을 내보내면, 간과 근육이 포도당을 글리코젠으로 저장해 썰물처럼 혈당이 내려가요. 그래서 최고점에서 정상 100 mg/dL 로 돌아오기까지 120 − 30 = **90분**이 걸렸어요. 혈당이 정상이 되면 인슐린 분비도 줄어 그래프가 다시 평평해져요.',
        explainShort: '30분에 최고 160 → 인슐린 작용 → 120분에 100 회복. 회복까지 **90분**.',
        key: ['혈당 ↑ → 인슐린 ↑ → 혈당 ↓', '회복 시간 = 정상 복귀 시각 − 최고 시각'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_sugar(160, 30, 90, sol: true)],
        ask: '이 그래프에서 혈당이 **가장 많이 증가했을 때** 증가량은 몇 mg/dL 일까요?',
        askShort: '식후 혈당의 최대 증가량은?',
        opts: [
          q('30 mg/dL', '30 은 최고점이 나타난 **시각(분)** 이에요. 세로축 눈금에서 읽어야 해요.', s: '시각(분)이에요'),
          q('60 mg/dL', '정답! 공복 혈당 100 에서 최고 160 까지 올랐으니 160 − 100 = **60 mg/dL** 증가했어요. 이 증가가 인슐린 분비를 일으키는 자극이에요.', ok: true),
          q('100 mg/dL', '100 은 정상 공복 혈당 자체예요. 증가량은 최고값과의 **차이**예요.', s: '공복 혈당 값이에요'),
          q('160 mg/dL', '160 은 최고 혈당 값이에요. 처음에도 100 이 있었으니 그만큼 빼야 해요.', s: '최고값 자체예요'),
        ],
      ),
    ], rule: rule([R('pk', 140, 200, 20), R('tp', 30, 60, 30), R('bk', 60, 150, 30), R('a', 0, 1)], {'pk': 160, 'tp': 30, 'bk': 90, 'a': 0}, valid: (p) => p['tp']! + p['bk']! <= 210, (p) {
      final pk = p['pk']!, tp = p['tp']!, bk = p['bk']!, a = p['a']!;
      final ans = a == 0 ? bk : pk - 100;
      return pi(
        stem: a == 0 ? '그래프는 정상인이 식사한 후 혈당 변화이다. 혈당이 **최고점에서 정상(100 mg/dL)으로 돌아오는 데 걸린 시간**은?' : '그래프는 정상인이 식사한 후 혈당 변화이다. 식사 전보다 혈당이 **최대로 증가한 양**은?',
        q: [_sugar(pk, tp, bk)],
        sol: [_sugar(pk, tp, bk, sol: true)],
        correct: ans,
        wrong: a == 0 ? [tp + bk, tp, bk + 30] : [pk, pk - 80, 100],
        fill: a == 0 ? 30 : 20,
        min: a == 0 ? 30 : 20,
        unit: a == 0 ? '분' : 'mg/dL',
        bubble: a == 0 ? '최고점 시각과 100 으로 돌아온 시각, **두 눈금의 차이**를 구해요.' : '처음 혈당 100 mg/dL 과 최고점 눈금의 **차이**를 구해요.',
        steps: [
          '최고 : $tp 분에 $pk mg/dL',
          a == 0 ? '정상 복귀 : ${tp + bk} 분' : '공복 혈당 : 100 mg/dL',
          a == 0 ? '${tp + bk} − $tp = **$bk 분**  → 정답' : '$pk − 100 = **${pk - 100} mg/dL**  → 정답',
        ],
        trap: a == 0 ? '${tp + bk} 분은 식사 **직후부터** 센 시간이에요. 최고점부터 세어야 해요.' : '$pk 은 혈당 **값**이에요. 증가량은 처음 값과의 차이예요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '체온 조절과 음성 피드백',
  deepHint: '추우면 열 발생을 늘리고 열 발산을 줄여 체온을 지켜요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('추위 감지', sub: '시상 하부', icon: Icons.ac_unit_rounded), FlowNode('열 발산 ↓', sub: '피부 혈관 수축 (교감)', icon: Icons.compress_rounded), FlowNode('열 발생 ↑', sub: '티록신 · 근육 떨림', icon: Icons.local_fire_department_rounded)], edges: ['신호', '호르몬'], title: '추울 때 체온 조절')],
      say: '추우면 시상 하부가 교감 신경으로 **피부 혈관을 수축**시켜 열이 덜 빠져나가게 하고, 갑상샘 자극 호르몬 → **티록신** 분비를 늘려 세포 호흡을 촉진해요. 체온이 정상이 되면 티록신이 시상 하부 · 뇌하수체를 억제해요. 이게 바로 음성 피드백이에요.',
      formula: [ln('티록신의 음성 피드백', size: 19, color: kGrey, bold: true), ln('TRH → TSH → 티록신 → (억제) 시상 하부 · 뇌하수체', size: 22, bold: true, center: true, color: dGreen)],
      check: [ln('확인  티록신이 많으면 TSH 분비가 줄어요', size: 19)],
      tone: kGreen,
      subject: '생명과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '혈당 그래프 · 인슐린과 글루카곤',
    stem: '그래프는 정상인이 식사한 후 혈당 변화이고, 표는 이자에서 분비되는 호르몬 X, Y 의 특징이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      _sugar(160, 30, 90),
      const TableSpec([['호르몬', '작용'], ['X', '혈당을 낮춤'], ['Y', '혈당을 높임']], colFlex: [1, 2]),
    ],
    sol: [
      _sugar(160, 30, 90, sol: true),
      const TableSpec([['호르몬', '작용', '이름'], ['X', '혈당을 낮춤', '인슐린'], ['Y', '혈당을 높임', '글루카곤']], colFlex: [1, 2, 2], hiRows: {1: kBlue, 2: kOrange}),
    ],
    boxes: [
      bx('X 는 β세포에서 분비된다.', true, 'X 는 혈당을 낮추는 **인슐린**으로 이자의 β세포에서 분비돼요.'),
      bx('30분 ~ 120분 사이에 X 의 작용으로 간에서 글리코젠 합성이 촉진된다.', true, '혈당이 내려가는 구간이라 인슐린이 포도당을 **글리코젠으로 저장**시켜요.'),
      bx('Y 의 분비는 30분일 때가 0분일 때보다 많다.', false, '30분은 혈당이 가장 높을 때라 혈당을 올리는 글루카곤은 **덜** 나와요.'),
    ],
    bubble: '혈당이 높을 때는 인슐린 ↑ · 글루카곤 ↓, 낮을 때는 그 반대예요.',
    trap: '두 호르몬은 **길항** 관계예요. 혈당이 높을 때 둘 다 많이 나오지 않아요.',
  ),
  multi(
    title: '그래프 + 표 · 당뇨병 환자 비교',
    stem: '그래프는 (가)와 (나)가 같은 음식을 먹은 후 혈당 변화이고, 표는 두 사람의 인슐린 분비 특징이다. **두 사람의 최고 혈당 차이**는?',
    q: [
      _sugar(140, 30, 90, peak2: 220),
      const TableSpec([['사람', '인슐린 분비'], ['(가)', '정상'], ['(나)', '거의 없음']], colFlex: [1, 2]),
    ],
    sol: [
      _sugar(140, 30, 90, sol: true, peak2: 220),
      const TableSpec([['사람', '인슐린 분비', '최고 혈당'], ['(가)', '정상', '140'], ['(나)', '거의 없음', '220']], colFlex: [1, 2, 2], hiRows: {2: kRed}),
    ],
    choices: const ['40 mg/dL', '60 mg/dL', '80 mg/dL', '100 mg/dL', '120 mg/dL'],
    answer: 2,
    bubble: '두 곡선의 **최고점 눈금**을 각각 읽고 차이를 구해요.',
    steps: ['(가) 최고 140 mg/dL', '(나) 최고 220 mg/dL', '220 − 140 = **80 mg/dL**  → 정답'],
    trap: '120 mg/dL 는 (나)의 증가량(220 − 100)이에요. 문제는 두 사람의 최고값 **차이**를 물어요.',
  ),
];
