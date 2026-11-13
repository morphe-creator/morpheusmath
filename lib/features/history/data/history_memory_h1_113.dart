import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 113 암기.
class HistoryMemoryH1113 {
  HistoryMemoryH1113._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-113-01' => _t01,
    'HST1-113-02' => _t02,
    'HST1-113-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '살수 612, 안시성 645, 나당 동맹 648',
      '642 고구려 청병 실패, 643 당 거절, 648 입당',
      '천리장성 = 영류왕 명, 연개소문 감독·정변',
    ],
    examples: [
      '요서 선제 공격 = 영양왕, 수 문제',
      '천리장성 = 영류왕 명, 연개소문 감독',
    ],
    mustRemember: [
      '당 태종은 안시성을 함락하지 못했습니다.',
      '나당 동맹은 648년입니다. 안시성(645) 실패 뒤에 김춘추가 당에 들어가 맺습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-113-01-M-1',
        question: '수 양제의 별동대를 살수에서 무찌른 인물은?',
        choices: [
          '양만춘',
          '을지문덕',
          '계백',
          '김유신',
        ],
        correctIndex: 1,
        whyPoints:
            '살수 = 을지문덕.',
        why:
            '평양을 노린 30만 별동이 유도 작전에 말려 살수에서 무너집니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '660 백제, 668 고구려, 676 나당 전쟁 종료',
      '주류성 = 복신·도침, 임존성 = 흑치상지',
      '통일 = 문무왕 (무열왕은 기틀)',
    ],
    examples: [
      '황산벌 계백, 백강 왜',
      '웅진 도독부·안동 도호부',
    ],
    mustRemember: [
      '삼국 통일을 이룬 왕은 문무왕입니다. 무열왕은 그 문을 연 왕입니다.',
      '주류성과 임존성은 백제 부흥의 서로 다른 성입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-113-02-M-1',
        question: '계백이 신라군을 막다 패한 전투는?',
        choices: [
          '살수 대첩',
          '황산벌',
          '안시성',
          '매소성',
        ],
        correctIndex: 1,
        whyPoints:
            '황산벌 = 계백.',
        why:
            '이 패배 뒤 사비가 떨어지고 백제가 멸망합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '신문왕 = 김흠돌 진압, 녹읍→관료전, 국학',
      '9주 5소경, 한주 2정, 상수리',
      '698 진국, 713 발해, 정당성·대내상, 중정대=감찰, 926 거란',
    ],
    examples: [
      '시중 ↑ 상대등 ↓',
      '정혜공주묘 모줄임 천장',
    ],
    mustRemember: [
      '통일 신라가 지방 세력의 자제를 왕경에 살게 한 제도는 상수리입니다.',
      '발해 지배층은 고구려계입니다. 감찰은 중정대, 국정 총괄은 정당성의 대내상입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-113-03-M-1',
        question: '김흠돌의 난을 진압하고 녹읍을 폐지한 왕은?',
        choices: [
          '문무왕',
          '신문왕',
          '무열왕',
          '선왕',
        ],
        correctIndex: 1,
        whyPoints:
            '신문왕 = 진골 숙청·관료전.',
        why:
            '국학을 두고 왕에게 충성할 인재를 기릅니다.',
      ),
    ],
  );
}
