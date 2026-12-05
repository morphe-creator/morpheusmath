/// 페이지 형식 이름 → 템플릿 그리기 함수. 새 템플릿은 여기 한 줄을 더해 등록한다.
///
/// 이름은 `domain/elem_page_types.dart` 의 [ElemPageTypes] 와 같아야 한다.
/// 모르는 이름이거나 비어 있으면 dialogue 로 그려서 예전 원고도 그대로 동작한다.
library;

import 'package:flutter/widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_ai_lab.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_compare.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_dialogue.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_intro.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_problem.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_supplement.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';

abstract final class ElemPageRegistry {
  static final Map<String, ElemPageBuilder> _builders = {
    ElemPageTypes.intro: buildElemPageIntro,
    ElemPageTypes.dialogue: buildElemPageDialogue,
    ElemPageTypes.infographic: (c) => buildElemPageInfographic(c),
    ElemPageTypes.compare: buildElemPageCompare,
    ElemPageTypes.supplement: buildElemPageSupplement,
    ElemPageTypes.aiLab: buildElemPageAiLab,
    ElemPageTypes.choice: buildElemPageChoice,
    ElemPageTypes.choiceFigure: buildElemPageChoiceFigure,
    ElemPageTypes.input: buildElemPageInput,
    ElemPageTypes.inputFigure: buildElemPageInputFigure,
  };

  /// 등록된 형식 이름들.
  static Iterable<String> get keys => _builders.keys;

  /// 다른 과목이 더한 형식(예: 과학 v2 실전 `sciExam`). 기본 형식 이름과 겹치면 무시한다(2026-12-05).
  static final Map<String, ElemPageBuilder> _extra = {};

  /// 과목 전용 페이지 형식을 더한다. 원고 파서([ElemPageTypes])는 모르는 이름이라 원고에서는 못 쓰고,
  /// 코드로 만든 [ElemConceptStep.type] 에서만 쓰인다.
  static void registerExtra(String key, ElemPageBuilder builder) {
    if (!_builders.containsKey(key)) _extra[key] = builder;
  }

  static ElemPageBuilder builderFor(String? type) {
    if (_extra[type] case final b?) return b;
    final key = ElemPageTypes.resolve(type);
    return _builders[key] ?? buildElemPageDialogue;
  }

  /// 페이지 하나를 그린다.
  static Widget build(ElemPageContext context) {
    assert(
      ElemPageTypes.specs.every((s) => _builders.containsKey(s.key)),
      'ElemPageTypes 에는 있는데 ElemPageRegistry 에 등록되지 않은 형식이 있어요.',
    );
    return builderFor(context.step.type)(context);
  }
}