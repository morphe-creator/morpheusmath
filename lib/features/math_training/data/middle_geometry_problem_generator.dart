import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

class MiddleGeometryProblemGenerator {
  MiddleGeometryProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'M-GEO-01' => _generateLineTypes(count),
      'M-GEO-02' => _generateDistance(count),
      'M-GEO-03' => _generateVerticalAngles(count),
      'M-GEO-04' => _generatePointLinePlane(count),
      'M-GEO-05' => _generateParallelAngles(count),
      'M-GEO-06' => _generateCongruence(count),
      _ => const [],
    };
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

  List<MathProblem> _generateLineTypes(int count) {
    final rng = Random(_seed('M-GEO-01') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 40) {
      round++;
      final problem = round.isEven
          ? _lineTypeNumberLine(rng, round)
          : _lineTypeSymbolMc(rng, round);
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem? _lineTypeNumberLine(Random rng, int round) {
    final a = rng.nextInt(9) - 4;
    var b = rng.nextInt(9) - 4;
    while (b == a) {
      b = rng.nextInt(9) - 4;
    }
    final left = min(a, b);
    final right = max(a, b);
    final kind = round % 3;

    late String diagram;
    late String prompt;
    late int answer;
    late String typeName;
    late String reason;

    switch (kind) {
      case 0:
        answer = 1;
        typeName = '선분';
        diagram = 'A●${'═' * (right - left).clamp(1, 6)}●B';
        prompt = '수직선 위 두 점 A($left), B($right)를 양 끝점으로 잇는 선';
        reason = '양 끝점 A, B를 모두 포함하고 그 사이만 이어진 선은 선분 AB입니다.';
      case 1:
        answer = 2;
        typeName = '반직선';
        final start = rng.nextBool() ? left : right;
        final through = start == left ? right : left;
        diagram = start == left
            ? 'A●${'─' * (right - left).clamp(1, 6)}→'
            : '←${'─' * (right - left).clamp(1, 6)}●B';
        prompt = start == left
            ? '점 A($left)에서 B($through)를 지나 한쪽으로 무한히 뻗은 선'
            : '점 B($right)에서 A($through)를 지나 한쪽으로 무한히 뻗은 선';
        reason = '한쪽 끝점에서 시작해 한 방향으로만 뻗은 선은 반직선입니다.';
      default:
        answer = 3;
        typeName = '직선';
        diagram = '←${'─' * 2}●${'─' * (right - left).clamp(1, 4)}●${'─' * 2}→';
        prompt = '점 A($left)와 B($right)를 지나 양쪽으로 무한히 뻗은 선';
        reason = '두 점을 지나 양방향으로 끝없이 뻗은 선은 직선입니다.';
    }

    final question = StringBuffer()
      ..writeln('수직선 위에 점 A($left), B($right)가 있습니다.')
      ..writeln('그림: $diagram')
      ..writeln()
      ..writeln(prompt)
      ..writeln('(답: 1~3)');

    return MathProblem(
      question: question.toString().trim(),
      answer: '$answer',
      explanation: '정답: $answer ($typeName)\n$reason',
    );
  }

  MathProblem? _lineTypeSymbolMc(Random rng, int round) {
    final target = round % 3;
    final labels = ['선분 AB', '반직선 AB', '직선 AB'];
    final correctIdx = rng.nextInt(4) + 1;
    final options = <String>[];

    String optionText(int kind) => switch (kind) {
          0 => 'A●───●B  (A, B가 양 끝점)',
          1 => 'A●───→   (A에서 B방향으로만)',
          2 => '←───●───→  (A, B를 지나 양방향)',
          _ => 'B●←───   (B에서 A방향, 표기는 반직선 BA)',
        };

    final wrongKinds = [0, 1, 2, 3]..remove(target);
    wrongKinds.shuffle(rng);
    var wi = 0;
    for (var i = 1; i <= 4; i++) {
      if (i == correctIdx) {
        options.add('${labels[target]} : ${optionText(target)}');
      } else {
        options.add('${labels[target]} : ${optionText(wrongKinds[wi++])}');
      }
    }

    final stem = StringBuffer()
      ..writeln('다음 중 ${labels[target]}을(를) 올바르게 나타낸 것은?')
      ..writeln('(답: 번호 1~4)\n');
    for (var i = 0; i < 4; i++) {
      stem.writeln('${i + 1}. ${options[i]}');
    }

    return MathProblem(
      question: stem.toString().trim(),
      answer: '$correctIdx',
      explanation:
          '정답: $correctIdx\n${labels[target]}은 ${optionText(target)} 형태로 나타냅니다.',
    );
  }

  List<MathProblem> _generateDistance(int count) {
    final rng = Random(_seed('M-GEO-02') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 40) {
      round++;
      final problem = round.isEven
          ? _distanceEqualSegments(rng, round)
          : round % 4 == 1
              ? _distanceCollinear(rng, round)
              : _distanceRatio(rng, round);
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem? _distanceEqualSegments(Random rng, int round) {
    final x = rng.nextInt(7) + 2;
    final p = rng.nextInt(3) + 2;
    final q = rng.nextInt(6) + 1;
    final r = rng.nextInt(3) + 2;
    final s = p * x + q - r * x;
    if (s <= 0 || s > 20) return null;

    final expr1 = _linearExpr(p, q);
    final expr2 = _linearExpr(r, s);
    final question =
        '선분 AB의 길이는 $expr1, 선분 CD의 길이는 $expr2이다.\n'
        'AB = CD일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '$expr1 = $expr2\n'
          '${p}x + $q = ${r}x + $s\n'
          '${p - r}x = ${s - q}\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  MathProblem? _distanceCollinear(Random rng, int round) {
    final x = rng.nextInt(6) + 2;
    final ab = rng.nextInt(4) + 2;
    final p = rng.nextInt(2) + 2;
    final q = rng.nextInt(5) + 1;
    final r = rng.nextInt(2) + 3;
    final s = ab + p * x + q - r * x;
    if (s <= 0 || s > 18) return null;

    final bc = _linearExpr(p, q);
    final ac = _linearExpr(r, s);
    final question =
        '일직선 위에 점 A, B, C가 순서대로 있다.\n'
        'AB = $ab, BC = $bc, AC = $ac\n'
        'AB + BC = AC일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '$ab + ($bc) = $ac\n'
          '$ab + ${p}x + $q = ${r}x + $s\n'
          '${ab + q} + ${p}x = ${r}x + $s\n'
          '${s - ab - q} = ${r - p}x\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  MathProblem? _distanceRatio(Random rng, int round) {
    final x = rng.nextInt(5) + 2;
    final m = rng.nextInt(3) + 2;
    final n = rng.nextInt(3) + 2;
    final p = m;
    final q = rng.nextInt(4) + 1;
    final r = n;
    final s = (p * x + q) * n ~/ m - r * x;
    if (s <= 0 || s > 16) return null;
    if (n * (p * x + q) != m * (r * x + s)) return null;

    final ab = _linearExpr(p, q);
    final bc = _linearExpr(r, s);
    final question =
        '일직선 위에 점 A, B, C가 순서대로 있다.\n'
        'AB = $ab, BC = $bc, AB : BC = $m : $n\n'
        '위 조건을 만족할 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          'AB : BC = $m : $n\n'
          '($ab) : ($bc) = $m : $n\n'
          '($p x + $q) : (${r}x + $s) = $m : $n\n'
          '$m(${r}x + $s) = $n(${p}x + $q)\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  List<MathProblem> _generateVerticalAngles(int count) {
    final rng = Random(_seed('M-GEO-03') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 40) {
      round++;
      final problem = round.isEven
          ? _verticalAnglePair(rng, round)
          : _linearPair(rng, round);
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem? _verticalAnglePair(Random rng, int round) {
    final x = rng.nextInt(8) + 3;
    final a = rng.nextInt(3) + 2;
    final b = rng.nextInt(20) + 5;
    final c = rng.nextInt(3) + 2;
    final d = a * x + b - c * x;
    if (d < -10 || d > 50) return null;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question =
        '두 직선이 한 점에서 만나 4개의 각이 생겼다.\n'
        '맞꼭지각의 크기가 $e1와 $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '맞꼭지각은 크기가 같다.\n'
          '$e1 = $e2\n'
          '${a}x + $b = ${c}x + $d\n'
          '${a - c}x = ${d - b}\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  MathProblem? _linearPair(Random rng, int round) {
    final x = rng.nextInt(8) + 3;
    final a = rng.nextInt(3) + 2;
    final b = rng.nextInt(20) + 10;
    final c = rng.nextInt(3) + 2;
    final d = 180 - a * x - b - c * x;
    if (d < -20 || d > 60) return null;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question =
        '두 직선이 한 점에서 만나 한 직선 위에 놓인\n'
        '인접한 두 각(평각)의 크기가 $e1와 $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '한 직선 위의 인접한 두 각의 합은 180°이다.\n'
          '$e1 + $e2 = 180°\n'
          '${a}x + $b + ${c}x + $d = 180\n'
          '${a + c}x + ${b + d} = 180\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  List<MathProblem> _generatePointLinePlane(int count) {
    final pool = _pointLinePlanePool();
    final rng = Random(_seed('M-GEO-04') + _random.nextInt(9999));
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count) {
      out.add(shuffled[i % shuffled.length]);
      i++;
    }
    return out;
  }

  List<MathProblem> _pointLinePlanePool() {
    MathProblem mc(
      String question,
      int answer,
      String explanation,
      List<String> options,
    ) {
      final stem = StringBuffer()
        ..writeln(question)
        ..writeln('(답: 번호 1~4)\n');
      for (var i = 0; i < options.length; i++) {
        stem.writeln('${i + 1}. ${options[i]}');
      }
      return MathProblem(
        question: stem.toString().trim(),
        answer: '$answer',
        explanation: explanation,
      );
    }

    return [
      mc(
        '직육면체 ABCD-EFGH에서 모서리 AE와 면 BCGF의 교점은?',
        2,
        '모서리 AE는 꼭짓점 A와 E를 잇고, E는 면 BCGF 위에 있으므로 교점은 E(2번)입니다.',
        ['A', 'E', 'F', '교점 없음'],
      ),
      mc(
        '두 평면 α, β가 한 직선 l에서 만날 때, l을 무엇이라 하는가?',
        2,
        '두 평면이 만나 생기는 공통 부분인 직선을 교선이라 합니다.',
        ['교점', '교선', '평행', '꼭짓점'],
      ),
      mc(
        '공간에서 한 직선 l과 l 위에 있지 않은 한 점 P를 지나는 직선 m과 l의 위치 관계로 '
        '가능한 것은?',
        2,
        'P가 l 위에 있지 않으면 P를 지나 l과 만나는 직선은 정확히 1개입니다.',
        ['만나지 않는다', '한 점에서 만난다', '두 점에서 만난다', '일치한다'],
      ),
      mc(
        '사면체 ABCD에서 두 모서리 AB와 CD의 위치 관계는?',
        3,
        'AB와 CD는 서로 만나지도 않고 평행하지도 않은 꼬인 위치입니다.',
        ['평행', '한 점에서 만남', '꼬인 위치', '일치'],
      ),
      mc(
        '평면 α 위의 두 직선 l, m이 한 점 P에서 만날 때, P를 무엇이라 하는가?',
        1,
        '두 직선이 만나는 점을 교점이라 합니다.',
        ['교점', '교선', '수선', '중점'],
      ),
      mc(
        '직선 l 위에 있지 않은 점 A와 직선 l이 이루는 관계에서, '
        'A에서 l에 내린 수선의 발은?',
        2,
        '점에서 직선에 수직으로 내린 선분의 발을 수선의 발이라 합니다.',
        ['교점', '수선의 발', '중점', '교선'],
      ),
      mc(
        '한 평면 위에서 서로 다른 두 직선 l, m이 만나지 않을 때, l과 m의 관계는?',
        1,
        '같은 평면 위에서 만나지 않는 두 직선은 평행합니다.',
        ['평행', '꼬인 위치', '일치', '수직'],
      ),
      mc(
        '직육면체에서 면 ABCD와 면 EFGH의 관계는?',
        1,
        '윗면과 아랫면은 서로 평행한 두 평면입니다.',
        ['평행', '한 직선에서 만남', '꼬인 위치', '일치'],
      ),
      mc(
        '공간에서 직선 l과 평면 α가 한 점에서 만날 때, 그 점을 무엇이라 하는가?',
        1,
        '직선과 평면이 만나는 점을 교점이라 합니다.',
        ['교점', '교선', '수선의 발', '중점'],
      ),
      mc(
        '삼각기둥 ABC-DEF에서 면 ABC와 모서리 DE의 교점 개수는?',
        1,
        '면 ABC와 모서리 DE는 서로 다른 평면에 있어 교점이 없습니다(0개).',
        ['0개', '1개', '2개', '무한히 많다'],
      ),
    ];
  }

  List<MathProblem> _generateParallelAngles(int count) {
    final rng = Random(_seed('M-GEO-05') + _random.nextInt(9999));
    final used = <String>{};
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count && round < count * 40) {
      round++;
      final problem = switch (round % 3) {
        0 => _correspondingAngles(rng, round),
        1 => _alternateInteriorAngles(rng, round),
        _ => _consecutiveInteriorAngles(rng, round),
      };
      if (problem == null || !used.add(problem.question)) continue;
      out.add(problem);
    }
    return out;
  }

  MathProblem? _correspondingAngles(Random rng, int round) {
    final x = rng.nextInt(8) + 4;
    final a = rng.nextInt(3) + 2;
    final b = rng.nextInt(20) + 5;
    final c = rng.nextInt(3) + 2;
    final d = a * x + b - c * x;
    if (d < -30 || d > 50) return null;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question =
        '평행선 l, m이 직선 t에 의해 잘렸을 때,\n'
        '동위각의 크기가 $e1와 $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '평행선에서 동위각의 크기는 같다.\n'
          '$e1 = $e2\n'
          '${a}x + $b = ${c}x + $d\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  MathProblem? _alternateInteriorAngles(Random rng, int round) {
    final x = rng.nextInt(8) + 4;
    final a = rng.nextInt(3) + 2;
    final b = rng.nextInt(20) + 5;
    final c = rng.nextInt(3) + 2;
    final d = a * x + b - c * x;
    if (d < -30 || d > 50) return null;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question =
        '평행선 l, m이 직선 t에 의해 잘렸을 때,\n'
        '엇각(교차하는 쪽의 안쪽 각)의 크기가 $e1와 $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '평행선에서 엇각의 크기는 같다.\n'
          '$e1 = $e2\n'
          '${a}x + $b = ${c}x + $d\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  MathProblem? _consecutiveInteriorAngles(Random rng, int round) {
    final x = rng.nextInt(8) + 4;
    final a = rng.nextInt(3) + 2;
    final b = rng.nextInt(20) + 10;
    final c = rng.nextInt(3) + 2;
    final d = 180 - a * x - b - c * x;
    if (d < -20 || d > 60) return null;

    final e1 = _angleExpr(a, b);
    final e2 = _angleExpr(c, d);
    final question =
        '평행선 l, m이 직선 t에 의해 잘렸을 때,\n'
        '동측내각(같은 쪽 안쪽 각)의 크기가 $e1와 $e2일 때 x의 값은?';
    return MathProblem(
      question: question,
      answer: '$x',
      explanation:
          '평행선에서 동측내각의 합은 180°이다.\n'
          '$e1 + $e2 = 180°\n'
          '${a}x + $b + ${c}x + $d = 180\n'
          'x = $x',
      symbols: const ['x'],
      answerPrefix: 'x=',
    );
  }

  String _linearExpr(int coef, int constant) {
    if (coef == 1) return constant == 0 ? 'x' : 'x + $constant';
    if (coef == -1) return constant == 0 ? '−x' : '−x + $constant';
    if (constant == 0) return '${coef}x';
    if (constant > 0) return '${coef}x + $constant';
    return '${coef}x − ${constant.abs()}';
  }

  String _angleExpr(int coef, int constant) {
    final core = _linearExpr(coef, constant);
    return '($core)°';
  }

  List<MathProblem> _generateCongruence(int count) {
    final pool = _congruencePool();
    final rng = Random(_seed('M-GEO-06') + _random.nextInt(9999));
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count) {
      out.add(shuffled[i % shuffled.length]);
      i++;
    }
    return out;
  }

  MathProblem _congruenceMc(
    String question,
    int answer,
    String explanation,
    List<String> options,
  ) {
    final stem = StringBuffer()
      ..writeln(question)
      ..writeln('(답: 번호 1~4)\n');
    for (var i = 0; i < options.length; i++) {
      stem.writeln('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '$answer',
      explanation: explanation.trim().replaceAll('**', ''),
    );
  }

  List<MathProblem> _congruencePool() {
    return [
      _congruenceMc(
        'ΔABC에서 AB = 6cm, AC = 8cm, ∠A = 50°이다.\n'
        '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        2,
        '''
【정답: 2번 — SAS 합동】
SAS 합동조건: 두 변의 길이와 그 **끼인각**이 각각 같아야 합니다.
ΔABC에서 ∠A는 AB와 AC 사이에 끼인각입니다.

2번 ΔDEF: DE=6, DF=8, ∠D=50°
→ DE↔AB, DF↔AC, ∠D(AB·AC에 대응하는 끼인각)↔∠A
→ SAS로 합동 ✓

1번: ∠E=50°이지만 ∠E는 DE·EF 사이의 각으로, AB·AC의 끼인각이 아닙니다.
3번: 변의 길이는 같지만 ∠G=50°가 GH·GI의 끼인각이 아닙니다.
4번: ∠J=50°이지만 JK·JL의 끼인각이 아니므로 SAS가 성립하지 않습니다.
''',
        [
          'ΔDEF: DE=6, EF=8, ∠E=50°',
          'ΔDEF: DE=6, DF=8, ∠D=50°',
          'ΔGHI: GH=6, GI=8, ∠H=50°',
          'ΔJKL: JK=6, JL=8, ∠K=50°',
        ],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 5cm, BC = 7cm, ∠B = 40°이다.\n'
        '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        1,
        '''
【정답: 1번 — SAS 합동】
∠B는 AB와 BC 사이에 끼인각입니다.
SAS: AB·BC 두 변 + 끼인각 ∠B가 같으면 합동.

1번 ΔDEF: DE=5, EF=7, ∠E=40°
→ DE↔AB, EF↔BC, ∠E(끼인각)↔∠B ✓

2번: ∠F=40°는 EF·FD 사이의 각(끼인각)이지만, FD↔AC 대응이 맞지 않아
    주어진 AB·BC·∠B 조건과 SAS로 연결되지 않습니다.
3번: GH=5, HI=7, ∠G=40° — ∠G는 GH·GI 사이의 각으로,
    주어진 AB·BC의 끼인각 ∠B(40°)와 위치가 다릅니다.
    두 변과 끼인각이 아닌 각(SSA)만 같으면 삼각형이 **2가지**가 되어 합동이 아닙니다.
4번: 변 길이만 같고 각이 다릅니다.
''',
        [
          'ΔDEF: DE=5, EF=7, ∠E=40°',
          'ΔDEF: DE=5, EF=7, ∠F=40°',
          'ΔGHI: GH=5, HI=7, ∠G=40°',
          'ΔJKL: JK=5, KL=7, ∠L=40°',
        ],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 7cm, AC = 10cm, ∠B = 30°이다.\n'
        '다음 중 ΔABC와 **반드시 합동이라고 할 수 없는** 이유를 가장 잘 설명한 것은?',
        3,
        '''
【정답: 3번 — SSA(끼인각 아님)】
주어진 두 변 AB, AC는 꼭짓점 A에서 만납니다.
그런데 ∠B는 B에서 AB·BC 사이의 각으로, **AB와 AC 사이의 끼인각이 아닙니다.**

두 변(7, 10)과 끼이지 않은 한 각(∠B)만 같다고 해서
합동이라고 단정할 수 없습니다.
같은 조건을 만족하는 삼각형이 **2가지** 그려질 수 있어(SSA),
ΔABC와 크기·모양이 다른 삼각형도 존재할 수 있습니다.

3번이 이 이유를 정확히 설명합니다.
1·2번: SAS처럼 잘못 적용한 설명입니다.
4번: SSS는 세 변이 모두 같을 때만 성립합니다.
''',
        [
          'AB=7, AC=10, ∠B=30°이면 SAS로 합동이다',
          '∠B=30°이면 두 삼각형의 모양이 같다',
          'AB·AC 두 변과 ∠B(끼인각 아님)만 같으면 삼각형이 2가지라 합동이 아니다',
          '세 변의 길이가 같으면 SSS로 합동이다',
        ],
      ),
      _congruenceMc(
        'ΔPQR에서 PQ = 8cm, QR = 6cm, ∠Q = 55°이다.\n'
        '다음 중 ΔPQR와 합동인 삼각형은?',
        4,
        '''
【정답: 4번 — SAS 합동】
∠Q는 PQ와 QR 사이에 끼인각입니다.

4번 ΔSTU: ST=8, TU=6, ∠T=55°
→ ST↔PQ, TU↔QR, ∠T(끼인각)↔∠Q → SAS ✓

1번: ∠R=55° — QR·PR 사이의 각으로 PQ·QR의 끼인각 ∠Q와 다릅니다.
2번: RS=8, ST=6이지만 ∠S=55°는 RS·ST의 끼인각이 아닙니다(RS↔PQ 대응 불일치).
3번: ∠U=55°는 TU·US 사이 각으로, 주어진 두 변 PQ·QR의 끼인각 조건과 맞지 않습니다.
''',
        [
          'ΔRST: RS=6, ST=8, ∠R=55°',
          'ΔRST: RS=8, ST=6, ∠S=55°',
          'ΔSTU: ST=8, TU=6, ∠U=55°',
          'ΔSTU: ST=8, TU=6, ∠T=55°',
        ],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 5cm, BC = 6cm, CA = 7cm이다.\n'
        '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        2,
        '''
【정답: 2번 — SSS 합동】
SSS 합동조건: **세 변의 길이**가 각각 같으면 두 삼각형은 합동입니다.

2번 ΔDEF: DE=5, EF=6, FD=7 → AB↔DE, BC↔EF, CA↔FD ✓

1번: 두 변만 같고 CA=8로 세 번째 변이 다릅니다.
3번: ∠만 추가 — SAS가 아닌 SSS 문제입니다.
4번: JL=8로 CA=7과 세 번째 변이 달라 SSS가 성립하지 않습니다.
''',
        [
          'ΔDEF: DE=5, EF=6, ∠D=60°',
          'ΔDEF: DE=5, EF=6, FD=7',
          'ΔGHI: GH=5, HI=6, ∠G=60°',
          'ΔJKL: JK=5, KL=6, JL=8',
        ],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 9cm, AC = 6cm, ∠A = 45°이다.\n'
        '다음 중 합동조건을 **올바르게** 적용한 것은?',
        1,
        '''
【정답: 1번 — SAS (끼인각 확인)】
∠A는 AB와 AC 사이의 **끼인각**입니다.
AB·AC 두 변 + 끼인각 ∠A가 같으면 SAS로 합동입니다.

1번: DE=9, DF=6, ∠D=45° → DE↔AB, DF↔AC, ∠D(끼인각)↔∠A → SAS ✓

2번: ∠E=45°는 DE·EF 사이의 각으로, AB·AC의 끼인각 ∠A와 다릅니다.
3번: ∠B=45°는 AB·BC 사이의 각이며, AB·AC의 끼인각 ∠A가 아닙니다(SSA 오류).
4번: SSS는 세 변 DE, EF, FD가 모두 대응해야 하는데 EF=6만으로는 부족합니다.
''',
        [
          'DE=9, DF=6, ∠D=45°이면 ΔABC와 SAS로 합동',
          'DE=9, EF=6, ∠E=45°이면 ΔABC와 SAS로 합동',
          'DE=9, DF=6, ∠B=45°이면 ΔABC와 SAS로 합동',
          'DE=9, EF=6, FD=6이면 ΔABC와 SSS로 합동',
        ],
      ),
      _congruenceMc(
        'ΔABC에서 ∠A = 60°, ∠B = 50°, AB = 7cm이다.\n'
        '다음 중 ΔABC와 반드시 합동인 삼각형은?',
        3,
        '''
【정답: 3번 — ASA 합동】
ASA 합동조건: **한 변**과 그 양 끝의 **두 각**이 각각 같으면 합동.

ΔABC: AB=7, ∠A=60°, ∠B=50° (AB 양 끝 각)

3번 ΔGHI: GH=7, ∠G=60°, ∠H=50°
→ AB↔GH, ∠A↔∠G, ∠B↔∠H → ASA ✓

1·2번: SAS처럼 보이지만 ∠C=70° 등 대응 각이 맞지 않습니다.
4번: ∠K=40°로 ∠B=50°와 다릅니다.
''',
        [
          'ΔDEF: DE=7, ∠D=60°, EF=7',
          'ΔDEF: DE=7, ∠E=50°, ∠F=60°',
          'ΔGHI: GH=7, ∠G=60°, ∠H=50°',
          'ΔJKL: JK=7, ∠J=60°, ∠K=40°',
        ],
      ),
      _congruenceMc(
        '다음 중 두 삼각형이 **반드시 합동이라고 할 수 없는** 경우는?',
        2,
        '''
【정답: 2번 — SSA(끼인각 아님)】
AB=DE, AC=DF, ∠B=∠D 조건에서:
- 두 변 AB, AC는 A에서 만나고, ∠B는 B에서 AB·BC 사이의 각입니다.
- ∠B는 **AB와 AC 사이의 끼인각이 아닙니다.**

두 변과 끼이지 않은 한 각만 같을 때(SSA),
같은 조건을 만족하는 삼각형이 **2가지** 그려질 수 있어
반드시 합동이라고 할 수 없습니다.

1번: SSS — 세 변이 모두 같으면 합동 ✓
3번: ASA — 한 변과 양 끝 각이 같으면 합동 ✓
4번: SAS — ∠B는 AB·BC 사이의 **끼인각**이므로 합동 ✓
''',
        [
          'AB=DE, BC=EF, CA=FD (세 변 equal)',
          'AB=DE, AC=DF, ∠B=∠D (두 변 + ∠B는 AB·AC의 끼인각 아님)',
          'AB=DE, ∠A=∠D, ∠B=∠E (한 변 AB·DE + 양 끝 각)',
          'AB=DE, BC=EF, ∠B=∠E (∠B는 AB·BC 사이의 끼인각)',
        ],
      ),
      _congruenceMc(
        '다음 중 SAS 합동조건을 **잘못** 적용한 것은?',
        2,
        '''
【정답: 2번】
SAS: 두 변 + **그 끼인각**이 같아야 합니다.

2번: PQ=4, QR=5, ∠P=50°에서 ∠P는 PQ·PR 사이의 각입니다.
    QR=5와 ∠P=50°는 PQ·QR 사이의 끼인각 ∠Q와 무관합니다.
    PQ·QR의 끼인각은 ∠Q이므로, ∠P=50°로 SAS를 적용할 수 없습니다.

1번: AB=3, AC=4, ∠A=60° — ∠A는 AB·AC의 끼인각 → SAS ✓
3번: DE=6, EF=8, ∠E=70° — ∠E는 DE·EF의 끼인각 → SAS ✓
4번: GH=5, HI=7, ∠H=45° — ∠H는 GH·HI의 끼인각 → SAS ✓
''',
        [
          'AB=3, AC=4, ∠A=60° → ΔABC와 ΔDEF 합동',
          'PQ=4, QR=5, ∠P=50° → ΔPQR와 ΔSTU 합동',
          'DE=6, EF=8, ∠E=70° → ΔDEF와 ΔGHI 합동',
          'GH=5, HI=7, ∠H=45° → ΔGHI와 ΔJKL 합동',
        ],
      ),
      _congruenceMc(
        'ΔABC에서 AB = 8cm, AC = 8cm, ∠A = 70° (이등변삼각형)이다.\n'
        '다음 중 ΔABC와 합동인 삼각형은?',
        1,
        '''
【정답: 1번 — SAS 합동】
AB=AC=8, ∠A=70°(끼인각) → SAS로 합동.

1번 ΔDEF: DE=8, DF=8, ∠D=70°
→ AB↔DE, AC↔DF, ∠A(끼인각)↔∠D ✓

2번: ∠E=70°는 DE·EF 사이의 각 — AB·AC의 끼인각 ∠A와 다릅니다.
3번: GH=8, HI=8이지만 ∠F=70°는 EF·FD 사이의 각으로 대응이 맞지 않습니다.
4번: ∠L=70°는 KL·LJ 사이의 각으로, JK·KL(AB·AC)의 **끼인각이 아닙니다**.
''',
        [
          'ΔDEF: DE=8, DF=8, ∠D=70°',
          'ΔDEF: DE=8, EF=8, ∠E=70°',
          'ΔGHI: GH=8, HI=8, ∠F=70°',
          'ΔJKL: JK=8, KL=8, ∠L=70°',
        ],
      ),
    ];
  }
}
