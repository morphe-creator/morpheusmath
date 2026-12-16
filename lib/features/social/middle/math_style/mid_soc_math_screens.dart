/// 중등 사회 — 수학학습소 흐름 노드 화면: 수학 개념 틀 · 두 번 풀이를 그대로 쓴다(호롱이 얼굴만 중등 사회 것으로).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart' show ElemBaseTextScale;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_two_pass_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/social/middle/domain/mid_social_models.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_soc_horong_face.dart';

import 'mid_soc_math_style.dart';
import 'mid_soc_quiz.dart';

/// 사회 학습 화면 기본 글자 배율(호롱 대사 · 개념 본문 · 보기). 2026-12-05 사용자 요청으로 약 12% 줄임. 그림 안 글자는 그대로.
const double kMidSocBaseTextScale = 0.88;

Widget _withHorong(Widget child) => ElemBaseTextScale(scale: kMidSocBaseTextScale, chipAtEnd: true, child: ElemHollongFaceScope(asset: kMidSocHorongAvatar, child: child));

String _title(MidSocialUnit u, MidSocMathNode n) => n.kind == MidSocMathKind.wrap ? '${u.title} · ${n.label}' : '${u.title} · ${n.session} ${n.label}';

/// 문제 풀이 화면도 같은 기본 글자 배율로 줄인다.
Widget _scaled(BuildContext context, Widget child) {
  final mq = MediaQuery.of(context);
  return MediaQuery(data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1.0) * kMidSocBaseTextScale)), child: child);
}

/// 노드 하나의 화면. [onFinished]는 끝까지 마쳤을 때(진도 저장 · 지도로 돌아가기).
Widget midSocMathNodeScreen(MidSocialUnit u, MidSocMathNode n, {VoidCallback? onFinished}) => switch (n.kind) {
      MidSocMathKind.concept || MidSocMathKind.wrap => MidSocMathConceptScreen(unit: u, node: n, onFinished: onFinished),
      MidSocMathKind.problem => MidSocMathProblemScreen(unit: u, node: n, onFinished: onFinished),
      MidSocMathKind.quiz || MidSocMathKind.practice => Builder(
          builder: (context) => _scaled(context, MidSocQuizScreen(
            title: '${u.title} · ${n.label}',
            unitId: u.id,
            wrongNoteSubject: 'mid_soc_c${u.course}',
            bank: n.bank!(),
            concept: n.concept,
            accent: midSocCourseAccent(u.course),
            onFinished: (stars) {
              if (stars > 0) onFinished?.call();
            },
          )),
        ),
    };

/// 들어가기 연관 개념 O/X(앞 단원 · 앞 학년). 개념 틀 그대로, 문장마다 답하면 호롱이 까닭 한 줄.
Widget midSocPrereqScreen(MidSocialUnit u, MidSocMathStyle style, {VoidCallback? onFinished}) => Builder(
      builder: (context) => _withHorong(ElemStepConceptView(
        key: const ValueKey('midSocPrereq'),
        title: '${u.title} · 들어가기 O/X',
        plan: style.prereq!(),
        finishLabel: '단원 지도로',
        onFinish: onFinished ?? () => Navigator.of(context).maybePop(),
        showRightScale: false,
        koreanSteps: true,
        wideChoices: true,
      )),
    );

/// 개념 · 최종정리: 수학 개념 틀([ElemStepConceptView]) 그대로.
class MidSocMathConceptScreen extends StatelessWidget {
  const MidSocMathConceptScreen({super.key, required this.unit, required this.node, this.onFinished});
  final MidSocialUnit unit;
  final MidSocMathNode node;
  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) => _withHorong(ElemStepConceptView(
        title: _title(unit, node),
        plan: node.lesson!(),
        finishLabel: node.kind == MidSocMathKind.wrap ? '단원 마치기' : '단원 지도로',
        onFinish: onFinished ?? () => Navigator.of(context).maybePop(),
        showRightScale: false,
        koreanSteps: true,
        wideChoices: true,
        figureCanAdvance: true,
      ));
}

/// 문제: 두 번 풀이 → 같은 문제 직접 풀기.
class MidSocMathProblemScreen extends StatefulWidget {
  const MidSocMathProblemScreen({super.key, required this.unit, required this.node, this.onFinished, this.initialPhase = 0});
  final MidSocialUnit unit;
  final MidSocMathNode node;
  final VoidCallback? onFinished;

  /// 0 = 두 번 풀이, 1 = 직접 풀기(미리보기 · 시험용).
  final int initialPhase;

  @override
  State<MidSocMathProblemScreen> createState() => _MidSocMathProblemScreenState();
}

class _MidSocMathProblemScreenState extends State<MidSocMathProblemScreen> {
  late int _phase = widget.initialPhase;

  @override
  Widget build(BuildContext context) {
    final tp = widget.node.twoPass!;
    final title = _title(widget.unit, widget.node);
    if (_phase == 0) {
      return _withHorong(ElemPageScaffold(
        key: const ValueKey('midSocTwoPass'),
        title: title,
        right: '호롱이와 먼저',
        showRightScale: false,
        body: ElemTwoPassView(
          problem: tp.problem,
          guide: tp.guide,
          // 1회차 = 호롱이 걸음마다 풀어 설명, 2회차 = 같은 걸음을 물음. 학생 말풍선 없이 고른 보기만 ✓/✗ (08:02 규칙 8).
          explainFirst: true,
          studentBubble: false,
          onDone: () => setState(() => _phase = 1),
        ),
      ));
    }
    return _withHorong(ElemStepConceptView(
      key: const ValueKey('midSocSolve'),
      title: '$title · 직접 풀기',
      plan: tp.solve(),
      finishLabel: '단원 지도로',
      onFinish: widget.onFinished ?? () => Navigator.of(context).maybePop(),
      showRightScale: false,
      koreanSteps: true,
      wideChoices: true,
    ));
  }
}
