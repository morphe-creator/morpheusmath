import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 343 암기.
class HistoryMemoryH1343 {
  HistoryMemoryH1343._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-343-01' => _t01,
    'HST1-343-02' => _t02,
    'HST1-343-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '편수회=식민 사관 정리',
      '타율성·정체성·당파성',
      '박은식=국혼·통사 / 신채호=상고사 / 백남운=사회경제사 / 진단=1934',
    ],
    examples: [
      '정체성론 ≠ 당파성론',
      '『독사신론』(개화기) ≠ 『조선상고사』',
      '조선혁명선언=신채호 ≠ 진단학회',
    ],
    mustRemember: [
      '정체성론은 스스로 근대화할 수 없다는 주장입니다.',
      '[조심하기] 『조선상고사』는 신채호입니다. 『독사신론』이 아닙니다.',
      '[조심하기] 『조선사회경제사』는 백남운입니다. 박은식이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-343-01-M-1',
        question: '일제가 한국사를 왜곡 정리하려고 둔 기구는?',
        choices: [
          '조선사 편수회',
          '진단학회',
          '조선어 학회',
          '조선 교육회',
        ],
        correctIndex: 0,
        whyPoints:
            '편수회=식민 사관.\n'
            '진단학회=문헌과 유물에 근거한 실증 연구.',
        why:
            '총독부의 역사 작업실이 왜곡을 정리합니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '연구회 1921 창립 / 가갸날 1926·『한글』1927',
      '학회 1931=맞춤법 1933·큰사전',
      '학회 사건=1942',
    ],
    examples: [
      '가갸날 ≠ 학회',
      '문자 보급(앞 장) ≠ 맞춤법 통일',
      '국문 연구소(1907) ≠ 통일안(1933)',
    ],
    mustRemember: [
      '[조심하기] 가갸날과 『한글』은 조선어 연구회입니다. 학회가 아닙니다.',
      '한글 맞춤법 통일안은 1933년 조선어 학회입니다.',
      '조선어 학회 사건은 1942년입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-343-02-M-1',
        question: '가갸날을 정하고 기관지 『한글』을 낸 단체는?',
        choices: [
          '조선어 연구회',
          '조선어 학회',
          '진단학회',
          '국문 연구소',
        ],
        correctIndex: 0,
        whyPoints:
            '가갸날 1926·『한글』1927=연구회.\n'
            '학회=맞춤법 1933.',
        why:
            '학회 설립 이전부터 이어진 국어 연구의 기반입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '나운규 『아리랑』 1926',
      '1910 계몽 / 1920 낭만·카프 / 1930 저항(이육사·윤동주)',
      '안익태 1936 / 폐간 1940',
    ],
    examples: [
      '이육사 ≠ 1910년대',
      '한용운=사찰령 ≠ 박중빈=원불교',
      '중광단·민립=앞 장',
    ],
    mustRemember: [
      '『아리랑』은 나운규가 1926년에 발표한 영화입니다.',
      '이육사와 윤동주의 저항 문학은 1930년대입니다.',
      '조선일보와 동아일보는 1940년에 폐간됩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-343-03-M-1',
        question: '1926년 민족의 울분을 담은 영화 『아리랑』을 만든 사람은?',
        choices: [
          '나운규',
          '안익태',
          '이육사',
          '윤심덕',
        ],
        correctIndex: 0,
        whyPoints:
            '나운규=영화.\n'
            '안익태=애국가.',
        why:
            '[조심하기] 스크린의 아리랑이지 가곡의 악보가 아닙니다.',
      ),
    ],
  );
}
