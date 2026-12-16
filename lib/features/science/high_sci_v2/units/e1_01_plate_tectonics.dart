// 단원 원고: 지구과학Ⅰ · 판 구조론과 대륙 이동 (판의 경계 · 맨틀 대류 · 플룸 구조론) — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② 원리 납득 자료해석(설명 → 이해 확인) → ③ 수치 · 조건 변형 풀이 → ④ 실전(학력평가형) → ⑤ 확장(열점 · 플룸)
import 'kit.dart';

/// 판 경계 지역 4종 (지형 특징, 지진 발생 깊이, 화산 활동, 경계 이름)
const _regions = [
  ('해저 산맥 · 열곡', '70 km 이내', '활발', '발산형'),
  ('깊은 해저 골짜기', '700 km 까지', '활발', '수렴형(섭입)'),
  ('높은 습곡 산맥', '200 km 까지', '거의 없음', '수렴형(충돌)'),
  ('해령 사이 단층', '70 km 이내', '거의 없음', '보존형'),
];

/// 질문 (발문 일부, 해당 지역 번호 집합)
const _asks = [
  ('발산형 경계', {0}),
  ('수렴형 경계', {1, 2}),
  ('화산 활동이 거의 없는 경계', {2, 3}),
  ('깊이 300 km 보다 깊은 곳에서도 지진이 일어나는 경계', {1}),
  ('지진이 얕은 곳에서만 일어나는 경계', {0, 3}),
];

const _perms = [
  [0, 1, 2, 3],
  [1, 3, 0, 2],
  [2, 0, 3, 1],
  [3, 2, 1, 0],
  [1, 0, 3, 2],
  [2, 3, 0, 1],
];

TableSpec _regionTable(List<int> perm, {Set<int> hi = const {}, bool names = false}) => TableSpec([
      names ? const ['지역', '경계', '지진 깊이', '화산'] : const ['지역', '지형', '지진 깊이', '화산'],
      for (var i = 0; i < 4; i++) ['ABCD'[i], names ? _regions[perm[i]].$4 : _regions[perm[i]].$1, _regions[perm[i]].$2, _regions[perm[i]].$3],
    ], colFlex: const [2, 5, 4, 3], dense: true, hiRows: {for (final r in hi) r + 1: kTeal}, caption: '판 경계 부근 지역 A ~ D');

/// 해령으로부터 거리 – 해양 지각 연령 그래프 (거리 d km 에서 연령 t 백만 년)
GraphSpec _age(int d, int t, {bool sol = false, int? d2}) {
  final tMax = d * 1.25;
  final vMax = t * 1.25;
  return GraphSpec(
    tMax: tMax,
    vMax: vMax,
    tStep: d / 4,
    vStep: t / 4,
    grid: sol,
    tTicks: [for (var i = 1; i <= 4; i++) d * i / 4],
    vTicks: [for (var i = 1; i <= 4; i++) t * i / 4],
    tTitle: '거리 (km)',
    vTitle: '해양 지각 연령 (백만 년)',
    caption: '가로축 = 해령으로부터의 거리',
    shapes: [
      GLine([(0, 0), (d.toDouble(), t.toDouble())], kTeal, w: 3.6),
      GDots([(d.toDouble(), t.toDouble())], kTeal, r: 6),
      if (d2 != null) GLine([(0, 0), (d2.toDouble(), t.toDouble())], kOrange, w: 3.6),
      if (sol) GLine([(d.toDouble(), 0), (d.toDouble(), t.toDouble())], kRed, w: 1.8, dashed: true),
    ],
    labels: sol ? [GLabel(d * 0.55, t * 0.85, '${t * 100}만 년에 $d km', color: kRed, boxed: true, size: 15, anchor: Alignment.centerRight)] : const [],
  );
}

final plateUnit = UnitSpec(
  area: SciArea.earth,
  badge: '지구1-01',
  title: '판 구조론과 대륙 이동 · 움직이는 지구의 겉껍질',
  conceptTitle: '개념 · 지구의 겉은 여러 판으로 나뉘어 움직여요',
  conceptHint: '대륙 이동설의 증거부터 해양저 확장설, 판 구조론, 판 경계의 지각 변동까지 차례로 정리해요.',
  deepLabel: '지구과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.extension_rounded, '해안선 짝 맞춤\n남아메리카 · 아프리카'), (Icons.pets_rounded, '같은 화석\n바다 건너 두 대륙'), (Icons.ac_unit_rounded, '빙하 흔적\n지금은 더운 지역')], caption: '대륙 이동설의 증거')],
      explain: '남아메리카 동쪽과 아프리카 서쪽 해안선은 퍼즐처럼 맞고, 바다를 건널 수 없는 생물의 **같은 화석**이 두 대륙에서 나와요. 베게너는 대륙들이 원래 **판게아**라는 하나의 대륙이었다가 **갈라져 이동**했다고 주장했어요.',
      explainShort: '해안선 · 화석 · 빙하 흔적 → 대륙은 **판게아**에서 갈라져 이동',
      say: '그런데 베게너의 대륙 이동설이 처음에 받아들여지지 않은 까닭은 무엇이었을까요?',
      reply: '대륙을 움직이는 힘을 설명하지 못해서요',
      then: '맞아요! 그 힘은 뒤에 **맨틀 대류**와 **해양저 확장**으로 설명되었어요. 이 생각이 모여 **판 구조론**이 되었어요.',
    ),
    learnScreen(
      more: true,
      const [FlowSpec([FlowNode('대륙 이동설', sub: '베게너 · 대륙이 이동', icon: Icons.public_rounded), FlowNode('맨틀 대류설', sub: '홈스 · 이동의 원동력', icon: Icons.sync_rounded), FlowNode('해양저 확장설', sub: '헤스 · 해령에서 새 지각', icon: Icons.waves_rounded), FlowNode('판 구조론', sub: '판의 상대 운동으로 지각 변동 설명', icon: Icons.layers_rounded)], edges: ['힘?', '해저 탐사', '종합'], hi: {3}, title: '판 구조론의 성립')],
      intro: '판 구조론이 만들어진 순서를 정리해요.',
      points: ['**판** = 지각 + 상부 맨틀 일부 (암석권, 약 100 km)', '판은 아래 **연약권** 위에서 천천히 움직여요', '해령에서 새 해양 지각이 생겨 양쪽으로 멀어져요', '판과 판이 만나는 **경계**에서 지진 · 화산이 집중돼요'],
      tone: kTeal,
    ),
    learnScreen(
      const [TableSpec([
        ['경계', '지형', '지진', '화산'],
        ['발산형', '해령', '얕음', '있음'],
        ['수렴(섭입)', '해구', '얕음~깊음', '있음'],
        ['수렴(충돌)', '습곡 산맥', '얕음~중간', '없음'],
        ['보존형', '변환 단층', '얕음', '없음'],
      ], colFlex: [4, 4, 4, 3], dense: true, caption: '판 경계의 종류와 지각 변동')],
      intro: '판이 **멀어지는지, 만나는지, 스쳐 가는지**로 경계를 나눠요.',
      points: ['**발산형**: 맨틀 물질이 올라와 새 지각 생성 → 얕은 지진 · 화산', '**수렴형**: 섭입하는 판을 따라 **깊은 지진**까지 발생', '**보존형**: 판이 어긋나기만 해 지각 생성 · 소멸 없음 → 화산 거의 없음'],
      tone: kTeal,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.landscape_rounded, '히말라야산맥\n인도판 + 유라시아판'), (Icons.terrain_rounded, '안데스산맥\n해양판이 섭입')])],
      ask: '히말라야산맥 부근에서는 지진은 일어나는데 화산 활동은 거의 없어요. 왜 그럴까요?',
      reply: '대륙판끼리 충돌해서 섭입이 거의 없어요',
      confirm: '정답! 두 대륙판은 밀도가 비슷해 **섭입하지 않고 충돌**해요. 그래서 마그마가 잘 만들어지지 않아 화산이 거의 없어요.',
      confirmShort: '대륙판끼리 **충돌** → 섭입 · 마그마 거의 없음',
      summary: '발산 · 수렴 · 보존 — 지진 깊이와 화산으로 구별',
    ),
  ],
  steps: [
    StepSpec(title: '판 경계와 지각 변동 자료', kind: '지역 특징 표', icon: Icons.table_chart_rounded, hint: '지형 · 지진 깊이 · 화산 활동을 함께 읽어 각 지역의 판 경계를 판단해요.', dialogue: [
      dataExplain(
        [_regionTable(_perms[0], hi: const {1}, names: true)],
        explain: '판 경계를 판단하는 일은 탐정이 단서를 모으는 것과 같아요. 첫 번째 단서는 **지진 깊이**예요. 차가운 판이 다른 판 밑으로 비스듬히 들어가면 그 판을 따라 깊은 곳(300 km 이상)까지 지진이 생기니, 깊은 지진은 **섭입대**(수렴형)의 신호예요. 두 번째 단서는 **화산**이에요. 판이 벌어지는 **발산형**이나 판이 녹는 **섭입형**에서 마그마가 생겨요. 세 번째로 지진은 얕고 화산이 없으면 판이 옆으로 스쳐 가는 **보존형**이에요. 단, 대륙판끼리 부딪히는 **충돌형**도 화산이 거의 없으니 높은 산맥이 있는지 함께 봐야 해요.',
        explainShort: '깊은 지진 → **섭입(수렴형)**. 화산 O → 발산 · 섭입. 얕은 지진 · 화산 X → **보존형**',
        key: ['깊은 지진 = 섭입하는 판', '화산 없음 = 충돌 산맥 또는 변환 단층'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_regionTable(_perms[0], hi: const {2, 3}, names: true)],
        ask: '표에서 화산 활동이 거의 없는 두 지역 C, D 는 각각 어떤 경계일까요?',
        askShort: '화산이 거의 없는 C, D 의 경계는?',
        opts: [
          q('C 보존형 · D 보존형', 'C 는 지진이 **중간 깊이**까지 있고 높은 산맥이 있어요. 판이 스쳐 가기만 하면 산맥이 높이 솟지 않아요.', s: 'C 는 높은 **산맥** → 충돌'),
          q('C 수렴형(충돌) · D 보존형', '정답! C 는 중간 깊이 지진 + 높은 산맥이라 **충돌형 수렴 경계**, D 는 얕은 지진만 있는 **보존형**이에요. 화산이 없다고 모두 보존형은 아니에요.', ok: true, s: '정답! C **충돌** · D **보존**'),
          q('C 발산형 · D 수렴형(충돌)', '발산형은 마그마가 올라와 **화산 활동이 활발**해요. 화산이 거의 없는 C 는 발산형일 수 없어요.', s: '발산형은 화산이 **활발**해요'),
          q('C 수렴형(섭입) · D 발산형', '섭입형은 판이 녹아 화산이 많이 생기고, 발산형도 화산이 활발해요. 두 지역 모두 화산이 거의 없다는 단서와 맞지 않아요.', s: '섭입 · 발산은 화산 **활발**'),
        ],
      ),
    ], rule: rule([R('q', 0, 4), R('k', 0, 5)], {'q': 1, 'k': 0}, (p) {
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
      return pi(
        stem: '표는 판 경계 부근 지역 A ~ D 의 특징이다. **$ask** 에 해당하는 지역만을 있는 대로 고른 것은?',
        q: [_regionTable(perm)],
        sol: [_regionTable(perm, hi: rows, names: true)],
        correct: idx,
        choices: choices,
        unit: '',
        bubble: '**지진 깊이 → 화산 → 지형** 순서로 단서를 모아요.',
        steps: ['각 지역 경계: ${[for (var i = 0; i < 4; i++) '${'ABCD'[i]} ${_regions[perm[i]].$4}'].join(' · ')}', '조건에 맞는 지역 = ${[for (final i in rows) 'ABCD'[i]].join(', ')}', '정답 = **${choices[idx]}**  → 정답'],
        trap: set.contains(2) || set.contains(3) ? '화산이 없다고 모두 보존형은 아니에요. **충돌형 수렴 경계**도 화산이 거의 없어요.' : '지형 이름보다 **지진 깊이**와 **화산 활동**을 근거로 판단해요.',
      );
    })),
    StepSpec(title: '해령으로부터 거리와 해양 지각 연령', kind: '거리-연령 그래프', icon: Icons.show_chart_rounded, hint: '해령에서 멀어질수록 지각이 오래된다는 원리로, 거리 ÷ 연령으로 판의 이동 속도를 구해요.', dialogue: [
      dataExplain(
        [_age(400, 20, sol: true)],
        explain: '해령은 바다 밑의 공장 컨베이어 벨트 같아요. 해령에서 마그마가 굳어 새 지각이 생기고, 양쪽으로 조금씩 밀려나요. 그래서 해령에서 **멀수록 더 먼저 만들어진**, 즉 오래된 지각이에요. 같은 속도로 밀려나면 거리와 연령이 비례하니 그래프는 원점을 지나는 **직선**이고, 그 **기울기**(거리 ÷ 연령)가 판의 이동 속도예요. 2000만 년 동안 400 km 이동했으니 100만 년에 20 km 이고, 1년으로 바꾸면 20 km ÷ 100만 = 20 mm = **2 cm/년** 이에요. "100만 년에 10 km = 1 cm/년" 을 기억하면 단위 바꾸기가 쉬워요.',
        explainShort: '멀수록 오래된 지각. 400 km ÷ 2000만 년 → 100만 년에 20 km = **2 cm/년**',
        key: ['이동 속도 = 거리 ÷ 연령', '100만 년에 10 km = 1 cm/년'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_age(400, 20, sol: true)],
        ask: '해령 양쪽의 두 판이 각각 2 cm/년 으로 멀어진다면, **두 판 사이**는 1년에 몇 cm 씩 벌어질까요?',
        askShort: '양쪽 판이 각각 2 cm/년 → 두 판 사이는?',
        opts: [
          q('1 cm/년', '1 cm/년 은 한쪽 속도를 반으로 나눈 값이에요. 두 판이 반대로 움직이면 사이 간격은 **더해서** 벌어져요.', s: '반대 방향이면 **더해요**'),
          q('2 cm/년', '2 cm/년 은 **한쪽 판**의 속도예요. 그래프 기울기로 구한 값이 바로 이것이고, 두 판 사이는 양쪽을 합쳐야 해요.', s: '2 는 **한쪽** 속도예요'),
          q('4 cm/년', '정답! 서로 반대로 2 cm/년 씩 움직이니 두 판 사이는 2 + 2 = 4 cm/년 씩 벌어져요. 문제에서 **한쪽**인지 **양쪽**인지 꼭 확인해요.', ok: true, s: '정답! 2 + 2 = **4 cm/년**'),
          q('20 cm/년', '20 은 100만 년에 20 **km** 라는 값이에요. km 를 cm 로, 100만 년을 1년으로 함께 바꿔야 해요.', s: '단위 변환을 빠뜨렸어요'),
        ],
      ),
    ], rule: rule([R('v', 1, 6), R('t', 10, 40, 10), R('both', 0, 1)], {'v': 2, 't': 20, 'both': 0}, (p) {
      final v = p['v']!, t = p['t']!, both = p['both'] == 1, d = v * 10 * t;
      final ans = both ? 2 * v : v;
      return pi(
        stem: '그래프는 어떤 해령에서 한쪽 방향으로의 거리에 따른 해양 지각의 연령이다. 해령 양쪽의 판이 같은 속도로 멀어질 때, ${both ? '**해령 양쪽의 두 판이 서로 멀어지는 속도**' : '**한쪽 판의 이동 속도**'}는?',
        q: [_age(d, t)],
        sol: [_age(d, t, sol: true)],
        correct: ans,
        wrong: [both ? v : 2 * v, v * 10, ans + 1, ans + 2],
        fill: 1,
        unit: 'cm/년',
        bubble: '그래프 한 점을 골라 **거리 ÷ 연령**을 구하고 cm/년 으로 바꿔요.',
        steps: ['${t * 100}만 년에 $d km → 100만 년에 ${v * 10} km', '100만 년에 ${v * 10} km = 1년에 ${v * 10} mm = $v cm/년', both ? '양쪽 = $v × 2 = **$ans cm/년**  → 정답' : '한쪽 판 = **$ans cm/년**  → 정답'],
        trap: both ? '$v cm/년 은 **한쪽 판**의 속도예요. 두 판 사이는 양쪽이 함께 벌어져요.' : '${v * 10} 은 mm/년 단위의 값이에요. 10 mm = 1 cm 로 바꿔요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '열점과 플룸 구조론 · 판 이동 방향 추론',
  deepHint: '고정된 열점 위를 판이 지나가며 화산섬이 줄지어 생겨요 — 지구과학Ⅰ 다음 단원 미리보기.',
  deep: [
    deepScreen(
      const [TableSpec([
        ['화산섬', 'A', 'B', 'C'],
        ['열점으로부터 거리 (km)', '0', '200', '500'],
        ['암석 연령 (백만 년)', '0', '2', '5'],
      ], colFlex: [5, 2, 2, 2], hiRows: {2: kPurple}, caption: '하와이 열도 모형 (열점은 A 아래)')],
      say: '**열점**은 맨틀 깊은 곳에서 올라오는 뜨거운 **플룸 상승류** 위에 고정되어 있어요. 판이 그 위를 지나가면 화산섬이 줄지어 생기고, 열점에서 **멀수록 오래된 섬**이에요. 그래서 오래된 섬이 놓인 방향이 **판의 이동 방향**이에요.',
      formula: [ln('판의 이동 속도 = 거리 ÷ 연령', size: 19, color: kGrey, bold: true), ln('500 km ÷ 500만 년 = 10 cm/년', size: 28, bold: true, center: true, color: dPurple)],
      check: [ln('확인  플룸 상승류 → 열점 · 플룸 하강류 → 섭입한 판이 가라앉음', size: 18), ln('판 이동 방향 = 젊은 섬 → 오래된 섬 쪽', size: 20)],
      subject: '지구과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '거리-연령 그래프 + 표 · 판의 이동과 경계',
    stem: '그래프는 해령을 중심으로 판 P(파랑) 쪽과 판 Q(주황) 쪽의 거리에 따른 해양 지각의 연령을, 표는 판 경계 부근 지역 X, Y 의 특징이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      GraphSpec(tMax: 750, vMax: 25, tStep: 150, vStep: 5, tTicks: const [150, 300, 450, 600], vTicks: const [5, 10, 15, 20], tTitle: '거리 (km)', vTitle: '연령 (백만 년)', shapes: const [GLine([(0, 0), (600, 20)], kBlue, w: 3.6), GLine([(0, 0), (400, 20)], kOrange, w: 3.6)], caption: '파랑 P · 주황 Q'),
      const TableSpec([['지역', '지진 깊이', '화산'], ['X', '70 km 이내', '활발'], ['Y', '600 km 까지', '활발']], colFlex: [2, 5, 3]),
    ],
    sol: [
      GraphSpec(tMax: 750, vMax: 25, tStep: 150, vStep: 5, grid: true, tTicks: const [150, 300, 450, 600], vTicks: const [5, 10, 15, 20], tTitle: '거리 (km)', vTitle: '연령 (백만 년)', shapes: const [GLine([(0, 0), (600, 20)], kBlue, w: 3.6), GLine([(0, 0), (400, 20)], kOrange, w: 3.6)], labels: const [GLabel(590, 17, 'P : 3 cm/년', color: dBlue, boxed: true, size: 15, anchor: Alignment.centerRight), GLabel(260, 21, 'Q : 2 cm/년', color: dOrange, boxed: true, size: 15, anchor: Alignment.centerRight)], caption: '파랑 P · 주황 Q'),
      const TableSpec([['지역', '지진 깊이', '경계'], ['X', '70 km 이내', '발산형'], ['Y', '600 km 까지', '섭입대']], colFlex: [2, 5, 3], hiRows: {2: kTeal}),
    ],
    boxes: [
      bx('해령에서 멀어질수록 해양 지각의 연령이 많아진다.', true, '두 직선 모두 거리와 함께 연령이 커져요.'),
      bx('판 Q 의 이동 속도는 3 cm/년 이다.', false, 'Q 는 2000만 년에 400 km → **2 cm/년** 이에요. 3 cm/년 은 P 예요.'),
      bx('Y 에서는 해양판이 섭입한다.', true, '깊은 곳(600 km)까지 지진이 일어나는 **섭입대**예요.'),
    ],
    bubble: '그래프는 **같은 연령에서 거리**를 비교하고, 표는 **지진 깊이**로 경계를 판단해요.',
    trap: '기울기가 가파른 쪽이 빠르다고 읽으면 안 돼요. 이 그래프는 세로축이 연령이라 **완만할수록 빨라요**.',
  ),
  multi(
    title: '거리-연령 그래프 + 표 · 지점의 해양 지각 연령',
    stem: '그래프는 어떤 해령에서 거리에 따른 해양 지각의 연령이고, 표는 같은 판 위 지점 P, Q, R 의 해령으로부터 거리이다. 판이 같은 속도로 이동했을 때 **지점 Q 의 해양 지각 연령**은?',
    q: [
      _age(500, 10),
      const TableSpec([['지점', 'P', 'Q', 'R'], ['해령으로부터 거리 (km)', '250', '750', '1000']]),
    ],
    sol: [
      _age(500, 10, sol: true),
      const TableSpec([['지점', 'P', 'Q', 'R'], ['해령으로부터 거리 (km)', '250', '750', '1000'], ['연령 (만 년)', '500', '1500', '2000']], hiRows: {2: kTeal}),
    ],
    choices: const ['500만 년', '1000만 년', '1500만 년', '2000만 년', '2500만 년'],
    answer: 2,
    bubble: '그래프에서 **이동 속도**를 먼저 구하고, 표의 거리를 그 속도로 나눠요.',
    steps: ['1000만 년에 500 km → 100만 년에 50 km (5 cm/년)', 'Q : 750 km ÷ 50 km = 15 (100만 년 단위)', '연령 = **1500만 년**  → 정답'],
    trap: '1000만 년은 그래프의 점(500 km)의 연령이에요. Q 는 750 km 라 더 오래되었어요.',
  ),
];
