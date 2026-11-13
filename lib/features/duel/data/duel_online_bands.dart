import 'package:morpheusmath/features/duel/data/duel_question_factory.dart';
import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

/// 온라인 채널의 출제 범위. 채널 안에서는 단원을 다시 고르지 않는다.
///
/// 학년군은 `curriculum_placement.dart`의 초등 수와 연산 구분을 따른다.
/// 시각 받아올림·문장제·개념 설명·방정식·비와 비율·10단 이상 구구단은 넣지 않는다.
abstract final class DuelOnlineBands {
  static const foundation = <String>[
    'add_01',
    'add_02',
    'add_04',
    'add_05',
    'add_06',
    'add_08',
    'add_09',
    'add_10',
    'sub_01',
    'sub_02',
    'sub_03',
    'sub_04',
    'sub_05',
    'sub_06',
    'sub_07',
    'sub_08',
    'sub_09',
    'sub_10',
    'mul_02',
    'mul_03',
    'mul_04',
    'mul_05',
    'mul_06',
    'mul_07',
    'mul_08',
    'mul_09',
  ];

  static const standard = <String>[
    'add_11',
    'add_12',
    'add_13',
    'add_14',
    'add_15',
    'add_16',
    'add_17',
    'sub_11',
    'sub_12',
    'sub_13',
    'sub_14',
    'sub_15',
    'sub_16',
    'sub_17',
    'E-ADD-20',
    'E-ADD-21',
    'E-ADD-23',
    'E-SUB-20',
    'div_02',
    'div_03',
    'div_04',
    'div_05',
    'div_06',
    'div_07',
    'div_08',
    'div_09',
    'div_adv_01',
    'div_adv_02',
    'div_adv_03',
    'div_adv_04',
    'E-MUL-10',
    'E-DIV-10',
  ];

  static const advanced = <String>[
    'add_18',
    'add_19',
    'add_20',
    'sub_18',
    'sub_19',
    'sub_20',
    'E-DM-01',
    'E-DM-02',
    'E-DM-03',
    'E-DD-01',
    'E-DD-02',
    'E-DD-03',
    'E-FM-02',
    'E-FM-03',
    'E-FM-04',
    'E-FM-05',
    'E-FM-07',
    'E-FD-01',
    'E-FD-02',
    'E-FD-03',
    'E-FD-04',
    'E-FD-05',
    'E-NUM-03',
    'E-NUM-07',
    'E-NUM-08',
  ];

  static List<String> stageIds(DuelOnlineBand band) => switch (band) {
    DuelOnlineBand.foundation => foundation,
    DuelOnlineBand.standard => standard,
    DuelOnlineBand.advanced => advanced,
  };

  static List<DuelQuestion> build({
    required DuelOnlineBand band,
    int count = DuelOnlineSettings.defaultQuestionCount,
    int seed = 0,
  }) {
    return DuelQuestionFactory.build(
      subject: HomeworkSubject.math,
      stageIds: stageIds(band),
      count: count,
      seed: seed,
    );
  }
}
