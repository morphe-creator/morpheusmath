import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_calculus_derivative_find_bank.dart';
import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';
import 'package:morpheusmath/features/math_training/domain/solution_hint_resolver.dart' show encodeHorongHint;

/// 고등 미적분 — 극한·연속·미분·적분.
///
/// 미분6·7의 고2 기본과 고3 확장은 레벨 ID로 분리한다.
///
/// 미분 P0: 13 밖점접선 · 14 접선개수(+접할 조건) · 15 삼차개형 · 16 f(x)=k 실근
/// DER-01 정의극한 · DER-08/14 접할 조건 · DER-09 롤/평균값
/// 미분17: 그래프 (−3,3) 정수점에서 극한·연속·불연속·미분가능 개수
/// lim 표기: lim_{x→a} f(x)  (UI: LimitNotation)
class HighCalculusProblemGenerator {
  HighCalculusProblemGenerator({Random? random})
      : _random = random ?? Random();

  final Random _random;
  bool _integralChoices = false;

  List<MathProblem> generate(String levelId, int count) {
    _integralChoices = levelId.startsWith('H-INT-');
    if (levelId == 'H-LIM-01') {
      return _uniqueStem(count, _lim1At);
    }
    if (levelId == 'H-LIM-02') {
      return List.generate(count, (i) => _lim2At(i));
    }
    if (levelId == 'H-LIM-03') {
      return List.generate(count, (i) => _lim3At(i));
    }
    if (levelId == 'H-LIM-04') {
      return List.generate(count, (i) => _lim4At(i));
    }
    if (levelId == 'H-LIM-05') {
      return List.generate(count, (i) => _lim5At(i));
    }
    if (levelId == 'H-LIM-06') {
      return List.generate(count, (i) => _lim6At(i));
    }
    if (levelId == 'H-LIM-07') {
      return List.generate(count, (i) => _lim7At(i));
    }
    if (levelId == 'H-LIM-08') {
      return List.generate(count, (i) => _lim8At(i));
    }
    if (levelId == 'H-LIM-09') {
      return List.generate(count, (i) => _lim9At(i));
    }
    if (levelId == 'H-LIM-10') {
      return List.generate(count, (i) => _lim10ZeroZeroAt(i));
    }
    if (levelId == 'H-LIM-11') {
      return List.generate(count, (i) => _lim11At(i));
    }
    if (levelId == 'H-LIM-12') {
      return List.generate(count, (i) => _lim12At(i));
    }
    if (levelId == 'H-LIM-13') {
      return List.generate(count, (i) => _lim13SqueezeAt(i));
    }
    if (levelId == 'H-LIM-14') {
      return List.generate(count, (i) => _lim14LawsAt(i));
    }
    if (levelId == 'H-LIM-15') {
      return List.generate(count, (i) => _lim15SinxOverXAt(i));
    }
    if (levelId == 'H-CONT-01') {
      return List.generate(count, (i) => _cont1At(i));
    }
    if (levelId == 'H-CONT-02') {
      return List.generate(count, (i) => _cont2At(i));
    }
    if (levelId == 'H-CONT-03') {
      return _continuityWithBridge(levelId, count, _cont3At);
    }
    if (levelId == 'H-CONT-04') {
      return List.generate(count, (i) => _cont4At(i));
    }
    if (levelId == 'H-CONT-05') {
      return _continuityWithBridge(levelId, count, _cont5At);
    }
    if (levelId == 'H-CONT-06') {
      return List.generate(count, (i) => _cont6At(i));
    }
    if (levelId == 'H-CONT-07') {
      return List.generate(count, (i) => _cont7At(i));
    }
    if (levelId == 'H-CONT-08') {
      return List.generate(count, (i) => _cont8ExtremeAt(i));
    }
    if (levelId == 'H-CONT-09') {
      return List.generate(count, (i) => _cont9AlgebraAt(i));
    }
    if (levelId == 'H-CONT-10') {
      return _continuityWithBridge(levelId, count, _cont10MixedAt);
    }
    // 고3 확장 미분은 숫자 ID 파싱보다 먼저 분기한다.
    if (levelId == 'H-DER-06-H3') {
      return _tidyCalculusProblems(
        _pickDerivativeFindBank('H-DER-06-H3', count),
      );
    }
    if (levelId == 'H-DER-07-H3') {
      return _tidyCalculusProblems(
        _pickDerivativeFindBank('H-DER-07-H3', count),
      );
    }
    // 미분 H-DER-01~19 (P0: 13~16, 그래프 점개수: 17, 변화율 그래프: 18~19)
    if (levelId.startsWith('H-DER-')) {
      final n = int.tryParse(levelId.substring('H-DER-'.length)) ?? 0;
      return _tidyCalculusProblems(switch (n) {
        1 => List.generate(count, (i) => _der1At(i)),
        2 => _pickDerivativeFindBank('H-DER-02', count),
        3 => List.generate(count, (i) => _der3At(i)),
        4 => _pickDerivativeFindBank('H-DER-04', count),
        5 => _pickDerivativeFindBank('H-DER-05', count),
        6 => _pickDerivativeFindBank('H-DER-06', count),
        7 => _pickDerivativeFindBank('H-DER-07', count),
        8 => List.generate(count, (i) => _der8At(i)),
        9 => List.generate(count, (i) => _der9At(i)),
        // 극대·극소: 초반 scaffold 참고 그래프 (앞 5문항)
        10 => _der10WithScaffoldGraphs(count),
        11 => List.generate(count, (i) => _der11At(i)),
        12 => List.generate(count, (i) => _der12At(i)),
        13 => List.generate(count, (i) => _der13At(i)),
        14 => List.generate(count, (i) => _der14At(i)),
        15 => List.generate(count, (i) => _der15At(i)),
        16 => List.generate(count, (i) => _der16At(i)),
        17 => List.generate(count, (i) => _der17At(i)),
        18 => List.generate(count, (i) => _der18RateCompareAt(i)),
        19 => List.generate(count, (i) => _der19RateCompareStatementsAt(i)),
        _ => <MathProblem>[],
      });
    }
    // 적분 H-INT-01~12 (목록·기초 문항 — 이후 레벨별 확장)
    if (levelId.startsWith('H-INT-')) {
      final n = int.tryParse(levelId.substring('H-INT-'.length)) ?? 0;
      if (n >= 1 && n <= 12) {
        return _tidyCalculusProblems(
          _normalizeIntegralProblems(
            List.generate(count, (i) => _intAt(n, i)),
          ),
        );
      }
    }
    return [];
  }

  /// MathExpressionDisplay LimitNotation: lim 아래 approach, 옆에 of
  /// approach 예: x→2, x→1+, x→∞, x→-∞  (우·좌는 밑의 a+ · a-)
  String _limSym(String approach) => 'lim_{$approach} f(x)';

  /// lim_{approach} expr  (expr: f(x), g(x), f(g(x)), g(f(x)), 또는 구체식)
  String _limOf(String approach, String expr) => 'lim_{$approach} $expr';

  /// 해설용 정수 표기: 음수는 U+2212 와 괄호 — 예) 3 − (−2)
  String _par(int v) => v < 0 ? '(−${-v})' : '$v';

  /// 해설용 결과값 표기: 음수는 U+2212
  String _neg(int v) => v < 0 ? '−${-v}' : '$v';

  /// 보기 비교용 정규화 (hyphen-minus ↔ U+2212)
  String _optKey(String s) => _integralChoices
      ? _normalizeIntegralText(s).replaceAll(RegExp(r'\s+'), '').replaceAll('−', '-')
      : s.trim().replaceAll('−', '-');

  /// 접근 표기 정규화. 우·좌극한은 a+ / a- (위첨자 아님).
  String _approach(String raw) => raw
      .replaceAll('->', '→')
      .replaceAll(r'^{+}', '+')
      .replaceAll(r'^{-}', '-')
      .replaceAll('^+', '+')
      .replaceAll('^-', '-')
      .replaceAll('⁺', '+')
      .replaceAll('⁻', '-')
      .replaceAll('x→+∞', 'x→∞')
      .replaceAll('x→++∞', 'x→∞');

  // ── 표기 ──

  String _fmtAqp(int a, int p, int q) {
    final den = p == 0 ? 'x' : p > 0 ? '(x-$p)' : '(x+${-p})';
    final head = a == 1
        ? '1/$den'
        : a == -1
            ? '-1/$den'
            : '$a/$den';
    if (q == 0) return head;
    if (q > 0) return '$head+$q';
    return '$head$q';
  }

  /// 일차식 ax+b 표기 (분수 분자·분모용)
  String _linTerm(int lead, int constTerm) {
    if (lead == 0) return '$constTerm';
    final buf = StringBuffer();
    if (lead == 1) {
      buf.write('x');
    } else if (lead == -1) {
      buf.write('-x');
    } else {
      buf.write('${lead}x');
    }
    if (constTerm == 0) return buf.toString();
    if (constTerm > 0) {
      buf.write('+$constTerm');
    } else {
      buf.write('$constTerm');
    }
    return buf.toString();
  }

  /// f(x) = (ax+b)/(cx+d)  — UI 가로 분수선용 (num)/(den)
  String _fmtLin(int a, int b, int c, int d) {
    // _fracPoly: (분자)/(분모) → MathExpressionDisplay 스택 분수
    return _fracPoly(_linTerm(a, b), _linTerm(c, d));
  }

  String _fmtSqrt(int a, int p, int q) {
    final inside = p == 0
        ? 'x'
        : p > 0
            ? '(x-$p)'
            : '(x+${-p})';
    final rad = a == 1
        ? '√$inside'
        : a == -1
            ? '-√$inside'
            : '$a√$inside';
    if (q == 0) return rad;
    if (q > 0) return '$rad+$q';
    return '$rad$q';
  }

  /// 이차 꼭짓점형 A(x−h)²+k
  String _fmtQuad(int A, int h, int k) {
    final sq = h == 0
        ? 'x²'
        : h > 0
            ? '(x-$h)²'
            : '(x+${-h})²';
    final head = A == 1
        ? sq
        : A == -1
            ? '-$sq'
            : '$A$sq';
    if (k == 0) return head;
    if (k > 0) return '$head+$k';
    return '$head$k';
  }

  /// 바깥 연속 일차 f(t)=mt+b
  String _fmtOuterF(int m, int b) {
    if (m == 1) return b == 0 ? 't' : (b > 0 ? 't+$b' : 't$b');
    if (m == -1) return b == 0 ? '-t' : (b > 0 ? '-t+$b' : '-t$b');
    return b == 0 ? '${m}t' : (b > 0 ? '${m}t+$b' : '${m}t$b');
  }

  int _evalOuterF(int m, int b, int t) => m * t + b;

  String _fmtNum(double v) {
    if (!v.isFinite) return v.isNegative ? '-∞' : '∞';
    if ((v - v.roundToDouble()).abs() < 1e-9) return '${v.round()}';
    for (final den in [2, 3, 4, 5, 6]) {
      final n = (v * den).round();
      if ((n / den - v).abs() < 1e-9) {
        final g = n.gcd(den);
        final nn = n ~/ g;
        final dd = den ~/ g;
        if (dd == 1) return '$nn';
        if (nn < 0) return '-${-nn}/$dd';
        return '$nn/$dd';
      }
    }
    return v.toStringAsFixed(2);
  }

  int _pickNonZero(int maxAbs) {
    var v = 0;
    while (v == 0) {
      v = _random.nextInt(maxAbs * 2 + 1) - maxAbs;
    }
    return v;
  }

  GeometryDiagramExtras _graphAqp({
    required int a,
    required int p,
    required int q,
    required String mode,
    String? side,
    double? x0,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        _fmtAqp(a, p, q),
        mode,
        if (side != null) side,
        if (x0 != null) _fmtNum(x0),
      ],
      markedSides: ['aqp', '$a', '$p', '$q'],
    );
  }

  GeometryDiagramExtras _graphLin({
    required int a,
    required int b,
    required int c,
    required int d,
    required String mode,
    String? side,
    double? x0,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        _fmtLin(a, b, c, d),
        mode,
        if (side != null) side,
        if (x0 != null) _fmtNum(x0),
      ],
      markedSides: ['lin', '$a', '$b', '$c', '$d'],
    );
  }

  GeometryDiagramExtras _graphSqrt({
    required int a,
    required int p,
    required int q,
    required String mode,
    String? side,
    double? x0,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        _fmtSqrt(a, p, q),
        mode,
        if (side != null) side,
        if (x0 != null) _fmtNum(x0),
      ],
      markedSides: ['sqrt', '$a', '$p', '$q'],
    );
  }

  MathProblem _choice({
    required String question,
    required String correct,
    required List<String> distractors,
    required String explanation,
    GeometryDiagramExtras? extras,
    String? stagedHint,
  }) {
    // 극한 전용: 5지선다 (①~⑤), UI는 3행×2열·원문자 인라인
    final opts = <String>[correct];
    final keys = <String>{_optKey(correct)};
    void addOpt(String t) {
      final v = t.trim();
      if (v.isEmpty || opts.length >= 5) return;
      if (keys.add(_optKey(v))) opts.add(v);
    }

    for (final d in distractors) {
      addOpt(d);
    }
    // 오답이 부족하면 정답 근처 정수부터 채움 (무관한 숫자 방지)
    final n = int.tryParse(_optKey(correct));
    final fillers = <String>[
      if (n != null) ...['${n + 1}', '${n - 1}', '${-n}', '${n + 2}', '${n - 2}'],
      '0',
      '1',
      '-1',
      '∞',
      '-∞',
      '없다',
      '2',
      '-2',
    ];
    for (final f in fillers) {
      addOpt(f);
    }
    var k = 1;
    while (opts.length < 5) {
      addOpt('${k + 4}');
      k++;
    }
    final five = opts.take(5).toList()..shuffle(_random);
    if (!five.contains(correct)) {
      five[0] = correct;
      five.shuffle(_random);
    }
    final idx = five.indexOf(correct);
    final buf = StringBuffer(question.trimRight())
      ..writeln()
      ..writeln('(답: 번호만 1~5)');
    for (var i = 0; i < five.length; i++) {
      // 파싱용 번호 형식 (표시는 UI에서 ① 인라인)
      // 분수 답은 슬래시 유지 (예: 2/3) — 보기 한 줄
      buf.writeln('${i + 1}. ${five[i]}');
    }
    final dualExpl = DualPaneText.tryParse(explanation) != null
        ? explanation
        : DualPaneText.encode('정답 $correct', explanation.trim());
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '${idx + 1}',
      hint: stagedHint,
      explanation: dualExpl,
      horizontalLayout: true,
      geometryExtras: extras,
      symbols: const ['∞'],
      // 3행×2열 그리드 (원문자+정답 인라인)
      multipleChoiceGridLayout: true,
    );
  }

  /// 적분1 개념문제용 보기 선택기.
  ///
  /// 정답과 길이가 지나치게 다른 보기는 먼저 제외하고, 길이가 비슷한
  /// 후보 8개 안에서 4개를 무작위로 뽑는다. 후보 자체는 넉넉하게 두어
  /// 같은 유형에서도 보기가 고정되지 않도록 한다.
  List<String> _balancedIntegral01Distractors(
    String correct,
    List<String> pool,
  ) {
    final candidates = <String>{
      for (final option in pool)
        if (option.trim().isNotEmpty && option != correct) option.trim(),
    }.toList();
    candidates.sort((a, b) {
      final aDistance = (a.runes.length - correct.runes.length).abs();
      final bDistance = (b.runes.length - correct.runes.length).abs();
      return aDistance.compareTo(bDistance);
    });
    final window = candidates
        .take(min(8, candidates.length))
        .toList()
      ..shuffle(_random);
    return window.take(4).toList();
  }

  MathProblem _integral01Choice({
    required String question,
    required String correct,
    required List<String> distractorPool,
    required String explanation,
  }) {
    return _choice(
      question: question,
      correct: correct,
      distractors: _balancedIntegral01Distractors(correct, distractorPool),
      explanation: explanation,
    );
  }

  // ══════════ H-LIM-01 유리함수 극한 ══════════
  // 표준형 f(x)=a/(x−p)+q
  // 문항 형식: f(x)=… 정의 → lim_{x→…} f(x)  (LimitNotation 렌더)

  MathProblem _lim1At(int index) {
    // 고정 시드로 재현 가능한 정수 답 위주
    final rng = Random(_seed('H-LIM-01') + index * 97);
    final a = _pickNonZeroFrom(rng, 3);
    final p = rng.nextInt(5) - 2; // -2..2
    final q = rng.nextInt(5) - 2;
    final kind = index % 3;
    if (kind == 0) {
      return _lim1Continuous(rng: rng, a: a, p: p, q: q);
    }
    if (kind == 1) {
      return _lim1Infinity(
        a: a,
        p: p,
        q: q,
        toPlus: index.isEven,
      );
    }
    return _lim1AsymptotePreview(
      a: a,
      p: p,
      q: q,
      fromRight: index % 4 < 2,
    );
  }

  int _seed(String id) => id.codeUnits.fold(0, (s, c) => s + c);

  List<MathProblem> _uniqueStem(int count, MathProblem Function(int i) make) {
    final seen = <String>{};
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count && i < count * 40) {
      final p = make(i++);
      final key = p.question.split('\n1.').first;
      if (seen.add(key)) out.add(p);
    }
    return out;
  }

  int _pickNonZeroFrom(Random rng, int maxAbs) {
    var v = 0;
    while (v == 0) {
      v = rng.nextInt(maxAbs * 2 + 1) - maxAbs;
    }
    return v;
  }


  /// 연속점: lim = f(x0), (x0−p)|a 로 정수 답 보장
  MathProblem _lim1Continuous({
    required Random rng,
    required int a,
    required int p,
    required int q,
  }) {
    // x0 = p + d, d|a, d≠0, |d|∈{1,2,3,4,5}
    final divisors = <int>[];
    for (var d = 1; d <= 5; d++) {
      if (a % d == 0) {
        divisors.add(d);
        divisors.add(-d);
      }
    }
    if (divisors.isEmpty) {
      divisors.addAll([1, -1, a.abs(), -a.abs()]);
    }
    final d = divisors[rng.nextInt(divisors.length)];
    final x0 = p + d;
    final val = a / d + q; // 정수
    final correct = _fmtNum(val);
    final formula = _fmtAqp(a, p, q);
    final lim = _limSym(_approach('x→$x0'));
    return _choice(
      question:
          '다음 유리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 의 값은?',
      correct: correct,
      distractors: [
        _fmtNum(val + 1),
        _fmtNum(val - 1),
        _fmtNum(val + a.toDouble()),
        '$q',
        '∞',
        '0',
        '$a',
      ],
      explanation: DualPaneText.encode(
        'x=$x0 ≠ $p → 대입',
        '수직점근선은 x=$p 이야. $x0 에서는 선이 이어지므로\n'
            '$lim = f($x0)\n'
            'f($x0) = $a/($x0−$p)+$q = $a/($d)+$q = $correct',
      ),
      extras: _graphAqp(
        a: a,
        p: p,
        q: q,
        mode: 'continuous',
        x0: x0.toDouble(),
      ),
    );
  }

  MathProblem _lim1Infinity({
    required int a,
    required int p,
    required int q,
    required bool toPlus,
  }) {
    final formula = _fmtAqp(a, p, q);
    final ap = _approach(toPlus ? 'x→∞' : 'x→-∞');
    final lim = _limSym(ap);
    final correct = '$q';
    final sideNote = a > 0
        ? (toPlus ? 'y=$q 보다 조금 위' : 'y=$q 보다 조금 아래')
        : (toPlus ? 'y=$q 보다 조금 아래' : 'y=$q 보다 조금 위');
    return _choice(
      question:
          '다음 유리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 의 값은?',
      correct: correct,
      distractors: [
        '${q + 1}',
        '${q - 1}',
        '∞',
        '-∞',
        '0',
        '$a',
        '${a + q}',
      ],
      explanation: DualPaneText.encode(
        '$ap → y=$q',
        'f(x) = $a/(x−$p)+$q\n'
            '|$ap| 이면 |x−$p|→∞ 이므로 $a/(x−$p)→0.\n'
            '따라서 $lim = $q.\n'
            '그래프는 $sideNote 에서 점근선 y=$q 에 한없이 가까워져.',
      ),
      extras: _graphAqp(
        a: a,
        p: p,
        q: q,
        mode: 'infinity',
        side: toPlus ? '+' : '-',
      ),
    );
  }

  MathProblem _lim1AsymptotePreview({
    required int a,
    required int p,
    required int q,
    required bool fromRight,
  }) {
    // x→p+: a>0 → +∞, a<0 → −∞
    // x→p-: a>0 → −∞, a<0 → +∞
    final correct = (fromRight ? a.sign : -a.sign) > 0 ? '∞' : '-∞';
    final other = correct == '∞' ? '-∞' : '∞';
    final ap = _approach(fromRight ? 'x→$p+' : 'x→$p-');
    final lim = _limSym(ap);
    final formula = _fmtAqp(a, p, q);
    final denSign = fromRight ? '0+ (양수 쪽)' : '0- (음수 쪽)';
    return _choice(
      question:
          '다음 유리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 으로 알맞은 것은?',
      correct: correct,
      distractors: [
        other,
        '$q',
        '0',
        '없다',
        '$a',
        '${a + q}',
      ],
      explanation: DualPaneText.encode(
        '$ap → $correct',
        'x=$p 에서 분모 0 → 함숫값 없음 (수직점근선).\n'
            '$ap 일 때 (x−$p)→$denSign.\n'
            'a=${a > 0 ? '양수' : '음수'} 이므로 $a/(x−$p) → $correct.\n'
            '상수 q 는 무한대 부호를 바꾸지 않아.',
      ),
      extras: _graphAqp(
        a: a,
        p: p,
        q: q,
        mode: 'asymptote',
        side: fromRight ? '+' : '-',
      ),
    );
  }

  // ══════════ H-LIM-02  f(x)=(ax+b)/(cx+d) ══════════
  // 극한1(a/(x−p)+q)과 구분: 항상 일차/일차 분수
  // 유형: x→∞ , x→−∞ , x→p- , x→p+  (p: 수직점근선)
  // ══════════════════════════════════════════════════

  MathProblem _lim2At(int index) {
    final coeffs = _lim2RandomCoeffs();
    final kind = index % 4;
    return switch (kind) {
      0 => _lim2LinInfinity(
          a: coeffs.a,
          b: coeffs.b,
          c: coeffs.c,
          d: coeffs.d,
          toPlus: true,
        ),
      1 => _lim2LinInfinity(
          a: coeffs.a,
          b: coeffs.b,
          c: coeffs.c,
          d: coeffs.d,
          toPlus: false,
        ),
      2 => _lim2LinSide(
          a: coeffs.a,
          b: coeffs.b,
          c: coeffs.c,
          d: coeffs.d,
          fromRight: false,
        ),
      _ => _lim2LinSide(
          a: coeffs.a,
          b: coeffs.b,
          c: coeffs.c,
          d: coeffs.d,
          fromRight: true,
        ),
    };
  }

  /// (ax+b)/(cx+d) · 정수 수직점근선 p, 약분 불가
  ({int a, int b, int c, int d}) _lim2RandomCoeffs() {
    final c = _pickNonZero(3);
    final p = _random.nextInt(5) - 2; // VA x=p
    final d = -c * p; // c x + d = c(x − p)
    var a = _pickNonZero(3);
    var b = _random.nextInt(7) - 3; // -3..3
    // 분자 a p + b ≠ 0 → 수직점근선에서 발산 유지
    if (a * p + b == 0) {
      b += (b >= 0) ? 1 : -1;
      if (b == 0) b = 1;
    }
    // 약분 가능(공통해) 방지: a/c == b/d 이면 상수
    // ad − bc = a(-c p) − b c = −c(ap+b) ≠ 0 already if ap+b≠0
    if (c == 0) {
      // unreachable by construction
    }
    // 수평점근선 a/c 가 0이 되지 않게 가끔 유지 (0도 허용하되 a≠0)
    if (a == 0) a = 1;
    return (a: a, b: b, c: c, d: d);
  }

  /// 수직점근선 x = −d/c  (정수 p)
  double _vaLin(int c, int d) => -d / c;

  /// 수평점근선 y = a/c

  /// 한쪽 극한 부호: lim x→p± (ax+b)/(cx+d)
  /// 분모 c(x−p) → ±0, 분자 → ap+b
  String _lim2SideInfinity({
    required int a,
    required int b,
    required int c,
    required int p,
    required bool fromRight,
  }) {
    final numAt = a * p + b;
    // 분모 부호: x→p+ 이면 (x−p)>0 → sign(c)
    //          x→p- 이면 (x−p)<0 → −sign(c)
    final denSign = fromRight ? c.sign : -c.sign;
    final overall = numAt.sign * denSign;
    return overall > 0 ? '∞' : '-∞';
  }

  MathProblem _lim2LinSide({
    required int a,
    required int b,
    required int c,
    required int d,
    required bool fromRight,
  }) {
    final p = _vaLin(c, d).round(); // 생성상 정수
    final correct = _lim2SideInfinity(
      a: a,
      b: b,
      c: c,
      p: p,
      fromRight: fromRight,
    );
    final formula = _fmtLin(a, b, c, d);
    final haStr = _fmtRatioAnswer(a, c);
    final arrow = fromRight ? 'x→$p+' : 'x→$p-';
    final lim = _limSym(_approach(arrow));
    final numAt = a * p + b;
    final denApproach = fromRight ? 'c·(+0)' : 'c·(−0)';
    return _choice(
      question:
          '다음 유리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 의 값은?\n'
          '(∞ 는 아래 번호로 골라)',
      correct: correct,
      distractors: [
        correct == '∞' ? '-∞' : '∞',
        haStr,
        '0',
        '없다',
        '$p',
        '$numAt',
      ],
      explanation:
          '【f=(ax+b)/(cx+d) · 한쪽 극한】\n'
          'f(x) = $formula\n'
          '분모 0: cx+d=0 → x=$p (수직점근선)\n\n'
          'x→$p${fromRight ? '+' : '-'} 일 때\n'
          '· 분자 → a·$p+b = $numAt ≠ 0\n'
          '· 분모 = c(x−$p) → $denApproach '
          '(부호 ${fromRight ? c.sign > 0 ? '+' : '−' : c.sign > 0 ? '−' : '+'})\n'
          '→ f → $correct\n\n'
          '※ 수평점근선 y=$haStr 과 혼동 주의',
      extras: _graphLin(
        a: a,
        b: b,
        c: c,
        d: d,
        mode: 'asymptote',
        side: fromRight ? '+' : '-',
      ),
    );
  }

  MathProblem _lim2LinInfinity({
    required int a,
    required int b,
    required int c,
    required int d,
    required bool toPlus,
  }) {
    final formula = _fmtLin(a, b, c, d);
    final haStr = _fmtRatioAnswer(a, c);
    final ap = _approach(toPlus ? 'x→∞' : 'x→-∞');
    final lim = _limSym(ap);
    final p = _vaLin(c, d).round();
    // x→±∞: (a + b/x)/(c + d/x) → a/c
    return _choice(
      question:
          '다음 유리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 의 값은?\n'
          '(∞ 는 아래 번호로 골라)',
      correct: haStr,
      distractors: [
        _fmtRatioAnswer(a + c.sign, c),
        _fmtRatioAnswer(a, c + c.sign),
        '∞',
        '-∞',
        '0',
        '$p',
        _fmtRatioAnswer(b, d == 0 ? 1 : d),
      ],
      explanation:
          '【f=(ax+b)/(cx+d) · x→${toPlus ? '∞' : '−∞'}】\n'
          'f(x) = $formula\n\n'
          '최고차 계수 비:\n'
          '  lim = a/c = $haStr\n\n'
          '(양변을 x로 나누면\n'
          '  (a+b/x)/(c+d/x) → a/c )\n\n'
          '※ 수직점근선 x=$p 에서의 좌·우극한(±∞)과 다름',
      extras: _graphLin(
        a: a,
        b: b,
        c: c,
        d: d,
        mode: 'infinity',
        side: toPlus ? '+' : '-',
      ),
    );
  }

  // ══════════ H-LIM-03  무리함수 a√(x-p)+q ══════════

  MathProblem _lim3At(int index) {
    final a = _pickNonZero(3);
    final p = _random.nextInt(4) - 1;
    final q = _random.nextInt(5) - 2;
    switch (index % 6) {
      case 0:
        return _lim3ValueStart(a: a, p: p, q: q);
      case 1:
        return _lim3ValueInterior(a: a, p: p, q: q);
      case 2:
        return _lim3Right(a: a, p: p, q: q);
      case 3:
        return _lim3Left(a: a, p: p, q: q);
      case 4:
        return _lim3TwoSided(a: a, p: p, q: q);
      default:
        return _lim3InteriorLimit(a: a, p: p, q: q);
    }
  }

  MathProblem _lim3ValueStart({
    required int a,
    required int p,
    required int q,
  }) {
    final formula = _fmtSqrt(a, p, q);
    final correct = '$q';
    return _choice(
      question:
          '다음 무리함수에 대하여\n'
          'f(x) = $formula\n'
          'f($p) 의 값은? (정의역의 시작점)\n'
          '(아래 번호로 골라. 그래프는 오른쪽)',
      correct: correct,
      distractors: ['0', '$a', '${q + a}', '없다', '∞', '${q + 1}'],
      explanation:
          '【시작점 함숫값】\n'
          'f(x) = $a√(x-$p) + $q\n'
          '정의역 x ≥ $p\n'
          'f($p) = $a·√0 + $q = $q',
      extras: _graphSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'continuous',
        x0: p.toDouble(),
      ),
    );
  }

  MathProblem _lim3ValueInterior({
    required int a,
    required int p,
    required int q,
  }) {
    final k = 1 + _random.nextInt(4);
    final x0 = p + k * k;
    final val = a * k + q;
    final formula = _fmtSqrt(a, p, q);
    final correct = '$val';
    return _choice(
      question:
          '다음 무리함수에 대하여\n'
          'f(x) = $formula\n'
          'f($x0) 의 값은?\n'
          '(아래 번호로 골라. 그래프는 오른쪽)',
      correct: correct,
      distractors: [
        '${val + 1}',
        '${val - 1}',
        '$q',
        '$a',
        '${a + q}',
        '없다',
      ],
      explanation:
          '【정의역 내부 함숫값】\n'
          '√($x0-$p) = √${k * k} = $k\n'
          'f($x0) = $a·$k + $q = $correct',
      extras: _graphSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'continuous',
        x0: x0.toDouble(),
      ),
    );
  }

  MathProblem _lim3Right({
    required int a,
    required int p,
    required int q,
  }) {
    final formula = _fmtSqrt(a, p, q);
    final correct = '$q';
    final lim = _limSym(_approach('x→$p+'));
    return _choice(
      question:
          '다음 무리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 는?\n'
          '(아래 번호로 골라. 그래프는 오른쪽)',
      correct: correct,
      distractors: ['없다', '∞', '-∞', '0', '$a', '${q + 1}'],
      explanation:
          '【시작점 우극한】\n'
          '정의역 x ≥ $p → 오른쪽에서만 접근\n'
          'x→$p+ 이면 √(x-$p)→0 → f→$q\n'
          '우극한 = $q = f($p)',
      extras: _graphSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'asymptote',
        side: '+',
      ),
    );
  }

  MathProblem _lim3Left({
    required int a,
    required int p,
    required int q,
  }) {
    final formula = _fmtSqrt(a, p, q);
    const correct = '없다';
    final lim = _limSym(_approach('x→$p-'));
    return _choice(
      question:
          '다음 무리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 는?\n'
          '(아래 번호로 골라. 그래프는 오른쪽)',
      correct: correct,
      distractors: ['$q', '0', '∞', '-∞', '$a'],
      explanation:
          '【시작점 좌극한】\n'
          'x < $p 에서 √(x-$p) 가 실수로 정의되지 않음\n'
          '→ 좌극한 없어\n'
          '※ 우극한은 $q',
      extras: _graphSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'asymptote',
        side: '-',
      ),
    );
  }

  MathProblem _lim3TwoSided({
    required int a,
    required int p,
    required int q,
  }) {
    final formula = _fmtSqrt(a, p, q);
    const correct = '없다';
    final lim = _limSym(_approach('x→$p'));
    return _choice(
      question:
          '다음 무리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 는? (좌·우 모두 고려)\n'
          '(아래 번호로 골라. 그래프는 오른쪽)',
      correct: correct,
      distractors: ['$q', '0', '∞', '-∞'],
      explanation:
          '【양측 극한】\n'
          '양측 극한 조건: 좌·우 극한 모두 존재하고 같아야 함\n'
          '· 우극한 = $q\n'
          '· 좌극한 = 없음\n'
          '→ $lim 없어\n'
          '※ f($p)=$q 이어도 양측 극한은 별개',
      extras: _graphSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'continuous',
        x0: p.toDouble(),
      ),
    );
  }

  MathProblem _lim3InteriorLimit({
    required int a,
    required int p,
    required int q,
  }) {
    final k = 1 + _random.nextInt(3);
    final x0 = p + k * k;
    final val = a * k + q;
    final formula = _fmtSqrt(a, p, q);
    final correct = '$val';
    final lim = _limSym(_approach('x→$x0'));
    return _choice(
      question:
          '다음 무리함수에 대하여\n'
          'f(x) = $formula\n'
          '$lim 는? (좌·우 모두 고려)\n'
          '(아래 번호로 골라. 그래프는 오른쪽)',
      correct: correct,
      distractors: [
        '${val + 1}',
        '${val - 1}',
        '$q',
        '없다',
        '∞',
      ],
      explanation:
          '【정의역 내부 양측 극한】\n'
          'x=$x0 > $p → 좌·우 모두 정의역 안, 연속\n'
          '$lim = f($x0) = $a·$k + $q = $correct',
      extras: _graphSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'continuous',
        x0: x0.toDouble(),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-04  연속함수 — f(a)=lim=좌=우
  // 일차 · 이차 · 사인 · 지수 · 로그
  // ══════════════════════════════════════════════════════════

  MathProblem _lim4At(int index) {
    // H-LIM-04는 다항·기본 연속함수만 다룬다. 삼각·지수·로그는 H-LIM-15
    // 또는 이후 심화 과정에서 출제한다.
    switch (index % 2) {
      case 0:
        return _lim4Linear(index);
      default:
        return _lim4Quadratic(index);
    }
  }

  /// 연속이면: lim = 좌 = 우 = f(a)
  String _contExpl({
    required String formula,
    required String aLabel,
    required String value,
    required String family,
  }) {
    return '【연속함수의 극한】\n'
        'f(x) = $formula 는 $family 함수로, 정의역에서 연속이야.\n\n'
        '연속이면 다음이 모두 같아.\n'
        '  lim_{x→$aLabel} f(x)\n'
        '  = lim_{x→$aLabel-} f(x)\n'
        '  = lim_{x→$aLabel+} f(x)\n'
        '  = f($aLabel)\n\n'
        '따라서 극한·좌극한·우극한은 함숫값만 구하면 돼.\n'
        'f($aLabel) = $value';
  }

  MathProblem _lim4Mc({
    required String question,
    required String correct,
    required List<String> distractors,
    required String explanation,
  }) {
    // 연속함수 문제는 그래프 없이 개념·계산 중심
    final opts = <String>{correct};
    for (final d in distractors) {
      if (d != correct) opts.add(d);
      if (opts.length >= 4) break;
    }
    final fillers = <String>['0', '1', '-1', '2', 'π', 'e', '없다', '∞'];
    for (final f in fillers) {
      if (opts.length >= 4) break;
      if (f != correct) opts.add(f);
    }
    var k = 1;
    while (opts.length < 4) {
      opts.add('${k + 3}');
      k++;
    }
    final four = opts.take(4).toList()..shuffle(_random);
    if (!four.contains(correct)) {
      four[0] = correct;
      four.shuffle(_random);
    }
    final buf = StringBuffer(question)
      ..writeln()
      ..writeln('(답: 번호만 1~4)');
    for (var i = 0; i < four.length; i++) {
      buf.writeln('${i + 1}. ${four[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '${four.indexOf(correct) + 1}',
      explanation: '정답: $correct\n$explanation',
      horizontalLayout: true,
      symbols: const ['√', '-'],
      multipleChoiceGridLayout: true,
    );
  }

  MathProblem _lim4Linear(int index) {
    final m = _pickNonZero(4);
    final b = _random.nextInt(7) - 3;
    final x0 = _random.nextInt(7) - 3;
    final val = m * x0 + b;
    final formula = b == 0
        ? (m == 1
            ? 'x'
            : m == -1
                ? '-x'
                : '${m}x')
        : (m == 1
            ? (b > 0 ? 'x+$b' : 'x$b')
            : m == -1
                ? (b > 0 ? '-x+$b' : '-x$b')
                : (b > 0 ? '${m}x+$b' : '${m}x$b'));
    final ask = index % 3; // 0 lim  1 f  2 left/right same
    final stem = switch (ask) {
      0 => '${_limSym('x→$x0')} 의 값은?',
      1 => 'f($x0) 의 값은?',
      _ =>
        '${_limSym('x→$x0-')} 와 ${_limSym('x→$x0+')} 의 공통 값은?',
    };
    return _lim4Mc(
      question: '함수 f(x) = $formula 에 대하여\n$stem',
      correct: '$val',
      distractors: [
        '${val + 1}',
        '${val - 1}',
        '$m',
        '$b',
        '${m + b}',
      ],
      explanation: _contExpl(
        formula: formula,
        aLabel: '$x0',
        value: '$val',
        family: '일차',
      ),
    );
  }

  MathProblem _lim4Quadratic(int index) {
    final a = _pickNonZero(2);
    final b = _random.nextInt(5) - 2;
    final c = _random.nextInt(5) - 2;
    final x0 = _random.nextInt(5) - 2;
    final val = a * x0 * x0 + b * x0 + c;
    final parts = <String>[];
    if (a == 1) {
      parts.add('x²');
    } else if (a == -1) {
      parts.add('-x²');
    } else {
      parts.add('${a}x²');
    }
    if (b != 0) {
      if (b == 1) {
        parts.add('+x');
      } else if (b == -1) {
        parts.add('-x');
      } else if (b > 0) {
        parts.add('+${b}x');
      } else {
        parts.add('${b}x');
      }
    }
    if (c != 0) {
      if (c > 0) {
        parts.add('+$c');
      } else {
        parts.add('$c');
      }
    }
    final formula = parts.join();
    final ask = index % 3;
    final stem = switch (ask) {
      0 => '${_limSym('x→$x0')} 의 값은?',
      1 => 'f($x0) 의 값은?',
      _ => '${_limSym('x→$x0+')} 의 값은?',
    };
    return _lim4Mc(
      question: '함수 f(x) = $formula 에 대하여\n$stem',
      correct: '$val',
      distractors: [
        '${val + 1}',
        '${val - 1}',
        '${a + b + c}',
        '$c',
        '${x0 * x0}',
      ],
      explanation: _contExpl(
        formula: formula,
        aLabel: '$x0',
        value: '$val = $a·($x0)² + $b·($x0) + $c',
        family: '이차',
      ),
    );
  }




  // ══════════════════════════════════════════════════════════
  // H-LIM-05  구간함수 — 그래프만 (식 미제시)
  //  구간 파편: [-2,-1], [-1,0], [0,1], [1,2], [2,3]
  //  문제: 극한값 / 극한+함숫값 / 극한값들의 합
  //  그래프: 오른쪽(정답란) 탭 · piece5
  // ══════════════════════════════════════════════════════════

  /// 고정 경계 x = -2,-1,0,1,2,3  ·  5개 직선 파편
  static const List<int> _piece5Xs = [-2, -1, 0, 1, 2, 3];

  MathProblem _lim5At(int index) {
    final g = _lim5BuildGraph(index);
    final kind = index % 8;
    return switch (kind) {
      0 => _lim5AskOneSide(g, fromRight: false),
      1 => _lim5AskOneSide(g, fromRight: true),
      2 => _lim5AskTwoSided(g),
      3 => _lim5AskLimPlusValue(g),
      4 => _lim5AskOneSideSum(g),
      5 => _lim5AskTwoPointSum(g),
      6 => _lim5AskExists(g),
      _ => _lim5AskValueVsLimit(g),
    };
  }

  /// yL[i], yR[i]: i번째 구간 [xs[i], xs[i+1]] 의 좌·우 끝 높이
  /// fc[i]: x=xs[i] 에서의 함숫값 (null=미정의)
  ({List<int> yL, List<int> yR, List<int?> fc}) _lim5BuildGraph(int index) {
    final yL = List<int>.generate(5, (_) => _random.nextInt(7) - 3); // -3..3
    final yR = List<int>.generate(5, (_) => _random.nextInt(7) - 3);
    final fc = List<int?>.filled(6, null);

    // 다양성: 인덱스에 따라 점프·연속·구멍을 섞음
    for (var i = 0; i < 6; i++) {
      final left = i == 0 ? null : yR[i - 1];
      final right = i == 5 ? null : yL[i];
      final roll = (index + i * 3) % 5;
      if (roll == 0 && left != null && right != null) {
        // 완전 연속: 좌=우=f
        final v = left;
        yR[i - 1] = v;
        yL[i] = v;
        fc[i] = v;
      } else if (roll == 1 && left != null && right != null) {
        // 점프 + f는 한쪽
        if (left == right) {
          yL[i] = (right + 2).clamp(-3, 3).toInt();
        }
        fc[i] = index.isEven ? left : yL[i];
      } else if (roll == 2) {
        // 구멍
        if (left != null && right != null && left != right) {
          yL[i] = left;
          yR[i - 1] = left;
        }
        fc[i] = null;
      } else if (roll == 3) {
        fc[i] = left ?? right;
      } else {
        // 고립값 (좌·우와 다른 f)
        final base = left ?? right ?? 0;
        var other = (base + 2).clamp(-3, 3).toInt();
        if (other == left || other == right) {
          other = (base - 2).clamp(-3, 3).toInt();
        }
        fc[i] = other;
      }
    }

    // 내부 경계 중 최소 1곳은 점프 보장
    var hasJump = false;
    for (var i = 1; i <= 4; i++) {
      if (yR[i - 1] != yL[i]) {
        hasJump = true;
        break;
      }
    }
    if (!hasJump) {
      yL[2] = (yR[1] + 2).clamp(-3, 3).toInt();
      if (yL[2] == yR[1]) yL[2] = (yR[1] - 2).clamp(-3, 3).toInt();
    }
    // 최소 1곳 구멍 또는 고립점
    if (fc.every((v) => v != null)) {
      fc[1 + (index % 4)] = null;
    }

    return (yL: yL, yR: yR, fc: fc);
  }

  int _lim5LeftAt(({List<int> yL, List<int> yR, List<int?> fc}) g, int bi) {
    // bi: 0..5 (x 인덱스). 좌극한은 bi>=1
    return g.yR[bi - 1];
  }

  int _lim5RightAt(({List<int> yL, List<int> yR, List<int?> fc}) g, int bi) {
    return g.yL[bi];
  }

  int? _lim5TwoAt(({List<int> yL, List<int> yR, List<int?> fc}) g, int bi) {
    if (bi <= 0 || bi >= 5) return null;
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    return L == R ? L : null;
  }

  GeometryDiagramExtras _graphPiece5({
    required List<int> yL,
    required List<int> yR,
    required List<int?> fc,
    String highlight = '',
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        'piece5',
        highlight,
      ],
      markedSides: [
        'piece5',
        for (var i = 0; i < 5; i++) ...['${yL[i]}', '${yR[i]}'],
        for (final v in fc) v == null ? 'none' : '$v',
      ],
    );
  }

  String _lim5Stem(String body) =>
      '오른쪽 그래프의 함수 y=f(x) 에 대하여\n$body';

  /// 내부 경계 인덱스 1..4 (x = -1,0,1,2)
  int _lim5PickInteriorBi() => 1 + _random.nextInt(4);

  MathProblem _lim5AskOneSide(
    ({List<int> yL, List<int> yR, List<int?> fc}) g, {
    required bool fromRight,
  }) {
    final bi = _lim5PickInteriorBi();
    final x = _piece5Xs[bi];
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    final correct = '${fromRight ? R : L}';
    final other = '${fromRight ? L : R}';
    final fc = g.fc[bi];
    final arrow = fromRight ? 'x→$x+' : 'x→$x-';
    final sideKo = fromRight ? '우' : '좌';
    return _choice(
      question: _lim5Stem('${_limSym(arrow)} 의 값은?'),
      correct: correct,
      distractors: [
        other,
        if (fc != null) '$fc',
        '${int.parse(correct) + 1}',
        '${int.parse(correct) - 1}',
        '없다',
        '0',
      ],
      explanation:
          '【그래프 · ${sideKo}극한】\n'
          'x=$x 의 ${fromRight ? '오른쪽' : '왼쪽'} 파편 끝점 높이를 읽어.\n'
          '(열린 원 ○ 의 y좌표)\n\n'
          '→ ${_limSym(arrow)} = $correct\n\n'
          '※ 채운 점 ● = f($x) 는 극한과 별개\n'
          '  f($x)=${fc == null ? '없음(구멍)' : '$fc'}',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: fromRight ? '$x+' : '$x-',
      ),
    );
  }

  MathProblem _lim5AskTwoSided(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    final bi = _lim5PickInteriorBi();
    final x = _piece5Xs[bi];
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    final same = L == R;
    final correct = same ? '$L' : '없다';
    final fc = g.fc[bi];
    return _choice(
      question: _lim5Stem(
        '${_limSym('x→$x')} 의 값은? (좌·우 모두 고려)',
      ),
      correct: correct,
      distractors: [
        '$L',
        '$R',
        if (fc != null) '$fc',
        '${L + R}',
        '없다',
        '0',
      ],
      explanation:
          '【그래프 · 양측 극한】\n'
          '· 좌극한: x=$x 왼쪽 끝 높이 = $L\n'
          '· 우극한: x=$x 오른쪽 끝 높이 = $R\n'
          '${same ? '좌=우 이므로 lim = $L' : '좌≠우 (점프) → 양측 극한 없어'}\n\n'
          '※ f($x)=${fc == null ? '없음' : '$fc'} 은 극한 존재와 무관\n'
          '  (구멍이 있어도 좌=우이면 극한은 존재)',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: '$x',
      ),
    );
  }

  /// lim + f(a)  — 양측이 있으면 양측, 없으면 좌극한+f
  MathProblem _lim5AskLimPlusValue(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    final bi = _lim5PickInteriorBi();
    final x = _piece5Xs[bi];
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    final two = _lim5TwoAt(g, bi);
    final f = g.fc[bi];

    // f 미정의면 합 없음
    if (f == null) {
      final useLeft = _random.nextBool();
      final limPart = useLeft ? L : R;
      final arrow = useLeft ? 'x→$x-' : 'x→$x+';
      return _choice(
        question: _lim5Stem(
          '${_limOf(arrow, 'f(x)')} + f($x) 의 값은?',
        ),
        correct: '없다',
        distractors: [
          '$limPart',
          '${limPart + L}',
          '${limPart + R}',
          '0',
          '$L',
          '$R',
        ],
        explanation:
            '【극한 + 함숫값】\n'
            '${_limOf(arrow, 'f(x)')} = $limPart  (그래프 끝 높이)\n'
            '그러나 f($x) 가 정의되지 않음 (구멍 ● 없음)\n'
            '→ 합은 없어',
        extras: _graphPiece5(
          yL: g.yL,
          yR: g.yR,
          fc: g.fc,
          highlight: useLeft ? '$x-' : '$x+',
        ),
      );
    }

    if (two != null) {
      final sum = two + f;
      return _choice(
        question: _lim5Stem(
          '${_limSym('x→$x')} + f($x) 의 값은?',
        ),
        correct: '$sum',
        distractors: [
          '$two',
          '$f',
          '${two - f}',
          '${L + R}',
          '없다',
          '0',
        ],
        explanation:
            '【극한 + 함숫값】\n'
            '· lim_{x→$x} f(x) = $two  (좌=우=$two)\n'
            '· f($x) = $f  (채운 점)\n'
            '→ 합 = $two + $f = $sum\n\n'
            '※ 극한과 함숫값은 다를 수 있음',
        extras: _graphPiece5(
          yL: g.yL,
          yR: g.yR,
          fc: g.fc,
          highlight: '$x',
        ),
      );
    }

    // 점프: 좌극한 + f(a)
    final sum = L + f;
    return _choice(
      question: _lim5Stem(
        '${_limOf('x→$x-', 'f(x)')} + f($x) 의 값은?',
      ),
      correct: '$sum',
      distractors: [
        '${R + f}',
        '$L',
        '$f',
        '${L + R}',
        '없다',
        '0',
      ],
      explanation:
          '【좌극한 + 함숫값】\n'
          '양측 극한은 좌($L)≠우($R) 이라 없음\n'
          '대신 묻는 것은 좌극한 + f($x)\n'
          '· lim_{x→$x-} = $L\n'
          '· f($x) = $f\n'
          '→ $L + $f = $sum',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: '$x-',
      ),
    );
  }

  /// lim_{a-} + lim_{a+}
  MathProblem _lim5AskOneSideSum(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    final bi = _lim5PickInteriorBi();
    final x = _piece5Xs[bi];
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    final sum = L + R;
    final fc = g.fc[bi];
    return _choice(
      question: _lim5Stem(
        '${_limOf('x→$x-', 'f(x)')} + ${_limOf('x→$x+', 'f(x)')} 의 값은?',
      ),
      correct: '$sum',
      distractors: [
        '$L',
        '$R',
        if (fc != null) '$fc',
        '${L - R}',
        L == R ? '${L + (fc ?? 0)}' : '$L',
        '없다',
        '0',
      ],
      explanation:
          '【좌극한 + 우극한】\n'
          '· lim_{x→$x-} f(x) = $L  (왼쪽 끝 높이)\n'
          '· lim_{x→$x+} f(x) = $R  (오른쪽 끝 높이)\n'
          '→ 합 = $L + $R = $sum\n\n'
          '※ 양측 극한 존재 여부와 무관하게\n'
          '  한쪽 극한끼리는 각각 읽어 더할 수 있음\n'
          '  f($x)=${fc == null ? '없음' : '$fc'}',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: '$x±',
      ),
    );
  }

  /// 서로 다른 두 점의 (존재하는) 극한 합
  MathProblem _lim5AskTwoPointSum(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    // 내부 두 점 선택
    var bi1 = 1 + _random.nextInt(4);
    var bi2 = 1 + _random.nextInt(4);
    if (bi2 == bi1) bi2 = bi1 == 4 ? 1 : bi1 + 1;
    if (bi1 > bi2) {
      final t = bi1;
      bi1 = bi2;
      bi2 = t;
    }
    final x1 = _piece5Xs[bi1];
    final x2 = _piece5Xs[bi2];

    // 각각 양측이 있으면 양측, 없으면 좌극한 사용
    final t1 = _lim5TwoAt(g, bi1);
    final t2 = _lim5TwoAt(g, bi2);
    final v1 = t1 ?? _lim5LeftAt(g, bi1);
    final v2 = t2 ?? _lim5LeftAt(g, bi2);
    final expr1 = t1 != null
        ? _limSym('x→$x1')
        : _limOf('x→$x1-', 'f(x)');
    final expr2 = t2 != null
        ? _limSym('x→$x2')
        : _limOf('x→$x2-', 'f(x)');
    final sum = v1 + v2;

    return _choice(
      question: _lim5Stem('$expr1 + $expr2 의 값은?'),
      correct: '$sum',
      distractors: [
        '$v1',
        '$v2',
        '${v1 - v2}',
        '${_lim5RightAt(g, bi1) + _lim5RightAt(g, bi2)}',
        '없다',
        '0',
      ],
      explanation:
          '【두 점의 극한 합】\n'
          '· $expr1 = $v1\n'
          '· $expr2 = $v2\n'
          '→ 합 = $v1 + $v2 = $sum\n\n'
          '각 점에서 그래프 끝 높이를 읽은 뒤 더해.',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: '$x1,$x2',
      ),
    );
  }

  /// 좌≠우 → 극한 없음
  MathProblem _lim5AskExists(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    var bi = _lim5PickInteriorBi();
    for (var k = 1; k <= 4; k++) {
      if (_lim5LeftAt(g, k) != _lim5RightAt(g, k)) {
        bi = k;
        break;
      }
    }
    final x = _piece5Xs[bi];
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    final same = L == R;
    final fc = g.fc[bi];
    final correct = same ? '있다' : '없다';
    return _choice(
      question: _lim5Stem(
        '${_limSym('x→$x')} 가 존재하는가? (좌·우 비교)',
      ),
      correct: correct,
      distractors: [
        same ? '없다' : '있다',
        '$L',
        '$R',
        if (fc != null) '$fc',
        '∞',
        '0',
      ],
      explanation:
          '【극한 존재 · 좌≠우】\n'
          '· 좌극한 = $L\n'
          '· 우극한 = $R\n'
          '${same ? '좌=우 → 극한 있어 (값 $L)' : '좌≠우 (점프) → 극한 없어'}\n'
          '※ f($x)=${fc == null ? '없음' : '$fc'} 은 존재 여부와 별개',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: '$x',
      ),
    );
  }

  /// 함숫값 vs 극한 vs 연속
  MathProblem _lim5AskValueVsLimit(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    final bi = _lim5PickInteriorBi();
    final x = _piece5Xs[bi];
    final L = _lim5LeftAt(g, bi);
    final R = _lim5RightAt(g, bi);
    final fc = g.fc[bi];
    late String correct;
    late String expl;
    if (L != R) {
      correct = '극한 없음 (좌≠우)';
      expl =
          '좌=$L, 우=$R → 양측 극한 없음.\n'
          '함숫값 f($x)=${fc == null ? '없음' : '$fc'} 이 있어도 극한과는 별개.\n'
          '극한이 없으면 그 점에서 연속도 아님.';
    } else if (fc == null || fc != L) {
      correct = '극한은 있고 연속은 아님';
      expl =
          '좌=우=$L 이므로 lim = $L.\n'
          'f($x)=${fc == null ? '없음(구멍)' : '$fc ≠ $L'}.\n'
          '극한 ≠ 함숫값(또는 미정의) → 연속 아님.';
    } else {
      correct = '극한=함숫값 (이어짐)';
      expl =
          '좌=우=f($x)=$L.\n'
          '그래프가 x=$x 에서 이어져 보임 (극한=함숫값).';
    }
    return _choice(
      question: _lim5Stem(
        '${_limSym('x→$x')} 와 f($x) 에 대한 설명으로 옳은 것은?',
      ),
      correct: correct,
      distractors: [
        '극한 없음 (좌≠우)',
        '극한은 있고 연속은 아님',
        '극한=함숫값 (이어짐)',
        '함숫값이 곧 극한 (항상)',
        '좌극한만 있으면 연속',
      ],
      explanation: '【함숫값 · 극한 · 연속】\n$expl',
      extras: _graphPiece5(
        yL: g.yL,
        yR: g.yR,
        fc: g.fc,
        highlight: '$x',
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-06  합성함수  lim f(g(x)), lim g(f(x))
  // f, g 각각 구간 일차식 — 이중 그래프로 읽기
  // ══════════════════════════════════════════════════════════

  MathProblem _lim6At(int index) {
    // x→a 에서 안쪽 함수 극한 = L
    final a = _random.nextInt(5) - 2; // -2..2
    var L = _random.nextInt(5) - 2;
    if (L == a && _random.nextBool()) {
      L = (L + 1).clamp(-2, 2);
    }

    // g: x=a 에서 좌=우=L (안쪽 극한 존재)
    final m1g = _pickNonZero(2);
    final m2g = _pickNonZero(2);
    final b1g = L - m1g * a;
    final b2g = L - m2g * a;
    final gAtA = switch (index % 4) {
      0 => L,
      1 => null, // 구멍
      2 => L + (_random.nextBool() ? 1 : -1),
      _ => L,
    };

    // f: 경계 x=L
    final m1f = _pickNonZero(2);
    final m2f = _pickNonZero(2);
    final kind = index % 6;
    // 0 f(g) 연속  1 f(g) 구멍  2 f(g) 점프(없다)
    // 3 g(f) 연속  4 안쪽 lim g  5 바깥 lim f at L

    if (kind == 4) {
      // 안쪽 읽기: lim g(x) as x→a
      return _lim6InnerG(
        a: a,
        L: L,
        m1g: m1g,
        b1g: b1g,
        m2g: m2g,
        b2g: b2g,
        gAtA: gAtA,
        m1f: m1f,
        m2f: m2f,
      );
    }
    if (kind == 5) {
      // 바깥 f 읽기: lim f(x) as x→L (연속 또는 점프)
      return _lim6OuterF(
        a: a,
        L: L,
        m1g: m1g,
        b1g: b1g,
        m2g: m2g,
        b2g: b2g,
        gAtA: gAtA,
        m1f: m1f,
        m2f: m2f,
        index: index,
      );
    }
    if (kind == 3) {
      return _lim6CompositeGf(
        a: a,
        m1f: m1f,
        m2f: m2f,
        index: index,
      );
    }
    // kind 0,1,2 → f(g(x))
    return _lim6CompositeFg(
      a: a,
      L: L,
      m1g: m1g,
      b1g: b1g,
      m2g: m2g,
      b2g: b2g,
      gAtA: gAtA,
      m1f: m1f,
      m2f: m2f,
      kind: kind,
    );
  }

  GeometryDiagramExtras _graphComp2({
    required int m1f,
    required int b1f,
    required int m2f,
    required int b2f,
    required int cf,
    required int? fAtC,
    required int m1g,
    required int b1g,
    required int m2g,
    required int b2g,
    required int cg,
    required int? gAtC,
    required String order,
    required String approach,
    String highlight = 'comp',
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [order, approach, highlight],
      markedSides: [
        'comp2',
        '$m1f',
        '$b1f',
        '$m2f',
        '$b2f',
        '$cf',
        fAtC == null ? 'none' : '$fAtC',
        '$m1g',
        '$b1g',
        '$m2g',
        '$b2g',
        '$cg',
        gAtC == null ? 'none' : '$gAtC',
      ],
    );
  }

  /// lim f(g(x)) as x→a
  MathProblem _lim6CompositeFg({
    required int a,
    required int L,
    required int m1g,
    required int b1g,
    required int m2g,
    required int b2g,
    required int? gAtA,
    required int m1f,
    required int m2f,
    required int kind, // 0 cont  1 hole  2 jump
  }) {
    late int b1f, b2f;
    late int? fAtL;
    late String correct;
    late String story;

    if (kind == 2) {
      // 점프: 좌≠우
      final leftM = _random.nextInt(5) - 2;
      var rightM = leftM + (_random.nextBool() ? 1 : -1);
      if (rightM == leftM) rightM = leftM + 2;
      b1f = leftM - m1f * L;
      b2f = rightM - m2f * L;
      fAtL = leftM; // 함숫값은 한쪽
      correct = '없다';
      story =
          '【합성 lim f(g(x)) — 점프】\n'
          '① ${_limOf('x→$a', 'g(x)')} = $L  (g 그래프, 좌=우)\n'
          '② f 그래프에서 x=$L 근처:\n'
          '   좌극한 = $leftM , 우극한 = $rightM (다름)\n'
          '③ g가 $L 로 양쪽에서 다가가므로\n'
          '   f도 양쪽 값을 모두 쓰게 됨 → 극한 없음\n'
          '→ ${_limOf('x→$a', 'f(g(x))')} = 없다\n\n'
          '※ 함숫값 f($L)=${fAtL} 과 별개';
    } else {
      // 연속 또는 구멍: 좌=우=M
      final M = _random.nextInt(5) - 2;
      b1f = M - m1f * L;
      b2f = M - m2f * L;
      if (kind == 1) {
        fAtL = null; // 구멍
        story =
            '【합성 lim f(g(x)) — 구멍】\n'
            '① ${_limOf('x→$a', 'g(x)')} = $L\n'
            '② f 그래프: x=$L 에 구멍, 그러나\n'
            '   좌=우=$M → lim f = $M\n'
            '③ 합성 극한 = 바깥 함수의 극한\n'
            '→ ${_limOf('x→$a', 'f(g(x))')} = $M\n\n'
            '※ f($L) 이 없어도 극한은 있을 수 있음';
      } else {
        fAtL = M;
        story =
            '【합성 lim f(g(x)) — 연속】\n'
            '① ${_limOf('x→$a', 'g(x)')} = $L  (안쪽)\n'
            '② f 가 x=$L 에서 연속 → lim f = f($L) = $M\n'
            '③ 따라서\n'
            '→ ${_limOf('x→$a', 'f(g(x))')} = $M\n\n'
            '한 줄: lim f(g) = f( lim g )  (f 연속일 때)';
      }
      correct = '$M';
    }

    final extras = _graphComp2(
      m1f: m1f,
      b1f: b1f,
      m2f: m2f,
      b2f: b2f,
      cf: L,
      fAtC: fAtL,
      m1g: m1g,
      b1g: b1g,
      m2g: m2g,
      b2g: b2g,
      cg: a,
      gAtC: gAtA,
      order: 'f(g)',
      approach: '$a',
      highlight: 'comp',
    );

    final leftM = m1f * L + b1f;
    final rightM = m2f * L + b2f;
    return _choice(
      question:
          '다음 그래프는 y=f(x), y=g(x) 이야.\n'
          '${_limOf('x→$a', 'f(g(x))')} 의 값은?',
      correct: correct,
      distractors: [
        '$L',
        '$leftM',
        '$rightM',
        if (fAtL != null) '$fAtL',
        if (gAtA != null) '$gAtA',
        '없다',
        '${leftM + 1}',
        '0',
      ],
      explanation: story,
      extras: extras,
    );
  }

  /// lim g(f(x)) as x→a  (f 안쪽 극한 = K, 그다음 g)
  MathProblem _lim6CompositeGf({
    required int a,
    required int m1f,
    required int m2f,
    required int index,
  }) {
    // f: x→a 에서 좌=우=K
    final K = _random.nextInt(5) - 2;
    final b1f = K - m1f * a;
    final b2f = K - m2f * a;
    final fAtA = index.isEven ? K : null;

    // g: 경계 x=K 에서 연속 값 M
    final M = _random.nextInt(5) - 2;
    // rebuild g so left=right=M at K
    final m1g2 = _pickNonZero(2);
    final m2g2 = _pickNonZero(2);
    final b1g2 = M - m1g2 * K;
    final b2g2 = M - m2g2 * K;
    final gAtK = index % 3 == 0 ? null : M;

    final extras = _graphComp2(
      m1f: m1f,
      b1f: b1f,
      m2f: m2f,
      b2f: b2f,
      cf: a,
      fAtC: fAtA,
      m1g: m1g2,
      b1g: b1g2,
      m2g: m2g2,
      b2g: b2g2,
      cg: K,
      gAtC: gAtK,
      order: 'g(f)',
      approach: '$a',
      highlight: 'comp',
    );

    return _choice(
      question:
          '다음 그래프는 y=f(x), y=g(x) 이야.\n'
          '${_limOf('x→$a', 'g(f(x))')} 의 값은?',
      correct: '$M',
      distractors: [
        '$K',
        '$a',
        if (fAtA != null) '$fAtA',
        if (gAtK != null) '$gAtK',
        '${M + 1}',
        '${M - 1}',
        '없다',
        '0',
      ],
      explanation:
          '【합성 lim g(f(x))】\n'
          '① ${_limOf('x→$a', 'f(x)')} = $K  (f 그래프)\n'
          '② g 그래프에서 x=$K 근처 좌=우=$M\n'
          '③ → ${_limOf('x→$a', 'g(f(x))')} = $M\n\n'
          '순서: 안쪽 f 먼저 → 그 극한값을 바깥 g에 대입',
      extras: extras,
    );
  }

  MathProblem _lim6InnerG({
    required int a,
    required int L,
    required int m1g,
    required int b1g,
    required int m2g,
    required int b2g,
    required int? gAtA,
    required int m1f,
    required int m2f,
  }) {
    // f 장식용 (연속)
    final M = _random.nextInt(5) - 2;
    final b1f = M - m1f * L;
    final b2f = M - m2f * L;

    return _choice(
      question:
          '다음 그래프는 y=f(x), y=g(x) 이야.\n'
          '합성 준비: ${_limOf('x→$a', 'g(x)')} 의 값은?',
      correct: '$L',
      distractors: [
        if (gAtA != null) '$gAtA',
        '$a',
        '$M',
        '${L + 1}',
        '${L - 1}',
        '없다',
        '0',
      ],
      explanation:
          '【안쪽 함수 읽기】\n'
          'g 그래프(오른쪽)에서 x=$a 근처\n'
          '좌 끝 높이 = 우 끝 높이 = $L\n'
          '→ ${_limOf('x→$a', 'g(x)')} = $L\n\n'
          '※ g($a)=${gAtA == null ? "정의 안 함" : "$gAtA"} 과 다를 수 있음\n'
          '합성 lim f(g(x)) 를 구하려면 이 값이 먼저 필요해.',
      extras: _graphComp2(
        m1f: m1f,
        b1f: b1f,
        m2f: m2f,
        b2f: b2f,
        cf: L,
        fAtC: M,
        m1g: m1g,
        b1g: b1g,
        m2g: m2g,
        b2g: b2g,
        cg: a,
        gAtC: gAtA,
        order: 'f(g)',
        approach: '$a',
        highlight: 'inner',
      ),
    );
  }

  MathProblem _lim6OuterF({
    required int a,
    required int L,
    required int m1g,
    required int b1g,
    required int m2g,
    required int b2g,
    required int? gAtA,
    required int m1f,
    required int m2f,
    required int index,
  }) {
    final jump = index.isOdd;
    late int b1f, b2f;
    late int? fAtL;
    late String correct;
    late String expl;

    if (jump) {
      final leftM = _random.nextInt(5) - 2;
      final rightM = leftM + 2;
      b1f = leftM - m1f * L;
      b2f = rightM - m2f * L;
      fAtL = leftM;
      correct = '없다';
      expl =
          '【바깥 함수 읽기 — 점프】\n'
          'f 그래프에서 x=$L 근처\n'
          '좌=$leftM , 우=$rightM → 양측 극한 없음\n'
          '→ ${_limOf('x→$L', 'f(x)')} = 없다\n\n'
          '합성에서 g→$L 이면 f(g) 도 없을 수 있어.';
    } else {
      final M = _random.nextInt(5) - 2;
      b1f = M - m1f * L;
      b2f = M - m2f * L;
      fAtL = index % 4 == 0 ? null : M;
      correct = '$M';
      expl =
          '【바깥 함수 읽기】\n'
          'f 그래프에서 x=$L 근처 좌=우=$M\n'
          '→ ${_limOf('x→$L', 'f(x)')} = $M\n'
          '(f($L)=${fAtL == null ? "없음" : "$fAtL"})\n\n'
          'lim g = $L 이면 lim f(g) = $M';
    }

    return _choice(
      question:
          '다음 그래프는 y=f(x), y=g(x) 이야.\n'
          '합성 준비: ${_limOf('x→$L', 'f(x)')} 의 값은?',
      correct: correct,
      distractors: [
        '$L',
        '$a',
        if (fAtL != null) '$fAtL',
        '${m1f * L + b1f}',
        '${m2f * L + b2f}',
        '없다',
        '0',
      ],
      explanation: expl,
      extras: _graphComp2(
        m1f: m1f,
        b1f: b1f,
        m2f: m2f,
        b2f: b2f,
        cf: L,
        fAtC: fAtL,
        m1g: m1g,
        b1g: b1g,
        m2g: m2g,
        b2g: b2g,
        cg: a,
        gAtC: gAtA,
        order: 'f(g)',
        approach: '$a',
        highlight: 'outer',
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-07  f(g(x)) · g = 유리 / 이차(꼭짓점) / 무리
  // 바깥 f 는 연속 일차 f(t)=mt+b → lim f(g)=f(lim g)
  // ══════════════════════════════════════════════════════════

  MathProblem _lim7At(int index) {
    final family = index % 3; // 0 유리  1 이차  2 무리
    final m = _pickNonZero(2); // 바깥 f 기울기
    final b = _random.nextInt(5) - 2;
    final sub = (index ~/ 3) % 3; // 하위 유형
    return switch (family) {
      0 => _lim7RationalG(m: m, b: b, sub: sub, index: index),
      1 => _lim7QuadG(m: m, b: b, sub: sub, index: index),
      _ => _lim7RadicalG(m: m, b: b, sub: sub, index: index),
    };
  }

  GeometryDiagramExtras _graphGAqp({
    required int a,
    required int p,
    required int q,
    required String mode,
    String? side,
    double? x0,
    required String fLabel,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        'g=${_fmtAqp(a, p, q)}',
        mode,
        if (side != null) side,
        if (x0 != null) _fmtNum(x0),
        'f(t)=$fLabel',
      ],
      markedSides: ['aqp', '$a', '$p', '$q'],
    );
  }

  GeometryDiagramExtras _graphGQuad({
    required int A,
    required int h,
    required int k,
    required String mode,
    String? x0,
    required String fLabel,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        'g=${_fmtQuad(A, h, k)}',
        mode,
        if (x0 != null) x0,
        'f(t)=$fLabel',
      ],
      markedSides: ['quad', '$A', '$h', '$k'],
    );
  }

  GeometryDiagramExtras _graphGSqrt({
    required int a,
    required int p,
    required int q,
    required String mode,
    String? side,
    double? x0,
    required String fLabel,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        'g=${_fmtSqrt(a, p, q)}',
        mode,
        if (side != null) side,
        if (x0 != null) _fmtNum(x0),
        'f(t)=$fLabel',
      ],
      markedSides: ['sqrt', '$a', '$p', '$q'],
    );
  }

  /// g(x)=a/(x−p)+q
  MathProblem _lim7RationalG({
    required int m,
    required int b,
    required int sub,
    required int index,
  }) {
    final a = _pickNonZero(3);
    final p = _random.nextInt(5) - 2;
    final q = _random.nextInt(5) - 2;
    final fLab = _fmtOuterF(m, b);
    final gLab = _fmtAqp(a, p, q);

    if (sub == 0) {
      // x→∞ : lim g = q → lim f(g)=f(q)
      final L = q;
      final ans = _evalOuterF(m, b, L);
      final toPlus = index.isEven;
      final arrow = toPlus ? 'x→∞' : 'x→−∞';
      return _choice(
        question:
            'f(t)=$fLab ,  g(x)=$gLab\n'
            '${_limOf(arrow, 'f(g(x))')} 의 값은?',
        correct: '$ans',
        distractors: [
          '$L',
          '${_evalOuterF(m, b, L + 1)}',
          '${_evalOuterF(m, b, a)}',
          '$q',
          '$a',
          '∞',
          '없다',
        ],
        explanation:
            '【합성 · 유리 g · ±∞】\n'
            'g(x)=$gLab\n'
            '· 수평점근선 y=$q\n'
            '· ${_limOf(arrow, 'g(x)')} = $q\n'
            '· f 연속 → ${_limOf(arrow, 'f(g(x))')} = f($q)\n'
            '  f($q) = $m·$q ${b >= 0 ? '+ $b' : '- ${-b}'} = $ans\n\n'
            '공식: lim f(g) = f( lim g )',
        extras: _graphGAqp(
          a: a,
          p: p,
          q: q,
          mode: 'infinity',
          side: toPlus ? '+' : '-',
          fLabel: fLab,
        ),
      );
    }

    if (sub == 1) {
      // 연속점 x→c (c≠p), g(c) 정수
      final d = _pickNonZero(3); // c-p
      final c = p + d;
      // a/d 가 정수가 되도록 a 를 d의 배수로 재설정
      final k = _pickNonZero(2);
      final aa = k * d; // a/d = k
      final L = k + q; // g(c)
      final ans = _evalOuterF(m, b, L);
      final gLab2 = _fmtAqp(aa, p, q);
      return _choice(
        question:
            'f(t)=$fLab ,  g(x)=$gLab2\n'
            '${_limOf('x→$c', 'f(g(x))')} 의 값은?',
        correct: '$ans',
        distractors: [
          '$L',
          '${_evalOuterF(m, b, q)}',
          '${_evalOuterF(m, b, c)}',
          '$q',
          '$c',
          '∞',
          '없다',
        ],
        explanation:
            '【합성 · 유리 g · 연속점】\n'
            'x=$c ≠ 점근선 x=$p → g 연속\n'
            'g($c) = $aa/($c-$p) + $q = $k + $q = $L\n'
            'f 연속 → lim f(g) = f(g($c)) = f($L) = $ans',
        extras: _graphGAqp(
          a: aa,
          p: p,
          q: q,
          mode: 'continuous',
          x0: c.toDouble(),
          fLabel: fLab,
        ),
      );
    }

    // sub==2: 안쪽만 묻거나, x→p 근처 합성은 ∞ 처리
    // 우극한 g→±∞ 이면 f(g)도 보통 ±∞ (일차 f의 경우)
    final fromRight = index.isEven;
    final arrow = fromRight ? 'x→$p+' : 'x→$p-';
    // a/(x-p): x→p+ → a 부호 쪽 ∞
    final gGoesPos = fromRight ? a > 0 : a < 0;
    // f(t)=mt+b as t→±∞ : sign of m * sign of t
    final fGoesPos = gGoesPos ? m > 0 : m < 0;
    final correct = fGoesPos ? '∞' : '-∞';
    final gInf = gGoesPos ? '∞' : '-∞';
    return _choice(
      question:
          'f(t)=$fLab ,  g(x)=$gLab\n'
          '${_limOf(arrow, 'f(g(x))')} 의 값은?',
      correct: correct,
      distractors: [
        gInf,
        gGoesPos ? '-∞' : '∞',
        '$q',
        '${_evalOuterF(m, b, q)}',
        '없다',
        '0',
      ],
      explanation:
          '【합성 · 유리 g · 수직점근선】\n'
          'g(x)=$gLab\n'
          '· ${_limOf(arrow, 'g(x)')} = $gInf\n'
          '· f(t)=$fLab 는 일차(연속, 끝에서 ±∞)\n'
          '· t→$gInf 이면 f(t)→$correct\n'
          '→ ${_limOf(arrow, 'f(g(x))')} = $correct',
      extras: _graphGAqp(
        a: a,
        p: p,
        q: q,
        mode: 'asymptote',
        side: fromRight ? '+' : '-',
        fLabel: fLab,
      ),
    );
  }

  /// g(x)=A(x−h)²+k  꼭짓점 (h,k)
  MathProblem _lim7QuadG({
    required int m,
    required int b,
    required int sub,
    required int index,
  }) {
    final A = _pickNonZero(2);
    final h = _random.nextInt(5) - 2;
    final k = _random.nextInt(5) - 2;
    final fLab = _fmtOuterF(m, b);
    final gLab = _fmtQuad(A, h, k);

    if (sub == 0) {
      // 꼭짓점 x→h : lim g = k
      final ans = _evalOuterF(m, b, k);
      return _choice(
        question:
            'f(t)=$fLab ,  g(x)=$gLab\n'
            '꼭짓점을 이용하여 ${_limOf('x→$h', 'f(g(x))')} 의 값은?',
        correct: '$ans',
        distractors: [
          '$k',
          '$h',
          '${_evalOuterF(m, b, h)}',
          '${_evalOuterF(m, b, k + A)}',
          '${A + k}',
          '없다',
          '0',
        ],
        explanation:
            '【합성 · 이차 g · 꼭짓점】\n'
            'g(x)=$gLab\n'
            '· 꼭짓점: ($h, $k)\n'
            '· ${_limOf('x→$h', 'g(x)')} = $k  (꼭짓점 y좌표)\n'
            '· f 연속 → lim f(g) = f($k) = $ans\n\n'
            '※ (x−h)² → 0 이므로 g → k',
        extras: _graphGQuad(
          A: A,
          h: h,
          k: k,
          mode: 'continuous',
          x0: '$h',
          fLabel: fLab,
        ),
      );
    }

    if (sub == 1) {
      // 꼭짓점 옆 x→h+d
      final d = index.isEven ? 1 : 2;
      final x0 = h + d;
      final gVal = A * d * d + k;
      final ans = _evalOuterF(m, b, gVal);
      return _choice(
        question:
            'f(t)=$fLab ,  g(x)=$gLab\n'
            '${_limOf('x→$x0', 'f(g(x))')} 의 값은?',
        correct: '$ans',
        distractors: [
          '$gVal',
          '$k',
          '${_evalOuterF(m, b, k)}',
          '${_evalOuterF(m, b, x0)}',
          '${A + k}',
          '없다',
          '0',
        ],
        explanation:
            '【합성 · 이차 g · 일반 점】\n'
            'g 는 모든 실수에서 연속 (다항)\n'
            'g($x0) = $A($x0-$h)² + $k = $A·${d * d} + $k = $gVal\n'
            '→ lim f(g) = f($gVal) = $ans\n\n'
            '비교: 꼭짓점 극한은 f($k)=${_evalOuterF(m, b, k)}',
        extras: _graphGQuad(
          A: A,
          h: h,
          k: k,
          mode: 'continuous',
          x0: '$x0',
          fLabel: fLab,
        ),
      );
    }

    // sub==2: 안쪽 lim g at vertex only (준비)
    return _choice(
      question:
          'f(t)=$fLab ,  g(x)=$gLab\n'
          '합성 준비: 꼭짓점을 이용하여 ${_limOf('x→$h', 'g(x)')} 의 값은?',
      correct: '$k',
      distractors: [
        '$h',
        '${A + k}',
        '${_evalOuterF(m, b, k)}',
        '$A',
        '0',
        '없다',
        '${-k}',
      ],
      explanation:
          '【이차 · 꼭짓점 y좌표 = 극한】\n'
          'g(x)=$gLab = $A(x-$h)² + $k\n'
          'x→$h 이면 (x-$h)²→0\n'
          '→ ${_limOf('x→$h', 'g(x)')} = $k\n\n'
          '이어서 lim f(g) = f($k) = ${_evalOuterF(m, b, k)}',
      extras: _graphGQuad(
        A: A,
        h: h,
        k: k,
        mode: 'continuous',
        x0: '$h',
        fLabel: fLab,
      ),
    );
  }

  /// g(x)=a√(x−p)+q
  MathProblem _lim7RadicalG({
    required int m,
    required int b,
    required int sub,
    required int index,
  }) {
    final a = _pickNonZero(2);
    final p = _random.nextInt(4) - 1; // -1..2
    final q = _random.nextInt(5) - 2;
    final fLab = _fmtOuterF(m, b);
    final gLab = _fmtSqrt(a, p, q);

    if (sub == 0) {
      // 우극한 x→p+ : lim g = q → f(q)
      final ans = _evalOuterF(m, b, q);
      return _choice(
        question:
            'f(t)=$fLab ,  g(x)=$gLab\n'
            '${_limOf('x→$p+', 'f(g(x))')} 의 값은?',
        correct: '$ans',
        distractors: [
          '$q',
          '${_evalOuterF(m, b, p)}',
          '$p',
          '없다',
          '${_evalOuterF(m, b, q + a)}',
          '0',
          '∞',
        ],
        explanation:
            '【합성 · 무리 g · 시작점 우극한】\n'
            'g(x)=$gLab\n'
            '· 정의역 x≥$p , 시작점 ($p, $q)\n'
            '· ${_limOf('x→$p+', 'g(x)')} = $q\n'
            '· f 연속 → lim f(g) = f($q) = $ans',
        extras: _graphGSqrt(
          a: a,
          p: p,
          q: q,
          mode: 'asymptote',
          side: '+',
          fLabel: fLab,
        ),
      );
    }

    if (sub == 1) {
      // 양측 x→p : g 좌극한 없음 → 합성 없다
      return _choice(
        question:
            'f(t)=$fLab ,  g(x)=$gLab\n'
            '${_limOf('x→$p', 'f(g(x))')} 의 값은? (좌·우 모두 고려)',
        correct: '없다',
        distractors: [
          '$q',
          '${_evalOuterF(m, b, q)}',
          '${_evalOuterF(m, b, p)}',
          '0',
          '∞',
          '$p',
        ],
        explanation:
            '【합성 · 무리 g · 양측 극한】\n'
            '· 우: lim g = $q 있음\n'
            '· 좌: x<$p 정의역 밖 → lim g 없음\n'
            '· 안쪽 극한이 없으면 합성 극한도 없음\n'
            '→ ${_limOf('x→$p', 'f(g(x))')} = 없다\n\n'
            '※ 우극한 lim f(g) = f($q) 는 따로 존재',
        extras: _graphGSqrt(
          a: a,
          p: p,
          q: q,
          mode: 'continuous',
          x0: p.toDouble(),
          fLabel: fLab,
        ),
      );
    }

    // sub==2: 내부 점 — 완전제곱
    final s = index.isEven ? 1 : 2; // √(s²)=s
    final x0 = p + s * s;
    final gVal = a * s + q;
    final ans = _evalOuterF(m, b, gVal);
    return _choice(
      question:
          'f(t)=$fLab ,  g(x)=$gLab\n'
          '${_limOf('x→$x0', 'f(g(x))')} 의 값은?',
      correct: '$ans',
      distractors: [
        '$gVal',
        '$q',
        '${_evalOuterF(m, b, q)}',
        '${a + q}',
        '없다',
        '0',
        '$x0',
      ],
      explanation:
          '【합성 · 무리 g · 내부】\n'
          'x=$x0 > $p → 정의역 안, 연속\n'
          'g($x0) = $a√($x0-$p) + $q = $a√${s * s} + $q = $a·$s + $q = $gVal\n'
          '→ lim f(g) = f($gVal) = $ans',
      extras: _graphGSqrt(
        a: a,
        p: p,
        q: q,
        mode: 'continuous',
        x0: x0.toDouble(),
        fLabel: fLab,
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-08  절댓값과 극한 · 합성 중 하나 |·|
  //  · |x−c| , (|x−c|)/(x−c)  (스택 분수)
  //  · f(|x−c|)  바깥 연속
  //  · |g(x)|    바깥 절댓값
  //  · g(|x−c|)  안쪽 절댓값
  // ══════════════════════════════════════════════════════════

  MathProblem _lim8At(int index) {
    final kind = index % 8;
    return switch (kind) {
      0 => _lim8AbsVertex(index),
      1 => _lim8AbsRatio(index),
      2 => _lim8OuterFAbs(index),
      3 => _lim8OuterAbsG(index),
      4 => _lim8InnerAbsG(index),
      5 => _lim8AbsAway(index),
      6 => _lim8JumpNone(index),
      _ => _lim8ValueVsLimit(index),
    };
  }

  String _fmtAbsXc(int c) {
    if (c == 0) return '|x|';
    if (c > 0) return '|x-$c|';
    return '|x+${-c}|';
  }

  /// (|x−c|)/(x−c) : 좌≠우 → 극한 없음
  MathProblem _lim8JumpNone(int index) {
    final c = index % 5 - 2;
    final absLab = _fmtAbsXc(c);
    final den = c == 0
        ? 'x'
        : c > 0
            ? 'x-$c'
            : 'x+${-c}';
    final expr = _fracPoly(absLab, den);
    return _choice(
      question:
          '${_limOf('x→$c', expr)} 의 값은? (좌·우 비교)',
      correct: '없다',
      distractors: ['1', '-1', '0', '$c', '∞'],
      explanation:
          '【좌≠우 → 극한 없음】\n'
          '우: x>$c → $expr = 1\n'
          '좌: x<$c → $expr = −1\n'
          '좌≠우 이므로 양측 극한 없어.\n'
          '※ 함숫값도 x=$c 에서 미정의(구멍). 연속 아님.',
      extras: _graphAbsRatio(c: c, mode: 'asymptote', side: '$c'),
    );
  }

  MathProblem _lim8ValueVsLimit(int index) {
    final c = index % 5 - 2;
    final absLab = _fmtAbsXc(c);
    final den = c == 0
        ? 'x'
        : c > 0
            ? 'x-$c'
            : 'x+${-c}';
    final expr = _fracPoly(absLab, den);
    return _choice(
      question:
          'h(x)=$expr 에 대하여 x=$c 에서 옳은 것은?\n'
          '(${_limOf('x→$c', 'h(x)')} · 함숫값 · 연속)',
      correct: '함숫값 없음 · 좌≠우 · 극한 없음',
      distractors: [
        '극한=1 이므로 연속',
        '함숫값 0 이 곧 극한',
        '좌=우=0 이라 연속',
        '극한만 있으면 연속',
        '우극한 −1',
      ],
      explanation:
          '【함숫값 · 극한 · 연속】\n'
          'h($c) 미정의 (분모 0).\n'
          '좌극한 −1, 우극한 1 → 양측 극한 없음.\n'
          '극한 없음 → x=$c 에서 불연속.',
      extras: _graphAbsRatio(c: c, mode: 'asymptote', side: '$c'),
    );
  }


  GeometryDiagramExtras _graphAbsV({
    required int c,
    required String mode,
    String? side,
    String? formula,
    String? note,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        formula ?? 'y=${_fmtAbsXc(c)}',
        mode,
        if (side != null) side,
        if (note != null) note,
      ],
      markedSides: ['absv', '$c'],
    );
  }

  GeometryDiagramExtras _graphAbsRatio({
    required int c,
    required String mode,
    String? side,
  }) {
    final den = c == 0
        ? 'x'
        : c > 0
            ? 'x-$c'
            : 'x+${-c}';
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        // (num)/(den) → MathExpressionDisplay 스택 분수
        'y=${_fracPoly(_fmtAbsXc(c), den)}',
        mode,
        if (side != null) side,
      ],
      markedSides: ['absratio', '$c'],
    );
  }

  GeometryDiagramExtras _graphAbsFold({
    required int m,
    required int b,
    required String mode,
    String? x0,
    String? note,
  }) {
    final root = m == 0 ? 0 : (-b / m); // for display only; integer cases
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: [
        'y=|${_fmtOuterF(m, b).replaceAll('t', 'x')}|',
        mode,
        if (x0 != null) x0,
        if (note != null) note,
        'root:${root.isFinite ? root.toStringAsFixed(1) : '0'}',
      ],
      markedSides: ['absfold', '$m', '$b'],
    );
  }

  /// lim |x−c| as x→c = 0
  MathProblem _lim8AbsVertex(int index) {
    final c = _random.nextInt(5) - 2;
    final absLab = _fmtAbsXc(c);
    final ask = index % 3; // 0 both  1 left  2 right
    final approach = switch (ask) {
      1 => 'x→$c-',
      2 => 'x→$c+',
      _ => 'x→$c',
    };
    return _choice(
      question:
          '함수 h(x)=$absLab 에 대하여\n'
          '${_limOf(approach, absLab)} 의 값은?',
      correct: '0',
      distractors: ['$c', '${-c}', '1', '-1', '없다', '∞'],
      explanation:
          '【절댓값 · V자 꼭짓점 · 0+】\n'
          'h(x)=$absLab ≥ 0  (항상 0 이상)\n'
          'x→$c 이지만 x≠$c 이면 $absLab = 0+ (0보다 약간 큼)\n'
          '→ 순수 0이 아니라 0+ 쪽으로 접근\n'
          '좌·우 모두 높이 0+ → 0 으로 모임\n'
          '→ ${_limOf(approach, absLab)} = 0+ → 0  (극한값으로서의 0)\n\n'
          '※ 순수 0: x=$c 에서만 함숫값 0\n'
          '※ 극한의 0: 0+ (0보다 약간 큼) → 0\n'
          '그래프: x=$c 에서 꺾인 V의 꼭짓점',
      extras: _graphAbsV(
        c: c,
        mode: ask == 0 ? 'continuous' : 'asymptote',
        side: ask == 1
            ? '-'
            : ask == 2
                ? '+'
                : '$c',
      ),
    );
  }

  /// lim_{x→c} (|x−c|)/(x−c)  좌=-1 우=1 양측 없다
  /// 분수 표기는 (num)/(den) — MathExpressionDisplay 가로 분수선
  MathProblem _lim8AbsRatio(int index) {
    final c = _random.nextInt(5) - 2;
    final absLab = _fmtAbsXc(c);
    final den = c == 0
        ? 'x'
        : c > 0
            ? 'x-$c'
            : 'x+${-c}';
    // 슬래시 인라인(|x|/x) 금지 → 스택 분수용 (…)/(…)
    final expr = _fracPoly(absLab, den);
    final denParen = den.contains('+') || den.contains('-') ? '($den)' : den;
    final ask = index % 3; // 0 right  1 left  2 both
    if (ask == 0) {
      return _choice(
        question:
            '${_limOf('x→$c+', expr)} 의 값은?',
        correct: '1',
        distractors: ['-1', '0', '없다', '$c', '∞'],
        explanation:
            '【절댓값 비 · 우극한】\n'
            'x>$c 이면 $absLab = $denParen\n'
            '→ $expr = 1\n'
            '→ 우극한 = 1\n\n'
            '그래프: 오른쪽 가지 높이 1 (구멍 at x=$c)',
        extras: _graphAbsRatio(c: c, mode: 'asymptote', side: '+'),
      );
    }
    if (ask == 1) {
      return _choice(
        question:
            '${_limOf('x→$c-', expr)} 의 값은?',
        correct: '-1',
        distractors: ['1', '0', '없다', '$c', '∞'],
        explanation:
            '【절댓값 비 · 좌극한】\n'
            'x<$c 이면 $absLab = -($den)\n'
            '→ $expr = -1\n'
            '→ 좌극한 = -1',
        extras: _graphAbsRatio(c: c, mode: 'asymptote', side: '-'),
      );
    }
    return _choice(
      question:
          '${_limOf('x→$c', expr)} 의 값은? (좌·우 모두 고려)',
      correct: '없다',
      distractors: ['1', '-1', '0', '$c', '∞'],
      explanation:
          '【절댓값 비 · 양측】\n'
          '우극한 = 1 , 좌극한 = -1\n'
          '둘이 다르므로 양측 극한 없음\n'
          '→ ${_limOf('x→$c', expr)} = 없다\n\n'
          '※ 함숫값도 x=$c 에서 정의 안 됨',
      extras: _graphAbsRatio(c: c, mode: 'continuous', side: '$c'),
    );
  }

  /// f(|x−c|)  바깥 연속 일차, 안쪽 절댓값
  MathProblem _lim8OuterFAbs(int index) {
    final c = _random.nextInt(5) - 2;
    final m = _pickNonZero(2);
    final b = _random.nextInt(5) - 2;
    final fLab = _fmtOuterF(m, b);
    final absLab = _fmtAbsXc(c);
    final inner = 0; // lim |x-c| = 0
    final ans = _evalOuterF(m, b, inner);
    return _choice(
      question:
          'f(t)=$fLab ,  g(x)=$absLab\n'
          '${_limOf('x→$c', 'f(g(x))')} 의 값은?\n'
          '(또는 ${_limOf('x→$c', 'f($absLab)')} )',
      correct: '$ans',
      distractors: [
        '0',
        '$c',
        '${_evalOuterF(m, b, c)}',
        '${_evalOuterF(m, b, 1)}',
        '없다',
        '$b',
      ],
      explanation:
          '【합성 · 안쪽 절댓값 · 0+ 구분】\n'
          'g(x)=$absLab\n'
          '① ${_limOf('x→$c', absLab)} = 0+ → 0\n'
          '   x≠$c 이면 $absLab = 0+ (0보다 약간 큼)\n'
          '   → 순수 0이 아니라 극한값의 0(0+)\n'
          '② f 연속 → lim f(g) = f(0+) = f(0)\n'
          '   = $m·0 ${b >= 0 ? '+ $b' : '- ${-b}'} = $ans\n\n'
          '한 줄: f( lim |x−c| ) = f(0+) = f(0)\n'
          '※ 연속이므로 f(0+)=f(0) (극한값 일치)\n'
          '※ 순수 0 대입과 같아 보이지만, 경로 인식은 0+',
      extras: _graphAbsV(
        c: c,
        mode: 'continuous',
        side: '$c',
        formula: 'g=$absLab',
        note: 'f(t)=$fLab',
      ),
    );
  }

  /// |g(x)|  바깥 절댓값, g 일차 연속
  MathProblem _lim8OuterAbsG(int index) {
    final mg = _pickNonZero(2);
    final bg = _random.nextInt(5) - 2;
    final x0 = _random.nextInt(5) - 2;
    final L = mg * x0 + bg; // lim g
    final ans = L.abs();
    final gLab = _fmtOuterF(mg, bg).replaceAll('t', 'x');
    return _choice(
      question:
          'g(x)=$gLab 에 대하여\n'
          '${_limOf('x→$x0', '|g(x)|')} 의 값은?',
      correct: '$ans',
      distractors: [
        '$L',
        '${-ans}',
        '${_evalOuterF(mg, bg, x0 + 1).abs()}',
        '0',
        '없다',
        '$x0',
      ],
      explanation:
          '【합성 · 바깥 절댓값】\n'
          'g 연속 → ${_limOf('x→$x0', 'g(x)')} = g($x0) = $L\n'
          '절댓값 함수 연속 → lim |g| = |lim g| = |$L| = $ans\n'
          '${L == 0 ? '※ lim g=0 이어도 |g|≥0 이므로 |g|→0+ (0보다 약간 큼) → 0\n' : ''}'
          '공식: lim |g(x)| = | lim g(x) |',
      extras: _graphAbsFold(
        m: mg,
        b: bg,
        mode: 'continuous',
        x0: '$x0',
        note: 'at $x0 → |$L|=$ans',
      ),
    );
  }

  /// g(|x−c|)  안쪽 절댓값, 바깥 연속 일차
  MathProblem _lim8InnerAbsG(int index) {
    final c = _random.nextInt(5) - 2;
    final m = _pickNonZero(2);
    final b = _random.nextInt(5) - 2;
    final gLab = _fmtOuterF(m, b); // g(t)=mt+b, t=|x-c|
    final absLab = _fmtAbsXc(c);
    // lim x→c : |x-c|→0 → g(0)=b
    final ans = b;
    // also sometimes ask away from c: |x-c|→d
    final away = index.isOdd;
    if (away) {
      final d = 1 + _random.nextInt(2); // 1 or 2
      final x0 = c + d;
      final inner = d; // |x0-c|
      final ans2 = _evalOuterF(m, b, inner);
      return _choice(
        question:
            'g(t)=$gLab 에 대하여\n'
            '${_limOf('x→$x0', 'g($absLab)')} 의 값은?',
        correct: '$ans2',
        distractors: [
          '$inner',
          '$b',
          '${_evalOuterF(m, b, 0)}',
          '0',
          '없다',
          '$x0',
        ],
        explanation:
            '【합성 · g(|x−c|) · 일반 점】\n'
            'x→$x0 이면 $absLab → ${d}\n'
            'g 연속 → lim g(|·|) = g($d) = $m·$d ${b >= 0 ? '+ $b' : '- ${-b}'} = $ans2',
        extras: _graphAbsV(
          c: c,
          mode: 'continuous',
          side: '$x0',
          formula: '안쪽 $absLab',
          note: 'g(t)=$gLab',
        ),
      );
    }
    return _choice(
      question:
          'g(t)=$gLab 에 대하여\n'
          '${_limOf('x→$c', 'g($absLab)')} 의 값은?',
      correct: '$ans',
      distractors: [
        '0',
        '${_evalOuterF(m, b, 1)}',
        '$c',
        '없다',
        '${-b}',
        '1',
      ],
      explanation:
          '【합성 · g(|x−c|) · 꼭짓점 · 0+】\n'
          '① ${_limOf('x→$c', absLab)} = 0+ → 0\n'
          '   x≠$c 이면 $absLab = 0+ (0보다 약간 큼)\n'
          '   → 순수 0이 아니라 극한값의 0(0+)\n'
          '② g 연속 → lim g(|·|) = g(0+) = g(0) = $b\n\n'
          '※ 좌·우 모두 |x−c|→0+ 이므로 같음\n'
          '※ 연속이므로 g(0+)=g(0)\n'
          '※ 순수 0 대입과 결과 같아 보이지만 경로는 0+',
      extras: _graphAbsV(
        c: c,
        mode: 'continuous',
        side: '$c',
        formula: '안쪽 $absLab',
        note: 'g(t)=$gLab',
      ),
    );
  }

  /// lim |x−c| as x→a (a≠c) = |a−c|
  MathProblem _lim8AbsAway(int index) {
    final c = _random.nextInt(5) - 2;
    var a = _random.nextInt(5) - 2;
    if (a == c) a = c + 1;
    final absLab = _fmtAbsXc(c);
    final ans = (a - c).abs();
    return _choice(
      question:
          '${_limOf('x→$a', absLab)} 의 값은?',
      correct: '$ans',
      distractors: [
        '0',
        '${a - c}',
        '${c - a}',
        '$a',
        '없다',
        '1',
      ],
      explanation:
          '【절댓값 · 연속점】\n'
          'x=$a ≠ $c 이면 $absLab 연속\n'
          '→ lim = 함숫값 = |$a-$c| = $ans\n\n'
          'V자 그래프에서 x=$a 높이',
      extras: _graphAbsV(
        c: c,
        mode: 'continuous',
        side: '$a',
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-09  다항함수의 극한1  —  lim_{x→±∞} f(x)/g(x)
  // f,g: 1~3차  ·  같은 차수 비율을 높게
  // ══════════════════════════════════════════════════════════

  MathProblem _lim9At(int index) {
    if (index % 10 == 3 && index != 13 && index != 23) {
      return _lim9UndeterminedInfinityAt(index);
    }
    if (index % 10 < 3 || index == 13 || index == 23) {
      return _lim9RadicalAt(index);
    }
    // 분포: 같은 차수 ~70%, 분모 차수 큼(→0) ~15%, 분자 차수 큼(→±∞) ~15%
    final roll = index % 10;
    final relation = roll < 7
        ? 0 // same
        : roll < 9
            ? 1 // degF < degG → 0
            : 2; // degF > degG → ±∞

    late int degF, degG;
    if (relation == 0) {
      degF = 1 + _random.nextInt(3); // 1..3
      degG = degF;
    } else if (relation == 1) {
      degG = 2 + _random.nextInt(2); // 2..3
      degF = 1 + _random.nextInt(degG); // 1..degG-1 but at least 1
      if (degF >= degG) degF = degG - 1;
    } else {
      degF = 2 + _random.nextInt(2); // 2..3
      degG = 1 + _random.nextInt(degF); // 1..degF-1
      if (degG >= degF) degG = degF - 1;
    }

    final f = _randomPoly(degF);
    final g = _randomPoly(degG);
    final toPlus = index.isEven; // x→∞ / x→−∞
    return _lim9Ratio(f: f, g: g, toPlus: toPlus);
  }

  MathProblem _lim9RadicalAt(int index) {
    final toPlus = index.isEven;
    final n = 1 + _random.nextInt(3); // 1..3
    var p = _random.nextInt(7) - 3; // -3..3
    final q = 1 + _random.nextInt(5); // 1..5
    if (p * p == 4 * n * n * q) p = p > 0 ? p - 1 : p + 1; // 완전제곱 회피
    final lead = n == 1 ? 'x²' : '${n * n}x²';
    final pPart = p == 0
        ? ''
        : p == 1
            ? '+x'
            : p == -1
                ? '−x'
                : p > 0
                    ? '+${p}x'
                    : '−${-p}x';
    final inside = '$lead$pPart+$q';
    final correct = toPlus ? '$n' : '−$n';
    final approach = toPlus ? 'x→∞' : 'x→−∞';
    final frac = '(√($inside))/(x)';
    return _choice(
      question: '${_limOf(approach, frac)} 의 값은?',
      correct: correct,
      distractors: [
        toPlus ? '−$n' : '$n',
        '${n * n}',
        '0',
        '∞',
        '없다',
      ],
      explanation:
          '【무리식 · ∞/∞】\n'
          '√($inside) = |x|·√(${n * n}+($p)/(x)+($q)/(x²)) 꼴이고 x가 커지면 √(${n * n}) = $n에 가까워져.\n'
          '${toPlus ? 'x→∞에서는 x=|x|이므로 (|x|)/(x)=1, 극한은 $n이야.' : 'x→−∞에서는 x=−|x|이므로 (|x|)/(x)=−1, 극한은 −$n이야.'}\n'
          '따라서 정답은 $correct야.',
    );
  }

  MathProblem _lim9UndeterminedInfinityAt(int index) {
    if (index.isEven) {
      return _choice(
        question:
            '${_limOf('x→∞', '(ax²+bx+1)/(x²+2)')} = 3 일 때 a의 값은?',
        correct: '3',
        distractors: ['0', '1', '2', '−3', '없다'],
        explanation:
            '【∞/∞ · 미정계수】\n'
            '분자와 분모의 차수가 같으므로 극한은 최고차항 계수의 비야.\n'
            'a/1 = 3이므로 a = 3이야.\n'
            'b와 상수항은 이 극한값에 영향을 주지 않아.',
      );
    }
    return _choice(
      question:
          '${_limOf('x→∞', '(ax²+bx)/(x+1)')} = 2 일 때 a+b의 값은?',
      correct: '2',
      distractors: ['0', '1', '−2', '3', '없다'],
      explanation:
          '【∞/∞ · 미정계수】\n'
          '유한한 극한을 가지려면 x²항의 계수 a가 0이어야 해.\n'
          '그러면 bx/(x+1)의 극한은 b이므로 b=2야.\n'
          '따라서 a+b = 0+2 = 2야.',
    );
  }

  /// coeffs: 최고차 → 상수항 (length = deg+1), leading ≠ 0
  List<int> _randomPoly(int deg) {
    final c = List<int>.filled(deg + 1, 0);
    c[0] = _pickNonZero(3); // leading
    for (var i = 1; i <= deg; i++) {
      c[i] = _random.nextInt(7) - 3; // -3..3
    }
    // 상수항이 전부 0이 되지 않게 (일차 이상이면 OK)
    return c;
  }

  /// 다항 표기 (최고차 계수부터)
  /// 지수는 ² ³ 유니코드 — UI 한 줄 표기·분수 폭 계산에 유리 (x^2 지수 Wrap 회피)
  String _fmtPoly(List<int> c) {
    final deg = c.length - 1;
    final parts = <String>[];
    for (var i = 0; i <= deg; i++) {
      final coef = c[i];
      if (coef == 0) continue;
      final power = deg - i;
      String term;
      if (power == 0) {
        term = '$coef';
      } else if (power == 1) {
        if (coef == 1) {
          term = 'x';
        } else if (coef == -1) {
          term = '-x';
        } else {
          term = '${coef}x';
        }
      } else {
        final xp = power == 2
            ? 'x²'
            : power == 3
                ? 'x³'
                : 'x${mmSup(power)}';
        if (coef == 1) {
          term = xp;
        } else if (coef == -1) {
          term = '-$xp';
        } else {
          term = '$coef$xp';
        }
      }
      parts.add(term);
    }
    if (parts.isEmpty) return '0';
    // 부호 정리: 첫 항 그대로, 이후 + / -
    final buf = StringBuffer(parts.first);
    for (var i = 1; i < parts.length; i++) {
      final t = parts[i];
      if (t.startsWith('-')) {
        buf.write(t); // 이미 -
      } else {
        buf.write('+$t');
      }
    }
    return buf.toString();
  }


  String _fmtRatioAnswer(int num, int den) {
    if (den < 0) {
      num = -num;
      den = -den;
    }
    final g = num.abs().gcd(den.abs());
    final n = num ~/ g;
    final d = den ~/ g;
    if (d == 1) return '$n';
    if (n < 0) return '-${-n}/$d';
    return '$n/$d';
  }


  MathProblem _lim9Ratio({
    required List<int> f,
    required List<int> g,
    required bool toPlus,
  }) {
    final degF = f.length - 1;
    final degG = g.length - 1;
    final a = f[0];
    final b = g[0];
    // ASCII 하이픈으로 통일 (표기·파싱 안정)
    final ap = _approach(toPlus ? 'x→∞' : 'x→-∞');
    final lim = _limOf(ap, 'f(x)/g(x)');
    final fLab = _fmtPoly(f);
    final gLab = _fmtPoly(g);

    late String correct;
    late String explCore;
    final distractors = <String>[];

    // 해설용 차수·지수 표기 (한국 과정: 「차수」 — deg 미사용)
    String degreeOf(String name, int d) => '$name의 차수 = $d';
    String xPow(int d) => d == 2
        ? 'x²'
        : d == 3
            ? 'x³'
            : d == 1
                ? 'x'
                : 'x${mmSup(d)}';
    String leadTerm(int coef, int d) {
      final xp = xPow(d);
      if (coef == 1) return xp;
      if (coef == -1) return '-$xp';
      return '$coef$xp';
    }

    if (degF == degG) {
      correct = _fmtRatioAnswer(a, b);
      explCore =
          '【같은 차수 — 최고차항의 계수 비】\n'
          '${degreeOf('f', degF)} ,  ${degreeOf('g', degG)}\n'
          '→ f와 g의 차수가 같아 (둘 다 $degF차)\n\n'
          '분자 최고차항: ${leadTerm(a, degF)}\n'
          '분모 최고차항: ${leadTerm(b, degF)}\n\n'
          '양변을 ${xPow(degF)} 로 나누면\n'
          '  f/g = ($a + …/x + …)/($b + …/x + …)\n'
          'x→${toPlus ? '∞' : '−∞'} 이면 1/x , 1/x² , … → 0\n'
          '→ lim = $a/$b = $correct\n\n'
          '※ 낮은 차수 항은 “상대적으로” 무시 (최고차항만 비교)';
      distractors.addAll([
        _fmtRatioAnswer(b, a),
        if (b.abs() != 1) _fmtRatioAnswer(a, b + b.sign),
        '${a + b}',
        '0',
        '∞',
        '-∞',
        '1',
        '없다',
      ]);
    } else if (degF < degG) {
      correct = '0';
      explCore =
          '【분자의 차수 < 분모의 차수 → 0】\n'
          '${degreeOf('f', degF)} ,  ${degreeOf('g', degG)}\n'
          '→ 분자의 차수($degF) < 분모의 차수($degG)\n\n'
          '${xPow(degG)} 로 나누면 분자는 1/x 의 거듭제곱 꼴\n'
          '→ 0에 한없이 가까움\n'
          '→ lim = 0\n\n'
          '직관: 분모(차수가 더 큼)가 분자보다 훨씬 빨리 커짐';
      distractors.addAll([
        _fmtRatioAnswer(a, b),
        '∞',
        '-∞',
        '1',
        '$a',
        '없다',
      ]);
    } else {
      final power = degF - degG;
      final leadSign = a.sign * b.sign;
      final xSign = toPlus ? 1 : -1;
      final powSign = power.isEven ? 1 : xSign;
      final goesPos = leadSign * powSign > 0;
      correct = goesPos ? '∞' : '-∞';
      explCore =
          '【분자의 차수 > 분모의 차수 → ±∞】\n'
          '${degreeOf('f', degF)} ,  ${degreeOf('g', degG)}\n'
          '→ 분자의 차수($degF) > 분모의 차수($degG)\n\n'
          'f/g ≈ ($a/$b)·${xPow(power)}\n'
          'x→${toPlus ? '∞' : '−∞'} 에서 '
          '${xPow(power)} ${power.isEven ? '→ +∞' : (toPlus ? '→ +∞' : '→ −∞')}\n'
          '계수 부호 a/b 가 ${a.sign * b.sign > 0 ? '양' : '음'}\n'
          '→ lim = $correct\n\n'
          '직관: 분자(차수가 더 큼)가 분모보다 훨씬 빨리 커짐';
      distractors.addAll([
        goesPos ? '-∞' : '∞',
        '0',
        _fmtRatioAnswer(a, b),
        '1',
        '없다',
        '${a + b}',
      ]);
    }

    // f/g 분수 표기 (해설용) — 문항 본문은 줄 수 최소화 (2줄)
    // 1) f·g 정의  2) lim f/g 값
    final ratioFrac = _fracPoly(fLab, gLab);
    // 그래프 없음 (사용자 요청) — 객관식만
    return _choice(
      question:
          'f(x)=$fLab ,  g(x)=$gLab\n'
          '$lim 의 값은?',
      correct: correct,
      distractors: distractors,
      explanation:
          '$explCore\n'
          'f(x)=$fLab\n'
          'g(x)=$gLab\n'
          'f/g=$ratioFrac',
      // extras: null — 그래프 미제시
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-10  0/0  ·  다항 f/g 약분  ·  lim_{x→a} f(x)/g(x)
  // f(a)=g(a)=0  →  공통인수 약분 후 대입
  // 분수: (분자)/(분모) 표기 → UI 가로 분수선
  // 그래프 없음 · x−0 표기 금지 (a=0 이면 분모는 x)
  // ══════════════════════════════════════════════════════════

  MathProblem _lim10ZeroZeroAt(int index) {
    final kind = index % 12;
    return switch (kind) {
      0 => _lim10DiffOfSquares(index),
      1 => _lim10SharedLinear(index),
      2 => _lim10CubicLinear(index),
      3 => _lim10QuadBoth(index),
      4 => _lim10UndeterminedExist(index),
      5 => _lim10UndeterminedValue(index),
      6 => _lim10RadicalUndeterminedAt(index),
      7 => _lim10RadicalAt(index, 0),
      8 => _lim10UndeterminedDenominatorAt(index),
      9 => _lim10RadicalAt(index, 1),
      10 => _lim10RadicalAt(index, 2),
      _ => _lim10RadicalAt(index, 3),
    };
  }

  MathProblem _lim10RadicalUndeterminedAt(int index) {
    final b = 1 + (index % 3); // 1, 2, 3
    final a = b * b - 1;
    final fraction = '(√(x+a)−b)/(x−1)';
    final answer = a + b;
    return _choice(
      question:
          '상수 a, b에 대하여\n'
          '${_limOf('x→1', fraction)} = ${_fmtRatioAnswer(1, 2 * b)} 일 때 a+b의 값은?',
      correct: '$answer',
      distractors: [
        '$a',
        '$b',
        '${answer + 1}',
        '${-answer}',
        '0',
      ],
      explanation:
          '【0/0 · 무리식 미정계수】\n'
          'x→1에서 √(1+a)−b가 0이 되려면 1+a=b²이어야 해.\n'
          '따라서 a=b²−1=$a야.\n'
          '켤레식을 곱하면 극한은 1/(2b)=${_fmtRatioAnswer(1, 2 * b)}가 돼.\n'
          '따라서 a+b=$a+$b=$answer이야.',
    );
  }

  MathProblem _lim10UndeterminedDenominatorAt(int index) {
    final c = 1 + (index % 3);
    final k = 3 + (index % 4);
    final aCoef = k - 2 * c;
    final bCoef = c * c - c * k;
    final sum = aCoef + bCoef;
    final frac = _fracPoly('x²+ax+b', _linFactor(c));
    return _choice(
      question:
          '상수 a,b에 대하여\n'
          '${_limOf('x→$c', frac)} = $k 일 때 a+b의 값은?',
      correct: '$sum',
      distractors: [
        '$aCoef',
        '$bCoef',
        '$k',
        '${sum + 1}',
        '${-sum}',
        '없다',
      ],
      explanation:
          '【분모가 0으로 가는 경우 · 미정계수】\n'
          '분모가 x=$c에서 0이 되므로 분자도 0이어야 해.\n'
          '분자를 (x−$c)(${k - c == 0 ? 'x' : 'x+${k - c}'})로 만들면\n'
          'a=$aCoef, b=$bCoef가 돼.\n'
          '약분 후 x=$c를 대입하면 $k가 되고,\n'
          '따라서 a+b=$sum이야.',
    );
  }

  /// x−c 표기 (U+2212)
  String _radLin(int c) {
    if (c == 0) return 'x';
    return c > 0 ? 'x−$c' : 'x+${-c}';
  }

  /// √(x+p) 표기 (p=0 → √x)
  String _radRoot(int p) {
    if (p == 0) return '√x';
    return p > 0 ? '√(x+$p)' : '√(x−${-p})';
  }

  /// 무리식 0/0 유리화 (x→c). b, c 무작위 · 근호 안 x+a 에서 c+a=b².
  ///  form 0: (√(x+a)−b)/(x−c)            → 1/(2b)
  ///  form 1: (x−c)/(√(x+a)−b)            → 2b
  ///  form 2: (√(x+a)−b)/(x²−cx)  (c≠0)   → 1/(2bc)
  ///  form 3: (√(x+p)−√(q−x))/(x−c), p=b²−c, q=b²+c → 1/b
  MathProblem _lim10RadicalAt(int index, int form) {
    final b = 1 + _random.nextInt(3); // 1..3
    var c = _random.nextInt(6) - 2; // -2..3
    if (form == 2 && c == 0) c = 1 + _random.nextInt(3);
    final a = b * b - c;
    final root = _radRoot(a);
    final lin = _radLin(c);
    late String numerator;
    late String denominator;
    late String answer;
    late List<String> distractors;
    late String steps;
    switch (form) {
      case 1:
        numerator = lin;
        denominator = '$root−$b';
        answer = '${2 * b}';
        distractors = [
          _fmtRatioAnswer(1, 2 * b),
          '$b',
          '${4 * b}',
          '0',
          '없다',
        ];
        steps = '분모·분자에 ($root+$b)를 곱하면\n'
            '($lin)($root+$b)/($lin) = $root+$b\n'
            'x=$c 대입: $b+$b = ${2 * b}';
      case 2:
        numerator = '$root−$b';
        denominator = c > 0 ? 'x²−${c}x' : 'x²+${-c}x';
        answer = _fmtRatioAnswer(1, 2 * b * c);
        distractors = [
          _fmtRatioAnswer(1, 2 * b),
          _fmtRatioAnswer(-1, 2 * b * c),
          _fmtRatioAnswer(1, b * c),
          '${2 * b * c}',
          '0',
        ];
        steps = '분모 = x($lin), 분자에 켤레식을 곱하면 ($lin)\n'
            '약분 → (1)/(x($root+$b))\n'
            'x=$c 대입: (1)/($c·${2 * b}) = $answer';
      case 3:
        final p = b * b - c;
        final q = b * b + c;
        final qPart = q == 0 ? '√(−x)' : '√($q−x)';
        numerator = '${_radRoot(p)}−$qPart';
        denominator = lin;
        answer = _fmtRatioAnswer(1, b);
        distractors = [
          _fmtRatioAnswer(1, 2 * b),
          '${2 * b}',
          '$b',
          '0',
          '없다',
        ];
        final pIn = p == 0 ? 'x' : p > 0 ? 'x+$p' : 'x−${-p}';
        final qIn = q == 0 ? '−x' : '$q−x';
        steps = '켤레식 (${_radRoot(p)}+$qPart)를 곱하면 분자 = ($pIn)−($qIn) = 2($lin)\n'
            '약분 → (2)/(${_radRoot(p)}+$qPart)\n'
            'x=$c 대입: (2)/($b+$b) = $answer';
      default:
        numerator = '$root−$b';
        denominator = lin;
        answer = _fmtRatioAnswer(1, 2 * b);
        distractors = [
          '${2 * b}',
          _fmtRatioAnswer(1, b),
          '$b',
          '0',
          '없다',
        ];
        final aIn = a == 0 ? 'x' : a > 0 ? 'x+$a' : 'x−${-a}';
        steps = '켤레식 ($root+$b)를 곱하면 분자 = ($aIn)−${b * b} = $lin\n'
            '약분 → (1)/($root+$b)\n'
            'x=$c 대입: (1)/($b+$b) = $answer';
    }
    final fraction = '($numerator)/($denominator)';
    return _choice(
      question:
          '${_limOf('x→$c', fraction)} 의 값은?\n'
          '(분모와 분자가 모두 0으로 가까워지는 경우)',
      correct: answer,
      distractors: distractors,
      explanation:
          '【0/0 · 무리식 유리화】\n'
          'x→$c에서 분자와 분모가 모두 0이므로 켤레식을 곱해.\n'
          '$steps\n'
          '정답은 $answer이야.',
    );
  }

  /// 분수 문자열 — 반드시 (…)/(…) 형태 (MathExpressionDisplay 가로선)
  /// 지수는 ² ³ 유니코드 ( ^ 가 분수 파서를 방해하지 않도록)
  String _fracPoly(String num, String den) =>
      '(${_powUi(num)})/(${_powUi(den)})';

  String _powUi(String s) =>
      s.replaceAll('x³', 'x³').replaceAll('x²', 'x²');

  /// 선형 인수 x−k 표기 (k=0 → x , k>0 → x−k , k<0 → x+|k|)
  String _linFactor(int k) {
    if (k == 0) return 'x';
    return k > 0 ? 'x-$k' : 'x+${-k}';
  }

  /// 상수항 포함 선형 mx+b (약분 후 식)
  String _linMxB(int m, int b) {
    if (m == 0) return '$b';
    final mx = m == 1
        ? 'x'
        : m == -1
            ? '-x'
            : '${m}x';
    if (b == 0) return mx;
    return b > 0 ? '$mx+$b' : '$mx$b';
  }

  /// (x²−a²)/(x−a) → 2a  (a≠0)
  MathProblem _lim10DiffOfSquares(int index) {
    final a = _pickNonZero(3); // ±1..3
    final lim = 2 * a;
    final a2 = a * a;
    final numS = 'x²-$a2';
    final denS = _linFactor(a);
    final frac = _fracPoly(numS, denS);
    final afterCancel = _linFactor(-a); // x+a  (a>0) 또는 x−|a|
    final factorOther = _linFactor(-a);
    return _choice(
      question:
          'f(x)=${_powUi(numS)} ,  g(x)=${_powUi(denS)}\n'
          'f(x)/g(x)=$frac\n'
          '${_limOf('x→$a', frac)} 의 값은?',
      correct: '$lim',
      distractors: [
        '0',
        '$a',
        '${-lim}',
        '없다',
        '∞',
        '1',
        '$a2',
      ],
      explanation:
          '【0/0 · 약분】\n'
          'x→$a 이면 분자·분모 모두 0 → 0/0 부정형\n\n'
          '분자 ${_powUi(numS)} = ($denS)($factorOther)\n'
          '→ $frac = $afterCancel  (x≠$a)\n\n'
          '약분 후 lim = $lim\n\n'
          '※ 함숫값은 x=$a 에서 정의 안 됨(구멍)\n'
          '  극한은 약분한 식으로 구함',
      // extras: null — 그래프 미제시
    );
  }

  /// (x−a)(mx+b) / (x−a) → ma+b
  MathProblem _lim10SharedLinear(int index) {
    // a=0 허용하되 분모는 x 로 표기 (x-0 금지)
    final a = _random.nextInt(5) - 2; // -2..2
    final m = _pickNonZero(2);
    final b = _random.nextInt(5) - 2;
    final lim = m * a + b;
    final c2 = m;
    final c1 = b - m * a;
    final c0 = -a * b;
    final numS = _fmtPoly([c2, c1, c0]);
    final denS = _linFactor(a);
    final frac = _fracPoly(numS, denS);
    final cancel = _linMxB(m, b);
    return _choice(
      question:
          'f(x)=${_powUi(numS)} ,  g(x)=${_powUi(denS)}\n'
          'f(x)/g(x)=$frac\n'
          '${_limOf('x→$a', frac)} 의 값은?',
      correct: '$lim',
      distractors: [
        '0',
        '$a',
        '$m',
        '$b',
        '없다',
        '∞',
        '${lim + 1}',
      ],
      explanation:
          '【0/0 · 공통인수 약분】\n'
          'f($a)=0 , g($a)=0 → 0/0\n\n'
          '분자 = ($denS)($cancel)\n'
          '→ 약분 후 $cancel  (x≠$a)\n'
          '$cancel 에 x=$a 대입 → lim = $lim',
      // extras: null — 그래프 미제시
    );
  }

  /// (x³−a³)/(x−a) → 3a²  (a≠0)
  MathProblem _lim10CubicLinear(int index) {
    final a = _pickNonZero(2); // ±1,±2
    final a3 = a * a * a;
    final lim = 3 * a * a;
    final numS = a3 >= 0 ? 'x³-$a3' : 'x³+${-a3}';
    final denS = _linFactor(a);
    final frac = _fracPoly(numS, denS);
    final a2 = a * a;
    final afterCancel = _fmtPoly([1, a, a2]);
    return _choice(
      question:
          'f(x)=${_powUi(numS)} ,  g(x)=${_powUi(denS)}\n'
          'f(x)/g(x)=$frac\n'
          '${_limOf('x→$a', frac)} 의 값은?',
      correct: '$lim',
      distractors: [
        '0',
        '$a',
        '$a2',
        '없다',
        '${3 * a}',
        '∞',
        '1',
      ],
      explanation:
          '【0/0 · x³−a³ 공식】\n'
          'x→$a 에서 0/0\n\n'
          'x³−a³ = ($denS)(x²+ax+a²)\n'
          '약분 → ${_powUi(afterCancel)}\n'
          'lim = 3a² = $lim',
      // extras: null — 그래프 미제시
    );
  }

  /// 이차/이차 공통 (x−a): (x−a)(x−p)/(x−a)(x−q) → (a−p)/(a−q)
  MathProblem _lim10QuadBoth(int index) {
    final a = _random.nextInt(5) - 2;
    var p = _random.nextInt(5) - 2;
    var q = _random.nextInt(5) - 2;
    if (p == a) p = a + 1;
    if (q == a) q = a - 1;
    if (q == p) q = p + 2;
    final numVal = a - p;
    final denVal = a - q;
    if (denVal == 0) {
      return _lim10DiffOfSquares(index);
    }
    final limStr = _fmtRatioAnswer(numVal, denVal);
    final n1 = -(a + p);
    final n0 = a * p;
    final d1 = -(a + q);
    final d0 = a * q;
    final numS = _fmtPoly([1, n1, n0]);
    final denS = _fmtPoly([1, d1, d0]);
    final frac = _fracPoly(numS, denS);
    final factorA = _linFactor(a);
    final pLab = _linFactor(p);
    final qLab = _linFactor(q);
    return _choice(
      question:
          'f(x)=${_powUi(numS)} ,  g(x)=${_powUi(denS)}\n'
          'f(x)/g(x)=$frac\n'
          '${_limOf('x→$a', frac)} 의 값은?',
      correct: limStr,
      distractors: [
        '0',
        '1',
        '없다',
        '$numVal',
        '$denVal',
        '∞',
        _fmtRatioAnswer(denVal, numVal),
      ],
      explanation:
          '【0/0 · 이차/이차 약분】\n'
          'f($a)=g($a)=0 → 0/0\n\n'
          '공통인수 ($factorA) 약분\n'
          '→ ($pLab)/($qLab)\n'
          'lim = ($a-$p)/($a-$q) = $limStr',
      // extras: null — 그래프 미제시
    );
  }

  // ══════════════════════════════════════════════════════════

  /// 미정계수: (x²−a)/(x−c) 존재하도록 a
  MathProblem _lim10UndeterminedExist(int index) {
    final c = 1 + (index % 3); // 1,2,3
    final a = c * c;
    final lim = 2 * c;
    final frac = _fracPoly('x²-a', _linFactor(c));
    return _choice(
      question:
          '상수 a 에 대하여\n'
          'f(x)/g(x)=$frac\n'
          '${_limOf('x→$c', frac)} 가 존재하도록 하는 a의 값은?',
      correct: '$a',
      distractors: [
        '0',
        '$c',
        '$lim',
        '${a + 1}',
        '${-a}',
        '없다',
      ],
      explanation:
          '【0/0 · 미정계수 · 존재】\n'
          '분모 x=$c 에서 0.\n'
          '유한 극한 존재 ⇔ 분자도 0 (0/0) ⇔ $c²−a=0\n'
          '→ a=$a\n'
          '약분 후 lim = 2·$c = $lim\n'
          '※ a≠$a 이면 분자 유한·분모 0 → ±∞',
    );
  }

  /// 미정계수: (x²+ax+b)/(x−c)=k 일 때 a+b
  MathProblem _lim10UndeterminedValue(int index) {
    final c = 1 + (index % 3);
    final k = 1 + ((index ~/ 3) % 4);
    final aCoef = k - 2 * c;
    final bCoef = c * c - c * k;
    final sum = aCoef + bCoef;
    final frac = _fracPoly('x²+ax+b', _linFactor(c));
    return _choice(
      question:
          '상수 a,b 에 대하여\n'
          'f(x)/g(x)=$frac\n'
          '${_limOf('x→$c', frac)} = $k 일 때 a+b 의 값은?',
      correct: '$sum',
      distractors: [
        '$aCoef',
        '$bCoef',
        '$k',
        '${sum + 1}',
        '0',
        '없다',
      ],
      explanation:
          '【0/0 · 미정계수 · 값】\n'
          '존재: 분자($c)=0 → $c²+$c a+b=0\n'
          '약분 후 lim = a+2·$c = $k\n'
          '→ a=$aCoef, b=$bCoef, a+b=$sum',
    );
  }

  // H-LIM-11  ∞−∞  ·  무리함수 유리화  ·  그래프 없음
  //  · √(x+p)−√(x+q) → 0
  //  · √(x²+ax+b)−x → a/2  (x→∞)
  //  · √(x²+ax+b)+x → −a/2 (x→−∞)
  //  · √(n²x²+ax+b)−nx → a/(2n)
  //  해설: 근호는 항상 √(…) 괄호 필수 (√-x 표기 금지)
  // ══════════════════════════════════════════════════════════

  MathProblem _lim11At(int index) {
    final kind = index % 4;
    return switch (kind) {
      0 => _lim11SqrtDiffLinear(index),
      1 => _lim11SqrtQuadMinusX(index),
      2 => _lim11SqrtQuadPlusX(index),
      _ => _lim11SqrtNx(index),
    };
  }

  /// 근호 안 이차식: x² 유니코드 (x^2 는 근호와 겹침)
  String _lim11QuadInside(int a, int b) {
    final ax = a == 0
        ? ''
        : a == 1
            ? '+x'
            : a == -1
                ? '-x'
                : (a > 0 ? '+${a}x' : '${a}x');
    final bx = b == 0
        ? ''
        : b > 0
            ? '+$b'
            : '$b';
    return 'x²$ax$bx';
  }

  /// 일차 항 표기 (해설 분자용): 2x+1 , -3x-2
  String _lim11AxB(int a, int b) {
    final ax = a == 0
        ? ''
        : a == 1
            ? 'x'
            : a == -1
                ? '-x'
                : '${a}x';
    if (b == 0) return ax.isEmpty ? '0' : ax;
    if (ax.isEmpty) return '$b';
    return b > 0 ? '$ax+$b' : '$ax$b';
  }

  /// √(x+p) − √(x+q)  → 0
  MathProblem _lim11SqrtDiffLinear(int index) {
    var p = _random.nextInt(5) + 1; // 1..5
    var q = _random.nextInt(5); // 0..4
    if (p == q) p = q + 1;
    if (index.isOdd && p < q) {
      final t = p;
      p = q;
      q = t;
    }
    final radP = '√(x+$p)';
    final radQ = q == 0 ? '√x' : '√(x+$q)';
    final fLabDisp = '$radP-$radQ';
    final lim = _limOf('x→∞', 'f(x)');
    final numDiff = p - q;
    final afterFrac = _fracPoly('$numDiff', '$radP+$radQ');
    return _choice(
      question: 'f(x)=$fLabDisp 에 대하여 $lim 의 값은?',
      correct: '0',
      distractors: [
        '$numDiff',
        '${numDiff.abs()}',
        '∞',
        '-∞',
        '1',
        '없다',
      ],
      explanation:
          '【∞−∞ · 유리화 · √(x+·)−√(x+·)】\n'
          '겉보기: x→∞ 이면 $radP→∞ , $radQ→∞\n'
          '→ ∞−∞ 꼴 (0도 발산도 단정 불가!)\n\n'
          '유리화 (켤레 $radP+$radQ 를 곱):\n'
          '  분자 = (x+$p)-(x+$q) = $numDiff\n'
          '  f(x) = $afterFrac\n\n'
          '분모 → ∞ 이므로 f(x) → 0\n'
          '→ lim = 0\n\n'
          '※ 유리화 후에야 “0”으로 확정',
      // extras: null — 그래프 미제시
    );
  }

  /// √(x²+ax+b) − x → a/2  (x→∞)
  MathProblem _lim11SqrtQuadMinusX(int index) {
    final aEven = index.isEven;
    final a = aEven
        ? 2 * _pickNonZero(2) // ±2,±4
        : _pickNonZero(3); // ±1,±2,±3
    final b = _random.nextInt(5) - 2;
    final half = a / 2.0;
    final correct = half == half.roundToDouble()
        ? '${half.round()}'
        : _fmtRatioAnswer(a, 2);
    final inside = _lim11QuadInside(a, b);
    final fLab = '√($inside)-x';
    final lim = _limOf('x→∞', 'f(x)');
    final numLab = _lim11AxB(a, b);
    final afterFrac = _fracPoly(numLab, '√($inside)+x');
    // 해설용: a + b/x 표기
    final abOverX = b == 0
        ? '$a'
        : b > 0
            ? '$a+$b/x'
            : '$a$b/x';
    return _choice(
      question: 'f(x)=$fLab 에 대하여 $lim 의 값은?',
      correct: correct,
      distractors: [
        '$a',
        '${-a}',
        half == half.roundToDouble()
            ? '${-half.round()}'
            : _fmtRatioAnswer(-a, 2),
        '0',
        '∞',
        '없다',
        '1',
      ],
      explanation:
          '【∞−∞ · √(x²+…)−x 유리화】\n'
          'x→∞: √(x²+…)≈|x|=x → ∞−∞ 꼴\n\n'
          '켤레 √($inside)+x 를 곱하면\n'
          '  분자 = $numLab\n'
          '  f(x) = $afterFrac\n\n'
          'x로 나누면\n'
          '  = ($abOverX)/(√(1+…)+1)\n'
          'x→∞ → $a/(1+1) = $a/2 = $correct\n\n'
          '공식: lim_{x→∞} (√(x²+ax+b)−x) = a/2',
      // extras: null — 그래프 미제시
    );
  }

  /// √(x²+ax+b) + x  (x→−∞) → −a/2
  MathProblem _lim11SqrtQuadPlusX(int index) {
    final a = 2 * _pickNonZero(2); // 짝수 → 정수 답
    final b = _random.nextInt(5) - 2;
    final correct = '${-a ~/ 2}';
    final inside = _lim11QuadInside(a, b);
    final fLab = '√($inside)+x';
    final lim = _limOf('x→-∞', 'f(x)');
    final numLab = _lim11AxB(a, b);
    // 켤레는 √(…)-x  (√-x 표기 금지 — 렌더가 깨짐)
    final afterFrac = _fracPoly(numLab, '√($inside)-x');
    return _choice(
      question: 'f(x)=$fLab 에 대하여 $lim 의 값은?',
      correct: correct,
      distractors: [
        '${a ~/ 2}',
        '$a',
        '${-a}',
        '0',
        '∞',
        '-∞',
        '없다',
      ],
      explanation:
          '【∞−∞ · x→−∞ · √(x²+…)+x】\n'
          'x→−∞ 이면 √(x²+…)≈|x|=−x (양수)\n'
          '√($inside)+x ≈ (−x)+x = 0 근처 → ∞+(−∞) 꼴\n\n'
          '켤레 √($inside)−x 를 곱하면\n'
          '  분자 = $numLab\n'
          '  f(x) = $afterFrac\n\n'
          'x=−t (t→∞) 등으로 정리하면\n'
          'lim = −a/2 = $correct\n\n'
          '※ x→∞ 일 때와 켤레·부호 형태가 다름\n'
          '  켤레는 항상 √(식)−x 처럼 괄호로 써',
      // extras: null — 그래프 미제시
    );
  }

  /// √(n²x² + a x + b) − n x → a/(2n)  (n>0, x→∞)
  MathProblem _lim11SqrtNx(int index) {
    final n = 1 + _random.nextInt(2); // 1 or 2
    final a = 2 * n * _pickNonZero(2); // a/(2n) 정수
    final b = _random.nextInt(4);
    final ans = a ~/ (2 * n);
    final n2 = n * n;
    final ax = a == 0
        ? ''
        : a > 0
            ? '+${a}x'
            : '${a}x';
    final bx = b == 0 ? '' : (b > 0 ? '+$b' : '$b');
    final n2Lab = n2 == 1 ? 'x²' : '${n2}x²';
    final inside = '$n2Lab$ax$bx';
    final nxLab = n == 1 ? 'x' : '${n}x';
    final fLab = '√($inside)-$nxLab';
    final lim = _limOf('x→∞', 'f(x)');
    final numLab = _lim11AxB(a, b);
    final afterFrac = _fracPoly(numLab, '√($inside)+$nxLab');
    return _choice(
      question: 'f(x)=$fLab 에 대하여 $lim 의 값은?',
      correct: '$ans',
      distractors: [
        '${a ~/ 2}',
        '$a',
        '$n',
        '0',
        '∞',
        '없다',
        '${-ans}',
      ],
      explanation:
          '【∞−∞ · √(n²x²+…)−nx】\n'
          '겉보기 ∞−∞ → 유리화 필수\n\n'
          '켤레 √($inside)+$nxLab 곱:\n'
          '  분자 = $numLab\n'
          '  f(x) = $afterFrac\n\n'
          'x로 나누면\n'
          '  → $a / (n+n) = $a/(2·$n) = $ans\n\n'
          '공식: lim_{x→∞} (√(n²x²+ax+b)−nx) = a/(2n)',
      // extras: null — 그래프 미제시
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-12  0·∞ 부정형
  //  기본: lim_{x→a} (x−a)·( 분수 − 분수 )
  //    · 일차식 → 0 , (분수−분수) → ∞  → 약분 후 유한 수렴 (약 80%)
  //    · 그 외: 0 수렴 또는 ±∞ (약 20%)
  //  그래프 없음 · 객관식
  // ══════════════════════════════════════════════════════════

  MathProblem _lim12At(int index) {
    // 0..7 유한, 8 → 0, 9 → ±∞, 10 형태, 11 실수
    final roll = index % 12;
    if (roll < 8) return _lim12DiffFracFinite(index);
    if (roll == 8) return _lim12DiffFracToZero(index);
    if (roll == 9) return _lim12DiffFracToInf(index);
    if (roll == 10) return _lim12ChooseForm(index);
    return _lim12CommonMistake(index);
  }

  /// x−a 표기
  String _lim12LinAt(int a) {
    if (a == 0) return 'x';
    return a > 0 ? 'x-$a' : 'x+${-a}';
  }

  /// 일차 분모 x−r 또는 x+k
  String _lim12DenAt(int r) => _lim12LinAt(r);

  /// 기본형: (x−a)·( A/(x−a) − B/(x−b) ) → A   (b≠a, A≠0)
  MathProblem _lim12DiffFracFinite(int index) {
    final a = _random.nextInt(5) - 2; // -2..2
    var b = _random.nextInt(5) - 2;
    if (b == a) b = a + (a >= 2 ? -1 : 1);
    final A = _pickNonZero(4);
    var B = _pickNonZero(3);
    // 가끔 같은 분모 형태 A/(x−a)−C/(x−a) → A−C
    final sameDen = index % 5 == 0;
    late String fLab;
    late int lim;
    late String rewrite;
    late String explCore;

    if (sameDen) {
      var C = _pickNonZero(3);
      if (C == A) C = A + 1;
      lim = A - C;
      final lin = _lim12LinAt(a);
      final f1 = _fracPoly('$A', lin);
      final f2 = _fracPoly('$C', lin);
      fLab = '($lin)·($f1-$f2)';
      rewrite = '${A - C}';
      explCore =
          '같은 분모:\n'
          '  $f1-$f2 = ${A - C}/($lin)\n'
          '  f(x) = ($lin)·($rewrite)/($lin) = $rewrite  (x≠$a)\n'
          '→ lim = $lim';
    } else {
      lim = A;
      final lin = _lim12LinAt(a);
      final denB = _lim12DenAt(b);
      final f1 = _fracPoly('$A', lin);
      final f2 = _fracPoly('$B', denB);
      fLab = '($lin)·($f1-$f2)';
      // (x-a)(A/(x-a) - B/(x-b)) = A - B(x-a)/(x-b) → A
      rewrite = '$A - ${B == 1 ? '' : B == -1 ? '-' : '$B'}($lin)/($denB)';
      explCore =
          '통분·전개:\n'
          '  f(x) = ($lin)·($f1-$f2)\n'
          '       = $A - ${B}($lin)/($denB)\n'
          'x→$a 이면 둘째 항 → 0\n'
          '→ lim = $A';
    }

    final limQ = _limOf('x→$a', 'f(x)');
    return _choice(
      question:
          '다음 함수에 대하여\n'
          'f(x)=$fLab\n'
          '$limQ 의 값은?',
      correct: '$lim',
      distractors: [
        '0',
        '∞',
        '-∞',
        '$A',
        '${lim + 1}',
        '${lim - 1}',
        '없다',
        '$B',
      ],
      explanation:
          '【0·∞ · 일차식·(분수−분수) · 유한 수렴】\n'
          'f(x)=$fLab\n'
          'x→$a : 일차식 → 0 , (분수−분수) → ±∞\n'
          '→ 0·∞ 부정형 (0이라 단정 금지)\n\n'
          '$explCore\n\n'
          '※ 약분·정리 후에야 극한값이 확정돼.',
      // extras: null
    );
  }

  /// (x−a)·( A/(x−b) − B/(x−c) ) → 0  (b,c ≠ a: 분수차는 유한)
  MathProblem _lim12DiffFracToZero(int index) {
    final a = _random.nextInt(5) - 2;
    final db = _random.nextBool() ? 1 : 2;
    final dc = _random.nextBool() ? -1 : -2;
    final b = a + db;
    final c = a + dc;
    final A0 = 1 + _random.nextInt(2);
    final B0 = 1 + _random.nextInt(2);
    final A = A0 * db;
    final B = B0 * dc;
    final lin = _lim12LinAt(a);
    final f1 = _fracPoly('$A', _lim12DenAt(b));
    final f2 = _fracPoly('$B', _lim12DenAt(c));
    final fLab = '($lin)·($f1-$f2)';
    final limQ = _limOf('x→$a', 'f(x)');
    // A/(a-b)-B/(a-c) = -A0 - (-B0) = B0-A0  (정수)
    final finite = B0 - A0;
    final diffStr = '$finite';

    return _choice(
      question:
          '다음 함수에 대하여\n'
          'f(x)=$fLab\n'
          '$limQ 의 값은?',
      correct: '0',
      distractors: [
        '∞',
        '-∞',
        '$A',
        '$B',
        diffStr,
        '없다',
        '1',
      ],
      explanation:
          '【0·∞ 가 아닌 경우 · 곱 → 0】\n'
          'f(x)=$fLab\n'
          'x→$a 일 때\n'
          '· 일차식 ($lin) → 0\n'
          '· 분수−분수 → $diffStr  (유한, 분모 $b,$c ≠ $a)\n\n'
          '0 × (유한) = 0\n'
          '→ lim = 0\n\n'
          '※ “0·∞ 부정형”이 되려면 한쪽이 ∞여야 해.',
    );
  }

  /// (x−a)·( A/(x−a)³ − B/(x−a)³ ) = (A−B)/(x−a)² → ±∞
  MathProblem _lim12DiffFracToInf(int index) {
    final a = _random.nextInt(5) - 2;
    var A = _pickNonZero(3);
    var B = _pickNonZero(3);
    if (A == B) B = A + (A > 0 ? -1 : 1);
    final diff = A - B;
    final correct = diff > 0 ? '∞' : '-∞';
    final lin = _lim12LinAt(a);
    // (x−a)³ 표기
    final den3 = '($lin)³';
    final f1 = _fracPoly('$A', den3);
    final f2 = _fracPoly('$B', den3);
    final fLab = '($lin)·($f1-$f2)';
    final limQ = _limOf('x→$a', 'f(x)');

    return _choice(
      question:
          '다음 함수에 대하여\n'
          'f(x)=$fLab\n'
          '$limQ 의 값은?',
      correct: correct,
      distractors: [
        correct == '∞' ? '-∞' : '∞',
        '0',
        '$diff',
        '$A',
        '$B',
        '없다',
        '1',
      ],
      explanation:
          '【0·∞ · 정리 후 ±∞】\n'
          'f(x)=$fLab\n'
          '겉보기: 0 · ∞ 부정형\n\n'
          '정리:\n'
          '  $f1-$f2 = ${diff}/($lin)³\n'
          '  f(x) = ($lin)·($diff)/($lin)³ = $diff/($lin)²\n\n'
          'x→$a 이면 분모 → 0+ (제곱)\n'
          '분자 $diff ${diff > 0 ? '>0' : '<0'}\n'
          '→ lim = $correct\n\n'
          '※ 약분 뒤 차수 비교로 발산이 확정돼.',
    );
  }


  MathProblem _lim12ChooseForm(int index) {
    final a = index % 3;
    final A = 2 + (index % 3);
    var b = a == 0 ? 1 : 0;
    if (b == a) b = a + 1;
    final lin = _lim12LinAt(a);
    final f1 = _fracPoly('$A', lin);
    final f2 = _fracPoly('1', _lim12DenAt(b));
    final fLab = '($lin)·($f1-$f2)';
    final limQ = _limOf('x→$a', 'f(x)');
    return _choice(
      question:
          '다음 함수에 대하여\n'
          'f(x)=$fLab\n'
          '$limQ 의 겉보기 형태로 알맞은 것은?',
      correct: '0·∞ 부정형',
      distractors: [
        '0/0 부정형',
        '∞−∞ 부정형',
        '0×유한 → 바로 0',
        '대입하면 끝',
        '∞/∞',
      ],
      explanation:
          '【0·∞ · 형태】\n'
          'x→$a : 일차식 → 0 , 한쪽 분수 → ±∞\n'
          '→ 0·∞ 부정형. 전개·약분 후에야 값이 확정돼.',
    );
  }

  MathProblem _lim12CommonMistake(int index) {
    final a = 1 + (index % 2);
    final A = 3;
    final lin = _lim12LinAt(a);
    final other = a == 1 ? 0 : 1;
    final f1 = _fracPoly('$A', lin);
    final f2 = _fracPoly('1', _lim12DenAt(other));
    final fLab = '($lin)·($f1-$f2)';
    final limQ = _limOf('x→$a', 'f(x)');
    return _choice(
      question:
          '다음 함수에 대하여\n'
          'f(x)=$fLab\n'
          '$limQ 을 보고 “0을 곱했으니 0”이라고 하면?',
      correct: '틀리다. 0·∞ 이므로 전개·약분해야 한다',
      distractors: [
        '맞다. 0을 곱하면 항상 0',
        '맞다. 답이 ∞',
        '0/0 이므로 약분만 하면 된다',
        '대입하면 3',
        '없다',
      ],
      explanation:
          '【0·∞ · 자주 하는 실수】\n'
          '겉보기 0·∞. 0을 곱했다고 0이 아니야.\n'
          '전개하면 $A − (x−$a)/(다른 분모) → lim = $A.',
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-13  샌드위치 정리 (조임 정리)
  // f(x) ≤ g(x) ≤ h(x) 이고 lim f = lim h = L 이면 lim g = L
  // ══════════════════════════════════════════════════════════

  MathProblem _lim13SqueezeAt(int index) {
    switch (index % 8) {
      case 0:
        return _lim13EqualLimits(index);
      case 1:
        return _lim13UnequalLimits(index);
      case 2:
        return _lim13InfinityZero(index);
      case 3:
        return _lim13Concept(index);
      case 4:
        return _lim13NumericBound(index);
      case 5:
        return _lim13WithApproach(index);
      case 6:
        return _lim13CannotDetermine(index);
      default:
        return _lim13ClassicSinStyle(index);
    }
  }

  /// lim f = lim h = L → lim g = L
  MathProblem _lim13EqualLimits(int index) {
    final rng = Random(1300 + index * 41);
    final a = rng.nextInt(5) - 2; // approach point
    final L = rng.nextInt(7) - 3;
    final ap = a == 0 ? 'x→0' : 'x→$a';
    final limF = _limOf(ap, 'f(x)');
    final limG = _limOf(ap, 'g(x)');
    final limH = _limOf(ap, 'h(x)');
    return _choice(
      question:
          '함수 f, g, h 가 $ap 일 때(해당 점 근방) 다음을 만족한다.\n'
          '  f(x) ≤ g(x) ≤ h(x)\n'
          '조건 ①  $limF = $L\n'
          '조건 ②  $limH = $L\n'
          '이때 $limG 의 값은?',
      correct: '$L',
      distractors: [
        '${L + 1}',
        '${L - 1}',
        '0',
        '없다',
        '∞',
        '${2 * L}',
      ],
      explanation:
          '【샌드위치 정리】\n'
          '근방에서 f(x) ≤ g(x) ≤ h(x) 이고\n'
          '  $limF = $L\n'
          '  $limH = $L  (양끝 동일)\n'
          '이면\n'
          '  $limG = $L\n\n'
          'g가 f와 h 사이에 끼여 있고\n'
          '양끝 극한이 같으면 g도 그 값으로 수렴해.',
    );
  }

  /// lim f ≠ lim h → 확정 불가
  MathProblem _lim13UnequalLimits(int index) {
    final rng = Random(1310 + index * 43);
    final Lf = rng.nextInt(4) - 1;
    var Lh = Lf + 1 + rng.nextInt(3);
    if (Lh == Lf) Lh = Lf + 2;
    final a = 1 + rng.nextInt(3);
    final ap = 'x→$a';
    final limF = _limOf(ap, 'f(x)');
    final limG = _limOf(ap, 'g(x)');
    final limH = _limOf(ap, 'h(x)');
    return _choice(
      question:
          '함수 f, g, h 가 $ap 일 때(해당 점 근방)\n'
          '  f(x) ≤ g(x) ≤ h(x)\n'
          '조건 ①  $limF = $Lf\n'
          '조건 ②  $limH = $Lh\n'
          '이때 $limG 에 대해 옳은 것은?',
      correct: '확정할 수 없다',
      distractors: [
        '$Lf',
        '$Lh',
        '${(Lf + Lh) ~/ 2}',
        '0',
        '∞',
        '없다',
      ],
      explanation:
          '【샌드위치 조건 실패】\n'
          'f(x) ≤ g(x) ≤ h(x) 이어도\n'
          '  $limF = $Lf\n'
          '  $limH = $Lh\n'
          '처럼 양끝 극한이 다르면\n'
          '$limG 를 한 값으로 단정할 수 없어.\n\n'
          '샌드위치 정리는\n'
          '  $limF = $limH (= L)\n'
          '일 때만 $limG = L 을 보장해.',
    );
  }

  /// x→∞ : 0에 끼인 경우 등
  MathProblem _lim13InfinityZero(int index) {
    final rng = Random(1320 + index * 47);
    final type = index % 3;
    if (type == 0) {
      final c = 1 + rng.nextInt(4);
      return _choice(
        question:
            'x > 1 에서\n'
            '  0 ≤ g(x) ≤ $c/x\n'
            '일 때 ${_limOf('x→∞', 'g(x)')} 의 값은?',
        correct: '0',
        distractors: [
          '$c',
          '1',
          '∞',
          '없다',
          '확정할 수 없다',
          '-1',
        ],
        explanation:
            '【샌드위치 · x→∞】\n'
            '0 ≤ g(x) ≤ $c/x\n'
            'lim_{x→∞} 0 = 0\n'
            'lim_{x→∞} ($c/x) = 0\n'
            '→ lim_{x→∞} g(x) = 0',
      );
    }
    if (type == 1) {
      return _choice(
        question:
            '모든 x ≠ 0 에서\n'
            '  −|x| ≤ g(x) ≤ |x|\n'
            '일 때 ${_limOf('x→0', 'g(x)')} 의 값은?',
        correct: '0',
        distractors: [
          '1',
          '-1',
          '∞',
          '없다',
          '확정할 수 없다',
          '2',
        ],
        explanation:
            '【샌드위치 · x→0】\n'
            '−|x| ≤ g(x) ≤ |x|\n'
            'lim_{x→0} (−|x|) = lim_{x→0} |x| = 0\n'
            '→ lim_{x→0} g(x) = 0',
      );
    }
    final k = 2 + rng.nextInt(3);
    return _choice(
      question:
          'x→∞ 일 때\n'
          '  $k ≤ g(x) ≤ $k + 1/x\n'
          '이면 ${_limOf('x→∞', 'g(x)')} 의 값은?',
      correct: '$k',
      distractors: [
        '${k + 1}',
        '0',
        '∞',
        '1',
        '확정할 수 없다',
        '${k - 1}',
      ],
      explanation:
          '【샌드위치 · 상수로 조이기】\n'
          'lim_{x→∞} $k = $k\n'
          'lim_{x→∞} ($k + 1/x) = $k\n'
          '→ lim_{x→∞} g(x) = $k',
    );
  }

  MathProblem _lim13Concept(int index) {
    const ap = 'x→a';
    final limF = _limOf(ap, 'f(x)');
    final limG = _limOf(ap, 'g(x)');
    final limH = _limOf(ap, 'h(x)');
    switch (index % 3) {
      case 0:
        return _choice(
          question:
              '샌드위치 정리(조임 정리):\n'
              'a 근방에서 f(x) ≤ g(x) ≤ h(x) 일 때\n'
              '결론으로 옳은 것은?',
          correct:
              '$limF = $limH = L 이면 $limG = L',
          distractors: [
            '$limF < $limH 이면 $limG 는 그 사이 아무 값',
            'f(x) ≤ g(x) ≤ h(x) 만 있으면 항상 $limG = 0',
            '$limG 는 항상 없다',
            '$limF ≠ $limH 여도 $limG = $limF',
            '연속일 때만 성립',
          ],
          explanation:
              '【샌드위치 정리 · 정의】\n'
              'a 근방에서 (또는 x→∞ 등)\n'
              '  f(x) ≤ g(x) ≤ h(x)\n'
              '이고\n'
              '  $limF = L\n'
              '  $limH = L  (양끝 동일·유한)\n'
              '이면\n'
              '  $limG = L\n\n'
              '접근 구간(x→a 등)과 양끝 함수 f, h를\n'
              '빠짐없이 써야 해.',
        );
      case 1:
        return _choice(
          question:
              'a 근방에서 f(x) ≤ g(x) ≤ h(x) 이고\n'
              '조건 ①  ${_limOf(ap, 'f(x)')} = 2\n'
              '조건 ②  ${_limOf(ap, 'h(x)')} = 2\n'
              '일 때 ${_limOf(ap, 'g(x)')} 의 값은?',
          correct: '2',
          distractors: [
            '0',
            '1',
            '확정할 수 없다',
            '∞',
            '없다',
          ],
          explanation:
              '【샌드위치 적용】\n'
              '${_limOf(ap, 'f(x)')} = ${_limOf(ap, 'h(x)')} = 2\n'
              '→ ${_limOf(ap, 'g(x)')} = 2',
        );
      default:
        return _choice(
          question:
              '다음 중 샌드위치 정리로\n'
              '${_limOf(ap, 'g(x)')} 를 바로 구할 수 있는 상황은?',
          correct:
              'f(x) ≤ g(x) ≤ h(x) 이고 '
              '${_limOf(ap, 'f(x)')} = ${_limOf(ap, 'h(x)')} = 5',
          distractors: [
            'f(x) ≤ g(x) ≤ h(x) 이고 '
                '${_limOf(ap, 'f(x)')} = 1, '
                '${_limOf(ap, 'h(x)')} = 4',
            'g만 주어지고 부등식 없음',
            '${_limOf(ap, 'f(x)')} = ∞, '
                '${_limOf(ap, 'h(x)')} = ∞',
            'f(x) > g(x) > h(x) (역방향만, 극한 정보 없음)',
            '${_limOf(ap, 'f(x)')} 가 존재하지 않음',
          ],
          explanation:
              '【샌드위치 조건】\n'
              '① f(x) ≤ g(x) ≤ h(x)\n'
              '② $limF , $limH 가 존재하고 같은 유한값 L\n'
              '→ $limG = L\n\n'
              '양끝 극한이 다르거나 ∞만 같으면\n'
              '고교 기본 샌드위치로 g를 확정하기 어려워.',
        );
    }
  }

  /// 수치 구간으로 끼인 g
  MathProblem _lim13NumericBound(int index) {
    final rng = Random(1340 + index * 53);
    final a = rng.nextInt(4);
    final L = rng.nextInt(5);
    final eps = 1 + rng.nextInt(2); // 표현용
    return _choice(
      question:
          'x→$a 일 때 (x≠$a)\n'
          '  $L − |x−$a| ≤ g(x) ≤ $L + |x−$a|\n'
          '이면 ${_limOf('x→$a', 'g(x)')} 의 값은?',
      correct: '$L',
      distractors: [
        '${L + 1}',
        '${L - 1}',
        '0',
        '없다',
        '확정할 수 없다',
        '$eps',
      ],
      explanation:
          '【샌드위치 · 절댓값 조임】\n'
          'lim_{x→$a} ($L − |x−$a|) = $L\n'
          'lim_{x→$a} ($L + |x−$a|) = $L\n'
          '(|x−$a|→0 이므로 양끝이 $L로 모여)\n'
          '→ lim_{x→$a} g(x) = $L',
    );
  }

  MathProblem _lim13WithApproach(int index) {
    final rng = Random(1350 + index * 59);
    final L = rng.nextInt(6) - 2;
    final d = 1 + rng.nextInt(3);
    return _choice(
      question:
          'x→3 근방에서\n'
          '  $L−|x−3| ≤ g(x) ≤ $L+|x−3|\n'
          '일 때 ${_limOf('x→3', 'g(x)')} 는?',
      correct: '$L',
      distractors: [
        '${L + d}',
        '${L - d}',
        '0',
        '3',
        '확정할 수 없다',
      ],
      explanation:
          '【샌드위치 적용】\n'
          '하한·상한의 극한이 모두 $L 이면\n'
          '그 사이에 있는 g 의 극한도 $L 이야.',
    );
  }

  MathProblem _lim13CannotDetermine(int index) {
    final type = index % 2;
    if (type == 0) {
      const ap = 'x→1';
      final limF = _limOf(ap, 'f(x)');
      final limG = _limOf(ap, 'g(x)');
      final limH = _limOf(ap, 'h(x)');
      return _choice(
        question:
            'a=1 근방에서 f(x) ≤ g(x) ≤ h(x) 이고\n'
            '조건 ①  $limF = 0\n'
            '조건 ②  $limH = 2\n'
            '일 때 $limG 의 값은?',
        correct: '확정할 수 없다',
        distractors: [
          '0',
          '1',
          '2',
          '∞',
          '없다',
        ],
        explanation:
            '【샌드위치 · 양끝 불일치】\n'
            '조건 ① $limF = 0\n'
            '조건 ② $limH = 2\n'
            '(조건 ②는 h(x)의 극한 — f(x)가 아님)\n'
            '0 ≠ 2 이므로 샌드위치 결론 적용 불가.\n'
            'g는 0과 2 사이에서 여러 가능성이 있어.',
      );
    }
    const ap0 = 'x→0';
    final limG0 = _limOf(ap0, 'g(x)');
    return _choice(
      question:
          '−1 ≤ g(x) ≤ 1 만 알려져 있고\n'
          '다른 극한 정보가 없을 때\n'
          '$limG0 는?',
      correct: '확정할 수 없다',
      distractors: [
        '0',
        '1',
        '-1',
        '없다',
        '∞',
      ],
      explanation:
          '【샌드위치 · 정보 부족】\n'
          '상수 −1, 1 로 끼여 있어도\n'
          'lim_{x→0} (−1) ≠ lim_{x→0} 1 이므로\n'
          '샌드위치로 $limG0 를 정할 수 없어.\n'
          '(양끝 극한이 같은 유한값이어야 함)',
    );
  }

  /// |sin| 스타일 또는 x sin 형태 직관 (고교)
  MathProblem _lim13ClassicSinStyle(int index) {
    final type = index % 3;
    if (type == 0) {
      return _choice(
        question:
            '모든 x ≠ 0 에서\n'
            '  −|x| ≤ x·sin(1/x) ≤ |x|\n'
            '이 성립할 때\n'
            '${_limOf('x→0', 'x·sin(1/x)')} 의 값은?',
        correct: '0',
        distractors: [
          '1',
          '-1',
          '없다',
          '∞',
          '확정할 수 없다',
        ],
        explanation:
            '【샌드위치 · 고전 예】\n'
            '−|x| ≤ x sin(1/x) ≤ |x|\n'
            'lim_{x→0} (−|x|) = lim_{x→0} |x| = 0\n'
            '→ 샌드위치 정리로 lim_{x→0} x·sin(1/x) = 0\n'
            '(sin(1/x) 자체는 진동해도 곱 x 가 0으로 조임)',
      );
    }
    if (type == 1) {
      return _choice(
        question:
            '0 근방에서 (x≠0)\n'
            '  1 − x² ≤ g(x) ≤ 1 + x²\n'
            '일 때 ${_limOf('x→0', 'g(x)')} 는?',
        correct: '1',
        distractors: [
          '0',
          '2',
          '-1',
          '없다',
          '확정할 수 없다',
        ],
        explanation:
            '【샌드위치 · 다항 조임】\n'
            'lim_{x→0} (1−x²) = lim_{x→0} (1+x²) = 1\n'
            '→ lim_{x→0} g(x) = 1',
      );
    }
    return _choice(
      question:
          'x→∞ 에서\n'
          '  3 − 1/x ≤ g(x) ≤ 3 + 2/x\n'
          '일 때 ${_limOf('x→∞', 'g(x)')} 는?',
      correct: '3',
      distractors: [
        '0',
        '2',
        '5',
        '∞',
        '확정할 수 없다',
      ],
      explanation:
          '【샌드위치 · x→∞】\n'
          'lim_{x→∞} (3−1/x) = lim_{x→∞} (3+2/x) = 3\n'
          '→ lim_{x→∞} g(x) = 3',
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-14  극한의 사칙연산 (이미 쓴 규칙 정리)
  // ══════════════════════════════════════════════════════════

  MathProblem _lim14LawsAt(int index) {
    final rng = Random(1400 + index * 67);
    final a = rng.nextInt(5) - 2;
    final ap = a == 0 ? 'x→0' : 'x→$a';
    final limF = _limOf(ap, 'f(x)');
    final limG = _limOf(ap, 'g(x)');
    final Lf = 1 + rng.nextInt(5);
    final Lg = rng.nextInt(6) - 2;
    switch (index % 10) {
      case 0:
        final ans = Lf + Lg;
        return _choice(
          question:
              '$limF = $Lf, $limG = $Lg 일 때\n'
              '${_limOf(ap, '{f(x)+g(x)}')} 의 값은?',
          correct: '$ans',
          distractors: [
            '$Lf',
            '$Lg',
            '${Lf - Lg}',
            '${Lf * Lg}',
            '없다',
          ],
          explanation:
              '【극한의 합】\n'
              '${_limOf(ap, '{f(x)+g(x)}')} = $limF + $limG\n'
              '  = $Lf + ${_par(Lg)} = ${_neg(ans)}\n'
              '(각 극한이 유한으로 존재할 때)',
        );
      case 1:
        final ans1 = Lf - Lg;
        return _choice(
          question:
              '$limF = $Lf, $limG = $Lg 일 때\n'
              '${_limOf(ap, '{f(x)−g(x)}')} 의 값은?',
          correct: '$ans1',
          distractors: [
            '${Lg - Lf}',
            '${Lf + Lg}',
            '$Lf',
            '0',
            '없다',
          ],
          explanation:
              '【극한의 차】\n'
              '${_limOf(ap, '{f(x)−g(x)}')} = $limF − $limG = $Lf − ${_par(Lg)} = ${_neg(ans1)}',
        );
      case 2:
        final c = 2 + rng.nextInt(4);
        final ans2 = c * Lf;
        return _choice(
          question:
              '$limF = $Lf 일 때\n'
              '${_limOf(ap, '{$c·f(x)}')} 의 값은?',
          correct: '$ans2',
          distractors: [
            '$Lf',
            '$c',
            '${c + Lf}',
            '0',
            '없다',
          ],
          explanation:
              '【상수배】\n'
              '${_limOf(ap, '{$c·f(x)}')} = $c · $limF = $c·$Lf = $ans2',
        );
      case 3:
        final ans3 = Lf * Lg;
        return _choice(
          question:
              '$limF = $Lf, $limG = $Lg 일 때\n'
              '${_limOf(ap, '{f(x)·g(x)}')} 의 값은?',
          correct: '$ans3',
          distractors: [
            '${Lf + Lg}',
            '$Lf',
            '$Lg',
            '0',
            '없다',
          ],
          explanation:
              '【곱의 극한】\n'
              '${_limOf(ap, '{f(x)·g(x)}')} = ($limF)·($limG) = $Lf·${_par(Lg)} = ${_neg(ans3)}',
        );
      case 4:
        final den = Lg == 0 ? (Lg + 2) : Lg;
        final num = Lf;
        final g = _gcd(num.abs(), den.abs());
        final n = num ~/ g;
        final d = den ~/ g;
        final correct = d == 1
            ? '$n'
            : d == -1
                ? '${-n}'
                : (d < 0 ? '${-n}/${-d}' : '$n/$d');
        return _choice(
          question:
              '$limF = $num, $limG = $den 일 때\n'
              '${_limOf(ap, '{f(x)/g(x)}')} 의 값은?',
          correct: correct,
          distractors: [
            '${num + den}',
            '$num',
            '$den',
            '0',
            '없다',
          ],
          explanation:
              '【몫의 극한】\n'
              '$limG ≠ 0 이면\n'
              '${_limOf(ap, '{f(x)/g(x)}')} = ($limF)/($limG) = $num/${_par(den)} = $correct',
        );
      case 6:
        return _choice(
          question:
              '${_limOf('x→0', 'f(x)')}=1, ${_limOf('x→0', 'g(x)')}=0 일 때\n'
              '${_limOf('x→0', '{f(x)/g(x)}')} 에 대한 설명으로 옳은 것은?',
          correct: '사칙 공식만으로 정할 수 없다',
          distractors: [
            '1/0 이므로 ∞',
            '항상 0',
            '항상 1',
            '항상 없다',
            '${_limOf('x→0', 'f(x)')} / ${_limOf('x→0', 'g(x)')} = 1',
          ],
          explanation:
              '【안 되는 사칙 · 몫】\n'
              '${_limOf('x→0', 'g(x)')}=0 이면 ${_limOf('x→0', '{f(x)/g(x)}')} 는 0/0 또는 ±∞.\n'
              '사칙 공식(A/B, B≠0)을 쓸 수 없어.',
        );
      case 7:
        return _choice(
          question:
              'x→0 에서 f(x)=1/x, g(x)=−1/x 일 때\n'
              '옳은 것은?',
          correct:
              '${_limOf('x→0', 'f(x)')}, ${_limOf('x→0', 'g(x)')} 없어도 '
              '${_limOf('x→0', '{f(x)+g(x)}')}=0',
          distractors: [
            '${_limOf('x→0', '{f(x)+g(x)}')} 도 없다',
            '${_limOf('x→0', 'f(x)')}=∞ 이므로 합은 ∞',
            '사칙으로 ${_limOf('x→0', 'f(x)')}+${_limOf('x→0', 'g(x)')}',
            '${_limOf('x→0', '{f(x)+g(x)}')}=∞−∞=0 이라 단정',
            '둘 다 0',
          ],
          explanation:
              '【반례 · 역은 거짓】\n'
              'f(x)+g(x)=0 → ${_limOf('x→0', '{f(x)+g(x)}')}=0.\n'
              '각 극한이 없어도 합의 극한은 있을 수 있어.\n'
              '∞−∞ 로 단정하면 안 돼.',
        );
      case 8:
        return _choice(
          question: '다음 중 사칙 공식을 바로 써도 되는 것은?',
          correct:
              '${_limOf('x→a', 'f(x)')}=3, ${_limOf('x→a', 'g(x)')}=2 일 때 '
              '${_limOf('x→a', '{f(x)−g(x)}')}',
          distractors: [
            '0/0 꼴의 유리식',
            '∞−∞ 꼴의 무리식',
            '0·∞ 꼴',
            '${_limOf('x→a', 'g(x)')}=0 인 몫',
            '한쪽만 발산하는 합',
          ],
          explanation:
              '【되는/안 되는 사칙】\n'
              '둘 다 유한일 때만 합·차·곱·(몫은 분모≠0).\n'
              '부정형은 10·11·12에서 먼저 변형해.',
        );
      default:
        return _choice(
          question: '극한의 사칙연산에 대한 설명으로 옳은 것은?',
          correct:
              '${_limOf('x→a', 'f(x)')}, ${_limOf('x→a', 'g(x)')} 가 존재하면 '
              '${_limOf('x→a', '{f(x)+g(x)}')}='
              '${_limOf('x→a', 'f(x)')}+${_limOf('x→a', 'g(x)')}',
          distractors: [
            '${_limOf('x→a', 'g(x)')} = 0 이어도 ${_limOf('x→a', '{f(x)/g(x)}')}는 항상 존재',
            '${_limOf('x→a', 'f(x)')} 가 없어도 '
                '${_limOf('x→a', '{f(x)+g(x)}')}는 ${_limOf('x→a', 'g(x)')} 와 같다',
            '극한의 곱은 항상 0',
            '상수배는 극한에 영향 없다',
            '사칙연산은 연속일 때만 성립',
          ],
          explanation:
              '【정리】\n'
              '${_limOf('x→a', 'f(x)')}, ${_limOf('x→a', 'g(x)')} 가 (유한으로) 존재할 때\n'
              '합·차·곱·상수배가 성립해.\n'
              '몫은 ${_limOf('x→a', 'g(x)')} ≠ 0 일 때만이야.',
        );
    }
  }

  // ══════════════════════════════════════════════════════════
  // H-LIM-15  sin x / x 와 삼각 극한
  // ══════════════════════════════════════════════════════════

  MathProblem _lim15SinxOverXAt(int index) {
    switch (index % 12) {
      case 0:
        return _choice(
          question: 'lim_{x→0} (sin x)/x 의 값은? (x는 라디안)',
          correct: '1',
          distractors: [
            '0',
            '∞',
            '없다',
            'π',
            '1/2',
          ],
          explanation:
              '【기본 공식】\n'
              'lim_{x→0} (sin x)/x = 1\n'
              '(라디안 단위. 샌드위치 정리로 증명)',
        );
      case 1:
        return _choice(
          question: 'lim_{x→0} (tan x)/x 의 값은?',
          correct: '1',
          distractors: [
            '0',
            '∞',
            '없다',
            '2',
            '1/2',
          ],
          explanation:
              '【유도】\n'
              '(tan x)/x = (sin x)/x · 1/cos x\n'
              '→ 1 · 1/1 = 1 (x→0)',
        );
      case 2:
        final k = 2 + index % 3; // 2,3,4
        return _choice(
          question: 'lim_{x→0} (sin ${k}x)/x 의 값은?',
          correct: '$k',
          distractors: [
            '1',
            '0',
            '${k * k}',
            '1/$k',
            '없다',
          ],
          explanation:
              '【치환】\n'
              '(sin ${k}x)/x = $k · (sin ${k}x)/(${k}x)\n'
              't=${k}x→0 이면 (sin t)/t → 1\n'
              '→ lim = $k · 1 = $k',
        );
      case 3:
        return _choice(
          question: 'lim_{x→0} (sin 3x)/(sin 5x) 의 값은?',
          correct: '3/5',
          distractors: [
            '5/3',
            '1',
            '0',
            '3',
            '5',
          ],
          explanation:
              '【비】\n'
              '(sin 3x)/(sin 5x)\n'
              '  = 3/5 · [(sin 3x)/(3x)] / [(sin 5x)/(5x)]\n'
              'x→0 → 3/5 · 1/1 = 3/5',
        );
      case 4:
        return _choice(
          question: 'lim_{x→0} (1−cos x)/x² 의 값은?',
          correct: '1/2',
          distractors: [
            '0',
            '1',
            '2',
            '없다',
            '∞',
          ],
          explanation:
              '【반각·공식】\n'
              '1−cos x = 2 sin²(x/2)\n'
              '(1−cos x)/x² = 2·[sin(x/2)/(x)]² · (1/2 정리)\n'
              '  = (1/2)·[(sin(x/2))/(x/2)]² → 1/2',
        );
      case 5:
        return _choice(
          question:
              'lim_{x→0} (sin x)/x = 1 을 이용할 때\n'
              '단위에 대한 설명으로 옳은 것은?',
          correct: 'x는 라디안이어야 한다',
          distractors: [
            'x는 도(°)여도 같다',
            '단위와 무관하다',
            'x는 반드시 정수',
            'x→∞ 일 때만 성립',
            'sin 대신 cos만 가능',
          ],
          explanation:
              '【주의】\n'
              '공식 lim_{x→0} (sin x)/x = 1 은\n'
              '라디안 단위에서 성립해.',
        );
      case 6:
        return _choice(
          question: 'lim_{x→0} x/(sin x) 의 값은?',
          correct: '1',
          distractors: [
            '0',
            '∞',
            '없다',
            '-1',
            '1/2',
          ],
          explanation:
              '【역수】\n'
              'x/(sin x) = 1 / [(sin x)/x] → 1/1 = 1',
        );
      case 7:
        final aa = 2 + index % 3;
        final bb = aa == 3 ? 5 : 3;
        final ans = _fmtRatioAnswer(aa, bb);
        return _choice(
          question: 'lim_{x→0} (sin ${aa}x)/(sin ${bb}x) 의 값은?',
          correct: ans,
          distractors: [
            _fmtRatioAnswer(bb, aa),
            '1',
            '0',
            '$aa',
            '$bb',
          ],
          explanation:
              '【비 · 계수】\n'
              '(sin ${aa}x)/(sin ${bb}x)\n'
              '  = $aa/$bb · [(sin ${aa}x)/(${aa}x)] / [(sin ${bb}x)/(${bb}x)]\n'
              '→ $ans',
        );
      case 8:
        return _choice(
          question: 'lim_{x→0} (1−cos x)/x 의 값은?',
          correct: '0',
          distractors: [
            '1',
            '1/2',
            '∞',
            '없다',
            '2',
          ],
          explanation:
              '【1−cos x】\n'
              '(1−cos x)/x = x · (1−cos x)/x² → 0 · (1/2) = 0\n'
              '※ 0/0 을 0이라 단정한 것이 아님.',
        );
      case 9:
        return _choice(
          question: 'lim_{x→0} (1−cos 2x)/x² 의 값은?',
          correct: '2',
          distractors: [
            '1/2',
            '1',
            '4',
            '0',
            '없다',
          ],
          explanation:
              '【1−cos kx】\n'
              '(1−cos 2x)/x² = 4 · (1−cos 2x)/(2x)² → 4 · (1/2) = 2',
        );
      case 10:
        return _choice(
          question: 'lim_{x→0} (tan 3x)/x 의 값은?',
          correct: '3',
          distractors: [
            '1',
            '0',
            '1/3',
            '없다',
            '9',
          ],
          explanation:
              '【tan · 계수】\n'
              '(tan 3x)/x = 3 · (tan 3x)/(3x) → 3 · 1 = 3',
        );
      default:
        return _choice(
          question:
              'lim_{x→0} (sin x)/x 를 x=0 대입만으로 구하면?',
          correct: '0/0 이라 불가. 답은 1',
          distractors: [
            '0 이다',
            '1을 대입하면 된다',
            '∞ 이다',
            '도(°)로 계산한다',
            '없다',
          ],
          explanation:
              '【자주 하는 실수】\n'
              '대입하면 0/0 (부정형). 답은 공식 1.\n'
              '계수를 맞춘 뒤 sin□/□ → 1 을 써.',
        );
    }
  }

  // ══════════════════════════════════════════════════════════
  // H-CONT-01~10  연속

  // ══════════════════════════════════════════════════════════

  int _contSeed(int level, int index) => level * 10007 + index * 97;

  MathProblem _cont1At(int index) {
    final rng = Random(_contSeed(1, index));
    final a = 1 + rng.nextInt(5);
    final L = rng.nextInt(7) - 3;
    final kind = index % 8;
    switch (kind) {
      case 0:
        return _choice(
          question: '함수 f가 x=$a 에서 연속이기 위한 조건으로 옳은 것은?',
          correct: 'lim 존재, f($a) 정의, lim=f($a)',
          distractors: [
            'lim만 존재하면 됨',
            'f($a)만 정의되면 됨',
            '좌극한=우극한이면 충분',
            'lim=∞ 이면 연속',
            'f($a)=0 이면 연속',
          ],
          explanation:
              '【연속의 뜻 · 세 조건】\n'
              'x=a 에서 연속 ⇔\n'
              '  ① f(a) 가 정의됨\n'
              '  ② lim_{x→a} f(x) 가 존재 (유한)\n'
              '  ③ lim_{x→a} f(x) = f(a)\n\n'
              '②는 좌극한=우극한(유한)을 포함해.',
        );
      case 1:
        // 연속: lim=L, f(a)=L
        return _choice(
          question:
              'lim_{x→$a} f(x) = $L 이고 f($a)=$L 일 때\n'
              'x=$a 에서 연속인가?',
          correct: '연속',
          distractors: [
            '불연속',
            '좌연속만',
            '우연속만',
            '극한이 없다',
            '판정 불가',
          ],
          explanation:
              '【판정】\n'
              '① f($a)=$L 정의, ② lim=$L 존재, ③ lim=f($a).\n'
              '세 조건 모두 성립 → x=$a 에서 연속.',
        );
      case 2:
        // ① 실패: f(a) 미정의
        return _choice(
          question:
              'lim_{x→$a} f(x) = $L 이고 f($a)가 정의되지 않을 때\n'
              'x=$a 에서 깨진 연속 조건은?',
          correct: 'f($a) 미정의',
          distractors: [
            '극한이 없음 (좌≠우)',
            'lim ≠ f($a)',
            '세 조건 모두 성립',
            '좌연속만 실패',
            '도함수가 없음',
          ],
          explanation:
              '【어느 조건이 깨졌나】\n'
              '극한 L=$L 은 있음 (② 성립).\n'
              'f($a) 가 없음 → 조건 ① 실패 → 불연속 (구멍).',
        );
      case 3:
        // ③ 실패: lim ≠ f(a)
        final fa = L + (rng.nextBool() ? 1 : -1) * (1 + rng.nextInt(3));
        return _choice(
          question:
              'lim_{x→$a} f(x) = $L, f($a)=$fa 일 때\n'
              'x=$a 에서 깨진 연속 조건은?',
          correct: 'lim ≠ f($a)',
          distractors: [
            'f($a) 미정의',
            '극한이 없음 (좌≠우)',
            '세 조건 모두 성립',
            '좌연속만 실패',
            '판정 불가',
          ],
          explanation:
              '【어느 조건이 깨졌나】\n'
              '① f($a)=$fa 정의, ② lim=$L 존재.\n'
              '$L ≠ $fa 이므로 ③ 실패 → 불연속 (제거 가능 후보).',
        );
      case 4:
        // ② 실패: 좌≠우
        final left = L - 1 - rng.nextInt(2);
        final right = L + 1 + rng.nextInt(2);
        return _choice(
          question:
              'lim_{x→$a-} f(x) = $left, '
              'lim_{x→$a+} f(x) = $right, '
              'f($a)=$L 일 때\n'
              'x=$a 에서 깨진 연속 조건은?',
          correct: '극한이 없음 (좌≠우)',
          distractors: [
            'f($a) 미정의',
            'lim ≠ f($a)',
            '세 조건 모두 성립',
            '우연속만 실패',
            '판정 불가',
          ],
          explanation:
              '【어느 조건이 깨졌나】\n'
              '좌극한 $left ≠ 우극한 $right → 극한 없음 (② 실패).\n'
              'f($a)=$L 이 있어도 연속이 아니야. (비약)',
        );
      case 5:
        final m = 1 + rng.nextInt(3);
        final c = rng.nextInt(5) - 2;
        final fa = m * a + c;
        final expr = _linExpr(m, c);
        return _choice(
          question: 'f(x)=$expr 에 대하여 x=$a 에서 연속인가?',
          correct: '연속',
          distractors: [
            '불연속',
            '좌극한만 존재',
            'f($a) 미정의',
            '극한이 ∞',
            '판정 불가',
          ],
          explanation:
              '【다항·일차】\n'
              '일차함수는 모든 실수에서 연속.\n'
              'lim_{x→$a} f(x) = f($a) = $fa.',
        );
      case 6:
        return _choice(
          question: '다음 중 x=0 에서 연속인 함수는?',
          correct: 'f(x)=x²+1',
          distractors: [
            'f(x)=1/x',
            'f(x)=|x|/x (x≠0), f(0)=0',
            'f(x)=1/x²',
            'f(x)=(x−1)/x',
            '수직점근선이 있는 유리함수 at 점근선',
          ],
          explanation:
              '【비교】\n'
              'x²+1 은 다항 → 모든 점에서 연속 (x=0 포함).\n'
              '1/x, 1/x² 는 x=0 에서 미정의·무한 불연속.\n'
              '|x|/x 는 좌·우 극한이 달라 비약 불연속.',
        );
      default:
        return _choice(
          question:
              'lim_{x→$a-} f(x) = lim_{x→$a+} f(x) = $L 이고\n'
              'f($a)=$L 이면?',
          correct: 'x=$a 에서 연속',
          distractors: [
            '좌연속만',
            '우연속만',
            '불연속',
            '극한 없음',
            '판정 불가',
          ],
          explanation:
              '【좌=우=f(a)】\n'
              '좌극한=우극한=$L 이므로 lim=$L,\n'
              'f($a)=$L → 연속의 세 조건 모두 성립.',
        );
    }
  }

  GeometryDiagramExtras _continuityReferenceGraph(String mode) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.rationalLimitGraph,
    labels: ['연속 판정 그래프', mode],
    markedSides: [
      'piece2',
      '1',
      '1',
      mode == 'jump' ? '2' : '1',
      mode == 'jump' ? '-1' : '1',
      '1',
      'none',
    ],
  );

  MathProblem _cont2At(int index) {
    final rng = Random(_contSeed(2, index));
    final a = 1 + rng.nextInt(6);
    final L = rng.nextInt(9) - 4;
    final type = index % 5;
    if (type == 0) {
      var left = L - 1 - rng.nextInt(3);
      var right = L + 1 + rng.nextInt(3);
      if (left == right) right = left + 2;
      return _choice(
        question:
            'lim_{x→$a-} f(x) = $left, '
            'lim_{x→$a+} f(x) = $right, '
            'f($a)=$L 일 때\n'
            'x=$a 에서 연속인가?',
        correct: '불연속',
        distractors: [
          '연속',
          '좌연속만',
          '우연속만',
          '판정 불가',
          '모든 점에서 연속',
        ],
        explanation:
            '【판정】\n'
            '좌극한 $left ≠ 우극한 $right → 극한 없음\n'
            '→ x=$a 에서 불연속 (비약). 깨진 조건: ② 극한 존재.',
        extras: _continuityReferenceGraph('jump'),
      );
    }
    if (type == 1) {
      return _choice(
        question:
            'lim_{x→$a} f(x) = $L 이고 f($a)가 정의되지 않을 때\n'
            'x=$a 에서 연속인가? 깨진 조건은?',
        correct: '불연속 · f(a) 미정의',
        distractors: [
          '연속',
          '불연속 · 극한 없음',
          '불연속 · lim≠f(a)',
          '좌연속',
          '판정 불가',
        ],
        explanation:
            '【판정】\n'
            '극한은 있으나 f($a) 미정의 → 조건 ① 실패\n'
            '→ 불연속 (제거 가능 후보).',
      );
    }
    if (type == 2) {
      final right = L + 2 + rng.nextInt(2);
      return _choice(
        question:
            'lim_{x→$a-} f(x) = $L, lim_{x→$a+} f(x) = $right,\n'
            'f($a)=$L 일 때 알맞은 것은?',
        correct: '좌연속이지만 (양측)연속은 아님',
        distractors: [
          'x=$a 에서 연속',
          '우연속',
          '극한이 존재',
          '제거 가능 불연속만',
          '모든 점에서 연속',
        ],
        explanation:
            '【좌연속】\n'
            '좌극한 = f($a) = $L → 좌연속.\n'
            '우극한 $right ≠ 좌 → 양측 극한 없음 → 연속 아님.\n'
            '깨진 조건: ② 극한 존재.',
      );
    }
    if (type == 3) {
      final left = L + 2 + rng.nextInt(2);
      return _choice(
        question:
            'lim_{x→$a-} f(x) = $left, lim_{x→$a+} f(x) = $L,\n'
            'f($a)=$L 일 때 알맞은 것은?',
        correct: '우연속이지만 (양측)연속은 아님',
        distractors: [
          'x=$a 에서 연속',
          '좌연속',
          '극한이 존재',
          '제거 가능 불연속만',
          '모든 점에서 연속',
        ],
        explanation:
            '【우연속】\n'
            '우극한 = f($a) = $L → 우연속.\n'
            '좌극한 $left ≠ 우 → 양측 극한 없음 → 연속 아님.',
      );
    }
    if (type == 4) {
      return _choice(
        question:
            'lim_{x→$a} f(x) = $L, f($a)=$L 일 때\n'
            'x=$a 에서 연속인가?',
        correct: '연속',
        distractors: [
          '불연속',
          '좌연속만',
          '우연속만',
          '판정 불가',
          'f가 상수함수',
        ],
        explanation: '【판정】 lim = f($a) = $L → 세 조건 성립 → 연속.',
        extras: _continuityReferenceGraph('continuous'),
      );
    }
    final fa = L + 1 + rng.nextInt(3);
    return _choice(
      question:
          'lim_{x→$a} f(x) = $L, f($a)=$fa 일 때\n'
          'x=$a 에서 연속인가? 깨진 조건은?',
      correct: '불연속 · lim≠f(a)',
      distractors: [
        '연속',
        '불연속 · f(a) 미정의',
        '불연속 · 극한 없음',
        '좌연속만',
        '판정 불가',
      ],
      explanation:
          '【판정】 lim=$L ≠ f($a)=$fa → ③ 실패\n'
          '(극한 존재·함숫값만 다름 → 제거 가능 후보).',
    );
  }

  String _linExpr(int m, int c) {
    if (m == 0) return '$c';
    final head = m == 1
        ? 'x'
        : m == -1
            ? '-x'
            : '${m}x';
    if (c == 0) return head;
    if (c > 0) return '$head+$c';
    return '$head$c';
  }

  List<String> _contIntDistractors(int correct, List<int> extras) {
    final out = <String>[];
    final seen = {correct};
    for (final n in extras) {
      if (seen.add(n)) out.add('$n');
    }
    for (final n in [0, 1, -1, 2, -2, 3, -3, 4, -4, 5]) {
      if (out.length >= 4) break;
      if (seen.add(n)) out.add('$n');
    }
    return out;
  }


  // Sample the workbook-inspired bridge once per eight problems without
  // dropping any old template from the rotating stream.
  List<MathProblem> _continuityWithBridge(
    String levelId,
    int count,
    MathProblem Function(int index) existing,
  ) {
    var oldIndex = 0;
    return List.generate(count, (index) {
      if (index % 8 != 3) return existing(oldIndex++);
      return _continuityBridge(levelId, index ~/ 8);
    });
  }

  MathProblem _continuityBridge(String levelId, int variant) {
    final rng = Random(_contSeed(31, variant));
    final a = 1 + rng.nextInt(6);
    final c = 2 + rng.nextInt(8);
    final m = 1 + rng.nextInt(4);
    final n = m + 1 + rng.nextInt(4);
    const impossible = '그런 k는 없다.';
    const cannotFill = '이 점의 값만으로는 이을 수 없다.';

    if (levelId == 'H-CONT-03') {
      final left = '${m == 1 ? '' : m}(x−$a)+$c';
      final right = '$n(x−$a)+$c';
      final answer = 'k=$c';
      final explanation =
          '왼쪽과 오른쪽에서 x가 $a에 가까워지면 x−$a는 0에 가까워져. '
          '따라서 좌극한과 우극한이 모두 $c야. '
          '실제로 그 점의 값은 f($a)=k이므로, 연속이 되려면 $answer야.';
      return _choice(
        question: 'f(x) = { $left  (x < $a)\n'
            '            k  (x = $a)\n'
            '            $right  (x > $a) }\n'
            'f가 x=$a에서 연속이 되도록 하는 k의 값은?',
        correct: answer,
        distractors: [impossible, 'k=$a', 'k=0', 'k=${c + a}', 'k=${c + 1}'],
        explanation: explanation,
        stagedHint: encodeHorongHint([
          '양쪽 식의 기울기가 다른데도 이 점에서 연속이 될 수 있을까?',
          '등호가 어느 한쪽 식에 붙어 있었다면 그 식으로 함숫값을 구했지. 여기서는 x=$a일 때의 값 k를 따로 확인해야 해.',
          '먼저 양쪽 식에서 x−$a가 0에 가까워질 때 남는 값을 각각 찾아보자.',
          explanation,
        ]),
      );
    }

    final matches = variant.isEven;
    final gap = 1 + rng.nextInt(4);

    if (levelId == 'H-CONT-05') {
      final d = matches ? c : c + gap;
      final answer = matches ? '$c' : cannotFill;
      final explanation =
          '왼쪽 식은 x<$a에서 x−$a를 약분하면 (x−$a)+$c이어서 좌극한은 $c야. '
          '오른쪽 식의 우극한은 $d야. '
          '${matches ? '두 값이 같으므로 f($a)를 $c로 정하면 연속이야.' : '두 값이 다르므로 양쪽 극한이 하나로 정해지지 않아. $cannotFill'}';
      return _choice(
        question: 'f(x) = { ((x−$a)²+$c(x−$a))/(x−$a)  (x < $a)\n'
            '            $n(x−$a)+$d  (x > $a) }\n'
            'x=$a에서 함수가 연속이 되도록 f($a)를 정하시오. '
            '그럴 수 없다면 그 보기를 고르시오.',
        correct: answer,
        distractors: ['$c', '$d', '0', '${c + d}', '${c + d + 1}', cannotFill],
        explanation: explanation,
        stagedHint: encodeHorongHint([
          '약분할 수 있다는 사실만으로 빈 점 하나를 채울 수 있을까?',
          '앞에서는 두 조각의 접근값이 같아서 함숫값만 정했지. 이번엔 왼쪽 식을 약분해도 오른쪽 접근값과 같은지는 별개야.',
          'x<$a에서 x−$a를 약분한 뒤 좌극한을 구하고, 오른쪽 식에서 구한 우극한과 먼저 비교하자.',
          explanation,
        ]),
      );
    }

    final b = a + gap;
    final span = m * gap;
    final d = c + span + (matches ? 0 : 1 + rng.nextInt(4));
    final kRight = d - span;
    final answer = matches ? 'k=$c' : impossible;
    final explanation =
        'x=$a에서는 가운데 식의 우극한 k가 바깥 조각의 값 $c와 같아야 해. '
        'x=$b에서는 가운데 식의 좌극한 k+$span이 바깥 조각의 값 $d와 같아야 하므로 k=$kRight야. '
        '${matches ? '두 조건이 같은 k를 요구하므로 $answer이 두 곳에서 연속이야.' : '두 조건이 다른 k를 요구하므로 두 곳이 동시에 연속일 수 없어. $impossible'}';
    return _choice(
      question: 'f(x) = { $c  (x ≤ $a)\n'
          '            k+${m == 1 ? '' : m}(x−$a)  ($a < x < $b)\n'
          '            $d  (x ≥ $b) }\n'
          '모든 실수에서 f가 연속이 되도록 하는 k는?',
      correct: answer,
      distractors: ['k=$c', 'k=$kRight', 'k=$d', 'k=${c + d}', 'k=0', impossible],
      explanation: explanation,
      stagedHint: encodeHorongHint([
        '한쪽 이음매가 이어지는 k를 구했어. 그러면 다른 이음매도 자동으로 이어질까?',
        '한 점만 확인하는 방식은 그 점에서만 통과야. 두 이음매에는 서로 다른 k를 쓸 수 없으니 조건을 둘 다 적어야 해.',
        'x=$a와 x=$b를 가운데 식에 각각 가까이 대입해, 양쪽 바깥 조각의 값과 비교하자.',
        explanation,
      ]),
    );
  }


  MathProblem _cont3At(int index) {
    final rng = Random(_contSeed(3, index));
    final kind = index % 5;
    // 4/5: k 정하기, 1/5: 연속 여부
    if (kind == 4) {
      return _cont3Judge(rng, index);
    }
    return _cont3FindK(rng, kind);
  }

  MathProblem _cont3FindK(Random rng, int kind) {
    final a = rng.nextInt(5) - 1; // -1..3
    final p = 1 + rng.nextInt(4);
    final r = 1 + rng.nextInt(4);
    final q = rng.nextInt(7) - 3;
    final leftAt = p * a + q;

    if (kind == 0 || kind == 1) {
      // 오른쪽 상수항이 k: px+q (x<a), rx+k (x≥a)
      final k = leftAt - r * a;
      final leftExpr = _linExpr(p, q);
      final rightDisp = r == 1 ? 'x+k' : '${r}x+k';
      return _choice(
        question:
            'f(x) = { $leftExpr  (x < $a)\n'
            '         $rightDisp  (x ≥ $a) }\n'
            '가 x=$a 에서 연속이 되도록 상수 k의 값은?',
        correct: '$k',
        distractors: _contIntDistractors(k, [k + 1, k - 1, -k, a, leftAt, 0]),
        explanation:
            '【k 정하기 · 이음매】\n'
            '좌극한: $leftExpr 에 x=$a 대입 → $leftAt\n'
            '우극한 = f($a) = ${r}·$a + k = ${r * a}+k\n'
            '연속: $leftAt = ${r * a}+k → k = $k',
        extras: _continuityReferenceGraph('continuous'),
      );
    }
    if (kind == 2) {
      // 오른쪽이 상수 k
      final k = leftAt;
      final leftExpr = _linExpr(p, q);
      return _choice(
        question:
            'f(x) = { $leftExpr  (x < $a)\n'
            '         k  (x ≥ $a) }\n'
            '가 x=$a 에서 연속이 되도록 상수 k의 값은?',
        correct: '$k',
        distractors: _contIntDistractors(k, [k + 1, k - 1, a, p, q, 0]),
        explanation:
            '【k 정하기 · 상수 조각】\n'
            '좌극한: $leftExpr 에 x=$a 대입 → $leftAt\n'
            '우극한 = f($a) = k\n'
            '연속: k = $leftAt',
        extras: _continuityReferenceGraph('continuous'),
      );
    }
    // kind == 3: 왼쪽이 상수 k, 오른쪽 rx+s
    final s = rng.nextInt(7) - 3;
    final k = r * a + s;
    final rightExpr = _linExpr(r, s);
    return _choice(
      question:
          'f(x) = { k  (x ≤ $a)\n'
          '         $rightExpr  (x > $a) }\n'
          '가 x=$a 에서 연속이 되도록 상수 k의 값은?',
      correct: '$k',
      distractors: _contIntDistractors(k, [k + 1, k - 1, a, s, r, 0]),
      explanation:
          '【k 정하기 · 등호가 왼쪽】\n'
          '우극한: $rightExpr 에 x=$a 대입 → $k\n'
          'f($a) = k (등호가 x≤$a)\n'
          '연속: k = $k',
    );
  }

  MathProblem _cont3Judge(Random rng, int index) {
    final a = rng.nextInt(5) - 1;
    final p = 1 + rng.nextInt(4);
    final r = 1 + rng.nextInt(4);
    final q = rng.nextInt(7) - 3;
    final makeCont = index.isEven;
    final leftAt = p * a + q;
    final gap = makeCont ? 0 : (1 + rng.nextInt(3)) * (index.isOdd ? 1 : -1);
    final s = leftAt - r * a + gap;
    final rightAt = r * a + s;
    final leftExpr = _linExpr(p, q);
    final rightExpr = _linExpr(r, s);
    final continuous = leftAt == rightAt;
    return _choice(
      question:
          '함수\n'
          'f(x) = { $leftExpr  (x < $a)\n'
          '         $rightExpr  (x ≥ $a) }\n'
          '가 x=$a 에서 연속인가?',
      correct: continuous ? '연속' : '불연속',
      distractors: [
        continuous ? '불연속' : '연속',
        '좌극한만 존재',
        'f($a) 미정의',
        '판정 불가',
        '모든 실수에서 연속',
      ],
      explanation:
          '【구간함수 연속】\n'
          'x=$a 에서\n'
          '  좌극한 = $leftAt\n'
          '  우극한 = f($a) = $rightAt\n\n'
          '${continuous ? '좌=우=f(a) → 연속' : '좌≠우 → 불연속 (비약)'}',
    );
  }

  MathProblem _cont4At(int index) {
    final rng = Random(_contSeed(4, index));
    final a = 1 + rng.nextInt(4);
    final L = 1 + rng.nextInt(5);
    switch (index % 7) {
      case 0:
        return _choice(
          question:
              'lim_{x→$a} f(x) = $L 이고 f($a)이 정의되지 않을 때\n'
              'x=$a 에서의 불연속 유형은?',
          correct: '제거 가능한 불연속',
          distractors: [
            '비약 불연속',
            '무한 불연속',
            '연속',
            '진동 불연속',
            '판정 불가',
          ],
          explanation:
              '【제거 가능】\n'
              '극한 L=$L 존재, f($a) 미정의\n'
              '→ 제거 가능 불연속. f($a)=$L 이면 연속.',
        );
      case 1:
        final left = -1 - rng.nextInt(3);
        var right = 1 + rng.nextInt(3);
        if (right == left) right = left + 2;
        return _choice(
          question:
              'lim_{x→0-} f(x) = $left, lim_{x→0+} f(x) = $right 일 때\n'
              'x=0 에서의 불연속 유형은?',
          correct: '비약 불연속',
          distractors: [
            '제거 가능한 불연속',
            '무한 불연속',
            '연속',
            '진동 불연속',
            '판정 불가',
          ],
          explanation:
              '【비약】\n'
              '좌·우 극한 유한, 서로 다름 ($left ≠ $right)\n'
              '→ 비약(jump) 불연속.',
        );
      case 2:
        return _choice(
          question:
              'lim_{x→$a} f(x) = ∞ 일 때\n'
              'x=$a 에서의 불연속 유형으로 알맞은 것은?',
          correct: '무한 불연속',
          distractors: [
            '제거 가능한 불연속',
            '비약 불연속',
            '연속',
            '좌연속',
            '우연속',
          ],
          explanation:
              '【무한】\n'
              '|f|→∞ (수직점근선) → 무한 불연속.\n'
              '유한 극한이 없으므로 제거 가능·비약이 아님.',
        );
      case 3:
        return _choice(
          question:
              'f(x)=(x²−${a * a})/(x−$a) (x≠$a), f($a) 미정의일 때\n'
              'x=$a 의 불연속 유형은?',
          correct: '제거 가능한 불연속',
          distractors: [
            '비약 불연속',
            '무한 불연속',
            '연속',
            '판정 불가',
            '진동 불연속',
          ],
          explanation:
              '【약분】\n'
              '(x−$a)(x+$a)/(x−$a) → x+$a (x≠$a)\n'
              'lim = ${2 * a} 존재, f($a) 미정의 → 제거 가능.',
          extras: _continuityReferenceGraph('hole'),
        );
      case 4:
        return _choice(
          question: 'f(x)=1/(x−$a) 에 대하여 x=$a 의 불연속 유형은?',
          correct: '무한 불연속',
          distractors: [
            '제거 가능한 불연속',
            '비약 불연속',
            '연속',
            '좌연속만',
            '우연속만',
          ],
          explanation:
              '【수직점근선】\n'
              'x→$a 일 때 |1/(x−$a)|→∞ → 무한 불연속.',
          extras: _continuityReferenceGraph('infinite'),
        );
      case 5:
        final fa = L + 1 + rng.nextInt(3);
        return _choice(
          question:
              'lim_{x→$a} f(x) = $L, f($a)=$fa 일 때\n'
              '불연속 유형은?',
          correct: '제거 가능한 불연속',
          distractors: [
            '비약 불연속',
            '무한 불연속',
            '연속',
            '판정 불가',
            '좌연속만',
          ],
          explanation:
              '【구멍】\n'
              '극한 $L 존재, f($a)≠lim → 제거 가능.\n'
              'f($a)=$L 로 고치면 연속.',
          extras: _continuityReferenceGraph('hole'),
        );
      default:
        return _choice(
          question: '다음 중 비약 불연속의 설명으로 옳은 것은?',
          correct: '좌·우 극한 유한·서로 다름',
          distractors: [
            '극한 존재, f(a) 미정의',
            '|f|→∞',
            'lim=f(a)',
            '다항함수 at 모든 점',
            'f(a)=0',
          ],
          explanation:
              '【정리】\n'
              '제거 가능: lim 존재 + f(a) 문제\n'
              '비약: 좌≠우 (유한)\n'
              '무한: |f|→∞',
        );
    }
  }

  MathProblem _cont5At(int index) {
    final rng = Random(_contSeed(5, index));
    final type = index % 5;
    if (type == 0) {
      final a = 1 + rng.nextInt(5);
      final limVal = 2 * a;
      return _choice(
        question:
            'f(x)=(x²−${a * a})/(x−$a) (x≠$a) 를\n'
            'x=$a 에서 연속이 되게 f($a)를 정하면?',
        correct: '$limVal',
        distractors: _contIntDistractors(limVal, [a, 0, a * a, -limVal, 1]),
        explanation:
            '【연속 확장】\n'
            'x²−${a * a}=(x−$a)(x+$a)\n'
            '약분: f(x)=x+$a (x≠$a)\n'
            'lim_{x→$a} f(x) = $a+$a = $limVal\n'
            '→ f($a)=$limVal',
      );
    }
    if (type == 1) {
      // (x-a)(x-b)/(x-a) → a-b
      final a = rng.nextInt(5) - 1; // -1..3
      var b = a + 1 + rng.nextInt(3);
      if (b == a) b = a + 2;
      final lim2 = a - b;
      return _choice(
        question:
            'f(x)=((x−$a)(x−$b))/(x−$a) (x≠$a)\n'
            '를 연속 확장할 때 f($a)의 값은?',
        correct: '$lim2',
        distractors: _contIntDistractors(lim2, [-lim2, a, b, 0, a + b]),
        explanation:
            '【연속 확장】\n'
            '약분: f(x)=x−$b (x≠$a)\n'
            'lim = $a−$b = $lim2 → f($a)=$lim2',
      );
    }
    if (type == 2) {
      final a = 1 + rng.nextInt(5);
      final L = rng.nextInt(9) - 4;
      return _choice(
        question:
            'lim_{x→$a} f(x)=$L 이고 x=$a 에서만 불연속일 때\n'
            '연속이 되도록 f($a)를 정하면?',
        correct: '$L',
        distractors: _contIntDistractors(L, [0, a, 1, L + 1, L - 1]),
        explanation:
            '【함숫값 재정의】\n'
            '극한 L=$L 이 존재하면 f($a)=$L 로 두면 연속.\n'
            '메꿀 값 = 극한값.',
      );
    }
    if (type == 3) {
      // (x-a)(x-c) expanded / (x-a) → a-c
      final a = 1 + rng.nextInt(4);
      var c = a + 1 + rng.nextInt(3);
      if (c == a) c = a + 2;
      final sum = a + c;
      final prod = a * c;
      final limVal = a - c;
      final mid = sum == 0
          ? 'x²+$prod'
          : 'x²−${sum}x+$prod';
      return _choice(
        question:
            'f(x)=($mid)/(x−$a) (x≠$a) 를\n'
            'x=$a 에서 연속 확장하면 f($a)는?',
        correct: '$limVal',
        distractors: _contIntDistractors(limVal, [a, c, 0, -limVal, prod]),
        explanation:
            '【인수분해】\n'
            '$mid=(x−$a)(x−$c)\n'
            '약분: x−$c (x≠$a)\n'
            'lim_{x→$a} f(x)=$a−$c=$limVal → f($a)=$limVal',
      );
    }
    final a = 1 + rng.nextInt(5);
    return _choice(
      question: 'f(x)=1/(x−$a) (x≠$a) 를 x=$a 에서\n연속 확장할 수 있는가?',
      correct: '할 수 없다',
      distractors: [
        'f($a)=0 이면 가능',
        'f($a)=1 이면 가능',
        'f($a)=∞ 로 정의',
        '항상 가능',
        'f($a)=$a 이면 가능',
      ],
      explanation:
          '【확장 불가】\n'
          'lim_{x→$a} f(x) 가 유한하지 않음 (무한 불연속).\n'
          '제거 가능이 아니므로 연속 확장 불가.',
    );
  }

  MathProblem _cont6At(int index) {
    final rng = Random(_contSeed(6, index));
    final a = rng.nextInt(3);
    final b = a + 2 + rng.nextInt(3);
    final fa = -3 - rng.nextInt(4);
    final fb = 2 + rng.nextInt(5);
    final k = 0; // often root
    switch (index % 7) {
      case 0:
        return _choice(
          question: '사이값 정리(중간값 정리)의 가정으로 옳은 것은?',
          correct: 'f가 [a,b]에서 연속',
          distractors: [
            'f가 (a,b)에서만 연속',
            'f가 미분 가능',
            'f(a)=f(b)',
            'f가 상수',
            "f'(a)=0",
          ],
          explanation:
              '【사이값 정리 · 가정】\n'
              'f가 닫힌 구간 [a,b]에서 연속이면\n'
              'f(a)와 f(b) 사이의 임의의 k에 대해\n'
              'f(c)=k 인 c∈(a,b) 가 적어도 하나 존재.',
        );
      case 1:
        return _choice(
          question:
              'f가 [$a,$b]에서 연속, f($a)=$fa, f($b)=$fb 일 때\n'
              '반드시 성립하는 것은?',
          correct: 'f(c)=$k 인 c∈($a,$b) 존재',
          distractors: [
            'f(c)=${fb + 2} 인 c 존재',
            'f는 증가함수',
            "f'(c)=0 인 c 존재",
            'f(${(a + b) ~/ 2})=0',
            '극대값 $fb',
          ],
          explanation:
              '【사이값】\n'
              'f($a)=$fa < 0 < f($b)=$fb 이고 연속\n'
              '→ f(c)=0 인 c∈($a,$b) 존재.\n'
              '(위치는 모름)',
        );
      case 2:
        final lo = 1 + rng.nextInt(2);
        final hi = lo + 2 + rng.nextInt(2);
        final mid = lo + 1;
        return _choice(
          question:
              'f가 [0,2]에서 연속, f(0)=$lo, f(2)=$hi 일 때\n'
              '사이값 정리로 보장되는 것은?',
          correct: 'f(c)=$mid 인 c∈(0,2) 존재',
          distractors: [
            'f(c)=0 인 c 존재',
            'f(c)=${hi + 2} 인 c 존재',
            "f'(c)=1 인 c 존재",
            'f는 일차함수',
            '최댓값 $hi 만 존재',
          ],
          explanation:
              '【사이값】\n'
              '$lo < $mid < $hi 이므로 k=$mid 는 사이값.\n'
              '→ f(c)=$mid 인 c∈(0,2) 존재.',
        );
      case 3:
        return _choice(
          question: '사이값 정리를 적용할 수 없는 상황은?',
          correct: 'f가 [a,b]에서 불연속',
          distractors: [
            'f가 [a,b]에서 연속',
            'f(a)≠f(b)',
            'k가 f(a)와 f(b) 사이',
            'f가 다항함수',
            'f가 [a,b]에서 연속인 분수식',
          ],
          explanation:
              '【가정 필수】\n'
              '연속이 깨지면 사이값 정리 결론이 보장되지 않음.',
        );
      case 4:
        return _choice(
          question:
              'f(x)=x³−x 는 실수 전체에서 연속이다.\n'
              'f(−2)=−6, f(2)=6 일 때 옳은 것은?',
          correct: 'f(c)=0 인 c∈(−2,2) 존재',
          distractors: [
            'f(c)=7 인 c∈(−2,2) 존재',
            '근이 정확히 하나뿐',
            'f는 항상 양수',
            '사이값 정리 적용 불가',
            'f(0)=1',
          ],
          explanation:
              '【적용】\n'
              '연속 + f(−2)<0<f(2)\n'
              '→ 적어도 하나의 근 c∈(−2,2).',
        );
      case 5:
        return _choice(
          question:
              'f가 [1,3] 연속, f(1)=2, f(3)=8 일 때\n'
              '사이값 정리로 보장되는 것은?',
          correct: 'f(c)=5 인 c∈(1,3) 존재',
          distractors: [
            'f(c)=0 인 c 존재',
            'f(c)=9 인 c 존재',
            'f(2)=5 확정',
            "f'(c)=0 인 c 존재",
            'f는 일차',
          ],
          explanation:
              '【사이값】\n'
              '2 < 5 < 8, 연속 → f(c)=5 인 c∈(1,3) 존재.\n'
              '정확한 c 값(예: 2)은 모름.',
        );
      default:
        return _choice(
          question:
              'f가 [0,1] 연속, f(0)=−4, f(1)=1 일 때\n'
              '사이값 정리로 보장되는 것은?',
          correct: 'f(c)=−1 인 c∈(0,1) 존재',
          distractors: [
            'f(c)=2 인 c 존재',
            'f(c)=−5 인 c 존재',
            'f(1/2)=0 확정',
            '불연속점 존재',
            'f는 상수',
          ],
          explanation:
              '【사이값】\n'
              '−4 < −1 < 1, 연속 → f(c)=−1 인 c∈(0,1) 존재.',
        );
    }
  }

  MathProblem _cont7At(int index) {
    final rng = Random(_contSeed(7, index));
    switch (index % 7) {
      case 0:
        return _choice(
          question:
              '방정식 x³+x−1=0 이 (0,1)에 실근을 가짐을\n'
              '보이려면 무엇을 확인하나?',
          correct: 'f(0)<0, f(1)>0 (f 연속)',
          distractors: [
            "f'(0)=0",
            'f(0)=f(1)',
            'lim x→∞ f(x)=∞ 만',
            'f가 홀함수',
            '판별식 >0',
          ],
          explanation:
              '【근의 존재】\n'
              'f(x)=x³+x−1 연속,\n'
              'f(0)=−1<0, f(1)=1>0\n'
              '→ f(c)=0 인 c∈(0,1) 존재.',
        );
      case 1:
        return _choice(
          question:
              'f(x)=x²−2 에 대하여 f(1)=−1, f(2)=2 일 때\n'
              '보장되는 것은?',
          correct: 'f(c)=0 인 c∈(1,2) 존재',
          distractors: [
            'f(c)=3 인 c∈(1,2) 존재',
            '근이 1',
            '근이 2',
            'f는 감소',
            '극한 없음',
          ],
          explanation:
              '【√2 존재】\n'
              '연속, f(1)<0<f(2)\n'
              '→ (1,2)에 f(c)=0 즉 c=√2 존재.',
        );
      case 2:
        final left = 2 + rng.nextInt(3);
        final right = -1 - rng.nextInt(3);
        return _choice(
          question:
              'f가 [−1,1]에서 연속, f(−1)=$left, f(1)=$right 이면\n'
              '반드시 존재하는 것은?',
          correct: 'f(c)=0 인 c∈(−1,1)',
          distractors: [
            'f(c)=${left + 1} 인 c',
            "f'(c)=0 인 c",
            'f(c)=$left 인 c∈(−1,1)만',
            '최솟값 $right 만',
            '불연속점',
          ],
          explanation:
              '【부호 변화】\n'
              'f(−1)>0>f(1), 연속 → 영점 존재.',
        );
      case 3:
        return _choice(
          question:
              '다음 중 사이값 정리로 “근의 존재”를\n'
              '바로 말할 수 있는 것은?',
          correct: 'f(0)=−3, f(2)=1, f 연속 on [0,2]',
          distractors: [
            'f(0)=2, f(2)=5, f 연속',
            'f(0)=−1, f(2)=−4, f 연속',
            'f(0)=0, f 불연속 at 1',
            'lim f=∞ only',
            "f'(0)>0 only",
          ],
          explanation:
              '【0을 사이에 둠】\n'
              'f(0)<0<f(2) 이고 연속이어야 f(c)=0 보장.\n'
              '같은 부호면 영점 보장 안 됨.',
        );
      case 4:
        return _choice(
          question:
              'g(x)=3/(x+1)−x 에 대하여 g(0)=3, g(2)=−1 일 때\n'
              '옳은 것은?',
          correct: 'g(c)=0 인 c∈(0,2) 존재',
          distractors: [
            '근이 없다',
            '근이 음수만',
            '사이값 정리 불가 (불연속)',
            'g는 상수',
            'g(1)=0 확정',
          ],
          explanation:
              '【분수식 연속】\n'
              '분모 x+1은 [0,2]에서 0이 아니라 g 연속,\n'
              'g(0)>0>g(2) → (0,2)에 근 존재.\n'
              '(g(1)=1/2 이라서 x=1은 근이 아님)',
        );
      case 5:
        return _choice(
          question:
              '방정식 √x = 3 − x 가 (1, 4)에 근을 가짐을\n'
              '보이려면? (h(x)=√x + x − 3)',
          correct: 'h(1)<0, h(4)>0 이고 h 연속',
          distractors: [
            'h가 미분 가능만 확인',
            'h(1)=h(4)',
            '판별식 사용',
            'h는 불연속',
            '근이 유일함까지 보임',
          ],
          explanation:
              '【활용】\n'
              'h(x)=√x + x − 3 은 x≥0에서 연속,\n'
              'h(1)=1+1−3=−1<0, h(4)=2+4−3=3>0\n'
              '→ h(c)=0 인 c∈(1,4) 존재.\n'
              '(유일성은 별도 논의)',
        );
      default:
        final n = 2 + rng.nextInt(3);
        return _choice(
          question:
              'f(x)=x${mmSup(n)} − 2 에 대하여\n'
              'f(1)=−1, f(2)=${(1 << n) - 2 > 0 ? (1 << n) - 2 : 2} 일 때\n'
              '(대략 f(2)>0) 보장되는 것은?',
          correct: 'f(c)=0 인 c∈(1,2) 존재',
          distractors: [
            '근이 0',
            '근이 1',
            '근이 2',
            '실근 없음',
            'f 불연속',
          ],
          explanation:
              '【거듭제곱 연속】\n'
              '다항 연속, f(1)<0, f(2)>0\n'
              '→ (1,2)에 양의 $n 제곱근 존재.',
        );
    }
  }

  // ── H-CONT-08 최대·최소 정리 ──────────────────────────────

  MathProblem _cont8ExtremeAt(int index) {
    switch (index % 5) {
      case 0:
        return _choice(
          question: '최대·최소 정리의 가정으로 옳은 것은?',
          correct: 'f가 닫힌 구간 [a,b]에서 연속',
          distractors: [
            'f가 열린 구간 (a,b)에서만 연속',
            'f가 미분 가능하기만 하면 됨',
            'f(a)=f(b)',
            'f가 상수함수만',
            'f\'(a)=0',
          ],
          explanation:
              '【최대·최소 정리】\n'
              'f가 [a,b]에서 연속이면\n'
              '최댓값·최솟값을 그 구간에서 반드시 가져.\n'
              '(끝점 또는 내부 극값 후보)',
        );
      case 1:
        return _choice(
          question:
              'f가 [0,1]에서 연속일 때 반드시 성립하는 것은?',
          correct: '최댓값과 최솟값이 존재한다',
          distractors: [
            'f\'(c)=0 인 c가 반드시 있다',
            'f는 증가함수',
            'f(0)=f(1)',
            '극한 lim x→∞ f 가 존재',
            '불연속점이 있다',
          ],
          explanation:
              '【정리 결론】\n'
              '닫힌 구간 + 연속 → max, min 존재.\n'
              '미분 가능·증가 여부는 별개.',
        );
      case 2:
        return _choice(
          question: '최대·최소 정리를 적용할 수 없는 상황은?',
          correct: 'f가 (0,1)에서만 정의되고 연속',
          distractors: [
            'f가 [0,1]에서 연속인 다항함수',
            'f(x)=1/(x+2)가 [0,2]에서 연속',
            'f가 [2,5]에서 연속',
            'f(x)=√x가 [0,4]에서 연속',
            '상수함수 on [a,b]',
          ],
          explanation:
              '【열린 구간】\n'
              '(0,1)은 닫힌 구간이 아니므로\n'
              '최대·최소 정리의 가정이 아님.\n'
              '(예: 1/x 은 (0,1)에서 최댓값 없음)',
        );
      case 3:
        return _choice(
          question:
              'f(x)=x² 을 [−1,2]에서 볼 때\n'
              '최대·최소 정리에 따르면?',
          correct: '최댓값·최솟값이 구간 안에서 존재',
          distractors: [
            '최댓값이 없다',
            '최솟값이 없다',
            '정리 적용 불가',
            'f는 불연속',
            '극값만 있고 끝값은 무시',
          ],
          explanation:
              '【적용】\n'
              '다항은 연속, [−1,2] 닫힌 구간\n'
              '→ max, min 존재\n'
              '(실제 min=0 at 0, max=4 at 2)',
        );
      default:
        return _choice(
          question: '사이값 정리와 최대·최소 정리의 공통 가정은?',
          correct: '닫힌 구간에서 연속',
          distractors: [
            '열린 구간에서 미분 가능',
            'f(a)≠f(b) 필수',
            'f\'(a)=0',
            'lim x→∞ 존재',
            'f가 일차함수',
          ],
          explanation:
              '【비교】\n'
              '둘 다 [a,b] 연속이 기본 가정.\n'
              '사이값: 중간값 존재\n'
              '최대·최소: max/min 존재',
        );
    }
  }

  // ── H-CONT-09 연속의 사칙·합성 ────────────────────────────

  MathProblem _cont9AlgebraAt(int index) {
    switch (index % 6) {
      case 0:
        return _choice(
          question:
              'f, g가 x=a 에서 연속일 때\n'
              '반드시 연속인 것은?',
          correct: 'f+g',
          distractors: [
            'f/g (g(a)=0 가능)',
            '1/f (f(a)=0 가능)',
            '항상 f/g',
            '불연속인 함수만',
            '도함수 f\'',
          ],
          explanation:
              '【합】\n'
              '연속인 두 함수의 합·차·곱은 연속.\n'
              '몫 f/g 는 g(a)≠0 일 때만 보장.',
        );
      case 1:
        return _choice(
          question:
              'f, g가 x=2 에서 연속, g(2)≠0 일 때\n'
              'x=2 에서 연속인 것은?',
          correct: 'f/g',
          distractors: [
            'f/g 는 항상 불연속',
            'g/f 만 연속 (f(2) 몰라도)',
            'f\'/g',
            '불가능',
            '연속 여부 알 수 없음',
          ],
          explanation:
              '【몫】\n'
              'lim f, lim g 존재·f(a),g(a) 정의,\n'
              'g(a)≠0 → f/g 연속 at a.',
        );
      case 2:
        return _choice(
          question:
              'f가 x=b 에서 연속, g가 x=a 에서 연속이고\n'
              'g(a)=b 일 때 x=a 에서 연속인 것은?',
          correct: 'f∘g 즉 f(g(x))',
          distractors: [
            'g∘f 만 (항상)',
            'f/g',
            'f−g 만 가능',
            '합성은 항상 불연속',
            '도함수만 연속',
          ],
          explanation:
              '【합성】\n'
              'g 연속 at a, f 연속 at g(a)=b\n'
              '→ f(g(x)) 연속 at a.',
        );
      case 3:
        return _choice(
          question: '다항함수가 모든 실수에서 연속인 이유로 가장 가까운 것은?',
          correct: '상수·항등함수의 합·곱으로 만들어짐',
          distractors: [
            '미분 가능해서',
            '사이값 정리 때문에',
            '항상 양수여서',
            '극한이 ∞여서',
            '불연속점이 숨겨져 있어서',
          ],
          explanation:
              '【구성】\n'
              '상수, x 가 연속 → 곱·합으로 다항 구성\n'
              '→ 모든 실수에서 연속.',
        );
      case 4:
        return _choice(
          question:
              'f(x)=√(x+1), g(x)=x² 일 때\n'
              'x=0 에서 연속인 것은?',
          correct: 'f(g(x)) 와 g(f(x)) 모두',
          distractors: [
            'f(g(x)) 만',
            'g(f(x)) 만',
            '둘 다 불연속',
            'f/g 만',
            '판정 불가',
          ],
          explanation:
              '【예】\n'
              'x² 는 실수 전체, √(x+1) 은 x≥−1 에서 연속\n'
              '→ f(g(x))=√(x²+1), g(f(x))=x+1 (x≥−1) 모두 x=0 에서 연속.',
        );
      default:
        return _choice(
          question:
              'f 연속 at a, g(a)=0 일 때\n'
              'f/g 의 x=a 연속에 대해 옳은 것은?',
          correct: 'g(a)=0 이면 몫의 연속은 보장되지 않는다',
          distractors: [
            '항상 연속',
            '항상 불연속',
            'f(a)=0 이면 연속',
            '합성만 보면 됨',
            '극한 불필요',
          ],
          explanation:
              '【주의】\n'
              '분모 극한 0 → 몫 공식 적용 불가.\n'
              '(약분 후 연속 확장은 별도 문제)',
        );
    }
  }

  // ── H-CONT-10 극한·연속 종합 응용 ─────────────────────────

  MathProblem _cont10MixedAt(int index) {
    final rng = Random(_contSeed(10, index));
    switch (index % 6) {
      case 0:
        final k = 1 + rng.nextInt(5);
        return _choice(
          question:
              'f(x)={ $k  (x≤0)\n'
              '       x+a (x>0) }\n'
              '가 x=0 에서 연속이 되도록 a의 값은?',
          correct: '$k',
          distractors: [
            '0',
            '${k + 1}',
            '${-k}',
            '1',
            '없다',
          ],
          explanation:
              '【종합 · k 결정】\n'
              '좌극한·f(0)=$k\n'
              '우극한 = a (x→0+)\n'
              '연속 → a=$k',
        );
      case 1:
        return _choice(
          question:
              'lim_{x→1} f(x)=4, f(1)=4 일 때\n'
              '옳은 것은?',
          correct: 'f는 x=1 에서 연속',
          distractors: [
            'f는 x=1 에서 불연속',
            '극한만 있고 연속 아님',
            '사이값 정리 적용 불가',
            '최대·최소 정리 위배',
            '판정 불가',
          ],
          explanation:
              '【정의 복습】\n'
              'lim = f(1) = 4 → 연속 at 1.',
        );
      case 2:
        return _choice(
          question:
              'f(x) ≤ g(x) ≤ h(x), lim f = lim h = 0 (x→0),\n'
              'g가 x=0 에서 연속이고 g(0)=c 이면 c는?',
          correct: '0',
          distractors: [
            '1',
            '확정할 수 없다',
            '∞',
            '-1',
            '2',
          ],
          explanation:
              '【샌드위치+연속】\n'
              'lim g = 0 (샌드위치)\n'
              '연속 → g(0)=lim g = 0 → c=0',
        );
      case 3:
        return _choice(
          question:
              'f가 [1,3] 연속, f(1)=−2, f(3)=5 일 때\n'
              '반드시 성립하는 것의 개수에 가까운 선택:\n'
              '(가) 영점 존재  (나) 최댓값 존재  (다) f(2)=0 확정',
          correct: '(가)(나)만',
          distractors: [
            '셋 모두',
            '(가)만',
            '(나)만',
            '(다)만',
            '없음',
          ],
          explanation:
              '【사이값+최대최소】\n'
              '(가) 부호 변화 → 영점 (사이값)\n'
              '(나) [1,3] 연속 → max 존재\n'
              '(다) f(2)=0 은 보장 안 됨',
        );
      case 4:
        return _choice(
          question:
              'f(x)=(x²−1)/(x−1) (x≠1), lim_{x→1} f(x)=2 일 때\n'
              '연속 확장으로 f(1)을 정하면?',
          correct: '2',
          distractors: [
            '0',
            '1',
            '-1',
            '없다',
            '∞',
          ],
          explanation:
              '【확장+극한】\n'
              '제거 가능 불연속, lim=2\n'
              '→ f(1)=2 로 두면 연속.',
        );
      default:
        return _choice(
          question:
              '다음 중 “극한 존재 + 함숫값 일치”가\n'
              '한 점 연속의 정의와 같은 것은?',
          correct: 'lim_{x→a} f(x) = f(a)',
          distractors: [
            'lim_{x→∞} f(x) = f(a)',
            'f\'(a) 존재',
            'f(a)=0',
            '좌극한만 존재',
            '최댓값 존재',
          ],
          explanation:
              '【정의 한 줄】\n'
              '연속 at a ⇔ lim f = f(a)\n'
              '(극한 존재·정의 포함)',
        );
    }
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

  // ══════════════════════════════════════════════════════════
  // H-DER-01~16  미분 (고2 기본, P0 포함)
  // ══════════════════════════════════════════════════════════

  int _derSeed(int level, int index) => 3000 + level * 10007 + index * 97;

  /// 도함수 구하기: 은행에서 비복원 추출 (한 세션에 같은 질문 반복 금지).
  List<MathProblem> _pickDerivativeFindBank(String levelId, int count) {
    final bank = HighCalculusDerivativeFindBank.forLevel(levelId);
    if (bank.isEmpty || count <= 0) return const [];
    final rng = _random;
    final byKind = <String, List<DerivativeFindItem>>{};
    for (final it in bank) {
      (byKind[it.kind] ??= []).add(it);
    }
    for (final list in byKind.values) {
      list.shuffle(rng);
    }
    final cursor = {for (final k in byKind.keys) k: 0};
    const cycle = ['compute', 'eval', 'compute', 'concept', 'compute', 'reverse'];
    final seen = <String>{};
    final out = <MathProblem>[];
    var step = 0;
    var guard = 0;
    while (out.length < count && guard++ < count * 60) {
      final preferred = cycle[step % cycle.length];
      step++;
      final item = _nextFindItem(byKind, cursor, seen, preferred) ??
          _nextFindItem(byKind, cursor, seen, null);
      if (item == null) break;
      seen.add(item.question);
      out.add(
        _choice(
          question: item.question,
          correct: item.correct,
          distractors: item.distractors,
          explanation: item.explanation,
        ),
      );
    }
    return out;
  }

  DerivativeFindItem? _nextFindItem(
    Map<String, List<DerivativeFindItem>> byKind,
    Map<String, int> cursor,
    Set<String> seen,
    String? preferred,
  ) {
    final keys = preferred == null
        ? byKind.keys
        : (byKind.containsKey(preferred) ? [preferred] : const <String>[]);
    for (final k in keys) {
      final list = byKind[k]!;
      var i = cursor[k] ?? 0;
      while (i < list.length) {
        final it = list[i++];
        cursor[k] = i;
        if (!seen.contains(it.question)) return it;
      }
    }
    return null;
  }


  String _derPoly(List<(int, int)> terms) => formatPolyTerms(terms);

  String _derSigned(int n) => n < 0 ? '−${-n}' : '$n';

  String _derXa(int a) => a < 0 ? '($a)' : '$a';

  // ── H-DER-01: 정의 그대로 극한 계산 (주관식) + 개념 MC ──
  MathProblem _der1At(int index) {
    // 0,1: 개념 MC / 나머지: 정의 극한 (전개·약분)
    if (index % 5 == 0) {
      return _der1ConceptMc(index);
    }
    return _der1DefLimitAt(index);
  }

  MathProblem _der1ConceptMc(int index) {
    final a = 1 + (index % 4);
    switch ((index ~/ 5) % 6) {
      case 0:
        return _choice(
          question: 'x=a 에서 미분계수 f\'(a) 의 정의로 옳은 것은?',
          correct: 'lim_{h→0} (f(a+h)-f(a))/h  (극한이 존재할 때)',
          distractors: [
            'lim_{h→0} (f(a+h)+f(a))/h',
            'lim_{h→∞} (f(a+h)-f(a))/h',
            'f(a+h)-f(a)  (극한 없이)',
            'f(a)/a',
          ],
          explanation:
              _derExp("f'(a) = lim_{h→0} (f(a+h) − f(a)) / h", '【미분계수 정의】\n'
              "f'(a) = lim_{h→0} (f(a+h)-f(a))/h\n"
              '이 극한(유한)이 존재할 때 미분가능.\n'
              '동치: lim_{x→a} (f(x)-f(a))/(x-a)'),
        );
      case 1:
        return _choice(
          question: '미분계수 f\'(a) 의 기하적 의미는?',
          correct: '곡선 y=f(x) 위 점 (a,f(a)) 에서의 접선 기울기',
          distractors: [
            '점 (a,f(a)) 에서의 함숫값 f(a)',
            '두 점을 잇는 현의 길이',
            '항상 0',
            'y절편',
          ],
          explanation:
              _derExp("접선 기울기 = f'(a) = 평균변화율(할선 기울기)의 극한", '【기하적 의미】\n'
              '평균변화율 = 할선 기울기\n'
              'h→0 이면 할선 → 접선 → f\'(a).'),
        );
      case 2:
        return _choice(
          question:
              '구간 [a,b] 의 평균변화율 (f(b)-f(a))/(b-a) 와\n'
              '미분계수 f\'(a) 의 관계는?',
          correct: 'b→a 일 때 평균변화율의 극한이 f\'(a)',
          distractors: [
            '항상 같다',
            '평균변화율이 항상 더 크다',
            '관계 없다',
            '곱하면 1',
          ],
          explanation:
              _derExp("f'(a) = lim_{b→a} (f(b) − f(a)) / (b − a)", '【평균 → 순간】\n'
              '평균변화율(할선)의 극한(b→a)이 미분계수 f\'(a).'),
        );
      case 3:
        return _choice(
          question:
              'lim_{h→0} (f(2+h)-f(2))/h = 5 이면\n'
              '올바른 해석은?',
          correct: 'f\'(2)=5 (x=2 에서 미분가능)',
          distractors: [
            'f(2)=5',
            'f는 x=2 에서 불연속',
            '접선 기울기는 알 수 없다',
            'f\'(5)=2',
          ],
          explanation:
              _derExp("f'(a) = lim_{h→0} (f(a+h) − f(a)) / h", '【정의 읽기】\n'
              '그 극한값이 곧 f\'(2). 접선 기울기 5.'),
        );
      case 4:
        return _choice(
          question: '다음 중 x=a 에서 미분계수가 없을 수 있는 경우는?',
          correct: '그래프에 뾰족점(모서리)이 있을 때',
          distractors: [
            '다항함수의 임의의 점',
            '일차함수 y=2x+1 의 모든 점',
            'f(x)=x³ 의 x=0',
            'f(x)=x 의 x=5',
          ],
          explanation:
              _derExp("미분가능 ⇒ 좌미분계수 = 우미분계수", '【미분 불능】\n'
              '예: f(x)=|x| at 0 — 좌·우 미분계수 불일치.'),
        );
      default:
        return _choice(
          question: 'f(x)=3x+1 일 때 f\'($a) 의 값은?',
          correct: '3',
          distractors: ['$a', '${3 * a + 1}', '1', '0'],
          explanation:
              _derExp("(mx + c)' = m", '【일차함수】\n'
              'y=mx+c 의 기울기는 항상 m.\n'
              "f'(x)=3 → f'($a)=3."),
        );
    }
  }

  /// 정의 그대로 (f(a+h)−f(a))/h, 중앙차분, (x→a) 형. 정수 답.
  MathProblem _der1DefLimitAt(int index) {
    final rng = Random(_derSeed(1, index + 1700));
    final form = index % 4;
    switch (form) {
      case 0:
        return _der1LimitQuadH(index, rng, central: false);
      case 1:
        return _der1LimitCubicH(index, rng);
      case 2:
        return _der1LimitQuadH(index, rng, central: true);
      default:
        return _der1LimitXtoA(index);
    }
  }

  MathProblem _der1LimitQuadH(int index, Random rng, {required bool central}) {
    const ps = [1, 2, 3, -1];
    const qs = [-4, -3, -2, -1, 0, 1, 2, 3, 5];
    const rs = [-2, 0, 1, 4];
    const as_ = [-3, -2, -1, 1, 2, 3, 4];
    final p = ps[(index * 3 + rng.nextInt(3)) % ps.length];
    final q = qs[(index + rng.nextInt(qs.length)) % qs.length];
    final r = rs[index % rs.length];
    final a = as_[(index * 5 + rng.nextInt(as_.length)) % as_.length];
    final ans = 2 * p * a + q;
    final fStr = _derPoly([(p, 2), (q, 1), (r, 0)]);
    final aLab = _derXa(a);
    final fa = p * a * a + q * a + r;
    if (central) {
      return _derFree(
        question:
            'f(x)=$fStr 일 때\n'
            '정의에 따라\n'
            'lim_{h→0} (f($aLab+h)−f($aLab−h))/(2h)\n'
            '의 값을 구해.',
        answer: '$ans',
        explanation:
            _derExp("f'(a) = lim_{h→0} (f(a+h) − f(a−h)) / (2h)", '【정의 · 중앙차분】\n'
            '다항에서는 이 극한도 f\'($a) 와 같아.\n'
            "f'(x)=${_derPoly([(2 * p, 1), (q, 0)])}\n"
            "f'($a)=${2 * p}·$aLab+($q)=$ans.\n"
            '(전개하면 홀수 차 항만 남아 /2h 후 h→0)'),
      );
    }
    return _derFree(
      question:
          'f(x)=$fStr 일 때\n'
          '정의에 따라\n'
          'lim_{h→0} (f($aLab+h)−f($aLab))/h\n'
          '의 값을 구해.',
      answer: '$ans',
      explanation:
          _derExp("f'(a) = lim_{h→0} (f(a+h) − f(a)) / h", '【정의 그대로】\n'
          'f($aLab)=$fa\n'
          'f($aLab+h)−f($aLab) 를 전개하면\n'
          '일차 항 ${2 * p * a + q}h + (h² 항).\n'
          'h로 나누면 ${2 * p * a + q}+h항 → h→0 이면 $ans.\n'
          "검산: f'(x)=${_derPoly([(2 * p, 1), (q, 0)])}, "
          "f'($a)=$ans."),
    );
  }

  MathProblem _der1LimitCubicH(int index, Random rng) {
    const cs = [1, -1, 2];
    const qs = [-2, -1, 0, 1, 2];
    const as_ = [-2, -1, 1, 2];
    final c = cs[index % cs.length];
    final q = qs[(index + rng.nextInt(qs.length)) % qs.length];
    final a = as_[(index * 2 + rng.nextInt(as_.length)) % as_.length];
    final ans = 3 * c * a * a + q;
    final fStr = _derPoly([(c, 3), (q, 1)]);
    final aLab = _derXa(a);
    return _derFree(
      question:
          'f(x)=$fStr 일 때\n'
          '정의에 따라\n'
          'lim_{h→0} (f($aLab+h)−f($aLab))/h\n'
          '의 값을 구해.',
      answer: '$ans',
      explanation:
          _derExp("f'(a) = lim_{h→0} (f(a+h) − f(a)) / h", '【정의 · 삼차】\n'
          '(x+h)³ = x³+3x²h+3xh²+h³ 이므로\n'
          '(f(x+h)−f(x))/h = ($c)·(3x²+3xh+h²) + ($q)\n'
          'h→0 이면 (3x²)·($c) + ($q) = ${3 * c}x² + ($q).\n'
          "x=$a → f'($a)=$ans.\n"
          "검산: f'(x)=${_derPoly([(3 * c, 2), (q, 0)])}."),
    );
  }

  MathProblem _der1LimitXtoA(int index) {
    const ps = [1, 2, -1];
    const qs = [-3, -1, 0, 2, 4];
    const as_ = [-2, -1, 1, 2, 3];
    final p = ps[index % ps.length];
    final q = qs[(index + 1) % qs.length];
    final r = (index % 3) - 1; // -1,0,1
    final a = as_[(index * 3) % as_.length];
    final ans = 2 * p * a + q;
    final fStr = _derPoly([(p, 2), (q, 1), (r, 0)]);
    final aLab = _derXa(a);
    final fa = p * a * a + q * a + r;
    return _derFree(
      question:
          'f(x)=$fStr 일 때\n'
          '정의에 따라\n'
          'lim_{x→$a} (f(x)−f($aLab))/(x−$aLab)\n'
          '의 값을 구해.',
      answer: '$ans',
      explanation:
          _derExp("f'(a) = lim_{x→a} (f(x) − f(a)) / (x − a)", '【정의 x→a】\n'
          'f($aLab)=$fa\n'
          '분자 f(x)−($fa) 는 (x−$aLab) 로 약분됨.\n'
          '약분 후 x→$a 대입 = $ans.\n'
          "검산: f'(x)=${_derPoly([(2 * p, 1), (q, 0)])}, "
          "f'($a)=$ans."),
    );
  }

  MathProblem _der3At(int index) {
    switch (index % 8) {
      case 0:
        return _choice(
          question: '미분가능과 연속의 관계로 옳은 것은?',
          correct: '미분가능하면 연속이다 (역은 성립하지 않음)',
          distractors: [
            '연속이면 항상 미분가능',
            '관계 없다',
            '미분가능하면 불연속',
            '연속과 미분가능은 동치',
          ],
          explanation:
              '【정리】\n'
              '미분가능 ⇒ 연속.\n'
              '역(연속 ⇒ 미분가능)은 거짓.\n'
              '반례: f(x)=|x| at 0.',
        );
      case 1:
        return _choice(
          question: 'f(x)=|x| 에 대해 옳은 것은?',
          correct: 'x=0 에서 연속이지만 미분가능하지 않다',
          distractors: [
            'x=0 에서 미분가능',
            'x=0 에서 불연속',
            '모든 점에서 미분가능',
            '도함수가 상수 1',
          ],
          explanation:
              '【|x|】\n'
              '연속: lim_{x→0} f(x)=f(0)=0.\n'
              '우미분계수 +1, 좌미분계수 −1 → 불일치 → 미분 불가.',
        );
      case 2:
        return _choice(
          question: 'x=a 에서 미분가능하기 위한 조건으로 알맞은 것은?',
          correct: '좌미분계수와 우미분계수가 존재하고 같다',
          distractors: [
            '함숫값 f(a) 만 있으면 됨',
            '연속만 되면 충분',
            '좌극한=우극한만 되면 충분',
            'f(a)=0',
          ],
          explanation:
              '【판정】\n'
              "f'_-(a)=f'_+(a) (유한) ⇔ 미분가능.\n"
              '연속은 필요조건일 뿐 충분 조건은 아님.',
        );
      case 3:
        return _choice(
          question: '다항함수에 대해 옳은 것은?',
          correct: '모든 실수에서 미분가능하다',
          distractors: [
            '일부 점에서만 미분가능',
            '연속이 아니다',
            '도함수가 없다',
            'x=0 에서만 미분가능',
          ],
          explanation: '다항함수는 ℝ 전체에서 미분가능(사실 무한 번).',
        );
      case 4:
        return _choice(
          question: '다음 중 참인 명제는?',
          correct: 'x=a 에서 불연속이면 미분가능하지 않다',
          distractors: [
            '불연속이어도 미분가능할 수 있다',
            '연속이면 반드시 미분가능',
            '미분계수는 항상 정수',
            '도함수는 항상 연속',
          ],
          explanation:
              '【대우】\n'
              '미분가능 ⇒ 연속 의 대우:\n'
              '불연속 ⇒ 미분 불가.',
        );
      case 5:
        return _choice(
          question: '구간함수가 이음 x=a 에서 미분가능하려면?',
          correct: '연속이고 좌·우 미분계수가 같아야 한다',
          distractors: [
            '함숫값만 같으면 됨',
            '좌극한만 같으면 됨',
            '정의만 되면 됨',
            '항상 미분가능',
          ],
          explanation:
              '【구간함수】\n'
              '① f 연속 at a\n'
              '② 좌·우 f\' 일치\n'
              '둘 다 필요.',
        );
      case 6:
        return _choice(
          question: '다음 중 “연속 O, 미분 X” 가 될 수 있는 것은?',
          correct: '원점에서 꺾인 V자 그래프 (|x| 꼴)',
          distractors: [
            'y=x² (모든 점)',
            'y=2x+1 (모든 점)',
            '불연속 점프 함수 at 그 점',
            'y=x³ at 0 (미분 가능)',
          ],
          explanation: '꺾인 점: 연속 가능, 접선 유일하지 않음 → 미분 불가.',
        );
      default:
        return _choice(
          question: 'f 가 x=a 에서 미분가능하면 반드시 성립하는 것은?',
          correct: 'lim_{x→a} f(x) = f(a)',
          distractors: [
            'f\'(a)=0',
            'f(a)=0',
            'f 가 상수',
            'f\'\'(a) 존재',
          ],
          explanation:
              '미분가능 ⇒ 연속 ⇒ lim_{x→a} f(x)=f(a).\n'
              'f\'(a)=0 은 별개(수평접선).',
        );
    }
  }


  MathProblem _der8At(int index) {
    final slot = index % 8;
    if (slot == 0 || slot == 1) {
      return _der8ConceptMc(index);
    }
    if (slot == 2 || slot == 3) {
      return _der8TangentSlopeAt(index);
    }
    return _der8TangencyAt(index);
  }

  MathProblem _der8ConceptMc(int index) {
    switch (index % 4) {
      case 0:
        return _choice(
          question: '곡선 y=f(x) 위 점 (a,f(a)) 에서의 접선 방정식은?',
          correct: "y − f(a) = f'(a)(x − a)",
          distractors: [
            "y = f'(a) x",
            'y − f(a) = a(x − f(a))',
            'y = f(x)',
            'x = a',
          ],
          explanation: '【접선】 점-기울기. 기울기=f\'(a).',
        );
      case 1:
        return _choice(
          question: '두 곡선 y=f(x), y=g(x) 가 x=c 에서 접할 조건은?',
          correct: 'f(c)=g(c) 이고 f\'(c)=g\'(c)',
          distractors: [
            'f(c)=g(c) 만 되면 됨 (기울기는 무관)',
            "f'(c)=g'(c) 만 되면 됨",
            'f(c)=0 이고 g(c)=0',
            "f'(c)=0",
          ],
          explanation:
              '【접할 조건】\n'
              '같은 점(함숫값) + 같은 기울기(도함수).\n'
              '한쪽만 같으면 교차이거나 평행일 뿐.',
        );
      case 2:
        return _choice(
          question: '접선이 x축에 평행할 조건은?',
          correct: "f'(a)=0",
          distractors: [
            'f(a)=0',
            "f'(a)=1",
            "f''(a)=0 만",
            'f(a)=1',
          ],
          explanation: '기울기 0 ⇔ 수평 접선.',
        );
      default:
        return _choice(
          question: '접선 구하기 순서로 알맞은 것은?',
          correct: "f' 구하기 → m=f'(a) → f(a) → 점-기울기 식",
          distractors: [
            '적분부터 한다',
            'f(a)만 구하면 됨',
            '평균값만 구한다',
            '역함수부터',
          ],
          explanation: '도함수 → 기울기 → 점 → 직선 방정식.',
        );
    }
  }

  MathProblem _der8TangentSlopeAt(int index) {
    final rng = Random(_derSeed(8, index + 80));
    // y=x³+p x + q 위 x=a 접선 기울기 (정수)
    const as_ = [-2, -1, 1, 2, 3];
    const ps = [-3, -1, 0, 1, 2];
    final a = as_[index % as_.length];
    final p = ps[(index + rng.nextInt(3)) % ps.length];
    final q = (index % 5) - 2;
    final m = 3 * a * a + p;
    final fStr = _derPoly([(1, 3), (p, 1), (q, 0)]);
    return _derFree(
      question:
          '곡선 y=$fStr 위의 x=$a 인 점에서\n'
          '접선의 기울기를 구해.',
      answer: '$m',
      explanation:
          '【접선 기울기】\n'
          "y'=${_derPoly([(3, 2), (p, 0)])}\n"
          "x=$a → m=${3 * a * a}+($p)=$m.",
    );
  }

  /// 두 곡선이 접할 조건 — k 또는 판정. 정수 답.
  MathProblem _der8TangencyAt(int index) {
    final kind = index % 4;
    switch (kind) {
      case 0:
        return _derTangencyQuadLine(index, askK: true);
      case 1:
        return _derTangencyCubicLine(index);
      case 2:
        return _derTangencyDecide(index);
      default:
        return _derTangencyQuadLine(index, askK: false);
    }
  }

  /// y=x² 과 y=2c x + k 가 x=c 에서 접함 ⇔ k=−c²
  MathProblem _derTangencyQuadLine(int index, {required bool askK}) {
    const cs = [-3, -2, -1, 1, 2, 3, 4];
    final c = cs[index % cs.length];
    final k = -c * c;
    final twoC = 2 * c;
    final line = twoC == 0
        ? 'k'
        : twoC == 1
            ? 'x+k'
            : twoC == -1
                ? '−x+k'
                : '${_derSigned(twoC)}x+k';
    if (askK) {
      return _derFree(
        question:
            '곡선 y=x² 과 직선 y=$line 이\n'
            '접할 때 상수 k의 값은?',
        answer: '$k',
        explanation:
            '【접할 조건】\n'
            "f'=2x, g'=$twoC → 접점 x=$c\n"
            'f($c)=${c * c}, g($c)=${twoC}·$c+k\n'
            '${c * c}=${twoC * c}+k → k=$k.\n'
            '검산: 접선 y=${_derSigned(twoC)}x${k < 0 ? _derSigned(k) : '+$k'}.',
      );
    }
    // ask c (접점의 x) given k already built in
    return _derFree(
      question:
          '곡선 y=x² 과 직선 y=${_derSigned(twoC)}x${k < 0 ? _derSigned(k) : '+$k'} 이\n'
          '접하는 점의 x좌표를 구해.',
      answer: '$c',
      explanation:
          '【접할 조건】\n'
          "f'=2x = $twoC → x=$c\n"
          'f($c)=${c * c}, 직선도 ${twoC * c + k}=${c * c}.\n'
          '함숫값·기울기 모두 일치 → 접점 x=$c.',
    );
  }

  /// y=x³ 과 y=3c² x + k 가 x=c 에서 접함 ⇔ k=−2c³
  MathProblem _derTangencyCubicLine(int index) {
    const cs = [-2, -1, 1, 2];
    final c = cs[index % cs.length];
    final m = 3 * c * c;
    final k = -2 * c * c * c;
    final ask = index % 2 == 0 ? 'k' : 'm+k';
    if (ask == 'k') {
      return _derFree(
        question:
            '곡선 y=x³ 과 직선 y=${m}x+k 가\n'
            'x=$c 에서 접할 때 상수 k의 값은?',
        answer: '$k',
        explanation:
            '【접할 조건】\n'
            "f'(x)=3x², f'($c)=$m (직선의 기울기와 같음)\n"
            'f($c)=${c * c * c}, g($c)=${m}·$c+k\n'
            '${c * c * c}=${m * c}+k → k=$k.',
      );
    }
    final sum = m + k;
    return _derFree(
      question:
          '곡선 y=x³ 과 직선 y=mx+k 가\n'
          'x=$c 에서 접할 때 m+k의 값은?',
      answer: '$sum',
      explanation:
          '【접할 조건】\n'
          "m=f'($c)=3·${c * c}=$m\n"
          'k=f($c)−m·$c=${c * c * c}−${m * c}=$k\n'
          'm+k=$sum.',
    );
  }

  MathProblem _derTangencyDecide(int index) {
    switch (index % 4) {
      case 0:
        return _choice(
          question: '곡선 y=x² 과 직선 y=2x−1 의 관계로 옳은 것은?',
          correct: 'x=1 에서 접한다',
          distractors: [
            '만나지 않는다',
            '두 점에서 교차한다 (접하지 않음)',
            '모든 점에서 접한다',
            'x=0 에서 접한다',
          ],
          explanation:
              '【판정】\n'
              "f'=2x, g'=2 → x=1\n"
              'f(1)=1, g(1)=1. 값·기울기 일치 → 접해.',
        );
      case 1:
        return _choice(
          question: '곡선 y=x² 과 직선 y=x 의 관계로 옳은 것은?',
          correct: '두 점에서 만나지만 접하지는 않는다',
          distractors: [
            'x=0 에서 접한다',
            'x=1 에서 접한다',
            '만나지 않는다',
            '모든 점에서 접한다',
          ],
          explanation:
              '【반례 · 교점 ≠ 접점】\n'
              '교점 (0,0),(1,1).\n'
              "f'(0)=0≠1, f'(1)=2≠1.\n"
              '만나지만 기울기가 달라 접하지 않아.',
        );
      case 2:
        return _choice(
          question: '곡선 y=x³ 과 직선 y=3x−2 의 관계로 옳은 것은?',
          correct: 'x=1 에서 접한다',
          distractors: [
            '만나지 않는다',
            '접하지 않고 세 점에서 만난다',
            'x=0 에서 접한다',
            'x=−1 에서 접한다',
          ],
          explanation:
              '【판정】\n'
              "f'(1)=3=g', f(1)=1, g(1)=1.\n"
              'x=1 에서 접해 (k=−2).',
        );
      default:
        return _choice(
          question:
              'y=f(x), y=g(x) 가 한 점에서 만나고\n'
              '그 점에서 f\'≠g\' 이면?',
          correct: '교차한다 (접하지 않는다)',
          distractors: [
            '반드시 접한다',
            '만나지 않는다',
            '수평접선이다',
            '롤의 정리가 성립한다',
          ],
          explanation:
              '접하려면 함숫값과 기울기가 모두 같아야 해.\n'
              '기울기가 다르면 가로질러.',
        );
    }
  }

  MathProblem _der9At(int index) {
    final slot = index % 8;
    if (slot == 0 || slot == 1) {
      return _der9ConceptMc(index);
    }
    if (slot == 2 || slot == 3) {
      return _der9RolleVsMvt(index);
    }
    return _der9FindC(index);
  }

  MathProblem _der9ConceptMc(int index) {
    switch (index % 4) {
      case 0:
        return _choice(
          question: '롤의 정리 조건으로 알맞은 것은?',
          correct: 'f 연속 on [a,b], 미분가능 on (a,b), f(a)=f(b)',
          distractors: [
            'f(a)≠f(b) 만',
            '연속만 되면 됨',
            "f'>0 만",
            '다항이 아니면 불가',
          ],
          explanation:
              '【롤】 연속[a,b]·미분가능(a,b)·f(a)=f(b)\n'
              "⇒ ∃c∈(a,b) f'(c)=0.",
        );
      case 1:
        return _choice(
          question: '평균값 정리의 결론으로 옳은 것은?',
          correct: "f'(c) = (f(b)−f(a))/(b−a) 인 c∈(a,b) 존재",
          distractors: [
            "f'(c)=0 항상",
            'f(c)=0',
            "f''(c)=0",
            'c=a 또는 b',
          ],
          explanation: '순간변화율 = 평균변화율인 점이 열린 구간에 존재.',
        );
      case 2:
        return _choice(
          question: '롤의 정리는 평균값 정리의?',
          correct: 'f(a)=f(b) 인 특수 경우',
          distractors: [
            '일반화',
            '반대 명제',
            '적분 버전만',
            '무관',
          ],
          explanation: 'f(a)=f(b) → 평균변화율 0 → f\'(c)=0. 롤 ⊂ 평균값.',
        );
      default:
        return _choice(
          question: '평균값 정리가 보장하는 기하적 의미는?',
          correct: '할선과 평행한 접선이 적어도 하나 존재',
          distractors: [
            '극댓값이 반드시 존재',
            'f가 상수',
            '근이 반드시 존재',
            "f'>0",
          ],
          explanation: '할선 기울기 = 접선 기울기인 점.',
        );
    }
  }

  MathProblem _der9RolleVsMvt(int index) {
    switch (index % 5) {
      case 0:
        return _choice(
          question:
              'f(x)=|x| , 구간 [−1,1]\n'
              'f(−1)=f(1)=1 이지만 롤의 정리를\n'
              '적용할 수 없는 이유는?',
          correct: 'x=0 에서 미분가능하지 않다',
          distractors: [
            'f(−1)≠f(1)',
            '연속이 아니다',
            '다항이 아니라서',
            '구간이 닫혀 있어서',
          ],
          explanation:
              '【흔한 실수】\n'
              '양끝 값만 같다고 롤을 쓰면 안 돼.\n'
              '|x| 는 0에서 뾰족 → 미분 불가 → 가설 실패.\n'
              "실제로 f'=±1 (0 제외) 이라 f'=0 인 점도 없어.",
        );
      case 1:
        return _choice(
          question:
              'f가 [a,b]에서 연속, (a,b)에서 미분가능하고\n'
              'f(a)≠f(b) 일 때 적용할 수 있는 것은?',
          correct: '평균값 정리 (롤의 정리는 불가)',
          distractors: [
            '롤의 정리만',
            '둘 다 적용 가능',
            '둘 다 불가',
            '사이값 정리만',
          ],
          explanation:
              '【구분】\n'
              '롤은 f(a)=f(b) 가 필수.\n'
              '양끝이 다르면 평균값 정리만 적용.',
        );
      case 2:
        return _choice(
          question:
              'f(x)=x²−1, [−1,1] 에 대해\n'
              '옳은 것은?',
          correct: '롤의 정리(및 평균값) 적용 가능, c=0',
          distractors: [
            '롤 적용 불가',
            '평균값만 가능',
            '연속이 아니라서 불가',
            "f'(c)=0 인 c가 없다",
          ],
          explanation:
              '다항, f(−1)=f(1)=0 → 롤.\n'
              "f'=2x=0 → c=0.",
        );
      case 3:
        return _choice(
          question: '다음 중 롤의 정리 가설을 모두 만족하는 것은?',
          correct: 'f(x)=x²−4x+3 를 [1,3]에서',
          distractors: [
            'f(x)=|x| 를 [−1,1]에서',
            '불연속 점프 함수 (양끝 값만 같음)',
            'f(x)=x 를 [0,1]에서 (f(0)≠f(1))',
            'f(x)=1/x 를 [−1,1]에서 (x=0 불연속)',
          ],
          explanation:
              'f(x)=(x−1)(x−3), f(1)=f(3)=0, 다항 → 롤 OK.\n'
              '나머지는 미분가능·연속·양끝 중 하나가 깨짐.',
        );
      default:
        return _choice(
          question: '롤의 정리의 역 “f\'(c)=0 이면 f(a)=f(b)” 는?',
          correct: '거짓 (역은 성립하지 않음)',
          distractors: [
            '참 (항상)',
            '다항일 때만 참',
            '연속이면 참',
            '평균값과 동치',
          ],
          explanation:
              '반례: f(x)=x³, [0,1]. f\'(0)=0 이지만 f(0)≠f(1).\n'
              '(끝점이 아니어도 x³ on [−1,2] 등)',
        );
    }
  }

  /// 롤/평균값에서 c 구하기 — 이차는 중점, 정수 또는 반정수.
  MathProblem _der9FindC(int index) {
    final kind = index % 3;
    if (kind == 0) {
      return _der9RolleQuadratic(index);
    }
    if (kind == 1) {
      return _der9MvtQuadratic(index);
    }
    return _der9RolleCubic(index);
  }

  MathProblem _der9RolleQuadratic(int index) {
    // f=(x-a)(x-b) on [a,b], c=(a+b)/2
    const pairs = <(int, int)>[
      (0, 2),
      (1, 3),
      (-2, 2),
      (-1, 3),
      (0, 4),
      (-3, 1),
      (2, 6),
      (-4, 0),
      (1, 5),
      (-2, 4),
    ];
    final (a, b) = pairs[index % pairs.length];
    final sum = a + b;
    final prod = a * b;
    final fStr = _derPoly([(1, 2), (-sum, 1), (prod, 0)]);
    final cNum = sum;
    String cAns;
    String cExpl;
    if (cNum % 2 == 0) {
      cAns = '${cNum ~/ 2}';
      cExpl = cAns;
    } else {
      cAns = '$cNum/2';
      cExpl = cAns;
    }
    return _derFree(
      question:
          'f(x)=$fStr 를 구간 [$a, $b]에서\n'
          '롤의 정리를 적용할 때 f\'(c)=0 인 c의 값은?\n'
          '(하나만 있으면 그 값)',
      answer: cAns,
      explanation:
          '【롤 · c 구하기】\n'
          'f($a)=f($b)=0, 다항 → 롤 적용.\n'
          "f'(x)=${_derPoly([(2, 1), (-sum, 0)])}=0\n"
          '→ 2x=$sum → c=$cExpl.\n'
          '(이차이므로 구간 중점)',
    );
  }

  MathProblem _der9MvtQuadratic(int index) {
    const pairs = <(int, int)>[
      (0, 2),
      (1, 3),
      (0, 4),
      (-1, 3),
      (2, 4),
      (-2, 2),
      (1, 5),
      (0, 1),
    ];
    const ps = [-3, -1, 0, 1, 2, 4];
    final (a, b) = pairs[index % pairs.length];
    final p = ps[(index * 3) % ps.length];
    final q = (index % 4);
    final fStr = _derPoly([(1, 2), (p, 1), (q, 0)]);
    final cNum = a + b;
    String cAns = cNum % 2 == 0 ? '${cNum ~/ 2}' : '$cNum/2';
    final fa = a * a + p * a + q;
    final fb = b * b + p * b + q;
    final avgNum = fb - fa;
    final avgDen = b - a;
    // avg = a+b+p
    final avg = a + b + p;
    return _derFree(
      question:
          'f(x)=$fStr 를 구간 [$a, $b]에서\n'
          '평균값 정리를 적용할 때\n'
              "f'(c)=(f($b)−f($a))/($b−$a) 인 c의 값은?",
      answer: cAns,
      explanation:
          '【평균값 · c 구하기】\n'
          'f($b)=$fb, f($a)=$fa\n'
          '평균변화율 = $avgNum÷$avgDen = $avg\n'
          "f'(x)=${_derPoly([(2, 1), (p, 0)])}=$avg\n"
          '→ 2c=${cNum} → c=$cAns.\n'
          '(이차이므로 구간 중점)',
    );
  }

  MathProblem _der9RolleCubic(int index) {
    // f=x³-3x² on [0,3] → c=2
    // f=x³-3x+2 : f(-1)=4, f(2)=4 → c=1
    // f=x³-12x : f(-2√3) messy
    // f=x³-3x²+2x : f(0)=0, f(2)=0? 8-12+4=0 yes. f'=3x²-6x+2, D=36-24=12 no
    // Keep two clean cubics + one more constructed
    switch (index % 3) {
      case 0:
        return _derFree(
          question:
              'f(x)=x³−3x² 를 구간 [0, 3]에서\n'
              '롤의 정리를 적용할 때\n'
              'f\'(c)=0 인 c∈(0,3) 의 값은?',
          answer: '2',
          explanation:
              '【롤 · 삼차】\n'
              'f(0)=f(3)=0, 다항 → 롤.\n'
              "f'=3x²−6x=3x(x−2)=0\n"
              'x=0 은 끝점, 열린 구간 안은 c=2.',
        );
      case 1:
        return _derFree(
          question:
              'f(x)=x³−3x+2 를 구간 [−1, 2]에서\n'
              '롤의 정리를 적용할 때\n'
              'f\'(c)=0 인 c∈(−1,2) 의 값은?',
          answer: '1',
          explanation:
              '【롤 · 삼차】\n'
              'f(−1)=4, f(2)=4 → 양끝 같음.\n'
              "f'=3x²−3=3(x−1)(x+1)=0\n"
              'x=−1 은 끝점, 열린 구간 안은 c=1.',
        );
      default:
        return _derFree(
          question:
              'f(x)=x² 를 구간 [0, 2]에서\n'
              '평균값 정리를 적용할 때 c의 값은?',
          answer: '1',
          explanation:
              '【평균값】\n'
              '평균변화율 (4−0)/2=2\n'
              "f'=2x=2 → c=1.",
        );
    }
  }


  /// H-DER-10: 초반 5문항 참고 그래프(scaffold) 유지, 이후 제거
  static const int _der10ScaffoldGraphCount = 5;

  List<MathProblem> _der10WithScaffoldGraphs(int count) {
    final raw = List.generate(count, (i) => _der10At(i));
    return [
      for (var i = 0; i < raw.length; i++)
        (raw[i].geometryExtras?.role == GeometryDiagramRole.scaffold &&
                i >= _der10ScaffoldGraphCount)
            ? raw[i].withoutGeometryDiagram()
            : raw[i],
    ];
  }

  GeometryDiagramExtras _extremaGraph({
    required List<String> markedSides,
    List<String> labels = const [],
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      markedSides: markedSides,
      labels: labels,
      role: GeometryDiagramRole.scaffold,
    );
  }

  /// H-DER 해설: 올바른 적용공식과 풀이 순서로 2단 해설을 만든다.
  String _derExp(String formula, String body) {
    final lines = body
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final content = [for (final l in lines) if (!l.startsWith('【')) l];
    return HighGeometryExplanation.build(
      formula: formula,
      steps: content.isEmpty ? [body.trim()] : content,
      solutionSteps: content.isEmpty ? body.trim() : content.join('\n'),
    );
  }

  /// 주관식 (극값 수치 등) — 문항 아래 그래프 참고
  MathProblem _derFree({
    required String question,
    required String answer,
    required String explanation,
    GeometryDiagramExtras? extras,
  }) {
    return MathProblem(
      question: question.trimRight(),
      answer: answer,
      explanation: explanation,
      horizontalLayout: true,
      geometryExtras: extras,
      symbols: const ['′', '−'],
    );
  }

  MathProblem _der10At(int index) {
    // 0~4: 참고 그래프 포함 (객관식·주관식 혼합)
    // 5~: 그래프 없이 개념·계산
    switch (index % 8) {
      case 0:
        // 객관식 + 극대 스케치 → 오른쪽 그래프 탭
        return _choice(
          question:
              "오른쪽(또는 그래프 탭) 개형을 참고해.\n"
              'f′(c)=0이고 왼쪽에서 f′>0, 오른쪽에서 f′<0이면?',
          correct: 'x=c 에서 극댓값',
          distractors: [
            '극솟값',
            '변곡점만',
            '불연속',
            '판단 불가',
          ],
          explanation:
              _derExp("f′(c)=0 이고 f′의 부호가 + → − 이면 극대", '【제1 판정 · 극대】\n'
              'f′의 부호가 + → −이면 증가에서 감소로 바뀌어\n'
              'x=c 에서 극댓값.\n'
              '그래프: 봉우리 모양.'),
          extras: _extremaGraph(
            markedSides: const ['extrema', 'sign', 'max', '0', '1.5'],
              labels: const ['f′ +→− (극대)'],
          ),
        );
      case 1:
        // 객관식 + 극소 스케치
        return _choice(
          question:
              "그래프 개형을 참고해.\n"
              'f′(c)=0이고 왼쪽에서 f′<0, 오른쪽에서 f′>0이면?',
          correct: 'x=c 에서 극솟값',
          distractors: ['극댓값', 'f(c)=0', '감소만', '불연속'],
          explanation:
              _derExp("f′(c)=0 이고 f′의 부호가 − → + 이면 극소", '【제1 판정 · 극소】\n'
              'f′의 부호가 − → +이면 감소에서 증가로 바뀌어\n'
              'x=c 에서 극솟값.\n'
              '그래프: 골짜기 모양.'),
          extras: _extremaGraph(
            markedSides: const ['extrema', 'sign', 'min', '0', '-1.5'],
              labels: const ['f′ −→+ (극소)'],
          ),
        );
      case 2:
        // 객관식 + cubic x³−3x
        return _choice(
          question:
              '그래프를 참고할 때 f(x)=x³−3x 의 극점 x 좌표는?',
          correct: 'x=±1',
          distractors: ['x=0 만', 'x=±3', 'x=±√3', '없다'],
          explanation:
              _derExp("f′(x)=0 의 해를 구한 뒤 f′의 부호 변화로 극값 판정", "【계산】\n"
              "f′(x)=3x²−3=3(x−1)(x+1)=0 → x=±1.\n"
              'x=−1: +→− → 극대, x=1: −→+ → 극소.'),
          extras: _extremaGraph(
            markedSides: const ['extrema', 'poly3', '1', '0', '-3', '0'],
            labels: const ['y=x³−3x'],
          ),
        );
      case 3:
        // 주관식 + 이차 극소 그래프 → 문제 아래
        return _derFree(
          question:
              '아래 그래프를 참고하여\n'
              'f(x)=x²−4x+1 의 극솟값을 구해.',
          answer: '-3',
          explanation:
              _derExp("f′(x)=0 인 x 에서 f(x) 의 값이 극값", "【주관식 · 극소】\n"
              "f′(x)=2x−4=0 → x=2\n"
              'f(2)=4−8+1=−3.\n'
              'a>0이므로 극솟값.'),
          extras: _extremaGraph(
            markedSides: const ['extrema', 'quad', '1', '2', '-3'],
            labels: const ['y=x²−4x+1'],
          ),
        );
      case 4:
        // 주관식 + cubic 극댓값
        return _derFree(
          question:
              '그래프를 참고하여 f(x)=x³−3x+1 의\n'
              '극댓값을 구해.',
          answer: '3',
          explanation:
              _derExp("f′(x)=0 인 x 에서 f(x) 의 값이 극값", "【주관식】\n"
              "f′(x)=3(x²−1)=0 → x=±1\n"
              'x=−1에서 +→− → 극대\n'
              'f(−1)=−1+3+1=3.'),
          extras: _extremaGraph(
            markedSides: const ['extrema', 'poly3', '1', '0', '-3', '1'],
            labels: const ['y=x³−3x+1'],
          ),
        );
      case 5:
        return _choice(
          question: '열린 구간에서 f′(x)>0이면?',
          correct: 'f는 그 구간에서 증가한다',
          distractors: [
            'f는 감소한다',
            'f는 상수',
            '극대만 있다',
            'f″(x)>0',
          ],
          explanation:
              _derExp("f′(x) > 0 인 구간에서 f 는 증가", "【증가】\n"
            "f′(x)>0이면 그 구간에서 증가해."),
        );
      case 6:
        return _choice(
          question: 'f(x)=x³ 의 x=0 에서 옳은 것은?',
          correct: 'f′(0)=0이지만 극값이 아니다',
          distractors: [
            '극댓값',
            '극솟값',
            '불연속',
            '미분 불능',
          ],
          explanation:
              _derExp("f′(c)=0 이어도 부호 변화가 없으면 극값이 아니다", "【주의】\n"
              "f′(x)=3x²≥0, 부호가 바뀌지 않아 극값 아님.\n"
              '(수평 접선만 있음)'),
        );
      default:
        return _choice(
          question: '임계점에 포함되는 것은?',
          correct: 'f′(c)=0이거나 f′가 c에서 존재하지 않는 점',
          distractors: [
            'f(c)=0 인 점만',
            '연속점만',
            '정수점만',
            '끝점만',
          ],
          explanation:
              _derExp("임계점: f′(c)=0 이거나 f′(c) 가 존재하지 않는 점", '【임계점】\n'
              '극값 후보: f′(c)=0 또는 c에서 미분 불능인 점.'),
        );
    }
  }

  MathProblem _der11At(int index) {
    if (index % 12 == 8) return _derFPrimeGraphSignAt(index);
    if (index % 12 == 9) return _derFPrimeGraphAreaAt(index);
    switch (index % 8) {
      case 0:
        return _choice(
          question: '그래프 개형에 미분이 주는 정보는?',
          correct: '증가·감소 구간과 극대·극소',
          distractors: [
            '정의역만',
            '적분값만',
            '이산 점만',
            '복소수 근',
          ],
          explanation: "f' 부호 → 증감, 극값 → 개형.",
        );
      case 1:
        return _choice(
          question: "f'(x)=0 의 근과 f(x)=0 의 근은?",
          correct: '일반적으로 다르다 (임계점 ≠ x절편)',
          distractors: [
            '항상 같다',
            '항상 중근',
            '개수가 같다',
            '동일 집합',
          ],
          explanation: "f'=0 은 임계점, f=0 은 x절편.",
        );
      case 2:
        return _choice(
          question: '폐구간 [a,b] 최댓값 후보는?',
          correct: '임계점과 양 끝점 f(a), f(b)',
          distractors: [
            '임계점만',
            '끝점만',
            "f''=0 만",
            '임의의 점',
          ],
          explanation: '끝점 + f\'=0(또는 불능) 후보 비교.',
        );
      case 3:
        return _choice(
          question: 'f(x)=x³−3x+1 이 극댓값을 갖는 x는?',
          correct: 'x=−1',
          distractors: ['x=1', 'x=0', 'x=3', 'x=−3'],
          explanation: "f'=3(x²−1), x=−1에서 +→− → 극대.",
        );
      case 4:
        return _choice(
          question: 'f(x)=x³−3x+1 의 극댓값은?',
          correct: '3',
          distractors: ['1', '−1', '0', '2'],
          explanation: 'x=−1, f(−1)=−1+3+1=3.',
        );
      case 5:
        return _choice(
          question: '부등식 f(x)≥0 풀이에 미분이 돕는 것은?',
          correct: '증감표로 함숫값 부호 변화를 파악',
          distractors: [
            '적분만으로 충분',
            '미분과 무관',
            '항상 전체 실수',
            '근이 없으면 미분 불가',
          ],
          explanation: '극값·증감으로 부호표 작성.',
        );
      case 6:
        return _choice(
          question: '접선이 y=k(상수)와 평행한 x는?',
          correct: "f'(x)=0 인 x",
          distractors: [
            'f(x)=k',
            "f'(x)=k",
            "f''(x)=k",
            'x=k',
          ],
          explanation: 'y=k 기울기 0 → f\'=0.',
        );
      default:
        return _choice(
          question: 'f(x)=x² on [−1,2] 의 최댓값·최솟값은?',
          correct: '최댓값 4, 최솟값 0',
          distractors: [
            '최댓값 1, 최솟값 0',
            '최댓값 4, 최솟값 1',
            '최댓값 2, 최솟값 −1',
            '최댓값 0, 최솟값 4',
          ],
          explanation:
              "임계점 x=0, f=0; 끝 f(−1)=1, f(2)=4\n"
              '→ max 4, min 0.',
        );
    }
  }

  MathProblem _derFPrimeGraphSignAt(int index) {
    return _choice(
      question:
          '오른쪽 f′(x) 그래프를 보고 판단해.\n'
          'f(x)가 증가하는 구간은?',
      correct: 'x>1',
      distractors: ['x<1', '모든 실수', '증가하는 구간이 없다', 'x=1만'],
      explanation:
          '【f′(x) 그래프 읽기】\n'
          'f′(x)>0인 구간에서 f(x)는 증가해.\n'
          '그래프는 x=1 오른쪽에서 x축 위에 있으므로 x>1이야.',
      extras: _calculusProblemGraph('fprime_graph_sign'),
    );
  }

  MathProblem _derFPrimeGraphAreaAt(int index) {
    return _choice(
      question:
          '오른쪽 f′(x) 그래프에서 0≤x≤2일 때\n'
          'f(2)−f(0)의 값은?',
      correct: '2',
      distractors: ['0', '1', '4', '−2'],
      explanation:
          '【f′(x) 그래프와 함수값 변화】\n'
          'f(2)−f(0)=∫₀² f′(x) dx야.\n'
          '그래프와 x축 사이 삼각형의 넓이는 2·2÷2=2야.',
      extras: _calculusProblemGraph('fprime_graph_area'),
    );
  }

  MathProblem _der12At(int index) {
    final rng = Random(_derSeed(12, index));
    final t0 = 1 + rng.nextInt(3);
    switch (index % 8) {
      case 0:
        return _choice(
          question: '위치 s(t) 일 때 속도 v(t)는?',
          correct: "v(t)=s'(t)",
          distractors: [
            "v=s''",
            'v=∫s',
            'v=s²',
            'v=1/s',
          ],
          explanation: '【운동】 속도 = 위치의 도함수.',
        );
      case 1:
        return _choice(
          question: '가속도 a(t)는?',
          correct: "a(t)=v'(t)=s''(t)",
          distractors: [
            "a=s'",
            'a=v²',
            'a=s/t',
            'a=0 항상',
          ],
          explanation: '가속도 = 속도의 미분 = 위치의 2계 미분.',
        );
      case 2:
        return _choice(
          question: 's(t)=t³−3t 일 때 t=1 에서 속도는?',
          correct: '0',
          distractors: ['1', '−3', '3', '2'],
          explanation: "v=3t²−3, v(1)=0.",
        );
      case 3:
        return _choice(
          question: 's(t)=t³−3t 일 때 t=$t0 에서 가속도는?',
          correct: '${6 * t0}',
          distractors: ['${3 * t0}', '0', '${t0 * t0}', '3'],
          explanation: "a=v'=6t, a($t0)=${6 * t0}.",
        );
      case 4:
        return _choice(
          question: '속도가 0인 순간은?',
          correct: '정지 · 방향 전환 후보',
          distractors: [
            '항상 가속도 0',
            '위치가 0',
            '불연속',
            '정의 안 됨',
          ],
          explanation: 'v=0 정지. 부호 변화 시 방향 전환.',
        );
      case 5:
        return _choice(
          question: 'f(x)=x²−4x 의 극솟값은?',
          correct: '−4',
          distractors: ['0', '−2', '4', '2'],
          explanation: "f'=2x−4=0 → x=2, f(2)=−4.",
        );
      case 6:
        return _choice(
          question: "다음 중 f'(a) 의 의미가 아닌 것은?",
          correct: '구간 [a−1,a+1] 의 평균변화율 그 자체',
          distractors: [
            'x=a 에서의 순간변화율',
            '접선 기울기',
            '도함수의 a에서의 값',
            '한 점에서의 미분계수',
          ],
          explanation: '평균변화율은 구간 비. f\'(a)는 순간(접선).',
        );
      default:
        return _choice(
          question: '고2 미분 핵심이 아닌 것은?',
          correct: '정적분의 기본정리 (적분 단원)',
          distractors: [
            '미분계수의 정의',
            '접선의 방정식',
            '평균값 정리',
            '증감과 극값',
          ],
          explanation: '정적분 기본정리는 적분 단원.',
        );
    }
  }

  // ── H-DER-13 P0: 곡선 밖 점에서의 접선 ─────────────────
  MathProblem _der13At(int index) {
    switch (index % 10) {
      case 0:
        return _choice(
          question:
              '곡선 위 점에서의 접선(미분8)과 곡선 밖 점에서의 접선(미분13)의 가장 큰 차이는?',
          correct: '밖 점에서는 접점의 x좌표 t를 미지수로 두고 조건식을 세운다',
          distractors: [
            '밖 점에서는 미분을 쓰지 않는다',
            '밖 점에서는 접선이 항상 하나뿐이다',
            '곡선 위에서는 f\'를 쓰지 않는다',
            '둘은 완전히 같은 절차이다',
          ],
          explanation:
              '【08 vs 13】\n'
              '08: 접점 a가 주어짐 → m=f\'(a) 즉시.\n'
              '13: 접점 t 미지 → y₀−f(t)=f\'(t)(x₀−t).',
        );
      case 1:
        return _choice(
          question:
              '곡선 y=f(x)에 접하고 점 (x₀,y₀)을 지나는 직선을 구할 때,\n'
              '접점의 x좌표를 t라 하면 만족해야 하는 조건은?',
          correct: "y₀ − f(t) = f'(t)(x₀ − t)",
          distractors: [
            "y₀ = f'(t)",
            "f'(t) = 0",
            'f(t) = y₀ 만으로 충분',
            "f'(x₀) = f'(t)",
          ],
          explanation:
              '접선 y−f(t)=f\'(t)(x−t)가 (x₀,y₀)를 지남.',
        );
      case 2:
        // y=x², 점 (0,-1): t=±1, 접선 y=2x-1, y=-2x-1
        return _choice(
          question: '곡선 y=x² 에 접하고 점 (0,−1) 을 지나는 접선의 개수는?',
          correct: '2',
          distractors: ['0', '1', '3', '4'],
          explanation:
              '−1−t²=2t(0−t) → t²=1 → t=±1 → 접선 2개.',
        );
      case 3:
        return _choice(
          question: 'y=x² 위의 점 (1,1)에서의 접선은 y=2x−1 이다.\n'
              '같은 곡선에 대해 점 (0,−1)에서 그은 접선 중 기울기가 양인 것은?',
          correct: 'y=2x−1',
          distractors: [
            'y=−2x−1',
            'y=2x+1',
            'y=x−1',
            'y=−x',
          ],
          explanation:
              't=1 → m=2, y−1=2(x−1) → y=2x−1.\n'
              '(곡선 위 (1,1) 접선과 식이 같아도, 출발점은 밖 점 문제.)',
        );
      case 4:
        return _choice(
          question: '점 (x₀,y₀)이 곡선 y=f(x) 위에 있으면 미분13 절차에서 t는?',
          correct: 't=x₀ 이 해가 되고 접점은 그 점 자신이 된다',
          distractors: [
            '항상 해가 없다',
            't는 존재하지 않는다',
            '반드시 t≠x₀',
            'f\'(t)를 쓰지 않는다',
          ],
          explanation: '곡선 위이면 08로 환원. t=x₀가 조건식을 만족.',
        );
      case 5:
        return _choice(
          question: 'y=x²+1 과 점 (0,0) 에 대하여 옳은 설명은?',
          correct: '(0,0)은 곡선 밖이므로 접점 t를 미지수로 둔다',
          distractors: [
            '(0,0)이 곡선 위이므로 즉시 m=f\'(0)',
            '접선이 존재하지 않는다',
            'f\'를 구할 수 없다',
            '항상 접선 0개',
          ],
          explanation: '곡선 위 y≥1 이므로 (0,0)은 밖. 13 유형.',
        );
      case 6:
        return _choice(
          question: '곡선 밖 점 접선 문제에서 t에 대한 방정식의 실근 개수는?',
          correct: '그 점에서 그을 수 있는 접선의 개수',
          distractors: [
            '항상 1',
            '극값의 개수와 항상 같다',
            'f(t)=0 의 근 개수',
            '정의역의 길이',
          ],
          explanation: '조건식의 서로 다른 실근 t마다 접선 1개.',
        );
      case 7:
        return _choice(
          question: 'y=x³ 위의 점 (1,1)에서의 접선 기울기는 3이다.\n'
              '점 (0,−1)에서 y=x³ 에 그은 접선을 구할 때 첫 단계는?',
          correct: '접점 x=t 로 두고 y₀−t³=3t²(x₀−t) 꼴 조건식',
          distractors: [
            'f\'(0)만 계산',
            '적분한다',
            '평균값 정리만 쓴다',
            't=0 으로 고정',
          ],
          explanation: 'f\'(t)=3t². (0,−1) 대입해 t 방정식.',
        );
      case 8:
        return _choice(
          question: '미분8 공식 y−f(a)=f\'(a)(x−a) 를 곡선 밖 점에 그대로 쓰면?',
          correct: '접점이 그 점이라는 가정이 깨져 틀린 직선이 될 수 있다',
          distractors: [
            '항상 올바른 접선이 나온다',
            '계산이 더 빨라질 뿐 결과는 같다',
            '미분불가능해진다',
            '수평접선만 나온다',
          ],
          explanation: '밖 점은 f(a)≠y₀ 이므로 08 공식 전제 불성립.',
        );
      default:
        return _choice(
          question: 'y=x² , 점 (2,1) 에 대해 접선 조건식으로 알맞은 것은?\n'
              '(접점 x=t)',
          correct: '1 − t² = 2t(2 − t)',
          distractors: [
            '1 − t² = 2t',
            't² = 1',
            "f'(2)=1",
            't=2 만 가능',
          ],
          explanation: 'y₀−f(t)=f\'(t)(x₀−t) → 1−t²=2t(2−t).',
        );
    }
  }

  // ── H-DER-14 P0: 접선 개수 · 기울기 조건 ────────────────
  MathProblem _der14At(int index) {
    // 기존 개수·기울기 MC 유지 + 접할 조건(k) 를 옆에 추가
    if (index % 5 == 0 || index % 5 == 1) {
      return _der14TangencyExtra(index);
    }
    return _der14CountMc(index);
  }

  MathProblem _der14TangencyExtra(int index) {
    // 개수 관점의 접할 조건: find k or how many
    if (index % 2 == 0) {
      return _derTangencyCubicLine(index + 3);
    }
    const ks = [-4, -1, 0, 1, 3];
    final k = ks[index % ks.length];
    // y=x² 과 y=k (수평). 접함 ⇔ k=0? Wait f'=2x=0 → x=0, f(0)=0 so k=0 only.
    // Better: y=x³-3x 과 y=m. 수평접선 개수
    // f'=3x²-3=0 → x=±1, 극값 2, -2. 수평접선 2개.
    if (k == 0) {
      return _choice(
        question: '곡선 y=x³−3x 의 수평 접선은 몇 개인가?',
        correct: '2',
        distractors: ['0', '1', '3', '무한'],
        explanation:
            "f'=3x²−3=0 → x=±1. 수평 접선 2개.\n"
            '(극댓값·극솟값에서)',
      );
    }
    return _derFree(
      question:
          '곡선 y=x² 과 직선 y=${2 * (k == 0 ? 1 : k)}x+t 가\n'
          '접할 때 t의 값은?',
      answer: '${-(k == 0 ? 1 : k) * (k == 0 ? 1 : k)}',
      explanation:
          '【접할 조건 · 개수 1】\n'
          "f'=2x = ${2 * (k == 0 ? 1 : k)} → 접점 하나.\n"
          '함숫값 일치에서 t=−(접점)².',
    );
  }

  MathProblem _der14CountMc(int index) {
    final rng = Random(_derSeed(14, index));
    final m = 1 + rng.nextInt(3);
    switch (index % 10) {
      case 0:
        return _choice(
          question: '기울기가 m 인 접선의 개수를 구할 때 푸는 방정식은?',
          correct: "f'(t) = m",
          distractors: [
            'f(t) = m',
            "f''(t) = m",
            'f(t) = 0',
            "f'(t) = 0 만",
          ],
          explanation: '접선 기울기 = f\'(접점) = m.',
        );
      case 1:
        return _choice(
          question: 'y=x³−x 에 기울기 2인 접선은 몇 개인가?',
          correct: '2',
          distractors: ['0', '1', '3', '무한'],
          explanation: "f'=3x²−1=2 → 3x²=3 → x=±1 → 2개.",
        );
      case 2:
        return _choice(
          question: 'y=x³−x 의 수평 접선(기울기 0)의 개수는?',
          correct: '2',
          distractors: ['0', '1', '3', '4'],
          explanation: "f'=3x²−1=0 → x=±1/√3 → 2개.",
        );
      case 3:
        return _choice(
          question: 'y=x³ 에 기울기 0인 접선은?',
          correct: '1개 (x=0 에서 수평접선, 극값은 아님)',
          distractors: [
            '0개',
            '2개',
            '3개',
            '모든 x에서 수평',
          ],
          explanation: "f'=3x²=0 → x=0 중근. 부호 불변 → 극값 없음.",
        );
      case 4:
        return _choice(
          question: '미분14(개수)와 미분13(밖 점)의 공통점은?',
          correct: '둘 다 t에 대한 방정식의 실근 개수가 핵심이 될 수 있다',
          distractors: [
            '둘 다 적분만 사용',
            '둘 다 f\'를 쓰지 않는다',
            '항상 답이 1이다',
            '평균값 정리와 동일',
          ],
          explanation: '13: 조건식 근 개수=접선 개수. 14: f\'=m 근 개수.',
        );
      case 5:
        return _choice(
          question: 'y=x² 에 기울기 m 인 접선은 (m은 실수)?',
          correct: '모든 실수 m 에 대해 정확히 1개',
          distractors: [
            'm>0 일 때만 2개',
            '항상 0개',
            'm=0 만 존재',
            '항상 2개',
          ],
          explanation: "f'=2x=m → x=m/2 유일.",
        );
      case 6:
        return _choice(
          question: "f'(x)=3x²−3 일 때, 기울기 9인 접점의 x는?",
          correct: 'x=±2',
          distractors: ['x=±1', 'x=0', 'x=3', 'x=±3'],
          explanation: '3x²−3=9 → 3x²=12 → x²=4.',
        );
      case 7:
        return _choice(
          question: '접선의 개수가 바뀌는 임계 상황은?',
          correct: "f'(t)=m 의 중근·판별식 0 등 근의 개수가 바뀌는 경우",
          distractors: [
            'f가 연속이기만 하면 항상 같음',
            '적분상수 C 에만 의존',
            '정의역이 실수이면 항상 2',
            'f(0) 값만 보면 됨',
          ],
          explanation: '이차 f\'면 판별식으로 0·1·2개 전환.',
        );
      case 8:
        return _choice(
          question: '곡선 밖 점 P에서 그은 접선 개수를 묻는 것은 주로?',
          correct: '미분13 조건식의 실근 개수 (미분14와 연결)',
          distractors: [
            '오직 롤의 정리',
            'f(P) 값만',
            '부정적분',
            '항상 3',
          ],
          explanation: '13의 t방정식 실근 수 = 접선 수.',
        );
      default:
        return _choice(
          question: 'y=x³−3x 에서 기울기가 $m 인 접선의 개수를 구하려면?',
          correct: "3x²−3 = $m 의 실근 개수",
          distractors: [
            'x³−3x = $m 의 실근 개수',
            "f''(x)=$m",
            'x=$m 만 본다',
            '극값의 개수만 본다',
          ],
          explanation: "f'=3x²−3. 기울기 조건 f'=m.",
        );
    }
  }

  // ── H-DER-15 P0: 삼차함수 그래프 유형 ───────────────────
  MathProblem _der15At(int index) {
    final rng = Random(_derSeed(15, index));
    switch (index % 10) {
      case 0:
        return _choice(
          question: '미분10(일반 증감)과 미분15(삼차 유형)의 차이는?',
          correct: '15는 삼차 f와 f′(이차) 구조·계수 결정 유형에 특화한다',
          distractors: [
            '15는 미분을 쓰지 않는다',
            '10은 삼차만 다룬다',
            '차이는 없다',
            '15는 적분 단원이다',
          ],
          explanation: '15는 삼차함수와 그 도함수의 계수를 정하는 유형만 모은 레벨이야.',
        );
      case 1:
        return _choice(
          question: 'f(x)=x³−3x 의 극댓값·극솟값은?',
          correct: '극댓값 2, 극솟값 −2',
          distractors: [
            '극댓값 0, 극솟값 0',
            '극댓값 3, 극솟값 −3',
            '극댓값 1, 극솟값 −1',
            '극값 없음',
          ],
          explanation: "f'=3(x²−1), x=±1. f(−1)=2, f(1)=−2.",
        );
      case 2:
        return _choice(
          question: 'f(x)=x³ 에 대해 옳은 것은?',
          correct: "f'(0)=0 이지만 극값이 아니다 (부호 불변)",
          distractors: [
            'x=0 에서 극댓값',
            'x=0 에서 극솟값',
            '극댓값이 2개',
            '미분불가능',
          ],
          explanation: "f'=3x²≥0. +→+ 이므로 극값 아님.",
        );
      case 3:
        return _choice(
          question: '삼차 f(x)=ax³+bx²+cx+d (a≠0) 의 f′ 판별식 D>0 이면?',
          correct: '서로 다른 극댓값·극솟값이 하나씩 있다',
          distractors: [
            '극값이 없다',
            '극댓값이 3개',
            '항상 순증가',
            '미분불가능',
          ],
          explanation: 'f′ 이차 D>0 → 임계점 2 → 보통 극대·극소 각 1.',
        );
      case 4:
        return _choice(
          question: '“x=1 과 x=−1 에서 극값을 갖는다”는 삼차 f에 대해 뜻하는 것은?',
          correct: "f'(1)=f'(−1)=0",
          distractors: [
            'f(1)=f(−1)=0 만',
            "f''(1)=0",
            'f가 일차',
            '접선이 없다',
          ],
          explanation: '극값 후보면 임계점 → f′=0 (미분가능 시).',
        );
      case 5:
        return _choice(
          question: 'f(x)=x³−3x²+2 에 대해 f′(x)=0 의 해는?',
          correct: 'x=0, 2',
          distractors: ['x=1', 'x=−1,1', 'x=2만', '해 없음'],
          explanation: "f'=3x²−6x=3x(x−2).",
        );
      case 6:
        return _choice(
          question: 'a>0 인 삼차에서 f′의 판별식 D<0 이면 그래프 개형은?',
          correct: '극값 없이 전체에서 증가',
          distractors: [
            '극대·극소 모두 있음',
            '항상 감소만',
            '불연속',
            '주기함수',
          ],
          explanation: "f'>0 항상(a>0,D<0) → 순증가.",
        );
      case 7:
        return _choice(
          question: '극댓값이 극솟값보다 항상 큰가 (삼차, 극값 2개)?',
          correct: '왼쪽 극값이 극대이면 그 함숫값이 오른쪽 극소보다 크다',
          distractors: [
            '항상 극솟값 > 극댓값',
            '비교 불가',
            '둘은 항상 같다',
            'a의 부호와 무관하게 거짓',
          ],
          explanation: 'a>0: 왼쪽 극대·오른쪽 극소, M>m.',
        );
      case 8:
        return _choice(
          question: 'f(x)=x³−3x 의 증가 구간은?',
          correct: '(−∞,−1] ∪ [1,∞)',
          distractors: [
            '[−1,1]',
            '(−1,1)',
            '전체 실수',
            '공집합',
          ],
          explanation: "f'≥0 ⇔ |x|≥1 (끝점 포함 관례는 교재 따름).",
        );
      default:
        // k=1이면 ±√1과 ±1이 겹치고, k=3이면 ±√9와 ±3이 겹치므로 2·5만 쓴다.
        final k = rng.nextBool() ? 2 : 5;
        return _choice(
          question: 'f(x)=x³−${3 * k}x 에서 극점의 x좌표는?',
          correct: 'x=±√$k',
          distractors: ['x=±$k', 'x=0만', 'x=±√${3 * k}', '극점 없음'],
          explanation: "f′(x)=3x²−${3 * k}=0 → x²=$k → x=±√$k.",
        );
    }
  }

  // ── H-DER-16 P0: f(x)=k 실근 개수 ─────────────────────
  MathProblem _der16At(int index) {
    switch (index % 10) {
      case 0:
        return _choice(
          question: '방정식 f(x)=k 의 서로 다른 실근 개수는 기하적으로?',
          correct: 'y=f(x) 와 직선 y=k 의 교점 개수',
          distractors: [
            'f\'(x)=k 의 근 개수',
            'f(x)=0 의 근 개수만',
            '항상 3',
            '적분값',
          ],
          explanation: '수평선 y=k 와의 교점 = 실근.',
        );
      case 1:
        return _choice(
          question: 'f(x)=x³−3x 의 극댓값 2, 극솟값 −2 일 때\n'
              'k=0 인 방정식 f(x)=k 의 서로 다른 실근 개수는?',
          correct: '3',
          distractors: ['1', '2', '0', '4'],
          explanation: '−2<0<2 이므로 극대·극소 사이 → 보통 3실근.',
        );
      case 2:
        return _choice(
          question: '같은 f(x)=x³−3x 에서 k=3 이면 실근 개수는?',
          correct: '1',
          distractors: ['2', '3', '0', '4'],
          explanation: 'k>극댓값 2 → 수평선이 위쪽만 만남 → 1실근.',
        );
      case 3:
        return _choice(
          question: '같은 f에서 k=2 이면 (극댓값과 같음) 서로 다른 실근 개수는?',
          correct: '2',
          distractors: ['1', '3', '0', '4'],
          explanation: '극대에서 접하듯 만나고 오른쪽에서 한 번 더 → 보통 2.',
        );
      case 4:
        return _choice(
          question: '미분16과 미분11의 차이는?',
          correct: '16은 f(x)=k 실근 개수(수평선 교점)에 집중한다',
          distractors: [
            '16은 접선만 다룬다',
            '11은 k 문제를 다루지 않는다',
            '차이는 없다',
            '16은 속도만',
          ],
          explanation: '11은 활용 종합, 16은 k-실근 유형 특화.',
        );
      case 5:
        return _choice(
          question: '삼차·극값 2개, 극댓값 M, 극솟값 m (M>m) 일 때\n'
              'm<k<M 이면 f(x)=k 실근 개수는?',
          correct: '3',
          distractors: ['1', '2', '0', '무한'],
          explanation: '표준 개형: 극대·극소 사이 수평선은 세 번 만남.',
        );
      case 6:
        return _choice(
          question: 'f(x)=x³ 에서 f(x)=0 의 실근 개수는?',
          correct: '1 (중근 x=0)',
          distractors: ['3', '2', '0', '무한'],
          explanation: 'x³=0 → x=0 (삼중근, 서로 다른 실근 1).',
        );
      case 7:
        return _choice(
          question: '실근 개수를 세기 위한 권장 절차는?',
          correct: 'f′=0 → 극값 계산 → k와 비교',
          distractors: [
            '적분부터 한다',
            'f(0)만 본다',
            '평균값 정리만',
            '항상 3이라 답한다',
          ],
          explanation: '16 개념: 극값과 k 비교가 핵심.',
        );
      case 8:
        return _choice(
          question: 'f 가 순증가 삼차(극값 없음)이면 f(x)=k 실근 개수는?',
          correct: '모든 실수 k 에 대해 1',
          distractors: [
            'k에 따라 0 또는 2',
            '항상 3',
            '항상 0',
            'k>0 만 1',
          ],
          explanation:
              '연속·순증가·lim_{x→−∞} f(x)=−∞, lim_{x→∞} f(x)=∞\n'
              '→ 전단사 → 근 1.',
        );
      default:
        return _choice(
          question: 'y=f(x) 와 y=k 가 극소점에서만 접하듯 만나면?',
          correct: '그 k에서는 서로 다른 실근이 2개(또는 중근 포함 세기 주의)인 경우가 많다',
          distractors: [
            '반드시 실근 0',
            '반드시 실근 4',
            '미분 불가',
            'f′ 불필요',
          ],
          explanation: 'k=m(극소)이면 접점+다른 교점 패턴이 흔함.',
        );
    }
  }

  // ══════════════════════════════════════════════════════════
  // H-DER-17  그래프 (−3,3) · 정수점 극한·연속·미분가능 개수
  //  xs = −3..3 (6 직선 파편), 분석 정수: −2,−1,0,1,2
  // ══════════════════════════════════════════════════════════

  static const List<int> _der17Xs = [-3, -2, -1, 0, 1, 2, 3];

  /// 분석 대상 경계 인덱스 (x=−2..2 → bi 1..5)
  static const List<int> _der17AnalysisBi = [1, 2, 3, 4, 5];

  MathProblem _der17At(int index) {
    final g = _der17BuildGraph(index);
    final c = _der17Counts(g);
    final kind = index % 10;
    return switch (kind) {
      0 => _der17Ask(g, c, ask: _Der17Ask.lim),
      1 => _der17Ask(g, c, ask: _Der17Ask.cont),
      2 => _der17Ask(g, c, ask: _Der17Ask.disc),
      3 => _der17Ask(g, c, ask: _Der17Ask.diff),
      4 => _der17Ask(g, c, ask: _Der17Ask.sumLimCont),
      5 => _der17Ask(g, c, ask: _Der17Ask.sumContDiff),
      6 => _der17Ask(g, c, ask: _Der17Ask.sumDiscDiff),
      7 => _der17Ask(g, c, ask: _Der17Ask.sumLimDiff),
      8 => _der17Ask(g, c, ask: _Der17Ask.sumLimDisc),
      _ => _der17Ask(g, c, ask: _Der17Ask.sumContDisc),
    };
  }

  /// yL/yR: 구간 i ∈ [xs[i], xs[i+1]] 끝 높이, fc: x=xs[j] 함숫값
  ({List<int> yL, List<int> yR, List<int?> fc}) _der17BuildGraph(int index) {
    final rng = Random(_derSeed(17, index));
    final yL = List<int>.generate(6, (_) => rng.nextInt(7) - 3);
    final yR = List<int>.generate(6, (_) => rng.nextInt(7) - 3);
    final fc = List<int?>.filled(7, null);

    // 내부 경계 j=1..5 에 패턴 부여
    for (final j in _der17AnalysisBi) {
      final roll = (index + j * 5 + rng.nextInt(3)) % 6;
      final leftH = yR[j - 1];
      // rightH initially yL[j]
      if (roll == 0) {
        // 매끄러운 연결 (연속+미분가능): 높이·기울기 일치
        final h = leftH;
        yR[j - 1] = h;
        yL[j] = h;
        // 같은 기울기
        final slope = (rng.nextInt(5) - 2); // -2..2
        // 왼쪽 구간 기울기 = yR[j-1]-yL[j-1]
        yL[j - 1] = (h - slope).clamp(-3, 3);
        yR[j - 1] = h;
        yL[j] = h;
        yR[j] = (h + slope).clamp(-3, 3);
        fc[j] = h;
      } else if (roll == 1) {
        // 연속 모서리 (연속·극한O, 미분X)
        final h = leftH;
        yR[j - 1] = h;
        yL[j] = h;
        fc[j] = h;
        // 기울기 다르게
        final sL = yR[j - 1] - yL[j - 1];
        var sR = sL + (rng.nextBool() ? 2 : -2);
        if (sR == sL) sR = sL + 1;
        yR[j] = (yL[j] + sR).clamp(-3, 3);
        // 재조정: 오른쪽 기울기가 sL과 달라야 함
        if (yR[j] - yL[j] == sL) {
          yR[j] = (yL[j] + sL + (sL >= 0 ? -2 : 2)).clamp(-3, 3);
        }
      } else if (roll == 2) {
        // 구멍 (극한 존재, 불연속)
        final h = leftH;
        yR[j - 1] = h;
        yL[j] = h;
        fc[j] = null;
      } else if (roll == 3) {
        // 고립점 (극한 O, f ≠ lim)
        final h = leftH;
        yR[j - 1] = h;
        yL[j] = h;
        var other = (h + 2).clamp(-3, 3);
        if (other == h) other = (h - 2).clamp(-3, 3);
        fc[j] = other;
      } else if (roll == 4) {
        // 점프 (극한 없음, 불연속)
        var rH = yL[j];
        if (rH == leftH) {
          rH = (leftH + 2).clamp(-3, 3);
          if (rH == leftH) rH = (leftH - 2).clamp(-3, 3);
        }
        yL[j] = rH;
        fc[j] = rng.nextBool() ? leftH : rH;
      } else {
        // 점프 + 구멍
        var rH = (leftH + (rng.nextBool() ? 2 : -2)).clamp(-3, 3);
        if (rH == leftH) rH = (leftH + 1).clamp(-3, 3);
        yL[j] = rH;
        fc[j] = null;
      }
    }

    // 끝점 x=±3 함숫값 (분석 대상 아님, 그래프 완성용)
    fc[0] = yL[0];
    fc[6] = yR[5];

    // 다양성 보장: 분석점 중 최소 1 점프, 1 모서리/구멍
    var hasJump = false;
    var hasCornerOrHole = false;
    for (final j in _der17AnalysisBi) {
      if (yR[j - 1] != yL[j]) hasJump = true;
      final limOk = yR[j - 1] == yL[j];
      final contOk = limOk && fc[j] != null && fc[j] == yR[j - 1];
      final sL = yR[j - 1] - yL[j - 1];
      final sR = yR[j] - yL[j];
      if (contOk && sL != sR) hasCornerOrHole = true;
      if (limOk && !contOk) hasCornerOrHole = true;
    }
    if (!hasJump) {
      final j = 2 + (index % 3); // 2,3,4
      yL[j] = (yR[j - 1] + 2).clamp(-3, 3);
      if (yL[j] == yR[j - 1]) yL[j] = (yR[j - 1] - 2).clamp(-3, 3);
      fc[j] = yR[j - 1];
    }
    if (!hasCornerOrHole) {
      final j = 1 + (index % 4);
      final h = yR[j - 1];
      yL[j] = h;
      yR[j - 1] = h;
      fc[j] = h;
      // force corner
      if (yR[j] - yL[j] == yR[j - 1] - yL[j - 1]) {
        yR[j] = (yL[j] + 2).clamp(-3, 3);
        if (yR[j] - yL[j] == yR[j - 1] - yL[j - 1]) {
          yR[j] = (yL[j] - 2).clamp(-3, 3);
        }
      }
    }

    return (yL: yL, yR: yR, fc: fc);
  }

  ({int lim, int cont, int disc, int diff}) _der17Counts(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    var lim = 0, cont = 0, disc = 0, diff = 0;
    for (final j in _der17AnalysisBi) {
      final L = g.yR[j - 1];
      final R = g.yL[j];
      final limOk = L == R;
      if (limOk) lim++;
      final f = g.fc[j];
      final contOk = limOk && f != null && f == L;
      if (contOk) {
        cont++;
      } else {
        disc++;
      }
      final sL = g.yR[j - 1] - g.yL[j - 1];
      final sR = g.yR[j] - g.yL[j];
      if (contOk && sL == sR) diff++;
    }
    return (lim: lim, cont: cont, disc: disc, diff: diff);
  }

  GeometryDiagramExtras _der17GraphExtras(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.rationalLimitGraph,
      labels: const ['piece6', '(-3,3)'],
      markedSides: [
        'piece6',
        for (var i = 0; i < 6; i++) ...['${g.yL[i]}', '${g.yR[i]}'],
        for (final v in g.fc) v == null ? 'none' : '$v',
      ],
    );
  }

  String _der17PointTable(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
  ) {
    final buf = StringBuffer();
    for (final j in _der17AnalysisBi) {
      final x = _der17Xs[j];
      final L = g.yR[j - 1];
      final R = g.yL[j];
      final limOk = L == R;
      final f = g.fc[j];
      final contOk = limOk && f != null && f == L;
      final sL = g.yR[j - 1] - g.yL[j - 1];
      final sR = g.yR[j] - g.yL[j];
      final diffOk = contOk && sL == sR;
      buf.writeln(
        'x=$x: 좌=$L 우=$R '
        'lim_{t→$x} f(t)${limOk ? '= $L' : ' 없음'}  '
        'f=${f ?? '미정'}  '
        '${contOk ? '연속' : '불연속'}  '
        '${diffOk ? '미분O' : '미분X'}',
      );
    }
    return buf.toString().trimRight();
  }

  MathProblem _der17Ask(
    ({List<int> yL, List<int> yR, List<int?> fc}) g,
    ({int lim, int cont, int disc, int diff}) c, {
    required _Der17Ask ask,
  }) {
    late String stem;
    late String correct;
    late String explainFocus;
    switch (ask) {
      case _Der17Ask.lim:
        stem = '극한값(유한)이 존재하는 점의 개수는?';
        correct = '${c.lim}';
        explainFocus = '극한 존재 = 좌극한=우극한 → ${c.lim}개';
      case _Der17Ask.cont:
        stem = '연속인 점의 개수는?';
        correct = '${c.cont}';
        explainFocus = '연속 = 극한 존재 ∧ 극한값=f(a) → ${c.cont}개';
      case _Der17Ask.disc:
        stem = '불연속인 점의 개수는?';
        correct = '${c.disc}';
        explainFocus = '불연속 = 5 − 연속 = ${c.disc}개';
      case _Der17Ask.diff:
        stem = '미분가능한 점의 개수는?';
        correct = '${c.diff}';
        explainFocus =
            '미분가능 = 연속 ∧ 좌·우 기울기 일치 → ${c.diff}개';
      case _Der17Ask.sumLimCont:
        stem = '「극한값이 존재하는 점의 개수」와\n'
            '「연속인 점의 개수」의 합은?';
        correct = '${c.lim + c.cont}';
        explainFocus =
            '극한 ${c.lim} + 연속 ${c.cont} = ${c.lim + c.cont}';
      case _Der17Ask.sumContDiff:
        stem = '「연속인 점의 개수」와\n'
            '「미분가능한 점의 개수」의 합은?';
        correct = '${c.cont + c.diff}';
        explainFocus =
            '연속 ${c.cont} + 미분가능 ${c.diff} = ${c.cont + c.diff}';
      case _Der17Ask.sumDiscDiff:
        stem = '「불연속인 점의 개수」와\n'
            '「미분가능한 점의 개수」의 합은?';
        correct = '${c.disc + c.diff}';
        explainFocus =
            '불연속 ${c.disc} + 미분가능 ${c.diff} = ${c.disc + c.diff}';
      case _Der17Ask.sumLimDiff:
        stem = '「극한값이 존재하는 점의 개수」와\n'
            '「미분가능한 점의 개수」의 합은?';
        correct = '${c.lim + c.diff}';
        explainFocus =
            '극한 ${c.lim} + 미분가능 ${c.diff} = ${c.lim + c.diff}';
      case _Der17Ask.sumLimDisc:
        stem = '「극한값이 존재하는 점의 개수」와\n'
            '「불연속인 점의 개수」의 합은?';
        correct = '${c.lim + c.disc}';
        explainFocus =
            '극한 ${c.lim} + 불연속 ${c.disc} = ${c.lim + c.disc}';
      case _Der17Ask.sumContDisc:
        stem = '「연속인 점의 개수」와\n'
            '「불연속인 점의 개수」의 합은?';
        correct = '${c.cont + c.disc}';
        explainFocus =
            '연속 ${c.cont} + 불연속 ${c.disc} = 5 (전체 정수점)';
    }

    final ans = int.parse(correct);
    final isSum = switch (ask) {
      _Der17Ask.lim ||
      _Der17Ask.cont ||
      _Der17Ask.disc ||
      _Der17Ask.diff =>
        false,
      _ => true,
    };
    return _der17NumberChoice(
      question:
          '오른쪽 그래프는 열린 구간 (−3, 3) 에서 정의된\n'
          '함수 y=f(x) 의 일부이다.\n'
          '이 구간 위의 정수 x 에 대하여\n'
          '$stem',
      correct: ans,
      max: isSum ? 10 : 5,
      explanation:
          '【그래프 읽기 · (−3,3) 정수점】\n'
          '대상: x = −2, −1, 0, 1, 2 (5개)\n'
          '○ = 파편 끝(좌·우극한), ● = f(값)\n\n'
          '${_der17PointTable(g)}\n\n'
          '집계: 극한 ${c.lim} · 연속 ${c.cont} · '
          '불연속 ${c.disc} · 미분가능 ${c.diff}\n'
          '$explainFocus\n\n'
          '※ 미분가능 ⊂ 연속 ⊂ 극한 존재',
      extras: _der17GraphExtras(g),
    );
  }

  /// 개수 보기: ①→⑤가 연속 오름차순이 되도록 정답 주변 5칸.
  MathProblem _der17NumberChoice({
    required String question,
    required int correct,
    required String explanation,
    required GeometryDiagramExtras extras,
    int min = 0,
    int max = 10,
  }) {
    final lo = min < max ? min : max;
    final hi = min < max ? max : min;
    var start = correct - 2;
    if (start < lo) start = lo;
    if (start + 4 > hi) start = hi - 4;
    if (start < lo) start = lo;
    final five = List<int>.generate(5, (i) => start + i);
    final idx = five.indexOf(correct);
    final safeIdx = idx >= 0 ? idx : 0;
    if (idx < 0) five[0] = correct;
    final buf = StringBuffer(question.trimRight())
      ..writeln()
      ..writeln('(답: 번호만 1~5)');
    for (var i = 0; i < five.length; i++) {
      buf.writeln('${i + 1}. ${five[i]}');
    }
    final dualExpl = DualPaneText.tryParse(explanation) != null
        ? explanation
        : DualPaneText.encode('정답 $correct', explanation.trim());
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '${safeIdx + 1}',
      explanation: dualExpl,
      horizontalLayout: true,
      geometryExtras: extras,
      symbols: const ['∞'],
      multipleChoiceGridLayout: true,
    );
  }

  // ── H-DER-18·19 변화율 비교 그래프 ──

  ({List<RateGraphPoint> f, List<RateGraphPoint> g, int a, int b, int c,
      double fa, double fb, double fc, double dfa, double dfb})
  _rateGraphModel(int index, {bool includeComparison = false}) {
    final variant = index % 4;
    double f(double x) => switch (variant) {
          0 => x * x + 2 * x + 2,
          1 => -x * x + 2 * x + 5,
          2 => x * x - 2 * x + 3,
          _ => -x * x - 2 * x + 8,
        };
    double df(double x) => switch (variant) {
          0 => 2 * x + 2,
          1 => -2 * x + 2,
          2 => 2 * x - 2,
          _ => -2 * x - 2,
        };
    double g(double x) => 2 * f(x) + 1;
    final a = -2;
    final b = 1;
    final c = 2;
    final xs = [for (var i = 0; i <= 32; i++) -3.2 + i * 0.2];
    return (
      f: [for (final x in xs) RateGraphPoint(x, f(x))],
      g: includeComparison
          ? [for (final x in xs) RateGraphPoint(x, g(x))]
          : const <RateGraphPoint>[],
      a: a,
      b: b,
      c: c,
      fa: f(a.toDouble()),
      fb: f(b.toDouble()),
      fc: f(c.toDouble()),
      dfa: df(a.toDouble()),
      dfb: df(b.toDouble()),
    );
  }

  GeometryDiagramExtras _rateGraphExtras(
    ({List<RateGraphPoint> f, List<RateGraphPoint> g, int a, int b, int c,
        double fa, double fb, double fc, double dfa, double dfb}) model,
  ) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.rateCompareGraph,
    labels: const ['A(a,f(a))', 'B(b,f(b))'],
    rateGraph: RateCompareGraphData(
      curve: model.f,
      comparisonCurve: model.g,
      a: model.a.toDouble(),
      b: model.b.toDouble(),
      c: model.c.toDouble(),
      fa: model.fa,
      fb: model.fb,
      fc: model.fc,
    ),
  );

  String _rateNumber(double value) {
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  MathProblem _der18RateCompareAt(int index) {
    final kind = index % 8;
    final m = _rateGraphModel(index, includeComparison: kind == 6);
    final avg = (m.fb - m.fa) / (m.b - m.a);
    late String correct;
    late String stem;
    late String focus;
    List<String>? sideOptions;
    switch (kind) {
      case 0:
        correct = m.fa / m.a < m.fb / m.b
            ? '(f(a))/(a) < (f(b))/(b)'
            : '(f(a))/(a) > (f(b))/(b)';
        stem = '두 점의 원점 기준 평균변화율을 비교해.';
        focus = 'f(a)/a=${_rateNumber(m.fa / m.a)}, f(b)/b=${_rateNumber(m.fb / m.b)}';
      case 1:
        final relation = avg < 1 ? '<' : avg > 1 ? '>' : '=';
        correct = '평균변화율 $relation 1';
        stem = 'AB의 평균변화율과 기준선 y=x의 기울기를 비교해.';
        focus = '평균변화율=${_rateNumber(avg)}, 기준선 기울기=1';
      case 2:
        correct = rateSideOfLine(m.fa - m.a, m.fb - m.b);
        sideOptions = rateSideOptions;
        stem = 'A, B가 기준선 y=x의 어느 쪽에 있는지 골라.';
        focus = 'f(a)−a=${_rateNumber(m.fa - m.a)}, f(b)−b=${_rateNumber(m.fb - m.b)}';
      case 3:
        final relation = m.dfa < m.dfb ? '<' : m.dfa > m.dfb ? '>' : '=';
        correct = "f'(a) $relation f'(b)";
        stem = 'A와 B에서의 순간변화율을 비교해.';
        focus = "f'(a)=${_rateNumber(m.dfa)}, f'(b)=${_rateNumber(m.dfb)}";
      case 4:
        correct = m.dfa < avg && avg < m.dfb ? "f'(a) < 평균변화율 < f'(b)" : '위 부등식이 성립하지 않음';
        stem = '곡선의 접선 기울기와 현의 기울기를 비교해.';
        focus = "f'(a)=${_rateNumber(m.dfa)}, 평균=${_rateNumber(avg)}, f'(b)=${_rateNumber(m.dfb)}";
      case 5:
        correct = "lim_{h→0} (f(a+h)−f(a))/(h) = f'(a)";
        stem = 'A에서 순간변화율을 나타내는 극한식을 골라.';
        focus = "h가 0으로 갈 때 할선 기울기가 f'(a)에 가까워져.";
      case 6:
        correct = '2';
        stem = '두 곡선의 같은 구간 변화율 비를 구해.';
        focus = 'g=2f+1이므로 (g(b)−g(a))/(f(b)−f(a))=2';
      default:
        final left = m.a * m.fa;
        final right = m.b * m.fb;
        correct = '${left < right ? '<' : '>'}, ${m.fa / m.a < 1 ? '<' : '>'}';
        stem = 'a·f(a)와 b·f(b), 그리고 (f(a))/(a)와 1을 비교해.';
        focus = 'a·f(a)=${_rateNumber(left)}, b·f(b)=${_rateNumber(right)}';
    }
    final distractors = sideOptions ?? <String>[
      '반대 방향의 비교',
      '두 값이 같다',
      '판단할 수 없다',
      '기울기는 항상 0이다',
      '그래프의 높이만 비교한다',
    ];
    return _choice(
      question:
          '오른쪽 그래프의 A(a,f(a)), B(b,f(b))를 기준으로\n'
          '$stem',
      correct: correct,
      distractors: distractors,
      explanation:
          '【그래프에서 읽는 변화율】\n$focus\n'
          '현의 기울기는 두 점 사이 평균변화율이고, 접선의 기울기는 순간변화율이야.\n'
          '그래프의 실제 식은 숨겨져 있으므로 점의 위치와 기울기를 읽어 판단해.',
      extras: _rateGraphExtras(m),
    );
  }

  /// A(a,f(a)), B(b,f(b))가 y=x의 어느 쪽에 있는지 판정한다.
  /// da=f(a)−a, db=f(b)−b. 양수면 위, 음수면 아래, 0이면 y=x 위의 점.
  static const rateSideOptions = [
    'A와 B 모두 y=x보다 위',
    'A와 B 모두 y=x보다 아래',
    'A는 y=x보다 위, B는 y=x보다 아래',
    'A는 y=x보다 아래, B는 y=x보다 위',
    'A, B 중 y=x 위에 있는 점이 있음',
  ];

  static String rateSideOfLine(double da, double db) {
    if (da == 0 || db == 0) return rateSideOptions[4];
    if (da > 0 && db > 0) return rateSideOptions[0];
    if (da < 0 && db < 0) return rateSideOptions[1];
    return da > 0 ? rateSideOptions[2] : rateSideOptions[3];
  }

  String _rateStatement(
    String left,
    double l,
    String right,
    double r,
    bool desired,
  ) {
    if (desired) return l <= r ? '$left ≤ $right' : '$left ≥ $right';
    return l <= r ? '$left > $right' : '$left < $right';
  }

  MathProblem _der19RateCompareStatementsAt(int index) {
    final m = _rateGraphModel(index, includeComparison: true);
    final avg = (m.fb - m.fa) / (m.b - m.a);
    final patterns = const [
      ['ㄱ'],
      ['ㄴ'],
      ['ㄱ', 'ㄴ'],
      ['ㄴ', 'ㄷ'],
      ['ㄱ', 'ㄴ', 'ㄷ'],
    ];
    final desired = patterns[index % patterns.length];
    final s1 = _rateStatement("f'(a)", m.dfa, '평균변화율', avg, desired.contains('ㄱ'));
    final s2 = _rateStatement('(f(a))/(a)', m.fa / m.a, '1', 1, desired.contains('ㄴ'));
    final s3 = _rateStatement("f'(a)", m.dfa, "f'(b)", m.dfb, desired.contains('ㄷ'));
    final correct = desired.join(', ');
    return _choice(
      question:
          '오른쪽 그래프를 보고 다음 판단의 옳은 조합을 골라.\n'
          'ㄱ. $s1\nㄴ. $s2\nㄷ. $s3',
      correct: correct,
      distractors: const ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
      explanation:
          '【변화율 비교 · ㄱㄴㄷ】\n'
          'A와 B의 높이, 현의 기울기, 접선의 기울기를 각각 수치로 확인해.\n'
          '이 문항에서 맞는 조합은 $correct야. 그래프의 식을 외우기보다 기준선과 기울기를 비교해.',
      extras: _rateGraphExtras(m),
    );
  }

  // ══════════════════════════════════════════════════════════
  // H-INT-01~12  적분 (2022 개정 미적분Ⅰ) — 전 레벨 개념+수치 심화
  // ══════════════════════════════════════════════════════════

  int _intSeed(int level, int index) => 8000 + level * 10007 + index * 97;

  GeometryDiagramExtras _calculusProblemGraph(String mode) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.calcCurve,
      labels: [mode, '그래프를 읽어 해석해.'],
    );
  }

  String _intLower(String value) {
    const map = <String, String>{
      '-': '₋',
      '−': '₋',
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
      'a': 'ₐ',
      'e': 'ₑ',
      'i': 'ᵢ',
      'j': 'ⱼ',
      'k': 'ₖ',
      'l': 'ₗ',
      'm': 'ₘ',
      'n': 'ₙ',
      'o': 'ₒ',
      'p': 'ₚ',
      'r': 'ᵣ',
      's': 'ₛ',
      't': 'ₜ',
      'u': 'ᵤ',
      'v': 'ᵥ',
      'x': 'ₓ',
    };
    return value.split('').map((c) => map[c] ?? c).join();
  }

  String _intUpper(String value) {
    const map = <String, String>{
      '-': '⁻',
      '−': '⁻',
      '+': '⁺',
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
      'a': 'ᵃ',
      'b': 'ᵇ',
      'c': 'ᶜ',
      'd': 'ᵈ',
      'e': 'ᵉ',
      'f': 'ᶠ',
      'g': 'ᵍ',
      'h': 'ʰ',
      'i': 'ⁱ',
      'j': 'ʲ',
      'k': 'ᵏ',
      'l': 'ˡ',
      'm': 'ᵐ',
      'n': 'ⁿ',
      'o': 'ᵒ',
      'p': 'ᵖ',
      'r': 'ʳ',
      's': 'ˢ',
      't': 'ᵗ',
      'u': 'ᵘ',
      'v': 'ᵛ',
      'w': 'ʷ',
      'x': 'ˣ',
      'y': 'ʸ',
      'z': 'ᶻ',
    };
    return value.split('').map((c) => map[c] ?? c).join();
  }

  String _addIntegralConstant(String expression, int value) {
    final tail = RegExp(r'([+−-])(\d+)$').firstMatch(expression);
    var base = expression;
    if (tail != null) {
      value += (tail[1] == '+' ? 1 : -1) * int.parse(tail[2]!);
      base = expression.substring(0, tail.start);
    }
    return value == 0 ? base : '$base${value > 0 ? '+' : '−'}${value.abs()}';
  }

  /// 계수 분수를 단항식의 분모로 옮겨 동치 보기와 /1을 제거한다.
  String _canonicalIntegralMonomials(String text) {
    var out = text.replaceAllMapped(
      RegExp(r'\((\d+)/(\d+)\)x([⁰¹²³⁴⁵⁶⁷⁸⁹]*)'),
      (m) => '${m[1]}x${m[3]}/${m[2]}',
    );
    out = out.replaceAllMapped(
      RegExp(r'(?<![\w])([0-9]*)x([⁰¹²³⁴⁵⁶⁷⁸⁹]*)/(\d+)(?![\w])'),
      (m) {
        final numerator = m[1]!.isEmpty ? 1 : int.parse(m[1]!);
        final denominator = int.parse(m[3]!);
        if (denominator == 0) return m[0]!;
        final divisor = numerator.gcd(denominator);
        final n = numerator ~/ divisor;
        final d = denominator ~/ divisor;
        return '${n == 1 ? '' : n}x${m[2]}${d == 1 ? '' : '/$d'}';
      },
    );
    return out;
  }

  /// 적분 콘텐츠의 지수·구간을 정규화하고 분수는 수식 렌더러에 전달한다.
  /// 기존 문제 뱅크의 ∫_a^b·x^n 표현도 화면에는 Unicode 첨자로 표시한다.
  String _normalizeIntegralText(String text) {
    var out = text;
    const bound = r'(\{[^{}\n]+\}|[−\-]?[0-9A-Za-zπ]+)';
    out = out.replaceAllMapped(
      RegExp('(∫|\\[[^\\]\\n]+\\])_$bound\\^$bound'),
      (m) => _intBounds(m.group(1)!, m.group(2)!, m.group(3)!),
    );
    out = out.replaceAllMapped(
      RegExp(r'x\^\{([^}\n]+)\}'),
      (m) => m.group(1)!.trim() == '1' ? 'x' : 'x${_intUpper(m.group(1)!)}',
    );
    out = out.replaceAllMapped(
      RegExp(r'x\^([−\-0-9n]+)'),
      (m) => m.group(1) == '1' ? 'x' : 'x${_intUpper(m.group(1)!)}',
    );
    // 지수 1은 쓰지 않는다: x¹ → x
    out = out.replaceAll(RegExp(r'x¹(?![⁰-⁹])'), 'x');
    out = out.replaceAll(")'", ')′');
    out = out.replaceAll("s'", 's′').replaceAll("K'", 'K′');
    out = _canonicalIntegralMonomials(out);
    return out.replaceAll(RegExp(r'(?<![A-Za-z0-9])1x'), 'x');
  }

  static final _intSubOnly = RegExp(r'^[₋₀₁₂₃₄₅₆₇₈₉ₐₑᵢⱼₖₗₘₙₒₚᵣₛₜᵤᵥₓ]+$');
  static final _intSupOnly = RegExp(r'^[⁻⁺⁰¹²³⁴⁵⁶⁷⁸⁹ᵃᵇᶜᵈᵉᶠᵍʰⁱʲᵏˡᵐⁿᵒᵖʳˢᵗᵘᵛʷˣʸᶻ]+$');

  /// 정적분·계산 막대 끝점. 첨자로 쓸 수 있으면 ∫₀² 꼴, 아니면(π·분수 등)
  /// 렌더러가 위·아래로 쌓는 `∫_{a}^{b}` 꼴로 둔다. 중괄호는 화면에 남기지 않는다.
  String _intBounds(String head, String lowerRaw, String upperRaw) {
    String strip(String v) {
      var body = v.trim();
      if (body.length >= 2 && body.startsWith('{') && body.endsWith('}')) {
        body = body.substring(1, body.length - 1).trim();
      }
      return body.replaceAll('-', '−');
    }

    final lower = strip(lowerRaw);
    final upper = strip(upperRaw);
    final sub = _intLower(lower);
    final sup = _intUpper(upper);
    if (_intSubOnly.hasMatch(sub) && _intSupOnly.hasMatch(sup)) {
      return '$head$sub$sup';
    }
    return '${head}_{$lower}^{$upper}';
  }

  /// 기약분수 문자열 (음수는 U+2212).
  String _calcFrac(int numerator, int denominator) {
    final g = numerator.abs().gcd(denominator.abs());
    var n = numerator ~/ g;
    var d = denominator ~/ g;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final sign = n < 0 ? '−' : '';
    return d == 1 ? '$sign${n.abs()}' : '$sign${n.abs()}/$d';
  }

  // ── 미분·적분 공통 부호 정리 ─────────────────────────────
  // 해설·지문의 음수는 U+2212 로, 곱·뺄셈 뒤 음수는 괄호로 감싼다.
  // `·-1`, `+-1`, `−-3`, `f(-2)` 같은 표기가 화면에 남지 않도록 한다.
  static final _diagramTag = RegExp(r'__[A-Z_]+:[^\n]*?__');

  static String tidyCalculusSigns(String text) {
    if (!text.contains('-') && !text.contains('−-') && !text.contains('−−')) {
      return text;
    }
    final buf = StringBuffer();
    var cursor = 0;
    for (final m in _diagramTag.allMatches(text)) {
      buf.write(_tidySignsChunk(text.substring(cursor, m.start)));
      buf.write(m.group(0));
      cursor = m.end;
    }
    buf.write(_tidySignsChunk(text.substring(cursor)));
    return buf.toString();
  }

  static String _tidySignsChunk(String t) {
    var out = t;
    // 곱 뒤 음수: m·-1 → m·(−1)
    out = out.replaceAllMapped(
      RegExp(r'([·×])\s*[-−](\d+(?:/\d+)?)'),
      (m) => '${m.group(1)}(−${m.group(2)})',
    );
    // 뺄셈 뒤 음수: 2−-2 → 2−(−2)
    out = out.replaceAllMapped(
      RegExp(r'([0-9a-zA-Z)\]′²³])\s*[−-]\s*-(\d+(?:/\d+)?)'),
      (m) => '${m.group(1)}−(−${m.group(2)})',
    );
    // 덧셈 뒤 음수: +-1 → −1, +−x → −x (뒤 항의 부호만 바뀐다)
    out = out.replaceAll(RegExp(r'\+\s*[-−](?=[\d(xπ√a-z])'), '−');
    // 남은 음수 부호(앞이 숫자·문자가 아닌 자리): x=-1 → x=−1, f(-2) → f(−2)
    out = out.replaceAll(
      RegExp(r"(?<![0-9A-Za-z_'′)\]²³⁴⁵])-(?=[\d(xπ√])"),
      '−',
    );
    // 이항 뺄셈의 ASCII 하이픈: 2x-3 → 2x−3 (소문자·숫자·괄호 사이)
    out = out.replaceAll(
      RegExp(r'(?<=[0-9a-z)²³⁴⁵])-(?=[0-9a-z(√])'),
      '−',
    );
    return out;
  }

  List<MathProblem> _tidyCalculusProblems(List<MathProblem> problems) {
    return problems
        .map(
          (problem) => MathProblem(
            question: tidyCalculusSigns(problem.question),
            answer: problem.answer,
            explanation: tidyCalculusSigns(problem.explanation),
            hint: problem.hint == null
                ? null
                : tidyCalculusSigns(problem.hint!),
            intermediateSteps: problem.intermediateSteps,
            symbols: problem.symbols,
            horizontalLayout: problem.horizontalLayout,
            answerPrefix: problem.answerPrefix,
            functionExtras: problem.functionExtras,
            geometryExtras: problem.geometryExtras,
            animalCounter: problem.animalCounter,
            fractionShading: problem.fractionShading,
            isOxQuiz: problem.isOxQuiz,
            blackboardPages: problem.blackboardPages,
            multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
            practiceTypeId: problem.practiceTypeId,
          ),
        )
        .toList();
  }

  List<MathProblem> _normalizeIntegralProblems(List<MathProblem> problems) {
    return problems
        .map(
          (problem) => MathProblem(
            question: _normalizeIntegralText(problem.question),
            answer: _normalizeIntegralText(problem.answer),
            explanation: _normalizeIntegralText(problem.explanation),
            hint: problem.hint == null
                ? null
                : _normalizeIntegralText(problem.hint!),
            intermediateSteps: problem.intermediateSteps,
            symbols: problem.symbols,
            horizontalLayout: problem.horizontalLayout,
            answerPrefix: problem.answerPrefix,
            functionExtras: problem.functionExtras,
            geometryExtras: problem.geometryExtras,
            animalCounter: problem.animalCounter,
            fractionShading: problem.fractionShading,
            isOxQuiz: problem.isOxQuiz,
            blackboardPages: problem.blackboardPages,
            multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
            practiceTypeId: problem.practiceTypeId,
          ),
        )
        .toList();
  }

  MathProblem _intAt(int level, int index) {
    return switch (level) {
      1 => _int1At(index),
      2 => _int2At(index),
      3 => _int3At(index),
      4 => _int4At(index),
      5 => _int5At(index),
      6 => _int6At(index),
      7 => _int7At(index),
      8 => _int8At(index),
      9 => _int9At(index),
      10 => _int10At(index),
      11 => _int11At(index),
      12 => _int12At(index),
      _ => _int1At(index),
    };
  }

  // ── H-INT-01 부정적분의 뜻 ────────────────────────────────

  MathProblem _int1At(int index) {
    // 적분1은 학습자가 구분해야 할 핵심 흐름에 맞춰 네 유형으로 운영한다.
    // ① 정의·표기 ② 적분상수·원시함수 가족 ③ 미분 검산 ④ 기본 계산
    // 각 유형은 함수식과 표현을 바꿔 20개 이상의 변형을 제공한다.
    final variant = index ~/ 4;
    switch (index % 4) {
      case 0:
        const functions = [
          'f(x)=2x', 'f(x)=3x²', 'f(x)=x²+1', 'f(x)=4', 'f(x)=5x−2',
          'f(x)=x³', 'f(x)=2x²−x', 'f(x)=x⁴+1', 'f(x)=3x+2',
          'f(x)=x²−4x', 'f(x)=6x²', 'f(x)=x³−x', 'f(x)=2x³+1',
          'f(x)=x⁵', 'f(x)=4x−3', 'f(x)=3x²+2x', 'f(x)=x⁴−x²',
          'f(x)=7', 'f(x)=2x⁴+x', 'f(x)=x³+2x²',
        ];
        final functionText = functions[variant % functions.length];
        return _integral01Choice(
          question: '$functionText일 때 부정적분 ∫ f(x) dx의 뜻과 표기로 옳은 것은?',
          correct: 'F′(x)=f(x)인 F(x)들의 모임 (F(x)+C)',
          distractorPool: [
            'F(x)=f(x)를 만족하는 함수 전체 (F(x)+C)',
            'f(x)의 도함수 f′(x)만 모은 식',
            'F′(x)=0인 상수함수만 모은 것',
            'f(b)−f(a)로 계산하는 구간의 값',
            '적분기호 없이 쓰는 접선 기울기의 모임',
            'F(x)=f(x)를 만족하는 함수 하나만',
            '항상 0이 되는 함수들의 값',
            'f(x)의 값에 적분상수를 곱한 식',
          ],
          explanation:
              '【정의와 표기】\n'
              'F′(x)=f(x)를 만족하는 F(x)를 원시함수라고 해.\n'
              '따라서 ∫ f(x) dx=F(x)+C이고, 도함수나 정적분 값과는 달라.',
        );
      case 1:
        const bases = [
          'x²', 'x³', '2x', 'x²−3x', '3x²+1', 'x⁴', '4x+1', 'x³−x',
          '5x²−2', '2x³+x', 'x⁴−x²', '7x', 'x²+4x+1', '3x³−2x',
          'x⁵', '6x²+3', 'x³+2x+1', '2x⁴−x', 'x²−5', '9x+2',
        ];
        const derivatives = [
          '2x', '3x²', '2', '2x−3', '6x', '4x³', '4', '3x²−1',
          '10x', '6x²+1', '4x³−2x', '7', '2x+4', '9x²−2', '5x⁴',
          '12x', '3x²+2', '8x³−1', '2x', '9',
        ];
        final base = bases[variant % bases.length];
        final derivative = derivatives[variant % derivatives.length];
        final c = 1 + (variant % 6);
        if (variant % 3 == 0) {
          return _integral01Choice(
            question: 'F(x)=${_addIntegralConstant(base, c)}, G(x)=$base일 때 적분상수 C가 필요한 이유로 옳은 것은?',
            correct: '상수의 미분이 0이라 원시함수가 상수만큼 여러 개이기 때문',
            distractorPool: [
              '상수의 미분이 1이라 원시함수가 하나뿐이기 때문',
              '정적분의 끝점에는 언제나 C를 붙여야 하기 때문',
              '계산 중 생긴 오차를 C로 보정해야 하기 때문',
              '도함수의 차수가 하나 낮아져 C가 남기 때문',
              'F(x)와 F(x)+C의 미분값이 서로 달라지기 때문',
              '적분상수는 정적분에서만 사용하는 기호이기 때문',
              '모든 원시함수의 시작값을 0으로 맞추기 때문',
              '도함수에 C를 더하면 원시함수가 되기 때문',
            ],
            explanation:
                '【적분상수】\n'
                'F(x)와 F(x)+C의 도함수는 같아. 상수의 미분이 0이기 때문이야.\n'
                '그래서 원시함수는 하나가 아니라 상수만큼 이동한 함수의 모임이야.',
          );
        }
        if (variant % 3 == 1) {
          return _integral01Choice(
            question: 'F(x)=${_addIntegralConstant(base, c)}, G(x)=$base일 때 둘 다 같은 f(x)의 부정적분이라면 f(x)는?',
            correct: 'f(x)=$derivative',
            distractorPool: [
              'f(x)=$base', 'f(x)=$c', 'f(x)=0', 'f(x)=${_addIntegralConstant(derivative, c)}',
              'f′(x)=$derivative', 'F(x)=$derivative', 'f(x)=x',
              'f(x)=${_addIntegralConstant(derivative, -c)}',
            ],
            explanation:
                '【공통 도함수】\n'
                'F′(x)=$derivative, G′(x)=$derivative로 같아.\n'
                '상수 $c는 미분하면 사라지므로 둘 다 f(x)=$derivative의 부정적분이야.',
          );
        }
        return _integral01Choice(
          question: '다음 중 ∫ $derivative dx의 일반적인 표현으로 옳은 것은?',
          correct: '$base + C',
          distractorPool: [
            base, '$base + x', '$base + x²', '$base + Cx', '$base + 2x',
            '$base/C', '∫ $derivative dx', '0',
          ],
          explanation:
              '【원시함수의 가족】\n'
              '미분하면 $derivative라는 결과가 나오는 한 함수는 F(x)=$base로 쓸 수 있어.\n'
              '부정적분 전체는 모든 상수를 포함해 $base+C로 나타내.',
        );
      case 2:
        const integrands = [
          '2x', '3x²', 'x²+1', '4', '5x−2', 'x³', '2x²−x', 'x⁴+1',
          '3x+2', 'x²−4x', '6x²', 'x³−x', '2x³+1', 'x⁵', '4x−3',
          '3x²+2x', 'x⁴−x²', '7', '2x⁴+x', 'x³+2x²',
        ];
        final integrand = integrands[variant % integrands.length];
        return _integral01Choice(
          question: '(∫ $integrand dx)′의 값으로 옳은 것은?',
          correct: integrand,
          distractorPool: [
            'F(x)+C', '0', 'f′(x)', '∫ f(x) dx', 'F(x)', 'f(0)',
            '$integrand+C', 'F′(x)',
          ],
          explanation:
              '【미분 검산】\n'
              '부정적분을 미분하면 피적분함수가 돌아와.\n'
              '(∫ $integrand dx)′=$integrand라는 결과를 얻어.',
        );
      default:
        const calcIntegrands = [
          '2x', '3x', '4x', '5x', '6x', '2x+1', '3x−2', '4x+3', 'x²',
          '2x²', '3x²+1', 'x³', '2x³−x', 'x⁴', '3', '−2', 'x+4',
          '5x²−2x', '2x⁴+1', 'x³+x',
        ];
        const antiderivatives = [
          'x²', '3x²/2', '2x²', '5x²/2', '3x²', 'x²+x', '3x²/2−2x',
          '2x²+3x', 'x³/3', '2x³/3', 'x³+x', 'x⁴/4', 'x⁴/2−x²/2',
          'x⁵/5', '3x', '−2x', 'x²/2+4x', '5x³/3−x²', '2x⁵/5+x',
          'x⁴/4+x²/2',
        ];
        final integralIndex = variant % calcIntegrands.length;
        final integrand = calcIntegrands[integralIndex];
        final antiderivative = antiderivatives[integralIndex];
        const prompts = [
          '다음 부정적분의 일반적인 표현으로 옳은 것은?',
          '적분상수까지 포함한 답을 골라.',
          '미분 검산이 가능한 부정적분의 답은?',
          '계산 결과에 반드시 포함해야 할 항까지 골라.',
        ];
        return _integral01Choice(
          question: '${prompts[variant % prompts.length]}\n∫ $integrand dx',
          correct: '$antiderivative + C',
          distractorPool: [
            antiderivative, '$antiderivative + x', '$antiderivative + x²',
            '$antiderivative + Cx', '$antiderivative + 2x', '$antiderivative/C',
            '∫ $integrand dx', '0',
          ],
          explanation:
              '【기본 계산】\n'
              '∫ $integrand dx의 한 원시함수는 F(x)=$antiderivative로 쓸 수 있어.\n'
              '부정적분 전체를 나타내려면 적분상수까지 포함해 $antiderivative+C로 써야 해.',
        );
    }
  }

  // ── H-INT-02 다항함수의 부정적분 ──────────────────────────

  MathProblem _int2At(int index) {
    if (index % 10 >= 8) return _intPolyIndefExtraAt(index);
    final rng = Random(_intSeed(2, index));
    final n = 2 + rng.nextInt(3); // 2,3,4
    final a = 1 + rng.nextInt(4);
    final b = 1 + rng.nextInt(5);
    final k = 2 + rng.nextInt(5);
    switch (index % 8) {
      case 0:
        return _choice(
          question: '∫ xⁿ dx (n≠−1) 으로 옳은 것은?',
          correct: 'xⁿ⁺¹/(n+1) + C',
          distractors: [
            'n xⁿ⁻¹ + C',
            'xⁿ + C',
            'xⁿ⁺¹ + C',
            'n xⁿ⁺¹ + C',
          ],
          explanation:
              '【거듭제곱】\n'
              '∫ xⁿ dx = xⁿ⁺¹/(n+1) + C (n≠−1).\n'
              '지수 +1 후 그 수로 나눠.\n'
              '미분법 (xⁿ)\'=n xⁿ⁻¹ 의 역.',
        );
      case 1:
        // ∫ a x^{n} → a/(n+1) x^{n+1}
        final den = n + 1;
        final correct = a == den
            ? 'x${mmSup(den)} + C'
            : a == 1
                ? 'x${mmSup(den)}/$den + C'
                : '(${a}/$den)x${mmSup(den)} + C';
        return _choice(
          question: '∫ ${a == 1 ? '' : '$a'}x${mmSup(n)} dx = ?',
          correct: correct,
          distractors: [
            '${a * n}x${mmSup(n - 1)} + C',
            '${a}x${mmSup(den)} + C',
            '${a}x${mmSup(n)} + C',
            'x${mmSup(n)}/$a + C',
          ],
          explanation:
              '【계산】\n'
              '∫ ${a == 1 ? '' : '$a'}x${mmSup(n)} dx\n'
              '  = $a · x${mmSup(den)}/$den + C\n'
              '  = $correct\n'
              '검산: 미분하면 ${a == 1 ? '' : '$a'}x${mmSup(n)}.',
        );
      case 2:
        // ∫ (2x - 1) style with random
        final p = 1 + rng.nextInt(3); // coeff of x
        final q = 1 + rng.nextInt(4);
        final halfP = p == 1
            ? 'x²/2'
            : p == 2
                ? 'x²'
                : '(${p}/2)x²';
        return _choice(
          question: '∫ (${p}x − $q) dx = ?',
          correct: '$halfP − ${q}x + C',
          distractors: [
            '${p}x² − ${q}x + C',
            '$halfP − $q + C',
            '${p}x − ${q}x + C',
            '$halfP + ${q}x + C',
          ],
          explanation:
              '【항별】\n'
              '∫ ${p}x dx = $halfP,\n'
              '∫ $q dx = ${q}x.\n'
              '→ $halfP − ${q}x + C.',
        );
      case 3:
        return _choice(
          question: '∫ $k dx = ?',
          correct: '${k}x + C',
          distractors: ['$k + C', '0', 'x/$k + C', '${k}x² + C'],
          explanation:
              '【상수】\n'
              '∫ k dx = kx + C.\n'
              '여기선 ${k}x + C. 미분하면 $k.',
        );
      case 4:
        // ∫ (x^3 + b x) 
        return _choice(
          question: '∫ (x³ + ${b}x) dx = ?',
          correct: b == 2
              ? 'x⁴/4 + x² + C'
              : b == 1
                  ? 'x⁴/4 + x²/2 + C'
                  : 'x⁴/4 + (${b}/2)x² + C',
          distractors: [
            '3x² + $b + C',
            'x⁴ + ${b}x² + C',
            'x⁴/4 + ${b}x + C',
            'x³/3 + ${b}x² + C',
          ],
          explanation:
              '【항별】\n'
              'x³ → x⁴/4,\n'
              '${b}x → ${b == 2 ? 'x²' : b == 1 ? 'x²/2' : '(${b}/2)x²'}.\n'
              '+C.',
        );
      case 5:
        return _choice(
          question: '∫ ${a}x³ dx 를 구한 뒤 미분하면?',
          correct: '${a}x³',
          distractors: [
            a == 4 ? 'x⁴ + C' : '(${a}/4)x⁴ + C',
            '${3 * a}x²',
            '${a}x⁴',
            '0',
          ],
          explanation:
              '【검산】\n'
              '부정적분 (${a}/4)x⁴+C 를 미분하면\n'
              '다시 피적분함수 ${a}x³.',
        );
      case 6:
        return _choice(
          question: '∫ (3x² − 4x + 1) dx = ?',
          correct: 'x³ − 2x² + x + C',
          distractors: [
            '6x − 4 + C',
            'x³ − 4x² + x + C',
            '3x³ − 2x² + x + C',
            'x³ − 2x² + C',
          ],
          explanation:
              '【예제】\n'
              '3x² → x³,\n'
              '−4x → −2x²,\n'
              '+1 → x.\n'
              '→ x³ − 2x² + x + C.\n'
              '미분 검산: 3x²−4x+1.',
        );
      default:
        return _choice(
          question: '∫ x dx = ?',
          correct: 'x²/2 + C',
          distractors: ['x + C', 'x² + C', '1 + C', '2x + C'],
          explanation:
              '【기본】\n'
              '∫ x¹ dx = x²/2 + C.\n'
              '미분: (x²/2)\'=x.',
        );
    }
  }

  // ── H-INT-03 부정적분의 성질 ──────────────────────────────

  MathProblem _int3At(int index) {
    final rng = Random(_intSeed(3, index));
    final alpha = 2 + rng.nextInt(4);
    final beta = 1 + rng.nextInt(3);
    final p = 1 + rng.nextInt(3);
    final q = 1 + rng.nextInt(3);
    switch (index % 8) {
      case 0:
        return _choice(
           question: '∫ kf(x) dx = ? (k 상수)',
          correct: 'k ∫ f(x) dx',
          distractors: [
             '∫ f(x)dx + k',
             'k + f(x)',
             '∫ (k / f(x))dx',
             'k · f(x) + C 만 (적분 없이)',
          ],
          explanation:
              '【상수배】\n'
               '∫ kf(x) dx = k ∫ f(x) dx.\n'
              '상수는 적분 기호 밖으로 꺼내.',
        );
      case 1:
        return _choice(
           question: '∫ (f(x)+g(x)) dx = ?',
           correct: '∫f(x) dx + ∫g(x) dx',
          distractors: [
             '(∫f(x) dx)·(∫g(x) dx)',
             'f(x)+g(x)',
             '∫f(x) dx − ∫g(x) dx 만 성립',
            '0',
          ],
          explanation:
              '【합】\n'
              '합의 부정적분 = 각 부정적분의 합.\n'
              '곱의 적분과는 달라.',
        );
      case 2:
        return _choice(
          question: '부정적분 결과를 검산하는 방법으로 옳은 것은?',
          correct: '미분해서 피적분함수가 나오는지 확인',
          distractors: [
            '다시 적분만 반복한다',
            'C를 반드시 0으로 둔다',
            '함숫값 f(0)만 본다',
            '검산은 불가능하다',
          ],
          explanation:
              '【검산】\n'
               "(∫ f(x) dx)' = f(x)가 되어야 해.\n"
              '계수·부호·지수 실수를 바로잡아.',
        );
      case 3:
        return _choice(
           question: '∫ F′(x) dx = ?',
          correct: 'F(x) + C',
          distractors: [
             'F′(x)+C',
            'F(x) (C 없이 유일)',
            '0',
             'F′′(x)+C',
          ],
          explanation:
              '【미분의 역】\n'
               '∫ F′(x) dx = F(x) + C.\n'
              '미분했다가 적분하면 상수만큼 차이.',
        );
      case 4:
        return _choice(
           question: '∫ (${alpha}f(x) − ${beta}g(x)) dx = ?',
           correct: '${alpha}∫f(x) dx − ${beta}∫g(x) dx',
          distractors: [
             '∫(${alpha}f(x))·∫(${beta}g(x))',
             '${alpha}f(x)−${beta}g(x)',
             '${alpha + beta}∫(f(x)−g(x))dx',
            '0',
          ],
          explanation:
              '【선형성】\n'
               '∫(αf(x)+βg(x))dx=α∫f(x)dx+β∫g(x)dx.\n'
               '여기선 ${alpha}∫f(x)dx − ${beta}∫g(x)dx.',
        );
      case 5:
        final halfStr = p == 1
            ? 'x²/2'
            : p == 2
                ? 'x²'
                : p.isEven
                    ? '${p ~/ 2}x²'
                    : '(${p}/2)x²';
        return _choice(
          question:
              'f(x)=x, g(x)=x² 일 때\n'
              '∫ (${p}f(x) − ${3 * q}g(x)) dx 의 한 결과는?\n'
              '(+C 포함)',
          correct: '$halfStr − ${q}x³ + C',
          distractors: [
            '${p}x − ${3 * q}x² + C',
            '$halfStr − ${3 * q}x³ + C',
            '${p}x² − ${q}x³ + C',
            '$halfStr + ${q}x³ + C',
          ],
          explanation:
              '【적용】\n'
              '∫(${p}x − ${3 * q}x²) dx\n'
              '  = $halfStr − ${q}x³ + C.\n'
              '(${3 * q}x² → ${q}x³)\n'
              '검산: ${p}x − ${3 * q}x².',
        );
      case 6:
        return _choice(
          question: '다음 중 옳지 않은 것은?',
           correct: '∫ f(x)g(x) dx = (∫f(x) dx)·(∫g(x) dx)',
          distractors: [
             '∫ kf(x) dx = k ∫f(x) dx',
             '∫ (f(x)+g(x)) dx = ∫f(x) dx + ∫g(x) dx',
             '∫ f(x) dx를 미분하면 f(x)',
             '∫ F′(x) dx = F(x) + C',
          ],
          explanation:
              '【함정】\n'
              '곱의 적분은 각 적분의 곱이 아니야.\n'
              '선형성·미분 왕복만 기본 성질.',
        );
      default:
        final aa = 2 + (index % 4); // 2..5
        return _choice(
          question:
              "(∫ (${aa}x²) dx)' 의 값은?\n"
              '(부정적분 후 미분)',
          correct: '${aa}x²',
          distractors: [
            '(${aa}/3)x³ + C',
            '${2 * aa}x',
            '0',
            '${aa}x³',
          ],
          explanation:
              '【왕복】\n'
              '부정적분 후 미분하면 피적분함수.\n'
              '→ ${aa}x².',
        );
    }
  }

  // ── H-INT-04 정적분의 뜻 ──────────────────────────────────

  MathProblem _int4At(int index) {
    final rng = Random(_intSeed(4, index));
    final a = rng.nextInt(3); // 0..2
    final b = a + 1 + rng.nextInt(3); // a+1 .. a+3
    final m = 1 + rng.nextInt(4); // coeff
    switch (index % 8) {
      case 0:
        return _choice(
          question: '정적분 ∫_a^b f(x) dx의 계산(연속, F′(x)=f(x))으로 옳은 것은?',
          correct: 'F(b) − F(a)',
          distractors: [
            'F(a) − F(b)',
            'F(b) + F(a)',
            'f(b) − f(a)',
            'F(b) · F(a)',
          ],
          explanation:
              '【정적분】\n'
              'F′(x)=f(x)이면 ∫_a^b f(x) dx = F(b)−F(a).\n'
              '표기 [F(x)]_a^b.\n'
              'f(b)−f(a) 가 아님에 주의.',
        );
      case 1:
        return _choice(
          question: '∫_a^a f(x) dx = ?',
          correct: '0',
           distractors: ['1', 'f(a)', '−f(a)', 'F(a)'],
          explanation:
              '【같은 끝점】\n'
              'F(a)−F(a)=0.\n'
              '구간 길이가 0이면 정적분 0.',
        );
      case 2:
        return _choice(
          question: '정적분과 부정적분의 차이로 옳은 것은?',
          correct: '정적분은 수(값), 부정적분은 함수(+C)',
          distractors: [
            '완전히 같은 개념',
            '정적분에만 적분상수 C',
            '부정적분은 항상 0',
            '정적분은 함수, 부정은 수',
          ],
          explanation:
              '【비교】\n'
              '부정적분 ∫f(x) dx = F(x)+C (함수 족).\n'
              '정적분 ∫ₐᵇ f(x)dx = F(b)−F(a) (값).\n'
              '정적분에서는 C가 상쇄돼.',
        );
      case 3:
        return _choice(
          question: '∫ₐᵇ f(x)dx 가 나타내는 기하 직관으로 알맞은 것은?',
          correct: '부호 있는 넓이 (곡선·x축·x=a·x=b)',
          distractors: [
            '접선의 기울기',
            '극댓값',
            '이계도함수',
            '평균변화율만',
          ],
          explanation:
              '【기하】\n'
              '연속 곡선 아래(위) 영역의\n'
              '부호 있는 넓이 개념.\n'
              'x축 아래는 음수로 잡혀.',
        );
      case 4:
        // ∫_a^b m dx = m(b-a)
        final val = m * (b - a);
        return _choice(
          question: '∫_$a^$b $m dx = ?',
          correct: '$val',
          distractors: [
            '$m',
            '${b - a}',
            '${m * (a + b)}',
            '0',
          ],
          explanation:
              '【상수 정적분】\n'
              'F(x)=${m}x,\n'
              'F($b)−F($a)=${m * b}−${m * a}=$val.\n'
              '또는 높이 $m × 너비 ${b - a}.',
        );
      case 5:
        // ∫_0^b 2x = b²
        final bb = 1 + rng.nextInt(4);
        return _choice(
          question: '∫_0^$bb 2x dx = ?',
          correct: '${bb * bb}',
          distractors: [
            '${2 * bb}',
            '${bb}',
            '${2 * bb * bb}',
            '0',
          ],
          explanation:
              '【계산】\n'
              'F(x)=x² → F($bb)−F(0)=${bb * bb}.\n'
              'F′(x)=2x 확인.',
        );
      case 6:
        return _choice(
           question: '∫ₐᵇ f(x)dx = −∫ᵇₐ f(x)dx 인 이유로 옳은 것은?',
          correct: 'F(b)−F(a) = −(F(a)−F(b))',
          distractors: [
            '정적분은 항상 0',
            '부호 규칙이 없어서',
            '성립하지 않는다',
            'C 때문에',
          ],
          explanation:
              '【방향】\n'
              'F(b)−F(a) = −(F(a)−F(b)).\n'
              '위·아래 끝을 바꾸면 부호가 바뀐다.',
        );
      default:
        return _choice(
          question:
               'F(x)=x³, f(x)=F′(x)일 때\n'
              '∫_1^2 f(x) dx = ?',
          correct: '7',
          distractors: ['8', '1', '9', '6'],
          explanation:
              '【정의 적용】\n'
               '∫₁² f(x)dx = F(2)−F(1)\n'
              '  = 8 − 1 = 7.\n'
               '(f(x)=3x²를 직접 적분해도 동일)',
        );
    }
  }

  // ── H-INT-05 다항함수의 정적분 ────────────────────────────

  MathProblem _int5At(int index) {
    final slot = index % 12;
    if (slot == 8) return _intEvenShortcutAt(5, index);
    if (slot == 9) return _intOddShortcutAt(5, index);
    if (slot >= 10) return _intPolyDefiniteExtraAt(index);
    final rng = Random(_intSeed(5, index));
    final b = 1 + rng.nextInt(4); // 1..4
    final k = 2 + rng.nextInt(5); // 2..6
    final p = 1 + rng.nextInt(3); // 1..3
    final q = 1 + rng.nextInt(4);
    switch (index % 8) {
      case 0:
        return _choice(
          question: '[F(x)]_a^b 의 뜻으로 옳은 것은?',
          correct: 'F(b) − F(a)',
          distractors: [
            'F(a) − F(b)',
            'F(b) + F(a)',
            'F(b)·F(a)',
            'F(a+b)',
          ],
          explanation:
              '【대괄호 표기】\n'
              '[F(x)]_a^b = F(b) − F(a).\n'
              '위끝 대입 − 아래끝 대입.',
        );
      case 1:
        // ∫_0^b 3x² = b³
        return _choice(
          question: '∫_0^$b 3x² dx = ?',
          correct: '${b * b * b}',
          distractors: [
            '${3 * b * b}',
            '${b * b}',
            '${3 * b}',
            '${2 * b * b * b}',
          ],
          explanation:
              '【계산】\n'
              'F(x)=x³ → [F(x)]_0^$b = ${b * b * b} − 0.\n'
              '∫ 3x² = x³ (부정적분).',
        );
      case 2:
        // ∫_1^{1+r} (2x-1) style
        final lo = 1;
        final hi = 2 + rng.nextInt(3); // 2..4
        // F=x²-x, F(hi)=hi²-hi, F(1)=0
        final val = hi * hi - hi;
        return _choice(
          question: '∫_$lo^$hi (2x−1) dx = ?',
          correct: '$val',
          distractors: [
            '${hi * hi - 1}',
            '${2 * hi - 1}',
            '${hi - lo}',
            '${val + 1}',
          ],
          explanation:
              '【계산】\n'
              'F(x)=x²−x\n'
              'F($hi)=${hi * hi}−$hi=$val\n'
              'F(1)=0 → 답 $val.',
        );
      case 3:
        return _choice(
          question: '∫_0^1 x dx = ?',
          correct: '1/2',
          distractors: ['1', '0', '2', '1/3'],
          explanation:
              '【기본】\n'
              'F(x)=x²/2 → [F(x)]_0^1 = 1/2.',
        );
      case 4:
        final hi = 1 + rng.nextInt(4);
        final val = k * hi;
        return _choice(
          question: '∫_0^$hi $k dx = ?',
          correct: '$val',
          distractors: [
            '$k',
            '$hi',
            '${k + hi}',
            '0',
          ],
          explanation:
              '【상수】\n'
              '∫_0^$hi $k dx = $k·$hi = $val.\n'
              '또는 [kx]_0^$hi.',
        );
      case 5:
        return _choice(
          question: '∫_2^2 (x³+1) dx = ?',
          correct: '0',
          distractors: ['1', '8', '9', '−1'],
          explanation:
              '【같은 끝점】\n'
              '위끝=아래끝이면 정적분 값은 0.',
        );
      case 6:
        // ∫_0^b2 x² = b2³/3
        final b2 = 1 + rng.nextInt(3);
        final num = b2 * b2 * b2;
        final correct = num == 1
            ? '1/3'
            : num % 3 == 0
                ? '${num ~/ 3}'
                : '$num/3';
        return _choice(
          question: '∫_0^$b2 x² dx = ?',
          correct: correct,
          distractors: [
            '${b2 * b2}',
            '${2 * b2}',
            '$num',
            '0',
          ],
          explanation:
              '【거듭제곱】\n'
              '[x³/3]_0^$b2 = $num/3'
              '${num % 3 == 0 ? ' = ${num ~/ 3}' : ''}.',
        );
      default:
        // F = (p/2)x² + q x, F(2)= 2p+2q
        final ans = 2 * p + 2 * q;
        return _choice(
          question: '∫_0^2 (${p}x + $q) dx = ?',
          correct: '$ans',
          distractors: [
            '${p + q}',
            '${2 * p + q}',
            '${p * 2}',
            '0',
          ],
          explanation:
              '【항별】\n'
              'F(x)=${p == 1 ? 'x²/2' : p == 2 ? 'x²' : '(${p}/2)x²'} + ${q}x\n'
              'F(2)−F(0)=2·$p + 2·$q = $ans.',
        );
    }
  }

  MathProblem _intFGraphValueAt(int index) {
    return _choice(
      question:
          '오른쪽 F(x) 그래프에서 x=0과 x=2의 함수값 차\n'
          'F(2)−F(0)은 얼마인가?',
      correct: '2',
      distractors: ['0', '1', '4', '−2'],
      explanation:
          '【F(x) 그래프 읽기】\n'
          '그래프의 표시점에서 F(0)=0, F(2)=2를 읽어.\n'
          '따라서 F(2)−F(0)=2−0=2야.',
      extras: _calculusProblemGraph('F_graph_value'),
    );
  }

  MathProblem _intFGraphMonotonicAt(int index) {
    return _choice(
      question: '오른쪽 F(x) 그래프에서 F(x)가 감소하는 구간은?',
      correct: 'x<0',
      distractors: ['x>0', '모든 실수', '감소하는 구간이 없다', 'x=0만'],
      explanation:
          '【F(x) 그래프와 도함수】\n'
          '그래프가 왼쪽에서 오른쪽으로 내려가는 구간은 x<0이야.\n'
          '이 구간에서는 F′(x)=f(x)<0이야.',
      extras: _calculusProblemGraph('F_graph_monotonic'),
    );
  }

  // ── H-INT-06 미적분학의 기본정리 ──────────────────────────

  /// c·vᵖ 항 (p=0이면 상수, p=1이면 지수 생략, 계수 1 생략).
  String _intTerm(int c, String v, int p) {
    if (p <= 0) return '$c';
    final coef = c == 1 ? '' : '$c';
    return p == 1 ? '$coef$v' : '$coef$v${_intUpper('$p')}';
  }

  MathProblem _int6At(int index) {
    if (index % 12 >= 8) return _intFtcPrimeAt(6, index);
    if (index % 12 == 7) return _intFGraphValueAt(index);
    final rng = Random(_intSeed(6, index));
    final m = 1 + rng.nextInt(4);
    final n = 2 + rng.nextInt(3); // 2..4 for power
    switch (index % 8) {
      case 0:
        return _choice(
          question: '미적분학 기본정리(계산형, 제2형)로 옳은 것은?',
           correct: 'F′(x)=f(x)이면 ∫_a^b f(x) dx = F(b)−F(a)',
          distractors: [
            '∫ₐᵇ f(x)dx = f(b)−f(a)',
            '∫ f(x) dx = F′(x) 항상',
            '정적분에는 항상 C가 남는다',
            '성립하지 않는다',
          ],
          explanation:
              '【제2형】\n'
               'f(x) 연속, F′(x)=f(x)이면\n'
               '∫ₐᵇ f(x)dx = F(b)−F(a).\n'
              'f(b)−f(a) 가 아님.',
        );
      case 1:
        return _choice(
           question: "(∫ₐˣ f(t)dt)′ = ? (f(x) 연속)",
          correct: 'f(x)',
          distractors: [
            'f(a)',
            'F(x)+C',
            '0',
            'f′(x)',
          ],
          explanation:
              '【제1형】\n'
              '위끝이 x 인 정적분을 x로 미분하면\n'
              '피적분함수 f(x).',
        );
      case 2:
        return _choice(
          question: '기본정리가 연결하는 것으로 가장 알맞은 것은?',
          correct: '미분과 적분',
          distractors: [
            '합과 차만',
            '극한과 연속만',
            '수열과 급수만',
            '행렬과 벡터만',
          ],
          explanation:
              '【의미】\n'
              '미분·적분의 역관계를\n'
              '정적분 계산·정의된 함수에 이용.',
        );
      case 3:
        return _choice(
          question: '∫_0^1 2x dx 를 기본정리로 계산하면?',
          correct: '1',
          distractors: ['0', '2', '1/2', '4'],
          explanation:
              '【계산】\n'
              'F(x)=x² → F(1)−F(0)=1.\n'
              "(x²)'=2x.",
        );
      case 4:
        return _choice(
          question: 'G(x)=∫_0^x ${_intTerm(n, 't', n - 1)} dt 일 때 G′(x)=?',
          correct: _intTerm(n, 'x', n - 1),
          distractors: [
            _intTerm(1, 'x', n),
            _intTerm(n, 'x', n),
            '0',
            _intTerm(n * (n - 1), 'x', n - 2),
          ],
          explanation:
              '【제1형】\n'
              '위끝 x를 피적분함수의 t에 넣어.\n'
              '  G′(x) = ${_intTerm(n, 'x', n - 1)}.\n'
              '(직접: G(x)=${_intTerm(1, 'x', n)}, G′(x)=${_intTerm(n, 'x', n - 1)})',
        );
      case 5:
        return _choice(
           question: '다음 중 기본정리 적용이 틀린 것은?',
           correct: '∫ₐᵇ f(x)dx = f(b) − f(a)',
          distractors: [
             'F′(x)=f(x)이면 ∫ₐᵇ f(x)dx = F(b)−F(a)',
             "(∫ₐˣ f(t)dt)′ = f(x)",
             '∫₀¹ 2x dx = [x²]₀¹ = 1',
             'G(x)=∫₀ˣ 3t² dt → G′(x)=3x²',
          ],
          explanation:
              '【함정】\n'
              '끝값 차는 원시함수 F(x)의 값.\n'
              'f(b)−f(a) 가 아니야.',
        );
      case 6:
        final bb = 1 + rng.nextInt(3);
        // ∫_0^bb m dx = m*bb
        return _choice(
          question:
              "F′(x)=f(x), F(x)=${m}x 일 때\n"
              '∫_0^$bb f(x) dx = ?',
          correct: '${m * bb}',
          distractors: [
            '$m',
            '$bb',
            '0',
            '${m + bb}',
          ],
          explanation:
              '【제2형】\n'
               'f(x)=F′(x)=$m (상수).\n'
               '∫_0^$bb $m dx = F($bb)−F(0)=${m * bb}.',
        );
      default:
        return _choice(
           question:
               '∫ₐˣ f(t)dt 를 x로 미분할 때\n'
              '적분 변수 t 에 대한 설명으로 옳은 것은?',
          correct: 't 는 적분 변수, 끝점 x 와 구분한다',
          distractors: [
            't 와 x 는 항상 같은 값',
            't 로 미분해야 한다',
            't 는 적분상수 C',
            't 는 아래끝 a 와 같다',
          ],
          explanation:
              '【변수】\n'
               '∫ₐˣ f(t)dt 에서 t: 적분변수,\n'
              'x: 위끝(독립변수). 섞지 말 것.',
        );
    }
  }

  // ── H-INT-07 정적분의 성질 ────────────────────────────────

  MathProblem _int7At(int index) {
    final slot = index % 12;
    if (slot == 8 || slot == 9) return _intAbsSplitAt(7, index);
    if (slot == 10) return _intEvenShortcutAt(7, index);
    if (slot == 11) return _intOddShortcutAt(7, index);
    if (slot == 7) return _intZeroConditionAt(7, index);
    final rng = Random(_intSeed(7, index));
    final k = 2 + rng.nextInt(5);
    final a = 1 + rng.nextInt(3);
    final b = a + 1 + rng.nextInt(3);
    final c = b + 1 + rng.nextInt(2);
    final total = 5 + rng.nextInt(12);
    final part = 1 + rng.nextInt(total - 1);
    switch (index % 8) {
      case 0:
        return _choice(
          question: '∫ₐᵇ f(x)dx = −∫ᵇₐ f(x)dx 인 이유로 옳은 것은?',
          correct: 'F(b)−F(a) = −(F(a)−F(b))',
          distractors: [
            '정적분은 항상 0이라서',
            '부호 규칙이 없어서',
            '성립하지 않음',
            '적분상수 C 때문',
          ],
          explanation:
              '【방향】\n'
              'F(b)−F(a)=−(F(a)−F(b)).\n'
              '구간을 뒤집으면 부호가 바뀐다.',
        );
      case 1:
        return _choice(
           question: '∫ₐᵇ f(x)dx + ∫ᵇᶜ f(x)dx = ?',
           correct: '∫ₐᶜ f(x)dx',
          distractors: [
             '∫ᵇₐ f(x)dx',
            '0',
             '∫ₐᵇ f(x)dx − ∫ᵇᶜ f(x)dx',
             '2∫ₐᶜ f(x)dx',
          ],
          explanation:
              '【구간 분할】\n'
               '∫ₐᵇ f(x)dx + ∫ᵇᶜ f(x)dx = ∫ₐᶜ f(x)dx.\n'
              '중간점에서 이어 붙여.',
        );
      case 2:
        return _choice(
           question: '∫ₐᵇ kf(x) dx = ? (k 상수)',
           correct: 'k ∫ₐᵇ f(x) dx',
          distractors: [
             '∫ (k + f(x))dx',
             'k + ∫f(x)dx',
             '∫f(x)dx / k',
            '0',
          ],
          explanation:
              '【상수배】\n'
              '정적분도 선형성:\n'
               '∫ kf(x)dx = k∫f(x)dx.',
        );
      case 3:
        return _choice(
          question:
              '∫_$a^$c f(x)dx = $total, ∫_$a^$b f(x)dx = $part 이면\n'
              '∫_$b^$c f(x)dx = ?',
          correct: '${total - part}',
          distractors: [
            '${total + part}',
            '$part',
            '$total',
            '${part - total}',
          ],
          explanation:
              '【분할 계산】\n'
              '∫_$a^$c f(x)dx = ∫_$a^$b f(x)dx + ∫_$b^$c f(x)dx\n'
              '→ ∫_$b^$c f(x)dx = $total − $part = ${total - part}.',
        );
      case 4:
        // ∫_b^a k = -k(b-a) wait ∫_hi^lo with hi>lo means negative direction
        // ∫_b^a k dx where b>a: F=kx, F(a)-F(b)=k(a-b)= -k(b-a)
        final val = -k * (b - a);
        return _choice(
          question: '∫_$b^$a $k dx = ?',
          correct: '$val',
          distractors: [
            '${-val}',
            '$k',
            '${b - a}',
            '0',
          ],
          explanation:
              '【방향】\n'
              '[${k}x]_$b^$a = ${k}·$a − ${k}·$b = $val.\n'
              '또는 −∫_$a^$b $k dx = −${k * (b - a)}.',
        );
      case 5:
        return _choice(
           question: '∫ₐᵇ (f(x)+g(x)) dx = ?',
           correct: '∫ₐᵇ f(x) dx + ∫ₐᵇ g(x) dx',
          distractors: [
             '(∫f(x)dx)·(∫g(x)dx)',
             '∫ₐᵇ f(x)dx − ∫ₐᵇ g(x)dx 만',
            'f(b)+g(a)',
            '0',
          ],
          explanation:
              '【합】\n'
              '정적분의 합 = 각 정적분의 합.',
        );
      case 6:
        return _choice(
          question:
              'f(x) ≤ g(x) 이고 둘 다 [a,b] 에서 연속일 때\n'
              '성립하는 것은?',
           correct: '∫ₐᵇ f(x) dx ≤ ∫ₐᵇ g(x) dx',
          distractors: [
             '∫ₐᵇ f(x) dx ≥ ∫ₐᵇ g(x) dx 항상',
             '∫ₐᵇ f(x) dx = ∫ₐᵇ g(x) dx 항상',
            '비교 불가',
             '∫f(x)dx · ∫g(x)dx = 0',
          ],
          explanation:
              '【부등식】\n'
              'f(x)≤g(x) (연속)이면 정적분도\n'
               '∫ₐᵇ f(x)dx ≤ ∫ₐᵇ g(x)dx 이야.',
        );
      default:
        return _choice(
          question: '다음 중 정적분 성질로 옳지 않은 것은?',
           correct: '∫ₐᵇ f(x)g(x)dx = (∫ₐᵇ f(x)dx)·(∫ₐᵇ g(x)dx)',
          distractors: [
             '∫ₐᵇ kf(x)dx = k∫ₐᵇ f(x)dx',
             '∫ₐᵇ f(x)dx = −∫ᵇₐ f(x)dx',
             '∫ₐᵇ f(x)dx = ∫ₐᶜ f(x)dx + ∫ᶜᵇ f(x)dx',
             '∫ₐᵃ f(x)dx = 0',
          ],
          explanation:
              '【함정】\n'
              '곱의 정적분 ≠ 정적분의 곱.\n'
              '선형성·방향·분할·부등식이 기본.',
        );
    }
  }

  // ── H-INT-08 정적분으로 정의된 함수 ──────────────────────

  MathProblem _int8At(int index) {
    if (index % 12 >= 8) return _intFtcPrimeAt(8, index);
    if (index % 12 == 7) return _intFGraphMonotonicAt(index);
    final rng = Random(_intSeed(8, index));
    final m = 1 + rng.nextInt(4);
    switch (index % 8) {
      case 0:
        return _choice(
           question: 'F(x)=∫ₐˣ f(t)dt (f(x) 연속) 이면 F′(x)=?',
          correct: 'f(x)',
          distractors: [
            'f(a)',
            'F(x)',
            '0',
            'f′(x)',
          ],
          explanation:
              '【제1형】\n'
              'F(x)=∫_a^x f(t) dt 이면 F′(x)=f(x).',
        );
      case 1:
        return _choice(
          question: 'F(x)=∫_0^x 2t dt 이면 F(x)=?',
          correct: 'x²',
          distractors: ['2x', 'x', '2x²', '0'],
          explanation:
              '【계산】\n'
              '[t²]_0^x = x².\n'
              'F′(x)=2x 로 검산 가능.',
        );
      case 2:
        return _choice(
           question: 'F(x)=∫_1^x t² dt 이면 F′(2)=?',
           correct: '4',
          distractors: [
             '2',
             '1',
             '0',
             '8',
          ],
          explanation:
               '【기본정리】\n'
               'F′(x)=x² 이므로 F′(2)=4.',
        );
      case 3:
        return _choice(
           question: 'F(0)=∫₀⁰ f(t)dt = ?',
          correct: '0',
           distractors: ['f(0)', '1', 'F′(0)', '−f(0)'],
          explanation:
              '【같은 끝점】\n'
               '∫ₐᵃ f(t)dt = 0 이므로 F(a)=0.',
        );
      case 4:
        return _choice(
          question: '정적분으로 정의된 함수의 핵심으로 옳은 것은?',
           correct: '위끝 x가 변수이면 미분하여 f(x)가 된다',
          distractors: [
            '항상 상수함수',
             '항상 0이 된다',
            'C만 남는다',
            '극한과 무관하다',
          ],
          explanation:
              '【핵심】\n'
              '변수 끝점을 미분하면\n'
           '위끝이 x이면 피적분에 x를 대입해.',
        );
      case 5:
        // G(x)=∫_0^x m t^{n-1} wait simpler: ∫_0^x m*2 t → 
        // F(x)=∫_0^x m t dt = (m/2)x²
        final half = m == 1
            ? 'x²/2'
            : m == 2
                ? 'x²'
                : m.isEven
                    ? '${m ~/ 2}x²'
                    : '(${m}/2)x²';
        return _choice(
          question: 'F(x)=∫_0^x ${m}t dt 이면 F(x)=?',
          correct: half,
          distractors: [
            '${m}x',
            '${m}x²',
            '0',
            '${m}t',
          ],
          explanation:
              '【계산】\n'
              '[${m}·t²/2]_0^x = $half.\n'
              "F′(x)=${m}x.",
        );
      case 6:
        return _choice(
           question: 'F(x)=∫ₓᵃ f(t)dt (f(x) 연속) 이면 F′(x)=?',
          correct: '−f(x)',
          distractors: [
            'f(x)',
            'f(a)',
            '0',
             "f′(x)",
          ],
          explanation:
              '【아래끝 변수】\n'
               '∫ₓᵃ f(t)dt = −∫ₐˣ f(t)dt 이므로\n'
              'F′(x)=−f(x).',
        );
      default:
        final c = m + 3;
        return _choice(
          question: 'F(x)=∫_0^x (3t²+$m) dt 이면 F′(1)=?',
          correct: '$c',
          distractors: _intDs('$c', ['${m + 1}', '$m', '6', '0', '3']),
          explanation:
              '【기본정리】\n'
              '위끝이 x이므로 F′(x)=3x²+$m.\n'
              'x=1을 넣으면 F′(1)=3+$m=$c.',
        );
    }
  }

  /// [심화] 양쪽 끝이 모두 x의 식인 적분 K(x)=∫_x^{2x} f(t)dt.
  /// 다항식이면 먼저 적분해서 풀 수 있지만, 일반형은 합성함수 미분이 필요해서
  /// 적분8 기본 묶음에는 넣지 않는다. 심화 묶음에서만 이 메서드를 부른다.
  MathProblem int8BothEndsAdvancedAt(int index) {
    final rng = Random(_intSeed(8, index));
    final m = 1 + rng.nextInt(4);
    return _choice(
      question:
          '[심화] K(x)=∫_x^{2x} ${2 * m}t dt일 때 K′(x)는?',
      correct: '${6 * m}x',
      distractors: [
        '${3 * m}x²',
        '${4 * m}x',
        '${2 * m}x',
        '0',
      ],
      explanation:
          '【양쪽 끝 변수 · 심화】\n'
          '먼저 적분해서 K(x)=[${m}t²]_x^{2x}로 써 보자.\n'
          'K(x)=${4 * m}x²−${m}x²=${3 * m}x²이야.\n'
          '이 다항식을 미분하면 K′(x)=${6 * m}x라는 결과를 얻어.',
    );
  }

  // ── H-INT-09 곡선과 x축 사이 넓이 ────────────────────────

  MathProblem _int9At(int index) {
    if (index % 12 >= 8) return _intAreaBelowAt(index);
    final rng = Random(_intSeed(9, index));
    final b = 1 + rng.nextInt(3); // 1..3 for x² upper
    final lo = 1 + rng.nextInt(2);
    final hi = lo + 1 + rng.nextInt(2);
    switch (index % 8) {
      case 0:
        return _choice(
           question: '[a,b]에서 f(x)≥0일 때 곡선과 x축 사이 넓이는?',
           correct: '∫ₐᵇ f(x) dx',
          distractors: [
            'f′(b)−f′(a)',
            'f(b)−f(a)',
             '−∫ₐᵇ f(x)dx (항상)',
            '0',
          ],
          explanation:
              '【넓이】\n'
               'f(x)≥0이면 정적분 값 자체가 넓이 S.',
        );
      case 1:
        // ∫_0^b x² = b³/3
        final num = b * b * b;
        final correct = num % 3 == 0 ? '${num ~/ 3}' : '$num/3';
        return _choice(
          question: 'y=x², [0,$b] 에서 x축과 사이 넓이는?',
          correct: correct,
          distractors: [
            '${b * b}',
            '$num',
            '${2 * b}',
            '0',
          ],
          explanation:
              '【계산】\n'
              '∫_0^$b x² dx = [x³/3]_0^$b = $num/3'
              '${num % 3 == 0 ? ' = ${num ~/ 3}' : ''}.',
        );
      case 2:
        return _choice(
           question: 'f(x)≤0 인 구간에서 넓이로 쓰려면?',
           correct: '−∫ f(x)dx 또는 ∫ |f(x)|dx',
          distractors: [
             '∫ f(x)dx 그대로 (음수 허용)',
            '미분만 한다',
            '불가능하다',
            'C를 더한다',
          ],
          explanation:
              '【축 아래】\n'
               '정적분은 음수 → 넓이는 |f(x)| 적분.',
        );
      case 3:
        return _choice(
          question: '부호가 바뀌는 곡선과 x축 사이 넓이는?',
          correct: '영점에서 나눠 각 구간 절댓값 적분을 합함',
          distractors: [
             '한 번에 ∫f(x)dx만 계산',
            '미분계수만 본다',
            '평균값만 구한다',
            '끝점 함숫값만 본다',
          ],
          explanation:
              '【분할】\n'
               'f(x)=0인 점에서 구간을 나눠\n'
               '각 구간 ∫|f(x)|dx를 합해.',
        );
      case 4:
        // y=2x, [lo,hi], area = [x²]_lo^hi = hi²-lo²
        final area = hi * hi - lo * lo;
        return _choice(
          question: 'y=2x, [$lo,$hi] 과 x축 사이 넓이(위)는?',
          correct: '$area',
          distractors: [
            '${2 * (hi - lo)}',
            '${hi - lo}',
            '${hi * hi}',
            '0',
          ],
          explanation:
              '【계산】\n'
              '∫_$lo^$hi 2x dx = [x²]_$lo^$hi\n'
              '  = ${hi * hi}−${lo * lo} = $area.',
        );
      case 5:
        return _choice(
          question: '정적분 값과 넓이의 관계로 옳은 것은?',
          correct: '정적분은 부호 있는 넓이, 실제 넓이는 |·| 처리',
          distractors: [
            '항상 같다',
            '정적분만 있으면 충분, 부호 무시',
            '넓이는 항상 음수',
             '넓이는 항상 정적분보다 작다',
          ],
          explanation:
              '【구분】\n'
               '∫f(x)dx는 부호 있는 값.\n'
               '넓이 S≥0은 |f(x)| 등으로 구해.',
        );
      case 6:
        // y=x-1 on [0,2]: sign change at 1, area = 1
        return _choice(
          question:
              'y=x−1, [0,2] 에서 x축과 사이 넓이\n'
              '(부호 바뀜 → 절댓값)은?',
          correct: '1',
          distractors: ['0', '2', '1/2', '−1'],
          explanation:
              '【분할】\n'
              '영점 x=1.\n'
              'S=∫_0^1 (1−x)dx + ∫_1^2 (x−1)dx\n'
              '  = 1/2 + 1/2 = 1.\n'
              '(정적분 ∫(x−1)만 하면 0 → 넓이 아님)',
        );
      default:
        return _choice(
          question: 'y=x−1 이 x축과 만나는 점(영점)은?',
          correct: 'x=1',
           distractors: ['x=0', 'x=−1', 'x=2', 'x=3'],
          explanation:
              '【영점】\n'
              'x−1=0 → x=1.\n'
              '부호 바뀌는 구간의 분할점.',
        );
    }
  }

  // ── H-INT-10 두 곡선 사이 넓이 ──────────────────────────

  MathProblem _int10At(int index) {
    final variant = index ~/ 8;
    const intervalLabels = ['[a,b]', '[0,1]', '[1,2]', '[−1,1]'];
    final interval = intervalLabels[variant % intervalLabels.length];
    switch (index % 8) {
      case 0:
        return _choice(
           question: '$interval에서 f(x)≥g(x)일 때 두 곡선 사이 넓이는?',
           correct: '∫ₐᵇ (f(x)−g(x)) dx',
          distractors: [
             '∫ₐᵇ (f(x)+g(x)) dx',
             '∫ₐᵇ f(x)g(x) dx',
            'f(b)−g(a)',
             'f′(x)−g′(x)',
          ],
          explanation:
              '【공식】\n'
               '위 − 아래를 적분: ∫(f(x)−g(x))dx.',
        );
      case 1:
        final upper = 1 + (variant % 3);
        // y=x 와 y=x² 는 x=1 에서 위·아래가 바뀐다. 넓이는 구간을 나눠 더한다.
        final correct = _calcFrac(2 * upper * upper * upper - 3 * upper * upper + 2, 6);
        final signed = _calcFrac(
          (upper * upper * (2 * upper - 3)).abs(),
          6,
        );
        return _choice(
          question: 'y=x, y=x²의 [0,$upper] 사이 넓이는?',
          correct: correct,
          distractors: upper == 1
              ? ['1/2', '1/3', '1', '1/12']
              : [
                  signed,
                  _calcFrac(upper * upper * upper, 3),
                  _calcFrac(upper * upper, 2),
                  '1/6',
                ],
          explanation: upper == 1
              ? '【계산】\n'
                  '0≤x≤1 에서 x ≥ x² 이므로 위는 y=x야.\n'
                  '∫_0^1 (x−x²) dx = [x²/2−x³/3]_0^1 = 1/6이야.'
              : '【구간 나누기】\n'
                  'x=1 에서 위·아래가 바뀌어.\n'
                  '∫_0^1 (x−x²) dx + ∫_1^$upper (x²−x) dx\n'
                  '= 1/6 + ${_calcFrac(2 * upper * upper * upper - 3 * upper * upper + 1, 6)} = $correct라는 결과를 얻어.\n'
                  '한 번에 ∫(x²−x)dx 하면 $signed 처럼 상쇄돼서 틀려.',
        );
      case 2:
        return _choice(
          question: '넓이 계산 전 먼저 할 일로 옳은 것은?',
          correct: '교점으로 적분 구간을 정하고 위·아래를 확인',
          distractors: [
            '무조건 구간 [0,1]',
            '미분만 한다',
            '적분상수 C 구하기',
            '역함수만 구한다',
          ],
          explanation:
              '【절차】\n'
              '교점 → 구간, 어느 쪽이 위인지 확인 후 적분.',
        );
      case 3:
        return _choice(
           question: '∫ (f(x)−g(x)) 결과가 음수가 나오면?',
          correct: '위·아래가 바뀌었거나 절댓값으로 넓이를 다시',
          distractors: [
            '항상 정상 (음수 넓이 허용)',
            'C 문제이다',
            '정적분 자체가 불가',
            '무시한다',
          ],
          explanation:
              '【넓이 ≥0】\n'
              '음수면 위·아래를 바꿔 다시 계산.',
        );
      case 4:
        final root = 2 + (variant % 3);
        final height = root * root;
        return _choice(
          question: 'y=$height−x² 과 y=0이 만나는 x는?',
          correct: 'x=±$root',
          distractors: ['x=0 만', 'x=±$height', 'x=±${root - 1}', '없음'],
          explanation:
              '【교점】\n'
              '$height−x²=0 → x=±$root.\n'
              '넓이 구간의 양 끝이야.',
        );
      case 5:
        final upperSlope = 2 + (variant % 4);
        final areaNumerator = upperSlope - 1;
        final areaText = areaNumerator.isEven
            ? '${areaNumerator ~/ 2}'
            : '$areaNumerator/2';
        return _choice(
          question: 'y=${upperSlope}x, y=x의 [0,1] 사이 넓이는?',
          correct: areaText,
          distractors: [
            upperSlope == 2 ? '1' : _calcFrac(upperSlope, 2),
            '$upperSlope',
            _calcFrac(upperSlope + 1, 2),
            '0',
          ],
          explanation:
              '【계산】\n'
              '위 ${upperSlope}x, 아래 x이므로 차이는 ${upperSlope - 1 == 1 ? '' : upperSlope - 1}x야.\n'
              '∫_0^1 ${upperSlope - 1 == 1 ? '' : upperSlope - 1}x dx = $areaText.',
        );
      case 6:
        final lineSlope = 1 + (variant % 3);
        return _choice(
          question: 'y=x² 과 y=${lineSlope}x의 교점은?',
          correct: 'x=0, x=$lineSlope',
          distractors: [
            'x=0 만', 'x=$lineSlope 만', 'x=±$lineSlope', '교점 없음',
          ],
          explanation:
              '【교점】\n'
              'x²=${lineSlope}x → x(x−$lineSlope)=0\n'
              '따라서 교점의 x좌표는 0과 $lineSlope로 구해져.',
        );
      default:
        return _choice(
          question: 'x축과 곡선 사이 넓이는 두 곡선 공식에서?',
          correct: '아래 곡선 g=0 인 특수한 경우',
          distractors: [
            '위 곡선이 항상 0',
            '적분과 무관',
            '미분만으로 구함',
            '항상 S=0',
          ],
          explanation:
              '【연결】\n'
               'S=∫(f(x)−0)dx=∫f(x)dx (f(x)≥0일 때).\n'
              '적분9는 적분10의 특수 경우.',
        );
    }
  }

  // ── H-INT-11 속도와 거리 ────────────────────────────────

  MathProblem _int11At(int index) {
    final rng = Random(_intSeed(11, index));
    final variant = index ~/ 8;
    final start = variant % 4;
    final end = start + 2;
    final T = 2 + rng.nextInt(4); // 2..5 end time for v=2t
    final k = 1 + rng.nextInt(3);
    switch (index % 8) {
      case 0:
        return _choice(
          question: '속도 v(t)일 때 t=$start→$end의 변위는?',
          correct: '∫_${start}^$end v(t) dt',
          distractors: [
            'v′($end)−v′($start)',
            'v($end)−v($start)',
            '∫_${start}^$end |v(t)|dt (거리)',
            's($start)만',
          ],
          explanation:
              '【변위】\n'
              '속도의 정적분 = 위치 변화(부호 있음).',
        );
      case 1:
        return _choice(
          question: 't=$start→$end에서 이동거리를 나타내는 식으로 옳은 것은?',
          correct: '∫_${start}^$end |v(t)| dt',
          distractors: [
            '∫_${start}^$end v(t)dt (부호 유지)',
            'v의 평균만',
            '0',
            's″(t)',
          ],
          explanation:
              '【거리】\n'
              '속력 |v| 의 정적분. 항상 ≥0.',
        );
      case 2:
        // v=2t, 0→T, 변위 = T²
        return _choice(
          question: 'v(t)=2t, t: 0→$T 에서 변위는?',
          correct: '${T * T}',
          distractors: [
            '${2 * T}',
            '$T',
            '${2 * T * T}',
            '0',
          ],
          explanation:
              '【계산】\n'
              '∫_0^$T 2t dt = [t²]_0^$T = ${T * T}.',
        );
      case 3:
        return _choice(
          question: '위치 s 와 속도 v 의 관계로 옳은 것은?',
          correct: 'v(t)=s′(t), s(t)=s(t₀)+∫ₜ₀ᵗ v(u)du',
          distractors: [
            'v(t)=∫s(t)dt',
            's(t)=v′(t)',
            '서로 무관',
            's=v²',
          ],
          explanation:
              '【연결】\n'
              'v=s′ 이고, 위치는 속도 적분으로 복원.',
        );
      case 4:
        return _choice(
          question: 'v가 음에서 양으로 바뀌면 거리 계산 시?',
          correct: '영점에서 구간을 나눠 |v| 적분',
          distractors: [
            '∫v 한 번만',
            '부호를 무시',
            '미분만 한다',
            '불가능하다',
          ],
          explanation:
              '【분할】\n'
              'v=0 인 시각에서 나눠 ∫|v|.',
        );
      case 5:
        // v=k (const), 0→T, 변위 = kT, 거리 = |k|T
        return _choice(
          question: 'v(t)=$k (상수), t: 0→$T 에서 변위는?',
          correct: '${k * T}',
          distractors: [
            '$k',
            '$T',
            '0',
            '${k + T}',
          ],
          explanation:
              '【상수 속도】\n'
              '∫_0^$T $k dt = $k·$T = ${k * T}.\n'
              '(거리도 동일, v>0)',
        );
      case 6:
        return _choice(
          question: 'v(t)=t−1, t: 0→2 에서 변위는?',
          correct: '0',
          distractors: ['1', '2', '−1', '1/2'],
          explanation:
              '【변위】\n'
              '∫_0^2 (t−1)dt = [t²/2 − t]_0^2 = 0.\n'
              '왕복하면 변위 0 가능.',
        );
      default:
        // 거리 for v=t-1, 0→2 = 1
        return _choice(
          question: 'v(t)=t−1, t: 0→2 에서 이동거리는?',
          correct: '1',
          distractors: ['0', '2', '1/2', '−1'],
          explanation:
              '【거리】\n'
              '영점 t=1 에서 분할:\n'
              '∫_0^1 |t−1| + ∫_1^2 |t−1|\n'
              '  = ∫_0^1 (1−t) + ∫_1^2 (t−1) = 1.\n'
              '변위 0 과 다름.',
        );
    }
  }

  // ── H-INT-12 적분 종합 ──────────────────────────────────

  MathProblem _int12At(int index) {
    final slot = index % 12;
    if (slot == 8) return _intAbsSplitAt(12, index);
    if (slot == 9) return _intAreaBelowAt(index);
    if (slot == 10) return _intEvenShortcutAt(12, index);
    if (slot == 11) return _intOddShortcutAt(12, index);
    if (slot == 7) return _intZeroConditionAt(12, index);
    // 8유형: 단원 전반 혼합 (자체 문항 + 핵심 위임)
    final rng = Random(_intSeed(12, index));
    switch (index % 8) {
      case 0:
        return _choice(
           question: '부정적분 ∫ f(x)dx와 정적분 ∫ₐᵇ f(x)dx의 차이로 옳은 것은?',
          correct: '부정적분은 함수(+C), 정적분은 (보통) 수',
          distractors: [
            '완전히 같다',
            '정적분에만 +C',
            '부정적분은 항상 0',
            '정적분은 함수, 부정은 수',
          ],
          explanation:
              '【종합】\n'
              '부정: F(x)+C. 정: F(b)−F(a).',
        );
      case 1:
        final n = 2 + rng.nextInt(3);
        return _choice(
          question: '∫ x${mmSup(n)} dx = ?',
          correct: 'x${mmSup(n + 1)}/${n + 1} + C',
          distractors: [
            '${n}x${mmSup(n - 1)} + C',
            'x${mmSup(n)} + C',
            'x${mmSup(n + 1)} + C',
            '${n}x${mmSup(n + 1)} + C',
          ],
          explanation:
              '【다항 부정적분】\n'
              '지수+1 후 그 수로 나누고 +C.',
        );
      case 2:
        return _choice(
          question: 'F′(x)=f(x)일 때 ∫_1^3 f(x) dx = ?',
          correct: 'F(3)−F(1)',
          distractors: [
            'F(1)−F(3)',
            'f(3)−f(1)',
            'F(3)+F(1)',
            'F(3)·F(1)',
          ],
          explanation:
              '【기본정리】\n'
              '∫_a^b f(x) dx = F(b)−F(a).',
        );
      case 3:
        return _choice(
          question: 'F(x)=∫_0^x 3t² dt 이면 F′(x)=?',
          correct: '3x²',
          distractors: ['x³', '3x', '0', '6x'],
          explanation:
              '【정의된 함수】\n'
              '위끝 x 미분 → F′(x)=3x².',
        );
      case 4:
        return _choice(
          question: 'y=x, y=x² 의 [0,1] 사이 넓이는?',
          correct: '1/6',
          distractors: ['1/2', '1/3', '1', '0'],
          explanation:
              '【두 곡선】\n'
              '∫_0^1 (x−x²)=1/6.',
        );
      case 5:
        return _choice(
          question: 'v(t)=2t일 때 0≤t≤3에서 변위와 이동거리는?',
          correct: '둘 다 9',
          distractors: [
            '변위 9, 거리 0',
            '변위 0, 거리 9',
            '둘 다 6',
            '변위 3, 거리 9',
          ],
          explanation:
              '【운동】\n'
              '∫_0^3 2t=9. v≥0 이라 거리=변위.',
        );
      case 6:
        return _choice(
          question: '다음 중 옳지 않은 것은?',
           correct: '∫ₐᵇ f(x)dx = f(b)−f(a)',
          distractors: [
            'F′(x)=f(x)이면 ∫_a^b f(x) dx = F(b)−F(a)',
             '∫ₐᵇ f(x)dx = −∫ᵇₐ f(x)dx',
             'f(x)≥0이면 넓이 S=∫ₐᵇ f(x)dx',
            'v=s′이면 변위=∫v(t)dt',
          ],
          explanation:
              '【함정 복습】\n'
              '끝값 차는 원시함수 F(x)의 차.\n'
              'f(b)−f(a) 가 아니야.',
        );
      default:
        return _choice(
          question:
               '∫ₐᵇ f(x)dx + ∫ᵇᶜ f(x)dx = ∫ₐᶜ f(x)dx는\n'
              '어떤 성질인가?',
          correct: '구간 분할(덧셈) 성질',
          distractors: [
            '곱의 미분법',
            '평균값 정리',
            '사이값 정리',
            '곱의 공식만',
          ],
          explanation:
              '【종합·성질】\n'
              '정적분 구간을 이어 붙이는 분할 성질.\n'
              '∫_0^2 3x²=8 등 계산과 함께 복습.',
        );
    }
  }

  /// 정적분값이 0일 때의 함수 조건.
  ///
  /// 정적분값만 0이라는 사실만으로는 함수가 영함수라고 결론 낼 수 없다.
  /// 다만 연속이고 구간 전체에서 같은 부호(≥0 또는 ≤0)라면 영함수다.
  MathProblem _intZeroConditionAt(int level, int index) {
    final rng = Random(_intSeed(level, index) + 71);
    final kind = rng.nextInt(3);
    if (kind == 0) {
      final n = 1 + rng.nextInt(3);
      return _choice(
        question:
            'f(x)가 [0,$n]에서 연속이고 f(x)≥0일 때\n'
            '∫_0^$n f(x) dx = 0이면 반드시 성립하는 것은?',
        correct: '모든 x∈[0,$n]에서 f(x)=0',
        distractors: [
          'f(x)는 홀함수이다',
          'f(0)=f($n)=0인 것만 알 수 있다',
          'f(x)>0인 점이 반드시 있다',
          '정적분값이 0이면 넓이는 항상 양수이다',
        ],
        explanation:
            '【정적분값 0과 함수의 조건】\n'
            '연속이고 f(x)≥0이면 정적분은 음이 아닌 넓이야.\n'
            '그 넓이가 0이려면 구간 전체에서 f(x)=0이어야 해.',
      );
    }
    if (kind == 1) {
      final n = 1 + rng.nextInt(3);
      return _choice(
        question:
          'f(x)가 [−$n,$n]에서 연속이고\n'
            '∫_{−$n}^$n f(x) dx = 0일 때, 이 사실만으로 알 수 있는 것은?',
        correct: 'f(x)=0이라고 단정할 수 없다',
        distractors: [
          'f(x)는 반드시 홀함수이다',
          'f(x)는 반드시 짝함수이다',
          '모든 x에서 f(x)>0이다',
          'f(x)의 그래프는 x축과 만나지 않는다',
        ],
        explanation:
            '【정적분값 0의 반례】\n'
            '∫_{−$n}^$n x dx=0이지만 f(x)=x는 영함수가 아니야.\n'
            '양수와 음수 부분이 서로 상쇄될 수 있어서, 부호 조건이 없으면 f(x)=0이라고 할 수 없어.',
      );
    }
    final n = 1 + rng.nextInt(3);
    return _choice(
      question:
          'f(x)가 [0,$n]에서 연속이고 f(x)≤0일 때\n'
          '∫_0^$n f(x) dx = 0이면 함수 f(x)에 대해 옳은 것은?',
      correct: '모든 x∈[0,$n]에서 f(x)=0',
      distractors: [
        'f(x)는 홀함수이다',
        'f(0)과 f($n)만 0이다',
        'f(x)<0인 점이 반드시 있다',
        'f(x)의 정적분은 항상 음수이다',
      ],
      explanation:
          '【같은 부호 조건】\n'
          'f(x)≤0이면 정적분은 음이 아닌 값이 아니라 0 이하야.\n'
          '그런데 적분값이 0이므로 음수인 부분도 없어야 해서, 연속성까지 고려하면 구간 전체에서 f(x)=0이야.',
    );
  }
  // ── 절댓값 적분 / 축 아래 넓이 / 짝·홀함수 / FTC F′ ──

  List<String> _intDs(String correct, List<String> raw) {
    final out = <String>[];
    for (final d in raw) {
      final t = d.trim();
      if (t.isEmpty || t == correct || out.contains(t)) continue;
      out.add(t);
      if (out.length >= 4) return out;
    }
    for (final d in const ['0', '1', '2', '-1', '3', '4', '8', '-2']) {
      if (d == correct || out.contains(d)) continue;
      out.add(d);
      if (out.length >= 4) return out;
    }
    return out;
  }

  /// 짝함수 대칭: ∫_{-n}^{n} 3x² = 2n³
  MathProblem _intEvenShortcutAt(int level, int index) {
    final rng = Random(_intSeed(level, index) + 41);
    final n = 1 + rng.nextInt(3); // 1..3
    final ans = 2 * n * n * n;
    return _choice(
      question:
          '짝함수 f(x)=3x² 에 대해\n'
          '∫_{−$n}^$n 3x² dx = ?',
      correct: '$ans',
      distractors: _intDs('$ans', ['0', '${n * n * n}', '${3 * n}', '${n * n}', '${2 * n}']),
      explanation:
          '【짝함수】\n'
          'f(−x)=f(x) 이면\n'
          '∫₋ₐᵃ f(x) dx = 2∫₀ᵃ f(x) dx.\n'
          '2∫_0^$n 3x² dx = 2[x³]_0^$n = $ans.\n'
          '홀함수가 아니므로 0이 아님.',
    );
  }

  /// 홀함수 대칭: ∫_{-n}^{n} x³ = 0, 또는 짝·홀 분해
  MathProblem _intOddShortcutAt(int level, int index) {
    final rng = Random(_intSeed(level, index) + 43);
    final n = 2 + rng.nextInt(3); // 2..4
    if (rng.nextBool()) {
      return _choice(
        question:
            '홀함수 f(x)=x³ 에 대해\n'
            '∫_{−$n}^$n x³ dx = ?',
        correct: '0',
        distractors: _intDs('0', ['${n * n}', '${2 * n}', '$n', '${n * n * n}']),
        explanation:
            '【홀함수】\n'
            'f(−x)=−f(x) 이고 연속이면\n'
            '대칭 구간 ∫₋ₐᵃ f(x) dx = 0.\n'
            'x³ 은 홀함수 → 답 0.\n'
            '(좌우가 부호만 반대라 상쇄)',
      );
    }
    final ans = 2 * n * n * n;
    return _choice(
      question:
          'f(x)=x³+3x² 일 때\n'
          '∫_{−$n}^$n f(x) dx = ?',
      correct: '$ans',
      distractors: _intDs('$ans', ['0', '${n * n * n}', '${2 * n}', '${n * n}']),
      explanation:
          '【짝·홀 분해】\n'
          'x³ 홀함수 → 대칭 적분 0.\n'
          '3x²는 짝함수라서 2∫_0^$n 3x² dx = 2·$n³ = $ans이야.\n'
          '합은 짝함수 부분만 남음.',
    );
  }

  /// 절댓값 적분: 영점 분할, 정수 답
  MathProblem _intAbsSplitAt(int level, int index) {
    final rng = Random(_intSeed(level, index) + 47);
    final kind = rng.nextInt(3);
    if (kind == 0) {
      final n = 1 + rng.nextInt(4); // 1..4
      final ans = n * n;
      return _choice(
        question: '∫_{−$n}^$n |x| dx = ?',
        correct: '$ans',
        distractors: _intDs('$ans', ['0', '${2 * n}', '${-ans}', '${2 * ans}']),
        explanation:
            '【절댓값 적분】\n'
            '영점 x=0 에서 분할.\n'
            '|x|=−x (x<0), |x|=x (x≥0).\n'
            '∫_{−$n}^0 (−x) + ∫_0^$n x = $ans.\n'
            '(짝함수이므로 2∫_0^$n x = $ans)',
      );
    }
    if (kind == 1) {
      final n = 1 + rng.nextInt(3); // 1..3
      final hi = 2 * n;
      final ans = n * n;
      return _choice(
        question: '∫_0^{$hi} |x−$n| dx = ?',
        correct: '$ans',
        distractors: _intDs('$ans', ['0', '${2 * n}', '$hi', '${2 * ans}']),
        explanation:
            '【절댓값 · 영점 분할】\n'
            'x=$n 에서 |x−$n|=0.\n'
            '∫_0^$n ($n−x) + ∫_$n^{$hi} (x−$n)\n'
            '  = 각 삼각형 $n²/2, 합 $ans.\n'
            '한 번에 ∫(x−$n) 하면 0 (넓이 아님).',
      );
    }
    final n = 1 + rng.nextInt(3);
    final ans = 2 * n * n;
    return _choice(
      question: '∫_{−$n}^$n |2x| dx = ?',
      correct: '$ans',
      distractors: _intDs('$ans', ['0', '${2 * n}', '${n * n}', '${4 * n * n}']),
      explanation:
          '【절댓값 적분】\n'
          '|2x|=2|x|.\n'
          '2∫_{−$n}^$n |x| dx = 2·${n * n} = $ans.\n'
          '영점 0에서 분할해도 같음.',
    );
  }

  /// 축 아래 넓이 — 묻기는 넓이 (정적분과 구분)
  MathProblem _intAreaBelowAt(int index) {
    final rng = Random(_intSeed(9, index) + 53);
    final kind = rng.nextInt(3);
    if (kind == 0) {
      final a = 1 + rng.nextInt(3); // 1..3
      final hi = 2 * a;
      final area = a * a;
      return _choice(
        question:
            '곡선 y=x−$a 와 x축이 만드는\n'
            '[0,$hi] 에서 넓이 S 는?\n'
            '(정적분 값이 아님)',
        correct: '$area',
        distractors: _intDs('$area', ['0', '${-area}', '$hi', '${2 * a}']),
        explanation:
            '【축 아래 넓이】\n'
            '정적분 ∫_0^{$hi} (x−$a) = 0 (상쇄).\n'
            '넓이 S = ∫|x−$a| = $area ≥ 0.\n'
            '영점 x=$a 에서 나눠 |·|.\n'
            '|∫f(x) dx| = 0 ≠ ∫|f(x)| dx = $area.',
      );
    }
    if (kind == 1) {
      final a = 2 + rng.nextInt(3); // 2..4
      final area = a * a;
      return _choice(
        question:
            'y=x, [−$a,$a] 에서 x축과 사이\n'
            '넓이 S 는? (정적분과 구분)',
        correct: '$area',
        distractors: _intDs('$area', ['0', '${-area}', '${2 * a}', '${2 * area}']),
        explanation:
            '【부호 vs 넓이】\n'
            '∫_{−$a}^$a x dx = 0 (홀함수).\n'
            '넓이 S = ∫|x| = $area.\n'
            '축 아래 삼각형도 양으로 세.',
      );
    }
    final a = 1 + rng.nextInt(3);
    final hi = 2 * a;
    final area = a * a;
    return _choice(
      question:
          'f(x)=x−$a, [0,$hi] 에서\n'
          '|∫ f(x) dx| 와 ∫ |f(x)| dx 의 차는?',
      correct: '$area',
      distractors: _intDs('$area', ['0', '${2 * a}', '${2 * area}', '1']),
      explanation:
          '【|∫| vs ∫|f(x)|】\n'
          '∫ f(x) dx = 0 → |∫f(x) dx|=0.\n'
          '∫|f(x)| dx=$area.\n'
          '차 = $area.\n'
          '넓이 문제에서 정적분만 하면 0점.',
    );
  }

  /// FTC: F(x)=∫ₐˣ f → F′(k) 정수
  MathProblem _intFtcPrimeAt(int level, int index) {
    final rng = Random(_intSeed(level, index) + 59);
    final kind = rng.nextInt(3);
    if (kind == 0) {
      final p = 2 + rng.nextInt(3); // 2..4
      final q = 1 + rng.nextInt(3); // 1..3  (avoid q=0 colliding)
      final k = 1 + rng.nextInt(4); // 1..4
      final ans = p * k + q;
      return _choice(
        question:
            'F(x)=∫_0^x (${p}t+$q) dt 일 때\n'
            'F′($k) = ?',
        correct: '$ans',
        distractors: _intDs('$ans', ['${p * k}', '$k', '${p + q}', '0']),
        explanation:
            '【제1형】\n'
            'F′(x) = ${p}x+$q.\n'
            'F′($k) = ${p}·$k+$q = $ans.\n'
            '아래끝 0은 미분에 안 남음.',
      );
    }
    if (kind == 1) {
      final m = 2 + rng.nextInt(3); // 2..4
      final k = 1 + rng.nextInt(3); // 1..3
      final ans = m * k * k;
      return _choice(
        question:
            'G(x)=∫_1^x ${m}t² dt 일 때\n'
            'G′($k) = ?',
        correct: '$ans',
        distractors: _intDs('$ans', ['${m * k}', '${k * k}', '0', '${m * k * k * k}']),
        explanation:
            '【FTC】\n'
            'G′(x)=${m}x².\n'
            'G′($k)=${m}·${k * k}=$ans.\n'
            '아래끝 1은 미분에 안 남음.',
      );
    }
    final k = 1 + rng.nextInt(3); // 1..3
    final ans = 2 * k;
    return _choice(
      question:
          'H(x)=∫_2^x 2t dt 일 때\n'
          'H′($k) = ?',
      correct: '$ans',
      distractors: _intDs('$ans', ['${2 * k}', '${k + 1}', '2', '0']),
      explanation:
          '【기본정리】\n'
          'H′(x)=2x.\n'
          'H′($k)=2·$k=$ans.',
    );
  }

  /// 다항 정적분 추가 변형 (정수)
  MathProblem _intPolyDefiniteExtraAt(int index) {
    final rng = Random(_intSeed(5, index) + 61);
    final a = rng.nextInt(2); // 0 or 1
    final b = a + 2 + rng.nextInt(3);
    final p = 1 + rng.nextInt(3);
    final q = 1 + rng.nextInt(3);
    final ans = (p * b * b + q * b) - (p * a * a + q * a);
    final fx = '${2 * p}x + $q';
    return _choice(
      question: '∫_$a^$b ($fx) dx = ?',
      correct: '$ans',
      distractors: _intDs('$ans', ['${2 * p * (b - a)}', '${p + q}', '${ans + 1}', '0']),
      explanation:
          '【다항 정적분】\n'
            'F(x)=${p == 1 ? 'x²' : '${p}x²'} + ${q}x\n'
          'F($b)−F($a)=$ans.',
    );
  }

  /// 다항 부정적분 추가 변형
  MathProblem _intPolyIndefExtraAt(int index) {
    final rng = Random(_intSeed(2, index) + 67);
    final a = 2 + rng.nextInt(3); // 2..4
    final n = 2 + rng.nextInt(2); // 2 or 3
    final den = n + 1;
    final correct = a == den
        ? 'x${mmSup(den)} + C'
        : '(${a}/$den)x${mmSup(den)} + C';
    return _choice(
      question: '∫ ${a}x${mmSup(n)} dx = ?',
      correct: correct,
      distractors: _intDs(correct, [
        '${a}x${mmSup(den)} + C',
        '${a * n}x${mmSup(n - 1)} + C',
        '${a}x${mmSup(n)} + C',
        '${a}x${mmSup(den)}/${den + 1} + C',
      ]),
      explanation:
          '【거듭제곱】\n'
          '∫ ${a}x${mmSup(n)} dx = $a · x${mmSup(den)}/$den + C\n'
          '  = $correct\n'
          '검산: 미분하면 ${a}x${mmSup(n)}.',
    );
  }

}

/// H-DER-17 문항 유형 (개수 / 두 개수 합)
enum _Der17Ask {
  lim,
  cont,
  disc,
  diff,
  sumLimCont,
  sumContDiff,
  sumDiscDiff,
  sumLimDiff,
  sumLimDisc,
  sumContDisc,
}










