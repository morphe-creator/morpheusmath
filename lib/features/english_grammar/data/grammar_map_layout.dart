import 'dart:math' as math;
import 'dart:ui';

import 'package:morpheusmath/features/english_grammar/domain/grammar_models.dart';

/// 영문법 학습소 맵 기하.
/// 칼날(메인 스파인)은 가로 직선, 가지는 칼날에서 아래로 떨어지고
/// 같은 가지의 다음 단원은 오른쪽으로 이어 붙는다 (칠지도).
class GrammarMapLayout {
  GrammarMapLayout(this.levels);

  final List<GrammarLevel> levels;

  static const double nodeW = 136;
  static const double nodeH = 74;
  static const double nodeSpacing = 156;
  static const double branchSpacing = 144;
  static const double branchDrop = 120;
  static const double mapStartPadding = 110;
  static const double mapEndPadding = 170;
  static const double starsBelow = 20;

  List<GrammarLevel> get mainLevels => levels
      .where((l) => l.isMainSpine)
      .toList(growable: false);

  double spineY(double height) {
    if (height <= 0) return 80;
    return (height * 0.32).clamp(72.0, height * 0.40);
  }

  double dropForHeight(double height) {
    final room = height - spineY(height) - nodeH - starsBelow - 12;
    return math.min(branchDrop, math.max(88.0, room));
  }

  double mainX(int mainIndex) => mapStartPadding + mainIndex * nodeSpacing;

  int mainOrderOf(GrammarLevel level) =>
      mainLevels.indexWhere((l) => l.id == level.id);

  int fullIndexOf(String id) => levels.indexWhere((l) => l.id == id);

  Offset junctionOf(int anchorUnit, double height) {
    GrammarLevel? theory;
    GrammarLevel? practice;
    for (final l in mainLevels) {
      if (l.unitIndex != anchorUnit) continue;
      if (l.isTheory) theory = l;
      if (l.isPractice) practice = l;
    }
    final anchor = theory ?? practice;
    if (anchor == null) {
      return Offset(mapStartPadding, spineY(height));
    }
    final tMi = theory != null ? mainOrderOf(theory) : mainOrderOf(anchor);
    final pMi = practice != null ? mainOrderOf(practice) : tMi;
    return Offset(
      (mainX(tMi < 0 ? 0 : tMi) + mainX(pMi < 0 ? 0 : pMi)) / 2,
      spineY(height),
    );
  }

  List<GrammarLevel> branchSiblings(int anchorUnit) => levels
      .where((l) => l.branchFromUnitIndex == anchorUnit)
      .toList(growable: false);

  Offset nodeCenter(int index, double height) {
    if (index < 0 || index >= levels.length) {
      return Offset(mapStartPadding, spineY(height));
    }
    final level = levels[index];
    final y0 = spineY(height);
    if (level.isMainSpine) {
      final mi = mainOrderOf(level);
      return Offset(mainX(mi < 0 ? 0 : mi), y0);
    }
    final anchor = level.branchFromUnitIndex!;
    final junction = junctionOf(anchor, height);
    final siblings = branchSiblings(anchor);
    final bi = siblings.indexWhere((l) => l.id == level.id).clamp(0, 99);
    return Offset(
      junction.dx + bi * branchSpacing,
      y0 + dropForHeight(height),
    );
  }

  double get mapWidth {
    var maxX = mapStartPadding + math.max(mainLevels.length, 1) * nodeSpacing;
    for (var i = 0; i < levels.length; i++) {
      final x = nodeCenter(i, 400).dx;
      if (x > maxX) maxX = x;
    }
    return maxX + nodeW / 2 + mapEndPadding;
  }

  /// 칼날 접합점 → 수직 낙하 → 가지 노드를 오른쪽으로 잇는 꺾은선.
  List<List<Offset>> spurPaths(double height) {
    final anchors = <int>[];
    final seen = <int>{};
    for (final l in levels) {
      final b = l.branchFromUnitIndex;
      if (b == null || !seen.add(b)) continue;
      anchors.add(b);
    }
    final out = <List<Offset>>[];
    for (final anchor in anchors) {
      final siblings = branchSiblings(anchor);
      if (siblings.isEmpty) continue;
      final start = junctionOf(anchor, height);
      final pts = <Offset>[start];
      for (final sibling in siblings) {
        final fi = fullIndexOf(sibling.id);
        if (fi >= 0) pts.add(nodeCenter(fi, height));
      }
      if (pts.length >= 2) out.add(pts);
    }
    return out;
  }

  String unitNameInside(GrammarLevel level) {
    var theory = level;
    for (final l in levels) {
      if (l.familyId == level.familyId && l.isTheory) {
        theory = l;
        break;
      }
    }
    var t = theory.titleKo.trim();
    t = t.replaceFirst(RegExp(r'^\d+(?:-\d+|[A-Z]?)\s*'), '');
    if (t.isEmpty) t = theory.subtitleKo.trim();
    return t;
  }
}
