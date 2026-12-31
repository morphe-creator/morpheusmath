/// 학습 자유이용권 과목 목록: 지금 앱에 있는 새 학습소를 모두 같은 규격으로 등록한다.
///
/// | 학습소 | 과목 id | 학교급(단원가) |
/// | --- | --- | --- |
/// | 초등 과학(초1~초6) | `elem_sci_g<학년>` | 초등 60 |
/// | 초등 사회(초3~초6) | `elem_soc_g<학년>` | 초등 60 |
/// | 중등 과학(새 23단원, 중1~중3) | `mid_sci_v2_g<학년>` | 중등 80 |
/// | 중등 과학(이전 판, 중1~중3) | `mid_sci_g<학년>` | 중등 80 |
/// | 중등 사회(사회① · ②) | `mid_soc_c<과목>` | 중등 80 |
/// | 고등 통합과학(1 · 2) | `high_int_sci_g<과목>` | 고등 100 |
/// | 고등 사회학습소 10과목(67단원) | `high_soc_v2.<과목>` | 고등 100 |
/// | 고등 선택과학 5과목(물리학Ⅰ · 화학Ⅰ · 생명과학Ⅰ · 지구과학Ⅰ · 역학과 에너지, 30단원) | `high_sci_v2.<과목>` | 고등 100 |
/// | 중등 국어문법 | `korean_grammar_mid` | 중등 80 |
///
/// 2026-12-05: 초등 · 중등 과학/사회는 만능별 대단원 가격(초등 150 · 중등 180, `universal: true`).
/// 고등 · 국어는 옛 하늘별 가격 그대로.
///
/// 새 학습소(고등 선택과학 4과목 · 역학과 에너지 · 중등 수학 심화 등)는
/// [LearningPassSubject] 를 하나 만들어 [LearningPassCatalog.register] 하고, 단원을 열 때
/// `ensureLearningPassUnit` 만 부르면 된다. 머리띠에는 `LearningPassChip` 을 둔다.
library;

import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_learning_pass.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/high_integrated/data/high_int_science_catalog.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_learning_pass.dart';
import 'package:morpheusmath/features/science/high_sci_v2/app/high_sci_v2_subjects.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart' as msci;
import 'package:morpheusmath/features/science/mid_sci_v2/units/catalog.dart' as msci_units;
import 'package:morpheusmath/features/science/middle/data/mid_science_catalog.dart';
import 'package:morpheusmath/features/social/elementary/data/elem_social_courses.dart';
import 'package:morpheusmath/features/social/high_v2/app/high_social_v2_tracks.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';

abstract final class LearningPassSubjects {
  static final Map<String, LearningPassSubject> _cache = {};

  static LearningPassSubject _memo(String id, LearningPassSubject Function() build) =>
      _cache.putIfAbsent(id, build);

  // ───────── 과학 ─────────

  static LearningPassSubject elemScience(int grade) => _memo('elem_sci_g$grade', () {
        final c = ElemScienceCourses.byGrade(grade)!;
        return LearningPassSubject(
          id: 'elem_sci_g$grade',
          title: '초$grade 과학',
          tier: LearningPassTier.elementary,
          unitIds: [for (final u in c.units) u.id],
          unitTitles: {for (final u in c.units) u.id: u.title},
          universal: true,
          ledgerCategory: StarLedgerCategory.scienceLesson,
        );
      });

  static LearningPassSubject midScienceV2(int grade) => _memo('mid_sci_v2_g$grade', () {
        final idx = msci.sciUnitsOfGrade(grade);
        return LearningPassSubject(
          id: 'mid_sci_v2_g$grade',
          supportsWorksheet: true,
          title: '중$grade 과학',
          tier: LearningPassTier.middle,
          unitIds: [for (final i in idx) msci.sciUnitId(i)],
          unitTitles: {for (final i in idx) msci.sciUnitId(i): msci_units.allUnits[i].title},
          universal: true,
          ledgerCategory: StarLedgerCategory.scienceLesson,
        );
      });

  static LearningPassSubject midScienceLegacy(int grade) => _memo('mid_sci_g$grade', () {
        final g = MidSciCatalog.grade(grade);
        return LearningPassSubject(
          id: 'mid_sci_g$grade',
          title: '중$grade 과학',
          tier: LearningPassTier.middle,
          unitIds: [for (final u in g.units) u.id],
          unitTitles: {for (final u in g.units) u.id: u.title},
          universal: true,
          ledgerCategory: StarLedgerCategory.scienceLesson,
        );
      });

  static LearningPassSubject highIntegratedScience(int grade) =>
      _memo('high_int_sci_g$grade', () {
        final g = HighIntSciCatalog.grade(grade);
        return LearningPassSubject(
          id: 'high_int_sci_g$grade',
          supportsWorksheet: true,
          title: '통합과학$grade',
          tier: LearningPassTier.high,
          unitIds: [for (final u in g.units) u.id],
          unitTitles: {for (final u in g.units) u.id: u.title},
          ledgerCategory: StarLedgerCategory.scienceLesson,
        );
      });

  // ───────── 사회 ─────────

  static LearningPassSubject elemSocial(int grade) => _memo('elem_soc_g$grade', () {
        final c = ElemSocialCourses.byGrade(grade)!;
        return LearningPassSubject(
          id: 'elem_soc_g$grade',
          title: '초$grade 사회',
          tier: LearningPassTier.elementary,
          unitIds: [for (final u in c.units) u.id],
          unitTitles: {for (final u in c.units) u.id: u.title},
          universal: true,
          ledgerCategory: StarLedgerCategory.socialLesson,
        );
      });

  static LearningPassSubject midSocial(int course) => _memo('mid_soc_c$course', () {
        final c = MidSocialCourses.byCourse(course)!;
        return LearningPassSubject(
          id: 'mid_soc_c$course',
          supportsWorksheet: true,
          title: c.title,
          tier: LearningPassTier.middle,
          unitIds: [for (final u in c.units) u.id],
          unitTitles: {for (final u in c.units) u.id: u.title},
          universal: true,
          ledgerCategory: StarLedgerCategory.socialLesson,
        );
      });

  /// 고등 사회학습소 v2 과목. 단원 id는 배지(예: `통사1-01`).
  static LearningPassSubject highSocialV2(HighSocV2Subject s) =>
      _memo('high_soc_v2.${s.id}', () => LearningPassSubject(
            id: 'high_soc_v2.${s.id}',
            title: s.label,
            tier: LearningPassTier.high,
            unitIds: [for (final u in s.units) u.badge],
            unitTitles: {for (final u in s.units) u.badge: u.title},
            ledgerCategory: StarLedgerCategory.socialLesson,
          ));

  /// 고등 선택과학 v2 과목(4과목 + 역학과 에너지). 단원 id는 배지(예: `물리1-01`).
  static LearningPassSubject highScienceV2(HighSciV2Subject s) => highSciV2PassSubject(s);

  // ───────── 국어 ─────────

  static LearningPassSubject koreanGrammarMiddle() => koreanGrammarMiddlePassSubject();

  /// 지금 앱에 있는 모든 학습 자유이용권 과목.
  static List<LearningPassSubject> all() => [
        for (final c in ElemScienceCourses.all) elemScience(c.grade),
        for (final c in ElemSocialCourses.all) elemSocial(c.grade),
        for (final g in const [1, 2, 3]) midScienceV2(g),
        for (final g in MidSciCatalog.grades) midScienceLegacy(g.grade),
        for (final c in MidSocialCourses.all) midSocial(c.course),
        for (final g in HighIntSciCatalog.grades) highIntegratedScience(g.grade),
        for (final s in highSocV2Subjects) highSocialV2(s),
        for (final s in highSciV2Subjects) highScienceV2(s),
        koreanGrammarMiddle(),
        ...newClassroomPassSubjects(),
      ];

  /// 앱 시작 때 한 번 부른다(여러 번 불러도 같다).
  static void registerAll() => LearningPassCatalog.registerAll(all());
}
