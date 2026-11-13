import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// High school Probability - Permutations & Combinations generator
/// Handles H-PE-01~16 and H-CB-01~13 with rich parametric problems + student-friendly explanations.
class HighProbabilityProblemGenerator {
  HighProbabilityProblemGenerator({Random? random})
    : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final problems = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;

    while (problems.length < count && attempts < count * 60) {
      attempts++;
      final p = _generateOne(levelId);
      if (p == null) continue;
      if (seen.contains(p.question)) continue;
      seen.add(p.question);
      problems.add(p);
    }
    return problems;
  }

  MathProblem? _generateOne(String levelId) {
    return switch (levelId) {
      // Permutations
      'H-PE-01' => _basicPermutation(),
      'H-PE-02' => _permutationFormulaApp(),
      'H-PE-03' => _fixedPositionPerm(),
      'H-PE-04' => _alternatingGenderPerm(),
      'H-PE-05' => _personBetweenPerm(),
      'H-PE-06' => _adjacentOrNonAdjacentPerm(),
      'H-PE-07' => _adjacentExclusionPerm(),
      'H-PE-08' => _adjacentSlotPerm(),
      'H-PE-09' => _circularPerm(),
      'H-PE-10' => _repetitionPerm(),
      'H-PE-11' => _identicalObjectsPerm(),
      'H-PE-12' => _liningSeatingApp(),
      'H-PE-13' => _passwordPlateWordApp(),
      'H-PE-14' => _teamLeaderApp(),
      'H-PE-15' => _permProbability(),
      'H-PE-16' => _permProbabilityTwo(),

      // Combinations
      'H-CB-01' => _combVsPermDistinction(),
      'H-CB-02' => _basicCombination(),
      'H-CB-03' => _inclusionExclusionComb(),
      'H-CB-04' => _multiConditionComb(),
      'H-CB-05' => _repetitionCombination(),
      'H-CB-06' => _identicalObjectsComb(),
      'H-CB-07' => _teamCommitteeApp(),
      'H-CB-08' => _lotteryApp(),
      'H-CB-09' => _cardSelectionApp(),
      'H-CB-10' => _groupingDistributionApp(),
      'H-CB-11' => _binomialCoefficient(),
      'H-CB-12' => _combProbability(),
      'H-CB-13' => _combProbabilityComposite(),

      _ => null,
    };
  }

  // ==================== PERMUTATION HELPERS ====================

  MathProblem _basicPermutation() {
    final n = _random.nextInt(6) + 5; // 5~10
    final r = _random.nextInt(n - 2) + 2; // 2 ~ n-1
    final p = _permutation(n, r);

    return MathProblem(
      question: '$n명 중 $r명을 순서대로 선택하는 경우의 수는?',
      answer: '$p',
      explanation:
          '''
【기본 순열 공식】
nPr = n! / (n-r)! = $n × ${n - 1} × ... × ${n - r + 1} = $p

순서가 중요한 선택이므로 순열을 사용해.
''',
    );
  }

  /// Lv2. 공식 응용. Lv1의 "n명 중 r명을 순서대로"와 문장을 달리한다.
  MathProblem _permutationFormulaApp() {
    final n = 5 + _random.nextInt(6); // 5~10
    final r = 2 + _random.nextInt(n - 2); // 2 ~ n-1
    final p = _permutation(n, r);
    final kind = _random.nextInt(3);

    if (kind == 0) {
      return MathProblem(
        question: '${n}P$r의 값은?',
        answer: '$p',
        explanation:
            '${n}P$r = $n×${n - 1}×…×${n - r + 1} = $p\n'
            'nPr은 서로 다른 n개에서 r개를 뽑아 나열하는 수야.',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      return MathProblem(
        question: '$n! / ${n - r}!의 값은?',
        answer: '$p',
        explanation: 'n! / (n−r)! = ${n}P$r = $p',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: '서로 다른 문자 $n개로, 각 문자를 한 번만 써서 만들 수 있는 $r글자 단어의 개수는?',
      answer: '$p',
      explanation: '순서가 있고 같은 문자를 다시 쓰지 않으므로 ${n}P$r = $p야.',
      horizontalLayout: true,
    );
  }

  MathProblem _fixedPositionPerm() {
    final total = _random.nextInt(5) + 6; // 6~10
    final fixed = _random.nextInt(3) + 1; // 1~3 positions fixed
    final remaining = total - fixed;
    final answer = _factorial(remaining);

    return MathProblem(
      question: '$total명 중 특정 $fixed명을 정해진 자리에 배치하고 나머지를 줄 세우는 경우의 수는?',
      answer: '$answer',
      explanation:
          '''
【특정 위치 고정 순열 - 유도 과정】

1. 문제 해석
   - 전체 $total명을 일렬로 세우되, 특정 $fixed명은 "이미 정해진 자리"에 앉혀야 한다.
   - 예: A는 1번, B는 3번 자리에 고정 → 나머지 사람만 배치하면 된다.

2. 왜 특정 사람을 먼저 배치하는가?
   - 조건이 있는 사람은 "자유롭게 배치"하면 안 된다.
   - 먼저 그 사람들을 "지정된 위치에 강제로 넣는다" (이 단계는 1가지 방법뿐).
   - 이렇게 하면 "조건이 없는 나머지 사람들"만 남는다.

3. 나머지 계산
   - 고정된 사람을 빼면 남은 인원 = $total - $fixed = $remaining명
   - 이 $remaining명을 빈 자리에 순서대로 세우는 경우의 수 = $remaining!
   - (왜냐하면 순서가 중요하므로 순열 개념이 그대로 적용된다)

4. 최종 답
   특정 $fixed명 고정(1가지) × 남은 $remaining명 순열($remaining!)
   = $answer

이렇게 "조건 있는 사람을 먼저 처리 → 남은 사람 자유 배치" 순서로 풀면 실수 없이 정확한 답이 나와.
''',
    );
  }

  /// 받침 유무에 따라 조사를 고른다. 예: _j('남자', '이', '가')
  String _j(String w, String withBatchim, String noBatchim) {
    final c = w.codeUnitAt(w.length - 1);
    if (c < 0xAC00 || c > 0xD7A3) return noBatchim;
    return (c - 0xAC00) % 28 == 0 ? noBatchim : withBatchim;
  }

  /// 확률·순열 해설: 적용공식 + 풀이 순서 2단.
  String _pExp(String formula, List<String> steps, String solution) =>
      HighGeometryExplanation.build(
        formula: formula,
        steps: steps,
        solutionSteps: solution,
      );

  MathProblem _alternatingGenderPerm() {
    // 남녀 번갈아 세우기 (고1 대표 조건 순열): 같은 수(×2) / 남이 1명 더 많음(×1)
    const pairs = [('남자', '여자'), ('남학생', '여학생'), ('소년', '소녀')];
    final pr = pairs[_random.nextInt(pairs.length)];
    final equal = _random.nextBool();
    final women = equal ? 3 + _random.nextInt(5) : 2 + _random.nextInt(5);
    final men = equal ? women : women + 1;
    final one = _factorial(men) * _factorial(women);
    final answer = equal ? one * 2 : one;
    final a = pr.$1;
    final b = pr.$2;
    final question = '$a $men명과 $b $women명을 일렬로 세울 때, 남녀가 번갈아 서는 경우의 수는?';

    if (!equal) {
      return MathProblem(
        question: question,
        answer: '$answer',
        explanation: _pExp(
          '번갈아 세우기 = ($a끼리 배열) × ($b끼리 배열)  (많은 쪽부터만 시작)',
          [
            '$a${_j(a, '이', '가')} 1명 더 많으면 양 끝이 모두 $a',
            '$a 자리 $men곳 → $men!, $b 자리 $women곳 → $women!',
            '시작하는 쪽이 하나뿐이라 ×2는 하지 않는다',
          ],
          '$men! × $women! = $answer',
        ),
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: question,
      answer: '$answer',
      explanation: _pExp(
        '번갈아 세우기 = ($a끼리 배열) × ($b끼리 배열) × 2  (시작하는 쪽이 둘 다 가능)',
        [
          '번갈아 서는 패턴은 $a부터, $b부터 두 가지',
          '한 패턴에서 $a $men명 배열 $men!, $b $women명 배열 $women!',
          '두 패턴을 더하므로 ×2',
        ],
        '한 패턴: $men! × $women! = $one\n'
        '두 패턴: $one × 2 = $answer',
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _personBetweenPerm() {
    // n명 일렬, A·B 사이에 C가 오도록 (A…C…B 또는 B…C…A)
    // A,B,C 세 사람의 상대 순서 6가지 중 C가 가운데인 것은 2가지 → n!/3
    const sets = [('A', 'B', 'C'), ('D', 'E', 'F'), ('X', 'Y', 'Z')];
    final s = sets[_random.nextInt(sets.length)];
    final total = 5 + _random.nextInt(6); // 5~10
    final betweenAnswer = _factorial(total) ~/ 3;
    final a = s.$1;
    final b = s.$2;
    final c = s.$3;
    final question = _random.nextBool()
        ? '$total명을 일렬로 세울 때, $a와 $b 사이에 $c가 오도록 하는 경우의 수는?'
        : '$total명을 일렬로 세울 때, $c가 $a와 $b 사이에 서는 경우의 수는?';

    return MathProblem(
      question: question,
      answer: '$betweenAnswer',
      explanation: _pExp(
        '사이에 오는 경우 = n! × (원하는 상대 순서 2가지 ÷ 전체 3! = 6가지)',
        [
          '전체 배치: $total! 가지',
          '$a, $b, $c 세 사람의 상대 순서는 3! = 6가지, 그중 $c가 가운데인 것은 $a$c$b, $b$c$a 2가지',
          '원하는 경우 = $total! × 2/6 = $total!/3',
        ],
        '$total! × 2/6 = $total!/3 = $betweenAnswer',
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _adjacentOrNonAdjacentPerm() {
    final total = 4 + _random.nextInt(7); // 4~10
    final treatAsOne = total - 1;
    final adjacent = _factorial(treatAsOne) * 2; // 한 덩어리 + 내부 자리 바꿈
    final all = _factorial(total);
    final apart = all - adjacent;
    final wantApart = _random.nextBool();
    const names = [
      ('특정 2명', '이', '을'),
      ('A와 B', '가', '를'),
      ('D와 E', '가', '를'),
    ];
    final nm = names[_random.nextInt(names.length)];
    final who = nm.$1;
    final question = wantApart
        ? '$total명 중 $who${nm.$2} 서로 이웃하지 않게 서는 경우의 수는?'
        : '$total명 중 $who${nm.$3} 반드시 나란히 세우는 경우의 수는?';

    if (wantApart) {
      return MathProblem(
        question: question,
        answer: '$apart',
        explanation: _pExp(
          '이웃하지 않는 경우 = 전체 n! − 이웃하는 경우 (n−1)!×2',
          [
            '전체 경우의 수: $total! = $all',
            '이웃하는 경우: $treatAsOne! × 2 = $adjacent',
            '떨어지게 서는 경우 = 전체 − 이웃하는 경우',
          ],
          '$all − $adjacent = $apart',
        ),
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: question,
      answer: '$adjacent',
      explanation: _pExp(
        '이웃하는 경우 = (n−1)! × 2  (두 사람을 한 덩어리로 묶고 자리 바꿈)',
        [
          '두 사람을 한 덩어리로 묶으면 $total명이 $treatAsOne개 단위로 줄어든다',
          '$treatAsOne개 단위를 세우는 경우 $treatAsOne!',
          '덩어리 안에서 두 사람의 자리 바꿈 ×2',
        ],
        '$treatAsOne! × 2 = $adjacent\n'
        '(참고: 이웃하지 않는 경우는 $all − $adjacent = $apart)',
      ),
      horizontalLayout: true,
    );
  }

  /// Lv7. 인접 + 맨 앞 배제, 또는 인접 + 다른 쌍의 비인접.
  MathProblem _adjacentExclusionPerm() {
    final n = 6 + _random.nextInt(6); // 6~11
    final kind = _random.nextInt(4);
    if (kind == 2) {
      // A·B 비인접 + C 맨 앞 배제:  n! − 2(n−1)! − [(n−1)! − 2(n−2)!]
      final nonAdj = _factorial(n) - 2 * _factorial(n - 1);
      final cFirst = _factorial(n - 1) - 2 * _factorial(n - 2);
      final answer = nonAdj - cFirst;
      return MathProblem(
        question: '$n명 중 A와 B는 서로 이웃하지 않고, C는 맨 앞에 서지 않게 일렬로 세우는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A, B가 이웃하지 않는 경우 = 전체 − 이웃하는 경우 = $n! − 2×(${n - 1})! = $nonAdj가지야.\n'
            '그중 C가 맨 앞인 경우는 C를 고정하고 남은 ${n - 1}명이 A, B가 떨어지게 서는 경우라 '
            '(${n - 1})! − 2×(${n - 2})! = $cFirst가지야.\n'
            '빼면 $nonAdj − $cFirst = $answer가지야.',
        horizontalLayout: true,
      );
    }
    if (kind == 3) {
      // A·B·C 연달아(순서 무관) + D 맨 앞 배제:  6[(n−2)! − (n−3)!]
      final block = 6 * _factorial(n - 2);
      final dFirst = 6 * _factorial(n - 3);
      final answer = block - dFirst;
      return MathProblem(
        question: '$n명 중 A, B, C 세 명은 연달아 서고, D는 맨 앞에 서지 않게 일렬로 세우는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A, B, C를 한 덩어리로 보면 (${n - 2})!가지이고, 덩어리 안에서 3!가지라 '
            '(${n - 2})!×3! = $block가지야.\n'
            '그중 D가 맨 앞인 경우는 D를 고정하고 나머지 덩어리를 배열하므로 '
            '(${n - 3})!×3! = $dFirst가지야.\n'
            '빼면 $block − $dFirst = $answer가지야.',
        horizontalLayout: true,
      );
    }
    final separate = kind == 1;
    if (!separate) {
      final answer = 2 * _factorial(n - 1) - 2 * _factorial(n - 2);
      return MathProblem(
        question: '$n명 중 A와 B는 반드시 나란히 세우되, C는 맨 앞에 서지 않게 하는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A, B를 한 덩어리로 보면 (${n - 1})!×2 = ${2 * _factorial(n - 1)}가지야.\n'
            '그중 C를 맨 앞에 고정하면, 남은 ${n - 1}명에서 A, B가 나란히 서는 경우라 '
            '(${n - 2})!×2 = ${2 * _factorial(n - 2)}가지야.\n'
            '빼면 $answer가지야.',
        horizontalLayout: true,
      );
    }
    final answer = 2 * _factorial(n - 1) - 4 * _factorial(n - 2);
    return MathProblem(
      question: '$n명 중 A와 B는 나란히, C와 D는 서로 떨어지게 세우는 경우의 수는?',
      answer: '$answer',
      explanation:
          'A, B가 나란히 서는 경우는 (${n - 1})!×2 = ${2 * _factorial(n - 1)}가지야.\n'
          '여기서 C, D까지 나란히면 덩어리가 두 개라 '
          '(${n - 2})!×4 = ${4 * _factorial(n - 2)}가지야.\n'
          'C, D가 떨어진 경우만 남기면 $answer가지야.',
      horizontalLayout: true,
    );
  }

  /// Lv8. 인접한 뒤, 끝 자리 또는 맨 앞 두 칸을 빼는 슬롯 배제.
  MathProblem _adjacentSlotPerm() {
    final n = 6 + _random.nextInt(6); // 6~11
    final kind = _random.nextInt(4);
    if (kind == 2) {
      // A·B 나란히 + 덩어리가 양 끝 자리를 쓰지 않음: 2(n−3)(n−2)!
      final answer = 2 * (n - 3) * _factorial(n - 2);
      return MathProblem(
        question: '$n명을 일렬로 세울 때, A와 B는 나란히 서되 두 사람 모두 맨 앞과 맨 뒤 자리에 서지 않는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A, B가 차지하는 이웃한 두 칸은 (1,2), (2,3), …, (${n - 1},$n)의 ${n - 1}가지야.\n'
            '맨 앞 칸을 쓰는 (1,2)와 맨 뒤 칸을 쓰는 (${n - 1},$n)을 빼면 ${n - 3}가지가 남아.\n'
            '각 경우마다 A, B의 순서 2가지, 나머지 ${n - 2}명의 배열 (${n - 2})!가지라 '
            '${n - 3}×2×(${n - 2})! = $answer가지야.',
        horizontalLayout: true,
      );
    }
    if (kind == 3) {
      // A·B·C 연달아 + 덩어리가 맨 앞 세 칸을 쓰지 않음: 6(n−3)(n−3)!
      final answer = 6 * (n - 3) * _factorial(n - 3);
      return MathProblem(
        question: '$n명을 일렬로 세울 때, A, B, C 세 명은 연달아 서되 그 셋이 맨 앞 세 칸을 차지하지 않는 경우의 수는?',
        answer: '$answer',
        explanation:
            '세 명이 연달아 서는 경우는 덩어리 (${n - 2})!가지, 덩어리 안 순서 3!가지라 '
            '(${n - 2})!×3! = ${6 * _factorial(n - 2)}가지야.\n'
            '그 덩어리가 맨 앞 세 칸인 경우는 나머지 ${n - 3}명의 배열과 내부 순서라 '
            '(${n - 3})!×3! = ${6 * _factorial(n - 3)}가지야.\n'
            '빼면 ${6 * _factorial(n - 2)} − ${6 * _factorial(n - 3)} = $answer가지야.',
        horizontalLayout: true,
      );
    }
    final bothEnds = kind == 1;
    if (bothEnds) {
      final answer = 2 * _factorial(n - 1) - 4 * _factorial(n - 2);
      return MathProblem(
        question: '$n명을 일렬로 세울 때, A와 B는 나란히 서고 C는 맨 앞과 맨 뒤에 모두 서지 않는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A, B가 나란히 서는 경우는 (${n - 1})!×2 = ${2 * _factorial(n - 1)}가지야.\n'
            'C가 맨 앞인 경우와 맨 뒤인 경우는 각각 (${n - 2})!×2이고, 한 사람이 양 끝에 동시에 설 수 없으니 '
            '${4 * _factorial(n - 2)}가지를 빼.\n'
            '답은 $answer가지야.',
        horizontalLayout: true,
      );
    }
    final answer = 2 * _factorial(n - 1) - 2 * _factorial(n - 2);
    return MathProblem(
      question: '$n명을 일렬로 세울 때, A와 B는 나란히 서되 그 둘이 맨 앞 두 칸을 차지하지 않는 경우의 수는?',
      answer: '$answer',
      explanation:
          'A, B가 나란히 서는 경우는 (${n - 1})!×2 = ${2 * _factorial(n - 1)}가지야.\n'
          '그 덩어리가 맨 앞 두 칸인 경우는 내부 순서 2가지와 나머지 ${n - 2}명의 배열이라 '
          '(${n - 2})!×2 = ${2 * _factorial(n - 2)}가지야.\n'
          '빼면 $answer가지야.',
      horizontalLayout: true,
    );
  }

  MathProblem _circularPerm() {
    final n = 5 + _random.nextInt(5); // 5~9
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final answer = _factorial(n - 1);
      return MathProblem(
        question: '$n명을 원형 테이블에 앉히는 경우의 수는? (회전은 같은 배치)',
        answer: '$answer',
        explanation:
            '원순열은 (n−1)! = $answer이야.\n'
            '한 사람을 기준으로 고정하면 나머지 ${n - 1}명을 줄 세우는 것과 같아.',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      final answer = 2 * _factorial(n - 2);
      return MathProblem(
        question: '$n명을 원형 테이블에 앉힐 때, A와 B가 나란히 앉는 경우의 수는? (회전은 같은 배치)',
        answer: '$answer',
        explanation:
            'A, B를 한 덩어리로 보면 단위가 ${n - 1}개이고, 원순열은 (${n - 2})!이야.\n'
            '덩어리 안 순서가 2가지이므로 2×(${n - 2})! = $answer이야.',
        horizontalLayout: true,
      );
    }
    final answer = _factorial(n - 2);
    return MathProblem(
      question: '$n명을 원형 테이블에 앉힐 때, A의 오른쪽이 B인 경우의 수는? (회전은 같은 배치)',
      answer: '$answer',
      explanation:
          '회전은 같게 보므로 A의 자리를 고정할 수 있어.\n'
          'B는 A의 바로 오른쪽 1자리이고, 남은 ${n - 2}명은 (${n - 2})! = $answer가지야.',
      horizontalLayout: true,
    );
  }

  MathProblem _repetitionPerm() {
    final n = _random.nextInt(4) + 3;
    final r = _random.nextInt(3) + 3;
    final answer = pow(n, r).toInt();

    return MathProblem(
      question: '$n종류의 물건을 $r개 중복해서 순서대로 선택하는 경우의 수는?',
      answer: '$answer',
      explanation:
          '''
중복순열 공식: nʳ = $n${mmSup(r)} = $answer
각 자리에 n가지 선택이 독립적으로 가능해.
''',
    );
  }

  MathProblem _identicalObjectsPerm() {
    final total = 5 + _random.nextInt(5); // 5~9
    final same = 2 + _random.nextInt(3); // 2~4, 나머지는 서로 다름
    final answer = _factorial(total) ~/ _factorial(same);

    return MathProblem(
      question: '$total개 물건 중 $same개가 완전히 같은 경우, 서로 다른 순열의 수는?',
      answer: '$answer',
      explanation:
          '''
일부가 같은 물건의 순열: n! / k!
같은 물건 k! 만큼 과대계산되었기 때문에 나눠줘.
$total! / $same! = $answer
''',
    );
  }

  MathProblem _liningSeatingApp() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final n = 4 + _random.nextInt(5); // 4~8
      final answer = _factorial(n);
      return MathProblem(
        question: '$n명의 학생을 일렬로 줄 세우는 경우의 수는?',
        answer: '$answer',
        explanation: '$n명을 모두 한 줄로 세우면 $n! = $answer이야.',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      final n = 5 + _random.nextInt(4); // 5~8
      final answer = _factorial(n - 1);
      return MathProblem(
        question: '$n명을 일렬로 세울 때 맨 앞은 반장으로 정해져 있다. 나머지 학생을 세우는 경우의 수는?',
        answer: '$answer',
        explanation:
            '맨 앞 1자리는 반장으로 고정이야.\n'
            '남은 ${n - 1}명을 세우면 (${n - 1})! = $answer이야.',
        horizontalLayout: true,
      );
    }
    final seats = 6 + _random.nextInt(4); // 6~9
    final people = 3 + _random.nextInt(3); // 3~5
    final answer = _permutation(seats, people);
    return MathProblem(
      question: '의자 $seats개가 일렬로 있다. $people명이 서로 다른 의자에 앉는 경우의 수는?',
      answer: '$answer',
      explanation:
          '의자 $seats개 중 $people자리를 골라 사람을 나열하므로 '
          '$seats P $people = $answer이야.',
      horizontalLayout: true,
    );
  }

  MathProblem _passwordPlateWordApp() {
    final kind = _random.nextInt(4);
    if (kind == 0) {
      final letters = 3 + _random.nextInt(3); // 3~5
      final digits = 2 + _random.nextInt(2); // 2~3
      final answer = _factorial(letters) * pow(10, digits).toInt();
      return MathProblem(
        question:
            '$letters개의 서로 다른 알파벳과 $digits개의 숫자로 만드는 비밀번호의 수는? '
            '(알파벳은 앞, 숫자는 뒤, 숫자는 중복할 수 있다)',
        answer: '$answer',
        explanation:
            '알파벳 $letters개를 늘어놓는 수는 $letters!이고, '
            '각 숫자 자리는 0부터 9의 10가지야.\n'
            '$letters! × 10${mmSup(digits)} = $answer',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      final d = 3 + _random.nextInt(3); // 3~5
      final answer = pow(10, d).toInt();
      return MathProblem(
        question: '0부터 9까지를 중복할 수 있게 써서 만드는 $d자리 비밀번호의 수는?',
        answer: '$answer',
        explanation:
            '각 자리에 0도 쓸 수 있고 같은 숫자도 다시 쓸 수 있으므로 '
            '10${mmSup(d)} = $answer이야.',
        horizontalLayout: true,
      );
    }
    if (kind == 2) {
      final d = 3 + _random.nextInt(3); // 3~5
      final answer = _permutation(10, d);
      return MathProblem(
        question: '0부터 9까지를 겹치지 않게 써서 만드는 $d자리 비밀번호의 수는?',
        answer: '$answer',
        explanation:
            '0을 포함한 10개 숫자에서 $d개를 뽑아 나열하므로 '
            '10P$d = $answer이야.',
        horizontalLayout: true,
      );
    }
    final w = 3 + _random.nextInt(5); // 3~7
    final answer = _factorial(w);
    return MathProblem(
      question: '서로 다른 글자 $w개를 모두 한 번씩 써서 만드는 단어의 개수는?',
      answer: '$answer',
      explanation: '주어진 글자 $w개를 모두 늘어놓으면 $w! = $answer이야.',
      horizontalLayout: true,
    );
  }

  MathProblem _teamLeaderApp() {
    final n = 6 + _random.nextInt(7); // 6~12
    if (_random.nextBool()) {
      final answer = n * (n - 1);
      return MathProblem(
        question: '$n명 중에서 회장과 부회장을 서로 다른 사람으로 뽑는 경우의 수는?',
        answer: '$answer',
        explanation:
            '회장 $n가지, 부회장은 남은 ${n - 1}가지야.\n'
            '$n × ${n - 1} = $answer',
        horizontalLayout: true,
      );
    }
    final answer = _permutation(n, 3);
    return MathProblem(
      question: '$n명 중에서 회장, 부회장, 총무를 서로 다른 사람으로 뽑는 경우의 수는?',
      answer: '$answer',
      explanation: '세 역할이 다르므로 $n×${n - 1}×${n - 2} = $answer이야.',
      horizontalLayout: true,
    );
  }

  MathProblem _permProbability() {
    // 특정 사람들이 나란히 설 확률 (기약분수)
    final three = _random.nextInt(3) == 0;
    if (three) {
      final total = 5 + _random.nextInt(8); // 5~12
      final answer = _reduced(6, total * (total - 1));
      return MathProblem(
        question: _random.nextBool()
            ? '$total명 중 특정 3명이 나란히 서게 될 확률은? (기약분수)'
            : '$total명이 일렬로 설 때 A, B, C 세 사람이 이웃하여 설 확률은? (기약분수)',
        answer: answer,
        explanation: _pExp(
          '확률 = (3명을 묶은 줄의 수) / (전체 줄의 수) = 3!×(n−2)! / n!',
          [
            '특정 3명을 한 덩어리로 묶으면 덩어리 안 순서가 3! = 6가지',
            '덩어리를 포함한 줄은 ${total - 2}! 가지',
            '전체는 $total! 가지',
          ],
          '확률 = 6×${total - 2}! / $total! = 6/($total×${total - 1}) = $answer',
        ),
        horizontalLayout: true,
      );
    }
    final total = 4 + _random.nextInt(9); // 4~12
    final answer = _reduced(2, total);
    return MathProblem(
      question: _random.nextBool()
          ? '$total명 중 특정 2명이 나란히 서게 될 확률은? (기약분수)'
          : '$total명이 일렬로 설 때 A와 B가 이웃하여 설 확률은? (기약분수)',
      answer: answer,
      explanation: _pExp(
        '확률 = (2명을 묶은 줄의 수) / (전체 줄의 수) = 2×(n−1)! / n!',
        [
          '특정 2명을 한 덩어리로 묶으면 덩어리 안 순서가 2가지',
          '덩어리를 포함한 줄은 ${total - 1}! 가지',
          '전체는 $total! 가지',
        ],
        '확률 = 2×${total - 1}! / $total! = 2/$total = $answer',
      ),
      horizontalLayout: true,
    );
  }

  /// Lv16. 나란히 설 확률과 다른 순열 확률.
  MathProblem _permProbabilityTwo() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final n = 5 + _random.nextInt(5); // 5~9
      final answer = _reduced(1, n);
      return MathProblem(
        question: '$n명을 임의로 일렬로 세울 때, A가 맨 앞에 설 확률은? (기약분수)',
        answer: answer,
        explanation:
            'A가 설 수 있는 자리는 $n곳이고 맨 앞은 1곳이야.\n'
            '확률 = 1/$n = $answer.',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      final n = 5 + _random.nextInt(4); // 5~8
      final answer = _reduced(2, n * (n - 1));
      return MathProblem(
        question: '$n명을 임의로 일렬로 세울 때, A와 B가 양 끝에 설 확률은? (기약분수)',
        answer: answer,
        explanation:
            '양 끝 두 자리에 A, B를 놓는 방법은 2가지이고 가운데는 ${n - 2}!이야.\n'
            '전체는 $n!이므로 확률 = 2×${n - 2}! / $n! = 2/($n×${n - 1}) = $answer.',
        horizontalLayout: true,
      );
    }
    final n = 5 + _random.nextInt(5); // 5~9
    return MathProblem(
      question: '$n명을 임의로 일렬로 세울 때, A가 B보다 앞에 설 확률은? (기약분수)',
      answer: '1/2',
      explanation:
          'A와 B의 앞뒤만 보면 AB와 BA가 같아.\n'
          '확률 = 1/2.',
      horizontalLayout: true,
    );
  }

  // ==================== COMBINATION HELPERS ====================

  MathProblem _combVsPermDistinction() {
    final n = 5 + _random.nextInt(10);
    final r = 2 + _random.nextInt(2);
    final c = _combination(n, r);
    final perm = _permutation(n, r);

    return MathProblem(
      question:
          '$n명 중 $r명을 뽑아. '
          '순서가 다르면 다른 경우이면 순열이고, '
          '순서 없이 한 모임이면 조합이야. '
          '회장단 $r명을 순서 없이 뽑는 경우의 수는?',
      answer: '$c',
      explanation:
          '순서가 없으면 조합이야.\n'
          'C($n,$r) = $c\n'
          '순서를 세면 P($n,$r) = $perm 이야.',
      horizontalLayout: true,
    );
  }

  MathProblem _basicCombination() {
    final n = _random.nextInt(5) + 6;
    final r = _random.nextInt(3) + 2;
    final c = _combination(n, r);

    return MathProblem(
      question: '$n명 중 $r명을 순서 없이 뽑는 경우의 수는?',
      answer: '$c',
      explanation: '조합 공식: C($n,$r) = $n! / ($r! × (${n - r})!) = $c',
      horizontalLayout: true,
    );
  }

  /// Lv3. 특정 1명을 넣거나 빼는 조건.
  MathProblem _inclusionExclusionComb() {
    final total = 8 + _random.nextInt(5); // 8~12
    final r = 2 + _random.nextInt(3); // 2~4
    if (_random.nextBool()) {
      final answer = _combination(total - 1, r - 1);
      return MathProblem(
        question: '$total명 중 특정 1명을 반드시 포함하여 $r명을 뽑는 경우의 수는?',
        answer: '$answer',
        explanation:
            '그 1명은 이미 뽑힌 것으로 두고, 남은 ${r - 1}명을 '
            '${total - 1}명 중에서 뽑아.\n'
            'C(${total - 1}, ${r - 1}) = $answer',
        horizontalLayout: true,
      );
    }
    final answer = _combination(total - 1, r);
    return MathProblem(
      question: '$total명 중 특정 1명을 제외하고 $r명을 뽑는 경우의 수는?',
      answer: '$answer',
      explanation:
          '그 1명을 빼면 ${total - 1}명 중에서 $r명을 뽑아.\n'
          'C(${total - 1}, $r) = $answer',
      horizontalLayout: true,
    );
  }

  /// Lv4. 두 사람에 조건을 동시에 건다.
  MathProblem _multiConditionComb() {
    final total = 8 + _random.nextInt(5); // 8~12
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final r = 2 + _random.nextInt(3); // 2~4
      final answer = _combination(total - 2, r - 1);
      return MathProblem(
        question: '$total명 중 A는 포함하고 B는 제외하여 $r명을 뽑는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A는 넣고 B는 빼면, 남은 ${r - 1}명을 ${total - 2}명 중에서 뽑아.\n'
            'C(${total - 2}, ${r - 1}) = $answer',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      final r = 3 + _random.nextInt(2); // 3~4
      final answer = _combination(total - 2, r - 2);
      return MathProblem(
        question: '$total명 중 A와 B를 모두 포함하여 $r명을 뽑는 경우의 수는?',
        answer: '$answer',
        explanation:
            'A, B를 이미 넣었으므로 남은 ${r - 2}명을 ${total - 2}명 중에서 뽑아.\n'
            'C(${total - 2}, ${r - 2}) = $answer',
        horizontalLayout: true,
      );
    }
    final r = 2 + _random.nextInt(3); // 2~4
    final answer = _combination(total - 2, r);
    return MathProblem(
      question: '$total명 중 A와 B를 모두 제외하고 $r명을 뽑는 경우의 수는?',
      answer: '$answer',
      explanation:
          'A, B를 빼면 ${total - 2}명 중에서 $r명을 뽑아.\n'
          'C(${total - 2}, $r) = $answer',
      horizontalLayout: true,
    );
  }

  // 중복조합 표기용 유니코드 첨자(예: ₃H₄, (x+y+z)⁵)
  static String _cbSub(int n) => n
      .toString()
      .split('')
      .map((c) => '₀₁₂₃₄₅₆₇₈₉'[int.parse(c)])
      .join();
  static String _cbSup(int n) => n
      .toString()
      .split('')
      .map((c) => '⁰¹²³⁴⁵⁶⁷⁸⁹'[int.parse(c)])
      .join();

  /// 중복조합 ₙHᵣ = C(n+r-1, r)을 "○ r개와 칸막이 (n-1)개의 배열"로 설명한다.
  String _cbRepExplain(int n, int r, {List<String> lead = const []}) {
    final total = n + r - 1;
    final answer = _combination(total, r);
    return _pExp(
      '중복조합 ${_cbSub(n)}H${_cbSub(r)} = C(n+r-1, r)',
      [
        ...lead,
        '서로 다른 $n가지에서 중복을 허용해 $r개를 고르는 것은, '
            '○ $r개를 $n칸으로 나누는 것과 같다',
        '칸막이 ${n - 1}개와 ○ $r개를 한 줄에 놓는 방법 → 모두 $total자리 중 ○가 들어갈 $r자리를 정한다',
      ],
      '${_cbSub(n)}H${_cbSub(r)} = C($total, $r) = $answer',
    );
  }

  MathProblem _repetitionCombination() {
    // 중복조합 ₙHᵣ: 선택·방정식의 해·분배·전개식의 항의 개수 (모두 정수 답)
    final kind = _random.nextInt(7);
    switch (kind) {
      case 0:
        {
          final n = _random.nextInt(4) + 4; // 4~7
          final r = _random.nextInt(3) + 3; // 3~5
          final answer = _combination(n + r - 1, r);
          return MathProblem(
            question: '$n종류의 과자 중 $r개를 중복해서 선택하는 경우의 수는? (순서 없음)',
            answer: '$answer',
            explanation: _cbRepExplain(n, r),
            horizontalLayout: true,
          );
        }
      case 1:
        {
          final n = _random.nextInt(4) + 3; // 3~6
          final r = _random.nextInt(3) + 2; // 2~4
          final answer = _combination(n + r - 1, r);
          return MathProblem(
            question: '${_cbSub(n)}H${_cbSub(r)}의 값을 구하시오.',
            answer: '$answer',
            explanation: _cbRepExplain(n, r),
            horizontalLayout: true,
          );
        }
      case 2:
        {
          const names = ['x', 'y', 'z', 'w'];
          final n = 3 + _random.nextInt(2); // 3~4
          final m = n == 3 ? 4 + _random.nextInt(5) : 4 + _random.nextInt(3);
          final answer = _combination(n + m - 1, m);
          final vars = names.take(n).toList();
          return MathProblem(
            question:
                '${vars.join('+')} = $m을 만족하는 음이 아닌 정수 '
                '(${vars.join(', ')})의 순서쌍의 개수는?',
            answer: '$answer',
            explanation: _cbRepExplain(
              n,
              m,
              lead: [
                '${vars.join(', ')} 각각은 0 이상의 정수이고 합이 $m이므로, '
                    '$n가지 문자에서 $m번 고르는 중복조합과 같다',
              ],
            ),
            horizontalLayout: true,
          );
        }
      case 3:
        {
          const names = ['x', 'y', 'z', 'w'];
          final n = 3 + _random.nextInt(2); // 3~4
          final extra = 2 + _random.nextInt(4); // 2~5
          final m = n + extra;
          final answer = _combination(n + extra - 1, extra);
          final vars = names.take(n).toList();
          final primes = vars.map((v) => "$v'").join(', ');
          return MathProblem(
            question:
                '${vars.join('+')} = $m을 만족하는 양의 정수 '
                '(${vars.join(', ')})의 순서쌍의 개수는?',
            answer: '$answer',
            explanation: _cbRepExplain(
              n,
              extra,
              lead: [
                '${vars.join(', ')}가 모두 1 이상이므로 각각 1씩 먼저 놓고 '
                    '${vars.map((v) => "$v = $v'+1").join(', ')} 로 바꾼다',
                "$primes는 0 이상의 정수이고 합은 $m − $n = $extra",
              ],
            ),
            horizontalLayout: true,
          );
        }
      case 4:
        {
          const sets = [
            ['사과', '배', '귤', '감'],
            ['장미', '튤립', '백합', '국화'],
            ['볼펜', '연필', '형광펜', '지우개'],
          ];
          final names = sets[_random.nextInt(sets.length)];
          final n = 3 + _random.nextInt(2); // 3~4
          final r = n + 2 + _random.nextInt(3); // n+2 ~ n+4
          final answer = _combination(n + (r - n) - 1, r - n);
          final used = names.take(n).join(', ');
          return MathProblem(
            question:
                '$used $n종류 중에서 $r개를 고르려고 한다. 각 종류를 적어도 1개씩 '
                '포함하여 고르는 경우의 수는? (같은 종류끼리는 구별하지 않는다)',
            answer: '$answer',
            explanation: _cbRepExplain(
              n,
              r - n,
              lead: ['먼저 $n종류를 1개씩 고르면 남은 선택은 $r − $n = ${r - n}개'],
            ),
            horizontalLayout: true,
          );
        }
      case 5:
        {
          final n = 3 + _random.nextInt(2); // 3~4
          final r = 4 + _random.nextInt(4); // 4~7
          final answer = _combination(n + r - 1, r);
          return MathProblem(
            question:
                '서로 같은 사탕 $r개를 $n명의 학생에게 남김없이 나누어 주는 경우의 수는? '
                '(사탕을 받지 못하는 학생이 있어도 된다)',
            answer: '$answer',
            explanation: _cbRepExplain(
              n,
              r,
              lead: ['사탕은 서로 같으므로 "학생 $n명 중에서 중복을 허용하며 $r번 고르는 것"과 같다'],
            ),
            horizontalLayout: true,
          );
        }
      default:
        {
          final three = _random.nextInt(4) != 0;
          final n = three ? 3 : 4;
          final m = three ? 3 + _random.nextInt(6) : 3 + _random.nextInt(2);
          final answer = _combination(n + m - 1, m);
          final expr = three ? '(x+y+z)${_cbSup(m)}' : '(a+b+c+d)${_cbSup(m)}';
          final vars = three ? 'x, y, z' : 'a, b, c, d';
          final exps = three ? 'p, q, r' : 'p, q, r, s';
          final sumLine = three ? 'p+q+r = $m' : 'p+q+r+s = $m';
          return MathProblem(
            question: '$expr의 전개식에서 서로 다른 항의 개수는?',
            answer: '$answer',
            explanation: _cbRepExplain(
              n,
              m,
              lead: [
                '전개식의 각 항에서 $vars의 지수를 차례로 $exps로 놓으면 $sumLine (지수는 0 이상의 정수)',
                '따라서 항의 개수는 이 방정식의 음이 아닌 정수해의 개수와 같다',
              ],
            ),
            horizontalLayout: true,
          );
        }
    }
  }

  MathProblem _identicalObjectsComb() {
    // 동일 물건 배열: n!/(n1! n2! …) — 조합 줄기 기초
    const nameSets = [
      ['빨간 공', '파란 공', '노란 공'],
      ['흰 구슬', '검은 구슬', '빨간 구슬'],
      ['수학책', '영어책', '국어책'],
      ['A', 'B', 'C'],
      ['사과', '배', '귤'],
    ];
    const patterns2 = [
      [2, 3], [3, 2], [2, 4], [4, 2], [3, 3], [4, 3], [3, 4], [5, 2], [2, 5],
      [4, 4], [5, 3], [3, 5], [5, 4],
    ];
    const patterns3 = [
      [2, 2, 2], [3, 2, 2], [2, 3, 2], [2, 2, 3], [3, 2, 1], [2, 2, 1],
      [3, 3, 2], [4, 2, 2], [3, 1, 1], [4, 2, 1], [3, 3, 1],
    ];
    final names = nameSets[_random.nextInt(nameSets.length)];
    final parts = _random.nextInt(3) == 0
        ? patterns3[_random.nextInt(patterns3.length)]
        : patterns2[_random.nextInt(patterns2.length)];
    final total = parts.fold<int>(0, (s, p) => s + p);
    var denom = 1;
    for (final p in parts) {
      denom *= _factorial(p);
    }
    final answer = _factorial(total) ~/ denom;
    final partStr = parts.map((p) => '$p!').join(' × ');
    final label = [
      for (var i = 0; i < parts.length; i++) '${names[i]} ${parts[i]}개',
    ].join(', ');

    return MathProblem(
      question:
          '$label를 일렬로 나열할 때 경우의 수는?\n'
          '(같은 색·종류는 구분하지 않음)',
      answer: '$answer',
      explanation: _pExp(
        '같은 것이 있는 순열 = n! / (p! × q! × …)',
        [
          '전체 $total개를 나열하는 경우 $total!',
          '같은 것끼리 바꾸는 경우는 구분하지 않으므로 $partStr 로 나눈다',
        ],
        '$total! / ($partStr) = $answer',
      ),
      horizontalLayout: true,
    );
  }

  MathProblem _teamCommitteeApp() {
    final total = _random.nextInt(4) + 8;
    final team = _random.nextInt(2) + 3;
    final c = _combination(total, team);

    return MathProblem(
      question: '$total명 중에서 $team명으로 팀을 구성하는 경우의 수는?',
      answer: '$c',
      explanation: '팀 구성은 순서가 없으므로 조합: C($total, $team) = $c',
      horizontalLayout: true,
    );
  }

  MathProblem _lotteryApp() {
    if (_random.nextBool()) {
      final n = 10 + _random.nextInt(7); // 10~16
      final answer = _combination(6, 2) * _combination(n - 6, 4);
      return MathProblem(
        question:
            '1부터 $n까지의 수 중 당첨 번호 6개가 정해져 있다. '
            '6개를 뽑을 때 정확히 2개가 당첨 번호인 경우의 수는?',
        answer: '$answer',
        explanation:
            '당첨 번호 6개 중 2개, 나머지 ${n - 6}개 중 4개를 골라.\n'
            'C(6,2)×C(${n - 6},4) = $answer',
        horizontalLayout: true,
      );
    }
    final n = 6 + _random.nextInt(7); // 6~12
    final ways = _combination(n, 2);
    final answer = _reduced(1, ways);
    return MathProblem(
      question: '1부터 $n까지 중 2개를 뽑는 복권에서, 정해 둔 당첨 번호 2개와 모두 같을 확률은? (기약분수)',
      answer: answer,
      explanation:
          '2개를 순서 없이 뽑는 수는 C($n,2) = $ways이고, 당첨은 1가지야.\n'
          '확률 = 1/$ways = $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _cardSelectionApp() {
    final kind = _random.nextInt(3);
    if (kind == 0) {
      final r = 2 + _random.nextInt(4); // 2~5
      final c = _combination(13, r);
      return MathProblem(
        question: '하트 13장 중에서 $r장을 뽑는 경우의 수는?',
        answer: '$c',
        explanation: '같은 무늬 안에서는 순서가 없어. C(13,$r) = $c',
        horizontalLayout: true,
      );
    }
    if (kind == 1) {
      final n = 8 + _random.nextInt(5); // 8~12
      final r = 2 + _random.nextInt(3); // 2~4
      final c = _combination(n, r);
      return MathProblem(
        question: '서로 다른 그림 카드 $n장 중에서 $r장을 뽑는 경우의 수는?',
        answer: '$c',
        explanation: '순서가 없으므로 C($n,$r) = $c',
        horizontalLayout: true,
      );
    }
    final spades = 4 + _random.nextInt(4); // 4~7
    final hearts = 4 + _random.nextInt(4); // 4~7
    final answer = _combination(spades, 2) * hearts;
    return MathProblem(
      question:
          '스페이드 $spades장과 하트 $hearts장이 있다. '
          '스페이드 2장과 하트 1장을 뽑는 경우의 수는?',
      answer: '$answer',
      explanation:
          '스페이드 2장은 C($spades,2) = ${_combination(spades, 2)}가지, '
          '하트 1장은 $hearts가지야.\n'
          '곱하면 $answer이야.',
      horizontalLayout: true,
    );
  }

  MathProblem _groupingDistributionApp() {
    final total = 5 + _random.nextInt(8); // 5~12
    final half = total ~/ 2;
    final specified = _random.nextBool() && half >= 2;
    final small = specified ? 2 + _random.nextInt(half - 1) : half; // 2~half
    final other = total - small;
    final pick = _combination(total, small);
    final sameSize = small == other;
    final answer = sameSize ? pick ~/ 2 : pick;
    final question = specified
        ? '$total명을 $small명과 $other명의 두 팀으로 나누는 경우의 수는? (팀 이름 없음)'
        : '$total명을 두 팀으로 나누는 경우의 수는? (팀 이름 없음)';

    return MathProblem(
      question: question,
      answer: '$answer',
      explanation: sameSize
          ? _pExp(
              '두 팀의 크기가 같을 때: 나누는 경우의 수 = C(n, k) ÷ 2',
              [
                '$small명을 고르는 경우 C($total,$small) = $pick',
                '두 팀의 인원이 같으면 어느 쪽을 먼저 골라도 같은 나눔이므로 2로 나눈다',
              ],
              'C($total,$small) / 2 = $pick / 2 = $answer',
            )
          : _pExp(
              '두 팀의 크기가 다를 때: 나누는 경우의 수 = C(n, 적은 쪽 인원)',
              [
                '두 팀은 $small명과 $other명이라 인원으로 구분된다',
                '적은 쪽 $small명을 고르면 한 나눔이 한 번만 센다',
              ],
              'C($total,$small) = $answer',
            ),
      horizontalLayout: true,
    );
  }

  MathProblem _binomialCoefficient() {
    final n = _random.nextInt(4) + 5;
    final k = _random.nextInt(n ~/ 2) + 1;
    final c = _combination(n, k);

    return MathProblem(
      question: '(x + y)${mmSup(n)} 의 전개식에서 x${mmSup(n - k)} y${mmSup(k)} 항의 계수는?',
      answer: '$c',
      explanation: '이항정리: 계수 = C($n, $k) = $c',
      horizontalLayout: true,
    );
  }

  /// Lv12. 특별한 사람이 정확히 k명. 확률(%)만 낸다.
  MathProblem _combProbability() {
    final total = 10 + _random.nextInt(5); // 10~14
    final special = 4 + _random.nextInt(3); // 4~6
    final others = total - special;
    final pick = 2 + _random.nextInt(2); // 2~3
    final k = 1 + _random.nextInt(pick); // 1~pick
    final fav = _combination(special, k) * _combination(others, pick - k);
    final totalC = _combination(total, pick);
    final percent = ((fav / totalC) * 100).round();

    return MathProblem(
      question:
          '$total명 중 특별 $special명이 있다. $pick명을 뽑을 때 '
          '특별한 사람이 정확히 $k명 포함될 확률(%)은? (반올림)',
      answer: '$percent%',
      explanation:
          '원하는 경우: C($special,$k)×C($others,${pick - k}) = $fav\n'
          '전체: C($total,$pick) = $totalC\n'
          '백분율로 반올림하면 $percent%이야.',
      horizontalLayout: true,
    );
  }

  /// Lv13. 적어도 1명, 또는 두 반에서 한 명씩.
  MathProblem _combProbabilityComposite() {
    if (_random.nextBool()) {
      final total = 10 + _random.nextInt(5); // 10~14
      final special = 3 + _random.nextInt(3); // 3~5
      final others = total - special;
      const pick = 2;
      final totalC = _combination(total, pick);
      final none = _combination(others, pick);
      final fav = totalC - none;
      final percent = ((fav / totalC) * 100).round();
      return MathProblem(
        question:
            '$total명 중 특별 $special명이 있다. $pick명을 뽑을 때 '
            '특별한 사람이 적어도 1명 포함될 확률(%)은? (반올림)',
        answer: '$percent%',
        explanation:
            '특별한 사람이 0명인 경우는 C($others,$pick) = $none야.\n'
            '전체 C($total,$pick) = $totalC에서 빼면 $fav가지야.\n'
            '백분율로 반올림하면 $percent%이야.',
        horizontalLayout: true,
      );
    }
    final a = 4 + _random.nextInt(3); // 4~6
    final b = 3 + _random.nextInt(3); // 3~5
    final rest = 2 + _random.nextInt(4); // 2~5
    final total = a + b + rest;
    final fav = a * b * rest;
    final totalC = _combination(total, 3);
    final percent = ((fav / totalC) * 100).round();
    return MathProblem(
      question:
          '$total명 중 1반 $a명, 2반 $b명, 그 밖 $rest명이 있다. 3명을 뽑을 때 '
          '1반 1명, 2반 1명, 그 밖 1명인 확률(%)은? (반올림)',
      answer: '$percent%',
      explanation:
          '1반 1명, 2반 1명, 나머지 1명이야.\n'
          'C($a,1)×C($b,1)×C($rest,1) = $fav\n'
          '전체 C($total,3) = $totalC\n'
          '백분율로 반올림하면 $percent%이야.',
      horizontalLayout: true,
    );
  }

  // ==================== UTILITIES ====================

  int _gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = x % y;
      x = y;
      y = t;
    }
    return x;
  }

  String _reduced(int num, int den) {
    final g = _gcd(num, den);
    final a = num ~/ g;
    final b = den ~/ g;
    if (b == 1) return '$a';
    return '$a/$b';
  }

  int _factorial(int n) => n <= 1 ? 1 : n * _factorial(n - 1);

  int _permutation(int n, int r) {
    var res = 1;
    for (int i = 0; i < r; i++) {
      res *= (n - i);
    }
    return res;
  }

  int _combination(int n, int r) {
    if (r > n - r) r = n - r;
    var res = 1;
    for (int i = 0; i < r; i++) {
      res = res * (n - i) ~/ (i + 1);
    }
    return res;
  }
}
