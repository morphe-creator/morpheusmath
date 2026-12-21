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
/// - `lim_{x→2}` 극한 기호. `lim` 아래에 작은 글씨로 `x→2`(`x→2+` · `x→2−` · `x→∞`)를 적는다. 고2 「함수의 극한과 연속」에서 쓴다.
/// - `∫_{0}{2}` 정적분 기호. 첫 중괄호가 아래끝, 둘째 중괄호가 위끝이고, ∫ 아래 · 위에 작은 글씨로 쌓아 적는다. 고2 「적분」에서 쓴다.
/// - `∑_{k=1}{n}` 합의 기호. 첫 중괄호(`k=1`)를 ∑ 아래에, 둘째 중괄호(`n`)를 ∑ 위에 작은 글씨로 쌓아 적는다. 고2 「수열」에서 쓴다.
///
/// - `log_{2} 8` · `log_{1/2} x` · `log_{a} b` 로그. 「log」 오른쪽 아래에 밑을 작게 적는다(밑이 분수면 작게 쌓는다).
///   상용로그는 밑 없이 `log 2`로 쓴다. 고2 「지수함수와 로그함수」에서 쓴다.
/// - `³√{8}` · `⁴√{16}` · `ⁿ√{a}` 거듭제곱근. 위첨자 숫자(또는 ⁿ)를 근호 바로 앞에 쓰면 근호의 왼쪽 위 꺾인 곳에 작게 얹는다.
/// - `2^{2/3}` · `3^{x+1}` 분수 · 식 지수. 지수 안의 `2/3`은 작은 분수로 쌓는다(정수 지수는 `2³` · `2⁻³` 위첨자 글자로 쓴다).
///
/// - `f(x) = cases{2x + 1 | x < 1 ; x² + k | x ≥ 1}` 교과서식 구간함수. 왼쪽에 줄 수만큼 큰 중괄호를 직접 그리고,
///   줄마다 「식 (조건)」을 열을 맞춰 쌓는다([ElemPiecewiseView]). 문법은 [elemSplitPiecewise] 참고.
///
/// 비(`3 : 4`)는 건드리지 않는다. 분수가 없으면 보통 [Text]와 똑같이 그린다.
library;

import 'dart:math' show min;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_piecewise.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_vector_text.dart';

export 'package:morpheusmath/features/math_training/elementary/domain/elem_piecewise.dart'
    show ElemPiecewise, ElemPiecewiseRow, elemHasPiecewise, elemSplitPiecewise;

/// 빈칸 · 문자 기호(□ ■ △ ▲ ○ ● ◇ ◆ ☆ ★ ◎ · ㉠~㉻ · ⓐ~ⓩ). 분수의 분자 · 분모 자리에 올 수 있다(`□/6` · `9/△` · `▲/●` · `㉠/12`).
const String _symCls = r'□■△▲▽▼○●◇◆☆★◎\u3260-\u327B\u24D0-\u24E9';

/// 숫자 · 기호 분수 한 덩어리(분자 `\d+|기호`, 분모 `\d+|기호|(식)`). [_mathTokens]의 7 · 8번 묶음.
final String _plainFraction = '(?<![\\d./])(\\d+|[$_symCls])/(\\d+|[$_symCls]|\\(\\s*[\\da-z\\s+\\-−×÷·.$_symCls]+\\))(?![\\d/])';

/// 분수 슬래시의 다른 모양(전각 `／` · 분수 슬래시 `⁄` · 나눗셈 슬래시 `∕`)을 보통 `/`로 맞춘다.
final RegExp _altSlash = RegExp('[／⁄∕]');
String _normSlash(String s) => s.replaceAll(_altSlash, '/');

/// 식이 분모인 `1/(3 × □)`에서 바깥 괄호를 벗긴다. 괄호가 아니면 그대로.
String _denomPlain(String d) => d.startsWith('(') && d.endsWith(')') ? d.substring(1, d.length - 1).trim() : d;

final RegExp _mathTokens = RegExp(
  // 분자 · 분모 안의 중괄호 묶음은 분수(`{{7/2} − 1/3}`)도 받는다(바깥 `/` 하나가 이 분수의 가로선).
  r'\{\s*(?:(\d+)\s+(?=\d+\s*/))?((?:[^{}/]|\{(?:[^{}]|\{[^{}]*\})*\})+?)\s*/\s*((?:[^{}/]|\{(?:[^{}]|\{[^{}]*\})*\})+?)\s*\}'
  r'|(\d+)(?:과|와)\s(\d+)/(\d+)(?![\d/])'
  // 7 · 8: 숫자 분수 `3/4` · 빈칸 기호 분수 `□/6` · `9/△` · `▲/●` · 식 분모 `1/(3 × □)`(분모 바깥 괄호는 벗기고 쌓는다).
  '|$_plainFraction'
  r'|\^(\{(?:[^{}]|\{[^{}]*\})+\}|-?[0-9A-Za-z]+)'
  r'|√\{((?:[^{}]|\{[^{}]*\})+)\}'
  r'|\\dot\{(\d+)\}'
  r'|lim_\{([^{}]+)\}'
  r'|∫_\{((?:[^{}]|\{[^{}]*\})+)\}\{((?:[^{}]|\{[^{}]*\})+)\}'
  // 15: 로그의 밑 `log_{2}` · 16 · 17: 거듭제곱근 `³√{8}`(16 근호 앞 위첨자 지수, 17 근호 안).
  r'|log_\{([^{}]+)\}'
  r'|([⁰¹²³⁴⁵⁶⁷⁸⁹ⁿᵐ]+)√\{((?:[^{}]|\{[^{}]*\})+)\}'
  // 18 · 19: 합의 기호 `∑_{k=1}{n}`(18 아래끝, 19 위끝).
  r'|∑_\{([^{}]+)\}\{([^{}]+)\}'
  // 벡터 `a⃗` · `AB⃗`(고3 기하): 글자 뒤 화살표 결합 문자(U+20D7). 이름 붙은 묶음 vec(번호 묶음 뒤에 둔다).
  r'|(?<vec>[A-Z]{1,2}|[a-z0])\u20D7',
);

/// 합의 기호 `∑_{k=1}{n}`을 읽는 소리: 「시그마 k는 1부터 n까지」.
String elemSigmaSpoken(String lower, String upper) {
  String ops(String t) => t.replaceAll('−', ' 빼기 ').replaceAll('+', ' 더하기 ').replaceAll(RegExp(r' +'), ' ').trim();
  final at = lower.indexOf('=');
  final up = ops(upper);
  if (at < 0) return ' 시그마 ${ops(lower)}부터 $up까지 ';
  return ' 시그마 ${lower.substring(0, at).trim()}는 ${ops(lower.substring(at + 1))}부터 $up까지 ';
}

/// 거듭제곱근 지수(위첨자 글자)를 보통 글자로: ³ → 3, ⁿ → n.
String elemRootIndexPlain(String sup) {
  const sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';
  return [for (final ch in sup.split('')) ch == 'ⁿ' ? 'n' : ch == 'ᵐ' ? 'm' : '${sups.indexOf(ch)}'].join();
}

/// 문자열에 쌓아 그릴 분수가 있는지.
bool elemHasFraction(String s) {
  s = _normSlash(s);
  return s.contains('/') && _mathTokens.hasMatch(s);
}

/// 분수·거듭제곱·근호 중 하나라도 쌓아 그릴 것이 있는지.
bool elemHasMath(String s) => _hasMath(_normSlash(s));

bool _hasMath(String s) =>
    ((s.contains('/') || s.contains('^') || s.contains('√') || s.contains(r'\dot{') || s.contains('lim_{') || s.contains('∫_{') || s.contains('∑_{') || s.contains('log_{')) && _mathTokens.hasMatch(s)) ||
    elemHasPiecewise(s) ||
    s.contains('\u20D7');

/// 유니코드 아래첨자(₀ · ᵢ 등). 앱 기본 글꼴(Roboto · Noto Sans KR)에 글리프가 없어
/// 빈 네모로 보이므로, 같은 뜻의 보통 글자(0 · i)를 작게 내려 그린다.
final RegExp _unicodeSub = RegExp(r'[₀₁₂₃₄₅₆₇₈₉₊₋ₐₑₒₓₕₖₗₘₙₚₛₜᵢⱼ]');

const Map<String, String> _subPlain = {
  '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4',
  '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9',
  '₊': '+', '₋': '−',
  'ₐ': 'a', 'ₑ': 'e', 'ₒ': 'o', 'ₓ': 'x',
  'ₕ': 'h', 'ₖ': 'k', 'ₗ': 'l', 'ₘ': 'm', 'ₙ': 'n',
  'ₚ': 'p', 'ₛ': 's', 'ₜ': 't', 'ᵢ': 'i', 'ⱼ': 'j',
};

bool elemHasUnicodeSub(String s) => _unicodeSub.hasMatch(s);

/// 아래첨자만 작은 보통 글자로 바꾼 [InlineSpan] 목록. 나머지 글은 그대로 둔다.
List<InlineSpan> elemPlainSpans(String s, [Widget Function(Widget)? wrap]) {
  if (!elemHasUnicodeSub(s)) return [TextSpan(text: s)];
  final spans = <InlineSpan>[];
  final buf = StringBuffer();
  void flush() {
    if (buf.isEmpty) return;
    spans.add(TextSpan(text: buf.toString()));
    buf.clear();
  }

  Widget box(String plain) {
    final child = Transform.translate(
      offset: const Offset(0, 3),
      child: Text(plain, textScaler: const TextScaler.linear(0.72), style: const TextStyle(height: 1)),
    );
    return wrap == null ? child : wrap(child);
  }

  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    final plain = _subPlain[ch];
    if (plain == null) {
      buf.write(ch);
      continue;
    }
    flush();
    spans.add(WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: box(plain),
    ));
  }
  flush();
  return spans;
}

/// 극한 기호 아래 글(`x→2+`)을 읽는 소리: 「x가 오른쪽에서 2(으)로 갈 때의 극한」처럼.
String _limSpoken(String sub) {
  final at = sub.indexOf('→');
  if (at < 0) return '극한 $sub ';
  final v = sub.substring(0, at).trim();
  var to = sub.substring(at + 1).trim();
  var side = '';
  if (to.length > 1 && (to.endsWith('+') || to.endsWith('−'))) {
    side = to.endsWith('+') ? '오른쪽에서 ' : '왼쪽에서 ';
    to = to.substring(0, to.length - 1);
  }
  final target = switch (to) { '∞' => '무한대', '−∞' => '음의 무한대', _ => to };
  return '$v가 $side$target(으)로 갈 때의 극한 ';
}

/// 화면에 읽어 줄 글(스크린리더용). 분수는 「분자분의분모」 꼴로 바꾼다.
String elemSpokenMath(String s) => s.contains('cases{') ? elemPiecewiseSpoken(s, _spokenMathFlat) : _spokenMathFlat(s);

String _spokenMathFlat(String s) => _normSlash(s)
    .replaceAllMapped(elemRepeatingPattern, (m) => elemRepeatingSpoken(m[1]!, m[2]!, m[3]!))
    .replaceAllMapped(_mathTokens, (m) {
      if (m[9] != null) {
        final e = m[9]!.replaceAll(RegExp(r'^\{|\}$'), '');
        if (e.contains('{')) return ' ${elemSpokenMath(e)}제곱';
        return switch (e) { '2' => ' 제곱', '3' => ' 세제곱', _ => ' $e제곱' };
      }
      if (m[10] != null) return '루트 ${elemSpokenMath(m[10]!)}';
      if (m[11] != null) return m[11]!;
      if (m[12] != null) return _limSpoken(m[12]!);
      if (m[13] != null) return '${elemSpokenMath(m[13]!)}부터 ${elemSpokenMath(m[14]!)}까지 적분 ';
      if (m[15] != null) return '로그 ${elemSpokenMath(m[15]!)}의 ';
      if (m[16] != null) return '${elemRootIndexPlain(m[16]!)}제곱근 ${elemSpokenMath(m[17]!)}';
      if (m[18] != null) return elemSigmaSpoken(m[18]!, m[19]!);
      if (m is RegExpMatch && m.namedGroup('vec') != null) return ' 벡터 ${m.namedGroup('vec')} ';
      final whole = m[1] ?? m[4];
      final n = m[2] ?? m[5] ?? m[7]!;
      final d = m[3] ?? m[6] ?? _denomPlain(m[8]!);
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
  s = _normSlash(s);
  if (!elemHasMath(s) && !elemHasUnicodeSub(s)) {
    return Text(s, key: key, style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow, softWrap: softWrap);
  }
  if (!elemHasMath(s)) {
    return Text.rich(
      TextSpan(children: elemPlainSpans(s, style == null ? null : (w) => DefaultTextStyle.merge(style: style, child: w))),
      key: key,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
  // 분수 · 지수 · 근호 위젯은 둘레 글의 [style]을 물려받는다(WidgetSpan 안은 Text.rich의 style이 닿지 않는다).
  Widget inline(Widget child) => style == null ? child : DefaultTextStyle.merge(style: style, child: child);
  final spans = <InlineSpan>[];
  for (final g in elemSplitPiecewise(s)) {
    final c = g.cases;
    if (c == null) {
      spans.addAll(_mathSpans(g.text!, inline));
      continue;
    }
    // 큰 중괄호의 가운데(이름표 `=` 의 높이)를 둘레 글줄의 가운데에 맞춘다.
    spans.add(WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: inline(ElemPiecewiseView(c, key: ValueKey('elem-cases-${c.source}'))),
    ));
  }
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

/// [elemMathText] 에 대사 강조 「**핵심어**」 를 더한 판. 강조가 없으면 [elemMathText] 와 똑같다.
/// 강조 조각은 [emphasisStyle] 을 덧입고, 별표는 화면 · 읽기 이름에서 모두 빠진다.
Text elemEmphasisText(
  String s, {
  Key? key,
  TextStyle? style,
  required TextStyle emphasisStyle,
}) {
  if (!elemHasEmphasis(s)) return elemMathText(s, key: key, style: style);
  // 구간함수 위젯과 섞이면 강조 없이 그린다(사회 · 과학 대사에서는 쓰지 않는 꼴).
  if (s.contains('cases{')) return elemMathText(elemStripEmphasis(s), key: key, style: style);
  s = _normSlash(s);
  Widget inline(Widget child) => style == null ? child : DefaultTextStyle.merge(style: style, child: child);
  List<InlineSpan> piece(String t) => elemHasMath(t) ? _mathSpans(t, inline) : elemPlainSpans(t, style == null ? null : inline);
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in elemEmphasisPattern.allMatches(s)) {
    if (m.start > last) spans.addAll(piece(s.substring(last, m.start)));
    spans.add(TextSpan(style: emphasisStyle, children: piece(m[1]!)));
    last = m.end;
  }
  if (last < s.length) spans.addAll(piece(s.substring(last)));
  final plain = elemStripEmphasis(s);
  return Text.rich(
    TextSpan(children: spans),
    key: key,
    style: style,
    semanticsLabel: elemHasMath(plain) ? elemSpokenMath(plain) : null,
  );
}

/// 구간함수가 아닌 글 조각의 분수 · 지수 · 근호 · 순환마디 · 극한 기호를 글줄 조각으로.
List<InlineSpan> _mathSpans(String s, Widget Function(Widget) inline) {
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in _mathTokens.allMatches(s)) {
    if (m.start > last) spans.addAll(elemPlainSpans(s.substring(last, m.start), inline));
    if (m[9] != null) {
      final ex = m[9]!.replaceAll(RegExp(r'^\{|\}$'), '');
      // 쌓는 지수(분수 · 근호)는 기준선 위에 올려 앉힌다 — 위 정렬이면 키가 커서 곱셈(2·□/3, 3√2)처럼 보인다.
      final tallEx = ex.contains('/') || ex.contains('√{');
      spans.add(WidgetSpan(
        alignment: tallEx ? PlaceholderAlignment.aboveBaseline : PlaceholderAlignment.top,
        baseline: tallEx ? TextBaseline.alphabetic : null,
        child: inline(ElemSuperscript(ex)),
      ));
      last = m.end;
      continue;
    }
    if (m[10] != null) {
      spans.add(WidgetSpan(alignment: PlaceholderAlignment.middle, child: inline(ElemRadical(m[10]!))));
      last = m.end;
      continue;
    }
    if (m[11] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: inline(ElemRepeatingBlock(m[11]!, key: ValueKey('elem-rep-${m[11]}'))),
      ));
      last = m.end;
      continue;
    }
    if (m[12] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: inline(ElemLimit(m[12]!, key: ValueKey('elem-lim-${m[12]}'))),
      ));
      last = m.end;
      continue;
    }
    if (m[13] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: inline(ElemIntegral(lower: m[13]!, upper: m[14]!, key: ValueKey('elem-int-${m[13]}-${m[14]}'))),
      ));
      last = m.end;
      continue;
    }
    if (m[15] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: inline(ElemLogBase(m[15]!, key: ValueKey('elem-log-${m[15]}'))),
      ));
      last = m.end;
      continue;
    }
    if (m[16] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: inline(ElemRadical(m[17]!, index: elemRootIndexPlain(m[16]!))),
      ));
      last = m.end;
      continue;
    }
    if (m.namedGroup('vec') != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: inline(ElemVectorText(m.namedGroup('vec')!)),
      ));
      last = m.end;
      continue;
    }
    if (m[18] != null) {
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: inline(ElemIntegral(lower: m[18]!, upper: m[19]!, sign: '∑', key: ValueKey('elem-sum-${m[18]}-${m[19]}'))),
      ));
      last = m.end;
      continue;
    }
    final whole = m[1] ?? m[4];
    // 분자 · 분모를 통째로 감싼 묶음 괄호(`{1/{1 + {1/x}}}`의 `{1 + {1/x}}`)는 벗겨서 그린다.
    final n = elemUngroupBraces(m[2] ?? m[5] ?? m[7]!);
    final d = elemUngroupBraces(m[3] ?? m[6] ?? _denomPlain(m[8]!));
    if (whole != null) spans.add(TextSpan(text: whole));
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: inline(ElemStackedFraction(numerator: n, denominator: d, key: ValueKey('elem-frac-$n-$d'))),
      ),
    );
    last = m.end;
  }
  if (last < s.length) spans.addAll(elemPlainSpans(s.substring(last), inline));
  return spans;
}

/// 식 전체를 감싼 묶음 괄호 하나를 벗긴다: `{1 + {1/x}}` → `1 + {1/x}`.
/// 그 자체가 분수(`{1/x}`)이거나 바깥 괄호가 끝까지 한 묶음이 아니면(`{1/2} + {1/3}`) 그대로 둔다.
String elemUngroupBraces(String s) {
  final t = s.trim();
  if (t.length < 2 || !t.startsWith('{') || !t.endsWith('}')) return s;
  var depth = 0;
  for (var i = 0; i < t.length; i++) {
    final ch = t[i];
    if (ch == '{') depth++;
    if (ch == '}') depth--;
    if (depth == 0 && i < t.length - 1) return s;
    if (depth == 1 && ch == '/') return s;
  }
  return t.substring(1, t.length - 1);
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
    final style = base.copyWith(fontSize: size, height: 1.0, fontWeight: FontWeight.w800, decoration: TextDecoration.none);
    return Padding(
      padding: const EdgeInsets.only(left: 1, right: 1),
      // 분수 지수(`2/3` · `m/n`)는 지수 크기 그대로 작게 쌓고, 지수 안 로그(`2log_{2} 3`)도 같은 크기로 그린다.
      // 지수 안 빈칸 · 근호(`□/3` · `√{2}`)도 같은 크기로 쌓거나 근호로 그린다.
      child: exponent.contains('/') || exponent.contains('log_{') || exponent.contains('√{')
          ? elemMathText(exponent.replaceAllMapped(RegExp(r'([0-9A-Za-z□√]+)/([0-9A-Za-z□√]+)'), (m) => '{${m[1]}/${m[2]}}'), softWrap: false, style: style)
          : Text(exponent, softWrap: false, style: style),
    );
  }
}

/// 근호: 근호 기호를 직접 그리고, 그 끝에서 이어지는 가로 막대가 근호 안 식 전체를 덮는다.
///
/// 글꼴의 `√` 글자는 글꼴마다 높이가 달라 막대와 이어지지 않으므로 쓰지 않는다.
/// 근호 안에 분수처럼 높은 식이 오면 기호도 그만큼 길어진다.
class ElemRadical extends StatelessWidget {
  const ElemRadical(this.radicand, {super.key, this.index});

  final String radicand;

  /// 거듭제곱근의 지수(`³√{8}`의 3). null이면 제곱근(지수를 적지 않는다).
  final String? index;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final color = base.color ?? Colors.black;
    final size = base.fontSize ?? 16;
    final stroke = (size / 14).clamp(1.2, 2.4);
    final signWidth = size * 0.55;
    final body = base.copyWith(decoration: TextDecoration.none, height: 1.15);
    final core = Padding(
      padding: EdgeInsets.only(top: stroke + 1, left: 1, right: 1),
      child: CustomPaint(
        painter: _RadicalSignPainter(color: color, stroke: stroke, signWidth: signWidth),
        child: Padding(
          padding: EdgeInsets.only(left: signWidth),
          child: Container(
            key: ValueKey('elem-radical-$radicand'),
            padding: EdgeInsets.only(left: 2, right: 2, top: size * 0.06),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: color, width: stroke)),
            ),
            child: DefaultTextStyle.merge(
              style: body,
              child: elemMathText(radicand, softWrap: false, style: body),
            ),
          ),
        ),
      ),
    );
    final n = index;
    if (n == null) return core;
    // 지수는 근호 왼쪽 위 꺾인 곳에 작게 얹는다(교과서 ⁿ√a 모양).
    final small = base.copyWith(fontSize: size * 0.52, height: 1.0, fontWeight: FontWeight.w800, decoration: TextDecoration.none);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 1, bottom: size * 0.5),
          child: Text(n, key: ValueKey('elem-radical-index-$n'), softWrap: false, style: small),
        ),
        Transform.translate(offset: Offset(-size * 0.14, 0), child: core),
      ],
    );
  }
}

/// 근호 기호(짧은 꺾임 → 아래로 → 위로 올라가 가로 막대 왼쪽 끝에 닿음).
class _RadicalSignPainter extends CustomPainter {
  const _RadicalSignPainter({required this.color, required this.stroke, required this.signWidth});

  final Color color;
  final double stroke;
  final double signWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final top = stroke / 2;
    final path = Path()
      ..moveTo(0, h * 0.6)
      ..lineTo(signWidth * 0.3, h * 0.5)
      ..lineTo(signWidth * 0.62, h - stroke / 2)
      ..lineTo(signWidth, top)
      ..lineTo(signWidth + stroke, top);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RadicalSignPainter old) => old.color != color || old.stroke != stroke || old.signWidth != signWidth;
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
    final body = base.copyWith(decoration: TextDecoration.none, height: 1.1);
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

/// 극한 기호: 「lim」을 글줄에 맞춰 쓰고, 그 아래 가운데에 작은 글씨로 `x→2` 같은 다가가는 모양을 적는다.
/// 글줄 맞춤은 「lim」의 기준선이라 둘레 글과 같은 높이로 읽힌다.
class ElemLimit extends StatelessWidget {
  const ElemLimit(this.approach, {super.key});

  /// `x→2`, `x→2+`, `x→∞` 처럼 lim 아래에 적는 글.
  final String approach;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = base.fontSize ?? 16;
    final body = base.copyWith(decoration: TextDecoration.none, height: 1.05);
    final small = base.copyWith(fontSize: size * 0.58, height: 1.0, fontWeight: FontWeight.w700, decoration: TextDecoration.none);
    return Padding(
      padding: const EdgeInsets.only(left: 1, right: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('lim', style: body, softWrap: false),
          Text(approach, style: small, softWrap: false),
        ],
      ),
    );
  }
}

/// 로그: 「log」를 글줄에 맞춰 쓰고, 오른쪽 아래에 밑을 작게 적는다(`log_{2}` → log₂, 밑이 분수면 작게 쌓는다).
class ElemLogBase extends StatelessWidget {
  const ElemLogBase(this.base, {super.key});

  /// 로그의 밑(`2`, `a`, `1/2`).
  final String base;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final size = style.fontSize ?? 16;
    final body = style.copyWith(decoration: TextDecoration.none);
    final small = style.copyWith(fontSize: size * 0.6, height: 1.0, fontWeight: FontWeight.w800, decoration: TextDecoration.none);
    return Padding(
      padding: const EdgeInsets.only(left: 1, right: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('log', style: body, softWrap: false),
          Transform.translate(
            offset: Offset(1, size * (base.contains('/') ? 0.42 : 0.24)),
            child: elemMathText(base, softWrap: false, style: small),
          ),
        ],
      ),
    );
  }
}

/// 정적분 기호: 큰 ∫ 위에 위끝, 아래에 아래끝을 작은 글씨로 쌓는다(`∫_{a}{b}`). 끝에 분수가 와도 쌓아 그린다.
/// [sign]을 `∑`로 주면 합의 기호(`∑_{k=1}{n}`)를 같은 모양으로 쌓는다.
class ElemIntegral extends StatelessWidget {
  const ElemIntegral({super.key, required this.lower, required this.upper, this.sign = '∫'});

  /// 가운데 큰 기호(∫ 또는 ∑).
  final String sign;

  /// 아래끝(∫ 아래에 적는 글).
  final String lower;

  /// 위끝(∫ 위에 적는 글).
  final String upper;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = base.fontSize ?? 16;
    final big = base.copyWith(fontSize: size * (sign == '∑' ? 1.3 : 1.45), height: 1.0, decoration: TextDecoration.none);
    final small = base.copyWith(fontSize: size * 0.6, height: 1.0, fontWeight: FontWeight.w700, decoration: TextDecoration.none);
    return Padding(
      padding: const EdgeInsets.only(left: 1, right: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          elemMathText(upper, softWrap: false, style: small),
          Text(sign, style: big, softWrap: false),
          elemMathText(lower, softWrap: false, style: small),
        ],
      ),
    );
  }
}

/// 교과서식 구간함수: 왼쪽에 줄 수만큼 큰 중괄호 `{`를 직접 그리고, 오른쪽에 줄마다 「식 (조건)」을 쌓는다.
///
/// - 식 열과 조건 열은 줄끼리 왼쪽 끝을 맞춘다(식 · 조건 모두 [elemMathText]로 다시 그려 분수 · 지수 · 부등호가 그대로 조판된다).
/// - 이름표(`f(x) =`)가 있으면 이름표의 `=` 높이가 중괄호 가운데의 뾰족한 곳과 같아지도록 맞춘다.
/// - 중괄호는 글꼴 글자가 아니라 [CustomPainter]로 그려서 기기 · 글꼴과 상관없이 같은 모양이다.
/// - 글줄 폭보다 넓으면 통째로 줄여(가로 넘침 없음) 한 덩어리로 보인다.
class ElemPiecewiseView extends StatelessWidget {
  const ElemPiecewiseView(this.cases, {super.key});

  final ElemPiecewise cases;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = base.fontSize ?? 16;
    final color = base.color ?? Colors.black;
    final body = base.copyWith(decoration: TextDecoration.none, height: 1.2);
    final braceWidth = size * 0.5;
    final thick = (size * 0.1).clamp(1.6, 3.6).toDouble();
    final rowGap = size * 0.3;
    final rows = cases.rows;
    final hasCond = rows.any((r) => r.cond.isNotEmpty);

    EdgeInsets cellPad(int i, {double right = 0}) =>
        EdgeInsets.only(top: i == 0 ? 0 : rowGap / 2, bottom: i == rows.length - 1 ? 0 : rowGap / 2, right: right);

    final table = Table(
      key: const ValueKey('elem-cases-table'),
      defaultColumnWidth: const IntrinsicColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (var i = 0; i < rows.length; i++)
          TableRow(children: [
            Padding(
              padding: cellPad(i, right: hasCond ? size * 1.0 : 0),
              child: elemMathText(rows[i].expr, key: ValueKey('elem-cases-expr-$i'), softWrap: false, style: body),
            ),
            if (hasCond)
              Padding(
                padding: cellPad(i),
                child: elemMathText(rows[i].cond.isEmpty ? '' : '(${rows[i].cond})',
                    key: ValueKey('elem-cases-cond-$i'), softWrap: false, style: body),
              ),
          ]),
      ],
    );

    final braced = CustomPaint(
      key: const ValueKey('elem-cases-brace'),
      painter: ElemCurlyBracePainter(color: color, thick: thick, braceWidth: braceWidth),
      child: Padding(
        padding: EdgeInsets.only(left: braceWidth + size * 0.22, top: size * 0.14, bottom: size * 0.14),
        child: table,
      ),
    );

    Widget content = braced;
    if (cases.label.isNotEmpty) {
      // 글줄 상자의 가운데와 `=` 의 가운데(기준선에서 약 0.28em 위)의 차이만큼 이름표를 내려,
      // `=` 가 중괄호 가운데의 뾰족한 곳(줄들 전체의 가운데)과 같은 높이에 오게 한다.
      final tp = TextPainter(
        text: TextSpan(text: cases.label, style: body),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
        maxLines: 1,
      )..layout();
      final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      final scaled = (MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling).scale(size);
      final dy = tp.height / 2 - (baseline - scaled * 0.28);
      tp.dispose();
      content = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(right: size * 0.3),
            child: Transform.translate(
              offset: Offset(0, dy),
              child: elemMathText(cases.label, key: const ValueKey('elem-cases-label'), softWrap: false, style: body),
            ),
          ),
          braced,
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2, vertical: size * 0.1),
      child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: content),
    );
  }
}

/// 수학용 큰 왼쪽 중괄호 `{`: 위아래 끝은 가늘고 팔은 굵게, 가운데는 왼쪽으로 뾰족하게 나온다.
/// 위쪽 반을 채운 모양으로 그리고 아래쪽 반은 위쪽을 뒤집어 그려 위아래가 똑같다.
class ElemCurlyBracePainter extends CustomPainter {
  const ElemCurlyBracePainter({required this.color, required this.thick, required this.braceWidth});

  final Color color;

  /// 팔(세로 부분)의 굵기.
  final double thick;

  /// 중괄호가 차지하는 폭(그림 칸의 왼쪽 끝부터).
  final double braceWidth;

  /// 높이 [h]의 중괄호 위쪽 반(끝 → 팔 → 가운데 뾰족한 곳 → 팔 → 끝).
  Path topHalf(double h) {
    final w = braceWidth;
    final t = thick;
    final thin = t * 0.4;
    final cx = w * 0.55;
    final mid = h / 2;
    final r = min(w * 0.6, h * 0.2);
    return Path()
      ..moveTo(w, 0)
      ..cubicTo(cx + (w - cx) * 0.15, 0, cx - t / 2, r * 0.2, cx - t / 2, r)
      ..lineTo(cx - t / 2, mid - r)
      ..cubicTo(cx - t / 2, mid - r * 0.25, cx * 0.45, mid, 0, mid)
      ..cubicTo(cx * 0.6, mid - thin * 0.2, cx + t / 2, mid - r * 0.3, cx + t / 2, mid - r)
      ..lineTo(cx + t / 2, r)
      ..cubicTo(cx + t / 2, r * 0.35, cx + (w - cx) * 0.4, thin, w, thin)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    if (h <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final top = topHalf(h);
    canvas.drawPath(top, paint);
    canvas.save();
    canvas.translate(0, h);
    canvas.scale(1, -1);
    canvas.drawPath(top, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ElemCurlyBracePainter old) => old.color != color || old.thick != thick || old.braceWidth != braceWidth;
}
