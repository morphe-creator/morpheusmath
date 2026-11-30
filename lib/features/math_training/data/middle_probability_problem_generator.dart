import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/data/probability_fixed_p1.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 중등 경우의 수·확률 (M-PR-01~17) 생성기.
/// 고등 순열·조합 표기(n!, nPr, nCr) 대신 단계 곱·더하기·분수로 설명.
class MiddleProbabilityProblemGenerator {
  MiddleProbabilityProblemGenerator({Random? random})
      : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    if (ProbabilityFixedP1.handles(levelId)) {
      return ProbabilityFixedP1.round(
        levelId: levelId,
        count: count,
        random: _random,
      );
    }
    final problems = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;
    while (problems.length < count && attempts < count * 80) {
      attempts++;
      final p = _one(levelId);
      if (p == null || !seen.add(p.question)) continue;
      problems.add(p);
    }
    return problems;
  }

  MathProblem? _one(String levelId) => switch (levelId) {
        'M-PR-01' => _tableCount(),
        'M-PR-02' => _treeCount(),
        'M-PR-03' => _sumRule(),
        'M-PR-04' => _productRule(),
        'M-PR-05' => _orderedPick(),
        'M-PR-06' => _unorderedPick(),
        'M-PR-07' => _probMeaning(),
        'M-PR-08' => _diceCoin(),
        'M-PR-09' => _cardsMarbles(),
        'M-PR-10' => _complement(),
        'M-PR-11' => _probUnion(),
        'M-PR-12' => _realWorldJudge(),
        'M-PR-13' => _mixedSumProduct(),
        'M-PR-14' => _compoundExperiment(),
        'M-PR-15' => _integratedApp(),
        'M-PR-16' => _withWithoutReplacement(),
        'M-PR-17' => _expectedValueBasics(),
        _ => null,
      };

  // ── 01 표로 세기 ──────────────────────────────────────────

  MathProblem _tableCount() {
    final rows = 2 + _random.nextInt(4);
    final cols = 2 + _random.nextInt(5);
    final ans = rows * cols;
    final contexts = [
      ('상의 $rows벌', '하의 $cols벌', '옷차림'),
      ('음료 $rows가지', '간식 $cols가지', '세트'),
      ('티셔츠 $rows벌', '바지 $cols벌', '옷차림'),
      ('버스 $rows노선', '요일 $cols가지', '등교 방법'),
      ('메뉴 $rows가지', '사이즈 $cols가지', '주문'),
      ('모자 $rows개', '장갑 $cols켤레', '코디'),
      ('펜 색 $rows가지', '노트 $cols권', '준비물 짝'),
    ];
    final (a, b, what) = contexts[_random.nextInt(contexts.length)];
    return MathProblem(
      question: '$a과(와) $b을(를) 하나씩 고를 때 $what 경우의 수는?',
      answer: '$ans',
      explanation:
          '【표로 세기】 한 축에 $a, 다른 축에 $b를 두면\n'
          '  표는 $rows행 × $cols열 = $ans칸입니다.\n\n'
          '각 칸이 하나의 $what 이므로 경우의 수는 $ans.\n'
          '(곱의 법칙: $rows × $cols = $ans)',
    );
  }

  // ── 02 나무그림 ───────────────────────────────────────────

  MathProblem _treeCount() {
    final type = _random.nextInt(5);
    if (type == 0) {
      return MathProblem(
        question:
            '수형도: 동전을 두 번 던집니다. '
            '1단계 앞/뒤, 2단계 앞/뒤로 갈라질 때 끝가지 수는?',
        answer: '4',
        explanation:
            '【나무(수형도)】 첫 동전 앞·뒤에서 각각 다시 앞·뒤로 갈라집니다.\n'
            '끝가지: 앞앞, 앞뒤, 뒤앞, 뒤뒤 → 4가지\n'
            '계산: 2 × 2 = 4',
      );
    }
    if (type == 1) {
      final a = 2 + _random.nextInt(3);
      final b = 2 + _random.nextInt(3);
      final ans = a * b;
      return MathProblem(
        question:
            '수형도: 등굣길을 $a가지 중 고르고, '
            '교문 입구를 $b가지 중 고릅니다. 끝가지 수는?',
        answer: '$ans',
        explanation:
            '【나무그림】 1단계 $a갈래 → 각 끝에서 2단계 $b갈래.\n'
            '끝가지 수 = $a × $b = $ans\n'
            '나무의 맨 끝 잎 개수가 전체 경우의 수입니다.',
      );
    }
    if (type == 2) {
      return MathProblem(
        question:
            '수형도: 선택1(연습/시험), 선택2(10문제/20문제), '
            '선택3(힌트 사용/미사용)일 때 끝가지 수는?',
        answer: '8',
        explanation:
            '【3단계 나무】 각 단계 2갈래씩.\n'
            '끝가지 = 2 × 2 × 2 = 8',
      );
    }
    if (type == 3) {
      final a = 2 + _random.nextInt(2);
      final b = 2 + _random.nextInt(2);
      final c = 2 + _random.nextInt(2);
      final ans = a * b * c;
      return MathProblem(
        question:
            '수형도: 1단계 $a갈래, 각 끝에서 2단계 $b갈래, '
            '다시 3단계 $c갈래일 때 끝가지 수는?',
        answer: '$ans',
        explanation: '【3단계 나무】 끝가지 = $a × $b × $c = $ans',
      );
    }
    final a = 3 + _random.nextInt(2);
    final b = 2 + _random.nextInt(2);
    final ans = a * b;
    return MathProblem(
      question:
          '수형도: 점심 메뉴를 $a가지 중 고른 뒤, '
          '음료를 $b가지 중 고릅니다. 끝가지 수는?',
      answer: '$ans',
      explanation: '【나무그림】 끝가지 = $a × $b = $ans',
    );
  }

  // ── 03 합의 법칙 ───────────────────────────────────────────

  MathProblem _sumRule() {
    final type = _random.nextInt(5);
    return switch (type) {
      0 => _sumTwoGroups(),
      1 => _sumThreeGroups(),
      2 => _sumTransport(),
      3 => _sumIdentifyMc(),
      _ => _sumMenu(),
    };
  }

  MathProblem _sumTwoGroups() {
    final a = 3 + _random.nextInt(7);
    final b = 2 + _random.nextInt(8);
    final contexts = [
      ('남학생 $a명', '여학생 $b명', '대표 1명'),
      ('빨간 공 $a개', '파란 공 $b개', '공 1개'),
      ('국어책 $a권', '수학책 $b권', '책 한 권'),
      ('버스 $a노선', '지하철 $b노선', '교통수단 하나'),
      ('사과 $a개', '배 $b개', '과일 하나'),
    ];
    final (g1, g2, what) = contexts[_random.nextInt(contexts.length)];
    final ans = a + b;
    return MathProblem(
      question: '$g1 또는 $g2 중 $what을(를) 고르는 경우의 수는?',
      answer: '$ans',
      explanation:
          '【합의 법칙】 배타적 “또는” → 더하기.\n'
          '  $a + $b = $ans',
    );
  }

  MathProblem _sumThreeGroups() {
    final a = 2 + _random.nextInt(5);
    final b = 2 + _random.nextInt(5);
    final c = 2 + _random.nextInt(5);
    final ans = a + b + c;
    return MathProblem(
      question: 'A반 $a명, B반 $b명, C반 $c명 중 한 명을 뽑는 경우의 수는?',
      answer: '$ans',
      explanation: '【합의 법칙】 세 반이 겹치지 않음 → $a+$b+$c=$ans',
    );
  }

  MathProblem _sumTransport() {
    final bus = 2 + _random.nextInt(4);
    final sub = 2 + _random.nextInt(4);
    return MathProblem(
      question: '버스 $bus노선 또는 지하철 $sub노선 중 하나만 고르는 경우의 수는?',
      answer: '${bus + sub}',
      explanation: '【합의 법칙】 $bus + $sub = ${bus + sub}',
    );
  }

  MathProblem _sumMenu() {
    final am = 2 + _random.nextInt(4);
    final pm = 3 + _random.nextInt(5);
    return MathProblem(
      question: '아침 $am가지 또는 점심 $pm가지 중 한 끼만 고르는 경우의 수는?',
      answer: '${am + pm}',
      explanation:
          '【합의 법칙】 “또는” → $am+$pm=${am + pm}\n'
          '둘 다 고르면 곱의 법칙입니다.',
    );
  }

  MathProblem _sumIdentifyMc() {
    final a = 3 + _random.nextInt(4);
    final b = 4 + _random.nextInt(4);
    final correct = '국어 $a권 또는 영어 $b권 중 한 권';
    final wrongs = [
      '상의 $a벌과 하의 $b벌을 하나씩',
      'A→B $a가지, B→C $b가지로 A→C',
      '동전과 주사위를 함께 던짐',
    ];
    final opts = [correct, ...wrongs]..shuffle(_random);
    final ansIdx = opts.indexOf(correct) + 1;
    final stem = StringBuffer('다음 중 합의 법칙으로 세는 상황은?\n');
    for (var i = 0; i < opts.length; i++) {
      stem.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$ansIdx',
      explanation:
          '【합의 법칙】 배타적 “또는” → 더하기.\n'
          '정답: $correct → $a+$b',
    );
  }

  // ── 04 곱의 법칙 ───────────────────────────────────────────

  MathProblem _productRule() {
    final type = _random.nextInt(5);
    return switch (type) {
      0 => _productClothes(),
      1 => _productPath(),
      2 => _productCoinDice(),
      3 => _productThreeSteps(),
      _ => _productIdentifyMc(),
    };
  }

  MathProblem _productClothes() {
    final tops = 3 + _random.nextInt(5);
    final bottoms = 2 + _random.nextInt(5);
    final ans = tops * bottoms;
    return MathProblem(
      question: '상의 $tops벌과 하의 $bottoms벌을 하나씩 골라 입는 경우의 수는?',
      answer: '$ans',
      explanation: '【곱의 법칙】 $tops × $bottoms = $ans',
    );
  }

  MathProblem _productPath() {
    final ab = 2 + _random.nextInt(4);
    final bc = 2 + _random.nextInt(5);
    return MathProblem(
      question: 'A→B $ab가지, B→C $bc가지일 때 A→C 경우의 수는?',
      answer: '${ab * bc}',
      explanation: '【곱의 법칙】 $ab × $bc = ${ab * bc}',
    );
  }

  MathProblem _productCoinDice() {
    return MathProblem(
      question: '동전 1개와 주사위 1개를 함께 던질 때 경우의 수는?',
      answer: '12',
      explanation: '【곱의 법칙】 2 × 6 = 12',
    );
  }

  MathProblem _productThreeSteps() {
    final a = 2 + _random.nextInt(3);
    final b = 2 + _random.nextInt(4);
    final c = 2 + _random.nextInt(3);
    return MathProblem(
      question: '간식 $a, 음료 $b, 디저트 $c가지를 하나씩 고르는 경우의 수는?',
      answer: '${a * b * c}',
      explanation: '【곱의 법칙 3단계】 $a×$b×$c=${a * b * c}',
    );
  }

  MathProblem _productIdentifyMc() {
    final a = 3 + _random.nextInt(3);
    final b = 4 + _random.nextInt(3);
    final correct = '상의 $a벌과 하의 $b벌을 하나씩 입기';
    final wrongs = [
      '빨간 공 $a개 또는 파란 공 $b개 중 하나',
      '버스 $a노선 또는 지하철 $b노선 중 하나',
      'A반 $a명 또는 B반 $b명 중 1명',
    ];
    final opts = [correct, ...wrongs]..shuffle(_random);
    final ansIdx = opts.indexOf(correct) + 1;
    final stem = StringBuffer('다음 중 곱의 법칙으로 세는 상황은?\n');
    for (var i = 0; i < opts.length; i++) {
      stem.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$ansIdx',
      explanation: '【곱의 법칙】 연속 선택 → $a×$b. 나머지는 합의 법칙.',
    );
  }

  // ── 05 순서 있게 뽑기 ─────────────────────────────────────

  MathProblem _orderedPick() {
    final type = _random.nextInt(10);
    if (type == 0) {
      final n = 4 + _random.nextInt(4);
      final ans = n * (n - 1);
      return MathProblem(
        question:
            '$n명 중 회장 1명, 부회장 1명을 뽑습니다. '
            '한 사람이 두 역할을 맡을 수 없을 때 경우의 수는?',
        answer: '$ans',
        explanation:
            '【순서 있게】 회장 $n → 부회장 ${n - 1}\n'
            '  $n × ${n - 1} = $ans',
      );
    }
    if (type == 1) {
      final n = 3 + _random.nextInt(4);
      final r = 2 + _random.nextInt(n > 3 ? 3 : (n - 1).clamp(1, 3));
      var ans = 1;
      final steps = <String>[];
      for (var i = 0; i < r; i++) {
        final v = n - i;
        ans *= v;
        steps.add('$v');
      }
      return MathProblem(
        question: '$n개 중 $r개를 차례로(순서 있게) 나열하는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【순서 있게 뽑기】 ${steps.join(' × ')} = $ans',
      );
    }
    if (type == 2) {
      final n = 3 + _random.nextInt(3);
      var ans = 1;
      final steps = <String>[];
      for (var i = 0; i < n; i++) {
        final v = n - i;
        ans *= v;
        steps.add('$v');
      }
      return MathProblem(
        question: '서로 다른 $n개를 한 줄로 모두 나열하는 경우의 수는?',
        answer: '$ans',
        explanation: '【전체 나열】 ${steps.join(' × ')} = $ans',
      );
    }
    if (type == 3) {
      final n = 4 + _random.nextInt(3);
      final ans = n * (n - 1);
      return MathProblem(
        question: '서로 다른 카드 $n장 중 2장을 차례로 뽑는 경우의 수는?',
        answer: '$ans',
        explanation: '【순서 있음】 $n×${n - 1}=$ans',
      );
    }
    if (type == 4) {
      final n = 5 + _random.nextInt(5);
      final ans = n * (n - 1);
      return MathProblem(
        question: '$n명 중 1등과 2등을 뽑는 경우의 수는? (같은 사람이 두 등수 불가)',
        answer: '$ans',
        explanation: '【순서 있게】 $n × ${n - 1} = $ans',
      );
    }
    if (type == 5) {
      final n = 5 + _random.nextInt(5);
      final ans = n * (n - 1) * (n - 2);
      return MathProblem(
        question: '$n명 중 회장·부회장·총무를 한 명씩 뽑는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【순서 있게 3자리】 회장 $n, 부회장 ${n - 1}, 총무 ${n - 2}를 차례로 골라\n'
            '$n × ${n - 1} × ${n - 2} = $ans',
      );
    }
    if (type == 6) {
      final n = 4 + _random.nextInt(4);
      final ans = _factorial(n);
      return MathProblem(
        question: '서로 다른 $n명을 한 줄로 세우는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【한 줄로 세우기】 첫 자리부터 $n, ${n - 1}, …, 1명씩 선택해.\n'
            '$n × ${n - 1} × … × 1 = $ans',
      );
    }
    if (type == 7) {
      final n = 5 + _random.nextInt(3);
      final ans = 2 * _factorial(n - 2);
      return MathProblem(
        question: '서로 다른 $n명 중 A와 B를 양끝에 세우는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【양끝 배치】 A·B가 양끝에 서는 순서는 2가지야.\n'
            '남은 ${n - 2}명은 ${n - 2}×…×1가지라서\n'
            '2 × ${_factorialText(n - 2)} = $ans',
      );
    }
    if (type == 8) {
      final n = 5 + _random.nextInt(3);
      final ans = 2 * _factorial(n - 1);
      return MathProblem(
        question: '서로 다른 $n명 중 A와 B가 이웃하도록 한 줄로 세우는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【이웃 배치】 A·B를 한 덩어리로 보고 AB·BA 두 순서를 세어.\n'
            '덩어리와 나머지를 ${n - 1}개로 보아 ${_factorialText(n - 1)}가지,\n'
            '2 × ${_factorialText(n - 1)} = $ans',
      );
    }
    final n = 5 + _random.nextInt(3);
    final ans = 2 * (n - 2) * _factorial(n - 2);
    return MathProblem(
      question: '서로 다른 $n명 중 A와 B 사이에 정확히 한 명이 오도록 세우는 경우의 수는?',
      answer: '$ans',
      explanation:
          '【사이 배치】 A와 B의 자리를 한 명 간격으로 고르는 방법은 ${n - 2}가지,\n'
          'A·B 순서는 2가지, 나머지는 $_factorialText(n - 2)가지야.\n'
          '2 × ${n - 2} × ${_factorialText(n - 2)} = $ans',
    );
  }

  int _factorial(int n) {
    var result = 1;
    for (var i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  String _factorialText(int n) => List.generate(n, (i) => n - i).join('×');

  // ── 06 순서 없이 뽑기 ─────────────────────────────────────

  MathProblem _unorderedPick() {
    final type = _random.nextInt(6);
    if (type == 0) {
      final n = 5 + _random.nextInt(4);
      final ans = n * (n - 1) ~/ 2;
      return MathProblem(
        question: '$n명 중 대표 2명을 순서 없이 뽑는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【순서 없이】 순서 있게 $n×${n - 1} 후 ÷2\n'
            '  = $ans',
      );
    }
    if (type == 1) {
      final n = 5 + _random.nextInt(3);
      final ord = n * (n - 1) * (n - 2);
      final ans = ord ~/ 6;
      return MathProblem(
        question: '$n명 중 3명을 순서 없이 뽑는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【순서 없이 3명】 순서 있게 $ord 후 ÷6 = $ans',
      );
    }
    if (type == 2) {
      final n = 4 + _random.nextInt(5);
      final ans = n * (n - 1) ~/ 2;
      return MathProblem(
        question: '$n개 팀 중 경기할 두 팀을 고르는 경우의 수는?',
        answer: '$ans',
        explanation: '【순서 없음】 $n×${n - 1}÷2 = $ans',
      );
    }
    if (type == 3) {
      final n = 6 + _random.nextInt(5);
      final ans = n * (n - 1) ~/ 2;
      return MathProblem(
        question: '$n권의 책 중 2권을 골라 선물 세트로 만드는 경우의 수는? (순서 무관)',
        answer: '$ans',
        explanation: '【순서 없이】 $n×${n - 1}÷2 = $ans',
      );
    }
    if (type == 4) {
      final n = 7 + _random.nextInt(5);
      final ordered = n * (n - 1) * (n - 2) * (n - 3);
      final ans = ordered ~/ 24;
      return MathProblem(
        question: '$n명 중 4명을 순서 없이 뽑아 봉사팀을 만드는 경우의 수는?',
        answer: '$ans',
        explanation: '【순서 없이 4명】 $ordered를 순서 중복 24로 나눠 $ans.',
      );
    }
    final n = 7 + _random.nextInt(5);
    final ans = (n - 1) * (n - 2) ~/ 2;
    return MathProblem(
      question: '$n명 중 특정 학생 1명을 포함해 3명을 순서 없이 뽑는 경우의 수는?',
      answer: '$ans',
      explanation:
          '【순서 없이, 특정 학생 포함】 특정 학생은 고정하고 나머지 ${n - 1}명 중 2명을 골라\n'
          '${n - 1}×${n - 2}÷2 = $ans.',
    );
  }

  // ── 07 확률의 뜻 ──────────────────────────────────────────

  MathProblem _probMeaning() {
    final total = 6 + _random.nextInt(15);
    final fav = 1 + _random.nextInt(total);
    final g = _gcd(fav, total);
    final ans = '${fav ~/ g}/${total ~/ g}';
    final type = _random.nextInt(4);
    if (type == 0) {
      return MathProblem(
        question: '전체 경우가 $total가지이고 원하는 경우가 $fav가지일 때 확률은? (분수)',
        answer: ans,
        explanation:
            '【확률의 뜻】 확률 = (원하는 경우)/(전체 경우)\n'
            '  = $fav/$total = $ans',
      );
    }
    if (type == 1) {
      return MathProblem(
        question: '전체 $total가지 중 유리한 경우가 $fav가지이면 확률은?',
        answer: ans,
        explanation: '【확률의 뜻】 $fav/$total = $ans',
      );
    }
    if (type == 2) {
      return MathProblem(
        question:
            '어떤 사건의 확률이 $ans입니다. 알맞은 설명은?\n'
            '1. 원하는 경우가 전체의 $ans\n'
            '2. 반드시 일어난다\n'
            '3. 절대 안 일어난다\n'
            '4. 확률을 정할 수 없다',
        answer: '1',
        explanation: '【의미】 확률 $ans 는 대략 그 비율로 일어난다는 뜻입니다.',
      );
    }
    return MathProblem(
      question:
          '확률에 대한 설명으로 옳은 것은?\n'
          '1. 확률은 항상 1보다 크다\n'
          '2. 확률은 0 이상 1 이하이다\n'
          '3. 확률 0은 반드시 일어남을 뜻한다\n'
          '4. 확률 1은 불가능을 뜻한다',
      answer: '2',
      explanation: '【확률의 범위】 0 ≤ 확률 ≤ 1',
    );
  }

  // ── 08 주사위·동전 ────────────────────────────────────────

  MathProblem _diceCoin() {
    final face = 1 + _random.nextInt(6);
    final type = _random.nextInt(16);
    return switch (type) {
      0 => MathProblem(
          question: '주사위 한 개를 던져 $face이(가) 나올 확률은?',
          answer: '1/6',
          explanation: '【주사위】 전체 6, $face은(는) 1가지 → 1/6',
        ),
      1 => MathProblem(
          question: '주사위 한 개를 던져 짝수가 나올 확률은?',
          answer: '1/2',
          explanation: '【주사위】 2,4,6 → 3/6=1/2',
        ),
      2 => MathProblem(
          question: '주사위 한 개를 던져 홀수가 나올 확률은?',
          answer: '1/2',
          explanation: '【주사위】 1,3,5 → 3/6=1/2',
        ),
      3 => MathProblem(
          question: '주사위 한 개를 던져 4 이상이 나올 확률은?',
          answer: '1/2',
          explanation: '【주사위】 4,5,6 → 3/6=1/2',
        ),
      4 => MathProblem(
          question: '주사위 한 개를 던져 3 이하가 나올 확률은?',
          answer: '1/2',
          explanation: '【주사위】 1,2,3 → 3/6=1/2',
        ),
      5 => MathProblem(
          question: '공정한 동전을 한 번 던져 앞면이 나올 확률은?',
          answer: '1/2',
          explanation: '【동전】 앞·뒤 2가지 중 1 → 1/2',
        ),
      6 => MathProblem(
          question: '동전을 두 번 던져 모두 앞면이 나올 확률은?',
          answer: '1/4',
          explanation: '【동전 두 번】 전체 4 중 앞앞 1 → 1/4',
        ),
      7 => MathProblem(
          question: '주사위 한 개를 던져 5 이상이 나올 확률은?',
          answer: '1/3',
          explanation: '【주사위】 5,6 → 2/6=1/3',
        ),
      8 => MathProblem(
          question: '동전을 두 번 던져 앞면이 한 번만 나올 확률은?',
          answer: '1/2',
          explanation: '【동전 두 번】 앞뒤·뒤앞 → 2/4=1/2',
        ),
      9 => MathProblem(
          question: '주사위 한 개를 던져 2 이하가 나올 확률은?',
          answer: '1/3',
          explanation: '【주사위】 1,2 → 2/6=1/3',
        ),
      10 => MathProblem(
          question: '동전을 두 번 던져 적어도 한 번 앞면이 나올 확률은?',
          answer: '3/4',
          explanation:
              '【동전 두 번】 전체 4 중 뒤뒤만 제외 → 3/4\n'
              '(또는 1 − 1/4 = 3/4, 여사건)',
        ),
      11 => MathProblem(
          question: '공정한 동전을 세 번 던질 때 앞면이 정확히 두 번 나올 확률은?',
          answer: '3/8',
          explanation:
              '【동전 세 번】 앞앞뒤, 앞뒤앞, 뒤앞앞 3가지 / 전체 8가지 → 3/8',
        ),
      12 => MathProblem(
          question: '공정한 동전을 세 번 던질 때 적어도 한 번 앞면이 나올 확률은?',
          answer: '7/8',
          explanation: '【동전 세 번·여사건】 모두 뒤는 1/8이므로 1−1/8=7/8',
        ),
      13 => MathProblem(
          question: '공정한 동전을 세 번 던질 때 앞면이 정확히 한 번 나올 확률은?',
          answer: '3/8',
          explanation:
              '【동전 세 번】 앞뒤뒤, 뒤앞뒤, 뒤뒤앞 3가지 / 전체 8가지 → 3/8',
        ),
      14 => (() {
          final threshold = 2 + _random.nextInt(4);
          final good = 6 - threshold;
          final g = _gcd(good, 6);
          return MathProblem(
            question: '주사위 한 개를 던져 $threshold보다 큰 눈이 나올 확률은?',
            answer: '${good ~/ g}/${6 ~/ g}',
            explanation:
                '【주사위】 $threshold보다 큰 눈은 ${threshold + 1}, …, 6으로 $good가지.\n'
                '$good/6=${good ~/ g}/${6 ~/ g}',
          );
        })(),
      15 => MathProblem(
          question: '주사위 한 개를 던져 $face이 나오지 않을 확률은?',
          answer: '5/6',
          explanation: '【주사위·여사건】 $face이 나올 확률은 1/6이므로 1−1/6=5/6',
        ),
      _ => MathProblem(
          question: '주사위 한 개를 던져 소수 눈(2,3,5)이 나올 확률은?',
          answer: '1/2',
          explanation: '【주사위】 2,3,5 → 3/6=1/2',
        ),
    };
  }

  // ── 09 카드·구슬 ──────────────────────────────────────────

  MathProblem _cardsMarbles() {
    final red = 2 + _random.nextInt(5);
    final blue = 2 + _random.nextInt(6);
    final total = red + blue;
    final type = _random.nextInt(5);
    if (type == 0) {
      final g = _gcd(red, total);
      return MathProblem(
        question: '빨간 공 $red개, 파란 공 $blue개가 있습니다. 빨간 공을 뽑을 확률은?',
        answer: '${red ~/ g}/${total ~/ g}',
        explanation: '【구슬】 $red/$total = ${red ~/ g}/${total ~/ g}',
      );
    }
    if (type == 1) {
      final g = _gcd(blue, total);
      return MathProblem(
        question: '흰 공 $red개, 검은 공 $blue개 중 검은 공을 뽑을 확률은?',
        answer: '${blue ~/ g}/${total ~/ g}',
        explanation: '【구슬】 $blue/$total = ${blue ~/ g}/${total ~/ g}',
      );
    }
    if (type == 2) {
      final y = 1 + _random.nextInt(4);
      final t2 = red + blue + y;
      final g = _gcd(y, t2);
      return MathProblem(
        question: '빨강 $red, 파랑 $blue, 노랑 $y개 중 노랑을 뽑을 확률은?',
        answer: '${y ~/ g}/${t2 ~/ g}',
        explanation: '【구슬】 전체 $t2 중 노랑 $y → ${y ~/ g}/${t2 ~/ g}',
      );
    }
    if (type == 3) {
      final hearts = 2 + _random.nextInt(4);
      final others = 4 + _random.nextInt(6);
      final t = hearts + others;
      final g = _gcd(hearts, t);
      return MathProblem(
        question: '카드 $t장 중 하트가 $hearts장입니다. 하트를 뽑을 확률은?',
        answer: '${hearts ~/ g}/${t ~/ g}',
        explanation: '【카드】 $hearts/$t = ${hearts ~/ g}/${t ~/ g}',
      );
    }
    // type 4: 또는 (배반 색) — 두 색만 있으면 확률 1
    return MathProblem(
      question: '빨간 공 $red개, 파란 공 $blue개 중 빨간 공 또는 파란 공을 뽑을 확률은?',
      answer: '1',
      explanation:
          '【구슬】 전체 $total개가 빨강 또는 파랑뿐이면 확률 1\n'
          '(또는 $red/$total + $blue/$total = 1)',
    );
  }

  // ── 10 여사건 ─────────────────────────────────────────────

  MathProblem _complement() {
    final type = _random.nextInt(6);
    if (type == 0) {
      final den = 3 + _random.nextInt(6);
      final n = 1 + _random.nextInt(den - 1);
      final g = _gcd(n, den);
      final ng = n ~/ g;
      final dg = den ~/ g;
      final cNum = dg - ng;
      final cg = _gcd(cNum, dg);
      return MathProblem(
        question: '어떤 일이 일어날 확률이 $ng/$dg일 때, 일어나지 않을 확률은?',
        answer: '${cNum ~/ cg}/${dg ~/ cg}',
        explanation: '【여사건】 1 − $ng/$dg = ${cNum ~/ cg}/${dg ~/ cg}',
      );
    }
    if (type == 1) {
      return MathProblem(
        question: '비가 올 확률이 1/4이면 비가 오지 않을 확률은?',
        answer: '3/4',
        explanation: '【여사건】 1 − 1/4 = 3/4',
      );
    }
    if (type == 2) {
      return MathProblem(
        question: '성공 확률이 2/3이면 실패 확률은?',
        answer: '1/3',
        explanation: '【여사건】 1 − 2/3 = 1/3',
      );
    }
    if (type == 3) {
      final total = 10 + _random.nextInt(11);
      final notA = 2 + _random.nextInt(total ~/ 2);
      final a = total - notA;
      final g = _gcd(a, total);
      return MathProblem(
        question:
            '전체 $total가지 중 사건 A가 일어나지 않는 경우가 $notA가지일 때 '
            'A가 일어날 확률은?',
        answer: '${a ~/ g}/${total ~/ g}',
        explanation:
            '【여사건】 A 경우 = $total−$notA=$a → $a/$total = ${a ~/ g}/${total ~/ g}',
      );
    }
    if (type == 4) {
      return MathProblem(
        question: '주사위 한 개에서 6이 나오지 않을 확률은?',
        answer: '5/6',
        explanation: '【여사건】 1 − 1/6 = 5/6',
      );
    }
    // type 5: 적어도 한 번 (동전)
    return MathProblem(
      question: '동전을 두 번 던져 모두 뒷면이 아닐 확률(적어도 한 번 앞)은?',
      answer: '3/4',
      explanation:
          '【여사건 응용】 “모두 뒤”의 반대 = 적어도 한 번 앞\n'
          '모두 뒤 확률 1/4 → 1 − 1/4 = 3/4',
    );
  }

  // ── 11 확률의 합 (배반) ────────────────────────────────────

  MathProblem _probUnion() {
    final type = _random.nextInt(6);
    if (type == 0) {
      return MathProblem(
        question: '주사위 한 개에서 2 또는 4가 나올 확률은?',
        answer: '1/3',
        explanation: '【배반 합】 2가지/6 = 1/3',
      );
    }
    if (type == 1) {
      return MathProblem(
        question: '주사위 한 개에서 홀수 또는 6이 나올 확률은?',
        answer: '2/3',
        explanation: '【배반 합】 1,3,5,6 → 4/6=2/3',
      );
    }
    if (type == 2) {
      final total = 8 + _random.nextInt(5);
      final a = 2 + _random.nextInt(3);
      final b = 2 + _random.nextInt(3);
      if (a + b > total) {
        return MathProblem(
          question: '1~10 카드 중 짝수 또는 5를 뽑을 확률은?',
          answer: '3/5',
          explanation: '【배반 합】 짝수5 + 5 → 6/10=3/5',
        );
      }
      final g = _gcd(a + b, total);
      return MathProblem(
        question:
            '전체 $total가지에서 서로 겹치지 않는 사건 A가 $a가지, '
            'B가 $b가지일 때 A 또는 B의 확률은?',
        answer: '${(a + b) ~/ g}/${total ~/ g}',
        explanation:
            '【배반 합】 ($a+$b)/$total = ${(a + b) ~/ g}/${total ~/ g}',
      );
    }
    if (type == 3) {
      return MathProblem(
        question: '1~10 카드 중 짝수 또는 5를 뽑을 확률은?',
        answer: '3/5',
        explanation: '【배반 합】 6/10=3/5',
      );
    }
    if (type == 4) {
      return MathProblem(
        question: '주사위 한 개에서 1 또는 짝수가 나올 확률은?',
        answer: '2/3',
        explanation: '【배반 합】 1,2,4,6 → 4/6=2/3',
      );
    }
    return MathProblem(
      question: '동전을 한 번 던져 앞면 또는 뒷면이 나올 확률은?',
      answer: '1',
      explanation: '【배반 합】 1/2+1/2=1',
    );
  }

  // ── 12 실생활 판단 ────────────────────────────────────────

  MathProblem _realWorldJudge() {
    final type = _random.nextInt(16);
    return switch (type) {
      0 => MathProblem(
          question:
              '상자에 빨간 공 1개와 파란 공 9개가 있습니다. 더 일어나기 쉬운 일은?\n'
              '(답: 번호만 1~4)\n'
              '1. 빨간 공 뽑기\n'
              '2. 파란 공 뽑기\n'
              '3. 둘이 같다\n'
              '4. 알 수 없다',
          answer: '2',
          explanation: '【비교】 1/10 < 9/10 → 파란 공 뽑기가 더 쉬움',
        ),
      1 => MathProblem(
          question:
              '확률이 0인 사건은?\n'
              '(답: 번호만 1~4)\n'
              '1. 동전 앞면\n'
              '2. 주사위 6\n'
              '3. 주사위 8\n'
              '4. 카드에서 하트',
          answer: '3',
          explanation: '【불가능】 주사위 8은 없음 → 확률 0',
        ),
      2 => MathProblem(
          question:
              '공정한 동전을 던질 때 알맞은 설명은?\n'
              '(답: 번호만 1~4)\n'
              '1. 앞면과 뒷면의 확률이 같다\n'
              '2. 앞면이 항상 나온다\n'
              '3. 뒷면이 더 잘 나온다\n'
              '4. 확률을 정할 수 없다',
          answer: '1',
          explanation: '【공정】 앞=뒤=1/2',
        ),
      3 => MathProblem(
          question: 'A의 확률이 3/16, B의 확률이 8/16입니다. 더 가능성이 큰 것은? (A 또는 B)',
          answer: 'B',
          explanation: '【비교】 8>3 → B',
        ),
      4 => MathProblem(
          question:
              '확률이 1에 가까운 사건일수록?\n'
              '(답: 번호만 1~4)\n'
              '1. 거의 일어나지 않는다\n'
              '2. 거의 확실하게 일어난다\n'
              '3. 절반 정도 일어난다\n'
              '4. 의미 없다',
          answer: '2',
          explanation: '【직관】 1에 가까움 → 거의 확실',
        ),
      5 => MathProblem(
          question:
              '흰 공 4개, 검은 공 1개가 있을 때 더 일어나기 쉬운 일은?\n'
              '(답: 번호만 1~4)\n'
              '1. 흰 공 뽑기\n'
              '2. 검은 공 뽑기\n'
              '3. 둘이 같다\n'
              '4. 알 수 없다',
          answer: '1',
          explanation: '【비교】 4/5 > 1/5',
        ),
      6 => MathProblem(
          question:
              '확률이 1인 사건에 가장 가까운 설명은?\n'
              '(답: 번호만 1~4)\n'
              '1. 절대 안 일어난다\n'
              '2. 반드시 일어난다\n'
              '3. 반반이다\n'
              '4. 알 수 없다',
          answer: '2',
          explanation: '【확실】 확률 1 = 반드시',
        ),
      7 => MathProblem(
          question: '확률이 1/5와 3/10 중 더 큰 것은?',
          answer: '3/10',
          explanation: '【비교】 1/5=2/10 < 3/10',
        ),
      8 => MathProblem(
          question:
              '공정한 주사위에 대한 설명으로 옳은 것은?\n'
              '(답: 번호만 1~4)\n'
              '1. 6이 가장 잘 나온다\n'
              '2. 각 눈의 확률이 같다\n'
              '3. 짝수만 나온다\n'
              '4. 확률을 정할 수 없다',
          answer: '2',
          explanation: '【공정】 각 눈 1/6',
        ),
      9 => MathProblem(
          question:
              '어떤 사건의 확률로 올 수 없는 것은?\n'
              '(답: 번호만 1~4)\n'
              '1. 0\n'
              '2. 1/2\n'
              '3. 1\n'
              '4. 5/4',
          answer: '4',
          explanation: '【범위】 확률은 0 이상 1 이하. 5/4>1 불가',
        ),
      10 => MathProblem(
          question:
              '확률 1/10에 가장 가까운 말은?\n'
              '(답: 번호만 1~4)\n'
              '1. 매우 잘 일어난다\n'
              '2. 일어날 가능성이 작다\n'
              '3. 반드시 일어난다\n'
              '4. 반반이다',
          answer: '2',
          explanation: '【직관】 1/10은 작은 확률',
        ),
      11 => (() {
          final red = 1 + _random.nextInt(5);
          final blue = 2 + _random.nextInt(8);
          final answer = red > blue ? 1 : (red < blue ? 2 : 3);
          return MathProblem(
            question:
                '상자에 빨간 공 $red개와 파란 공 $blue개가 있어. 더 뽑기 쉬운 색은?\n'
                '1. 빨강  2. 파랑  3. 같아  4. 알 수 없어',
            answer: '$answer',
            explanation:
                '【비교】 전체는 ${red + blue}개이고 빨강은 $red개, 파랑은 $blue개야. '
                '분모가 같으니 개수가 더 큰 색의 확률이 더 커.',
          );
        })(),
      12 => (() {
          final denominator = 4 + _random.nextInt(7);
          final numerator = 1 + _random.nextInt(denominator);
          final g = _gcd(numerator, denominator);
          final value = '${numerator ~/ g}/${denominator ~/ g}';
          return MathProblem(
            question:
                '확률이 $value인 사건에 대한 설명으로 옳은 것은?\n'
                '1. 항상 일어나  2. 절대 안 일어나  3. 일정한 비율로 일어날 수 있어  4. 확률을 정할 수 없어',
            answer: '3',
            explanation: '【확률의 뜻】 $value는 원하는 경우와 전체 경우의 비라서 그 비율로 일어날 수 있다는 뜻이야.',
          );
        })(),
      13 => (() {
          final a = 1 + _random.nextInt(5);
          final b = 2 + _random.nextInt(6);
          final c = 1 + _random.nextInt(5);
          final d = 2 + _random.nextInt(6);
          final left = a * d;
          final right = c * b;
          final answer = left > right ? 'A' : (left < right ? 'B' : '같다');
          return MathProblem(
            question: 'A의 확률은 $a/$b, B의 확률은 $c/$d야. 더 큰 확률은? (A, B, 같다 중 하나)',
            answer: answer,
            explanation:
                '【비교】 $a/$b와 $c/$d를 교차 곱하면 $left와 $right를 비교할 수 있어. 정답은 $answer야.',
          );
        })(),
      14 => MathProblem(
          question:
              '공정한 주사위에서 짝수가 나올 확률과 홀수가 나올 확률을 비교한 설명으로 옳은 것은?\n'
              '1. 짝수가 더 커  2. 홀수가 더 커  3. 같아  4. 알 수 없어',
          answer: '3',
          explanation: '【공정】 짝수 2,4,6과 홀수 1,3,5가 각각 3개라서 둘 다 3/6=1/2야.',
        ),
      15 => (() {
          final percentage = 10 + _random.nextInt(9) * 10;
          return MathProblem(
            question: '일기예보에서 비가 올 확률을 $percentage%라고 했어. 가장 알맞은 해석은?',
            answer: '2',
            explanation: '【실생활 해석】 같은 조건의 날이 많이 반복되면 약 $percentage% 정도 비가 올 수 있다는 뜻이야.',
          );
        })(),
      _ => MathProblem(
          question:
              '확률이 0에 가까운 사건일수록?\n'
              '(답: 번호만 1~4)\n'
              '1. 거의 확실하게 일어난다\n'
              '2. 거의 일어나지 않는다\n'
              '3. 반드시 일어난다\n'
              '4. 반반이다',
          answer: '2',
          explanation: '【직관】 0에 가까울수록 드묾',
        ),
    };
  }

  // ── 13 합·곱 혼합 경우의 수 ────────────────────────────────

  MathProblem _mixedSumProduct() {
    final type = _random.nextInt(10);
    if (type == 0) {
      // (버스 a × b) + (지하철 c × d) 형태 — 경로 합
      final ab = 2 + _random.nextInt(3);
      final bc = 2 + _random.nextInt(3);
      final ad = 2 + _random.nextInt(3);
      final dc = 2 + _random.nextInt(3);
      final path1 = ab * bc;
      final path2 = ad * dc;
      final ans = path1 + path2;
      return MathProblem(
        question:
            'A에서 C로 가는 방법: '
            'A→B $ab가지·B→C $bc가지, 또는 '
            'A→D $ad가지·D→C $dc가지. 전체 경우의 수는?',
        answer: '$ans',
        explanation:
            '【합·곱 혼합】 경로1: $ab×$bc=$path1 (곱)\n'
            '경로2: $ad×$dc=$path2 (곱)\n'
            '둘 중 하나: $path1+$path2=$ans (합)',
      );
    }
    if (type == 1) {
      final tops = 2 + _random.nextInt(3);
      final pants = 2 + _random.nextInt(3);
      final skirts = 2 + _random.nextInt(3);
      final ans = tops * (pants + skirts);
      return MathProblem(
        question:
            '상의 $tops벌, 바지 $pants벌, 치마 $skirts벌이 있습니다. '
            '상의 하나와 (바지 또는 치마) 하나를 골라 입는 경우의 수는?',
        answer: '$ans',
        explanation:
            '【합·곱 혼합】 하의 선택: $pants+$skirts=${pants + skirts} (합)\n'
            '상의와 짝: $tops×${pants + skirts}=$ans (곱)\n'
            '(또는 상의×바지 + 상의×치마)',
      );
    }
    if (type == 2) {
      final bus = 2 + _random.nextInt(3);
      final sub = 2 + _random.nextInt(3);
      final walk = 1 + _random.nextInt(2);
      final ans = bus + sub + walk;
      return MathProblem(
        question:
            '등교: 버스 $bus노선 또는 지하철 $sub노선 또는 도보 $walk가지 중 '
            '하나만 고르는 경우의 수는?',
        answer: '$ans',
        explanation: '【합의 법칙 확장】 $bus+$sub+$walk=$ans (모두 택일)',
      );
    }
    if (type == 3) {
      final a = 2 + _random.nextInt(3);
      final b = 2 + _random.nextInt(3);
      final c = 2 + _random.nextInt(3);
      final snack = a * b;
      final ans = snack + c;
      return MathProblem(
        question:
            '간식: 빵 $a가지와 음료 $b가지를 하나씩 고르거나, '
            '과일 $c가지만 고릅니다. 경우의 수는?',
        answer: '$ans',
        explanation:
            '【합·곱 혼합】 빵·음료 세트: $a×$b=$snack\n'
            '또는 과일: $c\n'
            '전체: $snack+$c=$ans',
      );
    }
    if (type == 4) {
      final m = 3 + _random.nextInt(3);
      final f = 3 + _random.nextInt(3);
      // 남 중 1명 또는 여 중 1명 — 단순 합 (복습)
      final ans = m + f;
      return MathProblem(
        question:
            '남학생 $m명, 여학생 $f명 중 대표 1명을 뽑을 때 '
            '(남 또는 여 구분 없이 한 명) 경우의 수는?',
        answer: '$ans',
        explanation: '【합의 법칙】 $m+$f=$ans',
      );
    }
    if (type == 5) {
      // 암호 형태 혼합
      final digit = 2 + _random.nextInt(3);
      final letter = 3 + _random.nextInt(3);
      final pureDigit = digit * digit;
      final mixed = letter * digit;
      final ans = pureDigit + mixed;
      return MathProblem(
        question:
            '비밀번호: (숫자 $digit가지 중 2개 차례로) 또는 '
            '(문자 $letter가지 중 1개 후 숫자 $digit가지 중 1개). '
            '경우의 수는? (중복 허용 가정: 각 단계에서 선택 개수가 그대로)',
        answer: '$ans',
        explanation:
            '【합·곱 혼합】 숫자만: $digit×$digit=$pureDigit\n'
            '문자+숫자: $letter×$digit=$mixed\n'
            '또는: $pureDigit+$mixed=$ans',
      );
    }
    if (type == 6) {
      final regions = 3 + _random.nextInt(2);
      const colors = 3;
      var ans = colors;
      final factors = <String>['$colors'];
      for (var i = 1; i < regions; i++) {
        ans *= colors - 1;
        factors.add('${colors - 1}');
      }
      return MathProblem(
        question:
            '한 줄로 이어진 $regions개 영역을 $colors가지 색으로 칠할 때, '
            '이웃한 영역은 다른 색이 되도록 칠하는 방법의 수는?',
        answer: '$ans',
        explanation:
            '【영역 색칠】 첫 영역은 $colors가지, 그다음 영역부터는 앞과 다른 '
            '${colors - 1}가지씩이야.\n'
            '${factors.join(' × ')} = $ans',
      );
    }
    if (type == 7) {
      final target = 1000 + _random.nextInt(4) * 500;
      final ways = _coinPaymentWays(target);
      return MathProblem(
        question:
            '100원, 500원, 1000원짜리 동전만 사용해서 정확히 $target원을 '
            '지불하는 방법의 수는? (동전의 순서는 세지 않아)',
        answer: '$ways',
        explanation:
            '【지불 방법】 100원 동전 수를 정한 뒤 500원·1000원 동전 수를 '
            '차례로 정해 금액이 $target원이 되는 경우만 세어.\n'
            '서로 다른 동전 개수 조합은 $ways가지야.',
      );
    }
    final hundreds = 2 + _random.nextInt(3);
    final fiveHundreds = 1 + _random.nextInt(3);
    final ans = (hundreds + 1) * (fiveHundreds + 1) - 1;
    return MathProblem(
      question:
          '100원짜리 동전 $hundreds개와 500원짜리 동전 $fiveHundreds개로 '
          '0원을 제외하고 만들 수 있는 서로 다른 금액의 수는?',
      answer: '$ans',
      explanation:
          '【지불 가능한 금액】 100원 동전은 0~$hundreds개, 500원 동전은 '
          '0~$fiveHundreds개를 고를 수 있어.\n'
          '가능한 선택은 ($hundreds + 1)×($fiveHundreds + 1)가지이고, '
          '0원 한 가지를 빼면 $ans가지야.',
    );
  }

  int _coinPaymentWays(int target) {
    var ways = 0;
    for (var thousand = 0; thousand * 1000 <= target; thousand++) {
      for (var fiveHundred = 0;
          thousand * 1000 + fiveHundred * 500 <= target;
          fiveHundred++) {
        final rest = target - thousand * 1000 - fiveHundred * 500;
        if (rest % 100 == 0) ways++;
      }
    }
    return ways;
  }

  // ── 14 복합 실험·두 주사위 ────────────────────────────────

  MathProblem _compoundExperiment() {
    final type = _random.nextInt(14);
    if (type == 0) {
      return MathProblem(
        question: '주사위 두 개를 동시에 던질 때 전체 경우의 수는?',
        answer: '36',
        explanation: '【두 주사위】 6 × 6 = 36 (곱의 법칙·표)',
      );
    }
    if (type == 1) {
      return MathProblem(
        question: '주사위 두 개를 던져 나온 눈의 합이 2가 될 확률은?',
        answer: '1/36',
        explanation:
            '【두 주사위】 합 2: (1,1) 1가지 / 36\n'
            '확률 = 1/36',
      );
    }
    if (type == 2) {
      return MathProblem(
        question: '주사위 두 개를 던져 나온 눈의 합이 7이 될 확률은?',
        answer: '1/6',
        explanation:
            '【두 주사위】 합 7: (1,6)(2,5)(3,4)(4,3)(5,2)(6,1) → 6가지\n'
            '6/36 = 1/6',
      );
    }
    if (type == 3) {
      return MathProblem(
        question: '주사위 두 개를 던져 나온 눈의 합이 12가 될 확률은?',
        answer: '1/36',
        explanation: '【두 주사위】 (6,6) 1가지 / 36 = 1/36',
      );
    }
    if (type == 4) {
      return MathProblem(
        question: '주사위 두 개를 던져 두 눈이 같을 확률(더블)은?',
        answer: '1/6',
        explanation:
            '【두 주사위】 (1,1)~(6,6) 6가지 / 36 = 1/6',
      );
    }
    if (type == 5) {
      return MathProblem(
        question: '동전 1개와 주사위 1개를 함께 던져 앞면과 짝수가 동시에 나올 확률은?',
        answer: '1/4',
        explanation:
            '【복합】 전체 2×6=12\n'
            '앞·짝수: 앞×(2,4,6) = 3가지\n'
            '3/12 = 1/4',
      );
    }
    if (type == 6) {
      return MathProblem(
        question: '동전을 두 번 던질 때 앞면이 나오는 횟수가 1회일 확률은?',
        answer: '1/2',
        explanation:
            '【동전 두 번】 전체 4: 앞뒤, 뒤앞 → 2가지\n'
            '2/4 = 1/2',
      );
    }
    if (type == 7) {
      return MathProblem(
        question: '주사위 두 개를 던져 합이 4 이하일 확률은?',
        answer: '1/6',
        explanation:
            '【두 주사위】 합2:(1,1)\n'
            '합3:(1,2)(2,1)\n'
            '합4:(1,3)(2,2)(3,1) → 총 6가지\n'
            '6/36 = 1/6',
      );
    }
    if (type == 8) {
      final target = 3 + _random.nextInt(9);
      final favorable = _twoDiceSumCount(target);
      final g = _gcd(favorable, 36);
      return MathProblem(
        question: '주사위 두 개를 던져 나온 눈의 합이 $target이 될 확률은?',
        answer: '${favorable ~/ g}/${36 ~/ g}',
        explanation:
            '【두 주사위】 합 $target인 순서쌍이 $favorable가지야.\n'
            '$favorable/36=${favorable ~/ g}/${36 ~/ g}',
      );
    }
    if (type == 9) {
      return MathProblem(
        question: '주사위 두 개를 던져 두 눈의 합이 짝수일 확률은?',
        answer: '1/2',
        explanation: '【두 주사위】 홀수+홀수 또는 짝수+짝수라서 9+9=18가지, 18/36=1/2야.',
      );
    }
    if (type == 10) {
      return MathProblem(
        question: '주사위 두 개를 던져 적어도 한 주사위에서 6이 나올 확률은?',
        answer: '11/36',
        explanation: '【두 주사위·여사건】 6이 하나도 안 나오는 경우는 5×5=25가지야. 1−25/36=11/36.',
      );
    }
    if (type == 11) {
      return MathProblem(
        question: '주사위 두 개를 던져 두 눈의 곱이 짝수일 확률은?',
        answer: '3/4',
        explanation: '【두 주사위】 곱이 홀수인 경우는 둘 다 홀수인 3×3=9가지야. 1−9/36=3/4.',
      );
    }
    if (type == 12) {
      return MathProblem(
        question: '주사위 두 개를 던져 두 눈의 차가 1일 확률은?',
        answer: '5/18',
        explanation: '【두 주사위】 (1,2)부터 (5,6)까지 양쪽 순서를 합쳐 10가지야. 10/36=5/18.',
      );
    }
    return MathProblem(
      question: '주사위 두 개를 던져 첫 번째 눈이 두 번째 눈보다 클 확률은?',
      answer: '5/12',
      explanation: '【두 주사위】 두 눈이 다른 경우 30가지 중 큰 쪽이 첫 번째인 15가지야. 15/36=5/12.',
    );
  }

  // ── 15 경우의 수와 확률 종합 응용 ──────────────────────────

  MathProblem _integratedApp() {
    final type = _random.nextInt(8);
    if (type == 0) {
      final tops = 3 + _random.nextInt(3);
      final bottoms = 2 + _random.nextInt(3);
      final total = tops * bottoms;
      // 특정 상의 1벌 고정 → bottoms 가지
      final g = _gcd(bottoms, total);
      return MathProblem(
        question:
            '상의 $tops벌, 하의 $bottoms벌 중 하나씩 고를 때 '
            '특정 상의 한 벌을 고를 확률은?',
        answer: '${bottoms ~/ g}/${total ~/ g}',
        explanation:
            '【경우의 수→확률】 전체 옷차림: $tops×$bottoms=$total\n'
            '특정 상의: 하의 $bottoms가지 → $bottoms/$total = ${bottoms ~/ g}/${total ~/ g}',
      );
    }
    if (type == 1) {
      final n = 5 + _random.nextInt(3);
      final ordered = n * (n - 1);
      // 특정 두 사람이 회장·부회장 (순서 있음 2가지) / ordered
      final fav = 2;
      final g = _gcd(fav, ordered);
      return MathProblem(
        question:
            '$n명 중 회장·부회장을 뽑을 때, '
            '특정 두 사람 A,B가 회장과 부회장을 맡을 확률은? '
            '(A회장B부 또는 B회장A부)',
        answer: '${fav ~/ g}/${ordered ~/ g}',
        explanation:
            '【순서 있게→확률】 전체: $n×${n - 1}=$ordered\n'
            '유리: (A,B), (B,A) → 2\n'
            '2/$ordered = ${fav ~/ g}/${ordered ~/ g}',
      );
    }
    if (type == 2) {
      final red = 2 + _random.nextInt(3);
      final blue = 3 + _random.nextInt(4);
      final total = red + blue;
      final g = _gcd(red, total);
      return MathProblem(
        question:
            '빨간 공 $red, 파란 공 $blue개가 있는 상자에서 '
            '공을 하나 뽑을 때 빨간 공일 확률은?',
        answer: '${red ~/ g}/${total ~/ g}',
        explanation: '【구슬 응용】 $red/$total = ${red ~/ g}/${total ~/ g}',
      );
    }
    if (type == 3) {
      return MathProblem(
        question:
            '주사위 한 개를 던져 짝수가 나오거나, '
            '홀수이면서 3 이하인 눈이 나올 확률은? '
            '(짝수 또는 1·3)',
        answer: '5/6',
        explanation:
            '【배반 합】 짝수 2,4,6 + 홀수 1,3 → 5가지 (겹침 없음)\n'
            '5/6\n'
            '(5만 빠짐)',
      );
    }
    if (type == 4) {
      final a = 2 + _random.nextInt(2);
      final b = 2 + _random.nextInt(2);
      final total = a * b;
      return MathProblem(
        question:
            'A→B $a가지, B→C $b가지일 때 A→C로 가는 '
            '전체 경로 중 특정 한 경로를 고를 확률은? (각 경로 동일 가정)',
        answer: '1/$total',
        explanation:
            '【경로→확률】 전체 경로 $a×$b=$total\n'
            '특정 1경로 확률 = 1/$total',
      );
    }
    if (type == 5) {
      return MathProblem(
        question:
            '동전 2번과 주사위 1개를 던질 때 '
            '모두 앞면이고 주사위가 6이 나올 확률은?',
        answer: '1/24',
        explanation:
            '【복합→확률】 전체: 2×2×6=24\n'
            '모두 앞·6: 1가지 → 1/24',
      );
    }
    if (type == 6) {
      final n = 6 + _random.nextInt(3);
      final pairs = n * (n - 1) ~/ 2;
      // 특정 한 쌍이 뽑힐 확률 1/pairs
      return MathProblem(
        question:
            '$n명 중 대표 2명을 순서 없이 뽑을 때 '
            '특정 두 사람이 함께 뽑힐 확률은?',
        answer: '1/$pairs',
        explanation:
            '【순서 없이→확률】 전체 쌍: $n×${n - 1}÷2=$pairs\n'
            '특정 한 쌍: 1 → 1/$pairs',
      );
    }
    // type 7: 여사건 응용 실생활
    return MathProblem(
      question:
          '어떤 시험에 합격할 확률이 5/6입니다. '
          '불합격할 확률은?',
      answer: '1/6',
      explanation: '【여사건 응용】 1 − 5/6 = 1/6',
    );
  }

  // ── 16 복원·비복원 ────────────────────────────────────────

  MathProblem _withWithoutReplacement() {
    final red = 2 + _random.nextInt(3);
    final blue = 2 + _random.nextInt(3);
    final total = red + blue;
    final type = _random.nextInt(4);

    if (type == 0) {
      // 복원: 연속 빨강
      final g2 = _gcd(red * red, total * total);
      return MathProblem(
        question:
            '빨간 공 $red개, 파란 공 $blue개가 있는 상자에서 '
            '공을 하나 꺼내 색을 확인하고 다시 넣은 뒤(복원) '
            '또 하나 꺼낼 때, 두 번 모두 빨간 공일 확률은?',
        answer: '${red * red ~/ g2}/${total * total ~/ g2}',
        explanation: DualPaneText.encode(
          '복원 → 분모 일정\n'
          'P = ($red/$total)×($red/$total)',
          '다시 넣으므로 두 번째도 전체 $total, 빨강 $red.\n'
          '독립 시행 → 곱의 법칙.\n'
          '→ ${red * red}/${total * total}'
          '${g2 > 1 ? ' = ${red * red ~/ g2}/${total * total ~/ g2}' : ''}',
        ),
      );
    }
    if (type == 1) {
      // 비복원: 연속 빨강
      if (red < 2) {
        return _withWithoutReplacement();
      }
      final num = red * (red - 1);
      final den = total * (total - 1);
      final g = _gcd(num, den);
      return MathProblem(
        question:
            '빨간 공 $red개, 파란 공 $blue개가 있는 상자에서 '
            '공을 하나 꺼내 다시 넣지 않고(비복원) '
            '또 하나 꺼낼 때, 두 번 모두 빨간 공일 확률은?',
        answer: '${num ~/ g}/${den ~/ g}',
        explanation: DualPaneText.encode(
          '비복원 → 분모 감소\n'
          'P = ($red/$total)×(${red - 1}/${total - 1})',
          '첫 빨강 후 상자: 빨강 ${red - 1}, 전체 ${total - 1}.\n'
          '→ $num/$den'
          '${g > 1 ? ' = ${num ~/ g}/${den ~/ g}' : ''}',
        ),
      );
    }
    if (type == 2) {
      // 비복원: 빨강 후 파랑
      final num = red * blue;
      final den = total * (total - 1);
      final g = _gcd(num, den);
      return MathProblem(
        question:
            '빨간 공 $red개, 파란 공 $blue개. 비복원으로 연속 2개 뽑을 때 '
            '첫 번째는 빨강, 두 번째는 파랑일 확률은?',
        answer: '${num ~/ g}/${den ~/ g}',
        explanation: DualPaneText.encode(
          '비복원 순서 지정\n'
          '($red/$total)×($blue/${total - 1})',
          '첫 빨강 후 파랑은 그대로 $blue개, 전체만 ${total - 1}.\n'
          '→ $num/$den'
          '${g > 1 ? ' = ${num ~/ g}/${den ~/ g}' : ''}',
        ),
      );
    }
    // 복원 vs 비복원 비교 판단 (객관식 대신 수치)
    final withR = red * red;
    final withD = total * total;
    final withoutN = red * (red - 1);
    final withoutD = total * (total - 1);
    // ask which is larger for both red - usually with replacement if red/total vs
    return MathProblem(
      question:
          '빨간 $red, 파란 $blue. 「두 번 모두 빨강」확률에서 '
          '복원 추출이 비복원보다 클까, 작을까, 같을까? '
          '(답: 크다 / 작다 / 같다)',
      answer: withR * withoutD > withoutN * withD
          ? '크다'
          : withR * withoutD < withoutN * withD
              ? '작다'
              : '같다',
      explanation: DualPaneText.encode(
        '복원: $red/$total × $red/$total\n'
        '비복원: $red/$total × ${red - 1}/${total - 1}',
        '보통 비복원은 두 번째 분자가 줄어 확률이 작아집니다.\n'
         '복원=$withR/$withD, 비복원=$withoutN/$withoutD',
      ),
    );
  }

  // ── 17 기댓값 기초 ────────────────────────────────────────

  MathProblem _expectedValueBasics() {
    final type = _random.nextInt(4);
    if (type == 0) {
      final win = 50 * (1 + _random.nextInt(4)); // 50,100,150,200
      // fair coin: E = win/2
      final e = win ~/ 2;
      return MathProblem(
        question:
            '동전을 던져 앞면이면 $win원, 뒷면이면 0원을 받습니다. '
            '한 번 할 때의 기댓값(원)은?',
        answer: '$e',
        explanation: DualPaneText.encode(
          'E = Σ(값×확률)\n'
          'E = $win×(1/2) + 0×(1/2)',
          '앞·뒤 확률이 각각 1/2.\n'
          '→ E = $win/2 = $e원\n'
          '기댓값은 “여러 번 반복할 때 평균 수입”에 가깝습니다.',
        ),
      );
    }
    if (type == 1) {
      // die: pay 1 if 6 else 0? or E of face value = 3.5
      return MathProblem(
        question:
            '공정한 주사위 한 개를 던져 나온 눈의 기댓값은? '
            '(답: 기약 분수 또는 소수 한 자리)',
        answer: '7/2',
        explanation: DualPaneText.encode(
          'E = (1+2+3+4+5+6)/6\n'
          '  = 21/6 = 7/2',
          '각 눈이 확률 1/6.\n'
          'E = 1·(1/6)+…+6·(1/6) = (합)/6 = 7/2 = 3.5',
        ),
      );
    }
    if (type == 2) {
      final fee = 10 + 10 * _random.nextInt(3); // 10,20,30
      final prize = fee * (3 + _random.nextInt(3)); // 3~5 times fee
      // P(win)=1/4, lose 0; net = prize - fee on win? simplify: get prize with 1/4 else 0, cost fee always
      // E(net) = prize/4 - fee
      final eNet = prize / 4 - fee;
      final ans = eNet == eNet.roundToDouble()
          ? '${eNet.round()}'
          : eNet.toStringAsFixed(1);
      return MathProblem(
        question:
            '참가비 $fee원인 게임에서 확률 1/4로 $prize원을 받고, '
            '그 외에는 아무것도 받지 못합니다. '
            '한 판의 순이익 기댓값(원)은? (받을 돈 − 참가비 기준, 소수 가능)',
        answer: ans,
        explanation: DualPaneText.encode(
          'E(받을 돈) = $prize×(1/4)\n'
          'E(순이익) = 그것 − $fee',
          'E = ${prize / 4} − $fee = $ans\n'
          '음수면 평균적으로 손해인 게임입니다.',
        ),
      );
    }
    // type 3: discrete 2 outcomes
    final a = 10 * (1 + _random.nextInt(5));
    final b = -10 * (1 + _random.nextInt(3));
    // P(a)=1/3, P(b)=2/3
    final eNum = a * 1 + b * 2;
    final g = _gcd(eNum.abs(), 3);
    final ans = eNum % 3 == 0
        ? '${eNum ~/ 3}'
        : '${eNum ~/ g}/${3 ~/ g}';
    return MathProblem(
      question:
          '어떤 시행에서 결과 A이면 $a원, 결과 B이면 $b원을 얻습니다. '
          'P(A)=1/3, P(B)=2/3일 때 기댓값은?',
      answer: ans,
      explanation: DualPaneText.encode(
        'E = a·P(A) + b·P(B)\n'
        'E = $a·(1/3) + ($b)·(2/3)',
        'E = ($a + ${2 * b})/3 = $eNum/3'
        '${eNum % 3 == 0 ? ' = ${eNum ~/ 3}' : ''}\n'
        '확률 합 1/3+2/3=1 확인!',
      ),
    );
  }

  int _twoDiceSumCount(int target) {
    var count = 0;
    for (var first = 1; first <= 6; first++) {
      for (var second = 1; second <= 6; second++) {
        if (first + second == target) count++;
      }
    }
    return count;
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
}
