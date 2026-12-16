// 초등 심화 가로 맵(초5 1 · 2학기 12단원 · 초6 1학기 6단원: 응용 · 심화 · 최상위 · 대단원 평가) · 괄호 두 곳 · 약속 기호 ·
// 별빛 결정 · 내 학년 이상 보상 · 4층 타일 강화 Lv 4~5 연동 시험.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_crystal_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/starlight_shard_wallet.dart';
import 'package:morpheusmath/features/horong_orb/data/grade_reward_policy.dart';
import 'package:morpheusmath/features/horong_mission/data/mid_mission_store.dart';
import 'package:morpheusmath/features/horong_mission/domain/mid_daily_mission.dart';
import 'package:morpheusmath/features/math_diagnostic/domain/learner_grade_preference.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_rewards.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_ranking.dart';
import 'package:morpheusmath/features/lounge_block_game/data/lounge_block_upgrades.dart';
import 'package:morpheusmath/features/lounge_block_game/domain/lounge_block_skills.dart';
import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_tile_upgrade_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_area_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_avg_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_cuboid_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_decmul_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_fracmul_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_round_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_sym_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_decdiv1_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_fracdiv1_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_graph_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_prism_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_ratio_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_volume_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_circle_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_decdiv2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_fracdiv2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_proportion_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_round_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_space_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_corr_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_factor_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_fracadd_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_mix_order_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_reduce_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_advanced_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade5_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term1.dart';
import 'package:morpheusmath/features/math_training/elementary/data/grade6_term2.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_paren_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_unit_exam.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_advanced_ladder_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_practice_screen.dart';

String _orbs(int n) => jsonEncode({'balance': n});
String _crystals(int n) => jsonEncode({'balance': n});
String _shards(int n) => jsonEncode({'balance': n});

Future<(ProviderContainer, SharedPreferences)> _make(Map<String, Object> v) async {
  SharedPreferences.setMockInitialValues(v);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return (c, prefs);
}

// ── 독립 계산기(생성기 코드와 따로 짠다): + − × ÷ ( ). 나누어떨어지지 않거나 음수가 되면 null. ──
class _Calc {
  _Calc(String s) : t = s.replaceAll(' ', '').replaceAll('−', '-').replaceAll('×', '*').replaceAll('÷', '/');
  final String t;
  int p = 0;

  static int? eval(String s) {
    final c = _Calc(s);
    final v = c._e();
    return (v == null || c.p != c.t.length) ? null : v;
  }

  int? _e() {
    var v = _f();
    while (v != null && p < t.length && (t[p] == '+' || t[p] == '-')) {
      final op = t[p++];
      final w = _f();
      if (w == null) return null;
      v = op == '+' ? v + w : v - w;
      if (v < 0) return null;
    }
    return v;
  }

  int? _f() {
    var v = _a();
    while (v != null && p < t.length && (t[p] == '*' || t[p] == '/')) {
      final op = t[p++];
      final w = _a();
      if (w == null) return null;
      if (op == '*') {
        v *= w;
      } else {
        if (w == 0 || v % w != 0) return null;
        v ~/= w;
      }
    }
    return v;
  }

  int? _a() {
    if (p >= t.length) return null;
    if (t[p] == '(') {
      p++;
      final v = _e();
      if (p >= t.length || t[p] != ')') return null;
      p++;
      return v;
    }
    final m = RegExp(r'^\d+').firstMatch(t.substring(p));
    if (m == null) return null;
    p += m.end;
    return int.parse(m[0]!);
  }
}

bool _factHolds(String f) {
  for (final op in [' != ', ' <= ', ' >= ', ' = ', ' < ', ' > ']) {
    final at = f.indexOf(op);
    if (at < 0) continue;
    final l = _Calc.eval(f.substring(0, at));
    final r = _Calc.eval(f.substring(at + op.length));
    if (op == ' != ') return r != null && (l == null || l != r);
    if (l == null || r == null) return false;
    return switch (op) {
      ' <= ' => l <= r,
      ' >= ' => l >= r,
      ' = ' => l == r,
      ' < ' => l < r,
      _ => l > r,
    };
  }
  return false;
}

/// 괄호 두 곳 문항: 괄호 없는 값 ≠ 목표값, 정답 자리 ≥ 1, 채점은 「실제 계산 값 == 목표값」.
void _checkParen(ElemParenProblem p, String where) {
  expect(p.terms.length, 4, reason: where);
  expect(p.ops.length, 3, reason: where);
  final plain = _Calc.eval(p.plain);
  expect(plain, isNot(p.target), reason: '괄호 없을 때 값과 목표값이 달라야 한다: $where ${p.plain}');
  expect(_Calc.eval(p.answer), p.target, reason: '$where ${p.answer}');
  expect(p.solutions, isNotEmpty, reason: where);
  expect(p.isCorrect(p.answer), isTrue, reason: where);
  expect(p.isCorrect(p.plain), isFalse, reason: where);
  expect(p.pairs.length, 5, reason: '(0,1)(0,2)(1,2)(1,3)(2,3) — 한 항 · 식 전체 감싸기 제외');
  for (final (o, c) in p.pairs) {
    final e = p.submission(o, c);
    expect(p.isCorrect(e), _Calc.eval(e) == p.target, reason: '$where 채점 $e');
  }
  // 고를 수 없는 자리(식 전체)는 값이 맞아도 정답이 아니다.
  expect(p.isCorrect('(${p.plain})'), isFalse, reason: where);
}

void _checkItem(ElemAdvancedItem item, String where) {
  final p = item.problem;
  expect(p.prompt.trim(), isNotEmpty, reason: where);
  expect(p.explanation.trim(), isNotEmpty, reason: where);
  expect(p.prompt.trim().endsWith('.'), isTrue, reason: '문제는 ~다./~시오.로 끝난다: $where ${p.prompt}');
  expect(p.prompt.contains('null') || p.explanation.contains('null'), isFalse, reason: where);
  expect(item.facts, isNotEmpty, reason: where);
  for (final f in item.facts) {
    expect(_factHolds(f), isTrue, reason: '$where 검증식 실패: $f\n${p.prompt}');
  }
  if (p is ElemParenProblem) {
    _checkParen(p, where);
    return;
  }
  if (p.isChoice) {
    expect(p.choices!.contains(p.answer), isTrue, reason: where);
    expect(p.choices!.toSet().length, p.choices!.length, reason: '보기 중복: $where');
    expect(p.choices!.length, greaterThanOrEqualTo(2), reason: where);
  } else {
    final n = int.tryParse(p.answer);
    expect(n, isNotNull, reason: '정답은 깔끔한 정수: $where ${p.answer}');
    expect(n!, greaterThanOrEqualTo(0), reason: where);
    final token = RegExp('(^|[^0-9])${p.answer}([^0-9]|\$)');
    expect(item.facts.any(token.hasMatch), isTrue, reason: '검증식에 정답이 들어 있다: $where');
    if (item.bound.isNotEmpty) {
      final values = [for (final e in item.bound) ?_Calc.eval(e)];
      expect(values, isNotEmpty, reason: where);
      final best = item.boundMax ? values.reduce(max) : values.reduce(min);
      expect(n, best, reason: '가장 ${item.boundMax ? '큰' : '작은'} 값: $where');
    }
  }
}

// ── 분수 · 소수까지 다루는 독립 계산기(초5 1학기 5단원 심화 검증용) ──
// 수: 자연수 · 분수 3/4 · 소수 0.25, 연산: + − × ÷ ( ), 함수: gcd · lcm · ndiv · sdiv · mod · ndivgt · cntmul · irr ·
// irrsum · between · denbetween · irrden · glp · cntdiv · cdiv · sumirr · redden · rup · rdown · rhalf(올림 · 버림 · 반올림). 음수가 되거나 0으로 나누면 null.
class _R {
  factory _R(int n, int d) {
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = _gcd(n.abs(), d);
    return _R._(n ~/ g, d ~/ g);
  }
  const _R._(this.n, this.d);
  final int n, d;
  static int _gcd(int a, int b) => b == 0 ? (a == 0 ? 1 : a) : _gcd(b, a % b);
  _R operator +(_R o) => _R(n * o.d + o.n * d, d * o.d);
  _R operator -(_R o) => _R(n * o.d - o.n * d, d * o.d);
  _R operator *(_R o) => _R(n * o.n, d * o.d);
  _R? div(_R o) => o.n == 0 ? null : _R(n * o.d, d * o.n);
  int cmp(_R o) => (n * o.d - o.n * d).sign;
  bool get isInt => d == 1;
  @override
  bool operator ==(Object o) => o is _R && o.n == n && o.d == d;
  @override
  int get hashCode => Object.hash(n, d);
  @override
  String toString() => d == 1 ? '$n' : '$n/$d';
}

int _g(int a, int b) => b == 0 ? a : _g(b, a % b);
List<int> _divs(int n) => [for (var k = 1; k <= n; k++) if (n % k == 0) k];

class _Q {
  _Q(String s)
      : t = s.replaceAll(' ', '').replaceAll('−', '-').replaceAll('×', '*').replaceAll('÷', ':');
  final String t;
  int p = 0;

  static _R? eval(String s) {
    final c = _Q(s);
    final v = c._e();
    return (v == null || c.p != c.t.length) ? null : v;
  }

  _R? _e() {
    var v = _f();
    while (v != null && p < t.length && (t[p] == '+' || t[p] == '-')) {
      final op = t[p++];
      final w = _f();
      if (w == null) return null;
      v = op == '+' ? v + w : v - w;
      if (v.n < 0) return null;
    }
    return v;
  }

  _R? _f() {
    var v = _a();
    while (v != null && p < t.length && (t[p] == '*' || t[p] == ':')) {
      final op = t[p++];
      final w = _a();
      if (w == null) return null;
      v = op == '*' ? v * w : v.div(w);
    }
    return v;
  }

  _R? _a() {
    if (p >= t.length) return null;
    if (t[p] == '(') {
      p++;
      final v = _e();
      if (p >= t.length || t[p] != ')') return null;
      p++;
      return v;
    }
    final fm = RegExp(r'^[a-z]+\(').firstMatch(t.substring(p));
    if (fm != null) {
      final name = fm[0]!.substring(0, fm[0]!.length - 1);
      p += fm.end;
      final args = <_R>[];
      while (true) {
        final v = _e();
        if (v == null) return null;
        args.add(v);
        if (p < t.length && t[p] == ',') {
          p++;
          continue;
        }
        break;
      }
      if (p >= t.length || t[p] != ')') return null;
      p++;
      return _fn(name, args);
    }
    final m = RegExp(r'^(\d+)(?:\.(\d+))?(?:/(\d+))?').firstMatch(t.substring(p));
    if (m == null) return null;
    p += m.end;
    var v = _R(int.parse(m[1]!), 1);
    if (m[2] != null) {
      final k = m[2]!.length;
      var den = 1;
      for (var i = 0; i < k; i++) {
        den *= 10;
      }
      v = _R(int.parse(m[1]!) * den + int.parse(m[2]!), den);
    }
    if (m[3] != null) v = v.div(_R(int.parse(m[3]!), 1))!;
    return v;
  }

  static _R? _fn(String name, List<_R> a) {
    bool ints(int k) => a.length >= k && a.take(k).every((x) => x.isInt);
    _R i(int v) => _R(v, 1);
    int cnt(bool Function(int) f, int hi) => [for (var k = 1; k <= hi; k++) if (f(k)) k].length;
    switch (name) {
      case 'gcd':
        return ints(a.length) ? i(a.map((x) => x.n).reduce(_g)) : null;
      case 'lcm':
        return ints(a.length) ? i(a.map((x) => x.n).reduce((x, y) => x ~/ _g(x, y) * y)) : null;
      case 'ndiv':
        return ints(1) ? i(_divs(a[0].n).length) : null;
      case 'sdiv':
        return ints(1) ? i(_divs(a[0].n).fold(0, (x, y) => x + y)) : null;
      case 'mod':
        return ints(2) && a[1].n > 0 ? i(a[0].n % a[1].n) : null;
      case 'ndivgt':
        return ints(2) ? i(_divs(a[0].n).where((x) => x > a[1].n).length) : null;
      case 'cntmul':
        if (!ints(3) || a[2].n <= 0) return null;
        return i([for (var k = 0; k * a[2].n <= a[1].n; k++) if (k * a[2].n >= a[0].n) k].length);
      case 'irr':
      case 'irrsum':
      case 'between':
        if (!a[0].isInt) return null;
        final d = a[0].n;
        final ks = [
          for (var k = 1; k < d * 50; k++)
            if (_R(k, d).cmp(a[1]) > 0 && _R(k, d).cmp(a[2]) < 0 && (name == 'between' || _g(k, d) == 1)) k,
        ];
        if (name == 'irrsum') return ks.fold<_R>(i(0), (s, k) => s + _R(k, d));
        return i(ks.length);
      case 'denbetween':
      case 'irrden':
        if (!a[0].isInt) return null;
        final n = a[0].n;
        return i(cnt((x) => _R(n, x).cmp(a[1]) > 0 && _R(n, x).cmp(a[2]) < 0 && (name == 'denbetween' || _g(n, x) == 1), 10000));
      case 'glp':
        if (!ints(2) || a[1].n % a[0].n != 0) return null;
        final m = a[1].n ~/ a[0].n;
        return i([for (var x = 1; x * x <= m; x++) if (m % x == 0 && _g(x, m ~/ x) == 1) x].length);
      case 'cntdiv':
        return ints(2) ? i(cnt((x) => _divs(x).length == a[1].n, a[0].n)) : null;
      case 'cdiv':
        return ints(2) && a[1].n > 0 ? i((a[0].n + a[1].n - 1) ~/ a[1].n) : null;
      case 'sumirr':
        if (!ints(1)) return null;
        final s = a[0].n;
        return i([for (var n = 1; n * 2 < s; n++) if (_g(n, s - n) == 1) n].length);
      case 'rup':
      case 'rdown':
      case 'rhalf':
        if (!ints(2) || a[1].n <= 0) return null;
        final n = a[0].n, u = a[1].n;
        return i(name == 'rup' ? (n + u - 1) ~/ u * u : (name == 'rdown' ? n ~/ u * u : (n + u ~/ 2) ~/ u * u));
      case 'redden':
        if (!ints(2)) return null;
        final d = a[0].n;
        return i([for (var k = 1; k < d; k++) if (d ~/ _g(k, d) == a[1].n) k].length);
    }
    return null;
  }
}

bool _factHoldsQ(String f) {
  for (final op in [' != ', ' <= ', ' >= ', ' = ', ' < ', ' > ']) {
    final at = f.indexOf(op);
    if (at < 0) continue;
    final l = _Q.eval(f.substring(0, at));
    final r = _Q.eval(f.substring(at + op.length));
    if (op == ' != ') return r != null && (l == null || l != r);
    if (l == null || r == null) return false;
    final c = l.cmp(r);
    return switch (op) {
      ' <= ' => c <= 0,
      ' >= ' => c >= 0,
      ' = ' => c == 0,
      ' < ' => c < 0,
      _ => c > 0,
    };
  }
  return false;
}

/// 답 글 → 값: 12 · 3/4 · 2와 1/3 · 0.25 (아니면 null).
_R? _valueOf(String s) {
  final m = RegExp(r'^(\d+)(?:[와과] (\d+)/(\d+))?$').firstMatch(s);
  if (m != null) {
    final w = _R(int.parse(m[1]!), 1);
    return m[2] == null ? w : w + _R(int.parse(m[2]!), int.parse(m[3]!));
  }
  final f = RegExp(r'^(\d+)/(\d+)$').firstMatch(s);
  if (f != null) return _R(int.parse(f[1]!), int.parse(f[2]!));
  final d = RegExp(r'^\d+\.\d+$').firstMatch(s);
  if (d != null) return _Q.eval(s);
  return null;
}

/// 기약분수 표기인지: 자연수, a/b(약분 끝), w와 a/b(a < b, 약분 끝), 끝자리 0이 없는 유한소수.
bool _reducedText(String s) {
  if (RegExp(r'^\d+\.\d*[1-9]$').hasMatch(s)) return true; // 유한소수(끝자리 0 없음)
  final m = RegExp(r'^(?:(\d+)[와과] )?(\d+)/(\d+)$').firstMatch(s);
  if (m == null) return RegExp(r'^\d+$').hasMatch(s);
  final a = int.parse(m[2]!), b = int.parse(m[3]!);
  if (b <= 1 || a <= 0 || _g(a, b) != 1) return false;
  return m[1] == null || a < b;
}

bool _hasToken(List<String> facts, String tok) {
  final e = RegExp.escape(tok);
  final re = RegExp('(^|[^0-9./])$e([^0-9.]|\$)');
  return facts.any(re.hasMatch);
}

void _checkItemQ(ElemAdvancedItem item, String where) {
  final p = item.problem;
  expect(p.prompt.trim(), isNotEmpty, reason: where);
  expect(p.explanation.trim(), isNotEmpty, reason: where);
  expect(p.prompt.trim().endsWith('.'), isTrue, reason: '문제는 ~다./~시오.로 끝난다: $where ${p.prompt}');
  for (final s in [p.prompt, p.explanation, p.answer, ...?p.choices]) {
    expect(s.contains('null') || s.contains('^') || s.contains('NaN') || s.contains('Infinity'), isFalse, reason: '$where 표기: $s');
  }
  expect(item.facts, isNotEmpty, reason: where);
  for (final f in item.facts) {
    expect(_factHoldsQ(f), isTrue, reason: '$where 검증식 실패: $f\n${p.prompt}');
  }
  final v = _valueOf(p.answer);
  if (p.isChoice) {
    final cs = p.choices!;
    expect(cs.contains(p.answer), isTrue, reason: where);
    expect(cs.toSet().length, cs.length, reason: '보기 중복: $where');
    expect(cs.length, greaterThanOrEqualTo(2), reason: where);
    for (final c in cs) {
      expect(c.startsWith('-') || c.startsWith('−'), isFalse, reason: '음수 보기: $where $c');
    }
    final vals = [for (final c in cs) _valueOf(c)];
    if (vals.every((x) => x != null)) {
      expect(vals.toSet().length, vals.length, reason: '값이 같은 보기: $where $cs');
      for (final c in cs) {
        if (RegExp(r'^\d+\.\d+$').hasMatch(c)) continue; // 분수와 소수 크기 비교 보기
        expect(_reducedText(c), isTrue, reason: '보기는 기약분수 · 자연수 · 대분수: $where $c');
      }
    }
  } else {
    expect(v, isNotNull, reason: '정답은 자연수 · 기약분수 · 유한소수: $where ${p.answer}');
    expect(_reducedText(p.answer), isTrue, reason: '기약분수로: $where ${p.answer}');
  }
  for (final m in RegExp(r'\d+/(\d+)').allMatches([p.answer, ...?p.choices].join(' '))) {
    expect(int.parse(m[1]!), lessThanOrEqualTo(100), reason: '초5 수준의 분모: $where ${p.answer}');
  }
  if (v != null) {
    expect(_hasToken(item.facts, p.answer) || _hasToken(item.facts, '$v'), isTrue, reason: '검증식에 정답 값이 들어 있다: $where ${p.answer} ($v) ${item.facts}');
    if (item.bound.isNotEmpty) {
      final values = item.bound.map(_Q.eval).whereType<_R>().toList();
      expect(values, isNotEmpty, reason: where);
      values.sort((a, b) => a.cmp(b));
      final best = item.boundMax ? values.last : values.first;
      expect(v, best, reason: '가장 ${item.boundMax ? '큰' : '작은'} 값: $where');
    }
  }
}

/// 심화 대단원 묶음 공통 검증: 등록 · 풀이 요령 3쪽 · 생성기 300문항 독립 계산 · 한 회 겹침 없음 · 대단원 평가 20문항.
void _advUnitTests(List<(ElemUnit, ElemAdvancedLadder, String)> cases) {
  test('등록: 대단원마다 Lv 2~4 사다리 · 저장 기준 트리 · 호롱이 풀이 요령 3쪽', () {
    for (final (unit, ladder, treeId) in cases) {
      expect(ElemAdvancedRegistry.forUnit(unit.id), same(ladder), reason: unit.id);
      expect(ElemAdvancedRegistry.forTree(treeId), same(ladder), reason: unit.id);
      expect(ladder.unitId, unit.id);
      expect(ladder.treeId, unit.trees.first.id, reason: '저장 기준은 그 대단원의 첫 소단원');
      expect(ladder.levels, [1, 2, 3, 4]);
      expect([for (final s in ladder.steps) s.level], [ElemAdvancedLevel.applied, ElemAdvancedLevel.deep, ElemAdvancedLevel.top]);
      for (var k = 1; k < ladder.steps.length; k++) {
        expect(ladder.steps[k].seconds, greaterThan(ladder.steps[k - 1].seconds), reason: '${unit.id}: 레벨이 오를수록 생각할 시간이 길다');
      }
      for (final s in ladder.steps) {
        final pages = s.guideScreens;
        expect(pages.map((p) => p.title).toList(), ['접근 전략', '자주 하는 실수', '대표 예제'], reason: '${unit.id} ${s.level.badge}');
        expect(pages.first.keyPoints, isNotEmpty, reason: unit.id);
        final lines = pages.expand((p) => p.lines).toList();
        expect(lines.where((l) => l.kind == ElemLineKind.teacher), isNotEmpty, reason: unit.id);
        expect(lines.where((l) => l.kind == ElemLineKind.student), isNotEmpty, reason: unit.id);
        expect(s.guideSource.contains('@unit ${unit.id}'), isTrue, reason: unit.id);
        expect(s.guideSource.contains('@level ${s.level.number}'), isTrue, reason: unit.id);
      }
      // 기존 Lv 1 단계 id는 그대로, 심화 저장 id는 새 키.
      expect(ElemAdvanced.stageId(treeId, 3), '$treeId/adv3');
      for (final t in unit.trees) {
        for (final st in t.stages) {
          expect(st.id.contains('/adv'), isFalse, reason: '${unit.id}: Lv 1 단계는 건드리지 않는다');
          expect(st.id.contains('/exam-'), isFalse, reason: unit.id);
        }
      }
    }
  });

  for (final (unit, ladder, _) in cases) {
    for (final level in [2, 3, 4]) {
      test('${unit.id} Lv $level: 300문항 정답 · 보기 · 검증식이 독립 계산과 일치한다', () {
        final step = ladder.step(level)!;
        var choice = 0;
        final prompts = <String>{};
        for (var seed = 0; seed < 30; seed++) {
          final r = Random(seed * 13 + level);
          for (var i = 0; i < 10; i++) {
            final item = step.gen(r, i);
            if (item.problem.isChoice) choice++;
            prompts.add(item.problem.prompt);
            _checkItemQ(item, '${unit.id} Lv$level seed=$seed i=$i');
          }
        }
        expect(choice, lessThan(150), reason: '${unit.id}: 주관식이 기본');
        expect(prompts.length, greaterThan(150), reason: '${unit.id}: 숫자 · 상황이 충분히 바뀐다');
      });
    }

    test('${unit.id}: 한 회 10·20·30문항이 겹치지 않는다', () {
      for (final level in [2, 3, 4]) {
        final step = ladder.step(level)!;
        final stage = ElemStage(
          id: ElemAdvanced.stageId(ladder.treeId, level),
          kind: ElemStageKind.applied,
          title: step.title,
          seconds: step.seconds,
          typeId: ElemAdvanced.stageId(ladder.treeId, level),
          gen: (r, i) => step.gen(r, i).problem,
        );
        for (final n in ElemStage.countOptions) {
          final set = stage.buildSet(Random(level * 17 + n), count: n);
          expect(set.length, n, reason: '${unit.id} Lv$level');
          expect(set.map((p) => p.key).toSet().length, n, reason: '${unit.id} Lv$level');
        }
      }
    });

    test('${unit.id} 대단원 평가: 하 · 중 · 상 모두 20문제, 레벨 구성 · 겹침 없음', () {
      for (final d in ElemExamDifficulty.values) {
        final set = ElemUnitExam.build(unit, ladder, d, Random(d.index * 31 + unit.id.length));
        expect(set.length, ElemUnitExam.questionCount, reason: '${unit.id} ${d.labelKo}');
        expect(set.map((p) => p.key).toSet().length, 20, reason: '${unit.id} ${d.labelKo}: 겹치지 않는다');
        for (final p in set) {
          expect(p.prompt.trim(), isNotEmpty);
          expect(p.answer.trim(), isNotEmpty);
          if (p.isChoice) expect(p.choices!.contains(p.answer), isTrue, reason: '${unit.id} ${p.prompt}');
        }
        final tree = ElemUnitExam.treeFor(unit, ladder, unit.trees.first, d);
        expect(tree.id, '${unit.trees.first.id}/exam-${d.id}');
        expect(tree.stages.single.buildSet(Random(5)).length, 20);
      }
    });
  }
}

/// 분수 답 분모 60 이하 · 그림(도형 · 입체 · 표 · 그래프)에 답이 적히지 않고 보조선이 없다.
void _advFigureTests(List<(ElemUnit, ElemAdvancedLadder, String)> cases) {
  test('분수 답은 분모 60 이하 · 그림에 답이 적히지 않는다', () {
    for (final (unit, ladder, _) in cases) {
      for (final step in ladder.steps) {
        for (var seed = 0; seed < 20; seed++) {
          final r = Random(seed + 101);
          for (var i = 0; i < 10; i++) {
            final p = step.gen(r, i).problem;
            for (final m in RegExp(r'\d+/(\d+)').allMatches([p.answer, ...?p.choices].join(' '))) {
              expect(int.parse(m[1]!), lessThanOrEqualTo(60), reason: '${unit.id} ${p.answer}');
            }
            final f = p.figure;
            final labels = _figLabels(f);
            if (f is ElemTableFigure && !p.isChoice) {
              // 표: 묻는 단위(몇 %인지 · 몇 명인지 …)와 같은 단위로 답이 그대로 적힌 칸이 없어야 한다.
              final unitM = RegExp(r'몇 (\S+?)인지').firstMatch(p.prompt);
              if (unitM != null) {
                final cell = '${p.answer}${unitM[1]}';
                expect(f.rows.expand((row) => row).contains(cell), isFalse, reason: '${unit.id}: 표에 답이 보인다 ${p.prompt}');
              }
            }
            if (f is ElemRatioGraphFigure) {
              expect(f.percents.fold<int>(0, (a, b) => a + b), 100, reason: '${unit.id}: 백분율 합계 100%');
              expect(f.percents.every((x) => x > 0), isTrue, reason: unit.id);
              if (!p.isChoice && p.prompt.contains('%인지')) {
                expect(f.percents.map((x) => '$x').contains(p.answer), isFalse, reason: '${unit.id}: 그래프에 답이 보인다 ${p.prompt}');
              }
            }
            if (!p.isChoice && labels.isNotEmpty) {
              final ans = RegExp('(^|[^0-9.])${RegExp.escape(p.answer)}(\\s?(cm|m|°|%|명)|\$)');
              expect(labels.where((l) => l.contains('?')).isNotEmpty || !labels.any(ans.hasMatch), isTrue,
                  reason: '${unit.id}: 그림에 답이 보인다 ${p.prompt} $labels');
              if (f is ElemPolyFigure) expect(f.extra, isEmpty, reason: '${unit.id}: 보조선 금지');
              if (f is ElemGeoFigure) expect(f.dashed, isEmpty, reason: '${unit.id}: 보조선 금지');
            }
          }
        }
      }
    }
  });
}

/// 그림에 적힌 글자(변 · 꼭짓점 · 길이 · 반지름 · 지름). 답이 그대로 적혔는지 볼 때 쓴다.
List<String> _figLabels(ElemFigure? f) => <String>[
      if (f is ElemPolyFigure) ...[...f.sideLabels, ...f.vertexLabels],
      if (f is ElemRowFigure)
        for (final c in f.children) ..._figLabels(c),
      if (f is ElemCuboidFigure) ...[f.w, f.d, f.h],
      if (f is ElemCircleFigure) ...[f.radiusLabel, f.diameterLabel],
      if (f is ElemGeoFigure) ...[for (final (_, _, t) in f.sideLabels) t],
    ];

/// t2503u 그림 전수 점검: 그림을 전제로 하는 말(그림 · 전개도 · ~에서 본 모양 · 원그래프 · 띠그래프 · 겨냥도 · 색칠)이나
/// 꼭짓점 이름이 붙은 도형(사각형 ㄱㄴㄷㄹ · 변 ㄱㄴ · 각 ㄱㄴㄷ · 점 ㅁ)이 나오는 문항에는 반드시 그림이 있다.
final RegExp _needsFigure = RegExp(r'그림|전개도|본 모양|원그래프|띠그래프|겨냥도|색칠|(형|사다리꼴|마름모) [ㄱ-ㅎ]{3,}|변 [ㄱ-ㅎ]{2}|각 [ㄱ-ㅎ]{3}|점 [ㄱ-ㅎ]');

bool _hasDashed(ElemFigure? f) =>
    (f is ElemPolyFigure && f.extra.isNotEmpty) ||
    (f is ElemGeoFigure && f.dashed.isNotEmpty) ||
    (f is ElemRowFigure && f.children.any(_hasDashed));

void _figureAudit(List<(ElemUnit, ElemAdvancedLadder)> units) {
  test('t2503u 그림 전수 점검: 그림이 필요한 문항에는 그림이 있고, 보조선 · 답이 그려지지 않는다', () {
    final report = StringBuffer('t2503u 그림 전수 점검표 (단원 | 유형 수 | 그림 있는 유형 | 그림이 필요한 문항 수)\n');
    for (final (unit, ladder) in units) {
      var types = 0, withFig = 0, needed = 0;
      for (final step in ladder.steps) {
        for (var t = 0; t < 10; t++) {
          types++;
          var any = false;
          for (var seed = 0; seed < 40; seed++) {
            final p = step.gen(Random(seed * 31 + t * 7 + step.level.number), t).problem;
            final f = p.figure;
            final where = '${unit.id} ${step.level.badge} 유형${t + 1} seed=$seed';
            if (f != null) any = true;
            if (_needsFigure.hasMatch(p.prompt)) {
              needed++;
              expect(f, isNotNull, reason: '그림 누락: $where ${p.prompt}');
            }
            expect(_hasDashed(f), isFalse, reason: '보조선 금지: $where');
            final labels = _figLabels(f);
            if (!p.isChoice && labels.isNotEmpty && !labels.any((l) => l.contains('?'))) {
              final ans = RegExp('(^|[^0-9.])${RegExp.escape(p.answer)}(\\s?(cm|m|°|%|명)|\$)');
              expect(labels.any(ans.hasMatch), isFalse, reason: '그림에 답이 보인다: $where ${p.prompt} $labels');
            }
          }
          if (any) withFig++;
        }
      }
      report.writeln('${unit.id} | $types | $withFig | $needed');
    }
    // ignore: avoid_print
    print(report);
  });
}

void main() {
  group('별빛 결정 지갑', () {
    test('적립 · 중복 방지 · 차감 · 저장', () async {
      final (c, prefs) = await _make({});
      final ctl = c.read(starlightCrystalControllerProvider.notifier);
      expect(c.read(starlightCrystalControllerProvider).balance, 0);
      expect(await ctl.earn(1, reason: 't', dedupeKey: 'k1'), isTrue);
      expect(await ctl.earn(1, reason: 't', dedupeKey: 'k1'), isFalse, reason: '같은 키는 한 번만');
      expect(await ctl.earn(2, reason: 't'), isTrue);
      expect(c.read(starlightCrystalControllerProvider).balance, 3);
      expect(ctl.canSpend(3), isTrue);
      expect(ctl.canSpend(4), isFalse);
      expect(await ctl.spend(4, reason: 'x'), isFalse);
      expect(c.read(starlightCrystalControllerProvider).balance, 3);
      expect(await ctl.spend(2, reason: 'x', contentId: 'combo_boost:4'), isTrue);
      final w = c.read(starlightCrystalControllerProvider);
      expect(w.balance, 1);
      expect(w.totalEarned, 3);
      expect(w.totalSpent, 2);
      expect(w.history.first.delta, -2);
      expect(prefs.getString(StorageKeys.starlightCrystalWalletV1), isNotNull);
      expect(StorageKeys.starlightCrystalWalletV1, 'starlight_crystal_wallet_v1');
      final again = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(again.dispose);
      expect(again.read(starlightCrystalControllerProvider).balance, 1);
      expect(again.read(starlightCrystalControllerProvider).hasClaimed('k1'), isTrue);
      // 호롱의 구슬 지갑과 섞이지 않는다.
      expect(again.read(horongOrbControllerProvider).balance, 0);
    });

    test('심화 Lv 3 +1 · Lv 4 +2는 처음 한 번만, Lv 2는 없음', () async {
      final (c, _) = await _make({});
      final ctl = c.read(starlightCrystalControllerProvider.notifier);
      expect(await ctl.claimAdvancedClear(stageId: '초5-혼합-01', level: 2), 0);
      expect(await ctl.claimAdvancedClear(stageId: '초5-혼합-01', level: 3), 1);
      expect(await ctl.claimAdvancedClear(stageId: '초5-혼합-01', level: 3), 0);
      expect(await ctl.claimAdvancedClear(stageId: '초5-혼합-01', level: 4), 2);
      expect(await ctl.claimAdvancedClear(stageId: '초5-혼합-01', level: 4), 0);
      final w = c.read(starlightCrystalControllerProvider);
      expect(w.balance, 3);
      expect(w.hasClaimed('elem_adv_lv3::초5-혼합-01'), isTrue);
      expect(w.hasClaimed('elem_adv_lv4::초5-혼합-01'), isTrue);
    });

    test('개발자 계정은 별빛 결정 0개로도 쓸 수 있고 차감되지 않는다', () async {
      final (c, _) = await _make({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
      final ctl = c.read(starlightCrystalControllerProvider.notifier);
      expect(ctl.canSpend(2), isTrue);
      expect(await ctl.spend(2, reason: 'x'), isTrue);
      expect(c.read(starlightCrystalControllerProvider).balance, 0);
      expect(c.read(starlightCrystalControllerProvider).totalSpent, 0);
    });
  });

  group('초5 혼합 계산 심화 생성기', () {
    for (final level in [2, 3, 4]) {
      test('Lv $level: 300문항 모두 깔끔한 정수 답 · 검증식 성립', () {
        final step = g5MixOrderLadder.step(level)!;
        var choice = 0, paren = 0, star = 0, nested = 0, twoSym = 0;
        for (var seed = 0; seed < 30; seed++) {
          final r = Random(seed * 7 + level);
          for (var i = 0; i < 10; i++) {
            final item = step.gen(r, i);
            final p = item.problem;
            if (p.isChoice) choice++;
            if (p is ElemParenProblem) paren++;
            if (p.prompt.contains('★')) star++;
            if (RegExp(r'\) ★ \d').hasMatch(p.prompt)) nested++;
            if (p.prompt.contains('◎')) twoSym++;
            _checkItem(item, 'Lv$level seed=$seed i=$i');
          }
        }
        expect(choice, lessThan(300), reason: '주관식이 기본');
        if (level == 2) {
          expect(paren + star, 0, reason: 'Lv 2는 괄호 두 곳 · 약속 기호가 없다');
        }
        if (level == 3) {
          expect(paren, 120, reason: 'Lv 3: 10칸 중 4칸이 괄호 두 곳 직접 넣기');
          expect(choice, 0, reason: 'Lv 3에서 2지선다 괄호 문제는 없앴다');
          expect(star, greaterThanOrEqualTo(90), reason: 'Lv 3: 약속 기호 한 번 적용 · □ 역산');
        }
        if (level == 4) {
          expect(nested, greaterThanOrEqualTo(30), reason: 'Lv 4: (가 ★ 나) ★ 다 중첩');
          expect(twoSym, greaterThanOrEqualTo(30), reason: 'Lv 4: 두 약속 기호 조합');
        }
      });

      test('Lv $level: 한 회 10·20·30문항이 겹치지 않게 만들어진다', () {
        final stage = g5MixAdvancedStage(level);
        for (final n in ElemStage.countOptions) {
          final set = stage.buildSet(Random(level * 11 + n), count: n);
          expect(set.length, n);
          expect(set.map((p) => p.key).toSet().length, n);
        }
      });
    }

    test('사다리 · 원고: Lv 2~4와 호롱이 풀이 요령(접근 전략 · 자주 하는 실수 · 대표 예제)', () {
      final ladder = ElemAdvancedRegistry.forUnit('g5-mix');
      expect(ladder, same(g5MixOrderLadder));
      expect(ElemAdvancedRegistry.forTree('초5-혼합-01'), same(g5MixOrderLadder));
      expect(ladder!.unitId, unitG5Mix.id);
      expect(ladder.levels, [1, 2, 3, 4]);
      expect(ElemAdvancedRegistry.forTree('초5-혼합-02'), isNull);
      expect(ElemAdvancedRegistry.forUnit('g4-bignum'), isNull, reason: '초4 단원에는 아직 심화 사다리가 없다');
      for (final s in ladder.steps) {
        final pages = s.guideScreens;
        expect(pages.map((p) => p.title).toList(), ['접근 전략', '자주 하는 실수', '대표 예제'], reason: s.level.badge);
        expect(pages.first.keyPoints, isNotEmpty);
        expect(pages.expand((p) => p.lines).where((l) => l.kind == ElemLineKind.teacher), isNotEmpty);
        expect(pages.expand((p) => p.lines).where((l) => l.kind == ElemLineKind.student), isNotEmpty);
      }
      expect(ElemAdvancedLevel.deep.crystalReward, 1);
      expect(ElemAdvancedLevel.top.crystalReward, 2);
      expect(ElemAdvanced.stageId('초5-혼합-01', 3), '초5-혼합-01/adv3');
      expect(ElemAdvanced.parseStageId('초5-혼합-01/adv4'), ('초5-혼합-01', 4));
      expect(ElemAdvanced.parseStageId('초5-혼합-01'), isNull);
      expect(ElemAdvanced.parseStageId('초5-혼합-01/final'), isNull);
    });
  });

  group('초5 1학기 5단원 심화(약수와 배수 · 대응 관계 · 약분과 통분 · 분수의 덧셈과 뺄셈 · 다각형의 둘레와 넓이)', () {
    final cases = <(ElemUnit, ElemAdvancedLadder, String)>[
      (unitG5Factor, g5FactorLadder, '초5-약배-01'),
      (unitG5Corr, g5CorrLadder, '초5-대응-01'),
      (unitG5Reduce, g5ReduceLadder, '초5-약통-01'),
      (unitG5FracAdd, g5FracAddLadder, '초5-분덧-01'),
      (unitG5Area, g5AreaLadder, '초5-넓이-01'),
    ];

    _advUnitTests(cases);

    test('등록 수: 초5 1 · 2학기 12단원 + 초6 1 · 2학기 12단원', () {
      expect(ElemAdvancedRegistry.all.length, 24);
    });

    test('독립 계산기 자체 점검: 분수 · 소수 · 함수', () {
      expect(_factHoldsQ('1/2 + 1/3 = 5/6'), isTrue);
      expect(_factHoldsQ('0.75 = 3/4'), isTrue);
      expect(_factHoldsQ('1 ÷ (1/3 + 1/6) = 2'), isTrue);
      expect(_factHoldsQ('gcd(48, 72) = 24'), isTrue);
      expect(_factHoldsQ('lcm(4, 6, 10) = 60'), isTrue);
      expect(_factHoldsQ('irr(12, 0, 1) = 4'), isTrue);
      expect(_factHoldsQ('irrsum(12, 0, 1) = 2'), isTrue);
      expect(_factHoldsQ('between(12, 1/3, 3/4) = 4'), isTrue);
      expect(_factHoldsQ('denbetween(4, 1/3, 1/2) = 3'), isTrue);
      expect(_factHoldsQ('glp(6, 72) = 2'), isTrue);
      expect(_factHoldsQ('cntdiv(50, 3) = 4'), isTrue);
      expect(_factHoldsQ('cntmul(0, 300, 60) = 6'), isTrue);
      expect(_factHoldsQ('1/2 − 2/3 = 0'), isFalse, reason: '음수는 null');
      expect(_valueOf('2와 1/3'), _R(7, 3));
      expect(_reducedText('2/4'), isFalse);
      expect(_reducedText('1과 4/3'), isFalse);
      expect(_reducedText('3/4'), isTrue);
    });
  });

  group('초5 2학기 6단원 심화(수의 범위와 어림하기 · 분수의 곱셈 · 합동과 대칭 · 소수의 곱셈 · 직육면체와 정육면체 · 평균과 가능성)', () {
    final cases = <(ElemUnit, ElemAdvancedLadder, String)>[
      (unitG5Round, g5RoundLadder, '초5-어림-01'),
      (unitG5FracMul, g5FracMulLadder, '초5-분곱-01'),
      (unitG5Sym, g5SymLadder, '초5-합동-01'),
      (unitG5DecMul, g5DecMulLadder, '초5-소곱-01'),
      (unitG5Cuboid, g5CuboidLadder, '초5-직육-01'),
      (unitG5Avg, g5AvgLadder, '초5-평균-01'),
    ];

    _advUnitTests(cases);

    test('독립 계산기 자체 점검: 올림 · 버림 · 반올림 · 소수', () {
      expect(_factHoldsQ('rup(237, 10) = 240'), isTrue);
      expect(_factHoldsQ('rdown(237, 100) = 200'), isTrue);
      expect(_factHoldsQ('rhalf(345, 10) = 350'), isTrue);
      expect(_factHoldsQ('rhalf(344, 10) != 350'), isTrue);
      expect(_factHoldsQ('rhalf(rup(441, 10), 100) = 500'), isTrue);
      expect(_factHoldsQ('2.3 × 1.5 = 3.45'), isTrue);
      expect(_factHoldsQ('1000 × 0.9 × 0.9 × 0.9 = 729'), isTrue);
      expect(_reducedText('3.45'), isTrue);
      expect(_reducedText('3.40'), isFalse, reason: '끝자리 0은 지운다');
      expect(_valueOf('0.125'), _R(1, 8));
    });

    _advFigureTests(cases);
  });

  group('초6 1학기 6단원 심화(분수의 나눗셈 · 각기둥과 각뿔 · 소수의 나눗셈 · 비와 비율 · 여러 가지 그래프 · 직육면체의 부피와 겉넓이)', () {
    final cases = <(ElemUnit, ElemAdvancedLadder, String)>[
      (unitG6FracDiv1, g6FracDiv1Ladder, '초6-분나1-01'),
      (unitG6Prism, g6PrismLadder, '초6-각기둥-01'),
      (unitG6DecDiv1, g6DecDiv1Ladder, '초6-소나1-01'),
      (unitG6Ratio, g6RatioLadder, '초6-비율-01'),
      (unitG6Graph, g6GraphLadder, '초6-그래프-01'),
      (unitG6Volume, g6VolumeLadder, '초6-부피-01'),
    ];

    _advUnitTests(cases);
    _advFigureTests(cases);

    test('독립 계산기 자체 점검: 백분율 · 소수 나눗셈 · 거꾸로 계산', () {
      expect(_factHoldsQ('(25000 − 20000) ÷ 25000 × 100 = 20'), isTrue);
      expect(_factHoldsQ('17.6 − 3 × 5 = 2.6'), isTrue);
      expect(_factHoldsQ('31 ÷ 6 >= 5.15'), isTrue);
      expect(_factHoldsQ('32 ÷ 6 >= 5.25'), isTrue);
      expect(_factHoldsQ('mod(42, 3) = 0'), isTrue);
      expect(_factHoldsQ('mod(41, 3) != 0'), isTrue);
      expect(_factHoldsQ('between(24, 1/4, 1/2) = 5'), isTrue);
      expect(_factHoldsQ('(2 + 1/4) ÷ 3 = 3/4'), isTrue);
      expect(_factHoldsQ('300 × 108 ÷ 360 = 90'), isTrue);
    });
  });

  group('초6 2학기 6단원 심화(분수의 나눗셈 · 공간과 입체 · 소수의 나눗셈 · 비례식과 비례배분 · 원의 넓이 · 원기둥, 원뿔, 구)', () {
    final cases = <(ElemUnit, ElemAdvancedLadder, String)>[
      (unitG6FracDiv2, g6FracDiv2Ladder, '초6-분나2-01'),
      (unitG6Space, g6SpaceLadder, '초6-공간-01'),
      (unitG6DecDiv2, g6DecDiv2Ladder, '초6-소나2-01'),
      (unitG6Proportion, g6ProportionLadder, '초6-비례-01'),
      (unitG6Circle, g6CircleLadder, '초6-원-01'),
      (unitG6Round, g6RoundLadder, '초6-원기둥-01'),
    ];

    _advUnitTests(cases);
    _advFigureTests(cases);

    test('독립 계산기 자체 점검: 원주율 3.14 · 분수 나눗셈 · 소수 나눗셈 · 비례배분', () {
      expect(_factHoldsQ('10 × 3.14 = 31.4'), isTrue);
      expect(_factHoldsQ('5 × 5 × 3.14 = 78.5'), isTrue);
      expect(_factHoldsQ('6 × 6 × 3.14 − 4 × 4 × 3.14 = 62.8'), isTrue);
      expect(_factHoldsQ('(2 + 1/4) ÷ (3/4) = 3'), isTrue);
      expect(_factHoldsQ('3/4 ÷ 3/8 = 2'), isTrue);
      expect(_factHoldsQ('12.6 ÷ 0.3 = 42'), isTrue);
      expect(_factHoldsQ('rhalf(2333, 10) = 2330'), isTrue);
      expect(_factHoldsQ('120 × 3 ÷ (3 + 5) = 45'), isTrue);
      expect(_factHoldsQ('lcm(4, 6) = 12'), isTrue);
      expect(_reducedText('31.40'), isFalse, reason: '끝자리 0은 지운다');
    });
  });

  group('t2503u 초5 · 초6 도형 · 그래프 9단원 그림 전수 점검', () {
    _figureAudit([
      (unitG5Area, g5AreaLadder),
      (unitG5Sym, g5SymLadder),
      (unitG5Cuboid, g5CuboidLadder),
      (unitG6Prism, g6PrismLadder),
      (unitG6Graph, g6GraphLadder),
      (unitG6Volume, g6VolumeLadder),
      (unitG6Space, g6SpaceLadder),
      (unitG6Circle, g6CircleLadder),
      (unitG6Round, g6RoundLadder),
    ]);
  });

  group('괄호 두 곳 · 약속 기호', () {
    test('괄호 두 곳 채점: 고른 자리의 실제 계산 값이 목표값이면 정답(여러 자리 정답 허용)', () {
      final p = ElemParenProblem(
        terms: const [12, 4, 3, 6],
        ops: const ['+', '×', '−'],
        target: 42,
        open: 0,
        close: 1,
        prompt: 't.',
        explanation: 'e',
      );
      expect(p.plain, '12 + 4 × 3 − 6');
      expect(p.plainValue, 18);
      expect(p.answer, '(12 + 4) × 3 − 6');
      expect(p.isCorrect(p.submission(0, 1)), isTrue);
      expect(p.isCorrect(p.submission(1, 2)), isFalse, reason: '12 + (4 × 3) − 6 = 18');
      expect(p.isCorrect(p.submission(2, 3)), isFalse, reason: '12 + 4 × (3 − 6)은 뺄 수 없다');
      expect(ElemParenProblem.isValidPair(4, 0, 3), isFalse, reason: '식 전체');
      expect(ElemParenProblem.isValidPair(4, 1, 1), isFalse, reason: '한 항');
      expect(ElemParenProblem.steps(p.terms, p.ops, 0, 1), '① 12 + 4 = 16  ② 16 × 3 = 48  ③ 48 − 6 = 42');
      // 정답 자리가 둘인 식: 6 ÷ (2 × 3) × 1 = 1, 6 ÷ (2 × 3 × 1) = 1.
      final q = ElemParenProblem(
        terms: const [6, 2, 3, 1],
        ops: const ['÷', '×', '×'],
        target: 1,
        open: 1,
        close: 2,
        prompt: 't.',
        explanation: 'e',
      );
      expect(q.solutions.length, greaterThanOrEqualTo(2));
      for (final (o, c) in q.solutions) {
        expect(q.isCorrect(q.submission(o, c)), isTrue);
      }
    });

    test('Lv 3 괄호 두 곳 생성: 300문항 모두 괄호 없는 값 ≠ 목표값, 정답 자리 검증', () {
      for (var seed = 0; seed < 300; seed++) {
        final item = g5MixParenItem(Random(seed), seed % 8);
        _checkParen(item.problem as ElemParenProblem, 'seed=$seed');
        for (final f in item.facts) {
          expect(_factHolds(f), isTrue, reason: 'seed=$seed $f');
        }
      }
    });

    test('약속 기호: 가 ★ 나 = 가 + 나 × 가 계산 · 역산 · 중첩이 정답과 일치한다', () {
      // Lv 3 약속 기호 칸(4 · 5 · 6)과 Lv 4 중첩 · 조합 · 역산(0 · 1 · 2) 300개씩.
      for (final (gen, slots) in [(g5MixLv3, [4, 5, 6]), (g5MixLv4, [0, 1, 2])]) {
        for (var seed = 0; seed < 100; seed++) {
          for (final i in slots) {
            final item = gen(Random(seed), i);
            expect(item.problem.prompt, contains('★'));
            expect(item.problem.prompt, contains('약속할 때'));
            _checkItem(item, 'slot=$i seed=$seed');
          }
        }
      }
      // 손으로 확인: 4 ★ 3 (가 + 나 × 가) = 4 + 3 × 4 = 16.
      expect(_Calc.eval('4 + 3 × 4'), 16);
    });
  });

  group('대단원 평가(하 · 중 · 상 20문제)', () {
    test('난이도 구성: 하 14+6 · 중 4+8+8 · 상 4+8+8, 보상 0 · 1 · 2', () {
      expect(ElemExamDifficulty.low.parts, [(1, 14), (2, 6)]);
      expect(ElemExamDifficulty.mid.parts, [(1, 4), (2, 8), (3, 8)]);
      expect(ElemExamDifficulty.high.parts, [(2, 4), (3, 8), (4, 8)]);
      for (final d in ElemExamDifficulty.values) {
        expect(d.parts.fold<int>(0, (a, p) => a + p.$2), ElemUnitExam.questionCount);
      }
      expect([for (final d in ElemExamDifficulty.values) d.crystalReward], [0, 1, 2]);
      expect(ElemUnitExam.stageId('초5-혼합-01', ElemExamDifficulty.high), '초5-혼합-01/exam-high');
      expect(ElemUnitExam.parseStageId('초5-혼합-01/exam-mid'), ('초5-혼합-01', ElemExamDifficulty.mid));
      expect(ElemUnitExam.parseStageId('초5-혼합-01/adv3'), isNull);
    });

    test('재사용 틀: 레벨별 문항 수를 정확히 지켜 20문제를 만든다(가짜 단원)', () {
      ElemStage st(String id, String tag) => ElemStage(
            id: id,
            kind: ElemStageKind.compute,
            title: tag,
            seconds: 10,
            typeId: id,
            gen: (r, i) => ElemProblem(prompt: '$tag ${r.nextInt(100000)}.', answer: '1', explanation: 'e'),
          );
      ElemTree tr(String id) => ElemTree(
            id: id,
            title: id,
            cycle: ElemCycle.foundation,
            achievementCodes: const [],
            summary: '',
            screens: const [],
            stages: [st('$id/a', 'L1')],
          );
      final unit = ElemUnit(
        id: 'u-fake',
        grade: 5,
        term: 1,
        title: '가짜 단원',
        achievementCodes: const [],
        trees: [tr('초5-가짜-01'), tr('초5-가짜-02')],
        applied: tr('초5-가짜-응용'),
      );
      ElemAdvancedStep step(ElemAdvancedLevel l) => ElemAdvancedStep(
            level: l,
            title: l.labelKo,
            summary: '',
            typeTitles: const [],
            seconds: 30.0 * l.number,
            gen: (r, i) => ElemAdvancedItem(
              ElemProblem(prompt: 'L${l.number} ${r.nextInt(100000)}.', answer: '1', explanation: 'e'),
            ),
          );
      final ladder = ElemAdvancedLadder(
        unitId: 'u-fake',
        treeId: '초5-가짜-01',
        steps: [step(ElemAdvancedLevel.applied), step(ElemAdvancedLevel.deep), step(ElemAdvancedLevel.top)],
      );
      for (final d in ElemExamDifficulty.values) {
        final set = ElemUnitExam.build(unit, ladder, d, Random(d.index));
        expect(set.length, 20, reason: d.labelKo);
        expect(set.map((p) => p.key).toSet().length, 20, reason: '중복 없음 ${d.labelKo}');
        for (final (lv, n) in d.parts) {
          expect(set.where((p) => p.prompt.startsWith('L$lv ')).length, n, reason: '${d.labelKo} Lv $lv');
        }
        // 쉬운 레벨부터 나온다.
        final levels = [for (final p in set) int.parse(p.prompt.substring(1, 2))];
        expect(levels, [...levels]..sort());
        final tree = ElemUnitExam.treeFor(unit, ladder, unit.trees.first, d);
        expect(tree.id, '초5-가짜-01/exam-${d.id}');
        expect(tree.stages.single.buildSet(Random(1), count: 10).length, 20, reason: '문항 수 선택과 관계없이 20문제');
      }
    });

    test('초5 혼합 계산 대단원 평가: 하 · 중 · 상 모두 20문제, 겹치지 않고 각 문항이 검증된다', () {
      final base = unitG5Mix.trees.first;
      for (final d in ElemExamDifficulty.values) {
        for (var seed = 0; seed < 5; seed++) {
          final set = ElemUnitExam.build(unitG5Mix, g5MixOrderLadder, d, Random(seed * 3 + d.index));
          expect(set.length, 20, reason: '${d.labelKo} seed=$seed');
          expect(set.map((p) => p.key).toSet().length, 20, reason: '${d.labelKo} seed=$seed');
          final parens = set.whereType<ElemParenProblem>().length;
          if (d == ElemExamDifficulty.low) expect(parens, 0, reason: '하에는 심화가 없다');
          if (d != ElemExamDifficulty.low) expect(parens, greaterThan(0), reason: '${d.labelKo}에 괄호 두 곳 문항');
        }
        final tree = ElemUnitExam.treeFor(unitG5Mix, g5MixOrderLadder, base, d);
        expect(tree.stages.single.id, '초5-혼합-01/exam-${d.id}');
        expect(tree.stages.single.title, contains('난이도 ${d.labelKo}'));
      }
    });

    test('대단원 평가 해금: 기본 소단원을 모두 통과해야(개발자는 바로)', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      bool passed(String id) => store.passed(id);
      expect(ElemUnitExam.unlocked(unitG5Mix, passed), isFalse);
      expect(ElemUnitExam.unlocked(unitG5Mix, passed, admin: true), isTrue);
      for (final t in unitG5Mix.trees) {
        for (final s in t.stages) {
          await store.saveRun(s.id, passed: true, correct: 10, averageSeconds: 5);
        }
      }
      expect(ElemUnitExam.unlocked(unitG5Mix, passed), isTrue);
    });

    test('대단원 평가 보상: 중 +1 · 상 +2 첫 통과 한 번, 하는 없음, 아래 학년은 복습 전용', () async {
      final (c, prefs) = await _make({StorageKeys.learnerSchoolGrade: LearnerGradeChoice.e5.id});
      final ctl = c.read(starlightCrystalControllerProvider.notifier);
      Future<String?> claim(ElemExamDifficulty d, {bool passed = true}) => ElemAdvancedRewards.claimExam(
            prefs: prefs,
            crystals: ctl,
            treeId: '초5-혼합-01',
            difficulty: d,
            passed: passed,
          );
      expect(await claim(ElemExamDifficulty.high, passed: false), isNull);
      expect(await claim(ElemExamDifficulty.low), contains('난이도 하 통과'));
      expect(c.read(starlightCrystalControllerProvider).balance, 0);
      expect(await claim(ElemExamDifficulty.mid), '난이도 중 통과 · 별빛 결정 +1 획득!');
      expect(await claim(ElemExamDifficulty.high), '난이도 상 통과 · 별빛 결정 +2 획득!');
      expect(c.read(starlightCrystalControllerProvider).balance, 3);
      expect(await claim(ElemExamDifficulty.high), contains('이미 받았어요'));
      expect(c.read(starlightCrystalControllerProvider).balance, 3);

      final (c2, prefs2) = await _make({StorageKeys.learnerSchoolGrade: LearnerGradeChoice.m1.id});
      final note = await ElemAdvancedRewards.claimExam(
        prefs: prefs2,
        crystals: c2.read(starlightCrystalControllerProvider.notifier),
        treeId: '초5-혼합-01',
        difficulty: ElemExamDifficulty.high,
        passed: true,
      );
      expect(note, GradeRewardPolicy.reviewOnlyNote);
      expect(c2.read(starlightCrystalControllerProvider).balance, 0);
    });
  });

  group('진도: Lv 1 보존 · 순서 해금', () {
    test('기존 Lv 1 단계 id 그대로, 심화는 트리 단계에 끼지 않는다', () {
      final t01 = unitG5Mix.trees.first;
      expect(t01.id, '초5-혼합-01');
      expect(t01.stages.map((s) => s.id).toList(), ['초5-혼합-01/compute'], reason: '기존 Lv 1 저장 id 그대로');
      expect(unitG5Mix.trees[1].stages.map((s) => s.id).toList(), [
        '초5-혼합-02/compute',
        for (final s in unitG5Mix.trees[1].stages.skip(1)) s.id,
      ]);
      for (final t in unitG5Mix.allTrees) {
        expect(t.stages.any((s) => s.id.contains(ElemAdvanced.idInfix)), isFalse);
      }
    });

    test('기본 소단원 모두 통과 → 응용(Lv 2) → 심화(Lv 3) → 최상위(Lv 4) 순서로 열린다', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ElemProgressStore.open();
      final t01 = unitG5Mix.trees.first;
      final ladder = g5MixOrderLadder;
      bool passed(String id) => store.passed(id);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 1, passed), isTrue);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 2, passed), isFalse);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 4, passed, admin: true), isTrue, reason: '개발자는 모두 열림');

      // 첫 소단원만 통과해서는 아직(대단원 기본 = 1순환 소단원 모두).
      await store.saveRun(t01.stages.single.id, passed: true, correct: 10, averageSeconds: 5);
      expect(ElemAdvanced.basicPassed(unitG5Mix, passed), isFalse);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 2, passed), isFalse);
      for (final s in unitG5Mix.trees[1].stages) {
        await store.saveRun(s.id, passed: true, correct: 10, averageSeconds: 5);
      }
      expect(ElemAdvanced.basicPassed(unitG5Mix, passed), isTrue);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 2, passed), isTrue);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 3, passed), isFalse);
      expect(passed(ElemAdvanced.stageId(t01.id, 2)), isFalse);

      await store.saveRun(ElemAdvanced.stageId(t01.id, 2), passed: true, correct: 10, averageSeconds: 20);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 3, passed), isTrue);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 4, passed), isFalse);
      await store.saveRun(ElemAdvanced.stageId(t01.id, 3), passed: true, correct: 9, averageSeconds: 40);
      expect(ElemAdvanced.unlocked(unitG5Mix, ladder, 4, passed), isTrue);
      // 기존 Lv 1 기록은 그대로.
      expect(store.stage(t01.stages.single.id)!.bestCorrect, 10);
      final rows = elemAdvancedRows(unit: unitG5Mix, ladder: ladder, passed: passed, admin: false);
      expect([for (final r in rows) r.level.number], [2, 3, 4]);
      expect([for (final r in rows) r.passed], [true, true, false]);
      expect([for (final r in rows) r.locked], [false, false, false]);
      expect([for (final r in rows) r.crystal], [0, 1, 2]);
    });

    test('심화 연습 트리: 저장 id는 <트리id>/adv<레벨>, 기존 키와 겹치지 않는다', () {
      final t01 = unitG5Mix.trees.first;
      final adv = ElemAdvanced.treeFor(t01, g5MixOrderLadder.step(3)!);
      expect(adv.stages.single.id, '초5-혼합-01/adv3');
      expect(adv.stages.single.id == t01.stages.single.id, isFalse);
      final set = adv.stages.single.buildSet(Random(5), count: 10);
      expect(set.length, 10);
    });
  });

  group('화면: 가로 맵 노드 · 레벨 시트 · 괄호 입력 · 결과 배지', () {
    testWidgets('코스 맵: 혼합 계산 줄 오른쪽에 [응용] → [심화] → [최상위] → [대단원 평가]가 가로로 이어진다', (tester) async {
      tester.view.physicalSize = const Size(920, 414);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ElemProgressStore(prefs);
      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: ElemCourseScreen(grade: 5, store: store, enableSound: false)),
      ));
      await tester.pump();
      await tester.pump();
      final base = find.byKey(const ValueKey('elem-subunit-초5-혼합-02'));
      final nodes = [
        for (final lv in [2, 3, 4]) find.byKey(ValueKey('elem-adv-node-g5-mix-$lv')),
        find.byKey(const ValueKey('elem-unit-exam-node-g5-mix')),
      ];
      for (final n in nodes) {
        expect(n, findsOneWidget);
      }
      // 같은 줄(같은 높이)에서 왼쪽 → 오른쪽 순서.
      final xs = [tester.getCenter(base).dx, for (final n in nodes) tester.getCenter(n).dx];
      expect(xs, [...xs]..sort());
      final ys = {for (final n in nodes) tester.getCenter(n).dy.round()};
      expect(ys.length, 1);
      // 심화가 아직 없는 단원(초4)에는 노드가 없다.
      expect(find.byKey(const ValueKey('elem-adv-node-g4-bignum-2')), findsNothing);
      // 잠긴 Lv 2: 시트에서 개념정리는 볼 수 있고 문제풀이는 막힌다.
      await tester.ensureVisible(nodes[0]);
      await tester.pumpAndSettle();
      await tester.tap(nodes[0]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-adv-level-sheet-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-adv-sheet-locked-2')), findsOneWidget);
      final practice = tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('elem-adv-practice-2')));
      expect(practice.onPressed, isNull);
      final concept = tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('elem-adv-concept-2')));
      expect(concept.onPressed, isNotNull);
      await tester.tap(find.byKey(const ValueKey('elem-adv-sheet-close')));
      await tester.pumpAndSettle();
      // 잠긴 대단원 평가: 난이도 버튼이 막혀 있다.
      await tester.ensureVisible(nodes[3]);
      await tester.pumpAndSettle();
      await tester.tap(nodes[3]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-unit-exam-picker')), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-exam-locked')), findsOneWidget);
      for (final d in ElemExamDifficulty.values) {
        expect(tester.widget<ButtonStyleButton>(find.byKey(ValueKey('elem-exam-pick-${d.id}'))).onPressed, isNull);
      }
      await tester.tap(find.byKey(const ValueKey('elem-exam-picker-close')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('기본 통과 뒤: Lv 2 시트에서 ① 개념정리 ② 문제풀이를 고르고, 대단원 평가 난이도를 고를 수 있다', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final rows = elemAdvancedRows(
        unit: unitG5Mix,
        ladder: g5MixOrderLadder,
        passed: (id) => unitG5Mix.trees.any((t) => t.stages.any((s) => s.id == id)),
        admin: false,
      );
      expect([for (final r in rows) r.locked], [false, true, true]);
      ElemAdvancedEntry? entry;
      ElemExamDifficulty? diff;
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                ElevatedButton(
                  key: const ValueKey('open-lv2'),
                  onPressed: () async {
                    entry = await showElemAdvancedLevelSheet(
                      context: context,
                      unitTitle: unitG5Mix.title,
                      row: rows.first,
                      step: g5MixOrderLadder.step(2)!,
                    );
                  },
                  child: const Text('Lv 2'),
                ),
                ElevatedButton(
                  key: const ValueKey('open-exam'),
                  onPressed: () async {
                    diff = await showElemUnitExamPicker(
                      context: context,
                      unitTitle: unitG5Mix.title,
                      locked: false,
                      rewardBlocked: false,
                      options: [
                        for (final d in ElemExamDifficulty.values) ElemExamOption(difficulty: d, passed: false, claimed: false),
                      ],
                    );
                  },
                  child: const Text('평가'),
                ),
              ],
            ),
          ),
        ),
      ));
      await tester.tap(find.byKey(const ValueKey('open-lv2')));
      await tester.pumpAndSettle();
      expect(find.text('① 개념정리'), findsOneWidget);
      expect(find.text('② 문제풀이'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-adv-practice-2')));
      await tester.pumpAndSettle();
      expect(entry, ElemAdvancedEntry.practice);
      await tester.tap(find.byKey(const ValueKey('open-lv2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('elem-adv-concept-2')));
      await tester.pumpAndSettle();
      expect(entry, ElemAdvancedEntry.concept);
      await tester.tap(find.byKey(const ValueKey('open-exam')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('elem-exam-reward-high')), findsOneWidget);
      expect(find.text('처음 통과하면 별빛 결정 +2'), findsOneWidget);
      expect(find.text('처음 통과하면 별빛 결정 +1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('elem-exam-pick-high')));
      await tester.pumpAndSettle();
      expect(diff, ElemExamDifficulty.high);
      expect(tester.takeException(), isNull);
    });

    testWidgets('연습 화면: 괄호 두 곳을 직접 눌러 넣고 확인하면 실제 계산으로 채점한다', (tester) async {
      tester.view.physicalSize = const Size(920, 414);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ElemProgressStore(prefs);
      final t01 = unitG5Mix.trees.first;
      final step = ElemAdvancedStep(
        level: ElemAdvancedLevel.deep,
        title: '괄호 두 곳',
        summary: '',
        typeTitles: const [],
        seconds: 75,
        gen: (r, i) => g5MixParenItem(r, i % 8),
      );
      final tree = ElemAdvanced.treeFor(t01, step);
      final expected = tree.stages.single.buildSet(Random(4), count: 10);
      expect(expected.every((p) => p is ElemParenProblem), isTrue);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: tree,
            stageIndex: 0,
            random: Random(4),
            store: store,
            enableSound: false,
            questionCount: 10,
            autoAdvance: const Duration(milliseconds: 10),
          ),
        ),
      ));
      await tester.pump();
      for (var k = 0; k < expected.length; k++) {
        final p = expected[k] as ElemParenProblem;
        expect(find.byKey(const ValueKey('elem-paren-picker')), findsOneWidget);
        expect(find.byKey(const ValueKey('elem-key-ok')), findsNothing, reason: '수 자판 대신 괄호 고르기');
        final ok = tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('elem-paren-ok')));
        expect(ok.onPressed, isNull, reason: '괄호를 다 넣기 전에는 확인할 수 없다');
        if (k == 0) {
          // 여는 괄호를 먼저 고르기 전에는 닫는 자리가 막혀 있다. 다시 고르기도 확인.
          await tester.tap(find.byKey(const ValueKey('elem-paren-close-3')), warnIfMissed: false);
          await tester.pump();
          expect(find.text('① 여는 괄호 ( 자리를 눌러요.'), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('elem-paren-open-1')));
          await tester.pump();
          expect(find.text('② 닫는 괄호 ) 자리를 눌러요.'), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('elem-paren-clear')));
          await tester.pump();
        }
        final (o, c) = p.solutions.first;
        await tester.tap(find.byKey(ValueKey('elem-paren-open-$o')));
        await tester.pump();
        await tester.tap(find.byKey(ValueKey('elem-paren-close-$c')));
        await tester.pump();
        expect(find.text('내 식: ${p.submission(o, c)} = ${p.target}?'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('elem-paren-ok')));
        await tester.pump();
        expect(find.text('맞았어요!'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 30));
      }
      for (var k = 0; k < 40; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(store.passed('초5-혼합-01/adv3'), isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('연습 화면: 괄호를 잘못 넣으면 오답 · 정답 괄호식과 계산 순서를 보여 준다', (tester) async {
      tester.view.physicalSize = const Size(920, 414);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final p = ElemParenProblem(
        terms: const [12, 4, 3, 6],
        ops: const ['+', '×', '−'],
        target: 42,
        open: 0,
        close: 1,
        prompt: '식 12 + 4 × 3 − 6에 괄호를 한 쌍 넣어 계산 결과가 42가 되게 하려고 한다.',
        explanation: '(12 + 4) × 3 − 6 = 42예요. 계산 순서: ${ElemParenProblem.steps(const [12, 4, 3, 6], const ['+', '×', '−'], 0, 1)}.',
      );
      final tree = ElemTree(
        id: '초5-혼합-01/adv3',
        title: 't',
        cycle: ElemCycle.foundation,
        achievementCodes: const [],
        summary: '',
        screens: const [],
        stages: [
          ElemStage(id: '초5-혼합-01/adv3', kind: ElemStageKind.applied, title: 'p', seconds: 75, typeId: 'p', gen: (r, i) => p),
        ],
      );
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: tree,
            stageIndex: 0,
            random: Random(1),
            store: ElemProgressStore(prefs),
            enableSound: false,
            questionCount: 10,
          ),
        ),
      ));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('elem-paren-open-1')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('elem-paren-close-2')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('elem-paren-ok')));
      await tester.pump();
      expect(find.textContaining('정답은 (12 + 4) × 3 − 6'), findsOneWidget);
      expect(find.textContaining('① 12 + 4 = 16'), findsOneWidget);
      expect(find.byKey(const ValueKey('elem-next')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('심화 Lv 3 통과 결과 화면에 「별빛 결정 +1 획득!」 배지', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = ElemProgressStore(prefs);
      final container = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(container.dispose);
      final t01 = unitG5Mix.trees.first;
      // 약속 기호(한 번 적용)만 나오는 Lv 3 단계로 한 회를 끝까지 푼다(수 자판).
      final step = ElemAdvancedStep(
        level: ElemAdvancedLevel.deep,
        title: '약속 기호',
        summary: '',
        typeTitles: const [],
        seconds: 75,
        gen: (r, i) => g5MixLv3(r, 4 + i % 2),
      );
      final tree = ElemAdvanced.treeFor(t01, step);
      final expected = tree.stages.single.buildSet(Random(3), count: 10);
      expect(expected.every((p) => !p.isChoice && p.prompt.contains('★')), isTrue);
      bool? gotPassed;
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: ElemPracticeScreen(
            tree: tree,
            stageIndex: 0,
            random: Random(3),
            store: store,
            enableSound: false,
            questionCount: 10,
            autoAdvance: const Duration(milliseconds: 10),
            onRunReward: (ok) async {
              gotPassed = ok;
              final n = await container
                  .read(starlightCrystalControllerProvider.notifier)
                  .claimAdvancedClear(stageId: t01.id, level: 3);
              return n > 0 ? '별빛 결정 +$n 획득!' : null;
            },
          ),
        ),
      ));
      await tester.pump();
      for (final p in expected) {
        for (final ch in p.answer.split('')) {
          await tester.tap(find.byKey(ValueKey('elem-key-$ch')));
          await tester.pump();
        }
        await tester.tap(find.byKey(const ValueKey('elem-key-ok')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
      }
      for (var k = 0; k < 40; k++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(gotPassed, isTrue);
      expect(store.passed('초5-혼합-01/adv3'), isTrue);
      expect(store.passed('초5-혼합-01/compute'), isFalse, reason: '기본 Lv 1 기록은 건드리지 않는다');
      expect(container.read(starlightCrystalControllerProvider).balance, 1);
      expect(find.byKey(const ValueKey('elem-adv-crystal-reward')), findsOneWidget);
      expect(find.text('별빛 결정 +1 획득!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('내 학년 이상 보상 제한(별빛 결정 · 구슬)', () {
    test('학년 번호 · 콘텐츠 학년 · 판정', () {
      expect(GradeRewardPolicy.gradeNumberOf(LearnerGradeChoice.e5), 5);
      expect(GradeRewardPolicy.gradeNumberOf(LearnerGradeChoice.m1), 7);
      expect(GradeRewardPolicy.gradeNumberOf(LearnerGradeChoice.h3), 12);
      expect(GradeRewardPolicy.gradeNumberOf(LearnerGradeChoice.none), isNull);
      expect(GradeRewardPolicy.gradeNumberOf(null), isNull);
      expect(GradeRewardPolicy.contentGradeOfId('초5-혼합-01'), 5);
      expect(GradeRewardPolicy.contentGradeOfId('초5-혼합-01/adv3'), 5);
      expect(GradeRewardPolicy.contentGradeOfId('중2-식-01'), 8);
      expect(GradeRewardPolicy.contentGradeOfId('abc'), isNull);
      expect(isEligibleForGradeReward(5, 7), isFalse);
      expect(isEligibleForGradeReward(5, 5), isTrue);
      expect(isEligibleForGradeReward(7, 5), isTrue);
      expect(isEligibleForGradeReward(5, null), isTrue);
      expect(isEligibleForGradeReward(null, 7), isTrue);
    });

    /// 초5 심화 Lv 3을 통과한 한 회 + 매일학습 3회(구슬 미션)까지 그대로 돌려 본다.
    Future<(int crystals, int orbs, String? note, int study)> clearG5Lv3(Map<String, Object> init) async {
      final (c, prefs) = await _make(init);
      const treeId = '초5-혼합-01';
      final stageId = ElemAdvanced.stageId(treeId, 3);
      final note = await ElemAdvancedRewards.claim(
        prefs: prefs,
        crystals: c.read(starlightCrystalControllerProvider.notifier),
        treeId: treeId,
        level: 3,
        passed: true,
      );
      final day = DateTime(2026, 12, 1, 15);
      for (var i = 0; i < MidDailyMissionRules.studyGoal; i++) {
        await MidMissionRecorder.recordPracticeFinished(
          prefs: prefs,
          treeId: stageId,
          stageId: stageId,
          passed: true,
          wrongPrompts: const [],
          rewardEligible: GradeRewardPolicy.eligibleForId(prefs, stageId),
          now: day,
        );
      }
      final store = MidMissionStore(prefs);
      const dateKey = '2026-12-01';
      final orbs = c.read(horongOrbControllerProvider.notifier);
      final state = MidDailyMissionState(
        dateKey: dateKey,
        studyCount: store.studyCountOn(day),
        wrongTotal: 0,
        reviewDone: false,
        studyRewarded: c.read(horongOrbControllerProvider).hasClaimed(midStudyRewardKey(dateKey)),
        reviewRewarded: false,
      );
      // 매일학습 패널의 지급 규칙과 같다: 3회를 채우면 구슬.
      if (state.studyRewardPending) {
        await orbs.earn(HorongOrbRewards.dailyStudyComplete, reason: 'mid_daily_study', dedupeKey: midStudyRewardKey(dateKey));
      }
      return (
        c.read(starlightCrystalControllerProvider).balance,
        c.read(horongOrbControllerProvider).balance,
        note,
        store.studyCountOn(day),
      );
    }

    test('중1 학생이 초5 심화 Lv 3을 깨도 별빛 결정 · 구슬이 지급되지 않는다', () async {
      final (crystals, orbs, note, study) =
          await clearG5Lv3({StorageKeys.learnerSchoolGrade: LearnerGradeChoice.m1.id});
      expect(crystals, 0);
      expect(orbs, 0);
      expect(study, 0, reason: '아래 학년 콘텐츠는 매일학습(구슬) 횟수에 넣지 않는다');
      expect(note, GradeRewardPolicy.reviewOnlyNote);
    });

    test('초5 학생이 초5 심화 Lv 3을 깨면 정상 지급된다', () async {
      final (crystals, orbs, note, study) =
          await clearG5Lv3({StorageKeys.learnerSchoolGrade: LearnerGradeChoice.e5.id});
      expect(crystals, 1);
      expect(orbs, HorongOrbRewards.dailyStudyComplete);
      expect(study, MidDailyMissionRules.studyGoal);
      expect(note, '별빛 결정 +1 획득!');
    });

    test('학년 미설정 · 학년 없음 · 개발자는 막지 않는다', () async {
      expect((await clearG5Lv3({})).$1, 1);
      expect((await clearG5Lv3({StorageKeys.learnerSchoolGrade: LearnerGradeChoice.none.id})).$1, 1);
      final admin = await clearG5Lv3({
        StorageKeys.learnerSchoolGrade: LearnerGradeChoice.m1.id,
        StorageKeys.googleUserEmail: AdminConfig.googleEmail,
      });
      expect(admin.$3, isNot(GradeRewardPolicy.reviewOnlyNote));
      expect(admin.$4, MidDailyMissionRules.studyGoal);
    });

    testWidgets('심화 노드 · 평가 선택에 복습 전용 안내가 보인다', (tester) async {
      final rows = elemAdvancedRows(
        unit: unitG5Mix,
        ladder: g5MixOrderLadder,
        passed: (_) => true,
        admin: false,
        rewardEligible: false,
      );
      expect(rows.every((r) => r.rewardBlocked), isTrue);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Row(
            children: [for (final r in rows) ElemAdvancedMapNode(unitId: 'g5-mix', row: r, onTap: () {})],
          ),
        ),
      ));
      expect(find.text('복습 전용'), findsNWidgets(3));
      expect(find.byKey(const ValueKey('elem-adv-node-crystal-g5-mix-3')), findsNothing);
    });
  });

  group('4층 능력치 강화·스킬 Lv 4~5: 별빛 파편 + 별빛 결정', () {
    test('비용 규칙: Lv 1~3은 별빛 파편만, Lv 3→4 결정 1개, Lv 4→5 결정 2개', () {
      expect([for (var l = 0; l < 5; l++) LoungeBlockUpgradeRules.crystalCostFor(l)], [0, 0, 0, 1, 2]);
      expect([for (var l = 1; l < 5; l++) LoungeSkillRules.levelUpCrystalCost(l)], [0, 0, 1, 2]);
      expect(LoungeBlockUpgradeRules.costFor(3), 4);
      expect(LoungeSkillRules.levelUpCost(4), 5);
    });

    test('능력치 강화 Lv 3→4는 별빛 결정이 없으면 막히고 아무것도 쓰지 않는다, 있으면 파편과 함께 차감', () async {
      final (c, prefs) = await _make({
        StorageKeys.starlightShardWalletV1: _shards(20),
        StorageKeys.horongOrbWallet: _orbs(9),
        StorageKeys.loungeBlockUpgradesV1: jsonEncode({'combo_boost': 3}),
      });
      final ctl = c.read(loungeBlockUpgradeControllerProvider.notifier);
      expect(await ctl.upgrade(LoungeBlockUpgrade.comboBoost), LoungeBlockUpgradeOutcome.notEnoughCrystals);
      expect(c.read(starlightShardControllerProvider).balance, 20, reason: '별빛 파편도 쓰지 않는다');
      expect(c.read(loungeBlockUpgradeControllerProvider).of(LoungeBlockUpgrade.comboBoost), 3);
      // Lv 0→1 같은 낮은 단계는 별빛 파편만으로 된다.
      expect(await ctl.upgrade(LoungeBlockUpgrade.lantern), LoungeBlockUpgradeOutcome.upgraded);
      expect(c.read(starlightShardControllerProvider).balance, 19);

      await c.read(starlightCrystalControllerProvider.notifier).earn(3, reason: 'test');
      expect(await ctl.upgrade(LoungeBlockUpgrade.comboBoost), LoungeBlockUpgradeOutcome.upgraded);
      expect(c.read(starlightShardControllerProvider).balance, 15);
      expect(c.read(starlightCrystalControllerProvider).balance, 2);
      expect(await ctl.upgrade(LoungeBlockUpgrade.comboBoost), LoungeBlockUpgradeOutcome.upgraded);
      expect(c.read(starlightShardControllerProvider).balance, 10);
      expect(c.read(starlightCrystalControllerProvider).balance, 0);
      expect(c.read(horongOrbControllerProvider).balance, 9, reason: '구슬은 강화에 쓰지 않는다');
      expect(c.read(loungeBlockUpgradeControllerProvider).of(LoungeBlockUpgrade.comboBoost), 5);
      expect(c.read(starlightCrystalControllerProvider).history.first.reason, 'lounge_block_upgrade');
      expect(StarlightCrystalRepository(prefs).load().totalSpent, 3);
    });

    test('별빛 파편이 모자라면 별빛 결정도 쓰지 않는다', () async {
      final (c, _) = await _make({
        StorageKeys.starlightShardWalletV1: _shards(1),
        StorageKeys.horongOrbWallet: _orbs(50),
        StorageKeys.starlightCrystalWalletV1: _crystals(5),
        StorageKeys.loungeBlockUpgradesV1: jsonEncode({'helper': 4}),
      });
      final ctl = c.read(loungeBlockUpgradeControllerProvider.notifier);
      expect(await ctl.upgrade(LoungeBlockUpgrade.helper), LoungeBlockUpgradeOutcome.notEnoughShards);
      expect(c.read(starlightCrystalControllerProvider).balance, 5);
      expect(c.read(starlightShardControllerProvider).balance, 1);
      expect(c.read(horongOrbControllerProvider).balance, 50);
    });

    test('스킬 Lv 3→4 · Lv 4→5도 별빛 결정이 필요하고 구슬은 그대로다', () async {
      final (c, _) = await _make({
        StorageKeys.horongOrbWallet: _orbs(30),
        StorageKeys.starlightShardWalletV1: _shards(30),
        StorageKeys.starlightCrystalWalletV1: _crystals(1),
        StorageKeys.loungeBlockSkillsV1: jsonEncode({
          'levels': {'red': 1, 'blue': 2},
          'equipped': ['red', 'blue'],
        }),
      });
      final ctl = c.read(loungeSkillControllerProvider.notifier);
      expect(await ctl.levelUp(LoungeSkillKind.blue), LoungeSkillOutcome.leveledUp, reason: 'Lv 2→3 별빛 파편만');
      expect(c.read(starlightCrystalControllerProvider).balance, 1);
      expect(c.read(starlightShardControllerProvider).balance, 27);
      expect(c.read(horongOrbControllerProvider).balance, 30, reason: '구슬은 입장 전용');
      expect(await ctl.levelUp(LoungeSkillKind.blue), LoungeSkillOutcome.leveledUp, reason: 'Lv 3→4 파편 4 + 결정 1');
      expect(c.read(starlightCrystalControllerProvider).balance, 0);
      expect(c.read(starlightShardControllerProvider).balance, 23);
      expect(c.read(horongOrbControllerProvider).balance, 30);
      expect(await ctl.levelUp(LoungeSkillKind.blue), LoungeSkillOutcome.notEnoughCrystals);
      expect(c.read(loungeSkillControllerProvider).levelOf(LoungeSkillKind.blue), 4);
      expect(c.read(starlightShardControllerProvider).balance, 23, reason: '결정이 모자라면 파편도 쓰지 않는다');
      expect(c.read(horongOrbControllerProvider).balance, 30);
      // 해금도 별빛 파편만.
      expect(await ctl.unlock(LoungeSkillKind.yellow), LoungeSkillOutcome.unlocked);
      expect(c.read(starlightShardControllerProvider).balance, 20);
      expect(c.read(horongOrbControllerProvider).balance, 30);
    });

    test('개발자 계정은 구슬·별빛 파편·별빛 결정 0개로 Lv 5까지 올린다', () async {
      final (c, _) = await _make({StorageKeys.googleUserEmail: AdminConfig.googleEmail});
      final up = c.read(loungeBlockUpgradeControllerProvider.notifier);
      for (var i = 0; i < 5; i++) {
        expect(await up.upgrade(LoungeBlockUpgrade.gaugeCharge), LoungeBlockUpgradeOutcome.upgraded);
      }
      final sk = c.read(loungeSkillControllerProvider.notifier);
      for (var i = 0; i < 4; i++) {
        expect(await sk.levelUp(LoungeSkillKind.red), LoungeSkillOutcome.leveledUp);
      }
      expect(c.read(loungeSkillControllerProvider).levelOf(LoungeSkillKind.red), 5);
      expect(c.read(starlightCrystalControllerProvider).totalSpent, 0);
      expect(c.read(starlightShardControllerProvider).totalSpent, 0);
      expect(c.read(horongOrbControllerProvider).totalSpent, 0);
    });

    testWidgets('능력치 강화 페이지: 별빛 파편·결정 배지 · Lv 3→4 결정 안내 · 부족 안내창', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        StorageKeys.horongOrbWallet: _orbs(20),
        StorageKeys.starlightShardWalletV1: _shards(12),
        StorageKeys.starlightCrystalWalletV1: _crystals(0),
        StorageKeys.loungeBlockUpgradesV1: jsonEncode({'stone_delay': 3}),
        StorageKeys.loungeBlockSkillsV1: jsonEncode({
          'levels': {'red': 3},
          'equipped': ['red'],
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          loungeBlockRemoteRankingProvider.overrideWithValue(null),
          loungeBlockSignedInUidProvider.overrideWithValue(null),
        ],
        child: const MaterialApp(home: LoungeTileUpgradeScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-tile-crystal-badge')), findsOneWidget);
      expect(find.text('별빛 결정 0'), findsOneWidget);
      expect(find.text('별빛 파편 12'), findsOneWidget);
      expect(find.text('호롱의 구슬 20'), findsNothing, reason: '구슬은 플레이 입장 전용 — 강화 화면에는 없다');
      expect(find.byKey(const ValueKey('lounge-upgrade-crystal-stone_delay')), findsOneWidget);
      expect(find.byKey(const ValueKey('lounge-upgrade-crystal-combo_boost')), findsNothing, reason: 'Lv 0은 별빛 파편만');
      expect(find.text('별빛 파편 4개 + 별빛 결정 1개'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('lounge-upgrade-crystal-stone_delay'))).data,
        contains(StarlightCrystalCosts.shortHint),
      );
      await tester.tap(find.byKey(const ValueKey('lounge-upgrade-buy-stone_delay')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lounge-crystal-short-dialog')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lounge-crystal-short-ok')));
      await tester.pumpAndSettle();
      expect(HorongOrbRepository(prefs).load().balance, 20);
      expect(StarlightShardRepository(prefs).load().balance, 12, reason: '결정이 모자라면 파편도 쓰지 않는다');

      await tester.tap(find.byKey(const ValueKey('lounge-tile-tab-skills')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('lounge-skill-crystal-red')));
      expect(find.byKey(const ValueKey('lounge-skill-crystal-red')), findsOneWidget);
      expect(find.text('강화 · 별빛 파편 4개 + 결정 1개'), findsOneWidget);
      expect(find.text('호롱의 구슬 20'), findsNothing, reason: '스킬 탭에서도 구슬 배지는 없다');
      expect(find.byKey(const ValueKey('lounge-tile-shard-badge')), findsOneWidget);
      expect(find.byKey(const ValueKey('lounge-tile-orb-badge')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
