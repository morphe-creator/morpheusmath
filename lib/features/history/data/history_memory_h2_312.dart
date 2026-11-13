import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2312 {
  HistoryMemoryH2312._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-312-01' => _cen,
    'HST2-312-02' => _loc,
    'HST2-312-03' => _ex,
    _ => null,
  };

  static const _cen = ScienceMemoryPack(
    formulas: ['2성 6부. 중서문하성·문하시중, 상서성', '중추원=왕명·기밀, 도병마사=대외, 식목도감=대내'],
    examples: ['어사대=감찰, 삼사=재정, 대간=낭사+어사대', '당+송+고려 전통'],
    mustRemember: ['3성 6부가 아니라 2성 6부이다', '도병마사와 식목도감을 혼동하지 않는다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-312-01-M-1',
        question: '고려 최고 관청은?',
        choices: ['상서성', '중서문하성', '중추원', '삼사'],
        correctIndex: 1,
        whyPoints:
            '중서문하성 = 최고 관청, 정책 결정.\n'
            '문하시중 = 장관.',
        why:
            '중서문하성은 국가의 중요한 정책을 의논해 결정한 고려의 최고 관청입니다. 상서성은 그 아래에서 6부를 두고 정책을 집행했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-312-01-M-2',
        question: '고려에서 관리의 비리를 감찰한 기구는?',
        choices: [
          '도병마사',
          '중추원',
          '삼사',
          '어사대',
        ],
        correctIndex: 3,
        whyPoints:
            '어사대 = 감찰.',
        why:
            '어사대와 중서문하성의 낭사를 대간이라 불렀습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-312-01-M-3',
        question: '고려의 중앙 정치 조직이 2성 6부로 이루어진 데서 알 수 있는 것은?',
        choices: [
          '당의 제도를 받아들여 고려 실정에 맞게 고쳤다',
          '중앙 관청이 하나뿐이었다',
          '조선의 제도를 그대로 이었다',
          '원의 간섭으로 원의 관청 이름을 그대로 강요받았다',
        ],
        correctIndex: 0,
        whyPoints:
            '고려 2성 6부 = 당 제도 + 고려 실정.',
        why:
            '중서문하성과 상서성, 6부를 두고 고려에 맞게 운영했습니다.',
      ),
    ],
  );

  static const _loc = ScienceMemoryPack(
    formulas: ['5도(안찰사)·양계(병마사), 경기=개경 일대', '2군·6위, 주현군=5도, 주진군=양계'],
    examples: ['주현 < 속현, 향·부곡=농, 소=수공업', '3경: 동경 → 남경'],
    mustRemember: ['주현군과 주진군을 혼동하지 않는다', '속현에는 지방관이 없다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-312-02-M-1',
        question: '양계에 파견된 관리는?',
        choices: ['안찰사', '병마사', '문하시중', '향리'],
        correctIndex: 1,
        whyPoints:
            '양계 = 병마사.\n'
            '5도 = 안찰사.',
        why:
            '국경 지역인 양계에는 군사 책임자인 병마사를 보냈습니다. 일반 행정 구역인 5도에는 안찰사를 보냈습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-312-02-M-2',
        question: '고려의 지방 행정 구역 가운데 일반 행정 구역은?',
        choices: [
          '8도',
          '양계',
          '5도',
          '9주',
        ],
        correctIndex: 2,
        whyPoints:
            '5도 = 일반 행정, 양계 = 군사 행정.',
        why:
            '5도에는 안찰사, 양계에는 병마사를 보냈습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-312-02-M-3',
        question: '고려 중앙군의 이름으로 알맞은 것은?',
        choices: [
          '훈련도감',
          '5위',
          '9서당',
          '2군 6위',
        ],
        correctIndex: 3,
        whyPoints:
            '고려 중앙군 = 2군 6위.',
        why:
            '9서당은 통일 신라, 5위는 조선 전기 중앙군입니다.',
      ),
    ],
  );

  static const _ex = ScienceMemoryPack(
    formulas: ['국자감·향교, 음서, 문과=제술·명경', '전시과=수조권(사망 반납), 공음전=세습, 녹봉'],
    examples: ['잡과=기술, 승과=승려, 무과는 거의 시행되지 않음', '양인 이상 과거 응시'],
    mustRemember: ['잡과와 승과를 혼동하지 않는다', '음서는 과거 없는 세습 길이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-312-03-M-1',
        question: '개경의 최고 학당은?',
        choices: ['국자감', '향교', '국학', '주자감'],
        correctIndex: 0,
        whyPoints:
            '국자감 = 개경.\n'
            '향교 = 지방. 국학=신라, 주자감=발해.',
        why:
            '국자감은 개경에 둔 최고 교육 기관입니다. 지방에는 향교를 두어 유학을 가르쳤습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-312-03-M-2',
        question: '고려에서 공신이나 고위 관리의 자손을 시험 없이 관리로 뽑은 제도는?',
        choices: [
          '독서삼품과',
          '음서',
          '과거',
          '천거',
        ],
        correctIndex: 1,
        whyPoints:
            '음서 = 문벌 귀족의 특권.',
        why:
            '과거보다 음서로 관직에 오른 귀족이 많아 문벌 귀족 사회가 굳어졌습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-312-03-M-3',
        question: '최충이 세운 사립 학교로 사학 12도의 대표가 된 곳은?',
        choices: [
          '향교',
          '국자감',
          '9재 학당',
          '성균관',
        ],
        correctIndex: 2,
        whyPoints:
            '9재 학당 = 최충, 사학 12도.',
        why:
            '사학이 크게 번성하자 관학인 국자감이 위축되었습니다.',
      ),
    ],
  );
}
