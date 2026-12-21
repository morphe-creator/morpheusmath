/// 고2 추가학습 「절댓값 함수의 미분과 적분」 심화 사다리: 응용 → 심화 Lv1 → 심화 Lv2 → 최상위.
///
/// 레벨마다 세 유형을 돌린다: ① ㄱ·ㄴ·ㄷ 합답형 ② 계산(모의고사 21 · 22 · 30번 꼴) ③ 풀이 1 vs 풀이 2 비교.
/// 모든 풀이 끝에 「발상 트리거」를 붙인다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_absfn_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high_absfn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

List<HapStmt>? _stmts(Random r, HapStmt? Function(int kind, bool truth) make, int kinds) {
  final want = hapTarget(r);
  final order = [for (var k = 0; k < kinds; k++) k]..shuffle(r);
  final out = <HapStmt>[];
  for (var j = 0; j < 3; j++) {
    final s = make(order[j], want[j]);
    if (s == null || s.truth != want[j]) return null;
    out.add(s);
  }
  return out;
}

ElemProblem _frQ(Random r, String prompt, Fr v, String why) => frOrSigned(r, prompt, v, [-v, v + fi(1), v * fi(2), v - fi(1)], why);

/// 틀린 값 하나(정답과 다르게).
int _off(Random r, int v) => v + pick<int>(r, const [1, -1, 2, -2]);

// ───────────────────────── Lv 2 응용 ─────────────────────────

const String _trig2 = '꺾이는 점에서는 「오른쪽 식의 기울기」와 「왼쪽 식의 기울기」를 따로 구해 비교해요. 절댓값 적분은 안이 0이 되는 곳에서 나눠요.';

ElemAdvancedItem _l2Hap(Random r) {
  while (true) {
    final a = rnd(r, -3, 3);
    final b = r.nextInt(3) == 0 ? a : a + nz(r, 1, 3);
    int fp(int c) => (c > a ? 1 : -1) * (2 * c - a - b);
    final iv = defInt(polyMul([1, -a], [1, -b]), a, a + 2);
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          if (truth != (a == b)) return null;
          return (text: '함수 f(x)는 x = ${numText(a)}에서 미분가능하다.', truth: truth, why: '우미분계수 ${numText(a - b)}, 좌미분계수 ${fyo(numText(b - a))}. ${a == b ? '둘 다 0이라 미분가능해요' : '서로 달라 미분가능하지 않아요'}');
        case 1:
          final v = a - b, shown = truth ? v : (v == 0 ? 1 : -v);
          return (text: '함수 f(x)의 x = ${numText(a)}에서의 우미분계수는 ${numText(shown)}이다.', truth: truth, why: 'x > ${numText(a)}에서 ${fira('f(x) = ${xf(a)}${xf(b)}')} 우미분계수는 ${fyo(numText(v))}');
        case 2:
          var c = rnd(r, -4, 4);
          if (c == a) c = a + 1;
          final v = fp(c), shown = truth ? v : _off(r, v);
          return (text: 'f′(${numText(c)}) = ${numText(shown)}이다.', truth: truth, why: 'x ${c > a ? '>' : '<'} ${numText(a)}에서 미분하면 f′(${numText(c)}) = ${fyo(numText(v))}');
        default:
          final shown = truth ? iv : iv + fi(1);
          return (text: '${defA(a, a + 2, 'f(x)')} = ${shown.text}이다.', truth: truth, why: 'x ≥ ${numText(a)}에서 ${fira('f(x) = ${xf(a)}${xf(b)}')} 적분하면 ${fyo(iv.text)}');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 f(x) = ${absProd(a, b)}에 대하여', s, _trig2));
  }
}

ElemAdvancedItem _l2Calc(Random r) {
  if (r.nextBool()) {
    final (p, q) = twoDistinct(r, -4, 4);
    final v = 4 * (q - p).abs();
    return _item(withTrigger(
        numQ('${jw('함수 f(x) = |${poly(rootsQuad(p, q))}|', fga)} 미분가능하지 않은 모든 점에서 (우미분계수) − (좌미분계수)의 값의 합은?', v,
            '꺾이는 점은 x = ${numText(p)}, x = ${fyo(numText(q))}. 각 점에서 안쪽 식의 미분계수의 절댓값은 ${fira('${(q - p).abs()}')} 차는 ${fyo('${2 * (q - p).abs()}')}. 합은 ${fyo('$v')}.'),
        _trig2));
  }
  final a = nz(r, 1, 4), b = rnd(r, -4, 4);
  final v = (a + b) * (b - a);
  return _item(withTrigger(
      signedQ(r, '함수 f(x) = x${absX(a)}${termS(b, 'x')}의 x = ${numText(a)}에서의 우미분계수와 좌미분계수의 곱은?', v,
          'x > ${numText(a)}에서 ${fira('f(x) = x(${xm(a)})${termS(b, 'x')}')} 우미분계수는 ${numText(a)}${tail(b)} = ${fyo(numText(a + b))}. 왼쪽은 ${fira('−x(${xm(a)})${termS(b, 'x')}')} 좌미분계수는 ${fyo(numText(b - a))}. 곱은 ${fyo(numText(v))}.'),
      _trig2));
}

ElemAdvancedItem _l2Compare(Random r) {
  final a = rnd(r, -3, 0), b = a + rnd(r, 2, 5), c = rnd(r, a + 1, b - 1);
  final v = absMulInt([1], [1, -c], a, b);
  final raw = defInt([1, -c], a, b);
  final absRaw = raw.sign < 0 ? -raw : raw;
  final lead = '${defA(a, b, absX(c))}의 값을';
  final g1 = '풀이 1: x = ${numText(c)}에서 구간을 나누어 ${defA(a, c, lin(-1, c))} + ${defA(c, b, xm(c))}를 계산하면 값은 ${v.text}이다.';
  final g2 = '풀이 2: 그래프와 x축 사이의 두 직각이등변삼각형의 넓이 ${Fr((c - a) * (c - a), 2).text} + ${feul(Fr((b - c) * (b - c), 2).text)} 더하면 값은 ${v.text}이다.';
  final b1 = '풀이 1: 절댓값을 떼고 ${defA(a, b, xm(c))}를 계산하면 값은 ${raw.text}이다.';
  final b2 = '풀이 2: ${defA(a, b, xm(c))}를 계산한 뒤 절댓값을 씌우면 값은 ${absRaw.text}이다.';
  final variant = r.nextInt(4);
  final whys = [
    '두 풀이 모두 옳아요. 구간을 나누든 삼각형 넓이로 보든 ${fyo(v.text)}.',
    '풀이 1이 옳아요. 풀이 2는 x = ${numText(c)}의 양쪽에서 생기는 상쇄를 그대로 두고 절댓값만 씌워서 ${fga(absRaw.text)} 나왔어요. 참값은 ${fyo(v.text)}.',
    '풀이 2가 옳아요. 풀이 1은 절댓값을 그냥 떼어 음수 부분을 빼 버렸어요. 참값은 ${fyo(v.text)}.',
    '두 풀이 모두 옳지 않아요. 절댓값은 안이 0이 되는 x = ${numText(c)}에서 나눠야 해요. 참값은 ${fyo(v.text)}.',
  ];
  return _item(cmpProblem(lead, variant, (g1, g2), (b1, b2), whys, '∫|f(x)|dx ≠ |∫f(x)dx|예요. 안이 0이 되는 점에서 나누거나 넓이로 봐요.'));
}

ElemAdvancedItem h2AbsLv2(Random r, int i) => switch (i % 3) {
      0 => _l2Hap(r),
      1 => _l2Calc(r),
      _ => _l2Compare(r),
    };

// ───────────────────────── Lv 3 심화 Lv1 ─────────────────────────

const String _trig3 = 'g(x) = (x − k)|f(x)|는 f(x)의 부호가 바뀌는 근에서만 꺾일 수 있어요. 그 근에서 x − k = 0이면 매끄러워요.';

ElemAdvancedItem _l3Hap(Random r) {
  while (true) {
    final (p, q) = twoDistinct(r, -3, 3);
    final k = pick<int>(r, [p, q, rnd(r, -4, 4)]);
    final f = rootsQuad(p, q);
    int gp(int c) {
      final fc = polyAt(f, c);
      final s = fc > 0 ? 1 : -1;
      return s * (fc + (c - k) * polyAt(dPoly(f), c));
    }

    final n = (k == p || k == q) ? 1 : 2;
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final at = r.nextBool() ? p : q;
          if (truth != (k == at)) return null;
          return (text: '함수 g(x)는 x = ${numText(at)}에서 미분가능하다.', truth: truth, why: '${fen('x = ${numText(at)}')} 부호가 바뀌는 근이라 ${fga(xm(k))} 0${k == at ? '이 되어 미분가능해요' : '이 아니라 꺾여요'}');
        case 1:
          final shown = truth ? n : (n == 1 ? 2 : 1);
          return (text: '함수 g(x)가 미분가능하지 않은 x의 개수는 $shown이다.', truth: truth, why: '두 홑근 중 ${xm(k)} = 0인 곳만 매끄러워 ${fyo('$n개')}');
        case 2:
          final c = max(p, q) + rnd(r, 1, 2);
          final v = gp(c), shown = truth ? v : _off(r, v);
          return (text: 'g′(${numText(c)}) = ${numText(shown)}이다.', truth: truth, why: 'x > ${numText(max(p, q))}에서 ${fira('g(x) = ${xf(k)}(${poly(f)})')} 곱의 미분으로 g′(${numText(c)}) = ${fyo(numText(v))}');
        default:
          if (truth) return null;
          return (text: '함수 g(x)는 실수 전체에서 미분가능하다.', truth: false, why: '두 홑근 ${numText(p)}, ${numText(q)}에서 동시에 ${xm(k)} = 0일 수 없어요');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 g(x) = ${xf(k)}|${poly(f)}|에 대하여', s, _trig3));
  }
}

ElemAdvancedItem _l3Calc(Random r) {
  final rs = pickDistinct(r, 3, -3, 3);
  final s = rnd(r, -4, -1);
  final ks = [for (var j = 0; j < 6; j++) s + j];
  final tot = ks.fold<int>(0, (t, k) => t + (rs.contains(k) ? 2 : 3));
  final c = fctPoly([(rs[0], 1), (rs[1], 1), (rs[2], 1)]);
  return _item(withTrigger(
      numQ('함수 f(x) = ${poly(c)}에 대하여 함수 (x − k)|f(x)|가 미분가능하지 않은 x의 개수를 h(k)라 할 때, ${ks.map((k) => 'h(${numText(k)})').join(' + ')}의 값은?', tot,
          'f(x) = ${fira(fct([(rs[0], 1), (rs[1], 1), (rs[2], 1)]))} 홑근 세 개에서 꺾일 수 있어요. k가 근이면 h(k) = 2, 아니면 3이라 합은 ${fyo('$tot')}.'),
      _trig3));
}

ElemAdvancedItem _l3Compare(Random r) {
  final (p, q) = twoDistinct(r, -3, 3);
  final c = fctPoly([(p, 2), (q, 1)]);
  final lead = '함수 f(x) = ${poly(c)}에 대하여 함수 (x − k)|f(x)|가 실수 전체에서 미분가능하도록 하는 상수 k의 값을';
  final g1 = '풀이 1: f(x) = ${fct([(p, 2), (q, 1)])}에서 부호가 바뀌는 근은 ${numText(q)}뿐이므로 k = ${numText(q)}이다.';
  final g2 = '풀이 2: f(${numText(p)}) = f′(${numText(p)}) = 0이라 x = ${numText(p)}에서는 꺾이지 않고, f′(${numText(q)}) ≠ 0이므로 k = ${numText(q)}이다.';
  final b1 = '풀이 1: 근 ${numText(p)}, ${numText(q)}에서 모두 x − k = 0이어야 하므로 가능한 근 중 중근인 k = ${numText(p)}이다.';
  final b2 = '풀이 2: f′(x) = 0이 되는 x에서 꺾이므로 그곳에서 x − k = 0이어야 해 k = ${numText(p)}이다.';
  final variant = r.nextInt(4);
  final whys = [
    '두 풀이 모두 옳아요. 중근 ${numText(p)}에서는 부호가 그대로라 상관없고 k = ${fyo(numText(q))}.',
    '풀이 1이 옳아요. 풀이 2는 꺾이는 점을 f′(x) = 0인 곳으로 착각했어요. 꺾이는 곳은 부호가 바뀌는 근이에요.',
    '풀이 2가 옳아요. 풀이 1은 중근에서도 x − k = 0이어야 한다고 착각했어요.',
    '두 풀이 모두 옳지 않아요. 부호가 바뀌는 근은 ${fira(numText(q))} k = ${fyo(numText(q))}.',
  ];
  return _item(cmpProblem(lead, variant, (g1, g2), (b1, b2), whys, '인수분해부터 해서 절댓값 안 다항식의 홑근만 골라요. 그곳이 x − k = 0이 되어야 할 자리예요.'));
}

ElemAdvancedItem h2AbsLv3(Random r, int i) => switch (i % 3) {
      0 => _l3Hap(r),
      1 => _l3Calc(r),
      _ => _l3Compare(r),
    };

// ───────────────────────── Lv 4 심화 Lv2 ─────────────────────────

const String _trig4 = '적분으로 정의된 함수는 「넓이」로 읽어요. g(t) = ∫|x − t|dx는 두 삼각형 넓이의 합이고, 대칭이면 반만 계산해 두 배 해요.';

ElemAdvancedItem _l4Hap(Random r) {
  while (true) {
    final a = 2 * rnd(r, 1, 3);
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final v = Fr(a * a, 2), shown = truth ? v : Fr(a * a, 4);
          return (text: 'g(0) = ${shown.text}이다.', truth: truth, why: 'g(0) = ${defA(0, a, 'x')} = ${fyo(v.text)}');
        case 1:
          final v = a * a ~/ 4, shown = truth ? v : a * a ~/ 2;
          return (text: '함수 g(t)의 최솟값은 $shown이다.', truth: truth, why: 't = ${numText(a ~/ 2)}일 때 두 삼각형이 같아져 최솟값 ${fyo('$v')}');
        case 2:
          return truth
              ? (text: '모든 실수 t에 대하여 g(t) = g($a − t)이다.', truth: true, why: '구간 [0, $a]이 t = ${numText(a ~/ 2)}에 대하여 대칭이라 같아요')
              : (text: '모든 실수 t에 대하여 g(t) = g(−t)이다.', truth: false, why: 'g(t)의 대칭축은 ${fyo('t = ${numText(a ~/ 2)}')}. 예를 들어 g($a) = ${fga(Fr(a * a, 2).text)} g(−$a) = ${fyo(Fr(3 * a * a, 2).text)}');
        default:
          final v = Fr(a * a + 2 * a, 2), shown = truth ? v : v + fi(1);
          return (text: 'g(${a + 1}) = ${shown.text}이다.', truth: truth, why: 't ≥ ${fmyeon('$a')} |x − t| = t − x라 g(t) = ${a}t − ${Fr(a * a, 2).text}, g(${a + 1}) = ${fyo(v.text)}');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 g(t) = ${defA(0, a, '|x − t|')}에 대하여', s, _trig4));
  }
}

ElemAdvancedItem _l4Calc(Random r) {
  if (r.nextBool()) {
    final m = rnd(r, 1, 2), s = rnd(r, -3, 3);
    final c = [1, 0, -3 * m * m, s];
    final a = -m - rnd(r, 0, 1), b = m + rnd(r, 0, 2);
    final v = absMulInt([1], dPoly(c), a, b);
    return _item(withTrigger(
        _frQ(r, '함수 f(x) = ${poly(c)}에 대하여 ${defA(a, b, '|f′(x)|')}의 값은?', v,
            'f′(x) = ${poly(dPoly(c))}의 부호가 바뀌는 x = ±$m에서 나눠 |f(끝) − f(처음)|을 더하면 ${fyo(v.text)}.'),
        _trig4));
  }
  final c = rnd(r, -2, 2), a = c - rnd(r, 1, 3), b = c + rnd(r, 1, 3);
  final v = absMulInt([1, 0], [1, -c], a, b);
  return _item(withTrigger(
      _frQ(r, '${defA(a, b, 'x${absX(c)}')}의 값은?', v, 'x = ${numText(c)}에서 나눠 각각 적분하면 ${fyo(v.text)}.'), _trig4));
}

ElemAdvancedItem _l4Compare(Random r) {
  final a = rnd(r, 1, 3), p = nz(r, 1, 2), q = nz(r, 1, 4);
  final lead = '${defA(-a, a, '|x|${termS(p, 'x³')}${termS(q, 'x')}')}의 값을';
  final v = a * a;
  final g1 = '풀이 1: 구간을 x = 0에서 나누어 ${defA(-a, 0, '−x${termS(p, 'x³')}${termS(q, 'x')}')} + ${defA(0, a, 'x${termS(p, 'x³')}${termS(q, 'x')}')}를 계산하면 값은 $v이다.';
  final g2 = '풀이 2: ${fen('${coefOf(p, 'x³')}${termS(q, 'x')}')} 원점에 대하여 대칭이라 0이고 |x|는 y축에 대하여 대칭이라 2${defA(0, a, 'x')}이므로 값은 $v이다.';
  final b1 = '풀이 1: 세 항이 모두 원점에 대하여 대칭이므로 값은 0이다.';
  final w2 = a * a + q * a * a;
  final b2 = '풀이 2: 구간이 대칭이므로 2${defA(0, a, 'x${termS(q, 'x')}')}를 계산하면 값은 $w2이다.';
  final variant = r.nextInt(4);
  final whys = [
    '두 풀이 모두 옳아요. 값은 ${fyo('$v')}.',
    '풀이 1이 옳아요. 풀이 2는 원점에 대하여 대칭인 ${coefOf(q, 'x')}까지 두 배 했어요. 그 부분은 0이에요.',
    '풀이 2가 옳아요. 풀이 1은 |x|를 원점에 대하여 대칭이라고 착각했어요. |x|는 y축에 대하여 대칭이에요.',
    '두 풀이 모두 옳지 않아요. 원점에 대하여 대칭인 항만 0이고 |x|는 두 배 해서 값은 ${fyo('$v')}.',
  ];
  return _item(cmpProblem(lead, variant, (g1, g2), (b1, b2), whys, '∫_{−a}{a}에서는 「원점에 대하여 대칭 → 0」, 「y축에 대하여 대칭 → 2∫_{0}{a}」로 항마다 갈라요.'));
}

ElemAdvancedItem h2AbsLv4(Random r, int i) => switch (i % 3) {
      0 => _l4Hap(r),
      1 => _l4Calc(r),
      _ => _l4Compare(r),
    };

// ───────────────────────── Lv 5 최상위 ─────────────────────────

const String _trig5 = '삼차함수 f(x) = (x − α)²(x − β)는 중근 α에서 접하고 β에서 부호가 바뀌어요. ∫_{α}{β}|f(x)|dx = {(β − α)⁴/12}은 삼차함수와 접선 공식과 같아요.';

ElemAdvancedItem _l5Hap(Random r) {
  while (true) {
    final (p, q) = twoDistinct(r, -2, 2);
    final c = fctPoly([(p, 2), (q, 1)]);
    final d = (q - p).abs();
    final area = Fr(d * d * d * d, 12);
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? q : p;
          return (text: 'k = ${numText(shown)}이다.', truth: truth, why: '부호가 바뀌는 근은 x = ${numText(q)}뿐이라 k = ${fyo(numText(q))}');
        case 1:
          var t = rnd(r, -3, 3);
          if (t == q) t = q + 1;
          final v = (t - q) * polyAt(c, t).abs(), shown = truth ? v : _off(r, v);
          return (text: 'g(${numText(t)}) = ${numText(shown)}이다.', truth: truth, why: 'g(${numText(t)}) = ${par(t - q)} × |${numText(polyAt(c, t))}| = ${fyo(numText(v))}');
        case 2:
          final shown = truth ? area : (d == 2 ? Fr(d * d * d * d, 4) : Fr(d * d * d, 6));
          return (text: '${defA(min(p, q), max(p, q), '|f(x)|')} = ${shown.text}이다.', truth: truth, why: '중근과 다른 근 사이의 넓이는 {(β − α)⁴/12} = ${fyo(area.text)}');
        default:
          final shown = truth ? 2 : 3;
          return (text: '방정식 g(x) = 0의 서로 다른 실근의 개수는 $shown이다.', truth: truth, why: 'g(x) = 0을 풀면 x = ${numText(p)} 또는 x = ${fira(numText(q))} 2개예요');
      }
    }

    final s = _stmts(r, make, 4);
    if (s == null) continue;
    return _item(hapTrig('함수 f(x) = ${poly(c)}에 대하여 함수 g(x) = (x − k)|f(x)|가 실수 전체에서 미분가능할 때,', s, _trig5));
  }
}

ElemAdvancedItem _l5Calc(Random r) {
  final (p, q) = twoDistinct(r, -2, 2);
  final c = fctPoly([(p, 2), (q, 1)]);
  if (r.nextBool()) {
    final d = (q - p).abs();
    final v = Fr(d * d * d * d, 12);
    return _item(withTrigger(
        _frQ(r, '함수 f(x) = ${poly(c)}에 대하여 ${defA(min(p, q), max(p, q), '|f(x)|')}의 값은?', v,
            'f(x) = ${fira(fct([(p, 2), (q, 1)]))} 두 근 사이에서 부호가 일정해요. 평행이동하면 넓이는 {(β − α)⁴/12} = {${d * d * d * d}/12} = ${fyo(v.text)}.'),
        _trig5));
  }
  final outer = polyMul([1, -q], fctPoly([(p, 2)]));
  final v = absMulInt(outer, [1, -q], q - 1, q + 1);
  return _item(withTrigger(
      _frQ(r, '함수 f(x) = ${poly(c)}에 대하여 함수 g(x) = (x − k)|f(x)|가 실수 전체에서 미분가능할 때, ${defA(q - 1, q + 1, 'g(x)')}의 값은? (단, k는 상수이다.)', v,
          '부호가 바뀌는 근은 x = ${fira(numText(q))} k = ${fyo(numText(q))}. g(x) = ${xf(q)}|${xm(q)}|${xf(p)}²을 x = ${numText(q)}에서 나눠 적분하면 ${fyo(v.text)}.'),
      _trig5));
}

ElemAdvancedItem _l5Compare(Random r) {
  // 중근 p ≠ 0(평행이동이 실제로 일어나게), 근의 차 ≠ 2({d³/6} = {d⁴/12}이 되어 틀린 공식도 값이 맞는 경우를 뺀다).
  var (p, q) = twoDistinct(r, -2, 2);
  while (p == 0 || (q - p).abs() == 2) {
    (p, q) = twoDistinct(r, -2, 2);
  }
  final c = fctPoly([(p, 2), (q, 1)]);
  final d = (q - p).abs();
  final v = Fr(d * d * d * d, 12);
  final lo = min(p, q), hi = max(p, q);
  final lead = '함수 f(x) = ${poly(c)}에 대하여 ${defA(lo, hi, '|f(x)|')}의 값을';
  final g1 = '풀이 1: f(x) = ${fct([(p, 2), (q, 1)])}이고 삼차함수와 접선 사이의 넓이 공식 {(β − α)⁴/12}을 쓰면 값은 ${v.text}이다.';
  final g2 = '풀이 2: ${xm(p)} = u로 평행이동하여 ${defA(0, q - p, 'u²(${xm(q - p, 'u')})', 'u')}의 절댓값을 계산하면 값은 ${v.text}이다.';
  final w1 = Fr(d * d * d, 6);
  final b1 = '풀이 1: 이차함수의 넓이 공식 {(β − α)³/6}을 쓰면 값은 ${w1.text}이다.';
  final w2 = Fr(d * d * d * d, 4);
  final b2 = '풀이 2: 최고차항이 x³이므로 {(β − α)⁴/4}을 쓰면 값은 ${w2.text}이다.';
  final variant = r.nextInt(4);
  final whys = [
    '두 풀이 모두 옳아요. 값은 ${fyo(v.text)}.',
    '풀이 1이 옳아요. 풀이 2의 {(β − α)⁴/4}은 ∫_{0}{d}u³du처럼 한 항만 본 값이라 틀려요.',
    '풀이 2가 옳아요. 풀이 1은 삼차함수에 이차함수 공식을 썼어요.',
    '두 풀이 모두 옳지 않아요. 중근이 있는 삼차함수는 {(β − α)⁴/12}예요. 값은 ${fyo(v.text)}.',
  ];
  return _item(cmpProblem(lead, variant, (g1, g2), (b1, b2), whys, '중근이 보이면 {|a|/12}(β − α)⁴, 서로 다른 두 근의 이차함수면 {|a|/6}(β − α)³. 공식이 헷갈리면 평행이동으로 한쪽 끝을 0으로 옮겨 검산해요.'));
}

ElemAdvancedItem h2AbsLv5(Random r, int i) => switch (i % 3) {
      0 => _l5Hap(r),
      1 => _l5Calc(r),
      _ => _l5Compare(r),
    };

final ElemAdvancedLadder h2AbsFnLadder = ElemAdvancedLadder(
  unitId: 'h2-absfn',
  treeId: '고2-절댓값-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '꺾이는 점 ㄱ·ㄴ·ㄷ · 좌우 미분계수 · 풀이 비교(구간 나누기 vs 절댓값 밖으로)',
      summary: '|x − a|(x − b)의 미분가능성과 미분계수를 판정하고, 꺾이는 점의 좌 · 우미분계수를 계산하고, 절댓값 적분의 흔한 실수를 가려내요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ |x − a|(x − b)', '좌 · 우미분계수 계산', '풀이 1 vs 풀이 2 ∫|f| vs |∫f|'],
      seconds: 90,
      gen: h2AbsLv2,
      guideSource: h2AbsGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '(x − k)|f(x)| ㄱ·ㄴ·ㄷ · 개수 함수 h(k) · 풀이 비교(부호가 바뀌는 근 vs 착각)',
      summary: '(x − k)|f(x)|가 꺾이는 곳을 부호가 바뀌는 근으로 찾고, h(k)의 합을 구하고, 중근 · f′(x) = 0에 관한 착각을 가려내요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ (x − k)|f(x)|', '미분가능하지 않은 점의 개수 함수', '풀이 1 vs 풀이 2 부호가 바뀌는 근'],
      seconds: 110,
      gen: h2AbsLv3,
      guideSource: h2AbsGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '∫|x − t|dx ㄱ·ㄴ·ㄷ · |f′(x)|의 적분 · 풀이 비교(직접 vs 대칭)',
      summary: '적분으로 정의된 함수를 넓이로 읽고, |f′(x)|의 적분을 오르내린 높이로 계산하고, 대칭을 이용한 단축 풀이의 함정을 가려내요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ g(t) = ∫|x − t|dx', '|f′(x)| · x|x − c|의 적분', '풀이 1 vs 풀이 2 직접 계산 vs 대칭'],
      seconds: 120,
      gen: h2AbsLv4,
      guideSource: h2AbsGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '모의고사 21 · 22 · 30번형 ㄱ·ㄴ·ㄷ · 삼차함수의 미분가능 조건과 넓이 · 풀이 비교(공식 vs 평행이동)',
      summary: '(x − k)|f(x)|의 미분가능 조건으로 k를 정하고 함숫값 · 정적분을 구하고, 넓이 공식 {|a|/6}(β − α)³ · {|a|/12}(β − α)⁴의 쓰임을 구별해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 미분가능 조건과 넓이', '삼차함수 |f(x)|의 적분', '풀이 1 vs 풀이 2 공식 vs 평행이동'],
      seconds: 140,
      gen: h2AbsLv5,
      guideSource: h2AbsGuideLv5,
    ),
  ],
);
