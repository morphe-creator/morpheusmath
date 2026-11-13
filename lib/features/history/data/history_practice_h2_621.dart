import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 621 연습.
class HistoryPracticeH2621 {
  HistoryPracticeH2621._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-621-01' => t01,
        'HST2-621-02' => t02,
        'HST2-621-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-621-01-P-1',
      question: '1876년 일본과 맺어 부산·원산·인천을 연 조약은?',
      choices: [
        '을사늑약',
        '강화도 조약',
        '제물포 조약',
        '한성 조약',
      ],
      correctIndex: 1,
      whyPoints:
          '강화도 조약 = 개항.',
      why:
          '항구가 열리자 일본 상인이 들어와 쌀을 사 가면서 곡물값이 올랐습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-01-P-2',
      question: '일본의 황무지 개간권 요구를 철회시킨 단체는?',
      choices: [
        '보안회',
        '신간회',
        '의열단',
        '훈련도감',
      ],
      correctIndex: 0,
      whyPoints:
          '보안회 = 개간권 반대.',
      why:
          '반대 운동을 벌여 일본의 황무지 개간권 요구를 물리쳤습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-01-P-3',
      question: '열강이 철도·광산·삼림 이권을 본격적으로 빼앗아 간 시기는?',
      choices: [
        '임오군란 직후',
        '세종 때',
        '아관파천 이후',
        '광복 직후',
      ],
      correctIndex: 2,
      whyPoints:
          '아관 파천 이후 열강의 이권 침탈.',
      why:
          '열강이 이권을 앞다투어 가져간 것은 임오군란 직후가 아니라 아관 파천 이후입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-01-P-4',
      question: '곡식이 밖으로 나가지 못하게 지방관이 내린 명령은?',
      choices: [
        '금난전권',
        '대동법',
        '균역법',
        '방곡령',
      ],
      correctIndex: 3,
      whyPoints:
          '방곡령 = 곡물 반출 금지.',
      why:
          '일본은 손해를 보았다며 항의해 배상금을 받아 냈습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-01-P-5',
      question: '화폐 정리 사업의 결과로 알맞은 것은?',
      choices: [
        '모든 농민이 부자가 되었다',
        '국내 상공인이 큰 타격을 입었다',
        '상평통보가 처음 주조되었다',
        '공인이 사라졌다',
      ],
      correctIndex: 1,
      whyPoints:
          '일본 제일은행권 통용.',
      why:
          '대한 제국의 백동화를 거두고 일본 제일은행권을 쓰게 한 사업입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-01-P-6',
      question: '1907년 국민 성금으로 외채를 갚으려 한 운동은?',
      choices: [
        '국채 보상 운동',
        '물산 장려 운동',
        '브나로드 운동',
        '새마을 운동',
      ],
      correctIndex: 0,
      whyPoints:
          '국채 보상 1907.',
      why:
          '대구에서 시작되어 전국으로 번졌으나 통감부의 방해로 중단되었습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-621-02-P-1',
      question: '기한 내 신고하지 않은 땅이 총독부 소유가 된 정책은?',
      choices: [
        '산미 증식 계획',
        '남면북양 정책',
        '토지 조사 사업',
        '균역법',
      ],
      correctIndex: 2,
      whyPoints:
          '토지 조사 = 신고주의, 지세 증가.',
      why:
          '회사령은 공장 설립의 허가제이고, 땅을 장악한 쪽은 토지 조사 사업입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-02-P-2',
      question: '일본의 식량 문제를 한국 쌀로 메우려 한 정책은?',
      choices: [
        '대동법',
        '영정법',
        '새마을 운동',
        '산미 증식 계획',
      ],
      correctIndex: 3,
      whyPoints:
          '산미 증식 1920~1934.',
      why:
          '늘어난 생산량보다 많은 쌀이 일본으로 반출되어 한국인의 쌀 소비가 줄었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-02-P-3',
      question: '남쪽은 면화, 북쪽은 양 사육을 강요한 정책은?',
      choices: [
        '북학',
        '통신사',
        '남면북양 정책',
        '모내기법',
      ],
      correctIndex: 2,
      whyPoints:
          '남면북양 = 원료 확보.',
      why:
          '대공황 이후 일본 방직 공장에 원료를 대려고 남쪽에는 면화, 북쪽에는 양을 기르게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-02-P-4',
      question: '회사를 세울 때 조선 총독의 허가를 받게 한 법령은?',
      choices: [
        '회사령',
        '홍범 14조',
        '경국대전',
        '대한국 국제',
      ],
      correctIndex: 0,
      whyPoints:
          '회사령 = 민족 자본 억제.',
      why:
          '한국인의 회사 설립을 어렵게 해 일본 기업이 주요 사업을 차지하게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-02-P-5',
      question: '1938년 인력과 물자 수탈의 근거가 된 법은?',
      choices: [
        '국가 총동원법',
        '균역법',
        '호패법',
        '과전법',
      ],
      correctIndex: 0,
      whyPoints:
          '국가 총동원법 1938.',
      why:
          '이 법을 근거로 징용과 공출이 이루어졌고, 일본군 ‘위안부’ 피해도 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-02-P-6',
      question: '토지 조사 사업의 결과로 알맞은 것은?',
      choices: [
        '모든 농민이 땅을 얻어 자영농이 되고 소작이 거의 사라졌다',
        '총독부의 지세 수입이 늘고 땅이 동양 척식 등으로 넘어갔다',
        '산미 증식 계획이 즉시 폐지되어 일본으로 가던 쌀 수탈이 끊겼다',
        '상평통보가 부활하여 조선의 옛 화폐가 전국에서 다시 쓰였다',
      ],
      correctIndex: 1,
      whyPoints:
          '미신고 토지 → 총독부 → 척식 회사.',
      why:
          '총독부는 이 사업으로 많은 땅과 안정된 지세 수입을 얻어 식민 통치의 경제 기반을 마련했습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-621-03-P-1',
      question: '1923년 소작료를 크게 낮춘 쟁의가 일어난 곳은?',
      choices: [
        '원산',
        '암태도',
        '제암리',
        '봉오동',
      ],
      correctIndex: 1,
      whyPoints:
          '암태도 소작 쟁의.',
      why:
          '1년 가까운 투쟁 끝에 소작료를 4할로 낮추었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-03-P-2',
      question: '일제 강점기 최대 규모의 노동 운동은?',
      choices: [
        '임오군란',
        '갑신정변',
        '집강소',
        '원산 총파업',
      ],
      correctIndex: 3,
      whyPoints:
          '원산 총파업 1929.',
      why:
          '일본인 감독의 노동자 폭행이 발단이 되어 원산 지역 노동자들이 일손을 놓았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-03-P-3',
      question: '형평 운동을 전개한 사람들은?',
      choices: [
        '훈구 대신',
        '백정',
        '왜구',
        '별기군',
      ],
      correctIndex: 1,
      whyPoints:
          '백정의 평등 요구.',
      why:
          '백정이 사회적 차별을 없애고 평등한 대우를 받으려 한 운동입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-03-P-4',
      question: '농민·노동 운동의 성격으로 알맞은 것은?',
      choices: [
        '일본 총독을 지지하고 총독 정치를 도운 운동이다',
        '문화 통치를 찬성하고 자치론만 따른 운동이다',
        '생존권 투쟁이면서 항일 민족 운동의 성격을 지녔다',
        '3·1 운동을 기념해 총독부에 청원만 올린 일이다',
      ],
      correctIndex: 2,
      whyPoints:
          '생존권 요구 → 항일 운동.',
      why:
          '지주와 공장 주인 뒤에 일본 경찰과 총독부가 있어 생존권 투쟁이 항일 운동으로 이어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-03-P-5',
      question: '일제가 군량미와 무기를 위해 농기구까지 빼앗아 간 일은?',
      choices: [
        '대동법',
        '과전법',
        '호패법',
        '공출',
      ],
      correctIndex: 3,
      whyPoints:
          '금속·미곡 공출.',
      why:
          '전쟁 말기에는 쌀은 물론 놋그릇과 숟가락까지 거두어 갔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-621-03-P-6',
      question: '‘어린이’라는 말을 쓰며 아동의 처우를 개선하려 한 운동은?',
      choices: [
        '소년 운동',
        '위정척사',
        '남면북양',
        '삼국 간섭',
      ],
      correctIndex: 0,
      whyPoints:
          '소년 운동 = 어린이 인권.',
      why:
          '방정환 등은 어린이도 한 사람의 인격체로 존중해야 한다고 주장했습니다.',
    ),
  ];
}
