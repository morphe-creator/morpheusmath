import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 142 연습.
class HistoryPracticeH1142 {
  HistoryPracticeH1142._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-142-01' => t01,
        'HST1-142-02' => t02,
        'HST1-142-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-142-01-P-1',
      question: '등불을 공양하는 행사와, 산·강·용신을 섬기는 행사의 짝은?',
      choices: [
        '초제, 승과',
        '팔관회, 연등회',
        '연등회, 팔관회',
        '백련결사, 수선사'
      ],
      correctIndex: 2,
      whyPoints:
          '연등회 = 등불.\n'
          '팔관회 = 토착 신앙, 사절.',
      why:
          '팔관회에서는 산천과 토속 신에게 제사를 지냈습니다.',
      wrongReasons: [
        '초제는 하늘과 별에 지내던 도교 의례입니다.',
        '팔관회는 산천과 용신 등 토착 신앙의 요소가 포함된 행사입니다.',
        null,
        '백련결사와 수선사는 불교 결사로, 연등회와 팔관회의 짝이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-01-P-2',
      question: '승과를 실시하고 국사·왕사를 둔 왕은?',
      choices: [
        '예종',
        '성종',
        '태조',
        '광종'
      ],
      correctIndex: 3,
      whyPoints:
          '승과 = 광종.\n'
          '과거 = 광종이되 유교 관리.',
      why:
          '성종은 국자감과 향교로 유교 정치를 짭니다.',
      wrongReasons: [
        '예종은 국자감에 7재를 두어 관학을 진흥한 왕입니다.',
        '성종은 유교 정치와 교육을 정비한 왕으로, 승과와 국사·왕사를 둔 왕은 아닙니다.',
        '태조는 훈요 10조를 남기고 연등회와 팔관회를 중시했습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-01-P-3',
      question: '해동 천태종을 창시한 절은?',
      choices: [
        '국청사',
        '흥왕사',
        '수선사',
        '만덕사'
      ],
      correctIndex: 0,
      whyPoints:
          '국청사 = 천태종.\n'
          '흥왕사 = 화엄으로 교종 통합.',
      why:
          '의천이 교종의 자리에서 선종을 품으려 한 절입니다.',
      wrongReasons: [
        null,
        '흥왕사는 화엄종을 중심으로 교종을 통합하려 한 사찰입니다.',
        '수선사는 지눌이 결사를 조직하고 선종 수행을 펼친 사찰입니다.',
        '만덕사는 요세가 백련결사를 연 사찰입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-01-P-4',
      question: '의천이 중시한 화쟁 사상의 뿌리는?',
      choices: [
        '의상',
        '원효',
        '지눌',
        '최충'
      ],
      correctIndex: 1,
      whyPoints:
          '화쟁 = 원효.\n'
          '의상 = 화엄.',
      why:
          '교관겸수는 교리와 수행을 함께 닦자는 의천의 말입니다.',
      wrongReasons: [
        '의상은 화엄 사상을 발전시킨 신라의 승려입니다.',
        null,
        '지눌은 돈오점수와 정혜쌍수를 주장한 고려의 승려입니다.',
        '최충은 9재 학당을 세운 고려의 유학자입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-01-P-5',
      question: '의천의 교단 통합에 대한 설명으로 알맞은 것은?',
      choices: [
        '원을 멸망시켰다',
        '골품을 없앴다',
        '죽은 뒤 교단이 다시 갈라졌다',
        '훈요 10조를 폐지했다'
      ],
      correctIndex: 2,
      whyPoints:
          '통합은 학문·종교에 머물고, 사후 분열.',
      why:
          '선승이 천태종에 모인 성과는 있었습니다.',
      wrongReasons: [
        '의천의 교단 통합은 원을 멸망시킨 사건과 관련이 없습니다.',
        '의천은 불교 교단을 통합하려 했지만 신라의 골품을 없앤 인물은 아닙니다.',
        null,
        '훈요 10조는 고려 태조의 유훈으로, 의천의 불교 교단 통합과 관련이 없습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-01-P-6',
      question: '태조가 훈요 10조에서 소홀히 하지 말라 한 두 행사는?',
      choices: [
        '만권당과 성균관',
        '초제와 과거',
        '수선사와 백련결사',
        '연등회와 팔관회'
      ],
      correctIndex: 3,
      whyPoints:
          '훈요 = 연등·팔관.',
      why:
          '봉은사에서 태조를 기리는 일도 연등회와 이어집니다.',
      wrongReasons: [
        '만권당은 충선왕이 원의 연경에 세운 학문 교류 공간입니다.',
        '초제는 도교식 제사이고, 과거는 관리 선발 제도입니다.',
        '수선사와 백련결사는 고려 불교계의 결사입니다.',
        null,
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-142-02-P-1',
      question: '송광사에서 수선사 결사를 조직한 승려는?',
      choices: [
        '지눌',
        '의천',
        '요세',
        '보우'
      ],
      correctIndex: 0,
      whyPoints:
          '지눌 = 수선사, 선 중심.\n'
          '의천 = 천태종, 교 중심.',
      why:
          '돈오점수와 정혜쌍수가 그 수행법입니다.',
      wrongReasons: [
        null,
        '의천은 천태종을 중심으로 교종과 선종의 통합을 추구했습니다.',
        '요세는 백련결사를 조직한 승려입니다.',
        '보우는 고려 말 불교계의 인물로, 수선사 결사의 창립자가 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-02-P-2',
      question: '단번에 깨닫고 꾸준히 닦자는 지눌의 수행론은?',
      choices: [
        '교관겸수',
        '돈오점수',
        '화쟁',
        '훈고학'
      ],
      correctIndex: 1,
      whyPoints:
          '돈오점수 = 지눌.\n'
          '교관겸수 = 의천.',
      why:
          '정혜쌍수는 선정과 지혜를 함께 닦자는 말입니다.',
      wrongReasons: [
        '교관겸수는 의천이 교리와 수행을 함께 닦자고 주장한 수행론입니다.',
        null,
        '화쟁은 원효가 여러 불교 교설의 조화를 추구한 사상입니다.',
        '훈고학은 경전의 문구와 주석을 연구하는 학문 방법입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-02-P-3',
      question: '강진 만덕사에서 백련결사를 연 승려는?',
      choices: [
        '혜심',
        '지눌',
        '요세',
        '각훈'
      ],
      correctIndex: 2,
      whyPoints:
          '요세 = 백련결사, 천태종.\n'
          '혜심 = 유·불 일치.',
      why:
          '참회와 염불로 극락을 이야기해 백성의 호응을 얻습니다.',
      wrongReasons: [
        '혜심은 지눌의 제자로 수선사 결사를 이어 간 승려입니다.',
        '지눌은 송광사에서 수선사 결사를 조직한 승려입니다.',
        null,
        '각훈은 『해동고승전』을 편찬한 승려입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-02-P-4',
      question: '현종 때 거란을 막으려 조판했다가 몽골 침입에 탄 것은?',
      choices: [
        '훈요 10조',
        '팔만대장경',
        '직지',
        '초조대장경'
      ],
      correctIndex: 3,
      whyPoints:
          '초조 = 현종, 거란, 몽골에 소실.\n'
          '팔만 = 대몽 항전, 해인사.',
      why:
          '인쇄본 일부만 전합니다.',
      wrongReasons: [
        '훈요 10조는 고려 태조의 정치적 유훈입니다.',
        '팔만대장경은 몽골 침입에 대응해 강화도에서 조성한 대장경입니다.',
        '직지는 고려 말에 간행된 현존하는 가장 오래된 금속 활자본입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-02-P-5',
      question: '의천이 흥왕사에 두고 교장을 만든 기구는?',
      choices: [
        '교장도감',
        '대장도감',
        '정방',
        '승록사'
      ],
      correctIndex: 0,
      whyPoints:
          '교장도감 = 의천, 교장.\n'
          '대장도감이 아님.',
      why:
          '신편제종교장총록이 그 목록입니다.',
      wrongReasons: [
        null,
        '대장도감은 팔만대장경 조판과 관련된 기관입니다.',
        '정방은 최우가 인사권을 행사하기 위해 설치한 기구입니다.',
        '승록사는 불교 관련 업무를 맡은 관청으로, 의천의 교장 편찬 기관이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-02-P-6',
      question: '원의 국교로 들어와 기복 신앙을 짙게 한 불교는?',
      choices: [
        '천태종',
        '라마교',
        '조계종',
        '화엄종'
      ],
      correctIndex: 1,
      whyPoints:
          '라마교 = 원.\n'
          '임제종 = 간화선, 보우.',
      why:
          '권문세족과 얽히며 개혁의 의지가 옅어진 시기입니다.',
      wrongReasons: [
        '천태종은 의천이 교종과 선종의 통합을 위해 발전시킨 불교 종파입니다.',
        null,
        '조계종은 고려 불교의 선종 계통 종파입니다.',
        '화엄종은 의상 이래 이어진 불교 종파입니다.',
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-142-03-P-1',
      question: '해동공자라 불리며 9재 학당을 연 유학자는?',
      choices: [
        '김부식',
        '최승로',
        '최충',
        '안향'
      ],
      correctIndex: 2,
      whyPoints:
          '최충 = 9재, 사학 12도.\n'
          '최승로 = 시무 28조.',
      why:
          '사학이 커지자 국자감이 움츠러듭니다.',
      wrongReasons: [
        '김부식은 『삼국사기』를 편찬한 유학자입니다.',
        '최승로는 성종에게 시무 28조를 올린 유학자입니다.',
        null,
        '안향은 고려에 성리학을 처음 소개한 인물입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-2',
      question: '예종이 국자감에 둔 전문 강좌는?',
      choices: [
        '승과',
        '9재',
        '독서삼품과',
        '7재'
      ],
      correctIndex: 3,
      whyPoints:
          '7재 = 예종, 관학.\n'
          '9재 = 최충, 사학.',
      why:
          '양현고는 그 시기의 장학 재단입니다.',
      wrongReasons: [
        '승과는 승려를 대상으로 한 불교 관련 시험입니다.',
        '9재는 최충이 세운 사학 12도의 중심 교육 과정입니다.',
        '독서삼품과는 신라 원성왕 때 경전 이해도를 평가한 제도입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-3',
      question: '충렬왕 때 고려에 성리학을 처음 소개한 인물은?',
      choices: [
        '안향',
        '이제현',
        '이색',
        '정도전'
      ],
      correctIndex: 0,
      whyPoints:
          '안향 = 첫 소개, 실천적.\n'
          '이제현 = 만권당.',
      why:
          '훈고학과 다른 신유학입니다.',
      wrongReasons: [
        null,
        '이제현은 원의 만권당에서 활동하며 성리학을 발전시킨 고려의 유학자입니다.',
        '이색은 고려 말 성리학자로 신진 사대부를 이끈 인물입니다.',
        '정도전은 조선 건국에 참여한 급진 개혁파 신진 사대부입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-4',
      question: '국자감을 성균관으로 고친 왕과, 이를 정비한 왕의 짝은?',
      choices: [
        '공민왕, 충선왕',
        '충선왕, 공민왕',
        '성종, 광종',
        '예종, 인종'
      ],
      correctIndex: 1,
      whyPoints:
          '개칭 = 충선왕.\n'
          '정비 = 공민왕.',
      why:
          '신진 사대부가 자라는 학교가 됩니다.',
      wrongReasons: [
        '공민왕은 성균관을 정비한 왕이고, 충선왕이 국자감을 성균관으로 개칭했습니다.',
        null,
        '성종은 국자감을 정비한 왕이며, 광종은 과거제를 시행했습니다.',
        '예종은 국자감에 7재를 설치했고, 인종은 이 문항의 짝이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-5',
      question: '현존하는 가장 오래된 역사서는?',
      choices: [
        '이규보의 동명왕편',
        '일연의 삼국유사',
        '김부식의 삼국사기',
        '이승휴의 제왕운기'
      ],
      correctIndex: 2,
      whyPoints:
          '삼국사기 = 김부식, 기전체, 신라 중심.\n'
          '삼국유사 = 일연, 단군·신화.',
      why:
          '유교적 합리주의의 정사입니다.',
      wrongReasons: [
        '이규보의 『동명왕편』은 고구려 건국을 노래한 서사시입니다.',
        '일연의 『삼국유사』는 설화와 불교 자료를 폭넓게 담은 역사서입니다.',
        null,
        '이승휴의 『제왕운기』는 단군부터 이어지는 우리 역사를 서술한 책입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-6',
      question: '단군에서 우리 역사의 유구함을 적은 책의 짝은?',
      choices: [
        '반계수록과 목민심서',
        '삼국사기와 사략',
        '해동고승전과 시무 28조',
        '삼국유사와 제왕운기'
      ],
      correctIndex: 3,
      whyPoints:
          '일연 삼국유사, 이승휴 제왕운기.',
      why:
          '동명왕편은 주몽·고구려 계승의 노래입니다.',
      wrongReasons: [
        '『반계수록』과 『목민심서』는 조선 후기 실학자들의 저술입니다.',
        '『삼국사기』는 유교적 관점에서 삼국의 역사를 정리한 역사서이고, 『사략』은 제시된 짝과 다릅니다.',
        '『해동고승전』은 승려의 전기를 기록한 책이고, 시무 28조는 정치 개혁안입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-7',
      question: '하늘과 별에 지내던 고려의 도교 제사는?',
      choices: [
        '초제',
        '연등회',
        '팔관회',
        '승과'
      ],
      correctIndex: 0,
      whyPoints:
          '초제 = 도교, 하늘·별.\n'
          '연등회 = 등불 불교.',
      why:
          '예종이 궁 안에 둔 도관은 복원궁입니다.',
      wrongReasons: [
        null,
        '연등회는 불교적 성격의 등불 행사입니다.',
        '팔관회는 불교와 토착 신앙이 결합한 국가 행사입니다.',
        '승과는 승려를 선발하는 시험입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-142-03-P-8',
      question: '한양을 남경으로 올리고 궁궐을 지은 왕의 짝은?',
      choices: [
        '승격 숙종, 궁궐 문종',
        '승격 문종, 궁궐 숙종',
        '승격 예종, 궁궐 광종',
        '승격 공민왕, 궁궐 충선왕'
      ],
      correctIndex: 1,
      whyPoints:
          '승격 = 문종.\n'
          '궁궐 = 숙종.',
      why:
          '복원궁은 예종의 도교 사원입니다. 남경 길지설은 북진이 잦아든 뒤 떠오른 말입니다.',
      wrongReasons: [
        '숙종은 남경을 승격한 왕이 아니라, 남경에 궁궐을 지은 왕입니다.',
        null,
        '예종은 도교 사원 복원궁과 관련된 왕입니다.',
        '공민왕과 충선왕은 남경 승격과 궁궐 건설의 해당 짝이 아닙니다.',
      ],
    ),
  ];
}




