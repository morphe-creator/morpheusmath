/// 수학 대본용 식 파서(외부 AI · eval 없음). 다항식 · 분수 · 거듭제곱 · 도함수 정도만 다룬다.
///
/// 쓸 수 있는 표기: `x^4 - 4/3x^3`, `4x^2(x-1)`, `x²`, `(x-1)^2`, `0.5x`, `−`(유니코드 빼기),
/// `·` `×` `÷`, 상수 `π` `e`, 함수 참조 `f(x)` `f'(x)` `f''(x)` `f'`(인수 생략 = x).
/// 곱셈 기호는 생략 가능하고, `4/3x^3` 은 (4/3)·x³ 으로 읽는다(곱셈과 나눗셈은 왼쪽부터).
library;

import 'dart:math' as math;

/// 식을 읽거나 계산하다 생긴 오류. [message] 는 사용자에게 그대로 보여 준다.
class ExprError implements Exception {
  ExprError(this.message);
  final String message;
  @override
  String toString() => message;
}

/// 식 안의 함수 참조(f, g, h …)를 푸는 문맥.
class ExprContext {
  ExprContext([Map<String, Expr>? funcs]) : funcs = funcs ?? const {};
  final Map<String, Expr> funcs;
  final Map<String, Expr> _derivCache = {};

  Expr? derivOf(String name, int order) {
    final base = funcs[name];
    if (base == null) return null;
    if (order == 0) return base;
    return _derivCache.putIfAbsent('$name/$order', () {
      var e = base;
      for (var i = 0; i < order; i++) {
        e = e.derivative();
      }
      return e;
    });
  }
}

sealed class Expr {
  const Expr();

  /// [x] 에서의 값. 0 으로 나누면 NaN/무한대가 나올 수 있다(그릴 때 끊어 그린다).
  double eval(double x, [ExprContext? ctx]);

  /// x 에 대한 도함수(기호 미분).
  Expr derivative();

  /// 식에 쓰인 함수 이름 모음(검사용).
  void collectFuncs(Set<String> out) {}

  /// 식에 변수 x 가 있는지.
  bool get hasX;
}

class Num extends Expr {
  const Num(this.value);
  final double value;
  @override
  double eval(double x, [ExprContext? ctx]) => value;
  @override
  Expr derivative() => const Num(0);
  @override
  bool get hasX => false;
}

class Var extends Expr {
  const Var();
  @override
  double eval(double x, [ExprContext? ctx]) => x;
  @override
  Expr derivative() => const Num(1);
  @override
  bool get hasX => true;
}

class Neg extends Expr {
  const Neg(this.a);
  final Expr a;
  @override
  double eval(double x, [ExprContext? ctx]) => -a.eval(x, ctx);
  @override
  Expr derivative() => Neg(a.derivative());
  @override
  void collectFuncs(Set<String> out) => a.collectFuncs(out);
  @override
  bool get hasX => a.hasX;
}

class Add extends Expr {
  const Add(this.a, this.b);
  final Expr a, b;
  @override
  double eval(double x, [ExprContext? ctx]) => a.eval(x, ctx) + b.eval(x, ctx);
  @override
  Expr derivative() => Add(a.derivative(), b.derivative());
  @override
  void collectFuncs(Set<String> out) {
    a.collectFuncs(out);
    b.collectFuncs(out);
  }

  @override
  bool get hasX => a.hasX || b.hasX;
}

class Sub extends Expr {
  const Sub(this.a, this.b);
  final Expr a, b;
  @override
  double eval(double x, [ExprContext? ctx]) => a.eval(x, ctx) - b.eval(x, ctx);
  @override
  Expr derivative() => Sub(a.derivative(), b.derivative());
  @override
  void collectFuncs(Set<String> out) {
    a.collectFuncs(out);
    b.collectFuncs(out);
  }

  @override
  bool get hasX => a.hasX || b.hasX;
}

class Mul extends Expr {
  const Mul(this.a, this.b);
  final Expr a, b;
  @override
  double eval(double x, [ExprContext? ctx]) => a.eval(x, ctx) * b.eval(x, ctx);
  @override
  Expr derivative() =>
      Add(Mul(a.derivative(), b), Mul(a, b.derivative()));
  @override
  void collectFuncs(Set<String> out) {
    a.collectFuncs(out);
    b.collectFuncs(out);
  }

  @override
  bool get hasX => a.hasX || b.hasX;
}

class Div extends Expr {
  const Div(this.a, this.b);
  final Expr a, b;
  @override
  double eval(double x, [ExprContext? ctx]) => a.eval(x, ctx) / b.eval(x, ctx);
  @override
  Expr derivative() => Div(
        Sub(Mul(a.derivative(), b), Mul(a, b.derivative())),
        Pow(b, const Num(2)),
      );
  @override
  void collectFuncs(Set<String> out) {
    a.collectFuncs(out);
    b.collectFuncs(out);
  }

  @override
  bool get hasX => a.hasX || b.hasX;
}

class Pow extends Expr {
  const Pow(this.base, this.exponent);
  final Expr base, exponent;

  @override
  double eval(double x, [ExprContext? ctx]) {
    final b = base.eval(x, ctx);
    final e = exponent.eval(x, ctx);
    // 정수 거듭제곱은 음수 밑에서도 정확히(math.pow 도 되지만 -0.0 등을 피한다).
    if (e == e.roundToDouble() && e.abs() <= 64) {
      final n = e.toInt();
      var r = 1.0;
      for (var i = 0; i < n.abs(); i++) {
        r *= b;
      }
      return n >= 0 ? r : 1.0 / r;
    }
    return math.pow(b, e).toDouble();
  }

  @override
  Expr derivative() {
    if (exponent.hasX) {
      throw ExprError('지수에 x 가 있는 식은 미분을 지원하지 않아요');
    }
    // (u^n)' = n·u^(n-1)·u'
    return Mul(
      Mul(exponent, Pow(base, Sub(exponent, const Num(1)))),
      base.derivative(),
    );
  }

  @override
  void collectFuncs(Set<String> out) {
    base.collectFuncs(out);
    exponent.collectFuncs(out);
  }

  @override
  bool get hasX => base.hasX || exponent.hasX;
}

/// f(x), f'(x), f''(x) 같은 함수 참조.
class FuncRef extends Expr {
  const FuncRef(this.name, this.order, this.arg);
  final String name;
  final int order;
  final Expr arg;

  @override
  double eval(double x, [ExprContext? ctx]) {
    final f = ctx?.derivOf(name, order);
    if (f == null) throw ExprError('알 수 없는 함수 $name${"'" * order}');
    return f.eval(arg.eval(x, ctx), ctx);
  }

  @override
  Expr derivative() =>
      throw ExprError('함수 참조 $name 를 다시 미분하는 식은 지원하지 않아요');

  @override
  void collectFuncs(Set<String> out) {
    out.add(name);
    arg.collectFuncs(out);
  }

  @override
  bool get hasX => true;
}

// ───────────────────────── 읽기 ─────────────────────────

const _superDigits = {
  '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4', '⁵': '5',
  '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9', '⁻': '-', '⁺': '+',
};

String _normalize(String src) {
  final sb = StringBuffer();
  final chars = src.runes.map(String.fromCharCode).toList();
  var i = 0;
  while (i < chars.length) {
    final c = chars[i];
    if (_superDigits.containsKey(c)) {
      final run = StringBuffer();
      while (i < chars.length && _superDigits.containsKey(chars[i])) {
        run.write(_superDigits[chars[i]]);
        i++;
      }
      sb.write('^(${run.toString()})');
      continue;
    }
    switch (c) {
      case '−' || '–' || '﹣' || '－':
        sb.write('-');
      case '·' || '×' || '⋅' || '∙':
        sb.write('*');
      case '÷' || '／':
        sb.write('/');
      case '（':
        sb.write('(');
      case '）':
        sb.write(')');
      case '’' || '′':
        sb.write("'");
      default:
        sb.write(c);
    }
    i++;
  }
  return sb.toString();
}

class _Tok {
  _Tok(this.kind, this.text, [this.num = 0]);
  final String kind; // num id op ( ) end
  final String text;
  final double num;
}

List<_Tok> _tokenize(String s) {
  final out = <_Tok>[];
  var i = 0;
  bool isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  bool isLetter(String c) {
    final u = c.codeUnitAt(0);
    return (u >= 65 && u <= 90) ||
        (u >= 97 && u <= 122) ||
        (u >= 0x3b1 && u <= 0x3c9) || // 그리스 소문자
        (u >= 0xac00 && u <= 0xd7a3);
  }

  while (i < s.length) {
    final c = s[i];
    if (c == ' ' || c == '\t') {
      i++;
    } else if (isDigit(c) || (c == '.' && i + 1 < s.length && isDigit(s[i + 1]))) {
      final st = i;
      while (i < s.length && isDigit(s[i])) {
        i++;
      }
      if (i < s.length && s[i] == '.') {
        i++;
        while (i < s.length && isDigit(s[i])) {
          i++;
        }
      }
      out.add(_Tok('num', s.substring(st, i), double.parse(s.substring(st, i))));
    } else if (isLetter(c)) {
      out.add(_Tok('id', c)); // 글자 하나씩(4x, xy 처럼 붙여 쓴 곱셈을 위해)
      i++;
    } else if ('+-*/^()\''.contains(c)) {
      out.add(_Tok(c == '\'' ? '\'' : (c == '(' || c == ')' ? c : 'op'), c));
      i++;
    } else {
      throw ExprError("식에 쓸 수 없는 글자 '$c' 가 있어요");
    }
  }
  out.add(_Tok('end', ''));
  return out;
}

const _funcNames = {'f', 'g', 'h'};

class _Parser {
  _Parser(this.t);
  final List<_Tok> t;
  int i = 0;
  _Tok get cur => t[i];

  Expr parseAll() {
    if (cur.kind == 'end') throw ExprError('식이 비어 있어요');
    final e = _expr();
    if (cur.kind != 'end') {
      throw ExprError("식을 끝까지 읽지 못했어요: '${cur.text}' 근처");
    }
    return e;
  }

  Expr _expr() {
    var e = _term();
    while (cur.kind == 'op' && (cur.text == '+' || cur.text == '-')) {
      final op = cur.text;
      i++;
      final r = _term();
      e = op == '+' ? Add(e, r) : Sub(e, r);
    }
    return e;
  }

  bool _startsPrimary() {
    final k = cur.kind;
    return k == 'num' || k == 'id' || k == '(';
  }

  Expr _term() {
    var e = _unary();
    while (true) {
      if (cur.kind == 'op' && (cur.text == '*' || cur.text == '/')) {
        final op = cur.text;
        i++;
        final r = _unary();
        e = op == '*' ? Mul(e, r) : Div(e, r);
      } else if (_startsPrimary()) {
        e = Mul(e, _unary()); // 곱셈 생략
      } else {
        return e;
      }
    }
  }

  Expr _unary() {
    if (cur.kind == 'op' && (cur.text == '-' || cur.text == '+')) {
      final neg = cur.text == '-';
      i++;
      final e = _unary();
      return neg ? Neg(e) : e;
    }
    return _power();
  }

  Expr _power() {
    final b = _primary();
    if (cur.kind == 'op' && cur.text == '^') {
      i++;
      return Pow(b, _expo());
    }
    return b;
  }

  // 지수: 부호 + (괄호식 | 수 | 글자) — x^2x 는 x²·x
  Expr _expo() {
    if (cur.kind == 'op' && (cur.text == '-' || cur.text == '+')) {
      final neg = cur.text == '-';
      i++;
      final e = _expo();
      return neg ? Neg(e) : e;
    }
    final b = _primary();
    if (cur.kind == 'op' && cur.text == '^') {
      i++;
      return Pow(b, _expo());
    }
    return b;
  }

  Expr _primary() {
    final tk = cur;
    switch (tk.kind) {
      case 'num':
        i++;
        return Num(tk.num);
      case '(':
        i++;
        final e = _expr();
        if (cur.kind != ')') throw ExprError("닫는 괄호 ')' 가 없어요");
        i++;
        return e;
      case 'id':
        i++;
        final name = tk.text;
        if (name == 'x' || name == 'X') return const Var();
        if (name == 'π') return Num(math.pi);
        if (name == 'e') return Num(math.e);
        if (_funcNames.contains(name)) {
          var order = 0;
          while (cur.kind == '\'') {
            order++;
            i++;
          }
          if (cur.kind == '(') {
            i++;
            final a = _expr();
            if (cur.kind != ')') throw ExprError("닫는 괄호 ')' 가 없어요");
            i++;
            return FuncRef(name, order, a);
          }
          if (order > 0) return FuncRef(name, order, const Var());
          return FuncRef(name, 0, const Var()); // f 만 쓰면 f(x)
        }
        throw ExprError("알 수 없는 글자 '$name' (변수는 x 만 써요)");
      default:
        throw ExprError(
          tk.kind == 'end' ? '식이 중간에 끝났어요' : "자리에 맞지 않는 '${tk.text}'",
        );
    }
  }
}

/// 식 문자열을 읽는다. 실패하면 [ExprError].
Expr parseExpr(String src) {
  final s = _normalize(src.trim());
  return _Parser(_tokenize(s)).parseAll();
}

/// 식을 읽고 [ctx] 로 몇 군데 계산해 보아 알 수 없는 함수 · 문법 문제를 미리 잡는다.
Expr parseExprChecked(String src, [ExprContext? ctx]) {
  final e = parseExpr(src);
  final names = <String>{};
  e.collectFuncs(names);
  for (final n in names) {
    if (ctx == null || !ctx.funcs.containsKey(n)) {
      throw ExprError('함수 $n 가 아직 정의되지 않았어요(그래프 줄에서 먼저 정의)');
    }
  }
  e.eval(0.5, ctx);
  return e;
}
