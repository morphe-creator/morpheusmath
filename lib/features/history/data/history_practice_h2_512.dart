import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 512 연습.
class HistoryPracticeH2512 {
  HistoryPracticeH2512._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-512-01' => t01,
        'HST2-512-02' => t02,
        'HST2-512-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-512-01-P-1',
      question: '영조가 붕당의 대립을 줄이고 왕권을 세우려고 본격적으로 펼친 정치는?',
      choices: [
        '탕평책',
        '세도 정치',
        '위화도 회군',
        '대동법',
      ],
      correctIndex: 0,
      whyPoints:
          '영조 = 탕평책.\n'
          '세도 정치는 정조 이후입니다.',
      why:
          '탕평은 붕당의 세력을 고르게 해 왕이 가운데 서려는 정치입니다. 세도 정치는 소수 외척 가문이 권력을 쥔 다음 이야기의 이름입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-01-P-2',
      question: '영조가 백성의 군역 부담을 줄이려고 시행한 제도는?',
      choices: [
        '대동법',
        '영정법',
        '균역법',
        '호패법',
      ],
      correctIndex: 2,
      whyPoints:
          '균역법 = 군포 1필, 영조.',
      why:
          '균역법은 군포 두 필을 한 필로 줄인 영조의 개혁입니다. 대동법은 공물을 쌀 등으로 바꾼 제도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-01-P-3',
      question: '영조가 성균관 앞에 세워 붕당 싸움을 금한 것은?',
      choices: [
        '독립문',
        '탕평비',
        '척화비',
        '광화문',
      ],
      correctIndex: 1,
      whyPoints:
          '탕평비 = 성균관 앞, 영조.',
      why:
          '영조는 탕평의 뜻을 돌에 새겨 성균관 앞에 탕평비를 세웠습니다. 척화비는 흥선 대원군이 통상 거부를 알리던 비석입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-01-P-4',
      question: '영조의 조치로 알맞은 것은?',
      choices: [
        '붕당의 근거지인 서원을 대폭 정리했다',
        '규장각을 설치해 정치 기구로 키웠다',
        '친위 부대인 장용영을 설치했다',
        '수원 화성을 쌓아 새 도시로 삼았다',
      ],
      correctIndex: 0,
      whyPoints:
          '서원 정리 = 영조.\n'
          '규장각·장용영·화성은 정조입니다.',
      why:
          '영조는 서원을 줄이고 이조 전랑의 힘을 약하게 했습니다. 규장각과 장용영, 화성은 정조의 손에서 이루어진 일입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-01-P-5',
      question: '영조가 백성의 억울함을 알리도록 다시 연 것은?',
      choices: [
        '만민 공동회',
        '집강소',
        '향약',
        '신문고',
      ],
      correctIndex: 3,
      whyPoints:
          '신문고 부활 = 영조.',
      why:
          '신문고는 백성이 억울한 일을 왕에게 알리던 북입니다. 영조가 이를 다시 열어 민심을 듣고자 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-01-P-6',
      question: '영조가 약화한 권한으로 알맞은 것은?',
      choices: [
        '훈련도감의 삼수병 편성권',
        '대동법에 따른 공인의 물품 조달권',
        '이조 전랑의 추천·선발 권한',
        '북인이 벌인 의병 활동의 지휘권',
      ],
      correctIndex: 2,
      whyPoints:
          '이조 전랑 권한 약화 = 영조.\n'
          '산림의 존재도 인정하지 않습니다.',
      why:
          '이조 전랑은 품계는 낮아도 3사 선발과 후임 추천 권한이 컸습니다. 영조는 그 특권을 줄여 왕권을 세웁니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-512-02-P-1',
      question: '정조가 학문 연구와 정책을 뒷받침하려고 키운 기구는?',
      choices: [
        '집현전',
        '홍문관',
        '규장각',
        '성균관',
      ],
      correctIndex: 2,
      whyPoints:
          '규장각 = 정조.\n'
          '집현전은 세종, 세조가 폐지합니다.',
      why:
          '규장각은 왕실 도서관에서 출발해 정조 때 학문과 정책의 중심이 됩니다. 젊은 관료를 다시 가르친 초계문신제도 여기서 이루어집니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-02-P-2',
      question: '정조가 수원에 쌓아 정치와 군사의 이상을 담으려 한 성은?',
      choices: [
        '남한산성',
        '북한산성',
        '화성',
        '수원 행궁',
      ],
      correctIndex: 2,
      whyPoints:
          '화성 = 정조, 수원.',
      why:
          '정조는 사도세자의 묘를 수원으로 옮기고 화성을 쌓았습니다. 건축의 독창성을 인정받아 세계 유산이 됩니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-02-P-3',
      question: '정조의 친위 부대로 알맞은 것은?',
      choices: [
        '장용영',
        '훈련도감',
        '속오군',
        '별기군',
      ],
      correctIndex: 0,
      whyPoints:
          '장용영 = 정조 친위.\n'
          '훈련도감은 왜란 때의 직업 군인입니다.',
      why:
          '장용영은 도성의 내영과 화성 외영으로 나뉜 왕의 친위 부대입니다. 훈련도감과 시대가 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-02-P-4',
      question: '정조의 통공 정책으로 알맞은 것은?',
      choices: [
        '육의전을 뺀 시전의 금난전권을 없애 장사를 더 자유롭게 했다',
        '육의전을 포함해 모든 시전의 상업 특권을 없애고 난전만 남겼다',
        '대동법을 처음 실시해 공물을 쌀로 내게 하고 상업을 장려했다',
        '군포를 2필로 되돌려 균역법 이전 제도로 다시 돌려 놓았다',
      ],
      correctIndex: 0,
      whyPoints:
          '통공 = 금난전권 폐지(육의전 제외).',
      why:
          '시전 상인이 난전을 막던 특권을 줄여, 허가받지 않은 장사도 숨 쉴 틈을 준 정책입니다. 육의전은 예외로 남겼습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-02-P-5',
      question: '정조의 탕평에 대한 설명으로 알맞은 것은?',
      choices: [
        '북인만 등용했다',
        '서원만 늘렸다',
        '이조 전랑의 권한을 처음 만들었다',
        '외척을 밀어내고 남인과 소론도 등용했다',
      ],
      correctIndex: 3,
      whyPoints:
          '정조 = 노론 외 남인·소론.',
      why:
          '정조는 외척을 멀리하고 밀려 있던 남인과 소론도 자리에 올립니다. 붕당을 고르게 쓴 정치가 잠시 안정을 가져옵니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-02-P-6',
      question: '정조가 젊은 관료를 규장각에서 다시 가르친 제도는?',
      choices: [
        '음서',
        '초계문신제',
        '과거',
        '호포제',
      ],
      correctIndex: 1,
      whyPoints:
          '초계문신제 = 정조, 젊은 관료 재교육.',
      why:
          '서른일곱 살 이하의 유능한 관리를 왕이 직접 다시 가르친 제도입니다. 사람을 키워 왕권을 뒷받침하려는 뜻이 있습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-512-03-P-1',
      question: '어린 순조가 즉위한 뒤 외척 가문이 권력을 독점한 정치를 무엇이라 하는가?',
      choices: [
        '탕평 정치',
        '세도 정치',
        '붕당 정치',
        '위정척사',
      ],
      correctIndex: 1,
      whyPoints:
          '세도 = 소수 외척 가문.\n'
          '탕평은 왕이 가운데 선 정치입니다.',
      why:
          '세도 정치는 왕실과 혼인한 소수 가문이 국정을 쥔 형태입니다. 순조부터 철종까지 60여 년 이어집니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-03-P-2',
      question: '세도 가문이 주로 장악한 기구는?',
      choices: [
        '의정부',
        '비변사',
        '사간원',
        '성균관',
      ],
      correctIndex: 1,
      whyPoints:
          '세도의 본거지 = 비변사.',
      why:
          '왜란 이후 나라의 큰일이 모이던 비변사를 세도 가문이 움켜쥐었습니다. 의정부가 아니라 비변사입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-03-P-3',
      question: '삼정에 들어가지 않는 것은?',
      choices: [
        '대동법',
        '전정',
        '군정',
        '환곡',
      ],
      correctIndex: 0,
      whyPoints:
          '삼정 = 전정·군정·환곡.\n'
          '대동법은 공납 개혁입니다.',
      why:
          '삼정은 땅의 세금, 군포, 봄의 환곡이 문란해진 세 줄입니다. 대동법은 그보다 앞선 공물 개혁의 이름입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-03-P-4',
      question: '환곡에 대한 설명으로 알맞은 것은?',
      choices: [
        '죽은 사람에게까지 군포를 물려 백성의 부담을 키운 황구첨정의 일이다',
        '토지 1결당 쌀 4~6두로 전세를 고정해 지주의 부담을 줄인 영정법의 일이다',
        '시전의 금난전권을 없애 난전 상인의 장사를 자유롭게 한 신해통공의 일이다',
        '봄에 곡식을 빌려 주고 가을에 이자를 붙여 받던 구호가 높은 이자로 변질되었다',
      ],
      correctIndex: 3,
      whyPoints:
          '환곡 = 구호 → 고리 대여.\n'
          '삼정 중 폐해가 가장 큽니다.',
      why:
          '가난한 봄을 넘기려고 관청 곡식을 빌렸다가, 가을의 이자가 커지며 빚이 된 이야기입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-03-P-5',
      question: '정부가 삼정의 문란을 살피려고 보낸 사람은?',
      choices: [
        '공인',
        '선무군관',
        '암행어사',
        '탕평파',
      ],
      correctIndex: 2,
      whyPoints:
          '암행어사 = 비밀 파견, 수령 비리 탐문.',
      why:
          '암행어사는 몰래 지방을 돌며 수령의 비리와 백성의 어려움을 왕에게 보고했습니다. 그러나 세도의 뿌리를 뽑지는 못했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-512-03-P-6',
      question: '세도 정치가 이어진 왕으로 알맞은 것은?',
      choices: [
        '영조·정조·순조',
        '숙종·영조·정조',
        '태종·세종·세조',
        '순조·헌종·철종',
      ],
      correctIndex: 3,
      whyPoints:
          '세도 = 순조·헌종·철종 60여 년.',
      why:
          '영조와 정조는 탕평의 왕입니다. 세도는 정조 이후 어린 순조가 즉위하면서 열립니다.',
    ),
  ];
}
