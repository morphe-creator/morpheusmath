import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';


/// M-FN-43~46: 증가·감소, 대칭축, 직선 교점, 매개변수.
class QuadraticTailProblems {
  QuadraticTailProblems._();

  static List<MathProblem> generate(String levelId, int count) => switch (levelId) {
        'M-FN-43' => _incDec(count),
        'M-FN-44' => _sym(count),
        'M-FN-45' => _meet(count),
        'M-FN-46' => _param(count),
        _ => const [],
      };

  static MathProblem _mc({
    required String question,
    required int answer,
    required List<String> options,
    required String left,
    required String right,
  }) {
    final unique = <String>[];
    for (final o in options) {
      if (!unique.contains(o)) unique.add(o);
    }
    final correct = options[answer - 1];
    if (!unique.contains(correct)) unique.insert(0, correct);
    final four = unique.take(4).toList();
    final idx = four.indexOf(correct) + 1;
    final q = StringBuffer('$question\n(답: 번호 1~4)');
    for (var i = 0; i < four.length; i++) {
      q.write('\n${i + 1}. ${four[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: DualPaneText.encode(left, right),
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  static MathProblem _key({
    required String question,
    required String answer,
    required String left,
    required String right,
  }) {
    return MathProblem(
      question: '$question\n(정수)',
      answer: answer,
      explanation: DualPaneText.encode(left, right),
      symbols: const ['-', '/'],
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  static List<MathProblem> _cycle(
    int count,
    String seed,
    MathProblem Function(Random rng, int i) make,
  ) {
    final rng = Random(seed.codeUnits.fold<int>(0, (a, b) => a + b));
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      final p = make(rng, i);
      i++;
      if (seen.add(p.question)) out.add(p);
    }
    return out;
  }

  static List<MathProblem> _incDec(int count) => _cycle(count, 'M-FN-43', (rng, i) {
        final a = i.isEven ? 1 : -1;
        final p = const [-3, -2, -1, 1, 2, 3, 4][i % 7];
        final q = const [-7, -3, 0, 1, 4, 5][(i ~/ 7) % 6];
        final inner = p >= 0 ? '(x-$p)²' : '(x+${-p})²';
        final qPart = q == 0 ? '' : (q > 0 ? '+$q' : '$q');
        final aPart = a == 1 ? '' : '-';
        final eq = 'y=$aPart$inner$qPart';
        switch (i % 5) {
          case 0:
            final dec = a > 0 ? 'x<$p' : 'x>$p';
            return _mc(
              question: '$eq에서 x가 증가할 때 y가 감소하는 범위는?',
              answer: 1,
              options: [dec, a > 0 ? 'x>$p' : 'x<$p', 'x=$p', '모든 실수'],
              left:
                  '【적용공식】\n'
                  'a>0: 왼쪽 감소 오른쪽 증가\n'
                  'a<0: 왼쪽 증가 오른쪽 감소\n\n'
                  '정답: 1\n한 줄: 축 x=$p에서 나눈다',
              right: a > 0
                  ? '아래로 볼록이고 축이 x=$p이므로 축의 왼쪽 x<$p에서 감소합니다.'
                  : '위로 볼록이고 축이 x=$p이므로 축의 오른쪽 x>$p에서 감소합니다.',
            );
          case 1:
            final inc = a > 0 ? 'x>$p' : 'x<$p';
            return _mc(
              question: '$eq에서 증가하는 범위는?',
              answer: 1,
              options: [inc, a > 0 ? 'x<$p' : 'x>$p', 'x=$p', '없다'],
              left:
                  '【적용공식】\n축 x=$p, a=$a\n\n정답: 1',
              right: a > 0
                  ? '아래로 볼록이므로 축 오른쪽 x>$p에서 증가합니다.'
                  : '위로 볼록이므로 축 왼쪽 x<$p에서 증가합니다.',
            );
          case 2:
            final range = a > 0 ? 'y≥$q' : 'y≤$q';
            return _mc(
              question: '$eq에서 함숫값의 범위는?',
              answer: 2,
              options: [
                a > 0 ? 'y≤$q' : 'y≥$q',
                range,
                'y>$q',
                '모든 실수',
              ],
              left:
                  '【적용공식】\n'
                  'a>0 → y≥q\n'
                  'a<0 → y≤q\n\n'
                  '정답: 2\n한 줄: 꼭짓점 높이가 경계',
              right: a > 0
                  ? '꼭짓점 y=$q가 최솟값이므로 함숫값의 범위는 y≥$q입니다.'
                  : '꼭짓점 y=$q가 최댓값이므로 함숫값의 범위는 y≤$q입니다.',
            );
          case 3:
            final d = rng.nextInt(3) + 1;
            final x1 = p - d;
            final x2 = p + d;
            final y = a * d * d + q;
            return _key(
              question: '$eq에서 x=$x1일 때 y=$y입니다. x=$x2일 때 y는?',
              answer: '$y',
              left:
                  '【적용공식】\n'
                  '|x−p| 같으면 y 같음\n\n'
                  '정답 $y',
              right: '$x1과 $x2는 축 x=$p에서 각각 ${d}만큼 떨어져 있으므로 함숫값이 같습니다.',
            );
          default:
            final far = p - 3;
            final near = p + 1;
            final bigger = a > 0 ? 'x=$far' : 'x=$near';
            return _mc(
              question: '$eq에서 x=$far일 때와 x=$near일 때 함숫값이 더 큰 쪽은?',
              answer: 1,
              options: [bigger, a > 0 ? 'x=$near' : 'x=$far', '같다', '비교할 수 없다'],
              left:
                  '【적용공식】\n'
                  'a>0 멀수록 y 큼\n'
                  'a<0 가까울수록 y 큼\n\n'
                  '정답: 1',
              right: a > 0
                  ? '아래로 볼록이므로 축에서 더 먼 x=$far의 y가 더 큽니다.'
                  : '위로 볼록이므로 축에서 더 가까운 x=$near의 y가 더 큽니다.',
            );
        }
      });

  static List<MathProblem> _sym(int count) => _cycle(count, 'M-FN-44', (rng, i) {
        final p = const [-2, -1, 1, 2, 3, 4][i % 6];
        switch (i % 5) {
          case 0:
            final d = rng.nextInt(4) + 1;
            final x = p - d;
            final other = p + d;
            return _key(
              question: '축이 x=$p인 포물선 위의 점 ($x,5)와 대칭인 점의 x좌표는?',
              answer: '$other',
              left:
                  '【적용공식】\n'
                  '축에서 같은 거리\n\n'
                  '정답 $other',
              right: '$x는 축에서 ${d}만큼 떨어져 있으므로 반대쪽은 x=$other입니다.',
            );
          case 1:
            final x1 = p - (rng.nextInt(3) + 2);
            final x2 = 2 * p - x1;
            return _key(
              question: '점 ($x1,7)과 ($x2,7)이 같은 포물선 위에 있을 때 축은?',
              answer: '$p',
              left:
                  '【적용공식】\n'
                  'p=(x₁+x₂)/2\n\n'
                  '정답 $p',
              right: '같은 y값의 두 x좌표의 평균 ($x1+$x2)/2=$p입니다.',
            );
          case 2:
            final r1 = p - (rng.nextInt(4) + 2);
            final r2 = 2 * p - r1;
            return _key(
              question: '축이 x=$p이고 한 x절편이 $r1일 때 다른 x절편은?',
              answer: '$r2',
              left:
                  '【적용공식】\n'
                  '축 = 두 x절편의 중점\n'
                  'r₂=2p−r₁\n\n'
                  '정답 $r2',
              right: '($r1+r)/2=$p이므로 r=$r2입니다.',
            );
          case 3:
            final d = rng.nextInt(3) + 2;
            final x = p + d;
            final other = p - d;
            return _key(
              question: '축이 x=$p인 y=2(x${p >= 0 ? '-' : '+'}${p.abs()})²+1에서 x=$x일 때와 같은 함숫값을 갖는 x는?',
              answer: '$other',
              left:
                  '【적용공식】\n'
                  '축에서 같은 거리\n\n'
                  '정답 $other',
              right: 'x=$x는 축에서 오른쪽으로 ${d}이므로 왼쪽 ${d}인 x=$other가 같습니다.',
            );
          default:
            final x2 = p + (rng.nextInt(4) + 3);
            final k = 2 * p - x2;
            return _key(
              question: '축이 x=$p인 포물선에서 두 점 (k,2), ($x2,2)가 대칭일 때 k는?',
              answer: '$k',
              left:
                  '【적용공식】\n'
                  '(k+x₂)/2=p\n\n'
                  '정답 $k',
              right: '(k+$x2)/2=$p이므로 k=$k입니다.',
            );
        }
      });

  static List<MathProblem> _meet(int count) => _cycle(count, 'M-FN-45', (rng, i) {
        final p = const [-3, -2, -1, 1, 2, 3, 4][i % 7];
        switch (i % 5) {
          case 0:
            final inner = p >= 0 ? '(x-$p)²' : '(x+${-p})²';
            return _mc(
              question: 'y=$inner-4와 y=5의 교점의 x좌표는?',
              answer: 1,
              options: [
                '${p - 3},${p + 3}',
                '${p - 2},${p + 2}',
                '$p,${p + 3}',
                '${p - 3},$p',
              ],
              left:
                  '【적용공식】\n'
                  'f(x)=k → (x-p)²=9\n\n'
                  '정답: 1',
              right: '$inner-4=5이므로 $inner=9, x=${p - 3}, ${p + 3}입니다.',
            );
          case 1:
            final triples = const [
              (1, 2, '2,-1', 'x²-x-2=0, (x-2)(x+1)=0이므로 x=2, -1입니다.'),
              (2, 3, '3,-1', 'x²-2x-3=0, (x-3)(x+1)=0이므로 x=3, -1입니다.'),
              (3, 4, '4,-1', 'x²-3x-4=0, (x-4)(x+1)=0이므로 x=4, -1입니다.'),
              (1, 6, '3,-2', 'x²-x-6=0, (x-3)(x+2)=0이므로 x=3, -2입니다.'),
              (2, 8, '4,-2', 'x²-2x-8=0, (x-4)(x+2)=0이므로 x=4, -2입니다.'),
            ];
            final t = triples[i % triples.length];
            return _mc(
              question: 'y=x²와 y=${t.$1}x+${t.$2}의 교점의 x좌표는?',
              answer: 1,
              options: [t.$3, t.$3.split(',').reversed.join(','), '1,-1', '0,${t.$1}'],
              left:
                  '【적용공식】\n두 y를 같게\n\n정답: 1',
              right: t.$4,
            );
          case 2:
            final q = const [-5, -3, -1, 0, 2][(i ~/ 5) % 5];
            final inner = p >= 0 ? '(x-$p)²' : '(x+${-p})²';
            return _key(
              question: 'y=$inner+$q과 y=$q은 몇 점에서 만나나요?',
              answer: '1',
              left:
                  '【적용공식】\n수평선이 꼭짓점 높이와 같으면 한 점\n\n정답 1',
              right: '수평선 y=$q은 꼭짓점 높이와 같으므로 한 점에서 만납니다.',
            );
          case 3:
            final meets = const [
              (
                'y=x²-1과 y=x+1',
                '(2,3),(-1,0)',
                ['(2,0),(-1,3)', '(2,3),(1,0)', '(3,2),(0,-1)'],
                'x²-1=x+1 → x²-x-2=0 → x=2, -1. y=x+1에 넣으면 3, 0입니다.',
              ),
              (
                'y=x²과 y=2x+3',
                '(3,9),(-1,1)',
                ['(3,6),(-1,2)', '(3,9),(1,-1)', '(2,7),(-1,1)'],
                'x²=2x+3 → x²-2x-3=0 → x=3, -1. y=2x+3에 넣으면 9, 1입니다.',
              ),
              (
                'y=x²-4과 y=x-2',
                '(2,0),(-1,-3)',
                ['(2,2),(-1,-3)', '(2,0),(1,-1)', '(0,-2),(-2,0)'],
                'x²-4=x-2 → x²-x-2=0 → x=2, -1. y=x-2에 넣으면 0, -3입니다.',
              ),
            ];
            final m = meets[i % meets.length];
            return _mc(
              question: '${m.$1}이 만나는 점은?',
              answer: 1,
              options: [m.$2, ...m.$3],
              left:
                  '【적용공식】\nx 해결 → y 대입\n\n정답: 1',
              right: m.$4,
            );
          default:
            final c = 3 + (i % 4);
            return _key(
              question: 'y=x²+2x+$c와 y=1은 몇 점에서 만나나요?',
              answer: '0',
              left:
                  '【적용공식】\n모아 이차방정식 → D\n\n정답 0',
              right: 'x²+2x+${c - 1}=0의 D=4-4×${c - 1}<0이므로 만나지 않습니다.',
            );
        }
      });

  static List<MathProblem> _param(int count) => _cycle(count, 'M-FN-46', (rng, i) {
        switch (i % 5) {
          case 0:
            final x = const [-3, -2, -1, 1, 2, 3, 4][rng.nextInt(7)];
            final k = const [-4, -3, -2, -1, 0, 1, 2, 3, 4][rng.nextInt(9)];
            final c = const [1, 2, 3, 4, 5][rng.nextInt(5)];
            final y = x * x + k * x + c;
            return _key(
              question: 'y=x²+kx+$c이 점 ($x,$y)를 지날 때 k는?',
              answer: '$k',
              left:
                  '【적용공식】\n점 통과 → 대입\n\n정답 $k',
              right: '$y=${x * x}${x == 0 ? '' : (x > 0 ? '+${x}k' : '${x}k')}+$c이므로 k=$k입니다.',
            );
          case 1:
            final a = const [1, 2, 3][rng.nextInt(3)];
            final p = const [-3, -2, -1, 1, 2, 3, 4][rng.nextInt(7)];
            final k = -2 * a * p;
            final aPart = a == 1 ? '' : '$a';
            return _key(
              question: 'y=${aPart}x²+kx+1의 축이 x=$p일 때 k는?',
              answer: '$k',
              left:
                  '【적용공식】\n−k/(2a)=p\n\n정답 $k',
              right: '-k/(2×$a)=$p이므로 k=$k입니다.',
            );
          case 2:
            final b = const [2, 4, 6, 8][rng.nextInt(4)];
            final k = b * b ~/ 4;
            return _key(
              question: 'y=x²+${b}x+k가 x축에 접할 때 k는?',
              answer: '$k',
              left:
                  '【적용공식】\n접함 → D=0\n\n정답 $k',
              right: 'D=${b * b}-4k=0이므로 k=$k입니다.',
            );
          case 3:
            final b = const [2, 4, 6][rng.nextInt(3)];
            final bound = b * b ~/ 4;
            return _mc(
              question: 'y=x²-${b}x+k가 x축과 서로 다른 두 점에서 만나기 위한 k의 조건은?',
              answer: 2,
              options: ['k>$bound', 'k<$bound', 'k=$bound', 'k≤$bound'],
              left:
                  '【적용공식】\n두 점 → D>0\n\n정답: 2',
              right: 'D=${b * b}-4k>0이므로 k<$bound입니다.',
            );
          default:
            final p = const [1, 2, 3, 4, 5][rng.nextInt(5)];
            final minv = const [-4, -2, -1, 0, 1, 2, 3, 5][rng.nextInt(8)];
            final k = minv + p * p;
            return _key(
              question: 'y=x²-${2 * p}x+k의 최솟값이 $minv일 때 k는?',
              answer: '$k',
              left:
                  '【적용공식】\n축에서 f(p)=최솟값\n\n정답 $k',
              right: '축 x=$p에서 최솟값은 k-${p * p}입니다. k-${p * p}=$minv이므로 k=$k입니다.',
            );
        }
      });
}
