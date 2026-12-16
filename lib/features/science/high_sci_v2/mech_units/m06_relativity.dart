// 단원 원고: 역학과 에너지 · 특수 상대성 이론과 등가 원리 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(시간 팽창 · 길이 수축 표 · 질량 결손 막대) → ③ 실전 → ④ 확장(등가 원리 · 중력 렌즈)
import '../units/kit.dart';

const _speed = ['0.6c', '0.8c'];
const _unitE = r'$\times 10^{13}$ J';

/// 시간 팽창 / 길이 수축 표. sp: 0 = 0.6c (γ = 5/4), 1 = 0.8c (γ = 5/3). length: false = 시간, true = 길이
TableSpec _rel(int sp, bool length, int k, {bool sol = false}) {
  final proper = length ? 5 * k : (sp == 0 ? 4 * k : 3 * k);
  final seen = length ? (sp == 0 ? 4 * k : 3 * k) : 5 * k;
  final u = length ? 'm' : '년';
  return TableSpec([
    const ['구분', '값'],
    ['우주선의 속력 (지구 기준)', _speed[sp]],
    [length ? '우주선 안에서 잰 우주선 길이' : '우주선 안 시계로 잰 시간', '$proper $u'],
    [length ? '지구에서 잰 우주선 길이' : '지구에서 잰 시간', sol ? '$seen $u' : '?'],
  ], colFlex: const [5, 2], hiRows: sol ? const {3: kBlue} : const {}, caption: sol ? (sp == 0 ? r'$\gamma = \frac{5}{4}$' : r'$\gamma = \frac{5}{3}$') : '우주선은 지구에 대해 등속 직선 운동');
}

BarSpec _mass(int big, int dm, {bool sol = false}) => BarSpec([
      BarItem('반응 전 질량', big.toDouble(), color: kBlue),
      BarItem('반응 후 질량', (big - dm).toDouble(), color: kOrange),
    ], yMax: big + 500.0, yStep: 500, yTitle: '질량 (g)', hi: sol ? const {0, 1} : const {}, caption: sol ? '질량 결손 $dm g' : '핵반응 전과 후');

TableSpec _light({int? e}) => TableSpec([
      const ['물리량', '값'],
      ['빛의 속력', r'$c = 3 \times 10^{8}$ m/s'],
      ['단위', r'1 g = $10^{-3}$ kg'],
      ['방출 에너지', e == null ? '?' : '$e $_unitE'],
    ], colFlex: const [2, 3], hiRows: e == null ? const {} : const {3: kGreen});

final relativityUnit = UnitSpec(
  area: SciArea.mechanics,
  badge: '역학-06',
  title: '특수 상대성 이론과 등가 원리',
  conceptTitle: '개념 · 광속 불변 · 시간 팽창 · 질량-에너지',
  conceptHint: '빛의 속력이 누구에게나 같다는 사실에서 시간 팽창 · 길이 수축 · \$E = mc^{2}\$ 이 나오고, 등가 원리로 일반 상대성의 문을 열어요.',
  deepLabel: '역학과 에너지 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.rocket_launch_rounded, '빠른 우주선\n시간이 느리게'), (Icons.satellite_alt_rounded, 'GPS 위성\n시간 보정'), (Icons.blur_on_rounded, '중력 렌즈\n휘는 빛')], caption: '상대성 이론이 쓰이는 곳')],
      explain: '빛의 속력은 누가 어떻게 움직이며 재든 **언제나 c** 로 같아요. 이 사실을 받아들이면 놀랍게도 빠르게 움직이는 물체의 **시간은 느리게** 가고, 운동 방향의 **길이는 짧아져요**. 이것이 아인슈타인의 **특수 상대성 이론**이에요.',
      explainShort: '빛의 속력은 누구에게나 c. 그래서 움직이는 쪽 **시간은 느리게**, **길이는 짧게** 측정돼요.',
      say: '0.5c 로 달리는 우주선 안에서 앞쪽으로 빛을 쏘았어요. 우주선 안 사람이 잰 빛의 속력은 얼마일까요?',
      sayShort: '0.5c 우주선 안에서 잰 빛의 속력은?',
      reply: '그래도 c 예요',
      then: '맞아요! 지구에서 재도 1.5c 가 아니라 c 예요. 속력이 고정되니 대신 **시간과 길이**가 달라져야 해요.',
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['속력', '시간 팽창', '길이 수축'],
        ['0.6c', '4년 → 5년', '100 m → 80 m'],
        ['0.8c', '3년 → 5년', '100 m → 60 m'],
      ], colFlex: [2, 3, 4], caption: '우주선의 고유 시간 · 고유 길이를 지구에서 재면')],
      intro: '움직이는 쪽을 볼 때 생기는 두 효과예요.',
      points: ['**광속 불변**: 모든 관성계에서 빛의 속력은 c', '**시간 팽창**: 움직이는 시계는 느리게 ${m(r'\Delta t = \gamma \Delta t_{0}')}', '**길이 수축**: 운동 방향 길이가 짧게 ${m(r'L = \frac{L_{0}}{\gamma}')}', '0.6c → ${m(r'\gamma = \frac{5}{4}')}, 0.8c → ${m(r'\gamma = \frac{5}{3}')}'],
      tone: kBlue,
    ),
    learnScreen(
      const [TableSpec([
        ['개념', '식 · 내용', '예'],
        ['질량-에너지', r'$E = mc^{2}$', '핵분열 · 핵융합'],
        ['질량 결손', r'$\Delta E = \Delta mc^{2}$', '태양 에너지'],
        ['등가 원리', '가속 효과 = 중력', '엘리베이터 실험'],
        ['중력 렌즈', '빛이 휘어짐', '은하 뒤 천체'],
      ], colFlex: [3, 4, 3], caption: '특수 상대성 → 일반 상대성')],
      intro: '질량도 에너지의 한 형태이고, 중력은 **시공간의 휘어짐**이에요.',
      points: ['질량은 에너지로 바뀔 수 있어요 ${m('E = mc^{2}')}', '**등가 원리**: 가속하는 우주선 안 = 중력 속', '중력이 강한 곳에서는 **시간이 느리게** 가요', '무거운 천체 주위에서 빛이 휘는 **중력 렌즈**'],
      tone: kBlue,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.rocket_launch_rounded, '우주선 0.6c\n우주선 시계 8초'), (Icons.public_rounded, '지구 관찰자\n몇 초?')], caption: r'$\gamma = \frac{5}{4}$')],
      ask: '0.6c 로 움직이는 우주선 안 시계로 **8초**가 지났어요. 지구에서 보면 몇 초가 지났을까요?',
      reply: '8 × 5 ÷ 4 = 10초예요',
      confirm: '정답! 지구에서 보면 우주선 시계가 **느리게** 가서, 우주선의 8초 동안 지구에서는 10초가 흘러요.',
      summary: r'$\Delta t = \gamma \Delta t_{0}$ · $L = L_{0} \div \gamma$ · $E = mc^{2}$',
    ),
  ],
  steps: [
    StepSpec(title: '시간 팽창과 길이 수축', kind: '측정 표', icon: Icons.hourglass_bottom_rounded, hint: '속력으로 γ 를 정하고, 시간은 γ 배 늘리고 길이는 γ 로 나눠요.', dialogue: [
      dataExplain(
        [_rel(0, false, 2, sol: true)],
        explain: '쌍둥이 중 한 명이 빠른 우주선을 타고 여행하고 돌아오면 지구에 남은 쪽이 더 나이를 먹어 있어요. 지구에서 보면 움직이는 우주선의 시계가 **γ 배 느리게** 가기 때문이에요. 0.6c 일 때 ${m(r'\gamma = \frac{5}{4}')} 이라, 우주선 시계로 잰 **고유 시간** 8년은 지구에서 8 × ${m(r'\frac{5}{4}')} = **10년**으로 측정돼요. 반대로 길이는 운동 방향으로 γ 배 **짧아져서**, 우주선 안에서 100 m 인 우주선이 지구에서는 80 m 예요.',
        explainShort: '0.6c → ${m(r'\gamma = \frac{5}{4}')}. 고유 시간 8년 × ${m(r'\frac{5}{4}')} = **10년**. 길이는 γ 로 나눠 짧아져요.',
        key: [r'$\Delta t = \gamma \Delta t_{0}$ (늘어남)', r'$L = L_{0} \div \gamma$ (줄어듦)'],
      ),
      dataCheck(
        [_rel(0, false, 2, sol: true)],
        ask: '같은 0.6c 우주선의 길이가 우주선 안에서 **100 m** 라면, 지구에서 잰 우주선의 길이는 몇 m 일까요?',
        askShort: '0.6c 우주선, 고유 길이 100 m → 지구에서는?',
        opts: [
          q('60 m', '60 m 는 0.8c (${m(r'\gamma = \frac{5}{3}')}) 일 때 값이에요. 0.6c 에서는 ${m(r'\frac{5}{4}')} 로 나눠요.', s: '0.8c 일 때 값'),
          q('80 m', '정답! 100 ÷ ${m(r'\frac{5}{4}')} = 80 m 예요. 시간은 **늘어나고** 길이는 **줄어들어서** 계산 방향이 반대예요.', ok: true),
          q('100 m', '100 m 는 우주선 안에서 잰 **고유 길이**예요. 지구에서는 운동 방향 길이가 짧아져요.', s: '고유 길이 그대로'),
          q('125 m', '125 m 는 시간처럼 γ 를 **곱한** 값이에요. 길이는 늘어나지 않고 줄어들어요.', s: '길이는 줄어요'),
        ],
      ),
    ], rule: rule([R('sp', 0, 1), R('len', 0, 1), R('k', 1, 10)], {'sp': 1, 'len': 0, 'k': 2}, (p) {
      final sp = p['sp']!, len = p['len']! == 1, k = p['k']!;
      final proper = len ? 5 * k : (sp == 0 ? 4 * k : 3 * k);
      final ans = len ? (sp == 0 ? 4 * k : 3 * k) : 5 * k;
      final gam = sp == 0 ? r'\frac{5}{4}' : r'\frac{5}{3}';
      final inv = len ? 5 * proper : (sp == 0 ? 4 * proper : 3 * proper);
      final invAns = inv % 5 == 0 ? inv ~/ 5 : null; // γ 를 거꾸로 쓴 값
      final other = len ? (sp == 0 ? 3 * k : 4 * k) : null; // 다른 속력의 γ 를 쓴 값
      return pi(
        stem: '표는 지구에 대해 등속 직선 운동하는 우주선에 대한 측정값이다. **${len ? '지구의 관찰자가 측정한 우주선의 길이' : '지구의 관찰자가 측정한 시간'}**은?',
        q: [_rel(sp, len, k)],
        sol: [_rel(sp, len, k, sol: true)],
        correct: ans,
        wrong: [proper, ?invAns, ?other, ans * 2, ans + proper],
        unit: len ? 'm' : '년',
        bubble: '${_speed[sp]} 에서 ${m('\\gamma = $gam')} 예요. **시간은 곱하고, 길이는 나눠요.**',
        steps: [len ? '고유 길이 ${m('L_{0}')} = $proper m' : '고유 시간 ${m('\\Delta t_{0}')} = $proper 년', len ? '${m('L = L_{0} \\div \\gamma')} = $proper ÷ ${m(gam)}' : '${m('\\Delta t = \\gamma \\Delta t_{0}')} = ${m(gam)} × $proper', '${len ? '지구에서 잰 길이' : '지구에서 잰 시간'} = **$ans ${len ? 'm' : '년'}**  → 정답'],
        trap: len ? '길이를 γ 배 **늘리면** ${invAns ?? '더 큰 값'} 이 나와요. 운동 방향 길이는 지구에서 볼 때 **짧아져요**.' : '시간을 γ 로 **나누면** 줄어든 값이 나와요. 움직이는 시계가 느리게 가니 지구에서 잰 시간은 **더 길어요**.',
      );
    })),
    StepSpec(title: '질량 결손과 핵에너지', kind: '질량 막대 그래프 + 표', icon: Icons.flash_on_rounded, hint: '반응 전후 질량 차이(질량 결손)를 kg 으로 바꿔 ${m('E = mc^{2}')} 에 넣어요.', dialogue: [
      dataExplain(
        [_mass(1000, 2, sol: true), _light(e: 18)],
        explain: '태양이 수십억 년 동안 빛나는 연료는 바로 **사라지는 질량**이에요. 핵융합이 일어나면 반응 후 질량 합이 반응 전보다 조금 줄어드는데, 이 **질량 결손**이 ${m(r'\Delta E = \Delta mc^{2}')} 만큼의 에너지로 바뀌어요. 막대에서 1000 g 이 998 g 이 되었으니 질량 결손은 2 g, 즉 ${m(r'2 \times 10^{-3}')} kg 이에요. ${m('c^{2}')} 은 ${m(r'9 \times 10^{16}')} 이라 에너지는 ${m(r'2 \times 10^{-3} \times 9 \times 10^{16}')} = **${m(r'18 \times 10^{13}')} J** 이에요. 작은 질량에 아주 큰 수 ${m('c^{2}')} 이 곱해져서 엄청난 에너지가 나와요.',
        explainShort: '줄어든 질량(결손) 2 g = ${m(r'2 \times 10^{-3}')} kg 이 에너지로 바뀌어요. × ${m(r'c^{2} = 9 \times 10^{16}')} → **${m(r'18 \times 10^{13}')} J**.',
        key: [r'$\Delta E = \Delta mc^{2}$', r'1 g 결손 → $9 \times 10^{13}$ J'],
      ),
      dataCheck(
        [_mass(1000, 2, sol: true), _light(e: 18)],
        ask: '질량 결손이 **1 g** 인 핵반응에서 방출되는 에너지는 얼마일까요?',
        askShort: '질량 결손 1 g 이면 에너지는?',
        opts: [
          q('3 $_unitE', '3 은 c 를 **제곱하지 않고** 곱한 값이에요. ${m('E = mc^{2}')} 에서 c 는 제곱이에요.', s: 'c 를 제곱해요'),
          q('9 $_unitE', '정답! ${m(r'10^{-3}')} kg × ${m(r'9 \times 10^{16}')} = ${m(r'9 \times 10^{13}')} J 이에요. 질량 결손 1 g 마다 ${m(r'9 \times 10^{13}')} J 씩 늘어나요.', ok: true),
          q('18 $_unitE', '18 은 질량 결손 **2 g** 일 때 값이에요. 질량 결손이 절반이면 에너지도 절반이에요.', s: '2 g 일 때 값'),
          q('27 $_unitE', '27 은 c 를 **세제곱**한 셈이에요. 에너지는 질량 × c 의 제곱이에요.', s: '세제곱이 아니에요'),
        ],
      ),
    ], rule: rule([R('dm', 1, 8), R('big', 1000, 3000, 1000)], {'dm': 3, 'big': 2000}, (p) {
      final dm = p['dm']!, big = p['big']!, e = 9 * dm;
      return pi(
        stem: '그래프는 어떤 핵반응 전과 후의 질량이고, 표는 빛의 속력이다. **이 핵반응에서 방출되는 에너지**는?',
        q: [_mass(big, dm), _light()],
        sol: [_mass(big, dm, sol: true), _light(e: e)],
        correct: e,
        wrong: [3 * dm, dm, e * 2, e + 9],
        fill: 9,
        unit: _unitE,
        bubble: '두 막대의 **차이(질량 결손)** 만 에너지로 바뀌어요. g 을 kg 으로 바꾸는 것도 잊지 마세요.',
        steps: ['질량 결손 = $big − ${big - dm} = $dm g = ${m('$dm \\times 10^{-3}')} kg', '${m('c^{2}')} = ${m(r'9 \times 10^{16}')}', '${m(r'\Delta E')} = $dm × 9 × ${m('10^{13}')} = **$e** ${m(r'\times 10^{13}')} J  → 정답'],
        trap: '${3 * dm} 을 고르면 c 를 **제곱하지 않은** 거예요. 반응 전 질량 전체($big g)를 넣는 것도 흔한 실수예요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '등가 원리와 중력 렌즈',
  deepHint: '가속 운동과 중력을 구별할 수 없다는 등가 원리에서 빛이 휘는 현상이 나와요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('등가 원리', sub: '가속 = 중력', icon: Icons.rocket_launch_rounded), FlowNode('빛이 휨', sub: '시공간이 휘어짐', icon: Icons.gesture_rounded), FlowNode('중력 렌즈', sub: '은하 뒤 천체가 보임', icon: Icons.blur_on_rounded)], edges: ['빛도 따라', '관측'], caption: '일반 상대성 이론으로')],
      say: '창문 없는 우주선이 ${m('g')} 로 가속하면 안의 사람은 지구 위에 서 있는 것과 **구별할 수 없어요**. 이 우주선 안에서 빛을 옆으로 쏘면 빛이 아래로 휘어 보이니, 중력이 있는 곳에서도 **빛이 휘어요**.',
      formula: [ln('등가 원리', size: 19, color: kGrey, bold: true), ln(r'가속도 $a = g$ 인 관성력 = 중력 $mg$', size: 26, bold: true, center: true, color: dPurple)],
      check: [ln('확인  GPS 위성 시계는 지상 시계보다 하루 약 38 μs 빨라요', size: 19), ln('→ 상대성 효과를 매일 보정해야 위치가 정확해요', size: 19)],
      subject: '역학과 에너지',
    ),
  ],
);

// ───────── 실전(모의고사 참고 심화) ─────────
final _mock = [
  combo(
    title: '표 · 우주선 여행의 시간과 거리',
    stem: '표는 지구에 대해 0.6c 의 속력으로 행성을 향해 등속 직선 운동하는 우주선과 관련된 값이다. 지구와 행성은 서로에 대해 정지해 있다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['구분', '값'], ['우주선의 속력', '0.6c'], ['지구에서 잰 지구–행성 거리', '6 광년']], colFlex: [5, 2]),
    ],
    sol: const [
      TableSpec([['측정한 사람', '거리', '걸린 시간'], ['지구 관찰자', '6 광년', '10년'], ['우주선 관찰자', '4.8 광년', '8년']], colFlex: [3, 2, 2], hiRows: {1: kBlue, 2: kOrange}),
    ],
    boxes: [
      bx('지구의 관찰자가 측정할 때 우주선이 행성에 도착하는 데 10년이 걸린다.', true, '거리 ÷ 속력 = 6 광년 ÷ 0.6c = 10년이에요.'),
      bx('우주선의 관찰자가 측정한 지구와 행성 사이 거리는 6 광년보다 짧다.', true, '우주선에서는 지구–행성이 움직이므로 길이 수축 → 6 ÷ ${m(r'\frac{5}{4}')} = 4.8 광년이에요.'),
      bx('우주선 안 시계로 측정한 여행 시간은 10년보다 길다.', false, '우주선 시계가 고유 시간이라 10 ÷ ${m(r'\frac{5}{4}')} = **8년**으로 더 짧아요.'),
    ],
    bubble: '**누가 잰 값인지**부터 정해요. 우주선 시계의 시간과 지구에서 잰 거리가 각각 고유한 값이에요.',
    trap: '시간 팽창은 "지구에서 볼 때 우주선 시계가 느리다"는 뜻이에요. 우주선 안 시계로 잰 시간은 **더 짧아요**.',
  ),
  multi(
    title: '막대 + 표 · 두 우주선의 이동 거리',
    stem: '그래프는 지구에 대해 등속 직선 운동하는 우주선 A, B 의 속력을 빛의 속력에 대한 백분율로, 표는 각 우주선 안 시계로 측정한 비행 시간을 나타낸 것이다. **지구의 관찰자가 측정한 A, B 의 이동 거리의 합**은?',
    q: const [
      BarSpec([BarItem('A', 60, color: kBlue), BarItem('B', 80, color: kOrange)], yMax: 100, yStep: 20, yTitle: '속력 (빛의 속력의 %)', valueSuffix: ' %'),
      TableSpec([['우주선', '우주선 안 시계로 잰 시간'], ['A', '4년'], ['B', '3년']], colFlex: [2, 4]),
    ],
    sol: const [
      BarSpec([BarItem('A', 60, color: kBlue), BarItem('B', 80, color: kOrange)], yMax: 100, yStep: 20, yTitle: '속력 (빛의 속력의 %)', valueSuffix: ' %', hi: {0, 1}),
      TableSpec([['우주선', '우주선 시간', '지구 시간', '이동 거리'], ['A', '4년', '5년', '3 광년'], ['B', '3년', '5년', '4 광년']], colFlex: [2, 2, 2, 2], hiRows: {1: kBlue, 2: kOrange}),
    ],
    choices: const ['5 광년', '6 광년', '7 광년', '8 광년', '10 광년'],
    answer: 2,
    bubble: '우주선 시계 시간에 **γ 를 곱해** 지구 시간으로 바꾼 뒤, 지구 기준 속력을 곱해요.',
    steps: ['A: 4 × ${m(r'\frac{5}{4}')} = 5년 → 0.6 × 5 = 3 광년', 'B: 3 × ${m(r'\frac{5}{3}')} = 5년 → 0.8 × 5 = 4 광년', '합 = 3 + 4 = **7 광년**  → 정답'],
    trap: '우주선 시계 시간(4년, 3년)을 그대로 쓰면 2.4 + 2.4 = 4.8 광년이 나와요. 지구에서 잰 거리는 **지구 시간**으로 계산해요.',
  ),
];
