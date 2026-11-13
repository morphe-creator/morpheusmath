import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-1-2 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2312 {
  HistoryPracticeH2312._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-312-01' => central,
        'HST2-312-02' => localMilitary,
        'HST2-312-03' => examLand,
        _ => const [],
      };

  static const central = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-312-01-P-1',
      question: '고려의 최고 관청과 그 장관으로 알맞은 짝은?',
      choices: ['상서성, 시중', '중추원, 상대등', '삼사, 집사부', '중서문하성, 문하시중'],
      correctIndex: 3,
      whyPoints:
          '최고 관청 = 중서문하성.\n'
          '장관 = 문하시중.',
      why:
          '중서문하성이 정책을 정하고, 문하시중이 국정을 총괄합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-01-P-2',
      question: '왕명을 전달하고 군사 기밀을 다룬 기구는?',
      choices: ['상서성', '삼사', '중추원', '식목도감'],
      correctIndex: 2,
      whyPoints:
          '중추원 = 왕명 출납·군사 기밀.\n'
          '삼사 = 재정.',
      why:
          '중추원은 왕의 명령을 전달하고 군사 기밀을 맡았습니다. 송의 제도를 본떠 만든 기구입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-01-P-3',
      question: '고려 중앙 행정 조직의 뼈대로 알맞은 것은?',
      choices: [
        '당의 3성 6부를 이름까지 그대로 중심 조직으로 썼다',
        '2성 6부. 당의 3성 6부를 그대로 쓰지 않았다',
        '신라의 집사부와 상대등을 그대로 중앙 조직으로 삼았다',
        '9주 5소경을 중앙 행정 조직의 뼈대로 운영하였다',
      ],
      correctIndex: 1,
      whyPoints:
          '고려 = 2성 6부.\n'
          '당·발해 = 3성 6부.',
      why:
          '2성 6부입니다. 3성 6부→2성 6부가 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-01-P-4',
      question: '관리의 비리를 감찰한 기구는?',
      choices: ['삼사', '상서성', '어사대', '국자감'],
      correctIndex: 2,
      whyPoints:
          '어사대 = 감찰.\n'
          '삼사 = 재정.',
      why:
          '어사대는 관리의 비리를 감찰하는 기구입니다. 중서문하성의 낭사와 함께 대간이 되어 정치의 잘잘못도 따졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-01-P-5',
      question: '국방·대외와 법제·대내를 나눈 짝으로 알맞은 것은?',
      choices: [
        '도병마사(대외), 식목도감(대내)',
        '식목도감(국방), 도병마사(법제)',
        '삼사와 향교',
        '2군과 6위',
      ],
      correctIndex: 0,
      whyPoints:
          '도병마사 = 대외·국방.\n'
          '식목도감 = 대내·법제.',
      why:
          '도병마사는 국방과 군사 문제를, 식목도감은 나라 안의 법과 제도를 의논했습니다. 두 기구 모두 고려의 독자적인 회의 기구입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-01-P-6',
      question: '나라 재정의 출납과 회계를 담당한 기구는?',
      choices: ['삼사', '중추원', '도병마사', '대간'],
      correctIndex: 0,
      whyPoints:
          '삼사 = 재정·회계.\n'
          '중추원 = 왕명·군사 기밀.',
      why:
          '삼사는 나라의 돈과 곡식이 들고 나는 것을 기록하는 회계를 맡았습니다. 중추원은 왕명 전달과 군사 기밀을 맡았습니다.',
    ),
  ];

  static const localMilitary = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-312-02-P-1',
      question: '고려가 전국을 나눈 일반 행정 구역과 군사 행정 구역은?',
      choices: ['9주와 5소경', '경기와 서경', '5도와 양계', '향과 소'],
      correctIndex: 2,
      whyPoints:
          '5도 = 일반 행정, 안찰사.\n'
          '양계 = 군사 행정, 병마사.',
      why:
          '5도=일반(안찰사), 양계=군사(병마사)입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-02-P-2',
      question: '궁궐·왕실을 지키는 군대와 개경·국경을 지키는 중앙군은?',
      choices: ['주현군과 주진군', '9서당과 10정', '10위', '2군과 6위'],
      correctIndex: 3,
      whyPoints:
          '2군 = 왕실.\n'
          '6위 = 개경·국경.',
      why:
          '2군은 국왕과 왕실을 지키는 친위 부대이고, 6위는 개경과 국경을 지키는 부대입니다. 주현군·주진군은 지방군입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-02-P-3',
      question: '고려 3경에 대한 설명으로 알맞은 것은?',
      choices: [
        '처음부터 남경만 있고 서경과 동경은 한 번도 두지 않았다',
        '서경은 경주이고 동경은 평양으로 처음부터 정해져 있었다',
        '3경은 양계의 다른 이름으로 국경 방어선과 완전히 같다',
        '개경·서경·동경이다가 중기에 남경이 동경을 대신했다',
      ],
      correctIndex: 3,
      whyPoints:
          '처음 = 개경·서경(평양)·동경(경주).\n'
          '중기 = 동경 대신 남경(한양).',
      why:
          '고려는 처음에 개경·서경·동경(경주)을 3경으로 두었습니다. 문종 때 남경(지금의 서울)이 생기면서 남경이 동경 대신 3경에 들어갔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-02-P-4',
      question: '향·부곡과 소의 생업으로 알맞은 것은?',
      choices: [
        '향·부곡은 수공업, 소는 농업',
        '향·부곡은 농업, 소는 수공업',
        '둘 다 무과를 봤다',
        '둘 다 개경에만 있었다',
      ],
      correctIndex: 1,
      whyPoints:
          '향·부곡 = 농업.\n'
          '소 = 수공업.',
      why:
          '향과 부곡에 사는 사람들은 주로 농사를 지었고, 소에 사는 사람들은 금·은·종이·도자기 같은 물품을 만들었습니다. 이들은 일반 군현 사람보다 세금을 더 내고 차별을 받았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-02-P-5',
      question: '5도의 치안과 양계의 국경 경비를 나눈 지방군으로 알맞은 것은?',
      choices: [
        '주진군(5도), 주현군(양계)',
        '주현군(5도), 주진군(양계)',
        '2군과 6위',
        '향리와 안찰사',
      ],
      correctIndex: 1,
      whyPoints:
          '주현군 = 5도.\n'
          '주진군 = 양계.',
      why:
          '5도에는 치안을 맡는 주현군을, 국경 지대인 양계에는 국경 방어를 맡는 주진군을 두었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-02-P-6',
      question: '지방관이 파견되지 않은 현의 이름은?',
      choices: ['속현', '주현', '경기', '도호부'],
      correctIndex: 0,
      whyPoints:
          '속현 = 지방관 없음.\n'
          '주현 = 지방관 있음. 속현이 더 많음.',
      why:
          '고려 때는 지방관이 모든 군현에 파견되지 않았습니다. 지방관이 없는 속현은 가까운 주현의 지방관이 대신 다스렸고, 실제 일은 향리가 맡았습니다.',
    ),
  ];

  static const examLand = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-312-03-P-1',
      question: '개경과 지방의 유학 교육 기관으로 알맞은 짝은?',
      choices: ['국자감과 향교', '국학과 주자감', '태학과 경당', '독서삼품과와 빈공과'],
      correctIndex: 0,
      whyPoints:
          '국자감 = 개경.\n'
          '향교 = 지방. 국학=신라, 주자감=발해.',
      why:
          '고려는 개경에 국자감을, 지방에 향교를 두어 유학을 가르쳤습니다. 태학·경당은 고구려의 교육 기관입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-03-P-2',
      question: '왕족·공신·5품 이상 고관의 자제가 과거 없이 관리가 되는 길은?',
      choices: ['잡과', '승과', '음서', '무과'],
      correctIndex: 2,
      whyPoints:
          '음서 = 과거 없이 등용.\n'
          '잡과·승과·무과 = 시험.',
      why:
          '음서는 왕족·공신과 5품 이상 관리의 자손이 시험 없이 관리가 되는 제도입니다. 이 덕분에 귀족 집안은 대대로 높은 지위를 이어 갈 수 있었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-03-P-3',
      question: '기술관을 뽑는 시험과 승려를 뽑는 시험으로 알맞은 짝은?',
      choices: [
        '잡과와 승과',
        '승과와 잡과',
        '제술과와 명경과',
        '음서와 공음전',
      ],
      correctIndex: 0,
      whyPoints:
          '잡과 = 법률·의학·회계.\n'
          '승과 = 승려.',
      why:
          '잡과=법률·의학·회계, 승과=승려입니다. 승과↔잡과가 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-03-P-4',
      question: '고려 무과에 대한 설명으로 알맞은 것은?',
      choices: [
        '매년 문과보다 훨씬 많이 열려 무신이 문신을 압도하였다',
        '거의 시행되지 않았고, 무예가 뛰어난 사람을 무관으로 임명했다',
        '향교에서만 실시하고 개경에서 열리는 과거에서는 빼었다',
        '발해 주자감의 다른 이름으로 유학 교육과 시험을 맡았다',
      ],
      correctIndex: 1,
      whyPoints:
          '무과 = 거의 시행되지 않음.\n'
          '무예가 뛰어난 사람을 무관으로 임명.',
      why:
          '고려는 무과를 거의 실시하지 않았고, 무예가 뛰어난 사람을 골라 무관으로 삼았습니다. 문신을 높이고 무신을 낮게 대우한 분위기가 무신 정변의 한 원인이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-03-P-5',
      question: '관리에게 수조권 토지와 현물을 준 제도의 짝은?',
      choices: [
        '녹읍과 관료전',
        '사심관과 기인',
        '흑창과 취민유도',
        '전시과와 녹봉',
      ],
      correctIndex: 3,
      whyPoints:
          '전시과 = 수조권.\n'
          '녹봉 = 쌀·베.',
      why:
          '관리에게는 전시과로 땅에서 세금을 거둘 권리(수조권)를 주고, 녹봉으로 쌀과 베를 주었습니다. 녹읍·관료전은 신라의 제도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-312-03-P-6',
      question: '5품 이상에게 세습이 허용된 토지는?',
      choices: ['시지', '공음전', '향·부곡', '소'],
      correctIndex: 1,
      whyPoints:
          '공음전 = 5품 이상, 세습.\n'
          '전시과 = 사망하면 반납.',
      why:
          '공음전은 5품 이상 고위 관리에게 주어 자손에게 물려줄 수 있게 한 땅입니다. 전시과로 받은 땅은 관리가 죽으면 나라에 돌려주어야 했습니다.',
    ),
  ];
}
