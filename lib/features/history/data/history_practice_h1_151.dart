import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 151 연습.
class HistoryPracticeH1151 {
  HistoryPracticeH1151._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-151-01' => t01,
        'HST1-151-02' => t02,
        'HST1-151-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-151-01-P-1',
      question: '이성계와 급진파가 경제적 실권을 잡은 제도는?',
      choices: [
        '과전법',
        '직전법',
        '전시과',
        '녹읍'
      ],
      correctIndex: 0,
      whyPoints:
          '과전법 = 경기 수조권.\n'
          '직전법 = 세조, 현직만.',
      why:
          '땅을 준 소유권이 아니라 세금을 거둘 권리입니다.',
      wrongReasons: [
        null,
        '직전법은 세조 때 현직 관리에게만 수조권을 지급한 제도입니다.',
        '전시과는 고려 시대의 토지 지급 제도입니다.',
        '녹읍은 통일 신라와 고려 초에 관리가 토지와 주민에게서 수취하던 제도입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-01-P-2',
      question: '태종이 왕권을 강화하려고 실시한 제도는?',
      choices: [
        '의정부 서사제',
        '6조 직계제',
        '진관 체제',
        '균전론'
      ],
      correctIndex: 1,
      whyPoints:
          '태종 = 6조 직계제.\n'
          '세종 = 의정부 서사제.',
      why:
          '사병을 없애고 사간원을 독립시킨 왕입니다.',
      wrongReasons: [
        '의정부 서사제는 세종 때 시행되어 의정부가 6조의 업무를 심의하게 한 제도입니다.',
        null,
        '진관 체제는 지방 방어 체계로, 태종의 대표적인 왕권 강화 제도가 아닙니다.',
        '균전론은 토지 제도에 관한 주장으로 태종의 왕권 강화 정책이 아닙니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-01-P-3',
      question: '6조의 일을 의정부가 먼저 헤아린 뒤 왕에게 올리게 한 왕은?',
      choices: [
        '세조',
        '태종',
        '세종',
        '태조'
      ],
      correctIndex: 2,
      whyPoints:
          '의정부 서사제 = 세종.\n'
          '집현전·경연도 세종입니다.',
      why:
          '왕권과 신권의 조화를 추구한 정치 운영 방식입니다.',
      wrongReasons: [
        '세조는 6조 직계제를 다시 시행한 왕입니다.',
        '태종은 6조 직계제를 시행해 왕이 6조를 직접 지휘하게 했습니다.',
        null,
        '태조 때에는 의정부 서사제와 관련된 세종의 정치 운영이 아직 시행되지 않았습니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-01-P-4',
      question: '집현전을 폐지하고 직전법을 실시한 왕은?',
      choices: [
        '태종',
        '세종',
        '성종',
        '세조'
      ],
      correctIndex: 3,
      whyPoints:
          '세조 = 직전법, 집현전 폐지.\n'
          '태종의 호패법과 바꾸지 않습니다.',
      why:
          '6조 직계제를 다시 연 왕이기도 합니다.',
      wrongReasons: [
        '태종은 사병을 혁파하고 6조 직계제를 시행한 왕입니다.',
        '세종은 집현전을 운영하고 의정부 서사제를 시행한 왕입니다.',
        '성종은 경국대전을 완성하고 홍문관을 정비한 왕입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-01-P-5',
      question: '경국대전을 완성한 왕은?',
      choices: [
        '성종',
        '세조',
        '태종',
        '세종'
      ],
      correctIndex: 0,
      whyPoints:
          '편찬 시작 = 세조.\n'
          '완성 = 성종.',
      why:
          '홍문관을 두고 경연을 다시 연 왕이기도 합니다.',
      wrongReasons: [
        null,
        '세조는 경국대전 편찬을 시작했지만 완성한 왕은 아닙니다.',
        '태종은 조선 초기 왕권 강화 정책을 추진한 왕으로 경국대전 완성 왕이 아닙니다.',
        '세종은 훈민정음 창제와 집현전 중심의 학문 진흥을 추진한 왕입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-01-P-6',
      question: '정도전이 강조한 정치 운영으로 알맞은 것은?',
      choices: [
        '6조 직계제',
        '재상 중심',
        '호패법',
        '직전법'
      ],
      correctIndex: 1,
      whyPoints:
          '정도전 = 재상 중심.\n'
          '태종 = 국왕 중심.',
      why:
          '태조의 나라에서 재상이 임금을 인도하자고 한 말입니다.',
      wrongReasons: [
        '6조 직계제는 왕이 6조의 업무를 직접 지휘하는 국왕 중심 운영 방식입니다.',
        null,
        '호패법은 신분과 거주지를 확인한 제도입니다.',
        '직전법은 세조 때 현직 관리에게 수조권을 지급한 토지 제도입니다.',
      ],
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-151-02-P-1',
      question: '3정승이 국정을 총괄하고, 실무를 집행한 기구의 짝은?',
      choices: [
        '승정원과 의금부',
        '6조와 의정부',
        '의정부와 6조',
        '사헌부와 사간원'
      ],
      correctIndex: 2,
      whyPoints:
          '의정부 = 총괄.\n'
          '6조 = 집행.',
      why:
          '의정부는 3정승이 국정을 총괄하고, 6조는 행정 실무를 나누어 집행했습니다.',
      wrongReasons: [
        '승정원은 왕명 출납을 담당하고 의금부는 사법을 담당한 기구입니다.',
        '6조가 실무를 집행하고 의정부가 국정을 총괄하므로 제시된 순서는 반대입니다.',
        null,
        '사헌부와 사간원은 언론과 감찰을 담당한 3사의 일부입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-02-P-2',
      question: '관리의 비리를 감찰하는 3사의 기구는?',
      choices: [
        '승정원',
        '사간원',
        '홍문관',
        '사헌부'
      ],
      correctIndex: 3,
      whyPoints:
          '사헌부 = 감찰.\n'
          '사간원 = 간쟁, 홍문관 = 자문.',
      why:
          '3사는 왕에게 정책을 간언하고 부당한 명령을 비판하는 언론 기관이었습니다.',
      wrongReasons: [
        '승정원은 왕명을 출납하는 비서 기구입니다.',
        '사간원은 왕에게 간언하는 기구로, 관리의 비리를 감찰하는 기관은 사헌부입니다.',
        '홍문관은 경연과 학문 연구, 왕의 자문을 담당했습니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-02-P-3',
      question: '왕명을 출납하는 비서 기구는?',
      choices: [
        '승정원',
        '의금부',
        '의정부',
        '한성부'
      ],
      correctIndex: 0,
      whyPoints:
          '승정원 = 비서.\n'
          '의금부 = 사법.',
      why:
          '둘 다 왕권을 뒷받침합니다.',
      wrongReasons: [
        null,
        '의금부는 특별 사법 기관이고, 의정부는 국정을 총괄하는 기구입니다.',
        '의정부는 국정을 총괄하는 기구로 왕명 출납을 전담하지 않습니다.',
        '한성부는 수도의 행정과 치안을 담당한 기관입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-02-P-4',
      question: '세조가 폐지한 집현전의 일을 이은 기구는?',
      choices: [
        '사간원',
        '홍문관',
        '춘추관',
        '규장각'
      ],
      correctIndex: 1,
      whyPoints:
          '홍문관 = 성종, 집현전 계승.\n'
          '규장각은 정조입니다.',
      why:
          '경연과 자문의 맥이 이어집니다.',
      wrongReasons: [
        '사간원은 왕에게 간언하는 언론 기관입니다.',
        null,
        '춘추관은 역사 기록을 담당한 기관입니다.',
        '규장각은 정조 때 설치된 왕실 도서관이자 학문 연구 기관입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-02-P-5',
      question: '조선의 3사에 대한 설명으로 알맞은 것은?',
      choices: [
        '태조가 집현전을 3사라 불렀다',
        '회계만 맡은 고려의 삼사와 같다',
        '권력의 독점과 부정을 막으려 했다',
        '향·부곡·소를 관리했다'
      ],
      correctIndex: 2,
      whyPoints:
          '3사 = 언론, 견제.\n'
          '고려 삼사 = 회계.',
      why:
          '전제 왕권을 강화하는 기구가 아니라, 왕과 신하의 균형을 추구한 제도입니다.',
      wrongReasons: [
        '집현전은 세종 때 학문 연구와 왕의 자문을 담당한 기관입니다.',
        '고려의 삼사는 회계를 담당했으며 조선의 3사와 기능이 다릅니다.',
        null,
        '향·부곡·소는 고려의 특수 행정 구역입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-02-P-6',
      question: '한양의 행정과 치안을 맡은 기구는?',
      choices: [
        '유향소',
        '춘추관',
        '성균관',
        '한성부'
      ],
      correctIndex: 3,
      whyPoints:
          '한성부 = 수도.\n'
          '춘추관 = 역사, 성균관 = 교육.',
      why:
          '유향소는 지방 사족의 자치 조직입니다.',
      wrongReasons: [
        '유향소는 지방 사족의 자치 조직입니다.',
        '춘추관은 역사 기록을 담당한 기관입니다.',
        '성균관은 유교 교육 기관입니다.',
        null,
      ],
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-151-03-P-1',
      question: '관찰사와 수령의 자리로 알맞은 것은?',
      choices: [
        '관찰사는 도에, 수령은 군현에 파견했다',
        '관찰사는 군현에, 수령은 도에 파견했다',
        '둘 다 한성부에만 두었다',
        '둘 다 향·부곡·소에만 두었다'
      ],
      correctIndex: 0,
      whyPoints:
          '관찰사 = 도.\n'
          '수령 = 군현.',
      why:
          '향·부곡·소는 일반 군현으로 올렸습니다.',
      wrongReasons: [
        null,
        '관찰사는 도 단위, 수령은 군현 단위에 파견되었습니다.',
        '관찰사와 수령을 모두 한성부에만 둔 것이 아닙니다.',
        '향·부곡·소는 고려 시대의 특수 행정 구역으로, 조선의 관찰사와 수령 배치와 다릅니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-03-P-2',
      question: '지방 사족이 향리를 감시하고 수령을 보좌한 조직은?',
      choices: [
        '향청',
        '유향소',
        '5위',
        '의금부'
      ],
      correctIndex: 1,
      whyPoints:
          '유향소 = 사족 자치.\n'
          '향리 = 실무.',
      why:
          '서울의 경재소와 이어져 향촌을 묶습니다.',
      wrongReasons: [
        '향청은 조선 시대 지방 사족의 자치 조직을 가리키는 말로, 유향소와 관련은 있지만 문항의 명칭은 유향소입니다.',
        null,
        '5위는 조선의 중앙군 편제입니다.',
        '의금부는 왕명으로 중죄인을 다스린 특별 사법 기관입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-03-P-3',
      question: '궁궐과 수도를 지킨 중앙군은?',
      choices: [
        '별무반',
        '진관',
        '5위',
        '삼별초'
      ],
      correctIndex: 2,
      whyPoints:
          '5위 = 중앙.\n'
          '진관 = 세조 이후 지방.',
      why:
          '군역은 16세에서 60세의 양인 남자입니다.',
      wrongReasons: [
        '별무반은 윤관이 여진 정벌을 위해 편성한 고려의 군사 조직입니다.',
        '진관 체제는 세조 때 정비된 조선의 지방 방어 체계입니다.',
        null,
        '삼별초는 고려 무신 정권 말기에 몽골에 항전한 군사 집단입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-03-P-4',
      question: '세금으로 거둔 곡식을 물길로 나른 제도는?',
      choices: [
        '호패법',
        '봉수제',
        '역참제',
        '조운제'
      ],
      correctIndex: 3,
      whyPoints:
          '조운 = 세곡.\n'
          '봉수 = 위급, 역참 = 통신.',
      why:
          '호패법은 신분증입니다.',
      wrongReasons: [
        '호패법은 신분과 거주지를 확인한 제도입니다.',
        '봉수제는 변방의 긴급 소식을 봉화로 전달한 통신 제도입니다.',
        '역참제는 역과 참을 이용해 공문서와 사람을 전달한 교통·통신 제도입니다.',
        null,
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-03-P-5',
      question: '조선 과거에 포함되지 않는 것은?',
      choices: [
        '승과',
        '문과',
        '무과',
        '잡과'
      ],
      correctIndex: 0,
      whyPoints:
          '과거 = 문·무·잡과.\n'
          '승과는 고려 승려의 시험입니다.',
      why:
          '식년시가 정기이고, 증광시·알성시는 부정기입니다.',
      wrongReasons: [
        null,
        '문과는 문관을 선발한 과거 시험입니다.',
        '무과는 무관을 선발한 과거 시험입니다.',
        '잡과는 의학·역학·율학 등 기술관을 선발한 시험입니다.',
      ],
    ),
    SciencePredictItem(
      id: 'HST1-151-03-P-6',
      question: '조선 음서에 대한 설명으로 옳은 것은?',
      choices: [
        '고려보다 대상이 늘고 재상까지 쉬웠다',
        '고려보다 대상이 줄고 고위 관직이 어려웠다',
        '과거를 완전히 폐지했다',
        '천인만 대상이었다'
      ],
      correctIndex: 1,
      whyPoints:
          '음서 축소.\n'
          '과거·천거가 함께 있습니다.',
      why:
          '성균관·향교·서당이 유학의 사다리입니다.',
      wrongReasons: [
        '조선의 음서는 고려보다 대상이 축소되었고 고위 관직으로 진출하기도 어려웠습니다.',
        null,
        '음서가 축소되었지만 과거 제도가 완전히 폐지된 것은 아닙니다.',
        '음서는 천인이 아니라 일정한 고위 관료의 자손을 대상으로 했습니다.',
      ],
    ),
  ];
}




