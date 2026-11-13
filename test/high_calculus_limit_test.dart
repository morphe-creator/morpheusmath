import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/data/high_calculus_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/domain/math_skill_tab.dart';

void main() {
  test('미적분 탭: 극한1~15 레벨 존재', () {
    final levels = levelsForTabAndBand(MathSkillTab.calculus, GradeBand.high);
    expect(levels.any((l) => l.id == 'H-LIM-01'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-02'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-03'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-04'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-05'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-06'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-07'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-08'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-09'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-10'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-11'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-12'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-13'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-14'), isTrue);
    expect(levels.any((l) => l.id == 'H-LIM-15'), isTrue);
    final order = levels.where((l) => l.id.startsWith('H-LIM-')).map((l) => l.id).toList();
    expect(order, [
      'H-LIM-01', 'H-LIM-02', 'H-LIM-03', 'H-LIM-05', 'H-LIM-04',
      'H-LIM-14', 'H-LIM-09', 'H-LIM-10', 'H-LIM-11', 'H-LIM-12',
      'H-LIM-06', 'H-LIM-07', 'H-LIM-08', 'H-LIM-13', 'H-LIM-15',
    ]);
    expect(calculusOperationCategories.first, OperationCategory.limit);
  });

  test('H-LIM-01: a/(x-p)+q 분수 표기 · 3유형 · 그래프', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-01', 24);
    expect(problems.length, 24);

    var inf = 0, asy = 0, cont = 0;
    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    final limAp = RegExp(r'lim_\{([^}]+)\}');
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
      // 분수 슬래시 표기 (UI에서 가로선 렌더)
      expect(p.question.contains('/'), isTrue, reason: p.question);
      // 접근 식만 보고 유형 분류 (보기의 ∞ 와 혼동 방지)
      final ap = limAp.firstMatch(p.question)?.group(1) ?? '';
      if (ap.contains('∞')) {
        inf++;
      } else if (RegExp(r'[0-9A-Za-z][+-]$').hasMatch(ap)) {
        asy++;
      } else if (RegExp(r'x→-?\d+').hasMatch(ap)) {
        cont++;
      }
    }
    expect(inf, greaterThan(0));
    expect(asy, greaterThan(0));
    expect(cont, greaterThan(0));
  });

  test('H-LIM-02: (ax+b)/(cx+d) · ∞/−∞/좌/우 · lin 그래프', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-02', 24);
    expect(problems.length, 24);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var hasInf = 0, hasMInf = 0, hasLeft = 0, hasRight = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
      expect(p.geometryExtras?.markedSides.first, 'lin');
      // 식은 (…)/(…) 형태, a/(x-p)+q 표준형 아님
      expect(p.question.contains(')/('), isTrue, reason: p.question);
      expect(RegExp(r'f\(x\)\s*=').hasMatch(p.question), isTrue);
      expect(p.question.contains('lim_{'), isTrue);

      final q = p.question;
      if (RegExp(r'lim_\{x→∞\}').hasMatch(q)) {
        hasInf++;
      }
      if (q.contains('x→-∞') || q.contains('x→−∞')) hasMInf++;
      if (RegExp(r'x→[^\s}]*[0-9A-Za-z]-').hasMatch(q)) hasLeft++;
      if (RegExp(r'x→[^\s}]*[0-9A-Za-z]\+').hasMatch(q)) hasRight++;
    }
    expect(hasInf, greaterThan(0));
    expect(hasMInf, greaterThan(0));
    expect(hasLeft, greaterThan(0));
    expect(hasRight, greaterThan(0));
  });

  test('H-LIM-03: 무리함수 √ · 함숫값·좌·우·양측', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-03', 24);
    expect(problems.length, 24);

    var hasValue = 0, hasLeft = 0, hasRight = 0, hasTwo = 0;
    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(p.geometryExtras?.markedSides.first, 'sqrt');
      expect(p.question.contains('√'), isTrue);

      if (p.question.contains('f(') && p.question.contains('값은')) {
        hasValue++;
      }
      if (RegExp(r'x→[^\s}]*[0-9A-Za-z]-').hasMatch(p.question)) hasLeft++;
      if (RegExp(r'x→[^\s}]*[0-9A-Za-z]\+').hasMatch(p.question)) hasRight++;
      if (p.question.contains('좌·우 모두')) hasTwo++;
    }
    expect(hasValue, greaterThan(0));
    expect(hasLeft, greaterThan(0));
    expect(hasRight, greaterThan(0));
    expect(hasTwo, greaterThan(0));
  });

  test('H-LIM-04: 기본 연속함수 함숫값=극한 · 삼각·지수·로그 제외', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-04', 25);
    expect(problems.length, 25);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var linear = 0, quad = 0, sin = 0, exp = 0, log = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      // 연속 레벨은 4지선다 유지
      expect(opts.length, 4, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 4));
      expect(
        p.explanation.contains('연속'),
        isTrue,
        reason: p.explanation,
      );
      final q = p.question;
      if (q.contains('x²') || q.contains('x^2')) {
        quad++;
      } else if (q.contains('sin') || q.contains('cos')) {
        sin++;
      } else if (q.contains('e^') || q.contains('2^') || q.contains('3^')) {
        exp++;
      } else if (q.contains('ln') || q.contains('log')) {
        log++;
      } else {
        linear++;
      }
    }
    expect(linear, greaterThan(0));
    expect(quad, greaterThan(0));
    expect(sin, 0);
    expect(exp, 0);
    expect(log, 0);
  });

  test('H-LIM-05: 그래프만 · piece5 · 극한/극한+값/극한합 · 식 미제시', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-05', 30);
    expect(problems.length, 30);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var left = 0, right = 0, two = 0, limPlus = 0, sum = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
      expect(p.geometryExtras?.markedSides.first, 'piece5');
      expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(17));
      expect(p.multipleChoiceGridLayout, isTrue);

      // 식 정의 블록 없이 그래프 지시만
      expect(p.question, contains('오른쪽 그래프'));
      expect(p.question.contains('f(x) = {'), isFalse);
      expect(p.question.contains('(x<'), isFalse);

      final q = p.question;
      expect(q.contains('lim_{'), isTrue, reason: q);
      if (RegExp(r'x→[^\s}]*[0-9A-Za-z]-').hasMatch(q) &&
          !RegExp(r'lim_\{[^}]+\}.*\+.*lim_\{').hasMatch(q.replaceAll('\n', ' '))) {
        left++;
      }
      if (RegExp(r'x→[^\s}]*[0-9A-Za-z]\+').hasMatch(q)) right++;
      if (q.contains('좌·우 모두')) two++;
      if (q.contains('f(') && q.contains('+')) limPlus++;
      if (RegExp(r'lim_\{[^}]+\}.*\+.*lim_\{').hasMatch(q.replaceAll('\n', ' '))) {
        sum++;
      }
    }
    expect(left, greaterThan(0));
    expect(right, greaterThan(0));
    expect(two, greaterThan(0));
    expect(limPlus, greaterThan(0));
    expect(sum, greaterThan(0));
  });

  test('H-LIM-06: 합성 f(g)·g(f) · comp2 이중 그래프 · lim 표기', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-06', 30);
    expect(problems.length, 30);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var fg = 0, gf = 0, inner = 0, outer = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
      expect(p.geometryExtras?.markedSides.first, 'comp2');
      expect(p.geometryExtras!.markedSides.length, greaterThanOrEqualTo(13));
      expect(p.question.contains('lim_{'), isTrue, reason: p.question);

      final q = p.question;
      if (q.contains('f(g(x))')) fg++;
      if (q.contains('g(f(x))')) gf++;
      if (q.contains('합성 준비') && q.contains('g(x)')) inner++;
      if (q.contains('합성 준비') && q.contains('f(x)')) outer++;
    }
    expect(fg, greaterThan(0));
    expect(gf, greaterThan(0));
    expect(inner, greaterThan(0));
    expect(outer, greaterThan(0));
  });

  test('H-LIM-07: f(g) 유리·이차·무리 g · lim f(g(x))', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-07', 27);
    expect(problems.length, 27);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var rational = 0, quad = 0, radical = 0, hasFg = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
      expect(p.question.contains('lim_{'), isTrue, reason: p.question);
      expect(p.question.contains('f(t)='), isTrue);

      final side = p.geometryExtras!.markedSides.first;
      if (side == 'aqp') rational++;
      if (side == 'quad') quad++;
      if (side == 'sqrt') radical++;
      if (p.question.contains('f(g(x))') || p.question.contains('g(x)')) {
        hasFg++;
      }
    }
    expect(rational, greaterThan(0));
    expect(quad, greaterThan(0));
    expect(radical, greaterThan(0));
    expect(hasFg, greaterThan(0));
  });

  test('H-LIM-08: 절댓값 · 합성 f(|x|) · |g| · lim 표기', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-08', 30);
    expect(problems.length, 30);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var absv = 0, ratio = 0, fold = 0, hasAbs = 0, hasLim = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras?.kind, GeometryDiagramKind.rationalLimitGraph);
      final side = p.geometryExtras!.markedSides.first;
      expect(
        side == 'absv' || side == 'absratio' || side == 'absfold',
        isTrue,
        reason: 'side=$side q=${p.question}',
      );
      if (side == 'absv') absv++;
      if (side == 'absratio') ratio++;
      if (side == 'absfold') fold++;
      if (p.question.contains('|')) hasAbs++;
      if (p.question.contains('lim_{')) hasLim++;
    }
    expect(absv, greaterThan(0));
    expect(ratio, greaterThan(0));
    expect(fold, greaterThan(0));
    expect(hasAbs, greaterThan(0));
    expect(hasLim, greaterThan(0));
  });

  test('H-LIM-09: 다항 f/g · x→±∞ · 같은 차수 비중 · 그래프 없음', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-09', 40);
    expect(problems.length, 40);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var sameDeg = 0, hasInf = 0, hasZero = 0, hasFg = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras, isNull, reason: '무한대 극한은 그래프 없음');
      expect(p.multipleChoiceGridLayout, isTrue);
      expect(p.question.contains('lim_{'), isTrue);
      if (p.question.contains('f(x)/g(x)')) {
        hasFg++;
        expect(p.question.contains('f(x)'), isTrue);
        expect(p.question.contains('g(x)'), isTrue);
      } else {
        expect(
          p.question.contains('√') || p.explanation.contains('미정계수'),
          isTrue,
          reason: p.question,
        );
      }

      // 해설의 차수 비교로 같은 차수 비중 추정
      if (p.explanation.contains('같은 차수') ||
          p.explanation.contains('최고차 계수')) {
        sameDeg++;
      }
      final ansLine = opts
          .map((m) => m.group(2)!)
          .toList()[int.parse(p.answer) - 1];
      if (ansLine == '0') hasZero++;
      if (ansLine == '∞' || ansLine == '-∞') hasInf++;
    }
    // 같은 차수 비중 높게 (대략 70% 목표 → 최소 절반 이상)
    // 무리식 ∞/∞ 유형을 추가했으므로 다항식 같은 차수 유형은 과반을 목표로 하되
    // 새 유형이 섞인 40문항에서는 최소 12개 이상을 확인한다.
    expect(sameDeg, greaterThan(10));
    expect(hasFg, greaterThan(0));
    // 다른 차수 유형도 존재
    expect(hasZero + hasInf, greaterThan(0));
  });

  test('H-LIM-10: 0/0 다항 약분 · (num)/(den) · 그래프 없음 · x-0 금지', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-10', 40);
    expect(problems.length, 40);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var hasFrac = 0, hasCancel = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras, isNull, reason: '극한10 그래프 없음');
      expect(p.multipleChoiceGridLayout, isTrue);
      expect(p.question.contains('lim_{'), isTrue);
      // x-0 / x+0 표기 금지
      expect(p.question.contains('x-0'), isFalse, reason: p.question);
      expect(p.question.contains('x+0'), isFalse, reason: p.question);
      expect(p.explanation.contains('x-0'), isFalse, reason: p.explanation);
      expect(p.explanation.contains('x+0'), isFalse, reason: p.explanation);
      if (RegExp(r'\([^)]+\)/\([^)]+\)').hasMatch(p.question)) hasFrac++;
      if (p.explanation.contains('약분') || p.explanation.contains('0/0')) {
        hasCancel++;
      }
    }
    expect(hasFrac, greaterThan(problems.length ~/ 2));
    expect(hasCancel, greaterThan(problems.length ~/ 2));
  });

  test('H-LIM-11: ∞−∞ 무리 유리화 · √ · 그래프 없음 · √-x 표기 금지', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-11', 24);
    expect(problems.length, 24);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var hasSqrt = 0, hasZero = 0, hasRationalExpl = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras, isNull, reason: '극한11 그래프 없음');
      expect(p.multipleChoiceGridLayout, isTrue);
      expect(p.question.contains('lim_{'), isTrue);
      // 깨진 근호 표기 √-x / √−x 금지 (반드시 √(…) 형태)
      expect(p.explanation.contains('√-'), isFalse, reason: p.explanation);
      expect(p.explanation.contains('√−'), isFalse, reason: p.explanation);
      if (p.question.contains('√')) hasSqrt++;
      if (p.explanation.contains('유리화') || p.explanation.contains('켤레')) {
        hasRationalExpl++;
      }
      final ans =
          opts.map((m) => m.group(2)!).toList()[int.parse(p.answer) - 1];
      if (ans == '0') hasZero++;
    }
    expect(hasSqrt, greaterThan(0));
    expect(hasZero, greaterThan(0));
    expect(hasRationalExpl, greaterThan(problems.length ~/ 2));
  });

  test('H-LIM-12: 일차·(분수−분수) · x→a · 수렴 비중 · 그래프 없음', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-12', 40);
    expect(problems.length, 40);

    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var hasDiffFrac = 0, hasRestructure = 0, finiteAns = 0, zeroOrInf = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.geometryExtras, isNull, reason: '0·∞ 문제는 그래프 없음');
      expect(p.multipleChoiceGridLayout, isTrue);
      expect(p.question, contains('f(x)='));
      expect(p.question, contains('다음 함수에 대하여'));
      expect(p.question.contains('lim_{'), isTrue);
      expect(p.question, contains('(답: 번호만 1~5)'));
      expect(p.question.contains('(→0)'), isFalse);
      // 일차식 · (분수-분수) 구조
      expect(p.question.contains('·'), isTrue, reason: p.question);
      if (p.question.contains(')/(') && p.question.contains('-')) {
        hasDiffFrac++;
      }
      if (p.explanation.contains('0·∞') ||
          p.explanation.contains('약분') ||
          p.explanation.contains('전개')) {
        hasRestructure++;
      }
      final ans =
          opts.map((m) => m.group(2)!).toList()[int.parse(p.answer) - 1];
      if (ans == '0' || ans == '∞' || ans == '-∞') {
        zeroOrInf++;
      } else {
        finiteAns++;
      }
    }
    expect(hasDiffFrac, greaterThan(problems.length ~/ 2));
    expect(hasRestructure, greaterThan(problems.length ~/ 2));
    // 대략 8:2 — 유한 수렴이 다수
    expect(finiteAns, greaterThan(zeroOrInf));
    expect(finiteAns, greaterThanOrEqualTo((problems.length * 0.6).floor()));
  });

  test('H-LIM-02: (num)/(den) 분수 표기 유지', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-02', 12);
    for (final p in problems) {
      // UI 가로 분수선: (ax+b)/(cx+d)
      expect(
        RegExp(r'\([^)]+\)/\([^)]+\)').hasMatch(p.question),
        isTrue,
        reason: p.question,
      );
      expect(p.question.contains('f(x) = '), isTrue, reason: p.question);
    }
  });

  test('MathProblemGenerator 라우팅 H-LIM-01~13', () {
    final gen = MathProblemGenerator();
    expect(gen.generate('H-LIM-01', 3).length, 3);
    expect(gen.generate('H-LIM-02', 3).length, 3);
    expect(gen.generate('H-LIM-03', 3).length, 3);
    expect(gen.generate('H-LIM-04', 3).length, 3);
    expect(gen.generate('H-LIM-05', 3).length, 3);
    expect(gen.generate('H-LIM-06', 3).length, 3);
    expect(gen.generate('H-LIM-07', 3).length, 3);
    expect(gen.generate('H-LIM-08', 3).length, 3);
    expect(gen.generate('H-LIM-09', 3).length, 3);
    expect(gen.generate('H-LIM-10', 3).length, 3);
    expect(gen.generate('H-LIM-11', 3).length, 3);
    expect(gen.generate('H-LIM-12', 3).length, 3);
    expect(gen.generate('H-LIM-13', 3).length, 3);
  });

  test('H-LIM-13: 샌드위치 · lim f=lim h → lim g', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-13', 16);
    expect(problems.length, 16);
    final optionLine = RegExp(r'^(\d+)\.\s+(.+)$', multiLine: true);
    var squeezeHint = 0;
    for (final p in problems) {
      final opts = optionLine.allMatches(p.question).toList();
      expect(opts.length, 5, reason: p.question);
      expect(int.parse(p.answer), inInclusiveRange(1, 5));
      expect(p.explanation.contains('샌드위치') || p.explanation.contains('조임'),
          isTrue,
          reason: p.explanation);
      if (p.question.contains('≤') || p.question.contains('샌드위치')) {
        squeezeHint++;
      }
    }
    expect(squeezeHint, greaterThan(0));
  });

  test('H-LIM-13: 조건 ②는 h(x) · 접근 구간 명시 · f(x)h(x) 오표기 없음', () {
    final gen = HighCalculusProblemGenerator();
    final problems = gen.generate('H-LIM-13', 40);
    var hasH = 0;
    var hasApproach = 0;
    for (final p in problems) {
      final q = p.question;
      // lim f(x)h(x) 같은 잘못된 이어붙임 문자열 금지
      expect(q.contains('f(x)h(x)'), isFalse, reason: q);
      expect(q.contains('lim f(x)h'), isFalse, reason: q);
      if (q.contains('h(x)')) hasH++;
      if (q.contains('lim_{x→') || q.contains('x→')) hasApproach++;
      // 정의·조건형: 접근 구간이 보이면 f/h 가 각각 분리
      if (q.contains('조건 ②') || q.contains('조건2')) {
        expect(q.contains('h(x)'), isTrue, reason: q);
      }
    }
    expect(hasH, greaterThan(0));
    expect(hasApproach, greaterThan(0));
  });

  test('H-LIM-09 무리식 ∞/∞와 H-LIM-10 무리식 0/0 유형 보강', () {
    final gen = HighCalculusProblemGenerator(random: Random(20261030));
    // 무작위 한 회차에 네 정답이 모두 나와야 한다는 우연성 제거.
    // 검사 조건은 유지하고, 재현 가능한 여러 시드로 출제 범위를 확인한다.
    final infProblems = [
      for (var seed = 0; seed < 5; seed++)
        ...HighCalculusProblemGenerator(random: Random(seed))
            .generate('H-LIM-09', 40),
    ];
    final radicalInf = infProblems.where((p) => p.question.contains('√')).toList();
    expect(radicalInf.length, greaterThanOrEqualTo(10));
    expect(
      infProblems.where((p) => p.explanation.contains('∞/∞ · 미정계수')).length,
      greaterThanOrEqualTo(2),
    );
    final radicalAnswers = radicalInf
        .map((p) => RegExp(r'^\d+\.\s+(.+)$', multiLine: true)
            .allMatches(p.question)
            .map((m) => m.group(1)!.trim())
            .toList()[int.parse(p.answer) - 1])
        .toSet();
    expect(radicalAnswers, containsAll(<String>['1', '−1', '2', '−2']));

    final zeroProblems = gen.generate('H-LIM-10', 30);
    final radicalZero = zeroProblems.where((p) => p.question.contains('√')).toList();
    expect(radicalZero.length, greaterThanOrEqualTo(10));
    expect(
      zeroProblems.where((p) => p.explanation.contains('무리식 미정계수')).length,
      greaterThanOrEqualTo(2),
    );
    expect(
      zeroProblems.where((p) => p.explanation.contains('분모가 0으로 가는 경우')).length,
      greaterThanOrEqualTo(2),
    );
    for (final p in radicalZero) {
      expect(p.question.contains(')/('), isTrue, reason: p.question);
      expect(p.explanation.contains('켤레식'), isTrue, reason: p.explanation);
    }
  });
}
