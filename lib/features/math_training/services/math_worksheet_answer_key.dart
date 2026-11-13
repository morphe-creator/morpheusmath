import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 시험지 정답지에서 문항 한 개를 어떻게 싣는지.
enum WorksheetAnswerKind {
  /// 정답 일람에만 싣고 문항별 풀이는 생략.
  answerOnly,

  /// 틀리기 쉬운 부분만 한 줄 (받아올림·받아내림·나머지 등).
  hint,

  /// 원래 풀이 줄(표준 해설 틀 없이).
  original,
}

/// 초등 레벨의 Word 정답지 정리 규칙.
enum ElementaryAnswerKeyRule {
  /// 3학년 이하: 정답만 / 한 줄 힌트 / 원래 풀이.
  lowerGrades,

  /// 4~6학년 소수·분수·두 자리 수로 나누기: 레벨별 한 줄 풀이 또는 원래 풀이.
  upperGrades,

  /// 학년이 애매한 레벨: 표식·【쉽게 따라하기】만 빼고 표준 정답지.
  markersOnly,
}

class WorksheetAnswerEntry {
  const WorksheetAnswerEntry(this.kind, [this.lines = const []]);

  final WorksheetAnswerKind kind;

  /// 정답지에 쓸 줄 (번호 제외).
  final List<String> lines;
}

/// Word 시험지 정답·해설 정리 규칙 (내보내기 전용).
///
/// 앱 화면의 해설 데이터는 바꾸지 않고, Word로 옮길 때만
/// - `<<<LEFT>>>` / `<<<RIGHT>>>` 2단 표식을 풀어 요점·풀이로 적고
/// - 초등 레벨에서는 공통 【쉽게 따라하기】 블록을 빼고
/// - 3학년 이하 초등 연산 레벨은 정답만 / 한 줄 힌트 / 원래 풀이로 줄이고
/// - 4~6학년 소수·분수 레벨은 레벨별 한 줄 풀이(통분·약분, 소수점 맞추기 등)로 줄인다.
class WorksheetAnswerKey {
  WorksheetAnswerKey._();

  static const keyPointsLabel = '〔요점〕';
  static const detailLabel = '〔풀이〕';

  /// 3학년 이하(2022 개정 교육과정 성취기준 기준)로 판단한 초등 연산 레벨.
  ///
  /// 코드에 레벨별 학년 필드가 없어 레벨 제목·문항 범위로 판단했다.
  /// - 덧셈: 한자리·두자리·세자리 자연수 (add_03, add_07은 레벨 없음)
  /// - 뺄셈: 한자리·두자리·세자리 자연수
  /// - 곱셈: 2~20단 (곱셈구구 2학년, 두 자리×한 자리 3학년)
  /// - 나눗셈: 2~9단 (곱셈구구 범위 3학년), 두·세 자리÷한 자리 (3학년)
  /// 소수 덧셈·뺄셈(4학년), 분수(4~5학년), 두 자리 수로 나누기(div_10~20,
  /// 4학년), E- 계열(학년 혼재)은 넣지 않는다.
  static final Set<String> lowerElementaryLevelIds = {
    for (final n in const [1, 2, 4, 5, 6, 8, 9, 10, 11, 12])
      'add_${n.toString().padLeft(2, '0')}',
    for (var n = 1; n <= 12; n++) 'sub_${n.toString().padLeft(2, '0')}',
    for (var n = 2; n <= 20; n++) 'mul_${n.toString().padLeft(2, '0')}',
    for (var n = 2; n <= 9; n++) 'div_${n.toString().padLeft(2, '0')}',
    for (var n = 1; n <= 4; n++) 'div_adv_${n.toString().padLeft(2, '0')}',
  };

  /// 4~6학년 규칙을 쓰는 기본 초등 레벨: 소수 덧셈·뺄셈(13~15), 분수 덧셈·뺄셈(16~19),
  /// 두 자리 수로 나누기(div_10~20).
  static final Set<String> upperElementaryLevelIds = {
    for (var n = 13; n <= 20; n++) ...['add_$n', 'sub_$n'],
    for (var n = 10; n <= 20; n++) 'div_$n',
  };

  /// E- 보강 레벨 → 정답지 규칙 표 (Word 정답지 전용).
  ///
  /// 레벨 제목·실제 문항 범위로 판단했다. 표에 없는 E- 레벨은 [ElementaryAnswerKeyRule.markersOnly]
  /// (부등식·방정식·식 만들기·백분율·비율·도형·측정·자료 등 학년 판단이 애매한 레벨).
  static const Map<String, ElementaryAnswerKeyRule> supplementLevelGradeRules = {
    // 자연수 덧셈·뺄셈 (받아올림·받아내림 포함) → 3학년 이하
    'E-ADD-20': ElementaryAnswerKeyRule.upperGrades, // 네 자리 수(4학년)
    'E-SUB-20': ElementaryAnswerKeyRule.upperGrades, // 네 자리 수(4학년)
    'E-SUB-21': ElementaryAnswerKeyRule.lowerGrades,
    'E-SUB-22': ElementaryAnswerKeyRule.lowerGrades,
    'E-SUB-23': ElementaryAnswerKeyRule.lowerGrades,
    'E-ADD-24': ElementaryAnswerKeyRule.lowerGrades, // 덧셈·뺄셈 문장제
    'E-ADD-25': ElementaryAnswerKeyRule.lowerGrades,
    'E-ADD-26': ElementaryAnswerKeyRule.lowerGrades,
    'E-ADD-27': ElementaryAnswerKeyRule.lowerGrades,
    'E-ADD-28': ElementaryAnswerKeyRule.lowerGrades,
    // 두 자리 × 한 자리, 나머지 있는 나눗셈 → 3학년
    'E-MUL-10': ElementaryAnswerKeyRule.lowerGrades,
    'E-DIV-10': ElementaryAnswerKeyRule.lowerGrades,
    // 괄호·계산 순서·연산 성질 (혼합 계산은 5학년 단원과 겹침) → 애매
    'E-ADD-21': ElementaryAnswerKeyRule.markersOnly,
    'E-ADD-22': ElementaryAnswerKeyRule.markersOnly,
    'E-ADD-23': ElementaryAnswerKeyRule.markersOnly,
    // 소수·분수 → 4~6학년
    'E-NUM-02': ElementaryAnswerKeyRule.upperGrades,
    'E-NUM-03': ElementaryAnswerKeyRule.upperGrades,
    'E-NUM-07': ElementaryAnswerKeyRule.upperGrades,
    'E-NUM-08': ElementaryAnswerKeyRule.upperGrades,
    'E-DM-01': ElementaryAnswerKeyRule.upperGrades,
    'E-DM-02': ElementaryAnswerKeyRule.upperGrades,
    'E-DM-03': ElementaryAnswerKeyRule.upperGrades,
    'E-DD-01': ElementaryAnswerKeyRule.upperGrades,
    'E-DD-02': ElementaryAnswerKeyRule.upperGrades,
    'E-DD-03': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-01': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-02': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-03': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-04': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-05': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-06': ElementaryAnswerKeyRule.upperGrades,
    'E-FM-07': ElementaryAnswerKeyRule.upperGrades,
    'E-FD-01': ElementaryAnswerKeyRule.upperGrades,
    'E-FD-02': ElementaryAnswerKeyRule.upperGrades,
    'E-FD-03': ElementaryAnswerKeyRule.upperGrades,
    'E-FD-04': ElementaryAnswerKeyRule.upperGrades,
    'E-FD-05': ElementaryAnswerKeyRule.upperGrades,
    'E-FD-06': ElementaryAnswerKeyRule.upperGrades,
  };

  /// 초등 레벨의 정답지 규칙. 초등 연산·E- 레벨이 아니면 null.
  static ElementaryAnswerKeyRule? ruleFor(String levelId) {
    if (lowerElementaryLevelIds.contains(levelId)) {
      return ElementaryAnswerKeyRule.lowerGrades;
    }
    if (upperElementaryLevelIds.contains(levelId)) {
      return ElementaryAnswerKeyRule.upperGrades;
    }
    final rule = supplementLevelGradeRules[levelId];
    if (rule != null) return rule;
    return levelId.startsWith('E-') ? ElementaryAnswerKeyRule.markersOnly : null;
  }

  static bool isLowerElementaryLevel(String levelId) =>
      ruleFor(levelId) == ElementaryAnswerKeyRule.lowerGrades;

  static bool isUpperElementaryLevel(String levelId) =>
      ruleFor(levelId) == ElementaryAnswerKeyRule.upperGrades;

  /// 정답 일람 표 + 문항별 줄인 풀이 형식을 쓰는지 (3학년 이하·4~6학년 규칙 레벨).
  static bool usesCompactAnswerKey(String levelId) =>
      isLowerElementaryLevel(levelId) || isUpperElementaryLevel(levelId);

  // ── 공통: 2단 표식 해석 ─────────────────────────────────────

  /// 해설을 Word 줄 목록으로. 빈 문자열은 빈 줄.
  ///
  /// 2단(요점/풀이) 해설이면 표식 대신 〔요점〕·〔풀이〕 제목으로 적는다.
  /// [elementary]면 공통 【쉽게 따라하기】 블록을 뺀다.
  static List<String> explanationLines(
    String explanation, {
    required bool elementary,
  }) {
    final t = explanation.trim();
    if (t.isEmpty) return const [];
    List<String> clean(String s) {
      final lines = _splitLines(_stripMarkers(s));
      return _collapseBlank(elementary ? _dropFollowSteps(lines) : lines);
    }

    final dual = DualPaneText.tryParse(t);
    if (dual == null) return clean(t);

    final left = dual.left.trim();
    final right = dual.right.trim();
    final hasLeft = left.isNotEmpty && left != '—';
    final hasRight = right.isNotEmpty && right != '—';
    if (hasLeft && hasRight && left != right) {
      final l = clean(left);
      final r = clean(right);
      return [
        if (l.isNotEmpty) ...[keyPointsLabel, ...l],
        if (r.isNotEmpty) ...[detailLabel, ...r],
      ];
    }
    return clean(hasRight ? right : left);
  }

  /// 표준 해설 틀을 걷어 내고 원래 풀이 줄만 되살린다.
  ///
  /// 틀: 【적용공식】·【풀이 순서】·【상세 해설】·[적용공식]·【쉽게 따라하기】·
  /// 【이 문제 풀이】(①~)·【주의사항&팁】. 틀이 아니면 표식만 지운 원문.
  static List<String> recoverOriginalLines(String explanation) {
    final t = explanation.trim();
    if (t.isEmpty) return const [];
    final dual = DualPaneText.tryParse(t);
    final left = dual?.left ?? '';
    final right = dual?.right ?? _stripMarkers(t);

    final sol = RegExp(r'【이 문제 풀이】[^\n]*\n?([\s\S]*)').firstMatch(right);
    if (sol == null) {
      final lines = _splitLines(right)
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty && !_isTemplateHeader(l))
          .toList();
      return _dedupe(lines);
    }

    var body = sol.group(1)!;
    final tip = body.indexOf('【주의사항');
    if (tip >= 0) body = body.substring(0, tip);
    final solLines = <String>[];
    for (final raw in _splitLines(body)) {
      final l = raw.trim().replaceFirst(RegExp(r'^[①-⑳]\s*'), '').trim();
      if (l.isEmpty || l.startsWith('※')) continue;
      if (l == '조건을 정리한 뒤 적용공식에 대입합니다.') continue;
      solLines.add(l);
    }

    final formula = [
      ..._formulaLines(left),
      if (_formulaLines(left).isEmpty) ..._formulaLines(right),
    ].where(_isConcreteFormula).toList();
    final extra = formula.where((f) => !solLines.contains(f)).toList();
    return _dedupe([...extra, ...solLines]);
  }

  // ── 3학년 이하: 정답만 / 한 줄 힌트 / 원래 풀이 ─────────────────

  /// 정답 일람에 쓸 답 표기. 값은 그대로 두고 나머지 표기만 `몫 … 나머지`.
  static String displayAnswer(String levelId, String answer) {
    final a = answer.trim();
    if (!usesCompactAnswerKey(levelId)) return a;
    final m = RegExp(r'^(\d+)\s*R\s*(\d+)$').firstMatch(a);
    if (m != null) return '${m.group(1)} … ${m.group(2)}';
    return a;
  }

  static WorksheetAnswerEntry classify(String levelId, MathProblem p) {
    final computed = isUpperElementaryLevel(levelId)
        ? _upperGradeEntry(levelId, p)
        : _computedHint(levelId, p);
    if (computed != null) return computed;
    final original = recoverOriginalLines(p.explanation);
    if (original.isEmpty) {
      return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
    }
    return WorksheetAnswerEntry(WorksheetAnswerKind.original, original);
  }

  static final RegExp _chainRe = RegExp(
    r'^(\d+)((?:\s*[+−-]\s*\d+)+)\s*=\s*\??\s*$',
  );
  static final RegExp _mulRe = RegExp(r'^(\d+)\s*[×xX*]\s*(\d+)\s*=\s*\??\s*$');
  static final RegExp _divRe = RegExp(r'^(\d+)\s*÷\s*(\d+)\s*=\s*\??\s*$');

  /// 문항 식을 직접 풀어 정답만/힌트를 정한다. 해석 불가·검산 불일치면 null.
  static WorksheetAnswerEntry? _computedHint(String levelId, MathProblem p) {
    final lines = _splitLines(p.question)
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length != 1) return null;
    final q = _bareExpression(lines.first);
    final answer = p.answer.trim();

    // □ 가 있는 덧셈·뺄셈: 거꾸로 셈 한 줄 (예: 35 + □ = 78 → □ = 78 − 35)
    final blank = RegExp(
      r'^(\d+|□)\s*([+−-])\s*(\d+|□)\s*=\s*(\d+)\s*일 때 □는\??$',
    ).firstMatch(lines.first);
    if (blank != null && (blank.group(1) == '□') != (blank.group(3) == '□')) {
      final r = int.parse(blank.group(4)!);
      final plus = blank.group(2) == '+';
      final int x;
      final int y;
      final bool add;
      if (blank.group(1) == '□') {
        x = r;
        y = int.parse(blank.group(3)!);
        add = !plus;
      } else {
        final a = int.parse(blank.group(1)!);
        x = plus ? r : a;
        y = plus ? a : r;
        add = false;
      }
      final v = add ? x + y : x - y;
      if (v < 0 || int.tryParse(answer) != v) return null;
      final cols = add ? additionColumnHint(x, y) : subtractionColumnHint(x, y);
      return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
        '$v — □ = $x ${add ? '+' : '−'} $y${cols == null ? '' : ', $cols'}',
      ]);
    }

    final chain = _chainRe.firstMatch(q);
    if (chain != null) {
      return _chainEntry(chain, answer);
    }
    final mul = _mulRe.firstMatch(q);
    if (mul != null) {
      final a = int.parse(mul.group(1)!);
      final b = int.parse(mul.group(2)!);
      final prod = a * b;
      if (int.tryParse(answer) != prod) return null;
      // 두 자리 × 한 자리(11~19단 포함): 일의 자리 곱에서 받아올림이 생길 때만 (예: 17×8)
      if (a >= 11 && a <= 99 && b >= 2 && b <= 9 && (a % 10) * b >= 10) {
        final t = a - a % 10;
        final tens = t * b;
        final ones = (a % 10) * b;
        return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
          '$a × $b = $prod ($t×$b=$tens, ${a % 10}×$b=$ones, $tens+$ones=$prod)',
        ]);
      }
      return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
    }
    final div = _divRe.firstMatch(q);
    if (div != null) {
      final a = int.parse(div.group(1)!);
      final b = int.parse(div.group(2)!);
      if (b == 0) return null;
      final quo = a ~/ b;
      final rem = a % b;
      final rm = RegExp(r'^(\d+)\s*R\s*(\d+)$').firstMatch(answer);
      final ok = rm != null
          ? int.parse(rm.group(1)!) == quo && int.parse(rm.group(2)!) == rem
          : rem == 0 && int.tryParse(answer) == quo;
      if (!ok) return null;
      if (rem > 0) {
        final prod = b * quo;
        return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
          '$a ÷ $b = $quo … $rem ($b×$quo=$prod, $a−$prod=$rem)',
        ]);
      }
      if (quo >= 10) {
        return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
          '$a ÷ $b = $quo (${_longDivisionSteps(a, b)})',
        ]);
      }
      return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
    }
    return null;
  }

  /// 문항 앞뒤 글을 떼고 식만 남긴다 (3학년 이하 계산 문항용).
  /// `받아올림이 있는 덧셈: 62 + 45` → `62 + 45 =`, `□ = ?   85 − 49 = □` → `85 − 49 =`
  static String _bareExpression(String q) {
    var t = q.trim();
    final blank = RegExp(r'^□\s*=\s*\?\s*(.+?)\s*=\s*□$').firstMatch(t);
    if (blank != null) return '${blank.group(1)!} =';
    final colon = t.lastIndexOf(':');
    if (colon >= 0) t = t.substring(colon + 1).trim();
    t = t.replaceFirst(RegExp(r'\s*=\s*\?$'), ' =');
    if (!t.endsWith('=') && RegExp(r'^\d+(?:\s*[+−\-×÷]\s*\d+)+$').hasMatch(t)) {
      t = '$t =';
    }
    return t;
  }

  static WorksheetAnswerEntry? _chainEntry(RegExpMatch m, String answer) {
    final first = int.parse(m.group(1)!);
    final ops = RegExp(r'([+−-])\s*(\d+)').allMatches(m.group(2)!).toList();
    if (ops.isEmpty) return null;
    final isAdd = ops.first.group(1) == '+';
    if (ops.any((o) => (o.group(1) == '+') != isAdd)) return null;
    final terms = [first, for (final o in ops) int.parse(o.group(2)!)];
    var result = first;
    for (final n in terms.skip(1)) {
      result = isAdd ? result + n : result - n;
    }
    if (result < 0 || int.tryParse(answer) != result) return null;

    if (terms.length == 2) {
      final a = terms[0];
      final b = terms[1];
      if (a < 10 && b < 10) {
        return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
      }
      final cols = isAdd
          ? additionColumnHint(a, b)
          : subtractionColumnHint(a, b);
      if (cols == null) {
        return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
      }
      return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
        '$result — $cols',
      ]);
    }

    // 세 수 이상: 앞에서부터 차례로. 받아올림·받아내림이 있는 단계가 있을 때만.
    final sign = isAdd ? '+' : '−';
    var running = first;
    var tricky = false;
    final steps = <String>[];
    for (final n in terms.skip(1)) {
      final next = isAdd ? running + n : running - n;
      final hard = isAdd
          ? additionColumnHint(running, n) != null
          : subtractionColumnHint(running, n) != null;
      tricky = tricky || hard;
      steps.add('$running$sign$n=$next');
      running = next;
    }
    if (!tricky) {
      return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
    }
    return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
      '$result — ${steps.join(' → ')}',
    ]);
  }

  // ── 4~6학년: 레벨별 한 줄 풀이 ─────────────────────────────

  /// - div_10~20: 정답만
  /// - 소수 덧셈·뺄셈(13~15): 소수점 맞추기·받아올림·받아내림이 있을 때만 한 줄
  /// - 분수 덧셈·뺄셈(16~19): 통분·약분 한 줄 (`2/3 = 8/12, 2/4 = 6/12 → 8/12 + 6/12 = 14/12 = 7/6`)
  /// - E-DD(소수 나눗셈): 한 줄 (`0.3 — 21÷7=3, 소수 한 자리 → 0.3`)
  /// - 그 밖(소수·분수 곱셈, 분수 나눗셈 등): null → 원래 풀이(틀 없이)
  static WorksheetAnswerEntry? _upperGradeEntry(String levelId, MathProblem p) {
    if (levelId.startsWith('div_')) {
      return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
    }
    final m = RegExp(r'^(add|sub)_(\d+)$').firstMatch(levelId);
    if (m != null) {
      final isAdd = m.group(1) == 'add';
      final n = int.parse(m.group(2)!);
      if (n >= 13 && n <= 15) return _decimalAddSubEntry(isAdd, p);
      if (n >= 16 && n <= 19) return _fractionAddSubEntry(isAdd, p);
      return null;
    }
    if (levelId.startsWith('E-DD-')) return _decimalDivisionEntry(p);
    return null;
  }

  static const _numTok = r'\d+(?:\.\d+)?';

  static String _oneLine(String s) => _splitLines(s).join(' ');

  static int _pow10(int e) {
    var r = 1;
    for (var i = 0; i < e; i++) {
      r *= 10;
    }
    return r;
  }

  static _Dec? _parseDec(String s) {
    final m = RegExp(r'^(\d+)(?:\.(\d+))?$').firstMatch(s.trim());
    if (m == null) return null;
    final frac = m.group(2) ?? '';
    return _Dec(s.trim(), int.parse('${m.group(1)}$frac'), frac.length);
  }

  /// 정수 [units]를 소수 [k]자리 수로 적는다. [trim]이면 끝자리 0을 뺀다.
  static String _fmtDec(int units, int k, {bool trim = true}) {
    if (k == 0) return '$units';
    final digits = units.toString().padLeft(k + 1, '0');
    var out =
        '${digits.substring(0, digits.length - k)}.${digits.substring(digits.length - k)}';
    if (trim) {
      out = out.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return out;
  }

  static const _ordinals = ['첫째', '둘째', '셋째', '넷째'];

  static String Function(int) _decimalPlaceName(int k) => (i) =>
      i < k ? '소수 ${_ordinals[(k - i - 1).clamp(0, 3)]} 자리' : _place(i - k);

  static WorksheetAnswerEntry? _decimalAddSubEntry(bool isAdd, MathProblem p) {
    final q = _oneLine(p.question);
    final ans = _parseDec(p.answer);
    if (ans == null) return null;
    var add = isAdd;
    var prefix = '';
    List<_Dec> terms;
    final eq = RegExp(
      '($_numTok|□)\\s*([+−-])\\s*($_numTok|□)\\s*=\\s*($_numTok)',
    ).firstMatch(q);
    if (eq != null && (eq.group(1) == '□') != (eq.group(3) == '□')) {
      // □ 가 있는 식은 거꾸로 셈으로: □+b=r → r−b, □−b=r → r+b, a+□=r → r−a, a−□=r → a−r
      final r = _parseDec(eq.group(4)!)!;
      final plus = eq.group(2) == '+';
      if (eq.group(1) == '□') {
        terms = [r, _parseDec(eq.group(3)!)!];
        add = !plus;
      } else {
        final a = _parseDec(eq.group(1)!)!;
        terms = plus ? [r, a] : [a, r];
        add = false;
      }
      prefix = '□ = ${terms[0].text} ${add ? '+' : '−'} ${terms[1].text}';
    } else {
      terms = [
        for (final m in RegExp(_numTok).allMatches(q)) _parseDec(m.group(0)!)!,
      ];
      if (terms.length < 2 || terms.length > 3) return null;
    }
    final k = terms.map((t) => t.places).reduce((a, b) => a > b ? a : b);
    if (ans.places > k) return null;
    final vals = [for (final t in terms) t.units * _pow10(k - t.places)];
    final placeName = _decimalPlaceName(k);
    final sign = add ? '+' : '−';
    var running = vals.first;
    var tricky = false;
    String? columns;
    final steps = <String>[];
    for (final v in vals.skip(1)) {
      final next = add ? running + v : running - v;
      if (next < 0) return null;
      final c = add
          ? additionColumnHint(running, v, placeName: placeName, minDigits: k + 1)
          : subtractionColumnHint(running, v, placeName: placeName);
      if (c != null) tricky = true;
      columns = c;
      steps.add('${_fmtDec(running, k)}$sign${_fmtDec(v, k)}=${_fmtDec(next, k)}');
      running = next;
    }
    if (ans.units * _pow10(k - ans.places) != running) return null;
    final aligned = terms.map((t) => t.places).toSet().length > 1;
    if (!tricky && !aligned) {
      return const WorksheetAnswerEntry(WorksheetAnswerKind.answerOnly);
    }
    final parts = <String>[
      if (prefix.isNotEmpty) prefix,
      if (aligned)
        '소수점 맞추기 ${terms.where((t) => t.places < k).map((t) => '${t.text} → ${_fmtDec(t.units * _pow10(k - t.places), k, trim: false)}').join(', ')}',
      if (vals.length > 2) steps.join(' → '),
      if (vals.length <= 2 && columns != null) columns,
    ];
    return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
      '${p.answer.trim()} — ${parts.join(', ')}',
    ]);
  }

  static (int, int)? _parseFrac(String s) {
    final t = s.trim();
    final m = RegExp(r'^(\d+)/(\d+)$').firstMatch(t);
    if (m != null) {
      final d = int.parse(m.group(2)!);
      return d == 0 ? null : (int.parse(m.group(1)!), d);
    }
    final i = int.tryParse(t);
    return i == null ? null : (i, 1);
  }

  static int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

  static String _frac(int n, int d) => d == 1 ? '$n' : '$n/$d';

  static WorksheetAnswerEntry? _fractionAddSubEntry(bool isAdd, MathProblem p) {
    final q = _oneLine(p.question);
    if (q.contains('분자 합') || q.contains('분자 차')) return null;
    final ans = _parseFrac(p.answer);
    if (ans == null) return null;
    const f = r'\d+/\d+';
    (int, int) a;
    (int, int) b;
    var add = isAdd;
    var unknown = false;
    final eq = RegExp(
      '($f|□)\\s*([+−-])\\s*($f|□)\\s*=\\s*($f|\\d+)',
    ).firstMatch(q);
    if (eq != null && (eq.group(1) == '□') != (eq.group(3) == '□')) {
      final r = _parseFrac(eq.group(4)!)!;
      final plus = eq.group(2) == '+';
      if (eq.group(1) == '□') {
        a = r;
        b = _parseFrac(eq.group(3)!)!;
        add = !plus;
      } else {
        final x = _parseFrac(eq.group(1)!)!;
        a = plus ? r : x;
        b = plus ? x : r;
        add = false;
      }
      unknown = true;
    } else {
      final fr = [
        for (final m in RegExp(f).allMatches(q)) _parseFrac(m.group(0)!)!,
      ];
      // 'a/b + c/d = 통분식 = ?' 형태는 앞의 두 분수가 원래 피연산자
      if (fr.length != 2 && fr.length != 4) return null;
      a = fr[0];
      b = fr[1];
    }
    final common = a.$2 * b.$2 ~/ _gcd(a.$2, b.$2);
    final na = a.$1 * (common ~/ a.$2);
    final nb = b.$1 * (common ~/ b.$2);
    final rawN = add ? na + nb : na - nb;
    if (rawN < 0) return null;
    if (rawN * ans.$2 != ans.$1 * common) return null;
    final g = _gcd(rawN, common);
    final raw = _frac(rawN, common);
    final reduced = _frac(rawN ~/ (g == 0 ? 1 : g), common ~/ (g == 0 ? 1 : g));
    final op = add ? '+' : '−';
    final fa = _frac(a.$1, a.$2);
    final fb = _frac(b.$1, b.$2);
    final ca = _frac(na, common);
    final cb = _frac(nb, common);
    final convs = [
      if (ca != fa) '$fa = $ca',
      if (cb != fb) '$fb = $cb',
    ].join(', ');
    final calc = '$ca $op $cb = $raw${reduced == raw ? '' : ' = $reduced'}';
    final String line;
    if (unknown) {
      line = convs.isEmpty ? '□ = $calc' : '□ = $fa $op $fb, $convs → $calc';
    } else {
      line = convs.isEmpty ? calc : '$convs → $calc';
    }
    return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [line]);
  }

  static const _countWords = ['', '한', '두', '세', '네'];

  static WorksheetAnswerEntry? _decimalDivisionEntry(MathProblem p) {
    final q = _oneLine(p.question);
    final ans = _parseDec(p.answer);
    if (ans == null) return null;
    _Dec? a;
    _Dec? b;
    final m = RegExp('($_numTok)\\s*÷\\s*($_numTok)').firstMatch(q);
    if (m != null) {
      a = _parseDec(m.group(1)!);
      b = _parseDec(m.group(2)!);
    } else if (!q.contains('□') && (q.contains('나누') || q.contains('나눈'))) {
      final nums = [
        for (final x in RegExp(_numTok).allMatches(q)) _parseDec(x.group(0)!)!,
      ];
      if (nums.length == 2) {
        a = nums[0];
        b = nums[1];
      }
    }
    if (a == null || b == null || b.units == 0) return null;
    final shown = p.answer.trim();
    if (b.places == 0) {
      // 소수 ÷ 자연수: 소수점을 떼고 나눈 뒤, 나뉠 수의 소수 자리만큼 다시 찍기
      if (a.units % b.units != 0 || a.places >= _countWords.length) return null;
      final qu = a.units ~/ b.units;
      if (ans.places > a.places || ans.units * _pow10(a.places - ans.places) != qu) {
        return null;
      }
      final line = a.places == 0
          ? '${a.units}÷${b.units}=$qu'
          : '$shown — ${a.units}÷${b.units}=$qu, 소수 ${_countWords[a.places]} 자리 → $shown';
      return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [line]);
    }
    // ÷ 소수: 두 수에 똑같이 10, 100을 곱해 나누는 수를 자연수로
    final k = b.places;
    if (a.places > k) return null;
    final a2 = a.units * _pow10(k - a.places);
    if (a2 % b.units != 0) return null;
    final qu = a2 ~/ b.units;
    if (ans.units != qu * _pow10(ans.places)) return null;
    return WorksheetAnswerEntry(WorksheetAnswerKind.hint, [
      '$shown — ${a.text}÷${b.text} = $a2÷${b.units} = $qu (두 수에 ${_pow10(k)}을 곱함)',
    ]);
  }

  static const _places = ['일의 자리', '십의 자리', '백의 자리', '천의 자리', '만의 자리'];

  static String _place(int i) =>
      i < _places.length ? _places[i] : '${i + 1}번째 자리';

  static List<int> _digitsLow(int n) {
    final s = n.toString();
    return [for (var i = s.length - 1; i >= 0; i--) int.parse(s[i])];
  }

  /// 받아올림이 있는 자리만 적는다. 받아올림이 없으면 null.
  /// 예: 27+83 → `일의 자리 7+3=10 → 0 쓰고 1 올림, 십의 자리 2+8+1=11`
  /// [placeName]으로 자리 이름을 바꿀 수 있고(소수), [minDigits]까지는 빈 자리를 0으로 본다.
  static String? additionColumnHint(
    int a,
    int b, {
    String Function(int)? placeName,
    int minDigits = 0,
  }) {
    final name = placeName ?? _place;
    final da = _digitsLow(a);
    final db = _digitsLow(b);
    var n = da.length > db.length ? da.length : db.length;
    if (n < minDigits) n = minDigits;
    var carry = 0;
    var anyCarry = false;
    final parts = <String>[];
    for (var i = 0; i < n; i++) {
      final x = i < da.length ? da[i] : (i < minDigits ? 0 : null);
      final y = i < db.length ? db[i] : (i < minDigits ? 0 : null);
      final s = (x ?? 0) + (y ?? 0) + carry;
      if (carry > 0 || s >= 10) {
        final terms = [
          if (x != null) '$x',
          if (y != null) '$y',
          if (carry > 0) '1',
        ];
        var text = '${name(i)} ${terms.join('+')}=$s';
        if (s >= 10 && i < n - 1) text += ' → ${s % 10} 쓰고 1 올림';
        parts.add(text);
      }
      if (s >= 10) anyCarry = true;
      carry = s >= 10 ? 1 : 0;
    }
    return anyCarry ? parts.join(', ') : null;
  }

  /// 받아내림이 있는(또는 빌려 준) 자리만 적는다. 받아내림이 없으면 null.
  /// 예: 26−19 → `일의 자리 10 빌려 16−9=7, 십의 자리 2→1, 1−1=0`
  static String? subtractionColumnHint(
    int a,
    int b, {
    String Function(int)? placeName,
  }) {
    final place = placeName ?? _place;
    if (a < b) return null;
    final da = _digitsLow(a);
    final db = _digitsLow(b);
    var borrowIn = 0;
    var anyBorrow = false;
    final parts = <String>[];
    for (var i = 0; i < da.length; i++) {
      final d = da[i];
      final y = i < db.length ? db[i] : null;
      var top = d - borrowIn;
      final out = top < (y ?? 0);
      if (out) top += 10;
      final r = top - (y ?? 0);
      final yText = y == null ? '' : '$top−$y=$r';
      if (out && borrowIn == 0) {
        parts.add('${place(i)} 10 빌려 $yText');
      } else if (out) {
        if (d == 0) {
          parts.add('${place(i)} 0→9${y == null ? '' : ', $yText'}');
        } else {
          parts.add('${place(i)} $d→${d - 1}, 10 빌려 $yText');
        }
      } else if (borrowIn > 0) {
        parts.add('${place(i)} $d→$top${y == null ? '' : ', $yText'}');
      }
      if (out) anyBorrow = true;
      borrowIn = out ? 1 : 0;
    }
    return anyBorrow ? parts.join(', ') : null;
  }

  /// 나머지 없는 나눗셈의 자리별 몫. 예: 84÷6 → `8÷6=1…2, 24÷6=4`
  static String _longDivisionSteps(int a, int b) {
    final steps = <String>[];
    var cur = 0;
    var started = false;
    for (final ch in a.toString().split('')) {
      cur = cur * 10 + int.parse(ch);
      if (!started && cur < b) continue;
      started = true;
      final qd = cur ~/ b;
      final rem = cur % b;
      steps.add(rem > 0 ? '$cur÷$b=$qd…$rem' : '$cur÷$b=$qd');
      cur = rem;
    }
    return steps.join(', ');
  }

  // ── 내부 도우미 ──────────────────────────────────────────

  static List<String> _splitLines(String s) =>
      s.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');

  static String _stripMarkers(String s) => s
      .replaceAll(DualPaneText.leftMarker, '')
      .replaceAll(DualPaneText.rightMarker, '');

  static bool _isTemplateHeader(String l) =>
      l.startsWith('【적용공식】') ||
      l.startsWith('【풀이 순서】') ||
      l.startsWith('【상세 해설】') ||
      l.startsWith('[적용공식]') ||
      l.startsWith('【쉽게 따라하기】') ||
      l.startsWith('【이 문제 풀이】');

  /// 【쉽게 따라하기】부터 다음 빈 줄 또는 다음 제목(【…】/[…]) 전까지 삭제.
  static List<String> _dropFollowSteps(List<String> lines) {
    final out = <String>[];
    var skipping = false;
    for (final raw in lines) {
      final l = raw.trim();
      if (l.startsWith('【쉽게 따라하기】')) {
        skipping = true;
        continue;
      }
      if (skipping) {
        if (l.isEmpty) {
          skipping = false;
          continue;
        }
        if (l.startsWith('【') || l.startsWith('[')) {
          skipping = false;
        } else {
          continue;
        }
      }
      out.add(raw);
    }
    return out;
  }

  static List<String> _collapseBlank(List<String> lines) {
    final out = <String>[];
    for (final raw in lines) {
      final l = raw.trimRight();
      if (l.trim().isEmpty) {
        if (out.isEmpty || out.last.isEmpty) continue;
        out.add('');
      } else {
        out.add(l.trim());
      }
    }
    while (out.isNotEmpty && out.last.isEmpty) {
      out.removeLast();
    }
    return out;
  }

  static List<String> _formulaLines(String pane) {
    final lines = _splitLines(pane).map((l) => l.trim()).toList();
    final out = <String>[];
    var inBlock = false;
    for (final l in lines) {
      if (l.startsWith('【적용공식】') || l.startsWith('[적용공식]')) {
        inBlock = true;
        continue;
      }
      if (!inBlock) continue;
      if (l.isEmpty || l.startsWith('【') || l.startsWith('[')) break;
      out.add(l);
    }
    return out;
  }

  /// 숫자가 들어간 실제 식인지 (표준 틀이 추측해 넣은 일반 문구 제외).
  static bool _isConcreteFormula(String l) =>
      RegExp(r'\d\s*[+\-−×÷*/=]\s*\d').hasMatch(l) ||
      RegExp(r'\d\s*=\s*\d').hasMatch(l);

  static List<String> _dedupe(List<String> lines) {
    final seen = <String>{};
    return [
      for (final l in lines)
        if (seen.add(l)) l,
    ];
  }
}

/// 소수 한 개: 원래 표기, 소수점 뗀 정수, 소수 자리 수 (2.75 → 275, 2).
class _Dec {
  const _Dec(this.text, this.units, this.places);

  final String text;
  final int units;
  final int places;
}
