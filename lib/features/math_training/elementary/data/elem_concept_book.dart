/// 개념 원고를 트리 ID별로 화면 목록으로 들고 있는다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

/// 앱과 검사에서 같은 원고를 쓰게 하는 책장.
class ElemConceptBook {
  ElemConceptBook._();

  static final Map<String, List<ElemScreen>> _byTree = {};
  static bool _ready = false;

  /// 생성된 원고를 한 번만 읽는다.  트리를 만들 때 호출한다.
  static bool ensureRegistered() {
    if (_ready) return true;
    for (final src in elemConceptSources.values) {
      applyMarkdown(src);
    }
    _ready = true;
    return true;
  }

  static void applyMarkdown(String raw) {
    for (final lesson in ElemConceptMarkdown.parseDocument(raw)) {
      _byTree[lesson.treeId] = lesson.toScreens();
    }
  }

  static List<ElemScreen>? screensFor(String treeId) {
    ensureRegistered();
    return _byTree[treeId];
  }

  static List<ElemScreen> mustScreens(String treeId) {
    final screens = screensFor(treeId);
    if (screens == null || screens.isEmpty) {
      throw StateError('개념 원고가 없습니다: $treeId');
    }
    return screens;
  }
}
