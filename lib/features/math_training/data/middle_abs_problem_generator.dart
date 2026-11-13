import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// M-ABS-01 개념연산문제 B — 3가지 큰 유형의 숫자 변형 생성기.
///
/// 유형 id 는 유형 선택 창(`quadratic_problem_types.dart`)과 같은 값을 쓴다.
/// 표기는 앱 수식 위젯이 그리는 평문(`|−3|`, `3/4`)만 쓴다.
class MiddleAbsProblemGenerator {
  const MiddleAbsProblemGenerator._();

  static const typeUnderstand = 'abs_understand';
  static const typeExpression = 'abs_expr';
  static const typeFind = 'abs_find';
  static const allTypeIds = <String>[typeUnderstand, typeExpression, typeFind];

  /// 쉼표로 이은 선택 유형을 표준 순서의 목록으로 바꾼다.
  /// 비어 있거나 알 수 없는 값뿐이면 세 유형 전체(전체 시험)를 돌려준다.
  static List<String> selectedTypeIds(String? typeId) {
    if (typeId == null || typeId.trim().isEmpty) return allTypeIds;
    final wanted = typeId.split(',').map((s) => s.trim()).toSet();
    final picked = [for (final id in allTypeIds) if (wanted.contains(id)) id];
    return picked.isEmpty ? allTypeIds : picked;
  }

  static String disp(int n) => n < 0 ? '−${-n}' : '$n';

  /// 이에요/예요. 앞말을 읽을 때 마지막 소리에 받침이 있으면 '이에요'(수·영문자·단위·한글).
  static String ieyo(String s) {
    const skip = {')', '|', '*', '"', "'", ' '};
    for (var i = s.length - 1; i >= 0; i--) {
      final c = s[i];
      if (skip.contains(c)) continue;
      final u = c.codeUnitAt(0);
      final bool b;
      if (u >= 0xAC00 && u <= 0xD7A3) {
        b = (u - 0xAC00) % 28 != 0;
      } else if ('013678①③²lmnrLMNR'.contains(c)) {
        b = true;
      } else {
        b = false;
      }
      return b ? '이에요' : '예요';
    }
    return '예요';
  }


  static int _gcd(int a, int b) => b == 0 ? a.abs() : _gcd(b, a % b);

  // ── 유형 1. 절댓값의 이해 ────────────────────────────────

  /// |−3.5| 처럼 소수의 절댓값.
  static MathProblem decimalValue(Random r) {
    final whole = 1 + r.nextInt(9);
    final tenth = 1 + r.nextInt(9);
    final neg = r.nextBool();
    final s = '$whole.$tenth';
    final shown = neg ? '−$s' : s;
    return MathProblem(
      question: '|$shown| 의 값은?',
      answer: s,
      explanation: DualPaneText.encode(
        '정답 $s\n|$shown|=$s',
        '수직선에서 $shown의 자리는 0으로부터 $s만큼 떨어져 있어요. '
            '절댓값은 0까지의 거리이므로 답은 $s${ieyo(s)}.',
      ),
      horizontalLayout: true,
      hint: '절댓값 = 0에서 떨어진 거리',
    );
  }

  /// 0의 왼쪽/오른쪽으로 k칸 떨어진 점의 절댓값.
  static MathProblem distanceValue(Random r) {
    final k = 2 + r.nextInt(11);
    final left = r.nextBool();
    final side = left ? '왼쪽' : '오른쪽';
    final point = disp(left ? -k : k);
    return MathProblem(
      question: '수직선에서 0의 $side으로 $k칸 떨어진 점의 절댓값을 구하시오.',
      answer: '$k',
      explanation: DualPaneText.encode(
        '정답 $k\n점의 위치: $point',
        '그 점은 $point이고 0에서 $k칸 떨어져 있어요. '
            '절댓값은 0에서 떨어진 거리이므로 $k${ieyo('$k')}.',
      ),
      horizontalLayout: true,
      hint: '절댓값 = 0에서 떨어진 거리',
    );
  }

  /// 네 수 중 절댓값이 가장 작은 것 (객관식).
  static MathProblem? smallestAbsChoice(Random r) {
    final mags = <int>[for (var i = 1; i <= 9; i++) i]..shuffle(r);
    final picked = mags.take(4).toList();
    final nums = [for (final m in picked) r.nextBool() ? -m : m];
    final minIdx = picked.indexOf(picked.reduce(min));
    final correct = disp(nums[minIdx]);
    final others = [
      for (var i = 0; i < nums.length; i++)
        if (i != minIdx) disp(nums[i]),
    ];
    final dist = [
      for (var i = 0; i < nums.length; i++) '${disp(nums[i])} → ${picked[i]}칸',
    ].join(', ');
    return fourChoice(
      stem: '다음 수 중 절댓값이 가장 작은 것은?',
      correct: correct,
      distractors: others,
      left: '정답 $correct\n0에서 가장 가까운 수',
      right:
          '각 수가 0에서 떨어진 거리는 $dist${ieyo(dist)}. '
          '거리가 가장 짧은 $correct의 절댓값이 가장 작아요.',
      hint: '절댓값이 작다 = 0에서 가깝다',
    );
  }

  /// 절댓값이 k 이하인 정수의 개수.
  static MathProblem countIntegers(Random r) {
    final k = 2 + r.nextInt(7);
    final n = 2 * k + 1;
    return MathProblem(
      question: '절댓값이 $k 이하인 정수는 모두 몇 개인지 구하시오.',
      answer: '$n',
      explanation: DualPaneText.encode(
        '정답 $n개\n−$k부터 $k까지',
        '0에서 거리가 $k칸 이하인 정수는 −$k부터 $k까지예요. '
            '0도 거리가 0이므로 포함해서 모두 $n개예요.',
      ),
      horizontalLayout: true,
      hint: '0도 거리가 0이므로 포함해요.',
    );
  }

  // ── 유형 2. 절댓값이 든 식의 계산 ────────────────────────

  /// |−12+5| 처럼 막대 안을 먼저 계산.
  static MathProblem? insideFirst(Random r) {
    final a = -(5 + r.nextInt(11));
    final b = 1 + r.nextInt(15);
    final inside = a + b;
    if (inside == 0) return null;
    final ans = inside.abs();
    return MathProblem(
      question: '|${disp(a)}+$b| 의 값은?',
      answer: '$ans',
      explanation: DualPaneText.encode(
        '정답 $ans\n${disp(a)}+$b=${disp(inside)}',
        '막대 안을 먼저 계산해요. ${disp(a)}+$b=${disp(inside)}${ieyo(disp(inside))}. '
            '${disp(inside)}의 자리는 0에서 $ans만큼 떨어져 있으므로 거리, 곧 절댓값은 $ans${ieyo('$ans')}.',
      ),
      horizontalLayout: true,
      hint: '막대 안에 식이 있으면 안부터 계산해요.',
    );
  }

  /// |−3/4|+|1/4| 처럼 분수 절댓값의 합(답은 정수).
  static MathProblem? fractionSum(Random r) {
    const dens = [2, 3, 4, 5, 6, 8, 10];
    final q = dens[r.nextInt(dens.length)];
    final cands = <int>[
      for (var p = 1; p < 2 * q; p++)
        if (_gcd(p, q) == 1) p,
    ];
    final p = cands[r.nextInt(cands.length)];
    final r1 = q - (p % q);
    final other = <int>[
      for (final v in [r1, r1 + q])
        if (v < 2 * q && _gcd(v, q) == 1) v,
    ];
    if (other.isEmpty) return null;
    final s = other[r.nextInt(other.length)];
    final total = (p + s) ~/ q;
    return MathProblem(
      question: '|−$p/$q|+|$s/$q| 의 값은?',
      answer: '$total',
      explanation: DualPaneText.encode(
        '정답 $total\n|−$p/$q|=$p/$q, |$s/$q|=$s/$q',
        '−$p/$q의 자리는 0에서 $p/$q만큼 떨어져 있어 절댓값이 $p/$q${ieyo('$p')}. '
            '$s/$q의 거리는 $s/$q${ieyo('$s')}. '
            '$p/$q+$s/$q=${p + s}/$q=$total.',
      ),
      horizontalLayout: true,
      hint: '각각의 절댓값을 먼저 구한 뒤 더해요.',
    );
  }

  /// −|−8|+|3|×|−2| 처럼 곱셈이 섞인 계산.
  static MathProblem? mixedCalc(Random r) {
    final a = 2 + r.nextInt(8);
    final b = 2 + r.nextInt(4);
    final c = 2 + r.nextInt(3);
    final ans = -a + b * c;
    return MathProblem(
      question: '−|−$a|+|$b|×|−$c| 의 값은?',
      answer: '$ans',
      explanation: DualPaneText.encode(
        '정답 $ans\n|−$a|=$a, |$b|=$b, |−$c|=$c',
        '절댓값은 0에서 떨어진 거리이므로 |−$a|=$a, |$b|=$b, |−$c|=$c${ieyo('$c')}. '
            '식은 −$a+$b×$c가 되고, 곱셈을 먼저 하면 −$a+${b * c}=$ans${ieyo('$ans')}.',
      ),
      horizontalLayout: true,
      hint: '절댓값을 먼저 구하고, 곱셈을 덧셈보다 먼저 해요.',
      symbols: const ['-'],
    );
  }

  // ── 유형 3. 절댓값으로 수 찾기 ───────────────────────────

  /// |x|=k 이고 x의 부호 조건이 주어진 경우.
  static MathProblem findWithSign(Random r) {
    final k = 2 + r.nextInt(11);
    final neg = r.nextBool();
    final ans = neg ? -k : k;
    return MathProblem(
      question: '|x|=$k이고 x${neg ? '<' : '>'}0일 때, x의 값을 구하시오.',
      answer: '$ans',
      explanation: DualPaneText.encode(
        '정답 ${disp(ans)}\nx=$k 또는 x=−$k',
        '|x|=$k일 때 x는 0에서 거리가 $k인 점이므로 x=$k 또는 x=−$k로 두 개예요. '
            '이 중 x${neg ? '<' : '>'}0인 것은 ${disp(ans)}${ieyo(disp(ans))}.',
      ),
      horizontalLayout: true,
      hint: '거리가 같은 점은 0의 양쪽에 하나씩 있어요.',
      symbols: const ['-'],
    );
  }

  /// 절댓값이 k인 두 점 사이의 거리.
  static MathProblem twoPointDistance(Random r) {
    final k = 2 + r.nextInt(11);
    return MathProblem(
      question: '수직선에서 절댓값이 $k인 두 점 사이의 거리를 구하시오.',
      answer: '${2 * k}',
      explanation: DualPaneText.encode(
        '정답 ${2 * k}\n−$k와 $k',
        '절댓값이 $k인 수는 $k와 −$k${ieyo('$k')}. 두 점은 0의 양쪽으로 각각 $k칸이므로 '
            '두 점 사이의 거리는 $k+$k=${2 * k}${ieyo('${2 * k}')}.',
      ),
      horizontalLayout: true,
      hint: '두 점은 0을 가운데 두고 양쪽에 있어요.',
    );
  }

  /// |x|=0 (하나뿐), |y|=k, y의 부호 조건 → x+y.
  static MathProblem zeroOnlyOne(Random r) {
    final k = 2 + r.nextInt(8);
    final neg = r.nextBool();
    final ans = neg ? -k : k;
    return MathProblem(
      question: '|x|=0, |y|=$k이고 y${neg ? '<' : '>'}0일 때, x+y의 값을 구하시오.',
      answer: '$ans',
      explanation: DualPaneText.encode(
        '정답 ${disp(ans)}\n|x|=0 → x=0 (하나뿐)',
        '절댓값이 0인 수는 0 하나뿐이므로 x=0이에요. '
            '|y|=$k는 0에서 거리가 $k인 점이라 y=$k 또는 y=−$k인데 '
            'y${neg ? '<' : '>'}0이므로 y=${disp(ans)}${ieyo(disp(ans))}. '
            '따라서 x+y=0+${neg ? '(−$k)' : '$k'}=${disp(ans)}.',
      ),
      horizontalLayout: true,
      hint: '절댓값이 0인 수는 0 하나뿐이에요.',
      symbols: const ['-'],
    );
  }

  /// 만족하는 수 x가 없는 식 고르기 (객관식).
  static MathProblem? noSolutionChoice(Random r) {
    final m = 1 + r.nextInt(9);
    final pos = <int>[for (var i = 1; i <= 9; i++) i]..shuffle(r);
    final correct = '|x|=−$m';
    final wrongs = ['|x|=${pos[0]}', '|x|=0', '|x|=${pos[1]}'];
    return fourChoice(
      stem: '다음 중 만족하는 수 x가 없는 것은?',
      correct: correct,
      distractors: wrongs,
      left: '정답 $correct\n거리는 음수가 될 수 없다',
      right:
          '|x|=${pos[0]}은 x=${pos[0]} 또는 x=−${pos[0]}로 두 개, |x|=0은 x=0 하나뿐이에요. '
          '식 $correct에서 0까지의 거리가 음수가 될 수는 없으므로 만족하는 x가 없어요.',
      hint: '절댓값(거리)은 음수가 될 수 없어요.',
    );
  }

  /// |x|=a 를 만족하는 x가 하나뿐일 때 a (객관식).
  static MathProblem? onlyOneChoice(Random r) {
    final pos = <int>[for (var i = 1; i <= 9; i++) i]..shuffle(r);
    final k = pos[0];
    final j = pos[1];
    final m = pos[2];
    return fourChoice(
      stem: '|x|=a를 만족하는 수 x가 하나뿐일 때, a의 값은?',
      correct: '0',
      distractors: ['$k', '−$j', '$m'],
      left: '정답 0\n|x|=0 → x=0 하나뿐',
      right:
          '거리가 0인 점은 0 자신뿐이므로 a=0일 때만 x가 하나뿐이에요. '
          'a가 양수이면 x=a 또는 x=−a로 두 개이고, a가 음수이면 만족하는 x가 없어요.',
      hint: '절댓값이 0인 수는 0 하나뿐이에요.',
    );
  }

  // ── 공통 ────────────────────────────────────────────────

  /// 4지선다 문제. 정답과 오답 3개가 모두 다른 문자열일 때만 만든다.
  static MathProblem? fourChoice({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String left,
    required String right,
    String? hint,
  }) {
    final seen = <String>{correct};
    final wrongs = <String>[];
    for (final d in distractors) {
      final t = d.trim();
      if (t.isEmpty || !seen.add(t)) continue;
      wrongs.add(t);
      if (wrongs.length >= 3) break;
    }
    if (wrongs.length < 3) return null;
    final opts = [correct, ...wrongs]..shuffle(Random(stem.hashCode ^ correct.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final buf = StringBuffer('$stem\n(답: 번호 1~4)\n');
    for (var i = 0; i < 4; i++) {
      buf.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$idx',
      explanation: DualPaneText.encode(left, right),
      hint: hint,
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
    );
  }
}
