import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 4-1-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2411 {
  HistoryPracticeH2411._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-411-01' => founding,
    'HST2-411-02' => government,
    'HST2-411-03' => examDiplomacy,
    _ => const [],
  };

  static const founding = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-411-01-P-1',
      question: '토지 제도를 개편하고 관리에게 경기 지역의 수조권을 지급한 제도는?',
      choices: ['직전법', '과전법', '전시과', '녹읍'],
      correctIndex: 1,
      whyPoints:
          '과전법 1391 = 경기 수조권.\n'
          '직전법 = 세조, 현직만.',
      why:
          '과전법(1391)입니다. 토지 소유권 자체가 아니라 경기 지역의 수조권을 지급했습니다. 직전법은 세조 때 현직 관리만 대상으로 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-01-P-2',
      question: '성종이 반포해 유교 중심 통치 질서를 세운 기본 법전은?',
      choices: ['조선경국전', '경국대전', '경제육전', '대명률'],
      correctIndex: 1,
      whyPoints:
          '경국대전 = 성종, 기본 법전.\n'
          '직전법 = 세조.',
      why:
          '성종 때 완성해 반포한 『경국대전』은 조선의 기본 법전입니다. 『조선경국전』은 그보다 앞서 정도전이 지은 책입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-01-P-3',
      question: '이성계가 나라 이름을 조선이라 하고 도읍을 옮긴 곳은?',
      choices: ['한양', '개경', '서경', '강화도'],
      correctIndex: 0,
      whyPoints:
          '도읍 = 한양, 1394.\n'
          '개경·서경이 아님.',
      why:
          '이성계는 나라 이름을 조선이라 하고, 교통이 편하고 방어에 유리한 한양으로 도읍을 옮겼습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-01-P-4',
      question: '호패법을 실시해 인구와 세금·군역의 기초를 마련한 왕은?',
      choices: ['세종', '세조', '태종', '성종'],
      correctIndex: 2,
      whyPoints:
          '호패법 = 태종.\n'
          '세종 = 집현전·훈민정음.',
      why:
          '호패법은 세종이 아니라 태종 때 처음 실시되었습니다. 태종은 호패로 인구를 파악해 세금과 군역을 매기는 기초로 삼았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-01-P-5',
      question: '세조가 왕권을 강화하려고 한 일로 알맞은 것은?',
      choices: [
        '홍문관을 설치하고 경연을 활성화하며 의정부를 강화했다',
        '호패법을 처음 실시하고 모든 백성에게 과거를 열었다',
        '집현전을 폐지하고 경연을 열지 않으며 의정부 권한을 약화했다',
        '훈민정음을 반포하고 집현전을 더 키워 경연을 늘렸다',
      ],
      correctIndex: 2,
      whyPoints:
          '세조 = 집현전 폐지, 직전법.\n'
          '성종 = 홍문관·경연.',
      why:
          '세조는 신하들의 힘을 줄이려고 집현전을 없애고 경연을 열지 않았으며, 6조 직계제를 다시 실시해 의정부의 권한을 약하게 했습니다. 홍문관을 두고 경연을 활발히 한 왕은 성종입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-01-P-6',
      question: '6조가 왕에게 직접 일을 올리게 한 태종의 제도는?',
      choices: ['의정부서사제', '전시과', '정방', '6조 직계제'],
      correctIndex: 3,
      whyPoints:
          '6조 직계제 = 태종, 왕권 강화.\n'
          '의정부서사제가 아님.',
      why:
          '6조 직계제는 6조가 의정부를 거치지 않고 왕에게 바로 보고하는 제도입니다. 왕이 나랏일을 직접 챙겨 왕권이 강해졌습니다.',
    ),
  ];

  static const government = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-411-02-P-1',
      question: '3정승이 합의해 국정을 총괄하고, 행정 실무를 맡은 기구의 짝은?',
      choices: ['6조와 의정부', '승정원과 의금부', '사헌부와 사간원', '의정부와 6조'],
      correctIndex: 3,
      whyPoints:
          '의정부 = 3정승, 총괄.\n'
          '6조 = 집행.',
      why:
          '의정부는 3정승이 모여 나랏일을 의논하고 총괄했고, 6조는 그 아래에서 실제 행정을 나누어 맡았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-02-P-2',
      question: '지방 양반이 수령을 돕고 향리의 비리를 감시한 조직은?',
      choices: ['향청', '정방', '유향소', '도병마사'],
      correctIndex: 2,
      whyPoints:
          '유향소 = 지방 양반 자치.\n'
          '향리 감찰.',
      why:
          '유향소는 지방 양반들이 만든 조직으로, 수령을 돕고 향리의 비리를 감시하며 풍속을 바로잡았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-02-P-3',
      question: '사헌부·사간원·홍문관을 묶어 부르는 이름은?',
      choices: ['3성', '3사', '6조', '5위'],
      correctIndex: 1,
      whyPoints:
          '3사 = 사헌부·사간원·홍문관.\n'
          '3성·6조가 아님.',
      why:
          '사헌부·사간원·홍문관을 3사라고 합니다. 3사는 왕과 관리의 잘못을 비판해 권력이 한쪽에 쏠리거나 부정이 생기는 것을 막았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-02-P-4',
      question: '관찰사와 수령의 자리로 알맞은 것은?',
      choices: [
        '관찰사는 도에, 수령은 군현에 파견했다',
        '관찰사는 군현에, 수령은 도에 파견했다',
        '둘 다 한성부에만 두었다',
        '둘 다 향·부곡·소에만 두었다',
      ],
      correctIndex: 0,
      whyPoints:
          '관찰사 = 도.\n'
          '수령 = 군현.',
      why:
          '관찰사=도, 수령=군현입니다. 관찰사↔수령을 바꾸면 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-02-P-5',
      question: '군역을 진 사람으로 알맞은 것은?',
      choices: ['16세 미만의 천인 남자만', '16세에서 60세의 양인 남자', '신라의 진골 귀족', '고려 후기의 권문세족'],
      correctIndex: 1,
      whyPoints:
          '군역 = 16~60세 양인 남자.\n'
          '천인·진골이 아님.',
      why:
          '16~60세 양인 남자입니다. 1.6세로 읽으면 숫자가 틀립니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-02-P-6',
      question: '세금으로 거둔 곡식을 물길로 나른 제도는?',
      choices: ['봉수제', '역참제', '호패법', '조운제'],
      correctIndex: 3,
      whyPoints:
          '조운제 = 세곡을 물길로.\n'
          '봉수 = 위급, 역참 = 통신.',
      why:
          '조운제입니다. 봉수는 위급, 역참은 통신·물자입니다.',
    ),
  ];

  static const examDiplomacy = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-411-03-P-1',
      question: '조선의 최고 교육 기관은?',
      choices: ['국자감', '4부 학당', '성균관', '주자감'],
      correctIndex: 2,
      whyPoints:
          '성균관 = 최고 교육.\n'
          '국자감 = 고려.',
      why:
          '성균관은 한양에 둔 조선의 최고 교육 기관입니다. 지방에는 향교, 한양에는 4부 학당을 두었습니다. 국자감은 고려의 최고 교육 기관입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-03-P-2',
      question: '세종 때 압록강·두만강 부근 여진을 물리치고 개척한 것은?',
      choices: ['강동 6주', '동북 9성', '삼포', '4군과 6진'],
      correctIndex: 3,
      whyPoints:
          '4군 6진 = 세종, 여진 강경.\n'
          '강동 6주·동북 9성이 아님.',
      why:
          '세종은 최윤덕과 김종서를 보내 압록강 쪽에 4군, 두만강 쪽에 6진을 설치해 지금과 비슷한 국경선을 만들었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-03-P-3',
      question: '조선 음서에 대한 설명으로 알맞은 것은?',
      choices: [
        '고려보다 범위가 줄고 고위직에 오르기 어려웠다',
        '권문세족처럼 요직을 세습하고 과거를 대신했다',
        '양인 모두에게 과거 없이 관직을 바로 주었다',
        '무과만 면제하고 문과는 음서로 모두 대신했다',
      ],
      correctIndex: 0,
      whyPoints:
          '조선 음서 = 범위 축소, 고위직 어려움.\n'
          '고려 음서와 다름.',
      why:
          '조선에도 음서가 있었지만 대상이 고려보다 좁았고, 음서로 관리가 되면 높은 벼슬에 오르기 어려웠습니다. 그래서 양반도 대부분 과거를 보았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-03-P-4',
      question: '명과의 관계로 알맞은 것은?',
      choices: [
        '태종 이후에도 끝까지 대립하며 사대를 거부하였다',
        '건국 초 요동 정벌로 대립하다 태종 이후 친선을 유지했다',
        '처음부터 일본과만 사대하고 명과는 국교를 끊었다',
        '여진에만 조공하고 명과는 사대를 전혀 하지 않았다',
      ],
      correctIndex: 1,
      whyPoints:
          '건국 초 = 요동으로 대립.\n'
          '태종 이후 = 친선.',
      why:
          '건국 초 조선은 요동 정벌 문제로 명과 갈등했지만, 태종 이후에는 사대 외교로 친선 관계를 유지했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-03-P-5',
      question: '일본과의 회유책으로 알맞은 것은?',
      choices: ['3포를 개항했다', '무역소를 설치했다', '4군 6진을 개척했다', '호패법을 실시했다'],
      correctIndex: 0,
      whyPoints:
          '일본 회유 = 3포.\n'
          '여진 회유 = 무역소.',
      why:
          '3포 개항입니다. 무역소→3포가 함정입니다. 무역소는 여진 회유입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-411-03-P-6',
      question: '과거에서 기술관을 뽑는 시험은?',
      choices: ['문과', '무과', '잡과', '승과'],
      correctIndex: 2,
      whyPoints:
          '잡과 = 기술관.\n'
          '문과·무과·승과가 아님.',
      why:
          '잡과는 통역·의학·천문·법률 같은 기술관을 뽑는 시험입니다. 문과는 문관, 무과는 무관을 뽑았습니다.',
    ),
  ];
}
