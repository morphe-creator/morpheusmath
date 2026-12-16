// 단원 원고: 화학Ⅰ · 원자의 세계와 주기적 성질 — UI 코드 없음, 순수 데이터
// 구성: ① 설명 우선 개념 → ② Step(주기율표 위치 → 전자 배치 · 순차 이온화 에너지 막대) → ③ 실전 → ④ 확장(유효 핵전하)
import 'kit.dart';

/// 바닥상태 전자 배치 (Z ≤ 20): [(오비탈 이름, 전자 수)]
List<(String, int)> _config(int z) {
  const order = [('1s', 2), ('2s', 2), ('2p', 6), ('3s', 2), ('3p', 6), ('4s', 2)];
  final out = <(String, int)>[];
  var left = z;
  for (final (name, cap) in order) {
    if (left <= 0) break;
    final e = left < cap ? left : cap;
    out.add((name, e));
    left -= e;
  }
  return out;
}

String _cfgText(int z) => [for (final (n, e) in _config(z)) '$n${m('^{$e}')}'].join(' ');

/// 0 = 전자가 들어 있는 오비탈 수 · 1 = 홀전자 수 · 2 = p 오비탈 전자 수
int _ask(int z, int k) {
  var orb = 0, unp = 0, pe = 0;
  for (final (n, e) in _config(z)) {
    if (n.endsWith('s')) {
      orb += 1;
      unp += e % 2;
    } else {
      orb += e < 3 ? e : 3;
      unp += e <= 3 ? e : 6 - e;
      pe += e;
    }
  }
  return [orb, unp, pe][k];
}

const _askName = ['전자가 들어 있는 오비탈 수', '홀전자 수', 'p 오비탈에 들어 있는 전자 수'];

PeriodicSpec _pt(int z, {bool sol = false}) => PeriodicSpec(marks: sol ? const {} : {z: 'X'}, hi: sol ? {z: kPurple} : const {}, caption: sol ? 'X = 원자 번호 $z' : '주기율표에서 X 의 위치');

TableSpec _cfgTable(int z, int k) => TableSpec([
      const ['구분', '값'],
      ['전자 배치', _cfgText(z)],
      [_askName[k], '${_ask(z, k)}'],
    ], colFlex: const [5, 7], hiRows: const {2: kPurple}, caption: '바닥상태 · 훈트 규칙');

/// 순차 이온화 에너지 막대 (v = 원자가 전자 수)
BarSpec _ie(int v, int base, {bool sol = false}) {
  final vals = <double>[];
  var e = base.toDouble();
  for (var i = 1; i <= 4; i++) {
    vals.add(e);
    e = i == v ? e * 6 : e * 1.8;
    e = (e / 100).roundToDouble() * 100;
  }
  final top = vals.last;
  return BarSpec([for (var i = 0; i < 4; i++) BarItem(r'$E_{' '${i + 1}' r'}$', vals[i], color: !sol || i < v ? kPurple : kOrange)], yMax: (top * 1.2 / 1000).ceilToDouble() * 1000, yStep: (top * 1.2 / 1000).ceilToDouble() * 250, yTitle: '이온화 에너지 (kJ/mol)', hi: sol ? {v} : const {}, caption: sol ? '$v 번째 → ${v + 1} 번째에서 급증' : '원소 X 의 순차 이온화 에너지');
}

final periodicUnit = UnitSpec(
  area: SciArea.chemistry,
  badge: '화학1-03',
  title: '원자의 세계와 주기적 성질',
  conceptTitle: '개념 · 전자 배치가 성질을 정해요',
  conceptHint: '오비탈과 전자 배치 규칙을 익히고, 유효 핵전하로 원자 반지름 · 이온화 에너지의 주기성을 설명해요.',
  deepLabel: '화학Ⅰ 확장',
  concept: [
    exampleScreen(
      const [IconSceneSpec([(Icons.apartment_rounded, '아파트 층 = 주 양자수'), (Icons.meeting_room_rounded, '방 = 오비탈\n한 방에 전자 2개'), (Icons.stairs_rounded, '낮은 층부터 채우기')], caption: '전자 배치는 아파트 입주와 비슷해요')],
      explain: '전자는 원자핵 주위의 **오비탈**이라는 방에 들어가요. 한 오비탈에는 전자가 **최대 2개**(서로 반대 스핀)까지 들어가고, 에너지가 **낮은 오비탈부터** 차례로 채워요(쌓음 원리). 에너지가 같은 p 오비탈 3개에는 먼저 **한 개씩** 나눠 들어간 뒤 짝을 지어요(훈트 규칙). 이 규칙만 알면 원자 번호로 전자 배치를 쓸 수 있어요.',
      explainShort: '한 오비탈에 **최대 2개**, 낮은 에너지부터, p 오비탈은 **한 개씩 먼저**(훈트 규칙).',
      say: '질소(원자 번호 7)의 2p 오비탈 3개에 전자 3개가 들어갈 때, 홀전자는 몇 개일까요?',
      sayShort: '질소 2p 오비탈의 전자 3개 → 홀전자 수는?',
      reply: '하나씩 나눠 들어가니 3개예요',
      then: '맞아요! 이제 오비탈의 종류와 주기적 성질을 정리해 볼게요.',
    ),
    learnScreen(
      more: true,
      const [TableSpec([
        ['오비탈', '모양', '개수', '최대 전자'],
        ['s', '구형', '1', '2'],
        ['p', '아령형', '3', '6'],
      ], colFlex: [3, 6, 2, 3], caption: '오비탈과 쌓음 원리')],
      intro: '채우는 순서 1s → 2s → 2p → 3s → 3p → 4s 예요.',
      points: ['**파울리 배타 원리** : 한 오비탈에 전자 최대 2개, 스핀 반대', '**쌓음 원리** : 에너지가 낮은 오비탈부터 채워요', '**훈트 규칙** : 같은 에너지 오비탈에 홀전자가 최대가 되게', '원자가 전자 수 = 족의 끝자리(1, 2, 13~17족), 18족은 0'],
      tone: kPurple,
    ),
    learnScreen(
      const [TableSpec([
        ['성질', '같은 주기 (→)', '같은 족 (↓)'],
        ['유효 핵전하', '증가', '조금 증가'],
        ['원자 반지름', '감소', '증가'],
        ['제1 이온화 에너지', '대체로 증가', '감소'],
        ['전기 음성도', '증가', '감소'],
      ], colFlex: [5, 4, 4], caption: '주기적 성질')],
      intro: '**유효 핵전하**와 **전자 껍질 수**가 모든 경향을 설명해요.',
      points: ['같은 주기 → 껍질 수 같고 유효 핵전하 증가 → 반지름 감소', '같은 족 ↓ → 껍질 수 증가 → 반지름 증가, 이온화 에너지 감소', '예외 : 2족 > 13족, 15족 > 16족 (제1 이온화 에너지)', '순차 이온화 에너지가 **급증**하는 곳 = 원자가 전자를 다 뗀 다음'],
      tone: kPurple,
    ),
    talkScreen(
      [_pt(11, sol: true)],
      ask: '나트륨(Na, 3주기 1족)과 염소(Cl, 3주기 17족) 중 원자 반지름이 더 큰 원소는 무엇일까요?',
      reply: '껍질 수가 같고 핵전하가 작은 Na 가 더 커요',
      confirm: '정답! 같은 주기에서는 오른쪽으로 갈수록 **유효 핵전하가 커져** 전자를 더 세게 당기므로 반지름이 작아져요.',
      summary: '쌓음 원리 · 파울리 · 훈트 · 유효 핵전하 → 주기성',
    ),
  ],
  steps: [
    StepSpec(title: '주기율표 위치로 전자 배치 쓰기', kind: '주기율표', icon: Icons.grid_view_rounded, hint: '주기 = 전자 껍질 수, 족 = 원자가 전자 수. 이것으로 전자 배치를 쓰고 홀전자 · 오비탈을 세요.', dialogue: [
      dataExplain(
        [_pt(8, sol: true), _cfgTable(8, 1)],
        explain: '주기율표의 위치는 전자 배치의 **주소**예요. 몇 주기인지가 전자가 들어간 껍질 수이고, 족은 가장 바깥 껍질의 전자 수를 알려 줘요. 산소(2주기 16족, 원자 번호 8)는 1s에 2개, 2s에 2개를 채우고 남은 4개가 2p 로 가요. 2p 오비탈 3개에 훈트 규칙대로 먼저 **하나씩** 3개를 넣고, 남은 1개가 첫 번째 방에서 짝을 지어요. 그래서 2p 에는 짝지은 방 1개와 **홀전자 2개**가 있고, 전자가 들어 있는 오비탈은 1s, 2s, 2p 3개를 합쳐 **5개**예요. 배치를 쓴 뒤 방을 하나씩 세면 실수가 줄어요.',
        explainShort: '주기 = 껍질 수, 족 = 원자가 전자. O : 1s${m('^{2}')} 2s${m('^{2}')} 2p${m('^{4}')} → 홀전자 **2**, 오비탈 **5개**.',
        key: ['한 방 2개 · 낮은 곳부터 · p 는 하나씩 먼저', 'p 전자 4개 → 홀전자 2개'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_pt(8, sol: true), _cfgTable(8, 1)],
        ask: '산소 바로 오른쪽의 **플루오린**(원자 번호 9)은 홀전자가 몇 개일까요?',
        askShort: '플루오린(원자 번호 9)의 홀전자 수는?',
        opts: [
          q('1개', '정답! F 은 2p 에 전자 5개가 들어가요. 3개가 하나씩 들어간 뒤 2개가 더 짝을 지으니, 짝 없는 전자는 **1개**만 남아요. p 전자가 3개를 넘으면 홀전자는 6 − (p 전자 수) 예요.', ok: true),
          q('2개', '2개는 산소의 홀전자 수예요. 전자가 하나 더 들어오면 홀전자 하나가 **짝을 지어** 줄어들어요.', s: '산소의 값이에요'),
          q('3개', '3개는 질소(2p 3개)처럼 p 오비탈에 하나씩만 들어간 경우예요. F 은 p 전자가 5개라 이미 짝을 지었어요.', s: '질소의 경우예요'),
          q('5개', '5개는 2p 의 **전체 전자 수**예요. 홀전자는 짝을 이루지 못한 전자만 세요.', s: 'p 전자 수 ≠ 홀전자 수'),
        ],
      ),
    ], rule: rule([R('z', 3, 20), R('k', 0, 2)], {'z': 7, 'k': 0}, valid: (p) => _ask(p['z']!, p['k']!) >= 1, (p) {
      final z = p['z']!, k = p['k']!, ans = _ask(z, k);
      final others = [for (var j = 0; j < 3; j++) if (j != k) _ask(z, j)];
      return pi(
        stem: '그림은 주기율표의 일부에 원소 X 의 위치를 나타낸 것이다. X 의 바닥상태 전자 배치에서 **${_askName[k]}** 는?',
        q: [_pt(z)],
        sol: [_pt(z, sol: true), _cfgTable(z, k)],
        correct: ans,
        wrong: [...others, ans + 1, ans + 2],
        fill: 1,
        min: 1,
        max: 20,
        unit: '',
        bubble: '위치로 **원자 번호 $z** 를 알아낸 뒤, 낮은 오비탈부터 전자를 채워요.',
        steps: ['X = 원자 번호 $z', '전자 배치 : ${_cfgText(z)}', '${_askName[k]} = **$ans**  → 정답'],
        trap: k == 1 ? 'p 오비탈은 전자가 **하나씩 먼저** 들어가요. p 전자가 4개 이상이면 짝을 지어 홀전자가 줄어요.' : k == 0 ? 'p 오비탈은 3개예요. 전자가 들어 있는 **방의 개수**를 세요(전자 수가 아니에요).' : 's 오비탈 전자는 빼고 **p 오비탈 전자만** 세요.',
      );
    })),
    StepSpec(title: '순차 이온화 에너지와 원자가 전자', kind: '이온화 에너지 막대', icon: Icons.bar_chart_rounded, hint: '이온화 에너지가 급증하기 직전까지 뗀 전자 수 = 원자가 전자 수.', dialogue: [
      dataExplain(
        [_ie(2, 700, sol: true)],
        explain: '양파 껍질을 벗기는 장면을 떠올려 보세요. 바깥 껍질은 잘 벗겨지지만 안쪽 껍질은 훨씬 단단해요. 전자를 하나씩 떼어 낼 때 필요한 에너지가 **순차 이온화 에너지**인데, 전자를 뗄수록 남은 전자를 당기는 힘이 커져서 조금씩 증가해요. 그러다 바깥 껍질 전자(원자가 전자)를 다 떼고 **안쪽 껍질**의 전자를 떼려는 순간 에너지가 **급증**해요. 그래프에서 ${m('E_{2}')} 에서 ${m('E_{3}')} 으로 갈 때 크게 뛰었으니 바깥 껍질 전자는 **2개**, 즉 2족 원소예요. 급증 "직전" 까지 뗀 전자의 수를 세면 돼요.',
        explainShort: '바깥 전자를 다 떼면 안쪽 껍질 → **급증**. ${m('E_{2}')} → ${m('E_{3}')} 급증 → 원자가 전자 **2개**(2족).',
        key: [r'$E_{n} \to E_{n+1}$ 급증 → 원자가 전자 n 개'],
        tone: kPurple,
        keyColor: dPurple,
      ),
      dataCheck(
        [_ie(2, 700, sol: true)],
        ask: '이 원소가 **3주기** 원소라면 원자 번호는 얼마일까요?',
        askShort: '이 원소(2족)가 3주기라면 원자 번호는?',
        opts: [
          q('2', '2 는 원자가 전자 수예요. 원자 번호는 **모든 전자 수**(= 양성자 수)예요.', s: '2 는 원자가 전자 수예요'),
          q('4', '4 는 2주기 2족인 베릴륨이에요. 3주기라면 껍질이 하나 더 있어요.', s: '2주기 2족(Be)이에요'),
          q('12', '정답! 3주기 2족이니 1, 2 주기의 10개(2 + 8)를 채운 뒤 3s 에 2개 → 10 + 2 = 12, 마그네슘이에요. 전자 배치 1s${m('^{2}')} 2s${m('^{2}')} 2p${m('^{6}')} 3s${m('^{2}')} 이에요.', ok: true),
          q('20', '20 은 4주기 2족인 칼슘이에요. 주기 수 = 전자 껍질 수라서 3주기는 껍질 3개예요.', s: '4주기 2족(Ca)이에요'),
        ],
      ),
    ], rule: rule([R('v', 1, 3), R('per', 2, 3), R('base', 500, 800, 100), R('k', 0, 1)], {'v': 1, 'per': 3, 'base': 500, 'k': 0}, (p) {
      final v = p['v']!, per = p['per']!, base = p['base']!, k = p['k']!;
      final z = per == 2 ? 2 + v : 10 + v;
      final ans = k == 0 ? v : z;
      return pi(
        stem: '그래프는 $per주기 원소 X 의 순차 이온화 에너지를 나타낸 것이다. X 의 **${k == 0 ? '원자가 전자 수' : '원자 번호'}** 는?',
        q: [_ie(v, base)],
        sol: [_ie(v, base, sol: true)],
        correct: ans,
        wrong: k == 0 ? [v + 1, v - 1, 4, 2] : [per == 2 ? 10 + v : 2 + v, z + 1, v, z - 1],
        fill: 1,
        min: 1,
        max: k == 0 ? 8 : 20,
        unit: '',
        bubble: '막대가 **급증**하는 자리를 찾아요. 그 직전까지 뗀 전자 수가 원자가 전자예요.',
        steps: ['${m('E_{$v}')} → ${m('E_{${v + 1}}')} 에서 급증 → 원자가 전자 $v개 ($v족${v == 3 ? '이 아닌 13족' : ''})', k == 0 ? '바깥 껍질 전자 = $v개' : '$per주기 → 안쪽 껍질 전자 ${per == 2 ? 2 : 10}개 + $v', '${k == 0 ? '원자가 전자 수' : '원자 번호'} = **$ans**  → 정답'],
        trap: '막대가 계속 커지는 것은 당연해요. 몇 배로 **확 뛰는** 자리만 원자가 전자의 경계예요.',
      );
    })),
  ],
  mock: _mock,
  practiceTool: const [ActionS('연습장', icon: Icons.edit_rounded, size: 19)],
  deepTitle: '유효 핵전하와 가려막기',
  deepHint: '안쪽 전자가 핵전하를 가려서, 바깥 전자가 느끼는 핵전하는 실제보다 작아요.',
  deep: [
    deepScreen(
      const [BarSpec([BarItem('Li', 1.3, color: kPurple), BarItem('Be', 1.9, color: kPurple), BarItem('B', 2.4, color: kPurple), BarItem('C', 3.1, color: kPurple), BarItem('N', 3.8, color: kPurple), BarItem('O', 4.5, color: kPurple), BarItem('F', 5.1, color: kPurple)], yMax: 6, yStep: 1, yTitle: '원자가 전자의 유효 핵전하', caption: '2주기 : 오른쪽으로 갈수록 증가', hi: {6})],
      say: '바깥 전자는 핵의 양전하를 그대로 느끼지 못해요. 안쪽 전자가 핵을 **가려 주기** 때문이에요. 이렇게 실제로 느끼는 핵전하가 **유효 핵전하**이고, 같은 주기에서 오른쪽으로 갈수록 커져서 원자 반지름이 작아지고 이온화 에너지가 커져요.',
      formula: [ln('유효 핵전하', size: 19, color: kGrey, bold: true), ln(r'$Z_{eff} = Z - \sigma$', size: 30, bold: true, center: true, color: dPurple), ln('(σ = 가려막기 상수)', size: 19, center: true, color: kGrey)],
      check: [ln('확인  Li → F : 유효 핵전하 ↑ → 반지름 ↓', size: 19)],
      subject: '화학Ⅰ',
    ),
  ],
);

// ───────── 실전(학력평가형) ─────────
final _mock = [
  combo(
    title: '반지름 표 · 원자와 이온의 크기',
    stem: '표는 원소 A ~ D 의 원자 반지름과 이온 반지름이다. A ~ D 는 각각 O, F, Na, Mg 중 하나이다. 이에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
    q: const [
      TableSpec([['원소', 'A', 'B', 'C', 'D'], ['원자 반지름 (pm)', '186', '160', '73', '71'], ['이온 반지름 (pm)', '102', '72', '140', '133']], colFlex: [6, 3, 3, 3, 3]),
    ],
    sol: const [
      TableSpec([['원소', 'A', 'B', 'C', 'D'], ['원자 반지름 (pm)', '186', '160', '73', '71'], ['이온 반지름 (pm)', '102', '72', '140', '133'], ['정체', 'Na', 'Mg', 'O', 'F']], colFlex: [6, 3, 3, 3, 3], hiRows: {3: kPurple}),
    ],
    boxes: [
      bx('A 와 B 는 금속 원소이다.', true, '이온이 되며 반지름이 **작아지는** 것은 전자를 잃는 금속(Na, Mg)이에요.'),
      bx('C 의 이온은 원자보다 전자 껍질 수가 많다.', false, '${ion('O', '2-')} 은 전자를 얻어도 껍질 수는 **같아요**. 전자 사이 반발이 커져 반지름만 커져요.'),
      bx('제1 이온화 에너지는 D 가 C 보다 크다.', true, '같은 2주기에서 F(17족)가 O(16족)보다 유효 핵전하가 커서 이온화 에너지가 커요.'),
    ],
    bubble: '이온이 되며 **작아지면 금속(양이온)**, **커지면 비금속(음이온)** 이에요.',
    trap: '음이온이 커지는 이유는 껍질이 늘어서가 아니라 **전자 사이 반발**이 커져서예요.',
  ),
  multi(
    title: '주기율표 + 표 · 홀전자 수의 합',
    stem: '그림은 주기율표의 일부에 원소 X, Y 의 위치를, 표는 전자 배치 규칙을 나타낸 것이다. **X 와 Y 의 바닥상태 홀전자 수의 합**은?',
    q: const [
      PeriodicSpec(marks: {7: 'X', 16: 'Y'}),
      TableSpec([['규칙', '내용'], ['쌓음 원리', '낮은 에너지부터'], ['훈트 규칙', '홀전자 최대']], colFlex: [2, 3]),
    ],
    sol: [
      const PeriodicSpec(hi: {7: kPurple, 16: kOrange}, caption: 'X = N, Y = S'),
      TableSpec([['원소', '전자 배치', '홀전자'], ['X (N)', _cfgText(7), '3'], ['Y (S)', _cfgText(16), '2']], colFlex: const [2, 6, 2], hiRows: const {1: kPurple, 2: kOrange}, dense: true),
    ],
    choices: const ['2', '3', '4', '5', '6'],
    answer: 3,
    bubble: '위치로 원자 번호를 알아내고, **p 오비탈 전자 수**로 홀전자를 세요.',
    steps: ['X = 질소 (2p 전자 3개 → 홀전자 3)', 'Y = 황 (3p 전자 4개 → 홀전자 2)', '합 = 3 + 2 = **5**  → 정답'],
    trap: 'p 전자가 4개면 홀전자는 4가 아니라 **2개**예요. 3개를 하나씩 채운 뒤 짝을 지어요.',
  ),
];
