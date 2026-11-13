import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-2-2 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2322 {
  HistoryPracticeH2322._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-322-01' => firstInvasion,
        'HST2-322-02' => resistance,
        'HST2-322-03' => peaceSambyeolcho,
        _ => const [],
      };

  static const firstInvasion = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-322-01-P-1',
      question: '몽골이 철수하며 점령지와 개경에 두고 간 감시 관리는?',
      choices: ['안찰사', '병마사', '사심관', '다루가치'],
      correctIndex: 3,
      whyPoints:
          '다루가치 = 몽골의 감시·감독 관리.\n'
          '안찰사·병마사·사심관 = 고려.',
      why:
          '몽골은 고려와 강화한 뒤 철수하면서 다루가치를 남겨 고려의 정치를 감시하게 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-01-P-2',
      question: '최씨 정권이 장기 항전을 위해 수도를 옮긴 곳은?',
      choices: ['개경', '서경', '강화도', '진도'],
      correctIndex: 2,
      whyPoints:
          '1232 천도 = 강화도.\n'
          '진도는 이 주제에서 다루지 않는다.',
      why:
          '1232년 강화도입니다. 진도는 이 주제에서 다루지 않습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-01-P-3',
      question: '고려-몽골 연합이 강동성에서 격퇴한 세력은?',
      choices: ['여진', '송', '왜', '거란'],
      correctIndex: 3,
      whyPoints:
          '강동성 = 거란 격퇴.\n'
          '강동 6주 = 서희. 여진이 아님.',
      why:
          '거란입니다. 여진으로 바꾸면 함정입니다. 강동 6주와 이름도 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-01-P-4',
      question: '몽골 사신 저고여가 피살된 뒤의 일로 알맞은 것은?',
      choices: [
        '곧바로 송과 군신 관계를 맺었다',
        '국교가 끊기고 몽골이 침입했다',
        '서희가 몽골과 담판을 벌였다',
        '여진 정벌을 위해 별무반이 편성되었다',
      ],
      correctIndex: 1,
      whyPoints:
          '저고여 피살 → 국교 단절·침입.\n'
          '바로 화친·종속 관계가 된 것이 아님.',
      why:
          '고려에 왔던 몽골 사신 저고여가 돌아가다 죽자, 몽골은 이를 구실로 국교를 끊고 1231년 고려를 침입했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-01-P-6',
      question: '1231년 귀주성에서 항전한 인물은?',
      choices: ['박서', '강감찬', '양규', '윤관'],
      correctIndex: 0,
      whyPoints:
          '1231 귀주성 = 박서.\n'
          '1019 귀주 대첩 = 강감찬.',
      why:
          '박서입니다. 강감찬의 귀주 대첩(1019)과 해를 바꾸면 틀립니다.',
    ),
  ];

  static const resistance = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-322-02-P-1',
      question: '처인성에서 부곡민과 함께 살리타를 사살한 승려는?',
      choices: ['묘청', '원효', '김윤후', '의상'],
      correctIndex: 2,
      whyPoints:
          '처인성 1232 = 김윤후, 살리타.\n'
          '박서 = 귀주성.',
      why:
          '1232년 승려 김윤후는 처인성에서 부곡민과 함께 싸워 몽골 장수 살리타를 사살했습니다. 그 뒤 1253년에는 충주성 싸움도 이끌었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-02-P-2',
      question: '민심을 수습하고 부처의 힘으로 몽골을 물리치려 강화도 천도 시기에 만든 것은?',
      choices: ['초조대장경', '거란 대장경', '훈요 10조', '팔만대장경'],
      correctIndex: 3,
      whyPoints:
          '팔만대장경 = 강화도에서 경판을 새김(조판).\n'
          '초조대장경 = 부인사에서 소실.',
      why:
          '팔만대장경입니다. 강화도 천도 시기에 대장도감을 두고 경판을 새겼습니다. 지금은 합천 해인사에 보관되지만, 만든 곳은 해인사가 아닙니다. 초조대장경은 부인사에서 불에 탔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-02-P-3',
      question: '몽골과의 전쟁으로 불에 탄 문화재로 알맞은 짝은?',
      choices: [
        '부인사 초조대장경과 황룡사 9층 목탑',
        '석굴암 본존과 부석사 무량수전',
        '벽란도 무역항과 개경의 나성',
        '국자감 유학과 지방의 향교',
      ],
      correctIndex: 0,
      whyPoints:
          '소실 = 초조대장경(부인사), 황룡사 9층 목탑.\n'
          '팔만대장경은 강화도에서 다시 새긴 것.',
      why:
          '몽골의 침입으로 대구 부인사에 보관하던 초조대장경과 경주 황룡사 9층 목탑이 불타 없어졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-02-P-4',
      question: '1231년 충주성에서 관리가 달아난 뒤 성을 지킨 사람들은?',
      choices: ['문벌 귀족', '별무반', '노비와 천민', '송의 사신'],
      correctIndex: 2,
      whyPoints:
          '충주성 1231 = 노비·천민.\n'
          '충주성 1253 = 김윤후.',
      why:
          '노비·천민이 중심이 되어 물리쳤습니다. 1253년 김윤후와 해를 바꾸면 틀립니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-02-P-5',
      question: '1253년 충주성에서 군민과 천민을 이끈 인물은?',
      choices: ['박서', '김윤후', '양규', '정중부'],
      correctIndex: 1,
      whyPoints:
          '충주성 1253 = 김윤후, 5차.\n'
          '처인성 1232 = 김윤후, 살리타.',
      why:
          '김윤후입니다. 처인성(1232)과 충주성(1253)을 같이 남깁니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-02-P-6',
      question: '오랜 대몽 전쟁의 영향으로 알맞은 것은?',
      choices: [
        '바로 해동성국이 되어 만주 무역을 독점했다',
        '국토가 황폐해지고 백성이 죽거나 포로가 되었다',
        '강동 6주를 잃고 거란에 강동을 넘겼다',
        '광군이 금을 멸망시키고 동북 9성을 쌓았다',
      ],
      correctIndex: 1,
      whyPoints:
          '영향 = 국토 황폐, 사망·포로.\n'
          '해동성국·강동 6주가 아님.',
      why:
          '몽골과의 전쟁이 30년 가까이 이어지면서 국토가 황폐해졌고, 많은 백성이 죽거나 포로로 끌려갔습니다.',
    ),    SciencePredictItem(
      id: 'HST2-322-02-P-7',
      question: '고려가 1232년 강화도로 수도를 옮긴 뒤 몽골이 다시 쳐들어온 까닭으로 알맞은 것은?',
      choices: [
        '개경으로 천도한 것을 구실로 강화도로 가라 요구했다',
        '강화도로 천도한 것을 구실로 육지(개경)로 나올 것을 요구했다',
        '벽란도를 빼앗아 송과의 무역을 막으려 했다',
        '금이 청천강을 넘어 개경을 위협하자 몽골이 왔다',
      ],
      correctIndex: 1,
      whyPoints:
          '구실 = 1232 강화도 천도.\n'
          '몽골은 출륙, 곧 육지(개경)로 나올 것을 요구했다.',
      why:
          '1232년 강화도 천도를 구실로, 몽골은 육지(개경)로 나올 것(출륙)을 요구하며 다시 쳐들어왔습니다. 개경↔강화도를 바꾸면 함정입니다.',
    ),  ];


  static const peaceSambyeolcho = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-322-03-P-1',
      question: '개경 환도를 거부하고 강화도·진도·제주에서 항전한 부대는?',
      choices: ['별무반', '광군', '삼별초', '2군 6위'],
      correctIndex: 2,
      whyPoints:
          '삼별초 = 환도 거부, 최씨 군사 기반.\n'
          '별무반 = 윤관, 여진.',
      why:
          '삼별초는 개경으로 돌아가 몽골과 강화하는 것에 반대해 강화도, 진도, 제주도로 옮겨 가며 맞서 싸웠습니다. 별무반은 윤관이 여진을 치려고 만든 부대입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-03-P-2',
      question: '몽골과의 강화가 추진된 까닭으로 가까운 것은?',
      choices: [
        '항전을 주도하던 최씨 무신 정권이 무너졌기 때문이다',
        '서희가 소손녕과 담판해 강동 6주를 얻었기 때문이다',
        '별무반이 금을 멸망시키고 요동을 차지했기 때문이다',
        '강조가 현종을 세우고 거란과 화친했기 때문이다',
      ],
      correctIndex: 0,
      whyPoints:
          '강화 추진 = 최씨 정권 붕괴.\n'
          '서희 담판이 아님.',
      why:
          '몽골과의 항전을 이끌던 최씨 무신 정권이 무너지자, 왕과 문신들을 중심으로 몽골과 강화하려는 움직임이 커졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-03-P-3',
      question: '쿠빌라이를 만나 강화를 맺은 태자(뒤의 왕)는?',
      choices: ['인종', '의종', '현종', '원종'],
      correctIndex: 3,
      whyPoints:
          '태자 = 원종, 쿠빌라이.\n'
          '이후 부마국.',
      why:
          '고려 태자(뒤의 원종)는 쿠빌라이를 만나 강화를 맺었습니다. 이후 고려 왕실은 원의 공주와 혼인해 원의 부마국이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-03-P-4',
      question: '삼별초 항전의 경로로 알맞은 것은?',
      choices: [
        '개경 → 서경 → 동경',
        '진도 → 강화도 → 벽란도',
        '귀주 → 처인성 → 충주',
        '강화도 → 진도 → 제주도',
      ],
      correctIndex: 3,
      whyPoints:
          '경로 = 강화도 → 진도 → 제주.\n'
          '마지막 = 제주에서 진압.',
      why:
          '섬에서 섬으로 옮기며 항전하다 제주에서 진압됩니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-03-P-5',
      question: '무신 정권을 끝낸 사건으로 가까운 것은?',
      choices: ['임유무가 피살된 것', '이자겸의 난', '묘청의 난', '강감찬의 귀주 대첩'],
      correctIndex: 0,
      whyPoints:
          '임유무 피살 = 무신 정권 끝.\n'
          '이후 개경 환도.',
      why:
          '마지막 무신 집권자 임유무가 죽으면서 무신 정권이 끝났고, 고려 조정은 개경으로 돌아갔습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-322-03-P-6',
      question: '삼별초 항쟁의 역사적 위치로 가장 알맞은 것은?',
      choices: [
        '금을 큰 나라로 받들고 사대를 완성한 외교의 단계',
        '개경 환도와 대몽 강화에 반대한 대몽 항쟁의 마지막 단계',
        '별무반이 여진을 몰아내고 동북 9성을 쌓은 단계',
        '음서를 되살려 문벌 귀족의 특권을 복구한 단계',
      ],
      correctIndex: 1,
      whyPoints:
          '삼별초 항쟁 = 환도·강화 반대.\n'
          '대몽 항쟁의 마지막 단계.',
      why:
          '삼별초 항쟁은 개경 환도와 대몽 강화에 반대한 대몽 항쟁의 마지막 단계입니다.',
    ),
  ];
}
