import 'dart:math' as math;
import 'dart:ui';

/// 별관 한글 길 따라쓰기 판정 결과.
enum AnnexTraceVerdict {
  /// 글자 모양이 잘 보여요.
  good,

  /// 조금 아쉬워요. 따뜻한 교정 힌트를 보여 주고 다시 써 봐요.
  retry,

  /// 여러 번 다시 써 봤고 어느 정도 형태가 보여서 격려하며 넘어가요.
  encouraged,
}

/// 아쉬운 부분의 종류. 가이드 위 강조 표시 위치를 정할 때 쓴다.
enum AnnexTraceIssue {
  none,
  empty,
  tooSmall,
  offCenter,
  scribble,
  missingPart,
  strokeCount,
}

class AnnexTraceJudgement {
  const AnnexTraceJudgement({
    required this.verdict,
    required this.issue,
    required this.message,
    required this.coverage,
    required this.precision,
    required this.highlight,
    required this.attempt,
  });

  final AnnexTraceVerdict verdict;
  final AnnexTraceIssue issue;

  /// 호롱이가 들려주는 말.
  final String message;

  /// 본보기 글자를 아이가 덮은 비율 (0~1).
  final double coverage;

  /// 아이 획 가운데 글자 근처에 있는 비율 (0~1).
  final double precision;

  /// 강조할 곳. 글자가 놓이는 상자 안의 0~1 좌표. 없으면 null.
  final Rect? highlight;

  final int attempt;

  bool get passed => verdict != AnnexTraceVerdict.retry;
}

/// 유아 눈높이의 넉넉한 한글 따라쓰기 판정.
///
/// 글꼴에 기대지 않도록 자모마다 뼈대 획을 정해 두고, 음절은 초성·중성·종성
/// 자리로 나누어 뼈대를 만든다. 아이가 쓴 획은 크기와 위치를 본보기에 맞춰
/// 견주므로, 조금 작거나 비스듬해도 모양이 비슷하면 통과한다.
class AnnexHangulTraceJudge {
  AnnexHangulTraceJudge._();

  /// 이만큼 다시 써 본 뒤에도 아쉬우면, 어느 정도 형태가 보일 때 격려하며 통과.
  static const int encourageAfterAttempts = 2;

  /// 형태가 거의 없어도 아이가 지치지 않도록 넘어가게 해 주는 시도 횟수.
  static const int releaseAfterAttempts = 4;

  static AnnexTraceJudgement judge({
    required String target,
    required List<List<Offset>> strokes,
    required Size padSize,
    required int attempt,
  }) {
    final clean = <List<Offset>>[
      for (final s in strokes)
        if (s.isNotEmpty) s,
    ];
    final model = _modelFor(target);
    final userPts = _sampleStrokes(clean);
    final shortSide = math.max(1.0, math.min(padSize.width, padSize.height));

    AnnexTraceJudgement retry(
      AnnexTraceIssue issue,
      String hint, {
      double coverage = 0,
      double precision = 0,
      Rect? highlight,
    }) {
      final meaningful = coverage >= 0.18 && precision >= 0.35;
      if (attempt >= releaseAfterAttempts && userPts.length >= 3) {
        return AnnexTraceJudgement(
          verdict: AnnexTraceVerdict.encouraged,
          issue: issue,
          message: '끝까지 다시 써 본 마음이 멋져요! 다음에도 같이 써 보자. ⭐',
          coverage: coverage,
          precision: precision,
          highlight: null,
          attempt: attempt,
        );
      }
      if (attempt >= encourageAfterAttempts && meaningful) {
        return AnnexTraceJudgement(
          verdict: AnnexTraceVerdict.encouraged,
          issue: issue,
          message: '다시 써 보니 글자 모양이 보이기 시작했어요! 참 잘했어요. ⭐',
          coverage: coverage,
          precision: precision,
          highlight: null,
          attempt: attempt,
        );
      }
      return AnnexTraceJudgement(
        verdict: AnnexTraceVerdict.retry,
        issue: issue,
        message: hint,
        coverage: coverage,
        precision: precision,
        highlight: highlight,
        attempt: attempt,
      );
    }

    if (userPts.length < 2) {
      return retry(AnnexTraceIssue.empty, '아직 글씨가 보이지 않아요. 손가락으로 글자를 크게 써 볼까?');
    }

    final ub = _bounds(userPts);
    final userMax = math.max(ub.width, ub.height);
    var length = 0.0;
    for (final s in clean) {
      for (var i = 1; i < s.length; i++) {
        length += (s[i] - s[i - 1]).distance;
      }
    }
    if (userMax < shortSide * 0.12 || length < shortSide * 0.18) {
      return retry(
        AnnexTraceIssue.tooSmall,
        '조금만 썼네! 글자 칸에 「$target」${_eul(target)} 조금 더 크게 써 볼까?',
        highlight: const Rect.fromLTRB(0.08, 0.08, 0.92, 0.92),
      );
    }

    // 크기·위치를 본보기 상자에 맞춘다. 가로는 너무 납작한 글자(ㅣ 등)를 위해
    // 따로 늘리지 않고 같은 배율을 쓴다.
    final mb = _bounds(model.points);
    final modelMax = math.max(mb.width, mb.height);
    final scale = modelMax / userMax;
    final tol = modelMax * 0.17;

    // 일부만 쓴 경우 가운데 맞춤은 획을 엉뚱한 곳에 놓는다.
    // 상자 맞춤 후보(가운데·왼쪽·오른쪽·위·아래)를 모두 보고 가장 잘 맞는 것을 고른다.
    List<Offset> place(double ax, double ay) => [
          for (final p in userPts)
            Offset(
              mb.left + ax * mb.width + (p.dx - (ub.left + ax * ub.width)) * scale,
              mb.top + ay * mb.height + (p.dy - (ub.top + ay * ub.height)) * scale,
            ),
        ];
    var modelHit = <bool>[];
    var coverage = -1.0;
    var precision = 0.0;
    var bestScore = -1.0;
    for (final a in const [
      [0.5, 0.5],
      [0.0, 0.5],
      [1.0, 0.5],
      [0.5, 0.0],
      [0.5, 1.0],
    ]) {
      final cand = place(a[0], a[1]);
      final hit = List<bool>.filled(model.points.length, false);
      var near = 0;
      for (final u in cand) {
        var best = double.infinity;
        for (var i = 0; i < model.points.length; i++) {
          final d = (model.points[i] - u).distance;
          if (d < best) best = d;
          if (d <= tol) hit[i] = true;
        }
        if (best <= tol * 1.25) near++;
      }
      final cov = hit.where((h) => h).length / math.max(1, model.points.length);
      final pre = near / cand.length;
      final score = cov * 0.6 + pre * 0.4;
      if (score > bestScore) {
        bestScore = score;
        modelHit = hit;
        coverage = cov;
        precision = pre;
      }
    }

    // 가로·세로 비율이 글자와 크게 다르면(예: ㅏ 자리에 가로줄만) 모양이 다른 것으로 본다.
    double aspectOf(Rect r) =>
        (r.width + modelMax * 0.08) / (r.height + modelMax * 0.08);
    final ua = (ub.width + userMax * 0.08) / (ub.height + userMax * 0.08);
    final ma = aspectOf(mb);
    final aspectRatio = math.max(ua / ma, ma / ua);

    // 칸 안에서 너무 한쪽으로 치우쳤는지.
    final padCenter = Offset(padSize.width / 2, padSize.height / 2);
    final off = ub.center - padCenter;
    final offCenter = off.dx.abs() > padSize.width * 0.30 ||
        off.dy.abs() > padSize.height * 0.30;

    final missing = _missingRegion(model, modelHit, mb);

    if (aspectRatio > 2.1) {
      final hint = ua > ma
          ? '위아래로 내려가는 획이 빠졌어. 위에서 아래로 쭉 내려가 볼까?'
          : '옆으로 가는 획이 빠졌어. 가로 획을 옆으로 쭉 그어 보자!';
      return retry(
        AnnexTraceIssue.missingPart,
        hint,
        coverage: coverage,
        precision: precision,
        highlight: const Rect.fromLTRB(0.08, 0.08, 0.92, 0.92),
      );
    }
    if (precision < 0.42) {
      return retry(
        AnnexTraceIssue.scribble,
        '선이 글자 밖으로 많이 나갔어요. 흐린 「$target」 모양을 따라 천천히 그어 볼까?',
        coverage: coverage,
        precision: precision,
        highlight: const Rect.fromLTRB(0.05, 0.05, 0.95, 0.95),
      );
    }
    if (coverage < 0.55) {
      final hint = _missingHint(target, missing);
      return retry(
        AnnexTraceIssue.missingPart,
        hint,
        coverage: coverage,
        precision: precision,
        highlight: missing?.rect,
      );
    }
    if (offCenter && coverage < 0.8) {
      return retry(
        AnnexTraceIssue.offCenter,
        '글자 칸 가운데에 크게 써 보자! 가운데가 제일 예뻐.',
        coverage: coverage,
        precision: precision,
        highlight: const Rect.fromLTRB(0.15, 0.15, 0.85, 0.85),
      );
    }

    final strokeCount = clean.where((s) => _strokeLength(s) > shortSide * 0.04).length;
    final expected = model.strokeCount;
    if (strokeCount * 2 < expected && coverage < 0.7) {
      return retry(
        AnnexTraceIssue.strokeCount,
        '획이 조금 빠진 것 같아. 「$target」${_eun(target)} 획이 $expected개쯤이야. 하나씩 그어 볼까?',
        coverage: coverage,
        precision: precision,
        highlight: missing?.rect,
      );
    }

    final praise = coverage >= 0.85 && precision >= 0.7
        ? const ['우와, 최고야! 「T」 글자가 반짝반짝해! ✨', '정말 멋지게 썼어! 참 잘했어요! 🌟']
        : const ['잘했어! 「T」 모양이 잘 보여요! ⭐', '좋아, 좋아! 「T」 예쁘게 썼네! ⭐'];
    final pick = praise[attempt % praise.length].replaceAll('T', target);
    return AnnexTraceJudgement(
      verdict: AnnexTraceVerdict.good,
      issue: AnnexTraceIssue.none,
      message: pick,
      coverage: coverage,
      precision: precision,
      highlight: null,
      attempt: attempt,
    );
  }

  /// 글자가 놓이는 상자(0~1) 기준으로, 가이드 글자와 같은 자리에 본보기를 둔다.
  /// 화면에서는 강조 표시를 이 상자 위에 그린다.
  static Rect guideBoxFor(String target, Size padSize) {
    final chars = target.replaceAll(' ', '').length.clamp(1, 6);
    final shortSide = math.min(padSize.width, padSize.height);
    final h = shortSide * 0.62;
    final w = math.min(padSize.width * 0.9, h * (chars == 1 ? 0.92 : 0.86 * chars));
    return Rect.fromCenter(
      center: Offset(padSize.width / 2, padSize.height / 2),
      width: w,
      height: h,
    );
  }

  static double _strokeLength(List<Offset> s) {
    var l = 0.0;
    for (var i = 1; i < s.length; i++) {
      l += (s[i] - s[i - 1]).distance;
    }
    return l;
  }

  static List<Offset> _sampleStrokes(List<List<Offset>> strokes) {
    final out = <Offset>[];
    for (final s in strokes) {
      if (s.length == 1) {
        out.add(s.first);
        continue;
      }
      for (var i = 1; i < s.length; i++) {
        final a = s[i - 1];
        final b = s[i];
        final d = (b - a).distance;
        final n = math.max(1, (d / 3).ceil());
        for (var k = 0; k < n; k++) {
          out.add(Offset.lerp(a, b, k / n)!);
        }
      }
      out.add(s.last);
    }
    // 너무 촘촘하면 줄인다.
    if (out.length > 900) {
      final step = (out.length / 900).ceil();
      return [for (var i = 0; i < out.length; i += step) out[i]];
    }
    return out;
  }

  static Rect _bounds(List<Offset> pts) {
    var l = double.infinity, t = double.infinity;
    var r = -double.infinity, b = -double.infinity;
    for (final p in pts) {
      l = math.min(l, p.dx);
      t = math.min(t, p.dy);
      r = math.max(r, p.dx);
      b = math.max(b, p.dy);
    }
    return Rect.fromLTRB(l, t, r, b);
  }

  static _Missing? _missingRegion(
    _Model model,
    List<bool> hit,
    Rect mb,
  ) {
    // 본보기를 글자(음절) 단위와 위/아래, 왼/오른쪽으로 나눠 가장 덜 덮인 곳을 찾는다.
    _Missing? worst;
    final groups = <String, List<int>>{};
    for (var i = 0; i < model.points.length; i++) {
      groups.putIfAbsent(model.part[i], () => []).add(i);
    }
    groups.forEach((part, idx) {
      final miss = idx.where((i) => !hit[i]).toList();
      final ratio = miss.length / idx.length;
      if (ratio < 0.45 || miss.isEmpty) return;
      var l = double.infinity, t = double.infinity;
      var r = -double.infinity, b = -double.infinity;
      for (final i in miss) {
        final p = model.points[i];
        l = math.min(l, p.dx);
        t = math.min(t, p.dy);
        r = math.max(r, p.dx);
        b = math.max(b, p.dy);
      }
      final w = math.max(mb.width, 0.001);
      final h = math.max(mb.height, 0.001);
      final rect = Rect.fromLTRB(
        ((l - mb.left) / w).clamp(0.0, 1.0),
        ((t - mb.top) / h).clamp(0.0, 1.0),
        ((r - mb.left) / w).clamp(0.0, 1.0),
        ((b - mb.top) / h).clamp(0.0, 1.0),
      ).inflate(0.06);
      final cx = (rect.center.dx);
      final cy = (rect.center.dy);
      final where = cy < 0.38
          ? 'top'
          : cy > 0.64
              ? 'bottom'
              : cx < 0.42
                  ? 'left'
                  : cx > 0.58
                      ? 'right'
                      : 'middle';
      final cand = _Missing(part: part, ratio: ratio, rect: rect, where: where);
      if (worst == null || cand.ratio > worst!.ratio) worst = cand;
    });
    return worst;
  }

  static String _missingHint(String target, _Missing? m) {
    if (m == null) {
      return '거의 다 왔어! 「$target」${_eul(target)} 한 번 더 천천히 따라 써 볼까?';
    }
    final p = m.part;
    if (p.contains('ㅇ')) return '동그라미를 빠뜨리지 말고 크게 그려 볼까?';
    if (p.contains('ㅁ') || p.contains('ㅂ')) {
      return '네모 모양을 빠짐없이 이어 그려 볼까?';
    }
    switch (m.where) {
      case 'top':
        return '위쪽 획이 조금 비었어. 위쪽까지 채워 볼까?';
      case 'bottom':
        if (p.startsWith('종')) return '아래 받침까지 쏙 내려가서 써 볼까?';
        return '아래쪽 획이 조금 비었어. 아래까지 쭉 내려가 볼까?';
      case 'left':
        return '왼쪽 획이 조금 비었어. 왼쪽 위부터 차근차근 써 볼까?';
      case 'right':
        if (p.contains('ㅏ')) return '오른쪽으로 뻗은 가지를 옆으로 쭉 그어 볼까?';
        return '오른쪽 획이 조금 비었어. 오른쪽으로 조금 더 채워 볼까?';
      default:
        if (p.contains('ㅗ') || p.contains('ㅜ') || p.contains('ㅡ')) {
          return '가로 획을 조금 더 쭉 그어 보자!';
        }
        return '가운데 부분이 조금 비었어. 한 번 더 천천히 이어 써 볼까?';
    }
  }

  static String _eul(String s) {
    // 힌트 문장용 조사. 받침 유무만 본다.
    final last = s.isEmpty ? '' : s[s.length - 1];
    return _endsWithConsonant(last) ? '을' : '를';
  }

  static String _eun(String s) {
    final last = s.isEmpty ? '' : s[s.length - 1];
    return _endsWithConsonant(last) ? '은' : '는';
  }

  static bool _endsWithConsonant(String ch) {
    if (ch.isEmpty) return false;
    final c = ch.codeUnitAt(0);
    if (c >= 0xAC00 && c <= 0xD7A3) return (c - 0xAC00) % 28 != 0;
    const jamoBatchim = {'ㄴ', 'ㅁ', 'ㅇ', 'ㄹ'};
    return jamoBatchim.contains(ch);
  }

  // ---------------------------------------------------------------- 본보기

  static _Model _modelFor(String target) {
    final chars = target.replaceAll(' ', '').split('');
    final pts = <Offset>[];
    final parts = <String>[];
    var strokes = 0;
    final n = math.max(1, chars.length);
    for (var ci = 0; ci < chars.length; ci++) {
      final cell = Rect.fromLTWH(ci / n, 0, 1 / n, 1);
      final built = _glyph(chars[ci]);
      strokes += built.length;
      for (final st in built) {
        for (final p in _samplePolyline(st.points)) {
          pts.add(Offset(
            cell.left + p.dx * cell.width,
            cell.top + p.dy * cell.height,
          ));
          parts.add('$ci:${st.part}');
        }
      }
    }
    if (pts.isEmpty) {
      pts.add(const Offset(0.5, 0.5));
      parts.add('0:');
    }
    return _Model(pts, parts, strokes);
  }

  static List<Offset> _samplePolyline(List<Offset> poly) {
    final out = <Offset>[];
    for (var i = 1; i < poly.length; i++) {
      final a = poly[i - 1];
      final b = poly[i];
      final d = (b - a).distance;
      final n = math.max(1, (d / 0.035).ceil());
      for (var k = 0; k < n; k++) {
        out.add(Offset.lerp(a, b, k / n)!);
      }
    }
    if (poly.isNotEmpty) out.add(poly.last);
    return out;
  }

  static List<Offset> _circle(double cx, double cy, double rx, double ry) {
    return [
      for (var i = 0; i <= 24; i++)
        Offset(
          cx + rx * math.cos(i / 24 * 2 * math.pi),
          cy + ry * math.sin(i / 24 * 2 * math.pi),
        ),
    ];
  }

  /// 자모 뼈대. 좌표는 자기 칸 안의 0~1.
  static List<_Stroke> _jamo(String j, String role) {
    List<_Stroke> tag(List<List<Offset>> lines) =>
        [for (final l in lines) _Stroke(l, '$role$j')];
    switch (j) {
      case 'ㄱ':
        return tag([
          [const Offset(0.12, 0.18), const Offset(0.86, 0.18), const Offset(0.66, 0.88)],
        ]);
      case 'ㄲ':
        return tag([
          [const Offset(0.04, 0.18), const Offset(0.46, 0.18), const Offset(0.34, 0.88)],
          [const Offset(0.54, 0.18), const Offset(0.96, 0.18), const Offset(0.84, 0.88)],
        ]);
      case 'ㄴ':
        return tag([
          [const Offset(0.18, 0.12), const Offset(0.18, 0.84), const Offset(0.88, 0.84)],
        ]);
      case 'ㄷ':
        return tag([
          [const Offset(0.86, 0.16), const Offset(0.16, 0.16), const Offset(0.16, 0.84), const Offset(0.86, 0.84)],
        ]);
      case 'ㄹ':
        return tag([
          [const Offset(0.16, 0.12), const Offset(0.84, 0.12), const Offset(0.84, 0.46), const Offset(0.16, 0.46), const Offset(0.16, 0.86), const Offset(0.86, 0.86)],
        ]);
      case 'ㅁ':
        return tag([
          [const Offset(0.16, 0.14), const Offset(0.16, 0.86)],
          [const Offset(0.16, 0.14), const Offset(0.84, 0.14), const Offset(0.84, 0.86)],
          [const Offset(0.16, 0.86), const Offset(0.84, 0.86)],
        ]);
      case 'ㅂ':
        return tag([
          [const Offset(0.16, 0.10), const Offset(0.16, 0.88)],
          [const Offset(0.84, 0.10), const Offset(0.84, 0.88)],
          [const Offset(0.16, 0.50), const Offset(0.84, 0.50)],
          [const Offset(0.16, 0.88), const Offset(0.84, 0.88)],
        ]);
      case 'ㅅ':
        return tag([
          [const Offset(0.50, 0.14), const Offset(0.14, 0.88)],
          [const Offset(0.52, 0.40), const Offset(0.88, 0.88)],
        ]);
      case 'ㅇ':
        return tag([_circle(0.5, 0.5, 0.36, 0.38)]);
      case 'ㅈ':
        return tag([
          [const Offset(0.14, 0.18), const Offset(0.86, 0.18)],
          [const Offset(0.50, 0.18), const Offset(0.14, 0.88)],
          [const Offset(0.50, 0.30), const Offset(0.86, 0.88)],
        ]);
      case 'ㅌ':
        return tag([
          [const Offset(0.16, 0.14), const Offset(0.86, 0.14)],
          [const Offset(0.16, 0.50), const Offset(0.80, 0.50)],
          [const Offset(0.16, 0.14), const Offset(0.16, 0.86), const Offset(0.86, 0.86)],
        ]);
      case 'ㅏ':
        return tag([
          [const Offset(0.36, 0.06), const Offset(0.36, 0.94)],
          [const Offset(0.36, 0.50), const Offset(0.90, 0.50)],
        ]);
      case 'ㅗ':
        return tag([
          [const Offset(0.50, 0.10), const Offset(0.50, 0.62)],
          [const Offset(0.08, 0.64), const Offset(0.92, 0.64)],
        ]);
      case 'ㅜ':
        return tag([
          [const Offset(0.08, 0.36), const Offset(0.92, 0.36)],
          [const Offset(0.50, 0.36), const Offset(0.50, 0.92)],
        ]);
      case 'ㅡ':
        return tag([
          [const Offset(0.08, 0.52), const Offset(0.92, 0.52)],
        ]);
      case 'ㅣ':
        return tag([
          [const Offset(0.50, 0.06), const Offset(0.50, 0.94)],
        ]);
      case 'ㅘ':
        return tag([
          [const Offset(0.30, 0.16), const Offset(0.30, 0.58)],
          [const Offset(0.06, 0.60), const Offset(0.56, 0.60)],
          [const Offset(0.74, 0.06), const Offset(0.74, 0.94)],
          [const Offset(0.74, 0.50), const Offset(0.98, 0.50)],
        ]);
    }
    return tag([
      [const Offset(0.2, 0.2), const Offset(0.8, 0.8)],
    ]);
  }

  static const _cho = [
    'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ',
    'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
  ];
  static const _jung = [
    'ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ', 'ㅗ', 'ㅘ',
    'ㅙ', 'ㅚ', 'ㅛ', 'ㅜ', 'ㅝ', 'ㅞ', 'ㅟ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ',
  ];
  static const _jong = [
    '', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ',
    'ㄻ', 'ㄼ', 'ㄽ', 'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ', 'ㅅ',
    'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
  ];

  static List<_Stroke> _place(List<_Stroke> src, Rect box) => [
        for (final s in src)
          _Stroke(
            [
              for (final p in s.points)
                Offset(box.left + p.dx * box.width, box.top + p.dy * box.height),
            ],
            s.part,
          ),
      ];

  static List<_Stroke> _glyph(String ch) {
    final c = ch.codeUnitAt(0);
    if (c < 0xAC00 || c > 0xD7A3) {
      return _jamo(ch, '낱');
    }
    final idx = c - 0xAC00;
    final cho = _cho[idx ~/ 588];
    final jung = _jung[(idx % 588) ~/ 28];
    final jong = _jong[idx % 28];
    final horizontal = const {'ㅗ', 'ㅛ', 'ㅜ', 'ㅠ', 'ㅡ'}.contains(jung);
    final mixed = const {'ㅘ', 'ㅙ', 'ㅚ', 'ㅝ', 'ㅞ', 'ㅟ', 'ㅢ'}.contains(jung);
    final hasJong = jong.isNotEmpty;

    final out = <_Stroke>[];
    if (!horizontal && !mixed) {
      // ㅏ 계열: 왼쪽 자음, 오른쪽 모음.
      final top = hasJong ? 0.04 : 0.08;
      final bottom = hasJong ? 0.62 : 0.92;
      out.addAll(_place(_jamo(cho, '초'), Rect.fromLTRB(0.04, top, 0.56, bottom)));
      out.addAll(_place(_jamo(jung, '중'), Rect.fromLTRB(0.50, top, 0.98, bottom)));
    } else if (horizontal) {
      final top = hasJong ? 0.02 : 0.04;
      final mid = hasJong ? 0.36 : 0.48;
      final bottom = hasJong ? 0.64 : 0.96;
      out.addAll(_place(_jamo(cho, '초'), Rect.fromLTRB(0.18, top, 0.82, mid)));
      out.addAll(_place(_jamo(jung, '중'), Rect.fromLTRB(0.06, mid - 0.04, 0.94, bottom)));
    } else {
      final bottom = hasJong ? 0.64 : 0.94;
      out.addAll(_place(_jamo(cho, '초'), Rect.fromLTRB(0.04, 0.06, 0.50, bottom * 0.62)));
      out.addAll(_place(_jamo(jung, '중'), Rect.fromLTRB(0.02, bottom * 0.45, 0.98, bottom)));
    }
    if (hasJong) {
      out.addAll(_place(_jamo(jong, '종'), const Rect.fromLTRB(0.18, 0.66, 0.82, 0.99)));
    }
    return out;
  }
}

class _Stroke {
  const _Stroke(this.points, this.part);
  final List<Offset> points;
  final String part;
}

class _Model {
  const _Model(this.points, this.part, this.strokeCount);
  final List<Offset> points;
  final List<String> part;
  final int strokeCount;
}

class _Missing {
  const _Missing({
    required this.part,
    required this.ratio,
    required this.rect,
    required this.where,
  });
  final String part;
  final double ratio;
  final Rect rect;
  final String where;
}
