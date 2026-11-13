import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 621 암기.
class HistoryMemoryH2621 {
  HistoryMemoryH2621._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-621-01' => _t01,
    'HST2-621-02' => _t02,
    'HST2-621-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '개항 → 일본·청 상인 침탈',
      '아관 파천 이후 철도·광산·삼림',
      '보안회 = 황무지 개간권 철회',
    ],
    examples: [
      '방곡령 → 일본의 배상 요구',
      '화폐 정리 = 상공인 타격',
    ],
    mustRemember: [
      '열강의 이권 침탈은 아관 파천 이후에 본격화되었습니다.',
      '보안회가 황무지 개간권 요구를 물리칩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-621-01-M-1',
        question: '개항 뒤 한국에서 일본으로 많이 수출된 상품은?',
        choices: [
          '면직물',
          '석유와 설탕',
          '쌀과 콩',
          '철제 무기',
        ],
        correctIndex: 2,
        whyPoints:
            '수출 = 쌀·콩, 수입 = 면직물.\n'
            '곡물 유출 → 방곡령.',
        why:
            '개항 뒤 일본 상인은 한국에서 쌀과 콩 같은 곡물을 싼값에 사 가고 영국산 면직물 등을 팔았습니다. 곡물이 빠져나가 곡식값이 오르고 농민 생활이 어려워지자 지방관이 방곡령을 내리기도 했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-621-01-M-2',
        question: '1882년 청 상인이 서울과 내륙에서 장사할 권리를 얻은 조약은?',
        choices: [
          '한성 조약',
          '조·청 상민 수륙 무역 장정',
          '조·일 수호 조규 부록',
          '조·미 수호 통상 조약',
        ],
        correctIndex: 1,
        whyPoints:
            '1882 조·청 상민 수륙 무역 장정.',
        why:
            '임오군란 뒤 맺었고, 일본도 최혜국 대우를 내세워 내륙으로 들어왔습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-621-01-M-3',
        question: '1905년 화폐 정리 사업의 결과로 알맞은 것은?',
        choices: [
          '한국 화폐의 가치가 크게 올라 한국 상인이 이득을 보았다',
          '국채 보상 운동이 성공했다',
          '일본 상인이 모두 철수했다',
          '한국 상인과 은행이 큰 손해를 입었다',
        ],
        correctIndex: 3,
        whyPoints:
            '화폐 정리 사업 → 한국 상인·은행 몰락.',
        why:
            '백동화를 낮은 값에 바꿔 주거나 바꿔 주지 않아 큰 손해를 보았습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '토지 조사 1910년대, 산미 증식 1920년대',
      '남면북양·병참 기지 1930년대',
      '1938 국가 총동원법',
    ],
    examples: [
      '회사령 ≠ 토지 조사',
      '증산보다 반출이 큼',
    ],
    mustRemember: [
      '지세가 늘어난 쪽은 토지 조사 사업입니다.',
      '남면북양은 공업 원료를 대기 위한 정책입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-621-02-M-1',
        question: '1910년 일제가 토지 조사 사업을 위해 설치한 기관은?',
        choices: [
          '동양 척식 주식회사',
          '조선 식산 은행',
          '통감부',
          '임시 토지 조사국',
        ],
        correctIndex: 3,
        whyPoints:
            '임시 토지 조사국 = 사업 담당 기관.\n'
            '미신고 토지 → 총독부 소유.',
        why:
            '일제는 1910년 임시 토지 조사국을 두어 토지 조사 사업을 시작했고, 기한 안에 신고하지 못한 땅은 총독부 소유가 되었습니다. 동양 척식 주식회사는 넘겨받은 땅에서 한국 농민을 소작농으로 만든 회사입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-621-02-M-2',
        question: '1920년 회사령이 폐지된 뒤 나타난 변화로 알맞은 것은?',
        choices: [
          '한국인 회사가 모두 문을 닫아야 했다',
          '허가제가 신고제로 바뀌어 일본 기업이 많이 들어왔다',
          '한국인만 회사를 세울 수 있도록 일본인의 회사 설립을 막았다',
          '일본 상품에 높은 관세가 매겨졌다',
        ],
        correctIndex: 1,
        whyPoints:
            '회사령 폐지(1920) = 신고제.',
        why:
            '일본 자본이 한국에 들어오기 쉽게 하려는 조치였습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-621-02-M-3',
        question: '산미 증식 계획의 결과로 알맞은 것은?',
        choices: [
          '한국인의 1인당 쌀 소비량이 줄었다',
          '일본으로 가는 쌀이 줄었다',
          '소작농이 모두 자작농이 되었다',
          '남는 쌀을 만주로 수출할 만큼 생산이 넉넉해졌다',
        ],
        correctIndex: 0,
        whyPoints:
            '증산 < 반출 → 쌀 소비 감소.',
        why:
            '늘어난 양보다 많은 쌀이 일본으로 가서 만주 잡곡을 들여와 먹었습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '암태도 1923, 원산 1929',
      '형평 = 백정 평등',
      '생존권 = 항일',
    ],
    examples: [
      '소작료 70%대 → 40%',
      '위안부·공출은 전시 수탈',
    ],
    mustRemember: [
      '형평 운동의 주체는 백정입니다.',
      '원산 총파업은 일제 강점기 최대 노동 운동입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-621-03-M-1',
        question: '1923년 백정 차별 철폐를 내걸고 형평사가 만들어진 곳은?',
        choices: [
          '평양',
          '광주',
          '원산',
          '진주',
        ],
        correctIndex: 3,
        whyPoints:
            '형평사 = 1923 진주, 백정 차별 철폐.\n'
            '원산 = 총파업(1929).',
        why:
            '백정은 법으로는 평민이 되었지만 사회적 차별이 이어지자 1923년 진주에서 형평사를 조직해 차별 철폐와 평등을 요구했습니다. 평양은 물산 장려 운동, 광주는 학생 항일 운동, 원산은 총파업의 중심지입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-621-03-M-2',
        question: '1929년 원산 총파업의 계기로 알맞은 것은?',
        choices: [
          '산미 증식 계획의 중단',
          '회사령의 폐지',
          '일본인 감독의 한국인 노동자 폭행',
          '국채 보상 운동이 통감부 방해로 실패한 일',
        ],
        correctIndex: 2,
        whyPoints:
            '원산 총파업(1929) = 일본인 감독 폭행이 발단.',
        why:
            '몇 달 동안 이어진 일제 강점기 최대 규모의 노동 운동입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-621-03-M-3',
        question: '1927년 좌우 여성 운동 세력이 힘을 합쳐 만든 단체는?',
        choices: [
          '형평사',
          '근우회',
          '보안회',
          '신민회',
        ],
        correctIndex: 1,
        whyPoints:
            '근우회(1927) = 신간회의 자매단체.',
        why:
            '여성 차별 철폐와 여성 노동자 권익 보호를 주장했습니다.',
      ),
    ],
  );
}
