/// supplement (보충학습): 본편 개념 옆에 붙는 보충 페이지.
///
/// 본편 Step 칩과는 따로 열리고, 왼쪽 칠판·오른쪽 호롱 대화는 대화(dialogue)와 같다.
/// 맨 위에 「보충학습」 띠가 보여 본편과 구별된다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

Widget buildElemPageSupplement(ElemPageContext c) {
  return Column(
    key: const ValueKey('elem-page-supplement'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        key: const ValueKey('elem-supplement-banner'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: EyChrome.seal.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: EyChrome.seal, width: 1.2),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_stories_outlined, size: 18, color: EyChrome.seal),
            const SizedBox(width: 8),
            Text(
              '보충학습',
              style: TextStyle(color: EyChrome.seal, fontSize: 16, fontWeight: FontWeight.w900),
            ),
            if (c.step.title.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  c.step.title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: EyChrome.ink, fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 12, child: ElemTextScalePane.left(child: ElemInkLayer(child: c.board()))),
            const SizedBox(width: 10),
            Expanded(flex: 9, child: ElemTextScalePane.right(child: c.chat())),
          ],
        ),
      ),
    ],
  );
}
