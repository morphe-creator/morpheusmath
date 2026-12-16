/// 중3 다항식의 곱셈 · 인수분해 · 이차방정식 단원이 함께 쓰는 도구: 다항식 표기, 계수 계산, 근 표기.
///
/// 화면 표기는 `x^{2} + 5x + 6` · `(x + 2)(x + 3)` · `(2x − 1)^{2}` 꼴이다(빼기는 −, 계수 1은 쓰지 않는다).
/// 숫자판으로 치는 답은 정수 · 분수 · `a√{b}` 꼴만, 식이나 두 근을 함께 쓰는 답은 고르기로 낸다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

/// 항들을 이어 쓴다: (계수, 문자 부분). 계수 0인 항은 빼고, 계수 ±1은 문자 앞에 쓰지 않는다.
String terms(List<(int, String)> ts) {
  final b = StringBuffer();
  for (final (c, m) in ts) {
    if (c == 0) continue;
    final a = c.abs();
    final body = m.isEmpty ? '$a' : (a == 1 ? m : '$a$m');
    if (b.isEmpty) {
      b.write(c < 0 ? '−$body' : body);
    } else {
      b.write(c < 0 ? ' − $body' : ' + $body');
    }
  }
  return b.isEmpty ? '0' : b.toString();
}

/// ax^{2} + bx + c.
String quad(int a, int b, int c, [String v = 'x']) => terms([(a, '$v^{2}'), (b, v), (c, '')]);

/// ax + b.
String lin(int a, int b, [String v = 'x']) => terms([(a, v), (b, '')]);

/// (ax + b).
String pl(int a, int b, [String v = 'x']) => '(${lin(a, b, v)})';

/// (ax + b)^{2}.
String sqL(int a, int b, [String v = 'x']) => '${pl(a, b, v)}^{2}';

/// k(a x + b)(c x + d) 꼴. 두 일차식이 같으면 제곱으로 쓴다. 앞의 일차식부터(x의 계수가 큰 쪽, 같으면 상수항이 큰 쪽).
String fac(int k, (int, int) p, (int, int) q, [String v = 'x']) {
  var (u, w) = (p, q);
  if (u.$1 < w.$1 || (u.$1 == w.$1 && u.$2 < w.$2)) (u, w) = (w, u);
  final lead = k == 1 ? '' : (k == -1 ? '−' : sgn(k));
  if (u == w) return '$lead${sqL(u.$1, u.$2, v)}';
  return '$lead${pl(u.$1, u.$2, v)}${pl(w.$1, w.$2, v)}';
}

/// k(ax + b)(cx + d) 를 펼친 계수 [x^{2}, x, 1].
List<int> facCoef(int k, (int, int) p, (int, int) q) => [k * p.$1 * q.$1, k * (p.$1 * q.$2 + p.$2 * q.$1), k * p.$2 * q.$2];

/// 계수 [a, b, c] 의 이차식 표기.
String quadOf(List<int> c, [String v = 'x']) => quad(c[0], c[1], c[2], v);

/// 유리수 n/d 의 화면 표기(기약, 분모 양수): 3 · −2 · {3/2} · −{1/2}.
String ratS(int n, int d) {
  if (d < 0) {
    n = -n;
    d = -d;
  }
  final g = gcdInt(n.abs(), d);
  n ~/= g;
  d ~/= g;
  if (d == 1) return sgn(n);
  return '${n < 0 ? '−' : ''}{${n.abs()}/$d}';
}

/// 숫자판으로 치는 유리수 답: 3 · -2 · 3/2 · -1/2.
String ratTyped(int n, int d) {
  if (d < 0) {
    n = -n;
    d = -d;
  }
  final g = gcdInt(n.abs(), d);
  n ~/= g;
  d ~/= g;
  return d == 1 ? '$n' : '$n/$d';
}

/// 두 근(또는 중근)의 화면 표기. 값이 작은 근부터 쓴다.
String rootsS(List<(int, int)> rs, [String v = 'x']) {
  final list = [...rs]..sort((a, b) => (a.$1 * b.$2).compareTo(b.$1 * a.$2));
  if (list.length == 2 && list[0].$1 * list[1].$2 == list[1].$1 * list[0].$2) {
    return '$v = ${ratS(list[0].$1, list[0].$2)} (중근)';
  }
  return list.map((r) => '$v = ${ratS(r.$1, r.$2)}').join(' 또는 ');
}

/// 정수 근 두 개(같으면 중근).
String intRootsS(int a, int b, [String v = 'x']) => rootsS([(a, 1), (b, 1)], v);

/// 근 p ± q√{s} / d 표기(x = …). d = 1 이면 분수를 쓰지 않는다.
String pmRootS(int p, int q, int s, int d, [String v = 'x']) {
  final r = rad(q, s);
  final top = p == 0 ? '±$r' : '${sgn(p)} ± $r';
  return d == 1 ? '$v = $top' : '$v = {$top/$d}';
}

/// 양수 근 하나: √{s}·k / d 꼴 아닌 정수 · 분수만 쓰는 곳에서.
int pickNonZero(Random r, int lo, int hi) {
  while (true) {
    final v = rnd(r, lo, hi);
    if (v != 0) return v;
  }
}

/// 서로 다른 오답만 남기고(정답과 같은 글 · 같은 다항식 제외) 섞는다.
List<String> wrongOf(Random r, String ans, Iterable<String> ws) => [for (final w in {...ws}) if (w != ans) w]..shuffle(r);

/// 곱셈 · 대입 풀이에 쓰는 수: 음수만 괄호로 감싼다(2 × 4, 2 × (−4)).
String pn(int n) => n < 0 ? '(−${-n})' : '$n';

/// 「으로/로」: 읽는 끝소리가 받침이면(ㄹ 제외) 으로.
String ro(String e) {
  final t = elemSpeechText(e).trim();
  if (t.isEmpty) return '$e로';
  final c = t.codeUnitAt(t.length - 1);
  if (c < 0xAC00 || c > 0xD7A3) return '$e로';
  final j = (c - 0xAC00) % 28;
  return j == 0 || j == 8 ? '$e로' : '$e으로';
}
