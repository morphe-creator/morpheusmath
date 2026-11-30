import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 121 연습.
class HistoryPracticeH1121 {
  HistoryPracticeH1121._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-121-01' => t01,
        'HST1-121-02' => t02,
        'HST1-121-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-121-01-P-1',
      question: '소수림왕이 귀족 자제를 가르치려고 둔 학교는?',
      choices: [
        '태학',
        '국학',
        '주자감',
        '성균관'
      ],
      correctIndex: 0,
      whyPoints:
          '태학 = 고구려 소수림왕.\n'
          '국학은 신라, 주자감은 발해입니다.',
      why:
          '고구려는 태학을 나라의 학교로 둡니다. 신라는 국학, 발해는 주자감입니다.',
      wrongReasons: [
        null,
        '국학은 신라의 교육 기관으로, 고구려 소수림왕 때의 학교가 아닙니다.',
        '주자감은 발해의 유학 교육 기관입니다.',
        '성균관은 고려와 조선의 최고 교육 기관으로, 고구려의 학교가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-01-P-2',
      question: '백제가 유교 교육을 맡긴 관직은?',
      choices: [
        '상대등',
        '오경박사',
        '대내상',
        '시중'
      ],
      correctIndex: 1,
      whyPoints:
          '오경박사 = 백제.',
      why:
          '백제는 오경박사를 두어 경전을 가르치고 관리를 키웁니다.',
      wrongReasons: [
        '상대등은 신라 귀족 회의의 대표 관직으로, 백제의 유교 교육 담당 관직이 아닙니다.',
        null,
        '대내상은 발해에서 국정을 총괄한 관직입니다.',
        '시중은 고려와 조선의 여러 관직명으로 쓰였으며, 백제의 유교 교육 관직이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-01-P-3',
      question: '원성왕 때 경전 이해로 상·중·하를 매긴 제도는?',
      choices: [
        '과거제',
        '빈공과',
        '독서삼품과',
        '현량과'
      ],
      correctIndex: 2,
      whyPoints:
          '독서삼품과 = 원성왕, 신라.\n'
          '빈공과는 당의 외국인 과거입니다.',
      why:
          '독서삼품과는 유교 경전의 이해 정도를 평가해 관리 선발에 참고한 제도입니다. 골품제를 없앤 과거제는 아니었습니다.',
      wrongReasons: [
        '과거제는 고려 광종 때 도입된 관리 선발 제도로, 원성왕 때의 독서삼품과와 다릅니다.',
        '빈공과는 당에서 외국인 유학생을 대상으로 실시한 과거 시험입니다.',
        null,
        '현량과는 조선 중종 때 인재를 천거해 선발한 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-01-P-4',
      question: '발해가 유학을 가르치려고 둔 기관은?',
      choices: [
        '성균관',
        '태학',
        '국학',
        '주자감'
      ],
      correctIndex: 3,
      whyPoints:
          '주자감 = 발해.',
      why:
          '발해는 주자감에서 경전을 가르치고, 6부 이름에 유교 덕목을 붙입니다.',
      wrongReasons: [
        '성균관은 고려와 조선의 최고 교육 기관으로, 발해의 교육 기관이 아닙니다.',
        '태학은 고구려 소수림왕 때 설치된 교육 기관입니다.',
        '국학은 신라의 교육 기관입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-01-P-5',
      question: '당의 빈공과에 합격하고 시무책과 난랑비서를 남긴 인물은?',
      choices: [
        '최치원',
        '설총',
        '강수',
        '원효'
      ],
      correctIndex: 0,
      whyPoints:
          '최치원 = 빈공과·시무책.\n'
          '강수는 외교 문서, 설총은 이두입니다.',
      why:
          '최치원은 6두품으로 당에서 글을 익힌 뒤, 나라의 정치를 고치려 시무책을 올립니다.',
      wrongReasons: [
        null,
        '설총은 이두를 정리하고 유교 경전을 우리말로 풀이한 신라의 학자입니다.',
        '강수는 외교 문서 작성에 능했던 신라의 6두품 학자입니다.',
        '원효는 불교 대중화에 힘쓴 신라의 승려로, 빈공과와 시무책의 인물이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-01-P-6',
      question: '고구려 마을에서 한학과 무예를 함께 가르친 자리는?',
      choices: [
        '향교',
        '경당',
        '서원',
        '집현전'
      ],
      correctIndex: 1,
      whyPoints:
          '경당 = 고구려 사립.',
      why:
          '태학이 중앙의 관립 학교라면, 경당은 지방 마을에서 한학과 무예를 가르친 교육 공간입니다.',
      wrongReasons: [
        '향교는 고려와 조선 시대 지방의 유교 교육 기관입니다.',
        null,
        '서원은 조선 시대에 성리학 교육과 선현 제사를 위해 세운 사립 교육 기관입니다.',
        '집현전은 조선 세종 때 학문 연구와 정책 자문을 맡은 기관입니다.',
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-121-02-P-1',
      question: '소수림왕이 불교를 받아들인 나라는?',
      choices: [
        '당',
        '동진',
        '전진',
        '왜'
      ],
      correctIndex: 2,
      whyPoints:
          '전진 = 북쪽.\n'
          '백제는 동진에서 불교를 받아들였습니다.',
      why:
          '고구려는 전진의 순도, 백제는 동진의 마라난타입니다.',
      wrongReasons: [
        '당은 고구려 소수림왕 때 불교를 전한 나라가 아닙니다.',
        '동진은 백제에 마라난타를 보내 불교를 전한 나라입니다.',
        null,
        '왜는 고구려 소수림왕에게 불교를 전한 나라가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-02-P-2',
      question: '신라에서 불교가 공인되는 계기가 된 인물은?',
      choices: [
        '의상',
        '묵호자',
        '원효',
        '이차돈'
      ],
      correctIndex: 3,
      whyPoints:
          '이차돈 = 법흥왕 때 순교.',
      why:
          '눌지왕 때 들어온 불교는 귀족의 반발에 막히다, 이차돈의 죽음으로 문이 열립니다.',
      wrongReasons: [
        '의상은 통일 신라 때 화엄 사상을 발전시킨 승려입니다.',
        '묵호자는 신라에 불교를 전한 초기 승려이지만, 법흥왕 때 공인의 계기가 된 인물은 이차돈입니다.',
        '원효는 불교 대중화와 화쟁 사상으로 유명한 승려입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-02-P-3',
      question: '일심·화쟁 사상으로 불교를 백성에게 전한 승려는?',
      choices: [
        '원효',
        '의상',
        '혜초',
        '도선'
      ],
      correctIndex: 0,
      whyPoints:
          '원효 = 화쟁·아미타.\n'
          '의상은 화엄입니다.',
      why:
          '원효는 아미타 신앙을 널리 전하고, 여러 불교 종파의 대립을 조화시키려는 화쟁 사상을 제시했습니다.',
      wrongReasons: [
        null,
        '의상은 화엄 사상을 발전시키고 부석사를 세운 승려입니다.',
        '혜초는 인도를 여행하고 『왕오천축국전』을 남긴 승려입니다.',
        '도선은 풍수지리설을 발전시킨 신라 말의 승려입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-02-P-4',
      question: '당에서 화엄을 배워 부석사를 세운 인물은?',
      choices: [
        '원효',
        '의상',
        '혜초',
        '순도'
      ],
      correctIndex: 1,
      whyPoints:
          '의상 = 화엄·부석사.',
      why:
          '의상은 화엄 사상을 발전시키고 부석사를 세웠으며, 관음 신앙도 널리 전했습니다.',
      wrongReasons: [
        '원효는 화쟁 사상과 아미타 신앙으로 불교를 대중화한 승려입니다.',
        null,
        '혜초는 인도와 중앙아시아를 여행하고 『왕오천축국전』을 남긴 승려입니다.',
        '순도는 고구려에 불교를 전한 승려입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-02-P-5',
      question: '인도 구법 여행 뒤 『왕오천축국전』을 남긴 승려는?',
      choices: [
        '원효',
        '의상',
        '혜초',
        '도선'
      ],
      correctIndex: 2,
      whyPoints:
          '혜초 = 왕오천축국전.',
      why:
          '혜초는 인도를 여행한 뒤 각 지역의 지리와 문화를 기록한 『왕오천축국전』을 남겼습니다.',
      wrongReasons: [
        '원효는 화쟁 사상과 아미타 신앙으로 불교 대중화에 힘쓴 승려입니다.',
        '의상은 당에서 화엄을 배우고 부석사를 세운 승려입니다.',
        null,
        '도선은 풍수지리설과 관련된 신라 말의 승려입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-02-P-6',
      question: '신라 말 지방 호족과 결합한 불교는?',
      choices: [
        '미륵 신앙',
        '교종',
        '정토 신앙',
        '선종'
      ],
      correctIndex: 3,
      whyPoints:
          '선종 = 깨달음, 호족.',
      why:
          '선종은 경전보다 개인의 깨달음을 중시했으며, 신라 말 지방 호족의 성장과 연결되었습니다.',
      wrongReasons: [
        '미륵 신앙은 미래에 미륵불이 나타나 이상 세계를 연다는 신앙으로, 선종과 구별됩니다.',
        '교종은 경전과 교리를 중시한 불교 종파입니다.',
        '정토 신앙은 아미타불을 믿고 극락왕생을 바라는 신앙입니다.',
        null,
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-121-03-P-1',
      question: '고구려 고분 벽화에 동서남북의 신을 그린 그림은?',
      choices: [
        '사신도',
        '산수무늬 벽돌',
        '몽유도원도',
        '고사관수도'
      ],
      correctIndex: 0,
      whyPoints:
          '사신도 = 고구려.',
      why:
          '청룡·백호·주작·현무가 사방을 지킵니다. 산수무늬 벽돌은 백제의 신선입니다.',
      wrongReasons: [
        null,
        '산수무늬 벽돌은 백제의 산수와 신선 세계를 표현한 유물입니다.',
        '몽유도원도는 조선 세종 때 안견이 그린 산수화입니다.',
        '고사관수도는 조선 시대 인물 산수화로, 고구려 고분 벽화가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-03-P-2',
      question: '도교·불교·음양오행이 한 향로에 모인 백제의 유물은?',
      choices: [
        '분황사 모전 석탑',
        '금동 대향로',
        '무령왕릉 지석',
        '칠지도'
      ],
      correctIndex: 1,
      whyPoints:
          '금동 대향로 = 부여, 백제.',
      why:
          '금동 대향로에는 신선 세계와 산악, 봉황 등이 표현되어 백제의 종교와 사상을 살필 수 있습니다.',
      wrongReasons: [
        '분황사 모전 석탑은 신라 선덕여왕 때 세운 석탑입니다.',
        null,
        '무령왕릉 지석은 무령왕과 왕비의 무덤에 놓인 묘지석입니다.',
        '칠지도는 백제 왕이 왜 왕에게 보낸 칼로, 금동 대향로와 다른 유물입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-03-P-3',
      question: '난랑비서에서 유교·불교·도교를 포함한다고 한 말은?',
      choices: [
        '선종',
        '골품',
        '풍류',
        '독서삼품과'
      ],
      correctIndex: 2,
      whyPoints:
          '풍류 = 화랑·난랑비서.',
      why:
          '최치원은 나라에 현묘한 도가 있으니 풍류라 적습니다.',
      wrongReasons: [
        '선종은 불교의 한 종파로, 난랑비서에서 말한 유교·불교·도교의 종합 사상과 다릅니다.',
        '골품은 신라의 신분 제도입니다.',
        null,
        '독서삼품과는 신라 원성왕 때 경전 이해도를 평가한 관리 선발 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-03-P-4',
      question: '당에서 풍수지리를 배워 신라에 전한 승려는?',
      choices: [
        '혜초',
        '원효',
        '의상',
        '도선'
      ],
      correctIndex: 3,
      whyPoints:
          '도선 = 풍수지리.',
      why:
          '도선은 당에서 풍수지리를 배운 뒤 신라에 전한 승려입니다.',
      wrongReasons: [
        '혜초는 인도 구법 여행을 하고 『왕오천축국전』을 남긴 승려입니다.',
        '원효는 화쟁 사상과 아미타 신앙으로 불교를 대중화한 승려입니다.',
        '의상은 당에서 화엄을 배우고 부석사를 세운 승려입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-03-P-5',
      question: '신라 말 호족이 풍수지리를 쓴 까닭으로 가까운 것은?',
      choices: [
        '근거지가 명당이라 주장하며 세를 키우려 했다',
        '국학을 폐지하고 유학 교육을 끊으려 했다',
        '풍수지리를 써서 발해를 세우려 했다',
        '골품을 법흥왕에게 바치며 지위를 얻으려 했다'
      ],
      correctIndex: 0,
      whyPoints:
          '명당 = 호족의 사상 기반.',
      why:
          '호족은 풍수지리설을 이용해 자신의 근거지가 명당이라고 내세우며 지방 지배의 정당성을 강화하려 했습니다.',
      wrongReasons: [
        null,
        '국학은 신라의 유교 교육 기관으로, 호족이 풍수지리를 이용한 이유와 관련이 없습니다.',
        '발해 건국은 대조영이 추진한 국가 건설로, 신라 말 호족의 풍수지리 활용과 다른 사건입니다.',
        '골품은 신라의 신분 제도로, 법흥왕에게 바치는 대상이 아니었습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-121-03-P-6',
      question: '백제의 산수무늬 벽돌이 보여 주는 사상은?',
      choices: [
        '골품제',
        '도교',
        '성리학',
        '동학'
      ],
      correctIndex: 1,
      whyPoints:
          '산수무늬 벽돌 = 신선, 도교.',
      why:
          '산수무늬 벽돌에는 신선이 사는 산악 세계가 표현되어 도교적 세계관을 보여 줍니다.',
      wrongReasons: [
        '골품제는 신라의 신분 제도이며, 백제 산수무늬 벽돌의 사상과 관련이 없습니다.',
        null,
        '성리학은 고려 말과 조선 시대에 본격적으로 수용된 유교 사상입니다.',
        '동학은 19세기 조선에서 성립한 종교 사상입니다.',
      ],
    ),
  ];
}




