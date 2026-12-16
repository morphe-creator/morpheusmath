import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/science/integration/revised_science_3f.dart';
import 'package:morpheusmath/features/social/data/school_record_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

class RevisedScienceHomeworkScreen extends ConsumerStatefulWidget {
  const RevisedScienceHomeworkScreen({
    super.key,
    required this.stageId,
    required this.assignmentId,
  });

  final String stageId;
  final String assignmentId;

  @override
  ConsumerState<RevisedScienceHomeworkScreen> createState() =>
      _RevisedScienceHomeworkScreenState();
}

class _RevisedScienceHomeworkScreenState
    extends ConsumerState<RevisedScienceHomeworkScreen> {
  late final List<AssessmentItem> _items = _paper();

  List<AssessmentItem> _paper() {
    // Keep assigned question order stable across devices and app restarts.
    final seed = widget.assignmentId.codeUnits.fold<int>(
      17,
      (hash, code) => (hash * 31 + code) & 0x7fffffff,
    );
    final rng = Random(seed);
    final bank = RevisedScience3F.itemsFor(widget.stageId).toList()
      ..shuffle(rng);
    return [
      for (final item in bank.take(10))
        AssessmentItem(
          id: item.id,
          prompt: item.choices.first.startsWith('O ·')
              ? '다음 문장의 옳고 그름을 판단하세요.\n${item.question}'
              : item.question,
          options: item.choices,
          correctOption: item.correctIndex,
          explanation: item.why,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final title = RevisedScience3F.titleFor(widget.stageId);
    if (title == null || _items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('과학 숙제')),
        body: const Center(child: Text('이 단원의 과학 문제를 불러오지 못했어요.')),
      );
    }
    return AssessmentScreen(
      heading: '과학 숙제',
      unit: title,
      mode: AssessmentMode.practice1,
      items: _items,
      onCompleted: (correct, total) {
        unawaited(
          recordSchoolLesson(
            ref,
            subject: HomeworkSubject.science.wire,
            stageId: widget.stageId,
            correct: correct,
            total: total,
          ),
        );
      },
    );
  }
}
