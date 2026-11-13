import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 511 암기.
class HistoryMemoryH2511 {
  HistoryMemoryH2511._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-511-01' => _t01,
    'HST2-511-02' => _t02,
    'HST2-511-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '비변사 = 임시 회의 → 왜란 이후 최고 기구',
      '훈련도감 = 삼수병, 급료를 받는 직업 군인',
      '5군영 = 후기 중앙군, 속오군 = 지방군',
    ],
    examples: [
      '의정부·6조 약화, 왕권도 약화',
      '양반이 속오군을 피하면서 군포 징수로 변함',
    ],
    mustRemember: [
      '비변사로 일이 모이면 왕의 힘이 세지는 것이 아니라, 의정부와 6조가 비고 왕권도 약해집니다.',
      '훈련도감은 급료를 받는 중앙군이고, 속오군은 지방에서 생업과 전투를 오가는 군대입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-511-01-M-1',
        question: '비변사가 처음 설치된 목적으로 알맞은 것은?',
        choices: [
          '변방의 왜구와 여진에 대비하는 군사 회의',
          '국왕의 글과 그림을 보관하는 일',
          '과거 시험을 관리하는 일',
          '세금 징수를 감독하는 일',
        ],
        correctIndex: 0,
        whyPoints:
            '비변사 = 처음에는 변방 대비 기구.\n'
            '왜란 뒤 = 국정 전반 담당.',
        why:
            '비변사는 중종 때 왜구와 여진의 침입에 대비하는 임시 군사 회의 기구로 시작했습니다. 임진왜란 뒤 상설 기구가 되어 국정 전반을 맡았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-511-01-M-2',
        question: '조선 후기 중앙군인 5군영 가운데 임진왜란 중에 처음 설치된 것은?',
        choices: [
          '총융청',
          '금위영',
          '어영청',
          '훈련도감',
        ],
        correctIndex: 3,
        whyPoints:
            '훈련도감(1593) = 삼수병.',
        why:
            '포수·사수·살수로 이루어진 직업 군인이었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-511-01-M-3',
        question: '비변사의 기능이 커지면서 약해진 기구는?',
        choices: [
          '사헌부',
          '향교',
          '의정부와 6조',
          '성균관',
        ],
        correctIndex: 2,
        whyPoints:
            '비변사 강화 → 의정부·6조 약화.',
        why:
            '흥선 대원군이 비변사를 축소하고 의정부를 되살렸습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '전세 = 영정법(1결 4~6두)',
      '공납 = 대동법(토지 기준 쌀 등, 공인)',
      '군역 = 균역법(군포 2필 → 1필, 영조)',
    ],
    examples: [
      '대동법은 경기도에서 시작해 전국까지 100여 년',
      '결작·선무군관포는 균역법의 부족한 재정을 메움',
    ],
    mustRemember: [
      '영정법은 땅의 세금, 대동법은 공물, 균역법은 군포입니다.',
      '대동법이 공인을 부르고, 공인이 수공업과 시장을 키웁니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-511-02-M-1',
        question: '조선의 수취 제도 가운데 토지에 매기는 세금은?',
        choices: [
          '공납',
          '군역',
          '환곡',
          '전세',
        ],
        correctIndex: 3,
        whyPoints:
            '전세 = 토지에 매기는 세.\n'
            '공납 = 특산물, 역 = 군역·요역.',
        why:
            '조선은 토지에 매기는 전세, 집마다 특산물을 내는 공납, 장정에게 지우는 군역·요역으로 나라 살림을 꾸렸습니다. 환곡은 곡식을 빌려 주고 거두던 구휼 제도입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-511-02-M-2',
        question: '영조 때 군포를 2필에서 1필로 줄인 제도는?',
        choices: [
          '균역법',
          '대동법',
          '영정법',
          '호포제',
        ],
        correctIndex: 0,
        whyPoints:
            '균역법(1750) = 군포 1필.',
        why:
            '줄어든 수입은 결작, 어장세·선박세 등으로 채웠습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-511-02-M-3',
        question: '대동법이 실시된 뒤 관청에 물품을 대며 성장한 상인은?',
        choices: [
          '객주',
          '보부상',
          '공인',
          '송상',
        ],
        correctIndex: 2,
        whyPoints:
            '대동법 → 공인 등장.',
        why:
            '공인은 관청에서 받은 돈으로 물품을 사서 납부했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '광해군 = 북인, 인조 이후 = 서인(+남인)',
      '예송 = 현종, 왕실 상복',
      '환국 = 숙종, 판이 급히 뒤집힘',
    ],
    examples: [
      '건강한 붕당 = 상호 비판과 공존',
      '서인이 노론·소론으로 분열',
    ],
    mustRemember: [
      '예송은 옷의 기간이 아니라, 왕실의 예를 어떻게 볼 것인가를 다툰 일입니다.',
      '[조심하기] 노론과 소론은 서인이 갈라진 이름입니다. 남인이 갈라진 것이 아닙니다.',
      '숙종의 탕평은 말이 앞섰고, 실행은 영조에게 이어집니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-511-03-M-1',
        question: '숙종 때 인현 왕후 폐위 문제로 서인이 쫓겨난 환국은?',
        choices: [
          '경신환국',
          '갑술환국',
          '기사환국',
          '기묘사화',
        ],
        correctIndex: 2,
        whyPoints:
            '기사환국(1689) = 서인 몰락.\n'
            '갑술환국(1694) = 남인 몰락.',
        why:
            '숙종이 장희빈의 아들을 원자로 삼자 송시열 등 서인이 반대하다 쫓겨나고 남인이 집권한 것이 1689년 기사환국입니다. 1680년 경신환국에서는 남인이, 1694년 갑술환국에서는 남인이 다시 쫓겨났습니다. 기묘사화는 중종 때 일입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-511-03-M-2',
        question: '현종 때 왕실의 상복 입는 기간을 두고 서인과 남인이 대립한 일은?',
        choices: [
          '탕평',
          '환국',
          '사화',
          '예송',
        ],
        correctIndex: 3,
        whyPoints:
            '예송 = 현종 때 기해·갑인예송.',
        why:
            '예법 논쟁이지만 왕권과 신권을 바라보는 생각의 차이를 담고 있었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-511-03-M-3',
        question: '숙종 때 집권 붕당이 갑자기 바뀌며 상대를 몰아낸 일은?',
        choices: [
          '사화',
          '환국',
          '예송',
          '반정',
        ],
        correctIndex: 1,
        whyPoints:
            '숙종 = 환국(경신·기사·갑술).',
        why:
            '일당 전제화가 나타나 붕당 정치가 변질되었습니다.',
      ),
    ],
  );
}
