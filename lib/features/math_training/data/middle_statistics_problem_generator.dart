import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

class MiddleStatisticsProblemGenerator {
  MiddleStatisticsProblemGenerator({math.Random? random})
    : _random = random ?? math.Random();

  final math.Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final problems = <MathProblem>[];
    final seen = <String>{};
    var attempts = 0;
    while (problems.length < count && attempts < count * 80) {
      attempts++;
      final problem = _generateOne(levelId);
      if (problem == null || !seen.add(problem.question)) continue;
      problems.add(problem);
    }
    return problems;
  }

  MathProblem? _generateOne(String levelId) {
    return switch (levelId) {
      'M-ST-01' => _readData(),
      'M-ST-02' => _frequencyTable(),
      'M-ST-03' => _histogram(),
      'M-ST-04' => _relativeFrequency(),
      'M-ST-05' => _mean(),
      'M-ST-06' => _medianOrMode(),
      'M-ST-07' => _variance(),
      'M-ST-08' => _standardDeviation(),
      'M-ST-09' => _varianceStdCompare(),
      'M-ST-10' => _correlation(),
      'M-ST-11' => _stemLeaf(),
      'M-ST-12' => _frequencyPolygon(),
      _ => null,
    };
  }

  MathProblem _readData() {
    final data = _sampleData(length: 7 + _random.nextInt(4), min: 3, max: 15);
    final type = _random.nextInt(3);
    if (type == 0) {
      final target = data[_random.nextInt(data.length)];
      final count = data.where((v) => v == target).length;
      return MathProblem(
        question: '자료 ${_fmt(data)}에서 $target이 나온 횟수는?',
        answer: '$count',
        explanation:
            '【자료 읽기】 주어진 나열에서 특정 값이 몇 번 나타나는지 세는 것입니다.\n'
            '자료 ${_fmt(data)}에서 $target을 왼쪽부터 세면 모두 $count번입니다.\n'
            '이것이 그 값의 도수(횟수)입니다.',
      );
    }
    if (type == 1) {
      final maxV = data.reduce((a, b) => a > b ? a : b);
      final count = data.where((v) => v == maxV).length;
      return MathProblem(
        question: '자료 ${_fmt(data)}에서 가장 큰 값은 몇 번 나타났는가?',
        answer: '$count',
        explanation:
            '【최댓값의 횟수】 먼저 최댓값 $maxV을(를) 찾고,\n'
            '그 값이 자료에 몇 번 있는지 셉니다 → $count회.\n'
            '자료: ${_fmt(data)}',
      );
    }
    final n = data.length;
    return MathProblem(
      question: '자료 ${_fmt(data)}의 자료 개수(총 도수)는?',
      answer: '$n',
      explanation:
          '【총 도수】 나열된 숫자의 개수를 셉니다.\n'
          '${_fmt(data)} → 모두 $n개입니다.\n'
          '도수분포표·상대도수의 분모(전체)로 쓰입니다.',
    );
  }

  List<int> _freqsWithUniqueMax(int n) {
    if (n <= 0) return const [];
    // 먼저 최댓값이 될 계급을 정하고 나머지는 반드시 그보다 작게 만든다.
    // 단순히 난수표를 만든 뒤 동률을 다시 뽑는 방식은 재시도 한계에서
    // 동률이 남을 수 있으므로, 생성 구조 자체로 최댓값을 하나만 보장한다.
    final maxFrequency = 4 + _random.nextInt(5); // 4~8명
    final maxIndex = _random.nextInt(n);
    return List.generate(
      n,
      (index) => index == maxIndex
          ? maxFrequency
          : 1 + _random.nextInt(maxFrequency - 1),
    );
  }

  int _onlyMaxIndex(List<int> values) {
    var maxIdx = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > values[maxIdx]) maxIdx = i;
    }
    return maxIdx;
  }

  MathProblem _frequencyTable() {
    final width = _random.nextBool() ? 5 : 10;
    final start = width * (2 + _random.nextInt(3));
    final frequencies = _freqsWithUniqueMax(4);
    final total = frequencies.fold<int>(0, (a, b) => a + b);
    final table = _frequencyTableText(
      start: start,
      width: width,
      frequencies: frequencies,
    );
    final reference = [table];
    final type = _random.nextInt(6);
    if (type == 0) {
      final targetIndex = _random.nextInt(frequencies.length);
      final lo = start + targetIndex * width;
      final hi = start + (targetIndex + 1) * width;
      return MathProblem(
        question: '$lo 이상 $hi 미만인 학생은 몇 명인가?',
        answer: '${frequencies[targetIndex]}',
        explanation:
            '【도수】 도수분포표에서 해당 계급 줄의 도수를 읽습니다.\n'
            '$lo 이상 $hi 미만 → ${frequencies[targetIndex]}명.\n'
            '도수는 그 구간에 들어간 자료의 개수입니다.',
        blackboardPages: reference,
      );
    }
    if (type == 1) {
      return MathProblem(
        question: '전체 학생 수(총 도수)는?',
        answer: '$total',
        explanation:
            '【총 도수】 각 계급 도수를 모두 더합니다.\n'
            '${frequencies.join(' + ')} = $total\n'
            '상대도수의 분모로 쓰입니다.',
        blackboardPages: reference,
      );
    }
    if (type == 2) {
      return MathProblem(
        question: '계급의 크기는?',
        answer: '$width',
        explanation:
            '【계급의 크기】 한 계급의 오른쪽 끝에서 왼쪽 끝을 뺍니다.\n'
            '${start + width} − $start = $width.',
        blackboardPages: reference,
      );
    }
    if (type == 3) {
      final targetIndex = _random.nextInt(frequencies.length);
      final lo = start + targetIndex * width;
      final hi = lo + width;
      final classValue = _decimalOrInt(lo + width / 2);
      return MathProblem(
        question: '$lo 이상 $hi 미만의 계급값은?',
        answer: classValue,
        explanation:
            '【계급값】 계급의 한가운데 값입니다.\n'
            '($lo + $hi) ÷ 2 = $classValue.',
        blackboardPages: reference,
      );
    }
    if (type == 4) {
      final maxIdx = _onlyMaxIndex(frequencies);
      final lo = start + maxIdx * width;
      return MathProblem(
        question: '도수가 가장 큰 계급의 시작값(이상 쪽)은?',
        answer: '$lo',
        explanation:
            '【최빈 계급】 도수가 가장 큰 계급은 '
            '${frequencies[maxIdx]}명인 '
            '$lo 이상 ${lo + width} 미만입니다.\n'
            '시작값(이상)은 $lo 입니다.',
        blackboardPages: reference,
      );
    }

    final rank = 1 + _random.nextInt(total);
    var classIndex = frequencies.length - 1;
    final cumulative = <String>[];
    var runningTotal = 0;
    for (var i = frequencies.length - 1; i >= 0; i--) {
      runningTotal += frequencies[i];
      cumulative.add('${start + i * width}점 이상 누적 $runningTotal명');
      if (rank <= runningTotal) {
        classIndex = i;
        break;
      }
    }
    final correctLo = start + classIndex * width;
    final correctHi = correctLo + width;
    final intervalOptions = [
      for (var i = 0; i < frequencies.length; i++)
        '${start + i * width} 이상 ${start + (i + 1) * width} 미만',
    ];
    return _mc(
      stem: '점수가 높을수록 성적이 좋을 때, $rank번째로 잘하는 학생이 속하는 계급은?',
      options: intervalOptions,
      correctIndex: classIndex,
      explanation:
          '【석차와 누적도수】 점수가 높은 계급부터 학생 수를 차례로 셉니다.\n'
          '${cumulative.join(' → ')}\n'
          '$rank번째 학생은 $correctLo 이상 $correctHi 미만인 계급에 속합니다.',
      hint: '가장 높은 점수의 계급부터 도수를 누적하세요.',
      blackboardPages: reference,
    );
  }

  String _frequencyTableText({
    required int start,
    required int width,
    required List<int> frequencies,
  }) {
    final total = frequencies.fold<int>(0, (sum, value) => sum + value);
    final buffer = StringBuffer(
      '       계급        │ 도수(명)\n'
      '───────────────────┼─────────\n',
    );
    for (var i = 0; i < frequencies.length; i++) {
      final lo = start + i * width;
      final hi = lo + width;
      buffer.writeln('$lo 이상 $hi 미만 │    ${frequencies[i]}');
    }
    buffer.write(
      '───────────────────┼─────────\n'
      '       합계        │    $total',
    );
    return buffer.toString();
  }

  MathProblem _histogram() {
    final start = 10 * (1 + _random.nextInt(3));
    const width = 10;
    final frequencies = _freqsWithUniqueMax(4);
    final bars = [
      for (var i = 0; i < frequencies.length; i++)
        '${start + i * width} 이상 ${start + (i + 1) * width} 미만: '
            '${List.filled(frequencies[i], '■').join()}',
    ];
    final picture = bars.join('\n');
    final type = _random.nextInt(2);
    if (type == 0) {
      final targetIndex = _random.nextInt(frequencies.length);
      final lo = start + targetIndex * width;
      final hi = start + (targetIndex + 1) * width;
      return MathProblem(
        question:
            '히스토그램\n$picture\n'
            '$lo 이상 $hi 미만의 도수는?',
        answer: '${frequencies[targetIndex]}',
        explanation:
            '【그래프 읽기】 히스토그램에서 직사각형의 가로 너비는 계급의 크기이고, '
            '세로 높이(■의 개수)가 그 계급의 도수입니다.\n'
            '【계산】 $lo 이상 $hi 미만 구간의 ■를 세면 ${frequencies[targetIndex]}개입니다.\n'
            '【확인】 따라서 이 계급의 도수는 ${frequencies[targetIndex]}입니다.',
      );
    }
    final maxIdx = _onlyMaxIndex(frequencies);
    final lo = start + maxIdx * width;
    return MathProblem(
      question:
          '히스토그램\n$picture\n'
          '도수가 가장 큰 구간의 시작값(왼쪽 끝)은?',
      answer: '$lo',
      explanation:
          '【그래프 읽기】 도수가 가장 큰 계급은 막대(■)가 가장 높은 구간입니다. '
          '그 막대의 왼쪽 끝이 계급의 시작값입니다.\n'
          '【계산】 각 계급의 도수는 ${frequencies.join(', ')}이고, 그중 가장 큰 값은 ${frequencies[maxIdx]}입니다. '
          '이 막대가 놓인 구간은 $lo 이상 ${lo + width} 미만입니다.\n'
          '【확인】 도수가 가장 큰 구간의 시작값(왼쪽 끝)은 $lo입니다.',
    );
  }

  MathProblem _relativeFrequency() {
    final type = _random.nextInt(3);
    if (type == 2) return _twoGroupRelative();
    // 약분 연습이 되도록 짝수 위주 전체
    final t = 10 + _random.nextInt(6) * 2; // 10, 12, …, 20
    final freq = 1 + _random.nextInt(math.max(1, t ~/ 2));
    final f = freq.clamp(1, t - 1);
    final reduced = _fraction(f, t);
    if (type == 0) {
      return MathProblem(
        question:
            '전체 $t명 중 어떤 계급의 도수가 $f명이다. '
            '이 계급의 상대도수는? (약분한 분수, / 로 입력)',
        answer: reduced,
        explanation:
            '【상대도수】 계급 도수 ÷ 전체 도수\n'
            '  = $f / $t = $reduced\n\n'
            '비율이므로 0 이상 1 이하이고,\n'
            '모든 계급 상대도수의 합은 1입니다.',
      );
    }
    return MathProblem(
      question: '전체 도수가 $t일 때 상대도수가 $reduced인 계급의 도수는?',
      answer: '$f',
      explanation:
          '【도수 역산】 상대도수 = 도수/전체 이므로\n'
          '  도수 = 상대도수 × 전체\n'
          '  = $reduced × $t = $f\n\n'
          '검산: $f/$t = $reduced',
    );
  }

  MathProblem _twoGroupRelative() {
    for (var attempt = 0; attempt < 40; attempt++) {
      final nA = 10 + _random.nextInt(6) * 2;
      final nB = 20 + _random.nextInt(4) * 5;
      if (nA == nB) continue;
      final fA = 2 + _random.nextInt(nA ~/ 2);
      final fB = 2 + _random.nextInt(nB ~/ 2);
      final left = fA * nB;
      final right = fB * nA;
      if (left == right) continue;
      final aFrac = _fraction(fA, nA);
      final bFrac = _fraction(fB, nB);
      final answer = left > right ? '1' : '2';
      final winner = answer == '1' ? 'A반' : 'B반';
      return MathProblem(
        question:
            'A반 $nA명 중 이 계급 $fA명, B반 $nB명 중 이 계급 $fB명이다.\n'
            '상대도수가 더 큰 반은?\n'
            '1. A반  2. B반  3. 같다',
        answer: answer,
        explanation:
            '【두 집단】 인원이 다르면 도수가 아니라 상대도수로 비교합니다.\n'
            'A반 = $fA/$nA = $aFrac,  B반 = $fB/$nB = $bFrac.\n'
            '더 큰 쪽은 $winner입니다.',
      );
    }
    return MathProblem(
      question:
          'A반 20명 중 이 계급 8명, B반 40명 중 이 계급 12명이다.\n'
          '상대도수가 더 큰 반은?\n'
          '1. A반  2. B반  3. 같다',
      answer: '1',
      explanation:
          '【두 집단】 A반 = 8/20 = 2/5, B반 = 12/40 = 3/10.\n'
          '2/5가 더 크므로 A반입니다.',
    );
  }

  MathProblem _mean() {
    // 합이 개수로 나누어떨어지거나 0.5가 되게 조정
    final length = 4 + _random.nextInt(4); // 4~7
    var data = _sampleData(length: length, min: 2, max: 12);
    final sum0 = data.fold<int>(0, (a, b) => a + b);
    final rem = sum0 % length;
    if (rem != 0 && rem != length ~/ 2) {
      // tweak last value so sum % length is 0
      data = [...data];
      data[data.length - 1] += (length - rem);
      if (data.last > 20) data[data.length - 1] -= length;
    }
    final sum = data.fold<int>(0, (a, b) => a + b);
    final mean = _decimalOrInt(sum / data.length);
    return MathProblem(
      question: '자료 ${_fmt(data)}의 평균은?',
      answer: mean,
      explanation:
          '【평균】 (모든 값의 합) ÷ (개수)\n'
          '  합 = $sum,  개수 = ${data.length}\n'
          '  평균 = $sum ÷ ${data.length} = $mean\n\n'
          '대푯값 중 하나로, 극단값에 영향을 받을 수 있습니다.',
    );
  }

  MathProblem _medianOrMode() {
    final kind = _random.nextInt(4);
    if (kind == 0) return _median(even: false);
    if (kind == 1) return _median(even: true);
    if (kind == 2) return _mode();
    return _chooseRepresentative();
  }

  MathProblem _median({required bool even}) {
    final length = even
        ? 4 + _random.nextInt(3) * 2
        : 5 + _random.nextInt(3) * 2;
    final data = _sampleData(length: length, min: 1, max: 12);
    final sorted = [...data]..sort();
    if (!even) {
      final median = sorted[sorted.length ~/ 2];
      return MathProblem(
        question: '자료 ${_fmt(data)}의 중앙값은?',
        answer: '$median',
        explanation:
            '【중앙값】 작은 순으로 정렬한 뒤 한가운데 값입니다.\n'
            '정렬: ${_fmt(sorted)}\n'
            '개수 ${sorted.length}(홀수) → 가운데 '
            '${sorted.length ~/ 2 + 1}번째 값 = $median\n\n'
            '극단값의 영향을 평균보다 덜 받습니다.',
      );
    }
    final left = sorted[length ~/ 2 - 1];
    final right = sorted[length ~/ 2];
    final median = _decimalOrInt((left + right) / 2);
    return MathProblem(
      question: '자료 ${_fmt(data)}의 중앙값은?',
      answer: median,
      explanation:
          '【중앙값】 작은 순으로 정렬한 뒤, 짝수 개이면 가운데 두 수의 평균입니다.\n'
          '정렬: ${_fmt(sorted)}\n'
          '개수 $length(짝수) → $left 와 $right 의 평균 = $median.',
    );
  }

  MathProblem _mode() {
    final mode = 1 + _random.nextInt(8);
    final pool = [
      for (var v = 1; v <= 9; v++)
        if (v != mode) v,
    ]..shuffle(_random);
    final modeData = [...pool.take(4), mode, mode, mode]..shuffle(_random);
    return MathProblem(
      question: '자료 ${_fmt(modeData)}의 최빈값은?',
      answer: '$mode',
      explanation:
          '【최빈값】 가장 자주 나타난 값입니다.\n'
          '자료에서 $mode은(는) 3번으로 가장 많습니다.\n'
          '나머지 값은 한 번씩만 나옵니다.',
    );
  }

  MathProblem _chooseRepresentative() {
    final base = 70 + _random.nextInt(11);
    final extreme = 10 + _random.nextInt(20);
    final data = [extreme, base, base, base, base]..shuffle(_random);
    final sum = extreme + base * 4;
    final mean = _decimalOrInt(sum / 5);
    return _mc(
      stem: '자료 ${_fmt(data)}처럼 아주 작은 값이 하나 있을 때, 그 영향을 덜 받는 대푯값은?',
      options: ['평균', '중앙값', '최댓값', '자료의 개수'],
      correctIndex: 1,
      explanation:
          '【대푯값】 평균은 $sum÷5 = $mean 으로 작은 값에 끌립니다.\n'
          '정렬하면 한가운데는 $base 입니다. 중앙값이 덜 흔들립니다.',
      hint: '합으로 구한 값은 극단값에 끌립니다.',
    );
  }

  /// 분산 σ² = Σ(x−m)² / n  (중등: 모분산, n으로 나눔)
  MathProblem _variance() {
    final pack = _niceVarianceData();
    final data = pack.data;
    final mean = pack.mean;
    final variance = pack.variance;
    final n = data.length;
    final sumSq = pack.sumSquaredDev;
    final steps = pack.deviations
        .map(
          (d) => d == d.roundToDouble() ? '${d.round()}' : d.toStringAsFixed(1),
        )
        .join(', ');
    return MathProblem(
      question: '자료 ${_fmt(data)}의 분산은? (모분산, 평균으로 나눔)',
      answer: _decimalOrInt(variance),
      explanation:
          '【분산의 뜻】 자료가 평균에서 얼마나 퍼져 있는지를\n'
          '편차(x−평균)의 제곱을 평균 내어 나타냅니다.\n\n'
          '【계산】\n'
          '① 평균 m = (합)/n = ${pack.sum}/$n = ${_decimalOrInt(mean)}\n'
          '② 각 편차 (x−m): $steps\n'
          '③ 편차의 제곱의 합 = ${_decimalOrInt(sumSq)}\n'
          '④ 분산 = (편차²의 합) / n = ${_decimalOrInt(sumSq)} / $n = ${_decimalOrInt(variance)}\n\n'
          '【의미】 분산이 클수록 자료가 평균에서 더 멀리 흩어져 있습니다.\n'
          '단위는 (원래 단위)² 입니다.',
    );
  }

  /// 표준편차 σ = √분산
  MathProblem _standardDeviation() {
    // 정수·반정수 표준편차 자료 우선, 부족하면 일반 자료
    var pack = _niceVarianceData(preferPerfectSquare: true);
    if (pack.stdDev.isNaN) {
      pack = _niceVarianceData();
    }
    final data = pack.data;
    final mean = pack.mean;
    final variance = pack.variance;
    final std = pack.stdDev;
    final n = data.length;
    final stdAns = _formatStdAnswer(std, variance);
    return MathProblem(
      question: '자료 ${_fmt(data)}의 표준편차는?',
      answer: stdAns,
      explanation:
          '【표준편차의 뜻】 분산에 제곱근을 취한 값으로,\n'
          '평균으로부터의 “전형적인 거리”를 원래 단위로 나타냅니다.\n\n'
          '【계산】\n'
          '① 평균 m = ${pack.sum}/$n = ${_decimalOrInt(mean)}\n'
          '② 분산 σ² = Σ(x−m)² / n = ${_decimalOrInt(variance)}\n'
          '③ 표준편차 σ = √(분산) = √${_decimalOrInt(variance)} = $stdAns\n\n'
          '【의미】 표준편차가 클수록 흩어짐이 큽니다.\n'
          '분산과 달리 자료와 같은 단위를 씁니다.',
    );
  }

  /// √가 깔끔하면 정수/소수, 아니면 √k 형태
  String _formatStdAnswer(double std, double variance) {
    if ((std - std.roundToDouble()).abs() < 1e-9) {
      return '${std.round()}';
    }
    final half = std * 2;
    if ((half - half.roundToDouble()).abs() < 1e-9) {
      return std.toStringAsFixed(1);
    }
    // 분산이 정수면 √n 표기
    if ((variance - variance.roundToDouble()).abs() < 1e-9) {
      final v = variance.round();
      // 완전제곱 약분: √12 = 2√3
      for (var k = 20; k >= 2; k--) {
        final sq = k * k;
        if (v % sq == 0) {
          final rest = v ~/ sq;
          if (rest == 1) return '$k';
          return '$k√$rest';
        }
      }
      return '√$v';
    }
    return _decimalOrInt(std);
  }

  /// 두 자료 중 흩어짐 비교, 또는 분산·표준편차 관계
  MathProblem _varianceStdCompare() {
    final type = _random.nextInt(3);
    if (type == 0) {
      // 분산 → 표준편차
      final pack = _niceVarianceData(preferPerfectSquare: true);
      return MathProblem(
        question: '어떤 자료의 분산이 ${_decimalOrInt(pack.variance)}일 때 표준편차는?',
        answer: _decimalOrInt(pack.stdDev),
        explanation:
            '【관계】 표준편차 = √분산\n'
            'σ = √${_decimalOrInt(pack.variance)} = ${_decimalOrInt(pack.stdDev)}\n\n'
            '반대로 분산 = (표준편차)² 입니다.',
      );
    }
    if (type == 1) {
      // 표준편차 → 분산
      final pack = _niceVarianceData(preferPerfectSquare: true);
      return MathProblem(
        question: '어떤 자료의 표준편차가 ${_decimalOrInt(pack.stdDev)}일 때 분산은?',
        answer: _decimalOrInt(pack.variance),
        explanation:
            '【관계】 분산 = (표준편차)²\n'
            'σ² = (${_decimalOrInt(pack.stdDev)})² = ${_decimalOrInt(pack.variance)}',
      );
    }
    // 두 자료 중 표준편차(흩어짐)가 큰 쪽
    var a = _niceVarianceData(seedOffset: 1);
    var b = _niceVarianceData(seedOffset: 2);
    var guard = 0;
    while ((a.stdDev - b.stdDev).abs() < 0.05 && guard < 20) {
      guard++;
      a = _niceVarianceData(seedOffset: guard);
      b = _niceVarianceData(seedOffset: guard + 3);
    }
    final aLarger = a.stdDev >= b.stdDev;
    return MathProblem(
      question:
          '자료 A: ${_fmt(a.data)}\n'
          '자료 B: ${_fmt(b.data)}\n'
          '흩어짐(표준편차)이 더 큰 자료는? (A 또는 B)',
      answer: aLarger ? 'A' : 'B',
      explanation:
          '【비교】 평균 주변으로 얼마나 퍼졌는지는 표준편차로 비교합니다.\n\n'
          'A: 평균 ${_decimalOrInt(a.mean)}, '
          '분산 ${_decimalOrInt(a.variance)}, '
          '표준편차 ${_decimalOrInt(a.stdDev)}\n'
          'B: 평균 ${_decimalOrInt(b.mean)}, '
          '분산 ${_decimalOrInt(b.variance)}, '
          '표준편차 ${_decimalOrInt(b.stdDev)}\n\n'
          '표준편차가 더 큰 쪽은 ${aLarger ? 'A' : 'B'}입니다.\n'
          '(평균이 비슷해도 흩어짐은 다를 수 있습니다.)',
    );
  }

  /// 평균·분산이 깔끔한 작은 자료 생성
  _VarPack _niceVarianceData({
    bool preferPerfectSquare = false,
    int seedOffset = 0,
  }) {
    // 미리 검증된 깔끔한 세트 (정수 평균, 유리수 분산)
    // 평균·분산이 깔끔한 세트 (모분산 n 나눔)
    const catalog = <List<int>>[
      [2, 4, 4, 6], // m=4, var=2, σ=√2
      [1, 3, 5, 7], // m=4, var=5
      [1, 2, 3, 4, 5], // m=3, var=2
      [3, 5, 5, 7], // m=5, var=2
      [0, 2, 4, 6, 8], // m=4, var=8, σ=2√2
      [4, 4, 4, 4], // m=4, var=0, σ=0
      [1, 1, 1, 5], // m=2, var=3
      [1, 5, 5, 9], // m=5, var=8, σ=2√2
      [0, 0, 6, 6], // m=3, var=9, σ=3
      [2, 6, 6, 10], // m=6, var=8
      [1, 4, 7], // m=4, var=6
      [1, 3, 3, 5], // m=3, var=2
      [4, 6, 8, 10], // m=7, var=5
      [2, 5, 5, 8], // m=5, var=4.5
      [1, 1, 7, 7], // m=4, var=9, σ=3
      [0, 4, 4, 8], // m=4, var=8
      [3, 3, 3, 9], // m=4.5, var=6.75
      [2, 2, 8, 8], // m=5, var=9, σ=3
      [0, 0, 0, 0], // m=0, var=0
      [5, 5, 5, 5, 5], // var=0
      [1, 9], // m=5, var=16, σ=4
      [2, 8], // m=5, var=9, σ=3
      [0, 10], // m=5, var=25, σ=5
      [3, 3, 9, 9], // m=6, var=9, σ=3
      [1, 1, 1, 1, 9], // m=2.6
      [2, 4, 6, 8], // m=5, var=5
      [0, 6, 6, 12], // m=6, var=18
      [4, 4, 10, 10], // m=7, var=9, σ=3
      [1, 7, 7, 13], // m=7, var=18
      [0, 3, 6, 9], // m=4.5, var=11.25
    ];

    // Filter for preferPerfectSquare: variance is perfect square of a nice number
    List<List<int>> pool = catalog;
    if (preferPerfectSquare) {
      final filtered = <List<int>>[];
      for (final d in catalog) {
        final p = _computeVarPack(d);
        final s = p.stdDev;
        // accept integer std or .5
        if ((s - s.roundToDouble()).abs() < 1e-9 ||
            (s * 2 - (s * 2).roundToDouble()).abs() < 1e-9) {
          filtered.add(d);
        }
      }
      if (filtered.isNotEmpty) pool = filtered;
    }

    final idx = (_random.nextInt(pool.length) + seedOffset) % pool.length;
    final data = List<int>.from(pool[idx])..shuffle(_random);
    return _computeVarPack(data);
  }

  _VarPack _computeVarPack(List<int> data) {
    final n = data.length;
    final sum = data.fold<int>(0, (a, b) => a + b);
    final mean = sum / n;
    final deviations = data.map((x) => x - mean).toList();
    final sumSq = deviations.fold<double>(0, (a, d) => a + d * d);
    final variance = sumSq / n;
    final std = variance <= 0 ? 0.0 : _sqrt(variance);
    return _VarPack(
      data: data,
      sum: sum,
      mean: mean,
      deviations: deviations,
      sumSquaredDev: sumSq,
      variance: variance,
      stdDev: std,
    );
  }

  double _sqrt(double x) => x <= 0 ? 0 : math.sqrt(x);

  MathProblem _correlation() {
    final type = _random.nextInt(3);
    final base = 1 + _random.nextInt(4);
    final points = switch (type) {
      0 => [for (var x = 1; x <= 5; x++) '($x, ${base + x * 2})'],
      1 => [for (var x = 1; x <= 5; x++) '($x, ${base + (6 - x) * 2})'],
      _ => [
        '(1, ${3 + _random.nextInt(4)})',
        '(2, ${1 + _random.nextInt(3)})',
        '(3, ${5 + _random.nextInt(3)})',
        '(4, ${2 + _random.nextInt(3)})',
        '(5, ${4 + _random.nextInt(4)})',
      ],
    };
    final answer = '${type + 1}';
    return MathProblem(
      question:
          '산점도의 점들이 ${points.join(', ')}이다. 알맞은 상관관계는?\n'
          '1. 양의 상관관계  2. 음의 상관관계  3. 뚜렷한 상관관계 없음',
      answer: answer,
      explanation: switch (type) {
        0 =>
          '【양의 상관】 x가 커질수록 y도 대체로 커집니다.\n'
              '점들: ${points.join(', ')}\n'
              '오른쪽 위로 올라가는 경향 → 양의 상관관계.\n'
              '(완벽한 직선이 아니어도 “경향”이 있으면 양으로 봅니다.)',
        1 =>
          '【음의 상관】 x가 커질수록 y는 대체로 작아집니다.\n'
              '점들: ${points.join(', ')}\n'
              '오른쪽 아래로 내려가는 경향 → 음의 상관관계.',
        _ =>
          '【상관 없음】 점들이 한 방향으로 뚜렷하게 모이지 않습니다.\n'
              '점들: ${points.join(', ')}\n'
              'x 증가에 따라 y가 일관되게 늘거나 줄지 않음 → 뚜렷한 상관 없음.\n'
              '※ 상관관계는 경향이며, 반드시 원인·결과를 뜻하지는 않습니다.',
      },
    );
  }

  MathProblem _stemLeaf() {
    final kind = _random.nextInt(6);
    final dataCount = kind == 5 ? 20 : 10 + _random.nextInt(16);
    final stemCount = 3 + _random.nextInt(3);
    final firstStem = 2 + _random.nextInt(7 - stemCount);
    final data = <int>[
      for (var i = 0; i < stemCount; i++)
        (firstStem + i) * 10 + _random.nextInt(10),
    ];
    while (data.length < dataCount) {
      final stem = firstStem + _random.nextInt(stemCount);
      data.add(stem * 10 + _random.nextInt(10));
    }
    data.sort();

    final table = _stemLeafTable(
      data,
      firstStem: firstStem,
      stemCount: stemCount,
    );
    final reference = [table];

    switch (kind) {
      case 0:
        final correct = data.last;
        return _mc(
          stem: '오른쪽 줄기와 잎 그림에서 가장 큰 자료는?',
          options: _nearbyNumberOptions(correct),
          correctIndex: 0,
          explanation:
              '【가장 큰 자료】 가장 아래 줄기의 가장 오른쪽 잎을 읽습니다.\n'
              '줄기 ${correct ~/ 10}과 잎 ${correct % 10}을 합치면 $correct입니다.',
          hint: '가장 큰 줄기부터 보고, 그 줄기의 가장 큰 잎을 찾습니다.',
          blackboardPages: reference,
        );
      case 1:
        final correct = data.first;
        return _mc(
          stem: '오른쪽 줄기와 잎 그림에서 가장 작은 자료는?',
          options: _nearbyNumberOptions(correct),
          correctIndex: 0,
          explanation:
              '【가장 작은 자료】 가장 위 줄기의 가장 왼쪽 잎을 읽습니다.\n'
              '줄기 ${correct ~/ 10}과 잎 ${correct % 10}을 합치면 $correct입니다.',
          hint: '가장 작은 줄기부터 보고, 그 줄기의 가장 작은 잎을 찾습니다.',
          blackboardPages: reference,
        );
      case 2:
        final order = 2 + _random.nextInt(data.length - 2);
        final correct = data[order - 1];
        return _mc(
          stem: '자료를 작은 수부터 나열할 때, $order번째 자료는?',
          options: _nearbyNumberOptions(correct),
          correctIndex: 0,
          explanation:
              '【$order번째 자료】 줄기는 위에서 아래로, 같은 줄기의 잎은 왼쪽에서 오른쪽으로 셉니다.\n'
              '$order번째 자료는 $correct입니다.',
          hint: '잎 하나가 자료 하나입니다. 위에서부터 차례로 세어 보세요.',
          blackboardPages: reference,
        );
      case 3:
        final firstOrder = 1 + _random.nextInt(data.length ~/ 2);
        final secondOrder =
            firstOrder + 1 + _random.nextInt(data.length - firstOrder);
        final firstValue = data[firstOrder - 1];
        final secondValue = data[secondOrder - 1];
        final correct = firstValue + secondValue;
        return _mc(
          stem: '자료를 작은 수부터 나열할 때, $firstOrder번째 자료와 $secondOrder번째 자료의 합은?',
          options: _nearbyNumberOptions(correct, step: 2),
          correctIndex: 0,
          explanation:
              '【두 자료의 합】 $firstOrder번째 자료는 $firstValue, '
              '$secondOrder번째 자료는 $secondValue입니다.\n'
              '$firstValue + $secondValue = $correct.',
          hint: '두 위치의 자료를 각각 찾은 뒤 더합니다.',
          blackboardPages: reference,
        );
      case 4:
        final lowIndex = 1 + _random.nextInt(data.length ~/ 3);
        final highIndex =
            data.length * 2 ~/ 3 +
            _random.nextInt(data.length - data.length * 2 ~/ 3);
        final low = data[lowIndex];
        final high = data[highIndex];
        final correct = data
            .where((value) => value >= low && value <= high)
            .length;
        return _mc(
          stem: '$low 이상 $high 이하인 자료의 개수는?',
          options: _nearbyNumberOptions(correct, minimum: 1),
          correctIndex: 0,
          explanation:
              '【구간의 자료 개수】 $low과 $high도 포함하여 잎을 셉니다.\n'
              '$low 이상 $high 이하인 자료는 모두 $correct개입니다.',
          hint: '‘이상’과 ‘이하’는 양 끝의 값도 포함합니다.',
          blackboardPages: reference,
        );
      default:
        final lowIndex = 2 + _random.nextInt(4);
        final highIndex = 14 + _random.nextInt(4);
        final low = data[lowIndex];
        final high = data[highIndex];
        final included = data
            .where((value) => value >= low && value <= high)
            .length;
        final correct = included * 5;
        return _mc(
          stem: '전체 20개 자료 중 $low 이상 $high 이하인 자료는 전체의 몇 %인가?',
          options: _nearbyNumberOptions(
            correct,
            step: 5,
            minimum: 0,
            maximum: 100,
            suffix: '%',
          ),
          correctIndex: 0,
          explanation:
              '【백분율】 해당 자료는 $included개이고 전체는 20개입니다.\n'
              '$included ÷ 20 × 100 = $correct%.',
          hint: '전체가 20개이므로 자료 1개는 5%에 해당합니다.',
          blackboardPages: reference,
        );
    }
  }

  String _stemLeafTable(
    List<int> data, {
    required int firstStem,
    required int stemCount,
  }) {
    final buffer = StringBuffer('줄기 │ 잎\n─────┼────────────────────\n');
    for (var stem = firstStem; stem < firstStem + stemCount; stem++) {
      final leaves = data
          .where((value) => value ~/ 10 == stem)
          .map((value) => value % 10)
          .join('  ');
      buffer.writeln('  $stem  │ $leaves');
    }
    buffer.write(
      '─────┴────────────────────\n'
      '읽는 법: $firstStem │ ${data.first % 10} → ${data.first}\n'
      '자료 수: ${data.length}개',
    );
    return buffer.toString();
  }

  List<String> _nearbyNumberOptions(
    int correct, {
    int step = 1,
    int minimum = 0,
    int? maximum,
    String suffix = '',
  }) {
    final values = <int>{correct};
    var distance = step;
    while (values.length < 4) {
      final upper = correct + distance;
      final lower = correct - distance;
      if (maximum == null || upper <= maximum) values.add(upper);
      if (lower >= minimum) values.add(lower);
      distance += step;
    }
    return values.take(4).map((value) => '$value$suffix').toList();
  }

  MathProblem _mc({
    required String stem,
    required List<String> options,
    required int correctIndex,
    required String explanation,
    String? hint,
    List<String> blackboardPages = const [],
  }) {
    final order = [0, 1, 2, 3]..shuffle(_random);
    final shuffled = [for (final i in order) options[i]];
    final newCorrect = order.indexOf(correctIndex);
    final buf = StringBuffer(stem.trimRight())..writeln();
    for (var i = 0; i < shuffled.length; i++) {
      buf.writeln('${i + 1}. ${shuffled[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '${newCorrect + 1}',
      explanation: explanation,
      hint: hint,
      blackboardPages: blackboardPages,
      multipleChoiceGridLayout: true,
    );
  }

  MathProblem _frequencyPolygon() {
    switch (_random.nextInt(5)) {
      case 0:
        return _mc(
          stem: '히스토그램에서 각 계급 직사각형 윗변의 중점을 이은 선을 무엇이라 하는가?',
          options: ['도수분포다각형', '줄기와 잎 그림', '산점도', '상대도수'],
          correctIndex: 0,
          explanation:
              '【뜻】 히스토그램의 각 직사각형 윗변의 중점(가로 위치는 계급값, 세로는 도수)을 잡아 선분으로 이은 그래프를 도수분포다각형이라고 합니다.\n'
              '【적용】 보기 가운데 이 뜻에 맞는 이름은 도수분포다각형입니다. 양 끝에는 도수가 0인 점을 붙여 가로축까지 닫습니다.\n'
              '【확인】 정답은 도수분포다각형입니다.',
          hint: '히스토그램을 선으로 옮긴 그림입니다.',
        );
      case 1:
        return _mc(
          stem: '도수분포다각형을 닫으려고 양 끝에 두는 점의 도수는?',
          options: ['0', '1', '계급의 폭', '전체 도수'],
          correctIndex: 0,
          explanation:
              '【뜻】 도수분포다각형은 히스토그램 직사각형 윗변의 중점을 이은 뒤, '
              '그래프가 가로축에서 시작해 가로축으로 돌아가도록 양 끝을 닫습니다.\n'
              '【적용】 닫을 때 양 끝에 두는 점은 앞뒤 계급의 계급값 자리에 찍고, 그 점의 도수는 0입니다.\n'
              '【확인】 따라서 양 끝 점의 도수는 0입니다.',
          hint: '막대 그래프를 닫힌 선으로 만듭니다.',
        );
      case 2:
        return _mc(
          stem: '도수분포다각형의 가로축에 적는 값은?',
          options: ['계급값', '도수', '상대도수', '잎'],
          correctIndex: 0,
          explanation:
              '【뜻】 계급값은 계급의 양 끝 값을 더해 2로 나눈 한가운데 값입니다. '
              '도수분포다각형의 점은 (계급값, 도수)에 찍습니다.\n'
              '【적용】 따라서 가로축에 적는 값은 계급값이고, 세로축에는 그 계급의 도수를 적습니다.\n'
              '【확인】 정답은 계급값입니다.',
          hint: '계급의 한가운데 값입니다.',
        );
      case 3:
        return _mc(
          stem: '도수분포다각형의 세로축을 상대도수로 바꾸면 무엇이라 하는가?',
          options: ['상대도수 그래프', '줄기와 잎 그림', '산점도', '히스토그램'],
          correctIndex: 0,
          explanation:
              '【뜻】 상대도수는 그 계급의 도수 ÷ 도수의 총합입니다. '
              '도수분포다각형의 세로축만 도수에서 상대도수로 바꾸면 상대도수 그래프가 됩니다.\n'
              '【적용】 가로축은 그대로 계급값이고, 세로만 비율이 되므로 인원이 다른 집단도 모양으로 비교할 수 있습니다.\n'
              '【확인】 정답은 상대도수 그래프입니다.',
          hint: '세로가 비율입니다.',
        );
      default:
        final start = 10 + _random.nextInt(3) * 10;
        final freqs = <int>[];
        while (freqs.length < 4) {
          final next = 1 + _random.nextInt(8);
          if (freqs.contains(next)) continue;
          freqs.add(next);
        }
        var maxI = 0;
        for (var i = 1; i < freqs.length; i++) {
          if (freqs[i] > freqs[maxI]) maxI = i;
        }
        final values = [for (var i = 0; i < 4; i++) start + 5 + i * 10];
        final lines = [for (var i = 0; i < 4; i++) '${values[i]}: ${freqs[i]}'];
        return MathProblem(
          question:
              '도수분포다각형의 계급값과 도수입니다.\n'
              '${lines.join('\n')}\n'
              '도수가 가장 큰 계급값은?',
          answer: '${values[maxI]}',
          explanation:
              '【그래프 읽기】 주어진 수는 도수분포다각형의 점입니다. '
              '가로는 계급값(계급의 한가운데), 세로는 그 계급의 도수입니다.\n'
              '【계산】 각 점의 도수는 ${freqs.join(', ')}이고, 그중 가장 큰 도수는 ${freqs[maxI]}입니다.\n'
              '【확인】 도수가 가장 큰 점의 계급값은 ${values[maxI]}입니다.',
          hint: '세로는 도수, 가로는 계급값입니다.',
        );
    }
  }

  List<int> _sampleData({
    required int length,
    required int min,
    required int max,
  }) {
    return List.generate(length, (_) => min + _random.nextInt(max - min + 1));
  }

  String _fmt(List<int> data) => data.join(', ');

  String _fraction(int numerator, int denominator) {
    final g = _gcd(numerator.abs(), denominator.abs());
    return '${numerator ~/ g}/${denominator ~/ g}';
  }

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a;
  }

  String _decimalOrInt(double value) {
    if (value == value.roundToDouble()) return '${value.round()}';
    // 소수 둘째 자리에서 반올림해 0.5 등 깔끔한 값 유지
    final r1 = (value * 10).roundToDouble() / 10;
    if ((r1 - value).abs() < 1e-9 ||
        (value * 10 - (value * 10).roundToDouble()).abs() < 1e-6) {
      return r1 == r1.roundToDouble() ? '${r1.round()}' : r1.toStringAsFixed(1);
    }
    return value.toStringAsFixed(1);
  }
}

class _VarPack {
  const _VarPack({
    required this.data,
    required this.sum,
    required this.mean,
    required this.deviations,
    required this.sumSquaredDev,
    required this.variance,
    required this.stdDev,
  });

  final List<int> data;
  final int sum;
  final double mean;
  final List<double> deviations;
  final double sumSquaredDev;
  final double variance;
  final double stdDev;
}
