import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/arithmetic_sequence.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/sequence_sum_even_answer.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

class ArithmeticSequenceProblemGenerator {
  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'SEQ-01' => _generateSeq01Basics(count),
      // 등차수열2: 나열에서 a₁·d  /  등차수열3: a₁·d로 n번째 항
      'SEQ-02' => _generateGeneralInteger(count),
      'SEQ-03' => _generateNthTerm(count),
      'SEQ-04' => _generateGeneralTermMc(count),
      'SEQ-05' => _generateMiddleTerm(count),
      'SEQ-06' => _generateSystem(count),
      'SEQ-07' => _generateEvenTermSum(count),
      'SEQ-08' => _generateSignChange(count),
      'SEQ-09' => _generateFirstLastSum(count),
      'SEQ-10' => _generatePartialSumExtrema(count),
      'SEQ-11' => _generateTermFromSumDifference(count),
      'SEQ-12' => _generateGeneralFromQuadraticSum(count),
      'SEQ-13' => _generateGeneralFromShiftedSum(count),
      'SEQ-14' => _generateGeometricNthTerm(count),
      'SEQ-15' => _generateGeometricMean(count),
      'SEQ-16' => _generateGeometricSum(count),
      'SEQ-17' => _generateGeometricTermFromSum(count),
      'SEQ-24' => _generateGeometricSumArNMinusB(count),
      'SEQ-18' => _generateGeometricRatio(count),
      'SEQ-19' => _generateGeometricFirstAndRatio(count),
      'SEQ-20' => _generateGeometricRatioFromSum(count),
      'SEQ-21' => _generateInfiniteGeometricSeries(count),
      'SEQ-22' => _generateGeometricApplications(count),
      'SEQ-23' => _generateCompoundAmount(count),
      'SEQ-25' => _generateCompoundVsInflation(count),
      'SEQ-26' => _generateRecurrence(count),
      'SEQ-27' => _generateInduction(count),
      // 시그마 — 커리큘럼 순서와 동일하게 정렬
      'SIG-01' => _generateSigmaMeaning(count),
      'SIG-02' => _generateSigmaExpansion(count),
      'SIG-03' => _generateSigmaConstantSum(count),
      'SIG-19' => _generateSigmaTermCount(count),
      'SIG-04' => _generateSigmaK(count),
      'SIG-18' => _generateSigmaKPartialRange(count),
      'SIG-07' => _generateSigmaNonOneStart(count),
      'SIG-20' => _generateSigmaSplitSum(count),
      'SIG-15' => _generateSigmaConstantMultiple(count),
      'SIG-09' => _generateSigmaProperties(count),
      'SIG-06' => _generateSigmaLinear(count),
      'SIG-12' => _generateSigmaOddNumbers(count),
      'SIG-21' => _generateSigmaEvenNumbers(count),
      'SIG-05' => _generateSigmaKSquare(count),
      'SIG-22' => _generateSigmaKSquareScaled(count),
      'SIG-23' => _generateSigmaKSquarePartial(count),
      'SIG-11' => _generateSigmaKCubic(count),
      'SIG-16' => _generateSigmaPolynomial(count),
      'SIG-24' => _generateSigmaSumDifference(count),
      'SIG-08' => _generateSigmaArithmeticSequence(count),
      'SIG-13' => _generateSigmaReindexing(count),
      'SIG-17' => _generateSigmaEquivalentSums(count),
      'SIG-10' => _generateSigmaError(count),
      'SIG-14' => _generateSigmaFindN(count),
      _ => const [],
    };
  }

  /// 등차수열1: 나열된 수열에서 첫째항 a, n번째 항 an, 공차 d
  List<MathProblem> _generateSeq01Basics(int count) {
    final rng = Random(_seed('SEQ-01'));
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count) {
      final d = (rng.nextInt(7) + 1) * (rng.nextBool() ? 1 : -1);
      if (d == 0) continue;
      // 첫째항: 양수 위주, 가끔 음수
      final a1 = rng.nextBool()
          ? rng.nextInt(12) + 1
          : -(rng.nextInt(8) + 1);
      final len = 4 + rng.nextInt(3); // 4~6항
      final terms = [for (var k = 0; k < len; k++) a1 + k * d];
      // 항 절댓값이 너무 크지 않게
      if (terms.any((t) => t.abs() > 80)) continue;

      final list = formatTermList(terms);
      final kind = i % 3;
      i++;

      if (kind == 0) {
        // 첫째항
        out.add(
          MathProblem(
            question:
                '등차수열 $list 에서\n'
                '첫째항 a 의 값은?',
            answer: '$a1',
            explanation:
                '【첫째항】\n'
                '나열의 맨 앞 수가 첫째항입니다.\n'
                'a = $a1',
            hint: '첫째항 a = 수열의 가장 왼쪽(첫 번째) 수',
            symbols: const ['-'],
            horizontalLayout: true,
          ),
        );
      } else if (kind == 1) {
        // 공차
        out.add(
          MathProblem(
            question:
                '등차수열 $list 에서\n'
                '공차 d 의 값은?',
            answer: '$d',
            explanation:
                '【공차】\n'
                '공차 d = (바로 다음 항) − (앞 항)\n'
                'd = ${terms[1]} − ${terms[0]} = $d\n'
                '확인: ${terms[2]} − ${terms[1]} = ${terms[2] - terms[1]}',
            hint: '공차 d = 이웃한 두 항의 차 (뒤 − 앞)',
            symbols: const ['-'],
            horizontalLayout: true,
          ),
        );
      } else {
        // 나열에서 바로 읽을 수 있는 n번째 항 (2 ≤ n ≤ len)
        final n = 2 + rng.nextInt(len - 1);
        final an = terms[n - 1];
        out.add(
          MathProblem(
            question:
                '등차수열 $list 에서\n'
                '$n번째 항 a$n 의 값은?',
            answer: '$an',
            explanation:
                '【n번째 항】\n'
                '나열을 왼쪽부터 세면\n'
                '1번째=${terms[0]}, 2번째=${terms[1]}, …\n'
                '$n번째 항 a$n = $an\n\n'
                '(검산: a$n = a+(n−1)d = $a1+${n - 1}×($d) = $an)',
            hint: '왼쪽부터 세어 n번째 수를 찾습니다.',
            symbols: const ['-'],
            horizontalLayout: true,
          ),
        );
      }
    }
    return out;
  }

  /// 등차수열3: a₁·d 가 주어질 때 n번째 항
  List<MathProblem> _generateNthTerm(int count) {
    final rng = Random(_seed('SEQ-03'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final d = (rng.nextInt(6) + 1) * (rng.nextBool() ? 1 : -1);
      if (d == 0) continue;
      final a1 = rng.nextInt(12) + 1;
      final n = rng.nextInt(9) + 2;
      if (n > 10) continue;
      final an = a1 + (n - 1) * d;
      out.add(
        MathProblem(
          question:
              '첫째항 a=$a1, 공차 d=$d 인 등차수열에서\n'
              '$n번째 항 an 의 값은?',
          answer: '$an',
          explanation:
              '【n번째 항】\n'
              'an = a + (n−1)d\n'
              '   = $a1 + ${n - 1}×($d)\n'
              '   = $a1 + ${(n - 1) * d}\n'
              '   = $an',
          hint: 'an = a+(n−1)d',
          symbols: const ['-'],
          horizontalLayout: true,
        ),
      );
    }
    return out;
  }

  /// 등차수열2: 나열된 수열에서 첫째항 a₁과 공차 d
  List<MathProblem> _generateGeneralInteger(int count) {
    final rng = Random(_seed('SEQ-02'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final d = (rng.nextInt(6) + 1) * (rng.nextBool() ? 1 : -1);
      if (d == 0) continue;
      final a1 = rng.nextInt(10) + 2;
      final len = 4;
      final terms = [for (var i = 0; i < len; i++) a1 + i * d];
      final answer = formatA1dPair(a1, d);
      out.add(
        MathProblem(
          question:
              '등차수열 ${formatTermList(terms)} 에서\n'
              '첫째항 a 와 공차 d 를 구하세요.',
          answer: answer,
          explanation:
              '【첫째항·공차】\n'
              'a = 맨 앞 수 = $a1\n'
              'd = ${terms[1]} − ${terms[0]} = $d\n'
              '확인: ${terms[2]} − ${terms[1]} = ${terms[2] - terms[1]}\n'
              '일반항 an = $a1+${d < 0 ? '' : '+'}$d(n−1)',
          hint: 'a = 첫째항, d = (다음 항)−(앞 항)',
          symbols: const ['-'],
          horizontalLayout: true,
        ),
      );
    }
    return out;
  }

  /// 등차수열4: 일반항 an 객관식
  /// 표준: an = a+(n−1)d = dn + (a−d)
  /// 팁: dn 꼴 + n=1일 때 a가 나오도록 상수 잡기
  List<MathProblem> _generateGeneralTermMc(int count) {
    final rng = Random(_seed('SEQ-04'));
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count) {
      // 정수 a, d (d≠0)
      final d = (rng.nextInt(6) + 1) * (rng.nextBool() ? 1 : -1);
      final aAbs = rng.nextInt(9) + 1; // 1..9
      final a0 = rng.nextDouble() < 0.25 ? -aAbs : aAbs;
      final constTerm = a0 - d; // an = d·n + constTerm
      final correctExpr = _formatLinearInN(d, constTerm);
      final kind = i % 5;
      i++;

      late String stem;
      late String expl;
      switch (kind) {
        case 0: // a, d → 일반항
          stem =
              '첫째항 a=$a0, 공차 d=$d 인 등차수열의 일반항 an 은?';
          expl =
              '【일반항】\n'
              'an = a+(n−1)d\n'
              '   = $a0+(n−1)×($d)\n'
              '   = $a0+${d}n−($d)\n'
              '   = ${_formatLinearInN(d, constTerm)}\n\n'
              '【빠른 팁】\n'
              '공차 d=$d → an = ${d}n + □\n'
              'n=1일 때 a=$a0 이어야 함\n'
              '  $d + □ = $a0 → □ = $constTerm\n'
              '∴ an = $correctExpr';
        case 1: // 나열 → 일반항
          final terms = [for (var k = 0; k < 4; k++) a0 + k * d];
          stem =
              '등차수열 ${formatTermList(terms)} 의 일반항 an 은?';
          expl =
              '【나열에서 a·d】\n'
              'a=$a0, d=${terms[1]}−${terms[0]}=$d\n'
              'an = $a0+(n−1)×($d) = $correctExpr\n\n'
              '【빠른 팁】 ${d}n + □, n=1 → $a0\n'
              '□ = $constTerm → an = $correctExpr';
        case 2: // 일반항에서 a1 구하기
          stem =
              '등차수열의 일반항이 an=$correctExpr 일 때\n'
              '첫째항 a 의 값은?';
          expl =
              '【첫째항】\n'
              'n=1 대입: a = $correctExpr |_{n=1}\n'
              '  = ${d * 1 + constTerm}\n'
              '  = $a0';
          // MC options are numbers for this type
          final opts = _distinctMcOptions(
            '$a0',
            [
              '${a0 + d}',
              '${constTerm}',
              '${-a0}',
              '${a0 + 1}',
              '${a0 - 1}',
              '${d}',
            ],
            rng,
          );
          final ansIdx = opts.indexOf('$a0') + 1;
          out.add(
            MathProblem(
              question:
                  '$stem\n'
                  '1. ${opts[0]}\n'
                  '2. ${opts[1]}\n'
                  '3. ${opts[2]}\n'
                  '4. ${opts[3]}',
              answer: '$ansIdx',
              explanation: expl,
              hint: '첫째항은 n=1을 대입한 값입니다.',
              horizontalLayout: true,
              multipleChoiceGridLayout: true,
            ),
          );
          continue;
        case 3: // 일반항에서 d 구하기
          stem =
              '등차수열의 일반항이 an=$correctExpr 일 때\n'
              '공차 d 의 값은?';
          expl =
              '【공차】\n'
              'an = dn + (상수) 꼴에서\n'
              'n의 계수 = 공차 d\n'
              'an = $correctExpr → d = $d\n\n'
              '검산: a2−a1 = (${d * 2 + constTerm})−($a0) = $d';
          final opts = _distinctMcOptions(
            '$d',
            [
              '${-d}',
              '${constTerm}',
              '${a0}',
              '${d + 1}',
              '${d - 1}',
              '1',
            ],
            rng,
          );
          final ansIdx = opts.indexOf('$d') + 1;
          out.add(
            MathProblem(
              question:
                  '$stem\n'
                  '1. ${opts[0]}\n'
                  '2. ${opts[1]}\n'
                  '3. ${opts[2]}\n'
                  '4. ${opts[3]}',
              answer: '$ansIdx',
              explanation: expl,
              hint: 'an = dn + □ 에서 n의 계수가 공차입니다.',
              horizontalLayout: true,
              multipleChoiceGridLayout: true,
            ),
          );
          continue;
        default: // 식 전개 형태 고르기 (같은 일반항)
          stem =
              '첫째항 a=$a0, 공차 d=$d 일 때\n'
              'an = a+(n−1)d 와 같은 식은?';
          expl =
              'a+(n−1)d = $a0+(n−1)×($d)\n'
              '  = $correctExpr\n\n'
              '【빠른 팁】 ${d}n + □, n=1일 때 $a0\n'
              '→ □=$constTerm';
      }

      // 일반항 식 4지
      final distractors = <String>[
        _formatLinearInN(d, a0), // dn+a (상수 안 맞춤)
        _formatLinearInN(d, a0 + d),
        _formatLinearInN(-d, constTerm),
        _formatLinearInN(d, -constTerm),
        _formatLinearInN(a0, d), // 계수 뒤바꿈 느낌
        '$a0+${d}n',
        '${d}n',
        '$a0+(n+$d)',
      ];
      final opts = _distinctMcOptions(correctExpr, distractors, rng);
      final ansIdx = opts.indexOf(correctExpr) + 1;
      if (ansIdx < 1) continue;
      out.add(
        MathProblem(
          question:
              '$stem\n'
              '1. ${opts[0]}\n'
              '2. ${opts[1]}\n'
              '3. ${opts[2]}\n'
              '4. ${opts[3]}',
          answer: '$ansIdx',
          explanation: expl,
          hint:
              'an=a+(n−1)d 전개, 또는 an=dn+□ 에서 n=1일 때 a가 되게 □ 잡기',
          horizontalLayout: true,
          multipleChoiceGridLayout: true,
        ),
      );
    }
    return out;
  }

  /// an = pn + q 문자열 (p,q 정수)
  String _formatLinearInN(int p, int q) {
    if (p == 0) return '$q';
    final pPart = p == 1
        ? 'n'
        : p == -1
            ? '-n'
            : '${p}n';
    if (q == 0) return pPart;
    if (q > 0) return '$pPart+$q';
    return '$pPart$q'; // 음수는 기호 포함
  }

  List<String> _distinctMcOptions(
    String correct,
    List<String> candidates,
    Random rng,
  ) {
    final seen = <String>{correct};
    final opts = <String>[correct];
    final pool = List<String>.from(candidates)..shuffle(rng);
    for (final c in pool) {
      final t = c.trim();
      if (t.isEmpty || !seen.add(t)) continue;
      opts.add(t);
      if (opts.length == 4) break;
    }
    var k = 1;
    while (opts.length < 4) {
      final fb = 'n+$k';
      if (seen.add(fb)) opts.add(fb);
      k++;
      if (k > 20) break;
    }
    opts.shuffle(rng);
    return opts.take(4).toList();
  }

  /// 등차중앙: 이웃 항뿐 아니라 간격 2·3 등 같은 거리의 항
  List<MathProblem> _generateMiddleTerm(int count) {
    final rng = Random(_seed('SEQ-05'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final kind = rng.nextInt(4);
      if (kind == 0) {
        // 연속 세 항: a, □, a+2d  (간격 1)
        final d = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
        final a = rng.nextInt(10) + 1;
        final left = a;
        final middle = a + d;
        final right = a + 2 * d;
        out.add(
          MathProblem(
            question:
                '등차수열 $left, □, $right 에서 □에 들어갈 등차중앙을 구하세요.',
            answer: '$middle',
            hint: '등차중앙 = (앞항 + 뒤항) ÷ 2',
            explanation:
                'a, a+d, a+2d 꼴에서 중앙은 a+d\n'
                '등차중앙 = ($left+$right)÷2 = $middle\n'
                '(검산: $left, $middle, $right → 공차 $d)',
          ),
        );
      } else if (kind == 1) {
        // 간격 2: a_n, a_{n+2}, a_{n+4}  → 가운데 = (앞+뒤)/2
        final d = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
        final a = rng.nextInt(8) + 1;
        final n = rng.nextInt(3) + 1;
        final left = a + (n - 1) * d;
        final middle = a + (n + 1) * d; // n+2번째
        final right = a + (n + 3) * d; // n+4번째
        final nMid = n + 2;
        final nRight = n + 4;
        out.add(
          MathProblem(
            question:
                '등차수열에서 a$n=$left, a$nRight=$right 일 때 '
                '등차중앙 a$nMid 의 값을 구하세요.\n'
                '(항 번호 간격이 2로 같습니다.)',
            answer: '$middle',
            hint: '간격이 같아도 중앙 = (앞항+뒤항)÷2',
            explanation:
                'a$n, a$nMid, a$nRight 는 간격 2인 등차\n'
                'a$nMid = (a$n + a$nRight)÷2\n'
                '     = ($left+$right)÷2 = $middle',
          ),
        );
      } else if (kind == 2) {
        // 간격 3: a_n, a_{n+3}, a_{n+6}
        final d = (rng.nextInt(3) + 1) * (rng.nextBool() ? 1 : -1);
        final a = rng.nextInt(6) + 1;
        final n = rng.nextInt(2) + 1;
        final left = a + (n - 1) * d;
        final middle = a + (n + 2) * d; // n+3
        final right = a + (n + 5) * d; // n+6
        final nMid = n + 3;
        final nRight = n + 6;
        out.add(
          MathProblem(
            question:
                '등차수열에서 a$n=$left, a$nRight=$right 일 때 '
                '등차중앙 a$nMid 의 값을 구하세요.\n'
                '(항 번호 간격이 3으로 같습니다.)',
            answer: '$middle',
            hint: '간격 k여도 aₙ₊ₖ = (aₙ + aₙ₊₂ₖ)÷2',
            explanation:
                'a$n, a$nMid, a$nRight 는 간격 3인 등차\n'
                'a$nMid = (a$n + a$nRight)÷2\n'
                '     = ($left+$right)÷2 = $middle',
          ),
        );
      } else {
        // 두 수 사이의 등차중앙 (값만)
        final left = rng.nextInt(12) - 2;
        final step = (rng.nextInt(5) + 1) * 2; // 짝수 간격 → 중앙 정수
        final right = left + step * (rng.nextBool() ? 1 : -1);
        final middle = (left + right) ~/ 2;
        out.add(
          MathProblem(
            question: '$left 와 $right 사이의 등차중앙을 구하세요.',
            answer: '$middle',
            hint: '등차중앙 = (두 수의 합) ÷ 2',
            explanation: '($left+$right)÷2 = $middle',
          ),
        );
      }
    }
    return out;
  }

  List<MathProblem> _generateSystem(int count) {
    final rng = Random(_seed('SEQ-06'));
    final out = <MathProblem>[];
    final candidates = <({int a1, int d, String q1, int v1, String q2})>[];

    for (var a1 = -8; a1 <= 8; a1++) {
      for (var d = -6; d <= 6; d++) {
        if (d == 0) continue;
        _tryAddSystemCandidate(
          candidates,
          a1: a1,
          d: d,
          q1: 'a₃+a₆',
          n1: 3,
          n2: 6,
          q2: 'a₅+a₉=a₁₀',
          lhsN: [5, 9],
          rhsN: 10,
        );
        _tryAddSystemCandidate(
          candidates,
          a1: a1,
          d: d,
          q1: 'a₂+a₅',
          n1: 2,
          n2: 5,
          q2: 'a₄+a₇=a₈',
          lhsN: [4, 7],
          rhsN: 8,
        );
      }
    }

    if (candidates.isEmpty) return out;

    while (out.length < count) {
      final c = candidates[rng.nextInt(candidates.length)];
      final answer = formatA1dPair(c.a1, c.d);
      out.add(
        MathProblem(
          question:
              '등차수열에서 ${c.q1}=${c.v1}, ${c.q2}일 때 '
              '첫째항 a와 공차 d를 구하세요.',
          answer: answer,
          hint: '각 항을 a+(n−1)d로 바꿔 연립',
          explanation:
              'aₙ = a+(n−1)d 로 놓고 두 조건을 연립\n'
              '→ a=${c.a1}, d=${c.d}',
        ),
      );
    }
    return out;
  }

  /// 등차수열의합1 — (처음+마지막)×(같은 합 개수)
  List<MathProblem> _generateEvenTermSum(int count) {
    final rng = Random(_seed('SEQ-07'));
    const evenCounts = [2, 4, 6, 8, 10];
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = evenCounts[rng.nextInt(evenCounts.length)];
      final d = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
      // 항이 너무 크지 않게
      final a1 = d > 0 ? rng.nextInt(8) + 1 : rng.nextInt(10) + n * d.abs();
      final an = a1 + (n - 1) * d;
      final terms = [for (var i = 0; i < n; i++) a1 + i * d];
      final ends = a1 + an;
      final pairs = n ~/ 2;
      final total = ends * pairs;
      final pairsText = [
        for (var i = 0; i < pairs; i++)
          '(${terms[i]}+${terms[n - 1 - i]})',
      ].join(' + ');

      final kind = rng.nextInt(3);
      final String question;
      if (kind == 0) {
        question =
            '등차수열 ${formatTermList(terms)} 의 합을 구하세요.\n'
            '아래 칸에 처음+마지막, 같은 합의 개수, 수열의 합을 각각 입력하세요.';
      } else if (kind == 1) {
        question =
            '등차수열 ${formatTermList(terms)} (항 $n개)의 합을\n'
            '(처음+마지막) × (같은 합의 개수) 로 구하세요.';
      } else {
        question =
            '다음 등차수열의 합을 간격 짝 지어서 구하세요.\n'
            '${formatTermList(terms)}';
      }

      out.add(
        MathProblem(
          question: question,
          answer: formatSumEvenAnswer(ends: ends, pairs: pairs, sum: total),
          hint:
              '① 처음+마지막  ② 같은 합 개수(= 항 개수÷2)  ③ 곱 = 합',
          explanation:
              '【짝 지어 더하기】\n'
              '항의 개수 n=$n (짝수) → 같은 합 개수 = $n÷2 = $pairs\n'
              '① 처음+마지막 = $a1+$an = $ends\n'
              '   확인: $pairsText\n'
              '   (각 짝의 합이 모두 $ends)\n'
              '② 같은 합의 개수 = $pairs\n'
              '③ 수열의 합 = $ends × $pairs = $total',
        ),
      );
    }
    return out;
  }

  /// 부호가 바뀌는 항 — 부호 전환 · 합 최대 · 0항일 때 이중 n
  List<MathProblem> _generateSignChange(int count) {
    final rng = Random(_seed('SEQ-08'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final kind = rng.nextInt(5);
      if (kind == 0 || kind == 1) {
        // 처음으로 양수/음수가 되는 n
        final increasing = kind == 0;
        final d = (rng.nextInt(4) + 2) * (increasing ? 1 : -1);
        final a1 = (rng.nextInt(12) + 3) * (increasing ? -1 : 1);
        // 0이 끼지 않도록 (별도 유형)
        if (a1 % d.abs() == 0) continue;
        final targetPositive = increasing;
        int n = 1;
        while (n <= 30) {
          final an = a1 + (n - 1) * d;
          if (targetPositive ? an > 0 : an < 0) break;
          n++;
        }
        if (n < 3 || n > 18) continue;
        final direction = increasing ? '증가' : '감소';
        final target = targetPositive ? '양수' : '음수';
        final an = a1 + (n - 1) * d;
        final prev = a1 + (n - 2) * d;
        out.add(
          MathProblem(
            question:
                '첫째항이 $a1, 공차가 $d인 $direction 등차수열에서 '
                '처음으로 $target가 되는 항의 번호 n은?',
            answer: '$n',
            hint: 'aₙ = a+(n−1)d 를 0과 비교',
            explanation:
                'aₙ = $a1+(n−1)×($d)\n'
                'n=$n → aₙ=$an (직전 a${n - 1}=$prev)\n'
                '∴ 처음으로 $target가 되는 n=$n',
          ),
        );
      } else if (kind == 2) {
        // 감소(양→음): 합 최대 n = 마지막 양수 항 번호 (0 없음)
        final dAbs = rng.nextInt(4) + 2;
        final d = -dAbs;
        final a1 = rng.nextInt(14) + 5;
        if (a1 % dAbs == 0) continue; // 0항 제외
        int firstNeg = 1;
        while (firstNeg <= 30) {
          final an = a1 + (firstNeg - 1) * d;
          if (an < 0) break;
          firstNeg++;
        }
        final maxN = firstNeg - 1; // 마지막 양수
        if (maxN < 3 || maxN > 16) continue;
        var sMax = 0;
        for (var i = 1; i <= maxN; i++) {
          sMax += a1 + (i - 1) * d;
        }
        final askSum = rng.nextBool();
        out.add(
          MathProblem(
            question: askSum
                ? '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                    'Sₙ이 최대일 때의 합 Sₙ의 값은?'
                : '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                    'Sₙ이 최대가 되는 n의 값은?',
            answer: askSum ? '$sMax' : '$maxN',
            hint:
                '양수 항을 더할 때만 합↑, 음수 항부터 합↓\n'
                '→ 부호 바뀌기 직전(마지막 양수 항)까지',
            explanation:
                'aₙ=$a1+(n−1)×($d)\n'
                '처음으로 음수: n=$firstNeg '
                '(a$firstNeg=${a1 + (firstNeg - 1) * d})\n'
                '마지막 양수: n=$maxN '
                '(a$maxN=${a1 + (maxN - 1) * d})\n'
                '양수 항을 더하는 동안 합이 커지고,\n'
                '음수 항을 더하면 합이 작아지므로\n'
                'Sₙ 최대는 n=$maxN (그때 합=$sMax)',
          ),
        );
      } else if (kind == 3) {
        // 0이 항으로 포함: S_{k-1}=S_k 둘 다 최대
        final dAbs = rng.nextInt(4) + 2; // 2~5
        final mult = rng.nextInt(5) + 3; // 3~7 → zero index
        final a1 = mult * dAbs;
        final d = -dAbs;
        // a_k = a1+(k-1)d = 0 → k-1 = a1/dAbs = mult → k = mult+1
        final zeroN = mult + 1;
        final lastPos = zeroN - 1;
        final firstNeg = zeroN + 1;
        if (lastPos < 2 || zeroN > 14) continue;
        var sMax = 0;
        for (var i = 1; i <= lastPos; i++) {
          sMax += a1 + (i - 1) * d;
        }
        // S at zero = same
        final ask = rng.nextInt(3);
        if (ask == 0) {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ이 최대가 되는 모든 n을 구하세요.\n'
                  '(작은 수부터 쉼표로, 예: 3,4)',
              answer: '$lastPos,$zeroN',
              hint: '항 중에 0이 있으면 그 직전·직후(0 포함) 합이 같음',
              explanation:
                  '수열: … , a$lastPos=${a1 + (lastPos - 1) * d}, '
                  'a$zeroN=0, a$firstNeg=${a1 + (firstNeg - 1) * d}, …\n'
                  '양수 항까지 합↑, 0을 더해도 합 불변, 음수부터 합↓\n'
                  '∴ S$lastPos = S$zeroN = $sMax (최대)\n'
                  '최대가 되는 n: $lastPos, $zeroN',
            ),
          );
        } else if (ask == 1) {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에는 0인 항이 있습니다.\n'
                  'Sₙ이 최대가 되는 n의 개수는?',
              answer: '2',
              hint: 'aₖ=0이면 S_{k−1}=S_k → 최대 n이 2개',
              explanation:
                  'a$zeroN = $a1+($zeroN−1)×($d) = 0\n'
                  'S$lastPos에 0을 더해도 같으므로\n'
                  'S$lastPos = S$zeroN (둘 다 최대)\n'
                  '∴ 최대가 되는 n의 개수 = 2',
            ),
          );
        } else {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  '처음으로 0이 되는 항의 번호와, '
                  'Sₙ이 최대가 되는 n 중 더 작은 값을 각각 구하면?\n'
                  '(0의 번호, 작은 n 순으로 쉼표)',
              answer: 'pair:$zeroN,$lastPos',
              hint: '0인 항 번호 k → 최대 n은 k−1 과 k',
              explanation:
                  'a$zeroN=0\n'
                  '최대: n=$lastPos, $zeroN\n'
                  '그중 작은 n=$lastPos\n'
                  '답: $zeroN,$lastPos',
            ),
          );
        }
      } else {
        // kind 4: 증가(음→양) — 합 최소 / 또는 부호·합 연결 이해
        final d = rng.nextInt(4) + 2;
        final a1 = -(rng.nextInt(14) + 5);
        if (a1.abs() % d == 0) {
          // 0 포함: 합 최소가 이중
          final zeroN = a1.abs() ~/ d + 1;
          final lastNeg = zeroN - 1;
          if (lastNeg < 2 || zeroN > 14) continue;
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ이 최소가 되는 모든 n을 구하세요.\n'
                  '(작은 수부터 쉼표로)',
              answer: '$lastNeg,$zeroN',
              hint: '음수 항을 더하면 합↓, 0은 불변, 양수부터 합↑',
              explanation:
                  'a$zeroN=0, 그 앞 a$lastNeg=${a1 + (lastNeg - 1) * d}<0\n'
                  '음수까지 합↓, 0 더해도 같음, 양수부터 합↑\n'
                  '∴ 최소 n: $lastNeg, $zeroN',
            ),
          );
        } else {
          int firstPos = 1;
          while (firstPos <= 30) {
            if (a1 + (firstPos - 1) * d > 0) break;
            firstPos++;
          }
          final minN = firstPos - 1; // 마지막 음수
          if (minN < 3 || minN > 16) continue;
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 증가 등차수열에서 '
                  '처음으로 양수가 되는 항의 번호 n과, '
                  'Sₙ이 최소가 되는 n을 차례로 구하세요.\n'
                  '(쉼표로 구분)',
              answer: 'pair:$firstPos,$minN',
              hint: '첫 양수 n=k이면 합 최소는 직전(마지막 음수) k−1',
              explanation:
                  '첫 양수: n=$firstPos '
                  '(a$firstPos=${a1 + (firstPos - 1) * d})\n'
                  '마지막 음수: n=$minN\n'
                  '음수 항을 더하는 동안 합↓, 양수부터 합↑\n'
                  '∴ 최소 n=$minN (= 첫 양수 번호 − 1)',
            ),
          );
        }
      }
    }
    return out;
  }

  /// 등차수열의합2 — Sₙ = n(a₁+aₙ)/2
  List<MathProblem> _generateFirstLastSum(int count) {
    final rng = Random(_seed('SEQ-09'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final kind = rng.nextInt(3);
      if (kind == 0) {
        // a₁, aₙ, n 주어짐
        final n = rng.nextInt(13) + 5; // 5~17 (홀수 포함)
        final d = (rng.nextInt(6) + 1) * (rng.nextBool() ? 1 : -1);
        final a1 = rng.nextInt(16) - 3;
        final an = a1 + (n - 1) * d;
        final numerator = n * (a1 + an);
        if (numerator.isOdd) continue;
        final sum = numerator ~/ 2;
        out.add(
          MathProblem(
            question:
                '첫째항이 $a1, 마지막 항이 $an, 항의 개수가 $n개인 '
                '등차수열의 합 Sₙ을 구하세요.',
            answer: '$sum',
            hint: 'Sₙ = n(a₁+aₙ)/2',
            explanation:
                'Sₙ = n(a₁+aₙ)/2\n'
                '   = $n×($a1+$an)/2\n'
                '   = $n×${a1 + an}/2\n'
                '   = $sum',
          ),
        );
      } else if (kind == 1) {
        // a₁, d, n 주어짐
        final n = rng.nextInt(12) + 5;
        final d = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
        final a1 = rng.nextInt(12) + 1;
        final an = a1 + (n - 1) * d;
        final inner = 2 * a1 + (n - 1) * d;
        final numerator = n * inner;
        if (numerator.isOdd) continue;
        final sum = numerator ~/ 2;
        out.add(
          MathProblem(
            question:
                '첫째항이 $a1, 공차가 $d, 항의 개수가 $n개인 '
                '등차수열의 합 Sₙ을 구하세요.',
            answer: '$sum',
            hint: 'Sₙ = n{2a₁+(n−1)d}/2',
            explanation:
                'aₙ = $a1+($n−1)×($d) = $an\n'
                'Sₙ = n{2a₁+(n−1)d}/2\n'
                '   = $n×{${2 * a1}+${(n - 1) * d}}/2\n'
                '   = $n×$inner/2\n'
                '   = $sum\n'
                '(확인: n(a₁+aₙ)/2 = $n×(${a1 + an})/2 = $sum)',
          ),
        );
      } else {
        // 나열된 짧은 수열 (홀수 개 포함)
        final n = [3, 5, 7, 9][rng.nextInt(4)];
        final d = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
        final a1 = d > 0 ? rng.nextInt(8) + 1 : rng.nextInt(12) + n * d.abs();
        final terms = [for (var i = 0; i < n; i++) a1 + i * d];
        final an = terms.last;
        final numerator = n * (a1 + an);
        if (numerator.isOdd) continue;
        final sum = numerator ~/ 2;
        out.add(
          MathProblem(
            question:
                '등차수열 ${formatTermList(terms)} 의 합을\n'
                '공식 Sₙ = n(a₁+aₙ)/2 로 구하세요.',
            answer: '$sum',
            hint: 'a₁=${terms.first}, aₙ=$an, n=$n',
            explanation:
                'a₁=${terms.first}, aₙ=$an, n=$n\n'
                'Sₙ = $n×(${terms.first}+$an)/2 = $sum',
          ),
        );
      }
    }
    return out;
  }

  /// 합의 최대·최소 — 닫힌 식 [arithmeticPartialSumExtrema] 로 정답 확정
  List<MathProblem> _generatePartialSumExtrema(int count) {
    final rng = Random(_seed('SEQ-10'));
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final kind = rng.nextInt(5);
      if (kind <= 2) {
        // 단일 극값 n (0 없음)
        final wantMax = kind != 2; // 0,1 최대 / 2 최소
        final dAbs = rng.nextInt(4) + 1; // 1~4
        final d = wantMax ? -dAbs : dAbs;
        // a1 크기 조절: 극값 n 이 3~12
        var a1 = (rng.nextInt(12) + 4) * (wantMax ? 1 : -1); // ±4..15
        // 0 항 회피
        if (a1.abs() % dAbs == 0) {
          a1 += wantMax ? 1 : -1;
        }
        final ex = arithmeticPartialSumExtrema(a1: a1, d: d);
        if (ex == null) continue;
        if (ex.hasZeroTerm || ex.ns.length != 1) continue;
        final m = ex.primaryN;
        if (m < 3 || m > 12) continue;
        // 스캔 교차검증
        if (!_verifyExtrema(a1, d, ex)) continue;

        final type = ex.isMaximum ? '최대' : '최소';
        final typeValue = ex.isMaximum ? '최댓값' : '최솟값';
        final am = a1 + (m - 1) * d;
        final askN = rng.nextBool();
        final termsPreview = [
          for (var i = 0; i < (m + 2).clamp(0, 8); i++) a1 + i * d,
        ];
        out.add(
          MathProblem(
            question: askN
                ? '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                    'Sₙ이 $type가 되는 n의 값은?'
                : '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                    'Sₙ의 $typeValue은?',
            answer: askN ? '$m' : '${ex.value}',
            hint: ex.isMaximum
                ? '양수 항을 더할 때만 합↑ → 마지막 양수 항까지'
                : '음수 항을 더할 때만 합↓ → 마지막 음수 항까지',
            explanation:
                'aₙ = $a1+(n−1)×($d)\n'
                '일부: ${formatTermList(termsPreview)}, …\n'
                '${ex.isMaximum ? 'a$m=$am>0 (마지막 양수), a${m + 1}=${a1 + m * d}<0' : 'a$m=$am<0 (마지막 음수), a${m + 1}=${a1 + m * d}>0'}\n'
                '→ Sₙ $type n=$m\n'
                'S$m = $m×($a1+$am)/2 = ${ex.value}',
          ),
        );
      } else if (kind == 3) {
        // 0 포함 최대 (이중 n)
        final dAbs = rng.nextInt(4) + 2; // 2~5
        final q = rng.nextInt(5) + 3; // 마지막 양수 n = 3~7
        final a1 = q * dAbs;
        final d = -dAbs;
        final ex = arithmeticPartialSumExtrema(a1: a1, d: d);
        if (ex == null || !ex.isMaximum || !ex.hasZeroTerm) continue;
        if (ex.ns.length != 2) continue;
        if (!_verifyExtrema(a1, d, ex)) continue;
        final lastPos = ex.ns[0];
        final zeroN = ex.ns[1];
        final sMax = ex.value;
        final ask = rng.nextInt(3);
        if (ask == 0) {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ이 최대가 되는 모든 n을 구하세요.\n'
                  '(작은 수부터 쉼표로)',
              answer: '$lastPos,$zeroN',
              hint: 'aₖ=0이면 Sₖ₋₁=Sₖ → 최대 n이 2개',
              explanation:
                  'a$zeroN = $a1+($zeroN−1)×($d) = 0\n'
                  '양수 항까지 합↑, 0을 더해도 같음, 음수부터 합↓\n'
                  'S$lastPos = S$zeroN = $sMax\n'
                  '∴ 최대 n: $lastPos, $zeroN',
            ),
          );
        } else if (ask == 1) {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ의 최댓값은?',
              answer: '$sMax',
              hint: 'Sₘ = m(a₁+aₘ)/2 (m=마지막 양수 또는 0인 항)',
              explanation:
                  'a$zeroN=0 → 최대 n=$lastPos, $zeroN\n'
                  'S$lastPos = $lastPos×($a1+${a1 + (lastPos - 1) * d})/2 = $sMax',
            ),
          );
        } else {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ이 최대가 되는 n의 개수는?',
              answer: '2',
              hint: '항 중 0이 있으면 최대 n이 2개',
              explanation:
                  'a$zeroN=0 → S$lastPos=S$zeroN\n'
                  '∴ 개수 = 2',
            ),
          );
        }
      } else {
        // 0 포함 최소 (이중 n)
        final dAbs = rng.nextInt(4) + 2;
        final q = rng.nextInt(5) + 3;
        final a1 = -q * dAbs;
        final d = dAbs;
        final ex = arithmeticPartialSumExtrema(a1: a1, d: d);
        if (ex == null || ex.isMaximum || !ex.hasZeroTerm) continue;
        if (ex.ns.length != 2) continue;
        if (!_verifyExtrema(a1, d, ex)) continue;
        final lastNeg = ex.ns[0];
        final zeroN = ex.ns[1];
        final sMin = ex.value;
        final ask = rng.nextBool();
        if (ask) {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ이 최소가 되는 모든 n을 구하세요.\n'
                  '(작은 수부터 쉼표로)',
              answer: '$lastNeg,$zeroN',
              hint: 'aₖ=0이면 Sₖ₋₁=Sₖ → 최소 n이 2개',
              explanation:
                  'a$zeroN = 0\n'
                  '음수 항까지 합↓, 0은 불변, 양수부터 합↑\n'
                  'S$lastNeg = S$zeroN = $sMin\n'
                  '∴ 최소 n: $lastNeg, $zeroN',
            ),
          );
        } else {
          out.add(
            MathProblem(
              question:
                  '첫째항이 $a1, 공차가 $d인 등차수열에서 '
                  'Sₙ의 최솟값은?',
              answer: '$sMin',
              hint: 'Sₘ = m(a₁+aₘ)/2 (m=마지막 음수 또는 0인 항)',
              explanation:
                  'a$zeroN=0 → 최소 n=$lastNeg, $zeroN\n'
                  'S$lastNeg = $lastNeg×($a1+${a1 + (lastNeg - 1) * d})/2 = $sMin',
            ),
          );
        }
      }
    }
    return out;
  }

  /// 생성 정답을 스캔 결과와 교차 검증
  bool _verifyExtrema(int a1, int d, ArithmeticPartialSumExtrema ex) {
    final scanned = _scanExtremaForVerify(a1, d, wantMax: ex.isMaximum);
    if (scanned == null) return false;
    if (scanned.$1 != ex.value) return false;
    if (scanned.$2.length != ex.ns.length) return false;
    for (var i = 0; i < ex.ns.length; i++) {
      if (scanned.$2[i] != ex.ns[i]) return false;
    }
    // 공식 값도 일치
    final m = ex.primaryN;
    final formula = arithmeticPartialSum(a1: a1, n: m, d: d);
    return formula == ex.value;
  }

  (int, List<int>)? _scanExtremaForVerify(
    int a1,
    int d, {
    required bool wantMax,
    int limit = 50,
  }) {
    var sum = 0;
    var best = wantMax ? -0x3fffffff : 0x3fffffff;
    final ns = <int>[];
    for (var n = 1; n <= limit; n++) {
      sum += a1 + (n - 1) * d;
      if (wantMax) {
        if (sum > best) {
          best = sum;
          ns
            ..clear()
            ..add(n);
        } else if (sum == best) {
          ns.add(n);
        }
      } else if (sum < best) {
        best = sum;
        ns
          ..clear()
          ..add(n);
      } else if (sum == best) {
        ns.add(n);
      }
    }
    if (ns.isEmpty || ns.last >= limit) return null;
    return (best, ns);
  }

  /// Sₙ으로 항 — aₙ=Sₙ−Sₙ₋₁ (팁: aₙ=2An+(B−A))
  List<MathProblem> _generateTermFromSumDifference(int count) {
    final rng = Random(_seed('SEQ-11'));
    final out = <MathProblem>[];
    while (out.length < count) {
      // A>0 위주, B는 부호 다양
      final a = rng.nextInt(5) + 1;
      final b = rng.nextInt(17) - 8;
      final n = rng.nextInt(8) + 4; // 4~11
      final askPairSum = out.length >= count ~/ 2;
      final p = rng.nextInt(5) + 3;
      final q = p + rng.nextInt(5) + 1;
      int s(int k) => a * k * k + b * k;
      // aₙ = 2An + (B−A)
      int term(int k) => 2 * a * k + (b - a);
      // 검산: s(k)-s(k-1)
      if (term(n) != s(n) - s(n - 1)) continue;
      if (askPairSum) {
        final answer = term(p) + term(q);
        out.add(
          MathProblem(
            question:
                '등차수열의 합이 Sₙ=${_snExpr(a, b)}일 때, '
                'a$p+a$q의 값은?',
            answer: '$answer',
            hint:
                'aₙ=Sₙ−Sₙ₋₁\n'
                '팁: n²의 계수·n의 계수로 aₙ 식',
            explanation:
                '【기본】 aₙ = Sₙ − Sₙ₋₁\n'
                'a$p = S$p−S${p - 1} = ${s(p)}−${s(p - 1)} = ${term(p)}\n'
                'a$q = S$q−S${q - 1} = ${s(q)}−${s(q - 1)} = ${term(q)}\n'
                '합 = $answer\n\n'
                '【팁】 n²의 계수=$a, n의 계수=$b\n'
                'aₙ=2·$a·n+($b−$a)=${2 * a}n+${b - a}',
          ),
        );
      } else {
        final answer = term(n);
        out.add(
          MathProblem(
            question:
                '등차수열의 합이 Sₙ=${_snExpr(a, b)}일 때, '
                'a$n의 값은?',
            answer: '$answer',
            hint:
                'aₙ=Sₙ−Sₙ₋₁\n'
                '팁: n²의 계수·n의 계수로 aₙ 식',
            explanation:
                '【기본】 a$n = S$n − S${n - 1}\n'
                '  = ${s(n)} − ${s(n - 1)} = $answer\n\n'
                '【팁】 n²의 계수=$a, n의 계수=$b\n'
                '  aₙ = 2·$a·$n+($b−$a) = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// Sₙ=An²+Bn → a₁, d (팁: d=2A, a₁=S₁)
  List<MathProblem> _generateGeneralFromQuadraticSum(int count) {
    final rng = Random(_seed('SEQ-12'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final halfD = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
      final d = halfD * 2;
      final a1 = rng.nextInt(15) - 4;
      final b = a1 - halfD;
      final s1 = halfD + b; // = a1
      if (s1 != a1) continue;
      final kind = rng.nextInt(2);
      final sn = _snExpr(halfD, b);
      out.add(
        MathProblem(
          question: kind == 0
              ? '등차수열의 합이 Sₙ=$sn 이다.\n'
                  'a₁과 공차 d를 구하세요.\n'
                  '(아래 칸에 a₁, d를 각각 입력)'
              : 'Sₙ=$sn 인 등차수열이 있다.\n'
                  '일반항 aₙ을 정하기 위해 첫째항 a₁과 공차 d를 구하세요.',
          answer: formatA1dPair(a1, d),
          hint:
              '빠른 팁: d=2×(n²의 계수),  a₁=S₁\n'
              '(검산: aₙ=Sₙ−Sₙ₋₁)',
          explanation:
              '【빠른 팁】\n'
              '등차 합 Sₙ=n{2a₁+(n−1)d}/2\n'
              '      =(d/2)n² + (a₁−d/2)n\n'
              '∴ n²의 계수 = $halfD = d/2\n'
              '   → d = 2×$halfD = $d\n'
              'S₁ = $s1 = a₁\n\n'
              '【검산 aₙ=Sₙ−Sₙ₋₁】\n'
              'a₁=S₁=$s1\n'
              'a₂=S₂−S₁, … 공차 d=$d\n\n'
              '일반항 aₙ=$a1+(n−1)×$d',
        ),
      );
    }
    return out;
  }

  /// Sₙ 이차+상수 → a₁=S₁−상수항, d=2×(n²의 계수)
  List<MathProblem> _generateGeneralFromShiftedSum(int count) {
    final rng = Random(_seed('SEQ-13'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final halfD = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
      final d = halfD * 2;
      final a1 = rng.nextInt(13) - 3;
      final c = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
      // Sₙ = (d/2)n² + (a₁−d/2)n + C → B = a1 − halfD
      final b = a1 - halfD;
      int s(int k) => halfD * k * k + b * k + c;
      if (s(1) - c != a1) continue;
      final sn = _snExpr(halfD, b, constant: c);
      final s1 = s(1);
      out.add(
        MathProblem(
          question:
              '수열의 합이 Sₙ=$sn 이다.\n'
              '상수항이 있으므로 S₁과 a₁이 다를 수 있다.\n'
              'a₁과 공차 d를 구하세요.\n'
              '(아래 칸에 a₁, d를 각각 입력)',
          answer: formatA1dPair(a1, d),
          hint:
              '상수항 있음 → a₁은 독립 보정\n'
              'd=2×(n²의 계수), a₁=S₁−상수항',
          explanation:
              '【구조】 내림차순 Sₙ에 상수항=$c 있음\n'
              '  → 순수 등차 합 꼴과 다름\n'
              '  a₁은 독립 보정, 2항 이후는 등차\n\n'
              '【계산】\n'
              'n²의 계수=$halfD → d=2×$halfD=$d\n'
              'S₁=$s1, 상수항=$c\n'
              'a₁=S₁−상수항=$s1−($c)=$a1\n\n'
              '【검산】 aₙ=Sₙ−Sₙ₋₁ (n≥2)\n'
              '항: $a1, ${a1 + d}, … (공차 $d)\n'
              '일반항 aₙ=$a1+(n−1)×$d',
        ),
      );
    }
    return out;
  }

  String _snExpr(int a, int b, {int constant = 0}) {
    final parts = <String>[];
    if (a == 1) {
      parts.add('n²');
    } else if (a == -1) {
      parts.add('-n²');
    } else {
      parts.add('${a}n²');
    }
    if (b > 0) {
      parts.add('+ ${b}n');
    } else if (b < 0) {
      parts.add('- ${b.abs()}n');
    }
    if (constant > 0) {
      parts.add('+ $constant');
    } else if (constant < 0) {
      parts.add('- ${constant.abs()}');
    }
    return parts.join(' ');
  }

  /// 등비수열1 — a₁, r, 나열 읽기 + n번째 항
  List<MathProblem> _generateGeometricNthTerm(int count) {
    final rng = Random(_seed('SEQ-14'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final r = [2, 3, -2, 4][rng.nextInt(4)];
      final a1 = rng.nextInt(5) + 1;
      final kind = rng.nextInt(4);
      if (kind == 0) {
        // 첫째항
        final terms = [for (var i = 0; i < 4; i++) a1 * _powInt(r, i)];
        out.add(
          MathProblem(
            question:
                '등비수열 ${formatTermList(terms)} 에서 첫째항 a₁의 값은?',
            answer: '$a1',
            hint: 'a₁ = 수열의 맨 앞 수',
            explanation: '맨 앞 항이 a₁ → $a1',
          ),
        );
      } else if (kind == 1) {
        // 공비
        final terms = [for (var i = 0; i < 4; i++) a1 * _powInt(r, i)];
        out.add(
          MathProblem(
            question:
                '등비수열 ${formatTermList(terms)} 에서 공비 r의 값은?',
            answer: '$r',
            hint: 'r = (다음 항) ÷ (앞 항)',
            explanation:
                'r = ${terms[1]}÷${terms[0]} = $r\n'
                '확인: ${terms[2]}÷${terms[1]} = $r',
          ),
        );
      } else if (kind == 2) {
        // 나열에서 n번째
        final terms = [for (var i = 0; i < 5; i++) a1 * _powInt(r, i)];
        final n = rng.nextInt(3) + 2; // 2~4
        out.add(
          MathProblem(
            question:
                '등비수열 ${formatTermList(terms)} 에서 a$n의 값은?',
            answer: '${terms[n - 1]}',
            hint: '왼쪽부터 n번째 수를 읽거나 aₙ=a₁rⁿ⁻¹',
            explanation:
                '나열: a$n = ${terms[n - 1]}\n'
                '공식: $a1×$r${mmSup(n - 1)} = ${terms[n - 1]}',
          ),
        );
      } else {
        // 공식으로 n번째 (나열 없이 a,r 주어짐)
        final n = rng.nextInt(4) + 4; // 4~7
        final answer = a1 * _powInt(r, n - 1);
        if (answer.abs() > 1200) continue;
        out.add(
          MathProblem(
            question:
                '첫째항이 $a1, 공비가 $r인 등비수열에서 a$n의 값을 구하세요.',
            answer: '$answer',
            hint: 'aₙ = a₁·rⁿ⁻¹',
            explanation:
                'a$n = $a1 × $r${mmSup(n - 1)} = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// 등비중항 — 세 항을 a, ar, ar² 로 두고 풀이
  List<MathProblem> _generateGeometricMean(int count) {
    final rng = Random(_seed('SEQ-15'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final kind = rng.nextInt(3);
      if (kind == 0) {
        // 연속 세 항: a, ar, ar²
        final a = rng.nextInt(8) + 2;
        final r = rng.nextInt(3) + 2;
        final left = a;
        final middle = a * r;
        final right = a * r * r;
        out.add(
          MathProblem(
            question:
                '$left, □, $right 이 등비수열을 이룰 때 '
                '□에 들어갈 양수 등비중항은?',
            answer: '$middle',
            hint: '세 항을 a, ar, ar² 로 두기',
            explanation:
                '【a, ar, ar²】\n'
                '앞 = a = $left\n'
                '뒤 = ar² = $right\n'
                '→ r² = $right÷$left = ${right ~/ left}\n'
                '→ 양수 r = $r\n'
                '가운데 = ar = $left×$r = $middle\n\n'
                '【관계식】 (ar)² = a·ar²\n'
                '  ($middle)² = $left×$right = ${left * right} ✓\n'
                '검산: $middle÷$left = $right÷$middle = $r',
          ),
        );
      } else if (kind == 1) {
        // a, ar, ar² (r 이 √꼴이 아닌 정수 r² 케이스 — 같은 형식)
        final a = (rng.nextInt(5) + 1) * (rng.nextInt(3) + 2);
        final r = [2, 3, 4][rng.nextInt(3)];
        final left = a;
        final right = a * r * r;
        final middle = a * r;
        out.add(
          MathProblem(
            question:
                '세 수 $left, □, $right 가 이 순서로 등비를 이룰 때 '
                '양수 □는?',
            answer: '$middle',
            hint: 'a, ar, ar² → ar²/a = r², □=ar',
            explanation:
                '【a, ar, ar²】\n'
                'a = $left,  ar² = $right\n'
                'r² = $right÷$left = ${r * r}\n'
                '양수 r = $r\n'
                '□ = ar = $left×$r = $middle\n\n'
                '【관계식】 (ar)² = a·ar²\n'
                '  $middle² = $left×$right = ${left * right}',
          ),
        );
      } else {
        // 간격 2: a_n, a_{n+2}, a_{n+4} = A, AR, AR² (R = r²)
        final a = rng.nextInt(4) + 1;
        final r = rng.nextInt(3) + 2;
        final n = rng.nextInt(2) + 1;
        final left = a * _powInt(r, n - 1);
        final mid = a * _powInt(r, n + 1); // n+2
        final right = a * _powInt(r, n + 3); // n+4
        final nMid = n + 2;
        final nRight = n + 4;
        final bigR = r * r; // 세 항 사이의 공비 R = r²
        out.add(
          MathProblem(
            question:
                '등비수열에서 a$n=$left, a$nRight=$right 일 때 '
                '등비중항 a$nMid (양수)의 값은?\n'
                '(항 번호 간격이 2로 같습니다.)',
            answer: '$mid',
            hint: 'aₙ, aₙ₊₂, aₙ₊₄ 를 A, AR, AR² 로',
            explanation:
                '【A, AR, AR²】 (간격 2 → R = r²)\n'
                '세 항 a$n, a$nMid, a$nRight 를\n'
                '  A ,  AR ,  AR²  로 둡니다.\n'
                'A = $left,  AR² = $right\n'
                '→ R² = $right÷$left = ${right ~/ left}\n'
                '→ 양수 R = $bigR\n'
                '가운데 a$nMid = AR = $left×$bigR = $mid\n\n'
                '【관계식】 (AR)² = A·AR²\n'
                '  a$nMid² = a$n × a$nRight\n'
                '  = $left×$right = ${left * right}',
          ),
        );
      }
    }
    return out;
  }

  /// 등비수열의 합
  List<MathProblem> _generateGeometricSum(int count) {
    final rng = Random(_seed('SEQ-16'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final r = rng.nextInt(3) + 2; // 2~4
      final a1 = rng.nextInt(5) + 1;
      final n = rng.nextInt(4) + 3; // 3~6
      // k = a₁/(r−1) 이 정수가 되도록 a₁을 r−1 배수로 맞추면 설명이 깔끔
      final rem = a1 % (r - 1);
      final a1Adj = rem == 0 ? a1 : a1 + (r - 1 - rem);
      final k = a1Adj ~/ (r - 1);
      final sum = a1Adj * (_powInt(r, n) - 1) ~/ (r - 1);
      if (sum > 1200) continue;
      final kind = rng.nextInt(2);
      out.add(
        MathProblem(
          question: kind == 0
              ? '첫째항이 $a1Adj, 공비가 $r인 등비수열의 '
                  '첫 $n개 항의 합 S$n을 구하세요.'
              : '등비수열 (a₁=$a1Adj, r=$r) 에서 S$n의 값은?',
          answer: '$sum',
          hint:
              'Sₙ = a₁(rⁿ−1)/(r−1)\n'
              'k = a₁/(r−1) 이면 Sₙ=k(rⁿ−1)=k rⁿ−k',
          explanation:
              '【공식】 S$n = a₁(rⁿ−1)/(r−1)\n'
              '  = $a1Adj × ($r${mmSup(n)} − 1) / ($r − 1)\n'
              '  = $a1Adj × ${_powInt(r, n) - 1} / ${r - 1}\n'
              '  = $sum\n\n'
              '【계수 k】 k = a₁/(r−1) = $a1Adj/${r - 1} = $k\n'
              '  Sₙ = k(rⁿ−1) = $k($r${mmSup(n)}−1) = $sum\n'
              '  전개: Sₙ = k·rⁿ − k = $k·$rⁿ − $k',
        ),
      );
    }
    return out;
  }

  /// Sₙ으로 등비항 — k=a₁/(r−1), Sₙ=k(rⁿ−1)=krⁿ−k
  List<MathProblem> _generateGeometricTermFromSum(int count) {
    final rng = Random(_seed('SEQ-17'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final r = rng.nextInt(3) + 2; // 2~4
      final k = rng.nextInt(4) + 1; // 1~4
      final a1 = k * (r - 1);
      final n = rng.nextInt(4) + 3; // 3~6
      final answer = a1 * _powInt(r, n - 1);
      final kind = rng.nextInt(3);
      if (kind == 0) {
        // Sₙ = k(rⁿ−1) 꼴 → aₙ
        out.add(
          MathProblem(
            question:
                '등비수열의 합이 Sₙ=$k($rⁿ−1)일 때, a$n의 값을 구하세요.',
            answer: '$answer',
            hint:
                'k = a₁/(r−1) → a₁ = k(r−1)\n'
                'Sₙ=k(rⁿ−1)=k rⁿ−k',
            explanation:
                '【계수 k】 Sₙ=$k($rⁿ−1)\n'
                '  k = a₁/(r−1) = $k\n'
                '  → a₁ = k(r−1) = $k×${r - 1} = $a1,  r=$r\n'
                '  (전개: Sₙ = $k·$rⁿ − $k)\n\n'
                '【aₙ】 a$n = a₁ rⁿ⁻¹ = $a1×$r${mmSup(n - 1)} = $answer\n\n'
                '【검산】 a$n = S$n−S${n - 1}\n'
                '  = $k($r${mmSup(n)}−1)−$k($r${mmSup(n - 1)}−1) = $answer',
          ),
        );
      } else if (kind == 1) {
        // Sₙ = k rⁿ − k 전개형 → a₁
        final sn = _formatGeoSnKrMinusK(k, r);
        out.add(
          MathProblem(
            question:
                '등비수열의 합이 Sₙ=$sn 이다.\n'
                '첫째항 a₁의 값을 구하세요. (r=$r)',
            answer: '$a1',
            hint: 'Sₙ=k rⁿ−k → k=a₁/(r−1)',
            explanation:
                '【꼴】 Sₙ=$sn = $k·$rⁿ − $k\n'
                '  → k=$k,  (rⁿ 계수 = 빼는 수)\n'
                '  k = a₁/(r−1)\n'
                '  a₁ = k(r−1) = $k×${r - 1} = $a1\n\n'
                '검산: Sₙ = a₁(rⁿ−1)/(r−1) = $a1($rⁿ−1)/${r - 1}\n'
                '    = $k($rⁿ−1)',
          ),
        );
      } else {
        // Sₙ = k(rⁿ−1) → 일반항 aₙ 식 (값 대신 계수형 답)
        // 답은 a_n 값 for given n 으로 통일 (주관식 숫자)
        final n2 = rng.nextInt(3) + 2;
        final ans2 = a1 * _powInt(r, n2 - 1);
        out.add(
          MathProblem(
            question:
                'Sₙ=$k($rⁿ−1)인 등비수열에서 a$n2의 값은?',
            answer: '$ans2',
            hint: 'a₁=k(r−1)=$a1, aₙ=a₁ rⁿ⁻¹',
            explanation:
                'k=$k = a₁/(r−1)\n'
                'a₁=$k×${r - 1}=$a1, r=$r\n'
                'a$n2=$a1×$r${mmSup(n2 - 1)}=$ans2\n'
                '(Sₙ=$k·$rⁿ−$k 꼴)',
          ),
        );
      }
    }
    return out;
  }

  /// Sₙ = k·rⁿ − k 표기
  String _formatGeoSnKrMinusK(int k, int r) {
    final rn = r == 1 ? '1ⁿ' : '$rⁿ';
    if (k == 1) return '$rn−1';
    return '$k·$rn−$k';
  }

  /// Sₙ = A·rⁿ − B (A≠B) — 상수 보정 있는 등비 합
  List<MathProblem> _generateGeometricSumArNMinusB(int count) {
    final rng = Random(_seed('SEQ-24'));
    final out = <MathProblem>[];
    final used = <String>{};
    var dupGuard = 0;
    while (out.length < count) {
      final r = rng.nextInt(3) + 2; // 2~4
      final aCoef = rng.nextInt(4) + 1; // rⁿ 계수 = k 역할
      // C ≠ 0 상수 → B = aCoef − C ≠ aCoef
      var c = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
      if (c == 0) c = 1;
      final bConst = aCoef - c; // Sₙ = aCoef·rⁿ − bConst
      if (bConst == aCoef) continue; // a==b 제외 (순수 꼴)

      final a1 = aCoef * (r - 1);
      final snLabel = _formatGeoSnArMinusB(aCoef, r, bConst);
      if (!used.add(snLabel)) {
        // (r, k, C) 조합은 96가지뿐이라 count가 크면 새 조합이 바닥난다.
        // 오래 못 찾으면 "이미 낸 문제" 목록을 비우고 반복을 허용해 반드시 종료.
        if (++dupGuard > 600) {
          used.clear();
          dupGuard = 0;
        }
        continue;
      }

      final kind = rng.nextInt(4);
      if (kind == 0) {
        // a₁ 구하기
        out.add(
          MathProblem(
            question:
                '수열의 합이 Sₙ=$snLabel 이다.\n'
                '이 수열은 등비수열이다. 첫째항 a₁의 값은?',
            answer: '$a1',
            hint:
                'Sₙ=a·rⁿ−b (a≠b) → C=a−b\n'
                'a₁=a(r−1)',
            explanation:
                '【구조】 Sₙ=$snLabel\n'
                '  a=$aCoef, b=$bConst (a≠b), r=$r\n'
                '  C = a−b = $aCoef−($bConst) = $c\n'
                '  Sₙ = $aCoef($rⁿ−1) + $c\n'
                '     = [순수 등비 합] + 상수\n\n'
                '【a₁】 a₁ = a(r−1) = $aCoef×${r - 1} = $a1\n'
                '검산: S₁=${aCoef * r}−($bConst)=${aCoef * r - bConst}\n'
                '  a₁ = S₁−C = ${aCoef * r - bConst}−($c) = $a1',
          ),
        );
      } else if (kind == 1) {
        // 특정 a_n
        final n = rng.nextInt(4) + 2; // 2~5
        final an = a1 * _powInt(r, n - 1);
        if (an.abs() > 2000) continue;
        out.add(
          MathProblem(
            question:
                'Sₙ=$snLabel 인 등비수열에서 a$n의 값은?',
            answer: '$an',
            hint: 'a₁=a(r−1), aₙ=a₁ rⁿ⁻¹',
            explanation:
                '【Sₙ=$snLabel】 a=$aCoef ≠ b=$bConst, r=$r\n'
                'a₁ = $aCoef×${r - 1} = $a1\n'
                'a$n = $a1×$r${mmSup(n - 1)} = $an\n\n'
                '【검산 n≥2】 aₙ=Sₙ−Sₙ₋₁\n'
                '  = ($aCoef·$rⁿ−($bConst))−($aCoef·$rⁿ⁻¹−($bConst))\n'
                '  = $aCoef($r−1)$rⁿ⁻¹\n'
                '  a$n = $aCoef×${r - 1}×$r${mmSup(n - 1)} = $an',
          ),
        );
      } else if (kind == 2) {
        // 공비 r (식에서 읽기) — 또는 a₁,r 중 r 확인 문제
        out.add(
          MathProblem(
            question:
                'Sₙ=$snLabel 로 주어진 등비수열의 공비 r은?',
            answer: '$r',
            hint: 'Sₙ = a·rⁿ − b 에서 밑이 공비',
            explanation:
                'Sₙ=$snLabel\n'
                '  → 꼴 a·rⁿ − b 에서 밑 r=$r\n'
                '  (rⁿ 계수 a=$aCoef, 상수 쪽 b=$bConst, a≠b)\n'
                'a₁=a(r−1)=$a1',
          ),
        );
      } else {
        // 상수 C 구하기
        out.add(
          MathProblem(
            question:
                'Sₙ=$snLabel 을\n'
                'Sₙ = a($rⁿ−1) + C  꼴로 쓸 때 상수 C의 값은?',
            answer: '$c',
            hint: 'a·rⁿ−b = a(rⁿ−1)+(a−b) → C=a−b',
            explanation:
                'Sₙ = $aCoef·$rⁿ − ($bConst)\n'
                '    = $aCoef($rⁿ−1) + ($aCoef−($bConst))\n'
                '    = $aCoef($rⁿ−1) + $c\n'
                '∴ C = a−b = $c\n'
                '(C=0 이면 순수 등비 합 krⁿ−k 꼴)',
          ),
        );
      }
    }
    return out;
  }

  /// Sₙ = A·rⁿ − B 표기 (B는 부호 포함 정리)
  String _formatGeoSnArMinusB(int a, int r, int b) {
    final rn = '$rⁿ';
    final head = a == 1 ? rn : '$a·$rn';
    if (b == 0) return head;
    if (b > 0) return '$head−$b';
    return '$head+${-b}'; // −(음수) = +
  }

  /// 공비 r 구하기
  List<MathProblem> _generateGeometricRatio(int count) {
    final rng = Random(_seed('SEQ-18'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final r = [2, 3, 4, -2, -3][rng.nextInt(5)];
      final a1 = rng.nextInt(6) + 1;
      final kind = rng.nextInt(2);
      if (kind == 0) {
        final start = rng.nextInt(3) + 1; // a1~a3
        final left = a1 * _powInt(r, start - 1);
        final right = left * r;
        if (right.abs() > 900) continue;
        out.add(
          MathProblem(
            question:
                '등비수열에서 a$start=$left, a${start + 1}=$right 입니다. '
                '공비 r을 구하세요.',
            answer: '$r',
            hint: 'r = aₙ₊₁ / aₙ',
            explanation: 'r = $right ÷ $left = $r',
          ),
        );
      } else {
        final terms = [for (var i = 0; i < 4; i++) a1 * _powInt(r, i)];
        if (terms.any((t) => t.abs() > 800)) continue;
        out.add(
          MathProblem(
            question:
                '등비수열 ${formatTermList(terms)} 의 공비 r은?',
            answer: '$r',
            hint: '이웃한 두 곳 이상에서 비를 확인해 보세요.',
            explanation:
                'r = ${terms[1]}÷${terms[0]} = $r\n'
                '확인: ${terms[2]}÷${terms[1]} = $r',
          ),
        );
      }
    }
    return out;
  }

  /// 초항·공비 — a₁, r 4지 객관식
  List<MathProblem> _generateGeometricFirstAndRatio(int count) {
    final rng = Random(_seed('SEQ-19'));
    final out = <MathProblem>[];
    String pairLabel(int a, int rr) => 'a₁=$a, r=$rr';

    // (a₁, r) 조합은 유한하므로(항이 900을 넘지 않는 63쌍 이내),
    // "중복 없이 뽑기"만으로는 count가 조합 수보다 크면 영원히 끝나지 않는다.
    // → 조합 전체를 섞어 한 바퀴 돌고, 다 쓰면 다시 섞어 반복(항상 종료).
    final pool = <(int, int)>[
      for (var a = 1; a <= 9; a++)
        for (final rr in const [2, 3, 4, 5, -2, -3, -4])
          if ([for (var i = 0; i < 4; i++) a * _powInt(rr, i)]
              .every((t) => t.abs() <= 900))
            (a, rr),
    ];
    var cursor = pool.length; // 처음 한 번은 반드시 섞는다
    while (out.length < count) {
      if (cursor >= pool.length) {
        pool.shuffle(rng);
        cursor = 0;
      }
      final (a1, r) = pool[cursor++];
      final terms = [for (var i = 0; i < 4; i++) a1 * _powInt(r, i)];

      final correct = pairLabel(a1, r);
      final altR = r == 2
          ? 3
          : r == 3
              ? 2
              : r == -2
                  ? -3
                  : r == -3
                      ? -2
                      : r == -4
                          ? -3
                          : r == 5
                              ? 4
                              : 2;
      final distractors = <String>[
        pairLabel(a1, -r), // 부호 오류
        pairLabel(a1, altR), // 다른 공비
        pairLabel(terms[1], r), // 둘째 항을 a₁으로
        pairLabel(a1 + 1, r),
        pairLabel(r.abs(), a1), // a₁·r 뒤바꿈
        pairLabel(a1, 1),
        pairLabel(-a1, r),
        pairLabel(a1, r + (r > 0 ? 1 : -1)),
      ];
      final opts = _distinctMcOptions(correct, distractors, rng);
      final ansIdx = opts.indexOf(correct) + 1;

      out.add(
        MathProblem(
          question:
              '등비수열 ${formatTermList(terms)}, … 에서\n'
              '첫째항 a₁과 공비 r을 바르게 짝지은 것은?\n'
              '1. ${opts[0]}\n'
              '2. ${opts[1]}\n'
              '3. ${opts[2]}\n'
              '4. ${opts[3]}',
          answer: '$ansIdx',
          hint: 'a₁=맨 앞, r=(다음)÷(앞)',
          explanation:
              'a₁ = 맨 앞 항 = ${terms[0]}\n'
              'r = ${terms[1]}÷${terms[0]} = $r\n'
              '확인: ${terms[2]}÷${terms[1]} = $r\n'
              '∴ $correct',
          horizontalLayout: true,
          multipleChoiceGridLayout: true,
        ),
      );
    }
    return out;
  }

  /// 합에서 공비
  List<MathProblem> _generateGeometricRatioFromSum(int count) {
    final rng = Random(_seed('SEQ-20'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final r = rng.nextInt(3) + 2; // 2~4
      final a1 = rng.nextInt(5) + 1;
      final n = rng.nextInt(3) + 3; // 3~5
      final sum = a1 * (_powInt(r, n) - 1) ~/ (r - 1);
      if (sum > 900) continue;
      out.add(
        MathProblem(
          question:
              '첫째항이 $a1인 등비수열의 첫 $n개 항의 합이 $sum 입니다.\n'
              '공비 r을 구하세요. (r>1인 자연수)',
          answer: '$r',
          hint: 'Sₙ=a₁(rⁿ−1)/(r−1) 에 r=2,3,… 대입',
          explanation:
              'S$n = $a1(r${mmSup(n)}−1)/(r−1) = $sum\n'
              'r=$r 대입: $a1×(${_powInt(r, n)}−1)/${r - 1} = $sum ✓',
        ),
      );
    }
    return out;
  }

  /// 무한등비급수
  List<MathProblem> _generateInfiniteGeometricSeries(int count) {
    final rng = Random(_seed('SEQ-21'));
    final out = <MathProblem>[];
    final denominators = [2, 3, 4, 5];
    while (out.length < count) {
      final denominator = denominators[rng.nextInt(denominators.length)];
      final sum = (rng.nextInt(6) + 4) * denominator;
      final a1 = sum * (denominator - 1) ~/ denominator;
      if (a1 <= 0) continue;
      out.add(
        MathProblem(
          question:
              '첫째항이 $a1, 공비가 1/$denominator 인 '
              '무한등비급수의 합을 구하세요.',
          answer: '$sum',
          hint: '|r|<1 이면 S = a₁/(1−r)',
          explanation:
              'r=1/$denominator, |r|<1\n'
              'S = $a1 / (1 − 1/$denominator)\n'
              '  = $a1 / (${denominator - 1}/$denominator)\n'
              '  = $sum',
        ),
      );
    }
    return out;
  }

  /// 등비 활용
  List<MathProblem> _generateGeometricApplications(int count) {
    final rng = Random(_seed('SEQ-22'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final start = (rng.nextInt(5) + 2) * 5;
      final ratio = rng.nextBool() ? 2 : 3;
      final steps = rng.nextInt(4) + 3;
      final answer = start * _powInt(ratio, steps);
      if (answer > 5000) continue;
      final kind = rng.nextInt(2);
      out.add(
        MathProblem(
          question: kind == 0
              ? '처음에 $start개인 개체가 매 단계마다 $ratio배가 됩니다.\n'
                  '$steps단계 후의 개수를 구하세요.'
              : '어떤 양이 처음 $start에서 시작하여 '
                  '매 해 $ratio배가 됩니다. $steps년 후 양은?',
          answer: '$answer',
          hint: '등비: 처음 × r의 횟수제곱 (여기 r=$ratio, 횟수=$steps)',
          explanation:
              'a₁=$start, r=$ratio, n=$steps+1번째에 해당\n'
              '또는 변화 $steps번 → $start×$ratio${mmSup(steps)} = $answer',
        ),
      );
    }
    return out;
  }

  /// (1+rate/100)^n 근사값 표 (문제 힌트용, 소수점 3자리 반올림)
  String _compoundPowerHint(int ratePercent, int maxYears) {
    final lines = <String>[];
    final base = 1 + ratePercent / 100.0;
    var pow = 1.0;
    for (var n = 1; n <= maxYears; n++) {
      pow *= base;
      final approx = (pow * 1000).round() / 1000.0;
      final approxStr = approx == approx.roundToDouble()
          ? '${approx.round()}'
          : approx.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
      lines.add('(1+$ratePercent/100)${mmSup(n)} ≈ $approxStr');
    }
    return lines.join('\n');
  }

  double _compoundFactor(int ratePercent, int years) {
    var f = 1.0;
    final base = 1 + ratePercent / 100.0;
    for (var i = 0; i < years; i++) {
      f *= base;
    }
    return f;
  }

  /// 원리합계1 (복리) — r^n 근사값 제시
  List<MathProblem> _generateCompoundAmount(int count) {
    final rng = Random(_seed('SEQ-23'));
    final out = <MathProblem>[];
    // 정확히 떨어지는 케이스 + 근사값 활용 케이스 혼합
    final exactRates = [10, 20, 25];
    final approxRates = [5, 10, 15, 20];
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final useApprox = out.length % 3 != 0; // 약 2/3는 근사값 활용
      if (!useApprox) {
        final principal = (rng.nextInt(8) + 2) * 10000; // 2만~9만
        final rate = exactRates[rng.nextInt(exactRates.length)];
        final years = rng.nextInt(3) + 2; // 2~4
        final numerator = principal * _powInt(100 + rate, years);
        final denominator = _powInt(100, years);
        if (numerator % denominator != 0) continue;
        final amount = numerator ~/ denominator;
        final powerHint = _compoundPowerHint(rate, years);
        out.add(
          MathProblem(
            question:
                '원금 $principal원에 연이율 $rate%로 $years년 동안 '
                '복리로 예금했습니다. 원리합계를 구하세요.\n\n'
                '【참고】\n$powerHint',
            answer: '$amount',
            hint:
                '원리합계 = 원금 × (1+이율)의 기간제곱\n'
                '등비: a₁=원금, r=1+이율',
            explanation:
                '원리합계 = $principal × (1+$rate/100)${mmSup(years)}\n'
                '       = $principal × (${100 + rate}/100)${mmSup(years)}\n'
                '       = $amount\n\n'
                '【등비】 a₁=$principal, r=${100 + rate}/100, n=$years',
          ),
        );
      } else {
        final principal = (rng.nextInt(9) + 2) * 10000; // 2만~10만
        final rate = approxRates[rng.nextInt(approxRates.length)];
        final years = rng.nextInt(4) + 2; // 2~5
        final factor = _compoundFactor(rate, years);
        // 원 단위 반올림
        final amount = (principal * factor).round();
        final powerHint = _compoundPowerHint(rate, years);
        final factorApprox = (factor * 1000).round() / 1000.0;
        final factorStr = factorApprox == factorApprox.roundToDouble()
            ? '${factorApprox.round()}'
            : factorApprox.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
        out.add(
          MathProblem(
            question:
                '원금 $principal원에 연이율 $rate%로 $years년 동안 '
                '복리로 예금했습니다. 원리합계를 구하세요. '
                '(원 단위로 반올림)\n\n'
                '【참고 — (1+이율)ⁿ 근사값】\n$powerHint',
            answer: '$amount',
            hint:
                '원리합계 = 원금 × (1+이율)의 기간제곱\n'
                '주어진 근사값을 활용하세요.',
            explanation:
                '원리합계 ≈ $principal × $factorStr\n'
                '       ≈ $amount (원 단위 반올림)\n\n'
                '【등비】 a₁=$principal, r=1+$rate/100, n=$years\n'
                '원리합계 = a₁ · rⁿ',
          ),
        );
      }
    }
    return out;
  }

  /// 원리합계2 — 물가상승 물건 vs 복리 저축, 최소 연수
  List<MathProblem> _generateCompoundVsInflation(int count) {
    final rng = Random(_seed('SEQ-25'));
    final out = <MathProblem>[];
    final used = <String>{};
    var guard = 0;

    // 미리 검증된 시나리오 풀 (정수/근사 계산이 깔끔한 케이스)
    final scenarios = <({
      int price0,
      int inflation,
      int save,
      int interest,
      int years,
    })>[
      // 저축 8000, 물건 10000, 물가10%, 이율20% → 3년
      (price0: 10000, inflation: 10, save: 8000, interest: 20, years: 3),
      // 저축 10000, 물건 12000, 물가5%, 이율20% → 2년
      (price0: 12000, inflation: 5, save: 10000, interest: 20, years: 2),
      // 저축 50000, 물건 60000, 물가10%, 이율25% → 2년
      (price0: 60000, inflation: 10, save: 50000, interest: 25, years: 2),
      // 저축 20000, 물건 30000, 물가10%, 이율30% → 3년
      (price0: 30000, inflation: 10, save: 20000, interest: 30, years: 3),
      // 저축 40000, 물건 50000, 물가5%, 이율15% → 3년
      (price0: 50000, inflation: 5, save: 40000, interest: 15, years: 3),
      // 저축 15000, 물건 20000, 물가10%, 이율25% → 3년
      (price0: 20000, inflation: 10, save: 15000, interest: 25, years: 3),
      // 저축 25000, 물건 30000, 물가5%, 이율20% → 2년
      (price0: 30000, inflation: 5, save: 25000, interest: 20, years: 2),
      // 저축 10000, 물건 15000, 물가10%, 이율40% → 2년
      (price0: 15000, inflation: 10, save: 10000, interest: 40, years: 2),
    ];

    while (out.length < count && guard < count * 40) {
      guard++;
      final s = scenarios[rng.nextInt(scenarios.length)];
      final key =
          '${s.price0}_${s.inflation}_${s.save}_${s.interest}_${s.years}';
      // 같은 시나리오도 문구 변형으로 일부 허용
      final variant = rng.nextInt(2);
      final qKey = '${key}_$variant';
      if (!used.add(qKey) && used.length > scenarios.length * 2) continue;

      final maxY = (s.years + 2).clamp(3, 6);
      final inflHint = _compoundPowerHint(s.inflation, maxY);
      final intHint = _compoundPowerHint(s.interest, maxY);

      // 연도별 검증 (근사값 반올림 기준)
      var minYears = -1;
      final yearRows = <String>[];
      for (var y = 1; y <= maxY; y++) {
        final price = (s.price0 * _compoundFactor(s.inflation, y)).round();
        final savings = (s.save * _compoundFactor(s.interest, y)).round();
        final ok = savings >= price;
        yearRows.add(
          'n=$y: 물건≈$price, 저축≈$savings ${ok ? '→ 가능' : '→ 부족'}',
        );
        if (ok && minYears < 0) minYears = y;
      }
      if (minYears != s.years) {
        // 시나리오 표와 계산이 어긋나면 스킵
        continue;
      }

      final itemName = ['노트북', '자전거', '카메라', '태블릿', '드론'][rng.nextInt(5)];
      final question = variant == 0
          ? '물건 $itemName의 현재 가격은 ${s.price0}원이고, '
              '물가상승률에 따라 매년 ${s.inflation}%씩 오른다. '
              '지금 ${s.save}원을 연이율 ${s.interest}% 복리로 저축할 때, '
              '이 물건을 사려면 최소한 몇 년이 지나야 하는가?\n\n'
              '【참고 — 물가 (1+${s.inflation}/100)ⁿ 근사】\n$inflHint\n\n'
              '【참고 — 저축 (1+${s.interest}/100)ⁿ 근사】\n$intHint'
          : '현재 ${s.price0}원인 상품 A는 매년 물가가 ${s.inflation}% 상승한다. '
              '원금 ${s.save}원을 연 ${s.interest}% 복리로 예금할 때, '
              '원리합계가 상품 가격 이상이 되는 최소 연수는?\n\n'
              '【참고 — (1+이율)ⁿ 근사값】\n'
              '물가 ${s.inflation}%:\n$inflHint\n\n'
              '저축 ${s.interest}%:\n$intHint';

      out.add(
        MathProblem(
          question: question,
          answer: '${s.years}',
          hint:
              'n년 후: 물건=가격×(1+물가)ⁿ, 저축=원금×(1+이율)ⁿ\n'
              '저축 ≥ 물건이 되는 최소 n',
          explanation:
              'n년 후\n'
              '  물건 가격 ≈ ${s.price0} × (1+${s.inflation}/100)ⁿ\n'
              '  저축액   ≈ ${s.save} × (1+${s.interest}/100)ⁿ\n\n'
              '연도별 비교 (근사·원 단위 반올림):\n'
              '${yearRows.join('\n')}\n\n'
              '∴ 최소 ${s.years}년',
        ),
      );
    }
    return out;
  }

  /// SIG-01: 시그마의 의미 — 표기를 “합의 나열”로 읽는 객관식
  List<MathProblem> _generateSigmaMeaning(int count) {
    final rng = Random(_seed('SIG-01'));
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final kind = rng.nextInt(4);
      late final String sigmaLabel;
      late final String correct;
      late final List<String> wrongs;

      if (kind == 0) {
        // ∑_{k=1}^{n} k
        final n = rng.nextInt(5) + 4; // 4~8
        sigmaLabel = '∑_{k=1}^{$n} k';
        correct = '1+2+…+$n';
        wrongs = [
          '1×2×…×$n',
          '$n+$n+…+$n',
          '0+1+…+${n - 1}',
        ];
      } else if (kind == 1) {
        // ∑_{k=1}^{n} c (상수)
        final n = rng.nextInt(4) + 3; // 3~6
        final c = rng.nextInt(6) + 2;
        sigmaLabel = '∑_{k=1}^{$n} $c';
        correct = List.filled(n, '$c').join('+');
        wrongs = [
          List.generate(n, (i) => '${c + i}').join('+'),
          '1+2+…+$n',
          List.filled(n, '$c').join('×'),
        ];
      } else if (kind == 2) {
        // ∑_{k=1}^{n} ak
        final n = rng.nextInt(3) + 3; // 3~5
        final a = rng.nextInt(3) + 2;
        sigmaLabel = '∑_{k=1}^{$n} ${a}k';
        correct = [for (var k = 1; k <= n; k++) a * k].join('+');
        wrongs = [
          [for (var k = 1; k <= n; k++) a + k].join('+'),
          [for (var k = 0; k < n; k++) a * k].join('+'),
          [for (var k = 1; k <= n; k++) a * k].join('×'),
        ];
      } else {
        // ∑_{k=m}^{n} (k+b) — 시작≠1
        final start = rng.nextInt(2) + 2; // 2~3
        final n = start + rng.nextInt(3) + 2; // start+2 ~ start+4
        final b = rng.nextInt(3) + 1;
        sigmaLabel = '∑_{k=$start}^{$n} (k+$b)';
        correct = [for (var k = start; k <= n; k++) k + b].join('+');
        wrongs = [
          [for (var k = 1; k <= n - start + 1; k++) k + b].join('+'),
          [for (var k = start; k <= n; k++) k].join('+'),
          [for (var k = start; k <= n; k++) k + b].join('×'),
        ];
      }

      if ({correct, ...wrongs}.length < 4) continue;
      final options = <String>[correct, ...wrongs]..shuffle(rng);
      final answer = options.indexOf(correct) + 1;
      out.add(
        MathProblem(
          question:
              '$sigmaLabel 의 의미로 알맞은 것을 고르세요.\n'
              '1. ${options[0]}\n'
              '2. ${options[1]}\n'
              '3. ${options[2]}\n'
              '4. ${options[3]}',
          answer: '$answer',
          hint: 'Σ는 범위의 각 값을 식에 대입해 모두 더한다는 뜻입니다. (곱이 아님)',
          explanation:
              '첨자에 시작값부터 끝값까지 차례로 넣고 더하면\n'
              '$correct 입니다.',
        ),
      );
    }
    return out;
  }

  /// SIG-02: 시그마 전개 — k 대입 후 + 로 늘어쓴 식 고르기
  List<MathProblem> _generateSigmaExpansion(int count) {
    final rng = Random(_seed('SIG-02'));
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final useNonOneStart = out.length >= (count ~/ 2) && rng.nextBool();
      final start = useNonOneStart ? rng.nextInt(2) + 2 : 1; // 1 or 2~3
      final len = rng.nextInt(3) + 3; // 3~5 terms
      final end = start + len - 1;
      final a = rng.nextInt(3) + 2; // 2~4
      final b = rng.nextInt(5); // 0~4
      final expr = b == 0 ? '${a}k' : '${a}k+$b';
      final terms = [for (var k = start; k <= end; k++) a * k + b];
      final correct = terms.join('+');
      // 오답: 시작을 0부터 / a+k+b / b 누락 / 끝 하나 짧음
      final w1 = [
        for (var k = start - 1; k <= end - 1; k++) a * k + b,
      ].join('+');
      final w2 = [for (var k = start; k <= end; k++) a + k + b].join('+');
      final w3 = [for (var k = start; k <= end; k++) a * k].join('+');
      final w4 = [for (var k = start; k < end; k++) a * k + b].join('+');
      final wrongPool = <String>{w1, w2, w3, w4}
        ..remove(correct)
        ..removeWhere((s) => s.isEmpty);
      if (wrongPool.length < 3) continue;
      final wrongs = wrongPool.toList()..shuffle(rng);
      final options = <String>[correct, wrongs[0], wrongs[1], wrongs[2]]
        ..shuffle(rng);
      final answer = options.indexOf(correct) + 1;
      final rangeNote = start == 1 ? '1부터 $end' : '$start부터 $end';
      out.add(
        MathProblem(
          question:
              '∑_{k=$start}^{$end} ($expr)를 전개한 식으로 알맞은 것을 고르세요.\n'
              '1. ${options[0]}\n'
              '2. ${options[1]}\n'
              '3. ${options[2]}\n'
              '4. ${options[3]}',
          answer: '$answer',
          hint: 'k에 $rangeNote까지 순서대로 대입한 뒤 +로 이으세요.',
          explanation:
              'k=$start,$start+1,…,$end 를 대입하면\n'
              '$correct',
        ),
      );
    }
    return out;
  }

  /// SIG-03: 상수의 합 — Σ c = c × (항의 개수)
  List<MathProblem> _generateSigmaConstantSum(int count) {
    final rng = Random(_seed('SIG-03'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final c = rng.nextInt(9) + 2; // 2~10
      // 전반: start=1 (개수=end), 후반: 일반 범위
      final easy = out.length < (count * 2 ~/ 3);
      final start = easy ? 1 : rng.nextInt(4) + 2; // 1 or 2~5
      final span = rng.nextInt(8) + 3; // 3~10
      final end = start + span - 1;
      final terms = end - start + 1;
      final answer = c * terms;
      out.add(
        MathProblem(
          question: '∑_{k=$start}^{$end} $c 의 값을 구하세요.',
          answer: '$answer',
          hint: '상수의 합 = 상수 × 항의 개수. 개수 = 끝 − 시작 + 1',
          explanation:
              '항의 개수 = $end − $start + 1 = $terms\n'
              '합 = $c × $terms = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-19: 항의 개수 — 식과 무관, 범위만 본다
  List<MathProblem> _generateSigmaTermCount(int count) {
    final rng = Random(_seed('SIG-19'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final start = rng.nextInt(12) + 1; // 1~12
      final span = rng.nextInt(16) + 3; // 3~18
      final end = start + span - 1;
      final answer = span;
      final a = rng.nextInt(4) + 2;
      final b = rng.nextInt(6);
      final inner = switch (rng.nextInt(4)) {
        0 => 'k',
        1 => '${rng.nextInt(8) + 2}',
        2 => b == 0 ? '${a}k' : '${a}k+$b',
        _ => 'k²',
      };
      out.add(
        MathProblem(
          question:
              '∑_{k=$start}^{$end} $inner 에서\n'
              '더해지는 항의 개수를 구하세요.',
          answer: '$answer',
          hint: '항의 개수 = 끝 첨자 − 시작 첨자 + 1 (일반항 식과 무관)',
          explanation:
              '개수 = $end − $start + 1 = $answer\n'
              '(일반항 “$inner”는 개수에 영향 없음)',
        ),
      );
    }
    return out;
  }

  /// SIG-04: Σk 계산 — 1부터 n까지 (공식 n(n+1)/2)
  List<MathProblem> _generateSigmaK(int count) {
    final rng = Random(_seed('SIG-04'));
    final out = <MathProblem>[];
    while (out.length < count) {
      // 전반 작은 n(암산), 후반 중간 n(공식 필수)
      final easy = out.length < (count ~/ 3);
      final n = easy
          ? rng.nextInt(6) + 5 // 5~10
          : rng.nextInt(16) + 10; // 10~25
      final answer = _sigmaK(n);
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} k 의 값을 구하세요.',
          answer: '$answer',
          hint: '∑_{k=1}^{n} k = n(n+1)/2  →  $n×${n + 1}/2',
          explanation:
              '∑_{k=1}^{$n} k = $n×${n + 1}/2 = $answer\n'
              '(1+2+…+$n)',
        ),
      );
    }
    return out;
  }

  /// SIG-18: Σk 계산2 — 시작 m≥2, 빼기 공식 집중 (시작 2~5, 끝 10~20)
  List<MathProblem> _generateSigmaKPartialRange(int count) {
    final rng = Random(_seed('SIG-18'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final start = rng.nextInt(4) + 2; // 2~5
      final end = rng.nextInt(11) + 10; // 10~20
      if (end <= start) continue;

      final sumEnd = _sigmaK(end);
      final sumBefore = _sigmaK(start - 1);
      final answer = sumEnd - sumBefore;
      final m1 = start - 1;
      out.add(
        MathProblem(
          question: '∑_{k=$start}^{$end} k 의 값을 구하세요.',
          answer: '$answer',
          hint:
              '∑_{k=$start}^{$end} k = ∑_{k=1}^{$end} k − ∑_{k=1}^{$m1} k\n'
              '공식 n(n+1)/2 는 “1부터”만!',
          explanation:
              '∑_{k=1}^{$end} k = $end×${end + 1}/2 = $sumEnd\n'
              '∑_{k=1}^{$m1} k = $m1×$start/2 = $sumBefore\n'
              '합 = $sumEnd − $sumBefore = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-15: 시그마의 정수배 — Σ(ck)=c×Σk
  List<MathProblem> _generateSigmaConstantMultiple(int count) {
    final rng = Random(_seed('SIG-15'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(10) + 5; // 5~14
      final cAbs = rng.nextInt(5) + 2; // 2~6
      // 후반에 음수 계수 일부 포함
      final useNegative =
          out.length >= (count * 2 ~/ 3) && rng.nextBool();
      final coeff = useNegative ? -cAbs : cAbs;
      final sk = _sigmaK(n);
      final answer = coeff * sk;
      final cStr = coeff >= 0 ? '$coeff' : '($coeff)';
      final ckStr = coeff == -1 ? '-k' : '${coeff}k';
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} $ckStr 의 값을 구하세요.',
          answer: '$answer',
          hint: '∑_{k=1}^{n}(ck) = c × ∑_{k=1}^{n}k = c × n(n+1)/2',
          explanation:
              '∑_{k=1}^{$n} $ckStr = $cStr × ∑_{k=1}^{$n}k\n'
              '∑_{k=1}^{$n} k = $n×${n + 1}/2 = $sk\n'
              '합 = $cStr × $sk = $answer',
        ),
      );
    }
    return out;
  }

  // SIG-17: 범위와 식이 다르지만 같은 수의 합을 나타내는 시그마 찾기 (객관식)
  // - 중복 보기 절대 발생 안 하도록 options.toSet() 체크 (텍스트 중복)
  // - 거듭제곱 합( k², k³ ) 앞쪽에 배치
  // - **중요**: W2 등을 "유효한 다른 shift+조정"으로 만들지 말 것 (그렇게 하면 의미상 정답이 2개가 되어 중복정답 발생).
  //   대신 모두 "틀린" distractor 로 구성 (범위 shift + 조정 누락, 또는 부호 오류).
  // - 해설: 직접 계산 대신 "치환을 통해 같은 항(수)들이 더해진다"는 점을 알기 쉽게 설명
  List<MathProblem> _generateSigmaEquivalentSums(int count) {
    final rng = Random(_seed('SIG-17'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(6) + 4; // 4~9
      // 기본 형태: a*k + b   (a>=1, b 작게). 너무 복잡하지 않게 (거듭제곱 앞)
      final a = rng.nextInt(3) + 1; // 1~3
      final b = rng.nextInt(5) - 2; // -2 ~ 2
      final s = rng.nextInt(3) + 1; // shift 1~3

      // reference (보통 1부터 n)
      final refInside = _formatLinearTerm(a, 0, b);
      final ref = '∑_{k=1}^{$n} $refInside';

      // correct: shift s, term adjusted by -s
      final cStart = 1 + s;
      final cEnd = n + s;
      final correctInside = _formatLinearTerm(a, -s, b);
      final correct = '∑_{k=$cStart}^{$cEnd} $correctInside';

      // wrongs (3개) — 모두 실제로는 ref와 *다른* 값을 의미하도록 구성.
      // (범위만 바꾸고 조정 빠뜨리기 2종 + 부호 반대 1종). "shift 다르게 + 제대로 조정"은 절대 넣지 말 것 (중복 정답 원인).
      final wrongs = <String>[];
      // W1: 범위는 맞췄는데 식 조정 안 함 (가장 흔한 실수)
      wrongs.add('∑_{k=$cStart}^{$cEnd} $refInside');
      // W2: shift량을 다르게(s2) 했는데, 마찬가지로 식 조정은 안 함 (또 다른 흔한 실수, s와 다른 범위라 텍스트도 다름)
      final s2 = (s % 3) + 1;
      final w2Start = 1 + s2;
      final w2End = n + s2;
      wrongs.add('∑_{k=$w2Start}^{$w2End} $refInside');
      // W3: shift 맞는데 delta 부호 반대 (k+s 대신 k-s) → 전혀 다른 범위의 수가 더해짐
      final w3Inside = _formatLinearTerm(a, s, b);
      wrongs.add('∑_{k=$cStart}^{$cEnd} $w3Inside');

      // 4 options: correct + 3 wrongs
      final options = <String>[correct, ...wrongs];
      if (options.toSet().length < 4) continue; // 중복 보기 방지 (사용자 명시 요청)

      options.shuffle(rng);
      final answerIdx = options.indexOf(correct) + 1;

      // 보기 문자열 구성 (1. 2. 3. 4.)
      final q = StringBuffer('$ref 와 같은 값을 나타내는 것은?\n');
      for (var i = 0; i < 4; i++) {
        q.writeln('${i + 1}. ${options[i]}');
      }

      out.add(
        MathProblem(
          question: q.toString().trim(),
          answer: '$answerIdx',
          hint: '범위(아래·위 첨자)와 식 안의 k를 함께 바꿔야 실제 더해지는 수가 같아집니다.',
          explanation: _buildEquivalentExplanation(ref, correct, a, b, s, n),
        ),
      );
    }
    return out;
  }

  // 보기용 선형 항 포맷 (3k-1, k+2, -2k+5, 4 등)
  String _formatLinearTerm(int a, int delta, int b) {
    final effK = a;
    final effC = a * delta + b;

    if (effK == 0) {
      return '$effC';
    }

    final kPart = effK == 1 ? 'k' : (effK == -1 ? '-k' : '${effK}k');

    if (effC == 0) {
      return kPart;
    }

    final sign = effC > 0 ? '+' : '';
    return '$kPart$sign$effC';
  }

  String _buildEquivalentExplanation(
    String ref,
    String correct,
    int a,
    int b,
    int s,
    int n,
  ) {
    final buf = StringBuffer();
    buf.writeln('$ref 와 $correct 는 언뜻 다르게 보이지만,');
    buf.writeln('실제로 더해지는 수들은 같습니다.');
    buf.writeln('');
    buf.writeln('치환: m = k + $s  (또는 k = m − $s)');
    buf.writeln('• k=1 → m=${1 + s}');
    buf.writeln('• k=$n → m=${n + s}');
    buf.writeln('범위: ${1 + s} ~ ${n + s}');
    buf.writeln('');
    final termDesc = _formatLinearTerm(a, 0, b);
    buf.writeln('원래 식 $termDesc 에 k=m−$s 대입');
    buf.writeln('→ ${_formatLinearTerm(a, -s, b)}');
    buf.writeln('');
    buf.writeln('범위만 옮기고 식을 안 고치면 다른 합이 됩니다.');
    buf.writeln('따라서 정답은 $correct 입니다.');
    return buf.toString();
  }

  /// SIG-05: Σk² = n(n+1)(2n+1)/6
  List<MathProblem> _generateSigmaKSquare(int count) {
    final rng = Random(_seed('SIG-05'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final easy = out.length < (count ~/ 3);
      final n = easy
          ? rng.nextInt(4) + 3 // 3~6
          : rng.nextInt(8) + 5; // 5~12
      final answer = _sigmaKSquare(n);
      final twoN1 = 2 * n + 1;
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} k² 의 값을 구하세요.',
          answer: '$answer',
          hint: '∑_{k=1}^{n}k² = n(n+1)(2n+1)/6',
          explanation:
              '∑_{k=1}^{$n} k² = $n×${n + 1}×$twoN1 / 6 = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-06: Σ(ak+b) = aΣk + b n
  List<MathProblem> _generateSigmaLinear(int count) {
    final rng = Random(_seed('SIG-06'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(8) + 5; // 5~12
      final a = rng.nextInt(5) + 2; // 2~6
      // 후반에 음수 상수항 포함
      final b = out.length < (count ~/ 2)
          ? rng.nextInt(6) + 1 // 1~6
          : rng.nextInt(9) - 3; // -3~5
      if (b == 0) continue;
      final sk = _sigmaK(n);
      final answer = a * sk + b * n;
      final bText = b >= 0 ? '+$b' : '$b';
      final bPart = b >= 0 ? '$b×$n' : '($b)×$n';
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} (${a}k$bText)의 값을 구하세요.',
          answer: '$answer',
          hint: '∑_{k=1}^{n}(ak+b) = a∑_{k=1}^{n}k + b∑_{k=1}^{n}1 = a·n(n+1)/2 + bn',
          explanation:
              '∑_{k=1}^{$n}(${a}k$bText) = $a×∑_{k=1}^{$n}k + $bPart\n'
              '∑_{k=1}^{$n}k = $n×${n + 1}/2 = $sk\n'
              '합 = $a×$sk + $bPart = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-07: 시작값이 다른 합 — 다양한 부분 범위 Σk (빼기 + 등차 검산)
  List<MathProblem> _generateSigmaNonOneStart(int count) {
    final rng = Random(_seed('SIG-07'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final start = rng.nextInt(6) + 2; // 2~7
      final span = rng.nextInt(10) + 4; // 4~13 항
      final end = start + span - 1;
      final sumEnd = _sigmaK(end);
      final sumBefore = _sigmaK(start - 1);
      final answer = sumEnd - sumBefore;
      final terms = end - start + 1;
      final pairCheck = terms * (start + end) ~/ 2;
      out.add(
        MathProblem(
          question: '∑_{k=$start}^{$end} k 의 값을 구하세요.',
          answer: '$answer',
          hint:
              '방법A: (1~$end 합) − (1~${start - 1} 합)\n'
              '방법B: 개수×(첫+끝)/2 = $terms×($start+$end)/2',
          explanation:
              '빼기: $sumEnd − $sumBefore = $answer\n'
              '등차검산: $terms×($start+$end)/2 = $pairCheck',
        ),
      );
    }
    return out;
  }

  /// SIG-20: 시그마 분할 — 전체 = 앞 + 뒤 → 뒤 = 전체 − 앞
  List<MathProblem> _generateSigmaSplitSum(int count) {
    final rng = Random(_seed('SIG-20'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final totalEnd = rng.nextInt(10) + 10; // 10~19
      final splitAt = rng.nextInt(totalEnd - 4) + 2; // 2 ~ totalEnd-2
      final totalSum = _sigmaK(totalEnd);
      final headSum = _sigmaK(splitAt);
      final answer = totalSum - headSum;
      final tailStart = splitAt + 1;
      final kind = out.length % 3;

      if (kind == 0) {
        // 전체 합 수치 제공
        out.add(
          MathProblem(
            question:
                '∑_{k=1}^{$totalEnd} k = $totalSum 일 때,\n'
                '∑_{k=$tailStart}^{$totalEnd} k 의 값을 구하세요.',
            answer: '$answer',
            hint: '뒷부분 = 전체 − 앞부분. 앞: ∑_{k=1}^{$splitAt} k',
            explanation:
                '∑_{k=1}^{$splitAt} k = $splitAt×${splitAt + 1}/2 = $headSum\n'
                '뒷부분 = $totalSum − $headSum = $answer',
          ),
        );
      } else if (kind == 1) {
        // 분할 항등식 형태로 제시
        out.add(
          MathProblem(
            question:
                '∑_{k=1}^{$splitAt} k + ∑_{k=$tailStart}^{$totalEnd} k = $totalSum 일 때,\n'
                '∑_{k=$tailStart}^{$totalEnd} k 의 값을 구하세요.',
            answer: '$answer',
            hint: '두 시그마의 합이 전체이므로, 앞 구간을 빼면 됩니다.',
            explanation:
                '앞 ∑_{k=1}^{$splitAt} k = $headSum\n'
                '뒤 = $totalSum − $headSum = $answer',
          ),
        );
      } else {
        // 전체 합을 직접 계산하게 함
        out.add(
          MathProblem(
            question:
                '∑_{k=1}^{$totalEnd} k 를 두 구간으로 나눌 때\n'
                '∑_{k=$tailStart}^{$totalEnd} k 의 값을 구하세요.',
            answer: '$answer',
            hint:
                '전체 = $totalEnd×${totalEnd + 1}/2, '
                '앞 = $splitAt×${splitAt + 1}/2',
            explanation:
                '전체 = $totalSum, 앞 = $headSum\n'
                '뒤 = $totalSum − $headSum = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// SIG-08: 등차수열과 Σ — Sₙ = n(a₁+aₙ)/2
  List<MathProblem> _generateSigmaArithmeticSequence(int count) {
    final rng = Random(_seed('SIG-08'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(8) + 5; // 5~12
      final a1 = rng.nextInt(9) + 1; // 1~9
      final d = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1); // ±1~5, 0 제외
      if (d == 0) continue;
      final last = a1 + (n - 1) * d;
      final answer = n * (a1 + last) ~/ 2;
      final dText = d >= 0 ? '+ (k−1)×$d' : '− (k−1)×${d.abs()}';
      // 시그마 전개 검산
      final viaSigma = n * a1 + d * (n * (n - 1) ~/ 2);
      out.add(
        MathProblem(
          question:
              'aₖ = $a1 $dText 인 등차수열에서\n'
              '∑_{k=1}^{$n} aₖ 의 값을 구하세요.',
          answer: '$answer',
          hint: 'Sₙ = n(a₁ + aₙ)/2 ,  aₙ = a₁+(n−1)d',
          explanation:
              'aₙ = $a1+(${n - 1})×($d) = $last\n'
              'Sₙ = $n×($a1+$last)/2 = $answer\n'
              '(검산 ∑_{k=1}^{n}a_k: n·a₁ + d·n(n−1)/2 = $viaSigma)',
        ),
      );
    }
    return out;
  }

  /// SIG-09: 시그마 성질 — 선형성으로 나눈 식 고르기
  List<MathProblem> _generateSigmaProperties(int count) {
    final rng = Random(_seed('SIG-09'));
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final n = rng.nextInt(7) + 5; // 5~11
      final a = rng.nextInt(4) + 2; // 2~5
      final b = rng.nextInt(6) + 1; // 1~6
      final useMinus = out.length >= (count ~/ 2) && rng.nextBool();
      final bSigned = useMinus ? -b : b;
      final bText = bSigned >= 0 ? '+$bSigned' : '$bSigned';
      final ask = '∑_{k=1}^{$n} (${a}k$bText)';
      final correct = bSigned >= 0
          ? '${a}∑_{k=1}^{n}k + ${bSigned}∑_{k=1}^{n}1'
          : '${a}∑_{k=1}^{n}k − ${bSigned.abs()}∑_{k=1}^{n}1';
      final wrongs = <String>[
        '∑_{k=1}^{n}${a} + ∑_{k=1}^{n}${bSigned.abs()}',
        '${a}∑_{k=1}^{n}1 + ${bSigned.abs()}∑_{k=1}^{n}k',
        '∑_{k=1}^{n}k + ${a + bSigned.abs()}∑_{k=1}^{n}1',
        if (bSigned > 0)
          '${a}∑_{k=1}^{n}k − ${bSigned}∑_{k=1}^{n}1'
        else
          '${a}∑_{k=1}^{n}k + ${bSigned.abs()}∑_{k=1}^{n}1',
      ];
      final options = <String>{correct, ...wrongs}.toList();
      if (options.length < 4) continue;
      options.shuffle(rng);
      final four = options.take(4).toList();
      if (!four.contains(correct)) {
        four[0] = correct;
        four.shuffle(rng);
      }
      final answer = four.indexOf(correct) + 1;
      out.add(
        MathProblem(
          question:
              '$ask 를 성질을 이용해 나눈 식으로 알맞은 것을 고르세요.\n'
              '1. ${four[0]}\n'
              '2. ${four[1]}\n'
              '3. ${four[2]}\n'
              '4. ${four[3]}',
          answer: '$answer',
          hint:
              '같은 범위에서 ∑_{k=1}^{n}(A(k)±B(k))='
              '∑_{k=1}^{n}A(k)±∑_{k=1}^{n}B(k), '
              '∑_{k=1}^{n}cA(k)=c∑_{k=1}^{n}A(k)',
          explanation:
              '$ask = $correct\n(∑_{k=1}^{n}(ak±b) = a∑_{k=1}^{n}k ± b∑_{k=1}^{n}1)',
        ),
      );
    }
    return out;
  }

  /// SIG-10: 오류 찾기 — 올바른 전개식 고르기
  List<MathProblem> _generateSigmaError(int count) {
    final rng = Random(_seed('SIG-10'));
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final n = rng.nextInt(4) + 3; // 3~6 (전개 길이 적당)
      final a = rng.nextInt(3) + 2; // 2~4
      final b = rng.nextInt(5) + 1; // 1~5
      final correctTerms = [for (var k = 1; k <= n; k++) a * k + b];
      // 오답: k=0부터 / 식 a+k+b / 끝 빠짐 / 시작 2부터(끝 초과 포함)
      final wrongStart0 = [for (var k = 0; k < n; k++) a * k + b];
      final wrongFormula = [for (var k = 1; k <= n; k++) a + k + b];
      final wrongEnd = [for (var k = 1; k < n; k++) a * k + b];
      final wrongFrom2 = [for (var k = 2; k <= n + 1; k++) a * k + b];
      final wrongPool = <String>{
        wrongStart0.join('+'),
        wrongFormula.join('+'),
        wrongEnd.join('+'),
        wrongFrom2.join('+'),
      }..remove(correctTerms.join('+'));
      if (wrongPool.length < 3) continue;
      final wrongs = wrongPool.toList()..shuffle(rng);
      final options = <String>[
        correctTerms.join('+'),
        wrongs[0],
        wrongs[1],
        wrongs[2],
      ]..shuffle(rng);
      final answer = options.indexOf(correctTerms.join('+')) + 1;
      out.add(
        MathProblem(
          question:
              '∑_{k=1}^{$n} (${a}k+$b)의 올바른 전개식을 고르세요.\n'
              '1. ${options[0]}\n'
              '2. ${options[1]}\n'
              '3. ${options[2]}\n'
              '4. ${options[3]}',
          answer: '$answer',
          hint: '시작(k=1)·끝(k=$n)·식(${a}k+$b) 대입을 각각 확인',
          explanation:
              'k=1…$n 대입 → ${correctTerms.join('+')}\n'
              '함정: 0부터 시작 / 끝 빠짐 / 식 오류 / 시작 2부터',
        ),
      );
    }
    return out;
  }

  /// SIG-11: Σk³ = [n(n+1)/2]²
  List<MathProblem> _generateSigmaKCubic(int count) {
    final rng = Random(_seed('SIG-11'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final easy = out.length < (count ~/ 3);
      final n = easy
          ? rng.nextInt(3) + 3 // 3~5
          : rng.nextInt(6) + 4; // 4~9
      final sk = _sigmaK(n);
      final answer = sk * sk;
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} k³ 의 값을 구하세요.',
          answer: '$answer',
          hint: '∑_{k=1}^{n}k³ = [n(n+1)/2]² = (∑_{k=1}^{n}k)²',
          explanation:
              '∑_{k=1}^{$n}k = $n×${n + 1}/2 = $sk\n'
              '∑_{k=1}^{$n}k³ = ($sk)² = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-16: 시그마 다항식 (deg≤3) — 항별 Σk³·Σk²·Σk·Σ1
  List<MathProblem> _generateSigmaPolynomial(int count) {
    final rng = Random(_seed('SIG-16'));
    final out = <MathProblem>[];
    while (out.length < count) {
      // 전반: n 작게·항 단순 / 후반: n 조금 크게·항 다양
      final easy = out.length < (count ~/ 2);
      final n = easy
          ? rng.nextInt(3) + 3 // 3~5
          : rng.nextInt(5) + 5; // 5~9
      var a = easy ? rng.nextInt(2) : rng.nextInt(3); // 0~1 or 0~2
      var b = rng.nextInt(3); // 0~2
      var c = rng.nextInt(7) - 2; // -2~4
      var d = rng.nextInt(7) - 3; // -3~3
      // 적어도 2개 항, 최고차 1차 이상
      if (a == 0 && b == 0 && c == 0) {
        c = rng.nextInt(3) + 1;
      }
      // 쉬운 문제는 k³ 또는 k² 중 하나만 (계산량 조절)
      if (easy && a != 0 && b != 0) {
        if (rng.nextBool()) {
          a = 0;
        } else {
          b = 0;
        }
      }
      // 상수 0이면 상수항 없는 경우 허용
      final sk = _sigmaK(n);
      final sk2 = _sigmaKSquare(n);
      final sk3 = _sigmaKCubic(n);
      final answer = a * sk3 + b * sk2 + c * sk + d * n;

      final polyStr = _formatPolyForSigma(a, b, c, d);
      final multiTerm = polyStr.contains('+') ||
          (polyStr.length > 1 && polyStr.substring(1).contains('-'));
      final wrapped = multiTerm ? '($polyStr)' : polyStr;
      final expl = _buildPolyExplanation(a, b, c, d, n, sk3, sk2, sk, answer);
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} $wrapped 의 값을 구하세요.',
          answer: '$answer',
          hint:
              '항별 분리: a∑_{k=1}^{n}k³+b∑_{k=1}^{n}k²+c∑_{k=1}^{n}k+d∑_{k=1}^{n}1\n'
              '∑_{k=1}^{n}k³=[n(n+1)/2]², ∑_{k=1}^{n}k²=n(n+1)(2n+1)/6, ∑_{k=1}^{n}k=n(n+1)/2, ∑_{k=1}^{n}1=n',
          explanation: expl,
        ),
      );
    }
    return out;
  }

  String _formatPolyForSigma(int a, int b, int c, int d) {
    final parts = <String>[];
    if (a != 0) {
      final coef = a == 1 ? '' : (a == -1 ? '-' : '$a');
      parts.add('${coef}k³');
    }
    if (b != 0) {
      final sign = parts.isEmpty ? (b > 0 ? '' : '-') : (b > 0 ? '+' : '-');
      final absb = b.abs();
      final coef = absb == 1 ? '' : '$absb';
      parts.add('$sign${coef}k²');
    }
    if (c != 0) {
      final sign = parts.isEmpty ? (c > 0 ? '' : '-') : (c > 0 ? '+' : '-');
      final absc = c.abs();
      final coef = absc == 1 ? '' : '$absc';
      parts.add('$sign${coef}k');
    }
    if (d != 0) {
      final sign = parts.isEmpty ? (d > 0 ? '' : '-') : (d > 0 ? '+' : '-');
      parts.add('$sign${d.abs()}');
    }
    if (parts.isEmpty) return '0';
    // 첫 항의 + 제거
    var s = parts.join('');
    if (s.startsWith('+')) s = s.substring(1);
    return s;
  }

  String _buildPolyExplanation(int a, int b, int c, int d, int n, int sk3, int sk2, int sk, int ans) {
    final buf = StringBuffer();
    buf.writeln('∑_{k=1}^{n}(${_formatPolyForSigma(a, b, c, d)}) = ');
    final terms = <String>[];
    if (a != 0) terms.add('$a×∑_{k=1}^{n}k³');
    if (b != 0) terms.add('$b×∑_{k=1}^{n}k²');
    if (c != 0) terms.add('$c×∑_{k=1}^{n}k');
    if (d != 0) terms.add('$d×∑_{k=1}^{n}1');
    buf.writeln(terms.join(' + '));
    buf.write(' = ');
    final calcTerms = <String>[];
    if (a != 0) calcTerms.add('$a×$sk3');
    if (b != 0) calcTerms.add('$b×$sk2');
    if (c != 0) calcTerms.add('$c×$sk');
    if (d != 0) calcTerms.add('$d×$n');
    buf.write(calcTerms.join(' + '));
    buf.write(' = $ans');
    return buf.toString();
  }

  /// SIG-12: 홀수 합 — 처음 m개 홀수 = m²
  List<MathProblem> _generateSigmaOddNumbers(int count) {
    final rng = Random(_seed('SIG-12'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final m = rng.nextInt(8) + 3; // 3~10
      final last = 2 * m - 1;
      final answer = m * m;
      final kind = out.length % 3;
      if (kind == 0) {
        out.add(
          MathProblem(
            question: '1+3+5+…+$last (처음 $m개의 홀수)의 합을 구하세요.',
            answer: '$answer',
            hint: '처음 m개의 홀수 합 = m²',
            explanation: '처음 $m개 홀수 합 = $m² = $answer',
          ),
        );
      } else if (kind == 1) {
        out.add(
          MathProblem(
            question: '∑_{k=1}^{$m} (2k−1) 의 값을 구하세요.',
            answer: '$answer',
            hint: '∑_{k=1}^{m}(2k−1) = 2∑_{k=1}^{m}k − ∑_{k=1}^{m}1 = m²',
            explanation:
                '2×${_sigmaK(m)} − $m = ${2 * _sigmaK(m)} − $m = $answer\n'
                '(또는 공식 m² = $answer)',
          ),
        );
      } else {
        // 마지막 항만 주고 m 구하기
        out.add(
          MathProblem(
            question: '1+3+5+…+$last 의 합을 구하세요.',
            answer: '$answer',
            hint: '마지막 항 $last = 2m−1 → m = ($last+1)/2 = $m, 합 = m²',
            explanation: 'm = $m, 합 = $m² = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// SIG-21: 짝수 합 — 처음 m개 짝수 = m(m+1)
  List<MathProblem> _generateSigmaEvenNumbers(int count) {
    final rng = Random(_seed('SIG-21'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final m = rng.nextInt(8) + 3; // 3~10
      final last = 2 * m;
      final answer = m * (m + 1);
      final kind = out.length % 3;
      if (kind == 0) {
        out.add(
          MathProblem(
            question: '2+4+6+…+$last (처음 $m개의 짝수)의 합을 구하세요.',
            answer: '$answer',
            hint: '처음 m개의 짝수 합 = m(m+1)',
            explanation: 'm=$m → 합 = $m×${m + 1} = $answer',
          ),
        );
      } else if (kind == 1) {
        out.add(
          MathProblem(
            question: '∑_{k=1}^{$m} 2k 의 값을 구하세요.',
            answer: '$answer',
            hint: '∑_{k=1}^{m}(2k) = 2×∑_{k=1}^{m}k = m(m+1)',
            explanation:
                '2×${_sigmaK(m)} = $answer\n'
                '(또는 $m×${m + 1} = $answer)',
          ),
        );
      } else {
        out.add(
          MathProblem(
            question: '2+4+6+…+$last 의 합을 구하세요.',
            answer: '$answer',
            hint: '마지막 항 $last = 2m → m = ${last ~/ 2}, 합 = m(m+1)',
            explanation: 'm = $m, 합 = $m×${m + 1} = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// SIG-22: Σk² 정수배 — Σ(ck²) = c×Σk²
  List<MathProblem> _generateSigmaKSquareScaled(int count) {
    final rng = Random(_seed('SIG-22'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(6) + 4; // 4~9
      final cAbs = rng.nextInt(4) + 2; // 2~5
      final useNegative =
          out.length >= (count * 2 ~/ 3) && rng.nextBool();
      final coeff = useNegative ? -cAbs : cAbs;
      final sk2 = _sigmaKSquare(n);
      final answer = coeff * sk2;
      final cStr = coeff >= 0 ? '$coeff' : '($coeff)';
      final term = '${coeff}k²';
      out.add(
        MathProblem(
          question: '∑_{k=1}^{$n} $term 의 값을 구하세요.',
          answer: '$answer',
          hint: '∑_{k=1}^{n}(ck²) = c × ∑_{k=1}^{n}k² = c × n(n+1)(2n+1)/6',
          explanation:
              '∑_{k=1}^{$n} $term = $cStr × ∑_{k=1}^{$n}k²\n'
              '∑_{k=1}^{$n}k² = $n×${n + 1}×${2 * n + 1}/6 = $sk2\n'
              '합 = $cStr × $sk2 = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-23: Σk² 부분범위 — (1~n) − (1~m−1)
  List<MathProblem> _generateSigmaKSquarePartial(int count) {
    final rng = Random(_seed('SIG-23'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final start = rng.nextInt(4) + 2; // 2~5
      final span = rng.nextInt(6) + 3; // 3~8 항
      final end = start + span - 1;
      final sumEnd = _sigmaKSquare(end);
      final sumBefore = _sigmaKSquare(start - 1);
      final answer = sumEnd - sumBefore;
      final m1 = start - 1;
      out.add(
        MathProblem(
          question: '∑_{k=$start}^{$end} k² 의 값을 구하세요.',
          answer: '$answer',
          hint:
              '∑_{k=$start}^{$end} k² = ∑_{k=1}^{$end}k² − ∑_{k=1}^{$m1}k²\n'
              '∑_{k=1}^{n}k² = n(n+1)(2n+1)/6',
          explanation:
              '∑_{k=1}^{$end} k² = $end×${end + 1}×${2 * end + 1}/6 = $sumEnd\n'
              '∑_{k=1}^{$m1} k² = $m1×$start×${2 * m1 + 1}/6 = $sumBefore\n'
              '합 = $sumEnd − $sumBefore = $answer',
        ),
      );
    }
    return out;
  }

  /// SIG-24: 같은 범위에서 두 시그마의 합·차
  List<MathProblem> _generateSigmaSumDifference(int count) {
    final rng = Random(_seed('SIG-24'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(6) + 5; // 5~10
      final a1 = rng.nextInt(3) + 2;
      var b1 = rng.nextInt(7) - 2;
      final a2 = rng.nextInt(3) + 1;
      var b2 = rng.nextInt(7) - 2;
      if (b1 == 0) b1 = 1;
      if (b2 == 0) b2 = -1;
      final b1Text = b1 >= 0 ? '+$b1' : '$b1';
      final b2Text = b2 >= 0 ? '+$b2' : '$b2';
      final isSum = out.length.isEven;

      if (isSum) {
        final coeffK = a1 + a2;
        final coeff1 = b1 + b2;
        final sk = _sigmaK(n);
        final answer = coeffK * sk + coeff1 * n;
        final c1Text = coeff1 >= 0 ? '+$coeff1' : '$coeff1';
        out.add(
          MathProblem(
            question:
                '∑_{k=1}^{$n} (${a1}k$b1Text) + ∑_{k=1}^{$n} (${a2}k$b2Text) 의 값을 구하세요.',
            answer: '$answer',
            hint: '같은 범위 → ∑_{k=1}^{n}A(k)+∑_{k=1}^{n}B(k) = ∑_{k=1}^{n}(A(k)+B(k))',
            explanation:
                '합치면 ∑_{k=1}^{$n}(${coeffK}k$c1Text)\n'
                '= $coeffK×∑_{k=1}^{$n}k + ($coeff1)×∑_{k=1}^{$n}1\n'
                '∑_{k=1}^{$n}k = $sk → $coeffK×$sk + ${coeff1 * n} = $answer',
          ),
        );
      } else {
        final coeffK = a1 - a2;
        final coeff1 = b1 - b2;
        if (coeffK == 0 && coeff1 == 0) continue;
        final sk = _sigmaK(n);
        final answer = coeffK * sk + coeff1 * n;
        final c1Text = coeff1 >= 0 ? '+$coeff1' : '$coeff1';
        final inner = coeffK == 0
            ? '$coeff1'
            : (coeff1 == 0 ? '${coeffK}k' : '${coeffK}k$c1Text');
        out.add(
          MathProblem(
            question:
                '∑_{k=1}^{$n} (${a1}k$b1Text) − ∑_{k=1}^{$n} (${a2}k$b2Text) 의 값을 구하세요.',
            answer: '$answer',
            hint: '같은 범위 → ∑_{k=1}^{n}A(k)−∑_{k=1}^{n}B(k) = ∑_{k=1}^{n}(A(k)−B(k))',
            explanation:
                '빼면 ∑_{k=1}^{$n}($inner)\n'
                '= $coeffK×∑_{k=1}^{$n}k + ($coeff1)×∑_{k=1}^{$n}1\n'
                '∑_{k=1}^{$n}k = $sk → 합 = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// SIG-13: 시그마 첨자 변경 — 치환 후 N 또는 합 구하기
  List<MathProblem> _generateSigmaReindexing(int count) {
    final rng = Random(_seed('SIG-13'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final n = rng.nextInt(6) + 4; // 4~9
      final shift = rng.nextInt(3) + 2; // 2~4
      final mStart = 1 + shift;
      final mEnd = n + shift;
      final kind = out.length % 2;
      if (kind == 0) {
        // N 구하기
        out.add(
          MathProblem(
            question:
                '∑_{m=$mStart}^{$mEnd} (m−$shift) 는\n'
                '∑_{k=1}^{N} k 와 같다. N의 값을 구하세요.',
            answer: '$n',
            hint: 'k = m − $shift 로 치환. m=$mStart→k=1, m=$mEnd→k=$n',
            explanation:
                'k = m − $shift\n'
                'm=$mStart → k=1, m=$mEnd → k=$n\n'
                '∴ ∑_{k=1}^{$n} k 이므로 N = $n',
          ),
        );
      } else {
        // 합의 값 구하기
        final answer = _sigmaK(n);
        out.add(
          MathProblem(
            question: '∑_{m=$mStart}^{$mEnd} (m−$shift) 의 값을 구하세요.',
            answer: '$answer',
            hint: 'k=m−$shift 치환 → ∑_{k=1}^{$n} k = $n($n+1)/2',
            explanation:
                '치환 후 ∑_{k=1}^{$n} k = $n×${n + 1}/2 = $answer',
          ),
        );
      }
    }
    return out;
  }

  /// SIG-14: 합에서 m 구하기 — m(m+1)/2 = S
  List<MathProblem> _generateSigmaFindN(int count) {
    final rng = Random(_seed('SIG-14'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final easy = out.length < (count ~/ 3);
      final n = easy
          ? rng.nextInt(6) + 4 // 4~9
          : rng.nextInt(12) + 8; // 8~19
      final sum = _sigmaK(n);
      final kind = out.length % 3;
      final doubleS = 2 * sum;
      if (kind == 0) {
        out.add(
          MathProblem(
            question: '1부터 m까지의 합이 $sum 일 때 m의 값을 구하세요.',
            answer: '$n',
            hint: 'm(m+1)/2 = $sum  →  m(m+1) = $doubleS',
            explanation:
                'm(m+1) = $doubleS\n'
                'm = $n (연속 자연수 $n×${n + 1})\n'
                '검산: $n×${n + 1}/2 = $sum',
          ),
        );
      } else if (kind == 1) {
        out.add(
          MathProblem(
            question: '∑_{k=1}^{m} k = $sum 일 때 m의 값을 구하세요.',
            answer: '$n',
            hint: '∑_{k=1}^{m}k = m(m+1)/2 = $sum',
            explanation:
                'm(m+1)/2 = $sum\n'
                'm(m+1) = $doubleS → m = $n',
          ),
        );
      } else {
        out.add(
          MathProblem(
            question: 'm(m+1)/2 = $sum 을 만족하는 양의 정수 m은?',
            answer: '$n',
            hint: 'm(m+1) = $doubleS 인 연속 두 자연수를 찾으세요.',
            explanation:
                'm² + m − $doubleS = 0\n'
                '양수 해 m = $n\n'
                '검산: $n×${n + 1}/2 = $sum',
          ),
        );
      }
    }
    return out;
  }

  int _sigmaK(int n) => n * (n + 1) ~/ 2;

  int _sigmaKSquare(int n) => n * (n + 1) * (2 * n + 1) ~/ 6;

  // SIG-16 등에서 사용 (Σk³ = [n(n+1)/2]²)
  int _sigmaKCubic(int n) => (n * (n + 1) ~/ 2) * (n * (n + 1) ~/ 2);

  int _powInt(int base, int exponent) {
    var out = 1;
    for (var i = 0; i < exponent; i++) {
      out *= base;
    }
    return out;
  }

  void _tryAddSystemCandidate(
    List<({int a1, int d, String q1, int v1, String q2})> out, {
    required int a1,
    required int d,
    required String q1,
    required int n1,
    required int n2,
    required String q2,
    required List<int> lhsN,
    required int rhsN,
  }) {
    final v1 = arithmeticTerm(a1: a1, n: n1, dNumerator: d) +
        arithmeticTerm(a1: a1, n: n2, dNumerator: d);
    final lhs = lhsN
        .map((n) => arithmeticTerm(a1: a1, n: n, dNumerator: d))
        .reduce((a, b) => a + b);
    final rhs = arithmeticTerm(a1: a1, n: rhsN, dNumerator: d);
    if (lhs != rhs) return;
    if (v1.abs() > 35) return;
    if (a1.abs() > 8 || d.abs() > 6) return;
    out.add((a1: a1, d: d, q1: q1, v1: v1, q2: q2));
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

  /// SEQ-26 점화식 aₙ₊₁ = f(aₙ)
  List<MathProblem> _generateRecurrence(int count) {
    final out = <MathProblem>[];
    final bank = <MathProblem>[
      MathProblem(
        question: 'a₁=3, aₙ₊₁=aₙ+2 일 때 a₅ 의 값은?',
        answer: '11',
        explanation:
            '【적용공식】 aₙ₊₁=aₙ+2 → 등차, 공차 2\n'
            'a₅=3+2·4=11',
      ),
      MathProblem(
        question: 'a₁=1, aₙ₊₁=2aₙ 일 때 a₄ 의 값은?',
        answer: '8',
        explanation:
            '【적용공식】 aₙ₊₁=2aₙ → 등비, 공비 2\n'
            'a₄=1·2³=8',
      ),
      MathProblem(
        question: 'a₁=5, aₙ₊₁=aₙ−3 일 때 a₁+a₂+a₃ 의 값은?',
        answer: '9',
        explanation: 'a₁=5, a₂=2, a₃=−1 → 합 6? 5+2−1=6',
      ),
      MathProblem(
        question: 'a₁=2, aₙ₊₁=aₙ+4 일 때 aₙ = ? (일반항)',
        answer: '4n−2',
        explanation: '등차 a=2, d=4 → aₙ=2+(n−1)·4=4n−2',
      ),
      MathProblem(
        question: '점화식 aₙ₊₁=3aₙ, a₁=1 일 때 aₙ 은?',
        answer: '3ⁿ⁻¹',
        explanation: '등비 a=1, r=3 → aₙ=3ⁿ⁻¹',
      ),
      MathProblem(
        question: 'a₁=4, aₙ₊₁=aₙ/2 일 때 a₃ 의 값은?',
        answer: '1',
        explanation: 'a₂=2, a₃=1',
      ),
      MathProblem(
        question: 'aₙ₊₁−aₙ=5, a₁=−1 일 때 a₁₀ 은?',
        answer: '44',
        explanation: '공차 5, a₁₀=−1+9·5=44',
      ),
      MathProblem(
        question: 'a₁=3, aₙ₊₁=aₙ+n 일 때 a₃ 는?',
        answer: '6',
        explanation: 'a₂=3+1=4, a₃=4+2=6',
      ),
    ];
    // fix wrong answer in third problem
    bank[2] = MathProblem(
      question: 'a₁=5, aₙ₊₁=aₙ−3 일 때 a₁+a₂+a₃ 의 값은?',
      answer: '6',
      explanation: 'a₁=5, a₂=2, a₃=−1 → 합 6',
    );
    for (var i = 0; i < count; i++) {
      out.add(bank[i % bank.length]);
    }
    return out;
  }

  /// SEQ-27 수학적 귀납법 (개념·단계 4지선다, 정답은 번호)
  List<MathProblem> _generateInduction(int count) {
    final bank = <MathProblem>[
      MathProblem(
        question: '수학적 귀납법의 첫 단계로 알맞은 것은?\n'
            '(답: 번호 1~4)\n'
            '1. n=1 (또는 최소 자연수)에서 성립함을 보인다\n'
            '2. n=k+1에서만 성립을 보인다\n'
            '3. 모든 n을 한 번에 대입한다\n'
            '4. 귀납 가정만 적는다',
        answer: '1',
        explanation:
            '【적용공식】 귀납법: (i) 기초 단계 (ii) 귀납 가정→n+1',
      ),
      MathProblem(
        question: '수학적 귀납법의 두 번째 단계는?\n'
            '(답: 번호 1~4)\n'
            '1. 기초 단계만 반복한다\n'
            '2. n=k에서 성립을 가정하고 n=k+1에서 성립을 보인다\n'
            '3. n=k−1만 확인한다\n'
            '4. 반례를 하나 찾는다',
        answer: '2',
        explanation: '귀납 가정 후 k+1 증명',
      ),
      MathProblem(
        question:
            '1+2+…+n = n(n+1)/2 를 귀납법으로 보일 때, n=k 가정이 쓰이는 곳은?\n'
            '(답: 번호 1~4)\n'
            '1. 기초 단계 n=1 만 확인할 때\n'
            '2. 1+…+(k+1)=(1+…+k)+(k+1) 에서 합을 쪼갤 때\n'
            '3. n을 무한대로 보낼 때\n'
            '4. 공식을 암기할 때',
        answer: '2',
        explanation: '합을 쪼갤 때 가정식을 대입',
      ),
      MathProblem(
        question: '귀납법으로 “모든 자연수 n”에 대해 보이려면 필요한 것은?\n'
            '(답: 번호 1~4)\n'
            '1. 기초 단계만\n'
            '2. 귀납 단계만\n'
            '3. 기초 단계와 귀납 단계 모두\n'
            '4. 한 개의 반례',
        answer: '3',
        explanation: '둘 중 하나만으로는 부족',
      ),
      MathProblem(
        question: 'n≥3 에서 성립하는 명제를 귀납법으로 보일 때 기초 단계는?\n'
            '(답: 번호 1~4)\n'
            '1. n=1 에서 성립을 보인다\n'
            '2. n=2 에서 성립을 보인다\n'
            '3. n=3 에서 성립을 보인다\n'
            '4. n=k 에서 성립을 가정한다',
        answer: '3',
        explanation: '최소값부터 시작',
      ),
      MathProblem(
        question: '귀납 단계에서 “가정”이란?\n'
            '(답: 번호 1~4)\n'
            '1. n=1 만 참이라고 두는 것\n'
            '2. n=k 일 때 명제가 참이라고 두는 것\n'
            '3. n=k+1 만 계산하는 것\n'
            '4. 명제가 거짓이라고 두는 것',
        answer: '2',
        explanation: '그 가정을 써서 n=k+1 을 이끌어 냄',
      ),
    ];
    return [for (var i = 0; i < count; i++) bank[i % bank.length]];
  }
}
