import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 252 암기.
class HistoryMemoryH1252 {
  HistoryMemoryH1252._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-252-01' => _t01,
    'HST1-252-02' => _t02,
    'HST1-252-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '대동 상회=첫 근대 상회사(평안도 상인, 인천)',
      '조선은행(1896)=첫 근대 은행 ≠ 제일은행',
      '한계=보호 장치 부족 + 화폐 정리 타격',
    ],
    examples: [
      '상회사=객주 ≠ 황국 중앙 총상회(시전)',
      '조선은행 ≠ 한·러 은행',
    ],
    mustRemember: [
      '대동 상회는 우리나라 최초의 근대적 상회사입니다.',
      '[조심하기] 조선은행은 우리 최초의 근대 은행입니다. 일본 제일은행이 아닙니다.',
      '근대 기업은 정부의 보호 장치가 부족해 성장에 한계가 있었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-252-01-M-1',
        question: '우리나라 최초의 근대적 상회사는?',
        choices: [
          '대동 상회',
          '황국 중앙 총상회',
          '동양 척식 주식회사',
          '농광 회사',
        ],
        correctIndex: 0,
        whyPoints:
            '대동 상회=평안도 상인, 인천.\n'
            '총상회=시전 철시.',
        why:
            '스무 명의 평안도 상인이 인천항에서 유통의 길을 엽니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '방곡령 근거=조·일 통상 장정(1개월 전 통고)',
      '선포=황해도·함경도(1889~1890) ≠ 경기도',
      '일본=철회+배상 요구',
    ],
    examples: [
      '지방관 선포 ≠ 객주 선포',
      '통상 장정 ≠ 무역 규칙',
    ],
    mustRemember: [
      '[조심하기] 방곡령의 근거는 조·일 통상 장정입니다. 무역 규칙이 아닙니다.',
      '[조심하기] 황해도와 함경도 지방관이 선포합니다. 경기도가 아닙니다.',
      '일본은 통고 위반을 내세워 철회와 배상을 요구합니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-252-02-M-1',
        question: '방곡령의 근거가 된 조약은?',
        choices: [
          '조·일 통상 장정',
          '조·일 무역 규칙',
          '강화도 조약',
          '을사늑약',
        ],
        correctIndex: 0,
        whyPoints:
            '통상 장정=방곡령 조항.\n'
            '1개월 전 통고.',
        why:
            '[조심하기] 무관세를 고치며 곡물 금지도 넣었습니다. 무역 규칙의 이름이 아닙니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '황국 중앙 총상회(1898)=시전 철시 ≠ 황국 협회',
      '황무지 반대=보안회 ≠ 독립 협회 / 농광 회사=한국인 자본으로 개간',
      '국채 보상(1907)=대구 서상돈, 대한매일신보, 통감부 탄압',
    ],
    examples: [
      '대구 ≠ 평양(물산 장려)',
      '양기탁 구속 ≠ 서재필',
    ],
    mustRemember: [
      '[조심하기] 황무지 개간권 반대는 보안회입니다. 독립 협회가 아닙니다.',
      '[조심하기] 국채 보상 운동은 대구에서 시작합니다. 평양이 아닙니다.',
      '[조심하기] 국채 보상은 통감부의 탄압으로 중단됩니다. 물산 장려가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-252-03-M-1',
        question: '시전 상인이 상권을 지키려고 조직한 단체는?',
        choices: [
          '황국 중앙 총상회',
          '황국 협회',
          '보안회',
          '신민회',
        ],
        correctIndex: 0,
        whyPoints:
            '총상회=시전 1898.\n'
            '황국 협회=독립 협회 공격.',
        why:
            '황국 중앙 총상회는 시전 상인이 철시로 상권을 지키기 위해 조직한 단체입니다. 황국 협회와는 다릅니다.',
      ),
    ],
  );
}
