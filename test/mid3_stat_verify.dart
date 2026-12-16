// 중3 통계 검산기: 화면 글 · 표 · 그래프 · 상자그림 · 산점도만 보고 정답을 다시 구한다(생성기 코드를 쓰지 않는다).
import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

int _int(String t) => int.parse(t.trim().replaceAll('−', '-'));

/// `3, −2, x, 5` 꼴 목록(x 는 null).
List<int?> _list(String t) => [for (final s in t.split(',')) s.trim() == 'x' ? null : _int(s)];

int _sum(Iterable<int> xs) => xs.fold(0, (a, b) => a + b);

/// 정렬된 자료의 중앙값의 두 배.
int _med2(List<int> s) => s.length.isOdd ? 2 * s[s.length ~/ 2] : s[s.length ~/ 2 - 1] + s[s.length ~/ 2];

/// 교과서식 사분위수(두 배 값): 홀수 개이면 중앙값을 빼고 나눈다.
(int, int) _q2(List<int> s) {
  final n = s.length;
  return (_med2(s.sublist(0, n ~/ 2)), _med2(s.sublist((n + 1) ~/ 2)));
}

/// 두 배 값을 답 글로(홀수이면 소수 .5 — 생성기는 정수만 내야 하니 틀린 답으로 잡힌다).
String _half(int twice) => twice.isEven ? '${twice ~/ 2}' : '${twice / 2}';

/// 분산(분수면 null).
int? _variance(List<int> xs) {
  final n = xs.length, t = _sum(xs);
  if (t % n != 0) return null;
  final m = t ~/ n;
  final ss = _sum([for (final x in xs) (x - m) * (x - m)]);
  return ss % n == 0 ? ss ~/ n : null;
}

/// √{v} 의 가장 간단한 꼴 글.
String _sqrtText(int v) {
  var k = 1, s = v;
  for (var p = 2; p * p <= s; p++) {
    while (s % (p * p) == 0) {
      s ~/= p * p;
      k *= p;
    }
  }
  if (s == 1) return '$k';
  return '${k == 1 ? '' : '$k'}√{$s}';
}

String _norm(String a) => a.replaceAll(RegExp(r'[\s{}]'), '').replaceAll('−', '-');

String? _same(ElemProblem p, Object want, [String what = '']) =>
    _norm(p.answer) == _norm('$want') ? null : '$what 다시 구한 값 $want ≠ 답 ${p.answer}';

double _corr(List<(int, int)> pts) {
  final n = pts.length;
  final mx = _sum(pts.map((q) => q.$1)) / n, my = _sum(pts.map((q) => q.$2)) / n;
  var sxy = 0.0, sxx = 0.0, syy = 0.0;
  for (final (x, y) in pts) {
    sxy += (x - mx) * (y - my);
    sxx += (x - mx) * (x - mx);
    syy += (y - my) * (y - my);
  }
  return sxx == 0 || syy == 0 ? 0 : sxy / sqrt(sxx * syy);
}

/// 산점도 → 상관관계 이름. 경계에 걸친 애매한 그림이면 null.
String? _relOf(List<(int, int)> pts) {
  final c = _corr(pts);
  if (c >= 0.7) return '양의 상관관계';
  if (c <= -0.7) return '음의 상관관계';
  if (c.abs() <= 0.2) return '상관관계가 없다';
  return null;
}

/// 글로 판단하는 두 변량(교과서에 나오는 예).
const Map<String, String> _knownRel = {
  '키와 몸무게': '양의 상관관계',
  '공부한 시간과 시험 점수': '양의 상관관계',
  '여름철 기온과 아이스크림 판매량': '양의 상관관계',
  '자동차의 주행 거리와 남은 연료의 양': '음의 상관관계',
  '산의 높이(해발 고도)와 기온': '음의 상관관계',
  '겨울철 기온과 난방비': '음의 상관관계',
  '하루 게임 시간과 독서 시간': '음의 상관관계',
  '키와 수학 점수': '상관관계가 없다',
  '발의 크기와 국어 점수': '상관관계가 없다',
  '몸무게와 시력': '상관관계가 없다',
};

/// 표의 둘째 줄부터 첫 칸을 뺀 수(빈칸은 null).
List<int?> _row(ElemTableFigure f, int r) => [for (final c in f.rows[r].skip(1)) c.trim().isEmpty ? null : _int(c)];

String? verifyStat(ElemProblem p) {
  final t = p.prompt;
  final f = p.figure;
  RegExpMatch? m(String re) => RegExp(re).firstMatch(t);
  RegExpMatch? g;

  // ── 글 자료 ──
  if ((g = m(r'^자료 ([−\d, x]+)의 평균이 (\d+)일 때, 이 자료의 분산은\?$')) != null) {
    final xs = _list(g![1]!), mean = _int(g[2]!);
    final known = _sum(xs.whereType<int>());
    final full = [for (final x in xs) x ?? mean * xs.length - known];
    return _same(p, _variance(full) ?? '분수', '분산');
  }
  if ((g = m(r'^자료 ([−\d, x]+)의 평균이 (\d+)일 때, x의 값은\?$')) != null) {
    final xs = _list(g![1]!), mean = _int(g[2]!);
    return _same(p, mean * xs.length - _sum(xs.whereType<int>()), 'x');
  }
  if ((g = m(r'^작은 값부터 차례로 나열한 자료 ([−\d, x]+)의 중앙값이 (\d+)일 때, x의 값은\?$')) != null) {
    final xs = _list(g![1]!), med = _int(g[2]!);
    final n = xs.length;
    final at = xs.indexOf(null);
    if (n.isOdd || (at != n ~/ 2 - 1 && at != n ~/ 2)) return '중앙값 문제 꼴';
    final other = xs[at == n ~/ 2 ? at - 1 : at + 1]!;
    final x = 2 * med - other;
    final full = [for (final v in xs) v ?? x];
    for (var k = 1; k < n; k++) {
      if (full[k] < full[k - 1]) return '나열 순서가 맞지 않는다 $full';
    }
    return _same(p, x, 'x');
  }
  if ((g = m(r'^학생 (\d+)명의 평균 점수가 (\d+)점이에요\. 한 명이 더 들어와 (\d+)명의 평균이 (\d+)점이 되었을 때')) != null) {
    final n = _int(g![1]!), a = _int(g[2]!), n2 = _int(g[3]!), b = _int(g[4]!);
    if (n2 != n + 1) return '인원';
    return _same(p, n2 * b - n * a, '새 학생');
  }
  if ((g = m(r'^자료 ([−\d, ]+)에서 자료 전체의 중심 경향을 가장 잘 나타내는 대푯값은\?$')) != null) {
    final xs = _list(g![1]!).cast<int>()..sort();
    final rest = xs.sublist(0, xs.length - 1);
    final outlier = xs.last - rest.last > 3 * (rest.last - rest.first);
    if (!outlier || xs.toSet().length != xs.length) return '극단값 · 최빈값 조건';
    return _same(p, '중앙값', '대푯값');
  }
  if ((g = m(r'^자료 ([−\d, ]+)에서 변량 (\d+)의 편차는\?$')) != null) {
    final xs = _list(g![1]!).cast<int>();
    if (_sum(xs) % xs.length != 0) return '평균이 정수가 아님';
    return _same(p, _int(g[2]!) - _sum(xs) ~/ xs.length, '편차');
  }
  if ((g = m(r'^어떤 자료의 편차가 차례로 ([−\d, x]+)일 때, x의 값은\?$')) != null) {
    return _same(p, -_sum(_list(g![1]!).whereType<int>()), '편차');
  }
  if ((g = m(r'^변량이 (\d+)개이고 편차의 제곱의 합이 (\d+)인 자료의 표준편차는\?$')) != null) {
    final n = _int(g![1]!), s = _int(g[2]!);
    if (s % n != 0) return '분산이 정수가 아님';
    return _same(p, _sqrtText(s ~/ n), '표준편차');
  }
  if ((g = m(r'^변량이 (\d+)개인 자료의 분산이 (\d+)일 때, 편차의 제곱의 합은\?$')) != null) {
    return _same(p, _int(g![1]!) * _int(g[2]!), '편차의 제곱의 합');
  }
  if ((g = m(r'^1반 학생 5명의 독서 권수는 ([−\d, ]+)권이고, 2반 학생 5명의 독서 권수는 ([−\d, ]+)권이에요\. 독서 권수가 더 고르게 분포된 반은\?$')) != null) {
    final a = _list(g![1]!).cast<int>(), b = _list(g[2]!).cast<int>();
    if (_sum(a) != _sum(b)) return '평균이 다름';
    final va = _variance(a), vb = _variance(b);
    if (va == null || vb == null || va == vb) return '분산 비교 불가';
    return _same(p, va < vb ? '1반' : '2반', '고른 반');
  }
  if ((g = m(r'^자료 ([−\d, ]+)의 평균은 (\d+)이고, 편차의 제곱의 합은 □예요')) != null) {
    final xs = _list(g![1]!).cast<int>(), mean = _int(g[2]!);
    if (_sum(xs) != mean * xs.length) return '평균이 틀림';
    return _same(p, _sum([for (final x in xs) (x - mean) * (x - mean)]), '□');
  }
  if ((g = m(r'^자료 ([−\d, ]+)에서 제1사분위수는 (\d+)이고, 사분위수 범위는 □예요')) != null) {
    final s = _list(g![1]!).cast<int>()..sort();
    final (a, b) = _q2(s);
    if (_half(a) != g[2]) return '제1사분위수가 틀림';
    return _same(p, _half(b - a), '□');
  }
  if ((g = m(r'^자료 ([−\d, ]+)의 상자그림으로 알맞은 것은\?$')) != null) {
    final s = _list(g![1]!).cast<int>()..sort();
    final (a, b) = _q2(s);
    final want = '${s.first}, ${_half(a)}, ${_half(_med2(s))}, ${_half(b)}, ${s.last}';
    final why = _same(p, want, '다섯 수치');
    if (why != null) return why;
    final figs = p.choiceFigures;
    if (figs == null) return '보기 그림 없음';
    for (var k = 0; k < figs.length; k++) {
      final bf = figs[k];
      if (bf is! ElemBoxPlotFigure || bf.boxes.length != 1) return '보기 그림 꼴';
      final x = bf.boxes.single;
      if ('${x.$2}, ${x.$3}, ${x.$4}, ${x.$5}, ${x.$6}' != p.choices![k]) return '보기 ${p.choices![k]} 와 그림이 다르다';
    }
    return null;
  }
  if ((g = m(r'^자료 ([−\d, ]+)의 (평균|중앙값|분산|표준편차|제1사분위수|제3사분위수|사분위수 범위)[은는]\?$')) != null) {
    final s = _list(g![1]!).cast<int>()..sort();
    final n = s.length;
    final (a, b) = _q2(s);
    return switch (g[2]) {
      '평균' => _sum(s) % n == 0 ? _same(p, _sum(s) ~/ n, '평균') : '평균이 정수가 아님',
      '중앙값' => _same(p, _half(_med2(s)), '중앙값'),
      '분산' => _same(p, _variance(s) ?? '분수', '분산'),
      '표준편차' => _variance(s) == null ? '분산이 정수가 아님' : _same(p, _sqrtText(_variance(s)!), '표준편차'),
      '제1사분위수' => _same(p, _half(a), 'Q1'),
      '제3사분위수' => _same(p, _half(b), 'Q3'),
      _ => _same(p, _half(b - a), '사분위수 범위'),
    };
  }
  if ((g = m(r'^두 변량 「(.+)」 사이에는 어떤 상관관계가 있을까요\?$')) != null) {
    final want = _knownRel[g![1]!];
    return want == null ? '모르는 두 변량' : _same(p, want, '상관관계');
  }

  // ── 표 ──
  if (f is ElemTableFigure) {
    if (t.contains('편차예요. 분산은?')) {
      final d = _row(f, 0).cast<int>();
      if (!RegExp('학생 ${d.length}명').hasMatch(t)) return '인원 수';
      if (_sum(d) != 0) return '편차의 합이 0이 아님';
      final ss = _sum([for (final e in d) e * e]);
      return ss % d.length == 0 ? _same(p, ss ~/ d.length, '분산') : '분산이 정수가 아님';
    }
    if ((g = m(r'학생 ([A-Z])의 편차는\?$')) != null) {
      final d = _row(f, 0);
      final at = f.header.indexOf(g![1]!) - 1;
      if (at < 0 || d[at] != null || f.blankCol != at + 1 || d.where((e) => e == null).length != 1) return '빈칸 위치';
      return _same(p, -_sum(d.whereType<int>()), '편차');
    }
    final xs = [for (final h in f.header.skip(1)) _int(h)];
    final fs = _row(f, 0).cast<int>();
    final n = _sum(fs);
    final tot = _sum([for (var k = 0; k < xs.length; k++) xs[k] * fs[k]]);
    if (t.endsWith('최빈값은 몇 점일까요?')) {
      final top = fs.reduce(max);
      if (fs.where((e) => e == top).length != 1) return '최빈값이 여러 개';
      return _same(p, xs[fs.indexOf(top)], '최빈값');
    }
    if (t.endsWith('평균은 몇 점일까요?')) {
      return tot % n == 0 ? _same(p, tot ~/ n, '평균') : '평균이 정수가 아님';
    }
    if (t.endsWith('점수예요. 분산은?')) {
      if (tot % n != 0) return '평균이 정수가 아님';
      final mean = tot ~/ n;
      final ss = _sum([for (var k = 0; k < xs.length; k++) (xs[k] - mean) * (xs[k] - mean) * fs[k]]);
      return ss % n == 0 ? _same(p, ss ~/ n, '분산') : '분산이 정수가 아님';
    }
  }
  if (f is ElemBarGraphFigure && t.contains('대푯값으로 정할 때')) {
    final top = f.values.reduce(max);
    if (f.values.where((e) => e == top).length != 1) return '최빈값이 여러 개';
    return _same(p, f.labels[f.values.indexOf(top)], '최빈값');
  }

  // ── 상자그림 ──
  if (f is ElemBoxPlotFigure) {
    final b = f.boxes.first;
    if (f.boxes.length == 1) {
      if (t.endsWith('사분위수 범위는 몇 점일까요?')) return _same(p, b.$5 - b.$3, 'IQR');
      if (RegExp(r'범위는 몇 \S+일까요\?$').hasMatch(t)) return _same(p, b.$6 - b.$2, '범위');
      if ((g = m(r'점수가 (\d+)점 이상 (\d+)점 이하인 학생은 전체의 약 몇 %')) != null) {
        return g![1] == '${b.$3}' && g[2] == '${b.$5}' ? _same(p, 50, '%') : '구간';
      }
      if ((g = m(r'점수가 (\d+)점 (이상|이하)인 학생은 전체의 약 몇 %')) != null) {
        final v = _int(g![1]!), up = g[2] == '이상';
        final pct = switch ((v, up)) {
          _ when v == b.$4 && up => 50,
          _ when v == b.$5 && up => 25,
          _ when v == b.$3 && up => 75,
          _ when v == b.$3 && !up => 25,
          _ => -1,
        };
        return pct < 0 ? '구간' : _same(p, pct, '%');
      }
      return '상자그림 물음 꼴';
    }
    final c = f.boxes[1];
    if (b.$1 != '1반' || c.$1 != '2반') return '두 반 이름';
    if ((g = m(r'(중앙값이 더 큰|사분위수 범위가 더 작은|범위가 더 큰) 반은\?$')) != null) {
      final (va, vb) = switch (g![1]) {
        '중앙값이 더 큰' => (b.$4, c.$4),
        '사분위수 범위가 더 작은' => (-(b.$5 - b.$3), -(c.$5 - c.$3)),
        _ => (b.$6 - b.$2, c.$6 - c.$2),
      };
      if (va == vb) return '같다';
      return _same(p, va > vb ? '1반' : '2반', '반');
    }
    if ((g = m(r'두 반의 (중앙값|최댓값|제1사분위수|사분위수 범위)의 차는 몇 점일까요\?$')) != null) {
      final (va, vb) = switch (g![1]) {
        '중앙값' => (b.$4, c.$4),
        '최댓값' => (b.$6, c.$6),
        '제1사분위수' => (b.$3, c.$3),
        _ => (b.$5 - b.$3, c.$5 - c.$3),
      };
      return _same(p, (va - vb).abs(), '차');
    }
    return '두 반 상자그림 물음 꼴';
  }

  // ── 산점도 ──
  if (f is ElemScatterFigure) {
    final pts = f.points;
    if ((g = m(r'학생 (\d+)명의')) != null && _int(g![1]!) != pts.length) return '학생 수 ${pts.length}';
    if ((g = m(r'(\d+)번 조사해')) != null && _int(g![1]!) != pts.length) return '조사 횟수 ${pts.length}';
    if ((g = m(r'두 점수가 모두 (\d+)점 이상인 학생은 몇 명')) != null) {
      final a = _int(g![1]!);
      return _same(p, pts.where((q) => q.$1 >= a && q.$2 >= a).length, '수');
    }
    if (m(r'점수보다 \S+ ?\S* 점수가 더 높은 학생은 몇 명') != null) {
      if (!f.diagonal) return '점선 없음';
      return _same(p, pts.where((q) => q.$2 > q.$1).length, '수');
    }
    if ((g = m(r'점수가 (\d+)점인 학생의 .+ 점수는 몇 점')) != null) {
      final a = _int(g![1]!);
      final hit = pts.where((q) => q.$1 == a).toList();
      if (hit.length != 1) return '그 점수의 학생이 ${hit.length}명';
      return _same(p, hit.single.$2, '세로축 값');
    }
    if ((g = m(r'두 점수의 합이 (\d+)점 이상인 학생은 몇 명')) != null) {
      final s = _int(g![1]!);
      return _same(p, pts.where((q) => q.$1 + q.$2 >= s).length, '수');
    }
    if (t.endsWith('상관관계는?')) {
      final rel = _relOf(pts);
      return rel == null ? '애매한 산점도 r=${_corr(pts).toStringAsFixed(2)}' : _same(p, rel, '상관관계');
    }
    return '산점도 물음 꼴';
  }
  if ((g = m(r'다음 중 x, y 사이에 (양의 상관관계가 있는|음의 상관관계가 있는|상관관계가 없는) 산점도는\?$')) != null) {
    final want = switch (g![1]) { '양의 상관관계가 있는' => '양의 상관관계', '음의 상관관계가 있는' => '음의 상관관계', _ => '상관관계가 없다' };
    final figs = p.choiceFigures;
    if (figs == null) return '보기 그림 없음';
    final k = p.choices!.indexOf(p.answer);
    final rels = [for (final fg in figs) fg is ElemScatterFigure ? _relOf(fg.points) : null];
    if (rels.contains(null)) return '애매한 보기 그림';
    if (rels.where((r) => r == want).length != 1) return '맞는 보기 그림이 하나가 아님';
    if ((g = m(r'학생 (\d+)명')) != null && figs.any((fg) => (fg as ElemScatterFigure).points.length != _int(g![1]!))) return '학생 수';
    return rels[k] == want ? null : '고른 그림의 상관관계 ${rels[k]}';
  }
  return '검산기가 모르는 문항 꼴';
}

/// 통계 그림 검사: 표 칸 수, 상자그림 순서와 축 범위, 산점도 점이 축 안 · 서로 다름.
String? statFigureProblem(ElemProblem p) {
  for (final f in [p.figure, ...?p.choiceFigures]) {
    switch (f) {
      case null:
        continue;
      case ElemTableFigure():
        for (final r in f.rows) {
          if (r.length != f.header.length) return '표 칸 수';
        }
      case ElemBarGraphFigure():
        if (f.labels.length != f.values.length) return '막대 수';
      case ElemBoxPlotFigure():
        for (final b in f.boxes) {
          if (!(b.$2 < b.$3 && b.$3 < b.$4 && b.$4 < b.$5 && b.$5 < b.$6)) return '다섯 수치 순서 $b';
          if (b.$2 < f.min || b.$6 > f.max) return '축 밖 $b';
        }
        if ((f.max - f.min) % f.step != 0) return '눈금';
      case ElemScatterFigure():
        if (f.points.toSet().length != f.points.length) return '겹친 점';
        for (final (x, y) in f.points) {
          if (x < f.xMin || x > f.xMax || y < f.yMin || y > f.yMax) return '축 밖 점 ($x, $y)';
        }
      default:
        return '통계 단원에 다른 그림 ${f.runtimeType}';
    }
  }
  return null;
}
