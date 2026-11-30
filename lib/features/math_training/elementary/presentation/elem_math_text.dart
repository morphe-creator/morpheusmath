/// 초등 화면 글자 안의 분수를 가로 분수선(분자 위, 분모 아래)으로 그린다.
///
/// 학생에게 보이는 분수는 `3/4`처럼 슬래시로 쓰지 않고 항상 쌓아서 보여 준다.
/// 원고·문제·해설 문자열 안에서 다음 꼴을 알아본다.
///
/// - `{3/4}` 분수. 분자·분모에 글자가 들어가도 된다(`{3x/4}`, `{a+1/2}`).
/// - `{1 1/2}` 대분수. 자연수와 분수를 나란히 쓴다(앞에 `과`·`와`를 쓰지 않는다).
/// - 중괄호가 없는 `3/4`처럼 숫자/숫자 꼴(앞뒤가 숫자·점·슬래시가 아닐 때). 날짜 `2026/11/29`는 그대로 둔다.
/// - `1과 1/2`, `2와 3/4`처럼 숫자 뒤에 `과`·`와`가 붙은 대분수도 자연수와 분수를 나란히 그린다.
///
/// - `2^3` / `x^{10}` 거듭제곱(위첨자). 분수 안에도 쓸 수 있다(`{12a^{5}/4a^{2}}`). 지수 뒤에 문자가 오면 `a^{2}b`처럼 중괄호로 끝을 닫는다. `√{12}` 근호(윗줄이 있는 제곱근). 중등 화면에서 쓴다.
/// - `0.3\dot{45}` 순환소수. `\dot{…}` 안의 숫자가 순환마디이고, 마디의 양 끝 숫자 위에 점을 찍는다
///   (마디가 한 자리면 점 하나). 중2 「유리수와 순환소수」에서 쓴다.
///
/// 비(`3 : 4`)는 건드리지 않는다. 분수가 없으면 보통 [Text]와 똑같이 그린다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

final RegExp _mathTokens = RegExp(
  r'\{\s*(?:(\d+)\s+(?=\d+\s*/))?((?:[^{}/]|\{[^{}/]*\})+?)\s*/\s*((?:[^{}/]|\{[^{}/]*\})+?)\s*\}'
  r'|(\d+)(?:과|와)\s(\d+)/(\d+)(?![\d/])'
  r'|(?<![\d./])(\d+)/(\d+)(?![\d/])'
  r'|\^(\{[^{}]+\}|-?[0-9A-Za-z]+)'
  r'|√\{([^{}]+)\}'
  r'|\\dot\{(\d+)\}',
);

/// 문자열에 쌓아 그릴 분수가 있는지.
bool elemHasFraction(String s) => s.contains('/') && _mathTokens.hasMatch(s);

/// 분수·거듭제곱·근호 중 하나라도 쌓아 그릴 것이 있는지.
bool elemHasMath(String s) =>
    (s.contains('/') || s.contains('^') || s.contains('√') || s.contains(r'\dot{')) && _mathTokens.hasMatch(s);

/// 화면에 읽어 줄 글(스크린리더용). 분수는 「분자분의분모」 꼴로 바꾼다.
String elemSpokenMath(String s) => s
    .replaceAllMapped(elemRepeatingPattern, (m) => elemRepeatingSpoken(m[1]!, m[2]!, m[3]!))
    .replaceAllMapped(_mathTokens, (m) {
      if (m[9] != null) {
        final e = m[9]!.replaceAll(RegExp(r'^\{|\}$'), '');
        return switch (e) { '2' => ' 제곱', '3' => ' 세제곱', _ => ' $e제곱' };
      }
      if (m[10] != null) return '루트 ${m[10]}';
      if (m[11] != null) return m[11]!;
      final whole = m[1] ?? m[4];
      final n = m[2] ?? m[5] ?? m[7]!;
      final d = m[3] ?? m[6] ?? m[8]!;
      return '${whole == null ? '' : '$whole과 '}$d분의 $n';
    });

/// [Text]를 그대로 대신하는 함수. 분수가 있으면 가로 분수선이 들어간 [Text.rich]를 돌려준다.
Text elemMathText(
  String s, {
  Key? key,
  TextStyle? style,
  TextAlign? textAlign,
  int? maxLines,
  TextOverflow? overflow,
  bool? softWrap,
}) {
  if (!elemHasMath(s)) {
    return Text(s, key: key, style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow, softWrap: softWrap);
  }
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in _mathTokens.allMatches(s)) {
    if (m.start > last) spans.add(TextSpan(text: s.substring(last, m.start)));
    if (m[9] != null) {
      spans.add(WidgetSpan(alignment: PlaceholderAlignment.top, child: ElemSuperscript(m[9]!.replaceAll(RegExp(r'^\{|\}$'), ''))));
      last = m.end;
      continue;
    }
    if (m[10] != null) {
      spans.add(WidgetSpan(alignment: PlaceholderAlignment.middle, child: ElemRadical(m[10]!)));
      last = m.end;
      continue;
    }
    if (m[11] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: ElemRepeatingBlock(m[11]!, key: ValueKey('elem-rep-${m[11]}')),
      ));
      last = m.end;
      continue;
    }
    final whole = m[1] ?? m[4];
    final n = m[2] ?? m[5] ?? m[7]!;
    final d = m[3] ?? m[6] ?? m[8]!;
    if (whole != null) spans.add(TextSpan(text: whole));
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: ElemStackedFraction(numerator: n, denominator: d, key: ValueKey('elem-frac-$n-$d')),
      ),
    );
    last = m.end;
  }
  if (last < s.length) spans.add(TextSpan(text: s.substring(last)));
  return Text.rich(
    TextSpan(children: spans),
    key: key,
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    softWrap: softWrap,
    semanticsLabel: elemSpokenMath(s),
  );
}

/// 분자 / 가로선 / 분모. 주변 글자 크기에 맞춰 조금 작게 그린다.
class ElemStackedFraction extends StatelessWidget {
  const ElemStackedFraction({super.key, required this.numerator, required this.denominator});

  final String numerator;
  final String denominator;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = (base.fontSize ?? 16) * 0.82;
    final color = base.color ?? Colors.black;
    final part = base.copyWith(fontSize: size, height: 1.05, fontWeight: FontWeight.w800, decoration: TextDecoration.none);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            elemMathText(numerator, textAlign: TextAlign.center, softWrap: false, style: part),
            Container(height: (size / 11).clamp(1.2, 2.4), margin: const EdgeInsets.symmetric(vertical: 1), color: color),
            elemMathText(denominator, textAlign: TextAlign.center, softWrap: false, style: part),
          ],
        ),
      ),
    );
  }
}
/// 위첨자(거듭제곱의 지수). 앞 글자 오른쪽 위에 작게 올린다.
class ElemSuperscript extends StatelessWidget {
  const ElemSuperscript(this.exponent, {super.key});

  final String exponent;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = (base.fontSize ?? 16) * 0.62;
    return Padding(
      padding: const EdgeInsets.only(left: 1, right: 1),
      child: Text(
        exponent,
        softWrap: false,
        style: base.copyWith(fontSize: size, height: 1.0, fontWeight: FontWeight.w800, decoration: TextDecoration.none),
      ),
    );
  }
}

/// 근호: √ 기호 뒤의 수식 위에 윗줄을 긋는다.
class ElemRadical extends StatelessWidget {
  const ElemRadical(this.radicand, {super.key});

  final String radicand;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final color = base.color ?? Colors.black;
    final size = base.fontSize ?? 16;
    final body = base.copyWith(decoration: TextDecoration.none);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('√', style: body.copyWith(fontWeight: FontWeight.w800)),
        Container(
          key: ValueKey('elem-radical-$radicand'),
          padding: const EdgeInsets.only(left: 1, right: 2),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: color, width: (size / 12).clamp(1.2, 2.2))),
          ),
          child: elemMathText(radicand, softWrap: false, style: body),
        ),
      ],
    );
  }
}

/// 순환마디: 마디의 첫 숫자와 끝 숫자 위에 점을 찍는다(한 자리면 점 하나).
class ElemRepeatingBlock extends StatelessWidget {
  const ElemRepeatingBlock(this.digits, {super.key});

  final String digits;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = base.fontSize ?? 16;
    final color = base.color ?? Colors.black;
    final body = base.copyWith(decoration: TextDecoration.none);
    final dot = (size * 0.2).clamp(2.6, 6.0);
    Widget digit(int i) {
      final text = Text(digits[i], style: body, softWrap: false);
      if (i != 0 && i != digits.length - 1) return text;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            key: ValueKey('elem-rep-dot-$i'),
            width: dot,
            height: dot,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          text,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [for (var i = 0; i < digits.length; i++) digit(i)],
    );
  }
}
