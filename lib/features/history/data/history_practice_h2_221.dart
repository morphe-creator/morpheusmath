import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 2-2-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2221 {
  HistoryPracticeH2221._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-221-01' => royalPower,
        'HST2-221-02' => sillaGov,
        'HST2-221-03' => balhaeGov,
        _ => const [],
      };

  static const royalPower = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-221-01-P-1',
      question: '무열왕의 아들로, 고구려를 멸망시키고 삼국 통일을 완성한 왕은?',
      choices: ['신문왕', '성덕왕', '문무왕', '경덕왕'],
      correctIndex: 2,
      whyPoints:
          '문무왕 = 나당 전쟁 승리, 676 통일.\n'
          '신문왕 = 김흠돌·국학·녹읍.',
      why:
          '문무왕입니다. 나당 전쟁에서 이겨 676년 통일을 마칩니다. '
          '신문왕은 그다음입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-01-P-2',
      question: '신문왕이 관리에게 지급하고, 폐지한 것을 순서대로 고르면?',
      choices: ['녹읍 지급, 정전 폐지', '정전 지급, 관료전 폐지', '관료전 지급, 녹읍 폐지', '녹읍 부활, 국학 폐지'],
      correctIndex: 2,
      whyPoints:
          '신문왕 = 관료전 지급, 녹읍 폐지.\n'
          '녹읍 = 세금+일손, 관료전 = 세금만.',
      why:
          '관료전을 주고 녹읍을 끊습니다. 세금만 거두게 하여 귀족의 힘을 뺍니다. '
          '녹읍 부활은 경덕왕, 정전은 성덕왕입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-01-P-3',
      question: '무열왕 즉위에 대한 설명으로 알맞은 것은?',
      choices: [
        '진골 출신으로는 처음 왕위에 올랐다',
        '성골 출신으로는 처음 왕위에 올랐다',
        '6두품으로는 처음 왕위에 올랐다',
        '당이 세운 계림도독이다',
      ],
      correctIndex: 0,
      whyPoints:
          '무열왕 = 최초 진골 왕.\n'
          '성골로 바꾸면 함정입니다.',
      why:
          '성골이 아니라 진골입니다. 성골로 바꾸면 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-01-P-4',
      question: '신문왕이 진골 귀족을 숙청하는 계기가 된 사건은?',
      choices: ['황산벌 전투', '김흠돌의 난', '백강 전투', '김춘추의 입당'],
      correctIndex: 1,
      whyPoints:
          '김흠돌의 난 = 신문왕, 진골 숙청.\n'
          '김헌창 = 신라 말 웅주.',
      why:
          '김흠돌의 난을 진압한 뒤 진골을 숙청하고 전제 왕권이 강해집니다. '
          '황산벌·백강은 백제, 김헌창은 신라 말입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-01-P-5',
      question: '문무왕이 옛 백제인·고구려인에게 관직을 준 까닭으로 가까운 것은?',
      choices: [
        '녹읍을 다시 주어 진골 귀족을 달래려고',
        '당의 안동도호부를 지키며 당에 기대려고',
        '성골을 부활시켜 왕실만 관직을 맡기려고',
        '삼국의 백성을 통합하고 왕권을 강화하려고',
      ],
      correctIndex: 3,
      whyPoints:
          '관직 수여 = 통합 + 왕권.\n'
          '녹읍 부활 = 경덕왕.',
      why:
          '삼국의 백성을 통합하고 왕권을 강화하려는 뜻이었습니다. 삼국 통일의 의의와 이어집니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-01-P-6',
      question: '신문왕 때 유학을 퍼뜨리고 인재를 기른 기관은?',
      choices: ['태학', '국학', '주자감', '경당'],
      correctIndex: 1,
      whyPoints:
          '국학 = 신라, 신문왕.\n'
          '태학 = 고구려, 주자감 = 발해.',
      why:
          '국학입니다. 태학은 고구려, 주자감은 발해입니다.',
    ),
  ];

  static const sillaGov = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-221-02-P-1',
      question: '통일 신라가 주요 지방에 두어 금성이 동남쪽에 치우친 점을 보완한 것은?',
      choices: ['9서당', '5소경', '10정', '담로'],
      correctIndex: 1,
      whyPoints:
          '5소경 = 요충의 작은 서울.\n'
          '9서당 = 중앙군, 10정 = 지방군.',
      why:
          '5소경입니다. 요충에 두고 옛 고구려·백제 귀족도 옮깁니다. '
          '9서당은 중앙군, 10정은 지방군입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-02-P-2',
      question: '통일 신라의 중앙군과 지방군으로 알맞은 짝은?',
      choices: ['9서당과 10정', '10위와 15부', '집사부와 상대등', '국학과 녹읍'],
      correctIndex: 0,
      whyPoints:
          '9서당 = 중앙, 10정 = 지방.\n'
          '한주만 정이 둘, 10위 = 발해.',
      why:
          '9서당=중앙, 10정=지방입니다. 한주만 정이 둘입니다. '
          '10위는 발해 중앙군입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-02-P-3',
      question: '통일 신라는 전국을 무엇으로 나누고 그 아래 군·현을 두었나?',
      choices: ['9주', '5경', '15부', '22담로'],
      correctIndex: 0,
      whyPoints:
          '9주 = 통일 신라.\n'
          '5경 15부 = 발해, 22담로 = 백제.',
      why:
          '통일 신라는 넓어진 땅을 다스리려고 전국을 9주로 나누고 그 아래에 군·현을 두었습니다. 5경 15부는 발해의 지방 제도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-02-P-4',
      question: '통일 신라 중앙 정치에 대한 설명으로 알맞은 것은?',
      choices: [
        '상대등의 권한이 강화되고 집사부는 거의 쓰이지 않았다',
        '화백 회의가 집사부를 대신해 모든 국정을 결정했다',
        '6두품이 상대등이 되어 진골의 자리를 모두 빼앗았다',
        '집사부·시중을 중심으로 운영되고 상대등 권한은 약해졌다',
      ],
      correctIndex: 3,
      whyPoints:
          '시중(중시) = 집사부 장관, 강화.\n'
          '상대등 = 화백, 약화.',
      why:
          '시중(중시)이 중심입니다. 상대등 강화는 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-02-P-5',
      question: '성덕왕이 백성에게 정전을 지급한 결과로 알맞은 것은?',
      choices: [
        '정전을 주자 녹읍이 바로 부활했다',
        '당이 계림도독부를 바로 철수했다',
        '정전 지급과 함께 9서당이 폐지되었다',
        '조세가 늘어 국가 재정이 확충되었다',
      ],
      correctIndex: 3,
      whyPoints:
          '성덕왕 = 정전 → 조세 증가.\n'
          '경덕왕 = 녹읍 부활.',
      why:
          '성덕왕이 농민에게 정전을 나누어 주자 농사짓는 땅이 늘어 나라가 거두는 조세도 늘었습니다. 귀족의 녹읍은 뒤에 경덕왕 때 다시 생겼습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-02-P-6',
      question: '귀족의 요구로 녹읍을 다시 지급한 왕은?',
      choices: ['신문왕', '문무왕', '경덕왕', '무열왕'],
      correctIndex: 2,
      whyPoints:
          '경덕왕 = 녹읍 부활.\n'
          '신문왕 = 녹읍 폐지.',
      why:
          '경덕왕입니다. 신문왕은 녹읍을 폐지한 왕입니다.',
    ),
  ];

  static const balhaeGov = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-221-03-P-1',
      question: '돌궐·일본과 친선하고 당의 산둥 반도를 공격한 발해 왕은?',
      choices: ['문왕', '무왕', '선왕', '대조영'],
      correctIndex: 1,
      whyPoints:
          '무왕 = 산둥 공격, 독자 연호.\n'
          '문왕 = 당 문물, 상경 천도.',
      why:
          '무왕은 영토를 넓히고 돌궐·일본과 손잡아 당과 신라를 견제했으며, 당의 산둥 반도를 공격했습니다. 문왕은 당과 친하게 지내며 제도를 정비했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-03-P-2',
      question: '선왕 때 중국이 발해를 부른 이름은?',
      choices: ['남부여', '계림', '해동성국', '진국'],
      correctIndex: 2,
      whyPoints:
          '해동성국 = 선왕, 전성기.\n'
          '남부여 = 백제 성왕.',
      why:
          '해동성국, 바다 동쪽의 융성한 나라입니다. 산둥은 무왕, 문물은 문왕입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-03-P-3',
      question: '발해 3성의 중심으로 알맞은 것은?',
      choices: ['정당성', '선조성', '중대성', '집사부'],
      correctIndex: 0,
      whyPoints:
          '정당성 = 발해 3성의 중심.\n'
          '집사부 = 신라.',
      why:
          '정당성을 중심으로 운영합니다. 집사부는 신라입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-03-P-4',
      question: '발해 지방 행정의 조직으로 알맞은 것은?',
      choices: ['9주 5소경', '주·군·현', '5경 15부 62주', '22담로'],
      correctIndex: 2,
      whyPoints:
          '5경 15부 62주 = 발해.\n'
          '9주 5소경 = 통일 신라.',
      why:
          '5·15·62입니다. 9주 5소경은 통일 신라입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-03-P-5',
      question: '발해가 당의 3성 6부를 받아 실정에 맞게 독자 운영했다는 설명은?',
      choices: [
        '정당성을 중심으로 두고 6부 이름은 유교 덕목으로 썼다',
        '당과 이름까지 똑같이만 쓰고 독자적으로 바꾸지 않았다',
        '신라의 집사부와 시중을 그대로 가져와 운영하였다',
        '신라의 화백 회의를 도입해 귀족이 왕을 뽑게 했다',
      ],
      correctIndex: 0,
      whyPoints:
          '당 제도 수용 + 독자 운영.\n'
          '6부 = 충·인·의·지·예·신.',
      why:
          '발해는 당의 3성 6부를 받아들였지만, 정당성을 중심에 두고 6부 이름에 충·인·의 같은 유교 덕목을 붙여 자기 실정에 맞게 운영했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-221-03-P-6',
      question: '발해 무왕의 뒤를 이은 문왕이 당에 대해 취한 태도로 알맞은 것은?',
      choices: [
        '장문휴를 보내 당의 등주를 공격하였다',
        '당과 국교를 끊고 신라와도 교류하지 않았다',
        '천문령에서 당군을 크게 물리쳤다',
        '당과 친선하며 당의 제도와 문물을 받아들였다',
      ],
      correctIndex: 3,
      whyPoints:
          '무왕 = 산둥(등주) 공격, 무력.\n'
          '문왕 = 당과 친선, 문물 수용, 문치.',
      why:
          '정답은 ④ 당과 친선하며 당의 제도와 문물을 받아들였다입니다. 무왕이 무력으로 당과 맞선 뒤, 문왕은 나라 안을 안정시키려고 당과 우호를 맺었습니다. 그 결과 당의 3성 6부를 본떠 제도를 정비하고 유학을 받아들여, 뒷날 해동성국의 바탕을 닦았습니다.\n'
          '① 등주 공격은 무왕 때(732년)의 일입니다.\n'
          '② 문왕은 신라와 신라도로 오가며 교류했으므로 교류를 끊지 않았습니다.\n'
          '③ 천문령 전투는 대조영이 건국할 때(698년) 당군을 물리친 일입니다.',
    ),
  ];
}
