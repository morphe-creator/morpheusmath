/// 중3 2학기 — 통계(대푯값 · 산포도 · 상자그림 · 산점도와 상관관계) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-stat.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수04-07] 분산 · 표준편차, [9수04-08] 상자그림(사분위수), [9수04-09] 산점도 · 상관관계.
/// 01 대푯값은 중1 [9수04-01]을 산포도로 잇는 다리(평균 · 중앙값 · 최빈값을 거꾸로 쓰고 고르기)로 둔다.
/// 자료는 편차부터 만들어 평균 · 분산이 언제나 정수가 되게 하고, 표준편차는 정수 또는 a√{b} 꼴이다.
/// 사분위수는 교과서 방식: 중앙값을 기준으로 나눈 아래쪽(위쪽) 절반의 중앙값(변량이 홀수 개이면 중앙값은 빼고 나눈다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_geo3_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

// ───────────────────────── 자료 도구 ─────────────────────────

/// 화면에 쓰는 자료 목록(음수는 −).
String _ls(List<int> xs) => xs.map(sgn).join(', ');

int _sum(List<int> xs) => xs.fold(0, (a, b) => a + b);

/// 덧셈 식 글: 음수는 괄호로 싼다(2 + (−3) + 4).
String _addS(List<int> xs) => xs.map((e) => e < 0 ? '(${sgn(e)})' : '$e').join(' + ');

/// 정렬된 자료의 중앙값의 두 배(짝수 개이면 가운데 두 값의 합).
int _med2(List<int> sorted) {
  final n = sorted.length;
  return n.isOdd ? 2 * sorted[n ~/ 2] : sorted[n ~/ 2 - 1] + sorted[n ~/ 2];
}

/// 아래쪽 · 위쪽 절반(홀수 개이면 중앙값을 뺀다).
(List<int>, List<int>) _halves(List<int> sorted) {
  final n = sorted.length;
  return (sorted.sublist(0, n ~/ 2), sorted.sublist((n + 1) ~/ 2));
}

/// 합이 0 이고 크기가 [k] 이하인 편차 [n]개(모두 0 은 아님).
List<int> _devs(Random r, int n, int k) {
  while (true) {
    final d = [for (var i = 0; i < n - 1; i++) rnd(r, -k, k)];
    final last = -_sum(d);
    if (last.abs() > k) continue;
    d.add(last);
    if (d.every((e) => e == 0)) continue;
    return d;
  }
}

/// 분산(편차의 제곱의 평균)이 자연수인 편차. [square] 이면 분산이 제곱수, [radical] 이면 제곱수가 아니다.
List<int> _devsVar(Random r, int n, int k, {bool square = false, bool radical = false}) {
  while (true) {
    final d = _devs(r, n, k);
    final s = _sum([for (final e in d) e * e]);
    if (s % n != 0) continue;
    final v = s ~/ n;
    if (square && !isSq(v)) continue;
    if (radical && isSq(v)) continue;
    return d;
  }
}

int _ss(List<int> d) => _sum([for (final e in d) e * e]);

/// 표준편차 √{v} 의 가장 간단한 꼴.
String _sd(int v) {
  final (k, s) = sqParts(v);
  return rad(k, s);
}

/// 편차 목록 글(음수는 괄호): 2, (−3), …의 제곱.
String _sqSum(List<int> d) => d.map((e) => e < 0 ? '(${sgn(e)})^{2}' : '$e^{2}').join(' + ');

/// 평균 계산 풀이.
String _meanWhy(List<int> xs, int m) => '평균 = (${_addS(xs)}) ÷ ${xs.length} = ${_sum(xs)} ÷ ${xs.length} = $m';

/// 분산 계산 풀이(평균 → 편차 → 제곱의 합 → 분산).
String _varWhy(List<int> xs, int m) {
  final d = [for (final x in xs) x - m];
  return '${_meanWhy(xs, m)}. 편차는 ${_ls(d)}, 편차의 제곱의 합은 ${_sqSum(d)} = ${_ss(d)}. 분산 = ${_ss(d)} ÷ ${xs.length} = ${_ss(d) ~/ xs.length}';
}

/// 음수가 답일 수 있는 수 입력(숫자판에 − 키).
ElemProblem _signedQ(String prompt, int answer, String explanation, {ElemFigure? figure}) =>
    ElemProblem(prompt: prompt, answer: '$answer', explanation: explanation, figure: figure, signed: true);

/// 가로 도수표: 첫 칸은 머리 이름, 나머지는 변량 · 도수.
ElemTableFigure _freqTable(String head, List<int> xs, String countHead, List<int> fs, {String caption = ''}) =>
    ElemTableFigure([head, for (final x in xs) '$x'], [
      [countHead, for (final f in fs) '$f'],
    ], caption: caption);

/// 학생 이름 A, B, C, …
List<String> _names(int n) => [for (var i = 0; i < n; i++) String.fromCharCode(65 + i)];

const List<String> _subjects = ['수학', '영어', '과학', '국어', '사회'];

/// 시험 이름(두 반 비교 문제 글).
const List<String> _exams = ['중간고사', '기말고사', '수행평가', '단원 평가'];

/// 조사한 무리(문제 글마다 달라지게).
const List<String> _groups = ['1반', '2반', '3반', '4반', '5반', '6반', '수학 동아리', '과학 동아리', '방송부', '독서 동아리'];

/// 그림 자료는 문제 글에서 정한다: 같은 글이면 같은 그림(세트 안에서 글이 같은데 그림만 다른 문항이 생기지 않는다).
/// [make] 가 null 을 돌려주면(조건에 안 맞으면) 다음 씨앗으로 다시 만든다.
T _fromText<T>(String text, T? Function(Random r) make) {
  for (var salt = 0;; salt++) {
    final v = make(Random(textSeed(text) * 37 + salt));
    if (v != null) return v;
  }
}

// ───────────────────────── 01 대푯값 ─────────────────────────

/// 평균이 정수인 자료 [n]개(서로 다른 값이 많게).
(List<int>, int) _meanData(Random r, int n, {int lo = 40, int hi = 90, int k = 9}) {
  while (true) {
    final m = rnd(r, lo, hi);
    final xs = [for (final e in _devs(r, n, k)) m + e];
    if (xs.toSet().length < n - 1) continue;
    return (xs, m);
  }
}

ElemProblem _st1a(Random r, int i) {
  while (true) {
    switch (i % 5) {
      case 0:
        final (xs, m) = _meanData(r, rnd(r, 5, 7));
        return numQ('자료 ${_ls(xs)}의 평균은?', m, _meanWhy(xs, m));
      case 1:
        // 홀수 개: 크기순 가운데 값.
        final n = pick(r, const [5, 7, 9]);
        final xs = [for (var k = 0; k < n; k++) rnd(r, 10, 60)];
        if (xs.toSet().length < n) continue;
        final s = [...xs]..sort();
        return numQ('자료 ${_ls(xs)}의 중앙값은?', s[n ~/ 2],
            '작은 값부터 나열하면 ${_ls(s)}. 변량이 $n개(홀수)이니까 ${n ~/ 2 + 1}번째 값 ${yo('${s[n ~/ 2]}')}');
      case 2:
        // 짝수 개: 가운데 두 값의 평균(정수가 되게).
        final n = pick(r, const [6, 8]);
        final xs = [for (var k = 0; k < n; k++) rnd(r, 10, 60)];
        if (xs.toSet().length < n) continue;
        final s = [...xs]..sort();
        final m2 = _med2(s);
        if (m2.isOdd) continue;
        return numQ('자료 ${_ls(xs)}의 중앙값은?', m2 ~/ 2,
            '작은 값부터 나열하면 ${_ls(s)}. 변량이 $n개(짝수)이니까 ${n ~/ 2}번째와 ${n ~/ 2 + 1}번째 값의 평균 (${s[n ~/ 2 - 1]} + ${s[n ~/ 2]}) ÷ 2 = ${m2 ~/ 2}');
      case 3:
        // 표에서 최빈값.
        final pr = '표는 ${pick(r, _groups)} 학생들의 ${pick(r, _subjects)} 수행평가 점수를 조사한 거예요. 최빈값은 몇 점일까요?';
        final (xs, fs) = _fromText(pr, (q) {
          final base = rnd(q, 3, 6);
          final fs = [for (var k = 0; k < 5; k++) rnd(q, 1, 7)];
          final top = fs.reduce(max);
          return fs.where((f) => f == top).length == 1 ? ([for (var k = 0; k < 5; k++) base + k], fs) : null;
        });
        final top = fs.reduce(max);
        final mode = xs[fs.indexOf(top)];
        return numQ(pr, mode, '도수가 가장 큰 값을 찾아요. 학생 수가 $top명으로 가장 많은 점수는 $mode점',
            figure: _freqTable('점수(점)', xs, '학생 수(명)', fs));
      default:
        // 표에서 평균: Σxf ÷ Σf 가 정수.
        final pr = '표는 ${pick(r, _groups)} 학생들의 ${pick(r, _subjects)} 쪽지 시험 점수예요. 평균은 몇 점일까요?';
        final (xs, fs) = _fromText(pr, (q) {
          final base = rnd(q, 4, 7);
          final fs = [for (var k = 0; k < 4; k++) rnd(q, 1, 6)];
          final t = _sum([for (var k = 0; k < 4; k++) (base + k) * fs[k]]);
          return t % _sum(fs) == 0 ? ([for (var k = 0; k < 4; k++) base + k], fs) : null;
        });
        final n = _sum(fs);
        final t = _sum([for (var k = 0; k < 4; k++) xs[k] * fs[k]]);
        return numQ(pr, t ~/ n,
            '(점수 × 학생 수)의 합은 ${[for (var k = 0; k < 4; k++) '${xs[k]} × ${fs[k]}'].join(' + ')} = $t, 학생 수는 $n명이니까 평균 = $t ÷ $n = ${t ~/ n}',
            figure: _freqTable('점수(점)', xs, '학생 수(명)', fs));
    }
  }
}

ElemProblem _st1b(Random r, int i) {
  while (true) {
    switch (i % 5) {
      case 0:
        // 평균을 알 때 모르는 변량.
        final (xs, m) = _meanData(r, rnd(r, 4, 6));
        final at = r.nextInt(xs.length);
        final shown = [for (var k = 0; k < xs.length; k++) k == at ? 'x' : sgn(xs[k])];
        final others = [for (var k = 0; k < xs.length; k++) if (k != at) xs[k]];
        // 답이 글에 이미 나온 수이면 다시(어림으로 맞히지 않게).
        if (others.contains(xs[at]) || xs[at] == m) continue;
        return numQ('자료 ${shown.join(', ')}의 평균이 $m일 때, x의 값은?', xs[at],
            '변량의 합은 평균 × 개수 = $m × ${xs.length} = ${m * xs.length}이니까 x = ${m * xs.length} − ${_sum(others)} = ${xs[at]}');
      case 1:
        // 중앙값을 알 때 모르는 변량(짝수 개, 가운데 두 값 중 하나가 x).
        final n = pick(r, const [4, 6]);
        final s = [for (var k = 0; k < n; k++) rnd(r, 2, 40)]..sort();
        if (s.toSet().length < n) continue;
        final m2 = _med2(s);
        if (m2.isOdd) continue;
        final at = n ~/ 2 - 1;
        final shown = [for (var k = 0; k < n; k++) k == at ? 'x' : '${s[k]}'];
        return numQ('작은 값부터 차례로 나열한 자료 ${shown.join(', ')}의 중앙값이 ${m2 ~/ 2}일 때, x의 값은?', s[at],
            '변량이 $n개이니까 중앙값은 x와 ${s[at + 1]}의 평균이에요. (x + ${s[at + 1]}) ÷ 2 = ${m2 ~/ 2}에서 x = $m2 − ${s[at + 1]} = ${s[at]}');
      case 2:
        // 한 명이 더 들어올 때.
        final int n = rnd(r, 4, 9);
        final int m = rnd(r, 60, 85);
        final int m2 = m + pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
        final int x = (n + 1) * m2 - n * m;
        if (x < 20 || x > 100) continue;
        return numQ('학생 $n명의 평균 점수가 $m점이에요. 한 명이 더 들어와 ${n + 1}명의 평균이 $m2점이 되었을 때, 새로 들어온 학생의 점수는 몇 점일까요?', x,
            '$n명의 합은 $m × $n = ${m * n}, ${n + 1}명의 합은 $m2 × ${n + 1} = ${m2 * (n + 1)}. 새 학생의 점수 = ${m2 * (n + 1)} − ${m * n} = $x');
      case 3:
        // 극단적인 값 → 중앙값.
        final xs = [for (var k = 0; k < 5; k++) rnd(r, 2, 12)];
        if (xs.toSet().length < 5) continue;
        final out = rnd(r, 80, 99);
        final all = [...xs, out]..shuffle(r);
        return midChoiceQ(r, '자료 ${_ls(all)}에서 자료 전체의 중심 경향을 가장 잘 나타내는 대푯값은?', '중앙값', const ['평균', '최빈값', '범위', '분산'],
            '$out처럼 극단적인 값이 있으면 평균이 그쪽으로 끌려가요. 같은 값이 없어 최빈값도 없으니까 중앙값이 알맞아요');
      default:
        // 막대그래프 → 최빈값(가장 많이 준비할 치수).
        final (shop, item) = (pick(r, const ['가', '나', '다', '라', '마', '바']), pick(r, const ['운동화', '실내화', '구두', '샌들']));
        final pr = '그래프는 $shop 가게에서 지난달 팔린 $item의 치수별 켤레 수예요. 다음 달에 가장 많이 준비할 치수를 대푯값으로 정할 때, 몇 mm일까요?';
        final (labels, fs) = _fromText(pr, (q) {
          final base = pick(q, const [230, 235, 240]);
          final fs = [for (var k = 0; k < 5; k++) rnd(q, 2, 12)];
          final top = fs.reduce(max);
          return fs.where((f) => f == top).length == 1 ? ([for (var k = 0; k < 5; k++) base + 5 * k], fs) : null;
        });
        final top = fs.reduce(max);
        final mode = labels[fs.indexOf(top)];
        return numQ(pr, mode,
            '가장 많이 팔린 치수, 곧 최빈값을 골라요. $top켤레로 가장 많은 치수는 $mode mm',
            figure: ElemBarGraphFigure([for (final l in labels) '$l'], fs, step: 2, unit: '켤레'));
    }
  }
}

final ElemTree _m3St1 = manuscriptTree(
  id: '중3-통계-01',
  title: '대푯값',
  codes: const ['9수04-01'],
  summary: '자료 전체의 특징을 하나의 수로 나타낸 값을 대푯값이라고 해요. 평균은 변량의 합을 개수로 나눈 값, '
      '중앙값은 크기순 가운데 값(짝수 개면 가운데 두 값의 평균), 최빈값은 가장 자주 나타나는 값이에요. 중앙값은 평균보다 극단값의 영향을 덜 받아요.',
  legacy: const [],
  stages: [
    stage('중3-통계-01', 'compute', _c, '평균 · 중앙값 · 최빈값', 22, 'M3-STAT-01-C', _st1a),
    stage('중3-통계-01', 'compute2', _c, '대푯값 거꾸로 · 고르기', 26, 'M3-STAT-01-C2', _st1b),
  ],
);

// ───────────────────────── 02 산포도 ─────────────────────────

/// 분산이 정수인 자료(평균 [m] 둘레).
(List<int>, int, List<int>) _varData(Random r, int n, {int k = 4, bool square = false, bool radical = false, int lo = 5, int hi = 20}) {
  // 변량이 모두 자연수가 되게 평균은 편차의 크기보다 크게.
  final m = rnd(r, max(lo, k + 1), max(hi, k + 6));
  final d = _devsVar(r, n, k, square: square, radical: radical);
  return ([for (final e in d) m + e], m, d);
}

ElemProblem _st2a(Random r, int i) {
  while (true) {
    switch (i % 5) {
      case 0:
        // 한 변량의 편차.
        final (xs, m) = _meanData(r, 5, lo: 10, hi: 30, k: 6);
        final at = r.nextInt(5);
        final d = xs[at] - m;
        if (d == 0) continue;
        return _signedQ('자료 ${_ls(xs)}에서 변량 ${xs[at]}의 편차는?', d, '${_meanWhy(xs, m)}. 편차 = 변량 − 평균 = ${xs[at]} − $m = ${sgn(d)}');
      case 1:
        // 편차의 합은 0.
        final d = _devs(r, rnd(r, 4, 6), 6);
        final at = r.nextInt(d.length);
        if (d[at] == 0) continue;
        final shown = [for (var k = 0; k < d.length; k++) k == at ? 'x' : sgn(d[k])];
        final others = [for (var k = 0; k < d.length; k++) if (k != at) d[k]];
        if (others.any((e) => e.abs() == d[at].abs())) continue;
        return _signedQ('어떤 자료의 편차가 차례로 ${shown.join(', ')}일 때, x의 값은?', d[at],
            '편차의 합은 언제나 0이에요. ${_addS(others)} + x = 0에서 x = ${sgn(d[at])}');
      case 2:
        final (xs, m, _) = _varData(r, rnd(r, 4, 6));
        return numQ('자료 ${_ls(xs)}의 분산은?', _ss([for (final x in xs) x - m]) ~/ xs.length, _varWhy(xs, m));
      case 3:
        // 편차 표 → 분산.
        final n = rnd(r, 4, 6);
        final pr = '표는 ${pick(r, _groups)} 학생 $n명의 ${pick(r, _subjects)} 점수의 편차예요. 분산은?';
        final d = _fromText(pr, (q) => _devsVar(q, n, 5));
        final v = _ss(d) ~/ n;
        return numQ(pr, v,
            '분산은 편차의 제곱의 평균이에요. (${_sqSum(d)}) ÷ $n = ${_ss(d)} ÷ $n = $v',
            figure: ElemTableFigure(['학생', ..._names(n)], [
              ['편차(점)', ...d.map(sgn)],
            ]));
      default:
        // 편차 표의 빈칸.
        final n = rnd(r, 4, 6);
        final at = r.nextInt(n);
        final names = _names(n);
        final pr = '표는 ${pick(r, _groups)} 학생 $n명의 ${pick(r, const ['턱걸이', '윗몸 일으키기', '팔굽혀펴기'])} 기록의 편차예요. 학생 ${names[at]}의 편차는?';
        final d = _fromText(pr, (q) {
          final d = _devs(q, n, 6);
          return d[at] == 0 ? null : d;
        });
        final others = [for (var k = 0; k < n; k++) if (k != at) d[k]];
        return _signedQ(pr, d[at],
            '편차의 합은 0이니까 ${_addS(others)} + (${names[at]}의 편차) = 0, ${names[at]}의 편차는 ${sgn(d[at])}',
            figure: ElemTableFigure(['학생', ...names], [
              ['편차(회)', for (var k = 0; k < n; k++) k == at ? '' : sgn(d[k])],
            ], blankRow: 0, blankCol: at + 1));
    }
  }
}

ElemProblem _st2b(Random r, int i) {
  while (true) {
    switch (i % 5) {
      case 0:
        final (xs, m, d) = _varData(r, rnd(r, 4, 6), k: 6, square: true);
        final v = _ss(d) ~/ xs.length;
        return numQ('자료 ${_ls(xs)}의 표준편차는?', isqrt(v), '${_varWhy(xs, m)}. 표준편차 = √{$v} = ${isqrt(v)}');
      case 1:
        final (xs, m, d) = _varData(r, rnd(r, 4, 5), radical: true);
        final v = _ss(d) ~/ xs.length;
        if (v < 2) continue;
        return strQ('자료 ${_ls(xs)}의 표준편차는?', _sd(v), '${_varWhy(xs, m)}. 표준편차 = √{$v}${_sd(v) == '√{$v}' ? '' : ' = ${_sd(v)}'}');
      case 2:
        // 편차의 제곱의 합과 개수 → 표준편차.
        final n = rnd(r, 4, 10);
        final v = rnd(r, 2, 20);
        final s = n * v;
        final ans = _sd(v);
        final p = '변량이 $n개이고 편차의 제곱의 합이 $s인 자료의 표준편차는?';
        final why = '분산 = $s ÷ $n = $v, 표준편차 = √{$v}${ans == '√{$v}' ? '' : ' = $ans'}';
        return isSq(v) ? numQ(p, isqrt(v), why) : strQ(p, ans, why);
      case 3:
        // 도수표 → 분산(편차의 합이 0 이 되게 도수를 고른다).
        final pr = '표는 ${pick(r, _groups)} 학생들의 ${pick(r, const ['과녁 맞히기', '자유투', '제기차기', '공 던지기'])} 점수예요. 분산은?';
        final (m, fs) = _fromText(pr, (q) {
          final fs = [for (var k = 0; k < 5; k++) rnd(q, 1, 5)];
          if (_sum([for (var k = 0; k < 5; k++) (k - 2) * fs[k]]) != 0) return null;
          if (_sum([for (var k = 0; k < 5; k++) (k - 2) * (k - 2) * fs[k]]) % _sum(fs) != 0) return null;
          return (rnd(q, 5, 8), fs);
        });
        final xs = [m - 2, m - 1, m, m + 1, m + 2];
        final n = _sum(fs);
        final s = _sum([for (var k = 0; k < 5; k++) (k - 2) * (k - 2) * fs[k]]);
        return numQ(pr, s ~/ n,
            '평균은 (${[for (var k = 0; k < 5; k++) '${xs[k]} × ${fs[k]}'].join(' + ')}) ÷ $n = $m. '
            '(편차의 제곱 × 도수)의 합은 ${[for (var k = 0; k < 5; k++) '${(k - 2) * (k - 2)} × ${fs[k]}'].join(' + ')} = $s, 분산 = $s ÷ $n = ${s ~/ n}',
            figure: _freqTable('점수(점)', xs, '학생 수(명)', fs));
      default:
        // 평균이 같은 두 반: 더 고르게 분포된 반.
        final m = rnd(r, 6, 14);
        final da = _devsVar(r, 5, 2), db = _devsVar(r, 5, 5);
        final va = _ss(da) ~/ 5, vb = _ss(db) ~/ 5;
        if (va == vb) continue;
        final swap = r.nextBool();
        final (d1, d2) = swap ? (db, da) : (da, db);
        final a = [for (final e in d1) m + e], b = [for (final e in d2) m + e];
        final v1 = _ss(d1) ~/ 5, v2 = _ss(d2) ~/ 5;
        final ans = v1 < v2 ? '1반' : '2반';
        return choiceQ(r, '1반 학생 5명의 독서 권수는 ${_ls(a)}권이고, 2반 학생 5명의 독서 권수는 ${_ls(b)}권이에요. 독서 권수가 더 고르게 분포된 반은?', ans,
            [ans == '1반' ? '2반' : '1반', '알 수 없다'],
            '두 반의 평균은 모두 $m권이에요. 분산은 1반 ${_ss(d1)} ÷ 5 = $v1, 2반 ${_ss(d2)} ÷ 5 = $v2. 분산이 작은 ${ig(ans)} 더 고르게 분포되어 있어요');
    }
  }
}

final ElemTree _m3St2 = manuscriptTree(
  id: '중3-통계-02',
  title: '산포도 — 분산과 표준편차',
  codes: const ['9수04-07'],
  summary: '변량이 흩어진 정도를 하나의 수로 나타낸 값을 산포도라고 해요. 편차는 변량에서 평균을 뺀 값이고 그 합은 언제나 0이에요. '
      '분산은 편차의 제곱의 평균, 표준편차는 분산의 음이 아닌 제곱근이에요. 분산 · 표준편차가 작을수록 자료가 평균 가까이 모여 있어요.',
  legacy: const ['M-ST-07', 'M-ST-08'],
  stages: [
    stage('중3-통계-02', 'compute', _c, '편차와 분산', 26, 'M3-STAT-02-C', _st2a),
    stage('중3-통계-02', 'compute2', _c, '표준편차와 비교', 30, 'M3-STAT-02-C2', _st2b),
  ],
);

// ───────────────────────── 03 상자그림 ─────────────────────────

/// 다섯 수치가 모두 정수인 자료: 홀수 개(7 · 11)이면 언제나, 짝수 개(8 · 12)이면 가운데 합이 짝수인 것만.
List<int> _quartileData(Random r, {int lo = 10, int hi = 60}) {
  while (true) {
    final n = pick(r, const [7, 8, 11, 12]);
    final xs = [for (var k = 0; k < n; k++) rnd(r, lo, hi)];
    if (xs.toSet().length < n) continue;
    final s = [...xs]..sort();
    final (a, b) = _halves(s);
    if (_med2(s).isOdd || _med2(a).isOdd || _med2(b).isOdd) continue;
    return xs;
  }
}

/// 정렬된 자료의 다섯 수치.
(int, int, int, int, int) _five(List<int> s) {
  final (a, b) = _halves(s);
  return (s.first, _med2(a) ~/ 2, _med2(s) ~/ 2, _med2(b) ~/ 2, s.last);
}

String _quartWhy(List<int> s) {
  final (a, b) = _halves(s);
  final (_, q1, md, q3, _) = _five(s);
  final mid = s.length.isOdd ? '중앙값 ${eul('$md')} 빼고 ' : '';
  return '작은 값부터 ${_ls(s)}. 중앙값은 $md이고, $mid아래쪽 ${_ls(a)}의 중앙값이 제1사분위수 $q1, 위쪽 ${_ls(b)}의 중앙값이 제3사분위수 $q3';
}

/// 다섯 수치로 상자그림 하나.
ElemBoxPlotFigure _boxFig(List<ElemBox> boxes, {String unit = '점', bool values = true}) {
  final lo = boxes.map((b) => b.$2).reduce(min), hi = boxes.map((b) => b.$6).reduce(max);
  final step = hi - lo > 60 ? 10 : 5;
  final a = lo ~/ step * step, z = (hi + step - 1) ~/ step * step;
  return ElemBoxPlotFigure(boxes, min: a, max: z == a ? a + step : z, step: step, unit: unit, values: values);
}

/// 그럴듯한 다섯 수치(최솟값 < Q1 < 중앙값 < Q3 < 최댓값), 5의 배수가 아니어도 된다.
ElemBox _randBox(Random r, String name, {int lo = 30, int hi = 100}) {
  while (true) {
    final v = [for (var k = 0; k < 5; k++) rnd(r, lo, hi)]..sort();
    if (v.toSet().length < 5) continue;
    if (v[4] - v[0] < 25) continue;
    // 상자 둘레 수 글자가 겹치지 않게 이웃한 두 수치는 4 이상 떨어뜨린다.
    if ([for (var k = 1; k < 5; k++) v[k] - v[k - 1]].any((g) => g < 4)) continue;
    return (name, v[0], v[1], v[2], v[3], v[4]);
  }
}

ElemProblem _st3a(Random r, int i) {
  while (true) {
    final xs = _quartileData(r);
    final s = [...xs]..sort();
    final (mn, q1, md, q3, mx) = _five(s);
    final why = _quartWhy(s);
    switch (i % 5) {
      case 0:
        return numQ('자료 ${_ls(xs)}의 제1사분위수는?', q1, why);
      case 1:
        return numQ('자료 ${_ls(xs)}의 제3사분위수는?', q3, why);
      case 2:
        return numQ('자료 ${_ls(xs)}의 사분위수 범위는?', q3 - q1, '$why. 사분위수 범위 = $q3 − $q1 = ${q3 - q1}');
      case 3:
        if (s.length.isOdd) continue;
        return numQ('자료 ${_ls(xs)}의 중앙값은?', md, why);
      default:
        // 자료에 맞는 상자그림 고르기(그림 객관식).
        final right = ('', mn, q1, md, q3, mx);
        final wrongs = <ElemBox>[
          ('', mn, s[1], md, s[s.length - 2], mx), // 사분위수 대신 둘째 값
          ('', mn, q1, _sum(s) ~/ s.length == md ? md + 1 : _sum(s) ~/ s.length, q3, mx), // 중앙값 대신 평균(내림)
          ('', mn, q1 - 2, md, q3 + 2, mx),
          ('', mn, q1, md, q3, mx + (mx - mn >= 8 ? 4 : 6)), // 최댓값을 더 크게 잡음
        ];
        final opts = <String, ElemBox>{_boxLabel(right): right};
        for (final w in wrongs) {
          if (w.$3 <= w.$2 || w.$5 >= w.$6 || w.$4 <= w.$3 || w.$4 >= w.$5) continue;
          opts.putIfAbsent(_boxLabel(w), () => w);
        }
        if (opts.length < 5) continue;
        final keys = opts.keys.toList();
        final axis = _boxFig(opts.values.toList());
        return midFigureChoiceQ(r, '자료 ${_ls(xs)}의 상자그림으로 알맞은 것은?', keys.first, keys.skip(1),
            (c) => ElemBoxPlotFigure([opts[c]!], min: axis.min, max: axis.max, step: axis.step, unit: '점'),
            '$why. 최솟값 $mn, 최댓값 $mx까지 모두 맞는 그림을 골라요');
    }
  }
}

/// 상자그림 보기 글(채점 · 중복 판정용): 다섯 수치.
String _boxLabel(ElemBox b) => '${b.$2}, ${b.$3}, ${b.$4}, ${b.$5}, ${b.$6}';

ElemProblem _st3b(Random r, int i) {
  while (true) {
    final g = pick(r, _groups);
    switch (i % 5) {
      case 0:
        final pr = '상자그림은 $g 학생들의 ${pick(r, _subjects)} 점수를 나타낸 거예요. 사분위수 범위는 몇 점일까요?';
        final b = _fromText(pr, (q) => _randBox(q, ''));
        return numQ(pr, b.$5 - b.$3, '사분위수 범위 = 제3사분위수 − 제1사분위수 = ${b.$5} − ${b.$3} = ${b.$5 - b.$3}', figure: _boxFig([b]));
      case 1:
        final (what, unit) = pick(r, const [('줄넘기', '회'), ('윗몸 일으키기', '회'), ('턱걸이', '회'), ('공 던지기', 'm')]);
        final pr = '상자그림은 $g 학생들의 $what 기록을 나타낸 거예요. 범위는 몇 $unit일까요?';
        final b = _fromText(pr, (q) => _randBox(q, '', lo: unit == 'm' ? 10 : 20, hi: unit == 'm' ? 50 : 90));
        return numQ(pr, b.$6 - b.$2, '범위 = 최댓값 − 최솟값 = ${b.$6} − ${b.$2} = ${b.$6 - b.$2}', figure: _boxFig([b], unit: unit));
      case 2:
        // 전체의 몇 %가 들어 있나.
        final k = r.nextInt(5);
        final subj = pick(r, _subjects);
        final b = _fromText('$g$subj$k', (q) => _randBox(q, ''));
        final (lab, what, pct) = switch (k) {
          0 => ('${b.$3}점 이상 ${b.$5}점 이하', '제1사분위수 이상 제3사분위수 이하', 50),
          1 => ('${b.$4}점 이상', '중앙값 이상', 50),
          2 => ('${b.$5}점 이상', '제3사분위수 이상', 25),
          3 => ('${b.$3}점 이하', '제1사분위수 이하', 25),
          _ => ('${b.$3}점 이상', '제1사분위수 이상', 75),
        };
        return numQ('상자그림은 $g 학생들의 $subj 점수를 나타낸 거예요. 점수가 $lab인 학생은 전체의 약 몇 %일까요?', pct,
            '$lab은 $what이에요. 사분위수는 자료를 크기순으로 25 %씩 네 부분으로 나누니까 약 $pct %',
            figure: _boxFig([b]));
      case 3:
        // 두 반 비교(고르기).
        final subj = pick(r, _subjects);
        final k = r.nextInt(3);
        final what = const ['중앙값이 더 큰', '사분위수 범위가 더 작은', '범위가 더 큰'][k];
        final name = const ['중앙값', '사분위수 범위', '범위'][k];
        final pr = '1반과 2반 학생들의 $subj ${pick(r, _exams)} 점수를 나타낸 상자그림에서 $what 반은?';
        final (a, b) = _fromText(pr, (q) {
          final a = _randBox(q, '1반'), b = _randBox(q, '2반');
          final (va, vb) = _boxPair(a, b, k);
          return va == vb ? null : (a, b);
        });
        final (va, vb) = _boxPair(a, b, k);
        final ans = (k == 1 ? va < vb : va > vb) ? '1반' : '2반';
        return choiceQ(r, pr, ans, [ans == '1반' ? '2반' : '1반', '두 반이 같다'],
            '${ig(name)} 1반은 $va점, 2반은 $vb점이니까 $ans', figure: _boxFig([a, b]));
      default:
        final subj = pick(r, _subjects);
        final pr = '1반과 2반 학생들의 $subj ${pick(r, _exams)} 점수를 나타낸 상자그림에서 두 반의 ${pick(r, const ['중앙값', '최댓값', '제1사분위수'])}의 차는 몇 점일까요?';
        final k = pr.contains('중앙값') ? 0 : (pr.contains('최댓값') ? 3 : 4);
        final (a, b) = _fromText(pr, (q) {
          final a = _randBox(q, '1반'), b = _randBox(q, '2반');
          final (va, vb) = _boxPair(a, b, k);
          return va == vb ? null : (a, b);
        });
        final (va, vb) = _boxPair(a, b, k);
        final d = (va - vb).abs();
        final name = const {0: '중앙값', 3: '최댓값', 4: '제1사분위수'}[k]!;
        return numQ(pr, d, '$name은 1반 $va점, 2반 $vb점이니까 차는 $d점', figure: _boxFig([a, b]));
    }
  }
}

/// 두 상자그림에서 견줄 값: 0 중앙값, 1 사분위수 범위, 2 범위, 3 최댓값, 4 제1사분위수.
(int, int) _boxPair(ElemBox a, ElemBox b, int k) => switch (k) {
      0 => (a.$4, b.$4),
      1 => (a.$5 - a.$3, b.$5 - b.$3),
      2 => (a.$6 - a.$2, b.$6 - b.$2),
      3 => (a.$6, b.$6),
      _ => (a.$3, b.$3),
    };

final ElemTree _m3St3 = manuscriptTree(
  id: '중3-통계-03',
  title: '사분위수와 상자그림',
  codes: const ['9수04-08'],
  summary: '자료를 크기순으로 나열해 네 부분으로 똑같이 나누는 세 값을 사분위수라고 해요. 최솟값 · 제1사분위수 · 중앙값 · 제3사분위수 · 최댓값으로 '
      '상자그림을 그리면 자료의 분포를 한눈에 볼 수 있고, 두 집단을 나란히 놓고 비교할 수 있어요.',
  legacy: const [],
  stages: [
    stage('중3-통계-03', 'compute', _c, '사분위수와 다섯 수치', 30, 'M3-STAT-03-C', _st3a),
    stage('중3-통계-03', 'compute2', _c, '상자그림 읽고 비교하기', 22, 'M3-STAT-03-C2', _st3b),
  ],
);

// ───────────────────────── 04 산점도와 상관관계 ─────────────────────────

/// 상관 계수(그림의 점으로 정하는 상관관계 판정에만 쓴다).
double _corr(List<(int, int)> p) {
  final n = p.length;
  final mx = p.map((q) => q.$1).reduce((a, b) => a + b) / n, my = p.map((q) => q.$2).reduce((a, b) => a + b) / n;
  var sxy = 0.0, sxx = 0.0, syy = 0.0;
  for (final (x, y) in p) {
    sxy += (x - mx) * (y - my);
    sxx += (x - mx) * (x - mx);
    syy += (y - my) * (y - my);
  }
  if (sxx == 0 || syy == 0) return 0;
  return sxy / sqrt(sxx * syy);
}

/// 상관관계 이름: 1 양, −1 음, 0 없음.
String _relName(int k) => switch (k) { 1 => '양의 상관관계', -1 => '음의 상관관계', _ => '상관관계가 없다' };

/// 점수 산점도(눈금 1점, 0~10점 퀴즈) 또는 (10점 눈금, 40~100점) 점 [n]개. [rel] 1 · −1 · 0 이면 그 상관관계가 뚜렷하게, null 이면 아무렇게나.
List<(int, int)> _points(Random r, int n, {int? rel, bool tens = false}) {
  final lo = tens ? 4 : 1, hi = 10;
  while (true) {
    final set = <(int, int)>{};
    var guard = 0;
    while (set.length < n && guard++ < 400) {
      final x = rnd(r, lo, hi);
      final int y;
      if (rel == null || rel == 0) {
        y = rnd(r, lo, hi);
      } else {
        final base = rel == 1 ? x : lo + hi - x;
        y = (base + rnd(r, -1, 1)).clamp(lo, hi);
      }
      set.add((x, y));
    }
    if (set.length < n) continue;
    final pts = set.toList()..shuffle(r);
    final c = _corr(pts);
    if (rel == 1 && c < 0.8) continue;
    if (rel == -1 && c > -0.8) continue;
    if (rel == 0 && c.abs() > 0.15) continue;
    return [for (final (x, y) in pts) tens ? (x * 10, y * 10) : (x, y)];
  }
}

ElemScatterFigure _scatter(List<(int, int)> pts, String xl, String yl, {bool diagonal = false}) {
  final tens = pts.any((q) => q.$1 > 10 || q.$2 > 10);
  return ElemScatterFigure(pts,
      xMin: tens ? 30 : 0, xMax: tens ? 100 : 10, xStep: tens ? 10 : 1,
      yMin: tens ? 30 : 0, yMax: tens ? 100 : 10, yStep: tens ? 10 : 1,
      xLabel: xl, yLabel: yl, diagonal: diagonal);
}

/// 산점도 두 변량 이름(점수 눈금 10점 · 퀴즈 눈금 1점).
const List<(String, String)> _tensPairs = [('수학', '과학'), ('국어', '영어'), ('1학기', '2학기'), ('필기', '실기')];
const List<(String, String)> _onesPairs = [('1차 퀴즈', '2차 퀴즈'), ('듣기', '말하기'), ('전반전 슛', '후반전 슛'), ('오전 과녁', '오후 과녁')];

ElemProblem _st4a(Random r, int i) {
  while (true) {
    final tens = r.nextBool();
    final n = rnd(r, 9, 12);
    final (xs, ys) = pick(r, tens ? _tensPairs : _onesPairs);
    final intro = '산점도는 학생 $n명의 $xs 점수와 $ys 점수를 나타낸 거예요.';
    final String ask;
    final int Function(List<(int, int)>) count;
    var diagonal = false;
    switch (i % 4) {
      case 0:
        final a = tens ? rnd(r, 6, 8) * 10 : rnd(r, 5, 8);
        ask = '두 점수가 모두 $a점 이상인 학생은 몇 명일까요?';
        count = (p) => p.where((q) => q.$1 >= a && q.$2 >= a).length;
      case 1:
        ask = '$xs 점수보다 $ys 점수가 더 높은 학생은 몇 명일까요?';
        count = (p) => p.where((q) => q.$2 > q.$1).length;
        diagonal = true;
      case 2:
        final a = tens ? rnd(r, 4, 10) * 10 : rnd(r, 1, 10);
        ask = '$xs 점수가 $a점인 학생의 $ys 점수는 몇 점일까요?';
        // 그 점수의 학생이 꼭 한 명이어야 한다(없으면 −1 로 다시 만든다).
        count = (p) {
          final hit = p.where((q) => q.$1 == a).toList();
          return hit.length == 1 ? hit.single.$2 : -1;
        };
      default:
        final s = tens ? rnd(r, 13, 16) * 10 : rnd(r, 12, 16);
        ask = '두 점수의 합이 $s점 이상인 학생은 몇 명일까요?';
        count = (p) {
          final c = p.where((q) => q.$1 + q.$2 >= s).length;
          return c == n ? 0 : c;
        };
    }
    final pr = '$intro $ask';
    final pts = _fromText(pr, (q) {
      final p = _points(q, n, tens: tens);
      return count(p) > 0 ? p : null;
    });
    final c = count(pts);
    final expl = switch (i % 4) {
      0 => '가로 · 세로 모두 그 점수 이상인 점, 곧 오른쪽 위 부분의 점을 세면 $c개',
      1 => '두 점수가 같은 점을 이은 점선보다 위쪽에 있는 점을 세면 $c개(점선 위의 점은 두 점수가 같아요)',
      2 => '가로축에서 그 점수를 찾아 위로 올라가 만나는 점의 세로축 값은 $c',
      _ => '각 점의 두 점수를 더해 그 합 이상인 점을 세면 $c개',
    };
    return numQ(pr, c, expl, figure: _scatter(pts, '$xs(점)', '$ys(점)', diagonal: diagonal));
  }
}

/// 두 변량과 상관관계(글로 판단하는 물음).
const List<(String, int)> _relPairs = [
  ('키와 몸무게', 1),
  ('공부한 시간과 시험 점수', 1),
  ('여름철 기온과 아이스크림 판매량', 1),
  ('자동차의 주행 거리와 남은 연료의 양', -1),
  ('산의 높이(해발 고도)와 기온', -1),
  ('겨울철 기온과 난방비', -1),
  ('하루 게임 시간과 독서 시간', -1),
  ('키와 수학 점수', 0),
  ('발의 크기와 국어 점수', 0),
  ('몸무게와 시력', 0),
];

/// 상황 산점도: 가로축 · 세로축 이름과 상관관계.
const List<(String, String, int)> _relScenes = [
  ('기온(°C)', '따뜻한 음료 판매량(잔)', -1),
  ('공부 시간(시간)', '점수(점)', 1),
  ('키(cm)', '줄넘기 기록(회)', 0),
  ('운동 시간(시간)', '휴식 맥박(회)', -1),
  ('나무의 나이(년)', '나무의 높이(m)', 1),
  ('통학 거리(km)', '통학 시간(분)', 1),
  ('태어난 달(월)', '수학 점수(점)', 0),
];

const List<int> _rels = [1, -1, 0];

ElemProblem _st4b(Random r, int i) {
  final g = pick(r, _groups);
  final n = rnd(r, 9, 12);
  switch (i % 4) {
    case 0:
      // 그림만 보고 판단: 상관관계도 글에서 정한다(같은 글이면 같은 그림 · 같은 답).
      final pr = '산점도는 $g 학생 $n명의 두 변량 x, y를 나타낸 거예요. x, y 사이의 상관관계는?';
      final rel = _rels[textSeed(pr) % 3];
      final pts = _fromText(pr, (q) => _points(q, n, rel: rel, tens: textSeed(pr).isEven));
      return choiceQ(r, pr, _relName(rel), [for (final k in _rels) if (k != rel) _relName(k)],
          switch (rel) {
            1 => 'x의 값이 커질수록 y의 값도 대체로 커지니까 양의 상관관계',
            -1 => 'x의 값이 커질수록 y의 값은 대체로 작아지니까 음의 상관관계',
            _ => 'x의 값이 커질 때 y의 값이 커지거나 작아지는 경향이 없으니까 상관관계가 없어요',
          },
          figure: _scatter(pts, 'x', 'y'));
    case 1:
      final (pair, rel) = pick(r, _relPairs);
      return choiceQ(r, '두 변량 「$pair」 사이에는 어떤 상관관계가 있을까요?', _relName(rel), [for (final k in _rels) if (k != rel) _relName(k)],
          switch (rel) {
            1 => '한쪽이 커질수록 다른 쪽도 대체로 커지니까 양의 상관관계',
            -1 => '한쪽이 커질수록 다른 쪽은 대체로 작아지니까 음의 상관관계',
            _ => '한쪽이 커져도 다른 쪽이 커지거나 작아지는 경향이 없어요',
          });
    case 2:
      // 그림 객관식: 원하는 상관관계의 산점도 고르기.
      final want = pick(r, _rels);
      final ask = switch (want) { 1 => '양의 상관관계가 있는', -1 => '음의 상관관계가 있는', _ => '상관관계가 없는' };
      final pr = '$g 학생 $n명의 두 변량 x, y를 조사했어요. 다음 중 x, y 사이에 $ask 산점도는?';
      final figs = {for (final k in _rels) _relName(k): _scatter(_fromText('$pr$k', (q) => _points(q, n, rel: k)), 'x', 'y')};
      return figureChoiceQ(r, pr, _relName(want), [for (final k in _rels) if (k != want) _relName(k)], (c) => figs[c]!,
          '점들이 ${switch (want) { 1 => '오른쪽 위로 올라가는', -1 => '오른쪽 아래로 내려가는', _ => '어느 쪽으로도 기울지 않고 흩어진' }} 모양을 골라요');
    default:
      // 상황 산점도: 기온과 판매량 등.
      final (xl, yl, rel) = pick(r, _relScenes);
      final xn = xl.substring(0, xl.indexOf('(')), yn = yl.substring(0, yl.indexOf('('));
      final pr = '산점도는 ${gwa(xn)} ${eul(yn)} $n번 조사해 나타낸 거예요. 두 변량 사이의 상관관계는?';
      final pts = _fromText(pr, (q) => _points(q, n, rel: rel));
      return choiceQ(r, pr, _relName(rel), [for (final k in _rels) if (k != rel) _relName(k)],
          switch (rel) {
            1 => '${ig(xn)} 늘수록 $yn도 대체로 늘어나니까 양의 상관관계',
            -1 => '${ig(xn)} 늘수록 ${eun(yn)} 대체로 줄어드니까 음의 상관관계',
            _ => '${gwa(xn)} $yn 사이에 늘거나 줄어드는 경향이 없어요',
          },
          figure: _scatter(pts, xl, yl));
  }
}

final ElemTree _m3St4 = manuscriptTree(
  id: '중3-통계-04',
  title: '산점도와 상관관계',
  codes: const ['9수04-09'],
  summary: '두 변량의 순서쌍을 좌표평면 위에 점으로 나타낸 그림을 산점도라고 해요. 한 변량이 커질 때 다른 변량도 대체로 커지면 양의 상관관계, '
      '대체로 작아지면 음의 상관관계, 어떤 경향도 없으면 상관관계가 없다고 해요.',
  legacy: const ['M-ST-10'],
  stages: [
    stage('중3-통계-04', 'compute', _c, '산점도 읽기', 22, 'M3-STAT-04-C', _st4a),
    stage('중3-통계-04', 'compute2', _c, '상관관계 판단하기', 16, 'M3-STAT-04-C2', _st4b),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m3StApplied = appliedTree(
  id: '중3-통계-응용',
  title: '통계 응용',
  codes: const ['9수04-07', '9수04-08', '9수04-09'],
  summary: '대푯값으로 자료의 중심을, 분산 · 표준편차와 사분위수 범위로 흩어진 정도를, 산점도로 두 변량의 관계를 함께 읽어요. '
      '모르는 변량은 평균이나 편차의 합 0으로 먼저 구해요.',
  legacy: const ['M-ST-09'],
  remember: '편차 = 변량 − 평균, 편차의 합 = 0 · 분산 = (편차)^{2}의 평균 · 표준편차 = √{분산} · 사분위수 범위 = Q3 − Q1',
  core: '평균을 먼저 구하고 편차를 표로 정리하면 분산 · 표준편차가 바로 보인다. 상자그림은 다섯 수치, 산점도는 점들이 기운 방향을 본다',
  typePrefix: 'M3-STATX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '섞어 풀기', '두 단계', '시간 단축 도전'],
  blank: (r, i) {
    if (i.isEven) {
      var (xs, m, d) = _varData(r, 5);
      // 답(편차의 제곱의 합)이 글의 수와 겹치지 않게.
      while (xs.contains(_ss(d)) || _ss(d) == m) {
        (xs, m, d) = _varData(r, 5);
      }
      return numQ('자료 ${_ls(xs)}의 평균은 $m이고, 편차의 제곱의 합은 □예요. □ 안에 알맞은 수는?', _ss(d),
          '편차는 ${_ls(d)}이니까 편차의 제곱의 합은 ${_sqSum(d)} = ${_ss(d)}');
    }
    var xs = _quartileData(r);
    var s = [...xs]..sort();
    while (s.contains(_five(s).$4 - _five(s).$2) || _five(s).$4 - _five(s).$2 == _five(s).$2) {
      xs = _quartileData(r);
      s = [...xs]..sort();
    }
    final (_, q1, _, q3, _) = _five(s);
    return numQ('자료 ${_ls(xs)}에서 제1사분위수는 $q1이고, 사분위수 범위는 □예요. □ 안에 알맞은 수는?', q3 - q1,
        '${_quartWhy(s)}. 사분위수 범위 = $q3 − $q1 = ${q3 - q1}');
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        return _st1b(r, 0);
      case 1:
        return _st2a(r, 1);
      default:
        final n = rnd(r, 4, 10);
        final v = rnd(r, 2, 16);
        return numQ('변량이 $n개인 자료의 분산이 $v일 때, 편차의 제곱의 합은?', n * v, '분산 = (편차의 제곱의 합) ÷ $n이니까 편차의 제곱의 합 = $v × $n = ${n * v}');
    }
  },
  mix: (r, i) => switch (i % 4) {
    0 => _st1a(r, i ~/ 4),
    1 => _st2a(r, 2 + (i ~/ 4) % 2),
    2 => _st3a(r, i ~/ 4 % 3),
    _ => _st4a(r, i ~/ 4),
  },
  twoStep: (r, i) {
    if (i.isEven) {
      // 평균으로 x 를 구한 뒤 분산.
      while (true) {
        final (xs, m, d) = _varData(r, 5);
        final at = r.nextInt(5);
        if (d[at] == 0) continue;
        final shown = [for (var k = 0; k < 5; k++) k == at ? 'x' : sgn(xs[k])];
        return numQ('자료 ${shown.join(', ')}의 평균이 $m일 때, 이 자료의 분산은?', _ss(d) ~/ 5,
            'x = $m × 5 − ${_sum(xs) - xs[at]} = ${xs[at]}. 편차는 ${_ls(d)}, 분산 = ${_ss(d)} ÷ 5 = ${_ss(d) ~/ 5}');
      }
    }
    final subj = pick(r, _subjects);
    final pr = '1반과 2반 학생들의 $subj ${pick(r, _exams)} 점수를 나타낸 상자그림에서 두 반의 사분위수 범위의 차는 몇 점일까요?';
    final (a, b) = _fromText(pr, (q) {
      final a = _randBox(q, '1반'), b = _randBox(q, '2반');
      return a.$5 - a.$3 == b.$5 - b.$3 ? null : (a, b);
    });
    final ia = a.$5 - a.$3, ib = b.$5 - b.$3;
    return numQ(pr, (ia - ib).abs(), '1반 ${a.$5} − ${a.$3} = $ia, 2반 ${b.$5} − ${b.$3} = $ib이니까 차는 ${(ia - ib).abs()}',
        figure: _boxFig([a, b]));
  },
  speed: (r, i) {
    final (xs, m) = _meanData(r, 4, lo: 4, hi: 12, k: 3);
    return numQ('자료 ${_ls(xs)}의 평균은?', m, _meanWhy(xs, m));
  },
);

final ElemUnit unitM3Stat = ElemUnit(
  id: 'm3-stat',
  grade: 9,
  term: 2,
  title: '통계',
  achievementCodes: const ['9수04-07', '9수04-08', '9수04-09'],
  trees: [_m3St1, _m3St2, _m3St3, _m3St4],
  applied: _m3StApplied,
);
