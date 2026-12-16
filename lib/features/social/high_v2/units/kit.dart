// ════════════════════════════════════════════════════════════════════
//  원고 작성 도구 (UI 코드 아님)
//  단원 파일이 같은 화면 흐름을 짧게 적을 수 있도록 ScreenSpec / PracticeInstance /
//  VariantRule 을 만들어 주는 순수 데이터 생성 함수만 모았다.
//   · 개념 노드 = 쉬운 예(exampleScreen) → 개념학습(learnScreen) → 개념대화(talkScreen)
//   · Step 노드 = 자료 소통(dataTalk) → 수치 변형 5지선다(rule + pi)
//   · 심화 노드 = deepScreen
// ════════════════════════════════════════════════════════════════════
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';

export 'package:flutter/material.dart' show Icons, IconData, Color, FontWeight, TextAlign, Alignment, Offset;
export 'package:morpheusmath/features/social/high_v2/common.dart' show kBlue, kOrange, kGreen, kPurple, kRed, kGrey, kInk;
export 'package:morpheusmath/features/social/high_v2/template/spec.dart';
export 'package:morpheusmath/features/social/high_v2/template/template.dart' show fmtNum;

/// 수식 감싸기: m(r'\frac{1}{2}') → $\frac{1}{2}$
String m(String body) => '\$$body\$';

/// 이온 조판: ion('Cu', '2+') → Cu²⁺ (진짜 위첨자)
String ion(String sym, String charge) => '\$\\text{$sym}^{$charge}\$';

/// 화학식 조판: chem(r'H_{2}O') → H₂O
String chem(String f) => '\$\\text{${f.replaceAllMapped(RegExp(r'_\{(\d+)\}'), (x) => '}_{${x[1]}}\\text{')}}\$';

const ink = Color(0xFF26252B);
const dBlue = Color(0xFF1E4FA8);
const dOrange = Color(0xFFC96A00);
const dGreen = Color(0xFF136B43);
const dPurple = Color(0xFF5A32A8);
const dTeal = Color(0xFF0B6F78);
const kTeal = Color(0xFF0E96A3);

const _circ = ['①', '②', '③', '④', '⑤', '⑥'];

ParamRange R(String name, int min, int max, [int step = 1]) => ParamRange(name, min, max, step: step);

LineS ln(String t, {double size = 21, Color color = ink, bool bold = false, bool center = false}) =>
    LineS(t, size: size, color: color, weight: bold ? FontWeight.w800 : FontWeight.w500, align: center ? TextAlign.center : TextAlign.start);

// ───────────── 개념 노드 ─────────────
/// ① 쉬운 일상 예 — explain 이 있으면 호롱이가 먼저 원리를 설명한 뒤 보완 질문(say)을 던진다.
ScreenSpec exampleScreen(List<MaterialSpec> mat, {String? explain, String? explainShort, required String say, String? sayShort, required String reply, required String then, String? thenShort}) => ScreenSpec(
      materials: mat,
      blocks: [
        BubbleB([?explain, say], short: sayShort == null ? null : [?explainShort, sayShort]),
        AnswerB(reply),
        BubbleB([then], short: thenShort == null ? null : [thenShort]),
      ],
      actions: const [
        [ActionS('다음: 개념학습  ›', kind: Act.primary)],
      ],
    );

/// ② 개념학습: 용어·원리를 번호 카드로 차근차근
ScreenSpec learnScreen(List<MaterialSpec> mat, {required String intro, required List<String> points, Color tone = kGreen, String? outro, double size = 20, bool more = false}) => ScreenSpec(
      materials: mat,
      blocks: [
        BubbleB(['**개념학습** · $intro']),
        CardB([for (var i = 0; i < points.length; i++) ln('${_circ[i]} ${points[i]}', size: size)], tone: tone),
        if (outro != null) BubbleB([outro], essential: false),
      ],
      actions: [
        [ActionS(more ? '개념학습 이어서  ›' : '개념대화로 확인하기  ›', kind: Act.primary)],
      ],
    );

/// ③ 개념대화: 호롱이 질문 → 학생 답 → 확인
ScreenSpec talkScreen(List<MaterialSpec> mat, {required String ask, required String reply, required String confirm, String? confirmShort, String? summary}) => ScreenSpec(
      materials: mat,
      blocks: [
        BubbleB(['**개념대화** · $ask']),
        AnswerB(reply),
        BubbleB([confirm], short: confirmShort == null ? null : [confirmShort]),
        if (summary != null) CardB([ln(summary, size: 21, bold: true, center: true, color: dGreen)], tone: kGreen, essential: false),
      ],
      actions: const [
        [ActionS('개념 완료 · Step 1 으로  ›', kind: Act.primary)],
      ],
    );

// ───────────── Step 노드: 자료 소통 ─────────────
ScreenSpec dataTalk(
  List<MaterialSpec> mat, {
  required String look,
  String? lookShort,
  required String reply,
  required String meaning,
  String? meaningShort,
  List<String> key = const [],
  Color tone = kBlue,
  Color keyColor = dBlue,
  String ack = '자료 뜻을 알았어요 ✓',
  String go = '같은 자료로 문제 풀기  ›',
}) =>
    ScreenSpec(
      materials: mat,
      blocks: [
        BubbleB([look], short: lookShort == null ? null : [lookShort]),
        AnswerB(reply),
        BubbleB([meaning], short: meaningShort == null ? null : [meaningShort]),
        if (key.isNotEmpty) CardB([for (final k in key) ln(k, size: 22, bold: true, center: true, color: keyColor)], tone: tone),
      ],
      actions: [
        [ActionS(ack, kind: Act.correct)],
        [ActionS(go, kind: Act.primary)],
      ],
    );

/// 설명 우선 ① 호롱이가 일상 장면 · 배경 원리 · 자료 읽는 법을 먼저 충분히 설명 (질문 없음).
///  · more: 이어지는 설명 문단(대화 호흡) · tab: 처음 보여 줄 자료 탭(호롱이가 짚는 자료)
ScreenSpec dataExplain(
  List<MaterialSpec> mat, {
  required String explain,
  List<String> more = const [],
  String? explainShort,
  List<String> moreShort = const [],
  List<String> key = const [],
  Color tone = kBlue,
  Color keyColor = dBlue,
  String go = '이해했는지 확인해 볼게요  ›',
  int tab = 0,
}) =>
    ScreenSpec(
      materials: mat,
      tab: tab,
      blocks: [
        BubbleB([explain, ...more], short: explainShort == null ? null : [explainShort, ...moreShort]),
        if (key.isNotEmpty) CardB([for (final k in key) ln(k, size: 22, bold: true, center: true, color: keyColor)], tone: tone),
      ],
      actions: [
        [ActionS(go, kind: Act.primary)],
      ],
    );

/// 설명 우선 ② 설명 뒤 이해를 확인 · 보완하는 질문 → 학생 답 → 확인(+ 흔한 함정 · 보기별 해설)
ScreenSpec dataCheck(
  List<MaterialSpec> mat, {
  required String ask,
  String? askShort,
  required String reply,
  required String confirm,
  List<String> more = const [],
  String? confirmShort,
  List<String> moreShort = const [],
  String ack = '자료 뜻을 알았어요 ✓',
  String go = '같은 자료로 문제 풀기  ›',
  int tab = 0,
}) =>
    ScreenSpec(
      materials: mat,
      tab: tab,
      blocks: [
        BubbleB([ask], short: askShort == null ? null : [askShort]),
        AnswerB(reply),
        BubbleB([confirm, ...more], short: confirmShort == null ? null : [confirmShort, ...moreShort]),
      ],
      actions: [
        [ActionS(ack, kind: Act.correct)],
        [ActionS(go, kind: Act.primary)],
      ],
    );

// ───────────── 심화 노드 ─────────────
ScreenSpec deepScreen(List<MaterialSpec> mat, {required String say, required List<LineS> formula, Color tone = kPurple, List<LineS>? check, required String subject}) => ScreenSpec(
      materials: mat,
      blocks: [
        BubbleB([say]),
        CardB(formula, tone: tone),
        if (check != null) CardB(check, tone: kGreen, essential: false),
      ],
      actions: [
        [ActionS('$subject 맛보기 문제', icon: Icons.quiz_rounded, size: 19), const ActionS('이해했어요  ›', kind: Act.primary)],
      ],
    );

// ───────────── 수치 변형 문제 ─────────────
const _stepColors = [ink, kBlue, kOrange, kPurple];

/// 풀이 단계는 자동 번호·색 (마지막 단계 = 초록, 정답)
PracticeInstance pi({
  required String stem,
  required List<MaterialSpec> q,
  required List<MaterialSpec> sol,
  required int correct,
  List<int> wrong = const [],
  int fill = 1,
  required String unit,
  required String bubble,
  required List<String> steps,
  required String trap,
  List<String>? choices,
  int min = 1,
  int? max,
}) =>
    PracticeInstance(
      choices: choices,
      optMin: min,
      optMax: max ?? (unit == '%' ? 100 : null),
      stem: stem,
      questionMaterials: q,
      solutionMaterials: sol,
      correct: correct,
      distractors: wrong,
      fillStep: fill < 1 ? 1 : fill,
      unit: unit,
      solutionBubble: bubble,
      solutionSteps: [
        for (var i = 0; i < steps.length; i++) StepS('${i + 1}', steps[i], i == steps.length - 1 ? kGreen : _stepColors[i % _stepColors.length]),
      ],
      trapNote: '**함정 확인**  $trap',
    );

/// 선택형 보기: 문자 집합(예: A~D)에서 '있는 대로 고른 것' 5개 — 가짓수 → 사전 순 고정 정렬.
/// ans 는 정답 집합(비트), n 은 문자 수. 오답 = 하나 빼기·하나 더하기·하나 바꾸기 순.
(List<String>, int) setChoices(int ans, {int n = 4, String letters = 'ABCD'}) {
  String lab(int b) => [for (var i = 0; i < n; i++) if (b & (1 << i) != 0) letters[i]].join(', ');
  int cnt(int b) => [for (var i = 0; i < n; i++) b & (1 << i)].where((e) => e != 0).length;
  final full = (1 << n) - 1;
  final cand = <int>[ans];
  void add(int b) {
    if (b > 0 && b <= full && !cand.contains(b) && cand.length < 5) cand.add(b);
  }
  for (var i = n - 1; i >= 0; i--) {
    if (ans & (1 << i) != 0) add(ans & ~(1 << i));
  }
  for (var i = 0; i < n; i++) {
    if (ans & (1 << i) == 0) add(ans | (1 << i));
  }
  for (var i = 0; i < n; i++) {
    for (var j = 0; j < n; j++) {
      if (ans & (1 << i) != 0 && ans & (1 << j) == 0) add((ans & ~(1 << i)) | (1 << j));
    }
  }
  for (var b = 1; b <= full; b++) {
    add(b);
  }
  cand.sort((a, b) => cnt(a) != cnt(b) ? cnt(a) - cnt(b) : lab(a).compareTo(lab(b)));
  return ([for (final b in cand) lab(b)], cand.indexOf(ans));
}

// ───────────── 실전(학력평가형) 문항 ─────────────
BogiItem bx(String text, bool truth, String reason) => BogiItem(text, truth, reason);

/// 합답형: <보기> ㄱ·ㄴ·ㄷ — 보기 5개는 고정 순서 창에서 자동 생성
MockItem combo({required String title, required String stem, required List<MaterialSpec> q, required List<MaterialSpec> sol, required List<BogiItem> boxes, required String bubble, required String trap, int? window}) =>
    MockItem(form: MockForm.combo, title: title, stem: stem, materials: q, solutionMaterials: sol, boxes: boxes, window: window, bubble: bubble, steps: const [], trap: trap);

/// 자료 결합: 자료 2개 이상을 함께 읽어야 풀리는 5지선다 (보기는 오름차순으로 적는다)
MockItem multi({required String title, required String stem, required List<MaterialSpec> q, required List<MaterialSpec> sol, required List<String> choices, required int answer, required String bubble, required List<String> steps, required String trap}) =>
    MockItem(form: MockForm.multi, title: title, stem: stem, materials: q, solutionMaterials: sol, choices: choices, answer: answer, bubble: bubble, steps: steps, trap: trap);

VariantRule rule(List<ParamRange> params, Map<String, int> defaults, PracticeInstance Function(Map<String, int>) build,
        {bool Function(Map<String, int>)? valid, String badge = '수치가 매번 바뀌어요! 같은 원리, 다른 숫자'}) =>
    VariantRule(params: params, defaults: defaults, valid: valid ?? (_) => true, build: build, badgeText: badge);

// ───────────── 곡선 데이터 도우미 (자료 좌표 생성) ─────────────
/// 흑체 복사 곡선: 최대 파장 peak, 최고 높이 h, x 범위 [x0, x1]
List<P> planckCurve(double peak, double h, {double x0 = 0.6, double x1 = 10, int n = 60}) {
  double f(double x) => math.pow(peak / x, 5) / (math.exp(4.965 * peak / x) - 1);
  final top = f(peak);
  return [for (var i = 0; i <= n; i++) (x0 + (x1 - x0) * i / n, h * f(x0 + (x1 - x0) * i / n) / top)];
}

/// 반응 경로 곡선: 반응물 r → 최고점 peak → 생성물 p (x: 0~10)
List<P> reactionCurve(double r, double peak, double p, {int n = 50}) {
  return [
    for (var i = 0; i <= n; i++)
      () {
        final x = 10.0 * i / n;
        final g = math.exp(-math.pow((x - 5) / 1.5, 2));
        final s = 1 / (1 + math.exp(-(x - 5) * 1.6)); // r → p 로 매끄럽게
        final base = r + (p - r) * s;
        return (x, base + (peak - (r + p) / 2) * g);
      }()
  ];
}

/// 로지스틱(S자) 생장 곡선
List<P> logisticCurve(double k, double n0, double rate, double tMax, {int n = 60}) => [
      for (var i = 0; i <= n; i++) (tMax * i / n, k / (1 + (k / n0 - 1) * math.exp(-rate * tMax * i / n))),
    ];

/// 반감기 곡선(모원소 %)
List<P> decayCurve(double half, double tMax, {int n = 60}) => [for (var i = 0; i <= n; i++) (tMax * i / n, 100 * math.pow(0.5, (tMax * i / n) / half).toDouble())];

int gcd(int a, int b) => b == 0 ? a : gcd(b, a % b);
int pow2(int n) => 1 << n;

/// 주기적 변동 곡선: 기준 base, 진폭 amp, 주기 period, 첫 최댓값 시각 peak
List<P> waveCurve(double base, double amp, double period, double peak, double tMax, {int n = 120}) => [
      for (var i = 0; i <= n; i++) (tMax * i / n, base + amp * math.cos(2 * math.pi * (tMax * i / n - peak) / period)),
    ];

// ───────────────────────── 사회 과목 공용 도구 ─────────────────────────
/// 분류형 변형 문항의 한 주제: 지문(자료 1) + 진술 4개(진술, 분류 번호)
class CaseTopic {
  const CaseTopic({required this.intro, required this.items, this.title, this.trap});
  final List<(String, String)> intro; // PassageSpec 줄 = (머리표, 본문)
  final List<(String, int)> items; // 진술 4개와 정답 분류(cats 의 위치)
  final String? title;
  final String? trap; // 이 주제에서 자주 하는 실수 (없으면 기본 문구)
}

const _perm4 = [
  [0, 1, 2, 3],
  [2, 0, 3, 1],
  [1, 3, 0, 2],
  [3, 2, 1, 0],
  [0, 2, 3, 1],
  [2, 3, 1, 0],
];

/// 분류형 Step 변형 규칙: 지문(자료 1) + 진술 표(자료 2) → "대상 분류에 해당하는 진술만 있는 대로" (선택형, 보기 5개 고정 순서)
///  · 변형 = 주제(t) × 대상 분류(c: 하나 또는 둘) × 진술 배열(k)
///  · stem 의 {T} 는 대상 분류 이름('시간적 관점 또는 공간적 관점')으로 바뀐다.
VariantRule classifyRule({
  required List<String> cats,
  required List<CaseTopic> topics,
  required String stem,
  required String statementHead,
  required String passageKind,
  required String catHead,
  required String bubble,
  required String trapDefault,
  List<String>? hints,
  String tableCaption = '',
}) {
  final subs = <List<int>>[
    for (var i = 0; i < cats.length; i++) [i],
    for (var i = 0; i < cats.length; i++)
      for (var j = i + 1; j < cats.length; j++) [i, j],
  ];
  bool ok(Map<String, int> p) {
    final tp = topics[p['t']!];
    final tg = subs[p['c']!];
    final n = tp.items.where((e) => tg.contains(e.$2)).length;
    return n >= 1 && n <= 3;
  }

  return rule([R('t', 0, topics.length - 1), R('c', 0, subs.length - 1), R('k', 0, 5)], {'t': 0, 'c': cats.length > 2 ? cats.length : 0, 'k': 0}, valid: ok, (p) {
    final tp = topics[p['t']!];
    final tg = subs[p['c']!];
    final perm = _perm4[p['k']!];
    final rows = [for (var i = 0; i < 4; i++) tp.items[perm[i]]];
    var bits = 0;
    final hit = <int>{};
    for (var i = 0; i < 4; i++) {
      if (tg.contains(rows[i].$2)) {
        bits |= 1 << i;
        hit.add(i);
      }
    }
    final (choices, idx) = setChoices(bits);
    final tname = tg.map((e) => cats[e]).join(' 또는 ');
    TableSpec tbl({bool sol = false}) => TableSpec([
          [if (sol) '구분' else '구분', statementHead, if (sol) catHead],
          for (var i = 0; i < 4; i++) ['ABCD'[i], rows[i].$1, if (sol) cats[rows[i].$2]],
        ], colFlex: sol ? const [1, 8, 3] : const [1, 10], dense: true, hiRows: sol ? {for (final h in hit) h + 1: kGreen} : const {}, caption: tableCaption.isEmpty ? null : tableCaption);
    return pi(
      stem: stem.replaceAll('{T}', tname),
      q: [PassageSpec(tp.intro, kind: passageKind, title: tp.title), tbl()],
      sol: [PassageSpec(tp.intro, kind: passageKind, title: tp.title), tbl(sol: true)],
      correct: idx,
      choices: choices,
      unit: '',
      bubble: bubble,
      steps: [
        '진술마다 $catHead 확인: ${[for (var i = 0; i < 4; i++) '${'ABCD'[i]} ${hints == null ? '' : '(${hints[rows[i].$2]}) → '}${cats[rows[i].$2]}'].join(' · ')}',
        '$tname 에 해당 = ${[for (final h in hit) 'ABCD'[h]].join(', ')}',
        '정답 = **${choices[idx]}**  → 정답',
      ],
      trap: tp.trap ?? trapDefault,
    );
  });
}

/// 분류형 Step 의 설명 · 확인 화면용 자료 2개 (지문 + 진술 표). sol=true 면 분류 이름과 정답 줄 표시.
List<MaterialSpec> classifyMats(CaseTopic tp, List<String> cats, {required String statementHead, required String catHead, required String passageKind, bool sol = false, Set<int> hi = const {}, String? caption}) => [
      PassageSpec(tp.intro, kind: passageKind, title: tp.title),
      TableSpec([
        ['구분', statementHead, if (sol) catHead],
        for (var i = 0; i < 4; i++) ['ABCD'[i], tp.items[i].$1, if (sol) cats[tp.items[i].$2]],
      ], colFlex: sol ? const [1, 8, 3] : const [1, 10], dense: true, hiRows: {for (final h in hi) h + 1: kGreen}, caption: caption),
    ];

const kPink2 = Color(0xFFC2336B);
const dPink = Color(0xFF9E1F52);
