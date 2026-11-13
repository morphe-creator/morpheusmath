import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_radical_expr_bank.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';

String _norm(String s) => s.replaceAll('-', '−');

List<String> _opts(MathProblem p) {
  final out = <String>[];
  for (final line in p.question.split('\n')) {
    final m = RegExp(r'^([1-4])\. (.*)$').firstMatch(line);
    if (m != null) out.add(m.group(2)!);
  }
  return out;
}

bool _isMc(MathProblem p) => _opts(p).length == 4;

String _chosen(MathProblem p) => _opts(p)[int.parse(p.answer) - 1];

/// √( … ) 안쪽 문자열을 괄호 깊이로 모두 뽑는다.
List<String> _radicands(String s) {
  final res = <String>[];
  var i = 0;
  while (true) {
    final at = s.indexOf('√(', i);
    if (at < 0) break;
    var depth = 0;
    var j = at + 1;
    for (; j < s.length; j++) {
      if (s[j] == '(') depth++;
      if (s[j] == ')') {
        depth--;
        if (depth == 0) break;
      }
    }
    res.add(s.substring(at + 2, j));
    i = at + 2;
  }
  return res;
}

bool _isIrrational(String e) => _radicands(e).any((r) => r.contains('x'));

int _sq(int n) {
  final r = sqrt(n).round();
  expect(r * r, n, reason: '$n 은 완전제곱수여야 함');
  return r;
}

/// 값 비교용 작은 계산기: √(n), √(k²), √((−k)²), (√(n))², −앞붙임.
int _value(String e) {
  var s = e;
  var sign = 1;
  if (s.startsWith('−')) {
    sign = -1;
    s = s.substring(1);
  }
  RegExpMatch? m;
  if ((m = RegExp(r'^√\((\d+)\)$').firstMatch(s)) != null) {
    return sign * _sq(int.parse(m!.group(1)!));
  }
  if ((m = RegExp(r'^√\((\d+)²\)$').firstMatch(s)) != null) {
    return sign * int.parse(m!.group(1)!);
  }
  if ((m = RegExp(r'^√\(\(−(\d+)\)²\)$').firstMatch(s)) != null) {
    return sign * int.parse(m!.group(1)!);
  }
  if ((m = RegExp(r'^\(√\((\d+)\)\)²$').firstMatch(s)) != null) {
    return sign * int.parse(m!.group(1)!);
  }
  fail('모르는 식: $e');
}

void _verify(MathProblem p) {
  final q = _norm(p.question);
  final stem = q.split('\n').first;
  final ans = p.answer;
  RegExpMatch? m;

  if (stem == '다음 중 무리식인 것은?' || stem == '다음 보기 중 무리식인 것을 고르시오.') {
    final o = _opts(p);
    expect(o.where(_isIrrational).length, 1, reason: q);
    expect(_isIrrational(_chosen(p)), isTrue, reason: q);
    return;
  }
  if (stem == '다음 중 무리식이 아닌 것은?' || stem == '다음 보기 중 무리식이 아닌 것을 고르시오.') {
    final o = _opts(p);
    expect(o.where((e) => !_isIrrational(e)).length, 1, reason: q);
    expect(_isIrrational(_chosen(p)), isFalse, reason: q);
    return;
  }
  if ((m = RegExp(r'^다음 다섯 식 중 (무리식|유리식\(다항식 포함\))은 모두 몇 개인지').firstMatch(stem)) !=
      null) {
    final items = [
      for (final l in q.split('\n').skip(1)) l.substring(2),
    ];
    expect(items.length, 5, reason: q);
    final irr = items.where(_isIrrational).length;
    final want = m!.group(1) == '무리식' ? irr : 5 - irr;
    expect(int.parse(ans), want, reason: q);
    return;
  }
  if ((m = RegExp(r'^√\((\d+)\)x에 대한 설명').firstMatch(stem)) != null) {
    expect(_chosen(p), contains('일차식이며 무리식이 아니다'), reason: q);
    return;
  }
  if ((m = RegExp(r'^√\((\d+)x\)에 대한 설명').firstMatch(stem)) != null) {
    expect(_chosen(p), '근호 안에 x가 있으므로 무리식이다.', reason: q);
    return;
  }
  if ((m = RegExp(r'^(\d*)√\(x([−+])(\d+)\)의 값이 실수가 되도록 하는 x의 값의 범위는').firstMatch(stem)) !=
      null) {
    final pp = int.parse(m!.group(3)!);
    final b = m.group(2) == '−' ? pp : -pp;
    final want = 'x≥${b < 0 ? '−${-b}' : '$b'}';
    expect(_chosen(p), want, reason: q);
    return;
  }
  if ((m = RegExp(r'^√\(x([−+])(\d+)\)의 값이 실수가 되도록 하는 정수 x 중에서 가장 작은').firstMatch(stem)) !=
      null) {
    final pp = int.parse(m!.group(2)!);
    expect(int.parse(ans), m.group(1) == '−' ? pp : -pp, reason: q);
    return;
  }
  if ((m = RegExp(r'^y=(\d+)√\(x\+(\d+)\)의 값이 실수가 되는 x 중에서, −(\d+) 이상 (\d+) 이하').firstMatch(stem)) !=
      null) {
    final pp = int.parse(m!.group(2)!);
    final lo = -int.parse(m.group(3)!);
    final hi = int.parse(m.group(4)!);
    var c = 0;
    for (var x = lo; x <= hi; x++) {
      if (x + pp >= 0) c++;
    }
    expect(int.parse(ans), c, reason: q);
    return;
  }
  if ((m = RegExp(r'^다음 중 √\(x−(\d+)\)의 값이 실수가 되지 않도록').firstMatch(stem)) != null) {
    final pp = int.parse(m!.group(1)!);
    final vals = _opts(p).map((e) => int.parse(e.replaceAll('−', '-'))).toList();
    expect(vals.where((x) => x - pp < 0).length, 1, reason: q);
    expect(int.parse(_chosen(p).replaceAll('−', '-')) - pp < 0, isTrue, reason: q);
    return;
  }
  if ((m = RegExp(r'^√\((x[−+]\d+)\)의 값이 실수가 되기 위한 조건은').firstMatch(stem)) != null) {
    expect(_chosen(p), '${m!.group(1)}≥0', reason: q);
    return;
  }
  if ((m = RegExp(r'^x=(\d+)일 때 √\(x([−+])(\d+)\)의 값').firstMatch(stem)) != null) {
    final x = int.parse(m!.group(1)!);
    final pp = int.parse(m.group(3)!);
    final inside = m.group(2) == '−' ? x - pp : x + pp;
    expect(inside >= 0, isTrue);
    expect(int.parse(ans), _sq(inside), reason: q);
    return;
  }
  if ((m = RegExp(r'^x=(\d+)일 때 √\(x−(\d+)\)\+√\(x\+(\d+)\)의 값').firstMatch(stem)) != null) {
    final x = int.parse(m!.group(1)!);
    final a = int.parse(m.group(2)!);
    final b = int.parse(m.group(3)!);
    expect(int.parse(ans), _sq(x - a) + _sq(x + b), reason: q);
    return;
  }
  if (stem == '다음 중 값이 나머지 셋과 다른 것은?') {
    final vals = _opts(p).map(_value).toList();
    final chosen = vals[int.parse(p.answer) - 1];
    expect(vals.where((v) => v == chosen).length, 1, reason: q);
    expect(vals.where((v) => v != chosen).toSet().length, 1, reason: q);
    return;
  }
  if ((m = RegExp(r'^([xa])<0일 때, √\(\1²\)과 항상 같은 것은').firstMatch(stem)) != null) {
    expect(_chosen(p), '−${m!.group(1)}', reason: q);
    return;
  }
  if ((m = RegExp(r'^√\((\d+)²\)\+√\(\(−(\d+)\)²\)−\(√\((\d+)\)\)²의 값').firstMatch(stem)) !=
      null) {
    final a = int.parse(m!.group(1)!);
    final b = int.parse(m.group(2)!);
    final c = int.parse(m.group(3)!);
    expect(int.parse(ans), a + b - c, reason: q);
    return;
  }
  if (stem == '다음 중 옳은 것은?') {
    final truth = <bool>[];
    for (final o in _opts(p)) {
      final t = RegExp(r'^√\((\d+)\)=(±)?(−)?(\d+)$').firstMatch(o);
      final u = RegExp(r'^√\(\(−(\d+)\)²\)=(−)?(\d+)$').firstMatch(o);
      if (t != null) {
        final n = int.parse(t.group(1)!);
        final v = int.parse(t.group(4)!);
        truth.add(t.group(2) == null && t.group(3) == null && v * v == n);
      } else if (u != null) {
        final k = int.parse(u.group(1)!);
        truth.add(u.group(2) == null && int.parse(u.group(3)!) == k);
      } else {
        fail('모르는 보기: $o');
      }
    }
    expect(truth.where((e) => e).length, 1, reason: q);
    expect(truth[int.parse(p.answer) - 1], isTrue, reason: q);
    return;
  }
  fail('검증 규칙이 없는 문제: $q');
}

void _commonChecks(List<MathProblem> ps, {required int count}) {
  expect(ps.length, count);
  expect(ps.map((p) => p.question).toSet().length, count, reason: '문제가 서로 달라야 함');
  for (final p in ps) {
    expect(p.question.contains('=='), isFalse);
    expect(p.explanation.trim(), isNotEmpty);
    expect(DualPaneText.tryParse(p.explanation), isNotNull);
    final all = '${p.question}\n${p.explanation}';
    expect(RegExp(r'[013678](를|가|는)').hasMatch(all), isFalse, reason: all);
    expect(RegExp(r'[2459]을').hasMatch(all), isFalse, reason: all);
    expect(RegExp(r'\d-\d').hasMatch(all), isFalse, reason: '하이픈 수식: $all');
    if (_isMc(p)) {
      final o = _opts(p);
      expect(o.toSet().length, 4, reason: p.question);
      final a = int.parse(p.answer);
      expect(a >= 1 && a <= 4, isTrue);
      expect(p.question.contains('(답: 번호 1~4)'), isTrue);
    }
    _verify(p);
  }
  // 정답 번호 분포: 4문제마다 1~4가 한 번씩.
  final mcs = ps.where(_isMc).toList();
  final tally = List<int>.filled(4, 0);
  for (final p in mcs) {
    tally[int.parse(p.answer) - 1]++;
  }
  final lo = mcs.length ~/ 4;
  final hi = (mcs.length + 3) ~/ 4;
  for (final t in tally) {
    expect(t >= lo && t <= hi, isTrue, reason: '정답 위치 쏠림 $tally');
  }
}

void main() {
  test('H-FN-12 유형 3개가 등록되어 있다', () {
    final ts = quadraticProblemTypesFor('H-FN-12');
    expect(ts.map((t) => t.id).toList(), HighRadicalExprBank.allTypeIds);
  });

  test('selectedTypeIds', () {
    expect(HighRadicalExprBank.selectedTypeIds(null), HighRadicalExprBank.allTypeIds);
    expect(HighRadicalExprBank.selectedTypeIds(''), HighRadicalExprBank.allTypeIds);
    expect(HighRadicalExprBank.selectedTypeIds('rad_domain'), ['rad_domain']);
    expect(HighRadicalExprBank.selectedTypeIds('rad_value,rad_identify'), [
      'rad_identify',
      'rad_value',
    ]);
  });

  for (final type in <String?>[...HighRadicalExprBank.allTypeIds, null]) {
    test('유형 ${type ?? '전체'}: 여러 시드에서 정답이 독립 검증과 일치', () {
      for (var seed = 0; seed < 120; seed++) {
        final ps = HighRadicalExprBank.round(
          count: 12,
          typeId: type,
          random: Random(seed),
        );
        _commonChecks(ps, count: 12);
        if (type == 'rad_domain') {
          for (final p in ps) {
            expect(p.question.contains('실수'), isTrue, reason: p.question);
          }
        }
        if (type == 'rad_value') {
          for (final p in ps) {
            expect(p.question.contains('실수가'), isFalse, reason: p.question);
            expect(p.question.contains('무리식'), isFalse, reason: p.question);
          }
        }
        if (type == 'rad_identify') {
          for (final p in ps) {
            expect(p.question.contains('실수가'), isFalse, reason: p.question);
          }
        }
        if (type == null) {
          expect(ps.where((p) => p.question.contains('실수가')).length >= 3, isTrue);
          expect(ps.where((p) => p.question.contains('무리식')).length >= 3, isTrue);
        }
      }
    });
  }

  test('유형 2개 선택 시 두 유형만 나온다', () {
    final ps = HighRadicalExprBank.round(
      count: 12,
      typeId: 'rad_domain,rad_value',
      random: Random(3),
    );
    for (final p in ps) {
      expect(p.question.contains('무리식'), isFalse, reason: p.question);
    }
    _commonChecks(ps, count: 12);
  });

  test('큰 회차(30문제)도 중복 없이 만들어진다', () {
    for (var seed = 0; seed < 20; seed++) {
      final ps = HighRadicalExprBank.round(count: 30, random: Random(seed));
      _commonChecks(ps, count: 30);
    }
  });
}
