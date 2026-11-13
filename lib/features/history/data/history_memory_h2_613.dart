import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 613 암기.
class HistoryMemoryH2613 {
  HistoryMemoryH2613._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-613-01' => _t01,
    'HST2-613-02' => _t02,
    'HST2-613-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '8·15 광복, 38도선 군정',
      '모스크바 = 임시 정부 + 신탁(최장 5년)',
      '우익 반탁, 좌익은 지지로 전환',
    ],
    examples: [
      '건준 = 여운형',
      '좌우 합작 = 여운형·김규식',
    ],
    mustRemember: [
      '이남은 미군, 이북은 소련군입니다.',
      '신탁 지지로 돌아선 쪽은 좌익입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-613-01-M-1',
        question: '모스크바 3국 외상 회의(1945.12)에서 정한 신탁 통치 기간은 최대 몇 년이었나?',
        choices: [
          '3년',
          '5년',
          '10년',
          '1년',
        ],
        correctIndex: 1,
        whyPoints:
            '신탁 통치 = 최대 5년.\n'
            '신탁 찬반 → 좌우 갈등.',
        why:
            '1945년 12월 미·영·소 외상은 모스크바에서 한반도에 임시 민주 정부를 세우고, 미·소 공동 위원회를 거쳐 최대 5년간 신탁 통치를 하기로 했습니다. 이 소식에 신탁 통치 반대 운동이 일어나며 좌우가 갈라졌습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-613-01-M-2',
        question: '미·소 공동 위원회가 결렬된 까닭으로 알맞은 것은?',
        choices: [
          '남한 단독 선거가 이미 끝나 회의가 필요 없어졌다',
          '유엔이 회의를 금지했다',
          '신탁 통치를 바로 끝내기로 했다',
          '협의에 참여할 단체를 두고 미·소가 맞섰다',
        ],
        correctIndex: 3,
        whyPoints:
            '미·소 공위 결렬 = 협의 단체 범위.',
        why:
            '소련은 반탁 단체를 빼자고 했고 미국은 모든 단체를 넣자고 해서 회의가 멈췄습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-613-01-M-3',
        question: '좌우 합작 운동을 이끈 두 인물의 짝은?',
        choices: [
          '장면과 윤보선',
          '김구와 이승만',
          '여운형과 김규식',
          '김일성과 박헌영',
        ],
        correctIndex: 2,
        whyPoints:
            '좌우 합작 = 여운형·김규식(1946).',
        why:
            '중도 세력이 통일 정부를 세우려 했지만 여운형 암살 뒤 힘을 잃었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '유엔 = 인구 비례 총선거 → 가능 지역 선거',
      '정읍 발언 = 단독 정부',
      '김구·김규식 = 남북 협상',
    ],
    examples: [
      '제주 4·3 = 단독 선거 반대, 통일 정부 주장',
      '여순 = 진압 출동 거부',
    ],
    mustRemember: [
      '[조심하기] 제주 4·3의 구호는 통일 정부입니다. 단독 정부 주장이 아닙니다.',
      '정읍 발언은 이승만의 단독 정부 주장입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-613-02-M-1',
        question: '유엔 한국 임시 위원단의 방북을 소련이 막자 유엔 소총회가 결의한 것은?',
        choices: [
          '38도선을 없애는 통일 선거',
          '미군을 모두 철수시키는 일',
          '북한만 참여하는 총선거',
          '선거가 가능한 지역만의 총선거',
        ],
        correctIndex: 3,
        whyPoints:
            '소련 거부 → 가능한 지역만 선거.\n'
            '결과 = 남한 단독 총선거.',
        why:
            '소련과 북한이 유엔 한국 임시 위원단의 북쪽 입국을 막자, 1948년 2월 유엔 소총회는 선거가 가능한 지역에서만 총선거를 하기로 했습니다. 이에 따라 남한만의 5·10 총선거가 치러졌습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-613-02-M-2',
        question: '1947년 유엔 총회가 결의한 정부 수립 방법은?',
        choices: [
          '미·소 두 나라의 공동 신탁 통치',
          '인구 비례에 따른 남북한 총선거',
          '남북 지도자들의 협상 회의',
          '남한 지역만의 단독 정부 선거',
        ],
        correctIndex: 1,
        whyPoints:
            '1947. 11 유엔 총회 = 인구 비례 남북 총선거.',
        why:
            '소련이 위원단 입북을 거부하자 1948년 소총회가 가능한 지역 선거로 바꾸었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-613-02-M-3',
        question: '1948년 4월 김구·김규식이 평양에서 연 회의는?',
        choices: [
          '미·소 공동 위원회',
          '카이로 회담',
          '남북 협상',
          '좌우 합작 위원회',
        ],
        correctIndex: 2,
        whyPoints:
            '남북 협상 = 1948. 4, 평양.',
        why:
            '단독 정부 수립을 막으려 했지만 실제 성과로 이어지지 못했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '5·10 총선거, 7·17 제헌 헌법, 8·15 정부 수립',
      '직접·보통·비밀, 만 21세',
      '김구·김규식은 단독 정부에 불참',
    ],
    examples: [
      '제헌 국회 임기 2년, 무소속 다수',
      '이승만 대통령 선출',
    ],
    mustRemember: [
      '제헌 헌법 공포일은 7월 17일입니다.',
      '정부 수립 선포는 1948년 8월 15일입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-613-03-M-1',
        question: '5·10 총선거로 뽑힌 제헌 국회의원의 임기는?',
        choices: [
          '4년',
          '6년',
          '종신',
          '2년',
        ],
        correctIndex: 3,
        whyPoints:
            '제헌 국회의원 = 임기 2년.\n'
            '역할 = 헌법 제정과 정부 구성.',
        why:
            '제헌 국회는 임기 2년으로 선출되어 헌법을 만들고 정부를 구성하는 일을 맡았습니다. 제헌 헌법에서 정규 국회의원의 임기는 4년이었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-613-03-M-2',
        question: '제헌 헌법에서 대통령을 뽑는 방식은?',
        choices: [
          '국회에서 간접 선거',
          '국민의 직접 선거',
          '대통령 선거인단 선거',
          '통일 주체 국민회의 선거',
        ],
        correctIndex: 0,
        whyPoints:
            '제헌 헌법 = 국회 간선, 임기 4년.',
        why:
            '국회는 1948년 7월 이승만을 대통령으로 뽑았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-613-03-M-3',
        question: '1949년 경찰이 반민 특위 사무실을 습격한 일이 보여 주는 것은?',
        choices: [
          '좌우 합작이 이루어졌다',
          '유엔이 정부를 승인했다',
          '친일파 청산이 정부의 비협조로 어려웠다',
          '농지 개혁이 계획대로 빠르게 마무리되었다',
        ],
        correctIndex: 2,
        whyPoints:
            '반민 특위 = 정부 소극적, 1949 해체.',
        why:
            '이승만 정부가 반공을 앞세워 소극적이었고 반민 특위는 곧 해체되었습니다.',
      ),
    ],
  );
}
