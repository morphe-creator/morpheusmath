import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 삼각함수 줄기 표시 Lv1–10 문항.
class HighTrigBanks {
  HighTrigBanks._();

  static const handledIds = {
    'H-GEO-01',
    'H-GEO-61',
    'H-GEO-62',
    'H-GEO-63',
    'H-GEO-64',
    'H-GEO-65',
    'H-GEO-02',
    'H-GEO-03',
    'H-GEO-04',
    'H-GEO-05',
  };

  static bool handles(String levelId) => handledIds.contains(levelId);

  static List<MathProblem> generate(String levelId, int count, Random random) {
    final seed = levelId.codeUnits.fold(0, (a, b) => a + b);
    final rng = Random(seed + random.nextInt(9999));
    final makers = _makers(levelId);
    if (makers.isEmpty) return const [];
    final used = <String>{};
    final out = <MathProblem>[];
    var i = 0;
    while (out.length < count && i < count * 90) {
      final p = makers[i % makers.length](rng, i);
      i++;
      if (p == null || !used.add(p.question)) continue;
      out.add(p);
    }
    var extra = 0;
    while (out.length < count && extra < count * 20) {
      final p = _seededFallback(levelId, rng, i + extra);
      extra++;
      if (p == null || !used.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  /// 고정 예시 풀이가 모두 소진되어도 요청 문항 수를 채우는 보강 풀.
  /// 매개변수는 시드에서 뽑아 같은 시드에서는 재현되고, 다른 시드에서는
  /// 다른 문항 집합이 나오도록 한다.
  static MathProblem? _seededFallback(String id, Random rng, int index) {
    switch (id) {
      case 'H-GEO-62':
        var deg = rng.nextInt(1441) - 720;
        if (deg % 360 == 0) deg += 15;
        final q = _quad(_std(deg));
        return _mc(
          stem: '${_sg(deg)}°의 위치를 골라.',
          correct: _qLab(q),
          distractors: [1, 2, 3, 4].where((v) => v != q).take(3).map(_qLab).toList(),
          expl: '${_sg(deg)}°를 대표각으로 줄이면 ${_std(deg)}°이고 ${_qLab(q)}야.',
          extras: _ga(mode: 'quadrant', caption: _qLab(q), deg: _std(deg), q: q),
        );
      case 'H-GEO-63':
        final q = 1 + rng.nextInt(4);
        final half = rng.nextBool();
        final answer = half
            ? (q == 1 || q == 3 ? '제1사분면·제3사분면' : '제2사분면·제4사분면')
            : (q == 1 || q == 2 ? '제1사분면·제2사분면' : '제3사분면·제4사분면');
        return _mc(
          stem: 'α가 ${_qLab(q)}일 때 ${half ? 'α/2' : '2α'}가 있을 수 있는 사분면은?',
          correct: answer,
          distractors: const [
            '제1사분면·제2사분면',
            '제2사분면·제3사분면',
            '제3사분면·제4사분면',
          ],
          expl: '일반각의 한 바퀴를 함께 고려하면 두 후보가 나와.',
        );
      case 'H-GEO-64':
        var deg = rng.nextInt(1441) - 720;
        if (deg % 360 == 0) deg += 15;
        return _fill(
          q: '${_sg(deg)}°와 동경이 같고 0°≤θ<360°인 θ는?',
          a: '${_std(deg)}',
          expl: '${_sg(deg)}°에 360°의 배수를 더해 대표각을 구해.',
        );
      case 'H-GEO-65':
        final n = 2 + rng.nextInt(9);
        final count = n - 1;
        return _fill(
          q: '0°≤θ<360°에서 θ와 ${n}θ의 동경이 같을 때 θ의 개수는?',
          a: '$count',
          expl: '(n−1)θ=360°·k이므로 가능한 k의 개수가 ${count}개야.',
        );
      case 'H-GEO-04':
        final angle = [30, 45, 60, 90][rng.nextInt(4)];
        final side = 2 + rng.nextInt(9);
        return _mc(
          stem: '△ABC에서 A=${angle}°, 대변 a=$side일 때 a/sin A의 값은?',
          correct: '2R',
          distractors: const ['R', '2r', 'πR'],
          expl: '사인법칙 a/sin A=2R에 대입해.',
          extras: _tri('사인법칙'),
        );
      case 'H-GEO-05':
        final a = 2 + rng.nextInt(7);
        final b = 2 + rng.nextInt(7);
        return _mc(
          stem: 'a=$a, b=$b, C=60°일 때 코사인법칙에 넣을 식은?',
          correct: 'c²=$a²+$b²−${a * b}',
          distractors: ['c²=$a²+$b²', 'c²=$a²−$b²', 'c²=${a + b}²'],
          expl: 'cos 60°=1/2이므로 2ab cos 60°=ab야.',
          extras: _tri('코사인법칙'),
        );
    }
    return null;
  }

  static List<MathProblem? Function(Random, int)> _makers(String id) {
    return switch (id) {
      'H-GEO-01' => [_d01ToRad, _d01ToDeg, _d01Table, _d01Def],
      'H-GEO-61' => [_d61Alpha, _d61N, _d61Co, _d61Reverse],
      'H-GEO-62' => [_d62Q, _d62Pick, _d62Axis, _d62Reverse],
      'H-GEO-63' => [_d63Half, _d63Double, _d63Concrete, _d63Reverse],
      'H-GEO-64' => [_d64Co, _d64Std, _d64Neg, _d64Opp],
      'H-GEO-65' => [_d65Co, _d65Line, _d65Find, _d65Count],
      'H-GEO-02' => [_d02Len, _d02Rev, _d02Area, _d02Deg],
      'H-GEO-03' => [_d03Area, _d03Rev, _d03Iso, _d03Form],
      'H-GEO-04' => [_d04Side, _d04R, _d04Form, _d04Pair],
      'H-GEO-05' => [_d05Side, _d05Cos, _d05Right, _d05Obtuse],
      _ => const [],
    };
  }

  static MathProblem _fill({
    required String q,
    required String a,
    required String expl,
    GeometryDiagramExtras? extras,
  }) =>
      MathProblem(
        question: q,
        answer: a,
        explanation: expl,
        horizontalLayout: true,
        geometryExtras: extras,
      );

  static MathProblem _mc({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String expl,
    GeometryDiagramExtras? extras,
  }) {
    final seen = <String>{correct};
    final opts = <String>[correct];
    for (final d in distractors) {
      if (seen.add(d)) opts.add(d);
      if (opts.length == 4) break;
    }
    var n = 1;
    while (opts.length < 4) {
      if (seen.add('$n')) opts.add('$n');
      n++;
    }
    opts.shuffle(Random(correct.hashCode ^ stem.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final buf = StringBuffer(stem);
    for (var i = 0; i < opts.length; i++) {
      buf.writeln();
      buf.write('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString(),
      answer: '$idx',
      explanation: expl,
      geometryExtras: extras,
    );
  }

  static GeometryDiagramExtras _ga({
    required String mode,
    required String caption,
    required num deg,
    num? deg2,
    int? q,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.generalAngle,
      labels: [mode, caption, '$deg'],
      markedSides: [
        deg2 == null ? '' : '$deg2',
        q == null ? '' : '$q',
      ],
      role: GeometryDiagramRole.essential,
    );
  }

  static int _std(int t) {
    var a = t % 360;
    if (a < 0) a += 360;
    return a;
  }

  static int _quad(int a) {
    if (a == 0 || a == 90 || a == 180 || a == 270) return 0;
    if (a < 90) return 1;
    if (a < 180) return 2;
    if (a < 270) return 3;
    return 4;
  }

  static String _qLab(int q) => q == 0 ? '축' : '제${q}사분면';

  static const _degRad = <(int, String)>[
    (30, 'π/6'),
    (45, 'π/4'),
    (60, 'π/3'),
    (90, 'π/2'),
    (120, '2π/3'),
    (135, '3π/4'),
    (150, '5π/6'),
    (180, 'π'),
    (210, '7π/6'),
    (225, '5π/4'),
    (240, '4π/3'),
    (270, '3π/2'),
    (300, '5π/3'),
    (330, '11π/6'),
    (360, '2π'),
    (15, 'π/12'),
    (75, '5π/12'),
    (0, '0'),
  ];

  static MathProblem? _d01ToRad(Random rng, int i) {
    final (deg, rad) = _degRad[rng.nextInt(_degRad.length)];
    if (deg == 0) return null;
    final bad = _degRad.map((e) => e.$2).where((s) => s != rad).take(6).toList()
      ..shuffle(rng);
    return _mc(
      stem: '$deg° 를 라디안으로 나타내면?',
      correct: rad,
      distractors: bad.take(3).toList(),
      expl: '$deg° = $deg×π/180 = $rad.',
      extras: _ga(mode: 'quadrant', caption: '$deg° = $rad', deg: deg),
    );
  }

  static MathProblem? _d01ToDeg(Random rng, int i) {
    final (deg, rad) = _degRad[rng.nextInt(_degRad.length)];
    if (deg == 0) return null;
    return _fill(
      q: '$rad rad 을 도로 나타내면? (도 기호 없이 숫자만)',
      a: '$deg',
      expl: '$rad ×180/π = $deg.',
      extras: _ga(mode: 'quadrant', caption: '$rad = $deg°', deg: deg),
    );
  }

  static MathProblem? _d01Table(Random rng, int i) {
    final pack = <(String, String, List<String>)>[
      ('90°', 'π/2', ['π', 'π/3', 'π/4']),
      ('60°', 'π/3', ['π/2', 'π/6', '2π/3']),
      ('30°', 'π/6', ['π/3', 'π/4', 'π/2']),
      ('180°', 'π', ['2π', 'π/2', '3π/2']),
      ('360°', '2π', ['π', '3π', '4π']),
    ];
    final (deg, rad, bad) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '반 바퀴가 π일 때 $deg 는?',
      correct: rad,
      distractors: bad,
      expl: '180°=π를 나누면 $deg=$rad.',
    );
  }

  static MathProblem? _d01Def(Random rng, int i) {
    if (rng.nextBool()) {
      return _fill(
        q: '호의 길이가 반지름과 같을 때 중심각은 몇 rad인가?',
        a: '1',
        expl: '1 rad의 정의: l=r.',
        extras: _ga(mode: 'coterminal', caption: '1 rad', deg: 57),
      );
    }
    return _fill(
      q: '한 바퀴의 라디안 값은? (π 없이 계수만, 2π이면 2)',
      a: '2',
      expl: '둘레 2πr / r = 2π. 계수 2.',
    );
  }

  static MathProblem? _d61Alpha(Random rng, int i) {
    final t = [
      660, 750, 420, 900, -150, -300, -870, 540, 210, 1350, -450, 480, 1000, -1000, 1080, -720,
    ][rng.nextInt(16)];
    final a = _std(t);
    return _fill(
      q: '$t° = 360°·n + α (0°≤α<360°) 일 때 α는? (도 기호 없이)',
      a: '$a',
      expl: '$t = 360n + $a → α=$a.',
      extras: _ga(mode: 'coterminal', caption: '$t° → α=$a°', deg: a, deg2: t),
    );
  }

  static MathProblem? _d61N(Random rng, int i) {
    final t = [660, 750, 420, 900, -150, -300, 540, 1080, -450, 480][rng.nextInt(10)];
    final a = _std(t);
    final n = (t - a) ~/ 360;
    return _fill(
      q: '$t° = 360°·n + α (0°≤α<360°) 일 때 n은?',
      a: '$n',
      expl: '$t = 360×($n) + $a.',
    );
  }

  static MathProblem? _d61Co(Random rng, int i) {
    final pairs = <(int, int)>[
      (60, 420),
      (60, -300),
      (120, -240),
      (300, 660),
      (210, -150),
      (45, 405),
      (180, -180),
    ];
    final (a, b) = pairs[rng.nextInt(pairs.length)];
    return _mc(
      stem: '다음 중 $a° 와 동경이 같은 각은?',
      correct: '$b°',
      distractors: ['${_std(a + 90)}°', '${_std(a + 180)}°', '${a + 30}°'],
      expl: '차 ${b - a} = 360n. 대표각 ${_std(a)}°.',
      extras: _ga(mode: 'coterminal', caption: '동경 일치', deg: _std(a), deg2: b),
    );
  }

  static MathProblem? _d61Reverse(Random rng, int i) {
    final a = [30, 60, 120, 210, 300, 150][rng.nextInt(6)];
    final n = [-2, -1, 1, 2][rng.nextInt(4)];
    final t = 360 * n + a;
    return _fill(
      q: 'α=$a°, n=$n 일 때 θ=360°·n+α 의 값은? (도 기호 없이)',
      a: '$t',
      expl: 'θ=360×($n)+$a=$t.',
    );
  }

  static MathProblem? _d62Q(Random rng, int i) {
    final t = [
      30, 120, 200, 300, 450, 750, -150, -30, -450, 1440, 90, 180, 270, -90, 810, 15, 95, 185, 275, -200,
    ][rng.nextInt(20)];
    final a = _std(t);
    final q = _quad(a);
    return _mc(
      stem: '$t° 는 어느 위치인가? (축 위이면 축)',
      correct: _qLab(q),
      distractors: [1, 2, 3, 4].map(_qLab).followedBy(const ['축'])
          .where((s) => s != _qLab(q)).take(3).toList(),
      expl: '$t → α=$a° → ${_qLab(q)}.',
      extras: _ga(
        mode: 'quadrant',
        caption: '$t° → ${_qLab(q)}',
        deg: a,
        q: q == 0 ? null : q,
      ),
    );
  }

  static MathProblem? _d62Pick(Random rng, int i) {
    final pack = <(int, String, List<String>, int)>[
      (2, '150°', ['30°', '200°', '90°'], 150),
      (3, '−150°', ['−30°', '120°', '−90°'], 210),
      (1, '30°', ['120°', '200°', '0°'], 30),
      (4, '300°', ['210°', '90°', '45°'], 300),
    ];
    final (q, ans, bad, deg) = pack[rng.nextInt(pack.length)];
    final lab = _qLab(q);
    return _mc(
      stem: '다음 중 $lab 의 각은?',
      correct: ans,
      distractors: bad,
      expl: '$ans → $lab.',
      extras: _ga(mode: 'quadrant', caption: lab, deg: deg, q: q),
    );
  }

  static MathProblem? _d62Axis(Random rng, int i) {
    return _mc(
      stem: '다음 중 축 위의 각은?',
      correct: '−450°',
      distractors: const ['−30°', '100°', '200°'],
      expl: '−450=360×(−2)+270 → −y축.',
      extras: _ga(mode: 'quadrant', caption: '축', deg: 270),
    );
  }

  static MathProblem? _d62Reverse(Random rng, int i) {
    final a = [40, 130, 200, 310][rng.nextInt(4)];
    final q = _quad(a);
    return _fill(
      q: '$a° 의 사분면 번호는? (축이면 0)',
      a: '$q',
      expl: '$a° → ${_qLab(q)}. (축은 0)',
      extras: _ga(mode: 'quadrant', caption: _qLab(q), deg: a, q: q),
    );
  }

  static MathProblem? _d63Half(Random rng, int i) {
    final pack = <(int, String, List<String>)>[
      (2, '제1사분면·제3사분면', ['제2사분면', '제1사분면', '제2사분면·제4사분면']),
      (3, '제2사분면·제4사분면', ['제1사분면·제3사분면', '제3사분면', '제4사분면']),
      (1, '제1사분면·제3사분면', ['제1사분면', '제2사분면·제4사분면', '제1사분면·제2사분면']),
      (4, '제2사분면·제4사분면', ['제1사분면·제3사분면', '제4사분면', '제3사분면·제4사분면']),
    ];
    final (q, ans, bad) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: 'α가 ${_qLab(q)}일 때 α/2가 있을 수 있는 사분면은?',
      correct: ans,
      distractors: bad,
      expl: 'k 짝·홀에 따라 두 칸.',
      extras: _ga(mode: 'quadrant', caption: 'α∈${_qLab(q)} → α/2', deg: q * 60 + 30, q: q),
    );
  }

  static MathProblem? _d63Double(Random rng, int i) {
    final pack = <(int, String, List<String>)>[
      (2, '제3사분면·제4사분면', ['제1사분면·제2사분면', '제1사분면', '제2사분면·제3사분면']),
      (3, '제1사분면·제2사분면', ['제3사분면·제4사분면', '제2사분면·제3사분면', '제1사분면·제4사분면']),
      (1, '제1사분면·제2사분면', ['제3사분면·제4사분면', '제1사분면', '제2사분면·제4사분면']),
      (4, '제3사분면·제4사분면', ['제1사분면·제2사분면', '제4사분면', '제1사분면·제4사분면']),
    ];
    final (q, ans, bad) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: 'α가 ${_qLab(q)}일 때 2α가 있을 수 있는 사분면은?',
      correct: ans,
      distractors: bad,
      expl: '2β 구간을 360으로 줄여.',
      extras: _ga(mode: 'quadrant', caption: '2α, α∈${_qLab(q)}', deg: q * 50 + 20, q: q),
    );
  }

  static MathProblem? _d63Concrete(Random rng, int i) {
    final pack = <(int, int)>[
      (120, 1),
      (60, 1),
      (40, 1),
      (80, 1),
      (210, 2),
      (100, 2),
      (140, 2),
      (300, 2),
      (190, 3),
      (250, 3),
      (280, 4),
      (350, 4),
      (45, 1),
      (135, 2),
    ];
    final (deg, q) = pack[rng.nextInt(pack.length)];
    final half = deg ~/ 2;
    final hq = _quad(_std(half));
    return _fill(
      q: '$deg° 를 반으로 나눈 각(대표 0~360)의 사분면 번호는? (축이면 0)',
      a: '$hq',
      expl: '$deg/2=$half → ${_qLab(hq)}.',
      extras: _ga(mode: 'quadrant', caption: '$deg°/2', deg: half, q: hq == 0 ? null : hq),
    );
  }

  static MathProblem? _d63Reverse(Random rng, int i) {
    final pack = <(String, String, List<String>, String)>[
      ('α/2가 제1·제3사분면', '제1사분면·제2사분면', ['제3사분면·제4사분면', '제2사분면만', '제1사분면만'], '제1·제2사분면 → α/2는 제1·제3사분면이야.'),
      ('α/2가 제2·제4사분면', '제3사분면·제4사분면', ['제1사분면·제2사분면', '제4사분면만', '제3사분면만'], '제3·제4사분면 → α/2는 제2·제4사분면이야.'),
      ('2α가 제3·제4사분면', '제2사분면·제4사분면', ['제1사분면·제2사분면', '제3사분면만', '제1사분면·제3사분면'], '제2·제4사분면 → 2α는 제3·제4사분면이야.'),
      ('2α가 제1·제2사분면', '제1사분면·제3사분면', ['제2사분면·제4사분면', '제1사분면만', '제3사분면·제4사분면'], '제1·제3사분면 → 2α는 제1·제2사분면이야.'),
    ];
    final (cond, ans, bad, expl) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '$cond 에 있을 수 있을 때, α가 있을 수 있는 사분면은?',
      correct: ans,
      distractors: bad,
      expl: expl,
    );
  }

  static MathProblem? _d64Co(Random rng, int i) {
    final pairs = <(int, int)>[
      (120, -240),
      (60, 420),
      (300, -60),
      (210, -150),
      (45, 405),
    ];
    final (a, b) = pairs[rng.nextInt(pairs.length)];
    return _mc(
      stem: '다음 중 $a°와 동경이 같은 각은?',
      correct: '${_sg(b)}°',
      distractors: ['${a + 90}°', '${a + 180}°', '${_sg(-a)}°'],
      expl: '차: ${_sg(b)} − $a = ${_sg(b - a)} → 360°의 배수 → 동경이 같아.',
      extras: _ga(mode: 'find', caption: '동격', deg: _std(a), deg2: b),
    );
  }

  static MathProblem? _d64Std(Random rng, int i) {
    final t = [-150, -300, -45, -210, 400, 500, 700, -500, 1000][rng.nextInt(9)];
    final a = _std(t);
    return _fill(
      q: '${_sg(t)}°와 동경이 같고 0°≤θ<360°인 θ는? (도 기호 없이)',
      a: '$a',
      expl: '${_sg(t)} + 360·n 을 0 이상 360 미만으로 맞춰 → α = $a.',
      extras: _ga(mode: 'find', caption: '$t° → $a°', deg: a, deg2: t),
    );
  }

  static MathProblem? _d64Neg(Random rng, int i) {
    final t = [60, 120, 200, 300, 45, 150, 240, 330][rng.nextInt(8)];
    final neg = t - 360;
    return _fill(
      q: '$t°와 동경이 같은 각 중, 절댓값이 가장 작은 음의 각은? (도 기호 없이)',
      a: '$neg',
      expl: '$t − 360 = ${_sg(neg)}',
      extras: _ga(mode: 'find', caption: '최소 |음각|', deg: t, deg2: neg),
    );
  }

  static MathProblem? _d64Opp(Random rng, int i) {
    final pack = <(int, String, List<String>, int)>[
      (60, '240°', ['120°', '−60°', '300°'], 240),
      (120, '−60°', ['60°', '30°', '240°'], -60),
    ];
    final (base, ans, bad, d2) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '다음 중 $base°와 동경이 반대 방향인 각은?',
      correct: ans,
      distractors: bad,
      expl: '차 = 180+360n.',
      extras: _ga(mode: 'dual', caption: '반대', deg: base, deg2: d2),
    );
  }

  /// 음수는 유니코드 마이너스로 표기한다.
  static String _sg(int v) => v < 0 ? '−${-v}' : '$v';

  /// 1θ 대신 θ로 쓴다.
  static String _nTh(int c) => c == 1 ? 'θ' : '${c}θ';

  static String _thetaPi(int a, int b) {
    final g = a.gcd(b);
    final na = a ~/ g;
    final nb = b ~/ g;
    if (nb == 1) return na == 1 ? 'π' : '$naπ';
    if (na == 1) return 'π/$nb';
    return '$naπ/$nb';
  }

  static String _piFrac(int num, int den) {
    if (num == 0) return '0';
    var n = num;
    var d = den;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = n.abs().gcd(d);
    n ~/= g;
    d ~/= g;
    if (d == 1) {
      if (n == 1) return 'π';
      if (n == -1) return '−π';
      return '$nπ';
    }
    if (n == 1) return 'π/$d';
    if (n == -1) return '−π/$d';
    return '$nπ/$d';
  }

  static GeometryDiagramExtras _sector(String cap) => GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryCircle,
        labels: ['sector', cap],
        role: GeometryDiagramRole.essential,
      );

  static GeometryDiagramExtras _tri(String cap) => GeometryDiagramExtras(
        kind: GeometryDiagramKind.elementaryTriangleArea,
        labels: ['area', cap],
        role: GeometryDiagramRole.essential,
      );

  static MathProblem? _d65Co(Random rng, int i) {
    final n = 2 + rng.nextInt(7);
    return _mc(
      stem: 'θ와 ${n}θ의 동경이 같을 때 성립하는 식은? (k는 정수)',
      correct: '${_nTh(n - 1)} = 360°·k',
      distractors: [
        '${_nTh(n - 1)} = 180°·k',
        '${_nTh(n + 1)} = 360°·k',
        '${_nTh(n)} = 360°·k',
      ],
      expl: '${n}θ = θ + 360°·k → ${_nTh(n - 1)} = 360°·k.',
      extras: _ga(mode: 'coterminal', caption: 'θ≡${n}θ', deg: 120, deg2: 120 * n),
    );
  }

  static MathProblem? _d65Line(Random rng, int i) {
    final n = 2 + rng.nextInt(6);
    return _mc(
      stem: 'θ와 ${n}θ의 동경이 같은 직선 위에 있을 때 성립하는 식은? (m은 정수)',
      correct: '${_nTh(n - 1)} = 180°·m',
      distractors: [
        '${_nTh(n - 1)} = 360°·m',
        '${_nTh(n + 1)} = 180°·m',
        '${_nTh(n)} = θ + 90°·m',
      ],
      expl: '${n}θ = θ + 180°·m → ${_nTh(n - 1)} = 180°·m.',
      extras: _ga(mode: 'dual', caption: '같은 직선', deg: 90, deg2: 270),
    );
  }

  static MathProblem? _d65Find(Random rng, int i) {
    final pack = <(String, String, List<String>, String, int)>[
      (
        '0° ≤ θ < 360° 이고 θ 와 2θ 의 동경이 같을 때 θ 는?',
        '0°',
        ['180°', '90°', '120°'],
        'θ=360k → k=0 → 0°.',
        0,
      ),
      (
        '0° ≤ θ < 360° 이고 θ 와 3θ 의 동경이 같을 때 θ 를 모두 고르면?',
        '0°, 180°',
        ['0° 만', '90°, 270°', '0°, 120°, 240°'],
        'θ=180k (k=0,1).',
        180,
      ),
      (
        '0° ≤ θ < 360° 이고 θ 와 4θ 의 동경이 같을 때 θ 는?',
        '0°, 120°, 240°',
        ['0°, 180°', '0°, 90°, 180°', '60°, 180°, 300°'],
        'θ=120k (k=0,1,2).',
        120,
      ),
      (
        'x축 대칭: nθ = −θ + 360°·k 를 정리하면?',
        '(n+1)θ = 360°·k',
        ['(n−1)θ = 360°·k', '(n+1)θ = 180°·k', 'nθ = 360°·k'],
        'nθ+θ=360k.',
        60,
      ),
      (
        '0° ≤ θ < 360° 이고 θ 와 2θ 가 같은 직선 위에 있을 때 θ 는?',
        '0°, 180°',
        ['0° 만', '90°, 270°', '120°, 240°'],
        'θ=180m (m=0,1).',
        180,
      ),
      (
        '0° ≤ θ < 360°, θ 와 3θ 가 같은 직선 위일 때 θ 를 모두 고르면?',
        '0°, 90°, 180°, 270°',
        ['0°, 180°', '0°, 120°, 240°', '90°, 270°'],
        'θ=90m (m=0,1,2,3).',
        90,
      ),
      (
        '0° ≤ θ < 360° 이고 θ 와 4θ 가 같은 직선 위에 있을 때 θ 의 개수는?',
        '6',
        ['3', '4', '8'],
        '3θ=180m → θ=60m (m=0..5) → 6.',
        60,
      ),
    ];
    final (stem, ans, bad, expl, deg) = pack[i % pack.length];
    return _mc(
      stem: stem,
      correct: ans,
      distractors: bad,
      expl: expl,
      extras: _ga(mode: 'coterminal', caption: ans, deg: deg),
    );
  }

  static MathProblem? _d65Count(Random rng, int i) {
    final pack = <(int, int, String)>[
      (2, 1, 'θ=360k → k=0'),
      (3, 2, 'θ=180k, k=0,1'),
      (4, 3, 'θ=120k, k=0,1,2'),
      (5, 4, 'θ=90k, k=0..3'),
      (6, 5, 'θ=72k, k=0..4'),
      (7, 6, 'θ=60k, k=0..5'),
      (8, 7, 'θ=360k/7, k=0..6'),
      (9, 8, 'θ=45k, k=0..7'),
    ];
    final (n, cnt, why) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '0° ≤ θ < 360° 이고 θ 와 ${n}θ 의 동경이 같을 때 θ 의 개수는?',
      a: '$cnt',
      expl: '(n−1)θ=360k → $why → $cnt개.',
      extras: _ga(mode: 'coterminal', caption: 'θ≡${n}θ · $cnt개', deg: 360 ~/ (n - 1)),
    );
  }

  static MathProblem? _d02Len(Random rng, int i) {
    final r = [3, 4, 5, 6, 8, 10, 12][rng.nextInt(7)];
    final (a, b) = [(1, 3), (1, 2), (2, 3), (1, 4), (1, 6), (5, 6)][rng.nextInt(6)];
    final th = _thetaPi(a, b);
    final ans = _piFrac(r * a, b);
    return _mc(
      stem: '반지름의 길이가 $r 인 부채꼴의 중심각이 $th 일 때, 호의 길이는?',
      correct: ans,
      distractors: [
        _piFrac(r * a, b + 1),
        _piFrac(r * a * 2, b),
        _piFrac((r + 1) * a, b),
      ],
      expl: 'l=rθ=$r×$th=$ans.',
      extras: _sector('l=$ans'),
    );
  }

  static MathProblem? _d02Rev(Random rng, int i) {
    final r = [4, 5, 6, 8, 10, 12][rng.nextInt(6)];
    final (a, b) = [(1, 3), (1, 2), (2, 3), (1, 4), (5, 6)][rng.nextInt(5)];
    final lStr = _piFrac(r * a, b);
    final ans = _thetaPi(a, b);
    return _mc(
      stem: '반지름 $r, 호의 길이 $lStr 인 부채꼴의 중심각은?',
      correct: ans,
      distractors: [_thetaPi(a + 1, b), _thetaPi(a, b * 2), '2π'],
      expl: 'θ=l/r=($lStr)/$r=$ans.',
      extras: _sector('θ=$ans'),
    );
  }

  static MathProblem? _d02Area(Random rng, int i) {
    final r = [2, 3, 4, 5, 6, 8][rng.nextInt(6)];
    final (a, b) = [(1, 3), (1, 2), (2, 3), (1, 4), (1, 6)][rng.nextInt(5)];
    final th = _thetaPi(a, b);
    final ans = _piFrac(r * r * a, 2 * b);
    return _mc(
      stem: '반지름 $r, 중심각 $th 인 부채꼴의 넓이는?',
      correct: ans,
      distractors: [
        _piFrac(r * r * a, b),
        _piFrac(r * a, 2 * b),
        _piFrac(r * r * a, 4 * b),
      ],
      expl: 'S=1/2 r² θ=1/2·${r * r}·$th=$ans.',
      extras: _sector('S=$ans'),
    );
  }

  static MathProblem? _d02Deg(Random rng, int i) {
    const map = <int, (int, int)>{
      30: (1, 6),
      60: (1, 3),
      90: (1, 2),
      120: (2, 3),
      45: (1, 4),
    };
    final deg = map.keys.elementAt(rng.nextInt(map.length));
    final (a, b) = map[deg]!;
    final r = [4, 6, 8, 12][rng.nextInt(4)];
    final th = _thetaPi(a, b);
    if (rng.nextBool()) {
      final ans = _piFrac(r * a, b);
      return _mc(
        stem: '반지름 $r, 중심각 $deg° 인 부채꼴의 호의 길이는?',
        correct: ans,
        distractors: [_piFrac(r * a, 2 * b), '${r * deg}', _piFrac(2 * r * a, b)],
        expl: '$deg°=$th, l=$r×$th=$ans.',
        extras: _sector('l=$ans'),
      );
    }
    final ans = _piFrac(r * r * a, 2 * b);
    return _mc(
      stem: '반지름 $r, 중심각 $deg° 인 부채꼴의 넓이는?',
      correct: ans,
      distractors: [_piFrac(r * r * a, b), _piFrac(r * a, 2 * b), '${r * deg}'],
      expl: '$deg°=$th, S=1/2·${r * r}·$th=$ans.',
      extras: _sector('S=$ans'),
    );
  }

  static MathProblem? _d03Area(Random rng, int i) {
    final pack = <(int, int, int, String, String)>[
      (6, 8, 30, '1/2', '12'),
      (4, 6, 30, '1/2', '6'),
      (5, 8, 30, '1/2', '10'),
      (6, 6, 30, '1/2', '9'),
      (3, 8, 90, '1', '12'),
      (5, 12, 90, '1', '30'),
      (4, 4, 90, '1', '8'),
      (6, 8, 90, '1', '24'),
      (10, 10, 30, '1/2', '25'),
      (8, 10, 30, '1/2', '20'),
      (4, 10, 30, '1/2', '10'),
      (2, 8, 90, '1', '8'),
      (8, 8, 30, '1/2', '16'),
      (3, 4, 90, '1', '6'),
      (6, 10, 90, '1', '30'),
    ];
    final (a, b, deg, sinV, ans) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '두 변의 길이가 $a, $b 이고 그 끼인각이 $deg° 인 삼각형의 넓이는?',
      a: ans,
      expl: 'S=1/2·$a·$b·sin$deg°=1/2·$a·$b·$sinV=$ans.',
      extras: _tri('1/2 ab sinC'),
    );
  }

  static MathProblem? _d03Rev(Random rng, int i) {
    final pack = <(int, int, int, String)>[
      (12, 6, 30, '8'),
      (6, 4, 30, '6'),
      (10, 5, 30, '8'),
      (24, 6, 90, '8'),
      (8, 8, 30, '4'),
      (16, 8, 30, '8'),
      (9, 6, 30, '6'),
      (20, 8, 30, '10'),
    ];
    final (s, a, deg, b) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '넓이 $s, 한 변 $a, 끼인각 $deg° 일 때 다른 한 변의 길이는?',
      a: b,
      expl: '$s=1/2·$a·b·sin$deg° → b=$b.',
      extras: _tri('1/2 ab sinC'),
    );
  }

  static MathProblem? _d03Iso(Random rng, int i) {
    final pack = <(int, int, String, String)>[
      (5, 120, '√3/2', '25√3/4'),
      (4, 120, '√3/2', '4√3'),
      (6, 60, '√3/2', '9√3'),
      (2, 60, '√3/2', '√3'),
      (8, 60, '√3/2', '16√3'),
      (10, 120, '√3/2', '25√3'),
      (3, 120, '√3/2', '9√3/4'),
    ];
    final (r, deg, sinV, ans) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '두 변의 길이가 모두 $r 이고 끼인각이 $deg° 인 이등변삼각형의 넓이는?',
      correct: ans,
      distractors: ['${r * r}', '1/2·$r·$r', '$r√3'],
      expl: 'S=1/2 r² sin$deg°=1/2·${r * r}·$sinV=$ans.',
      extras: _tri('이등변'),
    );
  }

  static MathProblem? _d03Form(Random rng, int i) {
    return _mc(
      stem: '두 변 a, b 와 끼인각 C 로 삼각형 넓이를 구하는 공식은?',
      correct: 'S = 1/2 ab sinC',
      distractors: const ['S = ab sinC', 'S = 1/2 ab cosC', 'S = 1/2 (a+b) sinC'],
      expl: '높이 h=b sinC → S=1/2 a h.',
      extras: _tri('1/2 ab sinC'),
    );
  }

  static MathProblem? _d04Side(Random rng, int i) {
    final pack = <(int, int, int, String)>[
      (30, 5, 45, '5√2'),
      (30, 5, 90, '10'),
      (30, 4, 90, '8'),
      (45, 6, 90, '6√2'),
      (30, 6, 90, '12'),
      (30, 8, 45, '8√2'),
      (45, 3, 90, '3√2'),
      (30, 10, 90, '20'),
      (30, 3, 90, '6'),
      (45, 2, 90, '2√2'),
      (30, 2, 90, '4'),
      (30, 7, 90, '14'),
    ];
    final (aDeg, a, bDeg, b) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '△ABC에서 A=${aDeg}°, a=$a, B=${bDeg}° 일 때 b의 길이는?',
      correct: b,
      distractors: ['$a', '${a * 2}', '5√3'],
      expl: 'a/sin A = b/sin B. $a/sin$aDeg° = b/sin$bDeg° → b=$b.',
      extras: _tri('1/2 ab sinC'),
    );
  }

  static MathProblem? _d04R(Random rng, int i) {
    final pack = <(int, int, String)>[
      (30, 5, '5'),
      (30, 4, '4'),
      (90, 10, '5'),
      (90, 6, '3'),
      (30, 6, '6'),
      (30, 8, '8'),
      (90, 8, '4'),
      (90, 12, '6'),
      (30, 10, '10'),
      (45, 5, '5√2'),
    ];
    final (deg, a, r) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '△ABC에서 A=${deg}°, 대변 a=$a 일 때 외접원 반지름 R은?',
      a: r,
      expl: 'a/sin A=2R → $a/sin$deg°=2R → R=$r.',
      extras: _tri('R=?'),
    );
  }

  static MathProblem? _d04Form(Random rng, int i) {
    return _mc(
      stem: '사인법칙에서 a/sin A 와 같은 값은?',
      correct: '2R',
      distractors: const ['R', '2r', 'πR'],
      expl: 'a=2R sin A → a/sin A=2R.',
      extras: _tri('2R'),
    );
  }

  static MathProblem? _d04Pair(Random rng, int i) {
    return _mc(
      stem: '사인법칙에서 한 쌍으로 옳은 것은?',
      correct: '각과 그 맞은편 변',
      distractors: const ['두 변과 끼인각', '세 변만', '각과 이웃 변'],
      expl: 'a는 A의 대변이야. 끼인각은 넓이·코사인법칙이야.',
      extras: _tri('대변'),
    );
  }

  static MathProblem? _d05Side(Random rng, int i) {
    final pack = <(int, int, int, String)>[
      (3, 5, 60, '√19'),
      (5, 5, 60, '5'),
      (3, 3, 60, '3'),
      (4, 4, 60, '4'),
      (2, 3, 60, '√7'),
      (6, 8, 60, '2√13'),
      (5, 8, 60, '7'),
      (4, 5, 60, '√21'),
      (2, 4, 60, '2√3'),
    ];
    final (a, b, deg, c) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: '△ABC에서 a=$a, b=$b, C=${deg}° 일 때 c의 길이는?',
      correct: c,
      distractors: ['${a + b}', '√${a * a + b * b}', '$a'],
      expl: 'c²=a²+b²−2ab cos C.',
      extras: _tri('c=?'),
    );
  }

  static MathProblem? _d05Cos(Random rng, int i) {
    final pack = <(String, String, String)>[
      ('a=3, b=5, c=√19', '1/2', '(9+25−19)/30=1/2'),
      ('a=5, b=5, c=5', '1/2', '(25+25−25)/50=1/2'),
      ('a=2, b=2, c=2', '1/2', '(4+4−4)/8=1/2'),
      ('a=3, b=3, c=3', '1/2', '(9+9−9)/18=1/2'),
    ];
    final (give, ans, why) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '$give 일 때 cos C 의 값은? (분수)',
      a: ans,
      expl: 'cos C=(a²+b²−c²)/(2ab)=$why.',
      extras: _tri('cos C=?'),
    );
  }

  static MathProblem? _d05Right(Random rng, int i) {
    final pack = <(int, int, String)>[
      (3, 4, '5'),
      (5, 12, '13'),
      (6, 8, '10'),
      (8, 15, '17'),
      (9, 12, '15'),
      (7, 24, '25'),
      (20, 21, '29'),
    ];
    final (a, b, c) = pack[rng.nextInt(pack.length)];
    return _fill(
      q: '△ABC에서 a=$a, b=$b, C=90° 일 때 c의 길이는?',
      a: c,
      expl: 'cos 90°=0 → c²=a²+b² → c=$c.',
      extras: _tri('직각'),
    );
  }

  static MathProblem? _d05Obtuse(Random rng, int i) {
    final pack = <(int, int, String, String)>[
      (3, 5, '7', '9+25+15=49'),
      (4, 4, '4√3', '16+16+16=48'),
      (2, 2, '2√3', '4+4+4=12'),
      (5, 5, '5√3', '25+25+25=75'),
      (6, 6, '6√3', '36+36+36=108'),
      (1, 2, '√7', '1+4+2=7'),
      (3, 4, '√37', '9+16+12=37'),
    ];
    final (a, b, c, why) = pack[rng.nextInt(pack.length)];
    return _mc(
      stem: 'a=$a, b=$b, C=120° 일 때 c의 길이는?',
      correct: c,
      distractors: ['${a + b}', '$a', '√${a * a + b * b}'],
      expl: 'cos 120°=−1/2 → c²=$why → c=$c.',
      extras: _tri('둔각'),
    );
  }
}
