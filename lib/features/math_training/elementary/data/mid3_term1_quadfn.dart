/// 중3 1학기 — 이차함수와 그 그래프(이차함수의 뜻, y = ax^{2} · y = a(x − p)^{2} + q · y = ax^{2} + bx + c 의 그래프, 최댓값과 최솟값, 식 구하기) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-quadfn.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수02-21] · [9수02-22]. 최댓값 · 최솟값은 x의 범위가 실수 전체인 경우만 다룬다(범위가 정해진 최대 · 최소는 고등학교).
/// 그래프와 x축의 교점 · 판별식 · 이차방정식과의 관계는 심화 단원 m3-quadrel(mid3_term1_quadrel.dart)에서 다룬다.
/// 그래프 그림은 [parabolaFig](좌표평면 위 포물선, 꼭짓점 · 축 · 절편 이름표).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_poly_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_qfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;

/// a = n/d 를 화면 · 숫자판 답으로.
String _aS(int n, int d) => ratS(n, d);

/// 뒤에 붙는 상수항 글: 0이면 쓰지 않는다.
String _tail(int q) => q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}';

/// 꼭짓점 (p, q) 가 몇 사분면인지(p, q ≠ 0).
int _quadrant(int p, int q) => p > 0 ? (q > 0 ? 1 : 4) : (q > 0 ? 2 : 3);

/// 증가 · 감소 범위 보기: x > p · x < p (a 부호와 증가 · 감소에 따라 하나가 정답).
(String, List<String>) _range(int a, int p, {required bool increase}) {
  final right = (a > 0) == increase; // 축의 오른쪽에서 증가(아래로 볼록) 또는 감소(위로 볼록)
  final ans = right ? 'x > ${sgn(p)}' : 'x < ${sgn(p)}';
  final ws = <String>[right ? 'x < ${sgn(p)}' : 'x > ${sgn(p)}', if (p != 0) 'x > ${sgn(-p)}', if (p != 0) 'x < ${sgn(-p)}', 'x > ${sgn(p + 1)}'];
  return (ans, ws);
}

// ───────────────────────── 01 이차함수의 뜻과 y = ax^{2}의 그래프 ─────────────────────────

final ElemTree _m3Qf1 = manuscriptTree(
  id: '중3-이차함수-01',
  title: '이차함수의 뜻과 y = ax^{2}의 그래프',
  codes: const ['9수02-21', '9수02-22'],
  summary: 'y가 x에 대한 이차식 y = ax^{2} + bx + c (a ≠ 0)로 나타내어질 때 y를 x에 대한 이차함수라고 해요. '
      'y = ax^{2}의 그래프는 원점을 꼭짓점으로 하고 y축을 축으로 하는 포물선이에요. a > 0이면 아래로 볼록, a < 0이면 위로 볼록하고, a의 절댓값이 클수록 폭이 좁아져요.',
  legacy: const ['M-FN-12', 'M-FN-13', 'M-FN-14'],
  stages: [
    stage('중3-이차함수-01', 'compute', _c, '이차함수의 뜻 · 함숫값', 20, 'M3-QFN-01-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final k = rnd(r, 2, 5), a = nz(r, 1, 6), b = nz(r, 1, 9), c = nz(r, 1, 9);
            final yes = 'y = x(${lin(k, a)}) ${b < 0 ? '−' : '+'} ${b.abs()}';
            final ws = [
              'y = x(x ${a < 0 ? '−' : '+'} ${a.abs()}) − x^{2}',
              'y = ${lin(k, c)}',
              '${quad(k, a, 0)} = ${b.abs()}',
              'y = {$k/x^{2}}',
              'y = x^{3} ${a < 0 ? '−' : '+'} ${a.abs()}x',
            ];
            return midChoiceQ(r, '다음 중 y가 x에 대한 이차함수인 것은?', yes, wrongOf(r, yes, ws),
                '${yes.substring(4)} = ${quad(k, a, b)}이니까 y는 x에 대한 이차식이에요. x^{2}항이 없어지거나, 분모에 x가 있거나, y가 없는 방정식인 것은 이차함수가 아니에요');
          case 1:
            final a = nz(r, 1, 3), b = nz(r, 1, 6), c = nz(r, 1, 9), k = nz(r, 1, 4);
            final v = a * k * k + b * k + c;
            return numQ('이차함수 f(x) = ${quad(a, b, c)}에 대하여 f(${sgn(k)})의 값은?', v,
                'f(${sgn(k)}) = ${a == 1 ? '' : (a == -1 ? '−' : '${sgn(a)} × ')}${pn(k)}^{2} + ${pn(b)} × ${pn(k)} + ${pn(c)} = ${sgn(v)}');
          case 2:
            final a = nz(r, 1, 4), b = nz(r, 1, 6), c = nz(r, 1, 9), k = rnd(r, 1, 3) * (r.nextBool() ? 1 : -1);
            final v = a * k * k + b * k + c;
            return numQ('이차함수 f(x) = ax^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} ${c < 0 ? '−' : '+'} ${c.abs()}에서 f(${sgn(k)}) = ${sgn(v)}일 때, 상수 a의 값은?', a,
                '${eul('x = ${sgn(k)}')} 넣으면 ${lin(k * k, 0, 'a')}${_tail(b * k + c)} = ${sgn(v)}, ${lin(k * k, 0, 'a')} = ${sgn(v - b * k - c)}이니까 a = ${sgn(a)}',
                figure: graphOfStd(a, b, c, points: [ptMark(k, v)]));
          default:
            final k = rnd(r, 2, 6), b = nz(r, 1, 9), c = nz(r, 1, 9);
            return numQ('y = ax^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} − ${lin(k, 0, 'x^{2}')} ${c < 0 ? '−' : '+'} ${ig('${c.abs()}')} x에 대한 이차함수가 아닐 때, 상수 a의 값은?', k,
                '정리하면 y = (a − $k)x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} ${c < 0 ? '−' : '+'} ${c.abs()} 꼴이에요. a − $k = 0이면 x^{2}항이 없어져 일차함수가 되니까 a = $k');
        }
      }
    }),
    stage('중3-이차함수-01', 'compute2', _c, 'y = ax^{2}의 그래프', 20, 'M3-QFN-01-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final d = rnd(r, 1, 3), n = nz(r, 1, 5), k = nz(r, 1, 4);
            if (gcdInt(n.abs(), d) != 1 || (k * k * n) % d != 0) continue;
            final m = k * k * n ~/ d;
            if (m.abs() > 60) continue;
            final ans = ratTyped(n, d);
            return strQ('이차함수 y = ax^{2}의 그래프가 점 ${eul(pt(k, m))} 지날 때, 상수 a의 값은?', ans,
                '${eul('x = ${sgn(k)}, y = ${sgn(m)}')} 넣으면 ${sgn(m)} = a × ${pn(k)}^{2}, ${sgn(m)} = ${lin(k * k, 0, 'a')}이니까 a = ${_aS(n, d)}',
                figure: graphIf(n / d, 0, 0, points: [ptMark(k, m)]));
          case 1:
            // 폭 비교: |a| 가 서로 다른 세 함수.
            final pool = [(1, 3), (1, 2), (1, 1), (2, 1), (3, 1), (4, 1), (2, 3), (3, 2), (5, 1)]..shuffle(r);
            final picks = pool.take(3).toList();
            final vals = [for (final (n, d) in picks) n / d];
            if (vals.toSet().length < 3) continue;
            final narrow = i % 8 < 4;
            var best = 0;
            for (var j = 1; j < 3; j++) {
              if (narrow ? vals[j] > vals[best] : vals[j] < vals[best]) best = j;
            }
            final fs = [for (final (n, d) in picks) 'y = ${lead(r.nextBool() ? n : -n, d)}x^{2}'];
            return midChoiceQ(r, '다음 이차함수 중 그래프의 폭이 가장 ${narrow ? '좁은' : '넓은'} 것은?', fs[best], [for (var j = 0; j < 3; j++) if (j != best) fs[j]],
                'y = ax^{2}의 그래프는 a의 절댓값이 ${narrow ? '클수록 폭이 좁아요' : '작을수록 폭이 넓어요'}. 그래서 ${fs[best]}');
          case 2:
            final k = nz(r, 1, 3), n = nz(r, 1, 3);
            final m = n * k * k;
            if (m.abs() > 8) continue;
            return numQ('그림은 이차함수 y = ax^{2}의 그래프예요. 그래프가 점 P${eul(pt(k, m))} 지날 때, 상수 a의 값은?', n,
                '${eul('x = ${sgn(k)}, y = ${sgn(m)}')} 넣으면 ${sgn(m)} = ${lin(k * k, 0, 'a')}이니까 a = ${sgn(n)}',
                figure: parabolaFig(n.toDouble(), 0, 0, points: [('P', k, m)]));
          default:
            final d = rnd(r, 1, 4), n = rnd(r, 1, 5);
            if (gcdInt(n, d) != 1 || n == d && n != 1) continue;
            final s = r.nextBool() ? 1 : -1;
            final f = 'y = ${lead(s * n, d)}x^{2}';
            final ans = 'y = ${lead(-s * n, d)}x^{2}';
            final ws = ['y = ${lead(s * d, n)}x^{2}', 'y = ${lead(-s * d, n)}x^{2}', f, 'y = ${lead(-s * n * 2, d)}x^{2}'];
            return midChoiceQ(r, '이차함수 $f의 그래프와 x축에 대하여 대칭인 그래프를 나타내는 이차함수의 식은?', ans, wrongOf(r, ans, ws),
                'x축에 대하여 대칭이면 같은 x에서 y의 부호만 바뀌니까 x^{2}의 계수의 부호를 바꿔 $ans',
                figure: parabolaFig(s * n / d, 0, 0));
        }
      }
    }),
  ],
);

// ───────────────────────── 02 y = a(x − p)^{2} + q의 그래프 ─────────────────────────

final ElemTree _m3Qf2 = manuscriptTree(
  id: '중3-이차함수-02',
  title: 'y = a(x − p)^{2} + q의 그래프',
  codes: const ['9수02-22'],
  summary: 'y = a(x − p)^{2} + q의 그래프는 y = ax^{2}의 그래프를 x축의 방향으로 p만큼, y축의 방향으로 q만큼 평행이동한 포물선이에요. '
      '꼭짓점의 좌표는 (p, q), 축의 방정식은 x = p이고, 그래프의 모양(볼록한 방향과 폭)은 a가 정해요.',
  legacy: const ['M-FN-16', 'M-FN-17', 'M-FN-18', 'M-FN-44'],
  stages: [
    stage('중3-이차함수-02', 'compute', _c, '평행이동 · 꼭짓점 · 축', 20, 'M3-QFN-02-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = nz(r, 1, 4), p = nz(r, 1, 6), q = rnd(r, -7, 7);
            final ans = yv(a, p, q);
            final ws = [yv(a, -p, q), yv(a, p, -q), yv(a, -p, -q), yv(-a, p, q)];
            final move = q == 0 ? 'x축의 방향으로 ${sgn(p)}만큼' : 'x축의 방향으로 ${sgn(p)}만큼, y축의 방향으로 ${sgn(q)}만큼';
            return midChoiceQ(r, '이차함수 y = ${lead(a)}x^{2}의 그래프를 $move 평행이동한 그래프를 나타내는 이차함수의 식은?', ans, wrongOf(r, ans, ws),
                'x축의 방향으로 ${sgn(p)}만큼 옮기면 x 대신 x − ${pn(p)}${q == 0 ? '' : ', y축의 방향으로 ${sgn(q)}만큼 옮기면 뒤에 ${eul(sgn(q))} 더해요'}. 그래서 $ans',
                figure: parabolaFig(a.toDouble(), 0, 0));
          case 1:
            final a = nz(r, 1, 4), p = rnd(r, -7, 7), q = rnd(r, -7, 7);
            if (p == 0 && q == 0 || p == q || p == -q) continue;
            final ans = pt(p, q);
            final ws = [pt(-p, q), pt(p, -q), pt(-p, -q), pt(q, p)];
            return midChoiceQ(r, '이차함수 ${yv(a, p, q)}의 그래프의 꼭짓점의 좌표는?', ans, wrongOf(r, ans, ws),
                'y = a(x − p)^{2} + q의 꼭짓점은 (p, q)예요. ${vtx(a, p, q)}에서 p = ${sgn(p)}, q = ${sgn(q)}이니까 $ans');
          case 2:
            final a = nz(r, 1, 4), p = nz(r, 1, 8), q = rnd(r, -9, 9);
            return numQ('이차함수 ${yv(a, p, q)}의 그래프의 축의 방정식이 x = □일 때, □ 안에 알맞은 수는?', p,
                '축은 꼭짓점을 지나고 y축에 평행한 직선이에요. 꼭짓점이 ${pt(p, q)}이니까 축은 x = ${sgn(p)}');
          default:
            final a = nz(r, 1, 3), k = nz(r, 1, 3), q = nz(r, 1, 9);
            final m = a * k * k + q;
            return numQ('이차함수 y = ${lead(a)}x^{2}의 그래프를 y축의 방향으로 q만큼 평행이동한 그래프가 점 ${eul(pt(k, m))} 지날 때, q의 값은?', q,
                '옮긴 그래프는 y = ${lead(a)}x^{2} + q예요. ${eul('x = ${sgn(k)}, y = ${sgn(m)}')} 넣으면 ${sgn(m)} = ${sgn(a * k * k)} + q이니까 q = ${sgn(q)}',
                figure: parabolaFig(a.toDouble(), 0, 0));
        }
      }
    }),
    stage('중3-이차함수-02', 'compute2', _c, '그래프 읽기 · 성질', 25, 'M3-QFN-02-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = nz(r, 1, 3), p = rnd(r, -3, 3), q = rnd(r, -4, 4), d = nz(r, 1, 2);
            final s = p + d, t = a * d * d + q;
            if (t.abs() > 7 || s == 0 && t == 0) continue;
            return numQ('그림은 이차함수 y = a(x − p)^{2} + q의 그래프예요. 꼭짓점이 ${pt(p, q)}이고 점 P${eul(pt(s, t))} 지날 때, 상수 a의 값은?', a,
                '꼭짓점이 ${pt(p, q)}이니까 y = a${p == 0 ? 'x' : '(x ${p > 0 ? '−' : '+'} ${p.abs()})'}^{2}${q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}'} 꼴이에요. 점 P를 넣으면 ${sgn(t)} = ${lin(d * d, 0, 'a')}${_tail(q)}이니까 a = ${sgn(a)}',
                figure: parabolaFig(a.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q), points: [('P', s, t)]));
          case 1:
            final a = nz(r, 1, 4), p = rnd(r, -6, 6), q = rnd(r, -9, 9);
            final inc = i % 8 < 4;
            final (ans, ws) = _range(a, p, increase: inc);
            return midChoiceQ(r, '이차함수 ${yv(a, p, q)}에서 x의 값이 증가할 때 y의 값은 ${inc ? '증가' : '감소'}하는 x의 범위는?', ans, wrongOf(r, ans, ws),
                '${a > 0 ? '아래로' : '위로'} 볼록한 포물선이고 축이 x = ${yo(sgn(p))}. ${a > 0 ? '축의 왼쪽에서는 감소, 오른쪽에서는 증가' : '축의 왼쪽에서는 증가, 오른쪽에서는 감소'}하니까 $ans',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), axis: 'x = ${sgn(p)}'));
          case 2:
            final a = nz(r, 1, 4), p = nz(r, 1, 8), q = nz(r, 1, 9);
            final n = _quadrant(p, q);
            return numQ('이차함수 ${yv(a, p, q)}의 그래프의 꼭짓점은 제몇사분면 위에 있을까요? (숫자로 답하기)', n,
                '꼭짓점은 ${yo(pt(p, q))}. x좌표가 ${p > 0 ? '양수' : '음수'}, y좌표가 ${q > 0 ? '양수' : '음수'}이니까 제$n사분면');
          default:
            final a = nz(r, 1, 3), p = nz(r, 1, 5), q = rnd(r, -6, 6), d = nz(r, 1, 4);
            final x = p + d, y = a * d * d + q;
            return numQ('이차함수 ${yv(a, p, q)}의 그래프 위의 점 ${gwa(pt(x, y))} 축에 대하여 대칭인 점의 x좌표는?', p - d,
                '축은 x = ${yo(sgn(p))}. 점 ${eun(pt(x, y))} 축에서 ${d.abs()}만큼 ${d > 0 ? '오른쪽' : '왼쪽'}에 있으니까 대칭인 점은 ${d > 0 ? '왼쪽' : '오른쪽'}으로 ${d.abs()}만큼 간 x = ${sgn(p - d)}',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), axis: 'x = ${sgn(p)}', points: [ptMark(x, y)]));
        }
      }
    }),
  ],
);

// ───────────────────────── 03 y = ax^{2} + bx + c의 그래프 ─────────────────────────

/// y = ax^{2} + bx + c 를 꼭짓점 꼴로 바꾸는 풀이 글(b 는 2a 의 배수).
String _complete(int a, int b, int c) {
  final p = -b ~/ (2 * a), q = c - a * p * p;
  if (a == 1) {
    return '${quad(1, b, c)} = (x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + ${p * p}) − ${p * p}${_tail(c)} = ${vtx(1, p, q)}';
  }
  final ba = b ~/ a;
  return '${quad(a, b, c)} = ${lead(a)}(x^{2} ${ba < 0 ? '−' : '+'} ${lin(ba.abs(), 0)})${c == 0 ? '' : ' ${c < 0 ? '−' : '+'} ${c.abs()}'} = ${vtx(a, p, q)}';
}

/// 그래프 고르기: y = ax^{2} + bx + c(꼭짓점 (p, q), p · q ≠ 0)의 그래프를 꼭짓점 · 축 이름표가 달린 그림 다섯 개 중에서 고른다.
ElemProblem _graphChoice(Random r, int a, int p, int q) {
  final b = -2 * a * p, c = a * p * p + q;
  final ans = yv(a, p, q);
  final alts = <String>{yv(a, -p, q), yv(-a, p, q), yv(a, p, -q), yv(-a, -p, q)}.toList()..shuffle(r);
  ElemFigure fig(String f) {
    final m = RegExp(r'^y = (−?)(\d?)\(x ([−+]) (\d)\)\^\{2\} ([−+]) (\d)$').firstMatch(f)!;
    final aa = (m[1]!.isEmpty ? 1 : -1) * (m[2]!.isEmpty ? 1 : int.parse(m[2]!));
    final pp = (m[3] == '−' ? 1 : -1) * int.parse(m[4]!);
    final qq = (m[5] == '+' ? 1 : -1) * int.parse(m[6]!);
    return parabolaFig(aa.toDouble(), pp.toDouble(), qq.toDouble(), vertex: pt(pp, qq), axis: 'x = ${sgn(pp)}');
  }

  return midFigureChoiceQ(r, '다음 중 이차함수 ${ys(a, b, c)}의 그래프는?', ans, alts.take(4), fig,
      '${_complete(a, b, c)}이니까 꼭짓점이 ${pt(p, q)}이고 ${a > 0 ? '아래로' : '위로'} 볼록한 포물선이에요');
}

final ElemTree _m3Qf3 = manuscriptTree(
  id: '중3-이차함수-03',
  title: 'y = ax^{2} + bx + c의 그래프',
  codes: const ['9수02-22'],
  summary: 'y = ax^{2} + bx + c는 완전제곱식을 이용해 y = a(x − p)^{2} + q 꼴로 고치면 꼭짓점과 축을 알 수 있어요. '
      'y축과 만나는 점의 y좌표(y절편)는 x = 0일 때의 값 c예요. a > 0이면 축의 왼쪽에서 감소, 오른쪽에서 증가하고, a < 0이면 그 반대예요.',
  legacy: const ['M-FN-19', 'M-FN-20', 'M-FN-15', 'M-FN-43'],
  stages: [
    stage('중3-이차함수-03', 'compute', _c, '꼭짓점 꼴로 고치기', 25, 'M3-QFN-03-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final p = nz(r, 1, 6), q = rnd(r, -9, 9);
            final b = -2 * p, c = p * p + q;
            if (c == 0) continue;
            return numQ('이차함수 ${eul(ys(1, b, c))} y = (x − p)^{2} + q 꼴로 나타낼 때, q의 값은?', q,
                '${_complete(1, b, c)}이니까 q = ${sgn(q)}');
          case 1:
            final a = nz(r, 2, 3), p = nz(r, 1, 4), q = rnd(r, -9, 9);
            final b = -2 * a * p, c = a * p * p + q;
            if (c.abs() > 60 || p + q == 0) continue;
            return numQ('이차함수 ${eul(ys(a, b, c))} y = a(x − p)^{2} + q 꼴로 나타낼 때, p + q의 값은?', p + q,
                '${_complete(a, b, c)}이니까 p = ${sgn(p)}, q = ${sgn(q)}, p + q = ${sgn(p + q)}');
          case 2:
            final a = nz(r, 1, 3), p = nz(r, 1, 5), q = rnd(r, -8, 8);
            if (p == q || p == -q) continue;
            final b = -2 * a * p, c = a * p * p + q;
            if (c.abs() > 60) continue;
            if (q != 0 && q.abs() <= 7 && i % 8 < 4) return _graphChoice(r, a, p, q);
            final ans = pt(p, q);
            final ws = [pt(-p, q), pt(p, -q), pt(p, c), pt(-p, -q)];
            return midChoiceQ(r, '이차함수 ${ys(a, b, c)}의 그래프의 꼭짓점의 좌표는?', ans, wrongOf(r, ans, ws),
                '${_complete(a, b, c)}이니까 꼭짓점은 $ans');
          default:
            // y = ax^{2} + bx (c = 0): 원점을 지나는 포물선.
            final a = nz(r, 1, 3), p = nz(r, 1, 6);
            final b = -2 * a * p;
            return numQ('이차함수 ${ys(a, b, 0)}의 그래프의 축의 방정식이 x = □일 때, □ 안에 알맞은 수는?', p,
                '${_complete(a, b, 0)}이니까 축은 x = ${sgn(p)}');
        }
      }
    }),
    stage('중3-이차함수-03', 'compute2', _c, 'y절편 · 증가 · 감소 · 그래프', 25, 'M3-QFN-03-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = nz(r, 1, 4), b = nz(r, 1, 9), c = nz(r, 1, 12);
            return numQ('이차함수 ${ys(a, b, c)}의 그래프가 y축과 만나는 점의 y좌표는?', c,
                'y축 위의 점은 x좌표가 0이에요. ${eul('x = 0')} 넣으면 y = ${sgn(c)}');
          case 1:
            final a = nz(r, 1, 3), p = nz(r, 1, 5), q = rnd(r, -8, 8);
            final b = -2 * a * p, c = a * p * p + q;
            if (c.abs() > 60) continue;
            final inc = i % 8 < 4;
            final (ans, ws) = _range(a, p, increase: inc);
            return midChoiceQ(r, '이차함수 ${ys(a, b, c)}에서 x의 값이 증가할 때 y의 값은 ${inc ? '증가' : '감소'}하는 x의 범위는?', ans, wrongOf(r, ans, ws),
                '${_complete(a, b, c)}이니까 축은 x = ${sgn(p)}이고 ${a > 0 ? '아래로' : '위로'} 볼록해요. 그래서 $ans',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), axis: 'x = ${sgn(p)}'));
          case 2:
            // 그래프 고르기: 꼭짓점 이름표가 달린 그림 세 개.
            final a = nz(r, 1, 2), p = nz(r, 1, 3), q = nz(r, 1, 3);
            if ((a * p * p + q).abs() > 7) continue;
            return _graphChoice(r, a, p, q);
          default:
            final p = nz(r, 1, 3), q = rnd(r, -4, 3);
            final b = -2 * p, c = p * p + q;
            if (b + c == 0) continue;
            return numQ('그림은 이차함수 y = x^{2} + bx + c의 그래프예요. 꼭짓점이 ${pt(p, q)}일 때, b + c의 값은?', b + c,
                '꼭짓점이 ${pt(p, q)}이니까 ${yv(1, p, q)} = ${yo(quad(1, b, c))}. b = ${sgn(b)}, c = ${sgn(c)}이니까 b + c = ${sgn(b + c)}',
                figure: parabolaFig(1, p.toDouble(), q.toDouble(), vertex: pt(p, q), axis: 'x = ${sgn(p)}'));
        }
      }
    }),
  ],
);

// ───────────────────────── 04 최댓값과 최솟값 · 이차함수의 식 구하기 ─────────────────────────

final ElemTree _m3Qf4 = manuscriptTree(
  id: '중3-이차함수-04',
  title: '최댓값과 최솟값 · 이차함수의 식 구하기',
  codes: const ['9수02-22'],
  summary: 'y = a(x − p)^{2} + q에서 a > 0이면 x = p일 때 최솟값 q를 갖고 최댓값은 없어요. a < 0이면 x = p일 때 최댓값 q를 갖고 최솟값은 없어요. '
      '꼭짓점과 다른 한 점을 알면 y = a(x − p)^{2} + q에, 세 점을 알면 y = ax^{2} + bx + c에 좌표를 넣어 식을 구해요.',
  legacy: const ['M-FN-23', 'M-FN-25', 'M-FN-27'],
  stages: [
    stage('중3-이차함수-04', 'compute', _c, '최댓값과 최솟값', 20, 'M3-QFN-04-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = nz(r, 1, 4), p = rnd(r, -6, 6), q = nz(r, 1, 12);
            final kind = a > 0 ? '최솟값' : '최댓값';
            return numQ('이차함수 ${yv(a, p, q)}의 $kind은?', q,
                '${a > 0 ? '아래로' : '위로'} 볼록하니까 꼭짓점 ${pt(p, q)}에서 $kind을 가져요. $kind은 ${yo(sgn(q))}');
          case 1:
            final a = nz(r, 1, 3), p = nz(r, 1, 5), q = rnd(r, -9, 9);
            final b = -2 * a * p, c = a * p * p + q;
            if (c.abs() > 60) continue;
            final kind = a > 0 ? '최솟값' : '최댓값';
            return numQ('이차함수 ${ys(a, b, c)}의 $kind은?', q, '${_complete(a, b, c)}이니까 x = ${sgn(p)}일 때 $kind ${sgn(q)}');
          case 2:
            final p = nz(r, 1, 6), q = rnd(r, -9, 9);
            final b = -2 * p, c = p * p + q;
            if (b + c == 0) continue;
            return numQ('이차함수 y = x^{2} + ax + b가 x = ${sgn(p)}일 때 최솟값 ${eul(sgn(q))} 가질 때, 상수 a, b에 대하여 a + b의 값은?', b + c,
                '${yv(1, p, q)} = ${quad(1, b, c)}이니까 a = ${sgn(b)}, b = ${sgn(c)}, a + b = ${sgn(b + c)}',
                figure: graphIf(1, p.toDouble(), q.toDouble(), vertex: pt(p, q)));
          default:
            final p = nz(r, 1, 5), m = rnd(r, -6, 9);
            final b = 2 * p, k = m - p * p;
            if (k == 0) continue;
            return numQ('이차함수 y = −x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + k의 최댓값이 ${sgn(m)}일 때, 상수 k의 값은?', k,
                'y = −(x^{2} ${b < 0 ? '+' : '−'} ${lin(b.abs(), 0)}) + k = ${vtx(-1, p, 0)} + ${p * p} + k예요. 최댓값은 ${p * p} + k = ${sgn(m)}이니까 k = ${sgn(k)}');
        }
      }
    }),
    stage('중3-이차함수-04', 'compute2', _c, '이차함수의 식 구하기', 30, 'M3-QFN-04-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final a = nz(r, 1, 3), p = nz(r, 1, 4), q = rnd(r, -6, 6), d = nz(r, 1, 2);
            final s = p + d, t = a * d * d + q;
            final ans = yv(a, p, q);
            final ws = [yv(-a, p, q), yv(a, -p, q), yv(a, p, -q), yv(a + (a > 0 ? 1 : -1), p, q)];
            return midChoiceQ(r, '그래프의 꼭짓점의 좌표가 ${pt(p, q)}이고 점 ${eul(pt(s, t))} 지나는 이차함수의 식은?', ans, wrongOf(r, ans, ws),
                'y = a${p > 0 ? '(x − $p)' : '(x + ${-p})'}^{2}${q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}'}에 점 ${eul(pt(s, t))} 넣으면 ${sgn(t)} = ${lin(d * d, 0, 'a')}${q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}'}이니까 a = ${sgn(a)}',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q), points: [ptMark(s, t)]));
          case 1:
            final a = nz(r, 1, 2), p = nz(r, 1, 3), q = rnd(r, -5, 5), d = nz(r, 1, 3);
            if (d == -p || d == p) continue;
            final b = -2 * a * p, c = a * p * p + q;
            final s = p + d, t = a * d * d + q;
            if (c.abs() > 40 || s == 0) continue;
            final ans = ys(a, b, c);
            final ws = [ys(a, -b, c), ys(-a, b, c), ys(a, b, c + 1), ys(a, b, -c)];
            return midChoiceQ(r, '그래프의 축의 방정식이 x = ${sgn(p)}이고 두 점 ${pt(0, c)}, ${eul(pt(s, t))} 지나는 이차함수의 식은?', ans, wrongOf(r, ans, ws),
                'y = a(x ${p > 0 ? '−' : '+'} ${p.abs()})^{2} + q에 두 점을 넣으면 ${sgn(c)} = ${lin(p * p, 0, 'a')} + q, ${sgn(t)} = ${lin(d * d, 0, 'a')} + q예요. 풀면 a = ${sgn(a)}, q = ${sgn(q)}이니까 ${yv(a, p, q)} = ${quad(a, b, c)}',
                figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), axis: 'x = ${sgn(p)}', points: [ptMark(0, c), ptMark(s, t)]));
          case 2:
            final a = nz(r, 1, 3), b = nz(r, 1, 6), c = rnd(r, -6, 6);
            final u = a + b + c, w = a - b + c;
            return numQ('이차함수 y = ax^{2} + bx + c의 그래프가 세 점 ${pt(0, c)}, ${pt(1, u)}, ${eul(pt(-1, w))} 지날 때, 상수 b의 값은?', b,
                '세 점을 넣으면 c = ${sgn(c)}, a + b + c = ${sgn(u)}, a − b + c = ${yo(sgn(w))}. 두 식을 빼면 2b = ${sgn(u - w)}이니까 b = ${sgn(b)}');
          default:
            final a = nz(r, 1, 2), p = nz(r, 1, 2), q = rnd(r, -4, 4);
            final c = a * p * p + q;
            if (c.abs() > 7 || c == q) continue;
            final ans = yv(a, p, q);
            final ws = [yv(-a, p, q), yv(a, -p, q), yv(a, p, c), yv(a * 2, p, q)];
            return midChoiceQ(r, '그림과 같은 포물선을 그래프로 하는 이차함수의 식은?', ans, wrongOf(r, ans, ws),
                '꼭짓점이 ${pt(p, q)}이니까 y = a${p > 0 ? '(x − $p)' : '(x + ${-p})'}^{2}${q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}'} 꼴이에요. 점 ${eul(pt(0, c))} 넣으면 ${sgn(c)} = ${lin(p * p, 0, 'a')}${q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}'}이니까 a = ${sgn(a)}',
                figure: parabolaFig(a.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q), yInt: pt(0, c)));
        }
      }
    }),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _m3QfApplied = appliedTree(
  id: '중3-이차함수-응용',
  title: '이차함수 응용·심화',
  codes: const ['9수02-22'],
  summary: '평행이동한 그래프의 식, 꼭짓점 · y절편으로 만든 도형의 넓이, 합이나 둘레가 정해진 상황의 최댓값 · 최솟값을 이차함수로 구해요. '
      '활용 문제는 구할 양을 x에 대한 이차함수로 나타내고 y = a(x − p)^{2} + q 꼴로 고쳐 꼭짓점에서 최댓값이나 최솟값을 읽어요.',
  legacy: const ['M-FN-28', 'M-FN-38', 'M-QUAD-21', 'M-QUAD-24'],
  remember: '꼭짓점 (p, q) · 축 x = p · a > 0이면 최솟값 q, a < 0이면 최댓값 q · y절편은 x = 0일 때의 값',
  core: '이차함수의 최댓값 · 최솟값은 y = a(x − p)^{2} + q 꼴로 고쳐 꼭짓점에서 읽는다',
  typePrefix: 'M3-QFNX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '최댓값 · 최솟값 활용', '넓이 · 높이 활용', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final p = nz(r, 1, 6), q = rnd(r, -9, 9);
      if (i.isEven) {
        final b = -2 * p, c = p * p + q;
        if (c == 0) continue;
        return numQ('${quad(1, b, 0)} + □ = ${vtx(1, p, q)}일 때, □ 안에 알맞은 수는?', c,
            '${vtx(1, p, q)} = x^{2} ${b < 0 ? '−' : '+'} ${lin(b.abs(), 0)} + ${p * p}${_tail(q)}이니까 □ = ${sgn(c)}');
      }
      final a = nz(r, 1, 3);
      final box = '${lead(a)}(x ${p > 0 ? '−' : '+'} □)^{2}${q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}'}';
      return numQ('이차함수 y = $box의 그래프의 꼭짓점의 좌표가 ${pt(p, q)}일 때, □ 안에 알맞은 자연수는?', p.abs(),
          '꼭짓점의 x좌표가 ${sgn(p)}이니까 ${p > 0 ? '(x − ${p.abs()})' : '(x + ${p.abs()})'}^{2}이고 □ = ${p.abs()}');
    }
  },
  reverse: (r, i) {
    while (true) {
      final a = nz(r, 1, 3), p = rnd(r, -5, 5), q = rnd(r, -6, 6), m = nz(r, 1, 5), n = nz(r, 1, 6);
      if (m + n == 0) continue;
      final pp = p + m, qq = q + n;
      if (i.isEven) {
        return numQ('이차함수 ${yv(a, p, q)}의 그래프를 x축의 방향으로 m만큼, y축의 방향으로 n만큼 평행이동하면 이차함수 ${yv(a, pp, qq)}의 그래프와 겹쳐요. m + n의 값은?', m + n,
            '꼭짓점이 ${pt(p, q)}에서 ${ro(pt(pp, qq))} 옮겨졌으니까 m = ${sgn(m)}, n = ${sgn(n)}, m + n = ${sgn(m + n)}',
            figure: _twoGraphs(a, p, q, pp, qq));
      }
      final c = a * pp * pp + qq;
      if (c.abs() > 60) continue;
      return numQ('이차함수 ${yv(a, p, q)}의 그래프를 x축의 방향으로 ${sgn(m)}만큼, y축의 방향으로 ${sgn(n)}만큼 평행이동한 그래프가 y축과 만나는 점의 y좌표는?', c,
          '옮긴 그래프는 ${yo(yv(a, pp, qq))}. ${eul('x = 0')} 넣으면 y = ${sgn(a)} × ${pn(-pp)}^{2}${_tail(qq)} = ${sgn(c)}',
          figure: graphIf(a.toDouble(), p.toDouble(), q.toDouble(), vertex: pt(p, q)));
    }
  },
  mix: (r, i) {
    switch (i % 4) {
      case 0:
        final h = rnd(r, 3, 15), s = 2 * h;
        return numQ('합이 $s인 두 수의 곱의 최댓값은?', h * h,
            '한 수를 x라 하면 다른 수는 $s − x, 곱은 y = x($s − x) = ${yo(vtx(-1, h, h * h))}. 그래서 x = $h일 때 최댓값 ${h * h}');
      case 1:
        final k = rnd(r, 2, 12), l = 4 * k;
        return numQ('둘레의 길이가 $l cm인 직사각형의 넓이의 최댓값은 몇 cm²일까요?', k * k,
            '가로를 x cm라 하면 세로는 (${l ~/ 2} − x) cm, 넓이는 y = x(${l ~/ 2} − x) = ${yo(vtx(-1, k, k * k))}. x = $k일 때 최댓값 ${k * k}');
      case 2:
        final h = rnd(r, 2, 12), d = 2 * h;
        return numQ('차가 $d인 두 수의 곱의 최솟값은?', -h * h,
            '작은 수를 x라 하면 큰 수는 x + $d, 곱은 y = x(x + $d) = ${yo(vtx(1, -h, -h * h))}. x = ${sgn(-h)}일 때 최솟값 ${sgn(-h * h)}');
      default:
        final h = rnd(r, 2, 10), s = 2 * h;
        return numQ('x + y = $s일 때, x^{2} + y^{2}의 최솟값은?', 2 * h * h,
            'y = $s − x를 넣으면 x^{2} + ($s − x)^{2} = ${yo(vtx(2, h, 2 * h * h))}. x = $h일 때 최솟값 ${2 * h * h}');
    }
  },
  twoStep: (r, i) {
    while (true) {
      switch (i % 4) {
        case 0:
          final k = rnd(r, 1, 6), v = 10 * k;
          return numQ('지면에서 초속 $v m로 쏘아 올린 공의 x초 후의 높이(m)는 ${yo('${v}x − 5x^{2}')}. 공이 가장 높이 올라갔을 때의 높이는 몇 m일까요?', 5 * k * k,
              '${v}x − 5x^{2} = ${vtx(-5, k, 5 * k * k)}이니까 x = $k일 때 최댓값 ${5 * k * k}');
        case 1:
          final k = rnd(r, 1, 6), v = 10 * k, h0 = rnd(r, 1, 30);
          return numQ('높이 $h0 m인 곳에서 초속 $v m로 쏘아 올린 공의 x초 후의 높이(m)는 ${yo('−5x^{2} + ${v}x + $h0')}. 공이 가장 높이 올라가는 것은 몇 초 후일까요?', k,
              '−5x^{2} + ${v}x + $h0 = ${vtx(-5, k, 5 * k * k + h0)}이니까 x = $k일 때 가장 높아요');
        case 2:
          // 꼭짓점 A, y축과 만나는 점 B, 원점 O 로 만든 삼각형 AOB.
          final a = nz(r, 1, 2), p = nz(r, 1, 4), q = rnd(r, -4, 5);
          final c = a * p * p + q;
          if (c == 0 || c.abs() > 7 || (c * p).abs() % 2 != 0) continue;
          final area = (c * p).abs() ~/ 2;
          return numQ('그림과 같이 이차함수 ${yv(a, p, q)}의 그래프의 꼭짓점을 A, y축과 만나는 점을 B라 할 때, 삼각형 AOB의 넓이는? (O는 원점)', area,
              'B${pt(0, c)}이니까 OB = ${c.abs()}이고, 높이는 A의 x좌표의 절댓값 ${yo('${p.abs()}')}. 넓이는 {1/2} × ${c.abs()} × ${p.abs()} = $area',
              figure: parabolaFig(a.toDouble(), p.toDouble(), q.toDouble(), vertex: 'A', yInt: 'B'));
        default:
          final k = rnd(r, 2, 10), l = 4 * k;
          return numQ('길이가 $l m인 울타리로 한쪽 면이 벽인 직사각형 모양의 우리를 만들려고 해요. 벽에 수직인 변의 길이를 x m라 할 때, 우리의 넓이의 최댓값은 몇 m²일까요?', 2 * k * k,
              '벽과 평행한 변은 ($l − 2x) m이니까 넓이는 y = x($l − 2x) = ${yo(vtx(-2, k, 2 * k * k))}. x = $k일 때 최댓값 ${2 * k * k}',
              figure: _pen(l, k));
      }
    }
  },
  speed: (r, i) {
    final a = nz(r, 1, 4), p = nz(r, 1, 8), q = rnd(r, -9, 9);
    switch (i % 3) {
      case 0:
        return numQ('이차함수 ${yv(a, p, q)}의 그래프의 꼭짓점의 x좌표는?', p, '꼭짓점은 ${pt(p, q)}');
      case 1:
        return numQ('이차함수 ${yv(a, p, q)}의 ${a > 0 ? '최솟값' : '최댓값'}은?', q, '꼭짓점의 y좌표 ${sgn(q)}');
      default:
        final c = a * p * p + q;
        return numQ('이차함수 ${yv(a, p, q)}의 그래프가 y축과 만나는 점의 y좌표는?', c, '${eul('x = 0')} 넣으면 ${sgn(a)} × ${pn(-p)}^{2}${_tail(q)} = ${sgn(c)}');
    }
  },
);

/// 평행이동 전후 두 포물선(꼭짓점 이름표). 눈금 밖이면 null.
ElemFigure? _twoGraphs(int a, int p, int q, int pp, int qq) {
  if ([p, q, pp, qq].any((v) => v.abs() > 8)) return null;
  return ElemPlaneFigure(range: rangeFor([p, q, pp, qq]), parabolas: [
    ElemParabola(a.toDouble(), p.toDouble(), q.toDouble(), vertexLabel: pt(p, q)),
    ElemParabola(a.toDouble(), pp.toDouble(), qq.toDouble(), vertexLabel: pt(pp, qq)),
  ]);
}

/// 벽에 붙인 직사각형 우리(벽은 위쪽 변 AD, 점선). 세로 x m, 가로 (L − 2x) m.
ElemFigure _pen(int l, int k) {
  final w = (l - 2 * k).toDouble(), h = k.toDouble();
  return geoFig({'A': (0, h), 'B': (0, 0), 'C': (w, 0), 'D': (w, h)},
      dash: const ['AD'], seg: const ['AB', 'BC', 'CD'], right: const ['ABC', 'BCD'], side: [('AB', 'x m'), ('CD', 'x m'), ('BC', '($l − 2x) m'), ('AD', '벽')]);
}

final ElemUnit unitM3Quadfn = ElemUnit(
  id: 'm3-quadfn',
  grade: 9,
  term: 1,
  title: '이차함수와 그 그래프',
  achievementCodes: const ['9수02-21', '9수02-22'],
  trees: [_m3Qf1, _m3Qf2, _m3Qf3, _m3Qf4],
  applied: _m3QfApplied,
);
