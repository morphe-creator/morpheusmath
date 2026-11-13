import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 631 연습.
class HistoryPracticeH2631 {
  HistoryPracticeH2631._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-631-01' => t01,
        'HST2-631-02' => t02,
        'HST2-631-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-631-01-P-1',
      question: '1917년 국민 주권설을 주장한 선언은?',
      choices: [
        '홍범 14조',
        '대동단결 선언',
        '4·13 호헌 조치',
        '7·4 성명',
      ],
      correctIndex: 1,
      whyPoints:
          '대동단결 선언 1917.',
      why:
          '박은식·신채호 등이 국민 주권과 공화정의 뜻을 밝혔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-01-P-2',
      question: '제헌 헌법이 공포된 날은?',
      choices: [
        '3월 1일',
        '6월 25일',
        '7월 17일',
        '8월 15일',
      ],
      correctIndex: 2,
      whyPoints:
          '1948. 7. 17.',
      why:
          '제헌 헌법은 1948년 7월 17일에 공포되었습니다. 그래서 이날을 제헌절로 기념합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-01-P-3',
      question: '제헌 헌법 전문이 계승한다고 밝힌 정신은?',
      choices: [
        '3·1 운동으로 건립된 임시 정부의 독립 정신',
        '대한국 국제의 전제 황권과 황실 중심 정신',
        '이승만 정권의 반공 독재를 뒷받침하는 정신',
        '모스크바 3상 회의의 신탁 통치 정신',
      ],
      correctIndex: 0,
      whyPoints:
          '임시 정부 법통.',
      why:
          '1919년 임시 정부의 정신이 1948년 제헌 헌법으로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-01-P-4',
      question: '대한민국 임시 정부 헌법의 삼권 분립으로 알맞은 것은?',
      choices: [
        '입법 임시 의정원, 행정 국무원, 사법 법원',
        '입법 조선 총독, 행정 헌병대, 사법 경찰서',
        '입법 비변사, 행정 훈련도감, 사법 포도청',
        '입법 향회, 행정 집강소, 사법 의금부',
      ],
      correctIndex: 0,
      whyPoints:
          '의정원·국무원·법원.',
      why:
          '1919년에 이미 삼권 분립에 바탕을 둔 민주 공화제의 틀을 갖추었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-01-P-5',
      question: '제헌 헌법의 국호와 체제로 알맞은 것은?',
      choices: [
        '대한 제국·전제 군주',
        '조선·봉건',
        '만주국·입헌 군주',
        '대한민국·민주 공화정',
      ],
      correctIndex: 3,
      whyPoints:
          '국호 대한민국, 민주 공화정.',
      why:
          '제헌 헌법은 나라 이름을 대한민국으로 정하고, 국민이 주인인 민주 공화국임을 밝혔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-01-P-6',
      question: '대한민국 임시 헌장이 내건 국체는?',
      choices: [
        '전제 군주제',
        '민주 공화제',
        '막부',
        '신탁 통치',
      ],
      correctIndex: 1,
      whyPoints:
          '1919. 4. 11 임시 헌장.',
      why:
          '1919년 대한민국 임시 헌장은 “대한민국은 민주 공화제로 한다”고 밝혀 왕이 아닌 국민이 주인인 나라를 내세웠습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-631-02-P-1',
      question: '6·25 전쟁 중 대통령 직선제로 바꾼 개헌은?',
      choices: [
        '발췌 개헌',
        '사사오입 개헌',
        '유신 헌법',
        '3선 개헌',
      ],
      correctIndex: 0,
      whyPoints:
          '발췌 개헌 1952.',
      why:
          '계엄 아래 강압적으로 통과되었고, 이승만은 직선제로 2대 대통령이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-02-P-2',
      question: '초대 대통령 중임 제한을 반올림 논리로 없앤 개헌은?',
      choices: [
        '발췌 개헌',
        '홍범 14조',
        '대한국 국제',
        '사사오입 개헌',
      ],
      correctIndex: 3,
      whyPoints:
          '사사오입 1954, 찬성 135/필요 136.',
      why:
          '찬성이 한 표 모자라 부결되었는데도 반올림을 내세워 통과시킨 개헌입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-02-P-3',
      question: '진보당을 이끌다 간첩 혐의로 사형된 뒤 재심에서 무죄가 된 사람은?',
      choices: [
        '김옥균',
        '조봉암',
        '전봉준',
        '홍경래',
      ],
      correctIndex: 1,
      whyPoints:
          '조봉암, 1959 사형, 2011 무죄.',
      why:
          '이승만 정부가 정치적 경쟁자인 조봉암을 간첩 혐의로 처형한 사건입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-02-P-4',
      question: '제2대 총선 결과에 대한 설명으로 알맞은 것은?',
      choices: [
        '이승만에게 불리한 의회 구성이 되었다',
        '이승만 지지 세력이 대거 당선되었다',
        '일본이 의원을 임명했다',
        '왕이 의원을 세습했다',
      ],
      correctIndex: 0,
      whyPoints:
          '다수 확보 실패 → 발췌 개헌.',
      why:
          '간선이면 재선이 어려운 상황이 직선제 개헌의 배경입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-02-P-5',
      question: '사사오입 개헌의 결과로 알맞은 것은?',
      choices: [
        '내각 책임제가 곧바로 실시되어 총리가 권력을 쥐었다',
        '이승만이 3대 대통령에 당선될 길이 열렸다',
        '유신 헌법이 공포되어 대통령 임기가 6년이 되었다',
        '4·19 혁명이 취소되어 이승만이 계속 집권했다',
      ],
      correctIndex: 1,
      whyPoints:
          '중임 제한 철폐 → 1956 3대 당선.',
      why:
          '대통령을 세 번까지 할 수 있게 한 개헌입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-02-P-6',
      question: '이승만 정권의 독재 사례로 알맞은 것은?',
      choices: [
        '야당과 언론을 보호하고 보안법을 완화한 일',
        '장면 내각을 구성하고 내각 책임제를 정착한 일',
        '비판 언론 탄압과 국가 보안법 강화',
        '5·16 쿠데타를 막고 군정을 거부한 일',
      ],
      correctIndex: 2,
      whyPoints:
          '개헌 + 탄압.',
      why:
          '장기 집권을 위한 개헌과 반대 세력 탄압이 함께 이루어졌습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-631-03-P-1',
      question: '1960년 이기붕을 부통령에 당선시키려 한 부정 선거는?',
      choices: [
        '5·10 총선거',
        '을사늑약',
        '3·15 부정 선거',
        '발췌 개헌',
      ],
      correctIndex: 2,
      whyPoints:
          '3·15 부정 선거.',
      why:
          '부정 선거에 항의하는 마산 시위로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-03-P-2',
      question: '마산 앞바다에서 시신이 발견되어 분노를 부른 학생은?',
      choices: [
        '유관순',
        '전태일',
        '박종철',
        '김주열',
      ],
      correctIndex: 3,
      whyPoints:
          '김주열, 4월 11일.',
      why:
          '눈에 최루탄이 박힌 김주열의 시신이 발견되자 시위가 전국으로 번졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-03-P-3',
      question: '4·19 혁명의 결과로 알맞은 것은?',
      choices: [
        '유신 헌법이 공포되었다',
        '이승만이 하야했다',
        '일본이 병합했다',
        '통신사가 파견되었다',
      ],
      correctIndex: 1,
      whyPoints:
          '4·26 하야.',
      why:
          '학생과 시민의 힘으로 독재 정권을 무너뜨린 첫 혁명입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-03-P-4',
      question: '4·19 이후 내각을 이끈 국무총리는?',
      choices: [
        '장면',
        '허정',
        '박정희',
        '전두환',
      ],
      correctIndex: 0,
      whyPoints:
          '장면 총리, 윤보선 대통령.',
      why:
          '의원 내각제로 개헌한 뒤 장면을 총리로 하는 민주당 정부가 들어섰습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-03-P-5',
      question: '장면 정부의 한계로 알맞은 것은?',
      choices: [
        '즉시 유신을 선포하고 긴급 조치를 내려 국회를 닫았다',
        '5·16처럼 군부가 쿠데타로 정권을 바로 잡았다',
        '이승만처럼 사사오입으로 헌법을 고쳐 장기 집권했다',
        '각계의 요구를 충분히 담지 못하고 민주당이 분열했다',
      ],
      correctIndex: 3,
      whyPoints:
          '장면 정부의 혼란.',
      why:
          '정치 혼란으로 국민의 불만이 쌓였고, 이는 5·16 군사 정변의 구실이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-631-03-P-6',
      question: '4·19 혁명의 의미로 알맞은 것은?',
      choices: [
        '이승만이 하야하지 않고 장기 집권을 이어 간 일이다',
        '박정희가 5·16으로 정권을 잡은 군사 정변이다',
        '시민이 독재 정권을 교체한 첫 민주주의 혁명이다',
        '전두환이 광주에서 계엄을 선포한 진압이다',
      ],
      correctIndex: 2,
      whyPoints:
          '학생과 시민의 시위가 정권을 무너뜨림.',
      why:
          '이후 한국 민주주의 발전의 바탕이 되었습니다.',
    ),
  ];
}
