import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/middle/integration/mid_soc_duel_bank.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

import 'revised_high_social_bank.dart';

abstract final class RevisedSocial3F {
  static const integratedCourses = ['통합사회1', '통합사회2'];
  static const electives = ['사회와 문화', '경제', '동아시아 역사 기행', '세계사'];

  static bool owns(String id) =>
      MidSocDuelBank.owns(id) || revisedHighSocialUnits.containsKey(id);

  static List<SocialQuestion> itemsFor(String id) => MidSocDuelBank.owns(id)
      ? MidSocDuelBank.itemsFor(id)
      : revisedHighSocialUnits[id]?.items ?? const [];

  static String? titleFor(String id) =>
      MidSocialCourses.unitById(id)?.title ?? revisedHighSocialUnits[id]?.title;

  static String? integratedConceptId(String id) =>
      revisedHighSocialUnits.containsKey(id) && id.startsWith('rev-social:INT')
      ? id.substring('rev-social:'.length)
      : null;

  static Iterable<String> unitsFor(String course) sync* {
    for (final entry in revisedHighSocialUnits.entries) {
      if (entry.value.course == course && entry.value.items.isNotEmpty) {
        yield entry.key;
      }
    }
  }

  static List<HomeworkTreeNode> zones() => [
    ...MidSocDuelBank.zones(),
    for (final course in [...integratedCourses, ...electives])
      HomeworkTreeNode(
        id: 'rev-social-course:$course',
        titleKo: course,
        detailKo: '개정 사회 학습소',
        children: [
          for (final id in unitsFor(course))
            HomeworkTreeNode(id: id, titleKo: titleFor(id)!),
        ],
      ),
  ];
}
