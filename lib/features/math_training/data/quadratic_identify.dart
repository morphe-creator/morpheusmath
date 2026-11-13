import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 중등 「이차함수인 식을 고르시오」 보기를 전개해 차수를 판별한다.
///
/// 생성기는 이 판별 결과만 정답으로 쓴다. 겉에 x²이 보여도 정리한 뒤
/// 차수가 2가 아니면 이차함수가 아니다.
class QuadraticIdentifyReading {
  const QuadraticIdentifyReading({
    required this.isQuadratic,
    required this.degree,
    required this.simplified,
    required this.note,
  });

  final bool isQuadratic;

  /// 다항식으로 정리되면 그 차수. 분모에 x가 남으면 null.
  final int? degree;
  final String simplified;
  final String note;
}

/// 이차함수 고르기 보기. 겉모양이 비슷한 식과, 전개해야 차수가 갈리는 식을 섞는다.
List<String> quadraticIdentifyCatalog() {
  final eqs = <String>{};
  void add(String equation) {
    eqs.add(equation);
  }

  const legacy = [
    'y = 3x²',
    'y = -x² + 4',
    'y = -2x² + x',
    'y = (x+1)²',
    'y = x(x-3)',
    'y = 2x² - 5x + 1',
    'y = (x+2)(x-3)+6',
    'y = (x+3)(x-3)+9',
    'y = 3x(x-2)-2x²',
    'y = (2x-1)(x+4)',
    'y = x²(x-1)-x³+2x',
    'y = 2x + 1',
    'y = x³ - 1',
    'y = 4/x',
    'y = 5 - x',
    'y = 1/(x+2)',
    'y = 7',
    'y = (x+1)² - x²',
    'y = (x-2)² - (x+2)²',
    'y = x(x+1)-x²+3',
    'y = 2(x-1)² - 2x²',
    'y = (x²+x)/x  (x≠0)',
    'y = (x+1)(x²-x+1)',
    'y = (x²-4)/(x-2)  (x≠2)',
    'y = (x²+4x+4)-(x+2)²',
    'y = (x+2)² - (x²+4x)',
  ];
  for (final equation in legacy) {
    add(equation);
  }

  String xShift(int p) => p >= 0 ? '(x+$p)' : '(x$p)';

  for (final a in [1, -1, 2, -2, 3, -3]) {
    for (final b in [-3, -1, 0, 2]) {
      for (final c in [-2, 0, 1]) {
        add('y = ${_standardQuadratic(a, b, c)}');
      }
    }
  }
  for (final p in [-4, -3, -2, -1, 1, 2, 3, 4]) {
    add('y = ${xShift(p)}²');
    add('y = ${xShift(p)}² - x²');
    final cancel = 2 * p;
    if (cancel > 0) {
      add('y = ${xShift(p)}² - ${cancel}x');
    } else {
      add('y = ${xShift(p)}² + ${-cancel}x');
    }
    add(
      'y = ${xShift(p)}² - (x² ${cancel >= 0 ? '+ $cancel' : '- ${-cancel}'}x)',
    );
  }
  for (final a in [2, -2, 3]) {
    for (final p in [-2, -1, 1, 2]) {
      add('y = ${_coefPower(a, '')}${xShift(p)}²');
      final squareTerm = a >= 0
          ? '- ${_coefPower(a, 'x²')}'
          : '+ ${_coefPower(-a, 'x²')}';
      add('y = ${_coefPower(a, '')}${xShift(p)}² $squareTerm');
    }
  }
  for (final p in [-3, -1, 1, 2, 4]) {
    for (final q in [-2, 1, 3]) {
      if (p == q) continue;
      add('y = ${xShift(p)}${xShift(q)}');
      if (p + q != 0) {
        add('y = ${xShift(p)}${xShift(q)} - x²');
      }
    }
  }
  for (final p in [-1, 1, 3]) {
    for (final q in [-2, 1, 2]) {
      final left = p >= 0 ? '(2x+$p)' : '(2x$p)';
      add('y = $left${xShift(q)}');
    }
  }
  for (final a in [1, 2, 3, -1, -2]) {
    for (final c in [1, 2, -1, 3]) {
      for (final b in [1, -2]) {
        for (final d in [1, 4]) {
          final bText = b.abs() == 1 ? 'x' : '${b.abs()}x';
          final bSign = b > 0 ? '+ $bText' : '- $bText';
          add(
            'y = ${_coefPower(a, 'x²')} $bSign - (${_coefPower(c, 'x²')} + $d)',
          );
        }
      }
    }
  }
  for (final p in [1, 2, 3]) {
    for (final r in [1, 2, -1]) {
      final tail = r > 0 ? '+ ${r}x' : '- ${-r}x';
      add('y = x²(x-$p) - x³ $tail');
    }
    add('y = x²(x-$p) - x³ + ${p}x²');
  }
  for (final p in [1, 2, 3, 4, -2]) {
    final den = p > 0 ? '(x-$p)' : '(x+${-p})';
    add('y = (x²-${p * p})/$den  (x≠$p)');
  }
  for (final k in [2, 3, 5, -2, -4, 6]) {
    add('y = $k/x');
  }
  for (final k in [1, 2, -3]) {
    for (final p in [1, 2, -1, 3]) {
      add('y = $k/${xShift(p)}');
    }
  }
  for (final c in [-2, 1, 4]) {
    final tail = c > 0 ? '+ $c' : '- ${-c}';
    add('y = x³ $tail');
    add('y = x³ + x² $tail');
  }
  add('y = x³');
  add('y = x³ + x²');
  add('y = 2x³ + x');
  add('y = -x³ + 4');
  add('y = (x+1)(x²+1)');
  add('y = (x-1)(x²+2)');
  add('y = (x+2)(x²-x+1)');
  for (final a in [-4, -2, 3, 5]) {
    for (final b in [-1, 0, 2, 4]) {
      add('y = ${_linearText(a, b)}');
    }
  }
  for (final c in [-5, -1, 0, 4, 8]) {
    add('y = $c');
  }
  return eqs.toList();
}

String _coefPower(int coef, String power) {
  if (coef == 1) return power;
  if (coef == -1) return '-$power';
  return '$coef$power';
}

String _standardQuadratic(int a, int b, int c) {
  final parts = <String>[];
  void push(int coef, String body) {
    if (coef == 0) return;
    final text = body.isEmpty
        ? '${coef.abs()}'
        : (coef.abs() == 1 ? body : '${coef.abs()}$body');
    if (parts.isEmpty) {
      parts.add(coef < 0 ? '-$text' : text);
    } else {
      parts.add(coef < 0 ? '- $text' : '+ $text');
    }
  }

  push(a, 'x²');
  push(b, 'x');
  push(c, '');
  if (parts.isEmpty) return '0';
  return parts.join(' ');
}

String _linearText(int a, int b) => _standardQuadratic(0, a, b);

QuadraticIdentifyReading? readQuadraticIdentifyExpression(String equation) {
  try {
    return _readQuadraticIdentify(equation);
  } on FormatException {
    return null;
  }
}

QuadraticIdentifyReading _readQuadraticIdentify(String equation) {
  var body = equation.trim();
  if (!RegExp(r'^y\s*=').hasMatch(body)) {
    throw const FormatException('y= 로 시작하지 않음');
  }
  body = body.replaceFirst(RegExp(r'^y\s*='), '').trim();
  String? excluded;
  final exclusion = RegExp(r'\(\s*x\s*≠\s*(-?\d+)\s*\)\s*$').firstMatch(body);
  if (exclusion != null) {
    excluded = exclusion.group(1);
    body = body.substring(0, exclusion.start).trim();
  }
  body = body.replaceAll(' ', '').replaceAll('−', '-').replaceAll('–', '-');
  if (body.isEmpty) {
    throw const FormatException('빈 식');
  }
  final parser = _QuadParser(_lexQuadratic(body));
  final value = parser.parseExpr();
  if (!parser.done) {
    throw const FormatException('식이 끝까지 읽히지 않음');
  }
  final reduced = value.reduced();
  final denDegree = reduced.den.degree;
  if (denDegree > 0) {
    final hole = excluded == null ? '' : ' x=$excluded 는 원래 식에 넣을 수 없습니다.';
    return QuadraticIdentifyReading(
      isQuadratic: false,
      degree: null,
      simplified: '분모에 x가 남음',
      note: '정리해도 분모에 x가 남아 y=ax²+bx+c 꼴이 아닙니다.$hole',
    );
  }
  final poly = reduced.asPolynomial();
  final degree = poly.degree < 0 ? 0 : poly.degree;
  final shown = 'y = ${_formatQuadraticPoly(poly)}';
  final hole = excluded == null ? '' : ' 원래 식에서는 x=$excluded 를 넣지 않습니다.';
  final note = switch (degree) {
    2 => '정리하면 $shown 이고 x²의 계수가 ${_leadingText(poly)}이라 0이 아니므로 이차함수입니다.$hole',
    1 => '정리하면 $shown 이고 x²항이 남지 않아 일차함수입니다.$hole',
    0 => '정리하면 $shown 이고 x의 항이 없어 상수함수입니다. 이차함수가 아닙니다.$hole',
    _ => '정리하면 $shown 이고 최고차항의 차수가 $degree이므로 이차함수가 아닙니다.$hole',
  };
  return QuadraticIdentifyReading(
    isQuadratic: degree == 2,
    degree: degree,
    simplified: shown,
    note: note,
  );
}

String _leadingText(_QPoly poly) {
  final lead = poly.lead;
  if (lead.d == 1) return '${lead.n}';
  return '${lead.n}/${lead.d}';
}

String _formatQuadraticPoly(_QPoly poly) {
  if (poly.isZero) return '0';
  final parts = <String>[];
  for (var power = poly.degree; power >= 0; power--) {
    final coef = poly.coef(power);
    if (coef.isZero) continue;
    final absNum = coef.n.abs();
    final den = coef.d;
    final number = den == 1 ? '$absNum' : '$absNum/$den';
    final body = switch (power) {
      0 => number,
      1 => absNum == 1 && den == 1 ? 'x' : '${number}x',
      2 => absNum == 1 && den == 1 ? 'x²' : '${number}x²',
      3 => absNum == 1 && den == 1 ? 'x³' : '${number}x³',
      _ => absNum == 1 && den == 1 ? 'x${mmSup(power)}' : '$number x${mmSup(power)}',
    };
    final negative = coef.n < 0;
    if (parts.isEmpty) {
      parts.add(negative ? '-$body' : body);
    } else {
      parts.add(negative ? '- $body' : '+ $body');
    }
  }
  return parts.join(' ');
}

int _igcd(int a, int b) {
  var x = a.abs();
  var y = b.abs();
  while (y != 0) {
    final t = x % y;
    x = y;
    y = t;
  }
  return x == 0 ? 1 : x;
}

class _QF {
  _QF(int num, int den) : n = _normN(num, den), d = _normD(num, den);

  final int n;
  final int d;

  static int _normD(int num, int den) {
    if (den == 0) {
      throw const FormatException('0으로 나눔');
    }
    final g = _igcd(num, den);
    var out = den ~/ g;
    if (out < 0) out = -out;
    return out;
  }

  static int _normN(int num, int den) {
    if (den == 0) {
      throw const FormatException('0으로 나눔');
    }
    final g = _igcd(num, den);
    var out = num ~/ g;
    if (den < 0) out = -out;
    return out;
  }

  bool get isZero => n == 0;

  _QF operator +(_QF other) => _QF(n * other.d + other.n * d, d * other.d);

  _QF operator -(_QF other) => _QF(n * other.d - other.n * d, d * other.d);

  _QF operator *(_QF other) => _QF(n * other.n, d * other.d);

  _QF operator /(_QF other) {
    if (other.isZero) {
      throw const FormatException('0으로 나눔');
    }
    return _QF(n * other.d, d * other.n);
  }

  _QF operator -() => _QF(-n, d);
}

class _QPoly {
  _QPoly(List<_QF> raw) : c = _trim(raw);

  final List<_QF> c;

  static List<_QF> _trim(List<_QF> raw) {
    var end = raw.length;
    while (end > 1 && raw[end - 1].isZero) {
      end--;
    }
    if (end <= 0) return [_QF(0, 1)];
    return List<_QF>.from(raw.take(end));
  }

  static _QPoly zero() => _QPoly([_QF(0, 1)]);

  static _QPoly constant(int k) => _QPoly([_QF(k, 1)]);

  static _QPoly xPower(int power) =>
      _QPoly([for (var i = 0; i < power; i++) _QF(0, 1), _QF(1, 1)]);

  bool get isZero => c.every((coef) => coef.isZero);

  int get degree {
    for (var i = c.length - 1; i >= 0; i--) {
      if (!c[i].isZero) return i;
    }
    return -1;
  }

  _QF coef(int power) => power >= 0 && power < c.length ? c[power] : _QF(0, 1);

  _QF get lead => coef(degree < 0 ? 0 : degree);

  _QPoly add(_QPoly other) {
    final n = c.length > other.c.length ? c.length : other.c.length;
    return _QPoly([for (var i = 0; i < n; i++) coef(i) + other.coef(i)]);
  }

  _QPoly sub(_QPoly other) => add(other.scale(-_QF(1, 1)));

  _QPoly scale(_QF k) => _QPoly([for (final coef in c) coef * k]);

  _QPoly mul(_QPoly other) {
    if (isZero || other.isZero) return zero();
    final out = List<_QF>.filled(
      c.length + other.c.length - 1,
      _QF(0, 1),
      growable: true,
    );
    for (var i = 0; i < c.length; i++) {
      if (c[i].isZero) continue;
      for (var j = 0; j < other.c.length; j++) {
        out[i + j] = out[i + j] + c[i] * other.c[j];
      }
    }
    return _QPoly(out);
  }

  _QPoly pow(int exponent) {
    if (exponent < 0) {
      throw const FormatException('음의 지수');
    }
    var out = constant(1);
    for (var i = 0; i < exponent; i++) {
      out = out.mul(this);
    }
    return out;
  }

  ({_QPoly quot, _QPoly rem}) divmod(_QPoly divisor) {
    if (divisor.isZero) {
      throw const FormatException('0으로 나눔');
    }
    var rem = this;
    var quot = zero();
    var guard = 0;
    while (!rem.isZero && rem.degree >= divisor.degree) {
      if (guard++ > 12) {
        throw const FormatException('나눗셈이 끝나지 않음');
      }
      final term = _QPoly([
        for (var i = 0; i < rem.degree - divisor.degree; i++) _QF(0, 1),
        rem.lead / divisor.lead,
      ]);
      quot = quot.add(term);
      rem = rem.sub(term.mul(divisor));
    }
    return (quot: quot, rem: rem);
  }
}

class _QRat {
  const _QRat(this.num, this.den);

  final _QPoly num;
  final _QPoly den;

  static _QRat constant(int k) => _QRat(_QPoly.constant(k), _QPoly.constant(1));

  static _QRat xPower(int power) =>
      _QRat(_QPoly.xPower(power), _QPoly.constant(1));

  _QRat neg() => _QRat(num.scale(-_QF(1, 1)), den);

  _QRat add(_QRat other) =>
      _QRat(num.mul(other.den).add(other.num.mul(den)), den.mul(other.den));

  _QRat sub(_QRat other) => add(other.neg());

  _QRat mul(_QRat other) => _QRat(num.mul(other.num), den.mul(other.den));

  _QRat div(_QRat other) {
    if (other.num.isZero) {
      throw const FormatException('0으로 나눔');
    }
    return _QRat(num.mul(other.den), den.mul(other.num));
  }

  _QRat pow(int exponent) {
    var out = _QRat.constant(1);
    for (var i = 0; i < exponent; i++) {
      out = out.mul(this);
    }
    return out;
  }

  _QRat reduced() {
    final divisor = _gcdPoly(num, den);
    final nextNum = num.divmod(divisor).quot;
    final nextDen = den.divmod(divisor).quot;
    if (!num.divmod(divisor).rem.isZero || !den.divmod(divisor).rem.isZero) {
      throw const FormatException('약분이 떨어지지 않음');
    }
    if (nextDen.isZero) {
      throw const FormatException('분모가 0');
    }
    if (nextDen.lead.n < 0) {
      return _QRat(nextNum.scale(-_QF(1, 1)), nextDen.scale(-_QF(1, 1)));
    }
    return _QRat(nextNum, nextDen);
  }

  _QPoly asPolynomial() {
    if (den.degree > 0) {
      throw const FormatException('다항식이 아님');
    }
    final scale = den.lead;
    final divided = num.scale(_QF(1, 1) / scale);
    return divided;
  }
}

_QPoly _gcdPoly(_QPoly a, _QPoly b) {
  var x = a;
  var y = b;
  var guard = 0;
  while (!y.isZero) {
    if (guard++ > 12) {
      throw const FormatException('최대공약수가 끝나지 않음');
    }
    final rem = x.divmod(y).rem;
    x = y;
    y = rem;
  }
  return x.isZero ? _QPoly.constant(1) : x;
}

enum _QTokKind { num, x, pow, op }

class _QTok {
  const _QTok(this.kind, this.text, [this.value = 0]);

  final _QTokKind kind;
  final String text;
  final int value;

  bool get isNum => kind == _QTokKind.num;
  bool get isX => kind == _QTokKind.x;
  bool get isPow => kind == _QTokKind.pow;
  bool get isPlus => text == '+';
  bool get isMinus => text == '-';
  bool get isDiv => text == '/';
  bool get isLParen => text == '(';
  bool get isRParen => text == ')';
}

List<_QTok> _lexQuadratic(String source) {
  final out = <_QTok>[];
  var i = 0;
  while (i < source.length) {
    final ch = source[i];
    final code = ch.codeUnitAt(0);
    if (code >= 48 && code <= 57) {
      var n = 0;
      while (i < source.length) {
        final digit = source.codeUnitAt(i);
        if (digit < 48 || digit > 57) break;
        n = n * 10 + digit - 48;
        i++;
      }
      out.add(_QTok(_QTokKind.num, '$n', n));
      continue;
    }
    if (ch == 'x') {
      out.add(const _QTok(_QTokKind.x, 'x'));
      i++;
      continue;
    }
    if (ch == '²') {
      out.add(const _QTok(_QTokKind.pow, '²', 2));
      i++;
      continue;
    }
    if (ch == '³') {
      out.add(const _QTok(_QTokKind.pow, '³', 3));
      i++;
      continue;
    }
    if ('+-*/()'.contains(ch)) {
      out.add(_QTok(_QTokKind.op, ch));
      i++;
      continue;
    }
    throw FormatException('읽을 수 없는 문자: $ch');
  }
  return out;
}

class _QuadParser {
  _QuadParser(this.tokens);

  final List<_QTok> tokens;
  int index = 0;

  bool get done => index >= tokens.length;

  _QTok? peek() => done ? null : tokens[index];

  _QRat parseExpr() {
    var left = parseTerm();
    while (!done && (peek()!.isPlus || peek()!.isMinus)) {
      final minus = peek()!.isMinus;
      index++;
      final right = parseTerm();
      left = minus ? left.sub(right) : left.add(right);
    }
    return left;
  }

  _QRat parseTerm() {
    var left = parseFactor();
    while (!done) {
      final next = peek()!;
      if (next.isDiv) {
        index++;
        left = left.div(parseFactor());
      } else if (next.isLParen || next.isNum || next.isX) {
        left = left.mul(parseFactor());
      } else {
        break;
      }
    }
    return left;
  }

  _QRat parseFactor() {
    if (done) {
      throw const FormatException('식이 중간에 끝남');
    }
    final tok = peek()!;
    if (tok.isPlus) {
      index++;
      return parseFactor();
    }
    if (tok.isMinus) {
      index++;
      return parseFactor().neg();
    }
    if (tok.isNum) {
      index++;
      return _QRat.constant(tok.value);
    }
    if (tok.isX) {
      index++;
      var power = 1;
      if (!done && peek()!.isPow) {
        power = peek()!.value;
        index++;
      }
      return _QRat.xPower(power);
    }
    if (tok.isLParen) {
      index++;
      final inner = parseExpr();
      if (done || !peek()!.isRParen) {
        throw const FormatException('괄호가 닫히지 않음');
      }
      index++;
      if (!done && peek()!.isPow) {
        final exponent = peek()!.value;
        index++;
        return inner.pow(exponent);
      }
      return inner;
    }
    throw FormatException('식을 읽을 수 없음: ${tok.text}');
  }
}
