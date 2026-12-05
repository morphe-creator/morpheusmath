/// 과학 v2 실전 ㄱㄴㄷ · 선다 문항 페이지(t3246u · 2026-12-05).
///
/// 왼쪽 판: 자료(그림 · 그래프)를 위에, 〈보기〉 ㄱ · ㄴ · ㄷ 를 아래에. 오른쪽은 늘 그대로 호롱 대화 · 물음 · ①~⑤.
/// 높이가 짧은 폰 가로(높이 < 500, 800×360 · 915×412)에서는 왼쪽 판 위 탭 「자료 | 보기·문제」로 바꿔 보고,
/// 태블릿은 한 화면에 둘 다 보인다. 사회는 mid_soc_quiz.dart 에서 같은 규칙을 따로 한다.
///
/// 단계 만들기: `ElemConceptStep(type: kSciExamType, fields: {'bogi': 'ㄱ. …\nㄴ. …\nㄷ. …'}, …)`,
/// 물음 글에는 「옳은 것만을 있는 대로 고른 것은?」만 둔다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_ink.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart' show ElemFigureCard;
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';

const kSciExamType = 'sciExam';

/// 과학 v2 ㄱㄴㄷ 선지 표준(t3260u 확정). 항상 이 5개 · 이 순서.
/// 「ㄴ」만, 「ㄱ, ㄷ」은 표준에 없으므로 생성기가 진술 배치를 다시 뽑는다.
const kSciGndChoices = ['ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'];

/// 실전 페이지 형식을 elem 페이지 목록에 더한다(여러 번 불러도 한 번).
void registerSciExamPage() => ElemPageRegistry.registerExtra(kSciExamType, (c) => _SciExamPage(key: ValueKey('sci-exam-${c.stepIndex}'), c: c));

/// 폰 가로처럼 높이가 짧으면 탭으로 바꿔 본다.
bool sciExamUsesTabs(BuildContext context) => (MediaQuery.maybeOf(context)?.size.height ?? 800) < 500;

class _SciExamPage extends StatefulWidget {
  const _SciExamPage({super.key, required this.c});
  final ElemPageContext c;
  @override
  State<_SciExamPage> createState() => _SciExamPageState();
}

class _SciExamPageState extends State<_SciExamPage> {
  int _tab = 0; // 0 = 자료, 1 = 보기·문제

  ElemPageContext get c => widget.c;

  List<String> get _bogi => [for (final l in c.field('bogi').split('\n')) if (l.trim().isNotEmpty) l.trim()];

  Widget _data() {
    final f = c.figure;
    if (f == null) return c.board();
    return ElemInkLayer(child: ElemFigureCard(figure: f, label: c.step.title));
  }

  Widget _bogiBox({bool withQuestion = false}) {
    final q = c.field('question');
    return Container(
      key: const ValueKey('sci-exam-bogi'),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: EyChrome.ink.withValues(alpha: .55), width: 1.4)),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          if (withQuestion && q.isNotEmpty) ...[
            Text(q, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: EyChrome.ink, height: 1.35)),
            const SizedBox(height: 8),
          ],
          const Center(child: Text('〈보기〉', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: EyChrome.ink))),
          const SizedBox(height: 6),
          for (final l in _bogi)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 30, child: Text(l.substring(0, 2), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: EyChrome.ink, height: 1.35))),
                Expanded(child: Text(l.substring(2).trim(), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: EyChrome.ink, height: 1.35))),
              ]),
            ),
        ]),
      ),
    );
  }

  Widget _tabs() => Row(children: [
        for (final (i, t) in const [(0, '자료'), (1, '보기·문제')])
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              key: ValueKey(i == 0 ? 'sci-exam-tab-data' : 'sci-exam-tab-bogi'),
              label: Text(t, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: _tab == i ? Colors.white : EyChrome.ink)),
              selected: _tab == i,
              showCheckmark: false,
              selectedColor: EyChrome.ink,
              backgroundColor: Colors.white,
              side: BorderSide(color: EyChrome.ink.withValues(alpha: .4)),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              visualDensity: VisualDensity.compact,
              onSelected: (_) => setState(() => _tab = i),
            ),
          ),
      ]);

  @override
  Widget build(BuildContext context) {
    final hasBogi = _bogi.isNotEmpty;
    final tabs = hasBogi && sciExamUsesTabs(context);
    final Widget left;
    if (!hasBogi) {
      left = _data();
    } else if (tabs) {
      left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _tabs(),
        const SizedBox(height: 6),
        Expanded(child: _tab == 0 ? _data() : _bogiBox(withQuestion: true)),
      ]);
    } else {
      left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(flex: 6, child: _data()),
        const SizedBox(height: 8),
        Flexible(flex: 4, child: _bogiBox()),
      ]);
    }
    return Row(
      key: const ValueKey('elem-page-sciExam'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 12, child: ElemTextScalePane.left(child: c.leftPane(left))),
        const SizedBox(width: 10),
        Expanded(flex: 9, child: ElemTextScalePane.right(child: c.chat())),
      ],
    );
  }
}
