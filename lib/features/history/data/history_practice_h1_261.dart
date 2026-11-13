import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 261 연습.
class HistoryPracticeH1261 {
  HistoryPracticeH1261._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST1-261-01' => t01,
        'HST1-261-02' => t02,
        'HST1-261-03' => t03,
        _ => const [],
      };

  static const t01 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-261-01-P-1',
      question: '우리나라 최초의 철도는?',
      choices: [
        '경인선',
        '경부선',
        '경의선',
        '경원선'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '경부선은 경인선보다 뒤에 개통된 철도입니다.',
        '경의선은 경인선보다 뒤에 부설된 철도입니다.',
        '경원선은 우리나라 최초의 철도가 아닙니다.',
      ],
      whyPoints:
          '경인선=서울·인천.\n'
          '경부가 먼저가 아님.',
      why:
          '일본이 미국으로부터 부설권을 인수한 경인선이 우리나라 최초의 철도입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-01-P-2',
      question: '전차가 처음 달린 구간은?',
      choices: [
        '부산~서울',
        '서대문~청량리',
        '의주~서울',
        '인천~부산'
      ],
      correctIndex: 1,
      wrongReasons: [
        '부산~서울 구간은 경부선의 노선입니다.',
        null,
        '의주~서울 구간은 경의선과 관련됩니다.',
        '인천~부산은 최초 전차 운행 구간이 아닙니다.',
      ],
      whyPoints:
          '1899 한성 전기 회사.\n'
          '양반 특실.',
      why:
          '한양의 동서로 전기 차가 달립니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-01-P-3',
      question: '전화가 처음 놓인 궁은?',
      choices: [
        '창덕궁',
        '경복궁',
        '경운궁',
        '경희궁'
      ],
      correctIndex: 2,
      wrongReasons: [
        '창덕궁은 최초 전화 설치 장소가 아닙니다.',
        '경복궁은 최초 전등 설치와 관련된 궁궐입니다.',
        null,
        '경희궁에는 최초 전화가 설치되지 않았습니다.',
      ],
      whyPoints:
          '전화=경운궁.\n'
          '전등=경복궁.',
      why:
          '전화는 경운궁에 처음 가설되었고 전등은 경복궁에 설치되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-01-P-4',
      question: '전등이 처음 켜진 궁은?',
      choices: [
        '창경궁',
        '경운궁',
        '덕수궁',
        '경복궁'
      ],
      correctIndex: 3,
      wrongReasons: [
        '창경궁은 최초 전등 설치 장소가 아닙니다.',
        '경운궁은 최초 전화 설치와 관련된 궁궐입니다.',
        '덕수궁은 경운궁의 다른 이름으로 사용되지만 문항의 정답 표기는 경복궁입니다.',
        null,
      ],
      whyPoints:
          '전등=경복궁 1887.\n'
          '전화=경운궁.',
      why:
          '경복궁의 전등과 경운궁의 전화는 설치 장소와 시설이 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-01-P-5',
      question: '1885년 세워진 우리나라 최초의 서양식 병원은?',
      choices: [
        '광혜원',
        '광제원',
        '적십자 병원',
        '혜민서'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '광제원은 대한 제국 시기의 병원으로 광혜원과 구분됩니다.',
        '적십자 병원은 광혜원보다 뒤에 설립되었습니다.',
        '혜민서는 조선 시대의 의료 기관입니다.',
      ],
      whyPoints:
          '광혜원→제중원.\n'
          '알렌이 민영익을 치료.',
      why:
          '갑신의 부상 뒤에 정부가 서양식 병원을 엽니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-01-P-6',
      question: '박문국이 하던 일은?',
      choices: [
        '화폐 발행',
        '신문 발행',
        '무기 제조',
        '철도 부설'
      ],
      correctIndex: 1,
      wrongReasons: [
        '화폐 발행은 전환국의 업무입니다.',
        null,
        '기기창은 근대식 무기 제조와 관련된 기관입니다.',
        '철도 부설은 박문국의 업무가 아닙니다.',
      ],
      whyPoints:
          '박문국=신문.\n'
          '전환국=화폐.\n'
          '기기창=무기.',
      why:
          '박문국은 신문을 간행한 기관이고 전환국은 화폐를 주조한 기관입니다.',
    ),
  ];

  static const t02 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-261-02-P-1',
      question: '함경도 원산 주민이 세운 최초의 근대식 교육 기관은?',
      choices: [
        '동문학',
        '육영 공원',
        '원산 학사',
        '배재 학당'
      ],
      correctIndex: 2,
      wrongReasons: [
        '동문학은 외국어 교육 기관입니다.',
        '육영 공원은 정부가 미국인 교사를 초빙해 세운 학교입니다.',
        null,
        '배재학당은 선교사 아펜젤러가 세운 학교입니다.',
      ],
      whyPoints:
          '원산 학사=1883 주민.\n'
          '육영 공원=1886 미국인 교사.',
      why:
          '원산 학사는 원산 주민이 세운 교육 기관이고 육영 공원은 정부가 미국인 교사를 초빙한 기관입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-02-P-2',
      question: '1886년 미국인 교사를 불러 양반 자제를 가르친 학교는?',
      choices: [
        '오산 학교',
        '동문학',
        '원산 학사',
        '육영 공원'
      ],
      correctIndex: 3,
      wrongReasons: [
        '오산학교는 1907년 정주에 세워진 민족 학교입니다.',
        '동문학은 외국어 교육 기관입니다.',
        '원산 학사는 1883년 원산 주민이 세운 학교입니다.',
        null,
      ],
      whyPoints:
          '육영 공원=서양식 근대 교육.\n'
          '동문학=외국어 기관.',
      why:
          '외국어 교육 기관인 동문학과 양반 자제를 위한 근대 학교인 육영 공원을 구분해야 합니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-02-P-3',
      question: '교육입국 조서가 반포된 개혁은?',
      choices: [
        '제2차 갑오개혁',
        '을미개혁',
        '갑신정변',
        '광무개혁'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '을미개혁은 단발령과 태양력 사용을 추진한 개혁입니다.',
        '갑신정변의 개혁 정강과 교육입국 조서는 다른 문서입니다.',
        '광무개혁은 대한 제국 시기의 개혁으로 교육입국 조서의 발표 시기와 다릅니다.',
      ],
      whyPoints:
          '교육입국=2차 갑오 1895.\n'
          '을미에도 소학교는 있으나 조서는 2차.',
      why:
          '교육입국 조서는 제2차 갑오개혁 때 발표된 교육 정책 문서입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-02-P-4',
      question: '박문국이 발행한 최초의 신문은?',
      choices: [
        '독립신문',
        '한성순보',
        '제국신문',
        '대한매일신보'
      ],
      correctIndex: 1,
      wrongReasons: [
        '독립신문은 서재필이 창간한 민간 신문입니다.',
        null,
        '제국신문은 1898년에 창간된 민간 신문으로 박문국의 최초 신문이 아닙니다.',
        '대한매일신보는 1904년에 창간되었습니다.',
      ],
      whyPoints:
          '한성순보=1883 순 한문.\n'
          '독립신문=민간.',
      why:
          '관보에 가까운 첫 신문입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-02-P-5',
      question: '서재필이 정부 지원으로 창간한 민간 신문은?',
      choices: [
        '경향신문',
        '한성순보',
        '독립신문',
        '만세보'
      ],
      correctIndex: 2,
      wrongReasons: [
        '경향신문은 1906년에 창간된 신문입니다.',
        '한성순보는 박문국에서 발행한 관보 성격의 신문입니다.',
        null,
        '만세보는 1906년에 창간된 신문으로 서재필의 독립신문과 다릅니다.',
      ],
      whyPoints:
          '독립신문=한글·영문.\n'
          '한성순보=박문국.',
      why:
          '민권을 깨우고 외국에 사정을 전한 민간 신문입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-02-P-6',
      question: '1907년 일제가 대한 제국에 만들게 한 언론 탄압법은?',
      choices: [
        '보안법',
        '사립 학교령',
        '회사령',
        '신문지법'
      ],
      correctIndex: 3,
      wrongReasons: [
        '보안법은 집회·결사를 제한한 법으로 신문지법과 구분됩니다.',
        '사립학교령은 민족 교육을 통제한 교육 관련 법령입니다.',
        '회사령은 회사 설립을 허가제로 통제한 법령입니다.',
        null,
      ],
      whyPoints:
          '신문지법=1907.\n'
          '허가·정지·금지.',
      why:
          '반일 신문의 목을 죄는 법입니다.',
    ),
  ];

  static const t03 = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST1-261-03-P-1',
      question: '신분제를 법으로 폐지한 개혁은?',
      choices: [
        '갑오개혁',
        '을미개혁',
        '광무개혁',
        '을사늑약'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '을미개혁은 단발령과 태양력 사용을 추진했습니다.',
        '광무개혁은 대한 제국 시기의 개혁입니다.',
        '을사늑약은 외교권을 박탈한 조약으로 신분제 폐지와 관련이 없습니다.',
      ],
      whyPoints:
          '갑오=신분제·조혼·연좌 금지.\n'
          '을미=단발·태양력.',
      why:
          '동학이 태운 노비 문서의 요구가 갑오의 법이 됩니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-03-P-2',
      question: '1898년 한성 부인들이 남녀 평등과 여교육을 주장한 글은?',
      choices: [
        '홍범 14조',
        '여권통문',
        '교육입국 조서',
        '대한국 국제'
      ],
      correctIndex: 1,
      wrongReasons: [
        '홍범 14조는 제2차 갑오개혁의 기본 강령입니다.',
        null,
        '교육입국 조서는 근대 교육의 중요성을 밝힌 개혁 문서입니다.',
        '대한국 국제는 황제권을 규정한 문서입니다.',
      ],
      whyPoints:
          '여권통문=북촌 양반 부인.\n'
          '순성 여학교 1899.',
      why:
          '여성도 온전한 인간의 권리를 갖는다는 글입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-03-P-3',
      question: '『독사신론』을 써서 민족주의 역사의 틀을 세운 사람은?',
      choices: [
        '유길준',
        '박은식',
        '신채호',
        '최남선'
      ],
      correctIndex: 2,
      wrongReasons: [
        '유길준은 『서유견문』을 저술한 개화 사상가입니다.',
        '박은식은 『한국통사』와 유교 구신론으로 알려진 인물입니다.',
        null,
        '최남선은 신체시와 계몽 활동으로 알려진 문인입니다.',
      ],
      whyPoints:
          '신채호=독사신론.\n'
          '박은식=유교 구신론.',
      why:
          '신채호는 『독사신론』에서 민족주의적 역사관을 제시했습니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-03-P-4',
      question: '최남선의 『해에게서 소년에게』의 갈래는?',
      choices: [
        '창극',
        '신소설',
        '판소리',
        '신체시'
      ],
      correctIndex: 3,
      wrongReasons: [
        '창극은 판소리를 바탕으로 발전한 공연 양식입니다.',
        '신소설은 이인직의 『혈의 누』와 같은 소설 장르입니다.',
        '판소리는 전통적인 서사 음악 장르입니다.',
        null,
      ],
      whyPoints:
          '신체시=최남선.\n'
          '신소설=이인직 『혈의 누』.',
      why:
          '신체시는 시이고 신소설은 소설이므로 문학 장르가 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-03-P-5',
      question: '우리나라 최초의 서양식 극장은?',
      choices: [
        '원각사',
        '우정총국',
        '환구단',
        '독립문'
      ],
      correctIndex: 0,
      wrongReasons: [
        null,
        '우정총국은 갑신정변의 무대였던 근대 시설입니다.',
        '환구단은 대한 제국 황제 즉위 의례와 관련된 장소입니다.',
        '독립문은 자주독립의 상징물로 극장이 아닙니다.',
      ],
      whyPoints:
          '원각사=1908.\n'
          '신극 『은세계』 등.',
      why:
          '판소리에서 신극으로 옮아간 무대입니다.',
    ),
    SciencePredictItem(
      id: 'HST1-261-03-P-6',
      question: '유교 구신론을 주장한 사람은?',
      choices: [
        '한용운',
        '박은식',
        '나철',
        '손병희'
      ],
      correctIndex: 1,
      wrongReasons: [
        '한용운은 불교 개혁론인 조선 불교 유신론을 주장했습니다.',
        null,
        '나철은 대종교를 중광한 인물입니다.',
        '손병희는 천도교를 이끈 인물입니다.',
      ],
      whyPoints:
          '박은식=유교 구신.\n'
          '한용운=조선 불교 유신.\n'
          '나철=대종교.',
      why:
          '박은식은 유교 개혁을, 한용운은 불교 개혁을 주장했습니다.',
    ),
  ];
}

