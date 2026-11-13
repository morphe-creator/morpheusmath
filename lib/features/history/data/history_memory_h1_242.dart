import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 242 암기.
class HistoryMemoryH1242 {
  HistoryMemoryH1242._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-242-01' => _t01,
    'HST1-242-02' => _t02,
    'HST1-242-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '을미의병(1895)=을미사변+단발령',
      '유인석·이소응=을미 유생',
      '해산=단발령 철회+고종 권고 → 일부 활빈당',
    ],
    examples: [
      '동학 농민군 잔여 참여',
      '유인석 ≠ 최익현(을사)',
    ],
    mustRemember: [
      '[조심하기] 을미의병의 불씨는 시해와 단발입니다. 을사늑약이 아닙니다.',
      '을미의병은 단발령 철회와 고종의 해산 권고로 해산합니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-242-01-M-1',
        question: '을미의병이 일어난 배경으로 알맞은 것은?',
        choices: [
          '명성 황후 시해와 단발령',
          '을사늑약 체결',
          '고종의 강제 퇴위와 군대 해산',
          '한일 병합',
        ],
        correctIndex: 0,
        whyPoints:
            '을미=시해·단발.\n'
            '을사=늑약.\n'
            '정미=퇴위·해산.',
        why:
            '1895년 을미사변과 단발령에 대한 반발이 을미의병의 배경이 되었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '을사의병(1905)=늑약, 민종식·최익현·신돌석',
      '쓰시마 순국=최익현 ≠ 민종식',
      '정미(1907)=퇴위+군대 해산 → 13도 창의군, 서울 진공 실패',
    ],
    examples: [
      '신돌석=평민 의병장(을사)',
      '교전 단체 인정 요구=정미',
    ],
    mustRemember: [
      '평민 출신 의병장 신돌석은 을사의병입니다.',
      '[조심하기] 13도 창의군과 서울 진공은 정미의병입니다. 을사가 아닙니다.',
      '[조심하기] 쓰시마에서 순국한 사람은 최익현입니다. 민종식이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-242-02-M-1',
        question: '을사의병이 일어난 배경으로 알맞은 것은?',
        choices: [
          '을사늑약 체결',
          '단발령 실시',
          '군대 해산',
          '남한 대토벌 작전',
        ],
        correctIndex: 0,
        whyPoints:
            '을사=늑약.\n'
            '단발=을미.\n'
            '군대 해산=정미.',
        why:
            '1905년 을사늑약으로 외교권을 빼앗긴 데 대한 반발이 을사의병의 배경이 되었습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '호남의병 → 남한 대토벌(1909) → 만주·연해주 독립군',
      '자신회=나철·오기호',
      '스티븐스=장인환·전명운(1908), 이토=안중근(1909), 이완용=이재명',
    ],
    examples: [
      '남한 대토벌 ≠ 을사의병 해산',
      '안중근 ≠ 윤봉길',
    ],
    mustRemember: [
      '남한 대토벌 작전은 1909년 호남 항전을 누른 작전입니다.',
      '안중근은 하얼빈에서 이토 히로부미를 처단했습니다.',
      '[조심하기] 이재명이 이완용을 습격했습니다. 반대가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-242-03-M-1',
        question: '서울 진공 실패 이후에도 항전을 이어 간 지역 의병은?',
        choices: [
          '호남의병',
          '을미의병',
          '활빈당',
          '신민회',
        ],
        correctIndex: 0,
        whyPoints:
            '호남=진공 이후 항전.\n'
            '남한 대토벌의 배경.',
        why:
            '전라도의 산과 마을에서 항전이 이어집니다.',
      ),
    ],
  );
}
