import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2221 {
  HistoryMemoryH2221._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
        'HST2-221-01' => _royal,
        'HST2-221-02' => _gov,
        'HST2-221-03' => _bh,
        _ => null,
      };

  static const _royal = ScienceMemoryPack(
    formulas: [
      '무열=최초 진골, 문무=통일, 신문=전제',
      '녹읍 폐지·관료전, 국학, 6두품 성장',
    ],
    examples: [
      '김흠돌의 난 → 진골 숙청',
      '문무왕, 백제·고구려인 관직 수여',
    ],
    mustRemember: [
      '무열왕은 진골이지 성골이 아니다',
      '녹읍=세금+노동력, 관료전=세금만',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-221-01-M-1',
        question: '최초 진골 출신 왕은?',
        choices: ['법흥왕', '진흥왕', '문무왕', '무열왕'],
        correctIndex: 3,
        whyPoints:
            '무열왕 = 최초 진골.\n'
            '성골이 아닙니다.',
        why:
            '그전까지 신라 왕은 성골이었는데, 진골인 김춘추가 처음으로 왕위에 올라 무열왕이 되었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-221-01-M-2',
        question: '김흠돌의 난을 진압하고 국학을 세우며 녹읍을 폐지한 왕은?',
        choices: [
          '경덕왕',
          '문무왕',
          '신문왕',
          '성덕왕',
        ],
        correctIndex: 2,
        whyPoints:
            '신문왕 = 김흠돌의 난 진압·관료전·녹읍 폐지·국학.',
        why:
            '진골 귀족 세력을 누르고 왕권을 크게 강화했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-221-01-M-3',
        question: '신문왕이 관리에게 녹읍 대신 지급한 땅은?',
        choices: [
          '관료전',
          '식읍',
          '과전',
          '정전',
        ],
        correctIndex: 0,
        whyPoints:
            '관료전 지급, 녹읍 폐지(689).',
        why:
            '관료전은 세금만 거둘 수 있어 귀족의 경제 기반을 약하게 했습니다.',
      ),
    ],
  );

  static const _gov = ScienceMemoryPack(
    formulas: [
      '집사부·시중 강화, 상대등 약화',
      '9주 5소경, 9서당 10정',
    ],
    examples: [
      '한주는 2정, 성덕왕 정전, 경덕왕 녹읍 부활',
      '5소경: 금성 치우침 보완',
    ],
    mustRemember: [
      '상대등 강화가 아니라 시중 강화이다',
      '9서당=중앙(다민족), 10정=지방',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-221-02-M-1',
        question: '통일 신라 중앙군의 이름은?',
        choices: ['10정', '9서당', '10위', '담로'],
        correctIndex: 1,
        whyPoints:
            '9서당 = 신라 중앙군.\n'
            '10위 = 발해 중앙군.',
        why:
            '통일 신라는 중앙군 9서당에 신라인뿐 아니라 고구려·백제·말갈 사람까지 넣어 민족을 하나로 묶으려 했습니다. 10위는 발해의 중앙군입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-221-02-M-2',
        question: '통일 신라가 지방을 나누고 수도의 치우침을 보완하려고 둔 행정 구역은?',
        choices: [
          '9주 5소경',
          '5경 15부',
          '5도 양계',
          '8도',
        ],
        correctIndex: 0,
        whyPoints:
            '통일 신라 = 9주 5소경.',
        why:
            '5소경은 경주가 동남쪽에 치우친 것을 보완하는 역할을 했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-221-02-M-3',
        question: '통일 신라에서 지방 세력을 수도에 머물게 해 견제한 제도는?',
        choices: [
          '호패법',
          '사심관 제도',
          '상수리 제도',
          '기인 제도',
        ],
        correctIndex: 2,
        whyPoints:
            '상수리 제도 = 지방 세력 견제(통일 신라).',
        why:
            '고려의 기인 제도는 이 제도를 이어받은 것입니다.',
      ),
    ],
  );

  static const _bh = ScienceMemoryPack(
    formulas: [
      '무왕 산둥, 문왕 상경, 선왕 해동성국',
      '3성(정당성 중심) 6부, 5경 15부 62주',
    ],
    examples: [
      '6부 이름=충·인·의·지·예·신',
      '중앙군 10위, 촌락은 토착 세력',
    ],
    mustRemember: [
      '산둥 공격은 무왕, 당 문물은 문왕이다',
      '해동성국은 선왕 때의 칭호이다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-221-03-M-1',
        question: '해동성국이라 불릴 만큼 발해가 전성기를 누린 왕은?',
        choices: ['선왕', '무왕', '문왕', '대조영'],
        correctIndex: 0,
        whyPoints:
            '선왕 = 해동성국, 전성기.\n'
            '무왕 = 산둥, 문왕 = 문물.',
        why:
            '선왕 때 발해는 영토를 크게 넓혀 해동성국이라 불렸습니다. 무왕은 산둥을 공격한 왕, 문왕은 제도를 정비한 왕입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-221-03-M-2',
        question: '발해가 당의 제도를 받아들이면서도 독자성을 지킨 모습으로 알맞은 것은?',
        choices: [
          '당의 연호만 사용했다',
          '신라의 9주 5소경을 따랐다',
          '당에 모든 관리를 보냈다',
          '독자적인 연호를 사용했다',
        ],
        correctIndex: 3,
        whyPoints:
            '발해 = 독자 연호 사용(인안, 대흥 등).',
        why:
            '발해는 당의 3성 6부를 받아들이면서도 스스로 연호를 써서 자주성을 드러냈습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-221-03-M-3',
        question: '발해 문왕 때의 일로 알맞은 것은?',
        choices: [
          '당의 산둥 지방을 공격했다',
          '상경으로 천도하고 당과 친선 관계를 맺었다',
          '거란의 침입을 막다가 수도를 잃고 멸망했다',
          '동모산에서 나라를 세웠다',
        ],
        correctIndex: 1,
        whyPoints:
            '문왕 = 당과 친선, 상경 천도.',
        why:
            '산둥 공격은 무왕, 해동성국은 선왕 때입니다.',
      ),
    ],
  );
}
