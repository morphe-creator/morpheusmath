import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 351 암기.
class HistoryMemoryH1351 {
  HistoryMemoryH1351._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-351-01' => _t01,
    'HST1-351-02' => _t02,
    'HST1-351-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '대공황 1929 → 일본 침략',
      '병참 기지=군수 창고 / 북부=중화학',
      '남면북양=남 면화·북 양 ≠ 산미',
    ],
    examples: [
      '흥남 질소=군수',
      '1920 경공업 ≠ 1930 군수',
      '농촌 진흥=앞 장',
    ],
    mustRemember: [
      '병참 기지는 전쟁 물자의 창고입니다.',
      '남면북양은 남쪽 면화, 북쪽 양입니다.',
      '[조심하기] 산미 증식은 1920년대 쌀입니다. 남면북양이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-351-01-M-1',
        question: '침략 전쟁에 필요한 물자와 인력을 확보하기 위해 한반도를 병참 기지로 삼은 정책은?',
        choices: [
          '병참 기지화',
          '산미 증식 계획',
          '토지 조사 사업',
          '문화 통치',
        ],
        correctIndex: 0,
        whyPoints:
            '병참=군수 창고.\n'
            '산미=1920년대 쌀.',
        why:
            '대륙으로 가는 보급의 뒷마당입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '국가 총동원법 1938 ≠ 치안 유지법 1925',
      '지원병 1938 / 징용 1939 / 학도 1943 / 징병 1944',
      '공출=금속·미곡 / 위안부=강제 연행',
    ],
    examples: [
      '징용 ≠ 징병',
      '정신 근로령 ≠ 위안부',
      '회사령 허가=1910년대',
    ],
    mustRemember: [
      '[조심하기] 국가 총동원법은 1938년입니다. 치안 유지법이 아닙니다.',
      '징용은 강제 노동, 징병은 전선입니다.',
      '일본군 ‘위안부’는 강제 연행입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-351-02-M-1',
        question: '1938년 인력과 물자를 전쟁에 묶은 법은?',
        choices: [
          '국가 총동원법',
          '치안 유지법',
          '회사령',
          '태형령',
        ],
        correctIndex: 0,
        whyPoints:
            '총동원=1938.\n'
            '치안 유지=1925 사상.',
        why:
            '사람과 솥단지를 전쟁터로 끌어가는 법입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '문화 통치=분열 ≠ 민족 말살(1930년대)',
      '내선일체·서사·신사·창씨(1939/40)',
      '제3차 교육령 1938 / 국민학교 1941',
    ],
    examples: [
      '창씨 ≠ 병합 1910',
      '국민학교 ≠ 초등학교',
      '태형=무단기',
    ],
    mustRemember: [
      '[조심하기] 민족 말살은 1930년대 이후입니다. 문화 통치가 아닙니다.',
      '창씨개명은 1939년 공포, 1940년 실시입니다.',
      '국민학교 명칭은 1941년입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-351-03-M-1',
        question: '1930년대 이후 일제 통치의 성격으로 알맞은 것은?',
        choices: [
          '민족 말살 통치',
          '민족 분열의 문화 통치',
          '헌병 경찰의 무단 통치',
          '문관 총독의 자치 허용',
        ],
        correctIndex: 0,
        whyPoints:
            '말살=1930년대.\n'
            '분열=1920년대.',
        why:
            '이름과 말과 마음을 지우려 한 시기입니다.',
      ),
    ],
  );
}
