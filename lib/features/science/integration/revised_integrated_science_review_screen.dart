import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart'
    show registerSocialConceptFigures;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_step_concept_view.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_txt.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_lab.dart';

/// 진단 통지표에서 새 학습소의 같은 단원 개념으로 연다.
class RevisedIntegratedScienceReviewScreen extends StatefulWidget {
  const RevisedIntegratedScienceReviewScreen({super.key, required this.unitId});

  final String unitId;

  @override
  State<RevisedIntegratedScienceReviewScreen> createState() =>
      _RevisedIntegratedScienceReviewScreenState();
}

class _RevisedIntegratedScienceReviewScreenState
    extends State<RevisedIntegratedScienceReviewScreen> {
  Future<ElemLessonPlan?>? _lesson;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lesson ??= loadScienceTxtCatalog(DefaultAssetBundle.of(context)).then((c) {
      for (final plan in c.plans) {
        if (plan.unitId == widget.unitId) {
          registerScienceExperimentPage();
          registerSocialConceptFigures();
          return withScienceExperiments(plan, c.experimentDesigns);
        }
      }
      return null;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _lesson,
    builder: (context, snap) {
      final lesson = snap.data;
      if (lesson != null) {
        return ElemStepConceptView(
          title: lesson.title,
          plan: lesson,
          accumulateDialogue: true,
          wrapChoices: true,
          stepPicker: true,
          showRightScale: MediaQuery.sizeOf(context).width >= 620,
          finishLabel: '통지표로 돌아가기',
          onFinish: () => Navigator.of(context).maybePop(),
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('통합과학 개념 복습')),
        body: Center(
          child: snap.connectionState == ConnectionState.done
              ? const Text('이 단원의 학습 자료를 불러오지 못했어요.')
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}
