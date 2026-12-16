/// 개념 원고를 트리 ID별로 화면 목록으로 들고 있는다.
library;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';

/// 앱과 검사에서 같은 원고를 쓰게 하는 책장.
class ElemConceptBook {
  ElemConceptBook._();

  static final Map<String, List<ElemScreen>> _byTree = {};

  /// 트리 끝 `## 마지막 정리`(공용 템플릿 `concept_recap`). 없는 트리는 키가 없다.
  static final Map<String, ConceptRecap> _recapByTree = {};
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
      final lines = lesson.recapLines;
      if (lines == null) continue;
      final parsed = parseConceptRecap(lines, firstLineNo: lesson.recapStartLine);
      if (parsed.recap != null) {
        _recapByTree[lesson.treeId] = parsed.recap!;
      } else {
        debugPrint('개념 원고 ${lesson.treeId} 마지막 정리를 읽지 못했어요: ${parsed.issues.join(' / ')}');
      }
    }
  }

  static List<ElemScreen>? screensFor(String treeId) {
    ensureRegistered();
    return _byTree[treeId];
  }

  /// [treeId] 개념 원고 끝의 마지막 정리. 없으면 null. 점수 · 보상 · 진도에 세지 않는다.
  static ConceptRecap? recapFor(String treeId) {
    ensureRegistered();
    return _recapByTree[treeId];
  }

  static List<ElemScreen> mustScreens(String treeId) {
    final screens = screensFor(treeId);
    if (screens == null || screens.isEmpty) {
      throw StateError('개념 원고가 없습니다: $treeId');
    }
    return screens;
  }
}
