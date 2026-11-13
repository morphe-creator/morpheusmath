import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 222 암기.
class HistoryMemoryH1222 {
  HistoryMemoryH1222._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-222-01' => _t01,
    'HST1-222-02' => _t02,
    'HST1-222-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '통리기무아문 + 12사, 5군영 → 2영 + 별기군',
      '일본=수신사·조사 시찰단, 청=영선사(기기창), 미국=보빙사',
      '별기군 ≠ 별무반',
    ],
    examples: [
      '개국 통상론 = 박규수·오경석·유홍기',
      '1차 수신사 김기수, 2차 김홍집',
    ],
    mustRemember: [
      '[조심하기] 개화의 총괄은 통리기무아문입니다. 의정부가 아닙니다.',
      '[조심하기] 신식 군대는 별기군입니다. 별무반이 아닙니다.',
      '영선사는 청, 보빙사는 미국, 수신사는 일본입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-222-01-M-1',
        question: '개국 통상론을 주장한 사람으로 알맞은 것은?',
        choices: [
          '박규수·오경석·유홍기',
          '이항로·기정진',
          '최익현',
          '이만손',
        ],
        correctIndex: 0,
        whyPoints:
            '개국 통상론=통상·문물 수용으로 부국강병\n'
            '위정척사=성리학적 질서와 전통 수호',
        why:
            '박규수·오경석·유홍기 등의 활동이 개화사상 형성에 영향을 주었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1860s 이항로·기정진=척화주전론',
      '1870s 최익현=왜양일체론',
      '1880s 이만손=영남 만인소(조선책략)',
    ],
    examples: [
      '위정척사 = 유생, 성리학 수호',
      '의병으로 계승, 양반 질서 고수',
    ],
    mustRemember: [
      '1860년대는 척화주전론, 1870년대는 왜양일체론입니다.',
      '[조심하기] 영남 만인소는 이만손과 『조선책략』입니다. 최익현이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-222-02-M-1',
        question: '위정척사 운동의 성격으로 옳은 것은?',
        choices: [
          '양반 유생이 성리학적 질서를 지키고 서양 문물을 거부한 운동이다',
          '개국 통상론을 지지한 운동이다',
          '별기군을 창설한 운동이다',
          '기기창을 세운 운동이다',
        ],
        correctIndex: 0,
        whyPoints:
            '위정=바른 것.\n'
            '척사=그른 것.\n'
            '유생 중심.',
        why:
            '위정척사는 성리학적 질서와 전통을 지키고 외세와 서양 문물에 반대한 운동입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '임오(1882)=구식 군인, 진압=청, 대원군 납치',
      '제물포=일본 배상·경비병',
      '조청 상민 수륙 무역 장정=청 내정·경제 간섭',
    ],
    examples: [
      '급료 쌀에 겨와 모래, 별기군 차별',
      '톈진 조약 ≠ 임오 (갑신)',
    ],
    mustRemember: [
      '[조심하기] 임오군란을 일으킨 쪽은 구식 군인입니다. 별기군이 아닙니다.',
      '[조심하기] 진압하고 대원군을 데려간 쪽은 청입니다. 일본이 아닙니다.',
      '제물포는 일본, 조청 장정은 청입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-222-03-M-1',
        question: '임오군란(1882)을 일으킨 세력으로 옳은 것은?',
        choices: [
          '차별받던 구식 군인',
          '별기군',
          '조사 시찰단',
          '영남 유생',
        ],
        correctIndex: 0,
        whyPoints:
            '구식 군인=급료·차별.\n'
            '별기군=신식.',
        why:
            '[조심하기] 겨와 모래가 섞인 쌀과 차별이 구식 군인을 일으킵니다. 별기군이 난을 낸 것이 아닙니다.',
      ),
    ],
  );
}
