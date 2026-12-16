/// 고3 「미적분Ⅱ」(수열의 극한 · 여러 가지 미분법 · 여러 가지 적분법) 공용 도구.
///
/// 표기 규칙(고2 「적분」 [high2_integ_kit] · 고2 「미분」 [high2_diff_kit]과 같음)
/// - 수열의 극한은 `lim_{n→∞}`, 급수는 `∑_{n=1}{∞}`, 정적분은 `∫_{a}{b}(…)dx`로 쓴다(화면에서 위끝 · 아래끝을 쌓아 그린다).
/// - 자연로그는 `ln x`, 지수는 `eˣ` · `e²` · `e^{2x}`(식 지수는 `^{…}`), 삼각함수는 `sin x` · `cos 2x` · `sin²x`.
/// - 분수는 쌓은 분수 `{분자/분모}`로만 쓴다. 유리수 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - e · ln · π가 든 실수 보기는 [valChoice]로 작은 값부터 오름차순으로 놓고, 정답 자리는 고르게 한다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

/// 수열의 극한 기호.
const String kLimN = 'lim_{n→∞}';

/// x → 0 극한 기호.
const String kLim0 = 'lim_{x→0}';

/// 무한급수 기호 ∑_{n=1}{∞}.
const String kSer = '∑_{n=1}{∞}';

/// 이계도함수 기호(″).
const String kPrime2 = '″';

/// 글과 근삿값을 함께 가진 실수 보기(e · ln · π · √가 든 값).
class RV {
  const RV(this.text, this.value);
  final String text;
  final double value;

  @override
  String toString() => text;
}

RV rvFr(Fr f) => RV(f.text, f.n / f.d);
RV rvInt(int n) => RV(numText(n), n.toDouble());

/// k·e^p 글: kePow(1, 1) → e, kePow(3, 2) → 3e², kePow(−1, 1) → −e, kePow(1, −2) → {1/e²}, kePow(−3, −1) → −{3/e}.
String kePow(int k, int p) {
  if (p == 0) return numText(k);
  if (p < 0) return '${k < 0 ? '−' : ''}{${k.abs()}/${p == -1 ? 'e' : 'e${sup(-p)}'}}';
  final base = p == 1 ? 'e' : 'e${sup(p)}';
  if (k == 1) return base;
  if (k == -1) return '−$base';
  return '${numText(k)}$base';
}

RV rvKe(int k, int p) => RV(kePow(k, p), k * pow(e, p).toDouble());

/// a·ln b 글: kLn(1, 2) → ln 2, kLn(3, 2) → 3ln 2.
String kLn(int k, int b) => k == 1 ? 'ln $b' : (k == -1 ? '−ln $b' : '${numText(k)}ln $b');
RV rvLn(int k, int b) => RV(kLn(k, b), k * log(b));

/// 지수 글: ePow('x') → eˣ, ePow('2') → e², ePow('2x') → e^{2x}, ePow('−x') → e^{−x}.
String ePow(String ex) {
  if (ex == 'x') return 'eˣ';
  if (ex == '1') return 'e';
  if (RegExp(r'^\d$').hasMatch(ex)) return 'e${sup(int.parse(ex))}';
  return 'e^{$ex}';
}

/// 일차식 지수 ax(+b) 글: axT(2) → 2x, axT(1) → x, axT(−1) → −x.
String axT(int a, [String v = 'x']) => a == 1 ? v : (a == -1 ? '−$v' : '${numText(a)}$v');

/// 값 보기 5지선다: 작은 값부터 오름차순으로 놓고, 정답이 몇 번째에 올지는 고르게 정한다.
/// 값이 같거나 글이 같은 오답은 뺀다. 정답이 유독 가장 긴 보기가 되지 않도록 긴 오답을 하나 섞는다.
ElemProblem valChoice(Random r, String prompt, RV ans, Iterable<RV> wrong, String why, {ElemFigure? figure, ElemFigure? solutionFigure}) {
  final pool = <RV>[];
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
  final picked = [...lo.take(t), ...hi.take(4 - t)];
  // 정답이 가장 긴 보기면, 같은 쪽 남은 오답 가운데 정답보다 긴 것과 하나 바꾼다.
  int len(RV v) => v.text.length;
  if (picked.every((p) => len(p) < len(ans))) {
    final spare = [...lo.skip(t), ...hi.skip(4 - t)].where((s) => len(s) >= len(ans)).toList();
    for (final s in spare) {
      final side = s.value < ans.value;
      final j = picked.indexWhere((p) => (p.value < ans.value) == side);
      if (j >= 0) {
        picked[j] = s;
        break;
      }
    }
  }
  final all = [...picked, ans]..sort((a, b) => a.value.compareTo(b.value));
  final isFrac = RegExp(r'^−?\{\d+/\d+\}$').hasMatch(ans.text);
  return h1Fixed(isFrac && !prompt.contains('기약분수') ? '$prompt (기약분수로)' : prompt, ans.text, [for (final v in all) v.text], why,
      figure: figure, solutionFigure: solutionFigure);
}

/// 유리수 값을 [valChoice]용 오답 목록으로.
List<RV> rvsFr(Iterable<Fr> xs) => [for (final x in xs) rvFr(x)];

/// 유리수 답: 0 이상의 정수면 숫자 입력, 아니면 값 보기 5지선다(오름차순).
ElemProblem frQ(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  if (ans.isInt && ans.n >= 0) return numQ(prompt, ans.n, why, figure: figure);
  return valChoice(r, prompt, rvFr(ans), [...rvsFr(wrong), for (final d in const [1, -1, 2, -2, 3, -3]) rvFr(ans + fi(d)), rvFr(ans * fi(2)), rvFr(-ans)], why,
      figure: figure);
}

/// 유리수 답을 언제나 5지선다로(개념 이해 단계용).
ElemProblem frPick(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) =>
    valChoice(r, prompt, rvFr(ans), [...rvsFr(wrong), for (final d in const [1, -1, 2, -2, 3, -3]) rvFr(ans + fi(d)), rvFr(ans * fi(2)), rvFr(-ans)], why,
        figure: figure);

/// 유리수 일반 오답 묶음.
List<Fr> frNear(Fr v) => [-v, v + fi(1), v - fi(1), v * fi(2), v + Fr(1, 2), v - Fr(1, 2), v * Fr(1, 2)];

/// 문자식 보기 5지선다(순서는 섞는다 — 문자식은 크기 순서가 없다).
ElemProblem exprChoice(Random r, String prompt, String ans, Iterable<String> wrong, String why, {ElemFigure? figure}) =>
    h1Choice(r, prompt, ans, wrong, why, figure: figure);

/// 분수 글(분자 · 분모가 식이어도 된다): fracE('x', '2') → {x/2}.
String fracE(String n, String d) => '{$n/$d}';

/// x → a 극한 기호(글 a).
String limXT(String a) => 'lim_{x→$a}';

/// 급수 몸통 글: ser('{1/n(n + 1)}') → ∑_{n=1}{∞} {1/n(n + 1)}.
String ser(String body) => '$kSer $body';

/// 수열 극한 글: limN('{2n + 1/n}') → lim_{n→∞} {2n + 1/n}.
String limN(String body) => '$kLimN $body';

/// 일차식 an + b 글(변수 n).
String linN(int a, int b) => lin(a, b, 'n');

/// 그림: 곡선 y = eˣ(밑 e, 평행이동 없음).
ElemPlaneFigure expFig({List<(String, int, int)> points = const [], int range = 4}) =>
    ElemPlaneFigure(range: range, points: points, curves: const [ElemPlaneCurve.exp(e, 0, 0)]);

/// 그림: 곡선 y = ln x.
ElemPlaneFigure lnFig({List<(String, int, int)> points = const [], int range = 4}) =>
    ElemPlaneFigure(range: range, points: points, curves: const [ElemPlaneCurve.log(e, 0, 0)]);

/// 음수 유리수는 괄호로: par0(Fr(−1, 2)) → (−{1/2}).
String par0(Fr v) => v.sign < 0 ? '(${v.text})' : v.text;

/// π의 유리수배 글: piK(Fr(1, 2)) → {π/2}, piK(Fr(3, 1)) → 3π, piK(Fr(3, 2)) → {3π/2}.
String piK(Fr k) {
  if (k.isZero) return '0';
  final a = k.n.abs();
  final top = a == 1 ? 'π' : '$aπ';
  final body = k.d == 1 ? top : '{$top/${k.d}}';
  return k.n < 0 ? '−$body' : body;
}

/// π의 유리수배 값 보기.
RV rvPi(Fr k) => RV(piK(k), k.n / k.d * pi);

/// 정적분 글: integ('0', '1', 'xeˣ') → ∫_{0}{1} xeˣdx.
/// 몸통이 변수 글자(x)로 끝나면 dx 앞을 띄운다: ∫_{0}{π} sin x dx, ∫_{0}{1} eˣdx.
String integ(String a, String b, String body) => '∫_{$a}{$b} $body${RegExp(r'[a-z]$').hasMatch(body) ? ' ' : ''}dx';

/// 「~이고/~고」.
String figo(Object w) => '$w${fnBatchim(w) ? '이고' : '고'}';

/// (x + c)eˣ 글: c = 0이면 xeˣ.
String xeT(int c) => c == 0 ? 'xeˣ' : '(x${tail(c)})eˣ';

// ───────────────────────── 기약분수 정리 ─────────────────────────

final RegExp _intFrac = RegExp(r'\{(\d+)/(\d+)\}');

/// 숫자 글 끝 글자의 받침 유무(영 · 일 · 이 · 삼 · 사 · 오 · 육 · 칠 · 팔 · 구). 분수 {a/b}는 「b분의 a」라 a의 끝 숫자.
bool _numBatchim(String t) {
  final m = RegExp(r'(\d)\D*$').firstMatch(t.replaceAll(RegExp(r'/\d+\}$'), '}'));
  if (m == null) return true;
  return const [true, true, false, true, false, false, true, true, true, false][int.parse(m.group(1)!)];
}

bool _numRieul(String t) {
  final m = RegExp(r'(\d)\D*$').firstMatch(t.replaceAll(RegExp(r'/\d+\}$'), '}'));
  return m != null && const {'1', '7', '8'}.contains(m.group(1));
}

/// 숫자 글 [t] 바로 뒤 조사를 받침에 맞게 고친다(예요/이에요 · 로/으로 · 가/이 · 는/은 · 를/을 · 와/과 · 라/이라 · 고/이고).
String _fixParticle(String t, String rest) {
  final b = _numBatchim(t);
  const pairs = [('이에요', '예요'), ('이라', '라'), ('이고', '고'), ('으로', '로'), ('이', '가'), ('은', '는'), ('을', '를'), ('과', '와')];
  for (final (withB, noB) in pairs) {
    for (final cur in [withB, noB]) {
      if (!rest.startsWith(cur)) continue;
      final after = rest.substring(cur.length);
      final standalone = cur.endsWith('요') || cur == '이라' || cur == '라' || cur == '이고' || cur == '고' || after.isEmpty || !RegExp(r'^[가-힣]').hasMatch(after);
      if (!standalone) return rest;
      if (cur == '이' && after.startsWith('므로')) return rest;
      final want = withB == '으로' ? ((b && !_numRieul(t)) ? '으로' : '로') : (b ? withB : noB);
      return '$want$after';
    }
  }
  return rest;
}

/// 글 속 정수 분수 {a/b}를 기약분수로 정리한다. 「{6/2} = 3」처럼 바로 뒤에 같은 값이 이어지면 앞 분수를 지우고,
/// 계수 {1/1}은 지우며, 바뀐 수 뒤 조사를 받침에 맞게 고친다. 정답 · 보기 글은 건드리지 않는다.
String tidyFractions(String s) {
  var out = s;
  for (var guard = 0; guard < 50; guard++) {
    Match? hit;
    for (final m in _intFrac.allMatches(out)) {
      final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
      if (b == 0) continue;
      if (b == 1 || a.gcd(b) != 1) {
        hit = m;
        break;
      }
    }
    if (hit == null) return out;
    final a = int.parse(hit.group(1)!), b = int.parse(hit.group(2)!);
    final g = a.gcd(b);
    final red = (b ~/ g) == 1 ? '${a ~/ g}' : '{${a ~/ g}/${b ~/ g}}';
    final before = out.substring(0, hit.start);
    final rest = out.substring(hit.end);
    final neg = before.endsWith('−');
    final same = RegExp('^ = ${neg ? '−' : ''}${RegExp.escape(red)}(?![0-9/])');
    if (same.hasMatch(rest)) {
      // 「{6/2} = 3」 → 「3」
      out = (neg ? before.substring(0, before.length - 1) : before) + rest.substring(3);
      continue;
    }
    if (red == '1' && RegExp(r'^[a-zA-Zπ√(eㄱ-ㅎ]').hasMatch(rest) && !rest.startsWith('(')) {
      out = before + rest;
      continue;
    }
    out = before + red + _fixParticle(red, rest);
  }
  return out;
}

/// 문항 글 · 풀이의 정수 분수를 기약분수로 정리한 같은 문항.
ElemProblem tidyProblem(ElemProblem p) {
  final pr = tidyFractions(p.prompt), ex = tidyFractions(p.explanation);
  if (pr == p.prompt && ex == p.explanation) return p;
  return ElemProblem(
    prompt: pr,
    answer: p.answer,
    explanation: ex,
    choices: p.choices,
    figure: p.figure,
    signed: p.signed,
    choiceFigures: p.choiceFigures,
    solutionFigure: p.solutionFigure,
    figurePlacement: p.figurePlacement,
    ox: p.ox,
  );
}

/// 생성기 출력에 [tidyProblem]을 씌운다.
ElemGen tidyGen(ElemGen g) => (r, i) => tidyProblem(g(r, i));
