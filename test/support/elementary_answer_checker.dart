/// 초등 문항의 답을 문제 글에서 다시 계산해 비교하는 검사기 (테스트 전용).
///
/// 정수·소수·분수·대분수·나머지(qRr)를 정확한 유리수로 계산한다.
/// 해석할 수 없는 문장제는 건너뛰고 개수만 센다.
library;

int _gcd(int a, int b) {
  a = a.abs();
  b = b.abs();
  while (b != 0) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a == 0 ? 1 : a;
}

class Frac {
  factory Frac(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('zero denominator');
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = _gcd(n, d);
    return Frac._(n ~/ g, d ~/ g);
  }
  const Frac._(this.n, this.d);

  final int n;
  final int d;

  Frac operator +(Frac o) => Frac(n * o.d + o.n * d, d * o.d);
  Frac operator -(Frac o) => Frac(n * o.d - o.n * d, d * o.d);
  Frac operator *(Frac o) => Frac(n * o.n, d * o.d);
  Frac operator /(Frac o) => Frac(n * o.d, d * o.n);

  @override
  bool operator ==(Object other) => other is Frac && other.n == n && other.d == d;

  @override
  int get hashCode => Object.hash(n, d);

  @override
  String toString() => d == 1 ? '$n' : '$n/$d';
}

/// 숫자 하나: 대분수 `2 1/3`, 분수 `3/4`, 소수 `0.25`, 정수 `12`.
Frac? parseNumberLiteral(String raw) {
  final s = raw.trim().replaceAll('−', '-').replaceAll(',', '');
  final mixed = RegExp(r'^(-?)(\d+)\s+(\d+)/(\d+)$').firstMatch(s);
  if (mixed != null) {
    final w = int.parse(mixed.group(2)!);
    final n = int.parse(mixed.group(3)!);
    final d = int.parse(mixed.group(4)!);
    if (d == 0) return null;
    final v = Frac(w) + Frac(n, d);
    return mixed.group(1) == '-' ? Frac(-v.n, v.d) : v;
  }
  final frac = RegExp(r'^(-?\d+)/(\d+)$').firstMatch(s);
  if (frac != null) {
    final d = int.parse(frac.group(2)!);
    if (d == 0) return null;
    return Frac(int.parse(frac.group(1)!), d);
  }
  final dec = RegExp(r'^(-?)(\d+)\.(\d+)$').firstMatch(s);
  if (dec != null) {
    final places = dec.group(3)!.length;
    if (places > 9) return null;
    var den = 1;
    for (var i = 0; i < places; i++) {
      den *= 10;
    }
    final v = Frac(int.parse(dec.group(2)!) * den + int.parse(dec.group(3)!), den);
    return dec.group(1) == '-' ? Frac(-v.n, v.d) : v;
  }
  if (RegExp(r'^-?\d+$').hasMatch(s)) return Frac(int.parse(s));
  return null;
}

/// + − × ÷ 와 괄호, 분수 리터럴을 가진 식 계산. □는 [box] 값으로.
class _Expr {
  _Expr(String src, this.box) : _s = _tokenize(src);

  final List<String> _s;
  final Frac? box;
  var _i = 0;

  static final _num = RegExp(r'\d+\s+\d+/\d+(?![\d.])|\d+/\d+|\d+\.\d+|\d+');

  static List<String> _tokenize(String src) {
    final out = <String>[];
    var s = src
        .replaceAll('−', '-')
        .replaceAll('×', '*')
        .replaceAll('÷', ':')
        .replaceAll('·', '*');
    var i = 0;
    while (i < s.length) {
      final c = s[i];
      if (c == ' ') {
        i++;
        continue;
      }
      if ('+-*:()□/'.contains(c)) {
        out.add(c);
        i++;
        continue;
      }
      final m = _num.matchAsPrefix(s, i);
      if (m != null) {
        // 대분수는 앞 토큰이 연산자/시작일 때만 인정 (예: `3 × 2 1/4`)
        out.add(m.group(0)!);
        i = m.end;
        continue;
      }
      throw const FormatException('bad char');
    }
    return out;
  }

  Frac parse() {
    final v = _sum();
    if (_i != _s.length) throw const FormatException('trailing');
    return v;
  }

  Frac _sum() {
    var v = _prod();
    while (_i < _s.length && (_s[_i] == '+' || _s[_i] == '-')) {
      final op = _s[_i++];
      final r = _prod();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  Frac _prod() {
    var v = _atom();
    while (_i < _s.length && (_s[_i] == '*' || _s[_i] == ':' || _s[_i] == '/')) {
      final op = _s[_i++];
      final r = _atom();
      if (op == '*') {
        v = v * r;
      } else {
        if (r.n == 0) throw const FormatException('div0');
        v = v / r;
      }
    }
    return v;
  }

  Frac _atom() {
    if (_i >= _s.length) throw const FormatException('eof');
    final t = _s[_i++];
    if (t == '(') {
      final v = _sum();
      if (_i >= _s.length || _s[_i++] != ')') throw const FormatException(')');
      return v;
    }
    if (t == '-') return Frac(0) - _atom();
    if (t == '□') {
      if (box == null) throw const FormatException('box');
      return box!;
    }
    final v = parseNumberLiteral(t);
    if (v == null) throw const FormatException('num');
    return v;
  }
}

Frac? evalExpr(String src, {Frac? box}) {
  try {
    return _Expr(src, box).parse();
  } catch (_) {
    return null;
  }
}

bool _hasOperator(String s) => RegExp(r'[+\-−×÷*/:]').hasMatch(s);

/// ok: 다시 계산한 값과 같음 / mismatch: 식(또는 □ 식)을 계산했더니 다름
/// wordHeuristicMiss: 낱말 규칙(두 수 + '더하면' 등)으로 추정했으나 다름 → 문장 해석
///   한계일 수 있어 실패로 보지 않고 개수만 셈
enum CheckStatus { ok, mismatch, unparsed, nonNumericAnswer, special, wordHeuristicMiss }

class CheckResult {
  CheckResult(this.status, {this.expected, this.actual, this.how = ''});
  final CheckStatus status;
  final Frac? expected;
  final Frac? actual;
  final String how;
}

class AnswerValue {
  AnswerValue(this.value, {this.remainder, this.unit = ''});
  final Frac value;
  final int? remainder;
  final String unit;
}

final _choiceRe = RegExp(r'^([1-5])\.\s+(.+)$');

/// 정답 글자를 값으로. 객관식이면 보기 글자로 바꾼 뒤 해석.
AnswerValue? parseAnswer(String question, String answer) {
  var a = answer.trim();
  final choices = <String, String>{};
  for (final line in question.split('\n')) {
    final m = _choiceRe.firstMatch(line.trim());
    if (m != null) choices[m.group(1)!] = m.group(2)!.trim();
  }
  if (choices.isNotEmpty && choices.containsKey(a)) a = choices[a]!;
  final rem = RegExp(r'^(\d+)\s*R\s*(\d+)$').firstMatch(a);
  if (rem != null) {
    return AnswerValue(Frac(int.parse(rem.group(1)!)), remainder: int.parse(rem.group(2)!));
  }
  final unitM = RegExp(r'^(.*?\d)\s*([가-힣A-Za-z%°]+)$').firstMatch(a);
  var unit = '';
  if (unitM != null) {
    a = unitM.group(1)!;
    unit = unitM.group(2)!;
  }
  final v = parseNumberLiteral(a);
  if (v == null) return null;
  return AnswerValue(v, unit: unit);
}

String _stem(String question) {
  final lines = question
      .split('\n')
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && !_choiceRe.hasMatch(l))
      .where((l) => !l.startsWith('(답:'))
      .toList();
  return lines.join(' ');
}

String _dropKoreanParens(String s) {
  var t = s;
  final re = RegExp(r'\([^()]*[가-힣A-Za-z=][^()]*\)');
  while (re.hasMatch(t)) {
    t = t.replaceAll(re, ' ');
  }
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _stripTail(String s) {
  var t = s.trim();
  for (final tail in [
    '의 값은?', '의 몫은?', '의 값은', '계산', '= ?', '=?', '= □', '=', '?',
  ]) {
    if (t.endsWith(tail)) t = t.substring(0, t.length - tail.length).trim();
  }
  return t;
}

/// 문제 글에서 정답을 다시 계산해 비교.
CheckResult checkProblem(String question, String answer) {
  final stem = _stem(question);
  if (RegExp(r'분자 합|분자 차|의 분자는|의 분모는|분자는\?|분모는\?').hasMatch(stem)) {
    return CheckResult(CheckStatus.special, how: 'numerator/denominator');
  }
  final av = parseAnswer(question, answer);
  if (av == null) return CheckResult(CheckStatus.nonNumericAnswer);

  final clean = _dropKoreanParens(stem);

  // 1) □ 방정식: 답을 □에 넣어 양변이 같은지
  if (clean.contains('□') && av.remainder == null) {
    var eq = clean;
    eq = eq.replaceFirst(RegExp(r'^□\s*=\s*\?\s*'), '');
    final ilttae = eq.indexOf('일 때');
    if (ilttae >= 0) eq = eq.substring(0, ilttae);
    final colon = eq.lastIndexOf(':');
    if (colon >= 0 && RegExp(r'[가-힣]').hasMatch(eq.substring(0, colon))) {
      eq = eq.substring(colon + 1);
    }
    final sides = eq.split('=').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (sides.length == 2) {
      final l = evalExpr(sides[0], box: av.value);
      final r = evalExpr(sides[1], box: av.value);
      if (l != null && r != null) {
        return CheckResult(
          l == r ? CheckStatus.ok : CheckStatus.mismatch,
          expected: l,
          actual: r,
          how: 'box',
        );
      }
    }
    return CheckResult(CheckStatus.unparsed, how: 'box');
  }

  // 몫·나머지 문제: 정수 a ÷ b (또는 a을 b로 나눈)
  if (RegExp(r'몫|나머지').hasMatch(stem) && av.remainder == null) {
    final m = RegExp(r'(\d+)\s*(?:÷|을|를)\s*(\d+)').firstMatch(stem);
    if (m != null && !stem.contains('.')) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (b != 0) {
        final wantsRem = stem.lastIndexOf('나머지') > stem.lastIndexOf('몫');
        final v = Frac(wantsRem ? a % b : a ~/ b);
        return _compare(v, av, wantsRem ? 'remainder-only' : 'quotient-only', stem);
      }
    }
  }
  if (clean.contains('(÷')) return CheckResult(CheckStatus.unparsed, how: 'hint');

  // 2) 식 그대로
  var cand = clean;
  final comma = cand.lastIndexOf(',');
  // '3 2/3 = 11/3, 2 × 11/3 = ?' 처럼 앞 식이 끝난 뒤 새 식이 오는 경우만
  if (comma >= 0 &&
      cand.substring(0, comma).contains('=') &&
      _hasOperator(cand.substring(comma + 1))) {
    cand = cand.substring(comma + 1);
  }
  final colon = cand.lastIndexOf(':');
  if (colon >= 0 && RegExp(r'[가-힣]').hasMatch(cand.substring(0, colon))) {
    cand = cand.substring(colon + 1);
  }
  cand = _stripTail(cand);
  if (_hasOperator(cand) && !RegExp(r'[가-힣]').hasMatch(cand)) {
    final exprText = cand.contains('=') ? cand.split('=').first : cand;
    final v = evalExpr(exprText);
    if (v != null) return _compare(v, av, 'expr', exprText);
  }

  // 시간 단위 바꾸기: 'H시간 M분은 모두 몇 분', 'M분 S초는 모두 몇 초'
  final tm = RegExp(r'^(\d+)(시간|분) (\d+)(분|초)은 모두 몇 (분|초)').firstMatch(clean);
  if (tm != null) {
    final v = Frac(int.parse(tm.group(1)!) * 60 + int.parse(tm.group(3)!));
    return _compare(v, av, 'time', clean);
  }
  // 'X 를 N 번 더한', 'X 가 N 개 있으면 합'
  final rep = RegExp(
    r'^(?:단위분수 )?(\d+ \d+/\d+|\d+/\d+|\d+\.\d+|\d+)\s*(?:를|을|가|이) (\d+)\s*(?:번 더한|번 더하면|개 있으면 합)',
  ).firstMatch(clean);
  if (rep != null) {
    final a = parseNumberLiteral(rep.group(1)!);
    if (a != null) {
      return _compare(a * Frac(int.parse(rep.group(2)!)), av, 'repeat-add', clean);
    }
  }

  // 3) 두 수 + 낱말 (합·차·곱·나누기)
  final nums = RegExp(r'\d+\s\d+/\d+(?![\d.])|\d+/\d+|\d+\.\d+|\d+')
      .allMatches(clean)
      .map((m) => m.group(0)!)
      .toList();
  if (nums.length == 2) {
    final a = parseNumberLiteral(nums[0]);
    final b = parseNumberLiteral(nums[1]);
    if (a != null && b != null) {
      Frac? v;
      String op = '';
      if (RegExp(r'더하|더한|합은|합:|모두|합치').hasMatch(clean)) {
        v = a + b;
        op = '+';
      } else if (RegExp(r'빼면|뺀|차는|남은|줄인').hasMatch(clean)) {
        v = a - b;
        op = '-';
      } else if (RegExp(r'곱').hasMatch(clean)) {
        v = a * b;
        op = '*';
      } else if (clean.contains('안에') && clean.contains('몇 번') && a.n != 0) {
        v = b / a;
        op = 'in';
      } else if (RegExp(r'나누면|나눈|몇 번').hasMatch(clean) && b.n != 0) {
        v = a / b;
        op = ':';
      }
      if (v != null) {
        final r = _compare(v, av, 'words$op', clean);
        if (r.status == CheckStatus.mismatch) {
          return CheckResult(CheckStatus.wordHeuristicMiss,
              expected: r.expected, actual: r.actual, how: r.how);
        }
        return r;
      }
    }
  }
  return CheckResult(CheckStatus.unparsed);
}

CheckResult _compare(Frac expected, AnswerValue av, String how, String expr) {
  if (av.remainder != null) {
    // 나머지 답: 식이 a ÷ b 이면 몫·나머지 확인
    final m = RegExp(r'^\s*(\d+)\s*÷\s*(\d+)\s*$').firstMatch(expr);
    if (m == null) return CheckResult(CheckStatus.unparsed, how: 'remainder');
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2)!);
    final ok = a ~/ b == av.value.n && a % b == av.remainder;
    return CheckResult(ok ? CheckStatus.ok : CheckStatus.mismatch,
        expected: Frac(a ~/ b), actual: av.value, how: 'remainder');
  }
  return CheckResult(
    expected == av.value ? CheckStatus.ok : CheckStatus.mismatch,
    expected: expected,
    actual: av.value,
    how: how,
  );
}

/// 잘못된 대분수 (분수 부분이 1 이상) 예: `2 6/5`
List<String> invalidMixedNumbers(String text) {
  final out = <String>[];
  for (final m in RegExp(r'(?<![\d/.])(\d+) (\d+)/(\d+)(?![\d.])').allMatches(text)) {
    final n = int.parse(m.group(2)!);
    final d = int.parse(m.group(3)!);
    if (d > 0 && n >= d) out.add(m.group(0)!);
  }
  return out;
}

/// 깔끔하지 않은 수 표기 (예: 15.0, 0.70, 0.30000000000000004)
/// [question] 을 주면 문제에 그대로 나온 수(□ 자리의 피연산자)를 답으로 쓴 경우는 제외.
bool isUncleanNumber(String answer, {String? question}) {
  final a = answer.trim();
  if (question != null &&
      RegExp('(?<![\\d.])${RegExp.escape(a)}(?![\\d])').hasMatch(question)) {
    return false;
  }
  if (RegExp(r'^\d+\.\d*0$').hasMatch(a)) return true;
  if (RegExp(r'\d\.\d{6,}').hasMatch(a)) return true;
  if (a.contains('e-') || a.contains('NaN') || a.contains('Infinity')) return true;
  return false;
}

/// 답은 분수인데 문제에 분수가 하나도 없음 (문장제 분모 누락 의심)
bool fractionAnswerWithoutFractionInQuestion(String question, String answer) {
  final av = parseAnswer(question, answer);
  if (av == null || av.value.d == 1) return false;
  final a = answer.trim();
  if (!a.contains('/')) return false;
  final stem = _stem(question);
  return !stem.contains('/') && !stem.contains('분의');
}
