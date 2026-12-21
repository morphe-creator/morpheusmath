/// 중3 1학기 심화 — 이차함수와 이차방정식의 관계(그래프와 x축의 교점 = 이차방정식의 실근, b^{2} − 4ac와 교점의 개수,
/// 포물선과 직선, 허수 맛보기) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-quadrel.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 교육과정의 중학교 범위([9수02-20] 이차방정식은 해가 실수인 경우만, [9수02-22] 이차함수의 그래프)를 넘는 심화 단원이다.
/// 판별식 · 허수는 고등학교 공통수학1에서 정식으로 배우는 내용을 맛보기로만 다룬다. 근과 계수의 관계는 다루지 않는다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_poly_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_qfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

/// 뒤에 붙는 상수항 글: 0이면 쓰지 않는다.
String _tail(int q) => q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}';

/// 서로 다른 정수 두 근 m < n.
(int, int) _two(Random r, int lo, int hi) {
  while (true) {
    final m = rnd(r, lo, hi), n = rnd(r, lo, hi);
    if (m < n && m != 0 && n != 0) return (m, n);
  }
}

/// 허수 표기: k i (k = 1 이면 i, −1 이면 −i), √{s} i.
String _im(int k, [int s = 1]) {
  final body = s == 1 ? (k.abs() == 1 ? 'i' : '${k.abs()}i') : '${k.abs() == 1 ? '' : k.abs()}√{$s}i';
  return k < 0 ? '−$body' : body;
}

/// x = p ± q i (q√{s} i) 표기.
String _cxRoots(int p, int q, [int s = 1]) => p == 0 ? 'x = ±${_im(q, s)}' : 'x = ${sgn(p)} ± ${_im(q, s)}';

/// x축과 (m, 0), (n, 0) 에서 만나는 y = a(x − m)(x − n) 의 그래프(두 x절편은 좌표 이름표). 눈금 밖이면 null.
ElemPlaneFigure? _rootGraph(int a, int m, int n, {String? yInt, List<(String, int, int)> points = const []}) {
  final h = (n - m) / 2;
  return graphIf(a.toDouble(), (m + n) / 2, -a * h * h, xInts: [pt(m, 0), pt(n, 0)], yInt: yInt, points: points, fit: [m, n]);
}

// ───────────────────────── 01 이차함수의 그래프와 x축 ─────────────────────────

final ElemTree _m3Qr1 = manuscriptTree(
  id: '중3-이차관계-01',
  title: '이차함수의 그래프와 x축의 교점',
  codes: const ['9수02-22'],
  summary: '이차함수 y = ax^{2} + bx + c의 그래프가 x축과 만나는 점의 x좌표는 y = 0일 때의 x, 곧 이차방정식 ax^{2} + bx + c = 0의 실근이에요. '
      '이 x좌표를 x절편이라고 해요. 거꾸로 서로 다른 두 x절편 m, n이 주어지면 y = a(x − m)(x − n)으로 놓고 x축 밖의 점을 대입해 a를 구해요.',
  legacy: const ['M-FN-21', 'M-QUAD-23', 'M-FN-26'],
  stages: [
    stage('중3-이차관계-01', 'compute', _c, 'x축과 만나는 점', 20, 'M3-QREL-01-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final (m, n) = _two(r, -7, 7);
            final big = i % 8 < 4;
            final f = ys(1, -(m + n), m * n);
            return numQ('이차함수 $f의 그래프가 x축과 만나는 두 점의 x좌표 중 ${big ? '큰' : '작은'} 것은?', big ? n : m,
                'y = 0이면 ${quad(1, -(m + n), m * n)} = 0, ${fac(1, (1, -m), (1, -n))} = 0이니까 x = ${sgn(m)} 또는 x = ${sgn(n)}. ${big ? '큰' : '작은'} 것은 ${sgn(big ? n : m)}');
          case 1:
            final a = nz(r, 1, 2);
            final (m, n) = _two(r, -6, 6);
            final f = ys(a, -a * (m + n), a * m * n);
            return numQ('이차함수 $f의 그래프가 x축과 만나는 두 점 사이의 거리는?', n - m,
                'y = 0이면 ${lead(a)}${fac(1, (1, -m), (1, -n))} = 0이니까 두 점은 ${pt(m, 0)}, ${yo(pt(n, 0))}. 거리는 ${sgn(n)} − ${pn(m)} = ${n - m}');
          case 2:
            final (m, n) = _two(r, -6, 6);
            final eq = '${quad(1, -(m + n), m * n)} = 0';
            const ans = '그래프가 x축과 만나는 점의 x좌표';
            return midChoiceQ(r, '이차함수 ${ys(1, -(m + n), m * n)}의 그래프에서 이차방정식 $eq의 해와 같은 것은?', ans,
                const ['그래프가 y축과 만나는 점의 y좌표', '그래프의 꼭짓점의 x좌표', '그래프의 꼭짓점의 y좌표', '그래프가 y축과 만나는 점의 x좌표'],
                'x축 위의 점은 y좌표가 0이에요. 그래서 y = 0으로 놓은 $eq의 해가 x축과 만나는 점의 x좌표예요',
                figure: graphIf(1, (m + n) / 2, -((n - m) / 2) * ((n - m) / 2), xInts: const ['', ''], fit: [m, n]));
          default:
            final (m, n) = _two(r, -4, 4);
            if ((m + n).isOdd || (m + n) == 0) continue;
            final c = m * n;
            if (c.abs() > 7) continue;
            return numQ('그림과 같이 이차함수 y = x^{2} + bx + c의 그래프가 x축과 두 점 ${pt(m, 0)}, ${pt(n, 0)}에서 만날 때, 축의 방정식 x = □에서 □ 안에 알맞은 수는?', (m + n) ~/ 2,
                'x축과 만나는 두 점 ${pt(m, 0)}, ${eun(pt(n, 0))} 축에 대하여 대칭이에요. 축은 두 점의 한가운데, x = ${sgn((m + n) ~/ 2)}',
                figure: parabolaFig(1, (m + n) / 2, -((n - m) / 2) * ((n - m) / 2), xInts: [pt(m, 0), pt(n, 0)], fit: [m, n]));
        }
      }
    }),
    stage('중3-이차관계-01', 'compute2', _c, 'x절편으로 식 구하기', 25, 'M3-QREL-01-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = nz(r, 1, 3);
            final (m, n) = _two(r, -5, 5);
            final t = a * m * n;
            return numQ('이차함수 y = a${rootForm(1, m, n)}의 그래프가 점 ${eul(pt(0, t))} 지날 때, 상수 a의 값은? (x축과 두 점 ${pt(m, 0)}, ${pt(n, 0)}에서 만나요)', a,
                '${eul('x = 0, y = ${sgn(t)}')} 넣으면 ${sgn(t)} = a × ${pn(-m)} × ${pn(-n)} = ${lin(m * n, 0, 'a')}이니까 a = ${sgn(a)}',
                figure: _rootGraph(a, m, n, yInt: pt(0, t)));
          case 1:
            final a = nz(r, 1, 2);
            final (m, n) = _two(r, -5, 5);
            final s = rnd(r, -3, 3);
            if (s == m || s == n) continue;
            final t = a * (s - m) * (s - n);
            final ans = ys(a, -a * (m + n), a * m * n);
            final ws = [ys(a, a * (m + n), a * m * n), ys(-a, a * (m + n), -a * m * n), ys(a, -a * (m + n), -a * m * n), ys(2 * a, -2 * a * (m + n), 2 * a * m * n)];
            return midChoiceQ(r, '그래프가 x축과 두 점 ${pt(m, 0)}, ${pt(n, 0)}에서 만나고 점 ${eul(pt(s, t))} 지나는 이차함수의 식은?', ans, wrongOf(r, ans, ws),
                'y = a${rootForm(1, m, n)}로 놓고 점 ${eul(pt(s, t))} 넣으면 a = ${yo(sgn(a))}. 전개하면 $ans',
                figure: _rootGraph(a, m, n, points: [ptMark(s, t)]));
          case 2:
            final (m, n) = _two(r, -6, 6);
            final b = -(m + n), k = m * n;
            final known = r.nextBool() ? m : n, other = known == m ? n : m;
            return numQ('이차함수 y = x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + k의 그래프가 x축과 점 ${pt(known, 0)}에서 만날 때, x축과 만나는 다른 한 점의 x좌표는? (k는 상수)', other,
                '${eul('x = ${sgn(known)}, y = 0')} 넣으면 k = ${yo(sgn(k))}. ${quad(1, b, k)} = 0, ${fac(1, (1, -m), (1, -n))} = 0이니까 다른 한 점의 x좌표는 ${sgn(other)}');
          default:
            final (m, n) = _two(r, -3, 3);
            if ((n - m) > 4 || (m * n).abs() > 6) continue;
            final opts = <String, ElemFigure>{};
            void add(int a, int u, int w) {
              final (lo, hi) = u < w ? (u, w) : (w, u);
              final h = (hi - lo) / 2;
              opts.putIfAbsent('y = ${rootForm(a, lo, hi)}',
                  () => parabolaFig(a.toDouble(), (lo + hi) / 2, -a * h * h, xInts: [pt(lo, 0), pt(hi, 0)], yInt: pt(0, a * lo * hi), fit: [lo, hi]));
            }
            add(1, m, n);
            add(1, -n, -m);
            add(-1, m, n);
            add(1, m, n + 1);
            add(-1, -n, -m);
            add(1, m - 1, n);
            if (opts.length < 5) continue;
            final ans = 'y = ${rootForm(1, m, n)}';
            final alts = [for (final k in opts.keys) if (k != ans) k]..shuffle(r);
            ElemFigure fig(String f) => opts[f]!;
            return midFigureChoiceQ(r, '다음 중 이차함수 $ans의 그래프는?', ans, alts.take(4), fig,
                'y = 0이면 x = ${sgn(m)} 또는 x = ${sgn(n)}이니까 x축과 ${pt(m, 0)}, ${pt(n, 0)}에서 만나고, x^{2}의 계수가 양수라서 아래로 볼록해요');
        }
      }
    }),
  ],
);

// ───────────────────────── 02 b^{2} − 4ac와 교점의 개수 ─────────────────────────

/// 이차식 ax^{2} + bx + c 의 b^{2} − 4ac.
int _d(int a, int b, int c) => b * b - 4 * a * c;

String _count(int d) => d > 0 ? '2' : (d == 0 ? '1' : '0');

final ElemTree _m3Qr2 = manuscriptTree(
  id: '중3-이차관계-02',
  title: '판별식과 x축과의 교점의 개수',
  codes: const ['9수02-22'],
  summary: '이차방정식 ax^{2} + bx + c = 0에서 D = b^{2} − 4ac를 판별식이라고 해요. D > 0이면 서로 다른 두 실근, D = 0이면 중근, D < 0이면 실근이 없어요. '
      '그래서 이차함수 y = ax^{2} + bx + c의 그래프는 D > 0이면 x축과 두 점, D = 0이면 한 점(접한다), D < 0이면 만나지 않아요.',
  legacy: const ['M-FN-22', 'M-QUAD-11'],
  stages: [
    stage('중3-이차관계-02', 'compute', _c, '판별식 · 교점의 개수', 20, 'M3-QREL-02-C', (r, i) {
      while (true) {
        final a = nz(r, 1, 3), b = rnd(r, -8, 8), c = rnd(r, -6, 6);
        if (c == 0) continue;
        final d = _d(a, b, c);
        switch (i % 4) {
          case 0:
            return numQ('이차방정식 ${quad(a, b, c)} = 0의 판별식 D = b^{2} − 4ac의 값은?', d,
                'a = ${sgn(a)}, b = ${sgn(b)}, c = ${sgn(c)}이니까 D = ${pn(b)}^{2} − 4 × ${pn(a)} × ${pn(c)} = ${b * b} ${-4 * a * c < 0 ? '−' : '+'} ${(4 * a * c).abs()} = ${sgn(d)}');
          case 1:
            if (d > 0 && r.nextBool()) continue;
            if (i % 8 >= 4) {
              // 그래프만 보고 읽기: 꼭짓점 (p, q) 가 눈금 안의 정수점인 포물선.
              final p = rnd(r, -4, 4), q = rnd(r, -5, 5), s = a > 0 ? 1 : -1;
              final n = q == 0 ? 1 : (q * s < 0 ? 2 : 0);
              return numQ('그림은 꼭짓점이 ${pt(p, q)}이고 ${s > 0 ? '아래로' : '위로'} 볼록한 이차함수 y = f(x)의 그래프예요. 이차방정식 f(x) = 0의 서로 다른 실근의 개수는?', n,
                  'f(x) = 0의 실근은 그래프가 x축과 만나는 점의 x좌표예요. 그래프가 x축과 ${n == 2 ? '두 점에서 만나니까 2' : n == 1 ? '한 점에서 접하니까 1' : '만나지 않으니까 0'}',
                  figure: parabolaFig(s.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q), fit: [if (q * s < 0) ...[p - sqrt(q.abs()), p + sqrt(q.abs())]]));
            }
            return numQ('이차방정식 ${quad(a, b, c)} = 0의 서로 다른 실근의 개수는?', int.parse(_count(d)),
                'D = ${pn(b)}^{2} − 4 × ${pn(a)} × ${pn(c)} = ${sgn(d)}${d > 0 ? ' > 0이니까 서로 다른 두 실근을 가져요' : d == 0 ? '이니까 중근 하나를 가져요' : ' < 0이니까 실근이 없어요'}. 답은 ${_count(d)}');
          case 2:
            if (d > 0 && r.nextBool()) continue;
            return numQ('이차함수 ${ys(a, b, c)}의 그래프와 x축의 교점의 개수는?', int.parse(_count(d)),
                '${quad(a, b, c)} = 0의 판별식은 D = ${sgn(d)}${d > 0 ? ' > 0이니까 x축과 두 점에서 만나요' : d == 0 ? '이니까 x축에 접해요(한 점)' : ' < 0이니까 x축과 만나지 않아요'}. 답은 ${_count(d)}');
          default:
            final p = nz(r, 1, 4), q = rnd(r, 1, 5), s = a > 0 ? 1 : -1;
            final ans = ys(s, -2 * s * p, s * (p * p + q));
            final m = rnd(r, 1, 4);
            final ws = [ys(s, -2 * s * p, s * p * p), ys(s, -2 * s * p, s * (p * p - q)), ys(s, -2 * s * m, s * (m * m - q - 1)), ys(-s, -2 * s * p, s * (p * p + q))];
            return midChoiceQ(r, '다음 이차함수 중 그래프가 x축과 만나지 않는 것은?', ans, wrongOf(r, ans, ws),
                '${quad(s, -2 * s * p, s * (p * p + q))} = 0의 판별식은 D = ${sgn(4 * p * p - 4 * p * p - 4 * q)} < 0이니까 x축과 만나지 않아요. 나머지는 D ≥ 0이에요');
        }
      }
    }),
    stage('중3-이차관계-02', 'compute2', _c, '접할 조건 · 범위', 25, 'M3-QREL-02-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final p = nz(r, 1, 7), b = -2 * p;
            return numQ('이차함수 y = x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + k의 그래프가 x축에 접할 때, 상수 k의 값은?', p * p,
                'x축에 접하면 x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + k = 0이 중근을 가지니까 D = ${pn(b)}^{2} − 4k = 0, ${b * b} − 4k = 0이에요. k = ${p * p}',
                figure: p * p > 8 ? graphIf(1, p.toDouble(), 0) : null);
          case 1:
            final n = rnd(r, 1, 7), c = n * n;
            return numQ('이차방정식 x^{2} + kx + $c = 0이 중근을 가질 때, 양수 k의 값은?', 2 * n,
                'D = k^{2} − 4 × $c = 0이니까 k^{2} = ${4 * c}, k = ±${2 * n}. 양수는 ${2 * n}');
          case 2:
            final m = nz(r, 1, 5), mm = m * m;
            final two = i % 8 < 4;
            final ans = two ? 'k < $mm' : 'k > $mm';
            final ws = ['k < $mm', 'k > $mm', 'k ≤ $mm', 'k ≥ $mm', 'k = $mm'];
            return midChoiceQ(r, '이차함수 y = x^{2} ${m > 0 ? '−' : '+'} ${lin(2 * m.abs(), 0)} + k의 그래프가 x축과 ${two ? '서로 다른 두 점에서 만날' : '만나지 않을'} 때, 상수 k의 값의 범위는?', ans, wrongOf(r, ans, ws),
                'D = ${pn(-2 * m)}^{2} − 4k = ${4 * mm} − 4k${two ? ' > 0' : ' < 0'}이니까 $ans');
          default:
            final b = rnd(r, 1, 9) * 2 - 1, sb = r.nextBool() ? b : -b;
            final k = b * b ~/ 4 + 1;
            return numQ('이차함수 y = x^{2} ${sb < 0 ? '−' : '+'} ${lin(b, 0)} + k의 그래프가 x축과 만나지 않도록 하는 정수 k의 최솟값은?', k,
                'D = ${pn(sb)}^{2} − 4k = ${b * b} − 4k < 0이니까 k는 {${b * b}/4}보다 커요. {${b * b}/4}보다 큰 가장 작은 정수는 $k');
        }
      }
    }),
  ],
);

// ───────────────────────── 03 포물선과 직선 ─────────────────────────

final ElemTree _m3Qr3 = manuscriptTree(
  id: '중3-이차관계-03',
  title: '포물선과 직선의 교점',
  codes: const ['9수02-22'],
  summary: '포물선 y = f(x)와 직선 y = g(x)가 만나는 점의 x좌표는 f(x) = g(x)를 정리한 이차방정식의 실근이에요. '
      '그 이차방정식의 판별식이 D > 0이면 두 점, D = 0이면 한 점(접한다), D < 0이면 만나지 않아요.',
  legacy: const ['M-FN-45'],
  stages: [
    stage('중3-이차관계-03', 'compute', _c, 'y = k와의 교점', 20, 'M3-QREL-03-C', (r, i) {
      while (true) {
        final a = nz(r, 1, 3), p = rnd(r, -5, 5), q = rnd(r, -6, 6);
        switch (i % 4) {
          case 0:
            final k = q + rnd(r, -4, 4);
            final n = k == q ? 1 : ((k - q) * a > 0 ? 2 : 0);
            return numQ('이차함수 ${yv(a, p, q)}의 그래프와 직선 y = ${sgn(k)}의 교점의 개수는?', n,
                '꼭짓점이 ${pt(p, q)}이고 ${a > 0 ? '아래로' : '위로'} 볼록해요. ${n == 1 ? '직선 ${ig('y = ${sgn(k)}')} 꼭짓점을 지나니까 한 점에서 접해요' : n == 2 ? '직선 ${ig('y = ${sgn(k)}')} 꼭짓점보다 ${a > 0 ? '위' : '아래'}에 있으니까 두 점에서 만나요' : '직선 ${ig('y = ${sgn(k)}')} 꼭짓점보다 ${a > 0 ? '아래' : '위'}에 있으니까 만나지 않아요'}',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q)));
          case 1:
            final (m, n) = _two(r, -6, 6);
            final k = rnd(r, -5, 5), b = -(m + n), c = m * n + k;
            if (k == 0 || c.abs() > 30) continue;
            return numQ('이차함수 ${ys(1, b, c)}의 그래프와 직선 ${ig('y = ${sgn(k)}')} 만나는 두 점의 x좌표 중 큰 것은?', n,
                '${quad(1, b, c)} = ${sgn(k)}에서 ${quad(1, b, m * n)} = 0, ${fac(1, (1, -m), (1, -n))} = 0이니까 x = ${sgn(m)} 또는 x = ${sgn(n)}. 큰 것은 ${sgn(n)}');
          case 2:
            final b = -2 * a * p, c = a * p * p + q;
            if (c.abs() > 40) continue;
            return numQ('이차함수 ${ys(a, b, c)}의 그래프와 직선 y = k가 한 점에서 만날 때, 상수 k의 값은?', q,
                '${eul(ys(a, b, c))} 고치면 ${yo(yv(a, p, q))}. 직선 y = k가 꼭짓점 ${eul(pt(p, q))} 지날 때 한 점에서 만나니까 k = ${sgn(q)}');
          default:
            final ans = a > 0 ? 'k > ${sgn(q)}' : 'k < ${sgn(q)}';
            final ws = ['k > ${sgn(q)}', 'k < ${sgn(q)}', 'k = ${sgn(q)}', 'k ≥ ${sgn(q)}', 'k > ${sgn(-q)}'];
            return midChoiceQ(r, '이차함수 ${yv(a, p, q)}의 그래프와 직선 y = k가 서로 다른 두 점에서 만날 때, 상수 k의 값의 범위는?', ans, wrongOf(r, ans, ws),
                '${a > 0 ? '아래로' : '위로'} 볼록하고 꼭짓점의 y좌표가 ${sgn(q)}이니까 직선 y = k가 꼭짓점보다 ${a > 0 ? '위' : '아래'}에 있어야 두 점에서 만나요. $ans',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q)));
        }
      }
    }),
    stage('중3-이차관계-03', 'compute2', _c, '포물선과 직선', 25, 'M3-QREL-03-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final (m, n) = _two(r, -5, 5);
            final s = rnd(r, -3, 3), t = rnd(r, -5, 5);
            final b = s - (m + n), c = t + m * n;
            if (c.abs() > 30) continue;
            final small = i % 8 < 4;
            return numQ('이차함수 ${ys(1, b, c)}의 그래프와 직선 ${ig('y = ${lin(s, t)}')} 만나는 두 점의 x좌표 중 ${small ? '작은' : '큰'} 것은?', small ? m : n,
                '${quad(1, b, c)} = ${lin(s, t)}에서 ${quad(1, -(m + n), m * n)} = 0, ${fac(1, (1, -m), (1, -n))} = 0이니까 x = ${sgn(m)} 또는 x = ${sgn(n)}. ${small ? '작은' : '큰'} 것은 ${sgn(small ? m : n)}');
          case 1:
            final h = nz(r, 1, 4), s = 2 * h;
            return numQ('직선 y = ${lin(s, 0)} + k가 이차함수 y = x^{2}의 그래프에 접할 때, 상수 k의 값은?', -h * h,
                'x^{2} = ${lin(s, 0)} + k에서 ${quad(1, -s, 0)} − k = 0이에요. 접하니까 D = ${pn(-s)}^{2} + 4k = 0, k = ${sgn(-h * h)}',
                figure: parabolaFig(1, 0, 0));
          case 2:
            final (m, n) = _two(r, -4, 4);
            final s = m + n, t = -m * n;
            final y = s * n + t;
            return numQ('이차함수 y = x^{2}의 그래프와 직선 ${ig('y = ${lin(s, t)}')} 만나는 두 점 중 x좌표가 큰 점의 y좌표는?', y,
                'x^{2} = ${lin(s, t)}에서 ${quad(1, -s, -t)} = 0, ${fac(1, (1, -m), (1, -n))} = 0이니까 x = ${sgn(m)} 또는 x = ${sgn(n)}. x = ${eul(sgn(n))} 넣으면 y = ${n * n}');
          default:
            final (m, n) = _two(r, -2, 2);
            final q = rnd(r, -4, 0);
            final s = m + n, t = q - m * n;
            if (s == 0 && t == q) continue;
            return numQ('그림은 이차함수 ${yv(1, 0, q)}의 그래프와 직선 ${yo('y = ${lin(s, t)}')}. 두 그래프가 만나는 두 점 P, Q의 x좌표의 곱은?', m * n,
                '${vtx(1, 0, q)} = ${lin(s, t)}에서 ${quad(1, -s, q - t)} = 0, ${fac(1, (1, -m), (1, -n))} = 0이니까 x = ${sgn(m)} 또는 x = ${sgn(n)}. 곱은 ${sgn(m * n)}',
                figure: parabolaFig(1, 0, q.toDouble(), points: [('P', m, m * m + q), ('Q', n, n * n + q)], lines: [(s.toDouble(), t.toDouble())], fit: [m, n]));
        }
      }
    }),
  ],
);

// ───────────────────────── 04 허수 맛보기 ─────────────────────────

final ElemTree _m3Qr4 = manuscriptTree(
  id: '중3-이차관계-04',
  title: '허수 맛보기',
  codes: const ['9수02-22'],
  summary: '제곱하면 −1이 되는 새로운 수를 i로 나타내고 허수단위라고 해요(i^{2} = −1). 양수 k에 대하여 √{−k} = √{k}i예요. '
      'b^{2} − 4ac < 0인 이차방정식은 실근이 없지만, i를 쓰면 x = p ± qi 꼴의 근(허근)으로 나타낼 수 있어요. 고등학교에서 자세히 배워요.',
  stages: [
    stage('중3-이차관계-04', 'compute', _c, 'i와 √{−k}', 20, 'M3-QREL-04-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            if (i % 8 < 4) {
              final k = rnd(r, 2, 9);
              final ans = _im(k);
              return midChoiceQ(r, '${eul('√{−${k * k}}')} i를 써서 나타낸 것은?', ans, ['−${_im(k)}', _im(k * k), '−$k', '$k'],
                  '√{−${k * k}} = √{${k * k}} × √{−1} = ${k}i예요. ${eun('√{−${k * k}}')} 실수가 아니니까 ${ig('−$k')} 아니에요');
            }
            final s = [2, 3, 5, 6, 7, 10, 11][r.nextInt(7)];
            final ans = _im(1, s);
            return midChoiceQ(r, '${eul('√{−$s}')} i를 써서 나타낸 것은?', ans, ['−${_im(1, s)}', _im(s), '−√{$s}', '√{$s}'],
                '√{−$s} = √{$s} × √{−1} = ${yo(ans)}');
          case 1:
            final n = rnd(r, 2, 9);
            const vals = ['1', 'i', '−1', '−i'];
            final ans = vals[n % 4];
            return midChoiceQ(r, 'i^{$n}의 값은? (i^{2} = −1)', ans, [for (final v in vals) if (v != ans) v, '0'],
                'i^{2} = −1, i^{3} = −i, i^{4} = 1이 되풀이돼요. ${eul('$n')} 4로 나눈 나머지가 ${n % 4}이니까 i^{$n} = ${yo(ans)}');
          case 2:
            final k = nz(r, 2, 9);
            return numQ('(${_im(k)})^{2}의 값은? (i^{2} = −1)', -k * k,
                '(${_im(k)})^{2} = ${pn(k)}^{2} × i^{2} = ${k * k} × (−1) = −${k * k}');
          default:
            final m = nz(r, 2, 7), n = nz(r, 2, 7);
            return numQ('${_im(m)} × ${_im(n)}의 값은? (i^{2} = −1)', -m * n,
                '${_im(m)} × ${_im(n)} = ${pn(m)} × ${pn(n)} × i^{2} = ${sgn(m * n)} × (−1) = ${sgn(-m * n)}');
        }
      }
    }),
    stage('중3-이차관계-04', 'compute2', _c, '실근이 없는 이차방정식', 25, 'M3-QREL-04-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final k = rnd(r, 2, 9);
            final ans = _cxRoots(0, k);
            return midChoiceQ(r, '이차방정식 x^{2} + ${k * k} = 0의 해를 i를 써서 나타낸 것은?', ans, ['x = ±$k', _cxRoots(0, k * k), 'x = ${_im(k)}', 'x = 0'],
                'x^{2} = −${k * k}이니까 x = ±√{−${k * k}} = ±${yo(_im(k))}. 실근은 없어요');
          case 1:
            final p = nz(r, 1, 4), q = rnd(r, 1, 4);
            final b = -2 * p, c = p * p + q * q;
            final ans = _cxRoots(p, q);
            final ws = [_cxRoots(-p, q), 'x = ${sgn(p)} ± $q', if (p != q && p > 0) 'x = $q ± ${_im(p)}', 'x = ${sgn(p)} ± ${_im(q * q)}'];
            return midChoiceQ(r, '이차방정식 ${quad(1, b, c)} = 0의 해를 i를 써서 나타낸 것은?', ans, wrongOf(r, ans, ws),
                '${vtx(1, p, 0)} = −${q * q}이니까 x ${p > 0 ? '−' : '+'} ${p.abs()} = ±${_im(q)}, ${yo(ans)}. 그래프 ${ig('y = ${quad(1, b, c)}')} x축과 만나지 않는 것과 같아요',
                figure: graphIf(1, p.toDouble(), (q * q).toDouble()));
          case 2:
            final p = nz(r, 1, 6), k = rnd(r, 2, 9);
            return numQ('이차방정식 ${vtx(1, p, 0)} = −${k * k}의 두 근을 x = ${sgn(p)} ± mi (m > 0)로 나타낼 때, m의 값은?', k,
                'x ${p > 0 ? '−' : '+'} ${p.abs()} = ±√{−${k * k}} = ±${_im(k)}이니까 x = ${sgn(p)} ± ${_im(k)}, m = $k');
          default:
            final p = nz(r, 1, 4), q = rnd(r, 1, 4);
            final ans = '${quad(1, -2 * p, p * p + q)} = 0';
            final ws = ['${quad(1, -2 * p, p * p - q)} = 0', '${quad(1, -2 * p, p * p)} = 0', '${quad(1, 2 * p, -q)} = 0', '${quad(-1, -2 * p, q)} = 0'];
            return midChoiceQ(r, '다음 이차방정식 중 실근이 없는 것은?', ans, wrongOf(r, ans, ws),
                '$ans의 판별식은 D = ${pn(-2 * p)}^{2} − 4 × ${p * p + q} = −${4 * q} < 0이니까 실근이 없어요(허근만 가져요). 나머지는 D ≥ 0이에요');
        }
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m3QrApplied = appliedTree(
  id: '중3-이차관계-응용',
  title: '이차함수와 이차방정식 응용·심화',
  codes: const ['9수02-22'],
  summary: 'x축이나 직선과의 교점의 개수 조건을 판별식으로 바꾸고, 교점의 좌표로 도형의 넓이를 구해요. 허근이 주어지면 그 근을 가진 이차방정식을 거꾸로 만들어요.',
  legacy: const ['M-FN-46'],
  remember: 'x축과의 교점의 x좌표 = 이차방정식의 실근 · D > 0 두 점 · D = 0 접한다 · D < 0 만나지 않는다 · i^{2} = −1',
  core: '교점의 개수는 y를 같게 놓은 이차방정식의 판별식 D = b^{2} − 4ac의 부호로 정해진다',
  typePrefix: 'M3-QRELX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '판별식 활용', '교점 · 넓이 활용', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      switch (i % 4) {
        case 0:
          final p = nz(r, 1, 8), b = -2 * p;
          return numQ('이차함수 y = x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + □의 그래프가 x축에 접할 때, □ 안에 알맞은 수는?', p * p,
              'D = ${pn(b)}^{2} − 4 × □ = 0이니까 □ = {${b * b}/4} = ${p * p}');
        case 1:
          final n = rnd(r, 2, 9);
          return numQ('이차방정식 x^{2} + □x + ${n * n} = 0이 중근을 가질 때, □ 안에 알맞은 양수는?', 2 * n,
              'D = □^{2} − 4 × ${n * n} = 0이니까 □^{2} = ${4 * n * n}, □ = ${2 * n}');
        case 2:
          final b = nz(r, 1, 6), c = rnd(r, 1, 9);
          if ((b * b) % c != 0 || b * b ~/ c == 1) continue;
          final a = b * b ~/ c;
          return numQ('이차함수 y = □x^{2} ${b < 0 ? '−' : '+'} ${lin(2 * b.abs(), 0)} + $c의 그래프가 x축에 접할 때, □ 안에 알맞은 수는?', a,
              'D = ${pn(2 * b)}^{2} − 4 × □ × $c = ${4 * b * b} − ${4 * c} × □ = 0이니까 □ = ${yo('$a')}');
        default:
          final m = rnd(r, -6, 6), p = rnd(r, -4, 4);
          final n = 2 * p - m;
          if (n == m || n.abs() > 9 || n == 0 || m == 0) continue;
          return numQ('이차함수 y = (x ${m > 0 ? '−' : '+'} ${m.abs()})(x − □)의 그래프의 축의 방정식이 x = ${yo(sgn(p))}. □ 안에 알맞은 수는?', n,
              'x축과 만나는 두 점 ${pt(m, 0)}, (□, 0)의 한가운데가 축이니까 (${sgn(m)} + □) ÷ 2 = ${sgn(p)}, □ = ${sgn(n)}');
      }
    }
  },
  reverse: (r, i) {
    while (true) {
      final (m, n) = _two(r, -6, 6);
      if (i.isEven) {
        final b = -(m + n), c = m * n;
        return numQ('이차함수 y = x^{2} + bx + c의 그래프가 x축과 두 점 ${pt(m, 0)}, ${pt(n, 0)}에서 만날 때, b + c의 값은?', b + c,
            'y = ${rootForm(1, m, n)} = ${yo(quad(1, b, c))}. b = ${sgn(b)}, c = ${sgn(c)}이니까 b + c = ${sgn(b + c)}',
            figure: _rootGraph(1, m, n));
      }
      if ((n - m).isOdd) continue;
      final h = (n - m) ~/ 2, q = -h * h;
      return numQ('이차함수 y = x^{2} + bx + c의 그래프가 x축과 두 점 ${pt(m, 0)}, ${pt(n, 0)}에서 만날 때, 꼭짓점의 y좌표는?', q,
          '축은 두 점의 한가운데 x = ${yo(sgn((m + n) ~/ 2))}. y = ${rootForm(1, m, n)}에 ${eul('x = ${sgn((m + n) ~/ 2)}')} 넣으면 y = ${pn(h)} × ${pn(-h)} = ${sgn(q)}');
    }
  },
  mix: (r, i) {
    while (true) {
      switch (i % 4) {
        case 0:
          final m = rnd(r, 2, 6);
          return numQ('이차함수 y = x^{2} − ${lin(2 * m, 0)} + k의 그래프가 x축과 서로 다른 두 점에서 만나도록 하는 자연수 k의 개수는?', m * m - 1,
              'D = ${4 * m * m} − 4k > 0이니까 k < ${m * m}. 자연수 k는 1부터 ${m * m - 1}까지 ${m * m - 1}개');
        case 1:
          final p = nz(r, 1, 4), q = rnd(r, -5, 5);
          final c = p * p + q;
          return numQ('이차함수 ${ys(1, -2 * p, c)}의 그래프와 직선 y = k가 만나지 않도록 하는 정수 k의 최댓값은?', q - 1,
              '${yv(1, p, q)}이니까 꼭짓점의 y좌표가 ${yo(sgn(q))}. 아래로 볼록하니까 k < ${sgn(q)}일 때 만나지 않아요. 가장 큰 정수 k는 ${sgn(q - 1)}');
        case 2:
          final p = nz(r, 1, 4), q = rnd(r, 1, 5);
          return numQ('이차방정식 x^{2} ${p > 0 ? '−' : '+'} ${lin(2 * p.abs(), 0)} + k = 0의 한 근이 ${sgn(p)} + ${_im(q)}일 때, 상수 k의 값은? (i^{2} = −1)', p * p + q * q,
              '두 근은 x = ${sgn(p)} ± ${_im(q)}이니까 ${vtx(1, p, 0)} = −${q * q}, 곧 ${quad(1, -2 * p, p * p + q * q)} = 0이에요. k = ${p * p + q * q}');
        default:
          final h = nz(r, 1, 3), t = rnd(r, -4, 4);
          final s = 2 * h;
          final kk = t + s * s ~/ 4;
          return numQ('직선 ${ig('y = ${lin(s, t)}')} 이차함수 y = x^{2} + k의 그래프에 접할 때, 상수 k의 값은?', kk,
              'x^{2} + k = ${lin(s, t)}에서 ${quad(1, -s, 0)} + k${_tail(-t)} = 0이에요. 접하니까 D = ${pn(-s)}^{2} − 4(k${_tail(-t)}) = 0, k = ${sgn(kk)}');
      }
    }
  },
  twoStep: (r, i) {
    while (true) {
      if (i.isEven) {
        final (m, n) = _two(r, -5, 5);
        if ((n - m).isOdd || n - m > 8) continue;
        final h = (n - m) ~/ 2, q = -h * h, p = (m + n) ~/ 2;
        if (q < -8) continue;
        final area = (n - m) * h * h ~/ 2;
        return numQ('그림과 같이 이차함수 y = ${rootForm(1, m, n)}의 그래프가 x축과 만나는 두 점을 A, B, 꼭짓점을 C라 할 때, 삼각형 ABC의 넓이는?', area,
            'A${pt(m, 0)}, B${pt(n, 0)}이니까 AB = ${n - m}. 꼭짓점 C는 x = ${sgn(p)}일 때 y = ${sgn(q)}이니까 높이는 ${h * h}. 넓이는 {1/2} × ${n - m} × ${h * h} = $area',
            figure: parabolaFig(1, p.toDouble(), q.toDouble(), vertex: 'C', xInts: const ['A', 'B'], fit: [m, n]));
      }
      if (i % 4 == 3) {
        final h = rnd(r, 1, 3), mm = rnd(r, -2, 5);
        final k = mm - h * h;
        return numQ('그림과 같이 이차함수 y = x^{2} + k의 그래프와 직선 ${ig('y = ${sgn(mm)}')} 두 점 P, Q에서 만나요. 선분 PQ의 길이가 ${2 * h}일 때, 상수 k의 값은?', k,
            'P, Q는 y축에 대하여 대칭이니까 Q의 x좌표는 ${2 * h} ÷ 2 = ${yo('$h')}. ${eul('Q${pt(h, mm)}')} 넣으면 ${sgn(mm)} = ${h * h} + k, k = ${sgn(k)}',
            figure: parabolaFig(1, 0, k.toDouble(), points: [('P', -h, mm), ('Q', h, mm)], lines: [(0, mm.toDouble())], fit: [h, mm]));
      }
      final h = nz(r, 1, 2), c = rnd(r, -6, 0);
      final k = c + h * h, ty = 2 * h * h + c, s = 2 * h;
      if (ty.abs() > 5 || k.abs() > 5) continue;
      return numQ('그림과 같이 직선 ${ig('y = ${lin(s, c)}')} 이차함수 y = x^{2} + k의 그래프에 점 T에서 접할 때, 상수 k의 값은?', k,
          'x^{2} + k = ${lin(s, c)}에서 ${quad(1, -s, 0)} + k${_tail(-c)} = 0이에요. 접하니까 D = ${pn(-s)}^{2} − 4(k${_tail(-c)}) = 0, k = ${sgn(k)} (T${pt(h, ty)})',
          figure: parabolaFig(1, 0, k.toDouble(), points: [('T', h, ty)], lines: [(s.toDouble(), c.toDouble())], fit: [h, ty]));
    }
  },
  speed: (r, i) {
    while (true) {
      switch (i % 3) {
        case 0:
          final a = nz(r, 1, 2), b = rnd(r, -6, 6), c = rnd(r, -5, 5);
          if (c == 0) continue;
          final d = _d(a, b, c);
          return numQ('${ys(a, b, c)}의 그래프와 x축의 교점의 개수는?', int.parse(_count(d)), 'D = ${sgn(d)}이니까 ${_count(d)}개');
        case 1:
          final n = rnd(r, 2, 8);
          return numQ('(${_im(n)})^{2}의 값은?', -n * n, 'i^{2} = −1이니까 (${_im(n)})^{2} = −${n * n}');
        default:
          final (m, n) = _two(r, -6, 6);
          return numQ('${ys(1, -(m + n), m * n)}의 그래프가 x축과 만나는 두 점의 x좌표의 합은?', m + n,
              '${fac(1, (1, -m), (1, -n))} = 0이니까 x = ${sgn(m)}, ${sgn(n)}. 합은 ${sgn(m + n)}');
      }
    }
  },
);

final ElemUnit unitM3Quadrel = ElemUnit(
  id: 'm3-quadrel',
  grade: 9,
  term: 1,
  title: '이차함수와 이차방정식의 관계 (심화)',
  achievementCodes: const ['9수02-22'],
  trees: [_m3Qr1, _m3Qr2, _m3Qr3, _m3Qr4],
  applied: _m3QrApplied,
);
