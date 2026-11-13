import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 614 연습.
class HistoryPracticeH2614 {
  HistoryPracticeH2614._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-614-01' => t01,
    'HST2-614-02' => t02,
    'HST2-614-03' => t03,
    'HST2-614-04' => t04,
    _ => const [],
  };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-614-01-P-1',
      question: '1881년 일본인 교관의 훈련을 받은 신식 군대는?',
      choices: ['훈련도감', '별기군', '장용영', '어영청'],
      correctIndex: 1,
      whyPoints: '1881 별기군.',
      why: '개화 정책으로 만든 신식 군대이며, 구식 군대와 대우 차이가 컸습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-01-P-2',
      question: '청 톈진에 가서 무기 제조 기술을 배운 사절단은?',
      choices: ['조사 시찰단', '영선사', '수신사', '보빙사'],
      correctIndex: 1,
      whyPoints: '영선사 = 청, 조사 시찰단 = 일본.',
      why: '김윤식이 이끈 영선사는 톈진의 기기국에서 무기 만드는 법을 익혔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-01-P-3',
      question: '1881년 영남 유생들이 『조선책략』 유포에 반대해 올린 상소는?',
      choices: ['척화 주전론', '헌의 6조', '영남 만인소', '홍범 14조'],
      correctIndex: 2,
      whyPoints: '1881 영남 만인소 = 위정척사.',
      why: '이만손 등은 미국과의 수교를 주장한 『조선책략』과 김홍집을 비판했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-01-P-4',
      question: '임오군란이 일어난 직접적인 원인으로 알맞은 것은?',
      choices: [
        '개화당의 우정총국 정변',
        '을사늑약 체결과 외교권 상실',
        '단발령 시행과 왕비 시해',
        '구식 군인이 받은 차별과 급료 체불',
      ],
      correctIndex: 3,
      whyPoints: '1882 임오군란 = 밀린 급료 + 차별.',
      why: '겨와 모래가 섞인 쌀을 받은 구식 군인들이 들고일어났습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-01-P-5',
      question: '임오군란 뒤 청이 조선에 한 일로 알맞은 것은?',
      choices: [
        '흥선 대원군을 청으로 끌고 갔다',
        '조선에서 군대를 모두 철수했다',
        '조선의 자주국 지위를 인정했다',
        '갑오개혁을 강요했다',
      ],
      correctIndex: 0,
      whyPoints: '진압 = 청, 대원군 압송.',
      why: '청은 군대를 머물게 하고 고문을 보내 조선 내정에 깊이 간섭했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-01-P-6',
      question: '온건 개화파의 주장으로 알맞은 것은?',
      choices: [
        '청과 관계를 유지하며 점진적으로 개혁하자',
        '서양 문물을 모두 물리치자',
        '청의 간섭을 끊고 일본처럼 급히 개혁하자',
        '일본에 외교권을 맡기자',
      ],
      correctIndex: 0,
      whyPoints: '온건 = 동도서기·점진, 급진 = 메이지 유신 모델.',
      why: '김홍집·김윤식 등은 전통은 지키고 서양 기술만 받아들이자고 했습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-614-02-P-1',
      question: '갑신정변을 일으킨 중심 인물로 알맞은 사람은?',
      choices: ['김옥균', '김홍집', '전봉준', '최익현'],
      correctIndex: 0,
      whyPoints: '1884 갑신정변 = 김옥균·박영효 등 급진 개화파.',
      why: '급진 개화파는 청의 간섭에서 벗어나 빠르게 개혁하려 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-02-P-2',
      question: '갑신정변이 일어난 장소는?',
      choices: ['경복궁 중건 기념식', '환구단 즉위식', '우정총국 개국 축하연', '독립문 준공식'],
      correctIndex: 2,
      whyPoints: '우정총국 = 근대 우편 기관.',
      why: '급진 개화파는 우정총국 개국 축하 잔치를 틈타 정변을 일으켰습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-02-P-3',
      question: '갑신정변 14개조 정강의 내용으로 알맞은 것은?',
      choices: [
        '토지를 똑같이 나누어 경작한다',
        '단발령을 시행하고 태양력을 쓴다',
        '황제가 입법·사법·행정권을 모두 쥔다',
        '문벌을 폐지하고 인민 평등권을 세운다',
      ],
      correctIndex: 3,
      whyPoints: '14개조 = 사대 폐지·문벌 폐지·인민 평등.',
      why: '신분제 없는 근대 국가의 모습을 처음 구체적으로 밝혔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-02-P-4',
      question: '갑신정변이 실패한 원인으로 알맞지 않은 것은?',
      choices: [
        '백성의 지지를 얻지 못했다',
        '농민군과 힘을 합쳐 싸웠다',
        '일본의 힘에 기대었다',
        '청군이 무력으로 개입했다',
      ],
      correctIndex: 1,
      whyPoints: '실패 원인 = 외세 의존, 민중 지지 부족, 청군 개입.',
      why: '정변은 소수 관리가 위에서 일으켰고 농민과는 연결되지 않았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-02-P-5',
      question: '갑신정변 뒤 청과 일본이 맺은 조약은?',
      choices: ['시모노세키 조약', '제물포 조약', '톈진 조약', '한성 조약'],
      correctIndex: 2,
      whyPoints: '톈진 조약 = 청–일본, 1885.',
      why: '두 나라가 군대를 빼고 파병할 때 서로 알리기로 해, 뒷날 청일 전쟁의 빌미가 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-02-P-6',
      question: '1885년 러시아를 막는다며 거문도를 점령한 나라는?',
      choices: ['프랑스', '독일', '미국', '영국'],
      correctIndex: 3,
      whyPoints: '거문도 사건 = 영국(1885~1887).',
      why: '강대국의 다툼이 거세지자 조선 중립화론도 나왔습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-614-03-P-1',
      question: '1894년 고부 농민 봉기를 이끈 인물은?',
      choices: ['조병갑', '김개남', '전봉준', '최시형'],
      correctIndex: 2,
      whyPoints: '고부 봉기 = 전봉준, 군수 조병갑의 횡포.',
      why: '저수지 물세를 함부로 걷는 등 군수의 횡포에 맞서 관아를 점령했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-03-P-2',
      question: '전주 화약 뒤 농민군이 전라도 각 고을에 둔 자치 기구는?',
      choices: ['군국기무처', '통리기무아문', '집강소', '교정청'],
      correctIndex: 2,
      whyPoints: '전주 화약 → 집강소.',
      why: '농민군은 집강소에서 탐관오리 처벌 같은 개혁을 스스로 실천했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-03-P-3',
      question: '동학 농민군이 2차 봉기를 일으킨 까닭으로 알맞은 것은?',
      choices: [
        '정부가 전주 화약을 지켰다',
        '일본군이 경복궁을 점령하고 간섭했다',
        '집강소 설치가 금지되었다',
        '청이 약속과 달리 군대를 보내 주지 않았다',
      ],
      correctIndex: 1,
      whyPoints: '1차 = 탐관오리, 2차 = 일본.',
      why: '일본군이 경복궁을 점령하고 청일 전쟁을 일으키자 농민군이 다시 일어섰습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-03-P-4',
      question: '동학 농민군이 일본군과 관군에게 크게 패한 전투는?',
      choices: ['광성보 전투', '우금치 전투', '황룡촌 전투', '황토현 전투'],
      correctIndex: 1,
      whyPoints: '우금치(공주) = 패배.',
      why: '신식 무기를 갖춘 일본군·관군에게 패하고 전봉준은 붙잡혔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-03-P-5',
      question: '제1차 갑오개혁의 내용으로 알맞은 것은?',
      choices: ['과거제와 신분제를 폐지했다', '지계를 발급했다', '단발령을 내렸다', '대한국 국제를 반포했다'],
      correctIndex: 0,
      whyPoints: '갑오 = 과거제·신분제 폐지, 을미 = 단발령.',
      why: '군국기무처가 개혁을 이끌었고 농민군의 요구 일부가 반영되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-03-P-6',
      question: '을미사변 뒤 추진된 을미개혁의 내용으로 알맞은 것은?',
      choices: ['과거제 폐지와 노비 해방', '독립문 건립', '홍범 14조 반포', '단발령 시행과 태양력 사용'],
      correctIndex: 3,
      whyPoints: '을미개혁 = 단발령·태양력·건양.',
      why: '왕비 시해와 단발령에 분노한 유생과 농민이 을미의병을 일으켰습니다.',
    ),
  ];

  static const t04 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-614-04-P-1',
      question: '1883년 함경도 원산에서 주민들이 세운 우리나라 최초의 근대 학교는?',
      choices: [
        '육영 공원',
        '배재 학당',
        '이화 학당',
        '원산 학사',
      ],
      correctIndex: 3,
      whyPoints:
          '원산 학사 = 1883, 민간이 세운 최초의 근대 학교.',
      why:
          '원산 학사는 1883년 덕원·원산 주민들이 힘을 모아 세운 최초의 근대 학교입니다. 육영 공원은 1886년 정부가 세운 학교이고, 배재 학당과 이화 학당은 미국 선교사들이 세운 학교입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-04-P-2',
      question: '육영 공원에 대한 설명으로 알맞은 것은?',
      choices: [
        '정부가 세워 외국인 교사가 양반 자제와 관리를 가르친 학교',
        '주민들이 돈을 모아 문예반·무예반을 두고 세운 학교',
        '선교사가 여학생을 가르치려고 세운 여성 교육 기관',
        '일제가 한국인 아이들을 위해 세운 보통학교',
      ],
      correctIndex: 0,
      whyPoints:
          '육영 공원 = 1886, 정부, 외국인 교사.',
      why:
          '육영 공원은 1886년 정부가 세운 근대 학교로 미국인 교사가 영어와 서양 학문을 가르쳤고 학생은 양반 자제와 젊은 관리였습니다. 문예반과 무예반을 둔 학교는 원산 학사이고, 여학생을 위한 학교는 이화 학당이며, 보통학교는 1900년대 일제 아래에서 세워진 학교입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-04-P-3',
      question: '1899년 노량진과 제물포 사이에 놓인 우리나라 최초의 철도는?',
      choices: [
        '경부선',
        '경인선',
        '경의선',
        '호남선',
      ],
      correctIndex: 1,
      whyPoints:
          '경인선 = 1899, 최초의 철도.',
      why:
          '1899년 노량진~제물포 구간에 경인선이 개통되었습니다. 경부선(1905)과 경의선(1906)은 그 뒤에 일본이 러일 전쟁을 앞두고 놓았고, 호남선은 그보다 늦은 1914년에 개통되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-04-P-4',
      question: '1885년 알렌의 건의로 세워져 서양 의술로 환자를 치료한 병원은?',
      choices: [
        '혜민서',
        '광제원',
        '제중원',
        '활인서',
      ],
      correctIndex: 2,
      whyPoints:
          '제중원 = 1885, 최초의 서양식 병원.',
      why:
          '1885년 알렌의 건의로 광혜원이 세워졌고 곧 제중원으로 이름을 바꾸었습니다. 혜민서와 활인서는 조선 초기부터 있던 전통 의료 기관이고, 광제원은 1900년 대한 제국이 세운 병원입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-04-P-5',
      question: '한성순보에 대한 설명으로 알맞은 것은?',
      choices: [
        '서재필이 한글과 영문으로 펴낸 최초의 민간 신문',
        '양기탁과 베델이 국한문으로 펴낸 항일 성격의 신문',
        '천도교가 소설을 연재하며 펴낸 종교계 신문',
        '정부가 박문국에서 한문으로 열흘마다 펴낸 최초의 근대 신문',
      ],
      correctIndex: 3,
      whyPoints:
          '한성순보 = 1883, 정부, 한문, 열흘마다.',
      why:
          '한성순보는 1883년 정부 기관인 박문국에서 한문으로 열흘에 한 번 펴낸 최초의 근대 신문입니다. 한글과 영문으로 낸 민간 신문은 독립신문, 양기탁과 베델이 만든 신문은 대한매일신보, 천도교가 낸 신문은 만세보입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-614-04-P-6',
      question: '1896년 서재필이 창간한 순한글 신문은?',
      choices: [
        '독립신문',
        '황성신문',
        '한성주보',
        '대한매일신보',
      ],
      correctIndex: 0,
      whyPoints:
          '독립신문 = 1896, 서재필, 한글·영문.',
      why:
          '독립신문은 1896년 서재필이 창간하여 한글과 영문으로 낸 신문입니다. 황성신문은 국한문 신문이고, 한성주보는 정부가 펴낸 국한문 신문이며, 대한매일신보는 1904년 양기탁과 베델이 만든 신문입니다.',
    ),
  ];
}
