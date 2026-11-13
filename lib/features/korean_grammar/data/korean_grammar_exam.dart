import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_domains.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_forest.dart';
import 'package:morpheusmath/features/korean_grammar/data/korean_grammar_practice.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

/// 국어 문법학습소 모의시험. 현재 영역의 연습문제 풀.
abstract final class KoreanGrammarExam {
  KoreanGrammarExam._();

  static List<ScienceMapZone> zonesOf(KoreanGrammarDomain domain) => [
        for (final zone in KoreanGrammarForest.zones)
          if (domain.zoneIds.contains(zone.id)) zone,
      ];

  static List<CurriculumExamScope> scopesOf(KoreanGrammarDomain domain) => [
        for (final zone in zonesOf(domain))
          CurriculumExamScope(
            id: zone.id,
            titleKo: zone.titleKo,
            subtitleKo: zone.subtitleKo,
          ),
      ];

  static List<SciencePredictItem> practicePool({
    required KoreanGrammarDomain domain,
    required Iterable<String> zoneIds,
  }) {
    final allowed = zoneIds.toSet();
    final seen = <String>{};
    final out = <SciencePredictItem>[];
    for (final zone in zonesOf(domain)) {
      if (!allowed.contains(zone.id)) continue;
      final topics = <String>{};
      for (final level in zone.levels) {
        if (!level.isPractice) continue;
        topics.add(KoreanGrammarForest.topicIdOf(level.id));
      }
      for (final topic in topics) {
        for (final item in KoreanGrammarPractice.forTopic(topic)) {
          if (item.id.isEmpty || !seen.add(item.id)) continue;
          out.add(item);
        }
      }
    }
    return out;
  }

  static CurriculumExamSetupArgs setupArgs(KoreanGrammarDomain domain) {
    return CurriculumExamSetupArgs(
      titleKo: '${domain.titleKo} 모의시험',
      subtitleKo: '현재 영역의 대단원에서 기존 연습문제를 출제합니다.',
      theme: CurriculumExamTheme.paper,
      accent: SocialStudyChrome.seal,
      scopes: scopesOf(domain),
      poolOf: (ids) => practicePool(domain: domain, zoneIds: ids),
      category: StarLedgerCategory.koreanGrammar,
      actionLabel: '국어 문법 모의시험',
      contentId: 'korean-grammar-exam-${domain.name}',
      mapRoute: AppRoutes.koreanGrammar,
    );
  }
}
