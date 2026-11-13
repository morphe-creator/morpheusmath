import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 441 암기.
class HistoryMemoryH1441 {
  HistoryMemoryH1441._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-441-01' => _t01,
    'HST1-441-02' => _t02,
    'HST1-441-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '발췌 1952=직선제 / 부산 정치 파동',
      '사사오입 1954=중임 제한 철폐 (135/136)',
      '조봉암·진보당 / 경향신문 폐간',
    ],
    examples: [
      '2대 총선=비판 후보 대거 ≠ 협조 대거',
      '발췌 ≠ 사사오입',
      '내각제=4·19 뒤',
    ],
    mustRemember: [
      '[조심하기] 발췌 개헌은 직선제입니다. 사사오입이 아닙니다.',
      '사사오입은 한 표가 모자란 개헌입니다.',
      '2대 총선에서 이승만 지지 세력은 다수가 되지 못했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-441-01-M-1',
        question: '6·25 전쟁 중 대통령 직선제로 바꾼 개헌은?',
        choices: [
          '발췌 개헌',
          '사사오입 개헌',
          '유신 헌법',
          '3선 개헌',
        ],
        correctIndex: 0,
        whyPoints:
            '발췌 1952 직선.\n'
            '사사오입=중임.',
        why:
            '계엄 아래 기립 표결로 통과된 개헌입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '삼백=제분·제당·면방직 / 원조 원료',
      '원조 감소·정경 유착 → 민심',
      '3·15=자유당·이기붕 ≠ 민주당',
    ],
    examples: [
      '5개년=다음 장',
      '중화학 ≠ 삼백',
      '4할 사전 투표·공개 투표',
    ],
    mustRemember: [
      '삼백 산업은 제분·제당·면방직입니다.',
      '[조심하기] 3·15 부정 선거는 자유당의 일입니다. 민주당이 아닙니다.',
      '이기붕을 부통령에 앉히려 한 부정입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-441-02-M-1',
        question: '미국 원조로 발달한 제분·제당·면방직을 무엇이라 하는가?',
        choices: [
          '삼백 산업',
          '중화학 공업',
          '남면북양',
          '새마을 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '삼백=하얀 세 가지.\n'
            '중화학=1970년대.',
        why:
            '원조 원료가 만든 전후 공장의 이름입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '김주열 4. 11. → 4·19 → 교수단 4. 25. → 하야 4. 26.',
      '허정=과도 / 윤보선=대통령 / 장면=총리',
      '시민 혁명 ≠ 5·16 쿠데타',
    ],
    examples: [
      '경무대 진출',
      '구파 윤보선 · 신파 장면',
      '5·16=다음 장',
    ],
    mustRemember: [
      '4·19는 학생과 시민이 독재를 무너뜨린 첫 혁명입니다.',
      '국무총리는 장면입니다. 허정은 과도 내각입니다.',
      '[조심하기] 대통령은 윤보선입니다. 장면이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-441-03-M-1',
        question: '마산 앞바다에서 시신이 발견되어 분노를 부른 학생은?',
        choices: [
          '김주열',
          '박종철',
          '전태일',
          '유관순',
        ],
        correctIndex: 0,
        whyPoints:
            '김주열 4. 11.\n'
            '최루탄.',
        why:
            '김주열의 시신 발견은 부정 선거 규탄 시위를 전국으로 확산시킨 계기였습니다.',
      ),
    ],
  );
}
