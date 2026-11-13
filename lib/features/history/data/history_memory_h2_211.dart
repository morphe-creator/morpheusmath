import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2211 {
  HistoryMemoryH2211._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-211-01' => _dip,
    'HST2-211-02' => _sui,
    'HST2-211-03' => _tang,
    _ => null,
  };

  static const _dip = ScienceMemoryPack(
    formulas: ['시험용 십자 도식: 신라-수 ↔ 돌궐-고구려-백제-왜', '수 통일 → 확장, 고구려는 복속 거절·요서 선제'],
    examples: ['한강 = 신라 장악 → 고구려가 신라 공격', '608년 신라가 수에 원병 요청'],
    mustRemember: ['고구려가 손잡은 쪽은 돌궐·백제·왜이지 수가 아니다', '복속은 허락이 아니라 거절이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-211-01-M-1',
        question: '십자형 외교의 동서 세력은?',
        choices: ['신라와 수', '돌궐과 왜', '백제와 당', '금관가야와 대가야'],
        correctIndex: 0,
        whyPoints:
            '동서 = 신라와 수.\n'
            '남북 = 돌궐-고구려-백제-왜.',
        why:
            '당시 외교 관계를 단순화한 도식에서 가로 줄은 신라-수입니다. 세로 줄은 돌궐-고구려-백제-왜입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-211-01-M-2',
        question: '6세기 말 고구려가 수·당과 맞서며 손잡은 세력으로 알맞은 것은?',
        choices: [
          '신라와 당, 그리고 바다 건너 일본까지',
          '당과 일본만',
          '돌궐과 백제·왜',
          '수와 신라',
        ],
        correctIndex: 2,
        whyPoints:
            '십자형 외교 = 돌궐–고구려–백제–왜 vs 신라–수·당.',
        why:
            '고립을 피하려고 고구려는 북방의 돌궐, 남쪽의 백제·왜와 손잡았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-211-01-M-3',
        question: '6세기 말 십자형 외교에서 남북 축에 놓인 세력으로 알맞은 것은?',
        choices: [
          '신라·수·당',
          '돌궐·고구려·백제·왜',
          '신라·고구려·백제',
          '수·당·돌궐·왜',
        ],
        correctIndex: 1,
        whyPoints:
            '남북 축 = 돌궐–고구려–백제–왜.\n'
            '동서 축 = 신라–수·당.',
        why:
            '수가 중국을 통일하고 고구려를 압박하자, 고구려는 북쪽의 돌궐, 남쪽의 백제·왜와 손잡아 맞섰습니다. 그래서 이 나라들이 위아래로 이어진 남북 축을 이룹니다. 신라와 수·당은 이와 가로로 놓인 동서 축입니다.',
      ),
    ],
  );

  static const _sui = ScienceMemoryPack(
    formulas: ['598 수 문제 30만 / 612 수 양제 113만', '살수 대첩: 을지문덕 vs 우중문 별동대'],
    examples: ['요동성 포위 실패 → 별동대 평양', '원정 실패 + 토목 → 수 멸망'],
    mustRemember: ['살수(612, 수) ≠ 안시성(645, 당)', '을지문덕 ≠ 연개소문'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-211-02-M-1',
        question: '살수에서 공격한 상대 부대로 알맞은 것은?',
        choices: ['당 태종의 군대', '신라 원병', '우중문의 별동대', '담로 왕족'],
        correctIndex: 2,
        whyPoints:
            '살수 = 우중문 별동대, 을지문덕.\n'
            '당 태종의 대군 = 안시성.',
        why:
            '을지문덕은 지쳐서 물러나던 우중문의 별동대를 살수에서 크게 무찔렀습니다. 당 태종이 이끈 대군과 싸운 곳은 안시성입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-211-02-M-2',
        question: '612년 살수에서 수나라 군대를 크게 물리친 고구려 장수는?',
        choices: [
          '을지문덕',
          '연개소문',
          '양만춘',
          '강이식',
        ],
        correctIndex: 0,
        whyPoints:
            '612 살수 대첩 = 을지문덕.',
        why:
            '수 양제의 별동대 30만 명을 살수에서 크게 무찔렀습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-211-02-M-3',
        question: '수나라가 고구려 원정에 잇달아 실패한 뒤 일어난 일은?',
        choices: [
          '수가 고구려를 멸망시켰다',
          '수가 무너지고 당이 세워졌다',
          '고구려가 수에 항복했다',
          '고구려가 수의 도읍을 빼앗아 중국을 통일했다',
        ],
        correctIndex: 1,
        whyPoints:
            '무리한 원정 → 수 멸망(618) → 당 건국.',
        why:
            '거듭된 원정과 실패로 국력이 약해진 수는 곧 멸망했습니다.',
      ),
    ],
  );

  static const _tang = ScienceMemoryPack(
    formulas: ['당 태종 이후 압박, 천리 장성(부여성~비사성)', '연개소문 대막리지, 안시성 645'],
    examples: ['요동성·백암성 함락 뒤 안시성이 막음', '실패 후 당-신라 연합'],
    mustRemember: ['안시성은 당이지 수가 아니다', '대막리지는 행정·군사 최고 관직이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-211-03-M-1',
        question: '연개소문이 보장왕을 세운 뒤 오른 관직은?',
        choices: ['대막리지', '상대등', '좌평', '오경박사'],
        correctIndex: 0,
        whyPoints:
            '대막리지 = 연개소문.\n'
            '상대등 = 신라. 좌평 = 백제.',
        why:
            '행정권과 군사권을 쥔 대막리지입니다. 상대등은 신라, 좌평은 백제입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-211-03-M-2',
        question: '당의 침입에 대비해 고구려가 부여성에서 비사성까지 쌓은 성은?',
        choices: [
          '관문성',
          '환도산성',
          '만리장성',
          '천리장성',
        ],
        correctIndex: 3,
        whyPoints:
            '천리장성 = 당 침입 대비.',
        why:
            '천리장성 공사를 감독하며 연개소문이 세력을 키웠습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-211-03-M-3',
        question: '645년 당 태종의 공격을 물리친 고구려의 싸움은?',
        choices: [
          '황산벌 전투',
          '안시성 싸움',
          '살수 대첩',
          '매소성 전투',
        ],
        correctIndex: 1,
        whyPoints:
            '645 안시성 = 당 태종 격퇴.',
        why:
            '안시성 사람들은 약 두 달 동안 버텨 당군을 물리쳤습니다.',
      ),
    ],
  );
}
