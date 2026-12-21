/// 초등 학습소 「읽어주기」용 글 바꾸기: 화면 글(수식·분수·단위·기호)을 음성 엔진이
/// 자연스럽게 읽을 수 있는 우리말 문장으로 바꾼다. 화면 표시는 바꾸지 않는다.
///
/// 예) `3/4` → `4분의 3`, `1과 3/4` → `1과 4분의 3`, `4 × 6 = □` → `4 곱하기 6은 네모`,
///     `4 L 600 mL` → `4 리터 600 밀리리터`, `12시 50분` → `열두 시 50분`,
///     `(6 + 7) × 8` → `괄호 열고 6 더하기 7 괄호 닫고 곱하기 8`, `28 … 3` → `28, 나머지 3`.
///
/// 순수 함수라 Flutter 없이 시험할 수 있다. 문장 끝 `ㅖ` 다듬기는 `WordTtsService.speakKorean` 이 한다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_piecewise.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech_comb.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech_stat.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech_geo.dart';

/// 순환소수 표기 `0.3\dot{45}`(정수 부분 · 순환하지 않는 부분 · 순환마디).
final RegExp elemRepeatingPattern = RegExp(r'(\d+)\.(\d*)\\dot\{(\d+)\}');

/// 순환소수 읽기: 마디를 펼쳐 숫자 하나씩 읽는다. `0.3\dot{45}` → 「영 점 삼사오사오」,
/// `1.\dot{6}` → 「일 점 육육육」. 끝소리가 화면 표기의 끝 숫자와 같아서 뒤 조사가 그대로 맞는다.
String elemRepeatingSpoken(String whole, String head, String block) {
  String read(String digits) => digits.split('').map((d) => _sinoDigits[int.parse(d)]).join();
  final times = block.length == 1 ? 3 : 2;
  return '${_sino(int.parse(whole))} 점 ${read(head)}${read(block * times)}';
}

const List<String> _sinoDigits = ['영', '일', '이', '삼', '사', '오', '육', '칠', '팔', '구'];

/// 한자어 수 읽기(0~9999): 12 → 십이, 305 → 삼백오.
String _sino(int n) {
  if (n == 0) return '영';
  const units = ['', '십', '백', '천'];
  final ds = '$n'.split('').map(int.parse).toList();
  final out = StringBuffer();
  for (var i = 0; i < ds.length; i++) {
    final d = ds[i];
    final u = units[ds.length - 1 - i];
    if (d == 0) continue;
    out.write(d == 1 && u.isNotEmpty ? u : '${_sinoDigits[d]}$u');
  }
  return out.toString();
}

/// 화면 글 하나를 읽기 좋은 우리말로 바꾼다.
/// 대사 속 강조 표시 「**핵심어**」. 말풍선은 굵게 · 색으로 보여 주고, 읽기 · 인쇄물에서는 별표만 뺀다.
final RegExp elemEmphasisPattern = RegExp(r'\*\*(.+?)\*\*');

/// [s] 에 「**핵심어**」 강조가 있는지.
bool elemHasEmphasis(String s) => s.contains('**') && elemEmphasisPattern.hasMatch(s);

/// 「**핵심어**」 → 「핵심어」(강조 별표만 뺀다).
String elemStripEmphasis(String s) =>
    s.contains('**') ? s.replaceAllMapped(elemEmphasisPattern, (m) => m[1]!) : s;

String elemSpeechText(String raw) {
  var s = elemStripEmphasis(raw).replaceAll('\r', '').replaceAll('\n', '. ');
  // 교과서식 구간함수 `f(x) = cases{2x + 1 | x < 1 ; x² | x ≥ 1}` → 「f(x)는 x < 1일 때 2x + 1, x ≥ 1일 때 x²」.
  s = elemPiecewiseSpoken(s);
  s = s.replaceAll(RegExp('[「」『』"]'), '');
  // 순환소수 `0.3\dot{45}` → 「영 점 삼사오사오」(n > 9999 인 정수 부분은 쓰지 않는다).
  s = s.replaceAllMapped(elemRepeatingPattern, (m) => elemRepeatingSpoken(m[1]!, m[2]!, m[3]!));
  // 펼친 순환소수 `0.272727…` 바로 뒤에 조사가 붙으면 말줄임에서 쉬지 않는다(「…의」 → 「의」).
  s = s.replaceAllMapped(RegExp(r'(\d\.\d+)…(?=[가-힣])'), (m) => m[1]!);
  // 문자가 든 부등식 `2x − 1 < 5` → 「2x − 1은 5보다 작다」(수끼리 비교 `3 > 2` 는 그대로).
  s = _inequalities(s);
  s = s.replaceAll('O/X', '오 또는 엑스');
  // 경우의 수(고3) ₅C₂ · ₃H₄ · ₄Π₂ · 5! · 3⁴ → 「5 씨 2」 · 「3 에이치 4」 · 「4 파이 2」 · 「5 팩토리얼」 · 「3의 4제곱」.
  s = elemCombSpoken(s);
  // 통계(고3) X̄ · σ · E(X) · V(X) · |Z| → 「엑스 바」 · 「시그마」 · 「X의 기댓값」 · 「X의 분산」 · 「Z의 절댓값」.
  s = elemStatSpoken(s);
  // 기하(고3) a⃗ · AB⃗ · |a⃗| · a⃗ · b⃗ → 「벡터 a」 · 「벡터 AB」 · 「벡터 a의 크기」 · 「벡터 a, 벡터 b의 내적」.
  s = elemGeoSpoken(s);
  // 삼각비 `sin A`, `cos 30°`, `tan x` → 「사인 에이」, 「코사인 30도」, 「탄젠트 엑스」.
  // 삼각함수(고2) `2sin 3x` → 「2 사인 3엑스」, `sin²θ` → 「사인 제곱 세타」.
  s = s.replaceAllMapped(RegExp(r'(?<![A-Za-z])(sin|cos|tan)([²³]?)(?![A-Za-z])'), (m) {
    final name = const {'sin': '사인', 'cos': '코사인', 'tan': '탄젠트'}[m[1]]!;
    final pre = m.start > 0 && RegExp(r'[0-9)}]').hasMatch(s[m.start - 1]) ? ' ' : '';
    return switch (m[2]) { '²' => '$pre$name 제곱 ', '³' => '$pre$name 세제곱 ', _ => '$pre$name' };
  });
  // `l // m // n` 처럼 이어 써도 모두 「평행」(겹치는 짝을 위해 바뀌지 않을 때까지).
  for (var prev = ''; prev != s;) {
    prev = s;
    s = s.replaceAllMapped(RegExp(r'([A-Za-z])\s*//\s*([A-Za-z])'), (m) => '${m[1]} 평행 ${m[2]}');
  }

  // 좌표 `(6, −24)` → 「6 콤마 마이너스 24」(괄호는 읽지 않는다). 순서쌍 `(x, y)` 도 같다.
  s = s.replaceAllMapped(
    RegExp(r'\(\s*([+\-−]?\d+(?:\.\d+)?|□|[a-z])\s*,\s*([+\-−]?\d+(?:\.\d+)?|□|[a-z])\s*\)'),
    (m) => ' ${m[1]} 콤마 ${m[2]}',
  );
  // 함숫값 `f(3)`, `f(x)` → 「에프 3」, 「에프 엑스」(괄호는 읽지 않는다).
  s = s.replaceAllMapped(RegExp(r'(?<![A-Za-z])f\(\s*([^()]+?)\s*\)'), (m) {
    final next = m.end < s.length ? s.codeUnitAt(m.end) : 0;
    return ' 에프 ${m[1]}${next >= 0xAC00 && next <= 0xD7A3 ? '' : ' '}';
  });

  // 1-P) 확률(고3 확률과 통계). 괄호를 읽기 전에 바꾼다.
  // 조합 · 순열 `₅C₂` · `ₙCᵣ` · `₄P₂` → 「5 C 2」 · 「n C r」 · 「4 P 2」, 독립시행 지수 `pʳ(1 − p)ⁿ⁻ʳ` → 「p의 r제곱 (1 − p)의 n 빼기 r제곱」,
  // 조건부확률 `P(B|A)` → 「P B 바 A」, 확률 `P(A ∩ B)` → 「P A 교집합 B」, 여사건 `Aᶜ` → 「A 여사건」, `∪` → 「합집합」.
  s = s.replaceAllMapped(RegExp(r'([₀₁₂₃₄₅₆₇₈₉ₙₘ]+)([CP])([₀₁₂₃₄₅₆₇₈₉ᵣₖₓ]+)'), (m) {
    const plain = {
      '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4', '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9',
      'ₙ': 'n', 'ₘ': 'm', 'ᵣ': 'r', 'ₖ': 'k', 'ₓ': 'x',
    };
    String t(String x) => [for (final ch in x.split('')) plain[ch]].join();
    return ' ${t(m[1]!)} ${m[2]} ${t(m[3]!)} ';
  });
  s = s.replaceAllMapped(RegExp(r'([0-9A-Za-z)])([ⁿᵏᵐ])⁻([ʳᵏ])'), (m) {
    const plain = {'ⁿ': 'n', 'ᵏ': 'k', 'ᵐ': 'm', 'ʳ': 'r'};
    return '${m[1]}의 ${plain[m[2]]} 빼기 ${plain[m[3]]}제곱 ';
  });
  s = s.replaceAllMapped(RegExp(r'([0-9A-Za-z)])ʳ'), (m) => '${m[1]}의 r제곱 ');
  s = s.replaceAllMapped(RegExp(r'P\(([^()|]+)\|([^()|]+)\)'), (m) {
    final next = m.end < s.length ? s.codeUnitAt(m.end) : 0;
    return ' P ${m[1]!.trim()} 바 ${m[2]!.trim()}${next >= 0xAC00 && next <= 0xD7A3 ? '' : ' '}';
  });
  s = s.replaceAllMapped(RegExp(r'(?<![A-Za-z])P\(([^()]+)\)'), (m) {
    final next = m.end < s.length ? s.codeUnitAt(m.end) : 0;
    return ' P ${m[1]!.trim()}${next >= 0xAC00 && next <= 0xD7A3 ? '' : ' '}';
  });
  s = s.replaceAll('ᶜ', ' 여사건').replaceAll('∪', ' 합집합 ').replaceAll('∩', ' 교집합 ');

  // 1) 괄호: 안에 연산 기호가 있으면 수식 괄호로 읽고, 아니면 덧붙인 말로 읽는다.
  //    분수 등을 바꾸기 전에 판정해야 하므로 표시만 해 둔다.
  final paren = RegExp(r'\(([^()]*)\)');
  while (paren.hasMatch(s)) {
    s = s.replaceAllMapped(paren, (m) {
      final c = m[1]!.trim();
      // `(a^{2})^{3}`, `(−2)^{4}` 처럼 괄호 뒤에 지수가 붙으면 괄호째 거듭제곱이므로 수식 괄호로 읽는다.
      // `(√{3})^{2}` 처럼 근호 하나를 묶은 괄호는 「루트 3의 제곱」으로 읽는다(괄호는 읽지 않는다).
      if (m.end < s.length && s[m.end] == '^' && RegExp(r'^√\{[^{}]+\}$').hasMatch(c)) return c;
      if (m.end < s.length && s[m.end] == '^' && c.isNotEmpty) return '\u0001$c\u0004';
      // (−3), (+6), (−{1/7}) 처럼 부호 붙은 수 하나는 괄호 없이 「마이너스 3」으로 읽는다.
      if (RegExp(r'^[+\-−]\s*(\d+(\.\d+)?|\{[^{}]+\}|\d+/\d+)$').hasMatch(c)) return ' $c ';
      // (−2x), (−3a^{2}b) 처럼 부호 붙은 단항식 하나도 괄호 없이 읽는다.
      if (RegExp(r'^[+\-−]\s*\d*(?:[a-z](?:\^\{\d+\})?)+$').hasMatch(c)) {
        final next = m.end < s.length ? s.codeUnitAt(m.end) : 0;
        return next >= 0xAC00 && next <= 0xD7A3 ? ' $c' : ' $c ';
      }
      if (_isMathGroup(c)) return '\u0001$c\u0002';
      if (c == '기약분수') return ', 기약분수로 답해요, ';
      // `각(일직선 위)은`처럼 덧말 바로 뒤에 조사가 붙으면 덧말은 읽지 않는다(조사가 앞말에 붙게).
      final after = m.end < s.length ? s.codeUnitAt(m.end) : 0;
      if (after >= 0xAC00 && after <= 0xD7A3) return '';
      if (c.isEmpty) return ' ';
      return ', ${c.replaceFirst(RegExp(r'^힌트\s*:\s*'), '힌트, ')}, ';
    });
  }

  // 2-00) 수열(고2 대수). 아래첨자 `aₙ₊₁` · `S₁₀` → 「a n 더하기 1」 · 「S 10」.
  s = s.replaceAllMapped(RegExp(r'([A-Za-z])([₀₁₂₃₄₅₆₇₈₉ₙₖₘᵢₚⱼ₊₋]+)'), (m) {
    const plain = {
      '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4', '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9',
      'ₙ': 'n', 'ₖ': 'k', 'ₘ': 'm', 'ᵢ': 'i', 'ₚ': 'p', 'ⱼ': 'j', '₊': ' 더하기 ', '₋': ' 빼기 ',
    };
    return '${m[1]} ${[for (final ch in m[2]!.split('')) plain[ch]].join()}';
  });
  // 합의 기호 `∑_{k=1}{n}` → 「시그마 k는 1부터 n까지」.
  s = s.replaceAllMapped(RegExp(r'∑_\{([^{}]+)\}\{([^{}]+)\}'), (m) {
    String ops(String t) => t.replaceAll('−', ' 빼기 ').replaceAll('+', ' 더하기 ').replaceAll(RegExp(r' +'), ' ').trim();
    final at = m[1]!.indexOf('=');
    if (at < 0) return ' 시그마 ${ops(m[1]!)}부터 ${ops(m[2]!)}까지 ';
    return ' 시그마 ${m[1]!.substring(0, at).trim()}는 ${ops(m[1]!.substring(at + 1))}부터 ${ops(m[2]!)}까지 ';
  });
  s = s.replaceAll('∑', ' 시그마 ');

  // 정적분 `∫_{0}{2}` → 「0부터 2까지 적분」(아래끝 · 위끝 순서. 끝 안의 분수는 아래 3)에서 읽는다).
  s = s.replaceAllMapped(
    RegExp(r'∫_\{((?:[^{}]|\{[^{}]*\})+)\}\{((?:[^{}]|\{[^{}]*\})+)\}'),
    (m) => ' ${m[1]}부터 ${m[2]}까지 적분 ',
  );

  // 2-0) 지수 · 로그(고2 대수).
  // 거듭제곱근 `³√{8}` → 「3제곱근 8」, `ⁿ√{a}` → 「n제곱근 a」(근호 안 분수는 아래 3)에서 읽는다).
  s = s.replaceAllMapped(RegExp(r'([⁰¹²³⁴⁵⁶⁷⁸⁹ⁿᵐ]+)√\{((?:[^{}]|\{[^{}]*\})+)\}'), (m) {
    const sups = '⁰¹²³⁴⁵⁶⁷⁸⁹';
    final n = [for (final ch in m[1]!.split('')) ch == 'ⁿ' ? 'n' : ch == 'ᵐ' ? 'm' : '${sups.indexOf(ch)}'].join();
    return ' $n제곱근 ${m[2]} ';
  });
  // 문자 위첨자 지수 `aˣ` · `aᵐ` → 「a의 x제곱」(숫자 위첨자는 그대로 둔다).
  s = s.replaceAllMapped(RegExp(r'([0-9A-Za-z)])([ˣʸⁿᵐᵏᵖ]+)'), (m) {
    const plain = {'ˣ': 'x', 'ʸ': 'y', 'ⁿ': 'n', 'ᵐ': 'm', 'ᵏ': 'k', 'ᵖ': 'p'};
    return '${m[1]}의 ${[for (final ch in m[2]!.split('')) plain[ch]].join()}제곱 ';
  });
  // 근호 · 분수가 든 지수 `2^{√{2}}` → 「2의 √{2}제곱」(근호는 아래 2)에서 「루트 2」로 읽는다).
  s = s.replaceAllMapped(RegExp(r'\^\{((?:[^{}]|\{[^{}]*\})*\{[^{}]*\}(?:[^{}]|\{[^{}]*\})*)\}'), (m) => '의 ${m[1]}제곱 ');
  // 로그 `log_{2} 8` → 「로그 2의 8」, 상용로그 `log 2` → 「로그 2」.
  s = s.replaceAllMapped(RegExp(r'log_\{([^{}]+)\}\s*'), (m) => ' 로그 ${m[1]}의 ');
  s = s.replaceAllMapped(RegExp(r'(?<![A-Za-z])log(?![A-Za-z_])\s*'), (_) => ' 로그 ');
  // 분수 · 식 지수 `2^{2/3}` → 「2의 3분의 2제곱」, `3^{x+1}` → 「3의 x 더하기 1제곱」, `2^{−1/2}` → 「2의 마이너스 2분의 1제곱」,
  // 로그 지수 `2^{log_{2} 3}` → 「2의 로그 2의 3제곱」(로그는 바로 위에서 이미 읽는 말로 바뀌었다).
  s = s.replaceAllMapped(RegExp(r'\^\{([^{}]*(?:/|[0-9A-Za-z²³]\s?[+\-−]|로그|[²³()])[^{}]*)\}'), (m) {
    final e = m[1]!
        .replaceAllMapped(RegExp(r'([0-9A-Za-z]+)/([0-9A-Za-z]+)'), (f) => '${f[2]}분의 ${f[1]}')
        .replaceAllMapped(RegExp(r'(?<=[0-9A-Za-z²³])\s*([+\-−])\s*'), (o) => ' ${o[1]} ');
    return '의 $e제곱 ';
  });

  // 2) 거듭제곱 · 근호.
  // 지수 뒤에 문자가 바로 오면(`a^{2}b`) 한 박자 띄어 「에이의 제곱 비」로 읽는다.
  final pow = RegExp(r'\^\{?([-−]?[0-9A-Za-z□]+)\}?'); // a^{−3}(참고용 음의 지수)도 「에이의 마이너스 3제곱」
  final before = s;
  s = s.replaceAllMapped(pow, (m) {
    final next = m.end < before.length ? before[m.end] : '';
    return '의 ${_power(m[1]!.replaceAll('−', '-'))}${RegExp(r'[A-Za-z(]').hasMatch(next) ? ' ' : ''}';
  });
  // 근호(중3): `√{3}` → 「루트 3」, 계수가 붙은 `2√{3}` → 「2 루트 3」, 근호 안 분수 `√{{2/3}}` → 「루트 3분의 2」.
  s = s.replaceAllMapped(RegExp(r'([0-9A-Za-z])√'), (m) => '${m[1]} √');
  final radical = RegExp(r'√\{((?:[^{}]|\{[^{}]*\})+)\}');
  while (radical.hasMatch(s)) {
    s = s.replaceAllMapped(radical, (m) => '루트 ${m[1]}');
  }
  // 점 이름의 프라임(G′ 등)은 「지 프라임」처럼 읽는다.
  s = s.replaceAllMapped(RegExp(r'([A-Z])′'), (m) => '${m[1]} 프라임');

  // 3) 분수: 대분수 {1 1/2}, 분수 {3/4}, 3/4, 기호 분수 ▲/●.
  s = s.replaceAllMapped(
    RegExp(r'\{\s*(\d+)\s+(\d+)\s*/\s*(\d+)\s*\}'),
    (m) => '${m[1]}${_josa(m[1]!, '과', '와')} ${m[3]}분의 ${m[2]}',
  );
  s = s.replaceAllMapped(
    RegExp(r'\{\s*([^{}/]+?)\s*/\s*([^{}/]+?)\s*\}'),
    (m) => '${m[2]}분의 ${m[1]}',
  );
  s = s.replaceAllMapped(
    RegExp(r'(?<![\d./])(\d+)\s*/\s*(\d+)(?![\d/])'),
    (m) => '${m[2]}분의 ${m[1]}',
  );
  s = s.replaceAllMapped(
    RegExp(r'(\d+|[▲●■□○△])\s*/\s*(\d+|[▲●■□○△])(?![\d/])'),
    (m) => '${m[2]}분의 ${m[1]}',
  );

  // 4) 나눗셈의 나머지 `28 … 3`, 그 밖의 말줄임.
  s = s.replaceAllMapped(RegExp(r'(\d|□)\s*…\s*(\d|□)'), (m) => '${m[1]}, 나머지 ${m[2]}');
  s = s.replaceAll('…', ', ');

  // 5) 도형 기호.
  s = s.replaceAllMapped(
    RegExp(r'△([A-Z]{2,})\s*≡\s*△([A-Z]{2,})'),
    (m) => '삼각형 ${m[1]}${_josa(m[1]!, '과', '와')} 삼각형 ${m[2]}${_josa(m[2]!, '이', '가')} 합동',
  );
  s = s.replaceAll('≡', ' 합동 ');
  // 닮음 `△ABC ∽ △DEF` → 「삼각형 ABC와 삼각형 DEF가 닮음」.
  s = s.replaceAllMapped(
    RegExp(r'△([A-Z]{2,})\s*∽\s*△([A-Z]{2,})'),
    (m) => '삼각형 ${m[1]}${_josa(m[1]!, '과', '와')} 삼각형 ${m[2]}${_josa(m[2]!, '이', '가')} 닮음',
  );
  s = s.replaceAll('∽', ' 닮음 ');
  s = s.replaceAll('⊥', ' 수직 ');
  // 사각형 `□ABCD` → 「사각형 ABCD」(빈칸 □ 는 아래에서 「네모」).
  s = s.replaceAllMapped(RegExp(r'□(?=[A-Z]{4})'), (_) => '사각형 ');
  s = s.replaceAllMapped(RegExp(r'△(?=[A-Z])'), (_) => '삼각형 ');
  s = s.replaceAllMapped(RegExp(r'∠(?=[A-Z])'), (_) => '각 ');
  s = s.replaceAll('∠', '각 ');

  // 6) 비 `1 : 4` → `1 대 4`. 그 밖의 쌍점(힌트:)은 쉼.
  s = s.replaceAllMapped(RegExp(r'([\d□])\s+:\s+(?=[\d□])'), (m) => '${m[1]}\u0003');
  s = s.replaceAll(RegExp(r'\s*:\s*'), ', ');
  s = s.replaceAll('→', ', ');
  s = s.replaceAll(RegExp(r'\s*[·—]\s*'), ', ');

  // 7) 단위(수 · 빈칸 · 「몇」 뒤에서만).
  s = s.replaceAllMapped(
    RegExp(r'(?<=[\d□?π]|몇|분의 \d+)\s?(km|cm|mm|m|kg|mg|g|t|mL|L)([²³]?)(?![A-Za-z])'),
    (m) {
      final unit = _units[m[1]!]!;
      final pow = switch (m[2]) { '²' => '제곱', '³' => '세제곱', _ => '' };
      return ' $pow$unit';
    },
  );
  s = s.replaceAll('π', ' 파이');
  // 각을 나타내는 문자 θ(고2 삼각함수) → 「세타」.
  s = s.replaceAllMapped(RegExp(r'θ([가-힣])?'), (m) => m[1] == null ? ' 세타 ' : ' 세타${m[1]}');
  s = s.replaceAll('°C', ' 도').replaceAll('°', ' 도');
  s = s.replaceAll('%', ' 퍼센트');

  // 8) 고유어로 읽는 수(세 시, 다섯 개, 예순세 명 …). 1~99(시각은 24까지), 분수 뒤는 그대로.
  s = s.replaceAllMapped(
    RegExp(r'(?<![\d.,/]|분의 )(\d{1,2})\s?(시간|시(?![계속각])|개(?!월)|명|송이|마리|대(?!응)|권|자루|장|봉지|컵|병|살|도막|그루|켤레|상자|묶음|사람|바퀴|모둠|접시|조각|가지|잔|곳|칸|줄(?!넘|기)|번째)'),
    (m) {
      final n = int.parse(m[1]!);
      final limit = m[2]!.startsWith('시') && m[2] != '시간' ? 24 : 99;
      if (n < 1 || n > limit) return m[0]!;
      if (n == 1 && m[2] == '번째') return '첫 번째';
      return '${_native(n)} ${m[2]}';
    },
  );

  s = s.replaceAll('\u0003', ' 대 ');

  // 9) 빈칸 · 모양 기호.
  s = s.replaceAllMapped(RegExp(r'[□■]\s?(?=[는은에를을의가이와과분로]|보다|까지|부터)'), (_) => '네모');
  s = s.replaceAll(RegExp(r'[□■]'), ' 네모 ');
  // `√{□}일 때` 처럼 근호가 □ 바로 뒤를 막으면 「루트 네모일 때」로 붙여 읽는다.
  s = s.replaceAll(RegExp(r'네모 +(?=일 때)'), '네모');
  s = s.replaceAllMapped(RegExp(r'[△▲]\s?(?=[는은에를을의가이와과분로]|보다|까지|부터)'), (_) => '세모');
  s = s.replaceAll(RegExp(r'[△▲]'), ' 세모 ');
  s = s.replaceAllMapped(RegExp(r'[○●]\s?(?=[는은에를을의가이와과분로]|보다|까지|부터)'), (_) => '동그라미');
  s = s.replaceAll(RegExp(r'[○●]'), ' 동그라미 ');

  // 기호 말 뒤 조사 다듬기: 「세모 은」 → 「세모는」, 「세모 이에요」 → 「세모예요」.
  s = s.replaceAllMapped(RegExp(r'(네모|세모|동그라미)\s*은(?![가-힣])'), (m) => '${m[1]}는');
  s = s.replaceAllMapped(RegExp(r'(네모|세모|동그라미)\s*이에요'), (m) => '${m[1]}예요');
  s = s.replaceAll(RegExp(r'(?<=분의)\s+(?=네모|세모|동그라미)'), ' ');

  // 10) 연산 기호.
  s = s.replaceAll('×', ' 곱하기 ').replaceAll('÷', ' 나누기 ').replaceAll('±', ' 플러스마이너스 ');
  // 부호와 연산: 화면 글은 연산 기호 앞뒤를 띄우고(9 − 2), 부호는 수에 붙여 쓴다(−3, +6).
  s = s.replaceAllMapped(RegExp(r'[−+]|-(?=\s*[\d{x(\u0001])'), (m) {
    final i = m.start;
    final attached = i + 1 < s.length && s[i + 1] != ' ';
    final sign = m[0] == '+' ? '플러스' : '마이너스';
    final op = m[0] == '+' ? '더하기' : '빼기';
    return attached ? ' $sign ' : ' $op ';
  });
  s = s.replaceAll('\u0001', ' 괄호 열고 ').replaceAll('\u0002', ' 괄호 닫고 ').replaceAll('\u0004', ' 괄호 닫은 식');

  // 11) 문자(중등): x, y, 그리고 홀로 쓴 소문자(a, l, m …)와 `ax` 같은 계수 문자.
  //     단항식의 문자 묶음 `ab`, `abc`, `xy` 도 한 글자씩 읽는다.
  s = s.replaceAllMapped(RegExp(r'(?<![A-Za-z])([abcxy]{2,4})(?![A-Za-z])'), (m) => m[1]!.split('').map((c) => _letters[c]).join());
  s = s.replaceAllMapped(RegExp(r'(?<![A-Za-z])([a-z]?[xy]|[a-z])(?![A-Za-z])'), (m) {
    final w = m[1]!;
    if (!w.split('').every(_letters.containsKey)) return w;
    return w.split('').map((c) => _letters[c]).join();
  });

  // 수식 괄호 바로 뒤 조사(교과서식): 조사는 괄호 안 마지막 글자의 받침을 따르므로
  // 「(x − 2y)를」은 「괄호 열고 엑스 빼기 2와이를」처럼 닫는 괄호를 읽지 않고 조사를 앞말에 붙인다.
  s = s.replaceAllMapped(
    RegExp(r'\s*괄호 닫고\s*(으로|로|에서|를|을|는|은|가|이|와|과|의|에)(?![가-힣])'),
    (m) => m[1]!,
  );

  // 12) 등호: 앞말 받침에 맞춰 「은/는」(뒤에 「일 때 · 이면」이 오면 「이/가」). `= ?` 는 「얼마일까요?」.
  s = _equals(s);

  // 수 바로 뒤 조사를 읽는 소리에 맞춘다: 「15이에요」 → 「15예요」, 「−1와」 → 「−1과」.
  s = _digitJosa(s);

  // 13) 남은 물음표 하나(답 칸)는 「얼마」.
  s = s.replaceAll(RegExp(r'(?<=\s)\?(?=\s|$)'), '얼마일까요?');

  // 14) 띄어쓰기·쉼표 정리.
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  s = s.replaceAllMapped(RegExp(r'\s+([,.?!])'), (m) => m[1]!);
  s = s.replaceAll(RegExp(r',(\s*,)+'), ',');
  s = s.replaceAll(RegExp(r'\.\s*,'), '.');
  s = s.replaceAll(RegExp(r',\s*\.'), '.');
  s = s.replaceAll(RegExp(r'\?\s*[.,]'), '?');
  s = s.replaceAll(RegExp(r'\.(\s*\.)+'), '.');
  s = s.replaceAll(RegExp(r'^[\s,.]+|[\s,]+$'), '');
  return s;
}

// ───────────────────────── 부등식 ─────────────────────────

/// 부등식 한쪽: 수 · 문자 · 분수 · 지수 · 괄호 묶음을 연산 기호로 이은 것.
const String _ineqAtom = r'(?:[0-9A-Za-z{}/^□πθ]|\.(?=\d)|\([^()]*\))+';
const String _ineqSide = '(?:[−\\-+]\\s*)?$_ineqAtom(?:\\s*[+\\-−×÷]\\s*$_ineqAtom)*';
final RegExp _ineqPattern =
    RegExp('($_ineqSide)\\s*([<>≤≥])\\s*($_ineqSide)(?:\\s*([<>≤≥])\\s*($_ineqSide))?');

/// 부등호를 「주어 기준」 말로: [plain, 때, 면, 관형, 고, 니까, 요, 야].
const Map<String, List<String>> _ineqWords = {
  '<': ['작다', '작을 때', '작으면', '작은', '작고', '작으니까', '작아요', '작아'],
  '>': ['크다', '클 때', '크면', '큰', '크고', '크니까', '커요', '커'],
  '≤': ['작거나 같다', '작거나 같을 때', '작거나 같으면', '작거나 같은', '작거나 같고', '작거나 같으니까', '작거나 같아요', '작거나 같아'],
  '≥': ['크거나 같다', '크거나 같을 때', '크거나 같으면', '크거나 같은', '크거나 같고', '크거나 같으니까', '크거나 같아요', '크거나 같아'],
};

const Map<String, String> _ineqFlip = {'<': '>', '>': '<', '≤': '≥', '≥': '≤'};

/// 부등식의 주어 뒤 조사를 고르려고, 주어를 읽었을 때 끝소리에 받침이 있는지 본다.
bool _sideBatchim(String side) {
  final t = side.trim();
  if (RegExp(r'\^\{?[0-9A-Za-z]+\}?$').hasMatch(t)) return true; // …의 제곱
  if (RegExp(r'\^\{[^{}]+\}$').hasMatch(t)) return true; // …의 (식)제곱
  if (t.endsWith(')')) return _sideBatchim(t.substring(0, t.length - 1)); // 교과서식: 괄호 안 마지막 글자
  final fr = RegExp(r'\{([^{}/]+)/[^{}]*\}$').firstMatch(t);
  if (fr != null) return _hasBatchim(fr[1]!);
  return _hasBatchim(t);
}

/// `2x − 1 < 5` → 「2x − 1은 5보다 작다」, `a < b일 때` → 「a가 b보다 작을 때」,
/// `−1 < x ≤ 4` → 「x는 −1보다 크고 4보다 작거나 같다」, `부등식 … < 5의 해` → 「… 작다, 이 부등식의 해」.
/// 문자가 하나도 없는 수끼리 비교(초등 `3 > 2`)는 건드리지 않는다.
String _inequalities(String s) {
  if (!RegExp('[<>≤≥]').hasMatch(s)) return s;
  final out = StringBuffer();
  var pos = 0;
  for (final m in _ineqPattern.allMatches(s)) {
    if (m.start < pos) continue;
    final sides = [m[1], m[3], m[5]].whereType<String>();
    if (!sides.any((x) => RegExp('[a-zθ]').hasMatch(x))) continue;
    out.write(s.substring(pos, m.start));
    var rest = s.substring(m.end);
    var form = 0;
    var tail = '';
    var consumed = 0;
    if (rest.startsWith('일 때')) {
      form = 1;
      consumed = 3;
    } else if (rest.startsWith('이면')) {
      form = 2;
      consumed = 2;
    } else if (RegExp(r'^인(?=\s)').hasMatch(rest)) {
      form = 3;
      consumed = 1;
    } else if (rest.startsWith('이고')) {
      form = 4;
      consumed = 2;
    } else if (RegExp(r'^이?니까').hasMatch(rest)) {
      form = 5;
      consumed = RegExp(r'^이?니까').firstMatch(rest)!.end;
    } else if (RegExp(r'^(?:이에요|예요)').hasMatch(rest)) {
      form = 6;
      consumed = RegExp(r'^(?:이에요|예요)').firstMatch(rest)!.end;
    } else if (RegExp(r'^이?야(?![가-힣])').hasMatch(rest)) {
      form = 7;
      consumed = RegExp(r'^이?야').firstMatch(rest)!.end;
    } else {
      final pm = RegExp(r'^(에서|을|를|의|이|가|은|는|와|과|에)(?![가-힣])').firstMatch(rest);
      if (pm != null) {
        const toB = {'를': '을', '가': '이', '는': '은', '와': '과'};
        tail = ', 이 부등식${toB[pm[1]] ?? pm[1]}';
        consumed = pm.end;
        // 「부등식 2x < 6을」 → 「2x는 6보다 작다, 이 부등식을」(부등식을 두 번 말하지 않게)
        final done = out.toString();
        final cut = RegExp(r'부등식\s+$').firstMatch(done);
        if (cut != null) {
          out
            ..clear()
            ..write(done.substring(0, cut.start));
        }
      }
    }
    final subjectCase = form == 1 || form == 2 || form == 3;
    String josa(String side) =>
        subjectCase ? (_sideBatchim(side) ? '이' : '가') : (_sideBatchim(side) ? '은' : '는');
    if (m[4] == null) {
      final l = m[1]!.trim(), op = m[2]!, r = m[3]!.trim();
      out.write('$l${josa(l)} $r보다 ${_ineqWords[op]![form]}');
    } else {
      final a = m[1]!.trim(), x = m[3]!.trim(), b = m[5]!.trim();
      final first = _ineqFlip[m[2]!]!, second = m[4]!;
      out.write('$x${josa(x)} $a보다 ${_ineqWords[first]![4]} $b보다 ${_ineqWords[second]![form]}');
    }
    out.write(tail);
    rest = rest.substring(consumed);
    pos = m.end + consumed;
  }
  out.write(s.substring(pos));
  return out.toString();
}

const Map<String, String> _letters = {
  'a': '에이', 'b': '비', 'c': '씨', 'd': '디', 'k': '케이', 'l': '엘', 'm': '엠', 'n': '엔',
  'p': '피', 'q': '큐', 'r': '알', 's': '에스', 't': '티', 'x': '엑스', 'y': '와이',
};

const Map<String, String> _units = {
  'km': '킬로미터',
  'cm': '센티미터',
  'mm': '밀리미터',
  'm': '미터',
  'kg': '킬로그램',
  'mg': '밀리그램',
  'g': '그램',
  't': '톤',
  'mL': '밀리리터',
  'L': '리터',
};

bool _isMathGroup(String c) =>
    c.isNotEmpty &&
    RegExp(r'^[\d\s+\-−×÷./{}□○△a-zA-Z^√πθ²³]+$').hasMatch(c) &&
    RegExp(r'[+\-−×÷]').hasMatch(c);

String _power(String e) => switch (e) {
      '2' => '제곱',
      '3' => '세제곱',
      _ => '$e제곱',
    };

String _equals(String s) {
  final out = StringBuffer();
  var rest = s;
  while (true) {
    final i = rest.indexOf('=');
    if (i < 0) {
      out.write(rest);
      break;
    }
    final before = rest.substring(0, i).trimRight();
    out.write(before);
    var whole = out.toString().trimRight();
    var after = rest.substring(i + 1).trimLeft();
    if (whole.endsWith('괄호 닫고')) {
      out
        ..clear()
        ..write('${whole.substring(0, whole.length - 2)}닫은 값');
      whole = out.toString();
    }
    final next = after.indexOf('=');
    final seg = next < 0 ? after : after.substring(0, next);
    final cut = seg.indexOf(RegExp(r'[.?]'));
    // `… = 20의 해인 순서쌍` 처럼 방정식 이름 뒤의 「인」은 조건이 아니다(「…는 20, 이 방정식의 해인」).
    final ofSolution = RegExp(r'^[^=,.?]*?의 해').hasMatch(after);
    final cond = !ofSolution && RegExp(r'(일 때|이면|이고|일 경우|인(?=\s))').hasMatch(cut < 0 ? seg : seg.substring(0, cut));
    final b = _hasBatchim(whole);
    // `y = ax의 그래프` 처럼 식 이름으로 쓰면 「와이 이퀄 에이엑스의 그래프」.
    // 두 식을 쉼표로 이어 이름으로 쓸 때(`x + y = 4, x − y = 2의 그래프`, `…의 교점`)도 두 식 모두 「이퀄」.
    final named = RegExp(r'^[^=,.?]*?의 (그래프|교점)').hasMatch(after) || RegExp(r'^[^=.?]*?, [^=,.?]*?=[^=,.?]*?의 (그래프|교점)').hasMatch(after);
    out.write(named ? ' 이퀄 ' : cond ? (b ? '이 ' : '가 ') : (b ? '은 ' : '는 '));
    // `−4x = 16의 해는?` → 「… 16, 이 방정식의 해는?」
    final eq = RegExp(r'^([^=,.?]*?)의 해').firstMatch(after);
    if (eq != null) after = '${eq[1]}, 이 방정식의 해${after.substring(eq.end)}';
    // `66 + 27 = 93을 뺄셈식으로 …` → 「… 93, 이 식을 뺄셈식으로 …」
    final obj = RegExp(r'^([\d.]+)(을|를)(?=\s)').firstMatch(after);
    if (obj != null) after = '${obj[1]}, 이 식을${after.substring(obj.end)}';
    if (after.startsWith('?')) {
      out.write('얼마일까요?');
      after = after.substring(1);
    }
    rest = after.isEmpty ? '' : ' $after';
  }
  return out.toString();
}

/// [word] 뒤에 붙일 조사(받침 있으면 [withB], 없으면 [noB]).
String _josa(String word, String withB, String noB) => _hasBatchim(word) ? withB : noB;

/// 읽었을 때 마지막 소리에 받침이 있는지(한글 · 숫자 · 로마자).
bool _hasBatchim(String text) {
  final t = text.trimRight();
  if (t.isEmpty) return false;
  final last = t[t.length - 1];
  final code = last.codeUnitAt(0);
  if (code >= 0xAC00 && code <= 0xD7A3) return (code - 0xAC00) % 28 != 0;
  if (RegExp(r'\d').hasMatch(last)) {
    final m = RegExp(r'(\d+)(\.\d+)?$').firstMatch(t)!;
    if (m[2] != null) return _digitBatchim[int.parse(last)];
    final n = m[1]!;
    final d = int.parse(last);
    if (d != 0 || n.length == 1) return _digitBatchim[d];
    return true; // 십·백·천·만 …
  }
  if (RegExp('[LMNRlmnr]').hasMatch(last)) return true;
  return false;
}

/// 영 일 이 삼 사 오 육 칠 팔 구
const List<bool> _digitBatchim = [true, true, false, true, false, false, true, true, true, false];

String _native(int n) {
  const ones = ['', '한', '두', '세', '네', '다섯', '여섯', '일곱', '여덟', '아홉'];
  const tens = ['', '열', '스물', '서른', '마흔', '쉰', '예순', '일흔', '여든', '아흔'];
  final t = n ~/ 10, o = n % 10;
  if (t == 2 && o == 0) return '스무';
  return '${tens[t]}${ones[o]}';
}

/// 숫자에 바로 붙은 조사를 그 숫자를 읽는 소리(일·이·삼…)에 맞춘다.
String _digitJosa(String s) {
  s = s.replaceAllMapped(RegExp(r'(\d)(이에요|예요)'), (m) => '${m[1]}${_hasBatchim(m[1]!) ? '이에요' : '예요'}');
  const pairs = {'은': '는', '는': '은', '이': '가', '가': '이', '을': '를', '를': '을', '과': '와', '와': '과'};
  return s.replaceAllMapped(RegExp(r'(\d+(?:\.\d+)?)(은|는|이|가|을|를|과|와)(?![가-힣])'), (m) {
    final j = m[2]!;
    final withB = const {'은', '이', '을', '과'}.contains(j);
    final b = _hasBatchim(m[1]!);
    return '${m[1]}${b == withB ? j : pairs[j]}';
  });
}
