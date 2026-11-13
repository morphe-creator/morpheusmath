import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 311 암기.
class HistoryMemoryH1311 {
  HistoryMemoryH1311._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-311-01' => _t01,
    'HST1-311-02' => _t02,
    'HST1-311-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '총독부(1910)=군인 총독, 입법·행정·사법·군 ≠ 통감부',
      '중추원=친일 자문, 무단기에 정례 회의 없음',
      '무단=1910년대 ≠ 문화 통치(1920년대)',
    ],
    examples: [
      '총독=육·해군 대장',
      '관리 대부분 일본인',
    ],
    mustRemember: [
      '[조심하기] 식민 통치의 본산은 조선 총독부입니다. 통감부가 아닙니다.',
      '[조심하기] 1910년대 총독은 군인입니다. 문관이 아닙니다.',
      '[조심하기] 중추원은 무단기에 실질 의회가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-311-01-M-1',
        question: '1910년 병합 뒤 설치된 식민 통치의 최고 기구는?',
        choices: [
          '조선 총독부',
          '통감부',
          '중추원',
          '군국기무처',
        ],
        correctIndex: 0,
        whyPoints:
            '총독부=1910.\n'
            '통감부=을사 1906.',
        why:
            '조선 총독부는 1910년 병합 이후 설치된 식민 통치 기관이고 통감부는 을사늑약 이후의 기관입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '헌병 경찰제 ≠ 보통 경찰제(1920년대)',
      '조선 태형령(1912)=조선인만, 일본에 없는 신체형',
      '교사·관리=제복과 칼 / 언론·집회 박탈',
    ],
    examples: [
      '즉결 처분권',
      '조선일보·동아일보=문화 통치기',
    ],
    mustRemember: [
      '[조심하기] 1910년대 치안은 헌병 경찰입니다. 보통 경찰이 아닙니다.',
      '태형은 조선인에게만 적용됩니다.',
      '무단기에는 언론·집회·결사의 자유가 없습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-311-02-M-1',
        question: '1910년대 일제의 치안 제도는?',
        choices: [
          '헌병 경찰제',
          '보통 경찰제',
          '향약',
          '오가작통',
        ],
        correctIndex: 0,
        whyPoints:
            '헌병=무단.\n'
            '보통 경찰=문화 통치기.',
        why:
            '헌병 사령관이 경무총감으로 앉아 경찰과 행정까지 지휘합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '토지 조사(1910~1918)=기한부 신고제, 경작권 부정, 지세↑',
      '회사령(1910)=허가제 ≠ 신고제',
      '산미 증식=1920년대 ≠ 토지 조사',
    ],
    examples: [
      '동척에 헐값 불하',
      '식민 조선은행 ≠ 1896 조선은행',
    ],
    mustRemember: [
      '토지 조사는 경작권을 부정합니다. 강화하지 않습니다.',
      '[조심하기] 회사령은 허가제입니다. 신고제가 아닙니다.',
      '[조심하기] 토지 조사는 1910년대입니다. 산미 증식이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-311-03-M-1',
        question: '기한 내 신고한 땅만 소유로 인정한 사업은?',
        choices: [
          '토지 조사 사업',
          '산미 증식 계획',
          '남면북양 정책',
          '화폐 정리 사업',
        ],
        correctIndex: 0,
        whyPoints:
            '토지 조사=1910년대 신고제.\n'
            '산미=1920년대.',
        why:
            '기한을 놓친 땅이 총독부와 동척의 차지가 됩니다.',
      ),
    ],
  );
}
