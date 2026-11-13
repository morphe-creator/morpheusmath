import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 244 암기.
class HistoryMemoryH1244 {
  HistoryMemoryH1244._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-244-01' => _t01,
    'HST1-244-02' => _t02,
    'HST1-244-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '『삼국사기』 이사부·우산국(지증왕)',
      '안용복(숙종), 태정관 지령문(1877)=일본과 무관',
      '칙령 제41호(1900)=울도군, 석도=독도',
    ],
    examples: [
      '고려사 우산=독도, 우릉=울릉도',
      '태정관 ≠ 일본 영토 지시',
    ],
    mustRemember: [
      '[조심하기] 독도의 신라 복속 기록은 『삼국사기』입니다. 『삼국유사』가 아닙니다.',
      '태정관 지령문은 독도가 일본과 관계없다고 적습니다.',
      '칙령 제41호의 석도는 독도입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-244-01-M-1',
        question: '이사부가 우산국을 복속한 사실이 적힌 책은?',
        choices: [
          '『삼국사기』',
          '『삼국유사』',
          '『동국문헌비고』',
          '『한성순보』',
        ],
        correctIndex: 0,
        whyPoints:
            '삼국사기=이사부·지증왕.\n'
            '삼국유사가 아님.',
        why:
            '나무 사자를 실은 배의 기록이 『삼국사기』에 남습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '러일 전쟁 중(1905) 불법 편입 ≠ 청일 전쟁',
      '시마네현 고시 제40호 ≠ 칙령 제41호',
      '심흥택=울도 군수 ≠ 이범윤(간도)',
    ],
    examples: [
      '무주지 선점=거짓',
      '함경도 편입=간도',
    ],
    mustRemember: [
      '[조심하기] 독도의 불법 편입은 러일 전쟁 중입니다. 청일 전쟁이 아닙니다.',
      '[조심하기] 시마네현 고시 제40호는 일본의 불법 편입입니다. 칙령 제41호가 아닙니다.',
      '[조심하기] 심흥택은 울도 군수입니다. 간도 관리사가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-244-02-M-1',
        question: '일본이 독도를 불법 편입한 시기는?',
        choices: [
          '러일 전쟁 중',
          '청일 전쟁 중',
          '임진왜란 중',
          '6·25 전쟁 중',
        ],
        correctIndex: 0,
        whyPoints:
            '러일 전쟁 1904~1905.\n'
            '청일이 아님.',
        why:
            '독도의 불법 편입은 청일전쟁이 아니라 러일전쟁 중인 1905년에 이루어졌습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '백두산정계비(1712): 서=압록, 동=토문',
      '조선 토문=쑹화 지류, 청 토문=두만강',
      '간도 협약(1909)=을사 후, 철도·푸순 ↔ 간도를 청에',
    ],
    examples: [
      '이범윤=간도 ≠ 심흥택(독도)',
      '간도 대가 ≠ 황무지 개간권',
    ],
    mustRemember: [
      '[조심하기] 청은 토문강을 두만강이라 읽습니다. 압록강이 아닙니다.',
      '[조심하기] 간도 협약은 을사늑약 이후입니다. 한일 병합 이후가 아닙니다.',
      '일본은 철도 부설권과 푸순 탄광을 대가로 간도를 청에 넘깁니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-244-03-M-1',
        question: '1712년 조선과 청이 국경을 정하여 세운 비는?',
        choices: [
          '백두산정계비',
          '태정관 지령문',
          '대한 제국 칙령 제41호',
          '시마네현 고시 제40호',
        ],
        correctIndex: 0,
        whyPoints:
            '정계비=1712 숙종.\n'
            '서 압록, 동 토문.',
        why:
            '[조심하기] 백두산 분수령의 비입니다. 독도의 공문서가 아닙니다.',
      ),
    ],
  );
}
