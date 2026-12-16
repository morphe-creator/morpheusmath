/// 대본 글 속 수식 조판: 위첨자 `x^2` `x^{-1}`, 아래첨자 `a_1`, 분수 `{1/3}` 을 실제 모양으로 그린다.
/// 그 밖의 글은 그대로 보여 준다. `A^c` 같은 글자 표기 대신 쓰는 용도다.
library;

import 'package:flutter/material.dart';

sealed class MathPiece {
  const MathPiece();
}

class MathPlain extends MathPiece {
  const MathPlain(this.text);
  final String text;
}

class MathSup extends MathPiece {
  const MathSup(this.text);
  final String text;
}

class MathSub extends MathPiece {
  const MathSub(this.text);
  final String text;
}

class MathFrac extends MathPiece {
  const MathFrac(this.num, this.den);
  final String num, den;
}

final _supToken = RegExp(r'^[-−+]?[0-9]+(\.[0-9]+)?|^[A-Za-zα-ω]');
final _subToken = RegExp(r'^[0-9]+|^[A-Za-zα-ω]');

/// 글을 조각으로 나눈다(테스트 · 위젯 공용).
List<MathPiece> parseMathText(String s) {
  final out = <MathPiece>[];
  final buf = StringBuffer();
  void flush() {
    if (buf.isNotEmpty) {
      out.add(MathPlain(buf.toString()));
      buf.clear();
    }
  }

  var i = 0;
  while (i < s.length) {
    final c = s[i];
    if ((c == '^' || c == '_') && i + 1 < s.length) {
      String? tok;
      var len = 0;
      if (s[i + 1] == '{') {
        final end = s.indexOf('}', i + 2);
        if (end > 0) {
          tok = s.substring(i + 2, end);
          len = end - i + 1;
        }
      } else {
        final m = (c == '^' ? _supToken : _subToken).firstMatch(s.substring(i + 1));
        if (m != null) {
          tok = m.group(0);
          len = 1 + m.group(0)!.length;
        }
      }
      if (tok != null) {
        flush();
        out.add(c == '^' ? MathSup(tok) : MathSub(tok));
        i += len;
        continue;
      }
    }
    if (c == '{') {
      final end = s.indexOf('}', i + 1);
      if (end > 0) {
        final inner = s.substring(i + 1, end);
        final slash = inner.indexOf('/');
        if (slash > 0 && slash < inner.length - 1) {
          flush();
          out.add(MathFrac(inner.substring(0, slash).trim(),
              inner.substring(slash + 1).trim()));
          i = end + 1;
          continue;
        }
      }
    }
    buf.write(c);
    i++;
  }
  flush();
  return out;
}

const _supMap = {
  '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶',
  '7': '⁷', '8': '⁸', '9': '⁹', '-': '⁻', '−': '⁻', '+': '⁺',
};

/// 그래프 라벨처럼 위젯을 못 쓰는 곳에서 쓰는 글자 변환(`x^2` → `x²`, `{1/3}` → `1/3`).
String mathToPlain(String s) {
  final sb = StringBuffer();
  for (final p in parseMathText(s)) {
    switch (p) {
      case MathPlain():
        sb.write(p.text);
      case MathSup():
        final conv = p.text.split('').map((c) => _supMap[c]).toList();
        sb.write(conv.every((e) => e != null) ? conv.join() : '^${p.text}');
      case MathSub():
        sb.write(p.text);
      case MathFrac():
        sb.write('${p.num}/${p.den}');
    }
  }
  return sb.toString();
}

class MathText extends StatelessWidget {
  const MathText(this.text, {super.key, this.style, this.textAlign});
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? DefaultTextStyle.of(context).style);
    final size = base.fontSize ?? 14;
    final small = base.copyWith(fontSize: size * 0.72);
    final spans = <InlineSpan>[];
    for (final p in parseMathText(text)) {
      switch (p) {
        case MathPlain():
          spans.add(TextSpan(text: p.text));
        case MathSup():
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Transform.translate(
              offset: Offset(0, -size * 0.42),
              child: Text(p.text, style: small),
            ),
          ));
        case MathSub():
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: Transform.translate(
              offset: Offset(0, size * 0.22),
              child: Text(p.text, style: small),
            ),
          ));
        case MathFrac():
          spans.add(WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(p.num, style: small, textAlign: TextAlign.center),
                    Container(
                      height: 1,
                      color: base.color ?? Colors.black87,
                      margin: const EdgeInsets.symmetric(vertical: 1),
                    ),
                    Text(p.den, style: small, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ));
      }
    }
    return Text.rich(TextSpan(style: base, children: spans), textAlign: textAlign);
  }
}
