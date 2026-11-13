import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 613 연습.
class HistoryPracticeH2613 {
  HistoryPracticeH2613._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-613-01' => t01,
        'HST2-613-02' => t02,
        'HST2-613-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-613-01-P-1',
      question: '미군과 소련군이 한반도를 나누어 점령한 경계는?',
      choices: [
        '17도선',
        '압록강',
        '38도선',
        '한강',
      ],
      correctIndex: 2,
      whyPoints:
          '38도선 이남 = 미군, 이북 = 소련군.',
      why:
          '일본군 무장 해제를 명분으로 그은 38도선이 결국 분단선이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-01-P-2',
      question: '모스크바 3국 외상 회의에 참여한 나라가 아닌 것은?',
      choices: [
        '미국',
        '영국',
        '일본',
        '소련',
      ],
      correctIndex: 2,
      whyPoints:
          '미·영·소.',
      why:
          '일본은 패전국입니다. 한반도 문제를 논의한 세 나라의 외무 장관 회의입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-01-P-3',
      question: '신탁 통치 소식이 전해진 뒤 입장을 바꿔 회의 결정을 지지한 쪽은?',
      choices: [
        '좌익',
        '우익',
        '에도 막부',
        '흥선 대원군',
      ],
      correctIndex: 0,
      whyPoints:
          '좌익 = 반대 → 지지.\n'
          '우익 = 반대 유지.',
      why:
          '모스크바 3국 외상 회의 결정이 알려지자 처음에는 모두 반대했지만, 좌익은 곧 회의 결정 전체를 지지하는 쪽으로 돌아섰습니다. 김구·이승만 등 우익은 끝까지 반대했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-01-P-4',
      question: '광복 직후 여운형이 좌우를 모아 조직한 단체는?',
      choices: [
        '통감부와 총독부 기구',
        '신간회와 물산 장려회',
        '의열단과 한인 애국단',
        '조선 건국 준비 위원회',
      ],
      correctIndex: 3,
      whyPoints:
          '건준 = 여운형.',
      why:
          '전국 지부와 치안대로 질서를 지키려 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-01-P-5',
      question: '여운형과 김규식이 통일 정부를 열려 한 운동은?',
      choices: [
        '갑신정변',
        '좌우 합작 운동',
        '위정척사',
        '물산 장려',
      ],
      correctIndex: 1,
      whyPoints:
          '좌우 합작 7원칙.',
      why:
          '냉전과 여운형 암살로 실패했지만, 좌우가 함께하는 통일 정부를 세우려 한 노력이었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-01-P-6',
      question: '신탁 통치의 뜻으로 알맞은 것은?',
      choices: [
        '즉시 완전한 독립만 허용하고 신탁은 거부한다',
        '국제 연합이 위임한 나라가 일정 기간 대신 통치한다',
        '왕이 다시 즉위해 대한 제국을 되살리는 일이다',
        '38도선을 없애고 남북을 바로 하나의 나라로 만든다',
      ],
      correctIndex: 1,
      whyPoints:
          '최장 5년 신탁이 모스크바 결정.',
      why:
          '광복 뒤 다시 다른 나라의 관리를 받는다는 소식에 신탁 통치를 두고 찬반이 갈렸습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-613-02-P-1',
      question: '이승만이 남한만의 임시 정부를 주장한 발언은?',
      choices: [
        '기미 독립 선언',
        '홍범 14조',
        '정읍 발언',
        '6·15 선언',
      ],
      correctIndex: 2,
      whyPoints:
          '정읍 발언 1946. 6.',
      why:
          '미소 공동 위원회가 멈춘 뒤 이승만이 남한만의 단독 정부 수립을 공개적으로 주장한 발언입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-02-P-2',
      question: '김구와 김규식이 통일 정부를 열려고 평양에서 한 일은?',
      choices: [
        '남북 협상',
        '갑신정변',
        '을미사변',
        '아관파천',
      ],
      correctIndex: 0,
      whyPoints:
          '남북 협상 1948. 4.',
      why:
          '성과는 거두지 못했으나 통일 정부를 포기하지 않은 노력이었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-02-P-3',
      question: '제주 4·3 사건에 대한 설명으로 알맞은 것은?',
      choices: [
        '단독 정부 수립을 주장한 세력이 일으킨 축제여서 민간인 피해가 전혀 없었다',
        '단독 선거에 반대하고 통일 정부를 주장하다 많은 민간인이 희생되었다',
        '6·25 전쟁 때 인천 상륙을 기념하며 일어난 군인의 환영 행사이다',
        '4·19 혁명처럼 이승만을 하야시킨 뒤 장면 내각을 세운 시민 봉기이다',
      ],
      correctIndex: 1,
      whyPoints:
          '통일 정부 주장 + 민간인 희생.',
      why:
          '[조심하기] 단독 정부를 주장한 봉기가 아닙니다. 통일 정부 주장이었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-02-P-4',
      question: '유엔 총회가 처음 결의한 선거 방식은?',
      choices: [
        '왕실만 모여 황제를 다시 추대하는 회의',
        '일본의 승인을 받은 뒤에만 하는 선거',
        '소련만 참관하고 유엔은 빠지는 선거',
        '인구 비례에 따른 남북한 총선거',
      ],
      correctIndex: 3,
      whyPoints:
          '남북 총선거 → 방북 거부로 가능 지역 선거.',
      why:
          '남북 총선거 계획이 남한만의 선거로 바뀐 과정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-02-P-5',
      question: '제주 진압 출동을 거부하며 일어난 군인 봉기는?',
      choices: [
        '4·19 발포와 이승만 하야',
        '5·16 군사 정변과 군정',
        '12·12 신군부의 쿠데타',
        '여수·순천 10·19 사건',
      ],
      correctIndex: 3,
      whyPoints:
          '여순 사건 1948. 10. 19.',
      why:
          '여수에 주둔하던 국군 일부가 제주 4·3 사건 진압 출동 명령을 거부하며 일어난 사건입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-02-P-6',
      question: '유엔 한국 임시 위원단의 방북을 거부한 쪽은?',
      choices: [
        '소련과 북한',
        '미국과 남한',
        '영국과 프랑스',
        '청과 일본',
      ],
      correctIndex: 0,
      whyPoints:
          '방북 거절 → 가능 지역 선거.',
      why:
          '그래서 선거는 38도선 이남에서만 실시되었습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-613-03-P-1',
      question: '우리나라 역사상 처음으로 직접·보통·비밀 선거가 실시된 날은?',
      choices: [
        '1945년 8월 15일',
        '1948년 5월 10일',
        '1950년 6월 25일',
        '1960년 4월 19일',
      ],
      correctIndex: 1,
      whyPoints:
          '5·10 총선거 = 제헌 국회.',
      why:
          '38도선 이남에서 만 21세 이상이 투표했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-03-P-2',
      question: '제헌 헌법이 공포된 날은?',
      choices: [
        '5월 10일',
        '7월 17일',
        '8월 15일',
        '9월 9일',
      ],
      correctIndex: 1,
      whyPoints:
          '7·17 = 제헌절의 유래.',
      why:
          '국호 대한민국, 민주 공화정을 적은 첫 헌법입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-03-P-3',
      question: '대한민국 정부 수립이 선포된 날은?',
      choices: [
        '1897년 10월 12일',
        '1910년 8월 29일',
        '1919년 3월 1일',
        '1948년 8월 15일',
      ],
      correctIndex: 3,
      whyPoints:
          '광복 3년 만의 8·15.',
      why:
          '이승만 대통령이 국내외에 정부 수립을 선포했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-03-P-4',
      question: '5·10 총선거에 참여하지 않은 계열로 알맞은 것은?',
      choices: [
        '김구·김규식 계열',
        '이승만 계열',
        '한국 민주당',
        '무소속 전부',
      ],
      correctIndex: 0,
      whyPoints:
          '단독 정부에 불참.',
      why:
          '통일 정부를 주장하며 남한만의 선거에 나서지 않았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-03-P-5',
      question: '제헌 국회의 역할로 알맞은 것은?',
      choices: [
        '일본과 한일 병합 조약을 체결했다',
        '미군정의 군정 장관을 임명했다',
        '헌법을 만들고 대통령을 선출했다',
        '신탁 통치안을 만들어 시행했다',
      ],
      correctIndex: 2,
      whyPoints:
          '제헌 = 헌법을 제정하는 국회.',
      why:
          '5·10 총선거로 뽑힌 제헌 국회는 헌법을 만들고, 그 헌법에 따라 이승만을 초대 대통령으로 뽑았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-613-03-P-6',
      question: '5·10 총선거가 실시된 지역은?',
      choices: [
        '한반도 전역',
        '38도선 이북만',
        '38도선 이남',
        '제주',
      ],
      correctIndex: 2,
      whyPoints:
          '유엔 위원단이 북에 들어가지 못함.',
      why:
          '선거가 가능한 지역에서 실시하라는 소총회 결정에 따른 것입니다.',
    ),
  ];
}
