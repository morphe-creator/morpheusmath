/// 개념 원고 `그림1:` / `그림2:` 아이디를 [ElemFigure] 로 바꾼다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 원고에 적는 그림 아이디 목록.
class ElemConceptFigures {
  const ElemConceptFigures._();

  static ElemFigure? lookup(String id, {String? caption}) {
    final key = id.trim();
    return switch (key) {
      'mix01_steps' => ElemExprCompareFigure(
          leftExpr: '40 − 12 + 5',
          leftSteps: const ['40 − 12 = 28', '28 + 5 = 33'],
          leftResult: '33',
          leftLabel: '왼쪽부터',
          rightExpr: '40 − (12 + 5)',
          rightSteps: const ['12 + 5 = 17', '40 − 17 = 23'],
          rightResult: '23',
          rightLabel: '( ) 먼저',
          note: '숫자가 같아 보여도, ( )가 있으면 값이 달라져요.',
          caption: caption ?? '왼쪽은 앞에서부터, 오른쪽은 괄호부터 계산해요.',
        ),
      'mix01_compare' => ElemExprCompareFigure(
          leftExpr: '40 − 12 + 5',
          leftSteps: const ['40 − 12 = 28', '28 + 5 = 33'],
          leftResult: '33',
          leftLabel: '왼쪽부터',
          rightExpr: '40 − (12 + 5)',
          rightSteps: const ['12 + 5 = 17', '40 − 17 = 23'],
          rightResult: '23',
          rightLabel: '( ) 먼저',
          highlightRight: true,
          note: '같아 보이지만 순서가 달라요.',
          caption: caption ?? '왼쪽은 33, 오른쪽은 23.',
        ),
      'mix02_flow' => ElemOrderFlowFigure(
          layers: const ['( ) 안을 먼저', '곱셈 · 나눗셈 (왼쪽부터)', '덧셈 · 뺄셈 (왼쪽부터)'],
          example: '20 + 3 × 4 − 8 ÷ 2',
          exampleSteps: const ['3 × 4 = 12,  8 ÷ 2 = 4', '20 + 12 − 4 = 28'],
          exampleResult: '28',
          caption: caption ?? '( ) 먼저, 그다음 × · ÷, 마지막에 + · −.',
        ),
      'mix02_compare' => ElemExprCompareFigure(
          leftExpr: '20 + 3 × 4',
          leftSteps: const ['3 × 4 = 12', '20 + 12 = 32'],
          leftResult: '32',
          leftLabel: '곱셈 먼저',
          rightExpr: '(20 + 3) × 4',
          rightSteps: const ['20 + 3 = 23', '23 × 4 = 92'],
          rightResult: '92',
          rightLabel: '( ) 먼저',
          note: '3 × 4는 한 덩어리예요. 덧셈을 먼저 하려면 괄호를 쳐요.',
          caption: caption ?? '왼쪽은 32, 오른쪽은 92.',
        ),
      _ => _parametric(key, caption),
    };
  }

  /// `종류:값,값` 꼴의 매개변수형 아이디. 새 그림이 필요할 때마다 Dart 를 고치지 않고 원고에서 바로 쓴다.
  ///
  /// - `fraction:6/5` 분수 막대 (대분수 모양이면 막대를 여러 개)
  /// - `array:3x5` 점 배열(행 x 열)
  /// - `numberline:115,125,120` 수직선(최소, 최대, 동그라미 표시할 수들)
  /// - `ineqline:-1,7,x≥4` 부등식의 해를 나타낸 수직선(최소, 최대, 해). 해는 `x>2` · `x≤-1` · `-2<x≤3` 꼴
  ///   (≥ · ≤ 는 `>=` · `<=` 로 써도 된다). 경계를 포함하면 속이 찬 점, 아니면 속이 빈 점
  /// - `lines:ray,A,B` 직선·반직선·선분·수직·평행, `lines:transversal,a,b,c,d,e,f,g,h` 평행선과 맞선(각 표시 8곳)
  /// - `angle:60,show` 각, `circle:r=3cm,d=6cm` 원, `triangle:3cm,4cm,5cm,A,B,C` 실제 비율 삼각형(세 변)
  /// - `polygon:6,diag` 정n각형(diag: 한 꼭짓점에서 그은 대각선)
  /// - `table:계급;도수,0~10;3,10~20;5` 표(첫 묶음이 머리글, 칸은 `;`)
  /// - `bar:1회=12,2회=15` 막대그래프, `hist:140~150=3,150~160=8,160~170=4` 히스토그램(계급 경계, 막대 틈 없음)
  /// - `net:cube` · `net:prism:5` · `net:cylinder` · `net:cone` 전개도
  /// - `pie:가=40,나=60` 원그래프, `band:가=40,나=60` 띠그래프(합 100)
  /// - `cuboid:5cm,3cm,2cm` 직육면체, `cube:4cm` 정육면체
  /// - `prism:5` 각기둥, `pyramid:4` 각뿔(밑면의 변의 수), `solid:cylinder` · `solid:cone` · `solid:sphere`
  /// - `rect:5cm,3cm` 직사각형, `para:6cm,4cm` 평행사변형(밑변,높이),
  ///   `tri:8cm,5cm` 삼각형(밑변,높이), `trap:4cm,8cm,5cm` 사다리꼴(윗변,아랫변,높이),
  ///   `rhomb:6cm,10cm` 마름모(두 대각선)
  /// - `vadd:385+467` 덧셈 세로셈, `vadd:385+467,step=1` 일의 자리까지
  /// - `vsub:652-287` 뺄셈 세로셈(받아내림), `vmul:325x24` 곱셈, `vdiv:486/3` 나눗셈
  ///   `step`이 없으면 완성된 계산, `step=0`은 식만, `1`부터는 그 단계까지
  /// - `place:385` 자릿값 모형(천·백·십·일), `clock:9,40` 시계(`clock:3,10,25`는 초바늘)
  /// - `gauge:beaker,600,1000` 들이, `gauge:scale,350,1000` 무게(값은 mL 또는 g)
  /// - `picgraph:가 마을=32,나 마을=25,big=10,small=1` 그림그래프
  /// - `groups:candy=5,candy=5,candy=2` 사물 묶음, `tile:rot90` 밀기·뒤집기·돌리기
  /// - `gridmove:6x4,1,3,4,1` 모눈 점 이동(가로x세로, 출발 열,행, 도착 열,행)
  /// - `linegraph:9시=12,10시=14,unit=°C,step=2` 꺾은선그래프
  /// - `plane:…,vlin=2` 좌표평면에 y축에 평행한 직선 x = 2
  /// - `geo:A=0:3,B=-2:0,C=2:0,poly=ABC,tick=AB:1,tick=AC:1,ang=ABC:x,ang=BAC:40°` 도형(중등 기하).
  ///   점은 `이름=x:y`(소문자 이름은 이름표 없는 보조점), 나머지는 점 이름(한 글자씩)으로 가리킨다:
  ///   `poly=ABC` 색칠한 다각형, `seg=AD` 실선, `dash=OA` 점선, `tick=AB:2` 같은 길이 눈금,
  ///   `side=BC:8 cm` 변 글자, `ang=BAC:40°` 각 표시(가운데 글자가 꼭짓점, 글자 없으면 호만),
  ///   `right=ADB` 직각 표시(가운데가 꼭짓점), `circle=O:A` 중심 O 를 지나 A 까지의 원(`circle=O:2.5` 반지름),
  ///   `dot=O` 점 찍기
  static ElemFigure? _parametric(String key, String? caption) {
    final at = key.indexOf(":");
    if (at <= 0) return null;
    final kind = key.substring(0, at).trim();
    final cap = caption ?? "";
    final args = [
      for (final s in key.substring(at + 1).split(","))
        if (s.trim().isNotEmpty) s.trim(),
    ];
    try {
      switch (kind) {
        case "fraction":
          final parts = args.first.split("/");
          final n = int.parse(parts[0]);
          final d = int.parse(parts[1]);
          final wholes = n <= d ? 1 : (n + d - 1) ~/ d;
          return ElemFractionFigure(n, d, wholes: wholes, caption: cap);
        case "array":
          final dims = args.length == 1 ? args.first.split("x") : args;
          return ElemArrayFigure(int.parse(dims[0]), int.parse(dims[1]), caption: cap);
        case "ineqline":
          // ineqline:-1,7,x≥4  /  ineqline:-4,5,-2<x≤3
          final cond = args[2]
              .replaceAll(" ", "")
              .replaceAll("−", "-")
              .replaceAll(">=", "≥")
              .replaceAll("<=", "≤");
          final one = RegExp(r"^x([<>≤≥])(-?\d+)$").firstMatch(cond);
          final two = RegExp(r"^(-?\d+)([<≤])x([<≤])(-?\d+)$").firstMatch(cond);
          if (one != null) {
            final op = one[1]!;
            final v = int.parse(one[2]!);
            final right = op == ">" || op == "≥";
            final closed = op == "≥" || op == "≤";
            return ElemIneqLineFigure(
              min: int.parse(args[0]),
              max: int.parse(args[1]),
              from: right ? v : null,
              to: right ? null : v,
              fromClosed: right && closed,
              toClosed: !right && closed,
              caption: cap,
            );
          }
          if (two != null) {
            return ElemIneqLineFigure(
              min: int.parse(args[0]),
              max: int.parse(args[1]),
              from: int.parse(two[1]!),
              to: int.parse(two[4]!),
              fromClosed: two[2] == "≤",
              toClosed: two[3] == "≤",
              caption: cap,
            );
          }
          return null;
        case "plane":
          // plane:5,A:2:3,B:-3:2,line=2,hyper=6,lin=1/2:-1,vlin=2
          // (눈금 범위, 점 이름:x:y, 직선 y=ax, 반비례 y=k/x, 일차함수 y=ax+b 의 a:b — a 는 분수 p/q 도 된다,
          //  y축에 평행한 직선 x=k)
          final pts = <(String, int, int)>[];
          final slopes = <double>[];
          final hypers = <double>[];
          final lins = <(double, double)>[];
          final verts = <double>[];
          double num(String t) {
            final q = t.split("/");
            return q.length == 2 ? double.parse(q[0]) / double.parse(q[1]) : double.parse(t);
          }
          for (final a in args.skip(1)) {
            if (a.startsWith("vlin=")) {
              verts.add(num(a.substring(5)));
            } else if (a.startsWith("lin=")) {
              final ab = a.substring(4).split(":");
              lins.add((num(ab[0]), num(ab[1])));
            } else if (a.startsWith("line=")) {
              slopes.add(double.parse(a.substring(5)));
            } else if (a.startsWith("hyper=")) {
              hypers.add(double.parse(a.substring(6)));
            } else {
              final p = a.split(":");
              pts.add((p[0], int.parse(p[1]), int.parse(p[2])));
            }
          }
          return ElemPlaneFigure(
            range: int.parse(args[0]),
            points: pts,
            slopes: slopes,
            hyperbolas: hypers,
            lines: lins,
            verticals: verts,
            caption: cap,
          );
        case "geo":
          return _geo(args, cap);
        case "lines":
          // lines:line|segment|ray|perpendicular|parallel|transversal[,라벨…]
          return ElemLinesFigure(
            args.first,
            labels: args.length > 1 ? args.sublist(1) : const ['ㄱ', 'ㄴ'],
            caption: cap,
          );
        case "angle":
          // angle:60 또는 angle:60,show (각도 글자도 그린다)
          return ElemAngleFigure(int.parse(args.first), showValue: args.contains("show"), caption: cap);
        case "circle":
          // circle:r=3cm,d=6cm  (반지름·지름 글자, 없으면 생략)
          var rl = "";
          var dl = "";
          for (final a in args) {
            if (a.startsWith("r=")) rl = a.substring(2);
            if (a.startsWith("d=")) dl = a.substring(2);
          }
          return ElemCircleFigure(radiusLabel: rl, diameterLabel: dl, caption: cap);
        case "triangle":
          // triangle:3cm,4cm,5cm[,A,B,C]  세 변(BC, CA, AB)으로 실제 비율의 삼각형을 그린다.
          double len(String s) => double.parse(s.replaceAll(RegExp(r"[^0-9.]"), ""));
          final a = len(args[0]), b = len(args[1]), c = len(args[2]);
          if (a + b <= c || b + c <= a || c + a <= b) return null;
          final ax = (a * a + c * c - b * b) / (2 * a);
          final ay = math.sqrt(math.max(0, c * c - ax * ax));
          final raw = [(0.0, 0.0), (a, 0.0), (ax, ay)];
          final minX = raw.map((q) => q.$1).reduce(math.min), maxX = raw.map((q) => q.$1).reduce(math.max);
          final w = maxX - minX, h = ay;
          final sc = math.min(300 / w, 210 / (h == 0 ? 1 : h));
          final pts = [
            for (final q in raw) ((q.$1 - minX) * sc + (300 - w * sc) / 2) / 300 + 0.0,
          ];
          final ys = [for (final q in raw) (210 - (q.$2 * sc + (210 - h * sc) / 2)) / 210 + 0.0];
          return ElemPolyFigure(
            [for (var i = 0; i < 3; i++) (pts[i], ys[i])],
            sideLabels: [args[0], args[1], args[2]],
            vertexLabels: args.length >= 6 ? [args[4], args[5], args[3]] : const [],
            caption: cap,
          );
        case "polygon":
          // polygon:6 또는 polygon:6,diag (정n각형, diag 면 첫 꼭짓점에서 그은 대각선)
          final n = int.parse(args.first);
          if (n < 3 || n > 12) return null;
          final pts = [
            for (var i = 0; i < n; i++)
              (
                0.5 + 0.35 * math.cos(-math.pi / 2 + 2 * math.pi * i / n),
                0.5 + 0.5 * math.sin(-math.pi / 2 + 2 * math.pi * i / n),
              ),
          ];
          return ElemPolyFigure(
            pts,
            extra: args.contains("diag") ? [for (var i = 2; i <= n - 2; i++) (pts[0], pts[i])] : const [],
            caption: cap,
          );
        case "table":
          // table:계급;도수,0~10;3,10~20;5  (첫 묶음이 머리글, 칸은 ; 로 나눈다)
          final rows = [for (final a in args) a.split(";").map((x) => x.trim()).toList()];
          return ElemTableFigure(rows.first, rows.skip(1).toList(), caption: cap);
        case "numberline":
          return ElemNumberLineFigure(
            min: int.parse(args[0]),
            max: int.parse(args[1]),
            marks: [for (final m in args.skip(2)) int.parse(m)],
            caption: cap,
          );
        case "bar":
        case "hist":
          final labels = <String>[];
          final values = <int>[];
          for (final a in args) {
            final kv = a.split("=");
            labels.add(kv[0].trim());
            values.add(int.parse(kv[1].trim()));
          }
          if (labels.isEmpty) return null;
          return ElemBarGraphFigure(labels, values, histogram: kind == "hist", caption: cap);
        case "pie":
        case "band":
          final labels = <String>[];
          final percents = <int>[];
          for (final a in args) {
            final kv = a.split("=");
            labels.add(kv[0].trim());
            percents.add(int.parse(kv[1].trim()));
          }
          if (labels.isEmpty) return null;
          return ElemRatioGraphFigure(labels, percents, pie: kind == "pie", caption: cap);
        case "cuboid":
          return ElemCuboidFigure(w: args[0], d: args[1], h: args[2], caption: cap);
        case "cube":
          return ElemCuboidFigure(w: args[0], d: args[0], h: args[0], cube: true, caption: cap);
        case "prism":
        case "pyramid":
          return ElemSolidFigure(kind, sides: int.parse(args.first), caption: cap);
        case "solid":
          return ElemSolidFigure(args.first, sides: args.length > 1 ? int.parse(args[1]) : 4, caption: cap);
        case "net":
          final netParts = args.first.split(":");
          final netKind = netParts.first;
          final netSides = netParts.length > 1
              ? int.parse(netParts[1])
              : (args.length > 1 ? int.parse(args[1]) : (netKind == "prism" ? 3 : 4));
          return ElemNetFigure(netKind, sides: netSides, caption: cap);
        case "rect":
          return ElemPolyFigure(
            const [(0, 0.15), (1, 0.15), (1, 0.85), (0, 0.85)],
            sideLabels: [args[0], args[1], "", ""],
            rightAngles: const [0, 1, 2, 3],
            caption: cap,
          );
        case "para":
          return ElemPolyFigure(
            const [(0.25, 0.1), (1, 0.1), (0.75, 0.9), (0, 0.9)],
            sideLabels: ["", "", args[0], ""],
            extra: const [((0.25, 0.1), (0.25, 0.9))],
            caption: caption ?? "밑변 ${args[0]}, 높이 ${args[1]}",
          );
        case "tri":
          return ElemPolyFigure(
            const [(0.5, 0), (0.05, 1), (0.95, 1)],
            sideLabels: ["", args[0], ""],
            extra: const [((0.5, 0), (0.5, 1))],
            caption: caption ?? "밑변 ${args[0]}, 높이 ${args[1]}",
          );
        case "trap":
          return ElemPolyFigure(
            const [(0.25, 0.1), (0.75, 0.1), (1, 0.9), (0, 0.9)],
            sideLabels: [args[0], "", args[1], ""],
            extra: const [((0.25, 0.1), (0.25, 0.9))],
            caption: caption ?? "윗변 ${args[0]}, 아랫변 ${args[1]}, 높이 ${args[2]}",
          );
        case "rhomb":
          return ElemPolyFigure(
            const [(0.5, 0), (1, 0.5), (0.5, 1), (0, 0.5)],
            extra: const [((0.5, 0), (0.5, 1)), ((0, 0.5), (1, 0.5))],
            caption: caption ?? "두 대각선 ${args[0]}, ${args[1]}",
          );
        case "vadd":
        case "vsub":
        case "vmul":
        case "vdiv":
        case "vcalc":
          return _verticalCalc(kind, args, cap);
        case "place":
          return _place(args, cap);
        case "clock":
          if (args.length < 2) return null;
          return ElemClockFigure(
            int.parse(args[0]),
            int.parse(args[1]),
            second: args.length > 2 ? int.parse(args[2]) : null,
            caption: cap,
          );
        case "gauge":
          if (args.length < 3) return null;
          return ElemGaugeFigure(args[0], int.parse(args[1]), int.parse(args[2]), caption: cap);
        case "picgraph":
          return _kvGraph(args, cap, picture: true);
        case "linegraph":
          return _kvGraph(args, cap, picture: false);
        case "groups":
          return _groups(args, cap);
        case "tile":
          if (args.isEmpty) return null;
          return ElemTileFigure(args.first, showResult: !args.contains("hide"), caption: cap);
        case "gridmove":
          return _gridMove(args, cap);
      }
    } on FormatException {
      return null;
    } on RangeError {
      return null;
    }
    return null;
  }

  /// `vadd:385+467,step=1` / `vsub:652-287` / `vmul:325x24` / `vdiv:486/3`
  static ElemFigure? _verticalCalc(String kind, List<String> args, String cap) {
    if (args.isEmpty) return null;
    var expr = args.first;
    int? step;
    for (final a in args.skip(1)) {
      if (a.startsWith("step=")) {
        step = int.parse(a.substring(5));
      }
    }
    String op;
    final plus = expr.indexOf("+");
    final minus = expr.indexOf("-");
    var mul = expr.indexOf("*");
    if (mul < 0) mul = expr.toLowerCase().indexOf("x");
    if (mul < 0) mul = expr.indexOf("×");
    var div = expr.indexOf("/");
    if (div < 0) div = expr.indexOf("÷");
    late int cut;
    if (kind == "vadd" || plus > 0) {
      op = "+";
      cut = plus;
    } else if (kind == "vsub" || (minus > 0 && mul < 0 && div < 0)) {
      op = "-";
      cut = minus;
    } else if (kind == "vmul" || mul > 0) {
      op = "×";
      cut = mul;
    } else if (kind == "vdiv" || div > 0) {
      op = "÷";
      cut = div;
    } else {
      return null;
    }
    if (cut <= 0) return null;
    final a = int.parse(expr.substring(0, cut));
    final b = int.parse(expr.substring(cut + 1));
    if (op == "-" && b > a) return null;
    if (op == "÷" && (b == 0 || a <= 0)) return null;
    return ElemVerticalCalcFigure(op: op, a: a, b: b, step: step, caption: cap);
  }

  static ElemFigure? _place(List<String> args, String cap) {
    if (args.isEmpty) return null;
    final n = int.parse(args.first);
    if (n < 0 || n > 9999) return null;
    return ElemPlaceValueFigure(
      thousands: n ~/ 1000,
      hundreds: (n ~/ 100) % 10,
      tens: (n ~/ 10) % 10,
      ones: n % 10,
      caption: cap,
    );
  }

  static ElemFigure? _kvGraph(List<String> args, String cap, {required bool picture}) {
    final labels = <String>[];
    final values = <int>[];
    var big = 10;
    var small = 1;
    var step = 1;
    var unit = '';
    for (final a in args) {
      if (a.startsWith("big=")) {
        big = int.parse(a.substring(4));
      } else if (a.startsWith("small=")) {
        small = int.parse(a.substring(6));
      } else if (a.startsWith("step=")) {
        step = int.parse(a.substring(5));
      } else if (a.startsWith("unit=")) {
        unit = a.substring(5);
      } else if (a.contains("=")) {
        final kv = a.split("=");
        labels.add(kv[0].trim());
        values.add(int.parse(kv[1].trim()));
      }
    }
    if (labels.isEmpty) return null;
    if (picture) {
      return ElemPictureGraphFigure(labels, values, big: big, small: small, caption: cap);
    }
    return ElemLineGraphFigure(labels, values, step: step, unit: unit, caption: cap);
  }

  static ElemFigure? _groups(List<String> args, String cap) {
    final groups = <ElemGroup>[];
    String? joiner;
    for (final a in args) {
      if (a.startsWith("joiner=")) {
        joiner = a.substring(7);
        continue;
      }
      if (!a.contains("=")) continue;
      final kv = a.split("=");
      final thing = _thing(kv[0].trim());
      if (thing == null) return null;
      groups.add(ElemGroup(thing, int.parse(kv[1].trim())));
    }
    if (groups.isEmpty) return null;
    return ElemGroupsFigure(groups, joiner: joiner, caption: cap);
  }

  static ElemThing? _thing(String s) {
    for (final t in ElemThing.values) {
      if (t.name == s || t.nameKo == s) return t;
    }
    return null;
  }

  static ElemFigure? _gridMove(List<String> args, String cap) {
    // gridmove:6x4,1,3,4,1  또는 gridmove:6,4,1,3,4,1
    if (args.isEmpty) return null;
    final nums = <int>[];
    for (final a in args) {
      if (a.contains("x")) {
        final p = a.split("x");
        nums.add(int.parse(p[0]));
        nums.add(int.parse(p[1]));
      } else {
        nums.add(int.parse(a));
      }
    }
    if (nums.length < 4) return null;
    final to = nums.length >= 6 ? (nums[4], nums[5]) : null;
    return ElemGridMoveFigure(nums[0], nums[1], (nums[2], nums[3]), to: to, caption: cap);
  }


  /// `geo:` 그림. 모르는 조각 · 없는 점 이름은 오류(원고를 고치도록 null).
  static ElemFigure? _geo(List<String> args, String cap) {
    final pts = <(String, double, double)>[];
    final names = <String>{};
    var poly = <String>[];
    final segs = <(String, String)>[], dash = <(String, String)>[];
    final ticks = <(String, String, int)>[];
    final sides = <(String, String, String)>[];
    final angs = <(String, String, String, String)>[];
    final rights = <(String, String, String)>[];
    final circles = <(String, double)>[];
    final dots = <String>[];
    final later = <void Function()>[];
    List<String> chars(String t, int n) {
      final cs = t.split('');
      if (cs.length != n) throw FormatException('점 이름 $n개가 필요: $t');
      return cs;
    }

    for (final a in args) {
      final eq = a.indexOf('=');
      if (eq <= 0) throw FormatException('geo 조각: $a');
      final k = a.substring(0, eq).trim(), v = a.substring(eq + 1).trim();
      final pt = RegExp(r'^(-?[\d.]+):(-?[\d.]+)$').firstMatch(v);
      if (pt != null && RegExp(r'^[A-Za-z]$').hasMatch(k) && !const {'poly', 'seg', 'dash', 'tick', 'side', 'ang', 'right', 'circle', 'dot'}.contains(k)) {
        pts.add((k, double.parse(pt[1]!), double.parse(pt[2]!)));
        names.add(k);
        continue;
      }
      switch (k) {
        case 'poly':
          poly = v.split('');
        case 'seg':
          final c = chars(v, 2);
          segs.add((c[0], c[1]));
        case 'dash':
          final c = chars(v, 2);
          dash.add((c[0], c[1]));
        case 'tick':
          final q = v.split(':');
          final c = chars(q[0], 2);
          ticks.add((c[0], c[1], q.length > 1 ? int.parse(q[1]) : 1));
        case 'side':
          final at = v.indexOf(':');
          final c = chars(v.substring(0, at), 2);
          sides.add((c[0], c[1], v.substring(at + 1)));
        case 'ang':
          final at = v.indexOf(':');
          final c = chars(at < 0 ? v : v.substring(0, at), 3);
          angs.add((c[0], c[1], c[2], at < 0 ? '' : v.substring(at + 1)));
        case 'right':
          final c = chars(v, 3);
          rights.add((c[0], c[1], c[2]));
        case 'circle':
          final q = v.split(':');
          later.add(() {
            final o = pts.firstWhere((p) => p.$1 == q[0], orElse: () => throw FormatException('geo: 없는 점 ${q[0]}'));
            final r = double.tryParse(q[1]);
            if (r != null) {
              circles.add((q[0], r));
            } else {
              final t = pts.firstWhere((p) => p.$1 == q[1], orElse: () => throw FormatException('geo: 없는 점 ${q[1]}'));
              circles.add((q[0], math.sqrt(math.pow(o.$2 - t.$2, 2) + math.pow(o.$3 - t.$3, 2))));
            }
          });
        case 'dot':
          dots.add(v);
        default:
          throw FormatException('geo 조각: $a');
      }
    }
    for (final f in later) {
      f();
    }
    final used = [
      ...poly,
      for (final s in segs) ...[s.$1, s.$2],
      for (final s in dash) ...[s.$1, s.$2],
      for (final s in ticks) ...[s.$1, s.$2],
      for (final s in sides) ...[s.$1, s.$2],
      for (final s in angs) ...[s.$1, s.$2, s.$3],
      for (final s in rights) ...[s.$1, s.$2, s.$3],
      ...dots,
    ];
    for (final n in used) {
      if (!names.contains(n)) throw FormatException('geo: 없는 점 $n');
    }
    return ElemGeoFigure(
      points: pts,
      polygon: poly,
      segments: segs,
      dashed: dash,
      ticks: ticks,
      sideLabels: sides,
      angles: angs,
      rightAngles: rights,
      circles: circles,
      dots: dots,
      caption: cap,
    );
  }
}
