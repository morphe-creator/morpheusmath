/// 수학 대본([MathScript]) → 고등 수학학습소의 개념 틀([ElemStepConceptView]) 연결부.
///
/// 틀(왼쪽 칠판 | 오른쪽 호롱 대화 · 보기 · 정답 반응 · 아래 단계 칩)은 학습소의 것을 그대로 쓰고,
/// 이 파일은 (1) 대본을 [ElemLessonPlan] 으로 바꾸고 (2) 왼쪽 칠판만 [LeftGraphPanel] 로 채우는
/// 페이지 형식 `mathScript` 를 [ElemPageRegistry.registerExtra] 로 더한다. 기존 단원 동작은 바뀌지 않는다.
///
/// 바꾸는 규칙
///  - 문제(문제 · 보기 줄이 있으면) → 첫 페이지 「문제」: 왼쪽에 문제 카드, 호롱이 한마디.
///  - 대본의 쪽 → 페이지(Step) 하나. 대사 하나 → 장면(beat) 하나.
///  - 호롱 · 카드 대사 → 호롱 말풍선. 보기 없는 질문 → 학생 말풍선(호롱이 스스로 묻는 장면).
///  - 보기 있는 질문 → [ElemStepPrompt] (정답 · 보기별 반응). 맞힐 때까지 「다음」이 잠긴다.
///  - 최종정답 · 해설 → 마지막 페이지 「정리」.
///  - 왼쪽 칠판: 장면 i 의 [ScriptStep.left]. 물음이 풀리면 [ScriptStep.afterLeft] (ElemPageContext.resolved).
///
/// JSON 같은 다른 입력은 [MathScript] 모델만 채워 [adaptMathScript] 에 넘기면 된다(이 파일은 모델만 읽는다).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_dialogue.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_registry.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';

import 'left_graph_panel.dart';
import 'math_script_model.dart';
import 'math_script_player.dart' show ProblemCard;

/// 페이지 형식 이름(ElemConceptStep.type).
const mathScriptPageType = 'mathScript';

/// 보기 없는 질문을 학생 말풍선(오른쪽)으로 그릴지. false 면 호롱 말풍선.
const mathScriptQuestionAsStudent = true;

const _kId = 'msId';
const _kKind = 'msKind';
const _kPage = 'msPage';
const _kProblem = 'problem';
const _kPageKind = 'page';
const _kFinal = 'final';

final _scripts = <String, MathScript>{};
var _seq = 0;

/// 어댑터가 만든 학습 계획 + 대본 보관 번호. 화면이 끝나면 [dispose] 로 보관을 풀어 준다.
class MathScriptAdapted {
  MathScriptAdapted._(this.id, this.plan);
  final String id;
  final ElemLessonPlan plan;

  void dispose() => _scripts.remove(id);
}

/// 대본을 개념 틀의 학습 계획으로 바꾼다. 페이지 형식도 함께 등록한다(여러 번 불러도 된다).
MathScriptAdapted adaptMathScript(MathScript s) {
  registerMathScriptPageType();
  final id = 'ms${_seq++}';
  _scripts[id] = s;

  final steps = <ElemConceptStep>[];
  if (s.problem.isNotEmpty || s.bogi.isNotEmpty) {
    steps.add(ElemConceptStep(
      title: '문제',
      type: mathScriptPageType,
      fields: {_kId: id, _kKind: _kProblem},
      beats: const [ElemStepBeat(speech: '먼저 문제를 읽어 볼게요.')],
    ));
  }
  for (var p = 0; p < s.pages.length; p++) {
    final page = s.pages[p];
    steps.add(ElemConceptStep(
      title: page.title.isEmpty ? '${p + 1}쪽' : page.title,
      type: mathScriptPageType,
      fields: {_kId: id, _kKind: _kPageKind, _kPage: '$p'},
      beats: [
        for (final st in page.steps) _beatOf(s, st),
        if (page.steps.isEmpty) const ElemStepBeat(),
      ],
    ));
  }
  final fin = s.finalAnswer;
  if ((fin != null && fin.isNotEmpty) || s.explanation.isNotEmpty) {
    steps.add(ElemConceptStep(
      title: '정리',
      type: mathScriptPageType,
      fields: {_kId: id, _kKind: _kFinal},
      beats: [
        if (fin != null && fin.isNotEmpty) ElemStepBeat(speech: '정답은 $fin 이에요.'),
        if (s.explanation.isNotEmpty) ElemStepBeat(speech: s.explanation.join('\n')),
      ],
    ));
  }
  if (steps.isEmpty) {
    steps.add(const ElemConceptStep(
      title: '비어 있음',
      beats: [ElemStepBeat(speech: '대본에 내용이 없어요.')],
    ));
  }
  final plan = ElemLessonPlan(
    unitId: 'math_script_lab',
    treeId: 'math_script_lab',
    title: s.title.isEmpty ? '수학 대본' : s.title,
    steps: steps,
  );
  return MathScriptAdapted._(id, plan);
}

ElemStepBeat _beatOf(MathScript s, ScriptStep st) {
  switch (st.kind) {
    case StepKind.card:
      final t = st.text.isNotEmpty ? st.text : (s.cards[st.cardId]?.text ?? '');
      return ElemStepBeat(speech: t);
    case StepKind.horong:
      return ElemStepBeat(speech: st.text);
    case StepKind.question:
      if (!st.hasChoices || st.answer == null || st.answer! < 0 || st.answer! >= st.choices.length) {
        return ElemStepBeat(speech: st.text, student: mathScriptQuestionAsStudent);
      }
      final choices = [for (final c in st.choices) c.text];
      return ElemStepBeat(
        prompt: ElemStepPrompt(
          question: st.text,
          answer: choices[st.answer!],
          choices: choices,
          reactions: {
            for (final c in st.choices)
              if (c.reaction != null && c.reaction!.isNotEmpty) c.text: c.reaction!,
          },
          // 보기를 다 눌러 볼 수 있게(오답만 남기면 정답이 저절로 나오는 일 없이) 보기 수만큼 기회를 준다.
          maxTries: choices.length,
        ),
      );
  }
}

/// 장면 [beat] 의 왼쪽 칠판. [resolved] 이면 물음 뒤 칠판([ScriptStep.afterLeft]).
/// [pageIndex] 가 null 이면 문제 페이지(칠판 없음), [final_] 이면 마지막 쪽의 마지막 칠판.
LeftState mathScriptLeftState(MathScript s, int? pageIndex, int beat, {bool resolved = false}) {
  if (pageIndex == null || pageIndex < 0 || pageIndex >= s.pages.length) return LeftState.empty;
  final page = s.pages[pageIndex];
  if (page.steps.isEmpty) return page.initialLeft;
  final st = page.steps[beat.clamp(0, page.steps.length - 1)];
  if (resolved && st.hasChoices && st.afterLeft != null) return st.afterLeft!;
  return st.left;
}

LeftState _lastLeft(MathScript s) {
  for (var p = s.pages.length - 1; p >= 0; p--) {
    final page = s.pages[p];
    if (page.steps.isEmpty) continue;
    final st = page.steps.last;
    return st.afterLeft ?? st.left;
  }
  return LeftState.empty;
}

bool _registered = false;

/// `mathScript` 페이지 형식을 ElemPageRegistry 에 더한다(이미 했으면 건너뜀).
void registerMathScriptPageType() {
  if (_registered) return;
  _registered = true;
  ElemPageRegistry.registerExtra(mathScriptPageType, buildMathScriptPage);
}

/// 학습소 대화 틀(buildElemPageDialogue)을 그대로 쓰고 왼쪽 칠판만 바꿔 끼운다.
Widget buildMathScriptPage(ElemPageContext c) {
  final s = _scripts[c.field(_kId)];
  Widget board() {
    if (s == null) return const SizedBox.shrink();
    switch (c.field(_kKind)) {
      case _kProblem:
        return MathScriptProblemBoard(script: s);
      case _kFinal:
        return LeftGraphPanel(key: const ValueKey('ms-left-final'), state: _lastLeft(s));
      default:
        final p = int.tryParse(c.field(_kPage));
        return LeftGraphPanel(
          key: ValueKey('ms-left-$p-${c.beatIndex}-${c.resolved}'),
          state: mathScriptLeftState(s, p, c.beatIndex, resolved: c.resolved),
        );
    }
  }

  return buildElemPageDialogue(ElemPageContext(
    step: c.step,
    stepIndex: c.stepIndex,
    beatIndex: c.beatIndex,
    board: board,
    chat: c.chat,
    figure: c.figure,
    aidLeft: c.aidLeft,
    resolved: c.resolved,
  ));
}

/// 문제 페이지의 왼쪽: 문제 + 〈보기〉 카드(길면 스크롤).
class MathScriptProblemBoard extends StatelessWidget {
  const MathScriptProblemBoard({super.key, required this.script});
  final MathScript script;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const ValueKey('ms-problem-board'),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7CCC8)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: ProblemCard(script: script),
      ),
    );
  }
}
