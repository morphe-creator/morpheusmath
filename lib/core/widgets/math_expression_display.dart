import 'package:flutter/material.dart';

/// `3/4 + 1/2 =` 형태의 수식에서 `/` 대신 가로 분수선으로 표시합니다.
class MathExpressionDisplay extends StatelessWidget {
  const MathExpressionDisplay({
    super.key,
    required this.expression,
    required this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String expression;
  final TextStyle style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  static final _fractionRegex = RegExp(
    r'(\([^)]+\)|-?\d*[a-zA-Z]+|-?\d+)\/(\([^)]+\)|-?\d*[a-zA-Z]+|-?\d+)',
  );

  // 시그마 표기법 지원: ∑/Σ_{lower}^{upper} summand
  //
  // Σ(그리스 대문자 시그마)가 입력으로 들어오더라도 화면에서는
  // 표준 합 기호(∑)로 그려서, 일반 문자 Σ와 합 연산 기호를 구분한다.
  static final _sigmaRegex = RegExp(
    r'(?:∑|Σ|SIGMA)\s*_\{([^}]+)\}\^\{([^}]+)\}\s*([^\s]+)',
    caseSensitive: false,
  );

  /// 테스트·진단용 (렌더와 동일한 시그마 패턴)
  static RegExp get sigmaRegexForTest => _sigmaRegex;

  /// 정적분 끝점. 유니코드 첨자는 적분 기호에 붙으면 위 숫자가 아래 숫자보다
  /// 뒤로 밀리므로, 화면에서는 두 숫자를 같은 세로선에 쌓는다.
  static const integralSubToPlain = <String, String>{
    '₋': '−',
    '₀': '0',
    '₁': '1',
    '₂': '2',
    '₃': '3',
    '₄': '4',
    '₅': '5',
    '₆': '6',
    '₇': '7',
    '₈': '8',
    '₉': '9',
    'ₐ': 'a',
    'ₑ': 'e',
    'ᵢ': 'i',
    'ⱼ': 'j',
    'ₖ': 'k',
    'ₗ': 'l',
    'ₘ': 'm',
    'ₙ': 'n',
    'ₒ': 'o',
    'ₚ': 'p',
    'ᵣ': 'r',
    'ₛ': 's',
    'ₜ': 't',
    'ᵤ': 'u',
    'ᵥ': 'v',
    'ₓ': 'x',
  };

  static const integralSupToPlain = <String, String>{
    '⁻': '−',
    '⁺': '+',
    '⁰': '0',
    '¹': '1',
    '²': '2',
    '³': '3',
    '⁴': '4',
    '⁵': '5',
    '⁶': '6',
    '⁷': '7',
    '⁸': '8',
    '⁹': '9',
    'ᵃ': 'a',
    'ᵇ': 'b',
    'ᶜ': 'c',
    'ᵈ': 'd',
    'ᵉ': 'e',
    'ᶠ': 'f',
    'ᵍ': 'g',
    'ʰ': 'h',
    'ⁱ': 'i',
    'ʲ': 'j',
    'ᵏ': 'k',
    'ˡ': 'l',
    'ᵐ': 'm',
    'ⁿ': 'n',
    'ᵒ': 'o',
    'ᵖ': 'p',
    'ʳ': 'r',
    'ˢ': 's',
    'ᵗ': 't',
    'ᵘ': 'u',
    'ᵛ': 'v',
    'ʷ': 'w',
    'ˣ': 'x',
    'ʸ': 'y',
    'ᶻ': 'z',
  };

  static final _definiteIntegralRegex = RegExp(
    '∫(?:'
    '([${integralSubToPlain.keys.join()}${integralSupToPlain.keys.join()}]+)'
    r'|_\{([^}]+)\}\^\{([^}]+)\}'
    r'|_([^\s\^]+)\^(\{[^}]+\}|[^\s]+)'
    ')',
  );

  /// 테스트·진단용 (렌더와 동일한 정적분 끝점 패턴)
  static RegExp get definiteIntegralRegexForTest => _definiteIntegralRegex;

  static String plainIntegralLimit(String raw, {required bool superscript}) {
    final map = superscript ? integralSupToPlain : integralSubToPlain;
    final buf = StringBuffer();
    var body = raw.trim();
    if (body.startsWith('{') && body.endsWith('}') && body.length >= 2) {
      body = body.substring(1, body.length - 1);
    }
    for (final char in body.split('')) {
      buf.write(map[char] ?? char);
    }
    return buf.toString().replaceAll('-', '−');
  }

  /// 적분 기호 바로 뒤의 첨자 덩어리. 앞쪽이 아래 끝, 뒤쪽이 위 끝이다.
  /// b·c처럼 아래첨자가 없는 글자는 ᵇᶜ처럼 위첨자만 두 글자로 적혀 있다.
  static ({String lower, String upper})? splitUnicodeIntegralLimits(
    String run,
  ) {
    if (run.isEmpty) return null;
    final chars = run.split('');
    final leadSup = integralSupToPlain.containsKey(chars.first);
    final leadSub = integralSubToPlain.containsKey(chars.first);
    if (!leadSup && !leadSub) return null;

    bool sameScript(String char) => leadSup
        ? integralSupToPlain.containsKey(char)
        : integralSubToPlain.containsKey(char);

    var splitAt = 1;
    while (splitAt < chars.length && sameScript(chars[splitAt])) {
      splitAt++;
    }
    if (splitAt == chars.length) {
      if (chars.length != 2) return null;
      return (
        lower: plainIntegralLimit(chars[0], superscript: leadSup),
        upper: plainIntegralLimit(chars[1], superscript: leadSup),
      );
    }
    final rest = chars.sublist(splitAt);
    final restOk = leadSup
        ? rest.every(integralSubToPlain.containsKey)
        : rest.every(integralSupToPlain.containsKey);
    if (!restOk) return null;
    return (
      lower: plainIntegralLimit(
        chars.take(splitAt).join(),
        superscript: leadSup,
      ),
      upper: plainIntegralLimit(rest.join(), superscript: !leadSup),
    );
  }

  static final plainToIntegralSub = <String, String>{
    for (final entry in integralSubToPlain.entries) entry.value: entry.key,
    '-': '₋',
  };

  static final plainToIntegralSup = <String, String>{
    for (final entry in integralSupToPlain.entries) entry.value: entry.key,
    '-': '⁻',
  };

  /// π·분수·문자처럼 유니코드 첨자로 쓸 수 없는 끝점을 그리기 전까지 감싸 두는 내부 표지.
  /// 다른 파서(분수 `/`, 지수 `^`)가 끝점을 건드리지 않도록 사용자 표기에는 쓰지 않는 문자로 둔다.
  static const boundOpen = '\uE000';
  static const boundMid = '\uE001';
  static const boundClose = '\uE002';
  static const boundSlash = '\uE003';

  static String? _toScripts(String body, Map<String, String> map) {
    if (body.isEmpty) return null;
    final buf = StringBuffer();
    for (final char in body.split('')) {
      final mapped = map[char];
      if (mapped == null) return null;
      buf.write(mapped);
    }
    return buf.toString();
  }

  /// `∫_a^b`·`∫_{a}^{b}`·`[F(x)]_{a}^{b}` 의 `^` 를 지수로 읽지 않도록, 그리기 전에 바꾼다.
  /// 숫자·문자 끝점은 유니코드 첨자로, π·분수 같은 끝점은 내부 표지로 감싼다.
  static String rewriteIntegralCarets(String text) {
    if (!text.contains('∫_') && !text.contains(']_')) return text;
    String strip(String raw) {
      var body = raw.trim();
      if (body.length >= 2 && body.startsWith('{') && body.endsWith('}')) {
        body = body.substring(1, body.length - 1);
      }
      return body.trim();
    }

    return text.replaceAllMapped(
      RegExp(
        r'(∫|\])_(\{[^{}\n]+\}|[−\-]?[0-9A-Za-zπ]+)'
        r'\^(\{[^{}\n]+\}|[−\-]?[0-9A-Za-zπ]+)',
      ),
      (m) {
        final head = m.group(1)!;
        final lower = strip(m.group(2)!);
        final upper = strip(m.group(3)!);
        final sub = _toScripts(lower, plainToIntegralSub);
        final sup = _toScripts(upper, plainToIntegralSup);
        if (sub != null && sup != null) return '$head$sub$sup';
        String enc(String v) =>
            v.replaceAll('-', '−').replaceAll('/', boundSlash);
        return '$head$boundOpen${enc(lower)}$boundMid${enc(upper)}$boundClose';
      },
    );
  }

  /// 내부 표지로 감싼 끝점 (∫ 또는 `]` 뒤).
  static final _boundTokenRegex = RegExp(
    '([∫\\]])$boundOpen([^$boundMid]*)$boundMid([^$boundClose]*)$boundClose',
  );

  /// 계산 막대 `[F(x)]₀²` — `]` 바로 뒤 아래첨자로 시작하는 첨자 덩어리.
  static final _evalBarRegex = RegExp(
    '\\]([${integralSubToPlain.keys.join()}]'
    '[${integralSubToPlain.keys.join()}${integralSupToPlain.keys.join()}]*)',
  );

  /// 테스트·진단용
  static RegExp get evalBarRegexForTest => _evalBarRegex;
  static RegExp get boundTokenRegexForTest => _boundTokenRegex;

  // 극한: lim_{…} of
  // of: f(x)·g(x), f/g, h(x), x·sin(1/x), |x|, (다항)/(다항) 등
  // ※ h(x) 미포함 시 of가 비어 기본 f(x)로 채워지며 lim f(x)h(x)처럼 보이는 버그 발생
  /// 테스트·진단용 (렌더와 동일 패턴)
  static RegExp get limRegexForTest => _limRegex;

  static final _limRegex = RegExp(
    r'lim\s*_\{([^}]+)\}\s*'
    r'((?:f|g|h)\(x\)[·*](?:f|g|h)\(x\)|' // f(x)·g(x), f(x)·h(x)
    r'(?:f|g|h)\(x\)/(?:f|g|h)\(x\)|' // f(x)/g(x)
    r'\((?:[^()]|\([^()]*\))*\)/(?:\((?:[^()]|\([^()]*\))*\)|[A-Za-z0-9]+(?:[−+][A-Za-z0-9]+)?)|' // 중첩 괄호 분수: (f(a+h)−f(a))/h
    r'\([^)]+\)/\([^)]+\)|' // (x^2-1)/(x-1), (|x-1|)/(x-1)
    r'\{[^{}]+\}|' // {f(x)+g(x)}처럼 묶은 극한의 대상
    r'(?:f|g|h)\(\|[^|]+\|\)|' // f(|x|)
    r'\|(?:f|g|h)\(x\)\||' // |f(x)|
    r'(?:f|g|h)\((?:f|g|h)\(x\)\)|' // f(g(x))
    r'(?:f|g|h)\(x\)|' // f(x), g(x), h(x)
    r'x[·*]sin\([^)]+\)|' // x·sin(1/x)
    r'\|[^|]+\|/(?:[^\s의=,]+)|' // |x|/x , |x-1|/(x-1)
    r'\|[^|]+\|)?', // |x|
    caseSensitive: false,
  );

  // 지수법칙 지원: a^2 , x^{m+1} , (a+b)^n , (2·3)^4 , (3^2)^4 , a^{m−n}
  // 괄호 밖 거듭제곱을 우선 매칭하고, · 등 기호가 들어간 괄호도 밑으로 허용.
  // 사용자 요청: ^ 대신 수식에서 사용하는 숫자위의 작은 지수 형태
  static final _exponentRegex = RegExp(
    // 1) (… )^e  괄호 안: 중첩 괄호 없이 · ^ 등 허용 → (3^2)^4, (2·3)^4
    // 2) 문자·숫자 밑 a^2, 2^{7}
    r'(\([^()]*\)|[A-Za-z][A-Za-z0-9]*|-?\d+)\^(\{[^}]+\}|[A-Za-z0-9]+)',
  );

  // 행렬 지원 (2x2): 반드시 두 행이 줄바꿈으로 구분
  //  ( a  b )
  //  ( c  d )
  // ※ 같은 줄의 ( a  b ) ( c  d ) 는 행렬로 보지 않음 (오인식 방지)
  // 성분: 공백 또는 쉼표 구분, 음수·식(ae+bg) 허용
  static final _matrixRegex = RegExp(
    r'\(\s*'
    r'([^,)\n]+?)' // a11
    r'\s*(?:,|\s+)\s*'
    r'([^)\n]+?)' // a12
    r'\s*\)'
    r'\s*(?:\n|/n)\s*' // 행 구분은 줄바꿈 필수
    r'\(\s*'
    r'([^,)\n]+?)' // a21
    r'\s*(?:,|\s+)\s*'
    r'([^)\n]+?)' // a22
    r'\s*\)',
  );

  /// 근호(√ U+221A) — 유니코드 단독 사용 시 가로선이 없어 숫자가 근호 밖으로 보임.
  /// √(…), √{…}, √숫자, √문자 를 가로선(vinculum)이 덮는 형태로 렌더.
  static bool _hasRadical(String expr) =>
      expr.contains('√') || expr.contains('∛') || expr.contains('∜');

  /// 행렬 성분 첨자: 1→₁ , i→ᵢ 등
  static String toMathSubscript(String body) {
    const map = {
      '0': '₀',
      '1': '₁',
      '2': '₂',
      '3': '₃',
      '4': '₄',
      '5': '₅',
      '6': '₆',
      '7': '₇',
      '8': '₈',
      '9': '₉',
      'i': 'ᵢ',
      'j': 'ⱼ',
      'I': 'ᵢ',
      'J': 'ⱼ',
    };
    final buf = StringBuffer();
    for (final c in body.split('')) {
      buf.write(map[c] ?? c);
    }
    return buf.toString();
  }

  /// a_ij / aij / a11 → aᵢⱼ / a₁₁ (밑줄 없이, ij는 아래 첨자)
  static String normalizeMatrixEntryNotation(String raw) {
    var s = raw;
    // a_ij, a_11, a_12 …
    s = s.replaceAllMapped(
      RegExp(r'\ba_([ijIJ\d]{1,2})\b'),
      (m) => 'a${toMathSubscript(m.group(1)!.toLowerCase())}',
    );
    // aij, a11, a12, a21, a22 (밑줄 없음)
    s = s.replaceAllMapped(
      RegExp(r'\ba([ij]{2}|[12]{2})\b'),
      (m) => 'a${toMathSubscript(m.group(1)!)}',
    );
    return s;
  }

  /// 행렬·분수 렌더 전 문자열 정규화 (JSON 이스케이프·쉼표 표기·근호·극한 통일 등).
  static String normalizeMathExpression(String raw) {
    // 저작 데이터의 분수 빗금(U+2044)도 기존 세로형 분수 파서로 보낸다.
    var s = raw.replaceAll('⁄', '/');
    if (s.contains(r'\n')) {
      s = s.replaceAll(r'\n', '\n');
    }
    // a_ij → aᵢⱼ (행렬 성분 표기)
    s = normalizeMatrixEntryNotation(s);
    // 텍스트·ASCII 표기 → 표준 근호
    s = s
        .replaceAll(RegExp(r'sqrt\s*\(', caseSensitive: false), '√(')
        // `루트10`, `루트(x)`만 근호로 바꾼다. `루트 안` 같은 설명은 단어로 둔다.
        .replaceAll(RegExp(r'루트\s*(?=[\(\[\{0-9A-Za-z])'), '√');
    // lim (x→a) / lim(x->a) → lim_{x→a}  (접근만. lim(f+g) 같은 식은 건드리지 않음)
    s = s.replaceAllMapped(
      RegExp(
        r'lim\s*\(\s*((?:[a-zA-Z]|\$)[^)]*?(?:→|->)[^)]*?)\s*\)',
        caseSensitive: false,
      ),
      (m) {
        final ap = flattenLimitApproach(m.group(1)!.trim()).replaceAll(' ', '');
        return 'lim_{$ap}';
      },
    );
    // lim x→a f(x) (괄호 없음) → lim_{x→a} f(x)
    s = s.replaceAllMapped(
      RegExp(r'lim\s+(x\s*→\s*[^\s]+|x\s*->\s*[^\s]+)', caseSensitive: false),
      (m) {
        final ap = flattenLimitApproach(m.group(1)!).replaceAll(' ', '');
        return 'lim_{$ap}';
      },
    );
    // 우·좌극한: lim_{x→a^{+}} / x→a⁺ / x→a^+ → 밑의 a+ · a-
    s = s.replaceAllMapped(
      RegExp(
        r'(lim\s*_\{)([^{}]*?)(?:\^\{([+-])\}|([⁺⁻])|\^([+-]))(\})',
        caseSensitive: false,
      ),
      (m) {
        final sign =
            m.group(3) ??
            (m.group(4) == '⁻'
                ? '-'
                : m.group(4) == '⁺'
                ? '+'
                : m.group(5)!);
        return '${m.group(1)}${flattenLimitApproach(m.group(2)!)}$sign${m.group(6)}';
      },
    );
    s = s.replaceAllMapped(
      RegExp(
        r'((?:[a-zA-Z]|\$)[^\s^{+}⁻]*→\s*[^\s^{+}⁻]+)(?:\^\{([+-])\}|([⁺⁻])|\^([+-]))',
      ),
      (m) {
        final sign =
            m.group(2) ??
            (m.group(3) == '⁻'
                ? '-'
                : m.group(3) == '⁺'
                ? '+'
                : m.group(4)!);
        return '${m.group(1)}$sign';
      },
    );
    // 접근값이 생략된 설명용 'lim = ...'은 표준 극한 기호처럼
    // 보이게 만들 수 없으므로 '극한값'으로 읽히도록 정리합니다.
    // 이미 lim_{...} 또는 lim(...)으로 정규화된 표기는 건드리지 않습니다.
    s = s.replaceAllMapped(
      RegExp(r'\blim\b(?!\s*[_(])', caseSensitive: false),
      (_) => '극한값',
    );
    // 전각 숫자 → 반각 (√１０ → √10)
    const full = '０１２３４５６７８９';
    const half = '0123456789';
    for (var i = 0; i < full.length; i++) {
      s = s.replaceAll(full[i], half[i]);
    }
    s = s.replaceAll(RegExp(r'\)\s*/n\s*\('), ')\n(');
    s = s.replaceAllMapped(
      RegExp(
        r'\(\s*([^,)]+)\s*,\s*([^)]+)\s*\)\s*(?:\n|/n|\s{1,})\s*\(\s*([^,)]+)\s*,\s*([^)]+)\s*\)',
      ),
      (m) =>
          '( ${m.group(1)!.trim()}  ${m.group(2)!.trim()} )\n'
          '( ${m.group(3)!.trim()}  ${m.group(4)!.trim()} )',
    );
    // 세제곱근·네제곱근 → √[n]
    s = s.replaceAll('∛', '√[3]').replaceAll('∜', '√[4]');
    // 여사건/여집합: A^c · Aᶜ → A^{c} (숫자 밑 2^c 는 그대로 지수)
    s = s.replaceAllMapped(
      RegExp(r'([A-Za-z]|\)|\]|\})ᶜ'),
      (m) => '${m.group(1)}^{c}',
    );
    s = s.replaceAllMapped(
      RegExp(r'([A-Za-z]|\)|\]|\})\^c(?![A-Za-z0-9{])'),
      (m) => '${m.group(1)}^{c}',
    );
    // √2 · √x → √(2) · √(x)  — 가로선이 피제곱근 전체를 덮도록 묶음
    s = _groupBareRadicals(s);
    return s;
  }

  /// 우·좌극한 접근: a^{+} / a⁺ / a^+ → a+ (lim 아래, 위첨자 아님).
  static String flattenLimitApproach(String approach) {
    return approach
        .replaceAll(r'\to', '→')
        .replaceAll('->', '→')
        .replaceAll(r'^{+}', '+')
        .replaceAll(r'^{-}', '-')
        .replaceAll('^+', '+')
        .replaceAll('^-', '-')
        .replaceAll('⁺', '+')
        .replaceAll('⁻', '-');
  }

  /// √2 · √x · √[3]8 처럼 묶이지 않은 피제곱근을 √(…) / √[n](…) 로 감싼다.
  /// 이미 √(…) · √{…} · √[n]{…} 이면 그대로 둔다 (멱등).
  static String _groupBareRadicals(String raw) {
    if (!_hasRadical(raw)) return raw;
    final buf = StringBuffer();
    var i = 0;
    while (i < raw.length) {
      final next = _nextRadicalIndex(raw, i);
      if (next < 0) {
        buf.write(raw.substring(i));
        break;
      }
      if (next > i) buf.write(raw.substring(i, next));
      final parsed = _parseRadicalAt(raw, next);
      if (parsed == null) {
        buf.write(raw[next]);
        i = next + 1;
        continue;
      }
      final grouped = _isGroupedRadicand(raw, next, parsed.rootIndex);
      if (grouped) {
        buf.write(raw.substring(next, parsed.end));
      } else if (parsed.rootIndex != null) {
        buf.write('√[${parsed.rootIndex}](${parsed.radicand})');
      } else {
        buf.write('√(${parsed.radicand})');
      }
      i = parsed.end;
    }
    return buf.toString();
  }

  /// √ 바로 뒤, 또는 √[n] 뒤가 ( 또는 { 이면 이미 묶인 피제곱근.
  static bool _isGroupedRadicand(
    String text,
    int radicalAt,
    String? rootIndex,
  ) {
    var i = radicalAt + 1;
    if (i >= text.length) return false;
    if (text[radicalAt] == '∛' || text[radicalAt] == '∜') {
      return text[i] == '(' || text[i] == '{';
    }
    if (rootIndex != null && i < text.length && text[i] == '[') {
      final close = text.indexOf(']', i + 1);
      if (close < 0) return false;
      i = close + 1;
      if (i >= text.length) return false;
    }
    return text[i] == '(' || text[i] == '{';
  }

  static int _nextRadicalIndex(String text, int from) {
    var best = -1;
    for (final ch in ['√', '∛', '∜']) {
      final idx = text.indexOf(ch, from);
      if (idx >= 0 && (best < 0 || idx < best)) best = idx;
    }
    return best;
  }

  /// 테스트·디버그용: √ 위치에서 피제곱근 파싱 결과.
  static ({String radicand, int end, String? rootIndex})? debugParseRadicalAt(
    String text,
    int index,
  ) => _parseRadicalAt(text, index);

  static bool _hasMatrix(String expr) => _matrixRegex.hasMatch(expr);

  /// 테스트·디버그: 정규화 후 2×2 행렬 목록
  static List<({String tl, String tr, String bl, String br})>
  debugParseMatrices(String raw) {
    final expr = normalizeMathExpression(raw);
    return [
      for (final m in _matrixRegex.allMatches(expr))
        (
          tl: m.group(1)!.trim(),
          tr: m.group(2)!.trim(),
          bl: m.group(3)!.trim(),
          br: m.group(4)!.trim(),
        ),
    ];
  }

  String get _normalizedExpression => normalizeMathExpression(expression);

  @override
  Widget build(BuildContext context) {
    final expr = rewriteIntegralCarets(_normalizedExpression);

    // 행렬(2×2)은 두 행이 한 단위 — 줄 분리 전에 처리해야 괄호·격자 렌더가 깨지지 않음
    // 예: A=( 1  2 )\n( 3  4 ) 일 때 …
    if (_hasMatrix(expr)) {
      return _buildWithMatrix(context, expr);
    }

    // 여러 줄: 줄마다 독립 렌더 (√·분수 파싱이 줄 경계를 넘지 않도록)
    // ※ 행렬은 위에서 이미 처리됨
    if (expr.contains('\n') &&
        (_hasRadical(expr) ||
            _topLevelSlashIndex(expr) != null ||
            _fractionRegex.hasMatch(expr) ||
            _containsParenSlash(expr) ||
            _exponentRegex.hasMatch(expr) ||
            _limRegex.hasMatch(expr) ||
            _sigmaRegex.hasMatch(expr))) {
      final lines = expr.split('\n');
      final cross = textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start;
      // 줄 간격은 짧게 — 여러 줄 문제(극한 f·g 등)에서 세로 과다 줄넘김 방지
      final gap = (style.fontSize ?? 14) * 0.18;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: cross,
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            if (lines[i].trim().isEmpty)
              SizedBox(height: (style.fontSize ?? 14) * 0.12)
            else
              MathExpressionDisplay(
                expression: lines[i],
                style: style,
                textAlign: textAlign,
                maxLines: maxLines,
                overflow: overflow,
              ),
          ],
        ],
      );
    }

    // 1. 시그마 표기법 먼저 처리 (가장 높은 우선순위)
    if (_sigmaRegex.hasMatch(expr)) {
      return _buildWithSigma(context, expr);
    }

    // 1b. 극한 lim_{x→a} f(x)
    if (_limRegex.hasMatch(expr)) {
      return _buildWithLim(context, expr);
    }

    // 3. 근호 √ — 가로선(vinculum)이 내용 위를 덮도록
    //    2√2, √2/2, (2√2)/3 등: 분수는 분자·분모만 스택 (접두/접미 분리)
    if (_hasRadical(expr)) {
      if (_topLevelSlashIndex(expr) != null || _containsParenSlash(expr)) {
        return _buildInlineFractionRow(expr);
      }
      return _buildWithRadicals(expr);
    }

    // 4. 지수 (superscript) 처리 - 중등 지수법칙용 ( ^ 를 작은 위 첨자로)
    if (_exponentRegex.hasMatch(expr)) {
      return _buildWithExponents(context, expr);
    }

    // 5. 분수 a/b
    //    ※ 전체 문자열을 한 분수로 묶지 않음
    //      f(x)= 2/(x-1)+3  →  [f(x)=] [2/x-1] [+3]  각각 위젯
    if (_topLevelSlashIndex(expr) != null ||
        _fractionRegex.hasMatch(expr) ||
        _containsParenSlash(expr)) {
      return _buildInlineFractionRow(expr);
    }

    // 6. 행렬 성분 aᵢⱼ — 본문 a + 작은 아래 첨자
    if (_entrySubscriptRegex.hasMatch(expr)) {
      return _buildWithEntrySubscripts(expr);
    }

    return _plain(expr, clip: true);
  }

  /// 일반 문장. 정적분 끝점이 있으면 위·아래 숫자를 같은 세로선에 둔다.
  Widget _plain(String text, {bool clip = false}) {
    if (text.isEmpty) return const SizedBox.shrink();
    if (!_definiteIntegralRegex.hasMatch(text) &&
        !_boundTokenRegex.hasMatch(text) &&
        !_evalBarRegex.hasMatch(text)) {
      return Text(
        text,
        style: style,
        textAlign: clip ? textAlign : null,
        maxLines: clip ? maxLines : null,
        overflow: clip ? overflow : null,
      );
    }
    return Text.rich(
      TextSpan(style: style, children: _definiteIntegralSpans(text)),
      textAlign: clip ? textAlign : null,
      maxLines: clip ? maxLines : null,
      overflow: clip ? overflow : null,
    );
  }

  List<InlineSpan> _definiteIntegralSpans(String text) {
    final found = <(int, int, String?, String, String, bool)>[];
    // (start, end, 앞에 그대로 둘 글자, lower, upper, ∫ 표시)
    for (final match in _definiteIntegralRegex.allMatches(text)) {
      final unicodeRun = match.group(1);
      final split = unicodeRun == null
          ? null
          : splitUnicodeIntegralLimits(unicodeRun);
      final lowerRaw = match.group(2) ?? match.group(4);
      final upperRaw = match.group(3) ?? match.group(5);
      if (split == null && (lowerRaw == null || upperRaw == null)) continue;
      found.add((
        match.start,
        match.end,
        null,
        split?.lower ?? plainIntegralLimit(lowerRaw!, superscript: false),
        split?.upper ?? plainIntegralLimit(upperRaw!, superscript: false),
        true,
      ));
    }
    for (final match in _boundTokenRegex.allMatches(text)) {
      final isIntegral = match.group(1) == '∫';
      found.add((
        match.start,
        match.end,
        isIntegral ? null : ']',
        match.group(2)!.trim(),
        match.group(3)!.trim(),
        isIntegral,
      ));
    }
    for (final match in _evalBarRegex.allMatches(text)) {
      final split = splitUnicodeIntegralLimits(match.group(1)!);
      if (split == null) continue;
      found.add((match.start, match.end, ']', split.lower, split.upper, false));
    }
    found.sort((p, q) => p.$1.compareTo(q.$1));

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final item in found) {
      if (item.$1 < cursor) continue;
      if (item.$1 > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, item.$1)));
      }
      if (item.$3 != null) spans.add(TextSpan(text: item.$3));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: _IntegralLimits(
            lower: item.$4,
            upper: item.$5,
            style: style,
            showSign: item.$6,
          ),
        ),
      );
      cursor = item.$2;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    return spans;
  }

  /// a + 유니코드 아래첨자 (a₁₁, aᵢⱼ …)
  static final _entrySubscriptRegex = RegExp(r'a[₀₁₂₃₄₅₆₇₈₉ᵢⱼ]+');

  Widget _buildWithEntrySubscripts(String expr) {
    final baseSize = style.fontSize ?? 14;
    final subStyle = style.copyWith(
      fontSize: baseSize * 0.62,
      height: 1.0,
      fontWeight: FontWeight.w600,
    );
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final m in _entrySubscriptRegex.allMatches(expr)) {
      if (m.start > cursor) {
        spans.add(
          TextSpan(text: expr.substring(cursor, m.start), style: style),
        );
      }
      final token = m.group(0)!; // a₁₁
      final sub = token.substring(1);
      spans.add(TextSpan(text: 'a', style: style));
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Transform.translate(
            offset: Offset(0, baseSize * 0.12),
            child: Text(sub, style: subStyle),
          ),
        ),
      );
      cursor = m.end;
    }
    if (cursor < expr.length) {
      spans.add(TextSpan(text: expr.substring(cursor), style: style));
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: textAlign ?? TextAlign.start,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
    );
  }

  /// 분수 인라인 행: 접두(f(x)=) · 분자/분모 스택 · 접미(+q) 를 위젯으로 분리
  /// 순수 수식은 Row+FittedBox. 한글 설명문은 Wrap 으로 본문 크기 유지.
  Widget _buildInlineFractionRow(String expr) {
    final parts = _buildFractionParts(expr);
    if (_isHangulProse(expr)) {
      // 한 문단(Text.rich)으로 흘려 쓴다. 분수는 WidgetSpan 이라 앞뒤 글자와
      // 같은 줄에 놓이고, 긴 접미 문장도 화면 폭에서 자연스럽게 줄바꿈된다.
      return Text.rich(
        TextSpan(
          style: style,
          children: [for (final part in parts) _proseSpanFor(part)],
        ),
        textAlign: textAlign == TextAlign.center
            ? TextAlign.center
            : TextAlign.start,
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: textAlign == TextAlign.center
          ? Alignment.center
          : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0) const SizedBox(width: 2),
            parts[i],
          ],
        ],
      ),
    );
  }

  /// 괄호 안의 `/`. `(x+1)/(x+2)`처럼 깊이 0인 슬래시는 여기 넣지 않는다.
  static bool _containsParenSlash(String s) {
    var depth = 0;
    for (var i = 0; i < s.length; i++) {
      final c = s[i];
      if (c == '(' || c == '{' || c == '[') {
        depth++;
      } else if (c == ')' || c == '}' || c == ']') {
        if (depth > 0) depth--;
      } else if (c == '/' && depth > 0) {
        return true;
      }
    }
    return false;
  }

  /// 괄호 깊이 0 인 `/` 위치 (√2/2, (2√2)/3, |a|/√b 등)
  static int? _topLevelSlashIndex(String s, [int from = 0]) {
    var depth = 0;
    for (var i = from; i < s.length; i++) {
      final c = s[i];
      if (c == '(' || c == '{' || c == '[') {
        depth++;
      } else if (c == ')' || c == '}' || c == ']') {
        depth--;
      } else if (c == '/' && depth == 0) {
        return i;
      }
    }
    return null;
  }

  /// 이항 연산·등호 등 “새 항” 경계 (단항 − 와 구분)
  static bool _isTermBoundary(String ch) {
    return ch == ' ' ||
        ch == '=' ||
        ch == '+' ||
        ch == '·' ||
        ch == '*' ||
        ch == ',' ||
        ch == '\n' ||
        ch == '(' ||
        ch == '{' ||
        ch == '[' ||
        ch == '<' ||
        ch == '>' ||
        ch == '≤' ||
        ch == '≥';
  }

  /// `/` 왼쪽 분자 구간 [start, end) — f(x)= 등 접두 제외
  static (int, int) _fractionNumSpan(String s, int slash) {
    var j = slash - 1;
    while (j >= 0 && s[j] == ' ') {
      j--;
    }
    if (j < 0) return (slash, slash);

    if (s[j] == ')') {
      var depth = 0;
      for (var k = j; k >= 0; k--) {
        if (s[k] == ')') {
          depth++;
        } else if (s[k] == '(') {
          depth--;
          if (depth == 0) {
            var start = k;
            // f(x), 2(, √( … 접두 식별자·계수
            while (start > 0) {
              final ch = s[start - 1];
              if (RegExp(r'[a-zA-Z0-9]').hasMatch(ch) || ch == '√') {
                start--;
              } else {
                break;
              }
            }
            if (start > 0 && (s[start - 1] == '-' || s[start - 1] == '−')) {
              if (start == 1 || _isTermBoundary(s[start - 2])) {
                start--;
              }
            }
            return (start, j + 1);
          }
        }
      }
    }

    // |…| 절댓값 분자 (예: |x-1|/(x-1), |x|/x)
    if (s[j] == '|') {
      for (var k = j - 1; k >= 0; k--) {
        if (s[k] == '|') {
          var start = k;
          if (start > 0 && (s[start - 1] == '-' || s[start - 1] == '−')) {
            if (start == 1 || _isTermBoundary(s[start - 2])) {
              start--;
            }
          }
          return (start, j + 1);
        }
      }
    }

    // √2 , √10 등 (괄호 없음)
    if (s[j] != '√') {
      // 일반 토큰: 숫자·문자·소수·숫자 지수·n±1 등의 위첨자
      var start = j;
      while (start >= 0) {
        final ch = s[start];
        if (RegExp(r'[0-9a-zA-Z.⁰¹²³⁴⁵⁶⁷⁸⁹ⁿ⁺⁻π]').hasMatch(ch) || ch == '√') {
          start--;
        } else {
          break;
        }
      }
      start++;
      // √ 토큰이면 앞으로 더 당김
      if (start > 0 && s[start - 1] == '√') {
        start--;
      }
      if (start > 0 && (s[start - 1] == '-' || s[start - 1] == '−')) {
        if (start == 1 || _isTermBoundary(s[start - 2])) {
          start--;
        }
      }
      return (start, j + 1);
    }

    // j 가 √ 자체인 경우 (√ 직후 / 는 비정상)
    return (j, j + 1);
  }

  /// `/` 오른쪽 분모 구간 [start, end) — +q 등 접미 제외
  static (int, int) _fractionDenSpan(String s, int slash) {
    var j = slash + 1;
    while (j < s.length && s[j] == ' ') {
      j++;
    }
    if (j >= s.length) return (slash + 1, slash + 1);

    final start = j;
    // 분모 단항 부호
    if (s[j] == '-' || s[j] == '−') {
      j++;
      while (j < s.length && s[j] == ' ') {
        j++;
      }
    }
    if (j >= s.length) return (start, s.length);

    if (s[j] == '(') {
      var depth = 0;
      for (var k = j; k < s.length; k++) {
        if (s[k] == '(') {
          depth++;
        } else if (s[k] == ')') {
          depth--;
          if (depth == 0) return (start, k + 1);
        }
      }
      return (start, s.length);
    }

    // |…| 절댓값 분모
    if (s[j] == '|') {
      final close = s.indexOf('|', j + 1);
      if (close > j) return (start, close + 1);
    }

    if (s[j] == '√') {
      final parsed = _parseRadicalAt(s, j);
      if (parsed != null) return (start, parsed.end);
    }

    final fn = RegExp(r'[fg]\([^)]*\)').matchAsPrefix(s, j);
    if (fn != null) return (start, fn.end);

    final m = RegExp(r'(?:\d+(?:\.\d+)?[a-zA-Zπ]*|[a-zA-Zπ]+)[⁰¹²³⁴⁵⁶⁷⁸⁹ⁿ⁺⁻]*').matchAsPrefix(s, j);
    if (m != null) return (start, m.end);

    return (start, j + 1);
  }

  /// 테스트·디버그: f(x)=a/(x-p)+q 를 접두·분자·분모·접미로 분리
  static ({String prefix, String num, String den, String suffix})?
  debugSplitFirstFraction(String raw) {
    final expr = normalizeMathExpression(raw);
    final slash = _topLevelSlashIndex(expr);
    if (slash == null) return null;
    final n = _fractionNumSpan(expr, slash);
    final d = _fractionDenSpan(expr, slash);
    if (n.$1 >= n.$2 || d.$1 >= d.$2) return null;
    return (
      prefix: expr.substring(0, n.$1),
      num: _stripOuterParensStatic(expr.substring(n.$1, n.$2)),
      den: _stripOuterParensStatic(expr.substring(d.$1, d.$2)),
      suffix: expr.substring(d.$2),
    );
  }

  static String _stripOuterParensStatic(String value) {
    final trimmed = value.trim();
    if (trimmed.length > 2 &&
        trimmed.startsWith('(') &&
        trimmed.endsWith(')')) {
      // 바깥 괄호가 짝이면 제거
      var depth = 0;
      for (var i = 0; i < trimmed.length; i++) {
        if (trimmed[i] == '(') depth++;
        if (trimmed[i] == ')') {
          depth--;
          if (depth == 0 && i < trimmed.length - 1) {
            return trimmed; // 중간에 닫힘 → 유지
          }
        }
      }
      if (depth == 0) {
        return trimmed.substring(1, trimmed.length - 1);
      }
    }
    return trimmed;
  }

  /// 한글이 섞인 설명 문장 — 한 줄 FittedBox 축소 대신 줄바꿈.
  static bool _isHangulProse(String s) =>
      RegExp(r'[\uac00-\ud7a3]').allMatches(s).length >= 6;

  /// √ 포함 식을 인라인 위젯 목록으로 분해.
  /// 2√3 → 계수 "2" + 근호(3)  — 계수·근호 사이 얇은 간격
  ///
  /// ※ 순수 수식은 Wrap 금지: IntrinsicWidth(분수 분모) 안에서 Wrap 의
  ///   max intrinsic width 가 “자식 중 최대”만 되어
  ///   √(x+1)+√x 가 한 근호 폭으로 줄바꿈되는 버그가 있었음.
  /// 수식만 있는 줄은 FittedBox 로 축소. 한글 설명+√ 는 Wrap 으로 본문 크기 유지.
  Widget _buildWithRadicals(String expr) {
    final parts = _buildRadicalParts(expr);
    final align = textAlign == TextAlign.center
        ? Alignment.center
        : Alignment.centerLeft;
    if (_isHangulProse(expr)) {
      return Wrap(
        alignment: textAlign == TextAlign.center
            ? WrapAlignment.center
            : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 0,
        runSpacing: 4,
        children: parts,
      );
    }
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: textAlign == TextAlign.center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: parts,
    );
    return FittedBox(fit: BoxFit.scaleDown, alignment: align, child: row);
  }

  /// √ / 분수 / 지수 / 일반 텍스트를 순서대로 분해.
  List<Widget> _buildRadicalParts(String text) {
    if (!_hasRadical(text)) {
      if (_exponentRegex.hasMatch(text)) {
        return _exponentInlineParts(text);
      }
      return _buildFractionParts(text);
    }

    final parts = <Widget>[];
    var i = 0;
    while (i < text.length) {
      final idx = _nextRadicalIndex(text, i);
      if (idx < 0) {
        final tail = text.substring(i);
        if (tail.isNotEmpty) {
          if (_exponentRegex.hasMatch(tail)) {
            parts.addAll(_exponentInlineParts(tail));
          } else {
            parts.addAll(_buildFractionParts(tail));
          }
        }
        break;
      }
      if (idx > i) {
        final before = text.substring(i, idx);
        if (_exponentRegex.hasMatch(before)) {
          parts.addAll(_exponentInlineParts(before));
        } else {
          parts.addAll(_buildFractionParts(before));
        }
      }
      final parsed = _parseRadicalAt(text, idx);
      if (parsed == null || parsed.radicand.isEmpty) {
        parts.add(Text(text[idx], style: style));
        i = idx + 1;
        continue;
      }
      parts.add(
        _Radical(
          radicand: parsed.radicand,
          style: style,
          rootIndex: parsed.rootIndex,
        ),
      );
      i = parsed.end;
    }
    return parts;
  }

  /// [index] 위치의 √/∛/∜ 에서 피제곱근·(선택) 근지수·끝 인덱스 추출.
  static ({String radicand, int end, String? rootIndex})? _parseRadicalAt(
    String text,
    int index,
  ) {
    if (index < 0 || index >= text.length) return null;
    final startCh = text[index];
    String? rootIndex;
    if (startCh == '∛') {
      rootIndex = '3';
    } else if (startCh == '∜') {
      rootIndex = '4';
    } else if (startCh != '√') {
      return null;
    }
    var i = index + 1;
    if (i >= text.length) return null;

    // √[3]{8} · √[n](…) · √[n]8
    if (text[i] == '[') {
      final close = text.indexOf(']', i + 1);
      if (close > i) {
        final inner = text.substring(i + 1, close).trim();
        if (inner.isNotEmpty) {
          rootIndex = inner;
          i = close + 1;
        }
      }
    }
    if (i >= text.length) return null;
    final c = text[i];
    // √완전제곱수 · √ 기호 — 한글·공백은 피제곱근이 아님
    if (c.trim().isEmpty || RegExp(r'[\uac00-\ud7a3]').hasMatch(c)) {
      return null;
    }

    ({String radicand, int end, String? rootIndex}) done(String rad, int end) =>
        (radicand: rad, end: end, rootIndex: rootIndex);

    // √{…}
    if (c == '{') {
      final close = text.indexOf('}', i + 1);
      if (close < 0) return done(text.substring(i + 1), text.length);
      return done(text.substring(i + 1, close), close + 1);
    }
    // √(… ) — 괄호 깊이 추적
    if (c == '(') {
      var depth = 0;
      for (var j = i; j < text.length; j++) {
        if (text[j] == '(') depth++;
        if (text[j] == ')') {
          depth--;
          if (depth == 0) {
            return done(text.substring(i + 1, j), j + 1);
          }
        }
      }
      return done(text.substring(i + 1), text.length);
    }
    // √12 , √2.5 , √2x , √ab , √10 등 — 숫자·소수·이어지는 문자
    // (한글·기호 앞에서 멈춤: √10인 → radicand "10")
    // 주의: matchAsPrefix(start) 사용 시 ^ 앵커는 문자열 맨 앞만 매칭하므로
    //       start>0 이면 반드시 ^ 없이 써야 한다. (기존 버그: √10 → "1"만 파싱)
    final m = RegExp(
      r'(\d+(?:\.\d+)?[a-zA-Z]*|[a-zA-Z]+)',
    ).matchAsPrefix(text, i);
    if (m != null) {
      return done(m.group(1)!, m.end);
    }
    // 숫자·라틴 문자가 아니면 근호만 (한글을 피제곱근으로 삼지 않음)
    return null;
  }

  List<Widget> _exponentInlineParts(String text) {
    final widgets = <Widget>[];
    var cursor = 0;
    for (final match in _exponentRegex.allMatches(text)) {
      if (match.start > cursor) {
        widgets.addAll(
          _buildFractionParts(text.substring(cursor, match.start)),
        );
      }
      var exp = match.group(2)!;
      if (exp.startsWith('{') && exp.endsWith('}')) {
        exp = exp.substring(1, exp.length - 1);
      }
      widgets.add(
        _Exponent(base: match.group(1)!, exponent: exp, style: style),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      widgets.addAll(_buildFractionParts(text.substring(cursor)));
    }
    return widgets;
  }

  /// 극한 lim_{…} f(x) + 분수·근호 혼합
  Widget _buildWithLim(BuildContext context, String expr) {
    final widgets = <Widget>[];
    var cursor = 0;
    for (final match in _limRegex.allMatches(expr)) {
      if (match.start > cursor) {
        widgets.addAll(
          _buildRichInlineParts(expr.substring(cursor, match.start)),
        );
      }
      final ofRaw = (match.group(2) ?? '').trim();
      // of 비어 있으면 붙이지 않음 (기본 f(x) 금지 — h(x) 등이 뒤에 따로 붙는 오표시 방지)
      widgets.add(
        LimitNotation(
          approach: match.group(1)!.trim(),
          of: ofRaw,
          style: style,
        ),
      );
      cursor = match.end;
    }
    if (cursor < expr.length) {
      widgets.addAll(_buildRichInlineParts(expr.substring(cursor)));
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: widgets,
    );
  }

  /// 시그마 + 기존 fraction 혼합 렌더링 지원
  Widget _buildWithSigma(BuildContext context, String expr) {
    final widgets = <Widget>[];
    var cursor = 0;

    for (final match in _sigmaRegex.allMatches(expr)) {
      if (match.start > cursor) {
        final before = expr.substring(cursor, match.start);
        widgets.addAll(_buildRichInlineParts(before));
      }

      final lower = match.group(1)!;
      final upper = match.group(2)!;
      final summand = match.group(3)!;

      widgets.add(
        SigmaNotation(
          lowerLimit: lower,
          upperLimit: upper,
          summand: summand,
          style: style,
        ),
      );

      cursor = match.end;
    }

    if (cursor < expr.length) {
      final after = expr.substring(cursor);
      widgets.addAll(_buildRichInlineParts(after));
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: widgets,
    );
  }

  /// 행렬·근호·분수가 섞인 짧은 구간을 인라인 위젯으로 변환.
  List<Widget> _buildRichInlineParts(String text) {
    if (_hasMatrix(text)) {
      return _buildMatrixInlineParts(text);
    }
    if (_hasRadical(text)) {
      return _buildRadicalParts(text);
    }
    if (_exponentRegex.hasMatch(text)) {
      return _exponentInlineParts(text);
    }
    return _buildFractionParts(text);
  }

  List<Widget> _buildMatrixInlineParts(String text) {
    final widgets = <Widget>[];
    var cursor = 0;
    for (final match in _matrixRegex.allMatches(text)) {
      if (match.start > cursor) {
        widgets.addAll(
          _buildFractionParts(text.substring(cursor, match.start)),
        );
      }
      widgets.add(
        Matrix2xDisplay(
          topLeft: match.group(1)!.trim(),
          topRight: match.group(2)!.trim(),
          bottomLeft: match.group(3)!.trim(),
          bottomRight: match.group(4)!.trim(),
          style: style,
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      widgets.addAll(_buildFractionParts(text.substring(cursor)));
    }
    return widgets;
  }

  /// 깊이 0 슬래시가 없는 조각. 괄호 안 분수가 있으면 그 부분만 분수선으로 그린다.
  List<Widget> _buildLooseParts(String text) {
    if (text.isEmpty) return const [];
    if (_topLevelSlashIndex(text) != null || _containsParenSlash(text)) {
      return _buildFractionParts(text);
    }
    if (_hasRadical(text)) return _buildRadicalParts(text);
    if (_exponentRegex.hasMatch(text)) {
      return _exponentInlinePartsNoFraction(text);
    }
    return [_plain(text)];
  }

  static int? _matchingClose(String text, int openAt) {
    const openers = {'(': ')', '{': '}', '[': ']'};
    final closer = openers[text[openAt]];
    if (closer == null) return null;
    var depth = 0;
    for (var i = openAt; i < text.length; i++) {
      final c = text[i];
      if (c == '(' || c == '{' || c == '[') {
        depth++;
      } else if (c == ')' || c == '}' || c == ']') {
        depth--;
        if (depth == 0) return c == closer ? i : null;
      }
    }
    return null;
  }

  /// 괄호를 걷어 냈을 때 문자열 전체가 분수 하나면 그 식을 돌려준다.
  static String? _pureFractionCore(String raw) {
    var t = raw.trim();
    while (true) {
      final slash = _topLevelSlashIndex(t);
      if (slash != null) {
        final n = _fractionNumSpan(t, slash);
        final d = _fractionDenSpan(t, slash);
        if (n.$1 < n.$2 &&
            d.$1 < d.$2 &&
            n.$2 <= slash &&
            d.$1 > slash &&
            n.$1 == 0 &&
            d.$2 == t.length) {
          return t;
        }
      }
      if (t.length < 2 || t[0] != '(') return null;
      final close = _matchingClose(t, 0);
      if (close != t.length - 1) return null;
      t = t.substring(1, t.length - 1).trim();
    }
  }

  /// `(A/B)÷(C/D)`처럼 슬래시가 괄호 안에만 있는 식을 분수선으로 나눈다.
  List<Widget> _buildNestedParenFractions(String text) {
    final parts = <Widget>[];
    final buf = StringBuffer();
    void flush() {
      if (buf.isEmpty) return;
      final chunk = buf.toString();
      buf.clear();
      if (_hasRadical(chunk)) {
        parts.addAll(_buildRadicalParts(chunk));
      } else if (_exponentRegex.hasMatch(chunk)) {
        parts.addAll(_exponentInlinePartsNoFraction(chunk));
      } else {
        parts.add(_plain(chunk));
      }
    }

    var i = 0;
    while (i < text.length) {
      if (text[i] != '(' && text[i] != '{' && text[i] != '[') {
        buf.write(text[i]);
        i++;
        continue;
      }
      final close = _matchingClose(text, i);
      if (close == null) {
        buf.write(text.substring(i));
        break;
      }
      final interior = text.substring(i + 1, close);
      if (!interior.contains('/')) {
        buf.write(text.substring(i, close + 1));
        i = close + 1;
        continue;
      }
      flush();
      final core = _pureFractionCore(interior);
      if (core != null) {
        parts.addAll(_buildFractionParts(core));
      } else {
        parts.add(Text(text[i], style: style));
        parts.addAll(_buildFractionParts(interior));
        parts.add(Text(text[close], style: style));
      }
      i = close + 1;
    }
    flush();
    return parts;
  }

  /// 분수를 분자·분모 위젯만 스택하고, 접두/접미는 옆 텍스트 위젯으로 둠.
  /// 예: `f(x) = 2/(x-1)+3` → Text("f(x) = ") + Stacked(2,x-1) + Text("+3")
  List<Widget> _buildFractionParts(String text) {
    if (text.isEmpty) return const [];

    final slash = _topLevelSlashIndex(text);
    if (slash == null) {
      if (_containsParenSlash(text)) {
        return _buildNestedParenFractions(text);
      }
      if (_exponentRegex.hasMatch(text) && !_hasRadical(text)) {
        return _exponentInlinePartsNoFraction(text);
      }
      return [_plain(text)];
    }

    final numSpan = _fractionNumSpan(text, slash);
    final denSpan = _fractionDenSpan(text, slash);
    // 비정상 스팬이면 레거시 정규식 폴백
    if (numSpan.$1 >= numSpan.$2 ||
        denSpan.$1 >= denSpan.$2 ||
        numSpan.$2 > slash ||
        denSpan.$1 <= slash) {
      return _buildFractionPartsLegacy(text);
    }

    final parts = <Widget>[];
    if (numSpan.$1 > 0) {
      parts.addAll(_buildLooseParts(text.substring(0, numSpan.$1)));
    }

    final num = _stripOuterParentheses(text.substring(numSpan.$1, numSpan.$2));
    final den = _stripOuterParentheses(text.substring(denSpan.$1, denSpan.$2));
    parts.add(_StackedFraction(numerator: num, denominator: den, style: style));

    if (denSpan.$2 < text.length) {
      final suffix = text.substring(denSpan.$2);
      // 접미에 또 분수·근호가 있으면 재귀
      if (_topLevelSlashIndex(suffix) != null ||
          _containsParenSlash(suffix) ||
          _fractionRegex.hasMatch(suffix) ||
          _hasRadical(suffix) ||
          _exponentRegex.hasMatch(suffix)) {
        if (_hasRadical(suffix) &&
            _topLevelSlashIndex(suffix) == null &&
            !_containsParenSlash(suffix)) {
          parts.addAll(_buildRadicalParts(suffix));
        } else if (_topLevelSlashIndex(suffix) != null ||
            _containsParenSlash(suffix) ||
            _fractionRegex.hasMatch(suffix)) {
          parts.addAll(_buildFractionParts(suffix));
        } else if (_exponentRegex.hasMatch(suffix)) {
          parts.addAll(_exponentInlinePartsNoFraction(suffix));
        } else {
          parts.addAll(_buildLooseParts(suffix));
        }
      } else if (suffix.isNotEmpty) {
        parts.addAll(_buildLooseParts(suffix));
      }
    }
    return parts;
  }

  /// 레거시 정규식 기반 (스팬 파싱 실패 시)
  List<Widget> _buildFractionPartsLegacy(String text) {
    if (!_fractionRegex.hasMatch(text)) {
      return [_plain(text)];
    }
    final parts = <Widget>[];
    var c = 0;
    for (final m in _fractionRegex.allMatches(text)) {
      if (m.start > c) {
        parts.add(_plain(text.substring(c, m.start)));
      }
      parts.add(
        _StackedFraction(
          numerator: _stripOuterParentheses(m.group(1)!),
          denominator: _stripOuterParentheses(m.group(2)!),
          style: style,
        ),
      );
      c = m.end;
    }
    if (c < text.length) {
      parts.add(_plain(text.substring(c)));
    }
    return parts;
  }

  /// 지수만 (분수 재진입 없이)
  List<Widget> _exponentInlinePartsNoFraction(String text) {
    final widgets = <Widget>[];
    var cursor = 0;
    for (final match in _exponentRegex.allMatches(text)) {
      if (match.start > cursor) {
        widgets.add(_plain(text.substring(cursor, match.start)));
      }
      var exp = match.group(2)!;
      if (exp.startsWith('{') && exp.endsWith('}')) {
        exp = exp.substring(1, exp.length - 1);
      }
      widgets.add(
        _Exponent(base: match.group(1)!, exponent: exp, style: style),
      );
      cursor = match.end;
    }
    if (cursor < text.length) {
      widgets.add(_plain(text.substring(cursor)));
    }
    return widgets;
  }

  // 지수 렌더링 ( ^ 표기를 상단 작은 지수로 변환 )
  Widget _buildWithExponents(BuildContext context, String expr) {
    final widgets = <Widget>[];
    var cursor = 0;

    for (final match in _exponentRegex.allMatches(expr)) {
      if (match.start > cursor) {
        final before = expr.substring(cursor, match.start);
        widgets.addAll(_buildRichInlineParts(before));
      }

      String base = match.group(1)!;
      String exp = match.group(2)!;
      if (exp.startsWith('{') && exp.endsWith('}')) {
        exp = exp.substring(1, exp.length - 1);
      }

      widgets.add(_Exponent(base: base, exponent: exp, style: style));

      cursor = match.end;
    }

    if (cursor < expr.length) {
      final after = expr.substring(cursor);
      widgets.addAll(_buildRichInlineParts(after));
    }

    if (_isHangulProse(expr)) {
      return Wrap(
        alignment: WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 1,
        runSpacing: 4,
        children: widgets,
      );
    }
    // 다항 x^2+… 등: Wrap 줄바꿈 대신 한 줄 Row (분수 분자·분모 폭 확보)
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < widgets.length; i++) ...[
            if (i > 0) const SizedBox(width: 1),
            widgets[i],
          ],
        ],
      ),
    );
  }

  /// 행렬 (2x2) 지원: 2행을 감싸는 큰 괄호 + 2×2 격자
  /// 접두/접미에 줄바꿈(객관식 보기 등)이 있으면 줄 단위로 재귀 렌더
  Widget _buildWithMatrix(BuildContext context, String expr) {
    final widgets = <Widget>[];
    var cursor = 0;

    for (final match in _matrixRegex.allMatches(expr)) {
      if (match.start > cursor) {
        final before = expr.substring(cursor, match.start);
        widgets.addAll(_matrixAdjacentParts(before));
      }

      widgets.add(
        Matrix2xDisplay(
          topLeft: match.group(1)!.trim(),
          topRight: match.group(2)!.trim(),
          bottomLeft: match.group(3)!.trim(),
          bottomRight: match.group(4)!.trim(),
          style: style,
        ),
      );

      cursor = match.end;
    }

    if (cursor < expr.length) {
      widgets.addAll(_matrixAdjacentParts(expr.substring(cursor)));
    }

    // 행렬 + 주변 텍스트: 가로 줄바꿈 허용 (좁은 폭)
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 6,
      children: widgets,
    );
  }

  /// 행렬 앞·뒤 조각 — 여러 줄이면 줄마다 MathExpressionDisplay
  List<Widget> _matrixAdjacentParts(String text) {
    if (text.isEmpty) return const [];
    if (!text.contains('\n')) {
      return _buildFractionParts(text);
    }
    final lines = text.split('\n');
    final out = <Widget>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (i > 0) {
        // Wrap 안에서 줄바꿈 강제: 전체 폭 스페이서
        out.add(const SizedBox(width: double.infinity, height: 0));
      }
      if (line.trim().isEmpty) {
        out.add(SizedBox(height: (style.fontSize ?? 14) * 0.2));
        continue;
      }
      // 재귀 시 행렬 없음(이미 분리됨) — 분수·일반 텍스트
      out.add(
        MathExpressionDisplay(
          expression: line,
          style: style,
          textAlign: textAlign,
        ),
      );
    }
    return out;
  }

  String _stripOuterParentheses(String value) => _stripOuterParensStatic(value);

  /// 한글 설명 문장 안의 분수와 앞뒤 글자를 한 문단으로 묶는다.
  /// 예전처럼 분수 위젯과 접미 텍스트를 따로 Wrap 에 넣으면 분수 뒤 문장이
  /// 다음 줄로 밀리고, Row 로 묶으면 긴 접미 문장이 화면 밖으로 넘친다.
  InlineSpan _proseSpanFor(Widget part) {
    if (part is Text) {
      if (part.data != null) {
        return TextSpan(text: part.data, style: part.style);
      }
      if (part.textSpan != null) return part.textSpan!;
    }
    if (part is SizedBox &&
        part.child == null &&
        (part.width ?? 0) == 0 &&
        (part.height ?? 0) == 0) {
      return const TextSpan(text: '');
    }
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: part,
      ),
    );
  }
}

class _Exponent extends StatelessWidget {
  const _Exponent({
    required this.base,
    required this.exponent,
    required this.style,
  });

  final String base;
  final String exponent;
  final TextStyle style;

  bool _needsRich(String s) =>
      s.contains('^') || s.contains('√') || s.contains('/') || s.contains('·');

  @override
  Widget build(BuildContext context) {
    final baseStyle = style;
    final expStyle = style.copyWith(
      fontSize: (style.fontSize ?? 14) * 0.65,
      fontWeight: FontWeight.w600,
      height: 1.0,
    );

    // 밑이 (3^2) 처럼 안쪽 지수를 가지면 재귀 렌더 (괄호 밖 ^ 도 정상 위첨자)
    final baseWidget = _needsRich(base)
        ? MathExpressionDisplay(
            expression: base,
            style: baseStyle,
            textAlign: TextAlign.center,
          )
        : Text(base, style: baseStyle);

    final expWidget = _needsRich(exponent)
        ? MathExpressionDisplay(
            expression: exponent,
            style: expStyle,
            textAlign: TextAlign.center,
          )
        : Text(exponent, style: expStyle);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        baseWidget,
        Transform.translate(
          offset: Offset(0, -(style.fontSize ?? 14) * 0.35),
          child: expWidget,
        ),
      ],
    );
  }

}

/// 분자 위젯 / 가로 구분선 / 분모 위젯 — 세 부분을 세로로만 묶음.
/// 접두(f(x)=)·접미(+q)는 이 위젯 밖에 둠.
class _StackedFraction extends StatelessWidget {
  const _StackedFraction({
    required this.numerator,
    required this.denominator,
    required this.style,
  });

  final String numerator;
  final String denominator;
  final TextStyle style;

  bool _needsRichMath(String s) =>
      s.contains('√') ||
      s.contains('^') ||
      s.contains('²') ||
      s.contains('³') ||
      s.contains('/') ||
      s.contains('∫');

  @override
  Widget build(BuildContext context) {
    final baseSize = style.fontSize ?? 14;
    // 근호·긴 분모(√(x+1)+√x)는 축소율을 줄여 한 줄 가독성 확보
    final denHasRadical = denominator.contains('√');
    final numHasRadical = numerator.contains('√');
    final richShrink = (denHasRadical || numHasRadical) ? 0.98 : 0.88;
    final fracStyle = style.copyWith(
      fontSize: baseSize * richShrink,
      height: 1.15,
      fontWeight: FontWeight.w700,
    );
    final plainStyle = style.copyWith(
      fontSize: baseSize * 0.88,
      height: 1.05,
      fontWeight: FontWeight.w700,
    );

    // 분자·분모: 한 줄 유지 (softWrap false). 좁은 부모에서는 FittedBox 로 축소.
    Widget piece(String s, {required bool rich}) {
      final t = s.trim();
      if (t.isEmpty) {
        return Text('?', style: plainStyle, textAlign: TextAlign.center);
      }
      if (_needsRichMath(t)) {
        return MathExpressionDisplay(
          expression: t,
          style: rich ? fracStyle : plainStyle,
        );
      }
      // 다항 2x²+3x-1 등 — 줄바꿈 없이 전체 폭 확보
      return Text(
        t,
        style: plainStyle,
        textAlign: TextAlign.center,
        softWrap: false,
        maxLines: 1,
        overflow: TextOverflow.visible,
      );
    }

    // IntrinsicWidth 로 분자·분모 실제 폭 확보 후, 가로선 맞춤
    // 바깥 FittedBox: 패널이 좁아도 중간 줄바꿈 대신 축소
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              piece(numerator, rich: numHasRadical),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                height: (baseSize * 0.1).clamp(1.5, 3.0),
                width: double.infinity,
                color: style.color ?? Colors.white,
              ),
              piece(denominator, rich: denHasRadical),
            ],
          ),
        ),
      ),
    );
  }
}

/// 교과서형 제곱근: 갈고리+가로선이 **한 획**으로 이어지고,
/// 피제곱근(10 등)은 가로선 **안(아래)** 에 배치.
/// 유니코드 `√10` 만 쓰면 가로선이 없어 숫자가 근호 밖으로 보임.
class _Radical extends StatelessWidget {
  const _Radical({required this.radicand, required this.style, this.rootIndex});

  final String radicand;
  final TextStyle style;

  /// n제곱근 지수 (√[3]{8} → "3"). 없으면 제곱근.
  final String? rootIndex;

  @override
  Widget build(BuildContext context) {
    final baseSize = style.fontSize ?? 14;
    final color = style.color ?? Colors.white;
    final stroke = (baseSize * 0.11).clamp(1.5, 2.6);
    // 왼쪽 갈고리 폭 · 위 가로선 여백 · 오른쪽 살짝 여유
    final hasIndex = rootIndex != null && rootIndex!.isNotEmpty;
    final padL = baseSize * (hasIndex ? 0.92 : 0.78);
    // x^2 / x² 등 지수가 가로선(vinculum)과 겹치지 않도록 위 여유 확보
    final hasSuper =
        radicand.contains('^') ||
        radicand.contains('²') ||
        radicand.contains('³');
    final padT = baseSize * (hasSuper || hasIndex ? 0.42 : 0.22);
    final padR = baseSize * 0.18;
    final padB = baseSize * 0.08;

    final contentStyle = style.copyWith(
      height: 1.05,
      fontWeight: style.fontWeight ?? FontWeight.w700,
      fontSize: baseSize * 0.96,
    );

    // 근호 안: ^2 → ² 로 바꿔 위첨자 Transform 겹침 완화
    final radicandNorm = radicand
        .replaceAll('x^2', 'x²')
        .replaceAll('x^{2}', 'x²')
        .replaceAll('^2', '²')
        .replaceAll('^3', '³');

    final content = radicandNorm.isEmpty
        ? SizedBox(width: baseSize * 0.45, height: baseSize * 0.85)
        : MathExpressionDisplay(expression: radicandNorm, style: contentStyle);

    final painted = CustomPaint(
      // child 크기에 맞춰 전체 근호(갈고리+덮개선)를 한 번에 그림
      painter: _FullRadicalPainter(
        color: color,
        strokeWidth: stroke,
        padLeft: padL,
        padTop: padT,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: padL,
          top: padT,
          right: padR,
          bottom: padB,
        ),
        child: content,
      ),
    );

    final body = hasIndex
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              painted,
              Positioned(
                left: 0,
                top: 0,
                child: Text(
                  rootIndex!,
                  style: style.copyWith(
                    fontSize: baseSize * 0.48,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
              ),
            ],
          )
        : painted;

    return Padding(
      padding: EdgeInsets.only(
        left: baseSize * 0.02,
        right: baseSize * 0.04,
        top: baseSize * 0.04,
        bottom: baseSize * 0.02,
      ),
      child: body,
    );
  }
}

/// 내용 박스 기준으로 연속된 √ 경로를 그림.
/// ```
///      ________________  ← vinculum (내용 폭 전체)
///     /
///   \/   10            ← 피제곱근이 선 아래·갈고리 오른쪽
/// ```
class _FullRadicalPainter extends CustomPainter {
  _FullRadicalPainter({
    required this.color,
    required this.strokeWidth,
    required this.padLeft,
    required this.padTop,
  });

  final Color color;
  final double strokeWidth;
  final double padLeft;
  final double padTop;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final w = size.width;
    final h = size.height;
    // 가로선 y: 내용 위 패딩 안쪽
    final barY = (padTop * 0.42).clamp(strokeWidth, padTop - strokeWidth * 0.3);
    // 갈고리 구간 (내용 왼쪽)
    final hookRight = padLeft * 0.92;
    final dipX = padLeft * 0.38;
    final dipY = h * 0.88;
    final tickY = h * 0.48;
    final tickLeft = padLeft * 0.06;
    final midX = padLeft * 0.22;

    final path = Path()
      // 왼쪽 짧은 가로 틱
      ..moveTo(tickLeft, tickY)
      ..lineTo(midX, tickY)
      // 아래로 깊게
      ..lineTo(dipX, dipY)
      // 다시 올라와 가로선 시작점과 연결
      ..lineTo(hookRight, barY)
      // 피제곱근 위를 덮는 가로선 (오른쪽 끝까지)
      ..lineTo(w - strokeWidth * 0.5, barY);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FullRadicalPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.padLeft != padLeft ||
      oldDelegate.padTop != padTop;
}

/// 시그마(∑) 기호에 위아래 극한(시작/끝 범위)을 붙여 수학적 표기법으로 렌더링하는 위젯.
/// Column+Align+Translate 기반으로 limits가 항상 레이아웃에 포함되어 보이도록 (이전 Stack 음수 offset 클리핑 문제 수정).
/// 고등 시그마 탭(SIG levels) 등에서 ∑_{k=1}^n k 형태의 upper/lower 가 제대로 보이게 함.
/// 극한 기호: lim with approach under (시그마와 같이 레이아웃 보장)
/// 예: lim_{x→2+} f(x)  (우극한은 밑의 a+, 위첨자 a^{+} 아님)
class LimitNotation extends StatelessWidget {
  const LimitNotation({
    super.key,
    required this.approach,
    required this.of,
    required this.style,
  });

  final String approach; // x→2, x→1+, x→∞
  final String of; // f(x)
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final baseSize = style.fontSize ?? 16;
    final limStyle = style.copyWith(
      fontSize: baseSize * 1.05,
      fontWeight: FontWeight.w800,
      height: 1.0,
      fontStyle: FontStyle.italic,
    );
    final underStyle = style.copyWith(
      fontSize: baseSize * 0.58,
      height: 1.0,
      fontWeight: FontWeight.w600,
    );
    final ofStyle = style.copyWith(
      fontSize: baseSize * 0.95,
      fontWeight: FontWeight.w700,
    );

    // 우·좌극한은 lim 아래 x→a+ / x→a- (위첨자 아님)
    final under = MathExpressionDisplay.flattenLimitApproach(approach);

    // of 에 분수(/) 있으면 가로 분수선으로 렌더
    final ofWidget = of.contains('/')
        ? MathExpressionDisplay(expression: of, style: ofStyle)
        : Text(of, style: ofStyle);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('lim', style: limStyle),
              Transform.translate(
                offset: const Offset(0, -1),
                child: Text(under, style: underStyle),
              ),
            ],
          ),
          if (of.isNotEmpty) ...[const SizedBox(width: 3), ofWidget],
        ],
      ),
    );
  }
}

/// 정적분 ∫ 의 위·아래 끝점. 두 끝점의 가운데를 같은 세로선에 둔다.
/// [showSign] 이 false 이면 계산 막대 `[F(x)]` 뒤의 끝점만 그린다.
/// 끝점이 분수(내부 표지 [MathExpressionDisplay.boundSlash])이면 작은 가로 분수로 쌓는다.
class _IntegralLimits extends StatelessWidget {
  const _IntegralLimits({
    required this.lower,
    required this.upper,
    required this.style,
    this.showSign = true,
  });

  final String lower;
  final String upper;
  final TextStyle style;
  final bool showSign;

  static bool _isFraction(String v) =>
      v.contains(MathExpressionDisplay.boundSlash);

  static String _unwrap(String v) {
    var body = v.trim();
    if (body.length >= 2 && body.startsWith('(') && body.endsWith(')')) {
      body = body.substring(1, body.length - 1).trim();
    }
    return body;
  }

  Widget _limit(String text, TextStyle limitStyle, StrutStyle strut) {
    if (!_isFraction(text)) {
      return Text(
        text,
        style: limitStyle,
        strutStyle: strut,
        textAlign: TextAlign.center,
      );
    }
    final at = text.indexOf(MathExpressionDisplay.boundSlash);
    var numerator = text.substring(0, at).trim();
    final denominator = _unwrap(text.substring(at + 1));
    var sign = '';
    if (numerator.startsWith('−')) {
      sign = '−';
      numerator = numerator.substring(1);
    }
    numerator = _unwrap(numerator);
    final partStyle = limitStyle.copyWith(
      fontSize: (limitStyle.fontSize ?? 10) * 0.9,
    );
    final fraction = IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(numerator, style: partStyle, textAlign: TextAlign.center),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(vertical: 1),
            color: limitStyle.color ?? Colors.black,
          ),
          Text(denominator, style: partStyle, textAlign: TextAlign.center),
        ],
      ),
    );
    if (sign.isEmpty) return fraction;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Text(sign, style: limitStyle), fraction],
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = style.fontSize ?? 16;
    final limitSize = base * 0.55;
    final hasFraction = _isFraction(lower) || _isFraction(upper);
    final columnHeight = limitSize * 2 + base * 0.16;
    final signSize = (hasFraction ? base * 2.1 : columnHeight) / 0.92;
    final limitStyle = style.copyWith(
      fontSize: limitSize,
      height: 1.0,
      fontWeight: FontWeight.w700,
    );
    final strut = StrutStyle(
      fontSize: limitSize,
      height: 1.0,
      forceStrutHeight: true,
    );
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _limit(upper, limitStyle, strut),
        if (hasFraction) SizedBox(height: base * 0.12),
        _limit(lower, limitStyle, strut),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showSign)
            Text(
              '∫',
              style: style.copyWith(
                fontSize: signSize,
                height: 1.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          if (hasFraction)
            column
          else
            SizedBox(height: columnHeight, child: column),
        ],
      ),
    );
  }
}

class SigmaNotation extends StatelessWidget {
  const SigmaNotation({
    super.key,
    required this.lowerLimit,
    required this.upperLimit,
    required this.summand,
    required this.style,
    this.sigmaSizeMultiplier = 1.6,
  });

  final String lowerLimit; // 예: "k=1"
  final String upperLimit; // 예: "n"
  final String summand; // 합산되는 식, 예: "k" 또는 "(2k+1)"
  final TextStyle style;
  final double sigmaSizeMultiplier;

  @override
  Widget build(BuildContext context) {
    final baseSize = style.fontSize ?? 16;
    final sigmaSize = baseSize * sigmaSizeMultiplier;

    final limitStyle = style.copyWith(
      fontSize: baseSize * 0.6,
      height: 1.0,
      fontWeight: FontWeight.w600,
    );

    final summandStyle = style.copyWith(
      fontSize: baseSize * 0.95,
      fontWeight: FontWeight.w700,
    );

    // 시그마 + 위/아래 첨자 (Column 기반으로 레이아웃 보장, 클리핑/비가시성 문제 해결)
    // 이전 Stack + 음수 Positioned는 부모 제약 시 limits가 잘리거나 보이지 않음.
    // 이제 Column + Align으로 위/아래 범위(시작/끝)가 항상 공간을 차지하고 보이도록.
    // upper는 sigma 오른쪽 위, lower는 왼쪽 아래 느낌으로 Align 사용.
    final sigmaWithLimits = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 위 첨자 (upper limit): sigma 위로 붙이기 위해 살짝 아래로 이동 (translate)
        Transform.translate(
          offset: const Offset(0, 1.5),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(upperLimit, style: limitStyle),
          ),
        ),
        // 중앙 큰 시그마 (높이 조정으로 limits와 더 붙게)
        Text(
          '∑',
          style: style.copyWith(
            fontSize: sigmaSize,
            fontWeight: FontWeight.w900,
            height: 0.85,
          ),
        ),
        // 아래 첨자 (lower limit): sigma 아래로 붙이기 위해 살짝 위로 이동
        Transform.translate(
          offset: const Offset(0, -1.5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(lowerLimit, style: limitStyle),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          sigmaWithLimits,
          const SizedBox(width: 4),
          // 합산 대상 식
          Text(summand, style: summandStyle),
        ],
      ),
    );
  }
}

/// 2×2 행렬 — 높이 전체 곡선 괄호 + 2×2 숫자 격자.
/// 소괄호 `( )` 텍스트가 아니라, 좌·우 곡선이 행 높이를 감싸는 교과서형 표기.
class Matrix2xDisplay extends StatelessWidget {
  const Matrix2xDisplay({
    super.key,
    required this.topLeft,
    required this.topRight,
    required this.bottomLeft,
    required this.bottomRight,
    required this.style,
    this.cellWidth,
  });

  final String topLeft;
  final String topRight;
  final String bottomLeft;
  final String bottomRight;
  final TextStyle style;
  final double? cellWidth;

  @override
  Widget build(BuildContext context) {
    final baseSize = style.fontSize ?? 14;
    final entries = [topLeft, topRight, bottomLeft, bottomRight];
    final maxChars = entries
        .map((e) => e.length)
        .reduce((a, b) => a > b ? a : b);
    final resolvedCellWidth =
        cellWidth ?? (maxChars * baseSize * 0.62 + 14).clamp(30.0, 80.0);
    final rowGap = baseSize * 0.22;
    final cellPadV = baseSize * 0.12;
    final cellPadH = baseSize * 0.18;
    // 두 행 + 패딩 + 간격 → 괄호 높이
    final gridHeight = baseSize * 0.95 * 2 + cellPadV * 4 + rowGap + 2;
    final bracketWidth = (baseSize * 0.42).clamp(8.0, 16.0);

    final cellStyle = style.copyWith(
      fontSize: baseSize * 0.95,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: FontWeight.w700,
      height: 1.0,
      color: style.color,
    );

    Widget cell(String v) => SizedBox(
      width: resolvedCellWidth,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: cellPadH, vertical: cellPadV),
        child: Text(v, style: cellStyle, textAlign: TextAlign.center),
      ),
    );

    final grid = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [cell(topLeft), cell(topRight)],
        ),
        SizedBox(height: rowGap),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [cell(bottomLeft), cell(bottomRight)],
        ),
      ],
    );

    final bracketColor = style.color ?? Colors.white;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: baseSize * 0.08,
        vertical: baseSize * 0.06,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomPaint(
            size: Size(bracketWidth, gridHeight),
            painter: _MatrixBracketPainter(
              isLeft: true,
              color: bracketColor,
              strokeWidth: (baseSize * 0.09).clamp(1.4, 2.4),
            ),
          ),
          SizedBox(width: baseSize * 0.12),
          grid,
          SizedBox(width: baseSize * 0.12),
          CustomPaint(
            size: Size(bracketWidth, gridHeight),
            painter: _MatrixBracketPainter(
              isLeft: false,
              color: bracketColor,
              strokeWidth: (baseSize * 0.09).clamp(1.4, 2.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// 행렬 좌·우 곡선 괄호 — 높이 전체를 한 획의 곡선으로 그림.
class _MatrixBracketPainter extends CustomPainter {
  const _MatrixBracketPainter({
    required this.isLeft,
    required this.color,
    required this.strokeWidth,
  });

  final bool isLeft;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final path = Path();
    if (isLeft) {
      // 위 끝 → 왼쪽 바깥으로 볼록 → 아래 끝 (열린 쪽은 오른쪽)
      path.moveTo(w * 0.92, h * 0.02);
      path.cubicTo(w * 0.15, h * 0.12, w * 0.15, h * 0.88, w * 0.92, h * 0.98);
    } else {
      path.moveTo(w * 0.08, h * 0.02);
      path.cubicTo(w * 0.85, h * 0.12, w * 0.85, h * 0.88, w * 0.08, h * 0.98);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MatrixBracketPainter oldDelegate) {
    return oldDelegate.isLeft != isLeft ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
