import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 243 암기.
class HistoryMemoryH1243 {
  HistoryMemoryH1243._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-243-01' => _t01,
    'HST1-243-02' => _t02,
    'HST1-243-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '애국 계몽=독립 협회 계승 지식인',
      '사회 진화론 → 교육·언론·산업 실력 양성',
      '의의=국민 국가 그림 / 한계=의병 비판',
    ],
    examples: [
      '사회 진화론을 받아들임 ≠ 비판',
      '의병=무장 계승, 계몽=실력 양성',
    ],
    mustRemember: [
      '애국 계몽은 사회 진화론을 바탕으로 실력 양성을 말합니다.',
      '애국 계몽은 의병 투쟁을 비판하는 한계가 있습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-243-01-M-1',
        question: '애국 계몽 운동을 이끈 세력으로 알맞은 것은?',
        choices: [
          '독립 협회 활동을 계승한 지식인',
          '위정척사 유생',
          '해산 군인',
          '일진회',
        ],
        correctIndex: 0,
        whyPoints:
            '독립 협회 계승.\n'
            '지식인 중심.',
        why:
            '독립협회의 자주·민권·계몽 사상이 학교와 신문을 통한 애국 계몽 운동으로 이어졌습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '보안회(1904)=황무지 개간권 철회',
      '헌정 연구회(1905)=입헌 군주·의회, 독립 협회 계승',
      '대한 자강회(1906)=교육·산업, 해산=고종 퇴위 반대',
    ],
    examples: [
      '황무지 ≠ 광산',
      '자강회 해산 ≠ 을사늑약 반대',
    ],
    mustRemember: [
      '[조심하기] 보안회는 황무지 개간권 요구를 철회시켰습니다. 광산이 아닙니다.',
      '[조심하기] 대한 자강회는 고종 강제 퇴위 반대로 해산합니다. 을사늑약 반대가 아닙니다.',
      '[조심하기] 헌정 연구회는 입헌 군주제입니다. 공화정이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-243-02-M-1',
        question: '러일 전쟁 중 일본의 황무지 개간권 요구를 철회시킨 단체는?',
        choices: [
          '보안회',
          '신민회',
          '대한 자강회',
          '독립 협회',
        ],
        correctIndex: 0,
        whyPoints:
            '보안회=1904 종로.\n'
            '황무지 ≠ 광산.',
        why:
            '보안회는 종로에서 집회와 상소를 전개하여 일본의 황무지 개간권 요구를 철회시켰습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '신민회(1907)=비밀 결사, 공화정',
      '대성=평양, 오산=정주 / 삼원보·신흥 강습소=만주',
      '해산=105인 사건(1911) ≠ 고종 퇴위 반대',
    ],
    examples: [
      '공화정 ≠ 입헌 군주(헌정·자강회)',
      '신흥 강습소 ≠ 국내',
    ],
    mustRemember: [
      '[조심하기] 신민회는 공화정을 지향합니다. 입헌 군주제가 아닙니다.',
      '[조심하기] 신민회는 105인 사건으로 해산합니다. 고종 퇴위 반대가 아닙니다.',
      '[조심하기] 신흥 강습소는 만주에 있습니다. 국내가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-243-03-M-1',
        question: '안창호·양기탁·신채호가 결성한 항일 비밀 결사는?',
        choices: [
          '신민회',
          '대한 자강회',
          '보안회',
          '헌정 연구회',
        ],
        correctIndex: 0,
        whyPoints:
            '신민회=비밀.\n'
            '자강회=공개·월보.',
        why:
            '신민회는 안창호·양기탁 등이 1907년에 조직한 비밀 결사로, 국권 회복과 민족의 실력 양성을 위해 활동했습니다.',
      ),
    ],
  );
}
