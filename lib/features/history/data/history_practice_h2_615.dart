import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 615 연습.
class HistoryPracticeH2615 {
  HistoryPracticeH2615._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-615-01' => t01,
    'HST2-615-02' => t02,
    'HST2-615-03' => t03,
    'HST2-615-04' => t04,
    _ => const [],
  };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-615-01-P-1',
      question: '독립 협회가 영은문 자리 근처에 세운 것은?',
      choices: ['광화문', '척화비', '환구단', '독립문'],
      correctIndex: 3,
      whyPoints: '독립문 = 자주의 상징.',
      why: '청 사신을 맞던 영은문을 헐어 낸 자리 근처에 세워 자주 독립을 드러냈습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-01-P-2',
      question: '헌의 6조를 결의한 집회는?',
      choices: ['만민 공동회', '13도 창의군', '관민 공동회', '군국기무처'],
      correctIndex: 2,
      whyPoints: '헌의 6조 = 관민 공동회(1898).',
      why: '정부 대신도 참석한 자리에서 결의했고 고종도 받아들였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-01-P-3',
      question: '독립 협회가 해산된 과정으로 알맞은 것은?',
      choices: [
        '보수 세력이 공화정을 세우려 한다고 모함했다',
        '일본이 을사늑약으로 해산시켰다',
        '스스로 해산한 뒤 이름을 신민회로 바꾸었다',
        '청군이 진압해 해산되었다',
      ],
      correctIndex: 0,
      whyPoints: '모함 → 정부 탄압 → 1898 해산.',
      why: '보수 관료가 독립 협회를 모함하자 정부는 황국 협회를 동원해 집회를 공격하고 독립 협회를 해산했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-01-P-4',
      question: '대한 제국을 선포하며 정한 연호는?',
      choices: ['개국', '건양', '융희', '광무'],
      correctIndex: 3,
      whyPoints: '1897 대한 제국, 연호 광무.',
      why: '건양은 을미개혁 때 정한 연호이고, 대한 제국의 연호는 광무입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-01-P-5',
      question: '1899년 반포한 대한국 국제의 특징으로 알맞은 것은?',
      choices: [
        '황제에게 모든 권한을 모았다',
        '국민의 권리를 자세히 적었다',
        '의회가 법을 만들게 했다',
        '총리가 군대를 통솔했다',
      ],
      correctIndex: 0,
      whyPoints: '대한국 국제 = 황제권 강조.',
      why: '군대 통솔과 법 제정 권한이 황제에게 있다고 밝혔고 국민 권리 조항은 없었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-01-P-6',
      question: '광무개혁 때 토지 소유를 증명하려고 발급한 문서는?',
      choices: ['호패', '지계', '납속책', '공명첩'],
      correctIndex: 1,
      whyPoints: '양전 사업 → 지계 발급.',
      why: '전국의 땅을 다시 측량하고 땅 주인에게 소유 증명서를 주었습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-615-02-P-1',
      question: '러일 전쟁 중 일본이 군사 요지를 마음대로 쓰려고 강요한 문서는?',
      choices: ['한일 신협약', '을사늑약', '한일 의정서', '기유각서'],
      correctIndex: 2,
      whyPoints: '1904. 2. 한일 의정서.',
      why: '대한 제국은 중립을 선언했지만 일본은 군대를 서울에 들여보내 이 문서를 강요했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-02-P-2',
      question: '을사늑약으로 대한 제국이 빼앗긴 권리는?',
      choices: ['군사 통수권', '외교권', '경찰권', '사법권'],
      correctIndex: 1,
      whyPoints: '1905 을사늑약 = 외교권, 통감부.',
      why: '외교권을 잃어 다른 나라와 직접 외교를 할 수 없게 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-02-P-3',
      question: '헤이그 특사 파견 뒤 일본이 한 일로 알맞은 것은?',
      choices: [
        '고종을 강제로 물러나게 했다',
        '통감부를 없앴다',
        '대한 제국의 중립을 인정했다',
        '간도를 대한 제국 땅으로 인정했다',
      ],
      correctIndex: 0,
      whyPoints: '1907 헤이그 특사 → 고종 퇴위.',
      why: '일본은 특사 파견을 구실로 고종을 물러나게 하고 한일 신협약을 맺었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-02-P-4',
      question: '일본이 대한 제국의 권리를 빼앗은 순서로 알맞은 것은?',
      choices: [
        '경찰권 → 사법권 → 외교권 → 군대',
        '군대 → 외교권 → 경찰권 → 사법권',
        '사법권 → 외교권 → 군대 → 경찰권',
        '외교권 → 군대 → 사법권 → 경찰권',
      ],
      correctIndex: 3,
      whyPoints: '1905 외교 → 1907 군대 → 1909 사법 → 1910 경찰.',
      why: '권리를 하나씩 빼앗은 끝에 1910년 8월 29일 국권을 강제로 빼앗았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-02-P-5',
      question: '1900년 대한 제국 칙령 제41호의 내용으로 알맞은 것은?',
      choices: [
        '독도를 일본의 영토로 넘겨주었다',
        '울릉도 주민을 모두 육지로 옮겼다',
        '울도군이 석도(독도)를 관할하게 했다',
        '백두산정계비를 새로 세우게 했다',
      ],
      correctIndex: 2,
      whyPoints: '칙령 제41호 = 울도군, 석도(독도) 관할.',
      why: '일본의 시마네현 고시(1905)보다 5년 앞서 독도를 행정 구역에 넣었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-02-P-6',
      question: '1909년 간도 협약에 대한 설명으로 알맞은 것은?',
      choices: [
        '대한 제국과 청이 국경을 확정했다',
        '청과 일본이 맺고 간도를 청 땅으로 인정했다',
        '러시아가 간도를 차지했다',
        '일본이 간도를 대한 제국 영토로 돌려주었다',
      ],
      correctIndex: 1,
      whyPoints: '간도 협약 = 청–일본, 철도 부설권과 맞바꿈.',
      why: '외교권을 잃은 대한 제국을 빼고 일본이 만주 철도 이권을 얻는 대가로 맺었습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-615-03-P-1',
      question: '을사의병 때 활약한 평민 출신 의병장은?',
      choices: ['유인석', '신돌석', '최익현', '이인영'],
      correctIndex: 1,
      whyPoints: '신돌석 = 평민 의병장(을사).',
      why: '평민 의병장이 나타나면서 의병에 참여하는 계층이 넓어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-03-P-2',
      question: '정미의병의 전투력이 크게 높아진 까닭은?',
      choices: [
        '해산된 군인이 의병에 합류해서',
        '청군이 의병을 지원해서',
        '독립 협회가 무기를 대 주어서',
        '단발령이 취소되어서',
      ],
      correctIndex: 0,
      whyPoints: '1907 군대 해산 → 해산 군인 합류.',
      why: '훈련받은 군인이 들어오면서 의병은 의병 전쟁 수준으로 커졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-03-P-3',
      question: '13도 창의군이 추진한 작전은?',
      choices: ['봉오동 전투', '청산리 전투', '우금치 전투', '서울 진공 작전'],
      correctIndex: 3,
      whyPoints: '13도 창의군 → 서울 진공 작전(1908) 실패.',
      why: '전국 의병이 연합해 서울을 되찾으려 했지만 실패했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-03-P-4',
      question: '일본의 황무지 개간권 요구를 물리친 단체는?',
      choices: ['헌정 연구회', '신민회', '보안회', '대한 자강회'],
      correctIndex: 2,
      whyPoints: '보안회(1904) = 황무지 개간권 저지.',
      why: '반대 운동을 벌여 일본의 땅 요구를 막아 냈습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-03-P-5',
      question: '신민회에 대한 설명으로 알맞은 것은?',
      choices: [
        '헌의 6조를 결의한 단체',
        '고종 퇴위에 반대하다 해산된 공개 단체',
        '황무지 개간권을 막은 단체',
        '공화정 국가 수립을 목표로 한 비밀 결사',
      ],
      correctIndex: 3,
      whyPoints: '신민회 = 공화정, 105인 사건으로 해체.',
      why: '대성 학교·오산 학교를 세우고 만주 삼원보에 독립운동 기지를 만들었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-03-P-6',
      question: '1907년 대구에서 시작된 국채 보상 운동에 대한 설명으로 알맞은 것은?',
      choices: [
        '국민 모금으로 나랏빚을 갚으려 했다',
        '통감부의 지원으로 성공했다',
        '외국 자본을 더 빌려 오자고 했다',
        '쌀 수출을 늘려 빚을 갚았다',
      ],
      correctIndex: 0,
      whyPoints: '국채 보상 = 금연·금주, 1,300만 원.',
      why: '술과 담배를 끊고 반지와 비녀를 내놓았지만 통감부의 방해로 멈추었습니다.',
    ),
  ];

  static const t04 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-615-04-P-1',
      question: '1909년 하얼빈역에서 이토 히로부미를 저격한 인물은?',
      choices: [
        '이재명',
        '장인환',
        '안중근',
        '윤봉길',
      ],
      correctIndex: 2,
      whyPoints:
          '안중근 = 1909 하얼빈 의거.',
      why:
          '안중근은 1909년 10월 만주 하얼빈역에서 한국 침략의 중심 인물인 이토 히로부미를 저격했습니다. 이재명은 이완용을 습격했고, 장인환은 미국에서 스티븐스를 저격했으며, 윤봉길은 1932년 상하이 훙커우 공원에서 의거를 일으켰습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-04-P-2',
      question: '1908년 샌프란시스코에서 일본의 침략을 옹호하던 스티븐스를 저격한 사람들은?',
      choices: [
        '안중근·우덕순',
        '이봉창·윤봉길',
        '나석주·김익상',
        '장인환·전명운',
      ],
      correctIndex: 3,
      whyPoints:
          '스티븐스 저격 = 장인환·전명운.',
      why:
          '장인환과 전명운은 미국에서 일본의 한국 침략을 옹호한 스티븐스를 저격했습니다. 우덕순은 안중근과 함께 하얼빈 의거를 준비한 사람이고, 이봉창과 윤봉길은 한인 애국단원, 나석주와 김익상은 의열단원입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-04-P-3',
      question: '안중근이 감옥에서 쓰기 시작한, 한·중·일의 협력을 주장한 글은?',
      choices: [
        '동양 평화론',
        '조선상고사',
        '독사신론',
        '한국통사',
      ],
      correctIndex: 0,
      whyPoints:
          '안중근 = 『동양 평화론』(미완).',
      why:
          '안중근은 일본의 침략을 비판하며 한·중·일이 대등하게 손잡고 평화를 지키자는 『동양 평화론』을 쓰기 시작했지만 사형당해 끝내지 못했습니다. 『조선상고사』와 『독사신론』은 신채호의 역사책, 『한국통사』는 박은식의 역사책입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-04-P-4',
      question: '1907년 정부가 우리 글자의 표기법을 연구하려고 세운 기관은?',
      choices: [
        '조선어 학회',
        '국문 연구소',
        '박문국',
        '육영 공원',
      ],
      correctIndex: 1,
      whyPoints:
          '국문 연구소 = 1907, 정부.',
      why:
          '국문 연구소는 1907년 대한제국 정부가 세워 우리 글자의 쓰는 법을 연구했습니다. 조선어 학회는 1931년 이름을 바꾼 민간 학회이고, 박문국은 한성순보를 펴낸 기관이며, 육영 공원은 1886년 세운 학교입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-04-P-5',
      question: '『국어 문법』(1910)을 펴낸 한글 학자는?',
      choices: [
        '박은식',
        '최남선',
        '주시경',
        '유길준',
      ],
      correctIndex: 2,
      whyPoints:
          '주시경 = 『국어 문법』, 한글 연구.',
      why:
          '주시경은 한글을 과학적으로 연구해 『국어 문법』을 펴내고 한글 교육에 힘쓴 학자입니다. 박은식은 『한국통사』를 쓴 역사가, 최남선은 잡지 『소년』을 펴낸 문학가이자 역사가, 유길준은 『서유견문』을 쓴 개화 사상가입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-615-04-P-6',
      question: '의거와 의병 활동의 차이로 알맞은 것은?',
      choices: [
        '의거는 대규모 군대를 이끌고 전투를 벌이는 방식이다',
        '의거는 신문과 학교로 국민을 가르치는 방식이다',
        '의거는 일본과의 외교 교섭으로 문제를 푸는 방식이다',
        '의거는 침략에 앞장선 인물을 직접 처단하려는 행동이다',
      ],
      correctIndex: 3,
      whyPoints:
          '의거 = 침략 책임자를 직접 처단.',
      why:
          '안중근이나 장인환·전명운처럼 침략의 책임자를 직접 응징하려는 행동이 의거입니다. 대규모 군대로 싸우는 것은 의병, 신문과 학교로 국민을 깨우는 것은 애국 계몽 운동, 외교 교섭은 헤이그 특사 파견 같은 방법입니다.',
    ),
  ];
}
