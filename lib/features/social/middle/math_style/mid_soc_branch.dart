/// 중등 사회 — 갈림(「알아요 / 잘 모르겠어요」) · 들어가기 연관 개념 O/X 그림.
///
/// - 갈림은 공용 [ElemBranch](math_training/elementary/presentation/elem_branch.dart)를 그대로 쓴다(과학 · 수학과 같은 부품, 사회는 얼굴만 다름).
///   원고: 호롱 물음 줄 바로 아래 `그림: ext:msoc_branch:<id> | 설명`. 단원 그림 등록 때 [registerMidSocBranches] 와 [ElemBranches.register] 를 부른다.
///   사회 개념 노드는 [ElemStepConceptView.figureCanAdvance] 를 켜 두어 「알아요」는 곧바로 다음 대사로, 「잘 모르겠어요」는 곧바로 짧은 흐름으로 간다.
/// - 들어가기 O/X(앞 단원 · 앞 학년 개념 확인)는 개념 틀 원고(`content/<u>/prereq.md` → embed.py 가 개념 틀 꼴로 바꿈)로 띄우고,
///   왼쪽 칸에는 `ext:msoc_ox:<앞 단원>,<개념>` 카드가 나온다(빈 칸 없음).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_branch.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';

export 'package:morpheusmath/features/math_training/elementary/presentation/elem_branch.dart';

bool _done = false;

/// `msoc_branch` · `msoc_ox` 그림을 등록한다(여러 번 불러도 된다).
void registerMidSocBranches() {
  ElemBranches.registerFigure('msoc_branch', open: openMidSocBranch);
  if (_done) return;
  _done = true;
  ElemExternalFigures.register('msoc_ox', (c, f) => MidSocOxCard(unit: f.args.isNotEmpty ? f.args[0] : '', concept: f.args.length > 1 ? f.args.sublist(1).join(', ') : ''));
}

/// 단원 갈림 목록(embed.py 가 만든 `k<U>Branches`: id, 머리말, 알아요 글, 잘 모르겠어요 글, 원고)을 등록한다.
/// 「궁금해요」처럼 들어가기가 먼저인 글이면 들어가기 단추를 앞에 둔다.
void registerMidSocUnitBranches(List<(String, String, String, String, String)> list, ElemLessonPlan Function(String raw) parse) {
  registerMidSocBranches();
  for (final (id, topic, know, unsure, raw) in list) {
    final enterFirst = know.startsWith('궁금');
    ElemBranches.register(ElemBranch(
      id: id,
      topic: topic,
      plan: () => parse(raw),
      knowLabel: enterFirst ? unsure : know,
      unsureLabel: enterFirst ? know : unsure,
      enterFirst: enterFirst,
      ask: enterFirst ? '더 알아볼까요?' : '알 것 같나요?',
      backLabel: '원래 흐름으로',
    ));
  }
}

/// 짧은 흐름 화면(중등 사회 호롱이 얼굴 + 개념 틀, 끝나면 닫힌다).
Future<void> openMidSocBranch(BuildContext context, ElemBranch b) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (rc) => midSocBranchView(b, onFinish: () => Navigator.of(rc).maybePop()),
    ));

/// 짧은 흐름 본문(호롱이 얼굴 + 개념 틀).
Widget midSocBranchView(ElemBranch b, {required VoidCallback onFinish}) =>
    ElemHollongFaceScope(asset: kMidSocHorongAvatar, child: elemBranchView(b, onFinish: onFinish));

/// 들어가기 O/X 왼쪽 카드: 어느 단원(학년)의 무슨 개념을 확인하는지 + 큰 O · X.
class MidSocOxCard extends StatelessWidget {
  const MidSocOxCard({super.key, required this.unit, required this.concept});
  final String unit;
  final String concept;

  @override
  Widget build(BuildContext context) {
    Widget mark(String s, Color c) => Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.withValues(alpha: .10), border: Border.all(color: c, width: 3)),
          child: Text(s, style: TextStyle(fontSize: 46, fontWeight: FontWeight.w900, color: c, height: 1)),
        );
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          width: 360,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF8),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFD9CDB8), width: 1.6),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('앞에서 배운 개념 확인', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF6B5E4E))),
            const SizedBox(height: 6),
            if (unit.isNotEmpty)
              Text(unit, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF2E6B4F))),
            if (concept.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(concept, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF2A241C))),
            ],
            const SizedBox(height: 14),
            Row(mainAxisSize: MainAxisSize.min, children: [mark('O', const Color(0xFF2F6DB5)), const SizedBox(width: 28), mark('X', const Color(0xFFC0562B))]),
          ]),
        ),
      ),
    );
  }
}
