// 공용 갈림(ElemBranch) — 수학 기본값(figureCanAdvance: false)은 예전처럼 「다음」을 눌러야 넘어간다 (2026-12-05)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_branch.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

ElemLessonPlan _plan(String t, List<ElemStepBeat> beats) =>
    ElemLessonPlan(unitId: 'm', treeId: 'm', title: t, steps: [ElemConceptStep(title: t, beats: beats)]);

final _main = _plan('본편', const [
  ElemStepBeat(speech: '분수의 뜻을 알 것 같나요?', figure: ElemExternalFigure('elem_branch', args: ['frac'])),
  ElemStepBeat(speech: '다음 대사예요.'),
]);

Future<void> _pump(WidgetTester t, bool adv) async {
  t.view.physicalSize = const Size(1280, 800);
  t.view.devicePixelRatio = 1;
  await t.pumpWidget(MaterialApp(home: ElemStepConceptView(title: '시험', plan: _main, figureCanAdvance: adv)));
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> _tap(WidgetTester t, String k) async {
  await t.tap(find.byKey(ValueKey(k)).first, warnIfMissed: false);
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() {
    ElemBranches.picks.clear();
    ElemBranches.registerFigure('elem_branch');
    ElemBranches.register(ElemBranch(id: 'frac', topic: '분수', plan: () => _plan('분수 알아보기', const [ElemStepBeat(speech: '짧은 설명')])));
    ElemPageMotion.enabled = false;
  });
  tearDown(() => ElemPageMotion.enabled = true);

  testWidgets('기본(수학): 「알아요」는 표시만, 「다음」을 눌러야 넘어간다', (t) async {
    await _pump(t, false);
    await _tap(t, 'branch-know-frac');
    expect(ElemBranches.picks['frac'], ElemBranchPick.know);
    expect(find.text('다음 대사예요.'), findsNothing);
    expect(find.text('「다음」을 누르면 이어서 배워요.'), findsOneWidget);
    await _tap(t, 'elem-concept-next');
    expect(find.textContaining('다음 대사예요'), findsWidgets);
    t.view.resetPhysicalSize();
  });

  testWidgets('figureCanAdvance: 「알아요」는 곧바로 다음 대사', (t) async {
    await _pump(t, true);
    await _tap(t, 'branch-know-frac');
    expect(find.textContaining('다음 대사예요'), findsWidgets);
    t.view.resetPhysicalSize();
  });

  testWidgets('figureCanAdvance: 「잘 모르겠어요」는 곧바로 짧은 흐름, 끝나면 돌아와 다음 대사', (t) async {
    await _pump(t, true);
    await _tap(t, 'branch-unsure-frac');
    expect(find.byKey(const ValueKey('msciBranch-frac')), findsOneWidget);
    expect(find.textContaining('짧은 설명'), findsWidgets);
    await _tap(t, 'elem-concept-finish');
    expect(find.byKey(const ValueKey('msciBranch-frac')), findsNothing);
    expect(ElemBranches.picks['frac'], ElemBranchPick.learned);
    expect(find.textContaining('다음 대사예요'), findsWidgets);
    t.view.resetPhysicalSize();
  });
}
