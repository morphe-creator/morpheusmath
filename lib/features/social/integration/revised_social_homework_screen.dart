import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/social/data/school_record_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';
import 'package:morpheusmath/features/social/middle/integration/mid_soc_quiz_pool.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

import 'revised_social_3f.dart';

class RevisedSocialHomeworkScreen extends ConsumerStatefulWidget {
  const RevisedSocialHomeworkScreen({
    super.key,
    required this.stageId,
    required this.assignmentId,
  });

  final String stageId;
  final String assignmentId;

  @override
  ConsumerState<RevisedSocialHomeworkScreen> createState() =>
      _RevisedSocialHomeworkScreenState();
}

class _RevisedSocialHomeworkScreenState
    extends ConsumerState<RevisedSocialHomeworkScreen> {
  late final List<AssessmentItem> _items = _paper();

  List<AssessmentItem> _paper() {
    final rng = Random(MidSocQuizPool.stableSeed(widget.assignmentId));
    final bank = RevisedSocial3F.itemsFor(widget.stageId).toList()
      ..shuffle(rng);
    return [
      for (final item in bank.take(10))
        AssessmentItem(
          id: item.id,
          prompt: item.prompt,
          options: item.choices,
          correctOption: item.answerIndex,
          explanation: item.explanation,
          material: item.source?.isNotEmpty == true
              ? (_) => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(item.source!),
                )
              : null,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final title = RevisedSocial3F.titleFor(widget.stageId);
    if (title == null || _items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('사회 숙제')),
        body: const Center(child: Text('이 단원의 사회 문제를 불러오지 못했어요.')),
      );
    }
    return AssessmentScreen(
      heading: '사회 숙제',
      unit: title,
      subjectAccent: PaperTokens.socialAccent,
      subjectBadge: '사회',
      mode: AssessmentMode.practice1,
      items: _items,
      onCompleted: (correct, total) => unawaited(
        recordSchoolLesson(
          ref,
          subject: HomeworkSubject.social.wire,
          stageId: widget.stageId,
          correct: correct,
          total: total,
        ),
      ),
    );
  }
}
