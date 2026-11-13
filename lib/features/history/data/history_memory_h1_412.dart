import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 412 암기.
class HistoryMemoryH1412 {
  HistoryMemoryH1412._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-412-01' => _t01,
    'HST1-412-02' => _t02,
    'HST1-412-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '모스크바 1945. 12. 참석=미·영·소',
      '결정=임시 정부 + 공위 + 신탁(미·영·중·소, 최장 5년)',
      '우익=계속 반탁 / 좌익=반대→지지',
    ],
    examples: [
      '참석 3국 ≠ 신탁 4개국',
      '신탁 ≠ 위임 통치 청원',
    ],
    mustRemember: [
      '모스크바에 앉은 나라는 미·영·소입니다.',
      '입장을 바꿔 회의 결정을 지지한 쪽은 좌익입니다.',
      '모스크바는 임시 정부와 신탁을 함께 정했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-412-01-M-1',
        question: '1945년 12월 전후 처리를 논한 회의는?',
        choices: [
          '모스크바 3국 외상 회의',
          '카이로 회담',
          '얄타 회담',
          '포츠담 회담',
        ],
        correctIndex: 0,
        whyPoints:
            '모스크바=신탁·임시 정부.\n'
            '카이로=최초 독립 약속.',
        why:
            '미·영·소 외무 장관이 모인 탁자입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1차 공위 1946. 3. 소련=찬성만 / 미국=모두',
      '정읍 1946. 6. =이승만 단독',
      '좌우 합작=여운형·김규식 (1차 결렬+정읍 뒤)',
    ],
    examples: [
      '정읍 ≠ 김구',
      '합작 불참=김구·이승만·공산당',
      '2차 결렬→유엔',
    ],
    mustRemember: [
      '찬성 단체만 앉히자는 쪽은 소련입니다.',
      '정읍 발언은 이승만의 단독 정부 주장입니다.',
      '좌우 합작은 여운형과 김규식입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-412-02-M-1',
        question: '미·소 공동 위원회에서 모스크바 찬성 단체만 참여시키자고 한 쪽은?',
        choices: [
          '소련',
          '미국',
          '일본',
          '국제 연맹',
        ],
        correctIndex: 0,
        whyPoints:
            '소련=찬성만.\n'
            '미국=모든 단체.',
        why:
            '누구와 상의하느냐가 회의를 멈춥니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '유엔 총회=인구 비례 남북 총선거 → 소총회=가능 지역',
      '남북 협상 1948. 4. 평양=김구·김규식',
      '제주 4·3=단독 선거 반대·통일 정부',
    ],
    examples: [
      '협상 장소=평양 ≠ 서울',
      '4·3 ≠ 단독 정부 주장',
      '여순=출동 거부 (정부 수립 직후)',
    ],
    mustRemember: [
      '[조심하기] 유엔 총회는 남북 총선거를 결의했습니다. 처음부터 남한만이 아닙니다.',
      '[조심하기] 남북 협상은 평양입니다. 서울이 아닙니다.',
      '제주 4·3의 구호는 통일 정부입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-412-03-M-1',
        question: '유엔 총회가 한국에 대해 처음 결의한 선거 방식은?',
        choices: [
          '인구 비례에 의한 남북한 총선거',
          '처음부터 남한만의 선거',
          '황제 즉위식',
          '과거제',
        ],
        correctIndex: 0,
        whyPoints:
            '총회=남북 함께.\n'
            '소총회=가능 지역.',
        why:
            '처음에는 남북 총선거를 추진하려 한 유엔 결의입니다.',
      ),
    ],
  );
}
