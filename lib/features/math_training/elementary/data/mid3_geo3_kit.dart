/// 중3 2학기 도형 단원(삼각비 · 원의 성질) 공용 도구.
///
/// 그림은 실제 좌표로 만든다(길이 · 각이 글과 맞는지 테스트가 직접 잰다).
/// 같은 문제 글이면 같은 그림이 나오도록 그림 모양(돌림 · 뒤집기)은 글에서 정한다([textSeed]).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';

/// 피타고라스 수 (짧은 변, 긴 변, 빗변).
const List<(int, int, int)> pyTriples = [(3, 4, 5), (5, 12, 13), (8, 15, 17), (7, 24, 25), (20, 21, 29)];

/// 글에서 만든 0 이상의 수(같은 글이면 같은 수).
int textSeed(String s) {
  var h = 17;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}

/// 원점을 중심으로 [deg]도 돌린 점.
GeoPt gRot(GeoPt p, num deg) {
  final c = cos(deg * geoDeg), s = sin(deg * geoDeg);
  return (p.$1 * c - p.$2 * s, p.$1 * s + p.$2 * c);
}

/// 직각삼각형 세 점: 직각 꼭짓점 [r] 은 원점, [r]–[p] 길이 [lp], [r]–[q] 길이 [lq].
/// [o](0~7)로 90°씩 돌리고 4 이상이면 뒤집어서, 높이 · 밑변이 늘 세로 · 가로에 있지 않게 한다.
Map<String, GeoPt> rightPts(String r, String p, String q, num lp, num lq, int o) {
  GeoPt pp = (lp.toDouble(), 0), qq = (0, lq.toDouble());
  if (o % 8 >= 4) pp = (-pp.$1, pp.$2);
  final d = 90 * (o % 4);
  return {r: (0, 0), p: gRot(pp, d), q: gRot(qq, d)};
}

/// 선분 이름(알파벳 순): sg('C', 'A') = 'AC'.
String sg(String a, String b) => a.compareTo(b) < 0 ? '$a$b' : '$b$a';

/// 길이 글: 10 cm, 4√{3} cm.
String cm(int n, [String unit = 'cm']) => '$n $unit';
String radCm(int k, int s, [String unit = 'cm']) => '${rad(k, s)} $unit';

/// k√s 를 가장 간단한 꼴 (계수, 근호 안)으로: √{48} → (4, 3).
(int, int) simpRad(int k, int s) {
  final (a, b) = sqParts(s);
  return (k * a, b);
}

/// 원 위의 점(중심 원점, 반지름 [r], 각 [deg]).
GeoPt onCircle(num r, num deg) => gPolar(r, deg);

/// 특수각의 삼각비 화면 글.
const Map<String, Map<int, String>> trigText = {
  'sin': {0: '0', 30: '{1/2}', 45: '{√{2}/2}', 60: '{√{3}/2}', 90: '1'},
  'cos': {0: '1', 30: '{√{3}/2}', 45: '{√{2}/2}', 60: '{1/2}', 90: '0'},
  'tan': {0: '0', 30: '{√{3}/3}', 45: '1', 60: '√{3}'},
};

/// 수 Q(√2, √3): r0 + r2·√2 + r3·√3 + r6·√6 (각 계수는 분수 (분자, 분모)).
class Surd {
  const Surd(this.c);
  final List<(int, int)> c; // [1, √2, √3, √6]

  static (int, int) _norm(int n, int d) {
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = _gcd(n.abs(), d);
    return g == 0 ? (0, 1) : (n ~/ g, d ~/ g);
  }

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
  static (int, int) _add((int, int) a, (int, int) b) => _norm(a.$1 * b.$2 + b.$1 * a.$2, a.$2 * b.$2);
  static (int, int) _mul((int, int) a, (int, int) b) => _norm(a.$1 * b.$1, a.$2 * b.$2);

  static Surd rat(int n, [int d = 1]) => Surd([_norm(n, d), (0, 1), (0, 1), (0, 1)]);

  /// 특수각 삼각비 값(tan 90° 는 null).
  static Surd? trig(String f, int deg) {
    Surd s(int r0n, int r0d, int i, int n, int d) {
      final c = [(r0n, r0d), (0, 1), (0, 1), (0, 1)];
      if (i > 0) c[i] = (n, d);
      return Surd(c);
    }

    final v = switch ((f, deg)) {
      ('sin', 0) || ('cos', 90) || ('tan', 0) => s(0, 1, 0, 0, 1),
      ('sin', 90) || ('cos', 0) || ('tan', 45) => s(1, 1, 0, 0, 1),
      ('sin', 30) || ('cos', 60) => s(1, 2, 0, 0, 1),
      ('sin', 45) || ('cos', 45) => s(0, 1, 1, 1, 2),
      ('sin', 60) || ('cos', 30) => s(0, 1, 2, 1, 2),
      ('tan', 30) => s(0, 1, 2, 1, 3),
      ('tan', 60) => s(0, 1, 2, 1, 1),
      _ => null,
    };
    return v;
  }

  Surd operator +(Surd o) => Surd([for (var i = 0; i < 4; i++) _add(c[i], o.c[i])]);
  Surd operator -(Surd o) => this + o.scale(-1);
  Surd scale(int n, [int d = 1]) => Surd([for (final x in c) _mul(x, _norm(n, d))]);

  Surd operator *(Surd o) {
    // 기저 곱: [1, √2, √3, √6] × [1, √2, √3, √6]
    const table = [
      [(0, 1), (1, 1), (2, 1), (3, 1)],
      [(1, 1), (0, 2), (3, 1), (2, 2)],
      [(2, 1), (3, 1), (0, 3), (1, 3)],
      [(3, 1), (2, 2), (1, 3), (0, 6)],
    ];
    var out = Surd.rat(0);
    for (var i = 0; i < 4; i++) {
      for (var j = 0; j < 4; j++) {
        final (idx, k) = table[i][j];
        final term = [(0, 1), (0, 1), (0, 1), (0, 1)];
        term[idx] = _mul(_mul(c[i], o.c[j]), (k, 1));
        out = out + Surd(term);
      }
    }
    return out;
  }

  bool get isRational => c[1].$1 == 0 && c[2].$1 == 0 && c[3].$1 == 0;
  (int, int) get rational => c[0];
  double get value => c[0].$1 / c[0].$2 + c[1].$1 / c[1].$2 * sqrt2 + c[2].$1 / c[2].$2 * sqrt(3) + c[3].$1 / c[3].$2 * sqrt(6);
}
