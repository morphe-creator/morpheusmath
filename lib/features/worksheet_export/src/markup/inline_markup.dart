/// 콘텐츠 공용 글자 마크업 해석기: `**굵게**` · `$수식$`.
///
/// 수식 안쪽은 LaTeX 일부만 쓴다: `^{}` `_{}` `\frac{}{}` `\sqrt{}` `\text{}` + 기호 명령(`\times` …).
/// Word(OMML)와 PDF 렌더러가 같은 수식 트리([MathNode])를 쓰므로 두 포맷의 조판이 같다.
library;

sealed class InlineRun {
  const InlineRun();
}

class TextRun extends InlineRun {
  const TextRun(this.text, {this.bold = false});
  final String text;
  final bool bold;
}

class MathRun extends InlineRun {
  const MathRun(this.node, {this.bold = false});
  final MathRow node;
  final bool bold;
}

sealed class MathNode {
  const MathNode();
}

class MathRow extends MathNode {
  const MathRow(this.items);
  final List<MathNode> items;
  bool get isEmpty => items.isEmpty;
}

/// 글자 조각. [upright] = 똑바로(숫자 · 기호 · \text) / false = 변수(기울임)
class MathText extends MathNode {
  const MathText(this.text, {this.upright = true});
  final String text;
  final bool upright;
}

class MathScript extends MathNode {
  const MathScript(this.base, {this.sup, this.sub});
  final MathNode base;
  final MathRow? sup, sub;
}

class MathFrac extends MathNode {
  const MathFrac(this.num, this.den);
  final MathRow num, den;
}

class MathSqrt extends MathNode {
  const MathSqrt(this.body, {this.index});
  final MathRow body;
  final MathRow? index;
}

/// 수식 기호 명령 → 글자
const Map<String, String> kMathSymbols = {
  'times': '×', 'div': '÷', 'cdot': '·', 'pm': '±', 'mp': '∓', 'le': '≤', 'leq': '≤', 'ge': '≥', 'geq': '≥',
  'ne': '≠', 'neq': '≠', 'approx': '≈', 'to': '→', 'rightarrow': '→', 'leftarrow': '←', 'Rightarrow': '⇒',
  'rightleftharpoons': '⇌', 'infty': '∞', 'circ': '°', 'deg': '°', 'degree': '°', 'minus': '−', 'cdots': '⋯', 'ldots': '…',
  'alpha': 'α', 'beta': 'β', 'gamma': 'γ', 'delta': 'δ', 'Delta': 'Δ', 'theta': 'θ', 'lambda': 'λ', 'mu': 'μ', 'pi': 'π',
  'Pi': 'Π', 'sigma': 'σ', 'Sigma': 'Σ', 'omega': 'ω', 'Omega': 'Ω', 'phi': 'φ', 'Phi': 'Φ', 'eta': 'η', 'rho': 'ρ', 'tau': 'τ',
  'epsilon': 'ε', 'varepsilon': 'ε', 'nu': 'ν', 'kappa': 'κ', 'chi': 'χ', 'psi': 'ψ', 'xi': 'ξ', 'zeta': 'ζ',
  'cap': '∩', 'cup': '∪', 'in': '∈', 'notin': '∉', 'subset': '⊂', 'emptyset': '∅', 'therefore': '∴', 'because': '∵',
  'angle': '∠', 'triangle': '△', 'perp': '⊥', 'parallel': '∥', 'equiv': '≡', 'propto': '∝', 'sim': '∼',
  'lt': '<', 'gt': '>', '%': '%', ',': ' ', ';': ' ', ' ': ' ', 'quad': '  ', 'qquad': '    ', '{': '{', '}': '}', '\\': ' ',
  'prime': '′', 'hbar': 'ℏ', 'ell': 'ℓ', 'langle': '⟨', 'rangle': '⟩', 'vert': '|', 'mid': '|', 'cdotp': '·', 'bullet': '•',
};

class InlineMarkup {
  InlineMarkup._();

  /// `**굵게**` · `$수식$` 을 조각으로 나눈다. `\$` 는 글자 $ 로 둔다.
  static List<InlineRun> parse(String src) {
    final out = <InlineRun>[];
    var bold = false;
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty) {
        out.add(TextRun(buf.toString(), bold: bold));
        buf.clear();
      }
    }

    var i = 0;
    while (i < src.length) {
      if (src.startsWith('**', i)) {
        flush();
        bold = !bold;
        i += 2;
        continue;
      }
      if (src.startsWith(r'\$', i)) {
        buf.write(r'$');
        i += 2;
        continue;
      }
      if (src[i] == r'$') {
        final end = src.indexOf(r'$', i + 1);
        if (end > i) {
          flush();
          out.add(MathRun(parseMath(src.substring(i + 1, end)), bold: bold));
          i = end + 1;
          continue;
        }
      }
      buf.write(src[i]);
      i++;
    }
    flush();
    return out;
  }

  /// 마크업을 지운 평문 (검색 · 길이 추정 · 테스트용). 수식은 사람이 읽는 꼴로 펼친다.
  static String plain(String src) {
    final b = StringBuffer();
    for (final r in parse(src)) {
      switch (r) {
        case TextRun(:final text):
          b.write(text);
        case MathRun(:final node):
          b.write(mathPlain(node));
      }
    }
    return b.toString();
  }

  static String mathPlain(MathNode n) => switch (n) {
        MathRow(:final items) => items.map(mathPlain).join(),
        MathText(:final text) => text,
        MathScript(:final base, :final sup, :final sub) =>
          '${mathPlain(base)}${sub == null ? '' : '_${mathPlain(sub)}'}${sup == null ? '' : '^${mathPlain(sup)}'}',
        MathFrac(:final num, :final den) => '(${mathPlain(num)})/(${mathPlain(den)})',
        MathSqrt(:final body) => '√(${mathPlain(body)})',
      };

  static MathRow parseMath(String src) => _MathParser(src).parseRow(null);
}

class _MathParser {
  _MathParser(this.s);
  final String s;
  int i = 0;

  MathRow parseRow(String? closer) {
    final items = <MathNode>[];
    final text = StringBuffer();
    void flushText() {
      if (text.isEmpty) return;
      items.addAll(_splitText(text.toString()));
      text.clear();
    }

    while (i < s.length) {
      final c = s[i];
      if (closer != null && c == closer) {
        i++;
        break;
      }
      if (c == '{') {
        flushText();
        i++;
        items.add(parseRow('}'));
        continue;
      }
      if (c == '^' || c == '_') {
        flushText();
        i++;
        final arg = _arg();
        final base = items.isEmpty ? const MathText('') : items.removeLast();
        if (base is MathScript && ((c == '^' && base.sup == null) || (c == '_' && base.sub == null))) {
          items.add(MathScript(base.base, sup: c == '^' ? arg : base.sup, sub: c == '_' ? arg : base.sub));
        } else {
          items.add(MathScript(base, sup: c == '^' ? arg : null, sub: c == '_' ? arg : null));
        }
        continue;
      }
      if (c == '\\') {
        final m = RegExp(r'\\([A-Za-z]+|.)').matchAsPrefix(s, i);
        if (m == null) {
          i++;
          continue;
        }
        final cmd = m.group(1)!;
        i = m.end;
        switch (cmd) {
          case 'frac' || 'dfrac' || 'tfrac':
            flushText();
            final a = _arg(), b = _arg();
            items.add(MathFrac(a, b));
          case 'sqrt':
            flushText();
            MathRow? idx;
            _skipSpaces();
            if (i < s.length && s[i] == '[') {
              final end = s.indexOf(']', i);
              idx = _MathParser(s.substring(i + 1, end)).parseRow(null);
              i = end + 1;
            }
            items.add(MathSqrt(_arg(), index: idx));
          case 'text' || 'mathrm' || 'mbox' || 'textrm' || 'mathbf' || 'textbf' || 'operatorname':
            flushText();
            _skipSpaces();
            if (i < s.length && s[i] == '{') {
              final end = _matching(i);
              items.add(MathText(s.substring(i + 1, end)));
              i = end + 1;
            }
          case 'left' || 'right' || 'big' || 'Big' || 'bigg' || 'displaystyle':
            break; // 괄호 크기 명령은 무시 (다음 글자가 괄호)
          case 'overline' || 'bar':
            flushText();
            items.add(_arg()); // 선분 표기는 글자만 (기존 앱 SEG{} 와 같은 의미가 필요한 콘텐츠는 아직 없음)
          default:
            final sym = kMathSymbols[cmd];
            if (sym != null) {
              text.write(sym);
            } else {
              text.write(cmd);
            }
        }
        continue;
      }
      text.write(c);
      i++;
    }
    flushText();
    return MathRow(items);
  }

  void _skipSpaces() {
    while (i < s.length && s[i] == ' ') {
      i++;
    }
  }

  int _matching(int open) {
    var depth = 0;
    for (var k = open; k < s.length; k++) {
      if (s[k] == '{') depth++;
      if (s[k] == '}') {
        depth--;
        if (depth == 0) return k;
      }
    }
    return s.length - 1;
  }

  /// 명령 인자 하나: `{…}` 묶음 또는 글자 하나(숫자는 한 자리)
  MathRow _arg() {
    _skipSpaces();
    if (i >= s.length) return const MathRow([]);
    if (s[i] == '{') {
      i++;
      return parseRow('}');
    }
    if (s[i] == '\\') {
      final m = RegExp(r'\\([A-Za-z]+|.)').matchAsPrefix(s, i)!;
      i = m.end;
      final sym = kMathSymbols[m.group(1)!] ?? m.group(1)!;
      return MathRow([MathText(sym)]);
    }
    final c = s[i++];
    return MathRow([MathText(c, upright: !_isLetter(c))]);
  }

  /// 글자 묶음을 위첨자 밑(base)을 고를 수 있게 나눈다: 숫자 묶음 · 라틴 글자 하나씩 · 나머지 묶음.
  static List<MathNode> _splitText(String t) {
    final out = <MathNode>[];
    final re = RegExp(r'[0-9]+(?:\.[0-9]+)?|[A-Za-z]|[^0-9A-Za-z]+');
    for (final m in re.allMatches(t)) {
      final g = m.group(0)!;
      out.add(MathText(g, upright: !(g.length == 1 && _isLetter(g))));
    }
    return out;
  }

  static bool _isLetter(String c) => RegExp(r'^[A-Za-z]$').hasMatch(c);
}
