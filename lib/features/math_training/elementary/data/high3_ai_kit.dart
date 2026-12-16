/// 고3 「인공지능 수학」(2022 개정 진로선택) 공용 도구.
///
/// 표기 규칙(고2 · 고3 수학 단원과 같음)
/// - 분수는 쌓은 분수 `{분자/분모}`로만 쓰고 늘 기약분수로 적는다. 유리수 분수가 답이면 문제 끝에 「(기약분수로)」.
/// - 근호는 `√{…}`, 음수는 `−`, 거듭제곱은 위첨자(² · ³ · ⁴).
/// - 학습률 · 확률처럼 AI에서 소수로 쓰는 값은 유한소수로 적는다(예: 0.1, 0.25).
/// - 실수 보기는 [aiChoice]로 작은 값부터 오름차순, 정답 자리는 고르게.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체.
///
/// 검수: [H3AiAudit.enabled]를 켜면 생성기가 문항마다 (유형, 자료 수치)를 [H3AiAudit.log]에 남긴다.
/// 테스트가 이것을 덤프하고 Python(sympy) 검산기가 자료 수치만으로 정답을 다시 계산해 맞춰 본다(앱에서는 꺼져 있음).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

/// 검수용 기록(테스트 전용, 앱에서는 꺼져 있다).
abstract final class H3AiAudit {
  static bool enabled = false;

  /// 문항 글(prompt) → (유형, 자료).
  static final Map<String, (String, List<Object>)> log = {};

  static ElemProblem rec(ElemProblem p, String kind, List<Object> data) {
    if (enabled) log[p.prompt] = (kind, data);
    return p;
  }
}

/// 글과 값을 함께 가진 실수 보기.
class AiV {
  const AiV(this.text, this.value);
  final String text;
  final double value;

  @override
  String toString() => text;
}

/// 유리수 → 화면 글. 분모가 2 · 5의 곱이고 [decimal]이면 유한소수(0.25), 아니면 쌓은 분수.
String frD(Fr f, {bool decimal = false}) {
  if (!decimal || f.isInt) return f.text;
  var d = f.d;
  while (d % 2 == 0) {
    d ~/= 2;
  }
  while (d % 5 == 0) {
    d ~/= 5;
  }
  if (d != 1) return f.text;
  return decText(f.n / f.d);
}

/// 소수 글: 끝의 0 · 점을 떼고 음수는 −.
String decText(num v, {int digits = 6}) {
  var s = v.abs().toStringAsFixed(digits);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  if (s == '0') return '0';
  return v < 0 ? '−$s' : s;
}

AiV avFr(Fr f, {bool decimal = false}) => AiV(frD(f, decimal: decimal), f.n / f.d);
AiV avInt(int n) => AiV(numText(n), n.toDouble());

/// √n의 간단한 꼴 글(√{8} → 2√{2}, √{9} → 3).
(int, int) radParts(int n) {
  var out = 1, inn = n;
  for (var k = 2; k * k <= inn; k++) {
    while (inn % (k * k) == 0) {
      inn ~/= k * k;
      out *= k;
    }
  }
  return (out, inn);
}

String radText(int n) {
  final (o, i) = radParts(n);
  if (i == 1) return '$o';
  return o == 1 ? '√{$i}' : '$o√{$i}';
}

/// {p/√{q}} 꼴 값(분모를 유리화한 글): p · 1/√q.
AiV avOverRad(int p, int q) {
  final (o, i) = radParts(q);
  // p / (o√i) = p√i / (o·i)
  if (i == 1) return avFr(Fr(p, o));
  final num0 = p, den = o * i;
  final g = gcd(num0.abs(), den);
  final a = num0 ~/ g, b = den ~/ g;
  final top = a.abs() == 1 ? '√{$i}' : '${a.abs()}√{$i}';
  final body = b == 1 ? top : '{$top/$b}';
  return AiV(a < 0 ? '−$body' : body, p / sqrt(q));
}

/// 값 보기 5지선다: 작은 값부터 오름차순, 정답 자리는 고르게. 값 · 글이 같은 오답은 뺀다.
ElemProblem aiChoice(Random r, String prompt, AiV ans, Iterable<AiV> wrong, String why, {ElemFigure? figure}) {
  final pool = <AiV>[];
  bool same(double a, double b) => (a - b).abs() <= 1e-9 * max(1.0, max(a.abs(), b.abs()));
  for (final w in wrong) {
    if (w.text == ans.text || same(w.value, ans.value) || !w.value.isFinite) continue;
    if (pool.any((p) => p.text == w.text || same(p.value, w.value))) continue;
    pool.add(w);
  }
  final lo = pool.where((w) => w.value < ans.value).toList()..shuffle(r);
  final hi = pool.where((w) => w.value > ans.value).toList()..shuffle(r);
  final ranks = [for (var t = 0; t <= 4; t++) if (lo.length >= t && hi.length >= 4 - t) t];
  if (ranks.isEmpty) throw StateError('값 보기가 모자라요: $prompt / ${ans.text} / $pool');
  final t = ranks[r.nextInt(ranks.length)];
  final all = [...lo.take(t), ...hi.take(4 - t), ans]..sort((a, b) => a.value.compareTo(b.value));
  final isFrac = RegExp(r'^−?\{\d+/\d+\}$').hasMatch(ans.text);
  return h1Fixed(isFrac && !prompt.contains('기약분수') ? '$prompt (기약분수로)' : prompt, ans.text, [for (final v in all) v.text], why, figure: figure);
}

/// 유리수 기본 오답(값 보기용).
List<AiV> nearFr(Fr v, {bool decimal = false}) => [
      for (final w in [v + fi(1), v - fi(1), v * fi(2), v + Fr(1, 2), v - Fr(1, 2), v * Fr(1, 2), -v, v + fi(2), v - fi(2)]) avFr(w, decimal: decimal),
    ];

/// 유리수 답: 0 이상의 정수면 숫자 입력, 아니면 값 보기 5지선다(오름차순).
ElemProblem aiFrQ(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure, bool decimal = false}) {
  if (ans.isInt && ans.n >= 0) return numQ(prompt, ans.n, why, figure: figure);
  return aiChoice(r, prompt, avFr(ans, decimal: decimal), [for (final w in wrong) avFr(w, decimal: decimal), ...nearFr(ans, decimal: decimal)], why, figure: figure);
}

/// 유리수 답을 언제나 5지선다로.
ElemProblem aiFrPick(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure, bool decimal = false}) =>
    aiChoice(r, prompt, avFr(ans, decimal: decimal), [for (final w in wrong) avFr(w, decimal: decimal), ...nearFr(ans, decimal: decimal)], why, figure: figure);

/// 정수 답을 5지선다로(이웃 정수 오답).
ElemProblem aiIntPick(Random r, String prompt, int ans, Iterable<int> wrong, String why, {ElemFigure? figure}) =>
    aiChoice(r, prompt, avInt(ans), [for (final w in wrong) avInt(w), for (final d in const [1, -1, 2, -2, 3, -3, 4]) avInt(ans + d)], why, figure: figure);

/// 글 보기 5지선다(이름 · 문장처럼 크기 순서가 없는 보기는 섞는다).
ElemProblem aiTextPick(Random r, String prompt, String ans, Iterable<String> wrong, String why, {ElemFigure? figure}) =>
    h1Choice(r, prompt, ans, wrong, why, figure: figure);

/// 벡터 글 (a, b, c).
String vecT(List<int> v) => '(${v.map(numText).join(', ')})';

/// 내적.
int dot(List<int> a, List<int> b) {
  var s = 0;
  for (var i = 0; i < a.length; i++) {
    s += a[i] * b[i];
  }
  return s;
}

/// 크기의 제곱.
int norm2(List<int> a) => dot(a, a);

/// 표 그림(첫 줄 머리글).
ElemTableFigure tableFig(List<String> head, List<List<String>> rows, {String caption = ''}) => ElemTableFigure(head, rows, caption: caption);

/// 픽셀 행렬 표(행 번호 머리, 열 번호 머리).
ElemTableFigure pixelFig(List<List<int>> m, {String caption = ''}) => ElemTableFigure(
      ['', for (var j = 0; j < m.first.length; j++) '${j + 1}열'],
      [
        for (var i = 0; i < m.length; i++) ['${i + 1}행', for (final v in m[i]) '$v'],
      ],
      caption: caption,
    );

/// 정수 합.
int sumI(Iterable<int> xs) => xs.fold(0, (a, b) => a + b);

/// 평균(유리수).
Fr meanFr(List<int> xs) => Fr(sumI(xs), xs.length);

/// 「~으로/~로」 (조사, 끝소리 기준) — fro 재수출.
String aro(Object w) => fro(w);

/// 지니 불순도 1 − Σ pᵢ² (개수 목록).
Fr gini(List<int> counts) {
  final n = sumI(counts);
  var s = fi(0);
  for (final c in counts) {
    s = s + Fr(c * c, n * n);
  }
  return fi(1) - s;
}

/// 분할 뒤 가중 지니 불순도.
Fr giniSplit(List<List<int>> parts) {
  final total = sumI([for (final p in parts) sumI(p)]);
  var s = fi(0);
  for (final p in parts) {
    s = s + Fr(sumI(p), total) * gini(p);
  }
  return s;
}

/// 다항식 값(유리수 계수, 높은 차수부터).
Fr polyFr(List<Fr> c, Fr x) {
  var s = fi(0);
  for (final k in c) {
    s = s * x + k;
  }
  return s;
}

/// 「~이었다/~였다」.
String fwas(Object w) => '$w${fnBatchim(w) ? '이었다' : '였다'}';

/// 「~이다/~다」 대신 늘 「~이다」를 쓰는 문장 끝(수 뒤).
String fida(Object w) => '$w이다';

/// 낫표(「…」) · 따옴표를 떼고 받침을 본다(문장 단어 뒤 조사용).
bool aiBatchim(Object w) => fnBatchim('$w'.trimRight().replaceAll(RegExp(r'[」』”’]+$'), ''));

/// 「~을/~를」(낫표 문장 뒤에도).
String aiEul(Object w) => '$w${aiBatchim(w) ? '을' : '를'}';

/// 「~과/~와」(낫표 문장 뒤에도).
String aiWa(Object w) => '$w${aiBatchim(w) ? '과' : '와'}';

/// 「~이/~가」(낫표 문장 뒤에도).
String aiGa(Object w) => '$w${aiBatchim(w) ? '이' : '가'}';

/// 「~은/~는」(낫표 문장 뒤에도).
String aiEn(Object w) => '$w${aiBatchim(w) ? '은' : '는'}';

/// (w − p) 꼴 인수. p = 0이면 괄호 없이 w.
String aiW(int p) => p == 0 ? 'w' : '(w${tail(-p)})';
