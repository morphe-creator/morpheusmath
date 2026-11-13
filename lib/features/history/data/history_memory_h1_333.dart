import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 333 암기.
class HistoryMemoryH1333 {
  HistoryMemoryH1333._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-333-01' => _t01,
    'HST1-333-02' => _t02,
    'HST1-333-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '조선 공산당(1925) → 정우회 선언(1926. 11)',
      '6·10(1926)=순종 ≠ 고종(3·1)',
      '국공 합작·민흥회 → 신간회(1927)',
    ],
    examples: [
      '정우회=1926 ≠ 신간회 창립 해',
      '자치론 ≠ 유일당',
    ],
    mustRemember: [
      '[조심하기] 정우회 선언은 1926년입니다. 신간회 창립의 해가 아닙니다.',
      '[조심하기] 6·10의 계기는 순종입니다. 고종이 아닙니다.',
      '[조심하기] 유일당은 자치 운동의 연대가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-333-01-M-1',
        question: '사회주의 세력이 비타협 민족주의와 제휴하자고 한 선언은?',
        choices: [
          '정우회 선언',
          '기미 독립 선언',
          '조선 혁명 선언',
          '2·8 독립 선언',
        ],
        correctIndex: 0,
        whyPoints:
            '정우회 1926. 11.\n'
            '신간회 창립의 기폭제.',
        why:
            '비타협 민족주의와 공동 투쟁을 추진한 방향 전환입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '신간회(1927)=비타협 민족주의 + 사회주의',
      '강령=각성·단결·기회주의 부인(자치론 배격)',
      '140여 지회, 근우회 연계',
    ],
    examples: [
      '이상재 회장',
      '원산 총파업 지원',
    ],
    mustRemember: [
      '[조심하기] 신간회는 비타협과 사회주의의 연대입니다. 자치론의 단체가 아닙니다.',
      '기회주의 부인은 자치론 배격입니다.',
      '근우회는 신간회와 연계한 여성 단체입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-333-02-M-1',
        question: '1927년 비타협 민족주의와 사회주의가 결성한 단체는?',
        choices: [
          '신간회',
          '신민회',
          '독립 협회',
          '한인 애국단',
        ],
        correctIndex: 0,
        whyPoints:
            '신간회=좌우 협동.\n'
            '신민회=대한 제국 말.',
        why:
            '국내 최대 항일 민족 운동 단체의 이름입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '광주 학생(1929)=통학 열차, 3·1 이후 국내 최대',
      '신간회 조사단·민중 대회=광주 ≠ 6·10',
      '해소(1931)=사회주의 주도, 코민테른·온건화·탄압',
    ],
    examples: [
      '6·10=순종 1926',
      '해소 ≠ 창립 해',
    ],
    mustRemember: [
      '[조심하기] 3·1 이후 국내 최대는 광주 학생 항일 운동입니다. 6·10이 아닙니다.',
      '[조심하기] 신간회의 조사단은 광주입니다. 6·10이 아닙니다.',
      '신간회 해소는 1931년입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-333-03-M-1',
        question: '3·1 운동 이후 국내에서 가장 큰 규모의 민족 운동은?',
        choices: [
          '광주 학생 항일 운동',
          '6·10 만세 운동',
          '브나로드 운동',
          '물산 장려 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '광주 1929.\n'
            '6·10=밑거름, 규모는 광주.',
        why:
            '통학 열차의 차별이 전국의 학교로 번집니다.',
      ),
    ],
  );
}
