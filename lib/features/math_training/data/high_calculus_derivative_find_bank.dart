import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 고등 미분 — 「도함수를 구하라」유형 문항 은행.
///
/// H-DER-02(도함수) · 04(다항) · 05(곱) · 06(몫) · 07(합성)
/// 세션(기본 20문항)에서 같은 질문이 반복되지 않도록, 계수·차수를
/// 조합한 고유 문항을 미리 만들고 생성기가 비복원 추출한다.
///
/// H-DER-06은 고2에서 공식의 구조만 연습하고, 유리식 계산은
/// H-DER-06-H3에서만 다룬다. H-DER-07-H3도 고3 확장 문항이다.
class DerivativeFindItem {
  const DerivativeFindItem({
    required this.id,
    required this.kind,
    required this.question,
    required this.correct,
    required this.distractors,
    required this.explanation,
  });

  /// concept | compute | eval | reverse
  final String id;
  final String kind;
  final String question;
  final String correct;
  final List<String> distractors;
  final String explanation;
}

class HighCalculusDerivativeFindBank {
  HighCalculusDerivativeFindBank._();

  static final List<DerivativeFindItem> der02 = List.unmodifiable(_buildDer02());
  static final List<DerivativeFindItem> der04 = List.unmodifiable(_buildDer04());
  static final List<DerivativeFindItem> der05 = List.unmodifiable(_buildDer05());
  static final List<DerivativeFindItem> der06 = List.unmodifiable(_buildDer06());
  static final List<DerivativeFindItem> der06High3 =
      List.unmodifiable(_buildDer06High3());
  static final List<DerivativeFindItem> der07 = List.unmodifiable(_buildDer07());
  static final List<DerivativeFindItem> der07High3 =
      List.unmodifiable(_buildDer07High3());

  static List<DerivativeFindItem> forLevel(String levelId) => switch (levelId) {
        'H-DER-02' => der02,
        'H-DER-04' => der04,
        'H-DER-05' => der05,
        'H-DER-06' => der06,
        'H-DER-06-H3' => der06High3,
        'H-DER-07' => der07,
        'H-DER-07-H3' => der07High3,
        _ => const [],
      };
}

const _sup = {
  1: '',
  2: '²',
  3: '³',
  4: '⁴',
  5: '⁵',
  6: '⁶',
};

/// 계수 앞부분: 1 → '', −1 → '−', 그 밖은 U+2212 부호.
String _coefPrefix(int c) {
  if (c == 1) return '';
  if (c == -1) return '−';
  return c < 0 ? '−${-c}' : '$c';
}

/// 부호 있는 분수 n/(den). 분모식이 거듭제곱이면 분모 전체를 괄호로 묶어
/// 분수선 아래에 지수까지 함께 놓이게 한다. 음수는 U+2212.
String _signedFrac(int n, String den) {
  final sign = n < 0 ? '−' : '';
  return '$sign${n.abs()}/($den)';
}

/// 오답 목록에서 정답·중복을 빼고, 모자라면 예비 오답으로 채운다.
List<String> _distinctDistractors(
  String correct,
  List<String> primary,
  List<String> spare,
) {
  final out = <String>[];
  for (final d in [...primary, ...spare]) {
    if (d == correct || out.contains(d)) continue;
    out.add(d);
    if (out.length == primary.length) break;
  }
  return out;
}

String _xPow(int p) {
  if (p == 0) return '';
  if (p == 1) return 'x';
  return 'x${_sup[p] ?? mmSup(p)}';
}

/// 다항식 문자열. terms: (계수, 차수), 0계수 생략, 높은 차수 먼저.
String formatPolyTerms(Iterable<(int, int)> terms) {
  final sorted = terms.where((t) => t.$1 != 0).toList()
    ..sort((a, b) => b.$2.compareTo(a.$2));
  if (sorted.isEmpty) return '0';
  final buf = StringBuffer();
  var first = true;
  for (final (c, p) in sorted) {
    final abs = c.abs();
    final String body;
    if (p == 0) {
      body = '$abs';
    } else {
      final xp = _xPow(p);
      body = abs == 1 ? xp : '$abs$xp';
    }
    if (first) {
      buf.write(c < 0 ? '−$body' : body);
      first = false;
    } else {
      buf.write(c < 0 ? '−$body' : '+$body');
    }
  }
  return buf.toString();
}

List<(int, int)> derivTerms(Iterable<(int, int)> f) {
  final out = <(int, int)>[];
  for (final (c, p) in f) {
    if (p == 0 || c == 0) continue;
    out.add((c * p, p - 1));
  }
  return out;
}

int evalPoly(Iterable<(int, int)> terms, int x) {
  var s = 0;
  for (final (c, p) in terms) {
    var pow = 1;
    for (var i = 0; i < p; i++) {
      pow *= x;
    }
    s += c * pow;
  }
  return s;
}

List<String> _polyDistractors(List<(int, int)> f, List<(int, int)> fp) {
  final correct = formatPolyTerms(fp);
  final cands = <String>{};

  // 지수만 줄이고 계수 곱을 빠뜨림
  cands.add(
    formatPolyTerms([
      for (final (c, p) in f)
        if (p > 0) (c, p - 1),
    ]),
  );
  // n을 곱하고 지수는 그대로
  cands.add(
    formatPolyTerms([
      for (final (c, p) in f)
        if (p > 0) (c * p, p),
    ]),
  );
  // 상수항을 남김
  final keepC = [
    ...fp,
    for (final (c, p) in f)
      if (p == 0) (c, 0),
  ];
  cands.add(formatPolyTerms(keepC));
  // 첫 항만 미분
  if (fp.length >= 2) {
    cands.add(formatPolyTerms([fp.first]));
  }
  // 한 차수 덜 감소
  cands.add(
    formatPolyTerms([
      for (final (c, p) in f)
        if (p >= 2) (c * p, p),
    ]),
  );
  cands.addAll(const ['0', '1', 'x', '2x', '−x']);
  cands.remove(correct);
  cands.remove('');
  final list = cands.toList();
  return list;
}

DerivativeFindItem _polyCompute({
  required String id,
  required List<(int, int)> f,
  String kind = 'compute',
}) {
  final fp = derivTerms(f);
  final fStr = formatPolyTerms(f);
  final fpStr = formatPolyTerms(fp);
  final lines = <String>[];
  for (final (c, p) in f.where((t) => t.$1 != 0)) {
    if (p == 0) {
      lines.add('상수 $c → 0');
    } else {
      final from = formatPolyTerms([(c, p)]);
      final to = formatPolyTerms(derivTerms([(c, p)]));
      lines.add('($from)′=$to');
    }
  }
  return DerivativeFindItem(
    id: id,
    kind: kind,
    question: 'f(x)=$fStr 일 때 도함수 f′(x)는?',
    correct: fpStr,
    distractors: _polyDistractors(f, fp),
    explanation:
        '【항별 미분】\n'
        '${lines.join('\n')}\n'
        "따라서 f′(x)=$fpStr.",
  );
}

DerivativeFindItem _polyEval({
  required String id,
  required List<(int, int)> f,
  required int a,
}) {
  final fp = derivTerms(f);
  final fStr = formatPolyTerms(f);
  final fpStr = formatPolyTerms(fp);
  final val = evalPoly(fp, a);
  final aLabel = a < 0 ? '($a)' : '$a';
  final nearby = <String>{
    '${val + 1}',
    '${val - 1}',
    '${val + 2}',
    '${val - 2}',
    '${evalPoly(f, a)}',
    '${a * a}',
    '0',
    '$a',
  }..remove('$val');
  return DerivativeFindItem(
    id: id,
    kind: 'eval',
    question: 'f(x)=$fStr 일 때 f′($a)의 값은?',
    correct: '$val',
    distractors: nearby.toList(),
    explanation:
        '【도함수 → 대입】\n'
        "f′(x)=$fpStr\n"
        "f′($a)=$fpStr 에 x=$aLabel 대입 = $val.",
  );
}

List<DerivativeFindItem> _uniqueByQuestion(List<DerivativeFindItem> raw) {
  final seen = <String>{};
  final out = <DerivativeFindItem>[];
  for (final it in raw) {
    if (it.correct.trim().isEmpty) continue;
    if (it.distractors.where((d) => d != it.correct).length < 3) continue;
    if (!seen.add(it.question)) continue;
    out.add(it);
  }
  return out;
}

List<DerivativeFindItem> _buildDer02() {
  final items = <DerivativeFindItem>[
    const DerivativeFindItem(
      id: 'c1',
      kind: 'concept',
      question: '도함수 f′ 에 대한 설명으로 옳은 것은?',
      correct: '각 x에서 미분계수 f′(x) 를 대응시키는 함수',
      distractors: [
        'f의 역함수',
        'f의 부정적분만',
        '항상 상수함수',
        'f(x) 와 항상 같다',
      ],
      explanation:
          '【도함수】\n'
          "미분가능한 각 x 에 f′(x) 를 대응 → 함수 f′.\n"
          "한 점의 값 f′(a) 는 미분계수.",
    ),
    const DerivativeFindItem(
      id: 'c2',
      kind: 'concept',
      question: '도함수 f′(x) 와 미분계수 f′(2) 의 관계로 옳은 것은?',
      correct: 'f′(2) 는 도함수에 x=2 를 대입한 값',
      distractors: [
        '둘은 항상 다른 개념으로 무관',
        'f′(2) 는 도함수 전체',
        'f′(x)=2 이면 f′(2)=x',
        'f′(2) 는 f(2) 와 같다',
      ],
      explanation:
          '【관계】\n'
          "도함수 f′ 에 수를 넣으면 그 점의 미분계수.\n"
          "예: f′(x)=2x 이면 f′(2)=4.",
    ),
    const DerivativeFindItem(
      id: 'c3',
      kind: 'concept',
      question: 'f′(x) 가 어떤 x 에서 존재하면?',
      correct: '그 x 에서 미분가능하다',
      distractors: [
        '반드시 f(x)=0',
        '반드시 극대',
        '그 점에서 불연속',
        '역함수가 없다',
      ],
      explanation: "f′(x) 존재 ⇔ 그 점에서 미분가능.",
    ),
    const DerivativeFindItem(
      id: 'c4',
      kind: 'concept',
      question: '도함수를 구하는 방법으로 알맞은 것은?',
      correct: '정의(극한) 또는 미분법 공식으로 f′(x) 를 구한다',
      distractors: [
        'f(x) 에 x=0 만 대입',
        '역함수만 구하면 됨',
        '적분만 하면 됨',
        '함숫값 표만 있으면 됨',
      ],
      explanation: '정의 또는 (이후) 공식으로 도함수를 구해.',
    ),
    const DerivativeFindItem(
      id: 'c5',
      kind: 'concept',
      question: '“도함수를 구하라”와 “f′(3)을 구하라”의 차이로 옳은 것은?',
      correct: '전자는 식 f′(x), 후자는 그 식에 x=3 을 넣은 수',
      distractors: [
        '둘 다 같은 상수',
        '전자는 함숫값, 후자는 그래프',
        '후자만 도함수이다',
        '전자는 적분, 후자는 미분',
      ],
      explanation:
          '도함수 = x가 들어간 기울기 함수.\n'
          "f′(3) = 그 함수의 x=3 값(미분계수).",
    ),
    const DerivativeFindItem(
      id: 'c6',
      kind: 'concept',
      question: '상수함수 f(x)=c 의 도함수는?',
      correct: 'f′(x)=0',
      distractors: [
        'f′(x)=c',
        'f′(x)=1',
        'f′(x)=cx',
        '없다',
      ],
      explanation:
          '【상수함수】\n'
          '함숫값이 변하지 않으므로 순간변화율 0.\n'
          "(c)′=0.",
    ),
    const DerivativeFindItem(
      id: 'c7',
      kind: 'concept',
      question: '정의 lim_{h→0} [f(x+h)−f(x)]/h 가 나타내는 것은?',
      correct: '도함수 f′(x) (극한이 존재할 때)',
      distractors: [
        '함숫값 f(x)',
        '부정적분',
        '평균만 (극한 없이)',
        'f(x+h)',
      ],
      explanation:
          'x를 고정하고 h→0 한 극한이 곧 그 점의 미분계수.\n'
          '이것을 x의 함수로 모으면 도함수.',
    ),
  ];

  var n = 0;
  void addCompute(List<(int, int)> f) {
    n++;
    items.add(_polyCompute(id: 'p$n', f: f));
  }

  for (final c in const [-7, -5, -4, -3, -2, -1, 2, 3, 4, 5, 6, 8]) {
    addCompute([(c, 0)]);
  }
  for (final a in const [-6, -5, -4, -3, -2, -1, 2, 3, 4, 5, 7]) {
    addCompute([(a, 1)]);
  }
  for (final p in const [2, 3, 4, 5]) {
    addCompute([(1, p)]);
    addCompute([(-1, p)]);
  }
  for (final p in const [2, 3, 4]) {
    for (final a in const [-4, -3, -2, 2, 3, 4, 5]) {
      addCompute([(a, p)]);
    }
  }
  for (final a in const [-2, -1, 1, 2, 3]) {
    for (final b in const [-5, -3, -1, 1, 2, 4]) {
      for (final c in const [0, -4, 3, 6]) {
        addCompute([(a, 2), (b, 1), (c, 0)]);
      }
    }
  }
  for (final a in const [-1, 1, 2]) {
    for (final b in const [-3, 0, 2]) {
      for (final c in const [-2, 1, 4]) {
        addCompute([(a, 3), (b, 2), (c, 1)]);
      }
    }
  }

  // f′(a)
  const evalPolys = <List<(int, int)>>[
    [(1, 2)],
    [(1, 3)],
    [(2, 2)],
    [(3, 2), (-4, 1)],
    [(1, 3), (-2, 1)],
    [(2, 3), (-3, 2)],
    [(1, 2), (5, 0)],
    [(-1, 2), (6, 1)],
    [(4, 1), (-1, 0)],
    [(1, 4)],
    [(2, 2), (3, 1), (-1, 0)],
    [(1, 3), (1, 2), (-1, 1)],
    [(-2, 3), (1, 1)],
    [(5, 2), (-2, 0)],
    [(1, 2), (-6, 1), (2, 0)],
  ];
  const xs = [-2, -1, 1, 2, 3];
  var e = 0;
  for (final f in evalPolys) {
    for (final a in xs) {
      e++;
      items.add(_polyEval(id: 'e$e', f: f, a: a));
    }
  }

  // reverse: which f has given f′
  const reverses = <(String, String, List<String>, String)>[
    (
      '다음 중 도함수가 3x² 인 것은?',
      'f(x)=x³+5',
      ['f(x)=3x²', 'f(x)=x²+3', 'f(x)=3x³', 'f(x)=x³/3'],
      "(x³)′=3x². 상수 +5 는 미분 0.\n(x³/3)′=x², (3x³)′=9x².",
    ),
    (
      '다음 중 도함수가 2x 인 것은?',
      'f(x)=x²−4',
      ['f(x)=2x', 'f(x)=x²+x', 'f(x)=2x²', 'f(x)=x'],
      "(x²)′=2x. 상수 −4 는 0.",
    ),
    (
      '다음 중 도함수가 4x³ 인 것은?',
      'f(x)=x⁴+1',
      ['f(x)=4x³', 'f(x)=x³', 'f(x)=4x⁴', 'f(x)=x⁴/4'],
      "(x⁴)′=4x³.",
    ),
    (
      '다음 중 도함수가 6x−2 인 것은?',
      'f(x)=3x²−2x+7',
      ['f(x)=6x−2', 'f(x)=3x²−2', 'f(x)=6x²−2x', 'f(x)=x²−2x'],
      "(3x²)′=6x, (−2x)′=−2, 상수 0.",
    ),
    (
      '다음 중 도함수가 −3 인 것은?',
      'f(x)=−3x+10',
      ['f(x)=−3', 'f(x)=3x', 'f(x)=−3x²', 'f(x)=10'],
      "일차함수 y=mx+c 의 도함수는 상수 m.",
    ),
    (
      '다음 중 도함수가 0 인 것은?',
      'f(x)=−8',
      ['f(x)=x', 'f(x)=x²', 'f(x)=2x+1', 'f(x)=−8x'],
      '상수함수의 도함수는 0.',
    ),
    (
      '다음 중 도함수가 5x⁴ 인 것은?',
      'f(x)=x⁵−3',
      ['f(x)=5x⁴', 'f(x)=x⁴', 'f(x)=5x⁵', 'f(x)=x⁵/5'],
      "(x⁵)′=5x⁴.",
    ),
    (
      'f′(x)=2x+1 일 때 가능한 원래 함수는?',
      'f(x)=x²+x+4',
      ['f(x)=2x+1', 'f(x)=x²+1', 'f(x)=2x²+x', 'f(x)=x+1'],
      "(x²)′=2x, (x)′=1, 상수 임의.",
    ),
  ];
  var r = 0;
  for (final (q, correct, dist, exp) in reverses) {
    r++;
    items.add(
      DerivativeFindItem(
        id: 'r$r',
        kind: 'reverse',
        question: q,
        correct: correct,
        distractors: dist,
        explanation: '【거꾸로】\n$exp',
      ),
    );
  }

  return _uniqueByQuestion(items);
}

List<DerivativeFindItem> _buildDer04() {
  final items = <DerivativeFindItem>[
    const DerivativeFindItem(
      id: 'c1',
      kind: 'concept',
      question: '(xⁿ)′ = ? (n은 자연수)',
      correct: 'n xⁿ⁻¹',
      distractors: ['xⁿ', 'n xⁿ', 'xⁿ⁻¹', 'n!'],
      explanation:
          '【거듭제곱 미분법】\n'
          "(xⁿ)′ = n xⁿ⁻¹.\n"
          '지수를 계수로, 지수 1 감소.',
    ),
    const DerivativeFindItem(
      id: 'c2',
      kind: 'concept',
      question: '(c f)′ = ? (c는 상수)',
      correct: 'c f′',
      distractors: ['c+f′', "f′/c", "c′·f", '0'],
      explanation: '【상수배】 (c f)′ = c f′.',
    ),
    const DerivativeFindItem(
      id: 'c3',
      kind: 'concept',
      question: '(f±g)′ = ?',
      correct: 'f′±g′',
      distractors: ["f′g′", 'f±g', "f′/g′", '0'],
      explanation: '【합·차】 각각 미분 후 합·차.',
    ),
    const DerivativeFindItem(
      id: 'c4',
      kind: 'concept',
      question: '다항함수를 미분할 때 상수항은?',
      correct: '0이 된다',
      distractors: [
        '그대로 남는다',
        '1이 된다',
        '계수가 된다',
        '부호만 바뀐다',
      ],
      explanation: "(c)′=0. 상수항은 도함수에 나타나지 않아.",
    ),
  ];

  var n = 0;
  void add(List<(int, int)> f) {
    n++;
    items.add(_polyCompute(id: 'p$n', f: f));
  }

  for (final a in const [-3, -2, -1, 1, 2, 3, 4]) {
    for (final b in const [-4, -1, 0, 2, 5]) {
      for (final c in const [-3, 0, 1, 6]) {
        add([(a, 3), (b, 2), (c, 0)]);
      }
    }
  }
  for (final a in const [1, 2, -1]) {
    for (final b in const [-2, 0, 3]) {
      for (final c in const [-5, 1, 4]) {
        for (final d in const [0, -2, 7]) {
          add([(a, 3), (b, 2), (c, 1), (d, 0)]);
        }
      }
    }
  }
  for (final a in const [-1, 1, 2]) {
    for (final k in const [-3, 1, 4]) {
      add([(a, 4), (k, 1)]);
      add([(a, 4), (k, 0)]);
      add([(a, 5), (k, 0)]);
    }
  }

  // 전개 후 미분
  const pairs = <(int, int, int, int)>[
    (1, 1, 1, 3),
    (1, 2, 1, -2),
    (1, -1, 1, 4),
    (2, -1, 1, 3),
    (2, 1, 1, -3),
    (3, 0, 1, 2),
    (1, 5, 1, -5),
    (2, -3, 1, 1),
    (1, 4, 2, -1),
    (3, 1, 1, -2),
    (1, -3, 1, -1),
    (2, 2, 1, 2),
  ];
  var ex = 0;
  for (final (a, b, c, d) in pairs) {
    ex++;
    final left = formatPolyTerms([(a, 1), (b, 0)]);
    final right = formatPolyTerms([(c, 1), (d, 0)]);
    final expanded = <(int, int)>[
      (a * c, 2),
      (a * d + b * c, 1),
      (b * d, 0),
    ];
    final fp = derivTerms(expanded);
    final fpStr = formatPolyTerms(fp);
    final expStr = formatPolyTerms(expanded);
    items.add(
      DerivativeFindItem(
        id: 'ex$ex',
        kind: 'compute',
        question: 'f(x)=($left)($right) 을 전개 후 미분하면 f′(x)는?',
        correct: fpStr,
        distractors: _polyDistractors(expanded, fp),
        explanation:
            '【전개 후 항별】\n'
            '전개: $expStr\n'
            "f′(x)=$fpStr.",
      ),
    );
  }

  const evalF = <List<(int, int)>>[
    [(1, 4), (-2, 1)],
    [(2, 3), (-8, 1), (1, 0)],
    [(1, 3), (-6, 2), (9, 1)],
    [(3, 2), (-5, 1), (1, 0)],
    [(-1, 3), (3, 2)],
    [(1, 5), (-1, 1)],
    [(4, 2), (1, 1), (-3, 0)],
    [(1, 4), (1, 2), (-1, 0)],
  ];
  var e = 0;
  for (final f in evalF) {
    for (final a in const [-2, -1, 1, 2, 3]) {
      e++;
      items.add(_polyEval(id: 'e$e', f: f, a: a));
    }
  }

  const reverses = <(String, String, List<String>, String)>[
    (
      '다음 중 도함수가 3x² 인 것은?',
      'f(x)=x³+5',
      ['f(x)=3x²', 'f(x)=x²+3', 'f(x)=3x³', 'f(x)=x³/3'],
      "(x³)′=3x². 상수 +5 → 0.",
    ),
    (
      '다음 중 도함수가 8x³−2 인 것은?',
      'f(x)=2x⁴−2x',
      ['f(x)=8x³−2', 'f(x)=2x⁴−2', 'f(x)=x⁴−2x', 'f(x)=8x⁴−2x'],
      "(2x⁴)′=8x³, (−2x)′=−2.",
    ),
    (
      'f′(x)=12x²+4x 일 때 가능한 f(x)는?',
      'f(x)=4x³+2x²+1',
      ['f(x)=12x²+4x', 'f(x)=4x³+4x²', 'f(x)=12x³+2x²', 'f(x)=x³+x²'],
      "(4x³)′=12x², (2x²)′=4x.",
    ),
    (
      '다음 중 도함수가 5 인 것은?',
      'f(x)=5x−9',
      ['f(x)=5', 'f(x)=x⁵', 'f(x)=5x²', 'f(x)=x+5'],
      '기울기 5인 일차함수.',
    ),
  ];
  var r = 0;
  for (final (q, correct, dist, exp) in reverses) {
    r++;
    items.add(
      DerivativeFindItem(
        id: 'r$r',
        kind: 'reverse',
        question: q,
        correct: correct,
        distractors: dist,
        explanation: '【거꾸로】\n$exp',
      ),
    );
  }

  return _uniqueByQuestion(items);
}

List<DerivativeFindItem> _buildDer05() {
  final items = <DerivativeFindItem>[
    const DerivativeFindItem(
      id: 'c1',
      kind: 'concept',
      question: '(f g)′ = ?',
      correct: "f′g + f g′",
      distractors: ["f′g′", 'f+g', "f′+g′", 'f/g'],
      explanation:
          '【곱의 미분법】\n'
          "(fg)′ = f′g + fg′.\n"
          '앞 미분×뒤 + 앞×뒤 미분.\n'
          "주의: (fg)′ ≠ f′·g′.",
    ),
    const DerivativeFindItem(
      id: 'c2',
      kind: 'concept',
      question: '곱의 미분법 대신 쓸 수 있는 방법은? (다항)',
      correct: '전개한 뒤 항별로 미분',
      distractors: ['적분만 한다', '역함수를 구한다', '함숫값만 본다', '불가능하다'],
      explanation: '다항 곱은 전개 후 미분 = 곱의 미분 (결과 동일).',
    ),
    const DerivativeFindItem(
      id: 'c3',
      kind: 'concept',
      question: '세 함수 곱 (f g h)′ 로 옳은 것은?',
      correct: "f′gh + f g′ h + f g h′",
      distractors: ["f′g′h′", 'f+g+h', "f′g + g′h", 'fgh'],
      explanation: '각각 한 인자만 미분한 항을 모두 더함.',
    ),
    const DerivativeFindItem(
      id: 'c4',
      kind: 'concept',
      question: '다음 중 잘못된 것은?',
      correct: "(fg)′ = f′ · g′  (항상)",
      distractors: [
        "(fg)′ = f′g + fg′",
        '(x²·x)′ = 3x²',
        "(f+g)′ = f′ + g′",
        "(cf)′ = c f′ (c 상수)",
      ],
      explanation: "도함수의 곱 f′g′ 은 곱의 미분이 아님.",
    ),
  ];

  String lin(int a, int b) => formatPolyTerms([(a, 1), (b, 0)]);

  var n = 0;
  for (final a in const [1, 2, 3, -1]) {
    for (final b in const [-4, -3, -1, 1, 2, 5]) {
      for (final c in const [1, 2, -1]) {
        for (final d in const [-5, -2, 1, 3, 4]) {
          if (a == c && b == d) continue;
          n++;
          final fStr = '(${lin(a, b)})(${lin(c, d)})';
          final expanded = <(int, int)>[
            (a * c, 2),
            (a * d + b * c, 1),
            (b * d, 0),
          ];
          final fp = derivTerms(expanded);
          final fpStr = formatPolyTerms(fp);
          final aCd = formatPolyTerms([(a * c, 1), (a * d, 0)]);
          final cAb = formatPolyTerms([(c * a, 1), (c * b, 0)]);
          items.add(
            DerivativeFindItem(
              id: 'm$n',
              kind: 'compute',
              question: 'f(x)=$fStr 일 때 f′(x)는?',
              correct: fpStr,
              distractors: [
                formatPolyTerms([(a * c, 1)]),
                formatPolyTerms(fp.map((t) => (t.$1, t.$2 + 1))),
                formatPolyTerms([(a, 1), (c, 1)]),
                ..._polyDistractors(expanded, fp),
              ],
              explanation:
                  '【곱의 미분】\n'
                  "f′=$a·(${lin(c, d)})+$c·(${lin(a, b)})\n"
                  '  =$aCd+$cAb\n'
                  '  =$fpStr.',
            ),
          );
        }
      }
    }
  }

  var k = 0;
  for (final p in const [2, 3, 4]) {
    for (final t in const [-3, -1, 1, 2, 4]) {
      k++;
      final f = [(1, p + 1), (t, p)]; // xᵖ (x+t) = xᵖ⁺¹+t xᵖ
      final fp = derivTerms(f);
      items.add(
        DerivativeFindItem(
          id: 'xp$k',
          kind: 'compute',
          question: 'f(x)=${_xPow(p)}(x${t < 0 ? t : '+$t'}) 일 때 f′(x)는?',
          correct: formatPolyTerms(fp),
          distractors: _polyDistractors(f, fp),
          explanation:
              '【곱】\n'
              "f′=${p}${_xPow(p - 1)}(x${t < 0 ? t : '+$t'})+${_xPow(p)}\n"
              '전개·정리: ${formatPolyTerms(fp)}.',
        ),
      );
    }
  }

  var e = 0;
  const evalTriples = <(int, int, int, int, int)>[
    (1, 1, 1, -3, 0),
    (2, 1, 1, -3, 1),
    (1, 2, 1, -2, 2),
    (1, 0, 1, 1, 1),
    (3, -1, 1, 2, -1),
    (2, -3, 1, 1, 2),
    (1, 4, 2, -1, 1),
    (1, -1, 1, 1, 3),
  ];
  for (final (a, b, c, d, x0) in evalTriples) {
    e++;
    final expanded = <(int, int)>[
      (a * c, 2),
      (a * d + b * c, 1),
      (b * d, 0),
    ];
    final fp = derivTerms(expanded);
    final val = evalPoly(fp, x0);
    items.add(
      DerivativeFindItem(
        id: 'e$e',
        kind: 'eval',
        question:
            'f(x)=(${lin(a, b)})(${lin(c, d)}) 에서 f′($x0)의 값은?',
        correct: '$val',
        distractors: ['${val + 1}', '${val - 1}', '${val + 2}', '0', '$x0'],
        explanation:
            "f′(x)=${formatPolyTerms(fp)}\n"
            "f′($x0)=$val.",
      ),
    );
  }

  return _uniqueByQuestion(items);
}

/// 고2 몫의 미분법은 구체적인 유리식 대신 공식의 구조를 읽는 연습만 한다.
/// x가 들어간 분자·분모를 미분하는 문항은 H-DER-06-H3으로 분리한다.
List<DerivativeFindItem> _buildDer06() {
  final items = <DerivativeFindItem>[
    const DerivativeFindItem(
      id: 'c1',
      kind: 'concept',
      question: '(f/g)′의 올바른 공식은?',
      correct: '(f′g − fg′) / g²',
      distractors: [
        '(f′g + fg′) / g²',
        'f′ / g′',
        '(fg′ − f′g) / g²',
        'f′ − g′',
      ],
      explanation:
          '몫은 곱처럼 더하지 않아. 분자는 앞의 미분×뒤에서 앞×뒤의 미분을 빼고, 분모는 뒤를 제곱해.',
    ),
    const DerivativeFindItem(
      id: 'c2',
      kind: 'concept',
      question: '몫의 미분법에서 분모에는 무엇을 쓰지?',
      correct: '원래 분모의 제곱',
      distractors: ['원래 분모', '분모의 도함수', '분자의 제곱', '분자와 분모의 합'],
      explanation: '분모를 그대로 두면 안 돼. 공식의 아래에는 항상 g²가 들어가.',
    ),
    const DerivativeFindItem(
      id: 'c3',
      kind: 'concept',
      question: 'g≠0일 때 (1/g)′의 공식은?',
      correct: '−g′ / g²',
      distractors: ['g′ / g²', '1 / g′', '−g′', 'g²'],
      explanation: '분자가 1이면 그 미분은 0이야. 그래서 남는 항은 −g′/g²가 돼.',
    ),
    const DerivativeFindItem(
      id: 'c4',
      kind: 'concept',
      question: '(f/g)′ 공식에서 분자의 두 항 f′g와 fg′의 순서를 바꾸어 쓰면?',
      correct: '부호가 반대인 값이 나와',
      distractors: ['값이 그대로야', '분모가 g로 바뀌어', '항상 0이 돼', '값이 두 배가 돼'],
      explanation: '뺄셈은 순서를 바꾸면 부호가 바뀌어. 그래서 f′g를 먼저 쓰고 fg′를 빼는 순서를 지켜야 해.',
    ),
    const DerivativeFindItem(
      id: 'c5',
      kind: 'concept',
      question: 'x=a에서 몫의 미분법을 쓰기 위한 조건으로 알맞은 것은?',
      correct: 'f, g가 미분가능하고 g(a)≠0',
      distractors: ['f(a)≠0', 'g′(a)≠0', 'f(a)=g(a)', 'f, g가 연속이고 g(a)=0'],
      explanation: '분모가 0이면 몫 자체가 정의되지 않아. 그래서 f, g가 미분가능하고 g(a)≠0이어야 해.',
    ),
    const DerivativeFindItem(
      id: 'c6',
      kind: 'concept',
      question: 'f=x², g=x (x≠0)이면 f/g=x라서 (f/g)′=1이야.\n이때 f′/g′를 계산하면?',
      correct: '2x',
      distractors: ['1', 'x', '2', '0'],
      explanation: 'f′=2x, g′=1이라 f′/g′=2x이고, 실제 (f/g)′=1과 달라. 그래서 (f/g)′=f′/g′는 틀린 공식이야.',
    ),
    const DerivativeFindItem(
      id: 'c7',
      kind: 'concept',
      question: '상수 k에 대하여 (k/g)′의 공식은? (g≠0)',
      correct: '−kg′/g²',
      distractors: ['kg′/g²', 'k/g′', '−k/g′', '0'],
      explanation: '분자 k의 미분은 0이야. 그래서 (0·g−k·g′)/g²=−kg′/g²가 돼.',
    ),
    const DerivativeFindItem(
      id: 'c8',
      kind: 'concept',
      question: 'g(a)=0이면 x=a에서 (f/g)′(a)는?',
      correct: '정의되지 않아',
      distractors: ['0이야', 'f′(a)야', 'f′(a)/g′(a)야', '항상 1이야'],
      explanation: 'g(a)=0이면 f/g가 x=a에서 정의되지 않아. 함숫값이 없으니 미분계수도 없어.',
    ),
    const DerivativeFindItem(
      id: 'c9',
      kind: 'concept',
      question: '몫의 미분법을 곱의 미분법으로 확인하려면 f/g를 어떻게 보면 될까?',
      correct: 'f·(1/g)',
      distractors: ['f+(1/g)', 'f−g', 'g·(1/f)', 'f′·g′'],
      explanation: 'f/g=f·(1/g)로 보고 곱의 미분법과 (1/g)′=−g′/g²를 쓰면 같은 공식이 나와.',
    ),
    const DerivativeFindItem(
      id: 'c10',
      kind: 'concept',
      question: 'f(a)=0일 때 (f/g)′(a)는? (g(a)≠0)',
      correct: 'f′(a)/g(a)',
      distractors: ['0', '−f′(a)/g(a)', 'f′(a)/g′(a)', 'f′(a)/g(a)²'],
      explanation: '분자의 fg′ 항이 0이 되어 f′(a)g(a)/g(a)²만 남아. 약분하면 f′(a)/g(a)야.',
    ),
    const DerivativeFindItem(
      id: 'c11',
      kind: 'concept',
      question: '0이 아닌 상수 c에 대하여 (f/c)′는?',
      correct: 'f′/c',
      distractors: ['f′/c²', '−f′/c²', 'f′c', '0'],
      explanation: '분모가 상수면 g′=0이라 (f′c−f·0)/c²=f′/c야. 상수배의 미분과 같아.',
    ),
  ];

  // 값 대입형: f(a), f′(a), g(a), g′(a)로 (f/g)′(a)를 구한다.
  // 식을 몰라도 공식의 구조만으로 값을 구할 수 있음을 연습한다.
  const points = [1, 2, -1, 3];
  var evalIndex = 0;
  var evalNo = 0;
  for (final ga in const [2, -2]) {
    for (final fa in const [1, -1, 2, 3, -3]) {
      for (final dfa in const [-3, -1, 1, 2, 3, 5]) {
        for (final dga in const [-2, -1, 1, 2, 3]) {
          final num = dfa * ga - fa * dga;
          if (num == 0 || num % 4 != 0 || (num ~/ 4).abs() > 4) continue;
          if (evalIndex++ % 3 != 0) continue;
          final c = num ~/ 4;
          final x0 = points[evalNo++ % points.length];
          items.add(
            DerivativeFindItem(
              id: 'v$evalNo',
              kind: 'compute',
              question:
                  'f(${_qInt(x0)})=${_qInt(fa)}, f′(${_qInt(x0)})=${_qInt(dfa)}, '
                  'g(${_qInt(x0)})=${_qInt(ga)}, g′(${_qInt(x0)})=${_qInt(dga)}일 때\n'
                  'h(x)=f(x)/g(x)에 대하여 h′(${_qInt(x0)})의 값은?',
              correct: _qInt(c),
              distractors: _distinctDistractors(
                _qInt(c),
                [
                  _qFrac(dfa * ga + fa * dga, 4),
                  _qInt(-c),
                  _qFrac(num, ga),
                  _qFrac(dfa, dga),
                ],
                [_qInt(c + 1), _qInt(c - 1), _qInt(c + 2), _qInt(c - 2)],
              ),
              explanation:
                  'h′(${_qInt(x0)})=(f′g−fg′)/g² 에 값을 넣어.\n'
                  '분자: ${_qPar(dfa)}·${_qPar(ga)}−${_qPar(fa)}·${_qPar(dga)}=${_qInt(num)}\n'
                  '분모: ${_qPar(ga)}²=4\n'
                  '${_qInt(num)}÷4=${_qInt(c)}\n'
                  '따라서 h′(${_qInt(x0)})=${_qInt(c)}.',
            ),
          );
        }
      }
    }
  }

  // 역수형: g(a), g′(a)로 (1/g)′(a)=−g′(a)/g(a)²를 구한다.
  var recipIndex = 0;
  var recipNo = 0;
  for (final ga in const [1, -1, 2, -2, 3]) {
    for (final dga in const [-6, -4, -3, -2, 2, 3, 4, 6, 9]) {
      if (dga % (ga * ga) != 0) continue;
      if (recipIndex++ % 2 != 0) continue;
      final c = -dga ~/ (ga * ga);
      final x0 = points[recipNo++ % points.length];
      items.add(
        DerivativeFindItem(
          id: 'r$recipNo',
          kind: 'reverse',
          question:
              'g(${_qInt(x0)})=${_qInt(ga)}, g′(${_qInt(x0)})=${_qInt(dga)}일 때\n'
              'k(x)=1/g(x)에 대하여 k′(${_qInt(x0)})의 값은?',
          correct: _qInt(c),
          distractors: _distinctDistractors(
            _qInt(c),
            [_qInt(-c), _qFrac(-dga, ga), _qFrac(1, dga), _qFrac(-1, ga * ga)],
            [_qInt(c + 1), _qInt(c - 1), _qInt(c + 2), _qInt(c - 2)],
          ),
          explanation:
              'k′(${_qInt(x0)})=−g′/g² 에 값을 넣어.\n'
              '분자: −${_qPar(dga)}=${_qInt(-dga)}, 분모: ${_qPar(ga)}²=${ga * ga}\n'
              '${_qInt(-dga)}÷${ga * ga}=${_qInt(c)}\n'
              '따라서 k′(${_qInt(x0)})=${_qInt(c)}.',
        ),
      );
    }
  }

  return _uniqueByQuestion(items);
}

/// 고3 몫의 미분법: 유리식과 분모 조건을 포함한 응용 문제.
List<DerivativeFindItem> _buildDer06High3() {
  final items = <DerivativeFindItem>[
    const DerivativeFindItem(
      id: 'c1',
      kind: 'concept',
      question: '(f/g)′ = ? (g≠0)',
      correct: "(f′g − f g′) / g²",
      distractors: [
        "(f′g + f g′) / g²",
        "f′/g′",
        "f g′ − f′ g",
        "f′ − g′",
      ],
      explanation:
          '【몫의 미분법】\n'
          "(f/g)′ = (f′g − fg′) / g²\n"
          '분자 빼기 순서·분모 제곱 필수.',
    ),
    const DerivativeFindItem(
      id: 'c2',
      kind: 'concept',
      question: '몫의 미분에서 가장 흔한 실수는?',
      correct: "분자에서 f′g − fg′ 순서를 바꾸는 것",
      distractors: [
        '분모에 g² 를 두는 것',
        'g≠0 조건',
        '상수배 미분',
        '합의 미분',
      ],
      explanation: "반드시 f′g − fg′ (앞′뒤 − 앞 뒤′).",
    ),
    const DerivativeFindItem(
      id: 'c3',
      kind: 'concept',
      question: 'g(x)≠0 일 때 (1/g)′ = ?',
      correct: "−g′ / g²",
      distractors: ["g′ / g²", "1/g′", "−g′", 'g²'],
      explanation: "f=1 이면 (0·g − 1·g′) / g² = −g′/g².",
    ),
  ];

  String lin(int a, int b) => formatPolyTerms([(a, 1), (b, 0)]);

  var n = 0;
  for (final a in const [1, 2, 3, -1]) {
    for (final b in const [-3, -1, 1, 2, 4]) {
      for (final c in const [1, 2, -1]) {
        for (final d in const [-4, -2, 1, 3]) {
          if (a * d == b * c && a == c) continue; // 상수 함수
          n++;
          // f=ax+b, g=cx+d
          // f'=a, g'=c
          // num = a(cx+d) - (ax+b)c = (ac x + ad) - (ac x + bc) = ad - bc
          final num = a * d - b * c;
          final g = lin(c, d);
          final g2 = '($g)²';
          final correct = num == 0 ? '0' : _signedFrac(num, g2);
          final dist = <String>[
            _signedFrac(-num, g2),
            _signedFrac(num, g),
            _signedFrac(a, g2),
            _signedFrac(num + 1, g2),
            '0',
            _signedFrac(1, g2),
          ].map((d) => d.startsWith('0/') ? '0' : d).toList();
          items.add(
            DerivativeFindItem(
              id: 'q$n',
              kind: 'compute',
              question: 'f(x)=(${lin(a, b)})/($g) 일 때 f′(x)는?',
              correct: correct,
              distractors: dist,
              explanation:
                  '【몫】\n'
                  '분자: $a($g)−(${lin(a, b)})·$c = $num\n'
                  '분모 $g2\n'
                  "f′=$correct.",
            ),
          );
        }
      }
    }
  }

  var p = 0;
  for (final k in const [1, 2, 3, 4]) {
    p++;
    // (1/x^k)' = -k / x^{k+1}
    final corr = k == 1 ? '−1/x²' : '−$k/${_xPow(k + 1)}';
    const supDigit = ['⁰', '¹', '²', '³', '⁴', '⁵', '⁶'];
    items.add(
      DerivativeFindItem(
        id: 'inv$p',
        kind: 'compute',
        question: 'f(x)=1/${k == 1 ? 'x' : _xPow(k)} 의 도함수는?',
        correct: corr,
        distractors: [
          k == 1 ? '1/x²' : '$k/${_xPow(k + 1)}',
          '−1/${_xPow(k)}',
          '1/${_xPow(k + 1)}',
          '−$k/${_xPow(k)}',
        ],
        explanation:
            'x⁻${supDigit[k]} 미분: ${k == 1 ? '−' : '−$k'}x⁻${supDigit[k + 1]} = $corr.',
      ),
    );
  }

  var e = 0;
  const evals = <(int, int, int, int, int)>[
    (1, 0, 1, 2, 0), // x/(x+2), f'(0)=2/4=1/2
    (1, 1, 1, 0, 2), // (x+1)/x at 2
    (2, -1, 1, 1, 0),
    (3, 1, 1, -1, 0),
    (1, -2, 1, 1, 1),
    (2, 1, 1, -3, 1),
  ];
  for (final (a, b, c, d, x0) in evals) {
    if (c * x0 + d == 0) continue;
    e++;
    final num = a * d - b * c;
    final den = c * x0 + d;
    final den2 = den * den;
    // value as string: prefer integer, else fraction
    String val;
    String explVal;
    if (den2 == 0) continue;
    if (num % den2 == 0) {
      val = '${num ~/ den2}';
      explVal = val;
    } else {
      final g = _gcd(num.abs(), den2.abs());
      var nn = num ~/ g;
      var dd = den2 ~/ g;
      if (dd < 0) {
        nn = -nn;
        dd = -dd;
      }
      val = dd == 1 ? '$nn' : '$nn/$dd';
      explVal = val;
    }
    items.add(
      DerivativeFindItem(
        id: 'e$e',
        kind: 'eval',
        question:
            'f(x)=(${lin(a, b)})/(${lin(c, d)}) 에서 f′($x0)의 값은?',
        correct: val,
        distractors: ['0', '1', '2', '1/2', '−1', '${x0 + 1}'],
        explanation:
            "f′(x)=($num)/(${lin(c, d)})²\n"
            "f′($x0)=$explVal.",
      ),
    );
  }

  return _uniqueByQuestion(items);
}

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

List<DerivativeFindItem> _buildDer07() {
  final items = <DerivativeFindItem>[
    const DerivativeFindItem(
      id: 'c1',
      kind: 'concept',
      question: '합성함수 (f∘g)′(x) = ?',
      correct: "f′(g(x)) · g′(x)",
      distractors: [
        "f′(x)·g′(x)",
        "f(g′(x))",
        "f′(x)+g′(x)",
        "g′(f(x))·f′(x)",
      ],
      explanation:
          '【연쇄법칙】\n'
          "(f(g(x)))′ = f′(g(x)) · g′(x)\n"
          '바깥 미분(안 그대로) × 안쪽 미분.',
    ),
    const DerivativeFindItem(
      id: 'c2',
      kind: 'concept',
      question: 'u=g(x) 일 때 y=f(u) 의 dy/dx 는?',
      correct: "(dy/du)·(du/dx) = f′(u)·g′(x)",
      distractors: [
        'dy/du 만',
        'du/dx 만',
        "f′(x)·g′(x)",
        'f(u)+g(x)',
      ],
      explanation: '치환 연쇄: 바깥 변화율 × 안쪽 변화율.',
    ),
    const DerivativeFindItem(
      id: 'c3',
      kind: 'concept',
      question: '연쇄법칙에서 가장 흔한 실수는?',
      correct: '바깥만 미분하고 안쪽 미분을 빼먹는 것',
      distractors: [
        '분모에 제곱을 쓰는 것',
        '상수배를 하는 것',
        '합의 미분',
        '접선 공식',
      ],
      explanation: "반드시 · g′(x) (안쪽 미분)를 곱해.",
    ),
  ];

  String lin(int a, int b) => formatPolyTerms([(a, 1), (b, 0)]);

  var n = 0;
  for (final k in const [2, 3, 4, 5]) {
    for (final a in const [1, 2, 3, -1, -2]) {
      for (final b in const [-3, -2, -1, 1, 2, 4]) {
        n++;
        final inner = lin(a, b);
        final outerPow = _sup[k] ?? mmSup(k);
        final innerPow = _sup[k - 1] ?? mmSup(k - 1);
        final coef = k * a;
        final correct = '${_coefPrefix(coef)}($inner)$innerPow';
        items.add(
          DerivativeFindItem(
            id: 'ch$n',
            kind: 'compute',
            question: 'f(x)=($inner)$outerPow 일 때 f′(x)는?',
            correct: correct,
            distractors: _distinctDistractors(correct, [
              '$k($inner)$innerPow',
              '${_coefPrefix(coef)}($inner)$outerPow',
              '($inner)$innerPow',
              '${_coefPrefix(coef)}($inner)',
            ], [
              '${_coefPrefix(-coef)}($inner)$innerPow',
              '${_coefPrefix(k + 1)}($inner)$outerPow',
              '${_coefPrefix(coef)}x',
            ]),
            explanation:
                '【연쇄】\n'
                "$k($inner)$innerPow · (${a < 0 ? '−${-a}' : a})\n"
                '  = $correct.',
          ),
        );
      }
    }
  }

  var m = 0;
  for (final k in const [2, 3, 4]) {
    for (final c in const [-4, -1, 1, 3, 5]) {
      m++;
      final inner = c < 0 ? 'x²−${-c}' : 'x²+$c';
      final innerPow = _sup[k - 1] ?? mmSup(k - 1);
      final coef = 2 * k;
      items.add(
        DerivativeFindItem(
          id: 'x2$m',
          kind: 'compute',
          question: 'f(x)=($inner)${_sup[k] ?? mmSup(k)} 일 때 f′(x)는?',
          correct: '${coef}x($inner)$innerPow',
          distractors: [
            '$k($inner)$innerPow',
            '${coef}x($inner)${_sup[k] ?? mmSup(k)}',
            '$k x($inner)$innerPow',
            '($inner)$innerPow',
          ],
          explanation:
              "$k($inner)$innerPow · 2x = ${coef}x($inner)$innerPow.",
        ),
      );
    }
  }

  var e = 0;
  const evals = <(int, int, int, int)>[
    (3, -2, 2, 1), // (3x-2)² at 1 → 6(1)=6
    (1, 1, 5, 0), // (x+1)⁵ at 0 → 5
    (2, 1, 3, 0), // (2x+1)³ at 0 → 6
    (1, -1, 4, 2),
    (4, 0, 2, 1),
    (1, 2, 3, -1),
    (2, -1, 2, 2),
    (3, 1, 2, 0),
  ];
  for (final (a, b, k, x0) in evals) {
    e++;
    // f=(ax+b)^k, f'=k(ax+b)^{k-1}*a
    final innerVal = a * x0 + b;
    var pow = 1;
    for (var i = 0; i < k - 1; i++) {
      pow *= innerVal;
    }
    final val = k * pow * a;
    items.add(
      DerivativeFindItem(
        id: 'e$e',
        kind: 'eval',
        question: 'f(x)=(${lin(a, b)})${_sup[k] ?? mmSup(k)} 에서 f′($x0)의 값은?',
        correct: '$val',
        distractors: ['${val + 1}', '${k * a}', '$k', '0', '${val - k}'],
        explanation:
            "f′=$k(${lin(a, b)})${_sup[k - 1] ?? ''} · $a\n"
            "f′($x0)=$val.",
      ),
    );
  }

  return _uniqueByQuestion(items);
}

/// 고3 합성함수 확장: 분수식 안에 일차식이 들어간 경우를 연쇄법칙으로 계산한다.
List<DerivativeFindItem> _buildDer07High3() {
  final items = <DerivativeFindItem>[];
  String lin(int a, int b) => formatPolyTerms([(a, 1), (b, 0)]);

  var n = 0;
  for (final k in const [1, 2, 3, 4]) {
    for (final a in const [1, 2, -1, 3]) {
      for (final b in const [-3, -1, 1, 2, 4]) {
        n++;
        final inner = lin(a, b);
        final power = _sup[k + 1] ?? mmSup(k + 1);
        // f′ = −k·a/(inner)^(k+1). 부호를 먼저 계산해 '−-2' 같은 겹부호를 막는다.
        final coef = -k * a;
        final correct = _signedFrac(coef, '($inner)$power');
        items.add(
          DerivativeFindItem(
            id: 'r$n',
            kind: 'compute',
            question: 'f(x)=1/($inner)${k == 1 ? '' : _sup[k] ?? mmSup(k)} 일 때 f′(x)는?',
            correct: correct,
            distractors: _distinctDistractors(correct, [
              _signedFrac(-coef, '($inner)$power'),
              _signedFrac(-k, '($inner)$power'),
              _signedFrac(1, '($inner)$power'),
              _signedFrac(coef, k == 1 ? inner : '($inner)${_sup[k] ?? mmSup(k)}'),
            ], [
              _signedFrac(coef * 2, '($inner)$power'),
              _signedFrac(-1, '($inner)$power'),
            ]),
            explanation:
                '안쪽을 u=$inner로 두면 u′=${a < 0 ? '−${-a}' : a}야. u의 역수 거듭제곱을 미분한 뒤 안쪽 미분 ${a < 0 ? '(−${-a})' : a}를 곱하면 ${correct}가 돼.',
          ),
        );
      }
    }
  }

  var e = 0;
  for (final a in const [1, 2, -1, 3]) {
    for (final b in const [-2, 1, 3]) {
      e++;
      final inner = lin(a, b);
      // a/(2√u) 를 기약분수로: a 가 짝수면 2 와 약분한다.
      final g = a.abs().gcd(2);
      final num = a ~/ g;
      final den = 2 ~/ g;
      final denText = den == 1 ? '√($inner)' : '$den√($inner)';
      final correct = _signedFrac(num, denText);
      items.add(
        DerivativeFindItem(
          id: 'root$e',
          kind: 'compute',
          question: 'f(x)=√($inner) 일 때 f′(x)는?',
          correct: correct,
          distractors: _distinctDistractors(correct, [
            '1/(2√($inner))',
            _signedFrac(a, '√($inner)'),
            '${_coefPrefix(2 * a)}√($inner)',
            '√($inner)',
          ], [
            _signedFrac(-a, '2√($inner)'),
            _signedFrac(a * 2, '√($inner)'),
          ]),
          explanation:
              '바깥 √u를 먼저 미분하면 1/(2√u)가 되고, 안쪽 u=$inner의 미분 ${a < 0 ? '(−${-a})' : a}를 곱하면 ${correct}야.',
        ),
      );
    }
  }
  return _uniqueByQuestion(items);
}

/// 몫의 미분 값 대입형 문항용 정수 표기 (음수는 U+2212).
String _qInt(int n) => n < 0 ? '−${-n}' : '$n';

/// 곱셈식 안의 음수는 괄호로 감싼다.
String _qPar(int n) => n < 0 ? '(−${-n})' : '$n';

/// 기약분수 표기. 분모가 1이면 정수로 쓴다.
String _qFrac(int n, int d) {
  if (d < 0) {
    n = -n;
    d = -d;
  }
  final g = _gcd(n, d);
  final nn = n ~/ g;
  final dd = d ~/ g;
  if (dd == 1) return _qInt(nn);
  return '${nn < 0 ? '−' : ''}${nn.abs()}/$dd';
}
