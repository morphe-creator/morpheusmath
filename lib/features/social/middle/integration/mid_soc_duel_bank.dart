/// 대결실 ↔ 중등 사회①·②(20단원).
///
/// - 대결 사회 나무 끝에 「중등 사회① · 사회②」 구역을 붙이고, 단원 = 스테이지(`ms1-01` … `ms2-10`).
/// - 문항: 단원 5지선다 16문항을 4지선다로 줄인 [MidSocQuizPool] 문항(보기 중복 없음, 정답 검증).
///   방마다 보기 섞기·내용 중복 제거는 [DuelQuestionFactory]가 통합사회 문항과 똑같이 한다.
library;

import 'package:morpheusmath/features/social/data/social_integrated_unit2.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

import 'mid_soc_quiz_pool.dart';

abstract final class MidSocDuelBank {
  static const String zoneId = 'mid_soc';
  static const String zoneTitle = '중등 사회① · 사회②';

  static bool owns(String stageId) => MidSocQuizPool.isUnitId(stageId);

  static final Map<String, List<SocialQuestion>> _cache = {};

  static List<SocialQuestion> itemsFor(String stageId) {
    if (!owns(stageId)) return const [];
    return _cache.putIfAbsent(
      stageId,
      () => [
        for (final q in MidSocQuizPool.itemsOfUnitId(stageId))
          SocialQuestion(
            id: q.id,
            group: '중등 ${MidSocialCourses.byCourse(q.unit.course)?.title ?? '사회'}',
            prompt: q.question,
            choices: q.choices,
            answerIndex: q.correctIndex,
            explanation: q.explain,
          ),
      ],
    );
  }

  static String courseNodeId(int course) => '$zoneId:soc$course';

  /// 「중등 사회① · 사회②」 구역 하나 → 사회① · 사회② → 단원(번호를 붙여 구역 안에서 겹치지 않는다).
  static List<HomeworkTreeNode> zones() {
    final courses = <HomeworkTreeNode>[
      for (final c in MidSocialCourses.all)
        HomeworkTreeNode(
          id: courseNodeId(c.course),
          titleKo: c.title,
          detailKo: '중등 사회 학습소 · ${c.units.length}단원',
          children: [
            for (final u in c.units)
              if (itemsFor(u.id).length >= 4)
                HomeworkTreeNode(id: u.id, titleKo: '${u.number}. ${u.title}'),
          ],
        ),
    ];
    final usable = [for (final c in courses) if (c.children.isNotEmpty) c];
    if (usable.isEmpty) return const [];
    final units = usable.fold<int>(0, (n, c) => n + c.children.length);
    return [
      HomeworkTreeNode(
        id: zoneId,
        titleKo: zoneTitle,
        detailKo: '중등 사회 학습소 · $units단원',
        children: usable,
      ),
    ];
  }
}
