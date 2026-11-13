import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 611 암기.
class HistoryMemoryH2611 {
  HistoryMemoryH2611._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-611-01' => _t01,
    'HST2-611-02' => _t02,
    'HST2-611-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1863~1873 흥선 대원군 집권',
      '호포제 = 양반도 군포',
      '서원 대부분 정리',
      '경복궁 중건 → 원납전·당백전',
    ],
    examples: [
      '당백전 → 물가 상승',
      '비변사 축소 ≠ 비변사 신설',
    ],
    mustRemember: [
      '[조심하기] 흥선 대원군의 개혁은 왕권 강화가 목표였습니다.',
      '양반의 특권을 줄인 개혁(호포제·서원 철폐)과 백성을 힘들게 한 공사(경복궁 중건)를 함께 기억합니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-611-01-M-1',
        question: '흥선 대원군 때 법 체제를 정비하려고 편찬한 법전은?',
        choices: [
          '『속대전』',
          '『대전회통』',
          '『경국대전』',
          '『대전통편』',
        ],
        correctIndex: 1,
        whyPoints:
            '흥선 대원군 = 『대전회통』.\n'
            '영조 = 『속대전』.',
        why:
            '흥선 대원군은 왕권을 세우려고 1865년 『대전회통』을 펴내 통치 질서를 다시 세우려 했습니다. 『경국대전』은 성종, 『속대전』은 영조, 『대전통편』은 정조 때 편찬되었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-611-01-M-2',
        question: '흥선 대원군이 경복궁을 다시 지으며 재정을 마련하려고 발행한 화폐는?',
        choices: [
          '백동화',
          '건원중보',
          '상평통보',
          '당백전',
        ],
        correctIndex: 3,
        whyPoints:
            '경복궁 중건 → 당백전, 원납전.',
        why:
            '당백전을 마구 찍어 물가가 크게 올랐습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-611-01-M-3',
        question: '흥선 대원군이 양반에게도 군포를 걷게 한 제도는?',
        choices: [
          '대동법',
          '영정법',
          '호포제',
          '균역법',
        ],
        correctIndex: 2,
        whyPoints:
            '호포제 = 양반도 군포.',
        why:
            '군역의 불평등을 줄이려 했지만 양반의 반발을 샀습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1866 병인박해·제너럴셔먼호·병인양요(프랑스)',
      '1868 오페르트 도굴 사건',
      '1871 신미양요(미국)·척화비',
    ],
    examples: [
      '정족산성 = 양헌수(병인)',
      '광성보 = 어재연(신미)',
    ],
    mustRemember: [
      '[조심하기] 병인양요는 프랑스, 신미양요는 미국입니다.',
      '제너럴셔먼호 사건이 신미양요의 구실이 되었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-611-02-M-1',
        question: '병인양요 때 양헌수 부대가 프랑스군을 물리친 곳은?',
        choices: [
          '광성보',
          '초지진',
          '행주산성',
          '정족산성',
        ],
        correctIndex: 3,
        whyPoints:
            '양헌수 = 정족산성.\n'
            '어재연 = 광성보.',
        why:
            '병인양요(1866) 때 양헌수 부대는 강화도 정족산성에서 프랑스군을 물리쳤습니다. 광성보와 초지진은 신미양요 때 미군과 싸운 곳이고, 행주산성은 임진왜란 때 권율이 승리한 곳입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-611-02-M-2',
        question: '1866년 평양에서 미국 상선이 불탄 사건은?',
        choices: [
          '제너럴셔먼호 사건',
          '병인박해',
          '오페르트 도굴 사건',
          '운요호 사건',
        ],
        correctIndex: 0,
        whyPoints:
            '제너럴셔먼호(1866) → 신미양요 구실.',
        why:
            '평양 관민이 통상을 강요하며 횡포를 부린 배를 불태웠습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-611-02-M-3',
        question: '신미양요 뒤 흥선 대원군이 전국에 세운 비석은?',
        choices: [
          '순수비',
          '척화비',
          '탕평비',
          '영은문',
        ],
        correctIndex: 1,
        whyPoints:
            '척화비(1871).',
        why:
            '서양과 화친하는 것은 나라를 파는 것이라는 내용을 새겼습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '1875 운요호 사건 → 1876 강화도 조약',
      '부산·원산·인천 개항',
      '해안 측량권·치외 법권',
      '1882 조미 수호 통상 조약(서양과 첫 조약)',
    ],
    examples: [
      '서양과 첫 조약 = 미국(1882)',
      '양곡 무제한 유출 = 조일 무역 규칙',
    ],
    mustRemember: [
      '[조심하기] 강화도 조약은 조선이 맺은 첫 근대 조약이자 불평등 조약입니다.',
      '“조선은 자주국” 조항은 청의 간섭을 막으려는 일본의 계산이었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-611-03-M-1',
        question: '강화도 조약(1876)으로 가장 먼저 문을 연 항구는?',
        choices: [
          '부산',
          '원산',
          '인천',
          '목포',
        ],
        correctIndex: 0,
        whyPoints:
            '부산(1876) → 원산 → 인천.\n'
            '개항장 = 일본 진출의 통로.',
        why:
            '강화도 조약으로 부산이 먼저 열렸고 이어 원산(1880)과 인천(1883)이 개항했습니다. 목포는 1897년 대한 제국 때 열렸습니다. 개항장은 일본이 경제 침략을 넓히는 통로가 되었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-611-03-M-2',
        question: '강화도 조약의 내용 가운데 일본의 침략 의도가 드러난 것은?',
        choices: [
          '최혜국 대우 조항',
          '해안 측량권과 치외 법권 인정',
          '관세 자주권 보장',
          '조선의 자주국 선언만 담음',
        ],
        correctIndex: 1,
        whyPoints:
            '강화도 조약 = 해안 측량권·영사 재판권.',
        why:
            '불평등 조약이었으며 최혜국 대우는 조·미 조약에 처음 들어갔습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-611-03-M-3',
        question: '서양 나라 가운데 조선이 처음으로 맺은 조약은?',
        choices: [
          '조·영 수호 통상 조약',
          '조·청 상민 수륙 무역 장정',
          '조·미 수호 통상 조약',
          '조·프 수호 통상 조약',
        ],
        correctIndex: 2,
        whyPoints:
            '조·미 조약(1882) = 서양 최초, 최혜국 대우.',
        why:
            '청의 알선으로 맺었고 거중 조정 조항도 들어갔습니다.',
      ),
    ],
  );
}
