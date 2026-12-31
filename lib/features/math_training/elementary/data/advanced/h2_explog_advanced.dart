/// 고2 「지수함수와 로그함수」 심화 사다리 Lv 2~5.
///
/// - Lv 2 응용: 거듭제곱근 · 로그의 성질 ㄱ·ㄴ·ㄷ, 치환한 이차방정식이 서로 다른 두 실근을 가질 조건,
///   「풀이 1 vs 풀이 2」 로그방정식의 진수 조건.
/// - Lv 3 심화 Lv1: 지수함수 그래프의 성질 ㄱ·ㄴ·ㄷ(점근선 · 역함수 · 지나는 사분면), 로그 곱 꼴의 치환 최대 · 최소,
///   「풀이 1 vs 풀이 2」 밑이 1보다 작은 지수부등식의 부등호 방향.
/// - Lv 4 심화 Lv2: 로그함수와 그 역함수 ㄱ·ㄴ·ㄷ, (bˣ − bᵐ)(log_{b} x − n) ≤ 0의 정수해,
///   「풀이 1 vs 풀이 2」 치환한 t의 범위(t > 0).
/// - Lv 5 최상위(모의 21·22·30번): 직선 y = −x + k와 y = 2ˣ · y = log_{2} x ㄱ·ㄴ·ㄷ, 음의 실수인 n제곱근이 있을 조건의 합,
///   곡선 아래 격자점의 개수, 「풀이 1 vs 풀이 2」 격자점을 세로로 세기 vs 가로로 세기.
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
library;

import 'dart:math';

import 'h2_explog_hard_addon.dart';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_explog_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high2_explog_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

/// 목표 참 · 거짓 조합.
List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
];

/// 합답형 문항에 발상 트리거를 붙인다.
ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {String? note}) {
  final p = hapQ(lead, stmts);
  // 단서는 모의고사처럼 〈보기〉 문장 안이 아니라 발문 끝에 둔다(2026-12-03 모의고사형 표기 점검).
  final prompt = note == null ? p.prompt : p.prompt.replaceFirst('고른 것은?\n', '고른 것은? $note\n');
  return _item(ElemProblem(prompt: prompt, answer: p.answer, choices: p.choices, figure: p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));
}

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger'));
}

String _pm(int c) => c == 0 ? '' : (c > 0 ? ' + $c' : ' − ${-c}');

/// 일차식 붙여 쓰기(지수 안): 2x+1, x−3.
String _cl(int a, int b, [String v = 'x']) {
  final head = a == 0 ? '' : (a == 1 ? v : (a == -1 ? '−$v' : '${numText(a)}$v'));
  if (head.isEmpty) return numText(b);
  if (b == 0) return head;
  return '$head${b > 0 ? '+' : '−'}${b.abs()}';
}

/// 정수 목록 글(조사 「로」까지).
String _listRo(List<int> xs) => ero(xs.map(numText).join(', '));

// ───────────────────────── Lv 2 ─────────────────────────

/// 거듭제곱근 · 로그의 성질 ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv2Hap(Random r) {
  while (true) {
    final want = _target(r);
    final kinds = ([0, 1, 2, 3, 4]..shuffle(r)).take(3).toList();
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final n = rnd(r, 2, 6), m = rnd(r, 1, 3);
          final a = pick<int>(r, const [-1, 1]) * powInt(m, n);
          final c = n.isOdd ? 1 : (a > 0 ? 2 : 0);
          final shown = truth ? c : (c == 1 ? pick<int>(r, const [0, 2]) : 1);
          return (text: '${numText(a)}의 ${rootName(n)} 중 실수인 것의 개수는 $shown이다.', truth: truth,
              why: '${ega('$n')} ${n.isOdd ? '홀수라 실수인 것은 늘 1개' : (a > 0 ? '짝수이고 ${numText(a)} > 0이라 2개' : '짝수이고 ${numText(a)} < 0이라 0개')}예요');
        case 1:
          final b = pick<int>(r, const [2, 3]);
          final m = rnd(r, 1, 3), k = rnd(r, 1, 3);
          final c = pick<int>(r, const [5, 7]);
          final v = m * k;
          final shown = truth ? m : m + 1;
          return (text: '${lg(b, '$c')} × ${lg(c, '${powInt(b, v)}')} ÷ ${lg(powInt(b, m), '${powInt(b, v)}')} = $shown이다.', truth: truth,
              why: '${lg(b, '$c')} × ${lg(c, '${powInt(b, v)}')} = ${lg(b, '${powInt(b, v)}')} = ${eyo('$v')}. ${lg(powInt(b, m), '${powInt(b, v)}')} = {$v/$m} = ${eira('$k')} 값은 {$v/$k} = ${eyo('$m')}');
        case 2:
          final a = pick<int>(r, const [2, 3, 5]);
          final (p, q) = twoOf(r, const [2, 3, 4, 6]);
          final e = Fr(1, p) + Fr(1, q);
          final shown = truth ? e : Fr(1, p * q);
          return (text: '${nrt(p, '$a')} × ${nrt(q, '$a')} = ${pw(a, shown)}이다.', truth: truth,
              why: '${pw(a, Fr(1, p))} × ${pw(a, Fr(1, q))} = ${eyo(pw(a, e))}. 곱하면 지수끼리 더해요');
        case 3:
          final a = pick<int>(r, const [2, 3]);
          final n = pick<int>(r, const [5, 6, 7]);
          final c = rnd(r, 2, 3);
          final v = powInt(n, c);
          final shown = truth ? v : n * c;
          return (text: '${pw(a, '${c}log_{$a} $n')} = $shown이다.', truth: truth,
              why: '${pw(a, '${c}log_{$a} $n')} = ${pw(a, 'log_{$a} ${pw(n, c)}')} = ${pw(n, c)} = ${eyo('$v')}. a^{log_{a} N} = N을 썼어요');
        default:
          final b = pick<int>(r, const [2, 3]);
          final k = rnd(r, 2, 4);
          final m = rnd(r, 2, 5);
          if (truth) {
            return (text: '${lg(b, '${m * powInt(b, k)}')} − ${lg(b, '$m')} = $k이다.', truth: true, why: '로그의 차는 진수의 몫이라 ${lg(b, '${powInt(b, k)}')} = ${eyo('$k')}');
          }
          final wrong = m * powInt(b, k) - m;
          return (text: '${lg(b, '${m * powInt(b, k)}')} − ${lg(b, '$m')} = ${lg(b, '$wrong')}이다.', truth: false,
              why: '로그의 차는 진수의 차가 아니라 몫이에요. 값은 ${lg(b, '${powInt(b, k)}')} = ${eyo('$k')}');
      }
    }

    final stmts = <HapStmt>[];
    for (var j = 0; j < 3; j++) {
      final s = make(kinds[j], want[j]);
      if (s != null) stmts.add(s);
    }
    if (stmts.length < 3) continue;
    return _hap('거듭제곱근과 로그에 대하여', stmts,
        '거듭제곱근은 「n의 홀짝 + 부호」, 로그 계산은 「곱 → 합, 몫 → 차, 밑이 다르면 밑의 변환」 세 줄로 정리해요. 근호는 유리수 지수로 바꾸면 지수의 덧셈이 돼요.');
  }
}

/// bˣ = t 치환 이차방정식이 서로 다른 두 실근을 가질 조건.
ElemAdvancedItem _lv2Roots(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final m = rnd(r, 3, 40);
  final s = sqrt(m).floor();
  final k = s * s == m ? s + 1 : s + 1;
  return _item(numQ('x에 대한 방정식 ${pw(b * b, 'x')} − 2k × ${pw(b, 'x')} + $m = 0이 서로 다른 두 실근을 갖도록 하는 자연수 k의 최솟값은?', k,
      '${pw(b, 'x')} = t (t > 0)로 놓으면 t² − 2kt + $m = 0이 서로 다른 두 양의 실근을 가져야 해요. {D/4} = k² − $m > 0, 두 근의 합 2k > 0, 곱 $m > 0이에요. '
      'k² > ${eira('$m')} 자연수 k의 최솟값은 ${eyo('$k')}.\n'
      '발상 트리거: 지수방정식을 치환하면 「t > 0인 근의 개수」 문제가 돼요. 판별식 · 두 근의 합 · 두 근의 곱, 세 조건을 한꺼번에 봐요.'));
}

/// 풀이 비교: log_b(x − p) + log_b(x − q) = k.
ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final b = pick<int>(r, const [2, 3]);
    final k = rnd(r, 1, b == 2 ? 4 : 2);
    final n = powInt(b, k);
    final ds = [for (var d = 1; d <= n; d++) if (n % d == 0 && d != n ~/ d) d];
    if (ds.isEmpty) continue;
    final u = pick(r, ds), v = n ~/ u;
    final p = rnd(r, -3, 3);
    final x0 = p + u, q = x0 - v;
    final x1 = p + q - x0;
    // 잘못된 풀이 2: (x − p) + (x − q) = b^k
    final wrongSum = n + p + q;
    if (wrongSum.isOdd || wrongSum ~/ 2 == x0) continue;
    final w2 = wrongSum ~/ 2;
    final eq = '${lg(b, xArg(p))} + ${lg(b, xArg(q))} = $k';
    final g1 = '풀이 1: 진수 조건에서 x > ${numText(max(p, q))}이다. ${xProd(p, q)} = ${eeul(pw(b, k))} 풀면 x = ${numText(x0)} 또는 x = ${numText(x1)}이고, 진수 조건을 만족시키는 해는 x = ${numText(x0)}이다.';
    final b1 = '풀이 1: ${xProd(p, q)} = ${eeul(pw(b, k))} 풀면 x = ${numText(x0)} 또는 x = ${numText(x1)}이므로 해는 두 개이고 그 합은 ${numText(x0 + x1)}이다.';
    final g2 = '풀이 2: 로그의 합을 진수의 곱으로 합쳐 ${lg(b, xProd(p, q))} = ${ero('$k')} 놓고 풀어, ${xm(max(p, q))} > 0인 x = ${numText(x0)}만 해로 택한다.';
    final b2 = '풀이 2: 로그의 합은 진수의 합이므로 ${xArg(p)} + ${xArg(q)} = ${pw(b, k)}에서 x = ${numText(w2)}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('방정식 $eq의 해를', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 진수의 곱으로 합친 뒤 진수 조건으로 x = ${eeul(numText(x1))} 버렸어요. 해는 x = ${numText(x0)}뿐이에요.',
      '풀이 1은 옳아요. 풀이 2는 로그의 합을 진수의 합으로 잘못 바꿨어요. log_{a} M + log_{a} N = log_{a} MN이에요. 해는 x = ${eyo(numText(x0))}.',
      '풀이 1은 진수 조건을 확인하지 않았어요. x = ${numText(x1)}이면 진수가 음수라 해가 아니에요. 풀이 2가 옳고 해는 x = ${eyo(numText(x0))}.',
      '풀이 1은 진수 조건을 빠뜨렸고, 풀이 2는 로그의 합을 진수의 합으로 바꿨어요. 해는 x = ${numText(x0)}뿐이에요.',
    ].map((s) => s.replaceAll('x − −', 'x + ').replaceAll('x − 0 >', 'x >')).toList(),
        '로그방정식은 「진수 조건 먼저 → 합치기 → 풀기 → 진수 조건으로 거르기」 순서예요. 합친 식에서는 조건이 사라지니 처음 식의 진수 조건으로 확인해요.');
  }
}

ElemAdvancedItem h2ExpLogLv2(Random r, int i) => switch (i % 6) {
      0 => _lv2Hap(r),
      1 => _lv2Roots(r),
      2 => _lv2Compare(r),
      3 => h2ExpLogHardGenLv2(r, 0),
      4 => h2ExpLogHardGenLv2(r, 1),
      _ => h2ExpLogHardGenLv2(r, 2),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// f(x) = a^{x−p} + q ㄱ·ㄴ·ㄷ(점근선 · 역함수 · 지나는 사분면).
ElemAdvancedItem _lv3Hap(Random r) {
  while (true) {
    final want = _target(r);
    final a = pick(r, [fi(2), fi(3), Fr(1, 2)]);
    final ai = a.isInt ? a.n : a.d;
    final p = rnd(r, -2, 2), q = nz(r, -4, 3);
    final inc = a > fi(1);
    final f0 = frPow(a, -p) + fi(q);
    final f = 'f(x) = ${pw(a, p == 0 ? 'x' : _cl(1, -p))}${_pm(q)}';
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? q : q + pick<int>(r, const [1, -1]);
          return (text: '함수 y = f(x)의 그래프의 점근선은 직선 y = ${numText(shown)}이다.', truth: truth,
              why: 'y = ${pw(a, 'x')}의 점근선 y = 0을 y축 방향으로 ${numText(q)}만큼 옮겨 y = ${eyo(numText(q))}');
        case 1:
          final m = rnd(r, 0, 2);
          final gx = frPow(a, m) + fi(q);
          final gy = m + p;
          final shown = truth ? '(${gx.text}, ${numText(gy)})' : '(${numText(gy)}, ${gx.text})';
          if (!truth && gx == fi(gy)) return null;
          // 바꾼 점이 우연히 역함수 위에 있으면(f(gx) = gy) 거짓 문장이 되지 않아요.
          if (!truth && gx.isInt && frPow(a, gx.n - p) + fi(q) == fi(gy)) return null;
          return (text: '함수 f(x)의 역함수의 그래프는 점 $shown${elBatchim(shown) ? '을' : '를'} 지난다.', truth: truth,
              why: 'f(${numText(gy)}) = ${eira(gx.text)} y = f(x)는 점 ${eeul('(${numText(gy)}, ${gx.text})')} 지나요. 역함수는 x, y를 바꾼 점 ${eeul('(${gx.text}, ${numText(gy)})')} 지나요');
        case 2:
          final quad = rnd(r, 1, 4);
          // 사분면 통과 여부.
          final passes = switch (quad) {
            1 => inc || f0 > fi(0),
            2 => !inc || f0 > fi(0),
            3 => inc ? q < 0 : f0 < fi(0),
            _ => inc ? f0 < fi(0) : q < 0,
          };
          final text = truth == passes ? '함수 y = f(x)의 그래프는 제$quad사분면을 지난다.' : '함수 y = f(x)의 그래프는 제$quad사분면을 지나지 않는다.';
          return (text: text, truth: truth,
              why: '${inc ? '증가' : '감소'}하는 함수이고 f(0) = ${f0.text}, 점근선은 y = ${eyo(numText(q))}. 그래서 제$quad사분면을 ${passes ? '지나요' : '지나지 않아요'}');
        default:
          final s = p + rnd(r, -1, 0), t = s + rnd(r, 1, 2);
          final ys = frPow(a, s - p) + fi(q), yt = frPow(a, t - p) + fi(q);
          final mx = inc ? yt : ys;
          final shown = truth ? mx : (inc ? ys : yt);
          return (text: '${numText(s)} ≤ x ≤ ${numText(t)}에서 함수 f(x)의 최댓값은 ${shown.text}이다.', truth: truth,
              why: '${inc ? '증가' : '감소'}하는 함수라 최댓값은 x = ${numText(inc ? t : s)}에서 ${eyo(mx.text)}');
      }
    }

    final stmts = <HapStmt>[];
    for (var j = 0; j < 3; j++) {
      final s = make(kinds[j], want[j]);
      if (s != null) stmts.add(s);
    }
    if (stmts.length < 3 || ai < 2) continue;
    return _hap('함수 $f에 대하여', stmts,
        '지수함수 그래프는 「밑(증가 · 감소) → 점근선 y = q → y절편 f(0)」 세 가지로 그려요. 지나는 사분면은 점근선의 부호와 f(0)의 부호로 바로 정해져요.');
  }
}

/// y = log_b(bᵃx) × log_b(x / bᶜ) 꼴 최대 · 최소.
ElemAdvancedItem _lv3LogProd(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final a = rnd(r, 1, 3), c = rnd(r, 1, 3);
  final u = rnd(r, -2, 0), v = rnd(r, 1, 3);
  // y = (t + a)(t − c), t ∈ [u, v]
  Fr f(Fr t) => (t + fi(a)) * (t - fi(c));
  final vt = Fr(c - a, 2);
  final cands = [fi(u), fi(v), if (vt >= fi(u) && vt <= fi(v)) vt];
  final vals = cands.map(f).toList()..sort((x, y) => x.compareTo(y));
  final mx = vals.last, mn = vals.first;
  final sum = mx + mn;
  final lo = frPow(fi(b), u), hi = frPow(fi(b), v);
  return _item(frOrSigned(r, '${lo.text} ≤ x ≤ ${hi.text}에서 함수 y = ${lg(b, '${powInt(b, a)}x')} × ${lg(b, '{x/${powInt(b, c)}}')}의 최댓값을 M, 최솟값을 m이라 할 때, M + m의 값은?', sum,
      [sum + fi(1), mx, mn, sum * fi(2)],
      '${lg(b, 'x')} = t로 놓으면 ${numText(u)} ≤ t ≤ ${eyo(numText(v))}. ${lg(b, '${powInt(b, a)}x')} = t + $a, ${lg(b, '{x/${powInt(b, c)}}')} = t − ${eira('$c')} ${eyo('y = (t + $a)(t − $c)')}. '
      '꼭짓점 t = ${vt.text}${vt >= fi(u) && vt <= fi(v) ? '이 범위 안이라 최솟값은 꼭짓점에서' : '이 범위 밖이라 끝점에서'} 정해져요. M = ${mx.text}, m = ${eira(mn.text)} M + m = ${eyo(sum.text)}.\n'
      '발상 트리거: 로그의 곱은 log_{b}(bᵃx) = a + log_{b} x처럼 쪼개 「t의 이차함수」로 바꿔요. 이때 t의 범위는 x의 범위에서 다시 구해요.'));
}

/// 풀이 비교: ({1/b})^{x² + c₁} ≥ ({1/b})^{sx + c₂}.
ElemAdvancedItem _lv3Compare(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final (m0, n0) = twoDistinct(r, -3, 4);
  final m = min(m0, n0), n = max(m0, n0);
  final s = m + n, pr = m * n;
  // 오른쪽 지수가 상수만 남지 않도록(s ≠ 0).
  if (s == 0) return _lv3Compare(r);
  final c2 = rnd(r, -3, 3);
  final c1 = pr + c2;
  final cnt = n - m + 1;
  final half = Fr(1, b);
  final lhs = pw(half, c1 == 0 ? 'x²' : 'x²${c1 > 0 ? '+' : '−'}${c1.abs()}');
  final rhs = pw(half, _cl(s, c2));
  final quad = 'x²${s == 0 ? '' : (s > 0 ? ' − ${s == 1 ? '' : s}x' : ' + ${-s == 1 ? '' : -s}x')}${_pm(pr)}';
  final g1 = '풀이 1: 밑 ${half.text}이 1보다 작으므로 지수의 부등호 방향을 바꾸어 $quad ≤ 0, ${numText(m)} ≤ x ≤ ${ego(numText(n))} 정수 x는 $cnt개이다.';
  final b1 = '풀이 1: 밑이 같으므로 지수끼리 같은 방향으로 비교하여 $quad ≥ 0이고, 이를 만족시키는 정수 x는 무수히 많다.';
  final g2 = '풀이 2: 양변을 밑이 $b인 거듭제곱으로 바꾸면 ${pw(b, c1 == 0 ? '−x²' : '−x²${c1 > 0 ? '−' : '+'}${c1.abs()}')} ≥ ${pw(b, _cl(-s, -c2))}이고, 밑 ${ega('$b')} 1보다 크므로 $quad ≤ 0이다. 정수 x는 $cnt개이다.';
  final b2 = '풀이 2: 양변을 밑이 $b인 거듭제곱으로 바꾼 뒤 지수에 −1을 곱하면서 부등호 방향을 그대로 두어 $quad ≥ 0이다. 정수 x는 무수히 많다.';
  final variant = rnd(r, 0, 3);
  return _compare('부등식 $lhs ≥ $rhs을 만족시키는 정수 x의 개수를'.replaceFirst('$rhs을', eeul(rhs)), variant, (g1, g2), (b1, b2), [
    '풀이 1은 밑이 1보다 작아 방향을 바꿨고, 풀이 2는 밑을 ${ero('$b')} 바꿔 방향을 그대로 썼어요. 둘 다 $cnt개예요.',
    '풀이 1은 옳아요. 풀이 2는 −1을 곱하면서 부등호 방향을 바꾸지 않았어요. 정수 x는 $cnt개예요.',
    '풀이 1은 밑이 1보다 작은데 부등호 방향을 그대로 두었어요. 풀이 2가 옳고 정수 x는 $cnt개예요.',
    '풀이 1은 밑이 1보다 작은 것을, 풀이 2는 −1을 곱한 것을 놓쳐 둘 다 방향을 바꾸지 않았어요. 정수 x는 $cnt개예요.',
  ].map((t) => t.replaceAll('$b가', ega('$b'))).toList(), '밑이 0과 1 사이이면 「지수의 부등호 방향이 바뀐다」. 헷갈리면 밑을 1보다 큰 수로 바꿔 쓰고, 음수를 곱할 때 방향을 바꿔요.');
}

ElemAdvancedItem h2ExpLogLv3(Random r, int i) => switch (i % 6) {
      0 => _lv3Hap(r),
      1 => _lv3LogProd(r),
      2 => _lv3Compare(r),
      3 => h2ExpLogHardGenLv3(r, 0),
      4 => h2ExpLogHardGenLv3(r, 1),
      _ => h2ExpLogHardGenLv3(r, 2),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// f(x) = log_{2}(x + p) + q와 역함수 g(x) ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv4Hap(Random r) {
  while (true) {
    final want = _target(r);
    final p = pick<int>(r, const [-2, -1, 0, 1, 2, 4]);
    final q = nz(r, -3, 3);
    final f0 = p > 0 ? (logInt(2, p) ?? 0) + q : null;
    final f = 'f(x) = ${lg(2, p == 0 ? 'x' : '(x${_pm(p)})')}${_pm(q)}';
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          return truth
              ? (text: '두 곡선 y = f(x), y = g(x)는 직선 y = x에 대하여 대칭이다.', truth: true, why: '서로 역함수라 직선 y = x에 대하여 대칭이에요')
              : (text: '두 곡선 y = f(x), y = g(x)는 y축에 대하여 대칭이다.', truth: false, why: '역함수의 그래프는 직선 y = x에 대하여 대칭이에요. y축에 대하여 대칭인 것은 f(−x)예요');
        case 1:
          final m = rnd(r, -1, 3);
          final v = frPow(fi(2), m - q) - fi(p);
          final shown = truth ? v : v + fi(1);
          return (text: 'g(${numText(m)}) = ${shown.text}이다.', truth: truth,
              why: 'g(${numText(m)}) = t이면 f(t) = ${numText(m)}, 곧 ${lg(2, '(t${_pm(p)})')} = ${eira(numText(m - q))} t = ${pw(2, m - q)}${_pm(-p)} = ${eyo(v.text)}'.replaceAll('(t)', 't'));
        case 2:
          final shown = truth ? -p : p == 0 ? 1 : p;
          if (!truth && shown == -p) return null;
          return (text: '곡선 y = g(x)의 점근선은 직선 y = ${numText(shown)}이다.', truth: truth,
              why: 'f(x)의 점근선 x = ${eira(numText(-p))} 역함수 g(x)의 점근선은 x, y를 바꾼 y = ${eyo(numText(-p))}');
        default:
          final quad = rnd(r, 1, 4);
          final passes = switch (quad) {
            1 => true,
            2 => p > 0 && f0! > 0,
            3 => p > 0,
            _ => p <= 0 || f0! < 0,
          };
          final text = truth == passes ? '곡선 y = f(x)는 제$quad사분면을 지난다.' : '곡선 y = f(x)는 제$quad사분면을 지나지 않는다.';
          return (text: text, truth: truth,
              why: '정의역은 x > ${ego(numText(-p))} 증가하며 치역은 실수 전체예요.${p > 0 ? ' f(0) = ${eira(numText(f0!))}' : ' 정의역에 음수가 없어서'} 제$quad사분면을 ${passes ? '지나요' : '지나지 않아요'}');
      }
    }

    final stmts = <HapStmt>[];
    for (var j = 0; j < 3; j++) {
      final s = make(kinds[j], want[j]);
      if (s != null) stmts.add(s);
    }
    if (stmts.length < 3) continue;
    return _hap('함수 $f의 역함수를 g(x)라 할 때,', stmts,
        '역함수 문제는 g(m) = t를 f(t) = m으로 바꿔 g의 식을 구하지 않고 풀어요. 점근선 · 지나는 점도 x, y를 바꾸면 그대로 옮겨져요.');
  }
}

/// (bˣ − bᵐ)(log_{b} x − n) ≤ 0의 자연수 해 개수.
ElemAdvancedItem _lv4Count(Random r) {
  while (true) {
    final b = pick<int>(r, const [2, 3]);
    final m = rnd(r, 1, 7), n = rnd(r, 0, b == 2 ? 4 : 2);
    final bn = powInt(b, n);
    if (bn == m) continue;
    final strict = r.nextBool();
    final lo = min(m, bn), hi = max(m, bn);
    final xs = [for (var x = 1; x <= hi + 2; x++) if (strict ? (x > lo && x < hi) : (x >= lo && x <= hi)) x];
    if (xs.isEmpty) continue;
    return _item(numQ('부등식 (${pw(b, 'x')} − ${pw(b, m)})${n == 0 ? lg(b, 'x') : '(${lg(b, 'x')}${_pm(-n)})'} ${strict ? '<' : '≤'} 0을 만족시키는 자연수 x의 개수는?', xs.length,
        '${'${pw(b, 'x')} − ${pw(b, m)}의 부호는 x − $m의 부호와 같고(밑 $b > 1), ${lg(b, 'x')}${_pm(-n)}의 부호는 x − $bn의 부호와 같아요. '
        '두 인수의 부호가 다르${strict ? '' : '거나 0이'}려면 x가 $lo과 $hi 사이${strict ? '(양 끝 제외)' : '(양 끝 포함)'}에 있어야 해요. 자연수 x는 ${_listRo(xs)} ${xs.length}개예요.\n'
                .replaceFirst('$lo과', ewa('$lo'))}발상 트리거: 곱이 0 이하인 부등식은 인수마다 「부호가 바뀌는 점」만 찾으면 끝나요. 지수 · 로그 인수도 밑이 1보다 크면 x − (경계)와 부호가 같아요.'));
  }
}

/// 풀이 비교: bˣ 치환 방정식 (t − bᵏ)(t + n) = 0의 실근.
ElemAdvancedItem _lv4Compare(Random r) {
  while (true) {
    final b = pick<int>(r, const [2, 3]);
    final k = rnd(r, 1, b == 2 ? 4 : 2);
    final bk = powInt(b, k);
    final n = rnd(r, 1, 6);
    if (n == bk) continue;
    final c = n - bk, d = -n * bk;
    final eq = '${pw(b * b, 'x')}${c == 0 ? '' : (c > 0 ? ' + ${c == 1 ? '' : '$c × '}${pw(b, 'x')}' : ' − ${-c == 1 ? '' : '${-c} × '}${pw(b, 'x')}')} − ${-d} = 0';
    final g1 = '풀이 1: ${pw(b, 'x')} = t로 놓으면 t > 0이고 (t − $bk)(t + $n) = 0이므로 t = $bk, 실근은 x = $k 하나이다.';
    final b1 = '풀이 1: ${pw(b, 'x')} = t로 놓으면 (t − $bk)(t + $n) = 0이므로 t = $bk 또는 t = −$n이고, 실근은 x = $k, x = ${lg(b, '(−$n)')} 두 개이다.';
    final g2 = '풀이 2: 근과 계수의 관계를 쓰기 전에 t의 두 근의 부호부터 보면 두 근의 곱이 −${-d} < 0이라 양수인 근은 하나뿐이고, 그 근 t = $bk에서 x = $k이다.';
    final b2 = '풀이 2: 근과 계수의 관계에서 t의 두 근의 곱이 −${-d}이므로, ${pw(b, 'x')}끼리의 곱은 지수의 합이라 두 실근의 합은 ${lg(b, '${-d}')}이다.';
    final variant = rnd(r, 0, 3);
    return _compare('방정식 $eq의 실근을', variant, (g1, g2), (b1, b2), [
      '두 풀이 모두 t > 0을 지켜 음수인 근을 버렸어요. 실근은 x = $k 하나예요.',
      '풀이 1은 옳아요. 풀이 2는 음수인 근까지 ${pw(b, 'x')}의 값으로 보았어요. ${pw(b, 'x')} > 0이라 두 값의 곱이 음수가 될 수 없어요. 실근은 x = $k 하나예요.',
      '풀이 1은 t = ${eeul('−$n')} 버리지 않았어요. ${pw(b, 'x')} = −$n인 실수 x는 없어요. 풀이 2가 옳고 실근은 x = $k 하나예요.',
      '풀이 1은 t > 0을 빠뜨렸고, 풀이 2는 음수인 근을 ${pw(b, 'x')}로 놓았어요. 실근은 x = $k 하나예요.',
    ], '지수를 t로 치환하면 맨 먼저 「t > 0」을 적어요. 근과 계수의 관계는 두 근이 모두 양수인지 확인한 뒤에만 써요.');
  }
}

ElemAdvancedItem h2ExpLogLv4(Random r, int i) => switch (i % 6) {
      0 => _lv4Hap(r),
      1 => _lv4Count(r),
      2 => _lv4Compare(r),
      3 => h2ExpLogHardGenLv4(r, 0),
      4 => h2ExpLogHardGenLv4(r, 1),
      _ => h2ExpLogHardGenLv4(r, 2),
    };

// ───────────────────────── Lv 5 ─────────────────────────

/// 직선 y = −x + k와 y = 2ˣ, y = log_{2} x의 교점 A, B ㄱ·ㄴ·ㄷ.
ElemAdvancedItem _lv5Hap(Random r) {
  while (true) {
    final want = _target(r);
    final a = rnd(r, 1, 3);
    final ta = powInt(2, a);
    final k = a + ta;
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt? make(int kind, bool truth) {
      switch (kind) {
        case 0:
          final shown = truth ? '($ta, $a)' : '($a, ${ta + 1})';
          return (text: '점 B의 좌표는 $shown이다.', truth: truth,
              why: '두 곡선은 직선 y = x에 대하여 대칭이고 직선 y = −x + $k도 y = x에 수직이라, B는 ${eeul('A($a, $ta)')} y = x에 대하여 대칭이동한 점 ${eyo('($ta, $a)')}');
        case 1:
          final d = (ta - a).abs();
          final shown = truth ? d : ta + a;
          return (text: '선분 AB의 길이는 ${shown == 1 ? '' : shown}√{2}이다.', truth: truth,
              why: 'A($a, $ta), ${eira('B($ta, $a)')} AB = √{2} × |$ta − $a| = ${d == 1 ? '' : d}√{2}예요');
        case 2:
          final area = Fr(ta * ta - a * a, 2);
          final shown = truth ? area : Fr(ta * ta + a * a, 2);
          if (!truth && shown == area) return null;
          return (text: '삼각형 OAB의 넓이는 ${shown.text}이다.', truth: truth,
              why: '두 점 A($a, $ta), ${ewa('B($ta, $a)')} 원점으로 만든 삼각형의 넓이는 {1/2} × |$a × $a − $ta × $ta| = ${eyo(area.text)}');
        default:
          final shown = truth ? k : k + 1;
          return (text: '두 점 A, B의 x좌표의 합은 $shown이다.', truth: truth, why: 'A, B는 y = x에 대하여 대칭이라 x좌표의 합은 $a + $ta = ${eyo('$k')}');
      }
    }

    final stmts = <HapStmt>[];
    for (var j = 0; j < 3; j++) {
      final s = make(kinds[j], want[j]);
      if (s != null) stmts.add(s);
    }
    if (stmts.length < 3) continue;
    return _hap('직선 y = −x + ${ega('$k')} 두 곡선 y = 2ˣ, y = log_{2} x와 만나는 점을 각각 A, B라 하자. 점 A의 x좌표가 $a일 때,', stmts,
        'y = aˣ와 y = log_{a} x가 함께 나오고 기울기가 −1인 직선이 보이면 「직선 y = x에 대하여 대칭」부터 떠올려요. 한 교점을 알면 다른 교점은 좌표만 바꾸면 돼요.',
        note: stmts.any((s) => s.text.contains('OAB')) ? '(단, O는 원점이다.)' : null);
  }
}

/// 2 ≤ n ≤ N에서 (n − p)(n − q)의 n제곱근 중 음의 실수가 있는 n의 합.
ElemAdvancedItem _lv5Sum(Random r) {
  final (p0, q0) = twoDistinct(r, 3, 12);
  final p = min(p0, q0), q = max(p0, q0);
  final big = rnd(r, max(q + 1, 8), 15);
  final ns = <int>[];
  for (var n = 2; n <= big; n++) {
    final v = (n - p) * (n - q);
    if ((n.isOdd && v < 0) || (n.isEven && v > 0)) ns.add(n);
  }
  final s = ns.fold<int>(0, (a, b) => a + b);
  return _item(numQ('2 ≤ n ≤ $big인 자연수 n에 대하여 ${poly([1, -(p + q), p * q], 'n')}의 n제곱근 중 음의 실수가 존재하도록 하는 모든 n의 값의 합은?', s,
      '${poly([1, -(p + q), p * q], 'n')} = ${eyo('(n − $p)(n − $q)')}. n이 홀수이면 값이 음수일 때만 음의 실수인 n제곱근이 하나 있고, n이 짝수이면 값이 양수일 때 ± 두 실근 중 음수가 있어요. '
      '홀수 n은 $p < n < $q에서, 짝수 n은 n < $p 또는 n > $q에서 골라요. 조건을 만족시키는 n은 ${_listRo(ns)} 합은 ${eyo('$s')}.\n'
      '발상 트리거: 「n제곱근 중 실수」 문제는 n의 홀짝으로 먼저 나누고, 그다음 값의 부호를 봐요. 표로 n을 하나씩 적으면 실수가 없어요.'));
}

/// log_{b} x 아래 격자점 개수: Σ ⌊log_{b} x⌋ (1 ≤ x ≤ N, y ≥ 1).
int _latticeCount(int b, int big) {
  var c = 0;
  for (var x = 1; x <= big; x++) {
    var y = 0, v = 1;
    while (v * b <= x) {
      v *= b;
      y++;
    }
    c += y;
  }
  return c;
}

ElemAdvancedItem _lv5Lattice(Random r) {
  final b = pick<int>(r, const [2, 3]);
  final big = b == 2 ? rnd(r, 9, 40) : rnd(r, 10, 60);
  final c = _latticeCount(b, big);
  final rows = <String>[];
  for (var y = 1, v = b; v <= big; y++, v *= b) {
    rows.add('y = ${eyo('$y')}. x는 $v ~ $big로 ${big - v + 1}개');
  }
  return _item(numQ('곡선 y = ${lg(b, 'x')}와 직선 x = $big 및 x축으로 둘러싸인 부분(경계 포함)에 있는 점 중 x좌표와 y좌표가 모두 자연수인 점의 개수는?', c,
      '${'가로줄(같은 y)로 세요. 자연수 y에 대하여 y ≤ ${lg(b, 'x')}, 곧 x ≥ ${pw(b, 'y')}이에요. ${rows.join(', ')}. 모두 더하면 ${eyo('$c')}\n'
              .replaceAll('$big로', ero('$big'))}발상 트리거: 격자점은 「세로로(x마다 ⌊${lg(b, 'x')}⌋개)」 셀 수도, 「가로로(y마다 x ≥ ${pw(b, 'y')})」 셀 수도 있어요. 로그 곡선은 가로로 세면 덧셈 몇 번으로 끝나요.'));
}

/// 풀이 비교: 격자점 세로 세기 vs 가로 세기.
ElemAdvancedItem _lv5Compare(Random r) {
  while (true) {
    final b = 2;
    final big = rnd(r, 9, 31);
    final c = _latticeCount(b, big);
    var top = 0;
    while (powInt(2, top + 1) <= big) {
      top++;
    }
    // 잘못된 풀이 1: x마다 ⌈log₂ x⌉개로 셈. 잘못된 풀이 2: y마다 N − 2ʸ개(+1 빠뜨림).
    var w1 = 0;
    for (var x = 1; x <= big; x++) {
      var y = 0, v = 1;
      while (v < x) {
        v *= 2;
        y++;
      }
      w1 += y;
    }
    final w2 = c - top;
    if (w1 == c || w2 == c) continue;
    final g1 = '풀이 1: x = 1, 2, …, $big마다 0 < y ≤ ${lg(2, 'x')}인 자연수 y의 개수 ⌊${lg(2, 'x')}⌋를 더하여 $c개이다.'.replaceFirst('$big마다', '$big마다');
    final b1 = '풀이 1: x = 1, 2, …, $big마다 ${lg(2, 'x')} 이상인 가장 작은 정수를 y의 개수로 보고 더하여 $w1개이다.';
    final g2 = '풀이 2: y = 1, 2, …, $top마다 ${pw(2, 'y')} ≤ x ≤ $big인 자연수 x의 개수 $big − ${pw(2, 'y')} + 1을 더하여 $c개이다.';
    final b2 = '풀이 2: y = 1, 2, …, $top마다 ${pw(2, 'y')} ≤ x ≤ $big인 자연수 x의 개수를 $big − ${pw(2, 'y')}로 보고 더하여 $w2개이다.';
    final variant = rnd(r, 0, 3);
    return _compare('곡선 y = ${lg(2, 'x')}와 직선 x = $big 및 x축으로 둘러싸인 부분(경계 포함)에 있는 점 중 x좌표와 y좌표가 모두 자연수인 점의 개수를', variant, (g1, g2), (b1, b2), [
      '풀이 1은 세로로, 풀이 2는 가로로 바르게 셌어요. 둘 다 $c개예요.',
      '풀이 1은 옳아요. 풀이 2는 양 끝을 모두 세는 개수 (끝 − 시작 + 1)에서 1을 빠뜨렸어요. 답은 $c개예요.',
      '풀이 1은 ⌊${lg(2, 'x')}⌋ 대신 올림을 써서 x가 2의 거듭제곱이 아닐 때 하나씩 더 셌어요. 풀이 2가 옳고 답은 $c개예요.',
      '풀이 1은 올림을 썼고 풀이 2는 +1을 빠뜨렸어요. 답은 $c개예요.',
    ], '격자점은 「세로로 세기」와 「가로로 세기」 중 계산이 짧은 쪽을 골라요. 로그 곡선 아래는 가로(y마다)로 세면 경계가 2의 거듭제곱이라 깔끔해요. 개수는 늘 (끝 − 시작 + 1)이에요.');
  }
}

ElemAdvancedItem h2ExpLogLv5(Random r, int i) => switch (i % 6) {
      0 => _lv5Hap(r),
      1 => _lv5Sum(r),
      2 => _lv5Lattice(r),
      3 => _lv5Compare(r),
      4 => h2ExpLogHardGenLv5(r, 0),
      _ => h2ExpLogHardGenLv5(r, 1),
    };

final ElemAdvancedLadder h2ExpLogLadder = ElemAdvancedLadder(
  unitId: 'h2-explog',
  treeId: '고2-지수로-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '거듭제곱근 · 로그의 성질 ㄱ·ㄴ·ㄷ · 치환과 실근 조건 · 풀이 비교(진수 조건)',
      summary: '거듭제곱근과 로그의 성질을 ㄱ·ㄴ·ㄷ으로 판단하고, 치환한 이차방정식의 양의 실근 조건을 따지고, 진수 조건을 확인한 풀이와 빠뜨린 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 거듭제곱근과 로그의 성질', '치환한 방정식이 두 실근을 가질 조건', '풀이 1 vs 풀이 2 진수 조건', '거듭제곱근 두 실근과 곱의 정수 조건', '증가하는 역함수 쌍이 두 점에서 만날 조건', '지수와 일차식의 합이 만드는 정수해'],
      seconds: 80,
      gen: h2ExpLogLv2,
      guideSource: h2ExpLogGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '지수함수 그래프 ㄱ·ㄴ·ㄷ · 로그의 곱 최대 · 최소 · 풀이 비교(부등호 방향)',
      summary: '지수함수 그래프의 점근선 · 역함수 · 지나는 사분면을 ㄱ·ㄴ·ㄷ으로 가리고, 로그의 곱을 이차함수로 바꿔 최대 · 최소를 구하고, 밑이 1보다 작은 지수부등식의 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 지수함수의 그래프', '로그의 곱 꼴 최대 · 최소', '풀이 1 vs 풀이 2 부등호 방향', '로그 정의역의 길이와 최댓값', '치환한 지수방정식과 근과 계수의 관계', '치환한 근의 위치 조건'],
      seconds: 100,
      gen: h2ExpLogLv3,
      guideSource: h2ExpLogGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '로그함수와 역함수 ㄱ·ㄴ·ㄷ · 지수와 로그가 섞인 부등식 · 풀이 비교(t > 0)',
      summary: '로그함수와 그 역함수의 그래프를 ㄱ·ㄴ·ㄷ으로 판단하고, 지수 인수와 로그 인수의 곱으로 된 부등식의 정수해를 세고, 치환한 t의 범위를 지킨 풀이와 놓친 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 로그함수와 역함수', '(bˣ − bᵐ)(log_{b} x − n) ≤ 0의 정수해', '풀이 1 vs 풀이 2 치환한 t의 범위', '지수곡선과 직선 사이의 격자점', '밑의 분류와 유한한 해집합', '로그부등식의 정수해 끼워 넣기'],
      seconds: 120,
      gen: h2ExpLogLv4,
      guideSource: h2ExpLogGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '대칭인 두 곡선과 직선 ㄱ·ㄴ·ㄷ · n제곱근의 조건 · 격자점 · 풀이 비교(세로 vs 가로 세기)',
      summary: '모의고사 21 · 22 · 30번 수준이에요. y = 2ˣ와 y = log_{2} x의 대칭을 직선과 함께 ㄱ·ㄴ·ㄷ으로 판단하고, n제곱근 중 음의 실수가 있을 조건으로 n을 고르고, 로그 곡선 아래 격자점을 세는 두 방법을 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 직선 y = −x + k와 대칭인 두 곡선', 'n제곱근 중 음의 실수가 있을 조건', '곡선 아래 격자점의 개수', '풀이 1 vs 풀이 2 세로로 세기 vs 가로로 세기', '절댓값 지수함수의 평평한 구간', '역함수 대칭인 네 점과 사각형의 넓이'],
      seconds: 150,
      gen: h2ExpLogLv5,
      guideSource: h2ExpLogGuideLv5,
    ),
  ],
);
