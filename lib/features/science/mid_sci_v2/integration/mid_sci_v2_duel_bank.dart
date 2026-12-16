/// 대결실 ↔ 중등 과학(새 23단원).
///
/// - 대결 과학 나무 끝에 「중1 · 중2 · 중3 과학」 구역을 붙이고, 단원 = 스테이지(`mid_sci_v2_u01` …).
/// - 문항: 단원 데이터의 개념대화 · 분류 놀이 · 심화 질문(글만으로 푸는 객관식, 표 자료 문항 제외).
///   보기 섞기·중복 제거·씨앗 고정은 [DuelQuestionFactory]가 과학 문항과 똑같이 한다.
library;

import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

import '../quiz_bank.dart';
import '../units/catalog.dart';

abstract final class MidSciV2DuelBank {
  static bool owns(String stageId) => sciUnitIndexOf(stageId) != null;

  static final Map<int, List<SciencePredictItem>> _cache = {};

  static List<SciencePredictItem> itemsFor(String stageId) {
    final i = sciUnitIndexOf(stageId);
    if (i == null) return const [];
    return _cache.putIfAbsent(
      i,
      () => [
        for (final q in sciQuizItemsOf(i, withPassage: false))
          SciencePredictItem(id: q.id, question: q.question, choices: q.choices, correctIndex: q.correct, why: q.explain),
      ],
    );
  }

  static String zoneId(int grade) => 'mid_sci_v2_g$grade';

  /// 중1 · 중2 · 중3 구역 (단원 이름 앞에 번호를 붙여 구역 안에서 겹치지 않는다).
  static List<HomeworkTreeNode> zones() => [
        for (final g in const [1, 2, 3])
          HomeworkTreeNode(
            id: zoneId(g),
            titleKo: '중$g 과학',
            detailKo: '중등 과학 학습소 · ${sciUnitsOfGrade(g).length}단원',
            children: [
              for (final i in sciUnitsOfGrade(g))
                HomeworkTreeNode(id: sciUnitId(i), titleKo: '${i + 1}. ${sciPlain(allUnits[i].title) ?? allUnits[i].title}'),
            ],
          ),
      ];
}
