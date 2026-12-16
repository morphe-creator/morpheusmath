/// 고1 집합 단원 공용 도구: 집합 글(원소나열법), 약수 · 배수 · 소수, 5지선다, O/X, ㄱ·ㄴ·ㄷ 합답형, 벤 다이어그램 영역.
///
/// 표기 규칙
/// - 기호는 실제 유니코드(∈ ∉ ⊂ ⊄ ∪ ∩ ∅ ᶜ ²)를 쓰고 `^`는 쓰지 않는다. 거듭제곱은 [sup]으로 위첨자 숫자를 만든다.
/// - 집합 글에는 `/`를 넣지 않는다(학습소 수식 글에서 분수로 읽히기 때문).
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show rnd, pick, numQ, oxQ;

const String kComp = 'ᶜ';

/// 위첨자 숫자: sup(5) → ⁵, sup(12) → ¹².
String sup(int n) {
  const d = ['⁰', '¹', '²', '³', '⁴', '⁵', '⁶', '⁷', '⁸', '⁹'];
  return n.toString().split('').map((c) => c == '-' ? '⁻' : d[int.parse(c)]).join();
}

/// 아래첨자 숫자: sub(12) → ₁₂.
String sub(int n) {
  const d = ['₀', '₁', '₂', '₃', '₄', '₅', '₆', '₇', '₈', '₉'];
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

int pow2(int n) => 1 << n;

/// 원소나열법 글: {1, 2, 3}. 빈 집합은 ∅.
String setText(Iterable<int> xs) {
  final l = xs.toSet().toList()..sort();
  return l.isEmpty ? '∅' : '{${l.map(numText).join(', ')}}';
}

/// 조사를 고를 때 읽는 끝소리: 「}」 · 「)」는 건너뛰고, 아래 · 위 첨자 숫자는 보통 숫자로,
/// ∅은 「공집합」, ᶜ는 「여집합」으로 읽는다.
String h1ReadTail(String w) {
  var t = w.trimRight();
  while (t.isNotEmpty && (t.endsWith('}') || t.endsWith(')') || t.endsWith(' '))) {
    t = t.substring(0, t.length - 1);
  }
  if (t.endsWith('∅')) return '공집합';
  if (t.endsWith('ᶜ')) return '여집합';
  const subs = '₀₁₂₃₄₅₆₇₈₉', sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';
  final b = StringBuffer();
  for (final ch in t.split('')) {
    final i = subs.indexOf(ch), j = sups.indexOf(ch);
    b.write(i >= 0 ? '$i' : (j >= 0 ? '$j' : ch));
  }
  return b.toString();
}

/// 집합 · 식까지 읽는 소리로 받침을 판단한다.
bool h1Batchim(Object w) => hasBatchim(h1ReadTail('$w'));

/// 「~예요/이에요」를 수 · 집합 · 식 모두에 붙인다(예: {1, 2, 3}이에요, ∅이에요, A₄예요).
String yo(Object w) => '$w${h1Batchim(w) ? '이에요' : '예요'}';

/// 음수는 수학 기호 −로 쓴다.
String numText(int x) => x < 0 ? '−${-x}' : '$x';

/// 1부터 n까지: {1, 2, 3, …, n} (n이 6 이하면 모두 적는다).
String rangeText(int n) => n <= 6 ? setText([for (var i = 1; i <= n; i++) i]) : '{1, 2, 3, …, $n}';

List<int> divisorsOf(int n) => [for (var d = 1; d <= n; d++) if (n % d == 0) d];

bool isPrime(int n) {
  if (n < 2) return false;
  for (var d = 2; d * d <= n; d++) {
    if (n % d == 0) return false;
  }
  return true;
}

List<int> primesUpTo(int n) => [for (var k = 2; k <= n; k++) if (isPrime(k)) k];

List<int> multiplesUpTo(int m, int n) => [for (var k = m; k <= n; k += m) k];

int gcd(int a, int b) => b == 0 ? a : gcd(b, a % b);
int lcm(int a, int b) => a ~/ gcd(a, b) * b;

/// [lo, hi]에서 서로 다른 [k]개(정렬).
List<int> pickDistinct(Random r, int k, int lo, int hi) {
  final pool = [for (var v = lo; v <= hi; v++) v]..shuffle(r);
  return pool.sublist(0, k)..sort();
}

/// 5지선다: 정답 + 서로 다른 오답 4개를 섞는다. 오답이 모자라면 예외(생성기 버그를 바로 드러낸다).
ElemProblem h1Choice(Random r, String prompt, String answer, Iterable<String> wrong, String explanation,
    {ElemFigure? figure, ElemFigure? solutionFigure}) {
  final out = <String>[answer];
  for (final w in wrong) {
    if (out.length >= 5) break;
    if (w.isEmpty || out.contains(w)) continue;
    out.add(w);
  }
  if (out.length < 5) {
    throw StateError('5지선다 보기가 모자라요: $prompt / $out');
  }
  out.shuffle(r);
  return ElemProblem(
    prompt: prompt,
    answer: answer,
    explanation: explanation,
    choices: out,
    figure: figure,
    solutionFigure: solutionFigure,
  );
}

/// 보기 순서를 고정한 객관식(합답형 · 「풀이 비교」처럼 순서가 뜻을 갖는 문항).
ElemProblem h1Fixed(String prompt, String answer, List<String> choices, String explanation,
    {ElemFigure? figure, ElemFigure? solutionFigure}) {
  assert(choices.contains(answer) && choices.toSet().length == choices.length);
  return ElemProblem(
    prompt: prompt,
    answer: answer,
    explanation: explanation,
    choices: choices,
    figure: figure,
    solutionFigure: solutionFigure,
  );
}

/// O/X 문항의 첫 줄.
const String kOxLead = '다음 문장이 옳은지 판단하시오.\n';

ElemProblem h1Ox(String statement, bool truth, String explanation, {ElemFigure? figure}) =>
    oxQ('$kOxLead$statement', truth, '${truth ? '옳아요(O).' : '옳지 않아요(X).'} $explanation', figure: figure);

// ───────────────────────── 합답형 ─────────────────────────

/// ㄱ·ㄴ·ㄷ 합답형 보기 묶음(모의고사 꼴). 둘 중 정답 조합이 들어 있는 쪽을 쓴다.
const List<String> kHapA = ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'];
const List<String> kHapB = ['ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄱ, ㄴ, ㄷ'];

/// 합답형 정답이 될 수 있는 참 · 거짓 조합(적어도 하나는 참).
const List<List<bool>> kHapTargets = [
  [true, false, false],
  [false, true, false],
  [false, false, true],
  [true, true, false],
  [false, true, true],
  [true, false, true],
  [true, true, true],
];

String hapLabel(List<bool> t) => [
      for (var i = 0; i < 3; i++)
        if (t[i]) const ['ㄱ', 'ㄴ', 'ㄷ'][i],
    ].join(', ');

/// 합답형 문항 한 줄.
typedef HapStmt = ({String text, bool truth, String why});

/// 〈보기〉 ㄱ · ㄴ · ㄷ 문항. [lead]는 「…에 대하여」까지의 조건 글.
ElemProblem hapQ(String lead, List<HapStmt> s, {ElemFigure? figure}) {
  assert(s.length == 3);
  final truths = [for (final x in s) x.truth];
  final label = hapLabel(truths);
  final choices = kHapA.contains(label) ? kHapA : kHapB;
  if (!choices.contains(label)) throw StateError('합답형 조합이 보기에 없어요: $label');
  const marks = ['ㄱ', 'ㄴ', 'ㄷ'];
  final prompt = '$lead 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\n'
      '〈보기〉\n${[for (var i = 0; i < 3; i++) '${marks[i]}. ${s[i].text}'].join('\n')}';
  final why = [for (var i = 0; i < 3; i++) '${marks[i]}. ${s[i].truth ? '참' : '거짓'} · ${s[i].why}'].join('\n');
  return h1Fixed(prompt, label, choices, '옳은 것은 $label이에요.\n$why', figure: figure);
}

// ───────────────────────── 벤 다이어그램 영역 ─────────────────────────

/// 두 집합 A, B의 영역(벤 다이어그램 이름): A만 'A', 공통 'AB', B만 'B', 바깥 ''.
const List<String> kRegions2 = ['A', 'AB', 'B', ''];

/// 두 집합 식과 그 식이 나타내는 영역 묶음. 같은 영역 묶음끼리는 같은 집합이다.
const List<(String, Set<String>)> kExpr2 = [
  ('A ∩ B', {'AB'}),
  ('A ∪ B', {'A', 'AB', 'B'}),
  ('A − B', {'A'}),
  ('B − A', {'B'}),
  ('(A ∪ B)ᶜ', {''}),
  ('Aᶜ', {'B', ''}),
  ('Bᶜ', {'A', ''}),
  ('(A ∩ B)ᶜ', {'A', 'B', ''}),
  ('(A − B) ∪ (B − A)', {'A', 'B'}),
  ('A', {'A', 'AB'}),
  ('B', {'AB', 'B'}),
  ('Aᶜ ∪ B', {'AB', 'B', ''}),
  ('A ∪ Bᶜ', {'A', 'AB', ''}),
];

/// 세 집합 A, B, C 식과 영역 묶음(영역 이름은 속한 집합을 A, B, C 순서로 이어 쓴 글).
const List<(String, Set<String>)> kExpr3 = [
  ('A ∩ B ∩ C', {'ABC'}),
  ('A ∩ (B ∪ C)', {'AB', 'AC', 'ABC'}),
  ('A ∪ (B ∩ C)', {'A', 'AB', 'AC', 'ABC', 'BC'}),
  ('(A ∩ B) − C', {'AB'}),
  ('A − (B ∪ C)', {'A'}),
  ('(A ∪ B) ∩ C', {'AC', 'BC', 'ABC'}),
  ('(A ∩ B) ∪ C', {'AB', 'ABC', 'AC', 'BC', 'C'}),
  ('(A ∪ B) − C', {'A', 'B', 'AB'}),
  ('A ∩ B', {'AB', 'ABC'}),
  ('C − (A ∪ B)', {'C'}),
  ('(A ∩ C) ∪ (B ∩ C)', {'AC', 'BC', 'ABC'}),
  ('(A ∪ B ∪ C)ᶜ', {''}),
];

/// 같은 영역 묶음인지.
bool sameRegions(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

/// 두 집합 영역을 칠한 벤 다이어그램(문제에서는 「색칠한 부분」 자료로만 쓴다).
ElemVennFigure venn2({Set<String> shaded = const {}, Map<String, List<String>> regions = const {}, String caption = ''}) =>
    ElemVennFigure(sets: const ['A', 'B'], shaded: shaded, regions: regions, caption: caption);

ElemVennFigure venn3({Set<String> shaded = const {}, Map<String, List<String>> regions = const {}, String caption = ''}) =>
    ElemVennFigure(sets: const ['A', 'B', 'C'], shaded: shaded, regions: regions, caption: caption);

/// 원소 목록을 두 집합 벤 다이어그램 영역 글로 나눈다(풀이 그림용).
Map<String, List<String>> vennItems2(Iterable<int> u, Set<int> a, Set<int> b) {
  final m = <String, List<String>>{for (final k in kRegions2) k: []};
  for (final x in u.toList()..sort()) {
    final code = '${a.contains(x) ? 'A' : ''}${b.contains(x) ? 'B' : ''}';
    m[code]!.add('$x');
  }
  return m;
}
