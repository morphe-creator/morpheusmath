import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/social/domain/ethics_concept_units.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/presentation/social_concept_dialogue.dart';

/// 대화 원고는 별도로 보고, 이용권은 기존 생활과 윤리 단원의 것을 그대로 사용한다.
class HighEthicsDialogueCatalog extends StatelessWidget {
  const HighEthicsDialogueCatalog({
    super.key,
    required this.subject,
    required this.startedUnits,
  });

  final HighSocV2Subject subject;
  final Map<String, int> startedUnits;

  static bool get hasLessons =>
      ethicsConceptPassUnits.keys.any((id) => socialConceptPlan(id) != null);

  @override
  Widget build(BuildContext context) {
    final lessons = [
      for (final entry in ethicsConceptPassUnits.entries)
        if (socialConceptPlan(entry.key) case final plan?)
          (plan: plan, passUnit: entry.value),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('생활과 윤리 · 호롱이 개념 대화')),
      body: ListView.separated(
        itemCount: lessons.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          return ListTile(
            key: ValueKey('ethicsConcept_${lesson.plan.unitId}'),
            leading: CircleAvatar(
              child: Text(lesson.plan.unitId.split('-').last),
            ),
            title: Text(lesson.plan.title),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () async {
              final ok = await ensureLearningPassUnit(
                context,
                subject: LearningPassSubjects.highSocialV2(subject),
                unitId: lesson.passUnit,
                started: (startedUnits[lesson.passUnit] ?? 0) > 0,
                accent: subject.color,
              );
              if (!ok || !context.mounted) return;
              final navigator = Navigator.of(context);
              await navigator.push<void>(
                MaterialPageRoute(
                  builder: (_) => SocialConceptDialogueScreen(
                    title: lesson.plan.title,
                    plan: lesson.plan,
                    finishLabel: '개념 목록으로',
                    onFinish: () => navigator.pop(),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
