import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 고등 도형(H-GEO) 및 공통 상세 해설 형식.
///
/// ## 요약 (왼쪽 / 요점 탭)
/// - 【적용공식】 + 【풀이 순서】
///
/// ## 상세 (오른쪽 / 상세풀이 탭) — 탭만 봐도 공식이 보이도록
/// ```
/// 【상세 해설】 단계적으로 해결하기
/// [적용공식]
/// …
/// 【이 문제 풀이】
/// ①~ (이 문항 전용)
/// 【주의사항&팁】
/// …
/// ※ …
/// ```
///
/// - 한국 고교 교과서·내신에서 쓰는 용어만 사용 (영문 풀이 용어 지양).
/// - 이미 구조가 잘 잡힌 해설은 유지하고, 공식만 보강한다.
class HighGeometryExplanation {
  HighGeometryExplanation._();

  /// 공식·순서(요약) + 상세 해설 블록.
  static String build({
    required String formula,
    required List<String> steps,
    required String solutionSteps,
    List<String>? tips,
    String? note,
    String? formulaMeaning,
    List<String>? followSteps,
  }) {
    final formulaText = _formatAppliedFormula(formula, formulaMeaning);
    final stepLines = _numberSteps(steps);
    final left = [
      '【적용공식】',
      formulaText,
      '',
      '【풀이 순서】',
      ...stepLines,
    ].join('\n');
    final right = formatDetail(
      formula: formulaText,
      solutionSteps: solutionSteps,
      tips: tips,
      note: note,
      followSteps: followSteps,
    );
    return DualPaneText.encode(left, right);
  }

  /// 상세 본문만 생성 (탭·Word·기존 해설 보강용).
  static String formatDetail({
    required String formula,
    required String solutionSteps,
    List<String>? tips,
    String? note,
    List<String>? followSteps,
  }) {
    final tipLines = tips == null || tips.isEmpty
        ? <String>[]
        : [for (var i = 0; i < tips.length; i++) _asCircled(i + 1, tips[i])];
    final f = formula.trim();
    final buf = <String>[
      _detailHeader,
      if (f.isNotEmpty) ...['[적용공식]', f, ''],
      '【이 문제 풀이】',
      _normalizeSolutionBody(solutionSteps),
    ];
    if (tipLines.isNotEmpty) {
      buf.addAll(['', '【주의사항&팁】', ...tipLines]);
    }
    if (note != null && note.trim().isNotEmpty) {
      final n = note.trim();
      buf.add(n.startsWith('※') ? n : '※ $n');
    }
    return buf.join('\n');
  }

  static const _detailHeader = '【상세 해설】 단계적으로 해결하기';

  /// 이미 2단이면 상세 형식 보강, 아니면 자동 구성.
  /// 기존 해설이 더 낫다고 보이면(이미 표준 구조) 유지한다.
  static String ensureDual(String explanation) {
    final t = explanation.trim();
    if (t.isEmpty) return t;
    // 이미 표준 상세 골격이면 공통 안내 블록만 제거하고 본문은 유지한다.
    if (_isFullStandard(t)) return _removeFollowBlock(t);
    final parsed = DualPaneText.tryParse(t);
    if (parsed != null) return _upgradeDual(parsed);
    return _autoDual(t);
  }

  /// 이 문항 해설에 표준 형식을 적용해도 되는지.
  static bool shouldApply(MathProblem problem) {
    final e = problem.explanation.trim();
    if (e.isEmpty) return false;
    if (_isFullStandard(e) && !e.contains('【쉽게 따라하기】')) return false;
    // 한 줄·극단적으로 짧은 메모만 있는 경우 유지
    if (e.length < 12 && !e.contains('=') && !e.contains('→')) return false;
    return true;
  }

  /// 적절한 문항에만 표준 해설 형식 적용 (전체 생성기 공통 진입점).
  static List<MathProblem> applyWhereAppropriate(List<MathProblem> problems) {
    if (problems.isEmpty) return problems;
    return [
      for (final p in problems)
        if (shouldApply(p))
          MathProblem(
            question: p.question,
            answer: p.answer,
            explanation: ensureDual(p.explanation),
            hint: p.hint,
            intermediateSteps: p.intermediateSteps,
            symbols: p.symbols,
            horizontalLayout: p.horizontalLayout,
            answerPrefix: p.answerPrefix,
            functionExtras: p.functionExtras,
            geometryExtras: p.geometryExtras,
            animalCounter: p.animalCounter,
            fractionShading: p.fractionShading,
            isOxQuiz: p.isOxQuiz,
            blackboardPages: p.blackboardPages,
            multipleChoiceGridLayout: p.multipleChoiceGridLayout,
            practiceTypeId: p.practiceTypeId,
            popupFigureRef: p.popupFigureRef,
          )
        else
          p,
    ];
  }

  static bool _isFullStandard(String text) {
    final dual = DualPaneText.tryParse(text);
    // 2단이면 상세(오른쪽)에 골격+적용공식이 모두 있어야 완료
    if (dual != null) {
      if (!_isStandardDetail(dual.right)) return false;
      // 공식이 없는 문항은 [적용공식] 없이 만든 표준 골격도 완료로 본다.
      return _hasAppliedFormula(dual.right) ||
          dual.right.trim().startsWith('$_detailHeader\n【이 문제 풀이】');
    }
    return text.contains('【상세 해설】') &&
        _hasAppliedFormula(text) &&
        text.contains('【이 문제 풀이】');
  }

  static String _upgradeDual(DualPaneText dual) {
    final left = dual.left.trim();
    var right = dual.right.trim();
    if (right.isEmpty) right = left;

    // 이미 표준 상세 구조 → 적용공식만 없으면 보강
    if (_isStandardDetail(right)) {
      right = _removeFollowBlock(right);
      if (_hasAppliedFormula(right)) {
        return DualPaneText.encode(_normalizeSummary(left), right);
      }
      final f = extractFormulaBlock(left) ?? extractFormulaBlock(right);
      if (f == null || f.isEmpty) {
        return DualPaneText.encode(_normalizeSummary(left), right);
      }
      return DualPaneText.encode(
        _normalizeSummary(left, formulaFallback: f),
        _injectAppliedFormula(right, f),
      );
    }

    // 기존 상세가 길고 읽기 좋으면 본문은 유지하고 골격만 씌움
    final formula =
        extractFormulaBlock(left) ??
        extractFormulaBlock(right) ??
        _guessFormulaHint('$left\n$right') ??
        '';
    final keepBody = right.length >= 40 && !_isTooTechnicalForeign(right);
    final solution = keepBody
        ? _stripOuterHeaders(right)
        : _softenLines(right.split('\n'));
    final tips = _guessTips('$left\n$right');
    final note = _guessNote('$left\n$right');

    return DualPaneText.encode(
      _normalizeSummary(left, formulaFallback: formula.isEmpty ? null : formula),
      formatDetail(
        formula: formula,
        solutionSteps: solution,
        tips: tips,
        note: note,
      ),
    );
  }

  static bool _isStandardDetail(String text) {
    return text.contains('【이 문제 풀이】') &&
        (text.contains('[적용공식]') ||
            text.contains('【적용공식】') ||
            text.contains('【상세 해설】'));
  }

  /// 기존에 저장된 해설에 남아 있을 수 있는 공통 안내 블록을 제거한다.
  static String _removeFollowBlock(String text) {
    final dual = DualPaneText.tryParse(text);
    if (dual != null) {
      return DualPaneText.encode(
        dual.left,
        _removeFollowBlockFromPane(dual.right),
      );
    }
    return _removeFollowBlockFromPane(text);
  }

  static String _removeFollowBlockFromPane(String text) {
    return text
        .replaceFirst(
          RegExp(r'【쉽게 따라하기】[\s\S]*?(?=\n【|\n\[|$)'),
          '',
        )
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static bool _hasAppliedFormula(String text) {
    return text.contains('[적용공식]') ||
        text.contains('【적용공식】') ||
        text.contains('【공식】');
  }

  static String _injectAppliedFormula(String right, String formula) {
    if (_hasAppliedFormula(right)) return right;
    // 【상세 해설】 바로 다음 또는 맨 앞에 삽입
    const header = '【상세 해설】 단계적으로 해결하기';
    final block = '[적용공식]\n$formula\n';
    if (right.startsWith(header)) {
      final rest = right.substring(header.length).trimLeft();
      return '$header\n$block\n$rest';
    }
    return '$header\n$block\n$right';
  }

  static String _normalizeSummary(String left, {String? formulaFallback}) {
    var t = left.trim();
    if (t.contains('【적용공식】') || t.contains('【공식】')) {
      // 【공식】 → 【적용공식】 통일
      t = t.replaceAll('【공식】', '【적용공식】');
      return t;
    }
    final f = formulaFallback ?? extractFormulaBlock(t);
    if (f == null || f.trim().isEmpty) {
      if (t.contains('【풀이 순서】')) return t;
      final own = _numberSteps(
        t.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
      );
      return ['【풀이 순서】', ...own].join('\n');
    }
    final formulaLines = f.split('\n').map((e) => e.trim()).toSet();
    final rest = t
        .split('\n')
        .map((e) => e.trim())
        .where((e) =>
            e.isNotEmpty &&
            !formulaLines.contains(e) &&
            !e.startsWith('【풀이 순서】'))
        .toList();
    final steps = rest.isEmpty
        ? const ['1. 주어진 값·조건 정리', '2. 공식에 대입해 계산', '3. 답 확인']
        : _numberSteps(rest.take(5).toList());
    return ['【적용공식】', f.trim(), '', '【풀이 순서】', ...steps].join('\n');
  }

  static String _formatAppliedFormula(String formula, String? meaning) {
    final f = formula.trim();
    if (meaning == null || meaning.trim().isEmpty) return f;
    // 이미 설명이 붙어 있으면 그대로
    if (f.contains(meaning.trim())) return f;
    return '$f\n(${meaning.trim()})';
  }

  static List<String> _numberSteps(List<String> steps) {
    final out = <String>[];
    for (final raw in steps) {
      final s = raw.trim();
      if (s.isEmpty) continue;
      if (RegExp(r'^\d+[\.\)]').hasMatch(s) ||
          s.startsWith('·') ||
          RegExp(r'^[①-⑮]').hasMatch(s)) {
        out.add(s);
      } else {
        out.add('${out.length + 1}. $s');
      }
    }
    return out;
  }

  static String _asCircled(int n, String text) {
    const circles = '①②③④⑤⑥⑦⑧⑨⑩';
    final t = text.trim();
    if (RegExp(r'^[①-⑮]').hasMatch(t) || RegExp(r'^\d+[\.\)]').hasMatch(t)) {
      return t;
    }
    final mark = n >= 1 && n <= circles.length ? circles[n - 1] : '$n.';
    return '$mark $t';
  }

  static String _normalizeSolutionBody(String body) {
    final lines = body
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (lines.isEmpty) return '① 조건을 정리한 뒤 적용공식에 대입해.';
    // ①·②를 식 이름으로 쓰는 해설(연립방정식 등)은 번호를 새로 붙이지 않는다.
    final circled = RegExp(r'^[①-⑮]');
    final labelled = lines.where(circled.hasMatch).length;
    final plain = lines
        .where((l) =>
            !circled.hasMatch(l) &&
            !RegExp(r'^\d+[\.\)]').hasMatch(l) &&
            !l.startsWith('·') &&
            !l.startsWith('※'))
        .length;
    if (labelled > 0 && plain > 0) {
      return lines.map(_softenLine).join('\n');
    }
    final out = <String>[];
    for (var i = 0; i < lines.length; i++) {
      final line = _softenLine(lines[i]);
      if (RegExp(r'^[①-⑮]').hasMatch(line) ||
          RegExp(r'^\d+[\.\)]').hasMatch(line) ||
          line.startsWith('·') ||
          line.startsWith('※')) {
        out.add(line);
      } else {
        out.add(_asCircled(out.length + 1, line));
      }
    }
    return out.join('\n');
  }

  static String _stripOuterHeaders(String right) {
    var t = right;
    // 이미 있는 골격 헤더는 제거 후 본문만 사용
    t = t.replaceFirst(RegExp(r'^【상세 해설】[^\n]*\n?'), '');
    t = t.replaceFirst(RegExp(r'^\[적용공식\][\s\S]*?(?=\n【|\n\[|$)'), '');
    t = t.replaceFirst(RegExp(r'^【적용공식】[\s\S]*?(?=\n【|\n\[|$)'), '');
    t = t.replaceFirst(RegExp(r'^【공식】[\s\S]*?(?=\n【|\n\[|$)'), '');
    t = t.replaceFirst(RegExp(r'【쉽게 따라하기】[\s\S]*?(?=\n【|\n\[|$)'), '');
    final sol = RegExp(r'【이 문제 풀이】\s*([\s\S]*)').firstMatch(t);
    if (sol != null) {
      var body = sol.group(1)!.trim();
      final tipIdx = body.indexOf('【주의사항');
      if (tipIdx >= 0) body = body.substring(0, tipIdx).trim();
      return body;
    }
    return t.trim();
  }

  static String _softenLines(List<String> lines) {
    return lines.map(_softenLine).where((e) => e.trim().isNotEmpty).join('\n');
  }

  /// 요약/상세에서 공식 블록 추출.
  static String? extractFormulaBlock(String summary) {
    final t = summary.trim();
    if (t.isEmpty) return null;
    for (final marker in ['[적용공식]', '【적용공식】', '【공식】']) {
      final i = t.indexOf(marker);
      if (i < 0) continue;
      var rest = t.substring(i + marker.length).trimLeft();
      final next = RegExp(r'\n(?:【[^】]+】|\[[^\]]+\])').firstMatch(rest);
      if (next != null) rest = rest.substring(0, next.start).trim();
      if (rest.isNotEmpty) return rest;
    }
    final lines = t
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final formulaLines = <String>[];
    for (final line in lines) {
      if (line.startsWith('【') || line.startsWith('[')) {
        if (formulaLines.isNotEmpty) break;
        continue;
      }
      if (_looksLikeFormula(line) || formulaLines.isNotEmpty) {
        if (line.startsWith('【') || line.startsWith('[')) break;
        formulaLines.add(line);
        if (formulaLines.length >= 4) break;
        if (formulaLines.length >= 1 &&
            !line.contains('=') &&
            line.length > 40) {
          formulaLines.removeLast();
          break;
        }
      }
    }
    if (formulaLines.isEmpty) return null;
    return formulaLines.join('\n');
  }

  /// 풀 전체에 2단 해설 적용 (H-GEO 등). [applyWhereAppropriate]와 동일 정책.
  static List<MathProblem> applyToProblems(List<MathProblem> problems) =>
      applyWhereAppropriate(problems);

  static String _autoDual(String t) {
    // 머리말만 있는 줄(【기본 원리】, [문제 해석] 등)은 풀이 본문에서 뺀다.
    final header = RegExp(r'^(?:【[^】]*】|\[[^\]]*\])$');
    final lines = t
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty && !header.hasMatch(e))
        .toList();
    if (lines.isEmpty) return t;

    final firstFormula = lines.firstWhere(_looksLikeFormula, orElse: () => '');
    // 【적용공식】에는 이 문제에 쓰는 공식 하나만 둔다. 계산 줄을 여러 개 끌어오지 않는다.
    final formulaBlock = _equationLineFormula(t) ??
        (firstFormula.isNotEmpty ? firstFormula : _guessFormulaHint(t));
    final hasFormula = formulaBlock != null && formulaBlock.trim().isNotEmpty;

    final steps = _inferSteps(lines, hasFormula: hasFormula);
    final left = [
      if (hasFormula) ...['【적용공식】', formulaBlock, ''],
      '【풀이 순서】',
      ...steps,
    ].join('\n');

    // 이 문제 풀이에는 원래 해설 전체를 남긴다(공식 줄도 풀이의 일부).
    final solutionBody = lines.map(_softenLine).join('\n');

    final tips = _guessTips(t);
    final note = _guessNote(t);

    return DualPaneText.encode(
      left,
      formatDetail(
        formula: hasFormula ? formulaBlock : '',
        solutionSteps: solutionBody,
        tips: tips,
        note: note,
      ),
    );
  }

  /// 방정식·부등식 라인 해설에서 이 문제에 쓰는 공식 한 가지를 고른다.
  /// 함수·도형·좌표 해설이면 null (기존 힌트 규칙을 그대로 쓴다).
  static String? _equationLineFormula(String t) {
    const otherTopics = [
      '함수', '직선', '그래프', '원의', '좌표', '접선', '기울기', 'sin', 'cos',
      'tan', '수열', '미분', '적분', '극한', '로그', '지수', '확률', '넓이',
      '꼭짓점', '포물선',
    ];
    if (otherTopics.any(t.contains)) return null;
    final inequality =
        t.contains('부등식') || RegExp(r'x\s*[<>≤≥]').hasMatch(t);
    if (inequality) {
      if (t.contains('정수') && t.contains('개')) {
        return '정수의 개수 = (가장 큰 정수) − (가장 작은 정수) + 1';
      }
      if (t.contains('수직선') || t.contains('동그라미') || t.contains('●') || t.contains('○')) {
        return '<, > 는 빈 동그라미(○), ≤, ≥ 는 색칠한 동그라미(●)';
      }
      final flip = t.contains('음수') ||
          t.contains('방향이 바뀌') ||
          RegExp(r'(?:^|[\s(=])−\d*x\s*[<>≤≥]').hasMatch(t);
      if (t.contains('괄호') || RegExp(r'\d\((?:x|−?\d)').hasMatch(t)) {
        return 'a(x + b) = ax + ab (분배법칙)으로 괄호를 풀고, '
            '양변을 음수로 나누면 부등호 방향이 바뀌어';
      }
      if (t.contains('분모') || RegExp(r'\d/\d').hasMatch(t)) {
        return '양변에 분모의 최소공배수를 곱해 분모를 없애 (양수를 곱하면 부등호 방향은 그대로)';
      }
      if (flip) {
        return '부등식의 양변을 음수로 곱하거나 나누면 부등호 방향이 바뀌어';
      }
      if (t.contains('나누') || t.contains('곱') || RegExp(r'\d+x\s*[<>≤≥]').hasMatch(t)) {
        return '부등식의 양변을 같은 양수로 곱하거나 나누어도 부등호 방향은 그대로야';
      }
      return '부등식의 양변에 같은 수를 더하거나 빼도 부등호 방향은 그대로야';
    }
    final equationLine = t.contains('방정식') ||
        t.contains('양변') ||
        t.contains('판별') ||
        t.contains('이항') ||
        t.contains('근의 공식') ||
        t.contains('라 하면') ||
        t.contains('라고 하면') ||
        t.contains('좌변') ||
        t.contains('x²');
    // 두 문자(x, y) 식이 있으면 연립방정식 공식 하나만 쓴다.
    if (t.contains('연립') || RegExp(r'\d*x\s*[+−-]\s*\d*y').hasMatch(t)) {
      return '연립방정식: 가감법이나 대입법으로 한 문자를 없애';
    }
    if (!equationLine) return null;
    if (t.contains('대입') && t.contains('좌변')) {
      return '해를 대입해서 (좌변) = (우변)이 되면 그 수가 해야';
    }
    if (t.contains('판별') || RegExp(r'D\s*=').hasMatch(t)) {
      return '판별식 D = b² − 4ac (D > 0: 두 근, D = 0: 중근, D < 0: 근 없음)';
    }
    if (t.contains('절댓값') || t.contains('|')) {
      return '|A| = b (b > 0)이면 A = b 또는 A = −b';
    }
    if (t.contains('분모')) {
      return '분모 ≠ 0을 확인하고, 양변에 분모를 곱해 분모를 없애';
    }
    if (RegExp(r'\d+\s*:\s*\d+').hasMatch(t) || t.contains('비례식')) {
      return '비례식 a : b = c : d 이면 ad = bc (외항의 곱 = 내항의 곱)';
    }
    if (t.contains(')²') && t.contains('±')) {
      return '(x + a)² = b (b > 0)이면 x + a = ±√b';
    }
    if (t.contains('x²') || t.contains('이차')) {
      if (t.contains('근의 공식')) {
        return '근의 공식 x = (−b ± √(b² − 4ac)) / (2a)';
      }
      if (t.contains('인수분해') || t.contains(')(')) {
        return 'AB = 0이면 A = 0 또는 B = 0';
      }
      if (t.contains('±√') || t.contains('제곱근')) {
        return 'x² = k (k > 0)이면 x = ±√k';
      }
      return '근의 공식 x = (−b ± √(b² − 4ac)) / (2a)';
    }
    if (t.contains('라 하면') || t.contains('라고 하면')) {
      return '구하는 것을 x로 놓고 식 세우기 → 방정식 풀기 → 답이 상황에 맞는지 확인';
    }
    return '등식의 성질: 양변에 같은 수를 더하거나 빼거나 곱하거나 0이 아닌 수로 나누어도 등식은 성립해';
  }

  static bool _isTooTechnicalForeign(String text) {
    // 한국 고교에서 거의 안 쓰는 영문 풀이 용어
    final bad = [
      'weighted average',
      'vertex form',
      'slope-intercept',
      'FOIL',
      'completing the square',
      'discriminant',
      'coterminal',
      'asymptote',
      'amplitude',
      'phase shift',
    ];
    final lower = text.toLowerCase();
    return bad.any(lower.contains);
  }

  static bool _looksLikeFormula(String line) {
    if (line.length > 90) return false;
    final f =
        line.contains('=') ||
        line.contains('→') ||
        line.contains('⇒') ||
        line.contains('²') ||
        line.contains('√') ||
        line.contains('π') ||
        line.contains('sin') ||
        line.contains('cos') ||
        line.contains('tan') ||
        line.contains('½') ||
        RegExp(r'm\s*[=·]').hasMatch(line) ||
        RegExp(r'[Dd]\s*[=:]').hasMatch(line);
    if (!f) return false;
    if (line.contains('입니다') && !line.contains('=')) return false;
    if (line.contains('이므로') && line.length > 40) return false;
    return true;
  }

  /// 한국 초·중·고 표현 위주 공식 힌트.
  static String? _guessFormulaHint(String t) {
    // ── 초등 연산 ──
    if (t.contains('받아올림') || t.contains('자리') && t.contains('더')) {
      return '같은 자리끼리 더하고, 10이 되면 윗자리에 1을 올림';
    }
    if (t.contains('받아내림') || t.contains('빌')) {
      return '같은 자리끼리 빼고, 부족하면 윗자리에서 1을 빌려 옴';
    }
    if (t.contains('곱') && (t.contains('자리') || t.contains('세로'))) {
      return '각 자리 수와 곱한 뒤, 자리 값을 맞추어 더함';
    }
    // 방정식·부등식 해설의 '나누면'은 나눗셈 공식(몫·나머지)이 아니다.
    final equationLine = t.contains('부등식') ||
        t.contains('부등호') ||
        t.contains('방정식') ||
        t.contains('양변') ||
        t.contains('판별') ||
        t.contains('이차') ||
        RegExp(r'x\s*[<>≤≥]').hasMatch(t);
    if (equationLine) {
      final e = _equationLineFormula(t);
      if (e != null) return e;
    }
    if (!equationLine &&
        (t.contains('나누') || t.contains('몫') || t.contains('나머지'))) {
      return '나눠지는 수 = 나누는 수 × 몫 + 나머지\n'
          '(나머지 < 나누는 수)';
    }
    if (t.contains('분수') &&
        (t.contains('통분') || t.contains('더') || t.contains('빼'))) {
      return '분모가 다르면 통분 후 분자끼리 더하거나 뺌\n'
          'a/b ± c/d = (ad ± bc) / bd';
    }
    if (t.contains('약분') || t.contains('최대공약수') || t.contains('GCD')) {
      return '분자·분모를 같은 수로 나눔 (최대공약수로 약분)';
    }
    if (t.contains('최소공배수') || t.contains('LCM')) {
      return '최소공배수 = 두 수의 곱 ÷ 최대공약수';
    }
    if (t.contains('소수') && t.contains('소수')) {
      return '소수 자리 수를 맞추어 계산 (곱셈은 소수 자리 합)';
    }
    if (t.contains('%') || t.contains('퍼센트') || t.contains('백분율')) {
      return 'a% = a/100\n'
          '비율 = (부분/전체) × 100 (%)';
    }
    // ── 삼각함수 주기 (|b|가 절댓값 공식으로 잘못 잡히지 않게 먼저 본다) ──
    if (t.contains('주기') && t.contains('tan')) {
      return 'y = a tan b(x−p) + q 의 주기 T = π/|b|';
    }
    if (t.contains('주기') && (t.contains('sin') || t.contains('cos'))) {
      return 'y = a sin b(x−p) + q, y = a cos b(x−p) + q 의 주기 T = 2π/|b|';
    }
    // ── 중등 수·식 ──
    if (t.contains('절댓값') || t.contains('|')) {
      if (t.contains('거리') || t.contains('수직선')) {
        return '수직선 위 두 점 사이의 거리 = |a − b|';
      }
      return '|a| = a (a≥0),  |a| = −a (a<0)\n'
          '절댓값은 0 이상';
    }
    if (t.contains('일차') && t.contains('방정식')) {
      return 'ax + b = c  →  x = (c − b) / a  (a ≠ 0)\n'
          '같은 수를 양변에 더·빼·곱·나누어 x를 구함';
    }
    if (t.contains('연립')) {
      return '연립일차방정식: 가감법 또는 대입법으로 미지수 소거';
    }
    if (t.contains('이차') && t.contains('방정식')) {
      return 'ax² + bx + c = 0\n'
          '근의 공식 x = (−b ± √(b²−4ac)) / (2a)\n'
          '또는 인수분해 (x−p)(x−q)=0';
    }
    if (t.contains('판별') || (t.contains('D') && t.contains('b²'))) {
      return '판별식 D = b² − 4ac\n'
          'D > 0 : 서로 다른 두 실근\n'
          'D = 0 : 중근\n'
          'D < 0 : 실근 없음';
    }
    if (t.contains('인수분해')) {
      return '공통인수 묶기, x²+(p+q)x+pq = (x+p)(x+q) 등';
    }
    if (t.contains('지수') &&
        (t.contains('법칙') || t.contains('a^') || t.contains('거듭제곱'))) {
      return 'aᵐ · aⁿ = aᵐ⁺ⁿ\n'
          '(aᵐ)ⁿ = aᵐⁿ\n'
          'aᵐ / aⁿ = aᵐ⁻ⁿ  (a ≠ 0)';
    }
    if (t.contains('근호') || t.contains('√') && t.contains('유리')) {
      return '√(ab) = √a · √b  (a≥0, b≥0)\n'
          '분모의 유리화: 1/√a = √a / a';
    }
    // ── 확률·경우의 수 ──
    if (t.contains('확률') || t.contains('P(')) {
      return 'P(사건) = (그 사건이 일어나는 경우의 수) / (모든 경우의 수)\n'
          '0 ≤ P ≤ 1';
    }
    if (t.contains('순열') || t.contains('P_') || t.contains('ₙP')) {
      return 'ₙPᵣ = n! / (n−r)!\n'
          '(서로 다른 n개 중 r개를 순서 있게 나열)';
    }
    if (t.contains('조합') || t.contains('C_') || t.contains('ₙC')) {
      return 'ₙCᵣ = n! / (r!(n−r)!)\n'
          '(순서 없이 r개 선택)';
    }
    if (t.contains('합의 법칙') || t.contains('곱의 법칙')) {
      return '합의 법칙: 동시에 일어나지 않으면 경우의 수를 더함\n'
          '곱의 법칙: 차례로 일어나면 경우의 수를 곱함';
    }
    // ── 수열 ──
    if (t.contains('등차') || t.contains('공차')) {
      return '등차수열 aₙ = a + (n−1)d\n'
          '합 Sₙ = n(2a+(n−1)d)/2';
    }
    if (t.contains('등비') || t.contains('공비')) {
      return '등비수열 aₙ = a · rⁿ⁻¹\n'
          '합 Sₙ = a(rⁿ−1)/(r−1)  (r≠1)';
    }
    if (t.contains('시그마') || t.contains('Σ') || t.contains('∑')) {
      return 'Σ_{k=1}^{n} k = n(n+1)/2\n'
          'Σ k² = n(n+1)(2n+1)/6';
    }
    // ── 미적분 기초 ──
    if (t.contains('극한') || t.contains('lim')) {
      return '다항·유리함수: 대입 → 부정형이면 인수분해·약분 후 재대입';
    }
    if (t.contains('미분') || t.contains("f'") || t.contains('도함수')) {
      return '(xⁿ)′ = n xⁿ⁻¹\n'
          '(fg)′ = f′g + fg′';
    }
    if (t.contains('적분') || t.contains('∫')) {
      return '∫ xⁿ dx = xⁿ⁺¹/(n+1) + C  (n≠−1)\n'
          '정적분 = 위끝 원시함수 − 아래끝 원시함수';
    }
    // ── 도형·좌표 (고등) ──
    if (t.contains('중선') || t.contains('m²') || t.contains('m_a')) {
      return 'm² = (2b² + 2c² − a²) / 4\n'
          '(중선 정리, a의 중선 길이 m)';
    }
    if (t.contains('내분')) {
      return '선분 AB를 m : n 으로 내분하는 점 P\n'
          'P = (nA + mB) / (m + n)\n'
          '(좌표는 x, y 각각 계산)';
    }
    if (t.contains('외분')) {
      return '선분 AB를 m : n 으로 외분하는 점 P\n'
          'P = (−nA + mB) / (m − n)\n'
          '(m ≠ n, 좌표는 x, y 각각)';
    }
    if (t.contains('중점')) {
      return '중점 M = ( (x₁+x₂)/2 , (y₁+y₂)/2 )';
    }
    if (t.contains('무게중심')) {
      return '무게중심 G = ( (x₁+x₂+x₃)/3 , (y₁+y₂+y₃)/3 )';
    }
    if (t.contains('수직') && (t.contains('기울기') || t.contains('m'))) {
      return '두 직선이 수직 ⇒ m₁m₂ = −1\n'
          'm₂ = −1/m₁  (m₁ ≠ 0)';
    }
    if (t.contains('거리') && t.contains('직선')) {
      return '점 (x₀, y₀)과 직선 ax + by + c = 0 사이의 거리\n'
          'd = |ax₀ + by₀ + c| / √(a² + b²)';
    }
    if (t.contains('거리')) {
      return '두 점 사이의 거리\n'
          'd = √[ (x₂−x₁)² + (y₂−y₁)² ]';
    }
    if (t.contains('원') && (t.contains('표준') || t.contains('중심'))) {
      return '원의 방정식 (표준형)\n'
          '(x − a)² + (y − b)² = r²\n'
          '중심 (a, b), 반지름 r';
    }
    if (t.contains('원') && t.contains('직선')) {
      return '원의 중심과 직선 사이의 거리 d, 반지름 r\n'
          'd > r : 만나지 않음\n'
          'd = r : 접함\n'
          'd < r : 서로 다른 두 점에서 만남';
    }
    if (t.contains('사분면') ||
        (t.contains('원점') && (t.contains('x축') || t.contains('y축')))) {
      return '제1: x>0, y>0 (오른위)\n'
          '제2: x<0, y>0 (왼위)\n'
          '제3: x<0, y<0 (왼아래)\n'
          '제4: x>0, y<0 (오른아래)\n'
          '축·원점은 사분면이 아님';
    }
    if (t.contains('호의') || t.contains('원호') || t.contains('부채꼴')) {
      return '호의 길이 ℓ = rθ\n'
          '부채꼴의 넓이 S = ½ r² θ\n'
          '(θ는 라디안)';
    }
    if ((t.contains('sin') && t.contains('넓이')) ||
        t.contains('½ab') ||
        t.contains('1/2 ab') ||
        t.contains('½ a b')) {
      return 'S = ½ab sin C\n'
          '(삼각형의 넓이, C는 두 변 a, b가 이루는 끼인각)';
    }
    if (t.contains('사인법칙')) {
      return 'a / sin A = b / sin B = c / sin C = 2R\n'
          '(R: 외접원의 반지름)';
    }
    if (t.contains('코사인법칙') || t.contains('cos C')) {
      return 'c² = a² + b² − 2ab cos C\n'
          '(C의 대변이 c)';
    }
    if (t.contains('평행이동')) {
      return '평행이동 (x, y) → (x + p, y + q)\n'
          '도형의 식: x 대신 x−p, y 대신 y−q';
    }
    if (t.contains('대칭')) {
      return 'x축 대칭: (x, y) → (x, −y)\n'
          'y축 대칭: (x, y) → (−x, y)\n'
          '원점 대칭: (x, y) → (−x, −y)';
    }
    if (t.contains('라디안') || t.contains('호도')) {
      return '180° = π (라디안)\n'
          'θ(라디안) = θ° × π / 180';
    }
    if (t.contains('기울기') || t.contains('일차함수')) {
      return 'y = mx + b\n'
          '기울기 m = (y₂−y₁)/(x₂−x₁)\n'
          'y절편 b';
    }
    if (t.contains('이차함수') || t.contains('포물선')) {
      return 'y = ax² + bx + c\n'
          '꼭짓점 x = −b/(2a)';
    }
    // 해설에 이미 식이 있으면 첫 식 줄을 사용
    for (final line in t.split('\n')) {
      final s = line.trim();
      if (s.contains('=') && s.length < 60 && _looksLikeFormula(s)) {
        return s;
      }
    }
    if (t.contains('부등식') ||
        t.contains('부등호') ||
        t.contains('동그라미') ||
        RegExp(r'x\s*[<>≤≥]').hasMatch(t)) {
      if (t.contains('음수')) {
        return '부등식의 양변을 음수로 나누거나 곱하면 부등호 방향이 바뀌어';
      }
      if (t.contains('나누') || t.contains('곱')) {
        return '부등식의 양변을 같은 양수로 곱하거나 나누어도 부등호 방향은 그대로야';
      }
      return '부등식의 양변에 같은 수를 더하거나 빼면 부등호 방향은 그대로야';
    }
    if (t.contains('방정식') || t.contains('판별') || t.contains('이차함수')) {
      return 'ax² + bx + c = 0\n'
          '근의 공식 x = (−b ± √(b²−4ac)) / (2a)';
    }
    // 알맞은 공식이 없으면 자리 채움 문구를 넣지 않는다.
    return null;
  }

  static List<String>? _guessTips(String t) {
    if (t.contains('sin') && t.contains('넓이')) {
      return [
        '두 변과 각은 서로 끼인각 관계여야 해.',
        '끼인각이 아니면 사인법칙·코사인법칙으로 필요한 변·각을 구한 뒤 넓이에 적용해.',
      ];
    }
    if (t.contains('외분')) {
      return [
        '예: A(1,2), B(7,8), 3:1을 내분하면 선분 안 점. 외분은 분모 m−n, P(10,11)처럼 B 밖.',
        '답이 선분 안에 있으면 내분 공식을 쓴 것이다. 1:1 외분은 분모 0이라 구하지 않는다.',
      ];
    }
    if (t.contains('내분')) {
      return [
        '예: A=2, B=8, 1:2에서 A에 1을 곱하면 P=6(2:1). A에는 맞은편 n=2를 곱해 P=4.',
        '구한 P가 A와 B 사이에 있는지 칸 비 AP:PB로 검산한다.',
      ];
    }
    if (t.contains('수직') && t.contains('기울기')) {
      return ['기울기의 곱이 −1인지 검산해.', '가로축(기울기 0)과 세로축(기울기 없음)은 서로 수직이야.'];
    }
    if (t.contains('원') && t.contains('직선')) {
      return [
        '중심과 직선 사이의 거리 d와 반지름 r을 비교해.',
        '직선의 식을 ax+by+c=0 꼴로 정리한 뒤 거리 공식을 써.',
      ];
    }
    return null;
  }

  static String? _guessNote(String t) {
    if (t.contains('sin') && t.contains('넓이')) {
      return '“밑변×높이÷2”에서 높이 = b sin C 라고 생각하면 같은 식이야.';
    }
    if (t.contains('|') && t.contains('거리')) {
      return '절댓값 | |은 거리(항상 0 이상)를 나타내.';
    }
    if (t.contains('라디안') || t.contains('호도')) {
      return '고교 삼각·미적분에서는 각을 라디안으로 두는 경우가 많아.';
    }
    return null;
  }

  static List<String> _inferSteps(List<String> all, {bool hasFormula = true}) {
    final numbered = all
        .where((l) => RegExp(r'^\d+[\.\)]').hasMatch(l) || l.startsWith('·'))
        .take(5)
        .toList();
    if (numbered.length >= 2) return numbered;

    final marker = RegExp(r'^(?:[①-⑮]|\d+[\.\)])\s*');
    for (final line in all) {
      if (line.contains('→') && line.length < 80) {
        final parts = line
            .split('→')
            .map((e) => e.trim().replaceFirst(marker, '').trim())
            .where((e) => e.isNotEmpty)
            .toList();
        if (parts.length >= 2) {
          return [
            for (var i = 0; i < parts.length && i < 5; i++)
              '${i + 1}. ${parts[i]}',
          ];
        }
      }
    }

    if (!hasFormula) {
      return const [
        '1. 주어진 값·조건을 정리',
        '2. 식을 세우거나 차례로 계산',
        '3. 답이 조건에 맞는지 확인',
      ];
    }
    return const [
      '1. 주어진 값·조건을 정리',
      '2. 적용공식에 맞게 식을 세운다',
      '3. 숫자를 대입해 계산',
      '4. 답이 조건에 맞는지 확인',
    ];
  }

  static String _softenLine(String line) {
    var s = line;
    s = s.replaceAll('∴', '따라서 ');
    s = s.replaceAll('∵', '왜냐하면 ');
    // 영문 풀이 용어 → 한국 고교 표현 (있을 때만)
    s = s.replaceAll(RegExp(r'\bamplitude\b', caseSensitive: false), '진폭');
    s = s.replaceAll(RegExp(r'\bperiod\b', caseSensitive: false), '주기');
    s = s.replaceAll(RegExp(r'\basymptote\b', caseSensitive: false), '점근선');
    s = s.replaceAll(
      RegExp(r'\bphase shift\b', caseSensitive: false),
      '평행이동(위상)',
    );
    s = s.replaceAll(RegExp(r'\bcoterminal\b', caseSensitive: false), '동치인 각');
    s = s.replaceAll(RegExp(r'\bdiscriminant\b', caseSensitive: false), '판별식');
    return s;
  }
}
