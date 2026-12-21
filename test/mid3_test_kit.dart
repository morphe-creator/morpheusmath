// 중3 검증 도구: 화면 글의 수식을 직접 읽어 값을 계산한다(생성기 코드를 쓰지 않는다).
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

Iterable<(ElemStage, ElemProblem)> unit9(String unitId, int seeds) sync* {
  final u = ElemCourses.forGrade(9)!.units.firstWhere((u) => u.id == unitId);
  for (final t in u.allTrees) {
    for (final s in t.stages) {
      for (var seed = 0; seed < seeds; seed++) {
        for (final p in s.buildSet(Random(seed * 13 + 5), count: 30)) {
          yield (s, p);
        }
      }
    }
  }
}

/// 화면 수식 계산기: 수, π, 문자(env), √{…}, {분자/분모}, ^{n}, ×, ÷, +, −, 괄호, 곱셈 기호 생략.
class Calc {
  Calc(String src, [this.env = const {}]) : s = src.replaceAll(' ', '').replaceAll('-', '−');
  final String s;
  final Map<String, double> env;
  var i = 0;

  static double eval(String src, [Map<String, double> env = const {}]) {
    final c = Calc(src, env);
    final v = c._expr();
    if (c.i != c.s.length) throw FormatException('남은 글: ${c.s.substring(c.i)} ($src)');
    return v;
  }

  String? get _ch => i < s.length ? s[i] : null;

  double _expr() {
    var v = _term();
    while (_ch == '+' || _ch == '−') {
      final op = _ch;
      i++;
      final t = _term();
      v = op == '+' ? v + t : v - t;
    }
    return v;
  }

  bool _startsFactor() {
    final c = _ch;
    if (c == null) return false;
    return RegExp(r'[0-9.√{(πA-Za-z□]').hasMatch(c);
  }

  double _term() {
    var v = _unary();
    while (true) {
      if (_ch == '×') {
        i++;
        v *= _unary();
      } else if (_ch == '÷') {
        i++;
        v /= _unary();
      } else if (_startsFactor()) {
        v *= _power();
      } else {
        return v;
      }
    }
  }

  double _unary() {
    if (_ch == '−') {
      i++;
      return -_unary();
    }
    if (_ch == '+') {
      i++;
      return _unary();
    }
    return _power();
  }

  double _power() {
    var v = _primary();
    while (_ch == '^') {
      i++;
      if (_ch == '{') {
        i++;
        final e = _expr();
        if (_ch != '}') throw const FormatException('^{ 닫힘 없음');
        i++;
        v = pow(v, e).toDouble();
      } else {
        final m = RegExp(r'\d+').matchAsPrefix(s, i)!;
        i = m.end;
        v = pow(v, int.parse(m[0]!)).toDouble();
      }
    }
    return v;
  }

  double _primary() {
    final c = _ch;
    if (c == null) throw FormatException('끝: $s');
    if (c == '√') {
      i++;
      if (_ch != '{') throw FormatException('√ 뒤에 { 없음: $s');
      i++;
      final v = _expr();
      if (_ch != '}') throw FormatException('√{ 닫힘 없음: $s');
      i++;
      if (v < -1e-12) throw FormatException('근호 안이 음수: $s');
      return sqrt(max(0, v));
    }
    if (c == '{') {
      i++;
      final n = _expr();
      if (_ch != '/') throw FormatException('분수 / 없음: $s');
      i++;
      final d = _expr();
      if (_ch != '}') throw FormatException('분수 닫힘 없음: $s');
      i++;
      return n / d;
    }
    if (c == '(') {
      i++;
      final v = _expr();
      if (_ch != ')') throw FormatException(') 없음: $s');
      i++;
      return v;
    }
    if (c == 'π') {
      i++;
      return pi;
    }
    final m = RegExp(r'\d+(\.\d+)?').matchAsPrefix(s, i);
    if (m != null) {
      i = m.end;
      return double.parse(m[0]!);
    }
    if (env.containsKey(c)) {
      i++;
      return env[c]!;
    }
    throw FormatException('모르는 글자 $c: $s');
  }
}

bool near(double a, double b) => (a - b).abs() < 1e-7 * (1 + a.abs());

/// 분모 200 이하의 분수로 딱 맞으면 유리수로 본다.
bool isRationalValue(double v) {
  for (var q = 1; q <= 200; q++) {
    if ((v * q - (v * q).round()).abs() < 1e-8) return true;
  }
  return false;
}

bool isIntValue(double v) => (v - v.round()).abs() < 1e-9;

/// n 의 제곱인수가 없는지.
bool squareFree(int n) {
  for (var p = 2; p * p <= n; p++) {
    if (n % (p * p) == 0) return false;
  }
  return true;
}

/// 근호 안이 모두 가장 작은 자연수인지(근호 안이 수일 때만), 분모에 근호가 없는지.
String? simplestForm(String a) {
  for (final m in RegExp(r'√\{(\d+)\}').allMatches(a)) {
    final n = int.parse(m[1]!);
    if (n < 2 || !squareFree(n)) return '근호 안 $n';
  }
  if (RegExp(r'/[^{}]*√').hasMatch(a)) return '분모에 근호';
  if (RegExp(r'(^|[^\d])1√').hasMatch(a)) return '계수 1';
  return null;
}

double ev(String e, [Map<String, double> env = const {}]) => Calc.eval(e, env);

int _isq(int n) {
  var s = sqrt(n).floor();
  while (s * s > n) {
    s--;
  }
  while ((s + 1) * (s + 1) <= n) {
    s++;
  }
  return s;
}

bool _sq(int n) => n >= 0 && _isq(n) * _isq(n) == n;

/// 정답을 화면 글만으로 다시 구해 맞는지 본다. 틀리면 까닭, 맞으면 null.
/// 고르기는 정답 하나만 조건에 맞는지(나머지 보기는 틀린지)도 본다.
String? verify3(ElemProblem p) {
  final q = p.prompt;
  final a = RegExp(r'^[-−]?\d+/\d+$').hasMatch(p.answer) ? '{${p.answer.replaceAll('-', '−')}}' : p.answer;
  final ch = p.choices;
  RegExpMatch? m;
  String? same(double want) {
    if (ch == null) return near(ev(a), want) ? null : '값 ${ev(a)} ≠ $want';
    final ok = [for (final c in ch) if (near(ev(c), want)) c];
    if (ok.length != 1 || ok.single != a) return '맞는 보기 $ok';
    return null;
  }

  String? pickBy(bool Function(String c) good) {
    final ok = [for (final c in ch!) if (good(c)) c];
    if (ok.length != 1 || ok.single != a) return '맞는 보기 $ok';
    return null;
  }

  // □ 가 든 식: 정답을 넣어 양쪽 값이 같은지.
  if ((m = RegExp(r'^(.+) = (.+)일 때, □ 안에 알맞은 수는\?$').firstMatch(q)) != null) {
    final l2 = m![1]!.replaceAll('□', '($a)'), r2 = m[2]!.replaceAll('□', '($a)');
    return near(ev(l2), ev(r2)) ? null : '□ = $a 대입 실패';
  }
  if ((m = RegExp(r'^(.+) = (−?\d*)k√\{(\d+)\}일 때, k의 값은\?$').firstMatch(q)) != null) {
    return near(ev(m![1]!), double.parse(a) * sqrt(int.parse(m[3]!))) ? null : 'k 틀림';
  }
  // 문자 조건이 붙은 식.
  final env = <String, double>{};
  var body = q;
  if ((m = RegExp(r'^(\d+) < x < (\d+)일 때, (.+)$').firstMatch(q)) != null) {
    env['x'] = (int.parse(m![1]!) + int.parse(m[2]!)) / 2 + 0.13;
    body = m[3]!;
  } else if ((m = RegExp(r'^x ([<>]) (\d+)일 때, (.+)$').firstMatch(q)) != null) {
    env['x'] = int.parse(m![2]!) + (m[1] == '<' ? -1.37 : 1.37);
    body = m[3]!;
  } else if ((m = RegExp(r'^x = −(\d+)일 때, (.+)$').firstMatch(q)) != null) {
    env['x'] = -double.parse(m![1]!);
    body = m[2]!;
  } else if ((m = RegExp(r'^([abx]) ([<>]) 0일 때, (.+)$').firstMatch(q)) != null) {
    env[m![1]!] = m[2] == '>' ? 2.71 : -2.71;
    body = m[3]!;
  }
  if ((m = RegExp(r'^(.+?)[을를] a√\{b\} 꼴로 나타내면\? \(b는 가장 작은 자연수\)$').firstMatch(q)) != null) {
    return same(ev(m![1]!));
  }
  // 제곱근의 뜻.
  if ((m = RegExp(r'^x\^\{2\} = (\d+)[을를] 만족하는 x 중에서 양수는\?$').firstMatch(q)) != null) {
    return near(ev(a) * ev(a), double.parse(m![1]!)) && ev(a) > 0 ? null : '양의 제곱근 아님';
  }
  if ((m = RegExp(r'^(\d+)의 양의 제곱근을 근호를 사용하여 나타내면\?$').firstMatch(q)) != null) {
    return a == '√{${m![1]}}' ? null : '표기';
  }
  if ((m = RegExp(r'^(\d+)의 (?:제곱근은|두 제곱근을 모두 나타낸 것은)\?$').firstMatch(q)) != null) {
    final n = int.parse(m![1]!);
    final want = _sq(n) ? '±${_isq(n)}' : '±√{$n}';
    if (a != want) return '제곱근 $want';
    if (ch == null) return null;
    return pickBy((c) {
      final pair = RegExp(r'^±(?:√\{(\d+)\}|(\d+))$').firstMatch(c);
      if (pair == null) return false;
      if (pair[1] case final radicand?) return int.parse(radicand) == n;
      final magnitude = int.parse(pair[2]!);
      return magnitude * magnitude == n;
    });
  }
  if ((m = RegExp(r'^제곱하여 (\d+)[이가] 되는 수 중에서 음수는\?$').firstMatch(q)) != null) {
    return pickBy((c) => !c.contains('±') && ev(c) < 0 && near(ev(c) * ev(c), double.parse(m![1]!)));
  }
  if ((m = RegExp(r'^제곱근 (\d+)의 값은\?$').firstMatch(q)) != null) {
    return near(ev(a), sqrt(double.parse(m![1]!))) ? null : '제곱근 n';
  }
  // 유리수 · 무리수.
  if (q == '다음 중 무리수는?') return pickBy((c) => !isRationalValue(ev(c)));
  if (q == '다음 중 유리수는?') return pickBy((c) => isRationalValue(ev(c)));
  if (q == '다음 중 정수가 아닌 유리수는?') return pickBy((c) => isRationalValue(ev(c)) && !isIntValue(ev(c)));
  if ((m = RegExp(r'^다음 수 중에서 (무리수|정수)는 모두 몇 개일까요\?\n(.+)$').firstMatch(q)) != null) {
    final items = m![2]!.split(',  ');
    if (items.length != 5) return '보기 수 ${items.length}';
    final n = items.where((c) => m![1] == '무리수' ? !isRationalValue(ev(c)) : isIntValue(ev(c))).length;
    return a == '$n' ? null : '개수 $n';
  }
  if ((m = RegExp(r'^√\{(\d+)\}[은는] 유리수일까요, 무리수일까요\?$').firstMatch(q)) != null) {
    return a == (_sq(int.parse(m![1]!)) ? '유리수' : '무리수') ? null : '분류';
  }
  if ((m = RegExp(r'^1부터 (\d+)까지의 자연수 x 중에서 √\{x\}가 (무리수|자연수)가 되는 x는 모두 몇 개일까요\?$').firstMatch(q)) != null) {
    final n = int.parse(m![1]!);
    final c = [for (var x = 1; x <= n; x++) x].where((x) => m![2] == '무리수' ? !_sq(x) : _sq(x)).length;
    return a == '$c' ? null : '개수 $c';
  }
  if ((m = RegExp(r'^√\{(\d+)\}보다 작은 자연수 중에서 가장 큰 수는\?$').firstMatch(q)) != null) {
    final n = int.parse(m![1]!);
    var best = 0;
    for (var x = 1; x * x < n; x++) {
      best = x;
    }
    return a == '$best' ? null : '정수 부분 $best';
  }
  // 대소.
  if ((m = RegExp(r'^다음 수를 (작은|큰) 수부터 차례대로 나열한 것은\?\n(.+)$').firstMatch(q)) != null) {
    final ascending = m![1] == '작은';
    final listed = m[2]!.split(', ').map((e) => e.trim()).toSet();
    return pickBy((c) {
      final parts = c.split(' → ').map((e) => e.trim()).toList();
      if (parts.length != listed.length || parts.toSet().length != listed.length || !listed.containsAll(parts)) return false;
      for (var i = 1; i < parts.length; i++) {
        if (ascending ? ev(parts[i - 1]) >= ev(parts[i]) : ev(parts[i - 1]) <= ev(parts[i])) return false;
      }
      return true;
    });
  }
  if ((m = RegExp(r'^(.+) 중에서 (\d+)번째로 큰 수는\?$').firstMatch(q)) != null) {
    final listed = m![1]!.split(', ').map((e) => e.trim()).toList();
    final rank = int.parse(m[2]!);
    final sorted = [...listed]..sort((x, y) => ev(y).compareTo(ev(x)));
    if (sorted.map(ev).toSet().length != sorted.length) return '같은 값';
    if (ch == null || ch.toSet().length != listed.length || !ch.toSet().containsAll(listed)) return '보기와 글이 다름 $listed $ch';
    return a == sorted[rank - 1] ? null : '$rank번째 큰 수 ${sorted[rank - 1]}';
  }
  if ((m = RegExp(r'^(.+) 중에서 (더 큰|더 작은|가장 큰|가장 작은) 수는\?$').firstMatch(q)) != null) {
    final big = m![2]!.endsWith('큰');
    final vals = [for (final c in ch!) ev(c)];
    final best = big ? vals.reduce(max) : vals.reduce(min);
    if (vals.where((v) => near(v, best)).length != 1) return '같은 값';
    // 글에 나온 수와 보기가 같은지.
    final listed = m[1]!.replaceAll(RegExp(r'[와과] '), ', ').split(', ').map((e) => e.trim()).toSet();
    if (!listed.containsAll(ch.toSet()) || listed.length != ch.length) return '보기와 글이 다름 $listed $ch';
    return near(ev(a), best) ? null : '대소';
  }
  if ((m = RegExp(r'^√\{(\d+)\}보다 크고 √\{(\d+)\}보다 작은 자연수 x는 모두 몇 개일까요\?$').firstMatch(q)) != null) {
    final lo = sqrt(int.parse(m![1]!)), hi = sqrt(int.parse(m[2]!));
    final c = [for (var x = 1; x < 30; x++) x].where((x) => x > lo + 1e-12 && x < hi - 1e-12).length;
    return a == '$c' ? null : '개수 $c';
  }
  if ((m = RegExp(r'^√\{(\d+)\}에 가장 가까운 자연수는\?$').firstMatch(q)) != null) {
    final v = sqrt(int.parse(m![1]!));
    final best = [for (var x = 1; x < 30; x++) x].reduce((x, y) => (x - v).abs() <= (y - v).abs() ? x : y);
    return a == '$best' ? null : '가까운 수 $best';
  }
  // 응용: 자연수가 되는 x.
  if ((m = RegExp(r'^√\{(\d+)x\}[이가] 자연수가 되도록 하는 가장 작은 자연수 x는\?$').firstMatch(q)) != null) {
    final k = int.parse(m![1]!);
    final x = [for (var x = 1; x < 1000; x++) x].firstWhere((x) => _sq(k * x));
    return a == '$x' ? null : 'x $x';
  }
  if ((m = RegExp(r'^√\{\{(\d+)/x\}\}[이가] 자연수가 되도록 하는 가장 작은 자연수 x는\?$').firstMatch(q)) != null) {
    final k = int.parse(m![1]!);
    final x = [for (var x = 1; x <= k; x++) x].firstWhere((x) => k % x == 0 && _sq(k ~/ x));
    return a == '$x' ? null : 'x $x';
  }
  if ((m = RegExp(r'^√\{(\d+) − x\}[이가] 자연수가 되도록 하는 자연수 x는 모두 몇 개일까요\?$').firstMatch(q)) != null) {
    final k = int.parse(m![1]!);
    final c = [for (var x = 1; x < k; x++) x].where((x) => _sq(k - x)).length;
    return a == '$c' ? null : '개수 $c';
  }
  if ((m = RegExp(r'^√\{x \+ (\d+)\}[이가] 자연수가 되도록 하는 가장 작은 자연수 x는\?$').firstMatch(q)) != null) {
    final k = int.parse(m![1]!);
    final x = [for (var x = 1; x < 1000; x++) x].firstWhere((x) => _sq(x + k));
    return a == '$x' ? null : 'x $x';
  }
  if ((m = RegExp(r'^√\{(\d+) − x\}[이가] 가장 큰 자연수가 되도록 하는 자연수 x는\?$').firstMatch(q)) != null) {
    final k = int.parse(m![1]!);
    final x = [for (var x = 1; x < k; x++) x].firstWhere((x) => _sq(k - x));
    return a == '$x' ? null : 'x $x';
  }
  if ((m = RegExp(r'^√\{(\d+)n\}이 자연수가 되도록 하는 두 자리 자연수 n(은 모두 몇 개일까요|을 모두 더하면)\?$').firstMatch(q)) != null) {
    final k = int.parse(m![1]!);
    final ns = [for (var n = 10; n <= 99; n++) if (_sq(k * n)) n];
    final want = m[2]!.contains('개') ? ns.length : ns.fold<int>(0, (s, n) => s + n);
    return a == '$want' ? null : '답 $want';
  }
  if ((m = RegExp(r'^(.+)[이가] 유리수가 되도록 하는 유리수 a의 값은\?$').firstMatch(q)) != null) {
    final e = m![1]!;
    final good = isRationalValue(ev(e, {'a': double.parse(a.replaceAll('−', '-'))}));
    final bad = isRationalValue(ev(e, {'a': double.parse(a.replaceAll('−', '-')) + 1}));
    return good && !bad ? null : '유리수 조건';
  }
  if ((m = RegExp(r'^√\{(\d+)\} = a√\{(\d+)\}, √\{(\d+)\} = b√\{(\d+)\}일 때, (a \+ b|ab)의 값은\?$').firstMatch(q)) != null) {
    final x = sqrt(int.parse(m![1]!) / int.parse(m[2]!)), y = sqrt(int.parse(m[3]!) / int.parse(m[4]!));
    return near(ev(a), m[5] == 'ab' ? x * y : x + y) ? null : 'a, b';
  }
  // 도형.
  if ((m = RegExp(r'^∠C = 90°인 직각삼각형 ABC에서 BC = (\d+) cm, AC = (\d+) cm일 때, AB의 길이는').firstMatch(q)) != null) {
    return near(ev(a), sqrt(pow(int.parse(m![1]!), 2) + pow(int.parse(m[2]!), 2))) ? null : '빗변';
  }
  if ((m = RegExp(r'^∠C = 90°인 직각삼각형 ABC에서 AB = (\d+) cm, BC = (\d+) cm일 때, AC의 길이는').firstMatch(q)) != null) {
    return near(ev(a), sqrt(pow(int.parse(m![1]!), 2) - pow(int.parse(m[2]!), 2))) ? null : '직각변';
  }
  if ((m = RegExp(r'^한 변의 길이가 (\d+) cm인 정사각형 ABCD의 대각선 AC의 길이는').firstMatch(q)) != null) {
    return near(ev(a), int.parse(m![1]!) * sqrt2) ? null : '대각선';
  }
  if ((m = RegExp(r'^한 변의 길이가 (\d+) cm인 정삼각형 ABC의 (높이 AH|넓이)는').firstMatch(q)) != null) {
    final s = int.parse(m![1]!);
    final h = sqrt(s * s - s * s / 4);
    return near(ev(a), m[2] == '넓이' ? s * h / 2 : h) ? null : '정삼각형';
  }
  if ((m = RegExp(r'^가로, 세로, 높이가 각각 (\d+) cm, (\d+) cm, (\d+) cm인 직육면체의 (대각선 AG|겉면)').firstMatch(q)) != null) {
    final x = int.parse(m![1]!), y = int.parse(m[2]!), z = int.parse(m[3]!);
    final want = m[4]!.startsWith('대각선') ? sqrt(x * x + y * y + z * z) : sqrt((x + y) * (x + y) + z * z);
    return near(ev(a), want) ? null : '직육면체';
  }
  if ((m = RegExp(r'^밑면의 반지름의 길이가 (\d+) cm, 모선의 길이가 (\d+) cm인 원뿔의 높이는').firstMatch(q)) != null) {
    return near(ev(a), sqrt(pow(int.parse(m![2]!), 2) - pow(int.parse(m[1]!), 2))) ? null : '원뿔';
  }
  if (body.startsWith('제곱근 ')) return '검산 규칙 없음';
  final valueQ = RegExp(r'^(.+?)(?:의 값은\?|[을를] 계산하면\?|[을를] 간단히 하면\?|의 분모를 유리화하면\?|[을를] 계산하고 분모를 유리화하면\?)$').firstMatch(body);
  if (valueQ != null) {
    final want = ev(valueQ[1]!, env);
    if (ch == null) return near(ev(a, env), want) ? null : '값 ${ev(a, env)} ≠ $want';
    final ok = [for (final c in ch) if (near(ev(c, env), want)) c];
    if (ok.length != 1 || ok.single != a) return '맞는 보기 $ok';
    return null;
  }
  return '검산 규칙 없음';
}
