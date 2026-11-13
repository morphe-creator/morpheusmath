import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

/// 실전학습소 1단원 문항.
/// 숫자는 새로 만들되 풀이 순서는 자료와 같게 둔다.
class PracticalExamProblemGenerator {
  PracticalExamProblemGenerator({math.Random? random})
      : _r = random ?? math.Random();

  final math.Random _r;

  List<MathProblem> generate(String levelId, int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;
    while (out.length < count && attempts < count * 80) {
      attempts++;
      final p = _one(levelId);
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _one(String id) => switch (id) {
        'PE-PF-01' => _pf01(),
        'PE-PF-02' => _pf02(),
        'PE-PF-03' => _pf03(),
        'PE-GCD-01' => _gcd01(),
        'PE-GCD-02' => _gcd02(),
        'PE-GCD-03' => _gcd03(),
        'PE-LCM-01' => _lcm01(),
        'PE-LCM-02' => _lcm02(),
        'PE-LCM-03' => _lcm03(),
        'PE-LCM-04' => _lcm04(),
        'PE-LCM-05' => _lcm05(),
        'PE-MIX-01' => _mix(),
        _ => null,
      };

  MathProblem _mix() {
    const ids = [
      'PE-PF-01',
      'PE-PF-02',
      'PE-PF-03',
      'PE-GCD-01',
      'PE-GCD-02',
      'PE-GCD-03',
      'PE-LCM-01',
      'PE-LCM-02',
      'PE-LCM-03',
      'PE-LCM-04',
      'PE-LCM-05',
    ];
    return _one(ids[_r.nextInt(ids.length)])!;
  }

  MathProblem _mc(
    String q,
    List<String> choices,
    int correct,
    String left,
    String right,
  ) {
    final buf = StringBuffer('$q\n(답: 번호만 1~${choices.length})');
    for (var i = 0; i < choices.length; i++) {
      buf.write('\n${i + 1}. ${choices[i]}');
    }
    return MathProblem(
      question: buf.toString(),
      answer: '${correct + 1}',
      explanation: DualPaneText.encode(left, right),
      hint: '왼쪽 요점의 순서대로 적어 보세요.',
      multipleChoiceGridLayout: true,
    );
  }

  bool _isPrime(int n) {
    if (n < 2) return false;
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) return false;
    }
    return true;
  }

  List<(int p, int e)> _factor(int n) {
    final out = <(int, int)>[];
    var x = n;
    for (var p = 2; p * p <= x; p++) {
      var e = 0;
      while (x % p == 0) {
        x ~/= p;
        e++;
      }
      if (e > 0) out.add((p, e));
    }
    if (x > 1) out.add((x, 1));
    return out;
  }

  String _factStr(int n) => _factor(n)
      .map((pe) => pe.$2 == 1 ? '${pe.$1}' : '${pe.$1}${mmSup(pe.$2)}')
      .join('×');

  int _divCount(int n) {
    var c = 1;
    for (final pe in _factor(n)) {
      c *= pe.$2 + 1;
    }
    return c;
  }

  int _gcd(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a;
  }

  int _gcd3(int a, int b, int c) => _gcd(_gcd(a, b), c);

  int _lcm(int a, int b) => a ~/ _gcd(a, b) * b;

  int _lcm3(int a, int b, int c) => _lcm(_lcm(a, b), c);

  String _powExpr(int n) {
    final parts = _factor(n)
        .expand((pe) => List<String>.filled(pe.$2, '${pe.$1}'))
        .toList();
    return parts.join('×');
  }

  // ── PE-PF-01 소수·합성수·거듭제곱 ──
  MathProblem _pf01() {
    switch (_r.nextInt(4)) {
      case 0:
        final primes = [11, 13, 17, 19, 23, 29];
        final composites = [9, 15, 21, 25, 27, 33];
        final p = primes[_r.nextInt(primes.length)];
        final opts = [...composites.take(4), p]..shuffle(_r);
        final ci = opts.indexOf(p);
        return _mc(
          '다음 중 소수인 것은?',
          opts.map((e) => '$e').toList(),
          ci,
          '【요점】\n① 1 제외\n② 약수가 1과 자신뿐이면 소수\n③ √n 이하로 나누어 본다',
          '【풀이】\n$p의 약수는 1과 $p뿐입니다. '
              '나머지 보기는 3, 5, 7 등으로 나누어떨어지므로 합성수입니다.',
        );
      case 1:
        const lo = 20;
        const hi = 40;
        final list = [for (var n = lo + 1; n < hi; n++) n].where(_isPrime).toList();
        final ans = list.length;
        return _mc(
          '$lo보다 크고 $hi보다 작은 소수는 모두 몇 개인가?',
          ['${ans - 1}', '$ans', '${ans + 1}', '${ans + 2}', '${ans + 3}'],
          1,
          '【요점】\n① 구간의 자연수를 적는다\n② 소수만 남긴다\n③ 개수를 센다',
          '【풀이】\n$lo보다 크고 $hi보다 작은 소수는 ${list.join(', ')}이므로 $ans개입니다.',
        );
      case 2:
        return _mc(
          '다음 설명 중 옳은 것은?',
          [
            '1은 합성수이다',
            '가장 작은 소수는 1이다',
            '소수는 모두 홀수이다',
            '합성수는 모두 짝수이다',
            '3의 배수 중 소수는 1개이다',
          ],
          4,
          '【요점】\n① 1은 소수·합성수 아님\n② 2는 짝수 소수\n③ 3은 소수이면서 3의 배수',
          '【풀이】\n1은 소수도 합성수도 아닙니다. 가장 작은 소수는 2이고, 2는 짝수입니다. '
              '9처럼 홀수 합성수도 있습니다. 3의 배수 가운데 소수는 3 하나뿐입니다.',
        );
      default:
        final base = [2, 3, 5, 7][_r.nextInt(4)];
        final exp = 3 + _r.nextInt(3);
        final a = base;
        final b = exp;
        final val = 2 * a + b;
        return _mc(
          '${List.filled(exp, '$base').join('×')}을 거듭제곱으로 나타낼 때 밑을 a, 지수를 b라 하자. 2a+b의 값은?',
          ['$val', '${val + 1}', '${val + 2}', '${a + b}', '${a * b}'],
          0,
          '【요점】\n① 같은 수의 곱인지 확인\n② 밑=반복되는 수, 지수=횟수\n③ 2a+b 계산',
          '【풀이】\n같은 수 $base를 $exp번 곱했으므로 $base${mmSup(exp)}입니다. 밑 a=$a, 지수 b=$b이므로 2a+b=${2 * a}+$b=$val입니다.',
        );
    }
  }

  // ── PE-PF-02 소인수분해 ──
  MathProblem _pf02() {
    switch (_r.nextInt(3)) {
      case 0:
        final n = [72, 90, 120, 180, 84, 96][_r.nextInt(6)];
        final correct = _factStr(n);
        final wrong = <String>{
          correct,
          _factStr(n ~/ 2) + '×4',
          _factStr(n).replaceFirstMapped(
            RegExp('[⁰¹²³⁴⁵⁶⁷⁸⁹]+'),
            (m) => mmUnsup(m[0]!),
          ),
          '${n ~/ 2}×2',
          '2×${n ~/ 2}',
        };
        final opts = wrong.toList();
        while (opts.length < 5) {
          opts.add('${n}×1');
        }
        final uniq = opts.toSet().toList();
        if (!uniq.contains(correct)) uniq[0] = correct;
        final shown = uniq.take(5).toList()..shuffle(_r);
        return _mc(
          '$n을 소인수분해한 것으로 옳은 것은?',
          shown,
          shown.indexOf(correct),
          '【요점】\n① 2, 3, 5, …로 나눈다\n② 몫이 1이 될 때까지\n③ 소수만 거듭제곱으로 묶는다',
          '【풀이】\n$n=${_powExpr(n)}이므로 소인수분해하면 $correct입니다. 합성수가 남아 있으면 아직 끝나지 않은 것입니다.',
        );
      case 1:
        final n = [140, 210, 165, 182][_r.nextInt(4)];
        final primes = _factor(n).map((e) => e.$1).toList();
        final label = primes.join(', ');
        final distractors = [
          '1, ${primes.first}',
          '${primes.first}², ${primes.last}',
          primes.map((p) => p == 2 ? 4 : p).join(', '),
          '${primes.first}',
          label,
        ];
        final shown = distractors.toSet().toList();
        if (!shown.contains(label)) shown.add(label);
        final five = shown.take(5).toList()..shuffle(_r);
        return _mc(
          '$n의 소인수로 옳은 것은?',
          five,
          five.indexOf(label),
          '【요점】\n① 소인수분해한다\n② 나타나는 소수만 적는다\n③ 4, 6, 8, 9는 소인수가 아니다',
          '【풀이】\n$n=${_factStr(n)}이므로 소인수는 $label입니다. 거듭제곱의 밑인 소수만 소인수입니다.',
        );
      default:
        final n = [36, 48, 60, 72][_r.nextInt(4)];
        final facts = _factor(n);
        final notDiv = facts.first.$1 == 2 ? 5 : 2;
        return _mc(
          '다음 중 $n의 약수가 아닌 것은?',
          [
            '${facts.first.$1}',
            _factStr(n ~/ facts.last.$1),
            '${facts.last.$1}',
            '$notDiv',
            '1',
          ],
          3,
          '【요점】\n① 소인수분해한다\n② 약수는 소인수의 거듭제곱만 곱해 만든다\n③ 없는 소수가 보이면 약수가 아니다',
          '【풀이】\n$n=${_factStr(n)}입니다. $notDiv는 소인수에 없으므로 $n의 약수가 아닙니다.',
        );
    }
  }

  // ── PE-PF-03 응용 ──
  MathProblem _pf03() {
    switch (_r.nextInt(3)) {
      case 0:
        final n = [12, 18, 20, 28, 45, 75][_r.nextInt(6)];
        final c = _divCount(n);
        return _mc(
          '$n의 약수의 개수는?',
          ['${c - 2}', '${c - 1}', '$c', '${c + 1}', '${c + 2}'],
          2,
          '【요점】\n① 소인수분해\n② 각 지수에 1을 더한다\n③ 모두 곱한다',
          '【풀이】\n$n=${_factStr(n)}이므로 약수의 개수는 ${_factor(n).map((e) => '(${e.$2}+1)').join('×')}=$c입니다.',
        );
      case 1:
        final n = [54, 120, 90, 150][_r.nextInt(4)];
        var mul = 1;
        for (final pe in _factor(n)) {
          if (pe.$2.isOdd) mul *= pe.$1;
        }
        return _mc(
          '$n에 자연수를 곱하여 어떤 자연수의 제곱이 되게 할 때, 곱할 수 있는 가장 작은 자연수는?',
          ['${mul ~/ 2 == 0 ? 1 : (mul > 2 ? mul ~/ 2 : 2)}', '$mul', '${mul * 2}', '${n ~/ 2}', '1'],
          1,
          '【요점】\n① 소인수분해\n② 홀수 지수의 소인수를 찾는다\n③ 그 소인수들을 곱한다',
          '【풀이】\n$n=${_factStr(n)}입니다. 모든 지수를 짝수로 만들려면 홀수 지수인 소인수를 한 번씩 더 곱해야 하므로 가장 작은 수는 $mul입니다.',
        );
      default:
        final n = [180, 48, 80][_r.nextInt(3)];
        var div = 1;
        for (final pe in _factor(n)) {
          if (pe.$2.isOdd) div *= pe.$1;
        }
        return _mc(
          '$n을 자연수로 나누어 어떤 자연수의 제곱이 되게 하려 한다. 나눌 수 있는 가장 작은 자연수는?',
          ['${div == 2 ? 3 : 2}', '$div', '${div + 1}', '${n ~/ 2}', '1'],
          1,
          '【요점】\n① 소인수분해\n② 홀수 지수인 소인수만 나눈다\n③ 그 곱이 가장 작은 나누는 수',
          '【풀이】\n$n=${_factStr(n)}입니다. 홀수 지수인 소인수를 나누면 남은 지수가 모두 짝수가 되므로 가장 작은 나누는 수는 $div입니다.',
        );
    }
  }

  // ── PE-GCD-01 ──
  MathProblem _gcd01() {
    switch (_r.nextInt(5)) {
      case 0:
        final g = [18, 24, 36, 12, 48, 20][_r.nextInt(6)];
        final divs = <int>[];
        for (var i = 1; i <= g; i++) {
          if (g % i == 0) divs.add(i);
        }
        var notDiv = 4;
        while (g % notDiv == 0) {
          notDiv += 2;
        }
        return _mc(
          '어떤 두 자연수의 최대공약수가 $g일 때, 두 수의 공약수가 아닌 것은?',
          [
            '${divs[0]}',
            '${divs[1]}',
            '${divs[divs.length ~/ 2]}',
            '$notDiv',
            '${divs.last}',
          ],
          3,
          '【요점】\n① 공약수 = 최대공약수의 약수\n② G를 소인수분해해 약수를 구한다\n③ 보기에서 G의 약수가 아닌 것을 고른다',
          '【풀이】\n최대공약수가 $g이면 공약수는 $g의 약수 ${divs.join(', ')}입니다. $notDiv는 $g의 약수가 아니므로 공약수가 아닙니다.',
        );
      case 1:
        return _mc(
          '다음 두 수가 서로소인 것은?',
          ['28, 49', '3, 9', '17, 34', '6, 24', '4, 15'],
          4,
          '【요점】\n① 각 쌍의 최대공약수를 구한다\n② 1이면 서로소',
          '【풀이】\n4와 15는 공통 소인수가 없어 최대공약수가 1입니다. 28과 49는 7, 3과 9는 3, 17과 34는 17, 6과 24는 6을 나눕니다.',
        );
      case 3:
        final g = [12, 18, 20, 28, 30][_r.nextInt(5)];
        final cnt = _divCount(g);
        return _mc(
          '두 자연수의 최대공약수가 $g일 때, 이 두 수의 공약수의 개수는?',
          ['${cnt - 2}', '${cnt - 1}', '$cnt', '${cnt + 1}', '${cnt + 2}'],
          2,
          '【요점】\n공약수의 개수 = 최대공약수의 약수 개수',
          '【풀이】\n$g=${_factStr(g)}이므로 약수의 개수는 $cnt입니다. 공약수도 그만큼입니다.',
        );
      default:
        return _mc(
          '다음 중 12와 서로소인 것은?',
          ['8', '9', '10', '14', '35'],
          4,
          '【요점】\n① 12=2²×3\n② 2나 3을 소인수로 가지면 서로소가 아니다',
          '【풀이】\n35=5×7은 2도 3도 없으므로 12와 최대공약수가 1입니다. 8, 9, 10, 14는 2 또는 3을 나눕니다.',
        );
    }
  }

  // ── PE-GCD-02 ──
  MathProblem _gcd02() {
    switch (_r.nextInt(3)) {
      case 0:
        final a = [56, 48, 60, 84][_r.nextInt(4)];
        final b = [84, 72, 90, 126][_r.nextInt(4)];
        final g = _gcd(a, b);
        return _mc(
          '두 수 $a, $b의 최대공약수는?',
          ['${g ~/ 2}', '$g', '${g * 2}', '${_lcm(a, b)}', '${a - b}'.replaceAll('-', '')],
          1,
          '【요점】\n① 소인수분해\n② 공통 소인수\n③ 지수는 작은 쪽',
          '【풀이】\n$a=${_factStr(a)}, $b=${_factStr(b)}이므로 공통 소인수의 작은 지수를 곱하면 $g입니다.',
        );
      case 1:
        final a = 20;
        final b = 28;
        final c = 36;
        final g = _gcd3(a, b, c);
        return _mc(
          '세 수 $a, $b, $c의 최대공약수는?',
          ['1', '2', '4', '8', '12'],
          [1, 2, 4, 8, 12].contains(g) ? [1, 2, 4, 8, 12].indexOf(g) : 2,
          '【요점】\n세 수 모두에 공통인 소인수만, 지수는 가장 작은 것',
          '【풀이】\n$a=${_factStr(a)}, $b=${_factStr(b)}, $c=${_factStr(c)}이므로 공통은 2뿐이고 지수의 최솟값은 2입니다. 최대공약수는 $g입니다.',
        );
      default:
        // A와 42의 GCD=14, 가장 작은 세 자리 A (3을 인수로 안 가짐)
        const given = 42;
        const g = 14;
        var a = 112;
        while (a % 3 == 0 || _gcd(a, given) != g) {
          a += 14;
        }
        return _mc(
          '어떤 자연수 A와 $given의 최대공약수가 $g일 때, A가 될 수 있는 가장 작은 세 자리 수는?',
          ['110', '112', '114', '116', '126'],
          1,
          '【요점】\n① A는 G의 배수\n② 주어진 수에만 있는 소인수는 A가 가지면 안 됨',
          '【풀이】\n$given=${_factStr(given)}, $g=${_factStr(g)}이므로 A는 14의 배수이되 3을 인수로 가지면 안 됩니다. 가장 작은 세 자리는 $a입니다.',
        );
    }
  }

  // ── PE-GCD-03 ──
  MathProblem _gcd03() {
    switch (_r.nextInt(3)) {
      case 0:
        final a = [24, 30, 18][_r.nextInt(3)];
        final b = [36, 45, 24][_r.nextInt(3)];
        final g = _gcd(a, b);
        return _mc(
          '초콜릿 ${a}개와 과자 ${b}개를 가능한 한 많은 학생에게 남김없이 똑같이 나누어 주려고 한다. 학생 수는?',
          ['${g - 2}', '${g - 1}', '$g', '${g + 2}', '${_lcm(a, b)}'],
          2,
          '【요점】\n① 남김없이 똑같이 → 공약수\n② 가능한 한 많이 → 최대공약수',
          '【풀이】\n학생 수는 $a와 $b의 최대공약수 $g명입니다. 한 사람은 초콜릿 ${a ~/ g}개, 과자 ${b ~/ g}개입니다.',
        );
      case 1:
        final w = [32, 60, 45][_r.nextInt(3)];
        final h = [56, 45, 75][_r.nextInt(3)];
        final g = _gcd(w, h);
        return _mc(
          '가로 ${w}cm, 세로 ${h}cm인 직사각형에 가능한 한 큰 정사각형을 남는 부분 없이 붙이려고 한다. 한 변의 길이는?',
          ['${g ~/ 2}cm', '${g}cm', '${g * 2}cm', '${_lcm(w, h)}cm', '1cm'],
          1,
          '【요점】\n가장 큰 정사각형 한 변 = 가로·세로의 최대공약수',
          '【풀이】\n한 변은 $w와 $h의 공약수이면서 가장 커야 하므로 최대공약수 ${g}cm입니다.',
        );
      default:
        final w = 24;
        final h = 36;
        final g = _gcd(w, h);
        final trees = (w ~/ g + h ~/ g) * 2;
        return _mc(
          '가로 ${w}m, 세로 ${h}m인 직사각형 잔디밭 가장자리에 일정한 간격으로 나무를 심되 나무 수를 최소로 하려면 몇 그루가 필요한가? (네 모퉁이 포함)',
          ['6그루', '8그루', '10그루', '12그루', '${trees + 2}그루'],
          2,
          '【요점】\n① 간격 최대 = 가로·세로의 최대공약수\n② 나무 수 = (가로÷G + 세로÷G)×2',
          '【풀이】\n간격의 최댓값은 G=$g m입니다. 가로에 ${w ~/ g}칸, 세로에 ${h ~/ g}칸이므로 나무는 (${w ~/ g}+${h ~/ g})×2=$trees그루입니다.',
        );
    }
  }

  // ── PE-LCM-01 ──
  MathProblem _lcm01() {
    switch (_r.nextInt(3)) {
      case 0:
        final l = [20, 18, 24, 15, 16][_r.nextInt(5)];
        final twoDigit = [for (var k = 1; k * l < 100; k++) k * l];
        final ans = twoDigit.length;
        return _mc(
          '어떤 두 자연수의 최소공배수가 $l일 때, 이 두 수의 공배수 중 두 자리 자연수의 개수는?',
          ['${ans - 1}', '$ans', '${ans + 1}', '${ans + 2}', '9'],
          1,
          '【요점】\n① 공배수는 L의 배수\n② 두 자리인 것만 센다',
          '【풀이】\n공배수는 $l, ${2 * l}, … 입니다. 두 자리인 것은 ${twoDigit.join(', ')}이므로 $ans개입니다.',
        );
      case 1:
        final l = [93, 84, 72][_r.nextInt(3)];
        final target = l == 93 ? 400 : (l == 84 ? 350 : 300);
        var best = l;
        var k = 1;
        while (k * l < 1000) {
          if ((k * l - target).abs() < (best - target).abs()) best = k * l;
          k++;
        }
        final near = [best - l, best, best + l, target - 1, l * 2];
        final shown = near.map((e) => '$e').toSet().toList();
        if (!shown.contains('$best')) shown.insert(0, '$best');
        final five = shown.take(5).toList()..shuffle(_r);
        return _mc(
          '어떤 두 자연수의 최소공배수가 $l일 때, 공배수 중에서 $target에 가장 가까운 수는?',
          five,
          five.indexOf('$best'),
          '【요점】\n① 공배수는 L의 배수\n② 목표에 가까운 배수를 고른다',
          '【풀이】\nL의 배수 가운데 $target에 가장 가까운 수는 $best입니다.',
        );
      default:
        final l = [30, 36, 40][_r.nextInt(3)];
        final twoDigit = [for (var k = 1; k * l < 100; k++) k * l];
        return _mc(
          '최소공배수가 $l인 두 수의 공배수 중 가장 큰 두 자리 수는?',
          [
            '${twoDigit[twoDigit.length - 2]}',
            '${twoDigit.last}',
            '${twoDigit.last + l}',
            '$l',
            '${2 * l}',
          ],
          1,
          '【요점】\n공배수는 L의 배수이므로 두 자리 중 가장 큰 배수를 고른다',
          '【풀이】\n$l의 배수 중 99 이하는 ${twoDigit.join(', ')}이므로 가장 큰 두 자리는 ${twoDigit.last}입니다.',
        );
    }
  }

  // ── PE-LCM-02 ──
  MathProblem _lcm02() {
    final a = [16, 12, 18][_r.nextInt(3)];
    final b = [24, 18, 24][_r.nextInt(3)];
    final c = [36, 30, 48][_r.nextInt(3)];
    final g = _gcd3(a, b, c);
    final l = _lcm3(a, b, c);
    return _mc(
      '세 수 $a, $b, $c의 최대공약수를 a, 최소공배수를 b라고 할 때, b−a의 값은?',
      ['${l - g - 10}', '${l - g - 4}', '${l - g}', '${l + g}', '$l'],
      2,
      '【요점】\n① 소인수분해\n② G: 공통·작은 지수\n③ L: 모든 소인수·큰 지수\n④ L−G',
      '【풀이】\n$a=${_factStr(a)}, $b=${_factStr(b)}, $c=${_factStr(c)}이므로 최대공약수 a=$g, 최소공배수 b=$l입니다. b−a=${l - g}입니다.',
    );
  }

  // ── PE-LCM-03 ──
  MathProblem _lcm03() {
    switch (_r.nextInt(4)) {
      case 0:
        return _mc(
          '세 자연수의 비가 2:5:6이고 최소공배수가 360일 때, 세 자연수 중 가장 큰 수는?',
          ['12', '24', '48', '60', '72'],
          4,
          '【요점】\n① 수를 2k, 5k, 6k로 둔다\n② L(2,5,6)×k = 360\n③ 가장 큰 수 6k',
          '【풀이】\n2, 5, 6의 최소공배수는 30이므로 30k=360, k=12입니다. 가장 큰 수는 6×12=72입니다.',
        );
      case 1:
        return _mc(
          '두 자연수 12, A의 최대공약수가 6이고 최소공배수가 60일 때, 자연수 A의 값은?',
          ['24', '30', '36', '48', '60'],
          1,
          '【요점】\n① A×12 = G×L\n② A = (G×L)/12',
          '【풀이】\n두 수의 곱은 최대공약수와 최소공배수의 곱과 같습니다. 12×A=6×60=360이므로 A=30입니다.',
        );
      case 2:
        return _mc(
          '세 자연수의 비가 3:4:6이고 최소공배수가 120일 때, 세 자연수의 합은?',
          ['90', '104', '120', '130', '150'],
          3,
          '【요점】\n① 3k, 4k, 6k\n② L(3,4,6)×k=120\n③ 합 13k',
          '【풀이】\n3, 4, 6의 최소공배수는 12이므로 12k=120, k=10입니다. 세 수는 30, 40, 60이고 합은 130입니다.',
        );
      default:
        return _mc(
          '세 자연수 12x, 15x, 20x의 최소공배수가 180일 때, x의 값은?',
          ['1', '2', '3', '4', '5'],
          2,
          '【요점】\n① 12, 15, 20과 x를 소인수분해한다\n② L(12,15,20)×x의 소인수 = 180',
          '【풀이】\n12=2²×3, 15=3×5, 20=2²×5이므로 L(12,15,20)=2²×3×5=60입니다. 60x=180이면 x=3입니다.',
        );
    }
  }

  // ── PE-LCM-04 ──
  MathProblem _lcm04() {
    switch (_r.nextInt(2)) {
      case 0:
        const prod = 2352;
        const g = 14;
        // 14a × 14b = 2352 → a b = 12, coprime (3,4)
        const sum = 14 * 3 + 14 * 4;
        return _mc(
          '두 자연수의 곱이 $prod이고 최대공약수가 $g일 때, 두 자연수의 합은? (단, 두 수는 두 자리)',
          ['96', '97', '$sum', '99', '100'],
          2,
          '【요점】\n① 두 수 = G×서로소 쌍\n② (G a)(G b)=곱 → a b = 곱/G²\n③ 서로소인 쌍을 고른다',
          '【풀이】\n두 수를 14a, 14b(a, b 서로소)라 하면 14×14×a×b=$prod, a×b=12입니다. 서로소인 두 자리 조건에서 a=3, b=4이므로 합은 $sum입니다.',
        );
      default:
        final a = 24;
        final b = 60;
        final g = _gcd(a, b);
        final l = _lcm(a, b);
        return _mc(
          '두 수 $a, $b의 최대공약수와 최소공배수를 차례로 구하면?',
          [
            '$g, $l',
            '$l, $g',
            '${g * 2}, $l',
            '$g, ${l ~/ 2}',
            '${a ~/ 2}, ${b ~/ 2}',
          ],
          0,
          '【요점】\n① 소인수분해\n② G 작은 지수, L 큰 지수\n③ 검산: 두 수의 곱 = G×L',
          '【풀이】\n$a=${_factStr(a)}, $b=${_factStr(b)}이므로 최대공약수 $g, 최소공배수 $l입니다. 검산: $a×$b=${a * b}, $g×$l=${g * l}.',
        );
    }
  }

  // ── PE-LCM-05 ──
  MathProblem _lcm05() {
    switch (_r.nextInt(4)) {
      case 0:
        const p = 15;
        const q = 25;
        final l = _lcm(p, q);
        return _mc(
          '어느 터미널에서 포항행 버스는 ${p}분, 경주행 버스는 ${q}분 간격으로 출발한다. 오전 10시에 동시에 출발하였다면, 그 후에 처음으로 두 버스가 동시에 출발하는 시각은?',
          [
            '오전 10시 15분',
            '오전 10시 40분',
            '오전 11시 15분',
            '오후 12시 5분',
            '오후 12시 15분',
          ],
          2,
          '【요점】\n① 간격의 최소공배수 L\n② 출발 시각 + L분',
          '【풀이】\n$p=${_factStr(p)}, $q=${_factStr(q)}이므로 L=${l}분입니다. 오전 10시에서 ${l}분 후면 오전 11시 15분입니다.',
        );
      case 1:
        const a = 8;
        const b = 14;
        const c = 16;
        final l = _lcm3(a, b, c);
        return _mc(
          '자전거로 공원을 한 바퀴 도는 데 A는 ${a}분, B는 ${b}분, C는 ${c}분이 걸린다. 같은 지점에서 동시에 출발하여 같은 방향으로 돌 때, 세 사람이 처음으로 출발점에서 다시 만나는 것은 몇 분 후인가?',
          ['64분', '84분', '102분', '${l}분', '128분'],
          3,
          '【요점】\n처음으로 다시 만남 → 세 시간의 최소공배수',
          '【풀이】\n$a=${_factStr(a)}, $b=${_factStr(b)}, $c=${_factStr(c)}이므로 최소공배수는 ${l}분입니다.',
        );
      case 2:
        const w = 12;
        const h = 18;
        final l = _lcm(w, h);
        return _mc(
          '가로 ${w}cm, 세로 ${h}cm인 직사각형 타일을 겹치지 않게 붙여 가장 작은 정사각형을 만들 때, 한 변의 길이는?',
          ['6cm', '12cm', '18cm', '${l}cm', '56cm'],
          3,
          '【요점】\n붙어서 큰 정사각형 → 한 변은 가로·세로의 최소공배수',
          '【풀이】\n한 변은 $w와 $h의 공배수이면서 가장 작아야 하므로 ${l}cm입니다. (자르는 문제는 최대공약수입니다.)',
        );
      default:
        // 4,5,6으로 나누어 2가 남는 가장 작은 두 자리: 62
        return _mc(
          '세 자연수 4, 5, 6 중 어느 것으로 나누어도 2가 남는 자연수 중 가장 작은 두 자리 자연수는?',
          ['58', '60', '62', '64', '66'],
          2,
          '【요점】\n① N−2는 4,5,6의 공배수\n② N=L k+2\n③ 가장 작은 두 자리',
          '【풀이】\n4, 5, 6의 최소공배수는 60입니다. N−2가 60의 배수이므로 N=62, 122, …입니다. 가장 작은 두 자리는 62입니다.',
        );
    }
  }
}
