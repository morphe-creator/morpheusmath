// 과학 3 · (19) 운동과 에너지 (9과19-01~04) — 순수 데이터
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g3u19_math/g3u19_math.dart';

const _fal = StudyImage('assets/images/mid_science/v2/msci_g3u19_fall.webp', '떨어지는 사과, 공기 속에서 떨어지는 깃털과 동전, 빗면 위 수레');
const _swi = StudyImage('assets/images/mid_science/v2/msci_g3u19_swing.webp', '높은 곳의 롤러코스터, 그네 타는 아이, 진자 장난감');
const _hi = Color(0xFF2F6FDE);

/// 9.8 × n 을 소수 첫째 자리까지 정확한 값으로 (부동소수 오차 방지)
num _g(int n) => num.parse((98 * n / 10).toStringAsFixed(1));

// Step 1: 자유 낙하하는 공의 속력 (1초마다 측정)
List<List<String>> _fallRows(int t, {bool answer = false}) => [
      ['시간 (초)', '0', '1', '2', '3', '$t'],
      ['속력 (초속 m)', '0', '9.8', '19.6', '29.4', answer ? '${_g(t)}' : '?'],
    ];

// Step 2: 출발하는 수레의 시간-속력 그래프 (속력이 일정하게 증가)
GraphSpec _vtGraph(int a, {int? at}) => GraphSpec(
      tMax: 10,
      vMax: 40,
      tStep: 1,
      vStep: 4,
      xTitle: '시간 (초)',
      yTitle: '속력 (초속 m)',
      shapes: [
        GLine([(0, 0), (10, (10 * a).toDouble())], const Color(0xFF2F6FDE)),
        GDots([for (var t = 0; t <= 10; t += 2) (t.toDouble(), (a * t).toDouble())], const Color(0xFF1D4FA8)),
        if (at != null) GLine([(at.toDouble(), 0), (at.toDouble(), (a * at).toDouble())], const Color(0xFFD9262B), w: 2, dashed: true),
      ],
      labels: at == null ? const [] : [GLabel(at.toDouble(), (a * at).toDouble(), '넓이 = 이동 거리', color: const Color(0xFFD9262B), anchor: Alignment.bottomRight)],
      caption: '정지해 있던 수레가 출발한 뒤의 속력',
    );

// Step 3: 높이 20 m에서 떨어뜨린 공의 위치 에너지 (공기 저항 무시)
const _hs = [20, 15, 10, 5];
const _pts = ['A (20 m)', 'B (15 m)', 'C (10 m)', 'D (5 m)'];
BarSpec _peBars(int m, {Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 4; i++) BarItem(_pts[i], (98 * m * _hs[i] ~/ 10).toDouble())],
      yMax: m == 1 ? 200 : 400,
      yStep: m == 1 ? 40 : 80,
      yTitle: '위치 에너지 (J)',
      hi: hi,
      caption: '질량 $m kg인 공이 각 높이에서 가지는 위치 에너지',
    );

final g3u19 = UnitSpec(
  area: SciArea.physics,
  badge: '중과 (19)',
  book: '과학 3',
  title: '운동과 에너지',
  standards: const ['9과19-01', '9과19-02', '9과19-03', '9과19-04'],
  study: const [
    StudyScreen(image: _swi, tag: StudyTag.example, headline: '롤러코스터는 엔진 없이 어떻게 달릴까요?', steps: [
      '롤러코스터는 처음 높이 끌어 올린 뒤에는 엔진 없이 오르내려요.',
      '내려갈수록 빨라지고, 올라갈수록 느려져요.',
      '높이와 속력 사이에는 어떤 관계가 있을까요?',
    ]),
    StudyScreen(image: _fal, tag: StudyTag.principle, headline: '운동을 **그래프**로 나타내기', steps: [
      '**등속 운동**: 일정한 속력으로 움직이면 같은 시간마다 이동한 거리가 같아요. 가로축이 시간, 세로축이 누적 이동 거리인 그래프는 기울기가 일정한 직선이에요.',
      '속력이 일정하게 증가하는 운동은 시간-속력 그래프가 기울어진 직선이에요.',
      '시간-속력 그래프 아래의 **넓이** = 이동 거리',
    ], terms: ['속력', '등속 운동', '시간-속력 그래프']),
    StudyScreen(image: _fal, tag: StudyTag.principle, headline: '**자유 낙하** 운동', steps: [
      '**자유 낙하**: 공기 저항 없이 중력만 받아 떨어지는 운동',
      '1초마다 속력이 초속 9.8 m씩 일정하게 빨라져요.',
      '질량과 관계없이 같은 높이에서 동시에 떨어뜨리면 동시에 떨어져요 (진공 속 깃털과 동전).',
    ], terms: ['자유 낙하', '중력']),
    StudyScreen(image: _fal, tag: StudyTag.term, headline: '**일**과 **위치 에너지** · **운동 에너지**', steps: [
      '**일**(J) = 힘(N) × 힘의 방향으로 이동한 거리(m)',
      '**위치 에너지**(J) = 9.8 × 질량(kg) × 높이(m) — 중력에 대해 한 일만큼 저장돼요.',
      '**운동 에너지**(J) = 0.5 × 질량 × 속력 × 속력 — 떨어지며 중력이 한 일만큼 늘어요.',
    ], terms: ['일', '줄(J)', '위치 에너지', '운동 에너지']),
    StudyScreen(image: _swi, tag: StudyTag.principle, headline: '**역학적 에너지 보존**', steps: [
      '**역학적 에너지** = 위치 에너지 + 운동 에너지',
      '마찰이 없으면 높이가 낮아진 만큼 위치 에너지가 운동 에너지로 바뀌고, 합은 일정해요.',
      '그네 · 진자는 가장 낮은 곳에서 가장 빠르고, 양 끝에서 잠깐 멈춰요.',
    ], terms: ['역학적 에너지', '역학적 에너지 보존']),
  ],
  dialogue: const [
    DialogueTurn(image: _fal, ask: '공기 저항이 없을 때 쇠공과 탁구공을 같은 높이에서 떨어뜨리면?', choices: ['쇠공이 먼저 떨어져요', '동시에 떨어져요', '탁구공이 먼저 떨어져요'], correct: 1,
        hints: {0: '자유 낙하는 질량과 관계없어요.', 2: '가벼워도 먼저 떨어지지 않아요.'}, right: '맞아요! 자유 낙하에서는 질량과 관계없이 **동시에** 떨어져요.'),
    DialogueTurn(image: _fal, ask: '자유 낙하하는 물체의 속력은 1초마다 얼마씩 빨라질까요?', choices: ['초속 1 m', '초속 9.8 m', '초속 98 m'], correct: 1,
        hints: {0: '훨씬 빠르게 늘어나요.', 2: '10배 큰 값이에요.'}, right: '정답! 1초마다 **초속 9.8 m**씩 일정하게 빨라져요.'),
    DialogueTurn(image: _fal, ask: '가방을 들고 수평으로 10 m 걸을 때 가방을 든 힘이 한 일은?', choices: ['0', '10 J', '98 J'], correct: 0,
        hints: {1: '힘의 방향(위)과 이동 방향(옆)이 달라요.', 2: '들어 올리지 않았어요.'}, right: '맞아요! 힘의 방향으로 움직이지 않았으니 과학에서 한 일은 **0**이에요.'),
    DialogueTurn(image: _swi, ask: '질량 2 kg인 물체를 5 m 들어 올리면 위치 에너지는?', choices: ['10 J', '49 J', '98 J'], correct: 2,
        hints: {0: '9.8을 곱하는 것을 잊었어요.', 1: '질량 2 kg도 곱해요.'}, right: '정답! 9.8 × 2 × 5 = **98 J**'),
    DialogueTurn(image: _swi, ask: '그네가 가장 빠른 곳은?', choices: ['가장 높은 곳', '가장 낮은 곳'], correct: 1,
        hints: {0: '가장 높은 곳에서는 잠깐 멈춰요.'}, right: '맞아요! 위치 에너지가 모두 운동 에너지로 바뀐 **가장 낮은 곳**이에요.'),
  ],
  steps: [
    StepSpec(
      title: '자유 낙하하는 공의 속력',
      kind: '표 자료 · 자유 낙하',
      icon: Icons.table_chart_rounded,
      hint: '자유 낙하에서 속력은 1초마다 초속 9.8 m씩 일정하게 증가해요.',
      talks: [
        DataTalk(
          lead: '표의 속력을 1초 간격으로 비교하면 0 → 9.8 → 19.6 → 29.4로, 매초 **9.8씩 똑같이** 늘어요. 중력이 쉬지 않고 같은 크기로 당기기 때문이에요.',
          materials: [TableSpec(_fallRows(4))],
          ask: '1초마다 늘어나는 속력은?',
          choices: const ['초속 4.9 m', '초속 9.8 m', '초속 19.6 m'],
          correct: 1,
          hints: const {0: '0초 → 1초 사이에 9.8 늘었어요.', 2: '19.6은 2초 뒤의 속력이에요.'},
          explain: '9.8 − 0 = 19.6 − 9.8 = **9.8** — 늘어나는 양이 일정해요.',
          keyPoint: '자유 낙하: 1초마다 속력이 초속 9.8 m씩 증가',
        ),
        DataTalk(
          lead: '속력이 매초 같은 만큼 늘어나니, 몇 초 뒤의 속력은 9.8 × 시간으로 바로 구할 수 있어요.',
          materials: [TableSpec(_fallRows(4), hiRows: {1: _hi})],
          ask: '떨어진 지 4초 뒤 공의 속력은?',
          choices: const ['초속 29.4 m', '초속 39.2 m', '초속 49 m'],
          correct: 1,
          hints: const {0: '29.4는 3초 뒤예요.', 2: '49는 5초 뒤예요.'},
          explain: '9.8 × 4 = **초속 39.2 m**',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('t', [4, 5, 6, 7, 8]), ParamRange('q', [0, 1])],
        defaults: const {'t': 5, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final t = p['t']!, q = p['q']!;
          final ans = q == 0 ? _g(t) : _g(t - 2);
          return PracticeInstance(
            stem: q == 0
                ? '표는 자유 낙하하는 공의 시간에 따른 속력이다. 떨어진 지 **$t초** 뒤 공의 속력은 초속 몇 m인가? (공기 저항 무시)'
                : '표는 자유 낙하하는 공의 시간에 따른 속력이다. 2초 뒤부터 **$t초** 뒤까지 속력은 초속 몇 m 증가하는가? (공기 저항 무시)',
            questionMaterials: [TableSpec(_fallRows(t))],
            solutionMaterials: [TableSpec(_fallRows(t, answer: true), hiRows: {1: _hi}, caption: '해설: 1초마다 9.8씩 증가')],
            correct: ans,
            distractors: q == 0 ? [_g(t - 1), _g(t + 1), _g(t - 2), _g(t + 2)] : [_g(t), _g(t - 1), _g(t - 3), _g(t + 1)],
            fillStep: 9.8,
            unit: '',
            solution: q == 0
                ? [const SolStep('1초마다 초속 9.8 m씩 증가'), SolStep('9.8 × $t = **초속 $ans m**')]
                : [SolStep('2초 → $t초: ${t - 2}초 동안'), SolStep('9.8 × ${t - 2} = **초속 $ans m** 증가')],
            trap: q == 0 ? '표의 마지막 값(3초)에서 멈추지 말고 시간에 비례해 늘려요.' : '$t초 뒤의 속력 자체가 아니라 **늘어난 양**을 물었어요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '시간-속력 그래프와 이동 거리',
      kind: '선그래프 · 운동 그래프',
      icon: Icons.show_chart_rounded,
      hint: '시간-속력 그래프의 기울기 = 1초마다 늘어나는 속력, 그래프 아래 넓이 = 이동 거리',
      talks: [
        DataTalk(
          lead: '정지해 있던 수레가 출발하면 속력이 일정하게 늘어나 그래프가 원점에서 시작하는 직선이 돼요. 기울기가 클수록 더 빨리 빨라지는 거예요.',
          materials: [_vtGraph(2)],
          ask: '이 수레의 속력은 1초마다 얼마씩 늘어날까요?',
          choices: const ['초속 1 m', '초속 2 m', '초속 4 m'],
          correct: 1,
          hints: const {0: '2초 뒤 속력이 초속 4 m예요.', 2: '4는 2초 뒤의 속력이에요.'},
          explain: '2초에 4, 4초에 8 → 1초마다 **초속 2 m**씩 증가',
        ),
        DataTalk(
          lead: '시간-속력 그래프에서 그래프 아래 넓이는 (속력 × 시간), 즉 **이동 거리**예요. 속력이 일정하게 늘면 넓이는 삼각형이에요.',
          materials: [_vtGraph(2, at: 6)],
          ask: '출발 후 6초 동안 이동한 거리는?',
          choices: const ['12 m', '36 m', '72 m'],
          correct: 1,
          hints: const {0: '12는 6초 뒤의 속력이에요.', 2: '삼각형이니 2로 나눠요.'},
          explain: '삼각형 넓이 = 6 × 12 ÷ 2 = **36 m**',
          keyPoint: '시간-속력 그래프 아래 넓이 = 이동 거리',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('a', [2, 3, 4]), ParamRange('t', [4, 6, 8]), ParamRange('q', [0, 1])],
        defaults: const {'a': 3, 't': 6, 'q': 1},
        valid: (p) => true,
        build: (p) {
          final a = p['a']!, t = p['t']!, q = p['q']!, v = a * t, d = a * t * t ~/ 2;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 정지해 있던 수레가 출발한 뒤의 시간-속력 그래프이다. 출발 후 **$t초** 뒤 수레의 속력은 초속 몇 m인가?'
                : '그래프는 정지해 있던 수레가 출발한 뒤의 시간-속력 그래프이다. 출발 후 **$t초** 동안 수레가 이동한 거리는 몇 m인가?',
            questionMaterials: [_vtGraph(a)],
            solutionMaterials: [_vtGraph(a, at: t)],
            correct: q == 0 ? v : d,
            distractors: q == 0 ? [a, v ~/ 2, a * (t + 1)] : [v, v * t, d ~/ 2],
            fillStep: q == 0 ? a : t,
            unit: q == 0 ? '' : 'm',
            solution: q == 0
                ? [SolStep('1초마다 초속 $a m씩 증가'), SolStep('$a × $t = **초속 $v m**')]
                : [SolStep('$t초 뒤 속력: 초속 $v m'), SolStep('넓이(삼각형) = $t × $v ÷ 2 = **$d m**')],
            trap: q == 1 ? '속력 × 시간을 그대로 쓰면 직사각형 — 삼각형이므로 2로 나눠요.' : '기울기(1초마다 늘어나는 속력)와 속력 자체를 구별해요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '역학적 에너지 보존',
      kind: '막대그래프 · 에너지 전환',
      icon: Icons.bar_chart_rounded,
      hint: '줄어든 위치 에너지 = 늘어난 운동 에너지 (역학적 에너지 보존)',
      talks: [
        DataTalk(
          lead: '높이 20 m에서 공을 놓으면 떨어지면서 높이가 낮아져요. 막대처럼 위치 에너지는 높이에 **비례**해서 줄어들어요.',
          materials: [_peBars(1)],
          ask: '공이 A에서 C까지 떨어지는 동안 줄어든 위치 에너지는?',
          choices: const ['98 J', '147 J', '196 J'],
          correct: 0,
          hints: const {1: '147은 B의 위치 에너지예요.', 2: '196은 A의 위치 에너지예요.'},
          explain: '196 − 98 = **98 J** 줄었어요.',
        ),
        DataTalk(
          lead: '공기 저항이 없으면 줄어든 위치 에너지가 사라지지 않고 모두 **운동 에너지**로 바뀌어요. 그래서 위치 에너지 + 운동 에너지는 언제나 처음과 같아요.',
          materials: [_peBars(1, hi: {0, 2})],
          ask: 'C 지점에서 공의 운동 에너지는?',
          choices: const ['0', '98 J', '196 J'],
          correct: 1,
          hints: const {0: '떨어지며 빨라졌으니 운동 에너지가 있어요.', 2: '196은 바닥에 닿기 직전의 운동 에너지예요.'},
          explain: '줄어든 위치 에너지 98 J = C의 운동 에너지 **98 J** (합은 196 J로 일정)',
          keyPoint: '역학적 에너지 = 위치 에너지 + 운동 에너지 = 일정',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('m', [1, 2]), ParamRange('s', [0, 1]), ParamRange('x', [1, 2, 3]), ParamRange('q', [0, 1])],
        defaults: const {'m': 1, 's': 0, 'x': 2, 'q': 0},
        valid: (p) => p['x']! > p['s']! && (p['q'] == 0 || p['s'] == 0),
        build: (p) {
          final m = p['m']!, s = p['s']!, x = p['x']!, q = p['q']!;
          final pe = [for (final h in _hs) 98 * m * h ~/ 10];
          final ke = pe[s] - pe[x];
          final ans = q == 0 ? ke : pe[s];
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 질량 $m kg인 공의 높이별 위치 에너지이다. 공을 **${_pts[s].substring(0, 1)}**에서 가만히 놓았을 때 **${_pts[x].substring(0, 1)}**를 지나는 순간 공의 운동 에너지는 몇 J인가? (공기 저항 무시)'
                : '그래프는 질량 $m kg인 공의 높이별 위치 에너지이다. 공을 A에서 가만히 놓았을 때 **${_pts[x].substring(0, 1)}**를 지나는 순간 공의 역학적 에너지는 몇 J인가? (공기 저항 무시)',
            questionMaterials: [_peBars(m)],
            solutionMaterials: [_peBars(m, hi: {s, x})],
            correct: ans,
            distractors: q == 0 ? [pe[x], pe[s], pe[x] + ke ~/ 2] : [pe[x], ke, pe[s] + pe[x]],
            fillStep: 49 * m,
            unit: 'J',
            solution: q == 0
                ? [SolStep('${_pts[s].substring(0, 1)}: ${pe[s]} J → ${_pts[x].substring(0, 1)}: ${pe[x]} J'), SolStep('줄어든 위치 에너지 = 늘어난 운동 에너지 = ${pe[s]} − ${pe[x]} = **$ke J**')]
                : [SolStep('역학적 에너지는 처음(A)과 같아요: A에서 운동 에너지 0'), SolStep('위치 에너지 + 운동 에너지 = **${pe[0]} J** (어디서나 일정)')],
            trap: q == 0 ? '그 지점의 위치 에너지(${pe[x]} J)를 운동 에너지로 착각하지 않기.' : '그 지점의 위치 에너지만 답하지 말고 운동 에너지까지 더한 합을 생각해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '떨어지는 공의 에너지',
      guide: '질량 2 kg인 공을 높이 10 m에서 놓았어요. 공의 높이를 바꿔 보며 두 에너지 막대를 비교해 봐요.',
      varLabel: '공의 높이',
      unit: 'm',
      min: 0,
      max: 10,
      step: 1,
      zones: const [
        LabZone('바닥 직전', 0, 1, Color(0xFF8DB8E8), '위치 에너지가 거의 모두 운동 에너지로 바뀌어 가장 빨라요.'),
        LabZone('떨어지는 중', 1, 9, Color(0xFFBFD5F2), '내려갈수록 위치 에너지는 줄고 운동 에너지는 늘어요. 합은 196 J로 일정!'),
        LabZone('출발점 근처', 9, 10.01, Color(0xFFE3ECF8), '위치 에너지가 가장 크고 아직 느려요. 10 m에서는 운동 에너지가 0!'),
      ],
      readouts: [
        LabReadout('위치 에너지', 'J', (x) => 19.6 * x, 196),
        LabReadout('운동 에너지', 'J', (x) => 196 - 19.6 * x, 196),
      ],
      missions: [
        LabMission('두 에너지가 같아지는 높이 찾기', (x, s) => x.round() == 5),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '과학에서 말하는 일 분류 놀이',
      guide: '행동 카드를 골라 과학적으로 일을 한 경우와 하지 않은 경우로 나눠 봐요!',
      bins: ['일을 함', '일이 0'],
      items: [
        SortItem('상자 들어 올리기', 0, '위로 힘을 주고 위로 움직였어요.'),
        SortItem('수레 밀기', 0, '민 방향으로 수레가 움직였어요.'),
        SortItem('계단 오르기', 0, '중력을 이기며 높이 올라갔어요.'),
        SortItem('공 던지기', 0, '힘을 준 방향으로 공이 움직였어요.'),
        SortItem('벽 밀기', 1, '힘을 줘도 벽이 움직이지 않았어요.'),
        SortItem('가방 들고 서 있기', 1, '이동 거리가 0이에요.'),
        SortItem('들고 수평 이동', 1, '힘(위)과 이동 방향(옆)이 수직이에요.'),
        SortItem('곰곰이 생각하기', 1, '물체에 힘을 주어 움직이지 않았어요.'),
      ],
    ),
  ],
  deepTitle: '물리학 맛보기 · 뉴턴 운동 법칙',
  deep: const [
    DeepScreen(
      image: _swi,
      headline: '고등 **물리학**에서는 힘과 운동의 관계를 **뉴턴 운동 법칙**으로 정리해요.',
      cards: [
        ('가속도 법칙', '물체에 작용하는 알짜힘 = 질량 × 가속도 — 같은 힘이면 무거울수록 덜 빨라져요.'),
        ('에너지 보존', '마찰이 있으면 역학적 에너지 일부가 열에너지로 바뀌지만, 전체 에너지는 보존돼요.'),
      ],
      ask: '같은 힘으로 질량이 2배인 물체를 밀면 가속도는?',
      choices: ['2분의 1', '그대로', '2배'],
      correct: 0,
      answerNote: '맞아요! 가속도는 질량에 반비례해 **2분의 1**이 돼요.',
    ),
  ],
  mathStyle: g3u19MathStyle,
);
