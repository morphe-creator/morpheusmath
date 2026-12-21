import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a01.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a02.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a03.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a04.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a05.dart';
import 'package:morpheusmath/features/math_training/data/high_polynomial_gap_batch_a06.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/synthetic_division_answer.dart';

/// 고1 수학(상) 다항식 (H-POLY-01~31) 생성기.
/// 표기: 유니코드 위첨자. 주관식 숫자 기본, 정의·선택은 객관식.
class HighPolynomialProblemGenerator {
  List<MathProblem> generate(String levelId, int count) {
    final n = int.tryParse(levelId.substring('H-POLY-'.length)) ?? 1;
    final baseSeed = levelId.hashCode;
    final seen = <String>{};
    final out = <MathProblem>[];
    var attempt = 0;
    while (out.length < count && attempt < count * 160) {
      final r = Random(baseSeed + attempt * 61 + n * 17);
      attempt++;
      final p = _one(n, r);
      final key = _stemOf(p.question);
      if (seen.add(key)) out.add(p);
    }
    return mixMathGapA06(
      levelId,
      mixMathGapA05(
        levelId,
        mixMathGapA04(
          levelId,
          mixMathGapA03(levelId, mixMathGapA02(levelId, mixMathGapBatch(levelId, out))),
        ),
      ),
    );
  }

  String _stemOf(String question) {
    final i = question.indexOf('\n1.');
    if (i >= 0) return question.substring(0, i);
    final j = question.indexOf('\n(답:');
    if (j >= 0) return question.substring(0, j);
    return question;
  }

  String _sup(int e) {
    const m = {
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
      '-': '⁻',
    };
    return '$e'.split('').map((d) => m[d] ?? d).join();
  }

  String _x(int e) {
    if (e == 0) return '';
    if (e == 1) return 'x';
    return 'x${_sup(e)}';
  }

  /// 계수 표기 (1x² → x², -1x → −x)
  String _term(int c, int e) {
    if (c == 0) return '';
    final body = e == 0 ? '' : _x(e);
    if (e == 0) return c < 0 ? '−${-c}' : '$c';
    if (c == 1) return body;
    if (c == -1) return '−$body';
    if (c < 0) return '−${-c}$body';
    return '$c$body';
  }

  /// 내림차순 다항식 문자열 (항 사이 +/−)
  String _polyDesc(List<(int c, int e)> terms) {
    final sorted = [...terms]..sort((a, b) => b.$2.compareTo(a.$2));
    final buf = StringBuffer();
    var first = true;
    for (final (c, e) in sorted) {
      if (c == 0) continue;
      final t = _term(c.abs(), e);
      if (first) {
        buf.write(c < 0 ? '−$t' : t);
        first = false;
      } else {
        buf.write(c < 0 ? ' − $t' : ' + $t');
      }
    }
    return buf.isEmpty ? '0' : buf.toString();
  }

  /// 일차 인수 표기: α=0 → x, α>0 → x − α, α<0 → x + |α|
  /// (x − 0 같은 표기 방지)
  String _linearDivisor(int alpha) {
    if (alpha == 0) return 'x';
    if (alpha > 0) return 'x − $alpha';
    return 'x + ${-alpha}';
  }

  MathProblem _one(int n, Random r) {
    switch (n) {
      case 1:
        return _meaning(r);
      case 2:
        return _order(r);
      case 3:
        return _likeTerms(r);
      case 4:
        return _addSub(r);
      case 5:
        return _multiply(r);
      case 6:
        return _identity1(r);
      case 7:
        return _identity2(r);
      case 23:
        return _identity3Quartic(r);
      case 24:
        return _identity4Abc(r);
      case 8:
        return _division(r);
      case 9:
        return _factor1(r);
      case 27:
        return _factorReverseCubes(r);
      case 28:
        return _factorReverseSpecial(r);
      case 10:
        return _factor2(r);
      case 30:
        return _boxEdges(r);
      case 31:
        return _boxCubes(r);
      case 11:
        return _identityEq(r);
      case 12:
        return _undetermined(r);
      case 13:
        return _undetermined2(r);
      case 25:
        return _undetermined3KnownFactor(r);
      case 14:
        return _remainderThm(r);
      case 15:
        return _remainderQuadratic(r);
      case 16:
        return _factorThm(r);
      case 29:
        return _numericalSubstitution(r);
      case 26:
        return _coeffCompareHighDegree(r);
      case 17:
        return _synthetic1(r);
      case 18:
        return _synthetic2(r);
      case 19:
        return _synthetic3(r);
      case 20:
        return _undeterminedCubic(r);
      case 21:
        return _undeterminedQuartic(r);
      case 22:
        return _review(r);
      case 32:
        return _parameterIndependent(r);
      default:
        return _review(r);
    }
  }

  // ── 01 다항식의 뜻 (개념: 항·계수·차수·상수항·최고차항) ──
  MathProblem _meaning(Random r) {
    final mode = r.nextInt(6);
    final a = 1 + r.nextInt(5);
    final b = 1 + r.nextInt(6);
    if (b == 0) {
      // b is 1..6 always
    }
    final c = 1 + r.nextInt(8);
    final deg = 2 + r.nextInt(3); // 2~4
    final bx = b < 1 ? 1 : b;

    if (mode == 0) {
      // 항의 개수 (이론 예1: 2x³+x−1 → 3)
      final poly = r.nextBool()
          ? _polyDesc([(2, 3), (1, 1), (-1, 0)])
          : _polyDesc([(a, deg), (bx, 1), (r.nextBool() ? c : -c, 0)]);
      return MathProblem(
        question: '다항식 $poly 의 항의 개수는?',
        answer: '3',
        explanation:
            '항은 +/− 로 나뉜 각각의 덩어리야.\n'
            '→ 3개',
        horizontalLayout: true,
        hint: '숫자만 입력',
      );
    }

    if (mode == 1) {
      final poly = _polyDesc([(a, deg), (bx, 1), (-c, 0)]);
      return MathProblem(
        question: '다항식 $poly 의 차수는?',
        answer: '$deg',
        explanation:
            '차수 = 가장 높은 지수의 차\n'
            '→ $deg',
        horizontalLayout: true,
        hint: '차수(자연수)만 입력',
      );
    }

    if (mode == 2) {
      final poly = _polyDesc([(a, deg), (-bx, 1), (c, 0)]);
      return MathProblem(
        question: '다항식 $poly 에서 ${_x(deg)} 의 계수는?',
        answer: '$a',
        explanation: '최고차항 ${_term(a, deg)} 의 계수 = $a',
        horizontalLayout: true,
        hint: '계수만 숫자로',
      );
    }

    if (mode == 3) {
      final constC = r.nextBool() ? c : -c;
      final poly = _polyDesc([(a, 3), (bx, 1), (constC, 0)]);
      return MathProblem(
        question: '다항식 $poly 의 상수항은?',
        answer: '$constC',
        explanation: 'x가 없는 항 = 상수항 = $constC',
        horizontalLayout: true,
        hint: '음수면 − 키 사용',
      );
    }

    if (mode == 4) {
      final poly = _polyDesc([(a, deg), (-bx, 1), (c, 0)]);
      return MathProblem(
        question: '다항식 $poly 의 최고차항의 계수는?',
        answer: '$a',
        explanation:
            '최고차항 = ${_term(a, deg)}\n'
            '그 계수 = $a',
        horizontalLayout: true,
        hint: '최고차항 계수만',
      );
    }

    // 단항식 차수
    final monoC = r.nextBool() ? a : -a;
    final monoE = 1 + r.nextInt(4);
    return MathProblem(
      question: '단항식 ${_term(monoC, monoE)} 의 차수는?',
      answer: '$monoE',
      explanation: '단항식의 차수 = 문자의 지수 = $monoE',
      horizontalLayout: true,
    );
  }

  // ── 02 내림차순·오름차순 ──
  MathProblem _order(Random r) {
    // 이론 예: 3x − x² + 1 → −x² + 3x + 1
    if (r.nextInt(4) == 0) {
      final messy = '3x − ${_x(2)} + 1';
      final mode = r.nextInt(3);
      if (mode == 0) {
        return MathProblem(
          question: '다항식 $messy 를 내림차순으로 정리할 때, 최고차항의 계수는?',
          answer: '-1',
          explanation:
              '내림차순: −${_x(2)} + 3x + 1\n'
              '최고차항 −${_x(2)}, 계수 = −1',
          horizontalLayout: true,
          hint: '음수면 − 키',
        );
      }
      if (mode == 1) {
        return MathProblem(
          question: '다항식 $messy 를 내림차순으로 정리할 때, 차수는?',
          answer: '2',
          explanation: '내림차순: −${_x(2)} + 3x + 1 → 차수 2',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '다항식 $messy 를 오름차순으로 정리할 때, 맨 앞 항(상수항)의 값은?',
        answer: '1',
        explanation: '오름차순: 1 + 3x − ${_x(2)}\n맨 앞 = 상수항 1',
        horizontalLayout: true,
      );
    }

    final a = 1 + r.nextInt(4);
    final b = 1 + r.nextInt(5);
    final c = 1 + r.nextInt(6);
    final d = 1 + r.nextInt(3);
    // 최고차 계수를 ±로
    final leadC = r.nextBool() ? -b : b;
    final terms = <(int, int)>[
      (a, 1),
      (leadC, 3),
      (r.nextBool() ? c : -c, 0),
      (d, 2),
    ]..shuffle(r);
    final messy = _joinMessy(terms);
    final desc = _polyDesc(terms);
    final lead = [...terms]..sort((p, q) => q.$2.compareTo(p.$2));
    final leadTerm = lead.firstWhere((t) => t.$1 != 0);
    final mode = r.nextInt(4);

    if (mode == 0) {
      return MathProblem(
        question: '다항식 $messy 를 내림차순으로 정리할 때, 최고차항의 계수는?',
        answer: '${leadTerm.$1}',
        explanation: '내림차순: $desc\n최고차항 계수 = ${leadTerm.$1}',
        horizontalLayout: true,
        hint: '최고차항 계수 (부호 포함)',
      );
    }
    if (mode == 1) {
      return MathProblem(
        question: '다항식 $messy 를 내림차순으로 정리할 때, 차수는?',
        answer: '${leadTerm.$2}',
        explanation: '내림차순: $desc\n차수 = ${leadTerm.$2}',
        horizontalLayout: true,
      );
    }
    if (mode == 2) {
      final constTerm = terms
          .where((t) => t.$2 == 0)
          .fold(0, (s, t) => s + t.$1);
      return MathProblem(
        question: '다항식 $messy 를 오름차순으로 정리할 때, 맨 앞 항(상수항)의 값은?',
        answer: '$constTerm',
        explanation:
            '오름차순: 낮은 차수부터 → 맨 앞이 상수항\n'
            '상수항 = $constTerm\n'
            '(내림차순: $desc)',
        horizontalLayout: true,
        hint: '상수항 (부호 포함)',
      );
    }
    // 내림차순 정리 후 x 계수
    final xCoef = terms.where((t) => t.$2 == 1).fold(0, (s, t) => s + t.$1);
    return MathProblem(
      question: '다항식 $messy 를 내림차순으로 정리한 식에서 x 의 계수는?',
      answer: '$xCoef',
      explanation: '내림차순: $desc\nx 계수 = $xCoef',
      horizontalLayout: true,
      hint: 'x 항 계수만 (부호 포함)',
    );
  }

  String _joinMessy(List<(int, int)> terms) {
    final buf = StringBuffer();
    var first = true;
    for (final (c, e) in terms) {
      if (c == 0) continue;
      final t = _term(c.abs(), e);
      if (first) {
        buf.write(c < 0 ? '−$t' : t);
        first = false;
      } else {
        buf.write(c < 0 ? ' − $t' : ' + $t');
      }
    }
    return buf.toString();
  }

  // ── 03 동류항 정리 ──
  MathProblem _likeTerms(Random r) {
    final mode = r.nextInt(5);

    // 예1: 2x²+3x²+4 → 5x²+4
    if (mode == 0) {
      final a = 1 + r.nextInt(5);
      final b = 1 + r.nextInt(5);
      final c = 1 + r.nextInt(6);
      final poly = '${_term(a, 2)} + ${_term(b, 2)} + $c';
      return MathProblem(
        question: '동류항을 정리하면 $poly = □${_x(2)} + $c 이다. □의 값은?',
        answer: '${a + b}',
        explanation:
            '동류항 ${_x(2)}: 계수 $a + $b = ${a + b}\n'
            '→ ${_term(a + b, 2)} + $c',
        horizontalLayout: true,
        hint: 'x² 계수만 숫자로',
      );
    }

    // 예2: 5x−2x+7x → 10x
    if (mode == 1) {
      final a = 2 + r.nextInt(6);
      final b = 1 + r.nextInt(4);
      final c = 1 + r.nextInt(6);
      final poly = '${_term(a, 1)} − ${_term(b, 1)} + ${_term(c, 1)}';
      final sum = a - b + c;
      return MathProblem(
        question: '동류항을 정리하면 $poly = □x 이다. □의 값은?',
        answer: '$sum',
        explanation: 'x 계수: $a − $b + $c = $sum → ${_term(sum, 1)}',
        horizontalLayout: true,
        hint: 'x 계수 (부호 포함 가능)',
      );
    }

    // 예3: x²−3x+2x²+5 → 3x²−3x+5, x² 계수
    if (mode == 2) {
      final a = 1 + r.nextInt(3);
      final b = 1 + r.nextInt(4);
      final c = 1 + r.nextInt(3);
      final d = 1 + r.nextInt(6);
      // a x² − b x + c x² + d
      final poly = '${_term(a, 2)} − ${_term(b, 1)} + ${_term(c, 2)} + $d';
      return MathProblem(
        question: '동류항을 정리한 식 $poly 에서 ${_x(2)} 의 계수는?',
        answer: '${a + c}',
        explanation:
            '${_x(2)} 동류항: $a + $c = ${a + c}\n'
            'x: −$b, 상수: $d\n'
            '→ ${_polyDesc([(a + c, 2), (-b, 1), (d, 0)])}',
        horizontalLayout: true,
        hint: 'x² 계수만',
      );
    }

    // 상수항 동류항
    if (mode == 3) {
      final a = 1 + r.nextInt(5);
      final p = 2 + r.nextInt(6);
      final q = 1 + r.nextInt(5);
      final poly = '${_term(a, 2)} + $p − $q';
      return MathProblem(
        question: '동류항을 정리하면 $poly = ${_term(a, 2)} + □ 이다. □의 값은?',
        answer: '${p - q}',
        explanation: '상수 동류항: $p − $q = ${p - q}',
        horizontalLayout: true,
        hint: '상수항 (부호 포함)',
      );
    }

    // 세 개 x² 합
    final a = 1 + r.nextInt(4);
    final b = 1 + r.nextInt(4);
    final c = 1 + r.nextInt(4);
    final d = 1 + r.nextInt(5);
    final poly =
        '${_term(a, 2)} + ${_term(b, 1)} + ${_term(c, 2)} − ${_term(d, 1)}';
    return MathProblem(
      question: '동류항을 정리한 식에서 x 의 계수는?  (식: $poly)',
      answer: '${b - d}',
      explanation:
          '${_x(2)}: $a+$c = ${a + c}\n'
          'x: $b−$d = ${b - d}\n'
          '→ ${_polyDesc([(a + c, 2), (b - d, 1)])}',
      horizontalLayout: true,
      hint: 'x 계수만 (부호 포함)',
    );
  }

  // ── 04 덧셈·뺄셈 (개념: 괄호·부호 분배·동류항) ──
  MathProblem _addSub(Random r) {
    // 이론 예: (2x²+x)−(x²−3x) → x²+4x
    if (r.nextInt(5) == 0) {
      final mode = r.nextInt(2);
      if (mode == 0) {
        return MathProblem(
          question: '(2${_x(2)} + x) − (${_x(2)} − 3x) 의 결과에서 x 의 계수는?',
          answer: '4',
          explanation:
              '= 2${_x(2)} + x − ${_x(2)} + 3x\n'
              'x 계수: 1 + 3 = 4\n'
              '→ ${_x(2)} + 4x',
          horizontalLayout: true,
          hint: 'x 계수만 (부호 주의)',
        );
      }
      return MathProblem(
        question: '(2${_x(2)} + x) − (${_x(2)} − 3x) 의 결과에서 ${_x(2)} 의 계수는?',
        answer: '1',
        explanation:
            '${_x(2)}: 2 − 1 = 1\n'
            '→ ${_x(2)} + 4x',
        horizontalLayout: true,
      );
    }

    final a1 = 1 + r.nextInt(4);
    final b1 = r.nextInt(5) - 2;
    final c1 = r.nextInt(7) - 3;
    final a2 = 1 + r.nextInt(4);
    final b2 = r.nextInt(5) - 2;
    final c2 = r.nextInt(7) - 3;
    final p = _polyDesc([(a1, 2), (b1, 1), (c1, 0)]);
    final q = _polyDesc([(a2, 2), (b2, 1), (c2, 0)]);
    final sub = r.nextBool();
    final sa = sub ? a1 - a2 : a1 + a2;
    final sb = sub ? b1 - b2 : b1 + b2;
    final sc = sub ? c1 - c2 : c1 + c2;
    final op = sub ? '−' : '+';
    final result = _polyDesc([(sa, 2), (sb, 1), (sc, 0)]);
    final ask = r.nextInt(3);

    if (ask == 0) {
      return MathProblem(
        question: '($p) $op ($q) 의 결과에서 ${_x(2)} 의 계수는?',
        answer: '$sa',
        explanation:
            '${_x(2)}: $a1 ${sub ? "−" : "+"} $a2 = $sa\n'
            '전체: $result',
        horizontalLayout: true,
        hint: 'x² 계수 (부호 포함)',
      );
    }
    if (ask == 1) {
      return MathProblem(
        question: '($p) $op ($q) 의 결과에서 x 의 계수는?',
        answer: '$sb',
        explanation:
            'x: $b1 ${sub ? "−" : "+"} $b2 = $sb\n'
            '(뺄셈이면 뒤 식 부호 반전)\n'
            '전체: $result',
        horizontalLayout: true,
        hint: 'x 계수 (부호 포함)',
      );
    }
    return MathProblem(
      question: '($p) $op ($q) 의 결과에서 상수항은?',
      answer: '$sc',
      explanation:
          '상수: $c1 ${sub ? "−" : "+"} $c2 = $sc\n'
          '전체: $result',
      horizontalLayout: true,
      hint: '상수항 (부호 포함)',
    );
  }

  // ── 05 곱셈 (분배·전개 후 계수) ──
  MathProblem _multiply(Random r) {
    const formula = '(ax + b)(x + c) = ax² + (ac + b)x + bc';
    // 이론 예: (2x+3)(x+1) = 2x²+5x+3
    if (r.nextInt(5) == 0) {
      final ask = r.nextInt(3);
      const full = '전체 전개식: 2x² + 5x + 3';
      if (ask == 0) {
        return MathProblem(
          question: '(2x + 3)(x + 1) 을 전개한 식에서 ${_x(2)} 의 계수는?',
          answer: '2',
          explanation: HighGeometryExplanation.build(
            formula: formula,
            steps: ['x² 항은 2x × x', '2x × x = 2x² 이므로 계수는 2'],
            solutionSteps: '2x × x = 2${_x(2)} → 계수 2\n$full',
          ),
          horizontalLayout: true,
        );
      }
      if (ask == 1) {
        return MathProblem(
          question: '(2x + 3)(x + 1) 을 전개한 식에서 x 의 계수는?',
          answer: '5',
          explanation: HighGeometryExplanation.build(
            formula: formula,
            steps: ['x 항은 2x × 1 과 3 × x', '2x + 3x = 5x 이므로 계수는 5'],
            solutionSteps: '2x×1 + 3×x = 2x + 3x = 5x\n$full',
          ),
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '(2x + 3)(x + 1) 을 전개한 식에서 상수항은?',
        answer: '3',
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: ['상수항은 두 상수의 곱', '3 × 1 = 3'],
          solutionSteps: '3 × 1 = 3\n$full',
        ),
        horizontalLayout: true,
      );
    }

    final a = 1 + r.nextInt(3);
    final b = r.nextInt(5) - 1; // -1~3, avoid 0 sometimes
    final bb = b == 0 ? 2 : b;
    final c = r.nextInt(5) - 1;
    final cc = c == 0 ? 1 : c;
    // (ax+b)(x+c)
    final left =
        '(${_term(a, 1)}${bb >= 0 ? ' + $bb' : ' − ${-bb}'})(x${cc >= 0 ? ' + $cc' : ' − ${-cc}'})';
    final mid = a * cc + bb;
    final constT = bb * cc;
    final ask = r.nextInt(3);
    final fullExp = '전체 전개식: ${_polyDesc([(a, 2), (mid, 1), (constT, 0)])}';
    if (ask == 0) {
      return MathProblem(
        question: '$left 을 전개한 식에서 ${_x(2)} 의 계수는?',
        answer: '$a',
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: ['x² 항은 ${_term(a, 1)} × x', '계수는 $a × 1 = $a'],
          solutionSteps: '최고차: $a × 1 = $a\n$fullExp',
        ),
        horizontalLayout: true,
      );
    }
    if (ask == 1) {
      return MathProblem(
        question: '$left 을 전개한 식에서 x 의 계수는?',
        answer: '$mid',
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: [
            'x 항은 ${_term(a, 1)} × ($cc) 와 ($bb) × x',
            '$a×($cc) + ($bb) = $mid',
          ],
          solutionSteps: 'x 항: $a×($cc) + ($bb)×1 = $mid\n$fullExp',
        ),
        horizontalLayout: true,
        hint: 'x 계수 (부호 포함)',
      );
    }
    return MathProblem(
      question: '$left 을 전개한 식에서 상수항은?',
      answer: '$constT',
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: ['상수항은 두 상수의 곱', '($bb) × ($cc) = $constT'],
        solutionSteps: '상수: ($bb)×($cc) = $constT\n$fullExp',
      ),
      horizontalLayout: true,
      hint: '상수항 (부호 포함)',
    );
  }

  // ── 06 곱셈공식 1: (a±b)², 합차, (a+b+c)² — 올바른 전개식 객관식 ──
  MathProblem _identity1(Random r) {
    final k = 2 + r.nextInt(11); // 2~12
    final mode = r.nextInt(6);

    if (mode == 0) {
      final correct = 'x${_sup(2)} + ${2 * k}x + ${k * k}';
      return _mcExpandedForm(
        r: r,
        stem: '(x + $k)${_sup(2)} 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(2)} − ${2 * k}x + ${k * k}',
          'x${_sup(2)} + ${k}x + ${k * k}',
          'x${_sup(2)} + ${2 * k}x − ${k * k}',
          'x${_sup(2)} + ${2 * k}x + $k',
        ],
        explanation:
            '【전체 전개】 (x+$k)² = (x+$k)(x+$k)\n'
            '  = x·x + x·$k + $k·x + $k·$k\n'
            '  = x² + ${k}x + ${k}x + ${k * k}\n\n'
            '【같은 꼴 합치기】\n'
            '  ${k}x + ${k}x = ${2 * k}x\n\n'
            '【정리】 x² + ${2 * k}x + ${k * k}\n'
            '  (= a² + 2ab + b², a=x, b=$k)\n\n'
            '※ 교차항 두 개가 같은 부호라 합쳐져 2ab 가 돼.',
        hint: '중간항 2ab',
      );
    }
    if (mode == 1) {
      final correct = 'x${_sup(2)} − ${2 * k}x + ${k * k}';
      return _mcExpandedForm(
        r: r,
        stem: '(x − $k)${_sup(2)} 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(2)} + ${2 * k}x + ${k * k}',
          'x${_sup(2)} − ${2 * k}x − ${k * k}',
          'x${_sup(2)} − ${k}x + ${k * k}',
          'x${_sup(2)} − ${2 * k}x + $k',
        ],
        explanation:
            '【전체 전개】 (x−$k)² = (x−$k)(x−$k)\n'
            '  = x·x + x·(−$k) + (−$k)·x + (−$k)(−$k)\n'
            '  = x² − ${k}x − ${k}x + ${k * k}\n\n'
            '【같은 꼴 합치기】\n'
            '  −${k}x − ${k}x = −${2 * k}x\n\n'
            '【정리】 x² − ${2 * k}x + ${k * k}\n'
            '  (= a² − 2ab + b²)\n\n'
            '※ 교차항 부호가 둘 다 − 이므로 중간항 −2ab.',
      );
    }
    if (mode == 2) {
      final correct = 'x${_sup(2)} − ${k * k}';
      return _mcExpandedForm(
        r: r,
        stem: '(x + $k)(x − $k) 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(2)} + ${k * k}',
          'x${_sup(2)} − ${2 * k}x − ${k * k}',
          'x${_sup(2)} + ${2 * k}x − ${k * k}',
          'x${_sup(2)} − ${k}x − ${k * k}',
        ],
        explanation:
            '【전체 전개】 (x+$k)(x−$k)\n'
            '  = x·x + x·(−$k) + $k·x + $k·(−$k)\n'
            '  = x² − ${k}x + ${k}x − ${k * k}\n\n'
            '【상쇄(삭제)】\n'
            '  (−${k}x) + (${k}x) = 0\n'
            '  ← 부호 반대 교차항이 항상 쌍으로 사라짐\n\n'
            '【정리】 x² − ${k * k}\n'
            '  (= a² − b²)\n\n'
            '※ 합차 공식: 중간항이 반드시 상쇄돼.',
        hint: '중간항 상쇄',
      );
    }
    if (mode == 3) {
      // (a+b+c)²
      final correct =
          'a${_sup(2)} + b${_sup(2)} + c${_sup(2)} + 2ab + 2bc + 2ca';
      return _mcExpandedForm(
        r: r,
        stem: '(a + b + c)${_sup(2)} 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'a${_sup(2)} + b${_sup(2)} + c${_sup(2)} − 2ab − 2bc − 2ca',
          'a${_sup(2)} + b${_sup(2)} + c${_sup(2)} + ab + bc + ca',
          'a${_sup(2)} + b${_sup(2)} + c${_sup(2)} + 2ab + 2bc − 2ca',
          '(a + b + c)(a${_sup(2)} + b${_sup(2)} + c${_sup(2)})',
        ],
        explanation:
            '【전체 전개】 (a+b+c)² = (a+b+c)(a+b+c)\n\n'
            '  a·a = a²\n'
            '  a·b = ab,  a·c = ac\n'
            '  b·a = ab,  b·b = b²,  b·c = bc\n'
            '  c·a = ac,  c·b = bc,  c·c = c²\n\n'
            '【같은 꼴 합치기】\n'
            '  제곱: a², b², c²\n'
            '  ab: a·b + b·a = 2ab\n'
            '  bc: b·c + c·b = 2bc\n'
            '  ca: c·a + a·c = 2ca\n\n'
            '【정리】\n'
            '  a²+b²+c² + 2ab+2bc+2ca\n\n'
            '※ 서로 다른 두 문자의 곱은\n'
            '  항상 두 번 나와 계수 2.\n'
            '  (삭제되는 항 없음 — 모두 같은 부호)',
        hint: '제곱 + 2×교차',
      );
    }
    if (mode == 4) {
      final correct =
          'x${_sup(2)} + y${_sup(2)} + z${_sup(2)} + 2xy + 2yz + 2zx';
      return _mcExpandedForm(
        r: r,
        stem: '(x + y + z)${_sup(2)} 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(2)} + y${_sup(2)} + z${_sup(2)} − 2xy − 2yz − 2zx',
          'x${_sup(2)} + y${_sup(2)} + z${_sup(2)} + xy + yz + zx',
          'x${_sup(2)} + y${_sup(2)} + z${_sup(2)} + 2xy + 2yz',
          'x${_sup(2)} + y${_sup(2)} + z${_sup(2)} + 3xyz',
        ],
        explanation:
            '【전체 전개】 (x+y+z)(x+y+z)\n'
            '  제곱항: x², y², z²\n'
            '  교차: xy+yx=2xy, yz+zy=2yz, zx+xz=2zx\n\n'
            '【정리】\n'
            '  x²+y²+z² + 2xy+2yz+2zx\n\n'
            '※ (a+b+c)² 와 동일한 구조.\n'
            '  교차항은 상쇄되지 않고 2배가 돼.',
      );
    }
    final n = 1 + r.nextInt(10);
    final val = (n + k) * (n + k);
    return _mcExpandedForm(
      r: r,
      stem: 'x=$n 일 때 (x + $k)${_sup(2)} 의 값은?',
      correct: '$val',
      distractors: [
        '${n * n + k * k}',
        '${n + k}',
        '${2 * n * k}',
        '${n * n + 2 * n * k}',
      ],
      explanation: '($n+$k)² = ${n + k}² = $val',
      hint: '괄호 안을 더한 뒤 제곱',
    );
  }

  /// 전개 결과 객관식 (정답 식 + 오답 3개 섞기)
  MathProblem _mcExpandedForm({
    required Random r,
    required String stem,
    required String correct,
    required List<String> distractors,
    required String explanation,
    String? hint,
  }) {
    // 제공된 오답을 가능한 한 모두 사용해, 앞의 세 개만 자르면서 생기던
    // 동일 보기·형식만 바꾼 패딩 보기를 피한다.
    final opts = <String>[correct, ...distractors];
    final unique = <String>[];
    for (final o in opts) {
      if (!unique.contains(o)) unique.add(o);
    }
    var pad = 0;
    while (unique.length < 4) {
      pad++;
      // 기존 호출부의 오답 수가 부족한 예전 유형을 위한 최후의 호환 처리.
      // 곱셈공식 유형은 호출부에서 4개 이상의 서로 다른 오답을 제공한다.
      unique.add(pad.isOdd ? '$correct + 0' : '0·($correct)');
    }
    final four = unique.take(4).toList()..shuffle(r);
    final correctIdx = four.indexOf(correct) + 1;
    final buf = StringBuffer()
      ..writeln(stem)
      ..writeln('(답: 번호 1~4)\n');
    for (var i = 0; i < four.length; i++) {
      buf.writeln('${i + 1}. ${four[i]}');
    }
    return MathProblem(
      question: buf.toString().trim(),
      answer: '$correctIdx',
      explanation: explanation,
      horizontalLayout: false,
      hint: hint,
    );
  }

  // ── 23 곱셈공식 3: (a²±ab+b²) 전개 → 올바른 전개식 찾기 ──
  // (a²+ab+b²)(a²−ab+b²) = a⁴ + a²b² + b⁴
  MathProblem _identity3Quartic(Random r) {
    final mode = r.nextInt(6);
    final k = 2 + r.nextInt(6); // 2..7
    final letters = [
      ['a', 'b'],
      ['x', 'y'],
      ['p', 'q'],
      ['m', 'n'],
    ];
    final pair = letters[r.nextInt(letters.length)];
    final A = pair[0];
    final B = pair[1];

    if (mode == 0) {
      final correct = '$A${_sup(4)} + $A${_sup(2)}$B${_sup(2)} + $B${_sup(4)}';
      return _mcExpandedForm(
        r: r,
        stem:
            '($A${_sup(2)} + $A$B + $B${_sup(2)})'
            '($A${_sup(2)} − $A$B + $B${_sup(2)}) 을 전개한 식은?',
        correct: correct,
        distractors: [
          '$A${_sup(4)} − $A${_sup(2)}$B${_sup(2)} + $B${_sup(4)}',
          '$A${_sup(4)} + 2$A${_sup(2)}$B${_sup(2)} + $B${_sup(4)}',
          '$A${_sup(4)} + $A${_sup(3)}$B + $A$B${_sup(3)} + $B${_sup(4)}',
          '$A${_sup(4)} − 2$A${_sup(2)}$B${_sup(2)} + $B${_sup(4)}',
        ],
        explanation:
            '【전체 전개】\n'
            '($A²+$A$B+$B²)($A²−$A$B+$B²)\n'
            '= a²(a²−ab+b²) + ab(a²−ab+b²) + b²(a²−ab+b²)\n\n'
            '  a²·a² = a⁴\n'
            '  a²·(−ab) = −a³b\n'
            '  a²·b² = a²b²\n'
            '  ab·a² = a³b\n'
            '  ab·(−ab) = −a²b²\n'
            '  ab·b² = ab³\n'
            '  b²·a² = a²b²\n'
            '  b²·(−ab) = −ab³\n'
            '  b²·b² = b⁴\n\n'
            '【상쇄(삭제)되는 항 — 쌍으로 0】\n'
            '  (−a³b) + (a³b) = 0\n'
            '  (ab³) + (−ab³) = 0\n'
            '  (a²b²) + (−a²b²) = 0  ← 남는 a²b² 하나\n'
            '    (a²·b², ab·(−ab), b²·a² 중\n'
            '     두 개가 상쇄되고 하나 남음)\n\n'
            '【정리】\n'
            '  a⁴ + a²b² + b⁴\n\n'
            '※ ±ab 항이 서로 반대 부호라\n'
            '  홀수차 교차항은 항상 상쇄돼.',
        hint: '±ab 교차항 상쇄',
      );
    }

    if (mode == 1) {
      // x, 1
      final correct = 'x${_sup(4)} + x${_sup(2)} + 1';
      return _mcExpandedForm(
        r: r,
        stem:
            '(x${_sup(2)} + x + 1)(x${_sup(2)} − x + 1) 을\n'
            '전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(4)} − x${_sup(2)} + 1',
          'x${_sup(4)} + 2x${_sup(2)} + 1',
          'x${_sup(4)} − 2x${_sup(2)} + 1',
          'x${_sup(4)} + x${_sup(3)} + x + 1',
        ],
        explanation:
            '【전체 전개】 a=x, b=1\n'
            '(x²+x+1)(x²−x+1)\n'
            '= x²(x²−x+1) + x(x²−x+1) + 1·(x²−x+1)\n\n'
            '  x²·x² = x⁴\n'
            '  x²·(−x) = −x³\n'
            '  x²·1 = x²\n'
            '  x·x² = x³\n'
            '  x·(−x) = −x²\n'
            '  x·1 = x\n'
            '  1·x² = x²\n'
            '  1·(−x) = −x\n'
            '  1·1 = 1\n\n'
            '【상쇄되는 항】\n'
            '  (−x³) + (x³) = 0\n'
            '  (x) + (−x) = 0\n'
            '  (x²) + (−x²) = 0 → 남는 x² 하나\n'
            '    (x²·1, x·(−x), 1·x²)\n\n'
            '【정리】 x⁴ + x² + 1\n\n'
            '※ 부호가 반대인 ±x 교차항이\n'
            '  항상 쌍으로 사라져 중간이 단순해져.',
      );
    }

    if (mode == 2) {
      // (x²+kx+k²)(x²−kx+k²) = x⁴ + k²x² + k⁴
      final kk = k * k;
      final k4 = kk * kk;
      final correct = 'x${_sup(4)} + ${kk}x${_sup(2)} + $k4';
      return _mcExpandedForm(
        r: r,
        stem:
            '(x${_sup(2)} + ${k}x + $kk)'
            '(x${_sup(2)} − ${k}x + $kk) 을\n'
            '전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(4)} − ${kk}x${_sup(2)} + $k4',
          'x${_sup(4)} + ${2 * kk}x${_sup(2)} + $k4',
          'x${_sup(4)} + ${k}x${_sup(3)} + $k4',
          'x${_sup(4)} + ${kk}x + $k4',
        ],
        explanation:
            '【전체 전개】 a=x, b=$k\n'
            '(x²+${k}x+$kk)(x²−${k}x+$kk)\n'
            '= x²(x²−${k}x+$kk)\n'
            '  + ${k}x(x²−${k}x+$kk)\n'
            '  + $kk(x²−${k}x+$kk)\n\n'
            '  x⁴ − ${k}x³ + ${kk}x²\n'
            '  + ${k}x³ − ${kk}x² + ${k * kk}x\n'
            '  + ${kk}x² − ${k * kk}x + $k4\n\n'
            '【상쇄되는 항 (항상 같은 패턴)】\n'
            '  (−${k}x³) + (${k}x³) = 0\n'
            '  (${k * kk}x) + (−${k * kk}x) = 0\n'
            '  x² 항: +$kk − $kk + $kk → ${kk}x²\n\n'
            '【정리】 x⁴ + ${kk}x² + $k4\n'
            '  (= a⁴ + a²b² + b⁴)\n\n'
            '※ ±ab 자리의 항은 부호가 반대이므로\n'
            '  전개마다 같은 방식으로 삭제돼.',
      );
    }

    if (mode == 3) {
      final correct = 'a${_sup(4)} − a${_sup(2)}b${_sup(2)} + b${_sup(4)}';
      return _mcExpandedForm(
        r: r,
        stem:
            '(a${_sup(2)} + b${_sup(2)})${_sup(2)} − 3a${_sup(2)}b${_sup(2)}\n'
            '을 전개·정리한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'a${_sup(4)} + a${_sup(2)}b${_sup(2)} + b${_sup(4)}',
          'a${_sup(4)} + 2a${_sup(2)}b${_sup(2)} + b${_sup(4)}',
          'a${_sup(4)} − 2a${_sup(2)}b${_sup(2)} + b${_sup(4)}',
          'a${_sup(4)} − 3a${_sup(2)}b${_sup(2)} − b${_sup(4)}',
        ],
        explanation:
            '【전체 전개】\n'
            '(a²+b²)² = a⁴ + 2a²b² + b⁴\n'
            '− 3a²b²\n\n'
            '  a⁴ + 2a²b² + b⁴ − 3a²b²\n\n'
            '【정리 (중간 항 합치기)】\n'
            '  a²b² 계수: 2 − 3 = −1\n'
            '→ a⁴ − a²b² + b⁴\n\n'
            '※ (a²+b²)² 의 +2a²b² 에서\n'
            '  3a²b² 를 빼 중간 계수가 −1이 돼.\n'
            '  (a⁴+a²b²+b⁴ 와 부호만 다른 꼴)',
        hint: '2a²b² − 3a²b²',
      );
    }

    if (mode == 4) {
      final a = 1 + r.nextInt(6);
      final b = 1 + r.nextInt(6);
      final val = a * a * a * a + a * a * b * b + b * b * b * b;
      return _mcExpandedForm(
        r: r,
        stem:
            '$A=$a, $B=$b 일 때\n'
            '$A${_sup(4)}+$A${_sup(2)}$B${_sup(2)}+$B${_sup(4)} 의 값은?',
        correct: '$val',
        distractors: [
          '${a * a * a * a + b * b * b * b}',
          '${(a * a + b * b) * (a * a + b * b)}',
          '${val + a * b}',
          '${a * a + b * b}',
          '${val - a}',
          '${val + b + 1}',
        ],
        explanation: '【대입】 $a⁴ + ($a²)($b²) + $b⁴ = $val',
        hint: '수 대입',
      );
    }

    if (mode == 5) {
      return _mcExpandedForm(
        r: r,
        stem:
            '($A${_sup(2)} + $k$A$B + ${k * k}$B${_sup(2)})'
            '($A${_sup(2)} − $k$A$B + ${k * k}$B${_sup(2)}) 을 전개하면?',
        correct:
            '$A${_sup(4)} + ${k * k}$A${_sup(2)}$B${_sup(2)} + ${k * k * k * k}$B${_sup(4)}',
        distractors: [
          '$A${_sup(4)} − ${k * k}$A${_sup(2)}$B${_sup(2)} + ${k * k * k * k}$B${_sup(4)}',
          '($A${_sup(2)} + ${k * k}$B${_sup(2)})${_sup(2)}',
          '$A${_sup(4)} + ${2 * k * k}$A${_sup(2)}$B${_sup(2)} + ${k * k * k * k}$B${_sup(4)}',
          '$A${_sup(4)} + $B${_sup(4)}',
        ],
        explanation:
            '【공식 3 · b=$k$B】\n'
            '  a⁴ + a²b² + b⁴ 꼴.',
        hint: '교차항 상쇄',
      );
    }

    final n = 1 + r.nextInt(5);
    final val = n * n * n * n + n * n + 1;
    return _mcExpandedForm(
      r: r,
      stem: 'x=$n 일 때 (x${_sup(2)}+x+1)(x${_sup(2)}−x+1) 의 값은?',
      correct: '$val',
      distractors: [
        '${n * n * n * n}',
        '${n * n * n * n + 1}',
        '${(n * n + 1) * (n * n + 1)}',
        '${n * n + 1}',
      ],
      explanation:
          '【대입 또는 공식】 x⁴+x²+1 에 x=$n\n'
          '  = $n⁴ + $n² + 1 = $val',
      hint: '전개식 x⁴+x²+1',
    );
  }

  // ── 24 곱셈공식 4: (a+b+c)(…) 전개 → 올바른 전개식 찾기 ──
  // (a+b+c)(a²+b²+c²−ab−bc−ca) = a³+b³+c³−3abc
  MathProblem _identity4Abc(Random r) {
    final mode = r.nextInt(6);

    if (mode == 0) {
      final correct = 'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} − 3abc';
      return _mcExpandedForm(
        r: r,
        stem:
            '(a + b + c)'
            '(a${_sup(2)} + b${_sup(2)} + c${_sup(2)} − ab − bc − ca)\n'
            '을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} + 3abc',
          'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} − abc',
          'a${_sup(3)} + b${_sup(3)} + c${_sup(3)}',
          '(a + b + c)${_sup(3)}',
        ],
        explanation:
            '【전체 전개】 (a+b+c)(a²+b²+c²−ab−bc−ca)\n\n'
            'a·(…) = a³ + ab² + ac² − a²b − abc − a²c\n'
            'b·(…) = a²b + b³ + bc² − ab² − b²c − abc\n'
            'c·(…) = a²c + b²c + c³ − abc − bc² − ac²\n\n'
            '【세제곱 항 (남음)】\n'
            '  a³, b³, c³\n\n'
            '【상쇄되는 교차항 (쌍으로 0)】\n'
            '  a·b² 와 b·(−ab) → +ab² − ab² = 0\n'
            '  a·c² 와 c·(−ac) → +ac² − ac² = 0\n'
            '  b·c² 와 c·(−bc) → +bc² − bc² = 0\n'
            '  a·(−a²b)=−a²b 와 b·a² = +a²b → 0\n'
            '  a·(−a²c)=−a²c 와 c·a² = +a²c → 0\n'
            '  b·(−b²c)=−b²c 와 c·b² = +b²c → 0\n'
            '  … (같은 유형이 대칭으로 반복)\n\n'
            '【남는 abc 항】\n'
            '  a·(−bc) + b·(−ca) + c·(−ab)\n'
            '  = −abc − abc − abc = −3abc\n\n'
            '【정리】\n'
            '  a³ + b³ + c³ − 3abc\n\n'
            '※ 이차·교차 항은 부호 반대 쌍으로\n'
            '  일정하게 사라지고, abc 만 −3배가 돼.',
        hint: '교차항 상쇄 + abc −3',
      );
    }

    if (mode == 1) {
      // x,y,z
      final correct = 'x${_sup(3)} + y${_sup(3)} + z${_sup(3)} − 3xyz';
      return _mcExpandedForm(
        r: r,
        stem:
            '(x + y + z)'
            '(x${_sup(2)} + y${_sup(2)} + z${_sup(2)} − xy − yz − zx)\n'
            '을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(3)} + y${_sup(3)} + z${_sup(3)} + 3xyz',
          'x${_sup(3)} + y${_sup(3)} + z${_sup(3)} − xyz',
          'x${_sup(3)} + y${_sup(3)} + z${_sup(3)}',
          '(x + y + z)${_sup(3)} − xyz',
        ],
        explanation:
            '【전체 전개】 a=x, b=y, c=z 와 동일\n'
            '(x+y+z)(x²+y²+z²−xy−yz−zx)\n\n'
            '  x·(…) + y·(…) + z·(…)\n\n'
            '【남는 항】\n'
            '  x³, y³, z³\n\n'
            '【상쇄】\n'
            '  ±x²y, ±xy², ±x²z, ±xz², …\n'
            '  부호가 반대인 쌍이 모두 0\n'
            '  (곱셈공식 4의 공통 패턴)\n\n'
            '【xyz 계수】\n'
            '  x(−yz)+y(−zx)+z(−xy) = −3xyz\n\n'
            '【정리】 x³+y³+z³−3xyz',
      );
    }

    if (mode == 2) {
      final correct = 'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} − 3abc';
      return _mcExpandedForm(
        r: r,
        stem:
            '다음 두 인수의 곱을 전개한 결과는?\n'
            '(a+b+c) 와\n'
            '(a${_sup(2)}+b${_sup(2)}+c${_sup(2)}−ab−bc−ca)',
        correct: correct,
        distractors: [
          'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} + 3abc',
          'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} − ab − bc − ca',
          'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} − a${_sup(2)}b − b${_sup(2)}c − c${_sup(2)}a',
          '3abc',
        ],
        explanation:
            '【전개 요지】\n'
            '(a+b+c)(a²+b²+c²−ab−bc−ca)\n'
            '을 항별로 곱하면 9+9+9=27개 항이 생기지만\n'
            '대부분은 부호가 반대인 쌍으로 삭제돼.\n\n'
            '【삭제(상쇄)되는 유형】\n'
            '  · a·b² 와 b·(−ab)  → +ab²−ab²=0\n'
            '  · a·(−a²b) 와 b·a² → −a²b+a²b=0\n'
            '  · (b,c), (c,a) 에 대해 같은 패턴 반복\n\n'
            '【남는 항】\n'
            '  a³, b³, c³\n'
            '  및 abc 계수 −3\n'
            '    a(−bc)+b(−ca)+c(−ab)=−3abc\n\n'
            '【정리】 a³+b³+c³−3abc\n\n'
            '※ a+b+c=0 이면 이 전체가 0이 되어\n'
            '  a³+b³+c³=3abc 가 되지만,\n'
            '  전개식 자체는 항상 −3abc 꼴이야.',
        hint: '상쇄 후 a³+b³+c³−3abc',
      );
    }

    if (mode == 3) {
      final a = 1 + r.nextInt(6);
      final b = 1 + r.nextInt(6);
      final c = r.nextBool() ? 1 : -1;
      final val = a * a * a + b * b * b + c * c * c - 3 * a * b * c;
      return _mcExpandedForm(
        r: r,
        stem:
            'a=$a, b=$b, c=$c 일 때\n'
            'a${_sup(3)}+b${_sup(3)}+c${_sup(3)}−3abc 의 값은?',
        correct: '$val',
        distractors: [
          '${a * a * a + b * b * b + c * c * c}',
          '${3 * a * b * c}',
          '${-val}',
          '${val + a}',
        ],
        explanation:
            '【대입】\n'
            '  $a³ + $b³ + ($c)³ − 3·$a·$b·$c\n'
            '  = ${a * a * a} + ${b * b * b} + ${c * c * c} − ${3 * a * b * c}\n'
            '  = $val\n\n'
            '【검산】 (a+b+c)(a²+b²+c²−ab−bc−ca) 에 같은 수를 넣어도 $val.',
        hint: '수 대입',
      );
    }

    if (mode == 4) {
      final a = 1 + r.nextInt(6);
      final b = 1 + r.nextInt(6);
      final c = -(a + b);
      return _mcExpandedForm(
        r: r,
        stem:
            'a=$a, b=$b, c=$c (곧 a+b+c=0) 일 때\n'
            'a${_sup(3)}+b${_sup(3)}+c${_sup(3)} 의 값은?',
        correct: '${3 * a * b * c}',
        distractors: ['0', '${a * b * c}', '${a + b}', '${-3 * a * b * c}'],
        explanation:
            '【특례】 a+b+c=0 이면\n'
            '  a³+b³+c³−3abc=0\n'
            '  → a³+b³+c³=3abc=${3 * a * b * c}\n\n'
            '  검산: $a+$b+$c=0.',
        hint: 'a+b+c=0 → 세제곱 합=3abc',
      );
    }

    final k = 2 + r.nextInt(8);
    return _mcExpandedForm(
      r: r,
      stem:
          '(x + y + $k)'
          '(x${_sup(2)} + y${_sup(2)} + ${k * k} − xy − ${k}y − ${k}x)\n'
          '을 전개한 식으로 알맞은 것은?',
      correct: 'x${_sup(3)} + y${_sup(3)} + ${k * k * k} − ${3 * k}xy',
      distractors: [
        'x${_sup(3)} + y${_sup(3)} + ${k * k * k} + ${3 * k}xy',
        'x${_sup(3)} + y${_sup(3)} + $k',
        '(x + y + $k)${_sup(3)}',
        'x${_sup(3)} + y${_sup(3)} − 3xy',
      ],
      explanation:
          '【공식 4 · c=$k】\n'
          '  a=x, b=y, c=$k\n'
          '  → x³+y³+$k³ − 3xy·$k\n'
          '  = x³+y³+${k * k * k} − ${3 * k}xy',
      hint: 'c=$k 대입',
    );
  }

  // ── 07 곱셈공식 2: (a±b)³, a³±b³ — 올바른 전개식 객관식 ──
  MathProblem _identity2(Random r) {
    final k = 1 + r.nextInt(9); // 1~9
    final mode = r.nextInt(8);
    final k2 = k * k;
    final k3 = k2 * k;

    if (mode == 0) {
      // (x+k)³
      final c2 = 3 * k;
      final c1 = 3 * k2;
      final correct = 'x${_sup(3)} + ${c2}x${_sup(2)} + ${c1}x + $k3';
      return _mcExpandedForm(
        r: r,
        stem: '(x + $k)${_sup(3)} 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(3)} − ${c2}x${_sup(2)} + ${c1}x − $k3',
          'x${_sup(3)} + ${c2}x${_sup(2)} − ${c1}x + $k3',
          'x${_sup(3)} + ${2 * k}x${_sup(2)} + ${c1}x + $k3',
          'x${_sup(3)} + ${c2}x${_sup(2)} + ${c1}x − $k3',
        ],
        explanation:
            '【전체 전개】 (x+$k)³ = (x+$k)(x+$k)(x+$k)\n'
            '또는 공식 (a+b)³ = a³+3a²b+3ab²+b³\n'
            '  a=x, b=$k\n\n'
            '  x³ + 3x²·$k + 3x·$k2 + $k3\n'
            '  = x³ + ${c2}x² + ${c1}x + $k3\n\n'
            '【항별 의미】\n'
            '  · x³ : a³\n'
            '  · ${c2}x² : 3a²b (교차, 삭제 없음)\n'
            '  · ${c1}x : 3ab²\n'
            '  · $k3 : b³\n\n'
            '※ (a+b)³ 에서는 부호가 모두 + 이므로\n'
            '  상쇄되는 항 없이 네 항이 남아.',
        hint: 'a³+3a²b+3ab²+b³',
      );
    }
    if (mode == 1) {
      // (x−k)³
      final c2 = 3 * k;
      final c1 = 3 * k2;
      final correct = 'x${_sup(3)} − ${c2}x${_sup(2)} + ${c1}x − $k3';
      return _mcExpandedForm(
        r: r,
        stem: '(x − $k)${_sup(3)} 을 전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'x${_sup(3)} + ${c2}x${_sup(2)} + ${c1}x + $k3',
          'x${_sup(3)} − ${c2}x${_sup(2)} − ${c1}x − $k3',
          'x${_sup(3)} − ${c2}x${_sup(2)} + ${c1}x + $k3',
          'x${_sup(3)} + ${c2}x${_sup(2)} − ${c1}x + $k3',
        ],
        explanation:
            '【전체 전개】 (a−b)³ = a³ − 3a²b + 3ab² − b³\n'
            '  a=x, b=$k\n\n'
            '  x³ − 3x²·$k + 3x·$k2 − $k3\n'
            '  = x³ − ${c2}x² + ${c1}x − $k3\n\n'
            '【부호 패턴】\n'
            '  +, −, +, − (홀수 차 교차는 −)\n'
            '  상쇄로 사라지는 항은 없고 부호만 규칙적.\n\n'
            '【정리】 x³ − ${c2}x² + ${c1}x − $k3',
        hint: 'a³−3a²b+3ab²−b³',
      );
    }
    if (mode == 2) {
      // (a+b)(a²−ab+b²) = a³+b³
      final correct = 'a${_sup(3)} + b${_sup(3)}';
      return _mcExpandedForm(
        r: r,
        stem:
            '(a + b)(a${_sup(2)} − ab + b${_sup(2)}) 을\n'
            '전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'a${_sup(3)} − b${_sup(3)}',
          'a${_sup(3)} + a${_sup(2)}b + ab${_sup(2)} + b${_sup(3)}',
          'a${_sup(3)} − a${_sup(2)}b + ab${_sup(2)} − b${_sup(3)}',
          'a${_sup(3)} + 3a${_sup(2)}b + 3ab${_sup(2)} + b${_sup(3)}',
        ],
        explanation:
            '【전체 전개】\n'
            '(a+b)(a²−ab+b²)\n'
            '  = a(a²−ab+b²) + b(a²−ab+b²)\n'
            '  = a³ − a²b + ab² + a²b − ab² + b³\n\n'
            '【상쇄(삭제)】\n'
            '  (−a²b) + (a²b) = 0\n'
            '  (ab²) + (−ab²) = 0\n\n'
            '【정리】 a³ + b³\n\n'
            '※ ±ab 자리 교차항이 반대 부호로\n'
            '  쌍을 이뤄 항상 사라져. (합차 세제곱)',
        hint: '교차항 상쇄 → a³+b³',
      );
    }
    if (mode == 3) {
      // (a−b)(a²+ab+b²) = a³−b³
      final correct = 'a${_sup(3)} − b${_sup(3)}';
      return _mcExpandedForm(
        r: r,
        stem:
            '(a − b)(a${_sup(2)} + ab + b${_sup(2)}) 을\n'
            '전개한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          'a${_sup(3)} + b${_sup(3)}',
          'a${_sup(3)} − a${_sup(2)}b + ab${_sup(2)} − b${_sup(3)}',
          'a${_sup(3)} + a${_sup(2)}b − ab${_sup(2)} − b${_sup(3)}',
          'a${_sup(3)} − 3a${_sup(2)}b + 3ab${_sup(2)} − b${_sup(3)}',
        ],
        explanation:
            '【전체 전개】\n'
            '(a−b)(a²+ab+b²)\n'
            '  = a(a²+ab+b²) − b(a²+ab+b²)\n'
            '  = a³ + a²b + ab² − a²b − ab² − b³\n\n'
            '【상쇄(삭제)】\n'
            '  (a²b) + (−a²b) = 0\n'
            '  (ab²) + (−ab²) = 0\n\n'
            '【정리】 a³ − b³\n\n'
            '※ 역시 교차항이 쌍으로 소거되고\n'
            '  세제곱 차만 남아.',
        hint: '교차항 상쇄 → a³−b³',
      );
    }
    if (mode == 4) {
      return _mcExpandedForm(
        r: r,
        stem:
            '(x + $k)(x${_sup(2)} − ${k}x + $k2) 을\n'
            '전개한 식으로 알맞은 것은?',
        correct: 'x${_sup(3)} + $k3',
        distractors: [
          'x${_sup(3)} − $k3',
          'x${_sup(3)} + ${k}x${_sup(2)} + $k3',
          '(x + $k)${_sup(3)}',
          'x${_sup(3)} + ${3 * k}x + $k3',
        ],
        explanation:
            '【합차 세제곱】 (a+b)(a²−ab+b²)=a³+b³\n'
            '  a=x, b=$k → x³+$k3',
        hint: '교차항 상쇄',
      );
    }
    if (mode == 5) {
      return _mcExpandedForm(
        r: r,
        stem:
            '(x − $k)(x${_sup(2)} + ${k}x + $k2) 을\n'
            '전개한 식으로 알맞은 것은?',
        correct: 'x${_sup(3)} − $k3',
        distractors: [
          'x${_sup(3)} + $k3',
          '(x − $k)${_sup(3)}',
          'x${_sup(3)} − ${k}x${_sup(2)} − $k3',
          'x${_sup(3)} − ${3 * k}x − $k3',
        ],
        explanation:
            '【차 세제곱】 (a−b)(a²+ab+b²)=a³−b³\n'
            '  → x³−$k3',
        hint: '교차항 상쇄',
      );
    }
    if (mode == 6) {
      final n = 2 + r.nextInt(8);
      final val = (n + k) * (n + k) * (n + k);
      return _mcExpandedForm(
        r: r,
        stem: 'x=$n 일 때 (x + $k)${_sup(3)} 의 값은?',
        correct: '$val',
        distractors: [
          '${n * n * n + k3}',
          '${n + k3}',
          '${3 * n * n * k}',
          '${(n + k) * (n + k)}',
        ],
        explanation: '【대입】 ($n+$k)³ = ${n + k}³ = $val',
        hint: '먼저 괄호 안을 더한 뒤 세제곱',
      );
    }
    final letters = [
      ['p', 'q'],
      ['x', 'y'],
      ['m', 'n'],
    ][r.nextInt(3)];
    final A = letters[0];
    final B = letters[1];
    return _mcExpandedForm(
      r: r,
      stem:
          '($A + $B)($A${_sup(2)} − $A$B + $B${_sup(2)}) 을\n'
          '전개한 식으로 알맞은 것은?',
      correct: '$A${_sup(3)} + $B${_sup(3)}',
      distractors: [
        '$A${_sup(3)} − $B${_sup(3)}',
        '($A + $B)${_sup(3)}',
        '$A${_sup(3)} + 3$A${_sup(2)}$B + $B${_sup(3)}',
        '$A${_sup(3)} + $A$B + $B${_sup(3)}',
      ],
      explanation: '【합차 세제곱】 교차항 상쇄 후 $A³+$B³.',
      hint: 'a³+b³',
    );
  }

  // ── 08 나눗셈 (이차÷일차: 몫·나머지) ──
  MathProblem _division(Random r) {
    // 이론 예: x²+5x+7 ÷ (x+2) → 몫 x+3, 나머지 1
    if (r.nextInt(5) == 0) {
      final mode = r.nextInt(2);
      if (mode == 0) {
        return MathProblem(
          question: 'x${_sup(2)} + 5x + 7 을 (x + 2) 로 나눈 몫에서 상수항은?',
          answer: '3',
          explanation:
              '몫 = x + 3, 나머지 = 1\n'
              '검산: (x+2)(x+3)+1 = x²+5x+7',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: 'x${_sup(2)} + 5x + 7 을 (x + 2) 로 나눈 나머지는?',
        answer: '1',
        explanation:
            '몫 x+3, 나머지 1\n'
            '검산: (x+2)(x+3)+1 = x²+5x+7',
        horizontalLayout: true,
      );
    }

    // f=(x+a)(x+b)+rem, 나누는 식 x+a
    final a = 1 + r.nextInt(4);
    final b = 1 + r.nextInt(5);
    final rem = r.nextInt(6); // 0~5
    final p1 = a + b;
    final p0 = a * b + rem;
    final poly = _polyDesc([(1, 2), (p1, 1), (p0, 0)]);
    final mode = r.nextInt(3);

    if (mode == 0) {
      return MathProblem(
        question: '$poly 를 (x + $a) 로 나눈 몫에서 상수항은?',
        answer: '$b',
        explanation:
            '몫 = x + $b, 나머지 = $rem\n'
            '검산: (x+$a)(x+$b)+$rem = $poly',
        horizontalLayout: true,
        hint: '몫의 상수항',
      );
    }
    if (mode == 1) {
      return MathProblem(
        question: '$poly 를 (x + $a) 로 나눈 나머지는?',
        answer: '$rem',
        explanation:
            '나머지 = $rem\n'
            '(나머지정리: f(−$a) = $rem)\n'
            '몫 x+$b',
        horizontalLayout: true,
        hint: '나머지(상수)',
      );
    }
    // 몫의 x 계수 (항상 1 for monic quadratic)
    return MathProblem(
      question: '$poly 를 (x + $a) 로 나눈 몫에서 x 의 계수는?',
      answer: '1',
      explanation: '이차÷일차(최고차 계수 1) → 몫의 최고차 계수 1\n몫 = x + $b',
      horizontalLayout: true,
    );
  }

  // ── 11 항등식 (계수 비교) ──
  // 주의: 양변이 이미 확정된 등호에서 「전개식의 상수항」만 물으면
  //       (좌−우≡0 이라 상수항 0으로 오해) 문항이 성립하지 않음.
  //       미지수(a,b,A,B)를 두거나, 「어느 쪽 계수를 비교하는지」를 명시한다.
  MathProblem _identityEq(Random r) {
    // 이론 예: x²+5x+6 → a=2,b=3
    if (r.nextInt(6) == 0) {
      final mode = r.nextInt(3);
      if (mode == 0) {
        return MathProblem(
          question:
              '항등식 x${_sup(2)} + 5x + 6 = (x + a)(x + b) (a ≤ b) 에서 a 의 값은?',
          answer: '2',
          explanation: 'a+b=5, ab=6 → a=2, b=3',
          horizontalLayout: true,
        );
      }
      if (mode == 1) {
        return MathProblem(
          question:
              '항등식 x${_sup(2)} + 5x + 6 = (x + a)(x + b) (a ≤ b) 에서 b 의 값은?',
          answer: '3',
          explanation: 'a+b=5, ab=6 → a=2, b=3',
          horizontalLayout: true,
        );
      }
      // 인수가 알려진 쪽을 전개 → 미정 계수 A,B
      return MathProblem(
        question: '항등식 (x + 2)(x + 3) = x${_sup(2)} + Ax + B 에서 B 의 값은?',
        answer: '6',
        explanation:
            '우변은 미정계수 형태.\n'
            '좌변 전개: x²+5x+6 → 상수항 비교 B=6',
        horizontalLayout: true,
      );
    }

    final m = 1 + r.nextInt(5);
    var n = 1 + r.nextInt(5);
    while (n == m) {
      n = 1 + r.nextInt(5);
    }
    final lo = m < n ? m : n;
    final hi = m < n ? n : m;
    final p = m + n;
    final q = m * n;
    // 항등식은 계수 비교와 수치대입을 연습한다.
    final mode = r.nextInt(7);

    if (mode == 0) {
      return MathProblem(
        question:
            '항등식 x${_sup(2)} + ${p}x + $q = (x + a)(x + b) (a ≤ b) 에서 a 의 값은?',
        answer: '$lo',
        explanation: 'a+b=$p, ab=$q → a=$lo, b=$hi',
        horizontalLayout: true,
        hint: '작은 수 a',
      );
    }
    if (mode == 1) {
      return MathProblem(
        question:
            '항등식 x${_sup(2)} + ${p}x + $q = (x + a)(x + b) (a ≤ b) 에서 b 의 값은?',
        answer: '$hi',
        explanation: 'a+b=$p, ab=$q → a=$lo, b=$hi',
        horizontalLayout: true,
        hint: '큰 수 b',
      );
    }
    if (mode == 2) {
      // 양변 x 계수 비교 (a+b) — 「전개식 상수항」 표현 사용 안 함
      return MathProblem(
        question:
            '항등식 x${_sup(2)} + ${p}x + $q = (x + a)(x + b) 에서\n'
            '양변의 x 계수를 비교하면 a + b 의 값은?',
        answer: '$p',
        explanation:
            '좌변 x 계수 = $p\n'
            '우변 (x+a)(x+b) 전개 시 x 계수 = a+b\n'
            '→ a+b = $p',
        horizontalLayout: true,
        hint: 'x 계수 비교',
      );
    }
    if (mode == 3) {
      // 양변 상수항 비교 (ab) — 무엇을 비교하는지 명시
      return MathProblem(
        question:
            '항등식 x${_sup(2)} + ${p}x + $q = (x + a)(x + b) 에서\n'
            '양변의 상수항을 비교하면 ab 의 값은?',
        answer: '$q',
        explanation:
            '좌변 상수항 = $q\n'
            '우변 (x+a)(x+b) 전개 시 상수항 = ab\n'
            '→ ab = $q\n'
            '※ 항등식 전체를 0으로 옮긴 식의 계수가 아니라,\n'
            '  「같은 차수 계수끼리 같다」는 비교야.',
        horizontalLayout: true,
        hint: '상수항끼리 비교 (ab)',
      );
    }
    if (mode == 4) {
      // 인수 곱 → 전개 형태 x²+Ax+B (미정계수만 우변) — 상수항 질문 성립
      final askB = r.nextBool();
      return MathProblem(
        question:
            '항등식 (x + $m)(x + $n) = x${_sup(2)} + Ax + B 에서\n'
            '${askB ? 'B' : 'A'} 의 값은?',
        answer: askB ? '$q' : '$p',
        explanation:
            '좌변 전개: x${_sup(2)} + ${p}x + $q\n'
            '→ A=$p (x 계수), B=$q (상수항)\n'
            '우변만 미정이므로 B는 「전개 결과의 상수항」과 같음',
        horizontalLayout: true,
        hint: askB ? 'B = 두 상수의 곱' : 'A = 두 상수의 합',
      );
    }
    if (mode == 6) {
      // 인수분해하지 않아도 대입과 전개로 x와 무관한 값을 빠르게 확인한다.
      return _mcExpandedForm(
        r: r,
        stem:
            '모든 x에 대하여 성립하는 항등식에서\n'
            '(x + k)${_sup(2)} - x${_sup(2)} - 2kx 는 x와 관계없이 일정한 값이다.\n'
            '그 값을 고르면?',
        correct: 'k²',
        distractors: const ['0', 'k', '2k'],
        explanation:
            'x=0을 대입하면 k²을 바로 얻을 수 있다.\n'
            '전개해도 x²+2kx+k²-x²-2kx=k².\n'
            '따라서 인수분해하지 않아도 일정한 값은 k²이다.\n'
            '※ 한 값에서 확인하는 것은 빠른 계산이고, 항등식 전체의 성립은 전개 또는 계수 비교로 확인한다.',
        hint: 'x=0을 대입해 봐.',
      );
    }
    // mode 5: 미정계수 A를 정하는 항등식 (좌·우 한쪽만 미지)
    // x² + A x + q = (x+m)(x+n) → A = m+n
    return MathProblem(
      question:
          '항등식 x${_sup(2)} + Ax + $q = (x + $m)(x + $n) 이 성립하도록\n'
          'A 의 값을 정하면?',
      answer: '$p',
      explanation:
          '우변 전개: x${_sup(2)} + ${p}x + $q\n'
          'x 계수 비교: A = $p\n'
          '(상수항 $q = $m·$n 으로 이미 맞음)',
      horizontalLayout: true,
      hint: 'A = m + n',
    );
  }

  // ── 32 k값에 관계없이 일정한 식 ──
  // 항등식의 하위 예제로 섞지 않고, 먼저 “매개변수의 계수=0”을
  // 이해한 뒤 조건을 풀도록 독립 챕터에서 반복한다.
  MathProblem _parameterIndependent(Random r) {
    // 합의 범위를 넓혀 x값·순서쌍 두 유형을 합쳐 20개 이상 만든다.
    final half = 2 + r.nextInt(12);
    final sum = half * 2;
    final mode = r.nextInt(2);
    if (mode == 0) {
      return _mcExpandedForm(
        r: r,
        stem:
            'x+y=$sum일 때, (x-k)${_sup(2)} - (y-k)${_sup(2)} 가\n'
            'k의 값과 관계없이 일정하려면 순서쌍 (x, y)는?',
        correct: '($half, $half)',
        distractors: [
          '(1, ${sum - 1})',
          '(${sum - 1}, 1)',
          '(${half - 1}, ${half + 1})',
        ],
        explanation:
            '전개하면 x²-y²-2k(x-y)이다.\n'
            'k의 값과 관계없이 일정하려면 k의 계수 x-y가 0이어야 하므로 x=y.\n'
            'x+y=$sum과 x=y를 함께 풀면 x=y=$half, 따라서 ($half, $half)이다.',
        hint: 'k의 계수를 0으로 놓고 x=y를 먼저 찾아.',
      );
    }
    return MathProblem(
      question:
          'x+y=$sum일 때, (x-k)${_sup(2)} - (y-k)${_sup(2)} 가\n'
          'k의 값과 관계없이 일정하려면 x의 값은?',
      answer: '$half',
      explanation:
          'k의 계수는 -2(x-y)이다.\n'
          'k와 관계없이 일정하려면 x-y=0, 즉 x=y.\n'
          'x+y=$sum이므로 2x=$sum, x=$half이다.',
      horizontalLayout: true,
      hint: 'x-y=0과 x+y=$sum을 함께 사용해.',
    );
  }

  // ── 12 미정계수법 1 — 전개 후 연립·일차방정식으로 계수 결정 ──
  // 단순 “좌=우 계수 복붙”이 아니라, (Ax+B)(x+C) 등 가정 → 전개 → 방정식
  MathProblem _undetermined(Random r) {
    final mode = r.nextInt(4);

    if (mode == 0) {
      // (2x+B)(x+3) = 2x² + mx + n → B 구하기 (일차방정식)
      final b = 1 + r.nextInt(4);
      final n = 3;
      final mid = 2 * n + b; // 6+B
      final c = b * n;
      final left = '2x${_sup(2)} + ${mid}x + $c';
      return MathProblem(
        question:
            '항등식 $left = (2x + B)(x + $n) 일 때\n'
            'B 의 값은?',
        answer: '$b',
        explanation:
            '우변 전개: 2x·x + 2x·$n + B·x + B·$n\n'
            '  = 2x² + (6+B)x + ${3}B\n\n'
            'x 계수: 6+B = $mid → B = $b\n'
            '(또는 상수항: 3B = $c → B = $b)',
        horizontalLayout: false,
        hint: '전개 후 상수항 또는 x계수 비교',
      );
    }

    if (mode == 1) {
      // (Ax+1)(x+B) = 2x²+5x+2 → A,B 연립
      // A=2, B=2: (2x+1)(x+2)=2x²+4x+x+2=2x²+5x+2
      final a = 2 + r.nextInt(2); // 2 or 3
      final b = 1 + r.nextInt(3);
      final mid = a * b + 1;
      final c = b;
      final left = '${a}x${_sup(2)} + ${mid}x + $c';
      final askA = r.nextBool();
      return MathProblem(
        question:
            '항등식 $left = (Ax + 1)(x + B) 일 때\n'
            '${askA ? 'A' : 'B'} 의 값은?',
        answer: askA ? '$a' : '$b',
        explanation:
            '전개: Ax·x + Ax·B + 1·x + B\n'
            '  = Ax² + (AB+1)x + B\n\n'
            'x²: A = $a\n'
            '상수: B = $c = $b\n'
            '검산 x계수: A·B+1 = $a·$b+1 = $mid',
        horizontalLayout: false,
        hint: 'x² 계수와 상수항부터',
      );
    }

    if (mode == 2) {
      // (x+A)(x+B)=x²+sx+p, A+B=s, AB=p → 이차 또는 합차로 A
      final p = 1 + r.nextInt(5);
      var q = 1 + r.nextInt(5);
      while (q == p) {
        q = 1 + r.nextInt(5);
      }
      final lo = p < q ? p : q;
      final hi = p < q ? q : p;
      final s = p + q;
      final prod = p * q;
      return MathProblem(
        question:
            '항등식 x${_sup(2)} + ${s}x + $prod = (x + A)(x + B) (A ≤ B)\n'
            '일 때 A 의 값은?\n'
            '(A+B=$s, AB=$prod 를 이용)',
        answer: '$lo',
        explanation:
            '전개: x²+(A+B)x+AB\n'
            '→ A+B=$s, AB=$prod\n'
            '연립: t² − ${s}t + $prod = 0\n'
            '→ (t−$lo)(t−$hi)=0\n'
            'A≤B 이므로 A=$lo, B=$hi',
        horizontalLayout: false,
        hint: '합·곱 → 이차방정식',
      );
    }

    // mode 3: (3x+B)(x−1) = 3x² + mx − B 형태, m 주어짐
    final b = r.nextInt(5) - 2;
    final bb = b == 0 ? 2 : b;
    // (3x+B)(x−1)=3x²−3x+Bx−B=3x²+(B−3)x−B
    final mid = bb - 3;
    final leftMid = mid >= 0 ? '+ ${mid}x' : '− ${-mid}x';
    final leftC = bb >= 0 ? '− $bb' : '+ ${-bb}';
    return MathProblem(
      question:
          '항등식 3x${_sup(2)} $leftMid $leftC = (3x + B)(x − 1)\n'
          '일 때 B 의 값은?',
      answer: '$bb',
      explanation:
          '전개: 3x(x−1)+B(x−1)\n'
          '  = 3x² − 3x + Bx − B\n'
          '  = 3x² + (B−3)x − B\n\n'
          '상수항: −B = ${-bb} → B = $bb\n'
          '검산 x계수: B−3 = $mid',
      horizontalLayout: false,
      hint: '상수항 비교가 빠름',
    );
  }

  // ── 14 나머지정리 ──
  MathProblem _remainderThm(Random r) {
    // 이론 예1: x²−2x+1, (x−3) → f(3)=4
    if (r.nextInt(6) == 0) {
      return MathProblem(
        question: 'f(x) = x${_sup(2)} − 2x + 1 을 (x − 3) 으로 나눌 때 나머지는?',
        answer: '4',
        explanation:
            '나머지정리: 나머지 = f(3)\n'
            'f(3) = 9 − 6 + 1 = 4',
        horizontalLayout: true,
      );
    }
    // 이론 예2: 2x²+x+3, (x+1) → f(−1)=4
    if (r.nextInt(5) == 0) {
      return MathProblem(
        question: 'f(x) = 2x${_sup(2)} + x + 3 을 (x + 1) 로 나눌 때 나머지는?',
        answer: '4',
        explanation:
            'x+1 = x−(−1) → 나머지 = f(−1)\n'
            'f(−1) = 2 − 1 + 3 = 4',
        horizontalLayout: true,
      );
    }

    final a = 1 + r.nextInt(3);
    final b = r.nextInt(7) - 3;
    final c = r.nextInt(7) - 2;
    final k = r.nextInt(7) - 3; // -3~3
    final rem = a * k * k + b * k + c;
    final poly = _polyDesc([(a, 2), (b, 1), (c, 0)]);
    final divStr = _linearDivisor(k);
    final fArg = k == 0 ? '0' : '$k';
    return MathProblem(
      question: 'f(x) = $poly 를 ($divStr) 로 나눌 때 나머지는?',
      answer: '$rem',
      explanation:
          '나머지정리: 나머지 = f($fArg)\n'
          'f($fArg) = $a·($fArg)${_sup(2)} + ($b)·($fArg) + ($c) = $rem',
      horizontalLayout: true,
      hint: k == 0 ? 'f(0) = 상수항' : 'f(α) 계산값 (부호 포함)',
    );
  }

  // ── 15 나머지정리 2: 인수분해되는 이차식으로 나눈 일차 나머지 ──
  /// f(x) = (x−a)(x−b)q(x) + mx + n
  /// f(a)=ma+n, f(b)=mb+n → m,n 결정 (a≠b)
  MathProblem _remainderQuadratic(Random r) {
    // 이론 예: f(x)=x³−2x²−x+6, (x−1)(x−2)=x²−3x+2
    // f(1)=4, f(2)=4 → m·1+n=4, m·2+n=4 → m=0, n=4
    if (r.nextInt(6) == 0) {
      final which = r.nextInt(3);
      if (which == 0) {
        return MathProblem(
          question:
              'f(x) = x${_sup(3)} − 2x${_sup(2)} − x + 6 을\n'
              '(x − 1)(x − 2) 로 나눈 나머지를 mx + n 이라 할 때\n'
              'm, n 을 순서대로 입력해.',
          answer: formatSyntheticAnswer(const [0, 4]),
          explanation:
              '나머지 차수 < 2 → mx+n\n'
              'f(1)=1−2−1+6=4 = m+n\n'
              'f(2)=8−8−2+6=4 = 2m+n\n'
              '빼면 m=0, n=4 → 나머지 4 (상수)',
          horizontalLayout: true,
          hint: 'f(a)=ma+n, f(b)=mb+n',
        );
      }
      if (which == 1) {
        return MathProblem(
          question:
              'f(x) = x${_sup(3)} − 2x${_sup(2)} − x + 6 을\n'
              'x${_sup(2)} − 3x + 2 로 나눈 나머지의 상수항 n 은?\n'
              '(나머지 mx+n, (x−1)(x−2)=x²−3x+2)',
          answer: '4',
          explanation: 'f(1)=4, f(2)=4 → m+n=4, 2m+n=4 → m=0, n=4',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question:
            '다항식을 이차식 (x−a)(x−b) 로 나눌 때\n'
            '나머지의 차수는 기껏해야 얼마인가? (차수)',
        answer: '1',
        explanation:
            '나누는 식 차수 2 → 나머지 차수 < 2\n'
            '→ 기껏해야 1차 (mx+n)',
        horizontalLayout: true,
        hint: '나머지 차수 < 나누는 식 차수',
      );
    }

    // a≠b 양수 뿌리
    final a = 1 + r.nextInt(3); // 1..3
    var b = 1 + r.nextInt(4); // 1..4
    while (b == a) {
      b = 1 + r.nextInt(4);
    }
    // 일차 나머지 mx+n (너무 크지 않게)
    var m = r.nextInt(5) - 2; // -2..2
    var n = r.nextInt(7) - 3; // -3..3
    if (m == 0 && n == 0) n = 1 + r.nextInt(3);

    // q(x)=x+c monic → f 3차
    final c = r.nextInt(4); // 0..3
    final s1 = a + b;
    final p1 = a * b;
    // (x²−s1 x+p1)(x+c) + mx + n
    final c3 = 1;
    final c2 = c - s1;
    final c1 = p1 - s1 * c + m;
    final c0 = p1 * c + n;
    final poly = _polyDesc([(c3, 3), (c2, 2), (c1, 1), (c0, 0)]);
    final quad = _polyDesc([(1, 2), (-s1, 1), (p1, 0)]);
    final fa = m * a + n;
    final fb = m * b + n;

    final mode = r.nextInt(4);
    if (mode == 0) {
      // m, n 순차
      return MathProblem(
        question:
            'f(x) = $poly 를 ($quad) 로 나눈다.\n'
            '($quad) = (x − $a)(x − $b) 이고 나머지는 mx + n 이다.\n'
            'm, n 을 순서대로 입력해.',
        answer: formatSyntheticAnswer([m, n]),
        explanation:
            '이차로 나눔 → 나머지 mx+n\n'
            'f($a) = $fa = ${m}·$a + n\n'
            'f($b) = $fb = ${m}·$b + n\n'
            '연립 → m=$m, n=$n\n'
            '나머지 = ${_polyDesc([(m, 1), (n, 0)])}',
        horizontalLayout: true,
        hint: 'f(a)=ma+n, f(b)=mb+n',
      );
    }
    if (mode == 1) {
      return MathProblem(
        question:
            'f(x) = $poly 를 (x − $a)(x − $b) 로 나눈 나머지를 mx + n\n'
            '이라 할 때 m 의 값은?',
        answer: '$m',
        explanation:
            'f($a)=$fa, f($b)=$fb\n'
            '$a m + n = $fa\n'
            '$b m + n = $fb\n'
            '빼면 (${b - a})m = ${fb - fa} → m=$m',
        horizontalLayout: true,
        hint: 'f(b)−f(a) = m(b−a)',
      );
    }
    if (mode == 2) {
      return MathProblem(
        question:
            'f(x) = $poly 를 (x − $a)(x − $b) 로 나눈 나머지를 mx + n\n'
            '이라 할 때 n 의 값은?',
        answer: '$n',
        explanation:
            'f($a)=$fa = ${m}·$a + n → n=$n\n'
            '(검산 f($b)=$fb)',
        horizontalLayout: true,
        hint: 'f(a)=ma+n 에서 n',
      );
    }
    // mode 3: 이미 f(a),f(b) 주고 m 또는 n
    final askM = r.nextBool();
    return MathProblem(
      question:
          'f(x) 를 (x − $a)(x − $b) 로 나눈 나머지가 mx + n 이고\n'
          'f($a) = $fa, f($b) = $fb 일 때 ${askM ? 'm' : 'n'} 의 값은?',
      answer: askM ? '$m' : '$n',
      explanation:
          '$a m + n = $fa\n'
          '$b m + n = $fb\n'
          '→ m=$m, n=$n',
      horizontalLayout: true,
      hint: '두 식으로 연립',
    );
  }

  // ── 16 인수정리 ──
  MathProblem _factorThm(Random r) {
    // 이론 예: x²−5x+6, f(2)=0 → 인수
    if (r.nextInt(5) == 0) {
      final mode = r.nextInt(2);
      if (mode == 0) {
        return MathProblem(
          question:
              'f(x) = x${_sup(2)} − 5x + 6 일 때 f(2) = 0 이다. '
              '(x − 2) 는 f(x) 의 인수인가? (예=1, 아니오=0)',
          answer: '1',
          explanation:
              '인수정리: f(α)=0 ⇔ (x−α) 인수\n'
              'f(2)=0 → (x−2) 는 인수 → 1',
          horizontalLayout: true,
          hint: '예=1, 아니오=0',
        );
      }
      return MathProblem(
        question:
            'f(x) = x${_sup(2)} − 5x + 6 일 때 f(1) = 2 이다. '
            '(x − 1) 는 f(x) 의 인수인가? (예=1, 아니오=0)',
        answer: '0',
        explanation: 'f(1)=2 ≠ 0 이므로 (x−1) 은 인수가 아님 → 0',
        horizontalLayout: true,
        hint: '예=1, 아니오=0',
      );
    }

    final p = 1 + r.nextInt(4);
    var q = 1 + r.nextInt(4);
    while (q == p) {
      q = 1 + r.nextInt(4);
    }
    final sum = p + q;
    final prod = p * q;
    final poly = _polyDesc([(1, 2), (-sum, 1), (prod, 0)]);
    // f(x)=(x-p)(x-q)
    final mode = r.nextInt(4);

    if (mode == 0) {
      return MathProblem(
        question:
            'f(x) = $poly 일 때 f($p) = 0 이다. '
            '(x − $p) 는 f(x) 의 인수인가? (예=1, 아니오=0)',
        answer: '1',
        explanation: 'f($p)=0 ⇔ (x−$p) 인수 → 1',
        horizontalLayout: true,
        hint: '예=1, 아니오=0',
      );
    }
    if (mode == 1) {
      // 아닌 경우: 다른 수
      var wrong = p + 1;
      if (wrong == q) wrong = p + 2;
      final fWrong = wrong * wrong - sum * wrong + prod;
      return MathProblem(
        question:
            'f(x) = $poly 이다. f($wrong) = $fWrong 일 때 '
            '(x − $wrong) 는 f(x) 의 인수인가? (예=1, 아니오=0)',
        answer: '0',
        explanation: 'f($wrong) = $fWrong ≠ 0 이므로 인수 아님 → 0',
        horizontalLayout: true,
        hint: '예=1, 아니오=0',
      );
    }
    if (mode == 2) {
      // f(α) 값 계산 (인수정리 준비)
      return MathProblem(
        question: 'f(x) = $poly 일 때 f($p) 의 값은?',
        answer: '0',
        explanation:
            'f($p) = ${p * p} − ${sum}·$p + $prod = 0\n'
            '(실제로 (x−$p) 인수)',
        horizontalLayout: true,
      );
    }
    // f(q)=0 도 성립
    return MathProblem(
      question: 'f(x) = $poly 일 때 f($q) 의 값은?',
      answer: '0',
      explanation: 'f($q)=0 (인수정리: (x−$q) 도 인수)',
      horizontalLayout: true,
    );
  }

  // ── 26 계수비교법 · 고차 인수분해 ──
  // 고차는 곱셈공식의 역만으로 부족 → f(α)=0 으로 일차인수
  // → f(x)=(x−α)(x²+px+q) 가정 후 계수비교로 p,q
  MathProblem _coeffCompareHighDegree(Random r) {
    final mode = r.nextInt(5);

    // 공통: 삼차 (x−α)(x−β)(x−γ) 전개 형태의 monic cubic
    // 또는 (x−α)(x²+px+q)
    if (mode == 0) {
      // f(α)=0 확인 후 인수, p 구하기
      final alpha = 1 + r.nextInt(3); // 1..3
      final p = r.nextInt(5) - 2;
      final pp = p == 0 ? 1 : p;
      final q = r.nextInt(5) - 2;
      final qq = q == 0 ? -2 : q;
      // f = (x−α)(x²+px+q) = x³+(p−α)x²+(q−αp)x−αq
      final a2 = pp - alpha;
      final a1 = qq - alpha * pp;
      final a0 = -alpha * qq;
      final poly = _polyDesc([(1, 3), (a2, 2), (a1, 1), (a0, 0)]);
      return MathProblem(
        question:
            'f(x) = $poly 이다.\n'
            'f($alpha) = 0 이므로 (x − $alpha) 는 인수이다.\n'
            'f(x) = (x − $alpha)(x${_sup(2)} + px + q) 로 둘 때\n'
            'p 의 값은?',
        answer: '$pp',
        explanation:
            '【고차 인수분해 절차】\n'
            '① f($alpha)=0 → (x−$alpha) 인수 (인수정리)\n'
            '② f(x)=(x−$alpha)(x²+px+q) 가정\n'
            '③ 전개: x³+(p−$alpha)x²+…\n'
            '④ x² 계수 비교: p−$alpha = $a2 → p = $pp',
        horizontalLayout: false,
        hint: 'x² 계수: p−α',
      );
    }

    if (mode == 1) {
      final alpha = 1 + r.nextInt(3);
      final p = r.nextInt(4) - 1;
      final pp = p == 0 ? 2 : p;
      final q = 1 + r.nextInt(4);
      final a2 = pp - alpha;
      final a1 = q - alpha * pp;
      final a0 = -alpha * q;
      final poly = _polyDesc([(1, 3), (a2, 2), (a1, 1), (a0, 0)]);
      return MathProblem(
        question:
            'f(x) = $poly 이고 f($alpha)=0 이다.\n'
            'f(x) = (x − $alpha)(x${_sup(2)} + px + q) 일 때\n'
            'q 의 값은?',
        answer: '$q',
        explanation:
            '전개 상수항 = −$alpha · q = $a0\n'
            '→ q = $q\n'
            '(계수비교: 상수항끼리)',
        horizontalLayout: false,
        hint: '상수항 −αq',
      );
    }

    if (mode == 2) {
      // 인수정리의 표준 객관식: 실제 인수와 아닌 식을 구별한다.
      final roots = <int>[1, 2, -1];
      final alpha = roots[r.nextInt(3)];
      final beta = 2 + r.nextInt(3);
      final gamma = -1 - r.nextInt(2);
      // (x−α)(x−β)(x−γ)
      final s1 = alpha + beta + gamma; // -(x² coef) for monic?
      // x³ - s1 x² + s2 x - s3
      final s2 = alpha * beta + beta * gamma + gamma * alpha;
      final s3 = alpha * beta * gamma;
      final poly = _polyDesc([(1, 3), (-s1, 2), (s2, 1), (-s3, 0)]);
      final actualRoots = {alpha, beta, gamma};
      final wrongRoots = <int>[];
      for (final candidate in [-4, -3, -2, 0, 1, 2, 3, 4, 5]) {
        if (!actualRoots.contains(candidate)) wrongRoots.add(candidate);
        if (wrongRoots.length == 3) break;
      }
      final correct = '(${_linearDivisor(alpha)})';
      final options = <String>[
        correct,
        for (final root in wrongRoots) '(${_linearDivisor(root)})',
      ]..shuffle(r);
      final answerIndex = options.indexOf(correct) + 1;
      return MathProblem(
        question:
            'f(x) = $poly 이다.\n'
            '다음 중 f(x)의 인수인 것은?\n'
            '1. ${options[0]}\n2. ${options[1]}\n3. ${options[2]}\n4. ${options[3]}',
        answer: '$answerIndex',
        explanation:
            '인수정리에 따라 f($alpha)=0 이므로 '
            '$correct 는 f(x)의 인수이다. 다른 보기는 대입한 값이 0이 아니다.',
        horizontalLayout: true,
        multipleChoiceGridLayout: true,
      );
    }

    if (mode == 3) {
      // 이차 몫의 x계수: given cubic and alpha, ask p+ something
      // (x-1)(x²+3x+2)=(x-1)(x+1)(x+2)=x³+2x²−x−2
      final poly = 'x${_sup(3)} + 2x${_sup(2)} − x − 2';
      return MathProblem(
        question:
            'f(x) = $poly , f(1)=0 이다.\n'
            'f(x) = (x − 1)(x${_sup(2)} + px + q) 로 계수비교할 때\n'
            'p 의 값은?',
        answer: '3',
        explanation:
            '【계수비교】\n'
            '전개: x³ + p x² + q x − x² − p x − q\n'
            '  = x³ + (p−1)x² + (q−p)x − q\n\n'
            'x² 계수: p−1 = 2 → p = 3\n'
            '상수항: −q = −2 → q = 2\n'
            '검산: (x−1)(x²+3x+2)=(x−1)(x+1)(x+2)',
        horizontalLayout: false,
        hint: 'x² 계수 비교',
      );
    }

    // mode 4: remaining linear after one factor of quadratic product form
    // x³−6x²+11x−6 = (x−1)(x−2)(x−3)
    return MathProblem(
      question:
          'f(x) = x${_sup(3)} − 6x${_sup(2)} + 11x − 6\n'
          '이고 f(1)=0 이다.\n'
          'f(x) = (x − 1)(x${_sup(2)} + px + q) 일 때\n'
          'q 의 값은?',
      answer: '6',
      explanation:
          '【계수비교】 상수항 = −1 · q = −6 → q = 6\n'
          'x² 계수: p−1 = −6 → p = −5\n'
          '→ (x−1)(x²−5x+6)=(x−1)(x−2)(x−3)\n\n'
          '고차: f(α)=0으로 일차인수\n'
          '→ 계수비교로 나머지 다항식',
      horizontalLayout: false,
      hint: '상수항 −q',
    );
  }

  /// 일차 인수 표기 (객관식 보기용, 유니코드 −)
  String _linFactor(String v, int c) {
    if (c == 0) return v;
    if (c > 0) return '($v + $c)';
    return '($v − ${-c})';
  }

  // ── 09 인수분해 1: 올바른 인수분해 식 고르기 (객관식) ──
  // 공통인수 · 합차 · 이차 · 완전제곱
  MathProblem _factor1(Random r) {
    final mode = r.nextInt(5);

    if (mode == 0) {
      // 공통인수: kx² + k m x = kx(x+m)
      final k = 2 + r.nextInt(4);
      final m = 1 + r.nextInt(4);
      final poly = '${k}x${_sup(2)} + ${k * m}x';
      final correct = '${k}x(x + $m)';
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '${k}x(x − $m)',
          '${k}(x${_sup(2)} + ${m}x)',
          'x(${k}x + ${k * m})',
          '${k}x(x + ${k * m})',
        ],
        explanation:
            '【공통인수】\n'
            '  $poly\n'
            '  = ${k}x · x + ${k}x · $m\n'
            '  = ${k}x(x + $m)\n\n'
            '【검산(전개)】\n'
            '  ${k}x(x + $m)\n'
            '  = ${k}x·x + ${k}x·$m\n'
            '  = $poly\n\n'
            '※ 모든 항에 있는 인수를 밖으로 묶어.',
        hint: '공통인수 ${k}x',
      );
    }

    if (mode == 1) {
      // 합차 x² − k²
      final k = 2 + r.nextInt(6);
      final poly = 'x${_sup(2)} − ${k * k}';
      final correct = '(x − $k)(x + $k)';
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(x − $k)${_sup(2)}',
          '(x + $k)${_sup(2)}',
          '(x − ${k * k})(x + 1)',
          'x(x − ${k * k})',
        ],
        explanation:
            '【합차의 역】 a² − b² = (a−b)(a+b)\n'
            '  $poly = x${_sup(2)} − $k${_sup(2)}\n'
            '  = (x − $k)(x + $k)\n\n'
            '【검산(전개)】\n'
            '  (x − $k)(x + $k)\n'
            '  = x·x + x·$k + (−$k)·x + (−$k)·$k\n'
            '  = x² + ${k}x − ${k}x − ${k * k}\n\n'
            '【상쇄】\n'
            '  (+${k}x) + (−${k}x) = 0\n'
            '→ x² − ${k * k}\n\n'
            '※ 중간항이 쌍으로 삭제되는 것이 합차의 특징.',
        hint: 'a²−b² = (a−b)(a+b)',
      );
    }

    if (mode == 2) {
      // 이차 (x+p)(x+q), p < q, 둘 다 0 아님
      var p = r.nextInt(7) - 3; // -3..3
      var q = r.nextInt(7) - 3;
      if (p == 0) p = -2;
      if (q == 0) q = 3;
      if (p == q) q = p + (p < 3 ? 1 : -1);
      if (p > q) {
        final t = p;
        p = q;
        q = t;
      }
      final sum = p + q;
      final prod = p * q;
      final sumPart = sum == 0
          ? ''
          : sum > 0
          ? ' + ${sum}x'
          : ' − ${-sum}x';
      final prodPart = prod >= 0 ? ' + $prod' : ' − ${-prod}';
      final poly = 'x${_sup(2)}$sumPart$prodPart';
      final correct = '${_linFactor('x', p)}${_linFactor('x', q)}';
      // 오답: 부호 반대, 한 쪽만 부호 변경, 합·곱 혼동
      final distractors = <String>[
        '${_linFactor('x', -p)}${_linFactor('x', -q)}',
        '${_linFactor('x', p)}${_linFactor('x', -q)}',
        '${_linFactor('x', -p)}${_linFactor('x', q)}',
        if (prod != 0) '(x + $prod)(x + 1)',
        if (sum != 0) '${_linFactor('x', sum)}(x + 1)',
        '(x + ${prod.abs()})(x − ${prod.abs()})',
      ].where((s) => s != correct).toList();
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: distractors,
        explanation:
            '【합·곱】\n'
            '  x² + (합)x + (곱) 꼴\n'
            '  합 = $sum, 곱 = $prod\n'
            '  → 두 수 $p, $q\n\n'
            '【인수분해】\n'
            '  $poly = $correct\n\n'
            '【검산(전개)】\n'
            '  $correct\n'
            '  = x² + (${p} + ${q})x + (${p})·(${q})\n'
            '  = x² + (${sum})x + ($prod)\n'
            '  = $poly\n\n'
            '※ 합·곱이 모두 맞는 쌍만 정답.',
        hint: '곱 $prod, 합 $sum',
      );
    }

    if (mode == 3) {
      // 완전제곱 (x±k)²
      final k = 2 + r.nextInt(5);
      final neg = r.nextBool();
      if (neg) {
        final poly = 'x${_sup(2)} − ${2 * k}x + ${k * k}';
        final correct = '(x − $k)${_sup(2)}';
        return _mcExpandedForm(
          r: r,
          stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
          correct: correct,
          distractors: [
            '(x + $k)${_sup(2)}',
            '(x − $k)(x + $k)',
            '(x − ${2 * k})(x − 1)',
            '(x − $k)(x − ${k * k})',
          ],
          explanation:
              '【완전제곱】 a² − 2ab + b² = (a−b)²\n'
              '  $poly\n'
              '  = x² − 2·x·$k + $k²\n'
              '  = (x − $k)²\n\n'
              '【검산(전개)】\n'
              '  (x − $k)²\n'
              '  = x² − 2·$k·x + $k²\n'
              '  = $poly\n\n'
              '※ 상수항이 제곱수이고\n'
              '  중간 계수가 ±2√(상수) 이면 완전제곱.',
          hint: '(x−a)²',
        );
      }
      final poly = 'x${_sup(2)} + ${2 * k}x + ${k * k}';
      final correct = '(x + $k)${_sup(2)}';
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(x − $k)${_sup(2)}',
          '(x + $k)(x − $k)',
          '(x + ${2 * k})(x + 1)',
          '(x + $k)(x + ${k * k})',
        ],
        explanation:
            '【완전제곱】 a² + 2ab + b² = (a+b)²\n'
            '  $poly = (x + $k)²\n\n'
            '【검산(전개)】\n'
            '  (x + $k)²\n'
            '  = x² + 2·$k·x + $k²\n'
            '  = $poly',
        hint: '(x+a)²',
      );
    }

    // mode 4: 고정 대표 문항 섞기
    final which = r.nextInt(3);
    if (which == 0) {
      return _mcExpandedForm(
        r: r,
        stem: '2x${_sup(2)} + 4x 를 인수분해한 식으로 알맞은 것은?',
        correct: '2x(x + 2)',
        distractors: [
          '2x(x − 2)',
          '2(x${_sup(2)} + 2x)',
          'x(2x + 4)',
          '2x(x + 4)',
        ],
        explanation:
            '【공통인수】 2x\n'
            '  2x² + 4x = 2x(x + 2)\n\n'
            '【검산】 2x(x+2) = 2x² + 4x',
      );
    }
    if (which == 1) {
      return _mcExpandedForm(
        r: r,
        stem: 'x${_sup(2)} − 9 를 인수분해한 식으로 알맞은 것은?',
        correct: '(x − 3)(x + 3)',
        distractors: [
          '(x − 3)${_sup(2)}',
          '(x + 3)${_sup(2)}',
          '(x − 9)(x + 1)',
          'x(x − 9)',
        ],
        explanation:
            '【합차】 x² − 3² = (x−3)(x+3)\n\n'
            '【검산】\n'
            '  (x−3)(x+3) = x² + 3x − 3x − 9\n'
            '  상쇄: +3x − 3x = 0\n'
            '  → x² − 9',
      );
    }
    return _mcExpandedForm(
      r: r,
      stem: 'x${_sup(2)} + 5x + 6 을 인수분해한 식으로 알맞은 것은?',
      correct: '(x + 2)(x + 3)',
      distractors: [
        '(x − 2)(x − 3)',
        '(x + 1)(x + 6)',
        '(x + 2)(x − 3)',
        '(x − 2)(x + 3)',
      ],
      explanation:
          '【합·곱】 곱=6, 합=5 → 2, 3\n'
          '  x²+5x+6 = (x+2)(x+3)\n\n'
          '【검산(전개)】\n'
          '  (x+2)(x+3)\n'
          '  = x² + 3x + 2x + 6\n'
          '  = x² + 5x + 6',
    );
  }

  // ── 27 공식역 2: 세제곱·a³±b³ 역인수분해 (객관식) ──
  MathProblem _factorReverseCubes(Random r) {
    final k = 1 + r.nextInt(6);
    final mode = r.nextInt(6);
    final k2 = k * k;
    final k3 = k2 * k;
    final c2 = 3 * k;
    final c1 = 3 * k2;

    if (mode == 0) {
      final poly = 'x${_sup(3)} + ${c2}x${_sup(2)} + ${c1}x + $k3';
      final correct = '(x + $k)${_sup(3)}';
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(x − $k)${_sup(3)}',
          '(x + $k)(x${_sup(2)} − ${k}x + $k2)',
          '(x + $k)(x${_sup(2)} + ${k}x + $k2)',
          '(x + ${c2})(x${_sup(2)} + $k3)',
        ],
        explanation:
            '【곱셈공식 2의 역】\n'
            '  a³+3a²b+3ab²+b³ = (a+b)³\n'
            '  $poly\n'
            '  = x³ + 3x²·$k + 3x·$k2 + $k3\n'
            '  = (x + $k)³\n\n'
            '【검산(전개)】\n'
            '  (x+$k)³ = x³+${c2}x²+${c1}x+$k3\n\n'
            '※ 전개 공식을 거꾸로 읽으면 인수분해.',
        hint: '(a+b)³ 꼴',
      );
    }
    if (mode == 1) {
      final poly = 'x${_sup(3)} − ${c2}x${_sup(2)} + ${c1}x − $k3';
      final correct = '(x − $k)${_sup(3)}';
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(x + $k)${_sup(3)}',
          '(x − $k)(x${_sup(2)} + ${k}x + $k2)',
          '(x − $k)(x${_sup(2)} − ${k}x + $k2)',
          '(x − ${c2})(x${_sup(2)} − $k3)',
        ],
        explanation:
            '【곱셈공식 2의 역】\n'
            '  a³−3a²b+3ab²−b³ = (a−b)³\n'
            '  → (x − $k)³\n\n'
            '【검산】 (x−$k)³ = $poly',
        hint: '(a−b)³ 꼴',
      );
    }
    if (mode == 2) {
      // x³ + k³ = (x+k)(x²−kx+k²)
      final poly = 'x${_sup(3)} + $k3';
      final correct = '(x + $k)(x${_sup(2)} − ${k}x + $k2)';
      return _mcExpandedForm(
        r: r,
        stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(x − $k)(x${_sup(2)} + ${k}x + $k2)',
          '(x + $k)${_sup(3)}',
          '(x + $k)(x${_sup(2)} + ${k}x + $k2)',
          '(x + $k3)(x${_sup(2)} + 1)',
        ],
        explanation:
            '【a³+b³의 역】\n'
            '  a³+b³ = (a+b)(a²−ab+b²)\n'
            '  $poly = x³ + $k³\n'
            '  = (x+$k)(x²−${k}x+$k2)\n\n'
            '【검산(전개·상쇄)】\n'
            '  (x+$k)(x²−${k}x+$k2)\n'
            '  = x³−${k}x²+$k2 x + ${k}x²−$k2 x+$k3\n'
            '  상쇄: −${k}x²+${k}x², +$k2 x−$k2 x\n'
            '  → x³ + $k3',
        hint: 'a³+b³',
      );
    }
    // mode 3: x³ − k³
    final poly = 'x${_sup(3)} − $k3';
    final correct = '(x − $k)(x${_sup(2)} + ${k}x + $k2)';
    return _mcExpandedForm(
      r: r,
      stem: '$poly 를 인수분해한 식으로 알맞은 것은?',
      correct: correct,
      distractors: [
        '(x + $k)(x${_sup(2)} − ${k}x + $k2)',
        '(x − $k)${_sup(3)}',
        '(x − $k)(x${_sup(2)} − ${k}x + $k2)',
        '(x − $k3)(x${_sup(2)} + 1)',
      ],
      explanation:
          '【a³−b³의 역】\n'
          '  a³−b³ = (a−b)(a²+ab+b²)\n'
          '  → (x−$k)(x²+${k}x+$k2)\n\n'
          '【검산】 전개 후 교차항 상쇄 → x³−$k3',
      hint: 'a³−b³',
    );
  }

  // ── 28 공식역 3: 4차 특수·세문자 세제곱 역 (객관식) ──
  MathProblem _factorReverseSpecial(Random r) {
    final mode = r.nextInt(8);
    final letters = [
      ['a', 'b'],
      ['x', 'y'],
      ['p', 'q'],
      ['m', 'n'],
    ];
    final pair = letters[r.nextInt(letters.length)];
    final A = pair[0];
    final B = pair[1];
    if (mode == 0) {
      final correct =
          '($A${_sup(2)} + $A$B + $B${_sup(2)})($A${_sup(2)} − $A$B + $B${_sup(2)})';
      return _mcExpandedForm(
        r: r,
        stem:
            '$A${_sup(4)} + $A${_sup(2)}$B${_sup(2)} + $B${_sup(4)} 를\n'
            '인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '($A${_sup(2)} + $B${_sup(2)})${_sup(2)}',
          '($A${_sup(2)} + $A$B + $B${_sup(2)})${_sup(2)}',
          '($A + $B)${_sup(4)}',
          '($A${_sup(2)} − $B${_sup(2)})($A${_sup(2)} + $B${_sup(2)})',
        ],
        explanation:
            '【곱셈공식 3의 역】\n'
            '  (a²+ab+b²)(a²−ab+b²) = a⁴+a²b²+b⁴\n'
            '  → 역으로 인수분해\n\n'
            '【검산】 전개 시 ±a³b, ±ab³ 상쇄\n'
            '  → a⁴ + a²b² + b⁴',
        hint: '공식 3 역',
      );
    }
    if (mode == 1) {
      final correct = '(x${_sup(2)} + x + 1)(x${_sup(2)} − x + 1)';
      return _mcExpandedForm(
        r: r,
        stem:
            'x${_sup(4)} + x${_sup(2)} + 1 을 인수분해한 식으로\n'
            '알맞은 것은?',
        correct: correct,
        distractors: [
          '(x${_sup(2)} + 1)${_sup(2)}',
          '(x${_sup(2)} − x + 1)${_sup(2)}',
          '(x${_sup(2)} + x + 1)${_sup(2)}',
          '(x${_sup(4)} + 1)(x${_sup(2)} + 1)',
        ],
        explanation:
            '【공식 3 역 · b=1】\n'
            '  x⁴+x²+1 = (x²+x+1)(x²−x+1)\n\n'
            '【검산】 전개 후 ±x³, ±x 상쇄',
      );
    }
    if (mode == 2) {
      final correct =
          '(a + b + c)(a${_sup(2)} + b${_sup(2)} + c${_sup(2)} − ab − bc − ca)';
      return _mcExpandedForm(
        r: r,
        stem:
            'a${_sup(3)} + b${_sup(3)} + c${_sup(3)} − 3abc 를\n'
            '인수분해한 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(a + b + c)${_sup(3)}',
          '(a + b + c)(a${_sup(2)} + b${_sup(2)} + c${_sup(2)} + ab + bc + ca)',
          '(a + b)(b + c)(c + a)',
          'a³ + b³ + c³',
        ],
        explanation:
            '【곱셈공식 4의 역】\n'
            '  a³+b³+c³−3abc\n'
            '  = (a+b+c)(a²+b²+c²−ab−bc−ca)\n\n'
            '【검산】 전개 시 교차항 상쇄, abc 계수 −3',
        hint: '공식 4 역',
      );
    }
    if (mode == 3) {
      final correct =
          '(a${_sup(2)} + b${_sup(2)})${_sup(2)} − 3a${_sup(2)}b${_sup(2)}';
      return _mcExpandedForm(
        r: r,
        stem:
            'a${_sup(4)} − a${_sup(2)}b${_sup(2)} + b${_sup(4)} 와\n'
            '같은 식으로 알맞은 것은?',
        correct: correct,
        distractors: [
          '(a${_sup(2)} + b${_sup(2)})${_sup(2)} − a${_sup(2)}b${_sup(2)}',
          '(a${_sup(2)} + ab + b${_sup(2)})(a${_sup(2)} − ab + b${_sup(2)})',
          '(a${_sup(2)} − b${_sup(2)})${_sup(2)}',
          '(a${_sup(2)} + b${_sup(2)})${_sup(2)} + 3a${_sup(2)}b${_sup(2)}',
        ],
        explanation:
            '【공식 3 변형】\n'
            '  (a²+b²)² = a⁴+2a²b²+b⁴\n'
            '  a⁴−a²b²+b⁴\n'
            '  = a⁴+2a²b²+b⁴ − 3a²b²\n'
            '  = (a²+b²)² − 3a²b²\n\n'
            '※ a⁴+a²b²+b⁴ 과 중간 부호만 다름.',
      );
    }

    if (mode == 4) {
      final k = 2 + r.nextInt(3);
      final kk = k * k;
      final k4 = kk * kk;
      return _mcExpandedForm(
        r: r,
        stem:
            'x${_sup(4)} + ${kk}x${_sup(2)} + $k4 를\n'
            '인수분해한 식으로 알맞은 것은?',
        correct: '(x${_sup(2)} + ${k}x + $kk)(x${_sup(2)} − ${k}x + $kk)',
        distractors: [
          '(x${_sup(2)} + $kk)${_sup(2)}',
          '(x${_sup(2)} + ${k}x + $kk)${_sup(2)}',
          '(x + $k)${_sup(4)}',
          '(x${_sup(2)} − $kk)(x${_sup(2)} + $kk)',
        ],
        explanation:
            '【공식 3 역 · b=$k】\n'
            '  x⁴ + ${kk}x² + $k4\n'
            '  = (x²+${k}x+$kk)(x²−${k}x+$kk)',
        hint: 'a=x, b=$k',
      );
    }

    if (mode == 5) {
      return _mcExpandedForm(
        r: r,
        stem:
            'x${_sup(3)} + y${_sup(3)} + z${_sup(3)} − 3xyz 를\n'
            '인수분해한 식으로 알맞은 것은?',
        correct:
            '(x + y + z)(x${_sup(2)} + y${_sup(2)} + z${_sup(2)} − xy − yz − zx)',
        distractors: [
          '(x + y + z)${_sup(3)}',
          '(x + y + z)(x${_sup(2)} + y${_sup(2)} + z${_sup(2)} + xy + yz + zx)',
          '(x + y)(y + z)(z + x)',
          'x³ + y³ + z³',
        ],
        explanation:
            '【공식 4 역 · 문자 x,y,z】\n'
            '  = (x+y+z)(x²+y²+z²−xy−yz−zx)',
        hint: '공식 4 역',
      );
    }

    if (mode == 6) {
      final a = 1 + r.nextInt(3);
      final b = 1 + r.nextInt(2);
      final val = a * a * a * a + a * a * b * b + b * b * b * b;
      return _mcExpandedForm(
        r: r,
        stem:
            '$A=$a, $B=$b 일 때\n'
            '$A${_sup(4)}+$A${_sup(2)}$B${_sup(2)}+$B${_sup(4)} 의 값은?',
        correct: '$val',
        distractors: [
          '${a * a * a * a + b * b * b * b}',
          '${(a * a + b * b) * (a * a + b * b)}',
          '${val + a}',
          '${a * a + b * b}',
        ],
        explanation:
            '【대입】 $a⁴ + $a²·$b² + $b⁴ = $val\n'
            '검산: ($A²+$A$B+$B²)($A²−$A$B+$B²) 에 같은 수.',
        hint: '수 대입',
      );
    }

    return _mcExpandedForm(
      r: r,
      stem:
          '$A${_sup(3)}+$B${_sup(3)}+1−3$A$B 를 인수분해하면?\n'
          '(셋째 문자 = 1)',
      correct:
          '($A + $B + 1)($A${_sup(2)} + $B${_sup(2)} + 1 − $A$B − $B − $A)',
      distractors: [
        '($A + $B + 1)${_sup(3)}',
        '($A + $B)($A${_sup(2)} − $A$B + $B${_sup(2)})',
        '$A³+$B³+1',
        '($A + $B − 1)($A${_sup(2)}+$B${_sup(2)}+1)',
      ],
      explanation:
          '【공식 4 역 · c=1】\n'
          '  ($A+$B+1)($A²+$B²+1−$A$B−$B−$A)',
      hint: 'c=1',
    );
  }

  // ── 29 수치대입법: 고차식 유리근 후보 대입 ──
  MathProblem _numericalSubstitution(Random r) {
    final mode = r.nextInt(5);

    int evalCubic(int b, int c, int d, int x) =>
        x * x * x - b * x * x + c * x - d;

    if (mode == 0) {
      final r1 = r.nextBool() ? 1 : -1;
      final r2 = 2 + r.nextInt(5); // 2..6
      final r3 = r.nextBool() ? -r2 : (r2 + 1 + r.nextInt(2));
      final roots = [r1, r2, r3];
      final b = r1 + r2 + r3;
      final c = r1 * r2 + r2 * r3 + r3 * r1;
      final d = r1 * r2 * r3;
      final poly = b == 0
          ? 'x${_sup(3)} + ${c}x − $d'
          : (b > 0
                ? 'x${_sup(3)} − ${b}x${_sup(2)} + ${c}x − $d'
                : 'x${_sup(3)} + ${-b}x${_sup(2)} + ${c}x − $d');
      final alpha = roots[r.nextInt(3)];
      final wrongs = [0, 4, 5, -4, -5].where((v) => !roots.contains(v)).toList()
        ..shuffle(r);
      final opts = <int>[alpha, ...wrongs.take(3)]..shuffle(r);
      final correctIdx = opts.indexOf(alpha) + 1;
      final buf = StringBuffer()
        ..writeln('f(x) = $poly 이다.')
        ..writeln('수치대입법으로 f(k)=0 이 되는 k 를 고르면?')
        ..writeln('(답: 번호 1~4)\n');
      for (var i = 0; i < 4; i++) {
        buf.writeln('${i + 1}. ${opts[i]}');
      }
      return MathProblem(
        question: buf.toString().trim(),
        answer: '$correctIdx',
        explanation:
            '【수치대입법】\n'
            '  가능한 유리근 후보를 하나씩 대입해\n'
            '  f(k)=0 인지 확인한다.\n\n'
            '  f($alpha) = 0 ✓  (근 $r1, $r2, $r3 중 하나)\n\n'
            '【장점】 계산이 단순, 후보를 바로 검증\n'
            '【단점】 후보가 많으면 번거로움\n'
            '  → 다음: 인수정리·조립제로 이어감',
        horizontalLayout: false,
        hint: 'f(k)=0 인 k',
      );
    }

    if (mode == 1) {
      final r1 = 1 + r.nextInt(4);
      final r2 = r1 + 1 + r.nextInt(2);
      final r3 = r2 + 1 + r.nextInt(2);
      final b = r1 + r2 + r3;
      final c = r1 * r2 + r2 * r3 + r3 * r1;
      final d = r1 * r2 * r3;
      final poly = 'x${_sup(3)} − ${b}x${_sup(2)} + ${c}x − $d';
      return MathProblem(
        question:
            'f(x) = $poly 이다.\n'
            '수치대입법: f($r2) 의 값은?',
        answer: '0',
        explanation:
            '【대입】 f($r2)\n'
            '  = $r2³ − $b·$r2² + $c·$r2 − $d\n'
            '  = ${evalCubic(b, c, d, r2)}\n\n'
            '【의미】 f($r2)=0 → (x−$r2) 가 인수 후보\n'
            '  (인수정리로 확정)\n\n'
            '【장점】 한 점 계산으로 인수 가능성 확인\n'
            '【단점】 0이 아니면 다른 후보를 또 대입',
        horizontalLayout: false,
      );
    }

    if (mode == 2) {
      final r1 = 1 + r.nextInt(2);
      final r2 = r1 + 1;
      final r3 = r2 + 1;
      final b = r1 + r2 + r3;
      final c = r1 * r2 + r2 * r3 + r3 * r1;
      final d = r1 * r2 * r3;
      final poly = 'x${_sup(3)} − ${b}x${_sup(2)} + ${c}x − $d';
      final notRoot = 0;
      final opts = [r1, r2, r3, notRoot]..shuffle(r);
      final correctIdx = opts.indexOf(notRoot) + 1;
      final buf = StringBuffer()
        ..writeln('f(x) = $poly')
        ..writeln('수치대입법으로 f(k)≠0 인 k 는?')
        ..writeln('(답: 번호 1~4)\n');
      for (var i = 0; i < 4; i++) {
        buf.writeln('${i + 1}. ${opts[i]}');
      }
      return MathProblem(
        question: buf.toString().trim(),
        answer: '$correctIdx',
        explanation:
            '【대입 결과】\n'
            '  f($r1)=0, f($r2)=0, f($r3)=0,\n'
            '  f(0)=${-d}≠0\n\n'
            '  따라서 k=0 은 근이 아니다.\n\n'
            '【장점】 틀린 후보를 빠르게 배제',
        horizontalLayout: false,
      );
    }

    if (mode == 3) {
      final constTerm = 2 + r.nextInt(3); // 2,3,4
      final poly = 'x${_sup(3)} − 2x${_sup(2)} − x + $constTerm';
      final cands = switch (constTerm) {
        2 => '±1, ±2',
        3 => '±1, ±3',
        _ => '±1, ±2, ±4',
      };
      final wrongA = switch (constTerm) {
        2 => '±1, ±2, ±3',
        3 => '±1, ±2, ±3',
        _ => '±1, ±4',
      };
      return _mcExpandedForm(
        r: r,
        stem:
            'f(x) = $poly 의\n'
            '유리근 후보(상수항 약수 / 최고차 약수)로\n'
            '알맞은 집합은?',
        correct: cands,
        distractors: [
          wrongA,
          '±1',
          '1, $constTerm only (양수만)',
          '±$constTerm, ±${constTerm + 1}',
        ],
        explanation:
            '【유리근 정리 · 수치대입 준비】\n'
            '  최고차 계수 1, 상수항 $constTerm\n'
            '  후보 = ±(상수항의 약수)\n'
            '       = $cands\n\n'
            '【다음 단계】 후보를 대입 → f(k)=0 확인',
        hint: '±상수항 약수',
      );
    }

    final ask = 1 + r.nextInt(3);
    final r1 = 1;
    final r2 = 2;
    final r3 = 3;
    final b = 6;
    final c = 11;
    final d = 6;
    final val = evalCubic(b, c, d, ask);
    return MathProblem(
      question:
          'f(x) = x${_sup(3)} − 6x${_sup(2)} + 11x − 6 이다.\n'
          '수치대입법으로 f($ask) 의 값은?',
      answer: '$val',
      explanation:
          '【대입】 f($ask)\n'
          '  = $ask³ − 6·$ask² + 11·$ask − 6\n'
          '  = $val\n'
          '${val == 0 ? '→ (x−$ask) 인수 후보' : '→ $ask 는 근이 아님 (다른 후보 대입)'}\n'
          '근은 $r1, $r2, $r3.',
      horizontalLayout: false,
    );
  }

  // ── 10 인수분해 2 (a≠1) ──
  MathProblem _factor2(Random r) {
    const formula = '(ax + p)(x + q) = ax² + (aq + p)x + pq';
    // 이론 예: 2x²+5x+2 = (2x+1)(x+2)
    if (r.nextInt(5) == 0) {
      final which = r.nextInt(2);
      if (which == 0) {
        return MathProblem(
          question: '2x${_sup(2)} + 5x + 2 = (2x + m)(x + n) 에서 m 의 값은?',
          answer: '1',
          explanation: HighGeometryExplanation.build(
            formula: formula,
            steps: [
              '상수항 2 = m × n, x의 계수 5 = 2n + m',
              'm=1, n=2 이면 2×2 + 1 = 5 이므로 성립',
            ],
            solutionSteps: '(2x+1)(x+2) 전개 = 2x²+4x+x+2 = 2x²+5x+2\nm = 1',
          ),
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question: '2x${_sup(2)} + 5x + 2 = (2x + m)(x + n) 에서 n 의 값은?',
        answer: '2',
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: [
            '상수항 2 = m × n, x의 계수 5 = 2n + m',
            'm=1, n=2 이면 2×2 + 1 = 5 이므로 성립',
          ],
          solutionSteps: '(2x+1)(x+2) 전개 = 2x²+4x+x+2 = 2x²+5x+2\nn = 2',
        ),
        horizontalLayout: true,
      );
    }

    final a = 2 + r.nextInt(2); // 2~3
    final p = 1 + r.nextInt(3);
    final q = 1 + r.nextInt(3);
    // (ax+p)(x+q) = ax²+(aq+p)x+pq
    final mid = a * q + p;
    final c = p * q;
    final left = '${a}x${_sup(2)} + ${mid}x + $c';
    final which = r.nextInt(3);
    if (which == 0) {
      return MathProblem(
        question: '$left = (${a}x + m)(x + n) 에서 m 의 값은?',
        answer: '$p',
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: ['(${a}x + $p)(x + $q) 를 전개해 본다', 'm = $p'],
          solutionSteps: '(${a}x+$p)(x+$q) 전개 = $left 이므로 m = $p',
        ),
        horizontalLayout: true,
        hint: 'm (상수항 쪽)',
      );
    }
    if (which == 1) {
      return MathProblem(
        question: '$left = (${a}x + m)(x + n) 에서 n 의 값은?',
        answer: '$q',
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: ['(${a}x + $p)(x + $q) 를 전개해 본다', 'n = $q'],
          solutionSteps: '(${a}x+$p)(x+$q) 전개 = $left 이므로 n = $q',
        ),
        horizontalLayout: true,
        hint: 'n',
      );
    }
    // 인수 곱만 주고 전개 상수항 (등호·완성된 좌변 없음 → 답이 식에 보이지 않음)
    return MathProblem(
      question: '(${a}x + $p)(x + $q) 을 전개한 식의 상수항은?',
      answer: '$c',
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: ['상수항은 두 상수의 곱', '$p × $q = $c'],
        solutionSteps: '상수항 = $p · $q = $c (검산: 전개 = $left)',
      ),
      horizontalLayout: true,
      hint: '두 상수 인수의 곱',
    );
  }

  // ── 13 미정계수법 2 — 연립·일차방정식으로 계수 결정 ──
  MathProblem _undetermined2(Random r) {
    final mode = r.nextInt(5);

    if (mode == 0) {
      // f=ax+b, 두 점 → 연립 (일차방정식 2개)
      final a = 1 + r.nextInt(5);
      final b = r.nextInt(7) - 2;
      final x1 = 1;
      final x2 = 2 + r.nextInt(2);
      final y1 = a * x1 + b;
      final y2 = a * x2 + b;
      final askA = r.nextBool();
      return MathProblem(
        question:
            'f(x) = ax + b 이고\n'
            'f($x1) = $y1, f($x2) = $y2 일 때\n'
            '${askA ? 'a' : 'b'} 의 값은?',
        answer: askA ? '$a' : '$b',
        explanation:
            '① a·$x1 + b = $y1\n'
            '② a·$x2 + b = $y2\n'
            '②−①: a·${x2 - x1} = ${y2 - y1} → a = $a\n'
            '→ b = $b',
        horizontalLayout: false,
        hint: '두 식을 빼서 a 소거',
      );
    }

    if (mode == 1) {
      // a+b=s, a−b=d
      final a = 3 + r.nextInt(5);
      final b = 1 + r.nextInt(a - 1);
      final s = a + b;
      final d = a - b;
      final askA = r.nextBool();
      return MathProblem(
        question:
            '다음 연립방정식에서 ${askA ? 'a' : 'b'} 의 값은?\n'
            '  a + b = $s\n'
            '  a − b = $d',
        answer: askA ? '$a' : '$b',
        explanation:
            '더하면 2a = ${s + d} → a = $a\n'
            '빼면 2b = ${s - d} → b = $b',
        horizontalLayout: false,
      );
    }

    if (mode == 2) {
      // (x+A)(x+B), 합·곱 → 이차방정식
      final p = 1 + r.nextInt(5);
      var q = 1 + r.nextInt(5);
      while (q == p) {
        q = 1 + r.nextInt(5);
      }
      final lo = p < q ? p : q;
      final hi = p < q ? q : p;
      final s = p + q;
      final prod = p * q;
      return MathProblem(
        question:
            '항등식 x${_sup(2)} + ${s}x + $prod = (x + A)(x + B) (A ≤ B)\n'
            '전개하면 A+B=$s, AB=$prod.\n'
            'A 의 값은?',
        answer: '$lo',
        explanation:
            'A, B는 t² − ${s}t + $prod = 0 의 두 근\n'
            '→ A=$lo, B=$hi (A≤B)',
        horizontalLayout: false,
        hint: '합·곱 → 이차방정식',
      );
    }

    if (mode == 3) {
      // f=ax²+bx+c, f(0),f(1),f(2) 연립
      final a = 1 + r.nextInt(3);
      final b = r.nextInt(5) - 2;
      final c = r.nextInt(5) - 1;
      final f0 = c;
      final f1 = a + b + c;
      final f2 = 4 * a + 2 * b + c;
      return MathProblem(
        question:
            'f(x) = ax${_sup(2)} + bx + c 이고\n'
            'f(0)=$f0, f(1)=$f1, f(2)=$f2 일 때 a 의 값은?',
        answer: '$a',
        explanation:
            'f(0)=c → c=$f0\n'
            'f(1)=a+b+c=$f1 → a+b=${f1 - f0}\n'
            'f(2)=4a+2b+c=$f2\n'
            '연립 → a=$a, b=$b, c=$c',
        horizontalLayout: false,
        hint: 'f(0)으로 c, 연립으로 a·b',
      );
    }

    // mode 4: (2x+A)(x+B)=…, 두 조건으로 A,B
    final aa = 1 + r.nextInt(3);
    final bb = 1 + r.nextInt(3);
    final mid = 2 * bb + aa;
    final c = aa * bb;
    final left = '2x${_sup(2)} + ${mid}x + $c';
    final askA = r.nextBool();
    return MathProblem(
      question:
          '항등식 $left = (2x + A)(x + B) 일 때\n'
          '${askA ? 'A' : 'B'} 의 값은?',
      answer: askA ? '$aa' : '$bb',
      explanation:
          '전개: 2x² + (2B+A)x + AB\n'
          '상수: AB = $c\n'
          'x계수: 2B+A = $mid\n'
          '→ A=$aa, B=$bb',
      horizontalLayout: false,
      hint: '상수항·x계수 연립',
    );
  }

  // ── 25 미정계수법 3 — 알려진 일차인수로 나머지 인수 구하기 ──
  /// 예: x³+…=(x−α)(x²+px+q) 전개 후 p,q 연립
  /// 예: 이차 (x−α)(x+m) 형태로 m 구하기
  MathProblem _undetermined3KnownFactor(Random r) {
    final mode = r.nextInt(4);

    if (mode == 0) {
      // 이차: x²−sx+p = (x−α)(x−β), α 주어짐, β 구하기
      final alpha = 1 + r.nextInt(4);
      final beta = 1 + r.nextInt(5);
      if (beta == alpha) {
        return _undetermined3KnownFactor(r);
      }
      final s = alpha + beta;
      final prod = alpha * beta;
      final poly = 'x${_sup(2)} − ${s}x + $prod';
      return MathProblem(
        question:
            '$poly = (x − $alpha)(x + m) 꼴로 인수분해할 때\n'
            '(부호를 m에 흡수: x+m = x−(−m))\n'
            '실제로는 (x−$alpha)(x−β) 에서 β 의 값은?',
        answer: '$beta',
        explanation:
            '전개: (x−$alpha)(x−β)\n'
            '  = x² − ($alpha+β)x + $alpha·β\n\n'
            '합: $alpha+β = $s → β = $beta\n'
            '곱: $alpha·β = $prod → β = $beta\n'
            '→ (x−$alpha)(x−$beta)',
        horizontalLayout: false,
        hint: '합 또는 곱으로 β',
      );
    }

    if (mode == 1) {
      // 이차 monic: (x−k)(x+m) = x²+(m−k)x − km, k known
      final k = 1 + r.nextInt(4);
      final m = r.nextInt(6) - 2;
      final mm = m == 0 ? 2 : m;
      final mid = mm - k;
      final c = -k * mm;
      final midS = mid >= 0 ? '+ ${mid}x' : '− ${-mid}x';
      final cS = c >= 0 ? '+ $c' : '− ${-c}';
      final poly = 'x${_sup(2)} $midS $cS';
      return MathProblem(
        question:
            '항등식 $poly = (x − $k)(x + m) 일 때\n'
            'm 의 값은?',
        answer: '$mm',
        explanation:
            '전개: x(x+m)−$k(x+m)\n'
            '  = x² + mx − ${k}x − ${k}m\n'
            '  = x² + (m−$k)x − ${k}m\n\n'
            '상수항: −${k}m = $c → m = $mm\n'
            '검산 x계수: m−$k = $mid',
        horizontalLayout: false,
        hint: '상수항으로 m',
      );
    }

    if (mode == 2) {
      // 삼차: (x−α)(x²+px+q) = cubic
      final alpha = 1 + r.nextInt(3);
      final p = r.nextInt(5) - 2;
      final pp = p == 0 ? 1 : p;
      final q = r.nextInt(5) - 2;
      final qq = q == 0 ? 2 : q;
      // (x−α)(x²+px+q) = x³+px²+qx −αx² −αpx −αq
      // = x³ + (p−α)x² + (q−αp)x − αq
      final a2 = pp - alpha;
      final a1 = qq - alpha * pp;
      final a0 = -alpha * qq;
      final s2 = a2 >= 0 ? '+ ${a2}x${_sup(2)}' : '− ${-a2}x${_sup(2)}';
      final s1 = a1 >= 0 ? '+ ${a1}x' : '− ${-a1}x';
      final s0 = a0 >= 0 ? '+ $a0' : '− ${-a0}';
      final poly = 'x${_sup(3)} $s2 $s1 $s0';
      final askP = r.nextBool();
      return MathProblem(
        question:
            '항등식\n$poly\n'
            '= (x − $alpha)(x${_sup(2)} + px + q)\n'
            '일 때 ${askP ? 'p' : 'q'} 의 값은?',
        answer: askP ? '$pp' : '$qq',
        explanation:
            '전개: x·x² + p x² + q x\n'
            '    −$alpha x² − $alpha p x − $alpha q\n'
            '  = x³ + (p−$alpha)x² + (q−${alpha}p)x − ${alpha}q\n\n'
            'x²: p−$alpha = $a2 → p = $pp\n'
            '상수: −${alpha}q = $a0 → q = $qq',
        horizontalLayout: false,
        hint: 'x² 계수·상수항 비교',
      );
    }

    // mode 3: 이차 a≠1, (2x+1)(x+m)
    final m = 1 + r.nextInt(4);
    final mid = 2 * m + 1;
    final c = m;
    final left = '2x${_sup(2)} + ${mid}x + $c';
    return MathProblem(
      question:
          '항등식 $left = (2x + 1)(x + m) 일 때\n'
          'm 의 값은?',
      answer: '$m',
      explanation:
          '전개: 2x(x+m)+1(x+m)\n'
          '  = 2x² + 2mx + x + m\n'
          '  = 2x² + (2m+1)x + m\n\n'
          '상수항: m = $c\n'
          '검산 x계수: 2m+1 = $mid',
      horizontalLayout: false,
      hint: '상수항 = m',
    );
  }

  // ── 16 3차 미정계수 ──
  MathProblem _undeterminedCubic(Random r) {
    // 이론 예: (x+1)(x+2)(x+3) = x³+6x²+11x+6
    if (r.nextInt(5) == 0) {
      final which = r.nextInt(3);
      if (which == 0) {
        return MathProblem(
          question:
              '항등식 (x + 1)(x + 2)(x + 3) = x${_sup(3)} + Ax${_sup(2)} + Bx + C\n'
              '에서 A 의 값은?',
          answer: '6',
          explanation: 'A = 1+2+3 = 6 (x² 계수)',
          horizontalLayout: true,
        );
      }
      if (which == 1) {
        return MathProblem(
          question:
              '항등식 (x + 1)(x + 2)(x + 3) = x${_sup(3)} + Ax${_sup(2)} + Bx + C\n'
              '에서 C 의 값은?',
          answer: '6',
          explanation: 'C = 1·2·3 = 6 (상수항)',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question:
            '항등식 (x + 1)(x + 2)(x + 3) = x${_sup(3)} + Ax${_sup(2)} + Bx + C\n'
            '에서 B 의 값은?',
        answer: '11',
        explanation: 'B = 1·2+1·3+2·3 = 2+3+6 = 11',
        horizontalLayout: true,
      );
    }

    final mode = r.nextInt(4);
    final p = 1 + r.nextInt(3);
    final q = 1 + r.nextInt(3);
    final s = 1 + r.nextInt(3);
    // (x+p)(x+q)(x+s) = x³ + A x² + B x + C
    final A = p + q + s;
    final B = p * q + p * s + q * s;
    final C = p * q * s;

    if (mode == 0) {
      final ask = r.nextInt(3); // A,B,C
      final ans = ask == 0 ? A : (ask == 1 ? B : C);
      final name = ask == 0 ? 'A' : (ask == 1 ? 'B' : 'C');
      return MathProblem(
        question:
            '항등식 (x + $p)(x + $q)(x + $s)\n'
            '= x${_sup(3)} + Ax${_sup(2)} + Bx + C 에서 $name 의 값은?',
        answer: '$ans',
        explanation:
            'A=p+q+s=$A\n'
            'B=pq+ps+qs=$B\n'
            'C=pqs=$C',
        horizontalLayout: true,
        hint: name == 'A' ? '세 근(상수)의 합' : (name == 'C' ? '세 수의 곱' : '둘씩 곱의 합'),
      );
    }

    if (mode == 1) {
      // 계수 비교: left given expanded, form (x+a)(x+b)(x+c)
      return MathProblem(
        question:
            '항등식 x${_sup(3)} + ${A}x${_sup(2)} + ${B}x + $C\n'
            '= (x + a)(x + b)(x + c) 일 때 a + b + c 의 값은?',
        answer: '$A',
        explanation: 'x² 계수 비교: a+b+c = $A',
        horizontalLayout: true,
      );
    }

    if (mode == 2) {
      // (x+k)(x² + mx + n) form — ask k or m
      final k = 1 + r.nextInt(4);
      final m = 1 + r.nextInt(4);
      final n = 1 + r.nextInt(5);
      // (x+k)(x²+mx+n) = x³+(m+k)x²+(n+km)x+kn
      final a2 = m + k;
      final a1 = n + k * m;
      final a0 = k * n;
      final askK = r.nextBool();
      if (askK) {
        return MathProblem(
          question:
              '항등식 x${_sup(3)} + ${a2}x${_sup(2)} + ${a1}x + $a0\n'
              '= (x + k)(x${_sup(2)} + mx + n) 이고 n = $n 일 때 k 의 값은?',
          answer: '$k',
          explanation:
              '상수항: k·n = $a0 → k·$n = $a0 → k=$k\n'
              '(검산: m=$m)',
          horizontalLayout: true,
          hint: '상수항 = k·n',
        );
      }
      return MathProblem(
        question:
            '항등식 x${_sup(3)} + ${a2}x${_sup(2)} + ${a1}x + $a0\n'
            '= (x + $k)(x${_sup(2)} + mx + n) 일 때 m 의 값은?',
        answer: '$m',
        explanation:
            'x² 계수: m + $k = $a2 → m = $m\n'
            '또는 상수: $k·n = $a0 → n=$n',
        horizontalLayout: true,
        hint: 'x² 계수 = m+k',
      );
    }

    // mode 3: f(x)=ax³+bx²+cx+d, f(0)으로 d, 간단한 비교
    final a = 1 + r.nextInt(2);
    final b = r.nextInt(5) - 1;
    final c = r.nextInt(5) - 1;
    final d = r.nextInt(5) - 1;
    final poly = _polyDesc([(a, 3), (b, 2), (c, 1), (d, 0)]);
    final which = r.nextInt(3);
    if (which == 0) {
      return MathProblem(
        question:
            '항등식 $poly = Ax${_sup(3)} + Bx${_sup(2)} + Cx + D\n'
            '에서 A 의 값은?',
        answer: '$a',
        explanation: 'x³ 계수 비교: A = $a',
        horizontalLayout: true,
      );
    }
    if (which == 1) {
      return MathProblem(
        question:
            '항등식 $poly = Ax${_sup(3)} + Bx${_sup(2)} + Cx + D\n'
            '에서 D 의 값은?',
        answer: '$d',
        explanation: '상수항 비교: D = $d',
        horizontalLayout: true,
        hint: 'D = 상수항 (부호 포함)',
      );
    }
    return MathProblem(
      question: 'f(x) = $poly 일 때 f(0) 의 값은?',
      answer: '$d',
      explanation: 'f(0) = 상수항 = $d',
      horizontalLayout: true,
    );
  }

  // ── 17 4차 미정계수 ──
  MathProblem _undeterminedQuartic(Random r) {
    // 이론 예: (x²+3x+2)(x²+x+1) 또는 (x+1)(x+2)(x+3)(x+4)
    if (r.nextInt(5) == 0) {
      final which = r.nextInt(2);
      if (which == 0) {
        return MathProblem(
          question:
              '항등식 (x + 1)(x + 2)(x + 3)(x + 4)\n'
              '= x${_sup(4)} + Ax${_sup(3)} + … 에서 A 의 값은?',
          answer: '10',
          explanation: 'A = 1+2+3+4 = 10 (x³ 계수)',
          horizontalLayout: true,
        );
      }
      return MathProblem(
        question:
            '항등식 (x${_sup(2)} + 3x + 2)(x${_sup(2)} + x + 1)\n'
            '= x${_sup(4)} + Ax${_sup(3)} + … 에서 A 의 값은?',
        answer: '4',
        explanation:
            'x³ 계수 = 1·1 + 3·1 = 1+3 = 4\n'
            '(각 인수의 x²·x 교차)',
        horizontalLayout: true,
      );
    }

    final mode = r.nextInt(4);

    if (mode == 0) {
      // (x+p)(x+q)(x+s)(x+t) monic → A = sum, D = product
      final p = 1 + r.nextInt(3);
      final q = 1 + r.nextInt(3);
      final s = 1 + r.nextInt(3);
      final t = 1 + r.nextInt(3);
      final A = p + q + s + t;
      final Cconst = p * q * s * t;
      final askA = r.nextBool();
      return MathProblem(
        question:
            '항등식 (x + $p)(x + $q)(x + $s)(x + $t)\n'
            '= x${_sup(4)} + Ax${_sup(3)} + … + D 에서 '
            '${askA ? 'A' : 'D'} 의 값은?',
        answer: askA ? '$A' : '$Cconst',
        explanation:
            'A = $p+$q+$s+$t = $A\n'
            'D = $p·$q·$s·$t = $Cconst',
        horizontalLayout: true,
        hint: askA ? '네 수의 합' : '네 수의 곱(상수항)',
      );
    }

    if (mode == 1) {
      // (x² + u x + v)(x² + w x + z)
      final u = 1 + r.nextInt(4);
      final v = 1 + r.nextInt(4);
      final w = 1 + r.nextInt(3);
      final z = 1 + r.nextInt(4);
      // x⁴ + (u+w)x³ + (v+z+uw)x² + (uz+vw)x + vz
      final A = u + w;
      final D = v * z;
      final askA = r.nextBool();
      String lin(int c) => c == 1 ? 'x' : '${c}x';
      return MathProblem(
        question:
            '항등식 (x${_sup(2)} + ${lin(u)} + $v)(x${_sup(2)} + ${lin(w)} + $z)\n'
            '= x${_sup(4)} + Ax${_sup(3)} + … + E 에서 '
            '${askA ? 'A' : 'E'} 의 값은?',
        answer: askA ? '$A' : '$D',
        explanation:
            'A = $u + $w = $A (x³ 계수)\n'
            'E = $v · $z = $D (상수항)',
        horizontalLayout: true,
      );
    }

    if (mode == 2) {
      // reverse: given expanded monic quartic from two quadratics, find u
      final u = 1 + r.nextInt(3);
      final v = 1 + r.nextInt(3);
      final w = 1 + r.nextInt(3);
      final z = 1 + r.nextInt(3);
      final A = u + w;
      final wStr = w == 1 ? 'x' : '${w}x';
      return MathProblem(
        question:
            '항등식 (x${_sup(2)} + ux + $v)(x${_sup(2)} + $wStr + $z)\n'
            '= x${_sup(4)} + ${A}x${_sup(3)} + … 일 때 u 의 값은?',
        answer: '$u',
        explanation: 'x³ 계수: u + $w = $A → u = $u',
        horizontalLayout: true,
        hint: 'x³ 계수 = u+w',
      );
    }

    // mode 3: direct coeff compare degree 4
    final a4 = 1;
    final a3 = 1 + r.nextInt(6);
    final a2 = r.nextInt(9) - 2;
    final a1 = r.nextInt(7) - 2;
    final a0 = r.nextInt(7) - 1;
    final poly = _polyDesc([(a4, 4), (a3, 3), (a2, 2), (a1, 1), (a0, 0)]);
    final which = r.nextInt(3);
    if (which == 0) {
      return MathProblem(
        question:
            '항등식 $poly = x${_sup(4)} + Ax${_sup(3)} + Bx${_sup(2)} + Cx + D\n'
            '에서 A 의 값은?',
        answer: '$a3',
        explanation: 'x³ 계수 비교: A = $a3',
        horizontalLayout: true,
      );
    }
    if (which == 1) {
      return MathProblem(
        question:
            '항등식 $poly = x${_sup(4)} + Ax${_sup(3)} + Bx${_sup(2)} + Cx + D\n'
            '에서 D 의 값은?',
        answer: '$a0',
        explanation: '상수항 비교: D = $a0',
        horizontalLayout: true,
        hint: '부호 포함',
      );
    }
    return MathProblem(
      question:
          '항등식 $poly = x${_sup(4)} + Ax${_sup(3)} + Bx${_sup(2)} + Cx + D\n'
          '에서 B 의 값은?',
      answer: '$a2',
      explanation: 'x² 계수 비교: B = $a2',
      horizontalLayout: true,
      hint: '부호 포함',
    );
  }

  // ── 17 조립제법 1 (최고차 계수 1인 일차식 x−r) ──
  /// 아래 행에서 내려쓰기를 제외한 「합」 칸을 순서대로 입력 (syn:…)
  MathProblem _synthetic1(Random r) {
    // 이차 또는 삼차 monic
    final deg = r.nextBool() ? 2 : 3;
    final root = 1 + r.nextInt(4); // 1..4
    final coeffs = <int>[1];
    for (var i = 0; i < deg; i++) {
      coeffs.add(r.nextInt(7) - 3); // -3..3
    }
    // 상수항이 너무 밋밋하지 않게
    if (coeffs.last == 0) coeffs[coeffs.length - 1] = 1 + r.nextInt(3);

    final sums = syntheticSumEntries(coeffs, root);
    final poly = _polyDesc([
      for (var i = 0; i < coeffs.length; i++)
        (coeffs[i], coeffs.length - 1 - i),
    ]);
    final bottom = syntheticBottomRow(coeffs, root);
    final rem = bottom.last;
    final ans = formatSyntheticAnswer(sums);

    return MathProblem(
      question:
          '다항식 $poly 를 (x − $root) 로 조립제법을 하는 과정이다.\n'
          '순차적으로 숫자를 입력해.\n'
          '(각 칸: 오른쪽 아래로 내려가며 더해져 들어가는 합)',
      answer: ans,
      explanation:
          '조립제법 (x−$root):\n'
          '  $root | ${coeffs.join('  ')}\n'
          '  아래 행: ${bottom.join('  ')}\n'
          '합으로 채워지는 칸(순서): ${sums.join(', ')}\n'
          '나머지 = f($root) = $rem',
      horizontalLayout: true,
      hint: '곱해서 올린 뒤 위 계수와 더한다',
    );
  }

  // ── 18 조립제법 2 (일차식 최고차 계수 a≠1) ──
  MathProblem _synthetic2(Random r) {
    // (ax − a·root) = a(x − root), a≥2
    final a = 2 + r.nextInt(2); // 2 or 3
    final root = 1 + r.nextInt(3);
    final deg = 2 + r.nextInt(2); // 2 or 3
    final coeffs = <int>[1];
    for (var i = 0; i < deg; i++) {
      coeffs.add(r.nextInt(5) - 2);
    }
    if (coeffs.last == 0) coeffs[coeffs.length - 1] = 2;

    // monic synthetic with root, then last slot = leading of true quotient = 1/a conceptually
    // Sequential: monic sum entries + outer factor a
    final monicSums = syntheticSumEntries(coeffs, root);
    // 마지막 칸: 나누는 식의 최고차 계수 a (주의 확인)
    final values = [...monicSums, a];
    final poly = _polyDesc([
      for (var i = 0; i < coeffs.length; i++)
        (coeffs[i], coeffs.length - 1 - i),
    ]);
    final divStr = a == 1 ? 'x − $root' : '${a}x − ${a * root}'; // a(x-root)
    final bottom = syntheticBottomRow(coeffs, root);

    return MathProblem(
      question:
          '다항식 $poly 를 ($divStr) 로 나눌 때 조립제법을 쓰는 과정이다.\n'
          '먼저 (x − $root) 로 조립한 뒤의 「합」 칸을 순서대로 넣고,\n'
          '마지막 칸에는 나누는 식의 최고차 계수(≠1 주의)를 입력해.\n'
          '순차적으로 숫자를 입력해.',
      answer: formatSyntheticAnswer(values),
      explanation:
          '$divStr = $a(x − $root)\n'
          '① (x−$root) 조립 아래 행: ${bottom.join(' ')}\n'
          '   합 칸: ${monicSums.join(', ')}\n'
          '② 실제 몫은 위 몫을 $a 로 나눈 것\n'
          '   (최고차 계수 a≠1 이면 monic 조립 후 a로 조정)\n'
          '마지막 입력: a = $a',
      horizontalLayout: true,
      hint: 'a(x−r) 형태 → monic 조립 후 a 기억',
    );
  }

  // ── 19 조립제법 3 (인수분해되는 이차식 · 연속 조립) ──
  MathProblem _synthetic3(Random r) {
    // (x-r)(x-s) 이차 인수, f monic cubic or quartic
    final root1 = 1 + r.nextInt(5);
    var root2 = 1 + r.nextInt(5);
    while (root2 == root1) {
      root2 = 1 + r.nextInt(5);
    }
    // Build f = (x-r1)(x-r2)(x+t) monic cubic for clean numbers
    final t = 1 + r.nextInt(5);
    // (x-r1)(x-r2)(x+t) = (x²-(r1+r2)x+r1 r2)(x+t)
    final s1 = root1 + root2;
    final p1 = root1 * root2;
    // expand: x³ + (t-s1)x² + (p1 - s1 t)x + p1 t
    final c3 = 1;
    final c2 = t - s1;
    final c1 = p1 - s1 * t;
    final c0 = p1 * t;
    final coeffs = [c3, c2, c1, c0];

    final firstBottom = syntheticBottomRow(coeffs, root1);
    // quotient coeffs (drop rem which should be 0)
    final qCoeffs = firstBottom.sublist(0, firstBottom.length - 1);
    final secondSums = syntheticSumEntries(qCoeffs, root2);
    final secondBottom = syntheticBottomRow(qCoeffs, root2);

    // Process numbers: first monic sums + second monic sums
    final firstSums = syntheticSumEntries(coeffs, root1);
    final values = [...firstSums, ...secondSums];
    final poly = _polyDesc([
      for (var i = 0; i < coeffs.length; i++)
        (coeffs[i], coeffs.length - 1 - i),
    ]);
    final quad = _polyDesc([(1, 2), (-s1, 1), (p1, 0)]);

    return MathProblem(
      question:
          '다항식 $poly 를 ($quad) 로 나누기 위해\n'
          '인수를 (x − $root1)(x − $root2) 로 보고 연속 조립제법을 한다.\n'
          '① (x−$root1) 조립의 합 칸 → ② (x−$root2) 조립의 합 칸\n'
          '순서를 지켜 숫자를 입력해.\n'
          '※ 이차식으로 나눈 나머지는 일차식(차수 < 2)이며,\n'
          '  마지막 숫자 하나가 곧 나머지가 아님에 유의.',
      answer: formatSyntheticAnswer(values),
      explanation:
          '① r=$root1 조립 아래: ${firstBottom.join(' ')}\n'
          '   합: ${firstSums.join(', ')}\n'
          '② 몫 ${qCoeffs.join(' ')} 에 r=$root2\n'
          '   아래: ${secondBottom.join(' ')}\n'
          '   합: ${secondSums.join(', ')}\n'
          '이차 나눗셈 나머지 원리: 차수 < 2 → 일차 이하\n'
          '(연속 monic 조립의 끝 상수만으로 이차 나머지를 단정하지 말 것)',
      horizontalLayout: true,
      hint: '연속 두 번 조립 · 합 칸 순서',
    );
  }

  /// √n 을 정수, √m, k√m 중 약분된 꼴로.
  String _boxRoot(int n) {
    if (n < 0) return '없음';
    var outside = 1;
    var inside = n;
    var p = 2;
    while (p * p <= inside) {
      final sq = p * p;
      while (inside % sq == 0) {
        outside *= p;
        inside ~/= sq;
      }
      p++;
    }
    if (inside == 1) return '$outside';
    if (outside == 1) return '√$inside';
    return '$outside√$inside';
  }

  int _boxRuneLen(String s) => s.replaceAll(' ', '').runes.length;

  List<String> _threeWrongs(String correct, List<String> candidates) {
    final out = <String>[];
    for (final c in candidates) {
      if (c.isEmpty || c == correct || out.contains(c)) continue;
      out.add(c);
      if (out.length == 3) break;
    }
    var bump = 1;
    while (out.length < 3) {
      final extra = '$correct+$bump';
      bump++;
      if (extra == correct || out.contains(extra)) continue;
      out.add(extra);
    }
    if (out.every((s) => _boxRuneLen(s) < _boxRuneLen(correct))) {
      var n = 1;
      var longer = '$correct+$n';
      while (longer == correct || out.contains(longer)) {
        n++;
        longer = '$correct+$n';
      }
      out[0] = longer;
    }
    return out;
  }

  MathProblem _boxMc({
    required Random r,
    required String stem,
    required String correct,
    required List<String> wrongs,
    required String explanation,
    required String hint,
    required bool spaceDiagonal,
  }) {
    // 세 모서리는 문자 a, b, c. 실제 길이를 적으면 등식 없이 답이 나온다.
    final made = _mcExpandedForm(
      r: r,
      stem: stem,
      correct: correct,
      distractors: _threeWrongs(correct, wrongs),
      explanation: explanation,
      hint: hint,
    );
    return MathProblem(
      question: made.question,
      answer: made.answer,
      explanation: made.explanation,
      horizontalLayout: made.horizontalLayout,
      hint: made.hint,
      geometryExtras: GeometryDiagramExtras(
        kind: GeometryDiagramKind.rectangularPrism,
        markedSides: const ['a', 'b', 'c'],
        labels: [spaceDiagonal ? 'spaceDiagonal' : 'boxVolume'],
      ),
    );
  }

  // ── 30 직육면체응용1 ──
  // L=4(a+b+c), S=2(ab+bc+ca), d²=a²+b²+c².
  // (L/4)² = d² + S. 셋 중 둘을 주고 하나를 구한다.
  MathProblem _boxEdges(Random r) {
    final sides = [1 + r.nextInt(8), 1 + r.nextInt(8), 1 + r.nextInt(8)]
      ..sort();
    final a = sides[0];
    final b = sides[1];
    final c = sides[2];
    final p = a + b + c;
    final l = 4 * p;
    final pair = a * b + b * c + c * a;
    final s = 2 * pair;
    final d2 = a * a + b * b + c * c;
    if (p * p != d2 + s) {
      throw StateError('직육면체응용1 등식');
    }
    final dLabel = _boxRoot(d2);
    final face = _boxRoot(a * a + b * b);
    final mode = r.nextInt(3);

    if (mode == 0) {
      return _boxMc(
        r: r,
        spaceDiagonal: true,
        stem:
            '직육면체에서 모서리 12개의 길이의 합이 $l 이고, '
            '겉넓이가 $s 일 때, '
            '한 꼭짓점에서 반대쪽 꼭짓점까지의 길이는?',
        correct: dLabel,
        wrongs: ['$p', '$d2', face, '$l', _boxRoot(d2 + 4), '${p + 1}'],
        explanation:
            '【세 모서리의 합】\n'
            '  모서리 12개의 합 $l ÷ 4 = $p\n\n'
            '【(a+b+c)²】\n'
            '  $p² = ${p * p}\n'
            '  = (대각선)² + 겉넓이\n'
            '  (대각선)² = ${p * p} − $s = $d2\n\n'
            '【길이】 $dLabel\n\n'
            '※ 밑면만의 대각선 $face 는 높이가 빠진 값이야.',
        hint: '(합÷4)² − 겉넓이, 그다음 제곱근',
      );
    }
    if (mode == 1) {
      return _boxMc(
        r: r,
        spaceDiagonal: true,
        stem:
            '직육면체에서 모서리 12개의 길이의 합이 $l 이고, '
            '한 꼭짓점에서 반대쪽 꼭짓점까지의 길이가 $dLabel 일 때, '
            '겉넓이는?',
        correct: '$s',
        wrongs: ['$pair', '$d2', '$l', '${p * p}', '${s + p}', '${s + 2}'],
        explanation:
            '【세 모서리의 합】 $l ÷ 4 = $p\n'
            '【준 길이】 $dLabel 의 제곱 = $d2\n\n'
            '【(a+b+c)² = (대각선)² + 겉넓이】\n'
            '  ${p * p} = $d2 + 겉넓이\n'
            '  겉넓이 = ${p * p} − $d2 = $s\n\n'
            '※ ab+bc+ca = $pair 는 2가 빠진 값이야.',
        hint: '(합÷4)² − (대각선)²',
      );
    }
    return _boxMc(
      r: r,
      spaceDiagonal: true,
      stem:
          '직육면체에서 겉넓이가 $s 이고, '
          '한 꼭짓점에서 반대쪽 꼭짓점까지의 길이가 $dLabel 일 때, '
          '모서리 12개의 길이의 합은?',
      correct: '$l',
      wrongs: ['$p', '${2 * p}', '$s', '$d2', '${l + 4}', '${p * p}'],
      explanation:
          '【준 길이】 $dLabel 의 제곱 = $d2\n\n'
          '【(a+b+c)² = (대각선)² + 겉넓이】\n'
          '  (세 모서리의 합)² = $d2 + $s = ${p * p}\n'
          '  세 모서리의 합 = $p\n\n'
          '【모서리 12개】 4 × $p = $l\n\n'
          '※ $p 는 한 꼭짓점의 세 개만 더한 값이야.',
      hint: '4 × √(대각선² + 겉넓이)',
    );
  }

  // ── 31 직육면체응용2 ──
  // C − 3V = P·Q, Q=a²+b²+c²−ab−bc−ca, V=abc.
  // C 는 세 변으로 만든 정육면체 부피의 합.
  MathProblem _boxCubes(Random r) {
    final a = 1 + r.nextInt(6);
    final b = 1 + r.nextInt(6);
    final c = 1 + r.nextInt(6);
    final p = a + b + c;
    final v = a * b * c;
    final q = a * a + b * b + c * c - (a * b + b * c + c * a);
    final cSum = a * a * a + b * b * b + c * c * c;
    if (cSum - 3 * v != p * q) {
      throw StateError('직육면체응용2 등식');
    }
    var mode = r.nextInt(4);
    if (mode == 2 && q == 0) mode = 0;
    final formula =
        'a${_sup(3)}+b${_sup(3)}+c${_sup(3)}−3abc'
        '=(a+b+c)(a${_sup(2)}+b${_sup(2)}+c${_sup(2)}−ab−bc−ca)';

    if (mode == 0) {
      return _boxMc(
        r: r,
        spaceDiagonal: false,
        stem:
            '한 꼭짓점에서 만나는 세 모서리의 합이 $p 이고, '
            'a${_sup(2)}+b${_sup(2)}+c${_sup(2)}−ab−bc−ca 가 $q 이고, '
            '직육면체의 부피가 $v 일 때, '
            '세 모서리로 만든 정육면체 부피의 합은?',
        correct: '$cSum',
        wrongs: [
          '${3 * v}',
          '${p * q}',
          '$v',
          '${3 * v + q}',
          '${cSum + p}',
          '${3 * v + p}',
        ],
        explanation:
            '【인수분해】 $formula\n\n'
            '【부피】\n'
            '  정육면체 부피의 합\n'
            '  = 3×부피 + (세 모서리의 합)×Q\n'
            '  = 3×$v + $p×$q\n'
            '  = ${3 * v} + ${p * q} = $cSum',
        hint: '3×부피 + 합×Q',
      );
    }
    if (mode == 1) {
      final gap = cSum - p * q;
      return _boxMc(
        r: r,
        spaceDiagonal: false,
        stem:
            '세 모서리로 만든 정육면체 부피의 합이 $cSum 이고, '
            '한 꼭짓점에서 만나는 세 모서리의 합이 $p 이고, '
            'a${_sup(2)}+b${_sup(2)}+c${_sup(2)}−ab−bc−ca 가 $q 일 때, '
            '직육면체의 부피는?',
        correct: '$v',
        wrongs: ['$gap', '${3 * v}', '$q', '$p', '${v + p}', '${v + 1}'],
        explanation:
            '【인수분해】 $formula\n\n'
            '  $cSum − 3×부피 = $p×$q = ${p * q}\n'
            '  3×부피 = $cSum − ${p * q} = $gap\n'
            '  부피 = $gap ÷ 3 = $v\n\n'
            '※ $gap 에서 3으로 나누기 전 값을 부피로 두지 않아.',
        hint: '(부피 합 − 합×Q) ÷ 3',
      );
    }
    if (mode == 2) {
      final gap = cSum - 3 * v;
      return _boxMc(
        r: r,
        spaceDiagonal: false,
        stem:
            '세 모서리로 만든 정육면체 부피의 합이 $cSum 이고, '
            '직육면체의 부피가 $v 이고, '
            'a${_sup(2)}+b${_sup(2)}+c${_sup(2)}−ab−bc−ca 가 $q 일 때, '
            '한 꼭짓점에서 만나는 세 모서리의 합은?',
        correct: '$p',
        wrongs: ['${4 * p}', '$gap', '$q', '$v', '${p + q}', '${p + 1}'],
        explanation:
            '【인수분해】 $formula\n\n'
            '  $cSum − 3×$v = $gap\n'
            '  $gap = (세 모서리의 합) × $q\n'
            '  세 모서리의 합 = $gap ÷ $q = $p\n\n'
            '※ ${4 * p} 는 모서리 12개의 합이야. 이 식의 합은 4배가 아니야.',
        hint: '(부피 합 − 3×부피) ÷ Q',
      );
    }
    final gap = cSum - 3 * v;
    return _boxMc(
      r: r,
      spaceDiagonal: false,
      stem:
          '세 모서리로 만든 정육면체 부피의 합이 $cSum 이고, '
          '직육면체의 부피가 $v 이고, '
          '한 꼭짓점에서 만나는 세 모서리의 합이 $p 일 때, '
          'a${_sup(2)}+b${_sup(2)}+c${_sup(2)}−ab−bc−ca 의 값은?',
      correct: '$q',
      wrongs: [
        '$gap',
        '${3 * v}',
        '$p',
        '${q + 1}',
        '${q + 2}',
        '$v',
        '${2 * p}',
      ],
      explanation:
          '【인수분해】 $formula\n\n'
          '  $cSum − 3×$v = $gap\n'
          '  $gap = $p × Q\n'
          '  Q = $gap ÷ $p = $q\n\n'
          '※ Q 는 대각선 길이의 제곱에서 겉넓이의 절반을 뺀 값이야.',
      hint: '(부피 합 − 3×부피) ÷ 세 모서리의 합',
    );
  }

  // ── 22 종합 (전 단원 유형 혼합) ──
  MathProblem _review(Random r) {
    final pick = r.nextInt(12);
    switch (pick) {
      case 0:
        return _meaning(r);
      case 1:
        return _order(r);
      case 2:
        return _addSub(r);
      case 3:
        return _identity1(r);
      case 4:
        return _factor1(r);
      case 5:
        return _identityEq(r);
      case 6:
        return _undetermined(r);
      case 7:
        return _remainderThm(r);
      case 8:
        return _remainderQuadratic(r);
      case 9:
        return _synthetic1(r);
      case 10:
        return _undeterminedCubic(r);
      default:
        return _undeterminedQuartic(r);
    }
  }
}
