// 단원 원고: 지구과학Ⅰ · 대기와 해양의 변화 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(기단 · 전선 · 온대 저기압 · 태풍, 해수의 성질) → ② Step(깊이–수온 그래프 · 염류 조성 표) → ③ 실전 → ④ 확장(심층 순환)
import 'kit.dart';

/// 깊이–수온 : 표층 ts, 혼합층 md (m), 수온 약층 두께 th (m), 심해 4 °C
GraphSpec _profile(int ts, int md, int th, {bool sol = false, int? md2}) => GraphSpec(
      tMax: 600,
      vMax: 32,
      tStep: 50,
      vStep: 4,
      grid: sol,
      tTicks: [md.toDouble(), (md + th).toDouble(), if (md2 != null) md2.toDouble()],
      vTicks: [4, ts.toDouble()],
      vTitle: '수온 (°C)',
      tTitle: '깊이 (m)',
      shapes: [
        GLine([(0, ts.toDouble()), (md.toDouble(), ts.toDouble()), ((md + th).toDouble(), 4), (600, 4)], kTeal, w: 3.6),
        if (md2 != null) GLine([(0, ts - 6.0), (md2.toDouble(), ts - 6.0), ((md2 + th).toDouble(), 4), (600, 4)], kBlue, w: 3.6),
        if (sol) GLine([(md.toDouble(), 0), (md.toDouble(), ts.toDouble())], kOrange, w: 1.8, dashed: true),
        if (sol) GLine([((md + th).toDouble(), 0), ((md + th).toDouble(), 4)], kOrange, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(md / 2, ts + 2.5, '혼합층', color: kOrange, boxed: true, size: 13), GLabel(md + th / 2, (ts + 4) / 2 + 3, '수온 약층', color: kRed, boxed: true, size: 13, anchor: Alignment.centerLeft)] : const [],
      caption: md2 == null ? '어느 해역의 깊이에 따른 수온 (가로 = 깊이)' : '청록 = 여름, 파랑 = 겨울',
    );

/// 염류 조성 : 기준 해수 A 의 염분 base (NaCl 80 %, MgCl2 10 %, 기타 10 %)
TableSpec _salt(int base, {int? sb, String? askB, bool sol = false, int? hiRow}) => TableSpec([
      ['염류', '해수 A (g)', if (sb != null) '해수 B (g)'],
      [chem('NaCl'), '${base * 8 ~/ 10}', if (sb != null) (askB == 'n' && !sol ? '?' : '${sb * 8 ~/ 10}')],
      [chem(r'MgCl_{2}'), '${base ~/ 10}', if (sb != null) (askB == 'm' && !sol ? '?' : '${sb ~/ 10}')],
      ['기타', '${base ~/ 10}', if (sb != null) '${sb ~/ 10}'],
      ['염분 (psu)', '$base', if (sb != null) (askB == 's' && !sol ? '?' : '$sb')],
    ], colFlex: sb != null ? const [4, 3, 3] : const [4, 3], hiRows: sol && hiRow != null ? {hiRow: kTeal} : const {}, caption: '해수 1 kg 에 녹아 있는 염류');

BarSpec _saltBar({bool sol = false}) => BarSpec([
      BarItem(chem('NaCl'), 80, color: kTeal),
      BarItem(chem(r'MgCl_{2}'), 10, color: kTeal),
      BarItem('기타', 10, color: kTeal),
    ], yMax: 100, yStep: 20, yTitle: '염류 중 비율 (%)', hi: sol ? const {0} : const {}, caption: '어느 바다에서나 같은 비율 (염분비 일정)');

final atmoOceanUnit = UnitSpec(
  area: SciArea.earth,
  badge: '지구1-03',
  title: '대기와 해양의 변화',
  conceptTitle: '개념 · 날씨와 바다의 층',
  conceptHint: '기단 · 전선 · 저기압이 날씨를 바꾸고, 바닷물은 수온과 염분에 따라 층을 이루며 순환해요.',
  deepLabel: '지구과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.air_rounded, '찬 공기 · 따뜻한 공기\n만나는 곳 = 전선'), (Icons.cyclone_rounded, '태풍\n열대 바다의 열 엔진'), (Icons.pool_rounded, '여름 수영장\n위는 따뜻, 아래는 차가움')], caption: '대기와 해양의 경계면')],
      explain: '여름 수영장에 들어가면 위쪽 물은 따뜻한데 발끝은 차갑죠. 햇빛이 표면만 데우고 **바람이 위쪽만 섞어서** 생기는 현상이에요. 바다도 똑같이 바람이 섞는 **혼합층**, 수온이 급히 떨어지는 **수온 약층**, 차갑고 일정한 **심해층**으로 나뉘어요. 대기에서도 성질이 다른 공기 덩어리(기단)가 만나는 경계, 곧 **전선**에서 구름과 비가 생겨요. 결국 날씨와 바다는 모두 **경계면**에서 변화가 일어나요.',
      explainShort: '바다 = 혼합층 · **수온 약층** · 심해층. 대기 = 기단이 만나는 **전선**에서 날씨 변화.',
      say: '바람이 강한 날이 많은 겨울에는 바다의 혼합층이 두꺼워질까요, 얇아질까요?',
      sayShort: '바람이 강한 겨울, 혼합층 두께는?',
      reply: '더 깊이 섞이니까 두꺼워져요',
      then: '정확해요! 먼저 날씨를 바꾸는 저기압부터 볼게요.',
    ),
    learnScreen(
      more: true,
      [const TableSpec([['구분', '온대 저기압', '태풍'], ['발생', '중위도', '열대 해상'], ['에너지원', '기온 차', '수증기 응결열'], ['전선', '있음', '없음']], colFlex: [3, 4, 5], caption: '두 저기압의 비교')],
      intro: '북반구 저기압은 **시계 반대 방향**으로 바람이 불어 들어가요.',
      points: ['한랭 전선 : 좁은 지역 소나기, 통과 후 기온 ↓', '온난 전선 : 넓은 지역 지속적인 비', '태풍 진행 방향 **오른쪽** = 위험 반원 (풍향 시계 방향 변화)', '태풍은 상륙하면 수증기 공급이 끊겨 약해져요'],
      tone: kTeal,
    ),
    learnScreen(
      [_profile(24, 100, 200, sol: true), _saltBar(sol: true)],
      intro: '해수는 수온에 따라 **세 층**으로 나뉘고, 염류의 비율은 어디서나 같아요.',
      points: ['혼합층 : 바람이 강할수록 **두꺼움**', '수온 약층 : 깊이에 따라 수온 급감, 매우 안정', '염분 = 해수 1 kg 속 염류의 g 수 (psu)', '**염분비 일정의 법칙** : 염분이 달라도 염류의 비율은 같음'],
      tone: kTeal,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.wb_sunny_rounded, '증발 많은 아열대'), (Icons.water_drop_rounded, '강물 흘러드는 연안')], caption: '염분이 높은 곳은?')],
      ask: '증발이 많은 아열대 바다와 큰 강이 흘러드는 연안 중 어디의 염분이 더 높을까요?',
      reply: '물이 증발해 염류가 남는 아열대 바다예요',
      confirm: '정답! 증발은 물만 빼 가니 염분이 **높아지고**, 강물이나 비는 물을 더해 염분을 **낮춰요**. 그래서 염분은 (증발량 − 강수량)이 클수록 높아요.',
      summary: '혼합층 · 수온 약층 · 심해층 · 염분비 일정',
    ),
  ],
  steps: [
    StepSpec(title: '해수의 층상 구조', kind: '깊이–수온 그래프', icon: Icons.water_rounded, hint: '수온이 일정한 구간 = 혼합층, 급히 떨어지는 구간 = 수온 약층이에요.', dialogue: [
      dataExplain(
        [_profile(24, 100, 200, sol: true)],
        explain: '이 그래프는 바다에 **온도계를 매단 줄을 내리며** 잰 기록이에요. 가로축이 깊이라서 오른쪽으로 갈수록 깊어져요. 0 ~ 100 m 는 수온이 24 °C 로 **일정**하니 바람이 섞어 준 혼합층이고, 두께는 **100 m** 예요. 100 ~ 300 m 에서는 수온이 24 → 4 °C 로 뚝 떨어지니 수온 약층이에요. 200 m 동안 20 °C 가 떨어졌으니 100 m 마다 **10 °C** 씩 낮아진 셈이에요. 그 아래는 4 °C 로 일정한 심해층이에요.',
        explainShort: '0~100 m 일정 = 혼합층 **100 m**. 100~300 m 에서 20 °C 하강 → 100 m 당 **10 °C**.',
        key: ['수평 구간 = 혼합층', '기울기 = 100 m 당 수온 변화'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_profile(24, 100, 200, sol: true)],
        ask: '수온 약층이 위 · 아래 물의 섞임을 막는 까닭은 무엇일까요?',
        askShort: '수온 약층이 섞임을 막는 까닭은?',
        opts: [
          q('염분이 매우 높아서', '수온 약층은 이름 그대로 **수온** 변화로 정의돼요. 염분이 원인이 아니에요.', s: '수온 변화가 핵심이에요'),
          q('위가 가볍고 아래가 무거워 안정해서', '정답! 위쪽은 따뜻해 **가볍고**, 아래쪽은 차가워 **무거워요**. 무거운 물이 아래에 있으니 뒤집히지 않는 매우 **안정한** 층이에요. 그래서 혼합층과 심해층 사이의 물질 · 열 교환을 막아요.', ok: true),
          q('바람이 가장 강해서', '바람은 **혼합층**을 섞어요. 수온 약층까지는 바람의 영향이 거의 미치지 않아요.', s: '바람은 혼합층 담당'),
          q('수온이 일정해서', '수온이 일정한 곳은 혼합층과 심해층이에요. 수온 약층은 수온이 **급변**해요.', s: '수온이 급변하는 층이에요'),
        ],
      ),
    ], rule: rule([R('ts', 20, 28, 4), R('md', 50, 150, 50), R('th', 200, 400, 200), R('a', 0, 1)], {'ts': 24, 'md': 100, 'th': 200, 'a': 1}, (p) {
      final ts = p['ts']!, md = p['md']!, th = p['th']!, a = p['a']!;
      final grad = (ts - 4) * 100 ~/ th;
      return pi(
        stem: a == 0 ? '그래프는 어느 해역의 깊이에 따른 수온이다. 이 해역의 **혼합층 두께**는?' : '그래프는 어느 해역의 깊이에 따른 수온이다. 수온 약층에서 **깊이 100 m 당 수온 감소량**은?',
        q: [_profile(ts, md, th)],
        sol: [_profile(ts, md, th, sol: true)],
        correct: a == 0 ? md : grad,
        wrong: a == 0 ? [md + th, th, md + 50] : [ts - 4, grad * 2, ts * 100 ~/ th],
        fill: a == 0 ? 50 : 1,
        min: a == 0 ? 50 : 1,
        unit: a == 0 ? 'm' : '°C',
        bubble: a == 0 ? '수온이 **변하지 않는** 구간이 끝나는 깊이를 읽어요.' : '수온 약층의 위 · 아래 수온 차를 **두께로 나누고** 100 m 를 곱해요.',
        steps: a == 0
            ? ['0 ~ $md m : 수온 $ts °C 일정', '$md m 부터 수온 감소', '혼합층 = **$md m**  → 정답']
            : ['수온 약층 : $md ~ ${md + th} m', '($ts − 4) °C ÷ $th m', '100 m 당 **$grad °C**  → 정답'],
        trap: a == 0 ? '${md + th} m 는 수온 약층이 **끝나는** 깊이예요. 혼합층은 수온이 일정한 곳까지예요.' : '${ts - 4} °C 는 수온 약층 **전체**의 변화량이에요. 100 m 당으로 나눠야 해요.',
      );
    })),
    StepSpec(title: '염분과 염분비 일정의 법칙', kind: '염류 조성 표 + 막대', icon: Icons.grain_rounded, hint: '염분이 달라도 염류 사이의 비율은 같아요. 비례식을 세워요.', dialogue: [
      dataExplain(
        [_salt(40, sb: 30, sol: true, hiRow: 1), _saltBar(sol: true)],
        explain: '염분비 일정의 법칙은 **같은 레시피로 끓인 국을 물로 묽힌** 것과 같아요. 국이 진하든 묽든 소금과 간장의 비율은 그대로죠. 해수 A 는 염분 40 psu 이고 그중 ${chem('NaCl')} 이 32 g, 곧 **80 %** 예요. 해수 B 는 염분이 30 psu 로 더 묽지만 비율은 같으니 ${chem('NaCl')} 은 30 × 0.8 = **24 g** 이에요. 막대처럼 염류의 **비율**은 어느 바다에서나 같고, 달라지는 건 전체 **양(염분)** 뿐이에요.',
        explainShort: 'NaCl 비율 80 % 는 그대로 → 염분 30 psu 인 B 의 NaCl = **24 g**.',
        key: ['염류 비율은 어디서나 같음', '염분이 다르면 양만 비례해서 달라짐'],
        tone: kTeal,
        keyColor: dTeal,
      ),
      dataCheck(
        [_salt(40, sb: 30, sol: true, hiRow: 1), _saltBar(sol: true)],
        ask: '해수 B 에 같은 양의 **민물**을 섞어 염분을 절반으로 만들면, ${chem(r'MgCl_{2}')} 의 비율은 몇 % 일까요?',
        askShort: '민물을 섞어 묽히면 ${chem(r'MgCl_{2}')} 의 비율은?',
        opts: [
          q('5 %', '5 % 는 비율까지 절반으로 줄었다고 본 값이에요. 민물은 모든 염류를 **똑같이** 묽혀요.', s: '모든 염류가 똑같이 묽어져요'),
          q('10 %', '정답! 민물을 섞으면 모든 염류의 양이 **같은 비율로** 줄어 각 염류의 비율은 그대로예요. ${chem(r'MgCl_{2}')} 는 여전히 **10 %** 예요. 이것이 염분비 일정의 법칙이에요.', ok: true),
          q('15 %', '15 % 는 비율이 늘어난 값이에요. 민물에는 염류가 없으니 어떤 염류의 비율도 **늘지 않아요**.', s: '비율은 늘지 않아요'),
          q('20 %', '20 % 는 비율을 2배로 본 값이에요. 비율은 물을 섞어도 **변하지 않아요**.', s: '비율은 그대로예요'),
        ],
      ),
    ], rule: rule([R('base', 40, 50, 10), R('sb', 10, 60, 10), R('a', 0, 2)], {'base': 40, 'sb': 30, 'a': 0}, valid: (p) => p['sb'] != p['base'], (p) {
      final base = p['base']!, sb = p['sb']!, a = p['a']!;
      final key = ['n', 'm', 's'][a];
      final ans = [sb * 8 ~/ 10, sb ~/ 10, sb][a];
      final name = ['${chem('NaCl')} 의 양', '${chem(r'MgCl_{2}')} 의 양', '염분'][a];
      return pi(
        stem: '표는 해수 A, B 각 1 kg 에 녹아 있는 염류의 양이다. 해수 B 의 **$name**은? (염분비 일정의 법칙이 성립한다.)',
        q: [_salt(base, sb: sb, askB: key)],
        sol: [_salt(base, sb: sb, askB: key, sol: true, hiRow: [1, 2, 4][a]), _saltBar(sol: true)],
        correct: ans,
        wrong: a == 2 ? [base, ans + 10, ans * 8 ~/ 10] : [a == 0 ? base * 8 ~/ 10 : base ~/ 10, ans + (a == 0 ? 4 : 1), a == 0 ? sb : sb * 8 ~/ 10],
        fill: a == 1 ? 1 : 2,
        unit: a == 2 ? 'psu' : 'g',
        bubble: '해수 A 에서 각 염류의 **비율**을 구하고, 해수 B 에도 같은 비율을 적용해요.',
        steps: a == 2
            ? ['A : ${chem('NaCl')} 은 염분의 80 %', 'B : ${sb * 8 ~/ 10} ÷ 0.8', 'B 염분 = **$sb psu**  → 정답']
            : ['A : ${a == 0 ? chem('NaCl') : chem(r'MgCl_{2}')} 비율 = ${a == 0 ? 80 : 10} %', '$sb × ${a == 0 ? '0.8' : '0.1'}', 'B = **$ans g**  → 정답'],
        trap: '해수 A 의 값을 그대로 쓰면 안 돼요. 염분이 다르니 **양**은 달라지고, 비율만 같아요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '심층 순환',
  deepHint: '차갑고 짠 물이 가라앉아 전 세계 바다를 천천히 도는 거대한 컨베이어 벨트예요.',
  deep: [
    deepScreen(
      const [FlowSpec([FlowNode('그린란드 부근', sub: '냉각 · 결빙 → 염분 ↑', icon: Icons.ac_unit_rounded), FlowNode('침강', sub: '밀도 큰 북대서양 심층수', icon: Icons.south_rounded), FlowNode('전 세계 순환', sub: '약 1000 년 주기', icon: Icons.sync_rounded)], edges: ['밀도 ↑', '심층 이동'], title: '열염 순환')],
      say: '극지방에서 바닷물이 얼면 염류는 얼음에 들어가지 못하고 남은 물이 **더 짜고 차가워져** 무거워져요. 이 물이 가라앉아 심층 순환을 일으키고, 저위도의 열을 고위도로 나르는 표층 순환과 이어져 지구의 기후를 조절해요.',
      formula: [ln('해수의 밀도', size: 19, color: kGrey, bold: true), ln('수온 ↓ · 염분 ↑ → 밀도 ↑', size: 26, bold: true, center: true, color: dTeal)],
      check: [ln('확인  빙하가 녹아 민물이 늘면 침강이 약해져요', size: 19)],
      tone: kTeal,
      subject: '지구과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '태풍 관측 표 · 위험 반원',
    stem: '표는 태풍이 지나가는 동안 어느 관측소에서 측정한 풍향과 기압이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: [
      const TableSpec([['시각', '풍향', '기압 (hPa)'], ['0시', '북동', '990'], ['6시', '동', '975'], ['12시', '남동', '960'], ['18시', '남', '985']], colFlex: [2, 2, 3]),
    ],
    sol: [
      const TableSpec([['시각', '풍향', '기압 (hPa)'], ['0시', '북동', '990'], ['6시', '동', '975'], ['12시', '남동', '960'], ['18시', '남', '985']], colFlex: [2, 2, 3], hiRows: {3: kTeal}),
      const FlowSpec([FlowNode('북동'), FlowNode('동'), FlowNode('남동'), FlowNode('남')], edges: ['', '', ''], hi: {3}, notes: ['풍향 시계 방향 = 위험 반원']),
    ],
    boxes: [
      bx('관측소는 태풍의 위험 반원에 있었다.', true, '풍향이 북동 → 동 → 남동 → 남으로 **시계 방향** 변화 → 진행 방향 오른쪽(위험 반원)이에요.'),
      bx('태풍의 중심에 가장 가까웠던 시각은 12시 무렵이다.', true, '기압이 가장 **낮은** 12시 무렵에 중심과 가장 가까웠어요.'),
      bx('태풍의 에너지원은 찬 공기와 따뜻한 공기의 온도 차이다.', false, '태풍의 에너지원은 **수증기의 응결열**이에요. 기온 차는 온대 저기압이에요.'),
    ],
    bubble: '풍향이 **시계 방향**으로 바뀌면 위험 반원, 기압이 최저일 때 중심에 가장 가까워요.',
    trap: '온대 저기압과 태풍의 에너지원을 섞지 않도록 해요.',
  ),
  multi(
    title: '그래프 + 표 · 계절별 혼합층',
    stem: '그래프는 어느 해역의 여름(청록)과 겨울(파랑) 깊이별 수온이고, 표는 두 계절의 바람이다. **겨울 혼합층은 여름보다 몇 m 두꺼운가?**',
    q: [
      _profile(26, 50, 200, md2: 150),
      const TableSpec([['계절', '평균 풍속'], ['여름', '약함'], ['겨울', '강함']], colFlex: [1, 1]),
    ],
    sol: [
      _profile(26, 50, 200, md2: 150, sol: true),
      const TableSpec([['계절', '평균 풍속', '혼합층'], ['여름', '약함', '50 m'], ['겨울', '강함', '150 m']], colFlex: [1, 1, 1], hiRows: {2: kBlue}),
    ],
    choices: const ['50 m', '100 m', '150 m', '200 m', '250 m'],
    answer: 1,
    bubble: '두 곡선에서 수온이 **일정한 구간이 끝나는 깊이**를 각각 읽어요.',
    steps: ['여름 혼합층 = 50 m', '겨울 혼합층 = 150 m', '150 − 50 = **100 m**  → 정답'],
    trap: '150 m 는 겨울 혼합층의 **두께 자체**예요. 문제는 두 계절의 차이를 물어요.',
  ),
];
