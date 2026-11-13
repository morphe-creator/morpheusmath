import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 112 암기.
class HistoryMemoryH1112 {
  HistoryMemoryH1112._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-112-01' => _t01,
    'HST1-112-02' => _t02,
    'HST1-112-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '연맹에 잔류 = 부여·가야',
      '마한→백제, 진한→신라, 변한→가야',
      '졸본 → 국내성 → 평양',
    ],
    examples: [
      '고국천왕 진대법, 고국원왕 전사, 소수림왕 율령',
      '제가회의는 왕권 견제',
    ],
    mustRemember: [
      '귀족 회의는 왕권을 떠받치기보다 견제하는 자리입니다.',
      '한성을 함락한 왕은 장수왕입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-112-01-M-1',
        question: '연맹 왕국 단계에 머문 채 멸망한 나라의 짝은?',
        choices: [
          '고구려와 백제',
          '부여와 가야',
          '신라와 발해',
          '옥저와 동예',
        ],
        correctIndex: 1,
        whyPoints:
            '부여·가야 = 연맹에 잔류.',
        why:
            '고구려·백제·신라는 율령과 불교로 고대 국가가 됩니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '위례 → 웅진(475) → 사비(538)',
      '고이왕 6좌평, 무령왕 22담로, 성왕 남부여',
      '나제 동맹 = 비유왕·눌지왕',
    ],
    examples: [
      '석촌동 돌무지무덤',
      '정사암 회의',
    ],
    mustRemember: [
      '한성 함락은 장수왕과 개로왕의 475년입니다.',
      '22담로에 왕족을 보낸 왕은 무령왕입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-112-02-M-1',
        question: '백제를 한강 위례에 세운 인물은?',
        choices: [
          '주몽',
          '온조',
          '박혁거세',
          '대조영',
        ],
        correctIndex: 1,
        whyPoints:
            '온조 = 위례.',
        why:
            '부여-고구려 계통이 한강 토착 세력과 만나 세운 나라입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '거서간→차차웅→이사금→마립간→왕',
      '지증 = 국호·왕호, 법흥 = 율령·불교, 진흥 = 화랑·한강',
      '금관 532, 대가야 562',
    ],
    examples: [
      '화백 = 만장일치',
      '덩이쇠 = 화폐처럼',
    ],
    mustRemember: [
      '화백 회의는 만장일치로 왕권을 견제합니다.',
      '가야는 연맹 왕국에 머물러 고대 국가가 되지 못했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-112-03-M-1',
        question: '신라가 출발한 진한의 소국은?',
        choices: [
          '목지국',
          '사로국',
          '구야국',
          '졸본',
        ],
        correctIndex: 1,
        whyPoints:
            '사로국 = 신라.',
        why:
            '목지국은 마한, 구야국은 가야의 이름입니다.',
      ),
    ],
  );
}
