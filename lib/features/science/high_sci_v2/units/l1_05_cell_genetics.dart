// 단원 원고: 생명과학Ⅰ · 세포 주기와 유전 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념(염색체 · 세포 주기 · 멘델 유전) → ② Step(DNA 상대량별 세포 수 막대 · 교배 표) → ③ 실전 → ④ 확장(돌연변이)
import 'kit.dart';

/// DNA 상대량별 세포 수 (전체 100) : g1 = 1, s = 1~2, g2m = 2
BarSpec _dna(int g1, int s, {bool sol = false, Set<int> hi = const {}}) => BarSpec([
      BarItem(sol ? '1 (G1기)' : '1', g1.toDouble(), color: kGreen),
      BarItem(sol ? '1~2 (S기)' : '1~2', s.toDouble(), color: kGreen),
      BarItem(sol ? '2 (G2기 · M기)' : '2', (100 - g1 - s).toDouble(), color: kGreen),
    ], yMax: 70, yStep: 10, yTitle: '세포 수 (개)', hi: sol ? hi : const {}, caption: '세포 100개의 DNA 상대량 (가로 = DNA 상대량)');

TableSpec _cyc(int t, int g1, int s, {bool sol = false}) => TableSpec([
      ['시기', '세포 수', if (sol) '걸리는 시간'],
      ['G1기', '$g1', if (sol) '${t * g1 ~/ 100} 시간'],
      ['S기', '$s', if (sol) '${t * s ~/ 100} 시간'],
      ['G2기 · M기', '${100 - g1 - s}', if (sol) '${t * (100 - g1 - s) ~/ 100} 시간'],
    ], colFlex: sol ? const [4, 3, 4] : const [4, 3], hiRows: sol ? const {1: kGreen, 2: kGreen, 3: kGreen} : const {}, caption: '세포 주기 $t 시간 · 세포 수 ∝ 걸리는 시간');

/// 교배 : 유전자별 교배 종류 0 = AA × aa (우성 1), 1 = Aa × aa (1/2), 2 = Aa × Aa (3/4)
const _cross = [('AA', 'aa'), ('Aa', 'aa'), ('Aa', 'Aa')];
const _domNum = [4, 2, 3]; // 우성 표현형 확률 × 4

TableSpec _parents(int c1, int c2, {bool sol = false}) {
  final (a1, a2) = _cross[c1];
  final (b1, b2) = _cross[c2];
  return TableSpec([
    ['어버이', '유전자형', if (sol) '자손 우성 비율'],
    ['아버지', '$a1${b1.replaceAll('A', 'B').replaceAll('a', 'b')}', if (sol) '첫째 형질 ${_domNum[c1]}/4'],
    ['어머니', '$a2${b2.replaceAll('A', 'B').replaceAll('a', 'b')}', if (sol) '둘째 형질 ${_domNum[c2]}/4'],
  ], colFlex: sol ? const [3, 3, 5] : const [3, 3], hiRows: sol ? const {1: kGreen, 2: kGreen} : const {}, caption: 'A 와 B 는 서로 다른 염색체 · 완전 우성');
}

final cellGeneticsUnit = UnitSpec(
  area: SciArea.life,
  badge: '생명1-05',
  title: '세포 주기와 유전',
  conceptTitle: '개념 · 세포 분열과 유전',
  conceptHint: '세포 주기 동안 DNA 양이 어떻게 변하는지, 그리고 유전자가 자손에게 어떤 비율로 전해지는지 익혀요.',
  deepLabel: '생명과학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.content_copy_rounded, '복사기\n원본을 똑같이 복제'), (Icons.call_split_rounded, '반으로 나누기\n두 세포가 하나씩'), (Icons.casino_rounded, '동전 던지기\n어버이에게서 하나씩')], caption: '복제 → 분배 → 무작위 조합')],
      explain: '세포 분열은 **책을 통째로 복사해 두 사람에게 한 권씩 나눠 주는** 일과 같아요. 먼저 S기에 DNA 를 복제해 양이 **2배**가 되고, M기에 둘로 나뉘어 각 딸세포는 원래와 같은 양을 가져요. 그래서 DNA 상대량으로 세포 주기의 시기를 알 수 있어요. 한편 자손은 아버지와 어머니에게서 유전자를 하나씩 받는데, 어느 쪽을 받을지는 **동전 던지기**처럼 확률로 정해져요.',
      explainShort: 'S기 복제(DNA 2배) → M기 분배(원래 양). 자손은 어버이에게서 유전자를 **하나씩, 확률로** 받아요.',
      say: '분열을 막 끝낸 딸세포의 DNA 양은 분열 직전 세포의 몇 배일까요?',
      sayShort: '딸세포 DNA 는 분열 직전의 몇 배?',
      reply: '절반이에요. 복제한 것을 둘로 나눴으니까요',
      then: '맞아요! 이 변화를 막대그래프로 읽는 법부터 배워요.',
    ),
    learnScreen(
      more: true,
      [_dna(50, 20, sol: true)],
      intro: '세포 주기 = **간기**(G1 → S → G2) + **분열기**(M).',
      points: ['G1기 : 세포 생장, DNA 상대량 1', 'S기 : **DNA 복제**, 1 → 2 로 증가 중', 'G2기 · M기 : DNA 상대량 2', '많이 관찰되는 시기일수록 그 시기가 **오래** 걸려요'],
      tone: kGreen,
    ),
    learnScreen(
      [_parents(1, 2, sol: true)],
      intro: '서로 다른 염색체의 유전자는 **독립적으로** 전해져요.',
      points: ['Aa × aa → 우성 : 열성 = 1 : 1', 'Aa × Aa → 우성 : 열성 = 3 : 1', '두 형질이 독립이면 확률을 **곱해요**', '기대 자손 수 = 전체 자손 수 × 확률'],
      tone: kGreen,
    ),
    talkScreen(
      const [IconSceneSpec([(Icons.man_rounded, 'Aa'), (Icons.woman_rounded, 'Aa')], caption: '열성 자손이 나올 확률?')],
      ask: 'Aa 인 부모 사이에서 열성(aa) 자손이 태어날 확률은 얼마일까요?',
      reply: '각각 a 를 줄 확률 1/2 × 1/2 = 1/4 이에요',
      confirm: '정답! 아버지와 어머니가 **각각 독립적으로** a 를 줄 확률을 곱해 1/4 이에요. 그래서 우성 : 열성 = 3 : 1 이 돼요.',
      summary: 'S기 복제 · 세포 수 ∝ 시간 · 독립 형질은 확률 곱',
    ),
  ],
  steps: [
    StepSpec(title: '세포 주기와 DNA 상대량', kind: 'DNA 상대량 막대 + 시기 표', icon: Icons.bar_chart_rounded, hint: '세포 수 비율 = 시간 비율. 전체 주기에 비율을 곱해요.', dialogue: [
      dataExplain(
        [_dna(50, 20, sol: true), _cyc(20, 50, 20, sol: true)],
        explain: '정지 화면 한 장으로 버스 노선을 추측한다고 해 볼게요. 어떤 정류장에 버스가 많이 서 있다면 그 정류장에 **오래 머무르는** 거예요. 세포도 마찬가지라, 사진을 찍은 순간 G1기 세포가 50개로 가장 많다면 G1기가 가장 **긴** 시기예요. 세포 주기가 20시간이면 G1기는 20 × 50/100 = **10시간**, S기는 20 × 20/100 = 4시간, G2기 · M기는 6시간이에요. 막대의 가로축은 시기가 아니라 **DNA 상대량**이라는 점을 꼭 확인하세요.',
        explainShort: '세포 수 ∝ 머무는 시간. 20시간 × 50% = G1기 **10시간**.',
        key: ['세포 수 비율 = 시간 비율', 'DNA 1 = G1, 1~2 = S, 2 = G2 · M'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_dna(50, 20, sol: true), _cyc(20, 50, 20, sol: true)],
        ask: 'S기에 DNA 복제를 막는 약물을 처리하면, 시간이 지난 뒤 어느 막대의 세포가 늘어날까요?',
        askShort: 'DNA 복제 억제 약물 → 어느 막대가 늘까?',
        opts: [
          q('DNA 상대량 1', '정답! 복제를 시작하지 못한 세포가 G1기에 **멈춰** 쌓이니 DNA 상대량 1 막대가 커져요. 세포 주기의 관문에서 걸리는 셈이에요.', ok: true),
          q('DNA 상대량 1~2', '복제가 **진행되지 못하니** S기에 들어서 DNA 가 늘고 있는 세포는 오히려 줄어요.', s: '복제가 진행되지 않아요'),
          q('DNA 상대량 2', 'DNA 상대량 2 가 되려면 복제가 끝나야 해요. 복제가 막히면 이 막대는 **줄어요**.', s: '복제가 끝나야 2 가 돼요'),
          q('모든 막대가 같다', '약물은 특정 단계만 막으니 세포는 그 앞 단계에 몰려요. 막대 높이가 **달라져요**.', s: '앞 단계에 세포가 몰려요'),
        ],
      ),
    ], rule: rule([R('t', 20, 40, 20), R('g1', 40, 60, 10), R('s', 20, 30, 10), R('a', 0, 2)], {'t': 20, 'g1': 50, 's': 20, 'a': 0}, (p) {
      final t = p['t']!, g1 = p['g1']!, s = p['s']!, a = p['a']!;
      final n = [g1, s, 100 - g1 - s][a];
      final ans = t * n ~/ 100;
      final name = ['G1기의 길이', 'S기의 길이', 'G2기와 M기를 합한 시간'][a];
      return pi(
        stem: '그래프와 표는 세포 주기가 $t 시간인 세포 100개를 DNA 상대량에 따라 센 결과이다. **$name**은?',
        q: [_dna(g1, s), _cyc(t, g1, s)],
        sol: [_dna(g1, s, sol: true, hi: {a}), _cyc(t, g1, s, sol: true)],
        correct: ans,
        wrong: [n, t - ans, ans * 2, t * (100 - n) ~/ 200],
        fill: 2,
        unit: '시간',
        bubble: '세포 수가 전체의 몇 % 인지 구해 **세포 주기 시간에 곱해요**.',
        steps: ['비율 = $n ÷ 100', '$t × $n ÷ 100', '$name = **$ans 시간**  → 정답'],
        trap: '$n 은 **세포 수**예요. 시간으로 바꾸려면 전체 주기 $t 시간에 비율을 곱해야 해요.',
      );
    })),
    StepSpec(title: '독립 유전과 자손의 비율', kind: '교배 표', icon: Icons.grid_on_rounded, hint: '형질마다 우성 비율을 따로 구해 곱하고, 자손 수를 곱해요.', dialogue: [
      dataExplain(
        [_parents(1, 2, sol: true)],
        explain: '두 형질이 독립이면 **두 개의 동전을 따로 던지는** 것과 같아요. 첫째 형질 Aa × aa 는 동전 앞면처럼 우성이 나올 확률이 1/2, 둘째 형질 Bb × Bb 는 3/4 예요. 둘 다 우성일 확률은 두 사건이 함께 일어나야 하니 **곱해서** 1/2 × 3/4 = 3/8 이에요. 자손 16마리를 얻는다면 16 × 3/8 = **6마리**가 두 형질 모두 우성일 것으로 기대해요. 표의 유전자형을 형질별로 쪼개 읽는 것이 핵심이에요.',
        explainShort: '형질별 확률 1/2 × 3/4 = 3/8 → 자손 16 × 3/8 = **6마리**.',
        key: ['독립 형질 = 확률 곱', 'Aa × Aa → 우성 3/4'],
        tone: kGreen,
        keyColor: dGreen,
      ),
      dataCheck(
        [_parents(1, 2, sol: true)],
        ask: '같은 교배에서 자손 16마리 중 **두 형질 모두 열성**(aabb)인 개체는 몇 마리로 기대될까요?',
        askShort: '자손 16마리 중 aabb 는?',
        opts: [
          q('1마리', '1마리는 두 유전자 모두 Aa × Aa 일 때(1/4 × 1/4)예요. 첫째 형질은 Aa × aa 라 열성 확률이 1/2 이에요.', s: '첫째 형질 열성은 1/2'),
          q('2마리', '정답! 열성 확률은 첫째 1/2, 둘째 1/4 이니 곱하면 1/8 이에요. 16 × 1/8 = **2마리**예요. 우성 확률을 1 에서 빼서 열성 확률을 구했어요.', ok: true),
          q('4마리', '4마리는 둘째 형질만 계산한 값(16 × 1/4)이에요. 첫째 형질 확률도 **곱해야** 해요.', s: '두 확률을 곱해요'),
          q('8마리', '8마리는 첫째 형질만 계산한 값이에요. 두 형질 모두 열성이려면 확률을 곱해야 해요.', s: '한 형질만 계산했어요'),
        ],
      ),
    ], rule: rule([R('c1', 0, 2), R('c2', 0, 2), R('a', 0, 1), R('n', 16, 32, 16)], {'c1': 1, 'c2': 2, 'a': 0, 'n': 16}, valid: (p) => p['a'] == 0 || (4 - _domNum[p['c2']!]) > 0, (p) {
      final c1 = p['c1']!, c2 = p['c2']!, a = p['a']!, n = p['n']!;
      final p1 = _domNum[c1], p2 = a == 0 ? _domNum[c2] : 4 - _domNum[c2];
      final ans = n * p1 * p2 ~/ 16;
      final what = a == 0 ? '두 형질 모두 우성' : '첫째 형질은 우성, 둘째 형질은 열성';
      return pi(
        stem: '표는 어버이의 유전자형이다. 이 어버이 사이에서 자손 $n 마리를 얻을 때 **$what** 인 개체의 기대 수는?',
        q: [_parents(c1, c2)],
        sol: [_parents(c1, c2, sol: true)],
        correct: ans,
        wrong: [n * p1 ~/ 4, n * p2 ~/ 4, ans + n ~/ 16, n - ans],
        fill: 1,
        unit: '마리',
        bubble: '형질마다 따로 확률을 구하고 **곱한 뒤** 자손 수를 곱해요.',
        steps: ['첫째 형질 우성 = $p1/4', '둘째 형질 ${a == 0 ? '우성' : '열성'} = $p2/4', '$n × $p1/4 × $p2/4 = **$ans 마리**  → 정답'],
        trap: '한 형질만 계산하면 ${n * p1 ~/ 4} 마리가 나와요. 두 확률을 **곱해야** 해요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '염색체 이상과 유전자 돌연변이',
  deepHint: '감수 분열에서 염색체가 제대로 나뉘지 않으면 염색체 수가 달라져요.',
  deep: [
    deepScreen(
      const [TableSpec([['종류', '원인', '예'], ['염색체 수 이상', '비분리', '다운 증후군 (21번 3개)'], ['염색체 구조 이상', '결실 · 중복 등', '고양이 울음 증후군'], ['유전자 돌연변이', '염기 서열 변화', '낫 모양 적혈구 빈혈증']], colFlex: [4, 4, 6], caption: '돌연변이의 종류')],
      say: '감수 분열 때 상동 염색체나 염색 분체가 **나뉘지 않으면**(비분리) 생식세포의 염색체 수가 하나 많거나 적어져요. 이 생식세포가 수정되면 다운 증후군처럼 염색체 수가 다른 자손이 태어나요. 반면 유전자 돌연변이는 염기 하나만 바뀌어도 단백질이 달라져요.',
      formula: [ln('비분리 생식세포의 염색체 수', size: 19, color: kGrey, bold: true), ln('n + 1  또는  n − 1', size: 28, bold: true, center: true, color: dGreen)],
      check: [ln('확인  핵형 분석으로는 염색체 이상만 확인할 수 있어요', size: 19)],
      tone: kGreen,
      subject: '생명과학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
GraphSpec _cellLine({bool sol = false}) => GraphSpec(
      tMax: 24,
      vMax: 3,
      tStep: 2,
      vStep: 1,
      grid: sol,
      tTicks: const [8, 14, 20],
      vTicks: const [1, 2],
      vTitle: 'DNA 상대량',
      tTitle: '시간 (시간)',
      shapes: [
        GLine(const [(0, 1), (8, 1), (14, 2), (20, 2), (20, 1), (24, 1)], kGreen, w: 3.6),
        if (sol) GLine(const [(8, 0), (8, 1)], kOrange, w: 1.8, dashed: true),
        if (sol) GLine(const [(14, 0), (14, 2)], kOrange, w: 1.8, dashed: true),
      ],
      labels: sol ? [GLabel(11, 2.5, 'S기 6시간', color: kOrange, boxed: true, size: 13)] : const [],
      caption: '세포 1개의 DNA 상대량 변화 (주기 20시간)',
    );

final _mock = [
  combo(
    title: 'DNA 상대량 막대 · 세포 주기',
    stem: '그래프는 어떤 동물의 체세포 100개를 DNA 상대량에 따라 센 결과이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은? (세포 주기 20시간)',
    q: [_dna(60, 10)],
    sol: [_dna(60, 10, sol: true, hi: const {0}), _cyc(20, 60, 10, sol: true)],
    boxes: [
      bx('DNA 상대량이 1 인 세포는 G1기 세포이다.', true, '복제 전이라 DNA 상대량이 1 인 세포는 **G1기**예요.'),
      bx('S기는 4시간 걸린다.', false, 'S기 세포는 10개(10 %)이니 20 × 0.1 = **2시간**이에요.'),
      bx('DNA 상대량이 2 인 세포 중에는 염색체가 응축된 세포가 있다.', true, 'DNA 상대량 2 에는 **M기** 세포도 포함되어 응축된 염색체가 보여요.'),
    ],
    bubble: '막대의 가로축은 **DNA 상대량**이에요. 1 = G1, 1~2 = S, 2 = G2 · M 으로 짝지어요.',
    trap: '세포 수 10 을 그대로 시간으로 읽으면 안 돼요. 비율 × 전체 시간이에요.',
  ),
  multi(
    title: '그래프 + 표 · S기 세포 수',
    stem: '그래프는 세포 1개의 DNA 상대량 변화이고, 표는 같은 세포 집단의 관찰 결과이다. 관찰한 세포 중 **S기 세포의 수**는? (세포 수는 머문 시간에 비례한다.)',
    q: [
      _cellLine(),
      const TableSpec([['항목', '값'], ['관찰한 세포 수', '200 개'], ['세포 주기', '20 시간']], colFlex: [3, 2]),
    ],
    sol: [
      _cellLine(sol: true),
      const TableSpec([['시기', '시간', '세포 수'], ['G1기', '8 시간', '80'], ['S기', '6 시간', '60'], ['G2기 · M기', '6 시간', '60']], colFlex: [3, 2, 2], hiRows: {2: kOrange}),
    ],
    choices: const ['30개', '40개', '50개', '60개', '70개'],
    answer: 3,
    bubble: 'DNA 가 **1 → 2 로 늘어나는 구간**이 S기예요. 그 길이를 그래프 눈금에서 읽어요.',
    steps: ['S기 = 8 ~ 14 시간 → 6 시간', '비율 = 6 ÷ 20 = 0.3', '200 × 0.3 = **60개**  → 정답'],
    trap: '80개는 G1기(8시간)의 세포 수예요. 그래프가 **올라가는** 구간만 S기예요.',
  ),
];
