// 과학 2 · (10) 빛과 파동 (9과10-01~04) — 순수 데이터
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../template/spec.dart';
import 'g2u10_math/g2u10_math.dart';

const _lig = StudyImage('assets/images/mid_science/v2/msci_g2u10_light.webp', '거울에 반사되는 손전등 빛, 꺾여 보이는 빨대, 빛의 삼원색');
const _snd = StudyImage('assets/images/mid_science/v2/msci_g2u10_sound.webp', '기타 · 북 · 소리굽쇠 · 스피커와 물결파');
const _hi = Color(0xFF2F6FDE);

// Step 1: 평면거울의 반사 (θ = 입사 광선과 거울 면 사이 각)
List<List<String>> _mirRows(int t, {bool answer = false}) => [
      ['측정', '광선과 거울 면 사이 각', '입사각', '반사각'],
      ['1회', '60°', '30°', '30°'],
      ['2회', '$t°', answer ? '${90 - t}°' : '?', answer ? '${90 - t}°' : '?'],
    ];

// Step 2: 줄에 생긴 파동 (한 점의 높이, 가운데 5 cm)
GraphSpec _waveGraph(int c, int a, {bool mark = false}) {
  final n = c * 24;
  return GraphSpec(
    tMax: 2,
    vMax: 10,
    tStep: 0.5,
    vStep: 1,
    xTitle: '시간 (초)',
    yTitle: '줄 위 한 점의 높이 (cm)',
    shapes: [
      GLine([for (var i = 0; i <= n; i++) (2 * i / n, 5 + a * math.sin(2 * math.pi * c * i / n))], const Color(0xFF2F6FDE), w: 3),
      if (mark) GLine([(0, 5), (2, 5)], const Color(0xFF8A8A99), w: 1.6, dashed: true),
      if (mark) GLine([(0.5 / c, 5), (0.5 / c, (5 + a).toDouble())], const Color(0xFFD9262B), w: 2.2, dashed: true),
    ],
    labels: mark ? [GLabel(0.5 / c, (5 + a).toDouble(), '진폭 $a cm · 1초에 ${c ~/ 2}번', color: const Color(0xFFD9262B), anchor: Alignment.bottomLeft)] : const [],
    caption: '줄을 흔들어 만든 파동에서 한 점의 높이 변화 (가만히 있을 때 5 cm)',
  );
}

// Step 3: 매질에 따른 소리의 속력 (1초에 가는 거리)
const _med = ['공기', '물', '철'];
const _spd = [340, 1500, 5000];
BarSpec _spdBars({Set<int> hi = const {}}) => BarSpec(
      [for (var i = 0; i < 3; i++) BarItem(_med[i], _spd[i].toDouble())],
      yMax: 6000,
      yStep: 1000,
      yTitle: '소리가 1초에 가는 거리 (m)',
      hi: hi,
      caption: '매질에 따른 소리의 속력 (어림값)',
    );

final g2u10 = UnitSpec(
  area: SciArea.physics,
  badge: '중과 (10)',
  book: '과학 2',
  title: '빛과 파동',
  standards: const ['9과10-01', '9과10-02', '9과10-03', '9과10-04'],
  study: const [
    StudyScreen(image: _lig, tag: StudyTag.example, headline: '물컵 속 빨대가 꺾여 보여요!', steps: [
      '물이 든 컵에 빨대를 꽂으면 수면에서 꺾여 보여요.',
      '거울 앞에 서면 나와 똑같은 모습이 거울 속에 보여요.',
      '빛이 어떻게 움직이길래 이런 일이 생길까요?',
    ]),
    StudyScreen(image: _lig, tag: StudyTag.principle, headline: '빛의 **반사**와 **굴절**', steps: [
      '빛은 같은 물질 안에서 곧게 나아가요(직진).',
      '**반사**: 빛이 거울 같은 면에 부딪혀 되돌아 나옴 — **입사각 = 반사각**',
      '**굴절**: 빛이 다른 물질로 들어갈 때 경계면에서 꺾임 — 빨대가 꺾여 보이는 까닭',
      '물체를 본다는 것은 물체에서 반사된 빛이 눈에 들어오는 것이에요.',
    ], terms: ['반사', '입사각', '반사각', '굴절']),
    StudyScreen(image: _lig, tag: StudyTag.term, headline: '거울과 렌즈', steps: [
      '**평면거울**: 크기가 같고 좌우가 바뀐 상이 거울 뒤 같은 거리에 생겨요.',
      '**볼록 거울**: 넓은 범위를 비춤 (도로 반사경) · **오목 거울**: 가까이서 크게 (화장 거울)',
      '**볼록 렌즈**: 빛을 모음 (돋보기) · **오목 렌즈**: 빛을 퍼뜨림 (근시 안경)',
    ], terms: ['평면거울', '볼록 거울', '오목 거울', '볼록 렌즈', '오목 렌즈']),
    StudyScreen(image: _lig, tag: StudyTag.principle, headline: '빛의 합성과 물체의 색', steps: [
      '빛의 삼원색 **빨강 · 초록 · 파랑**을 모두 합치면 흰색이 돼요.',
      '빨강 + 초록 = 노랑, 초록 + 파랑 = 청록, 빨강 + 파랑 = 자홍',
      '사과가 빨갛게 보이는 것은 빨간빛만 **반사**하기 때문이에요.',
      '스마트폰 화면은 작은 빨강 · 초록 · 파랑 점으로 모든 색을 만들어요.',
    ], terms: ['빛의 삼원색', '빛의 합성']),
    StudyScreen(image: _snd, tag: StudyTag.principle, headline: '**파동**과 소리', steps: [
      '**파동**: 진동이 주위로 퍼져 나가는 현상 — 매질은 제자리에서 진동만 해요.',
      '**진폭**이 클수록 큰 소리, **진동수**가 클수록 높은 소리',
      '**파형**이 다르면 높이 · 크기가 같아도 음색이 달라요.',
      '진동수 단위 Hz: 1초 동안 진동한 횟수 · 소리는 공기 · 물 · 철 같은 매질로 전달돼요.',
    ], terms: ['파동', '매질', '진폭', '진동수', '파형']),
  ],
  dialogue: const [
    DialogueTurn(image: _lig, ask: '거울에 입사각 30°로 빛을 비추면 반사각은?', choices: ['15°', '30°', '60°'], correct: 1,
        hints: {0: '반사각은 입사각의 절반이 아니에요.', 2: '60°는 광선과 거울 면 사이의 각이에요.'}, right: '맞아요! **입사각 = 반사각**이에요.'),
    DialogueTurn(image: _lig, ask: '물속 빨대가 꺾여 보이는 현상은?', choices: ['반사', '굴절', '직진'], correct: 1,
        hints: {0: '반사는 빛이 되돌아 나오는 거예요.', 2: '직진이면 곧게 보여야 해요.'}, right: '정답! 빛이 물에서 공기로 나올 때 꺾이는 **굴절**이에요.'),
    DialogueTurn(image: _lig, ask: '빨간빛과 초록빛을 합치면?', choices: ['노란빛', '파란빛', '검은빛'], correct: 0,
        hints: {1: '파랑은 삼원색 중 다른 하나예요.', 2: '빛은 합칠수록 밝아져요.'}, right: '맞아요! 빨강 + 초록 = **노랑**이에요.'),
    DialogueTurn(image: _snd, ask: '기타 줄을 더 세게 튕기면 달라지는 것은?', choices: ['진폭(소리의 크기)', '진동수(소리의 높이)', '파형(음색)'], correct: 0,
        hints: {1: '높이를 바꾸려면 줄의 길이나 굵기를 바꿔야 해요.', 2: '같은 기타라 음색은 그대로예요.'}, right: '정답! 세게 튕기면 **진폭**이 커져 큰 소리가 나요.'),
    DialogueTurn(image: _snd, ask: '1초에 200번 진동하는 소리의 진동수는?', choices: ['2 Hz', '20 Hz', '200 Hz'], correct: 2,
        hints: {0: '1초 동안의 진동 횟수를 그대로 써요.', 1: '200번이에요.'}, right: '맞아요! **200 Hz**예요.'),
  ],
  steps: [
    StepSpec(
      title: '평면거울의 입사각과 반사각',
      kind: '표 자료 · 반사 법칙',
      icon: Icons.table_chart_rounded,
      hint: '입사각은 법선(거울에 수직인 선)과 광선 사이의 각이라는 것에 주의해요.',
      talks: [
        DataTalk(
          lead: '빛이 거울에 부딪쳐 되돌아오는 것이 **반사**예요. 표는 입사각을 바꿔 가며 반사각을 잰 결과예요. 두 값을 비교해 봐요.',
          materials: [TableSpec(_mirRows(40))],
          ask: '1회 측정에서 입사각과 반사각은?',
          choices: const ['같아요', '반사각이 더 커요', '입사각이 더 커요'],
          correct: 0,
          hints: const {1: '표의 두 값을 비교해 봐요.', 2: '두 값이 모두 30°예요.'},
          explain: '30° = 30°, 빛이 반사될 때 **입사각과 반사각은 항상 같아요**.',
        ),
        DataTalk(
          lead: '각도는 거울 면이 아니라 거울에 **수직인 선(법선)**에서부터 재요. 그래서 거울 면과의 각을 쟀다면 90°에서 빼야 해요.',
          materials: [TableSpec(_mirRows(40), hiRows: {1: _hi})],
          ask: '입사각은 무엇과 광선 사이의 각일까요?',
          choices: const ['거울 면', '법선', '바닥'],
          correct: 1,
          hints: const {0: '광선과 거울 면 사이 각은 60°로 따로 적혀 있어요.', 2: '바닥은 관계가 없어요.'},
          explain: '입사각은 거울에 수직인 **법선**과 광선 사이의 각 → 90° − 60° = 30°',
          keyPoint: '입사각 = 90° − (광선과 거울 면 사이 각)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 기출형 · 표 해석',
        params: const [ParamRange('t', [20, 25, 35, 40, 50, 70]), ParamRange('q', [0, 1])],
        defaults: const {'t': 35, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final t = p['t']!, q = p['q']!, r = 90 - t;
          return PracticeInstance(
            stem: q == 0
                ? '표는 평면거울에 빛을 비춘 결과이다. 2회 측정에서 **반사각**은 몇 °인가?'
                : '표는 평면거울에 빛을 비춘 결과이다. 2회 측정에서 **입사 광선과 반사 광선 사이의 각**은 몇 °인가?',
            questionMaterials: [TableSpec(_mirRows(t))],
            solutionMaterials: [TableSpec(_mirRows(t, answer: true), hiRows: {2: _hi}, caption: '해설: 입사각 = 90° − 거울 면과의 각')],
            correct: q == 0 ? r : 2 * r,
            distractors: q == 0 ? [t, 2 * r, 180 - t] : [r, 2 * t, 180 - t],
            fillStep: 5,
            unit: '°',
            solution: [
              SolStep('입사각 = 90° − $t° = **$r°**'),
              SolStep('반사각 = 입사각 = **$r°**'),
              if (q == 1) SolStep('두 광선 사이 각 = 입사각 + 반사각 = **${2 * r}°**'),
            ],
            trap: '광선과 거울 면 사이 각($t°)을 입사각으로 착각하지 않기 — 기준은 법선이에요.',
          );
        },
      ),
    ),
    StepSpec(
      title: '파동 그래프 읽기',
      kind: '선그래프 · 진폭과 진동수',
      icon: Icons.show_chart_rounded,
      hint: '진폭은 가운데에서 꼭대기까지, 진동수는 1초 동안 진동한 횟수예요.',
      talks: [
        DataTalk(
          lead: '파동 그래프에서 **진폭**은 가운데(진동 중심)에서 꼭대기까지의 높이예요. 꼭대기에서 바닥까지가 아니라는 것에 주의해요.',
          materials: [_waveGraph(4, 3)],
          ask: '이 파동의 진폭은?',
          choices: const ['3 cm', '6 cm', '8 cm'],
          correct: 0,
          hints: const {1: '6 cm는 가장 낮은 곳에서 가장 높은 곳까지예요.', 2: '8 cm는 꼭대기의 높이예요. 가운데(5 cm)에서 재요.'},
          explain: '가운데 5 cm에서 꼭대기 8 cm까지 = **3 cm**. 진폭은 가운데를 기준으로 재요.',
        ),
        DataTalk(
          lead: '**진동수**는 1초 동안 진동한 횟수(Hz)예요. 전체 진동 횟수를 걸린 시간으로 나누면 돼요.',
          materials: [_waveGraph(4, 3, mark: true)],
          ask: '2초 동안 4번 진동했다면 진동수는?',
          choices: const ['2 Hz', '4 Hz', '8 Hz'],
          correct: 0,
          hints: const {1: '4번은 2초 동안의 횟수예요.', 2: '시간으로 나눠야 해요.'},
          explain: '4번 ÷ 2초 = 1초에 2번 → **2 Hz**',
          keyPoint: '진동수 = 진동 횟수 ÷ 걸린 시간(초)',
        ),
      ],
      rule: VariantRule(
        typeLabel: '자료 해석 · 그래프',
        params: const [ParamRange('c', [2, 4, 6, 8]), ParamRange('a', [2, 3, 4]), ParamRange('q', [0, 1])],
        defaults: const {'c': 6, 'a': 2, 'q': 0},
        valid: (p) => true,
        build: (p) {
          final c = p['c']!, a = p['a']!, q = p['q']!, f = c ~/ 2;
          return PracticeInstance(
            stem: q == 0 ? '그래프는 줄에 생긴 파동에서 한 점의 높이 변화이다. 이 파동의 **진동수**는 몇 Hz인가?' : '그래프는 줄에 생긴 파동에서 한 점의 높이 변화이다. 이 파동의 **진폭**은 몇 cm인가?',
            questionMaterials: [_waveGraph(c, a)],
            solutionMaterials: [_waveGraph(c, a, mark: true)],
            correct: q == 0 ? f : a,
            distractors: q == 0 ? [c, 2 * c, f + 1] : [2 * a, 5 + a, 5],
            fillStep: 1,
            unit: q == 0 ? 'Hz' : 'cm',
            solution: q == 0
                ? [SolStep('2초 동안 꼭대기가 **$c번** → $c번 진동'), SolStep('$c ÷ 2초 = **$f Hz**')]
                : [SolStep('가운데 높이 5 cm, 꼭대기 ${5 + a} cm'), SolStep('진폭 = ${5 + a} − 5 = **$a cm**')],
            trap: q == 0 ? '2초 동안의 횟수($c번)를 그대로 쓰지 않기 — 1초 동안으로 바꿔요.' : '꼭대기 높이(${5 + a} cm)나 위아래 폭(${2 * a} cm)을 진폭으로 착각하지 않기.',
          );
        },
      ),
    ),
    StepSpec(
      title: '매질에 따른 소리의 속력',
      kind: '막대그래프 · 거리 계산',
      icon: Icons.bar_chart_rounded,
      hint: '거리 = 1초에 가는 거리 × 시간, 메아리는 갔다 오므로 2로 나눠요.',
      talks: [
        DataTalk(
          lead: '막대는 매질별로 소리가 1초 동안 가는 거리예요. 소리는 입자가 **촘촘한** 매질일수록 빨리 전달돼요.',
          materials: [_spdBars()],
          ask: '소리가 가장 빨리 전달되는 매질은?',
          choices: const ['공기', '물', '철'],
          correct: 2,
          hints: const {0: '공기 막대가 가장 낮아요.', 1: '물보다 높은 막대가 있어요.'},
          explain: '소리는 고체인 **철**에서 가장 빠르고, 기체인 공기에서 가장 느려요.',
        ),
        DataTalk(
          lead: '소리가 간 거리는 **1초에 가는 거리 × 시간**이에요. 막대에서 공기 중 속력을 읽어 시간과 곱해요.',
          materials: [_spdBars(hi: {0})],
          ask: '공기 중에서 2초 동안 소리가 가는 거리는?',
          choices: const ['170 m', '340 m', '680 m'],
          correct: 2,
          hints: const {0: '170 m는 반으로 나눈 값이에요. 메아리가 아니에요.', 1: '340 m는 1초 동안이에요.'},
          explain: '340 m × 2초 = **680 m**',
          keyPoint: '거리 = 1초에 가는 거리 × 시간',
        ),
      ],
      rule: VariantRule(
        typeLabel: '내신 심화형 · 그래프 해석',
        params: const [ParamRange('m', [0, 1, 2]), ParamRange('t', [2, 3, 4]), ParamRange('q', [0, 1])],
        defaults: const {'m': 0, 't': 3, 'q': 1},
        valid: (p) => true,
        build: (p) {
          final m = p['m']!, t = p['t']!, q = p['q']!, v = _spd[m];
          final ans = q == 0 ? v * t : v * t ~/ 2;
          return PracticeInstance(
            stem: q == 0
                ? '그래프는 매질에 따른 소리의 속력이다. **${_med[m]}**에서 소리가 **$t초** 동안 가는 거리는 몇 m인가?'
                : '그래프는 매질에 따른 소리의 속력이다. **${_med[m]}** 속에서 벽을 향해 소리를 냈더니 **$t초** 뒤 메아리가 들렸다. 벽까지의 거리는 몇 m인가?',
            questionMaterials: [_spdBars()],
            solutionMaterials: [_spdBars(hi: {m})],
            correct: ans,
            distractors: q == 0 ? [v * t ~/ 2, v, v * (t + 1)] : [v * t, v, v * (t + 1) ~/ 2],
            fillStep: v ~/ 2,
            unit: 'm',
            solution: [
              SolStep('${_med[m]} 막대: 1초에 **$v m**'),
              SolStep('$t초 동안: $v × $t = ${v * t} m'),
              if (q == 1) SolStep('메아리는 벽까지 갔다 돌아온 거리 → ${v * t} ÷ 2 = **$ans m**'),
            ],
            trap: q == 1 ? '메아리는 왕복! 전체 거리(${v * t} m)를 그대로 답하지 않기.' : '1초 동안의 거리($v m)에서 멈추지 말고 시간을 곱해요.',
          );
        },
      ),
    ),
  ],
  interactions: [
    SliderLabSpec(
      title: '거울 반사 실험실',
      guide: '거울에 비추는 손전등의 입사각을 바꿔 봐요. 반사각과 두 광선 사이의 각은 어떻게 변할까요?',
      varLabel: '입사각',
      unit: '°',
      min: 0,
      max: 80,
      step: 5,
      zones: const [
        LabZone('거의 수직', 0, 20, Color(0xFFBFD9F2), '빛이 거울에 거의 수직으로 들어가 거의 제자리로 되돌아와요.'),
        LabZone('비스듬히', 20, 60, Color(0xFF8DB8E8), '들어간 만큼 반대쪽으로 같은 각도로 반사돼요.'),
        LabZone('스치듯', 60, 81, Color(0xFF5E93D6), '거울 면을 스치듯 들어가 스치듯 나가요.'),
      ],
      readouts: [LabReadout('반사각', '°', (x) => x, 90), LabReadout('두 광선 사이 각', '°', (x) => 2 * x, 180)],
      missions: [
        LabMission('반사각 40° 만들기', (x, s) => x.round() == 40),
        LabMission('두 광선이 직각(90°)을 이루게 하기', (x, s) => x.round() == 45),
        LabMission('세 구간 모두 확인하기', (x, s) => s.length >= 3),
      ],
    ),
    const SortSpec(
      title: '거울 · 렌즈 분류 놀이',
      guide: '생활 속 물건 카드를 골라 어떤 거울이나 렌즈를 쓰는지 나눠 봐요!',
      bins: ['볼록 거울', '오목 거울', '볼록 렌즈', '오목 렌즈'],
      items: [
        SortItem('도로 반사경', 0, '넓은 범위를 비춰 줘요.'),
        SortItem('측면 거울', 0, '넓게 보이지만 작게 보여요.'),
        SortItem('화장 거울', 1, '가까운 얼굴을 크게 비춰요.'),
        SortItem('손전등', 1, '빛을 모아 한쪽으로 멀리 보내요.'),
        SortItem('돋보기', 2, '빛을 모아 크게 보이게 해요.'),
        SortItem('원시 안경', 2, '빛을 모아 줘요.'),
        SortItem('근시 안경', 3, '빛을 퍼뜨려 줘요.'),
        SortItem('외시경', 3, '넓은 범위를 작게 보여 줘요.'),
      ],
    ),
  ],
  deepTitle: '물리학 맛보기 · 전반사와 간섭',
  deep: const [
    DeepScreen(
      image: _snd,
      headline: '고등 **물리학**에서는 빛과 소리를 파동으로 보고 **전반사**와 **간섭**을 배워요.',
      cards: [
        ('전반사', '빛이 물 · 유리에서 공기로 나갈 때 일정한 각보다 크면 모두 반사돼요 — 광섬유 통신의 원리'),
        ('파동의 간섭', '두 파동이 만나 커지거나 작아져요 — 소음 제거 헤드폰은 반대 모양의 소리로 소음을 줄여요.'),
      ],
      ask: '소음 제거 헤드폰이 이용하는 원리는?',
      choices: ['파동의 간섭', '빛의 굴절', '정전기 유도'],
      correct: 0,
      answerNote: '맞아요! 소음과 반대 모양의 파동을 겹쳐 **상쇄 간섭**을 일으켜요.',
    ),
  ],
  mathStyle: g2u10MathStyle,
);
