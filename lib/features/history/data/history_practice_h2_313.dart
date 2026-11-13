import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-1-3 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2313 {
  HistoryPracticeH2313._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-313-01' => munbeol,
    'HST2-313-02' => militaryCoup,
    'HST2-313-03' => uprising,
    _ => const [],
  };

  static const munbeol = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-313-01-P-1',
      question: '왕실과 혼인하거나 음서로 여러 대 고위 관료를 낸 가문을 무엇이라 하는가?',
      choices: ['호족', '6두품', '향리', '문벌 귀족'],
      correctIndex: 3,
      whyPoints:
          '문벌 귀족 = 혼인·음서·공음전.\n'
          '경원 이씨=이자겸, 경주 김씨=김부식.',
      why:
          '문벌 귀족입니다. 경원 이씨·경주 김씨가 대표입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-01-P-2',
      question: '정지상·묘청 등 서경 세력이 수도 이전의 근거로 내세운 것은?',
      choices: ['골품제', '전시과', '풍수지리설', '9주 5소경'],
      correctIndex: 2,
      whyPoints:
          '서경 천도 근거 = 풍수지리설.\n'
          '칭제건원 = 황제·독자 연호.',
      why:
          '풍수지리설입니다. 서경이 땅의 근본이라는 주장입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-01-P-3',
      question: '이자겸의 난 이후 문벌 사회와 왕실에 대한 설명으로 알맞은 것은?',
      choices: [
        '문벌이 동요하고 왕실의 권위가 추락했다',
        '왕권이 곧바로 황제 중심으로 안정되었다',
        '귀족 대신 향리가 정치를 이끌게 되었다',
        '금이 개경을 점령해 왕실을 옮기게 했다',
      ],
      correctIndex: 0,
      whyPoints:
          '이자겸의 난 이후 = 문벌 동요, 왕권 추락.\n'
          '황제로 안정된 것이 아님.',
      why:
          '외척 이자겸이 왕위까지 넘보자 문벌 귀족 사회가 흔들렸고, 궁궐이 불타는 등 왕실의 권위도 크게 떨어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-01-P-4',
      question: '묘청이 주장한 일로 알맞은 것은?',
      choices: [
        '금을 큰 나라로 받들고 독자 연호를 쓰지 말자',
        '황제를 칭하고 독자 연호를 쓰며 금을 정벌하자',
        '송악을 버리고 철원으로 돌아가 후고구려를 잇자',
        '음서를 폐지하고 문벌 귀족의 과거만 남기자',
      ],
      correctIndex: 1,
      whyPoints:
          '칭제건원 = 황제·독자 연호.\n'
          '금 정벌, 금 사대 반대.',
      why:
          '묘청은 서경으로 도읍을 옮기고, 왕을 황제라 부르며 독자적인 연호를 쓰고, 금을 정벌하자고 주장했습니다. 금을 섬기자는 쪽은 김부식 등 개경 세력입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-01-P-5',
      question: '묘청의 난을 진압한 인물은?',
      choices: ['이자겸', '정중부', '김부식', '최충헌'],
      correctIndex: 2,
      whyPoints:
          '묘청 진압 = 김부식 (1135).\n'
          '이자겸 = 1126년 난.',
      why:
          '김부식이 이끄는 관군이 1년 넘게 버틴 서경을 함락해 묘청의 난을 진압했습니다. 이자겸은 그보다 앞서 난을 일으킨 외척입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-01-P-6',
      question: '이자겸이 권력을 키운 주된 수단은?',
      choices: [
        '무신들과 손잡고 정변을 일으킨 무인 관계',
        '서경 천도를 주장하며 묘청을 지원한 관계',
        '빈공과에 합격해 당에서 관직을 받은 관계',
        '예종·인종에게 딸을 시집보낸 외척 관계',
      ],
      correctIndex: 3,
      whyPoints:
          '이자겸 = 경원 이씨, 외척 혼인.\n'
          '난 = 1126년.',
      why:
          '경원 이씨의 거듭된 혼인입니다. 1126년 난으로 이어집니다.',
    ),
  ];

  static const militaryCoup = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-313-02-P-1',
      question: '무신 정변 직후 무신들이 권력 기반으로 삼은 회의 기구는?',
      choices: ['정방', '서방', '삼사', '중방'],
      correctIndex: 3,
      whyPoints:
          '중방 = 정변 직후 무신 회의.\n'
          '정방 = 최우의 인사 기구.',
      why:
          '정변 직후 무신들은 무신 회의 기구인 중방을 중심으로 나라를 다스렸습니다. 정방은 뒤에 최우가 인사권을 쥐려고 집에 둔 기구입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-02-P-2',
      question: '무신 쟁탈에서 이겨 4대 60여 년 최씨 정권을 연 인물은?',
      choices: ['최충헌', '정중부', '이의방', '경대승'],
      correctIndex: 0,
      whyPoints:
          '최충헌 = 4대 60여 년.\n'
          '이의민을 제거하고 집권.',
      why:
          '최충헌은 이의민을 몰아내고 권력을 잡아, 아들 최우 등 4대 60여 년 동안 이어진 최씨 정권을 열었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-02-P-3',
      question: '1170년 무신 정변을 일으킨 무신으로 알맞은 짝은?',
      choices: ['정중부와 이의민', '정중부와 이의방', '최충헌과 최우', '묘청과 정지상'],
      correctIndex: 1,
      whyPoints:
          '정변 = 정중부·이의방 (1170).\n'
          '이의민 = 뒤에 집권한 천민 출신 무신.',
      why:
          '이의민이 아니라 이의방입니다. 이의민→이의방이 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-02-P-4',
      question: '무신 정변 이후 정치에 대한 설명으로 알맞은 것은?',
      choices: [
        '문벌 귀족이 바로 권력을 회복하였다',
        '훈요 10조가 지켜지며 정치가 안정되었다',
        '왕권이 크게 강해져 안정을 되찾았다',
        '무신들의 권력 다툼으로 불안정했다',
      ],
      correctIndex: 3,
      whyPoints:
          '정변 이후 = 무신 사이의 권력 다툼.\n'
          '문벌이 바로 회복된 것이 아님.',
      why:
          '무신 정변 뒤에는 무신들끼리 권력을 차지하려고 다투어 집권자가 자주 바뀌었기 때문에 정치가 불안했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-02-P-5',
      question: '최충헌이 국정을 총괄하려고 설치한 기구는?',
      choices: ['중서문하성', '국자감', '교정도감', '흑창'],
      correctIndex: 2,
      whyPoints:
          '교정도감 = 최충헌, 국정 총괄.\n'
          '중방 = 정변 직후 무신 회의.',
      why:
          '최충헌은 교정도감을 설치해 나라의 중요한 일을 결정하고 집행했습니다. 교정도감의 우두머리인 교정별감은 최씨 집권자가 대대로 맡았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-02-P-6',
      question: '무신 차별의 예로 알맞은 것은?',
      choices: [
        '무과가 문과보다 자주 열려 무신이 재추 회의를 독점하고 문신을 차별했다',
        '문신이 고위 관직·군 지휘권을 쥐고 무신은 토지 분배에서도 차별받았다',
        '무신만 음서로 재상에 오르고 문신은 군인전만 받아 불만이 매우 컸다',
        '양계의 병마사 자리만 문신에게 주고 무신은 개경 문한을 맡았다',
      ],
      correctIndex: 1,
      whyPoints:
          '무신 차별 = 고위 관직·군 지휘권·토지·군인전.\n'
          '문벌 사회의 모순이 배경.',
      why:
          '무신은 고위 관직·군 지휘권·토지 분배에서 불리한 대우를 받았습니다.',
    ),
  ];

  static const uprising = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-313-03-P-1',
      question: '도방과 함께 무신 정권을 지킨 군사 기반은?',
      choices: ['삼별초', '6위', '주현군', '청해진'],
      correctIndex: 0,
      whyPoints:
          '삼별초 = 좌별초·우별초·신의군.\n'
          '도방 = 사병. 별무반 = 윤관.',
      why:
          '삼별초입니다. 사병이면서 공적 임무도 수행합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-03-P-2',
      question: '공주 명학소에서 특수 구역 차별과 세금에 반발해 봉기한 형제는?',
      choices: ['김사미·효심', '만적과 이의민', '망이·망소이', '정중부·이의방'],
      correctIndex: 2,
      whyPoints:
          '망이·망소이 = 공주 명학소.\n'
          '김사미·효심 = 경상도.',
      why:
          '망이·망소이입니다. 김사미·효심은 경상도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-03-P-3',
      question: '최우가 관리 인사를 독점하려고 집에 둔 기구는?',
      choices: ['정방', '중방', '서방', '교정도감'],
      correctIndex: 0,
      whyPoints:
          '정방 = 최우, 인사.\n'
          '중방 = 정변 직후 무신 회의.',
      why:
          '최우는 관리 임명권을 손에 넣으려고 자기 집에 정방을 두었습니다. 중방은 무신 정변 직후 무신들의 회의 기구입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-03-P-4',
      question: '천민 출신 집권자의 등장과 농민·천민 봉기에 대한 설명은?',
      choices: [
        '봉기는 없었고 천민 출신 집권자도 등장하지 않았다',
        '발해가 다시 건국되어 무신 정권이 바로 무너졌다',
        '신분 상승 기대와 수탈이 겹쳐 전국에서 봉기가 일어났다',
        '음서가 폐지되어 농민·천민 봉기가 곧 끝났다',
      ],
      correctIndex: 2,
      whyPoints:
          '까닭 = 수탈, 하극상, 신분 상승 기대.\n'
          '음서 폐지로 끝난 것이 아님.',
      why:
          '천민 출신 이의민이 권력을 잡는 것을 보고 신분을 높일 수 있다는 기대가 커졌습니다. 여기에 지배층의 수탈까지 겹쳐 전국에서 농민과 천민이 봉기했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-03-P-5',
      question: '개경에서 신분 해방을 꾀한 최충헌의 사노비는?',
      choices: ['망이', '묘청', '척준경', '만적'],
      correctIndex: 3,
      whyPoints:
          '만적 = 개경, 최충헌의 사노비.\n'
          '망이 = 명학소 농민.',
      why:
          '최충헌의 노비 만적은 노비 문서를 불태우고 신분 해방을 이루려 했지만, 계획이 미리 알려져 실패했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-313-03-P-6',
      question: '최우가 문인을 불러 자문하게 한 기구는?',
      choices: ['정방', '서방', '중방', '삼별초'],
      correctIndex: 1,
      whyPoints:
          '서방 = 문인 자문(최우).\n'
          '정방 = 인사. 중방 = 무신 회의.',
      why:
          '서방입니다. 정방은 인사, 중방은 무신 회의입니다.',
    ),
  ];
}
