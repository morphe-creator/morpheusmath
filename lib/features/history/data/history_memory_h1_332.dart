import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 332 암기.
class HistoryMemoryH1332 {
  HistoryMemoryH1332._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-332-01' => _t01,
    'HST1-332-02' => _t02,
    'HST1-332-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '배경=회사령 폐지·관세 철폐',
      '조만식·평양(1922) → 서울·전국(1923)',
      '내 살림 내 것으로 ≠ 한 사람 1원 / ≠ 국채 보상',
    ],
    examples: [
      '평양 ≠ 대구(국채 보상)',
      '사회주의 비판·물가 상승',
    ],
    mustRemember: [
      '[조심하기] 물산 장려의 시작은 평양입니다. 대구가 아닙니다.',
      '[조심하기] 구호는 내 살림 내 것으로입니다. 한 사람 1원이 아닙니다.',
      '[조심하기] 물산 장려는 자치 운동이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-332-01-M-1',
        question: '조만식 등이 평양에서 조직한 토산품 애용 단체는?',
        choices: [
          '조선 물산 장려회',
          '조선 민립 대학 기성회',
          '국채 보상 기성회',
          '신간회',
        ],
        correctIndex: 0,
        whyPoints:
            '평양 조만식.\n'
            '대구=국채 보상.',
        why:
            '국산품 애용과 일본 상품 불매를 주장한 단체입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '이상재·기성회(1923), 한 사람 1원',
      '경성제대(1924 예과)=일제 관립 ≠ 민립',
      '민립 대학 ≠ 브나로드 ≠ 물산 장려',
    ],
    examples: [
      '제2차 교육령 1922',
      '간도·하와이 모금',
    ],
    mustRemember: [
      '[조심하기] 민립 대학의 중심은 이상재입니다. 조만식이 아닙니다.',
      '[조심하기] 경성 제국 대학은 일제의 관립입니다. 민립이 아닙니다.',
      '[조심하기] 한 사람 1원은 민립 대학입니다. 물산 장려가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-332-02-M-1',
        question: '조선 민립 대학 기성회의 위원장으로 알맞은 사람은?',
        choices: [
          '이상재',
          '조만식',
          '이광수',
          '사이토 마코토',
        ],
        correctIndex: 0,
        whyPoints:
            '이상재 1923.\n'
            '조만식=물산 장려.',
        why:
            '민립 대학 설립을 위한 모금 운동을 이끈 인물입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '조선일보=문자 보급(1929) / 동아일보=브나로드(1931)',
      '브나로드=민중 속으로 ≠ 민립 대학',
      '자치·참정(이광수·최린·김성수) → 분열',
    ],
    examples: [
      '심훈 『상록수』=브나로드',
      '야학',
    ],
    mustRemember: [
      '[조심하기] 브나로드는 동아일보의 농촌 계몽입니다. 대학 설립이 아닙니다.',
      '[조심하기] 문자 보급은 조선일보입니다. 브나로드가 아닙니다.',
      '[조심하기] 자치론은 물산 장려·민립 대학 설립 운동과 성격이 다릅니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-332-03-M-1',
        question: '동아일보가 전개한 농촌 계몽 운동은?',
        choices: [
          '브나로드 운동',
          '문자 보급 운동',
          '민립 대학 설립 운동',
          '물산 장려 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '브나로드=민중 속으로.\n'
            '문자 보급=조선일보.',
        why:
            '학생과 청년이 농촌의 글로 들어갑니다.',
      ),
    ],
  );
}
