import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2331 {
  HistoryMemoryH2331._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
        'HST2-331-01' => _yuan,
        'HST2-331-02' => _gw,
        'HST2-331-03' => _gm,
        _ => null,
      };

  static const _yuan = ScienceMemoryPack(
    formulas: [
      '정동행성, 동녕부·탐라·쌍성',
      '폐하→전하, 몽골풍≠고려양',
    ],
    examples: [
      '부마국, 조혼, 환관·공녀',
      '일본 원정 실패 후에도 행성 유지',
    ],
    mustRemember: [
      '격하는 폐하를 전하로 낮춘 것이다',
      '몽골풍은 고려에서, 고려양은 원에서 유행한다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-331-01-M-1',
        question: '제주도에 둔 원의 기구는?',
        choices: ['동녕부', '쌍성총관부', '탐라총관부', '정방'],
        correctIndex: 2,
        whyPoints:
            '탐라총관부 = 제주, 말 농장.\n'
            '동녕부=서경, 쌍성=철령 이북.',
        why:
            '원은 제주도에 탐라총관부를 두고 말을 기르는 목장을 운영했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-331-01-M-2',
        question: '원 간섭기에 원이 일본 원정을 위해 설치했다가 내정 간섭 기구로 쓴 것은?',
        choices: [
          '교정도감',
          '정동행성',
          '동녕부',
          '쌍성총관부',
        ],
        correctIndex: 1,
        whyPoints:
            '정동행성 = 일본 원정 → 내정 간섭.',
        why:
            '쌍성총관부는 화주(영흥)에 둔 원의 직할 기구입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-331-01-M-3',
        question: '원 간섭기 고려의 왕실 호칭 변화로 알맞은 것은?',
        choices: [
          '왕을 귀족 회의에서 새로 뽑았다',
          '독자적인 연호를 따로 정해 썼다',
          '스스로 황제를 칭하고 제후를 두었다',
          '‘조’·‘종’ 대신 ‘충○왕’을 썼다',
        ],
        correctIndex: 3,
        whyPoints:
            '원 간섭기 = 충렬왕·충선왕… 격 낮춤.',
        why:
            '관제도 2성 6부가 첨의부와 4사로 격이 낮아졌습니다.',
      ),
    ],
  );

  static const _gw = ScienceMemoryPack(
    formulas: [
      '권문세족=원 배경. 음서이지 과거가 아니다',
      '응방, 대농장, 충선왕 실패=권문세족 반발',
    ],
    examples: [
      '통역·환관·응방·측근',
      '만권당=대도의 서재',
    ],
    mustRemember: [
      '세습의 길은 음서이지 과거가 아니다',
      '충선왕을 막은 것은 권문세족이지 신진 사대부가 아니다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-331-02-M-1',
        question: '매를 기른 관청은?',
        choices: ['정방', '정동행성', '응방', '성균관'],
        correctIndex: 2,
        whyPoints:
            '응방 = 매 사육, 해동청.\n'
            '정방 = 인사.',
        why:
            '응방은 원에 바칠 매를 기르던 관청입니다. 정방은 무신 정권 때 인사를 맡던 기구입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-331-02-M-2',
        question: '원에 바친 공녀 문제가 보여 주는 것은?',
        choices: [
          '원 간섭기 고려 백성의 고통',
          '고려와 송의 친선',
          '고려의 북진 정책',
          '무신들이 문신을 몰아내고 권력을 잡은 일',
        ],
        correctIndex: 0,
        whyPoints:
            '공녀·응방 = 원의 수탈.',
        why:
            '결혼도감까지 설치해 공녀를 보내 백성의 고통이 컸습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-331-02-M-3',
        question: '원 간섭기 권문세족의 특징으로 알맞은 것은?',
        choices: [
          '과거로 성장한 성리학자',
          '무신 정변을 일으켜 교정도감을 장악한 세력',
          '지방의 향리 출신',
          '원과 가까운 세력으로 대농장을 소유',
        ],
        correctIndex: 3,
        whyPoints:
            '권문세족 = 친원, 대농장·음서.',
        why:
            '권문세족은 원과 가까운 관계를 이용해 높은 벼슬을 차지하고 큰 농장을 거느렸습니다. 성리학을 익히고 과거로 성장한 신진 사대부와 맞섰습니다.',
      ),
    ],
  );

  static const _gm = ScienceMemoryPack(
    formulas: [
      '쌍성총관부 공격, 정동행성이문소 폐지',
      '전민변정도감(신돈), 성균관, 신진 사대부',
    ],
    examples: [
      '정방 폐지, 기철 숙청, 몽골풍 금지',
      '홍건적·왜구, 시해로 개혁 중단',
    ],
    mustRemember: [
      '개혁의 기반은 신진 사대부이지 권문세족이 아니다',
      '전민변정도감은 토지·노비를 되돌린다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-331-03-M-1',
        question: '전민변정도감을 이끈 사람은?',
        choices: ['기철', '신돈', '충선왕', '최충헌'],
        correctIndex: 1,
        whyPoints:
            '전민변정도감 = 신돈.\n'
            '기철 = 친원 세력.',
        why:
            '공민왕은 신돈을 등용해 전민변정도감을 이끌게 했습니다. 권문세족이 빼앗은 땅을 주인에게 돌려주고, 억울하게 노비가 된 사람을 풀어 주었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-331-03-M-2',
        question: '공민왕이 무력으로 되찾은 원의 직할지는?',
        choices: [
          '탐라총관부',
          '정동행성',
          '동녕부',
          '쌍성총관부',
        ],
        correctIndex: 3,
        whyPoints:
            '공민왕 = 쌍성총관부 수복(1356).',
        why:
            '공민왕은 원의 세력이 약해진 틈을 타 쌍성총관부를 공격해 철령 이북 땅을 되찾았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-331-03-M-3',
        question: '공민왕의 반원 정책으로 알맞지 않은 것은?',
        choices: [
          '정동행성 설치',
          '관제 복구',
          '몽골식 풍습 폐지',
          '친원 세력 제거',
        ],
        correctIndex: 0,
        whyPoints:
            '공민왕 = 정동행성 이문소 폐지.',
        why:
            '정동행성은 원이 설치한 기구로, 공민왕은 그 이문소를 없앴습니다.',
      ),
    ],
  );
}
