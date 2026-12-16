import 'package:flutter/material.dart';

/// 역학과 에너지용 인라인 수식 글. 문장 속에서 위첨자 `^{}`, 아래첨자 `_{}`,
/// 분수 `\frac{}{}`, 근호 `\sqrt{}`, 벡터 화살표 `\vec{}`를 실제로 조판한다.
///
/// 앱 공용 [BoxAwareMathText]는 한글 아래첨자(`F_{장력}`)·`v_{0x}` 같은 물리 기호를
/// 그리지 못해, 이 화면에서만 이 위젯을 쓴다. 원본 표기가 화면에 그대로
/// 남지 않는지는 `test/physics_ey_theory_structure_test.dart`가 검사한다.
class EyMathText extends StatelessWidget {
  const EyMathText(this.text, {super.key, required this.style, this.textAlign});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final nodes = EyMath.parse(text);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxInlineWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return Text.rich(
          TextSpan(
            style: style,
            children: _spans(nodes, style, maxInlineWidth),
          ),
          textAlign: textAlign,
          softWrap: true,
        );
      },
    );
  }

  static List<InlineSpan> _spans(
    List<EyMathNode> nodes,
    TextStyle style,
    double maxInlineWidth,
  ) {
    final out = <InlineSpan>[];
    final fs = style.fontSize ?? 14;
    for (final n in nodes) {
      switch (n) {
        case EyMathPlain(:final text):
          out.add(TextSpan(text: text));
        case EyMathScript(:final children, :final superscript):
          final small = style.copyWith(fontSize: fs * 0.72, height: 1.0);
          out.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Transform.translate(
                offset: Offset(0, superscript ? -fs * 0.38 : fs * 0.22),
                child: Text.rich(
                  TextSpan(
                    style: small,
                    children: _spans(children, small, maxInlineWidth),
                  ),
                ),
              ),
            ),
          );
        case EyMathFrac(:final numerator, :final denominator):
          final part = style.copyWith(fontSize: fs * 0.86, height: 1.1);
          out.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxInlineWidth),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: fs * 0.12),
                    child: IntrinsicWidth(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text.rich(
                            TextSpan(
                              style: part,
                              children: _spans(numerator, part, maxInlineWidth),
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Container(
                            height: 1.2,
                            margin: const EdgeInsets.symmetric(vertical: 1.5),
                            color: style.color,
                          ),
                          Text.rich(
                            TextSpan(
                              style: part,
                              children: _spans(
                                denominator,
                                part,
                                maxInlineWidth,
                              ),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        case EyMathSqrt(:final children):
          final inner = style.copyWith(height: 1.15);
          out.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxInlineWidth),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('√', style: inner),
                      Container(
                        padding: const EdgeInsets.only(top: 1.5, right: 1),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: style.color ?? Colors.black,
                              width: 1.2,
                            ),
                          ),
                        ),
                        child: Text.rich(
                          TextSpan(
                            style: inner,
                            children: _spans(children, inner, maxInlineWidth),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        case EyMathVec(:final children):
          final arrow = style.copyWith(fontSize: fs * 0.62, height: 0.9);
          out.add(
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('→', style: arrow),
                  Text.rich(
                    TextSpan(
                      style: style.copyWith(height: 1.0),
                      children: _spans(children, style, maxInlineWidth),
                    ),
                  ),
                ],
              ),
            ),
          );
      }
    }
    return out;
  }
}

sealed class EyMathNode {
  const EyMathNode();
}

class EyMathPlain extends EyMathNode {
  const EyMathPlain(this.text);
  final String text;
}

class EyMathScript extends EyMathNode {
  const EyMathScript(this.children, {required this.superscript});
  final List<EyMathNode> children;
  final bool superscript;
}

class EyMathFrac extends EyMathNode {
  const EyMathFrac(this.numerator, this.denominator);
  final List<EyMathNode> numerator;
  final List<EyMathNode> denominator;
}

class EyMathSqrt extends EyMathNode {
  const EyMathSqrt(this.children);
  final List<EyMathNode> children;
}

class EyMathVec extends EyMathNode {
  const EyMathVec(this.children);
  final List<EyMathNode> children;
}

/// [EyMathText] 표기 해석기.
class EyMath {
  EyMath._();

  static List<EyMathNode> parse(String src) => _Parser(src).run();

  /// 화면에 보일 글자만 이어 붙인다(검사용). 첨자·분수 표지는 남지 않는다.
  static String visibleText(String src) => _flatten(parse(src));

  static String _flatten(List<EyMathNode> nodes) {
    final b = StringBuffer();
    for (final n in nodes) {
      switch (n) {
        case EyMathPlain(:final text):
          b.write(text);
        case EyMathScript(:final children):
          b.write(_flatten(children));
        case EyMathFrac(:final numerator, :final denominator):
          b
            ..write(_flatten(numerator))
            ..write('⁄')
            ..write(_flatten(denominator));
        case EyMathSqrt(:final children):
          b
            ..write('√')
            ..write(_flatten(children));
        case EyMathVec(:final children):
          b.write(_flatten(children));
      }
    }
    return b.toString();
  }
}

class _Parser {
  _Parser(this.s);

  final String s;
  int i = 0;

  List<EyMathNode> run() => _seq(untilBrace: false);

  List<EyMathNode> _seq({required bool untilBrace}) {
    final out = <EyMathNode>[];
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty) {
        out.add(EyMathPlain(buf.toString()));
        buf.clear();
      }
    }

    while (i < s.length) {
      final c = s[i];
      if (untilBrace && c == '}') {
        i++;
        break;
      }
      if ((c == '^' || c == '_') && _peek(1) == '{') {
        flush();
        i += 2;
        out.add(EyMathScript(_seq(untilBrace: true), superscript: c == '^'));
        continue;
      }
      if (c == r'\') {
        final cmd = _command();
        if (cmd == 'frac' && _peek(0) == '{') {
          flush();
          i++;
          final num = _seq(untilBrace: true);
          if (_peek(0) == '{') {
            i++;
            out.add(EyMathFrac(num, _seq(untilBrace: true)));
          } else {
            out.add(EyMathFrac(num, const []));
          }
          continue;
        }
        if (cmd == 'sqrt' && _peek(0) == '{') {
          flush();
          i++;
          out.add(EyMathSqrt(_seq(untilBrace: true)));
          continue;
        }
        if (cmd == 'vec' && _peek(0) == '{') {
          flush();
          i++;
          out.add(EyMathVec(_seq(untilBrace: true)));
          continue;
        }
        // 모르는 명령은 이름만 글자로 둔다(표지 기호는 남기지 않는다).
        buf.write(cmd);
        continue;
      }
      if (c == '{' || c == '}') {
        // 묶음 괄호는 화면에 그리지 않는다.
        i++;
        continue;
      }
      buf.write(c);
      i++;
    }
    flush();
    return out;
  }

  String? _peek(int offset) {
    final j = i + offset;
    return j < s.length ? s[j] : null;
  }

  String _command() {
    i++; // '\'
    final start = i;
    while (i < s.length && RegExp(r'[A-Za-z]').hasMatch(s[i])) {
      i++;
    }
    return s.substring(start, i);
  }
}
