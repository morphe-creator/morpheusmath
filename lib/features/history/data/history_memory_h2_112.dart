import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2112 {
  HistoryMemoryH2112._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-112-01' => _iron,
    'HST2-112-02' => _bg,
    'HST2-112-03' => _es,
    _ => null,
  };

  static const _iron = ScienceMemoryPack(
    formulas: [
      '철: 농기구·무기, 청동: 제사·장신구',
      '철제 농기구 → 생산력 증가 → 인구 증가',
      '철제 무기 → 정복 → 나라의 성장',
    ],
    examples: ['무덤: 널무덤, 독무덤', '화폐: 명도전, 집: 네모난 움집·일부 지상 가옥'],
    mustRemember: [
      '철광석은 청동의 원료보다 비교적 풍부했고 철은 여러 도구에 쓰였다.',
      '비파형 동검·거친무늬 거울보다 세형 동검·잔무늬 거울이 뒤의 형식이다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-112-01-M-1',
        question: '청동기 시대 후기부터 초기 철기 시대를 대표하는 가늘고 긴 청동 칼은?',
        choices: ['비파형 동검', '주먹도끼', '반달 돌칼', '세형 동검'],
        correctIndex: 3,
        why: '세형 동검은 비파형 동검보다 뒤의 형식으로, 무기이자 지배자의 권위를 보여 주는 유물이기도 합니다.',
      ),
      SciencePredictItem(
        id: 'HST2-112-01-M-2',
        question: '철과 청동에 대한 설명으로 옳은 것은?',
        choices: [
          '철의 원료가 풍부해 농기구에도 쓰였다',
          '청동의 원료가 철보다 훨씬 흔했다',
          '철제 농기구는 아직 만들지 못했다',
          '청동 농기구가 널리 퍼져 일상을 바꿨다',
        ],
        correctIndex: 0,
        why: '철광석은 청동의 원료보다 비교적 풍부했고, 철은 농기구와 무기 등에 널리 쓰였습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-112-01-M-3',
        question: '철기 시대 무덤으로 알맞은 것은?',
        choices: ['청동기의 고인돌 무덤', '널무덤과 독무덤', '신석기의 움집 주거', '구석기의 막집 주거'],
        correctIndex: 1,
        why:
            '정답은 널무덤과 독무덤입니다. 고인돌은 청동기의 대표 무덤이고 막집은 구석기 주거입니다. '
            '움집은 신석기에 본격적으로 나타난 주거이지만 청동기와 철기에도 형태를 바꾸어 계속 사용되므로, 무덤과 구분해야 합니다.',
      ),
    ],
  );

  static const _bg = ScienceMemoryPack(
    formulas: [
      '부여: 연맹 왕국, 사출도, 영고(12월), 1책 12법, 순장',
      '고구려: 5부족, 제가회의, 동맹(10월), 서옥제',
    ],
    examples: ['부여 제가: 마가·우가·구가·저가', '고구려 5부: 소노·계루·관노·순노·절노'],
    mustRemember: ['영고(부여 12월) ≠ 동맹(고구려 10월)', '12배 배상은 부여이지 고조선 8조법이 아니다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-112-02-M-1',
        question: '부여 12월 제천 행사의 이름은?',
        choices: ['동맹', '영고', '무천', '5월제'],
        correctIndex: 1,
        whyPoints:
            '영고 = 부여 12월.\n'
            '동맹 = 고구려 10월.\n'
            '무천 = 동예 10월.',
        why:
            '부여의 제천은 12월 영고입니다. 동맹은 고구려 10월, 무천은 동예 10월, 5월제는 삼한입니다. '
            '제천 이름을 헷갈리지 않도록 합니다.',
      ),
      SciencePredictItem(
        id: 'HST2-112-02-M-2',
        question: '부여의 제가가 맡은 영역의 이름은?',
        choices: ['소도', '제가회의', '사출도', '목지국'],
        correctIndex: 2,
        whyPoints:
            '사출도 = 부여.\n'
            '소도 = 삼한.\n'
            '제가회의 = 고구려.',
        why:
            '마가·우가·구가·저가가 사출도를 맡습니다. 소도는 삼한의 신성 구역, 제가회의는 고구려에서 큰일을 정하는 회의입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-112-02-M-3',
        question: '훔친 물건의 12배를 물리는 법은?',
        choices: ['고조선의 8조법', '동예의 책화', '삼한의 소도', '부여의 1책 12법'],
        correctIndex: 3,
        whyPoints:
            '12배 = 부여 1책 12법.\n'
            '8조법의 도둑 = 노비.',
        why: '8조법의 도둑은 노비입니다. 12배는 부여입니다.',
      ),
    ],
  );

  static const _es = ScienceMemoryPack(
    formulas: ['옥저·동예: 왕 없음, 읍군·삼로, 고구려에 흡수', '삼한: 군장(신지·읍차) + 천군, 소도 = 제정 분리'],
    examples: ['옥저 민며느리제·가족 공동 무덤', '동예 족외혼·책화·무천(10월)'],
    mustRemember: ['목지국은 마한이지 변한이 아니다', '소도 ≠ 제정일치, 군장의 손이 미치지 않는다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-112-03-M-1',
        question: '삼한에서 정치와 제사가 다른 사람인 사회를 가리키는 말은?',
        choices: ['제정 분리', '제정일치', '사출도', '순장'],
        correctIndex: 0,
        whyPoints:
            '삼한 = 제정 분리(군장 + 천군, 소도).\n'
            '고조선·청동기 = 제정일치.',
        why:
            '삼한에서는 천군이 소도에서 제사하고, 군장(신지·읍차)은 정치만 합니다. '
            '고조선·청동기 군장은 제사와 정치를 한 사람이 겸했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-112-03-M-2',
        question: '동예의 10월 제천 행사 이름은?',
        choices: ['영고', '무천', '동맹', '5월제'],
        correctIndex: 1,
        whyPoints:
            '무천 = 동예 10월.\n'
            '영고 = 부여 12월.\n'
            '동맹 = 고구려 10월.',
        why: '동예의 제천은 10월 무천입니다. 고구려 동맹도 10월이지만 이름이 다릅니다. 제천 이름을 헷갈리지 않도록 합니다.',
      ),
      SciencePredictItem(
        id: 'HST2-112-03-M-3',
        question: '삼한을 대표한 마한의 소국은?',
        choices: ['사로국', '금관가야', '목지국', '졸본'],
        correctIndex: 2,
        whyPoints:
            '목지국 = 마한.\n'
            '사로국 = 진한, 신라.\n'
            '금관가야 = 변한.',
        why: '마한 목지국의 지배자가 삼한을 대표했다고 전합니다. “변한의 목지국”으로 바꾸면 틀립니다.',
      ),
    ],
  );
}
