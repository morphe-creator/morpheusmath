/// intro (인트로): 단원 첫 화면.
///
/// 왼쪽 = 단원 제목, 가운데 세로줄(|), 오른쪽 = 호롱이 던지는 짧은 시작 질문.
/// 제목은 부드럽게 나타나고, 질문은 메시지가 도착하듯 말풍선으로 나타난다.
///
/// 원고:
///   ## 인트로
///   질문: 여러 개가 있는 덧셈과 뺄셈은 어떻게 계산하면 좋을까?
///   (선택) 단원: 왼쪽에 보일 제목. 비우면 원고 맨 위 `# 제목` 을 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_scroll_hint.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';

Widget buildElemPageIntro(ElemPageContext c) {
  final title = c.field('unitTitle', c.step.title);
  final question = c.field('question', c.beatIndex < c.step.beats.length ? c.step.beats[c.beatIndex].speech : '');
  return EyPaperCard(
    key: const ValueKey('elem-page-intro'),
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: ElemTextScalePane.left(
            child: ElemInkLayer(
              child: Center(
                child: ElemScrollHint(
                  child: SingleChildScrollView(
                  child: ElemAppear(
                    offset: const Offset(-0.08, 0),
                    child: elemMathText(
                      title,
                      key: const ValueKey('elem-intro-title'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: EyChrome.ink, fontSize: 30, fontWeight: FontWeight.w900, height: 1.25),
                    ),
                  ),
                ),
                ),
              ),
            ),
          ),
        ),
        Container(
          key: const ValueKey('elem-intro-divider'),
          width: 3,
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: EyChrome.line, borderRadius: BorderRadius.circular(2)),
        ),
        Expanded(
          flex: 6,
          child: ElemTextScalePane.right(
            child: LayoutBuilder(
              builder: (context, box) => Center(
                child: ElemScrollHint(
                  child: SingleChildScrollView(
                  child: ElemChatMessage(
                    delay: const Duration(milliseconds: 280),
                    child: ElemBubble(
                      key: const ValueKey('elem-intro-question'),
                      student: false,
                      text: question,
                      maxWidth: box.maxWidth,
                    ),
                  ),
                ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
