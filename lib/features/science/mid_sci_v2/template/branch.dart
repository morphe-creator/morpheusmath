/// 과학 갈림 — 공용 [ElemBranch](math_training/elementary/presentation/elem_branch.dart)를 과학 테두리로 쓴다.
///
/// 원고: `그림: ext:msci_branch:<id> | 설명`. 과학 개념 노드는 [ElemStepConceptView.figureCanAdvance] 를 켜서
/// 「알아요 · 넘어갈게요」는 곧바로 다음 대사로, 「잘 모르겠어요 · 궁금해요」는 곧바로 짧은 흐름으로 들어간다.
/// 수학에서 같은 구조를 쓰려면 [ElemBranches.registerFigure]('elem_branch') 와 [ElemBranches.register] 만 부르면 된다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_branch.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart' show ElemTextScaleDefault;

import 'flow.dart' show SciFrame;
import 'math_nodes.dart' show kMidSciHorongFace, kMidSciRightScale;
import 'shell.dart';

export 'package:morpheusmath/features/math_training/elementary/presentation/elem_branch.dart';

/// 예전 이름(과학 원고 · 테스트 호환).
typedef MidSciBranch = ElemBranch;
typedef MidSciBranchPick = ElemBranchPick;
typedef MidSciBranchCard = ElemBranchCard;

Map<String, ElemBranchPick> get midSciBranchPicks => ElemBranches.picks;

void midSciRegisterBranch(ElemBranch b) => ElemBranches.register(b);

ElemBranch? midSciBranch(String id) => ElemBranches.of(id);

/// `msci_branch` 그림을 등록한다(여러 번 불러도 된다).
void registerMidSciBranches() => ElemBranches.registerFigure('msci_branch', open: openMidSciBranch);

/// 짧은 흐름 화면(과학 테두리 + 호롱이 얼굴, 끝나면 닫힌다).
Future<void> openMidSciBranch(BuildContext context, ElemBranch b) {
  final settings = context.findAncestorWidgetOfExactType<SettingsScope>()?.notifier ?? StudySettings();
  return Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (rc) => SciFrame(
      settings: settings,
      child: midSciBranchView(b, onFinish: () => Navigator.of(rc).maybePop()),
    ),
  ));
}

/// 짧은 흐름 본문(호롱이 얼굴 + 개념 틀).
Widget midSciBranchView(ElemBranch b, {required VoidCallback onFinish}) =>
    ElemTextScaleDefault(right: kMidSciRightScale, child: ElemHollongFaceScope(asset: kMidSciHorongFace, child: elemBranchView(b, onFinish: onFinish, numberedChoices: true)));
