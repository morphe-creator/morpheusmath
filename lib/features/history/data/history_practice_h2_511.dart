import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 511 연습.
class HistoryPracticeH2511 {
  HistoryPracticeH2511._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-511-01' => t01,
        'HST2-511-02' => t02,
        'HST2-511-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-511-01-P-1',
      question: '임진왜란과 병자호란을 겪으면서 국정 전반을 맡게 된 기구는?',
      choices: [
        '비변사',
        '의정부',
        '승정원',
        '사헌부',
      ],
      correctIndex: 0,
      whyPoints:
          '비변사 = 왜란 이후 최고 기구.\n'
          '의정부는 힘이 빠집니다.',
      why:
          '비변사는 처음엔 변방의 급한 일만 의논하는 임시 회의였습니다. 왜란을 겪으며 군사와 행정까지 거의 모든 일을 맡게 됩니다. 의정부는 그 반대편에서 힘이 빠진 자리입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-01-P-2',
      question: '훈련도감의 삼수병에 들어가지 않는 것은?',
      choices: [
        '포수',
        '살수',
        '사수',
        '수군',
      ],
      correctIndex: 3,
      whyPoints:
          '삼수병 = 포수·살수·사수.\n'
          '수군은 바다의 군대입니다.',
      why:
          '훈련도감은 조총을 다루는 포수, 창칼을 쓰는 살수, 활을 쏘는 사수로 이루어집니다. 수군은 바다를 지키는 별개의 군대입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-01-P-3',
      question: '조선 후기 비변사로 권력이 모인 결과로 알맞은 것은?',
      choices: [
        '의정부와 6조가 더 세졌다',
        '왕권이 크게 강화되었다',
        '의정부와 6조의 기능이 줄고 왕권도 약해졌다',
        '비변사가 폐지되고 승정원이 국정을 맡았다',
      ],
      correctIndex: 2,
      whyPoints:
          '일이 비변사로 모임 → 의정부·6조 약화, 왕권 약화.',
      why:
          '한곳으로 일이 몰리면 다른 자리는 빈손이 됩니다. 비변사가 세졌다고 해서 왕이 세진 것은 아닙니다. 의정부와 6조가 약해지면서 왕권도 함께 약해졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-01-P-4',
      question: '일정한 급료를 받는 직업 군인으로 둔 중앙군은?',
      choices: [
        '속오군',
        '훈련도감',
        '향군',
        '광군',
      ],
      correctIndex: 1,
      whyPoints:
          '훈련도감 = 급료를 받는 중앙군.\n'
          '속오군은 지방군입니다.',
      why:
          '훈련도감은 왜란 중에 급료를 주는 직업 군인으로 만들었습니다. 속오군은 평소 생업을 하다 유사시에 싸우는 지방군입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-01-P-5',
      question: '양반부터 노비까지 편성하고, 평소에는 생업을 하다 전쟁이 나면 싸우게 한 지방군은?',
      choices: [
        '5군영',
        '훈련도감',
        '별기군',
        '속오군',
      ],
      correctIndex: 3,
      whyPoints:
          '속오군 = 지방군, 평시 생업.\n'
          '5군영은 중앙군입니다.',
      why:
          '속오군은 지방에서 모두를 편성해 농한기에 훈련하고 유사시에 싸우게 하려는 군대였습니다. 5군영은 서울을 지키는 중앙군입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-01-P-6',
      question: '5군영에 대한 설명으로 알맞은 것은?',
      choices: [
        '지방의 노비만으로 편성해 외적을 막던 군대이다',
        '세종 때 4군 6진을 지키는 북방 수비 군대이다',
        '훈련도감 뒤에 어영청 등을 더해 중앙군을 갖춘 것이다',
        '고려의 광군을 이어 부른 중앙군 편성 이름이다',
      ],
      correctIndex: 2,
      whyPoints:
          '5군영 = 훈련도감·어영청·총융청·수어청·금위영.',
      why:
          '훈련도감 뒤에 네 군영이 더해져 다섯이 됩니다. 서울과 궁궐을 지키는 후기 중앙군이며, 서인 정권의 버팀목이 되기도 했습니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-511-02-P-1',
      question: '풍년과 흉년에 관계없이 토지 1결당 쌀 4~6두를 내게 한 제도는?',
      choices: [
        '대동법',
        '영정법',
        '균역법',
        '과전법',
      ],
      correctIndex: 1,
      whyPoints:
          '영정법 = 전세 고정, 1결 4~6두.\n'
          '대동법은 공납을 고칩니다.',
      why:
          '영정법은 땅의 세금을 숫자로 고정한 일입니다. 대동법은 특산물을 쌀 등으로 바꾼 공납 개혁이고, 균역법은 군포를 줄인 군역 개혁입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-02-P-2',
      question: '집마다 내던 토산물을 토지 기준으로 쌀·베·동전 등으로 내게 한 제도는?',
      choices: [
        '대동법',
        '영정법',
        '균역법',
        '직전법',
      ],
      correctIndex: 0,
      whyPoints:
          '대동법 = 공납 개혁, 공인 등장.',
      why:
          '대동법은 공물의 폐단을 줄이려고 땅을 기준으로 일정한 물품을 내게 한 제도입니다. 광해군 때 경기도에서 시작해 전국으로 퍼지는 데 오랜 시간이 걸렸습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-02-P-3',
      question: '영조가 군포를 2필에서 1필로 줄인 제도는?',
      choices: [
        '대동법',
        '균역법',
        '영정법',
        '호패법',
      ],
      correctIndex: 1,
      whyPoints:
          '균역법 = 군포 1필, 영조.\n'
          '대동법은 공납입니다.',
      why:
          '균역법은 백성의 군역 부담을 덜어 준 영조의 개혁입니다. 줄어든 수입은 결작과 선무군관포 등으로 메웠습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-02-P-4',
      question: '대동법의 결과로 알맞은 것은?',
      choices: [
        '공인이 등장하고 수공업과 상품 화폐 경제가 살아났다',
        '군포가 2필에서 1필로 줄어 균역법이 바로 시행되었다',
        '전세가 1결당 4~6두로 고정되어 영정법이 시작되었다',
        '훈련도감이 설치되어 포수가 중앙군으로 편성되었다',
      ],
      correctIndex: 0,
      whyPoints:
          '대동법 → 공인 → 수공업·시장.',
      why:
          '정부가 물건을 공인에게 사 오게 하니, 물건을 만드는 사람과 시장이 함께 커집니다. 군포를 줄인 것은 균역법, 전세를 고정한 것은 영정법입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-02-P-5',
      question: '조선의 수취 제도를 전세·공납·역으로 나눌 때, 역에 해당하는 것은?',
      choices: [
        '토지 1결당 쌀',
        '지방의 토산물',
        '공인이 납품하는 물품',
        '양인 남자의 군역과 요역',
      ],
      correctIndex: 3,
      whyPoints:
          '역 = 몸의 짐(군역·요역).',
      why:
          '전세는 땅, 공납은 특산물, 역은 몸으로 지는 의무입니다. 16세 이상 60세 미만 양인 남자가 군역과 요역을 졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-02-P-6',
      question: '균역법으로 줄어든 재정을 메운 방법으로 알맞은 것은?',
      choices: [
        '공인을 폐지했다',
        '속오군을 해산했다',
        '결작과 선무군관포를 걷었다',
        '전세를 10분의 1로 올렸다',
      ],
      correctIndex: 2,
      whyPoints:
          '결작 = 지주 1결 2두.\n'
          '선무군관포 = 부유한 상민.',
      why:
          '군포를 줄이면 나라 곳간이 비므로, 지주에게 결작을 더 걷고 부유한 상민에게 선무군관 칭호를 주며 포를 걷었습니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-511-03-P-1',
      question: '임진왜란 때 의병에 적극 참여하고 광해군 때 정권을 잡은 붕당은?',
      choices: [
        '북인',
        '서인',
        '남인',
        '노론',
      ],
      correctIndex: 0,
      whyPoints:
          '북인 = 광해군.\n'
          '서인은 인조반정 이후입니다.',
      why:
          '북인은 왜란 때 의병에 적극 나섰고 광해군을 뒷받침했습니다. 인조반정 이후 중심은 서인으로 바뀝니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-03-P-2',
      question: '현종 때 대비의 상복 기간을 둘러싸고 서인과 남인이 다툰 일은?',
      choices: [
        '환국',
        '예송',
        '인조반정',
        '기묘사화',
      ],
      correctIndex: 1,
      whyPoints:
          '예송 = 현종, 왕실 상복.\n'
          '환국은 숙종의 급격한 정권 교체입니다.',
      why:
          '예송은 왕실의 예를 사대부와 같게 볼 것인지, 다르게 볼 것인지를 다툰 논쟁입니다. 겉은 상복의 기간이고 속은 왕권과 예법입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-03-P-3',
      question: '숙종 때 집권 붕당이 급격히 바뀐 일을 무엇이라 하는가?',
      choices: [
        '예송',
        '탕평',
        '사화',
        '환국',
      ],
      correctIndex: 3,
      whyPoints:
          '환국 = 판을 뒤집음.\n'
          '숙종이 서인과 남인을 번갈아 올립니다.',
      why:
          '환국은 ‘판을 뒤집는다’는 뜻입니다. 한쪽이 이기면 상대를 조정에서 몰아내는 급격한 교체가 되풀이됩니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-03-P-4',
      question: '붕당이 공론을 모으던 통로로 알맞은 것은?',
      choices: [
        '비변사와 훈련도감',
        '5군영과 속오군',
        '균역법과 결작',
        '3사와 서원',
      ],
      correctIndex: 3,
      whyPoints:
          '공론 = 3사·서원.',
      why:
          '사헌부·사간원·홍문관과 서원에서 여론을 모아 공론을 만들었습니다. 건강한 붕당 정치는 이 공론 위에서 서로를 견제합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-03-P-5',
      question: '서인이 갈라져 생긴 이름은?',
      choices: [
        '북인과 남인',
        '훈구와 사림',
        '노론과 소론',
        '동인과 서인',
      ],
      correctIndex: 2,
      whyPoints:
          '서인 → 노론·소론.\n'
          '동인·서인은 선조 때 처음 갈라진 이름입니다.',
      why:
          '[조심하기] 환국 이후 서인이 권력을 독점한 뒤, 내부에서 노론과 소론으로 갈라집니다. 남인이 노론·소론이 된 것이 아닙니다.',
    ),
    SciencePredictItem(
      id: 'HST2-511-03-P-6',
      question: '숙종의 탕평책에 대한 설명으로 알맞은 것은?',
      choices: [
        '영조보다 먼저 서원을 모두 없애고 탕평을 곧바로 크게 정착시켰다',
        '노론과 소론의 대립을 달래려 했으나 환국이 거듭되어 실패했다',
        '정조가 규장각을 설치한 일과 같은 정책으로 초계문신을 길렀다',
        '북인이 인조반정을 주도하게 하여 서인을 모두 조정에서 몰아냈다',
      ],
      correctIndex: 1,
      whyPoints:
          '숙종 = 탕평의 제기, 실패.\n'
          '본격 실행은 영조.',
      why:
          '숙종은 탕평을 처음 꺼내 들었으나 환국이 되풀이되며 실패합니다. 본격적인 탕평 정치는 영조와 정조의 이야기입니다.',
    ),
  ];
}
