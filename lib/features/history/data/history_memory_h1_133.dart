import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 133 암기.
class HistoryMemoryH1133 {
  HistoryMemoryH1133._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-133-01' => _t01,
    'HST1-133-02' => _t02,
    'HST1-133-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '문벌 = 혼인·음서·공음전, 경원 이씨 = 이자겸',
      '이자겸 1126, 묘청 1135',
      '서경 = 풍수·칭제건원, 진압 = 김부식',
    ],
    examples: [
      '십팔자위왕설, 대화궁, 대위·천개',
      '정지상 = 척준경 탄핵',
    ],
    mustRemember: [
      '[조심하기] 묘청의 난을 진압한 사람은 김부식입니다. 이자겸이 아닙니다.',
      '이자겸의 난은 1126년, 묘청의 난은 1135년입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-133-01-M-1',
        question: '여러 대에 걸쳐 고위 관직을 내고 왕실과 혼인한 특권층을 무엇이라 하는가?',
        choices: [
          '문벌 귀족',
          '호족',
          '향리',
          '삼별초',
        ],
        correctIndex: 0,
        whyPoints:
            '문벌 = 호족 관료 + 6두품 유학자.\n'
            '음서·공음전·왕실 혼인.',
        why:
            '경원 이씨 이자겸, 경주 김씨 김부식이 그 얼굴입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1170 정중부·이의방, 중방',
      '최충헌 = 봉사 10조·교정도감, 최우 = 정방·서방·삼별초',
      '망이·망소이 = 명학소, 만적 = 개경 노비',
    ],
    examples: [
      '이의방 ≠ 이의민, 중방 ≠ 정방',
      '김사미·효심 = 신라 부흥, 이연년 = 백제',
    ],
    mustRemember: [
      '정변을 일으킨 무신은 이의방입니다. 이의민은 뒤에 집권한 천민 출신입니다.',
      '[조심하기] 최충헌의 개혁안은 봉사 10조입니다. 시무 28조가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-133-02-M-1',
        question: '1170년 무신 정변을 일으킨 무신의 짝은?',
        choices: [
          '정중부와 이의방',
          '정중부와 이의민',
          '최충헌과 최우',
          '묘청과 정지상',
        ],
        correctIndex: 0,
        whyPoints:
            '정변 = 정중부·이의방.\n'
            '이의민 = 뒤에 집권한 천민 출신.',
        why:
            '보현원에서 문신을 죽이고 의종을 내쫓습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '강동성 = 거란 격퇴, 1231 박서 귀주성, 1232 강화도',
      '김윤후 = 처인성 살리타, 초조 소실 · 팔만 = 강화도',
      '개경 환도 후 삼별초: 강화 → 진도 → 제주, 배중손',
    ],
    examples: [
      '다루가치 = 몽골의 감시',
      '충주성 = 노비·천민',
    ],
    mustRemember: [
      '개경 환도가 먼저입니다. 삼별초 항쟁은 환도를 거부한 뒤의 일입니다.',
      '1231년 귀주성은 박서입니다. 강감찬의 귀주 대첩과 해가 다릅니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-133-03-M-1',
        question: '고려-몽골 연합이 강동성에서 격파한 세력은?',
        choices: [
          '거란',
          '여진',
          '송',
          '왜',
        ],
        correctIndex: 0,
        whyPoints:
            '강동성 = 거란 격퇴.\n'
            '강동 6주 = 서희의 땅.',
        why:
            '거란의 남은 무리를 추격하다 만난 첫 외교의 자리입니다.',
      ),
    ],
  );
}
