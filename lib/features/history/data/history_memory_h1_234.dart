import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 234 암기.
class HistoryMemoryH1234 {
  HistoryMemoryH1234._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-234-01' => _t01,
    'HST1-234-02' => _t02,
    'HST1-234-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '환궁=경운궁 ≠ 경복궁',
      '1897 대한 제국, 연호 광무 ≠ 건양',
      '환구단에서 황제 즉위',
    ],
    examples: [
      '러·일 세력 균형 → 환궁',
      '홍범 14조=갑오, 환구단=대한 제국',
    ],
    mustRemember: [
      '[조심하기] 환궁은 경운궁입니다. 경복궁이 아닙니다.',
      '[조심하기] 대한 제국의 연호는 광무입니다. 건양이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-234-01-M-1',
        question: '고종이 러시아 공사관에서 돌아온 궁은?',
        choices: [
          '경운궁',
          '경복궁',
          '창덕궁',
          '강화 행궁',
        ],
        correctIndex: 0,
        whyPoints:
            '환궁=경운궁.\n'
            '경복궁이 아님.',
        why:
            '1897년 고종은 러시아 공사관을 떠나 경운궁으로 환궁했습니다. 경복궁으로 돌아온 것이 아닙니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '대한국 국제(1899)=전제 군주 ≠ 입헌',
      '원수부=군통수, 경위원=황실 경찰',
      '시위대=서울, 진위대=지방, 구본신참',
    ],
    examples: [
      '국민 권리 조항 없음',
      '전환국 백동화 ≠ 박문국',
    ],
    mustRemember: [
      '[조심하기] 대한국 국제는 전제 군주입니다. 입헌 군주가 아닙니다.',
      '[조심하기] 원수부가 군대를 통솔합니다. 경위원이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-234-02-M-1',
        question: '대한국 국제가 밝힌 정치 체제로 옳은 것은?',
        choices: [
          '전제 군주제',
          '입헌 군주제',
          '공화정',
          '세도 정치',
        ],
        correctIndex: 0,
        whyPoints:
            '황제 무한 국권.\n'
            '입헌=독립 협회 지향.',
        why:
            '주권이 황제에게 있음을 분명히 합니다. 헌의 6조의 입헌과 결이 다릅니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '양전 → 지계, 외국인 토지 소유 금지',
      '공장·회사·실업 학교·유학생, 전화·전차',
      '의의=토지·상공업, 한계=황제권만·민권·국방',
    ],
    examples: [
      '지계 ≠ 독립신문',
      '민권 보장에 힘쓴 것이 아님',
    ],
    mustRemember: [
      '지계는 토지 소유 문서입니다.',
      '[조심하기] 광무는 민권 보장에 소홀했습니다. 힘을 쓴 것이 아닙니다.',
      '국방력 강화는 미흡했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-234-03-M-1',
        question: '지계에 대한 설명으로 옳은 것은?',
        choices: [
          '양전 뒤 발급한 토지 소유 증명 문서이다',
          '독립 협회의 기관지이다',
          '황실 경찰 기구이다',
          '을미의 연호이다',
        ],
        correctIndex: 0,
        whyPoints:
            '양전→지계.\n'
            '외국인 소유 금지.',
        why:
            '지계는 양전 이후 발급한 토지 소유권 증명 문서입니다. 독립신문과는 목적과 기관이 다릅니다.',
      ),
    ],
  );
}
