import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 451 암기.
class HistoryMemoryH1451 {
  HistoryMemoryH1451._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-451-01' => _t01,
    'HST1-451-02' => _t02,
    'HST1-451-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1·2차 1962~71=경공업 수출',
      '경부 고속 국도 1970 / 한일·베트남 자금',
      '8·3 조치 1972=사채 동결',
    ],
    examples: [
      '경공업 ≠ 중화학',
      '5개년 경공업 ≠ 삼백',
      '경부 ≠ 호남',
    ],
    mustRemember: [
      '제1·2차 5개년은 노동 집약 경공업과 수출 주도입니다.',
      '경부 고속 국도는 1970년에 열렸습니다.',
      '장면 정부의 계획을 국가 주도로 보완해 밀었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-451-01-M-1',
        question: '제1·2차 경제 개발 5개년 계획의 중심으로 알맞은 것은?',
        choices: [
          '노동 집약 경공업과 수출 주도',
          '중화학 공업과 포항 제철',
          '첨단 반도체',
          '삼백 산업의 원조 소비재',
        ],
        correctIndex: 0,
        whyPoints:
            '1962~71 경공업.\n'
            '중화학=3·4차.',
        why:
            '가발·신발·합판·섬유가 바다 밖으로 나간 십 년입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '3·4차 1972~81=중화학 / 포항·울산·거제',
      '1977 수출 100억 / 한강의 기적=1960~70년대',
      '1차 석유=오일머니 / 2차=재정 악화',
    ],
    examples: [
      '중화학 ≠ 첨단만',
      '포항 ≠ 광양',
      '한강의 기적 ≠ 3저',
    ],
    mustRemember: [
      '제3·4차 5개년은 중화학 공업 육성입니다.',
      '한강의 기적은 1960~70년대 고도 성장입니다.',
      '제1차 석유 파동은 중동 건설로, 제2차는 재정 악화로 이어집니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-451-02-M-1',
        question: '제3·4차 경제 개발 5개년 계획의 중심으로 알맞은 것은?',
        choices: [
          '철강·조선·화학 등 중화학 공업',
          '가발·신발 등 경공업',
          '삼백 산업',
          '금 모으기 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '1972~81 중화학.\n'
            '경공업=1·2차.',
        why:
            '여섯 전략 업종이 집중 육성된 십 년입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '1980 초 마이너스 → 안정화 → 3저',
      '3저=저유가·저금리·저달러 / 수출 300억',
      '저임금·저곡가 / 재벌·정경 유착',
    ],
    examples: [
      '3저 ≠ 한강의 기적',
      '개방 압력 ≠ IMF',
      '정경 유착=대기업 ≠ 중소 독자',
    ],
    mustRemember: [
      '3저는 저유가·저금리·저달러입니다.',
      '전두환 정부는 국가 주도를 부분적으로 풀어 민간 자율을 허용했습니다.',
      '저임금·저곡가 정책이 노동자와 농민의 짐을 키웠습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-451-03-M-1',
        question: '1980년대 중반 경제 회복의 계기가 된 호황은?',
        choices: [
          '3저 호황',
          '한강의 기적',
          '제1차 석유 파동',
          '산미 증식 계획',
        ],
        correctIndex: 0,
        whyPoints:
            '3저=저유가·저금리·저달러.\n'
            '한강=1970년대.',
        why:
            '기름값·이자·달러가 함께 낮아진 호황입니다.',
      ),
    ],
  );
}
