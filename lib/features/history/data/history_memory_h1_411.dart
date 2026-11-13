import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 411 암기.
class HistoryMemoryH1411 {
  HistoryMemoryH1411._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-411-01' => _t01,
    'HST1-411-02' => _t02,
    'HST1-411-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '국제 연합 1945 ≠ 국제 연맹',
      '냉전=직접 전쟁 없는 대립',
      '광복=독립운동 + 연합국 승리(8. 15.)',
    ],
    examples: [
      '카이로=최초 약속(앞 장)',
      '얄타 ≠ 독립의 첫 문서',
      '6·25=뒤 장',
    ],
    mustRemember: [
      '[조심하기] 전후의 평화 기구는 국제 연합입니다. 국제 연맹이 아닙니다.',
      '광복은 독립운동과 연합국의 승리가 겹친 날입니다.',
      '냉전은 직접 전쟁 없는 진영 대립입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-411-01-M-1',
        question: '제2차 세계 대전 뒤 전쟁 방지를 위해 세운 기구는?',
        choices: [
          '국제 연합',
          '국제 연맹',
          '통감부',
          '조선 총독부',
        ],
        correctIndex: 0,
        whyPoints:
            '연합 1945.\n'
            '연맹=제1차 대전 뒤.',
        why:
            '국제 연맹의 해체와 국제 연합의 출범을 구분합니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '38도선=미국 제안·무장 해제 ≠ 소련 제안 / ≠ 휴전선',
      '남=직접 군정·총독부 유지 / 북=간접·인민 위원회',
      '미군정=인공·임정 불인정',
    ],
    examples: [
      '김구=개인 자격 귀국',
      'UN이 38도를 그은 것 아님',
      '신탁=다음 장',
    ],
    mustRemember: [
      '38도선은 미국이 제안한 임시 경계입니다.',
      '미군정은 남한을 직접 통치하고 총독부 조직을 유지했습니다.',
      '미군정은 인공과 임정을 인정하지 않았습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-411-02-M-1',
        question: '미군과 소련군이 한반도를 나눈 경계는?',
        choices: [
          '북위 38도선',
          '휴전선',
          '17도선',
          '압록강',
        ],
        correctIndex: 0,
        whyPoints:
            '38도 이남=미, 이북=소.\n'
            '휴전선=6·25 뒤.',
        why:
            '무장 해제의 임시선이 분단의 선이 됩니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '건준=여운형·안재홍 ← 건국 동맹',
      '인공 1945. 9. ← 건준 개편, 미군정 불인정',
      '독촉=이승만 ≠ 김구 / 한민당=송진우·김성수',
    ],
    examples: [
      '김성수 ≠ 건준',
      '김구=한국 독립당·개인 자격',
      '신탁=다음 장',
    ],
    mustRemember: [
      '[조심하기] 건준은 여운형과 안재홍입니다. 김성수가 아닙니다.',
      '[조심하기] 독립 촉성 중앙 협의회는 이승만입니다. 김구가 아닙니다.',
      '[조심하기] 인공은 건준이 선포한 이름입니다. 미군정이 세운 나라가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-411-03-M-1',
        question: '광복 직후 여운형·안재홍이 좌우를 모아 세운 단체는?',
        choices: [
          '조선 건국 준비 위원회',
          '한국 민주당',
          '독립 촉성 중앙 협의회',
          '통감부',
        ],
        correctIndex: 0,
        whyPoints:
            '건준=여운형·안재홍.\n'
            '한민당=송진우·김성수.',
        why:
            '건국 동맹이 거리의 위원회로 나온 자리입니다.',
      ),
    ],
  );
}
