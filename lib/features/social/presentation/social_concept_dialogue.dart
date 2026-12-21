/// 사회 개념 대화형 화면 — tool/sync_concepts.dart 가 만든 [socialConceptSources] 를 읽어
/// 수학 · 중등 사회와 같은 호롱 대화 화면([ElemStepConceptView])으로 보여 준다.
/// 원고가 없거나 읽기에 실패하면 null 을 돌려, 기존 정리노트([SocialConceptSection])가 그대로 쓰인다.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_concept_comic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_text_scale.dart'
    show ElemBaseTextScale;
import 'package:morpheusmath/features/social/data/social_concept_sources.g.dart';
import 'package:morpheusmath/features/social/domain/social_concept_txt.dart'
    show kSocialImageFigure;
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap_view.dart';

/// 사회 개념 화면 기본 글자 배율. 수학 개념 화면과 같은 1.0(2026-12-16, 0.88에서 올림).
const double kSocialConceptTextScale = 1.0;

void registerSocialConceptFigures() {
  registerConceptComicFigure();
  ElemExternalFigureNames.add(kSocialImageFigure);
  if (ElemExternalFigures.has(kSocialImageFigure)) return;
  ElemExternalFigures.register(
    kSocialImageFigure,
    (context, figure) => SocialConceptImage(figure: figure),
  );
}

final Map<String, ElemLessonPlan?> _planCache = {};

/// [unitId] 의 대화 원고 계획. 원고가 없거나 읽지 못하면 null.
ElemLessonPlan? socialConceptPlan(String unitId) {
  if (_planCache.containsKey(unitId)) return _planCache[unitId];
  final src = socialConceptSources[unitId];
  ElemLessonPlan? plan;
  if (src != null) {
    registerSocialConceptFigures();
    try {
      final lessons = ElemConceptMarkdown.parseDocument(
        splitConceptRecap(src).body,
      );
      for (final l in lessons) {
        final p = l.plan;
        if (p != null && p.steps.isNotEmpty) {
          plan = p;
          break;
        }
      }
    } on FormatException catch (e) {
      debugPrint('사회 대화 원고($unitId)를 읽지 못해 정리노트로 보여요: ${e.message}');
    }
  }
  return _planCache[unitId] = plan;
}

final Map<String, ConceptRecap?> _recapCache = {};

/// [unitId] 원고 끝의 `## 마지막 정리`(되묻기 정리). 없거나 읽지 못하면 null.
/// 되묻기는 본편 물음이 아니라서 점수 · 구슬 · 진도에 세지 않는다.
ConceptRecap? socialConceptRecap(String unitId) {
  if (_recapCache.containsKey(unitId)) return _recapCache[unitId];
  final src = socialConceptSources[unitId];
  return _recapCache[unitId] = src == null ? null : conceptRecapFromSource(src);
}

class SocialConceptDialogueScreen extends StatefulWidget {
  const SocialConceptDialogueScreen({
    super.key,
    required this.title,
    required this.plan,
    required this.onFinish,
    this.finishLabel = '정리노트로 돌아가기',
    this.recap,
    this.useUnitRecap = true,
    this.recapImageBuilder,
  });

  final String title;
  final ElemLessonPlan plan;
  final VoidCallback onFinish;
  final String finishLabel;

  /// 본편 뒤에 보여 줄 마지막 정리. null 이면 [useUnitRecap] 일 때 단원 원고에서 찾는다.
  final ConceptRecap? recap;
  final bool useUnitRecap;
  final Widget Function(BuildContext, String)? recapImageBuilder;

  @override
  State<SocialConceptDialogueScreen> createState() =>
      _SocialConceptDialogueScreenState();
}

class _SocialConceptDialogueScreenState
    extends State<SocialConceptDialogueScreen> {
  var _inRecap = false;

  ConceptRecap? get _recap =>
      widget.recap ??
      (widget.useUnitRecap ? socialConceptRecap(widget.plan.unitId) : null);

  @override
  Widget build(BuildContext context) {
    final recap = _recap;
    if (recap != null && _inRecap) {
      return ElemBaseTextScale(
        scale: kSocialConceptTextScale,
        chipAtEnd: true,
        child: ConceptRecapView(
          title: widget.title,
          recap: recap,
          imageBuilder: widget.recapImageBuilder,
          finishLabel: widget.finishLabel,
          onFinish: widget.onFinish,
          onBack: () => setState(() => _inRecap = false),
        ),
      );
    }
    return ElemBaseTextScale(
      scale: kSocialConceptTextScale,
      chipAtEnd: true,
      child: ElemStepConceptView(
        title: widget.title,
        plan: widget.plan,
        finishLabel: recap == null ? widget.finishLabel : kConceptRecapHeading,
        onFinish: recap == null
            ? widget.onFinish
            : () => setState(() => _inRecap = true),
        showRightScale: false,
        koreanSteps: true,
        wideChoices: true,
        accumulateDialogue: true,
        figureCanAdvance: true,
      ),
    );
  }
}

/// 사진 그림(무손실 webp 등) + 코드로 얹는 라벨. 인자: `경로[,x:y:글 …]` (x·y 는 그림 칸의 %).
class SocialConceptImage extends StatelessWidget {
  const SocialConceptImage({super.key, required this.figure});

  final ElemExternalFigure figure;

  @override
  Widget build(BuildContext context) {
    final args = figure.args;
    if (args.isEmpty)
      return const Center(child: Icon(Icons.image_not_supported_outlined));
    final labels = <(double, double, String)>[];
    for (final a in args.skip(1)) {
      final p = a.split(':');
      if (p.length < 3) continue;
      final x = double.tryParse(p[0]);
      final y = double.tryParse(p[1]);
      if (x == null || y == null) continue;
      labels.add((x, y, p.sublist(2).join(':')));
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          args.first,
          semanticLabel: figure.caption.isEmpty ? null : figure.caption,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.broken_image_outlined, size: 40)),
        ),
        for (final (x, y, text) in labels)
          Align(
            alignment: Alignment(x / 50 - 1, y / 50 - 1),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF5B6B7A)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF243447),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
