/// dialogue (대화): 일반 페이지.
///
/// 왼쪽 칠판(식·규칙·계산 줄) + 오른쪽 호롱 대화. 호롱 말은 메시지가 도착하듯
/// 「입력 중…」 점 뒤에 말풍선으로 나타나고, 학생 답은 오른쪽에서 들어온다.
/// 원고에 `형식:` 줄이 없거나 모르는 형식이면 이 템플릿을 쓴다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';

Widget buildElemPageDialogue(ElemPageContext c) {
  return Row(
    key: const ValueKey('elem-page-dialogue'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: 12, child: ElemTextScalePane.left(child: c.leftPane(ElemInkLayer(child: c.board())))),
      const SizedBox(width: 10),
      Expanded(flex: 9, child: ElemTextScalePane.right(child: c.chat())),
    ],
  );
}
