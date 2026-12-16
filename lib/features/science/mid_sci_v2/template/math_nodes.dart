/// 수학학습소 흐름 노드 화면: 수학 개념 틀 · 두 번 풀이를 그대로 쓰고, 기존 Step · 인터랙션 노드로 잇는다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_pass_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart' show ElemTextScaleDefault;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';

import 'drill.dart';
import 'screens.dart';
import 'shell.dart';
import 'spec.dart';

/// 중등 과학 호롱이 얼굴(로비 자른 그림 대신).
const kMidSciHorongFace = 'assets/images/mid_science/common/horong_avatar.webp';

Widget _withHorong(Widget child) => ElemTextScaleDefault(right: kMidSciRightScale, child: ElemHollongFaceScope(asset: kMidSciHorongFace, child: child));

/// 호롱 대사 칸 기본 글자 배율(A− 하한 0.7 · t3377u). A− / A+ 로 바꾼 값은 그대로 우선.
const kMidSciRightScale = 0.7;

/// 노드 i 의 화면(단원 지도에서 연다).
Widget mathNodeScreen(UnitSpec u, MathNode n) => switch (n.kind) {
      MathNodeKind.concept || MathNodeKind.wrap => MathConceptNodeScreen(unit: u, node: n),
      MathNodeKind.problem => MathProblemNodeScreen(unit: u, node: n),
      MathNodeKind.play => InteractionScreen(unit: u),
      MathNodeKind.drill => _withHorong(MidSciDrillScreen(unit: u, node: n)),
    };

/// 개념 · 최종정리: 수학 개념 틀([ElemStepConceptView]) 그대로.
class MathConceptNodeScreen extends StatelessWidget {
  const MathConceptNodeScreen({super.key, required this.unit, required this.node});
  final UnitSpec unit;
  final MathNode node;

  @override
  Widget build(BuildContext context) => _withHorong(ElemStepConceptView(
        title: '${unit.title} · ${node.session} ${node.label}',
        plan: node.lesson!(),
        finishLabel: node.kind == MathNodeKind.wrap ? '단원 마치기' : '단원 지도로',
        onFinish: UnitFlowScope.maybeOf(context)?.onComplete,
        showRightScale: false,
        koreanSteps: true,
        wideChoices: unit.mathStyle?.wideChoices ?? false,
        numberedChoices: true, // 시험지 형식 ① ② ③ (t3260u)
        // 과학: 갈림 카드 「알아요 · 넘어갈게요」는 곧바로 다음 대사로.
        figureCanAdvance: true,
        // 과학: 아래 단계 칩 줄 대신 상단 바 「2/4 단계 이름 ▾」(t3232u · 사회 차시 칩과 같은 방식).
        stepPicker: true,
      ));
}

/// 문제: (있으면) 두 번 풀이 → 같은 문제 직접 풀기 → 기존 Step 노드(자료 소통 → 변형 풀이).
class MathProblemNodeScreen extends StatefulWidget {
  const MathProblemNodeScreen({super.key, required this.unit, required this.node, this.initialPhase = 0});
  final UnitSpec unit;
  final MathNode node;

  /// 0 = 두 번 풀이, 1 = 직접 풀기, 2 = Step 노드(미리보기 · 테스트용).
  final int initialPhase;

  @override
  State<MathProblemNodeScreen> createState() => _MathProblemNodeScreenState();
}

class _MathProblemNodeScreenState extends State<MathProblemNodeScreen> {
  late int _phase = widget.node.twoPass == null ? 2 : widget.initialPhase;

  @override
  Widget build(BuildContext context) {
    final tp = widget.node.twoPass;
    final title = '${widget.unit.title} · ${widget.node.session} ${widget.node.label}';
    if (tp != null && _phase == 0) {
      return _withHorong(ElemPageScaffold(
        key: const ValueKey('mathTwoPass'),
        title: title,
        right: '호롱이와 먼저',
        showRightScale: false,
        body: ElemTwoPassView(
          problem: tp.problem,
          guide: tp.guide,
          onDone: () => setState(() => _phase = 1),
          // 과학: 1회차는 호롱이 걸음마다 풀어 설명(걸음마다 설명 글이 있을 때), 2회차는 같은 걸음을 묻는다.
          explainFirst: tp.guide.steps.every((s) => (s.explain ?? '').trim().isNotEmpty),
          // 과학: 말하는 사람은 호롱이 하나 — 학생 말풍선 대신 고른 보기만 표시한다.
          studentBubble: false,
          twoTapConfirm: true, // 보기 두 번 터치 확정(t3258u)
          numberedChoices: true,
        ),
      ));
    }
    if (tp != null && _phase == 1) {
      return _withHorong(ElemStepConceptView(
        key: const ValueKey('mathSolve'),
        title: '$title · 직접 풀기',
        plan: tp.solve(),
        finishLabel: '변형 문제로',
        onFinish: () => setState(() => _phase = 2),
        showRightScale: false,
        koreanSteps: true,
        wideChoices: widget.unit.mathStyle?.wideChoices ?? false,
        twoTapConfirm: true,
        numberedChoices: true,
        stepPicker: true,
      ));
    }
    return StepNodeScreen(unit: widget.unit, stepIndex: widget.node.step ?? 0);
  }
}
