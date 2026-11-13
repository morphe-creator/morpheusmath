import 'dart:math';

import 'package:morpheusmath/features/math_training/data/practice_core.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

// 함수 라인 심화 칸(H-FN-23-1 … H-FN-53)은 이 폴더(advanced/function)에 모아 둔다.
// 나중에 심화학습소로 옮길 때 이 폴더와 advanced_function_units.dart, 테스트
// advanced_function_*_test.dart, quiz_screen·generator 배선(AdvancedFunctionUnits)만 옮기면 된다.

String nS(int v) => GenKit.n(v);
String sS(int v) => GenKit.signed(v);
int rI(Random r, int lo, int hi) => GenKit.range(r, lo, hi);
int zI(Random r, int lo, int hi) => GenKit.nonZero(r, lo, hi);
T pk<T>(Random r, List<T> xs) => GenKit.pick(r, xs);
String tS(int c, String v) => GenKit.term(c, v);

/// 정수 계수 일차식 ax+b.
String linS(int a, int b) => GenKit.lin(a, b);

/// 이차식 ax²+bx+c.
String quadS(int a, int b, int c) => GenKit.poly([a, b, c]);

/// 〈보기〉 조합 보기 문자열 다섯 개(정답 하나 포함).
List<String> comboWrongs(String correct) => [
  for (final c in GenKit.allCombos.map(GenKit.combo))
    if (c != correct) c,
];

typedef AdvFn = GenItem? Function(Random r);

class AdvTypeDef {
  const AdvTypeDef(this.id, this.labelKo, this.modes);
  final String id;
  final String labelKo;

  /// 묻는 방식(모드). 삽입 순서대로 돌려 쓴다.
  final Map<String, AdvFn> modes;
}

/// 심화 칸 하나: 유형·생성기·고정 문항·진행 규칙을 한곳에 묶는다.
class AdvUnit {
  AdvUnit({
    required this.levelId,
    required this.title,
    required this.groupLabel,
    required this.tail,
    required this.defs,
    required this.fixed,
    required this.check,
  });

  final String levelId;
  final String title;
  final String groupLabel;
  final String tail;
  final List<AdvTypeDef> defs;
  final List<PracticeItem> fixed;
  final GenCheck check;

  static const perTypeCount = 10;
  static const passCorrect = 9;
  static const drillSourceIds = <String>[];

  late final List<FunctionDefinitionType> types = [
    for (final d in defs)
      FunctionDefinitionType(id: d.id, labelKo: d.labelKo, itemCount: perTypeCount),
  ];

  late final PracticeBank bank = PracticeBank(
    typeIds: [for (final d in defs) d.id],
    parseTypeIds: parseTypeIds,
    fixed: fixed,
    generate: (typeId, count, random) =>
        generate(typeId: typeId, count: count, random: random),
    tail: tail,
  );

  int get totalCount => types.length * perTypeCount;

  Map<String, List<String>> get modeNames => {
    for (final d in defs) d.id: d.modes.keys.toList(),
  };

  bool countsForGate(String? typeId) =>
      typeId != null && defs.any((d) => d.id == typeId);

  List<String> parseTypeIds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    final known = {for (final d in defs) d.id};
    final out = <String>[];
    for (final part in raw.split(',')) {
      final id = part.trim();
      if (known.contains(id) && !out.contains(id)) out.add(id);
    }
    return out;
  }

  bool roundPassed(int correct, int total) =>
      FunctionDefinitionPractice.roundPassed(correct, total);

  bool allPassed(Map<String, FunctionTypeScore> scores) =>
      defs.every((d) => scores[d.id]?.passed == true);

  List<GenItem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    final def = defs.where((d) => d.id == typeId).firstOrNull;
    if (def == null || count <= 0) return const [];
    final names = def.modes.keys.toList();
    final seen = <String>{};
    final out = <GenItem>[];
    var turn = random.nextInt(names.length);
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final item = def.modes[names[turn % names.length]]!(random);
      turn++;
      if (item == null) continue;
      if (!seen.add(GenKit.stemKey(item.stem))) continue;
      out.add(item);
    }
    return out;
  }

  List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) => bank.round(count: count, typeId: typeId, random: random);
}

PracticeItem advFixed(
  String typeId,
  String stem,
  String correct,
  List<String> wrong,
  String left,
  String right,
) => PracticeItem.of(
  typeId: typeId,
  stem: stem,
  correct: correct,
  wrong: wrong,
  left: left,
  right: right,
);

/// 구간식의 한 조각. 정의역과 공역이 실수 전체일 때 함수인지 격자로 직접 따진다.
class Piece {
  const Piece(this.cond, this.val);
  final bool Function(double x) cond;
  final double Function(double x) val;
}

bool isFunctionOnR(List<Piece> ps) {
  for (var k = -240; k <= 240; k++) {
    final x = k / 4.0;
    final vals = <double>[for (final p in ps) if (p.cond(x)) p.val(x)];
    if (vals.isEmpty) return false;
    for (final v in vals) {
      if ((v - vals.first).abs() > 1e-9) return false;
    }
  }
  return true;
}

/// 모든 x에서 분모 ax²+bx+c가 0이 되지 않는가(a≠0). 최솟값(최댓값)의 부호로 따진다.
bool denomNeverZero(int a, int b, int c) {
  if (a == 0) return b != 0 ? false : c != 0;
  final vertex = c - b * b / (4.0 * a);
  return a > 0 ? vertex > 1e-12 : vertex < -1e-12;
}

int countWhere(int total, int Function(int code) f) {
  var c = 0;
  for (var i = 0; i < total; i++) {
    c += f(i);
  }
  return c;
}
GenItem? numI(
  Random r,
  String t,
  String m,
  String stem,
  int c,
  List<int> cands,
  String l,
  String rt, {
  int? min,
}) => GenKit.numItem(r, t, m, stem, c, cands, l, rt, min: min);

GenItem? txtI(
  Random r,
  String t,
  String m,
  String stem,
  String c,
  List<String> w,
  String l,
  String rt,
) => GenKit.textItem(r, t, m, stem, c, w, l, rt);

/// x의 일차 항만 쓴 문자열(앞에 부호 포함). 0이면 빈 문자열.
String xTerm(int b) => b == 0 ? '' : (b == 1 ? '+x' : (b == -1 ? '−x' : '${sS(b)}x'));

/// 두 조각으로 이루어진 구간식 장면. 정의역은 실수 전체로 본다.
class Scn {
  Scn(this.kind, this.c, this.p1, this.q1, this.p2, this.q2);

  /// disj_lt: x<c, x≥c / disj_le: x≤c, x>c / equal: x≤c, x≥c(c에서 값이 같다)
  /// gap: x<c, x>c / gap2: x<c, x>c+1 / over_diff: x≤c, x≥c(c에서 값이 다르다)
  /// over_wide: x<c+1, x≥c(겹친 구간에서 두 식이 다르다)
  final String kind;
  final int c;
  final int p1, q1, p2, q2;

  static const functionKinds = ['disj_lt', 'disj_le', 'equal'];

  bool get isFn => functionKinds.contains(kind);

  static Scn? make(
    Random r,
    String kind, {
    int? c,
    bool constant = false,
  }) {
    final cc = c ?? rI(r, -4, 5);
    for (var t = 0; t < 40; t++) {
      final p1 = constant ? 0 : rI(r, -3, 3);
      final p2 = constant ? 0 : rI(r, -3, 3);
      final q1 = rI(r, -6, 6);
      final v1 = p1 * cc + q1;
      var q2 = rI(r, -6, 6);
      if (kind == 'equal') q2 = v1 - p2 * cc;
      if (q2.abs() > 12) continue;
      final v2 = p2 * cc + q2;
      if (kind == 'equal') {
        if (p1 == p2) continue;
      } else if (kind == 'over_wide') {
        if (p1 == p2 && q1 == q2) continue;
      } else if (v1 == v2) {
        continue;
      }
      return Scn(kind, cc, p1, q1, p2, q2);
    }
    return null;
  }

  bool _in1(double x) => switch (kind) {
    'disj_lt' || 'gap' || 'gap2' => x < c,
    'over_wide' => x < c + 1,
    _ => x <= c,
  };

  bool _in2(double x) => switch (kind) {
    'disj_lt' || 'equal' || 'over_diff' || 'over_wide' => x >= c,
    'disj_le' || 'gap' => x > c,
    _ => x > c + 1,
  };

  List<Piece> get pieces => [
    Piece(_in1, (x) => p1 * x + q1),
    Piece(_in2, (x) => p2 * x + q2),
  ];

  String get cond1 => switch (kind) {
    'disj_lt' || 'gap' || 'gap2' => 'x<${nS(c)}',
    'over_wide' => 'x<${nS(c + 1)}',
    _ => 'x≤${nS(c)}',
  };

  String get cond2 => switch (kind) {
    'disj_lt' || 'equal' || 'over_diff' || 'over_wide' => 'x≥${nS(c)}',
    'disj_le' || 'gap' => 'x>${nS(c)}',
    _ => 'x>${nS(c + 1)}',
  };

  String text({String name = 'f(x)'}) =>
      '$name=${linS(p1, q1)} ($cond1), $name=${linS(p2, q2)} ($cond2)';

  /// 격자로 직접 따진 함수 여부.
  bool get brute => isFunctionOnR(pieces);
}
/// 마지막 글자 받침에 따라 은/는을 붙인다.
String eunNeun(String w) {
  final last = w.codeUnitAt(w.length - 1);
  if (last >= 0xAC00 && last <= 0xD7A3) {
    return (last - 0xAC00) % 28 == 0 ? '$w는' : '$w은';
  }
  return '$w은';
}
const double inf = double.infinity;

/// 정의역이 구간인 일차식 한 조각 y=px+q. 치역은 구간 계산으로 정확히 구한다.
class Seg {
  const Seg(this.p, this.q, this.lo, this.loInc, this.hi, this.hiInc);
  final int p, q;
  final double lo, hi;
  final bool loInc, hiInc;

  /// (치역 아래끝, 포함, 치역 위끝, 포함). 상수 조각이면 null.
  (double, bool, double, bool)? get image {
    if (p == 0) return null;
    final a = p * lo + q, b = p * hi + q;
    return p > 0 ? (a, loInc, b, hiInc) : (b, hiInc, a, loInc);
  }

  String get cond {
    String n(double v) => nS(v.round());
    if (lo == -inf) return 'x${hiInc ? '≤' : '<'}${n(hi)}';
    if (hi == inf) return 'x${loInc ? '≥' : '>'}${n(lo)}';
    return '${n(lo)}${loInc ? '≤' : '<'}x${hiInc ? '≤' : '<'}${n(hi)}';
  }

  String text({String name = 'y'}) => '$name=${linS(p, q)} ($cond)';
}

bool _imgBefore((double, bool, double, bool) x, (double, bool, double, bool) y) =>
    x.$3 < y.$1 || (x.$3 == y.$1 && !(x.$4 && y.$2));

/// 조각들의 치역이 서로 겹치지 않으면 일대일함수다(각 조각은 기울기가 0이 아니다).
bool segsInjective(List<Seg> segs) {
  final imgs = <(double, bool, double, bool)>[];
  for (final s in segs) {
    final im = s.image;
    if (im == null) return false;
    imgs.add(im);
  }
  for (var i = 0; i < imgs.length; i++) {
    for (var j = i + 1; j < imgs.length; j++) {
      if (!_imgBefore(imgs[i], imgs[j]) && !_imgBefore(imgs[j], imgs[i])) {
        return false;
      }
    }
  }
  return true;
}

/// 실수 전체를 x≤c(또는 x<c)와 그 나머지 두 조각으로 나눈 대응.
class Pr {
  Pr(this.kind, this.c, this.leftIncl, this.a, this.b);

  /// make에는 oto(일대일)를 주면 inc_ok·dec_ok로 바뀐다. inc_ok, dec_ok: 일대일 / over: 같은 방향이지만 치역이 겹침 / sign_diff: 기울기 부호가 다름
  /// flat: 상수인 조각이 있음 / notfn: 경계에서 y값이 둘(함수가 아님)
  final String kind;
  final int c;
  final bool leftIncl;
  final Seg a, b;

  bool get isFn => kind != 'notfn';
  bool get oto => kind == 'inc_ok' || kind == 'dec_ok';
  bool get brute => isFn && segsInjective([a, b]);
  bool get bij => isFn && segsBijectiveR([a, b]);
  String get text => '${a.text()}, ${b.text()}';

  static Pr? make(Random r, String kind) {
    final c = rI(r, -3, 4);
    final li = r.nextBool();
    final s = r.nextBool() ? 1 : -1;
    var p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3);
    final q1 = rI(r, -6, 6);
    final v1 = p1 * c + q1;
    var v2 = v1;
    var label = kind;
    switch (kind) {
      case 'oto':
        label = s > 0 ? 'inc_ok' : 'dec_ok';
        v2 = v1 + s * rI(r, 0, 4);
      case 'over':
        v2 = v1 - s * p2.abs() * rI(r, 1, 3);
      case 'sign_diff':
        p2 = -s * rI(r, 1, 3);
        v2 = rI(r, -6, 6);
      case 'flat':
        if (r.nextBool()) {
          p1 = 0;
        } else {
          p2 = 0;
        }
        v2 = rI(r, -6, 6);
      default:
        v2 = v1 + zI(r, -4, 4);
    }
    final q2 = v2 - p2 * c;
    if (q2.abs() > 12) return null;
    final k = kind == 'notfn'
        ? Pr(label, c, true,
            Seg(p1, q1, -inf, false, c.toDouble(), true), Seg(p2, q2, c.toDouble(), true, inf, false))
        : Pr(label, c, li,
            Seg(p1, q1, -inf, false, c.toDouble(), li), Seg(p2, q2, c.toDouble(), !li, inf, false));
    return k;
  }
}
/// 정의역이 구간인 이차(또는 일차) 조각 y=ax²+bx+c. 축이 구간 안쪽에 있으면 일대일이 아니다.
class QSeg {
  const QSeg(this.a, this.b, this.c, this.lo, this.loInc, this.hi, this.hiInc);
  final int a, b, c;
  final double lo, hi;
  final bool loInc, hiInc;

  double f(double x) => a * x * x + b * x + c;

  double _end(double x) {
    if (x.isFinite) return f(x);
    if (a != 0) return a > 0 ? inf : -inf;
    return ((b > 0) == (x > 0)) ? inf : -inf;
  }

  bool get selfInjective {
    if (a == 0) return b != 0;
    final h = -b / (2.0 * a);
    return h <= lo || h >= hi;
  }

  (double, bool, double, bool)? get image {
    if (!selfInjective) return null;
    final v1 = _end(lo), v2 = _end(hi);
    return v1 < v2 ? (v1, loInc, v2, hiInc) : (v2, hiInc, v1, loInc);
  }

  String get cond {
    String n(double v) => nS(v.round());
    if (lo == -inf && hi == inf) return '실수 전체';
    if (lo == -inf) return 'x${hiInc ? '≤' : '<'}${n(hi)}';
    if (hi == inf) return 'x${loInc ? '≥' : '>'}${n(lo)}';
    return '${n(lo)}${loInc ? '≤' : '<'}x${hiInc ? '≤' : '<'}${n(hi)}';
  }

  String get expr => quadS(a, b, c);

  String text({String name = 'f(x)'}) => '$name=$expr ($cond)';
}

bool qsegsInjective(List<QSeg> segs) {
  final imgs = <(double, bool, double, bool)>[];
  for (final s in segs) {
    final im = s.image;
    if (im == null) return false;
    imgs.add(im);
  }
  for (var i = 0; i < imgs.length; i++) {
    for (var j = i + 1; j < imgs.length; j++) {
      if (!_imgBefore(imgs[i], imgs[j]) && !_imgBefore(imgs[j], imgs[i])) {
        return false;
      }
    }
  }
  return true;
}

/// a(x−h)²+v의 전개 계수 [a, b, c].
List<int> quadHV(int a, int h, int v) => [a, -2 * a * h, a * h * h + v];

/// 정의역을 집합 기호로.
String domSet(double lo, bool loInc, double hi, bool hiInc) {
  final q = QSeg(0, 1, 0, lo, loInc, hi, hiInc);
  return '{x|${q.cond}}';
}
/// 조각들의 치역이 서로 겹치지 않고 공역 [lo,hi]를 빈틈없이 채우면 true(일대일대응의 치역 조건).
bool segsOnto(List<Seg> segs, double lo, bool loInc, double hi, bool hiInc) {
  final imgs = <(double, bool, double, bool)>[];
  for (final s in segs) {
    final im = s.image;
    if (im == null) return false;
    imgs.add(im);
  }
  imgs.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : (a.$2 ? 0 : 1).compareTo(b.$2 ? 0 : 1));
  if (imgs.first.$1 != lo || (lo.isFinite && imgs.first.$2 != loInc)) return false;
  if (imgs.last.$3 != hi || (hi.isFinite && imgs.last.$4 != hiInc)) return false;
  for (var i = 0; i + 1 < imgs.length; i++) {
    if (imgs[i].$3 != imgs[i + 1].$1 || !(imgs[i].$4 || imgs[i + 1].$2)) return false;
  }
  return true;
}

/// 정의역 조각들이 서로 겹치지 않는다고 볼 때, 공역 [lo,hi]로의 일대일대응인가.
bool segsBijective(List<Seg> segs, double lo, bool loInc, double hi, bool hiInc) =>
    segsInjective(segs) && segsOnto(segs, lo, loInc, hi, hiInc);

bool segsBijectiveR(List<Seg> segs) => segsBijective(segs, -inf, false, inf, false);
typedef Img = (double, bool, double, bool);

/// 치역 조각들이 서로 겹치지 않고 공역 [lo,hi]를 빈틈없이 채우면 true. null(상수·일대일 아님)이 있으면 false.
bool imgsTile(List<Img?> imgs0, double lo, bool loInc, double hi, bool hiInc) {
  if (imgs0.any((e) => e == null)) return false;
  final imgs = [for (final e in imgs0) e!];
  imgs.sort((a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : (a.$2 ? 0 : 1).compareTo(b.$2 ? 0 : 1));
  if (imgs.first.$1 != lo || (lo.isFinite && imgs.first.$2 != loInc)) return false;
  if (imgs.last.$3 != hi || (hi.isFinite && imgs.last.$4 != hiInc)) return false;
  for (var i = 0; i + 1 < imgs.length; i++) {
    if (imgs[i].$3 != imgs[i + 1].$1 || !(imgs[i].$4 || imgs[i + 1].$2)) return false;
  }
  return true;
}

/// 이차(또는 일차) 조각들의 정의역이 겹치지 않는다고 볼 때, 공역 [lo,hi]로의 일대일대응인가.
bool qsegsBijective(List<QSeg> segs, double lo, bool loInc, double hi, bool hiInc) =>
    imgsTile([for (final s in segs) s.image], lo, loInc, hi, hiInc);

bool qsegsInjectiveOne(QSeg s) => s.image != null;

/// 일차 조각과 이차 조각이 섞인 함수가 실수 전체에서 일대일대응인가.
bool mixBijectiveR(List<Seg> a, List<QSeg> b) =>
    imgsTile([for (final s in a) s.image, for (final s in b) s.image], -inf, false, inf, false);

/// 반직선 (ge이면 x≥t, 아니면 x≤t) → (lo, loInc, hi, hiInc).
Img rayOf(bool ge, int t) => ge ? (t.toDouble(), true, inf, false) : (-inf, false, t.toDouble(), true);

/// 구간을 y에 대한 집합 기호로.
String ySet(Img i) => domSet(i.$1, i.$2, i.$3, i.$4).replaceAll('x', 'y');