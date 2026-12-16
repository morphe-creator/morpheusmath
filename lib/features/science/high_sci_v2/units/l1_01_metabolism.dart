// 단원 원고: 생명과학Ⅰ · 생명 과학의 이해와 물질대사 (생물의 특성 · 동화/이화 · 기관계 통합) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② 원리 납득 자료해석(설명 → 이해 확인) → ③ 수치 · 조건 변형 풀이 → ④ 실전(학력평가형) → ⑤ 확장(ATP)
import 'kit.dart';

/// 물질대사 에너지 그래프: 반응물 r → 생성물 p (kJ, 상댓값)
GraphSpec _energy(int r, int p, {bool sol = false}) {
  final top = (r > p ? r : p) + 20;
  final vt = <double>[for (var v = 10; v <= 100; v += 10) v.toDouble()];
  return GraphSpec(
    tMax: 10,
    vMax: 120,
    vStep: 10,
    grid: sol,
    tTicks: const [],
    vTicks: vt,
    tTitle: '반응 진행',
    vTitle: '에너지 (kJ)',
    shapes: [
      GLine(reactionCurve(r.toDouble(), top.toDouble(), p.toDouble()), kGreen, w: 3.4),
      if (sol) GLine([(0.3, r.toDouble()), (9.7, r.toDouble())], kGrey, w: 1.6, dashed: true),
      if (sol) GLine([(8.6, r.toDouble()), (8.6, p.toDouble())], kRed, w: 2.2, dashed: true),
    ],
    labels: sol ? [GLabel(8.9, (r + p) / 2, '${(r - p).abs()} kJ ${p > r ? '흡수' : '방출'}', color: kRed, boxed: true, size: 15, anchor: Alignment.centerRight)] : const [],
    caption: '반응물(왼쪽) → 생성물(오른쪽)',
  );
}

/// 기관계 4종 (이름, 하는 일)
const _systems = [
  ('소화계', '영양소 분해 · 흡수'),
  ('호흡계', r'$\text{O}_{2}$ 흡수 · $\text{CO}_{2}$ 배출'),
  ('순환계', '온몸으로 물질 운반'),
  ('배설계', '요소를 오줌으로 배출'),
];

/// 질문 (발문 일부, 관여하는 기관계 번호 집합)
const _asks = [
  ('포도당이 흡수되어 조직 세포까지 이동하는 과정', {0, 2}),
  (r'$\text{O}_{2}$ 가 몸 안으로 들어와 조직 세포에 도달하는 과정', {1, 2}),
  (r'세포 호흡으로 생긴 $\text{CO}_{2}$ 가 몸 밖으로 나가는 과정', {1, 2}),
  ('아미노산이 분해되어 생긴 요소가 몸 밖으로 나가는 과정', {2, 3}),
  ('흡수되지 않은 음식물 찌꺼기가 대변으로 나가는 과정', {0}),
];

/// 표에서 A~D 에 놓이는 기관계 순서 (순열)
const _perms = [
  [0, 1, 2, 3],
  [2, 0, 3, 1],
  [1, 3, 0, 2],
  [3, 2, 1, 0],
  [0, 2, 3, 1],
  [2, 3, 1, 0],
];

TableSpec _sysTable(List<int> perm, {Set<int> hi = const {}, bool names = false}) => TableSpec([
      const ['기관계', '하는 일'],
      for (var i = 0; i < 4; i++) ['ABCD'[i] + (names ? ' ${_systems[perm[i]].$1}' : ''), _systems[perm[i]].$2],
    ], colFlex: const [4, 6], hiRows: {for (final r in hi) r + 1: kGreen}, caption: '사람의 기관계 A ~ D');

final metabolismUnit = UnitSpec(
  area: SciArea.life,
  badge: '생명1-01',
  title: '생명 과학의 이해 · 물질대사와 기관계의 통합',
  conceptTitle: '개념 · 생물은 물질대사로 에너지를 얻어요',
  conceptHint: '생물의 특성을 정리하고, 동화 작용과 이화 작용의 에너지 출입, 기관계의 협동을 이어 가요.',
  deepLabel: '생명과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.restaurant_rounded, '음식 섭취\n영양소 얻기'), (Icons.local_fire_department_rounded, '세포 호흡\n에너지 방출'), (Icons.directions_run_rounded, '생명 활동\n근육 운동 · 체온 유지')], caption: '영양소 → 에너지 → 생명 활동')],
      explain: '생물의 몸에서 일어나는 모든 화학 반응을 **물질대사**라고 해요. 작은 물질을 큰 물질로 **합성**하며 에너지를 **흡수**하는 것이 **동화 작용**, 큰 물질을 작게 **분해**하며 에너지를 **방출**하는 것이 **이화 작용**이에요.',
      explainShort: '물질대사 = **동화**(합성 · 에너지 흡수) + **이화**(분해 · 에너지 방출)',
      say: '세포 호흡으로 포도당을 분해하는 반응은 동화 작용일까요, 이화 작용일까요?',
      reply: '분해하니까 이화 작용이에요',
      then: '맞아요! 이화 작용에서 방출된 에너지로 생명 활동을 해요. 생물의 특성부터 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['생물의 특성', '예'],
        ['물질대사', '효모의 포도당 분해'],
        ['항상성', '땀으로 체온 유지'],
        ['발생 · 생장', '수정란 → 개체'],
        ['생식 · 유전', '형질이 자손에 전달'],
        ['적응 · 진화', '사막여우의 큰 귀'],
      ], colFlex: [4, 6], caption: '생물의 특성')],
      intro: '생물은 비생물과 달리 이런 특성을 가져요.',
      points: ['**세포**로 되어 있고, 스스로 **물질대사**를 해요', '바이러스는 숙주 밖에서 물질대사를 못 해요', '생물과 비생물의 특성을 함께 가져요'],
      tone: kGreen,
    ),
    learnScreen(
      const [TableSpec([
        ['구분', '동화 작용', '이화 작용'],
        ['물질', '작은 → 큰', '큰 → 작은'],
        ['에너지', '흡수', '방출'],
        ['예', '광합성', '세포 호흡'],
        ['생성물', '에너지 ↑', '에너지 ↓'],
      ], caption: '동화 작용과 이화 작용')],
      intro: '두 작용은 **에너지 그래프**로 구별해요.',
      points: ['반응물보다 생성물의 에너지가 **높으면** 흡수 → 동화', '반응물보다 생성물의 에너지가 **낮으면** 방출 → 이화', '출입한 에너지 = 반응물과 생성물의 **에너지 차이**', '모든 물질대사에는 **효소**가 관여해요'],
      tone: kGreen,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.coronavirus_rounded, '바이러스\n숙주 세포 안에서만 증식'), (Icons.biotech_rounded, '세균\n스스로 물질대사')])],
      ask: '바이러스를 완전한 생물로 보지 않는 까닭은 무엇일까요?',
      reply: '스스로 물질대사를 하지 못하기 때문이에요',
      confirm: '정답! 바이러스는 세포 구조가 없고 **숙주 세포 밖에서는 물질대사를 못 해요**. 대신 유전 물질이 있어 증식 · 변이는 해요.',
      confirmShort: '세포 구조 없음 · **스스로 물질대사 못 함**',
      summary: '동화 = 합성 · 흡수 / 이화 = 분해 · 방출',
    ),
  ],
  steps: [
    StepSpec(title: '물질대사의 에너지 그래프', kind: '에너지 그래프', icon: Icons.show_chart_rounded, hint: '반응물과 생성물의 에너지 높이를 비교해 동화 · 이화를 구별하고 출입한 에너지를 구해요.', dialogue: [
      dataExplain(
        [_energy(30, 80, sol: true)],
        explain: '물을 높은 물탱크로 퍼 올리려면 펌프에 전기를 넣어야 하고, 내려보낼 때는 물레방아를 돌릴 수 있죠. 그래프의 세로축은 물질이 가진 **화학 에너지의 높이**예요. 왼쪽이 **반응물**, 오른쪽이 **생성물**이고, 이 반응은 30 kJ 에서 80 kJ 로 **높아졌어요**. 생성물이 50 kJ 을 더 가지게 되었으니 그만큼을 바깥에서 **흡수**한 거예요. 이렇게 작은 물질로 크고 복잡한 물질을 만들며 에너지를 흡수하는 것이 **동화 작용**(예: 광합성, 단백질 합성)이에요. 반대로 높이가 낮아지면 에너지를 내놓는 **이화 작용**이에요.',
        explainShort: '30 → 80 kJ, 생성물이 더 높음 → **50 kJ 흡수** → **동화 작용**',
        key: ['출입한 에너지 = |생성물 − 반응물|', '높아지면 흡수(동화) · 낮아지면 방출(이화)'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_energy(90, 20, sol: true)],
        ask: '이번엔 90 kJ 에서 20 kJ 로 낮아졌어요. 어떤 작용이고, 에너지는 얼마나 출입했을까요?',
        askShort: '90 → 20 kJ. 어떤 작용이고 출입한 에너지는?',
        opts: [
          q('동화 · 70 kJ 흡수', '높이가 90 → 20 kJ 로 **낮아졌어요**. 생성물이 에너지를 덜 가지니 흡수가 아니라 방출이에요.', s: '높이가 **낮아짐** → 방출'),
          q('이화 · 20 kJ 방출', '20 kJ 은 생성물의 에너지 높이예요. 출입한 에너지는 **차이** 90 − 20 = 70 kJ 이에요.', s: '출입량 = **차이** 70 kJ'),
          q('이화 · 70 kJ 방출', '정답! 큰 물질을 분해해 높이가 70 kJ 낮아졌으니 **이화 작용 · 70 kJ 방출**이에요. 세포 호흡이 대표 예이고, 언덕 꼭대기 높이는 출입한 에너지와 **관계없어요**.', ok: true, s: '정답! 이화 · **70 kJ 방출**'),
          q('이화 · 90 kJ 방출', '90 kJ 은 반응물의 높이일 뿐이에요. 생성물도 20 kJ 을 가지고 있으니 전부 방출된 게 아니에요.', s: '생성물에도 20 kJ 남아요'),
        ],
      ),
    ], rule: rule([R('r', 2, 9), R('p', 2, 9)], {'r': 3, 'p': 8}, valid: (p) => p['r'] != p['p'], (p) {
      final r = p['r']! * 10, pr = p['p']! * 10, ans = (r - pr).abs(), top = (r > pr ? r : pr) + 20;
      final up = pr > r;
      return pi(
        stem: '그래프는 어떤 물질대사에서 반응물과 생성물의 에너지 변화를 나타낸 것이다. 이 반응에서 **${up ? '흡수' : '방출'}되는 에너지**는?',
        q: [_energy(r, pr)],
        sol: [_energy(r, pr, sol: true)],
        correct: ans,
        wrong: [top - r, r, pr, r + pr],
        fill: 10,
        unit: 'kJ',
        bubble: '언덕 꼭대기가 아니라 **양 끝의 높이 차이**를 봐요.',
        steps: ['반응물 $r kJ, 생성물 $pr kJ', (up ? '생성물이 더 높음 → 흡수 (동화 작용)' : '생성물이 더 낮음 → 방출 (이화 작용)'), '|$pr − $r| = **$ans kJ**  → 정답'],
        trap: '${top - r} kJ 은 언덕을 넘는 **활성화 에너지**예요. 출입한 에너지는 반응물과 생성물의 차이예요.',
      );
    })),
    StepSpec(title: '기관계의 협동 · 물질 이동 경로', kind: '기관계 표', icon: Icons.account_tree_rounded, hint: '기관계가 하는 일을 읽고, 물질이 몸 안팎을 오갈 때 관여하는 기관계를 모두 골라요.', dialogue: [
      dataExplain(
        [FlowSpec(const [FlowNode('소화계 · 호흡계', sub: r'영양소 · $\text{O}_{2}$ 흡수', icon: Icons.restaurant_rounded), FlowNode('순환계', sub: '온몸의 조직 세포로 운반', icon: Icons.favorite_rounded), FlowNode('조직 세포', sub: '세포 호흡 → 에너지 · 노폐물', icon: Icons.bubble_chart_rounded), FlowNode('호흡계 · 배설계', sub: r'$\text{CO}_{2}$ 는 날숨, 요소는 오줌', icon: Icons.outbond_rounded)], edges: ['흡수', '운반', '노폐물 운반'], hi: {1}, title: '기관계의 통합적 작용')],
        explain: '몸을 하나의 도시라고 생각해 보세요. 소화계는 식료품 시장, 호흡계는 공기 정화소, 배설계는 하수 처리장, 그리고 **순환계**는 모든 곳을 잇는 도로예요. 소화계가 흡수한 **영양소**와 호흡계가 받아들인 **${chem(r'O_{2}')}** 는 순환계를 타고 조직 세포로 가요. 세포 호흡으로 생긴 노폐물 중 **${chem(r'CO_{2}')}** 는 순환계 → **호흡계**로, 단백질이 분해되어 생긴 **요소**는 순환계 → **배설계**로 나가요. 그래서 표에서 물질이 어디서 어디로 가든 거의 항상 **순환계**가 중간에 끼어 있어요.',
        explainShort: '흡수(소화 · 호흡) → **순환계** 운반 → 배출: ${chem(r'CO_{2}')} 는 **호흡계**, 요소는 **배설계**',
        key: ['몸속 운반 = 순환계', '${chem(r'CO_{2}')} → 호흡계 · 요소 → 배설계'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_sysTable(_perms[0], hi: const {2, 3}, names: true)],
        ask: '요소가 몸 밖으로 나갈 때 관여하는 기관계를 모두 골라 볼까요?',
        askShort: '요소 배출에 관여하는 기관계는?',
        opts: [
          q('배설계만', '콩팥(배설계)은 요소를 걸러 내지만, 간에서 콩팥까지 요소를 **실어 나르는** 것은 순환계예요.', s: '운반은 **순환계**가 해요'),
          q('소화계, 배설계', '대변은 흡수되지 않은 음식 찌꺼기라 **배설이 아니에요**. 요소는 소화계를 거치지 않아요.', s: '대변 ≠ 배설'),
          q('순환계, 배설계', '정답! 간에서 만들어진 요소는 **순환계**가 콩팥까지 운반하고 **배설계**가 오줌으로 내보내요.', ok: true, s: '정답! **순환계 → 배설계**'),
          q('순환계, 호흡계', '호흡계로 나가는 노폐물은 ${chem(r'CO_{2}')} 와 일부 수증기예요. 요소는 물에 녹여 **오줌**으로 내보내요.', s: '호흡계는 ${chem(r'CO_{2}')} 담당'),
        ],
      ),
    ], rule: rule([R('q', 0, 4), R('k', 0, 5)], {'q': 3, 'k': 0}, (p) {
      final (ask, set) = _asks[p['q']!];
      final perm = _perms[p['k']!];
      var bits = 0;
      final rows = <int>{};
      for (var i = 0; i < 4; i++) {
        if (set.contains(perm[i])) {
          bits |= 1 << i;
          rows.add(i);
        }
      }
      final (choices, idx) = setChoices(bits);
      final names = [for (final i in rows) '${'ABCD'[i]} (${_systems[perm[i]].$1})'];
      return pi(
        stem: '표는 사람의 기관계 A ~ D 가 하는 일을 나타낸 것이다. **$ask** 에 관여하는 기관계만을 있는 대로 고른 것은?',
        q: [_sysTable(perm)],
        sol: [_sysTable(perm, hi: rows, names: true)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: '물질이 **들어오고 → 운반되고 → 나가는** 길을 차례로 따라가요.',
        steps: ['기관계 이름 확인: ${[for (var i = 0; i < 4; i++) '${'ABCD'[i]} ${_systems[perm[i]].$1}'].join(' · ')}', '관여하는 기관계 = ${names.join(', ')}', '정답 = **${choices[idx]}**  → 정답'],
        trap: set.contains(2) ? '몸 안을 이동하는 물질은 **순환계**가 운반해요. 순환계를 빠뜨리지 않아요.' : '대변은 흡수되지 않은 찌꺼기라 순환계 · 배설계를 거치지 않아요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: 'ATP 와 세포 호흡 · 에너지의 화폐',
  deepHint: '세포 호흡으로 방출된 에너지의 일부는 ATP 에 저장되어 생명 활동에 쓰여요 — 생명과학Ⅰ 다음 단원 미리보기.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode(r'포도당 + $\text{O}_{2}$', sub: '세포 호흡 (미토콘드리아)', icon: Icons.bubble_chart_rounded), FlowNode('에너지 방출', sub: '일부는 ATP 에, 나머지는 열로', icon: Icons.local_fire_department_rounded), FlowNode('ATP → ADP + 무기 인산', sub: '근육 운동 · 물질 합성 · 체온 유지', icon: Icons.bolt_rounded)], edges: ['이화 작용', 'ATP 분해'], hi: {2}, title: 'ATP 를 통한 에너지 전환')],
      say: '세포 호흡으로 방출된 에너지는 바로 쓰이지 않고 **ATP** 에 저장돼요. ATP 가 **ADP 와 무기 인산**으로 분해될 때 나오는 에너지로 생명 활동을 해요.',
      formula: [ln('ATP 의 분해', size: 19, color: kGrey, bold: true), ln(r'$\text{ATP} \rightarrow \text{ADP} + \text{P}_{i}$ + 에너지', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  세포 호흡 = 이화 작용 (에너지 방출)', size: 19), ln('ATP 합성 = 에너지 저장 · ATP 분해 = 에너지 사용', size: 20)],
      subject: '생명과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '표 + 그래프 · 생물의 특성과 물질대사',
    stem: '표는 생명 현상 (가) ~ (다)의 예를, 그래프는 (다)에서 일어나는 에너지 변화를 나타낸 것이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      const TableSpec([
        ['현상', '예'],
        ['(가)', '효모가 포도당을 분해한다'],
        ['(나)', '더우면 땀으로 체온 유지'],
        ['(다)', '광합성으로 포도당 합성'],
      ], colFlex: [2, 8], dense: true),
      GraphSpec(tMax: 10, vMax: 100, vStep: 20, tTicks: const [], vTicks: const [], tTitle: '반응 진행', vTitle: '에너지', shapes: [GLine(reactionCurve(20, 85, 70), kGreen, w: 3.4)], caption: '(다)의 에너지 변화'),
    ],
    sol: [
      const TableSpec([
        ['현상', '해석'],
        ['(가)', '이화 작용 · 방출'],
        ['(나)', '항상성'],
        ['(다)', '동화 작용 · 흡수'],
      ], colFlex: [2, 8], dense: true, hiRows: {2: kGreen, 3: kGreen}),
      GraphSpec(tMax: 10, vMax: 100, vStep: 20, grid: true, tTicks: const [], vTicks: const [], tTitle: '반응 진행', vTitle: '에너지', shapes: [GLine(reactionCurve(20, 85, 70), kGreen, w: 3.4), const GLine([(0.3, 20), (9.7, 20)], kGrey, w: 1.6, dashed: true)], labels: const [GLabel(8.6, 45, '흡수', color: kRed, boxed: true, size: 15)], caption: '(다)의 에너지 변화'),
    ],
    boxes: [
      bx('(가)는 동화 작용이다.', false, '포도당을 분해하니 **이화 작용**이에요.'),
      bx('(나)는 항상성의 예이다.', true, '체온을 일정하게 유지하는 것은 **항상성**이에요.'),
      bx('(다)에서 생성물의 에너지는 반응물보다 크다.', true, '그래프에서 생성물이 더 높아요 — 에너지 **흡수**(동화)예요.'),
    ],
    bubble: '표에서 **합성 / 분해 / 유지** 를 먼저 구별하고, 그래프는 **양 끝 높이**만 비교해요.',
    trap: '효모의 포도당 분해도 물질대사지만 **분해**이므로 이화 작용이에요.',
  ),
  multi(
    title: '막대 + 표 · 영양소에서 얻는 에너지',
    stem: '그래프는 영양소 1 g 이 세포 호흡으로 분해될 때 방출하는 에너지이고, 표는 어떤 사람이 소화 · 흡수한 영양소의 양이다. 이 영양소가 모두 세포 호흡에 쓰였을 때 방출되는 **에너지의 총량**은?',
    q: const [
      BarSpec([BarItem('탄수화물', 4, color: kGreen), BarItem('단백질', 4, color: kOrange), BarItem('지방', 9, color: kPurple)], yMax: 10, yStep: 2, yTitle: '1 g 당 에너지 (kcal)'),
      TableSpec([['영양소', '탄수화물', '단백질', '지방'], ['양 (g)', '50', '20', '10']]),
    ],
    sol: const [
      BarSpec([BarItem('탄수화물', 4, color: kGreen), BarItem('단백질', 4, color: kOrange), BarItem('지방', 9, color: kPurple)], yMax: 10, yStep: 2, yTitle: '1 g 당 에너지 (kcal)', hi: {2}, caption: '지방은 1 g 당 9 kcal'),
      TableSpec([['영양소', '탄수화물', '단백질', '지방'], ['양 (g)', '50', '20', '10'], ['에너지 (kcal)', '200', '80', '90']], hiRows: {2: kGreen}),
    ],
    choices: const ['280 kcal', '320 kcal', '370 kcal', '410 kcal', '450 kcal'],
    answer: 2,
    bubble: '영양소마다 **1 g 당 에너지 × 양**을 따로 구해 더해요.',
    steps: ['탄수화물 4 × 50 = 200 kcal', '단백질 4 × 20 = 80 kcal · 지방 9 × 10 = 90 kcal', '200 + 80 + 90 = **370 kcal**  → 정답'],
    trap: '320 kcal 은 지방도 1 g 당 4 kcal 로 계산한 값이에요. 막대에서 지방은 **9 kcal** 예요.',
  ),
];
