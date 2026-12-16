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
import '../common.dart';
import '../template/spec.dart';

export 'package:flutter/material.dart' show Icons, IconData, Color, FontWeight, TextAlign, Alignment, Offset;
export '../common.dart' show kBlue, kOrange, kGreen, kPurple, kRed, kGrey, kInk;
export '../template/spec.dart';
export '../template/template.dart' show fmtNum;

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

/// 설명 우선 ① 호롱이가 자료 읽는 법·원리를 먼저 충분히 설명 (질문 없음)
ScreenSpec dataExplain(
  List<MaterialSpec> mat, {
  required String explain,
  String? explainShort,
  List<String> key = const [],
  Color tone = kBlue,
  Color keyColor = dBlue,
  String go = '이해했는지 확인해 볼게요  ›',
}) =>
    ScreenSpec(
      materials: mat,
      blocks: [
        BubbleB([explain], short: explainShort == null ? null : [explainShort]),
        if (key.isNotEmpty) CardB([for (final k in key) ln(k, size: 22, bold: true, center: true, color: keyColor)], tone: tone),
      ],
      actions: [
        [ActionS(go, kind: Act.primary)],
      ],
    );

/// 확인 퀴즈 보기: q('8 m', '정답! …', ok: true) · q('12 m', '오답 이유 …')
QuizOpt q(String text, String why, {bool ok = false, String? s}) => QuizOpt(text, why, ok: ok, short: s);

/// 보기 앞 숫자 (예: '7.5 mL' → 7.5). 숫자가 아니면 null
double? leadNum(String s) {
  final mm = RegExp(r'^-?\d+(\.\d+)?').firstMatch(s.replaceAll(',', '').replaceAll(r'$', ''));
  return mm == null ? null : double.parse(mm.group(0)!);
}

/// 설명 우선 ② 설명 직후 이해 확인 질문 + 보기별 피드백.
///   수치 보기는 자동으로 오름차순 정렬한다. 정답 피드백 = 원리 정리, 오답 피드백 = 왜 틀렸는지.
ScreenSpec dataCheck(
  List<MaterialSpec> mat, {
  required String ask,
  String? askShort,
  required List<QuizOpt> opts,
  String go = '같은 자료로 문제 풀기  ›',
}) {
  final sorted = [...opts];
  if (sorted.every((o) => leadNum(o.text) != null)) sorted.sort((a, b) => leadNum(a.text)!.compareTo(leadNum(b.text)!));
  return ScreenSpec(
    materials: mat,
    blocks: [
      BubbleB(['**이해 확인** · $ask'], short: askShort == null ? null : ['**이해 확인** · $askShort']),
      QuizB(sorted),
    ],
    actions: [
      [ActionS(go, kind: Act.primary)],
    ],
  );
}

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
