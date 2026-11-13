import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2332 {
  HistoryMemoryH2332._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-332-01' => _sa,
    'HST2-332-02' => _mu,
    'HST2-332-03' => _wi,
    _ => null,
  };

  static const _sa = ScienceMemoryPack(
    formulas: ['신진 사대부=향리·하급, 과거, 성리학', '권문세족≠신진. 음서≠과거'],
    examples: ['공민왕 개혁 참여, 횡포 비판', '중소 지주, 도덕·명분'],
    mustRemember: ['길은 과거이지 음서가 아니다', '성리학은 주희가 집대성한 새 유학이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-332-01-M-1',
        question: '신진 사대부가 중시한 학문은?',
        choices: ['훈고학', '풍수지리', '성리학', '도참'],
        correctIndex: 2,
        whyPoints:
            '성리학 = 주희, 도덕·명분.\n'
            '훈고학·풍수가 아님.',
        why:
            '신진 사대부는 성리학을 공부했습니다. 성리학을 바탕으로 불교의 폐단과 권문세족의 횡포를 비판했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-332-01-M-2',
        question: '신진 사대부의 주된 출신으로 알맞은 것은?',
        choices: [
          '원과 손잡고 성장한 권문세족',
          '무신 정권의 사병 집단 출신',
          '왕족 출신의 고위 귀족',
          '지방 향리 출신으로 과거로 진출',
        ],
        correctIndex: 3,
        whyPoints:
            '신진 사대부 = 향리·과거·성리학.',
        why:
            '공민왕의 개혁을 계기로 정치 세력으로 성장했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-332-01-M-3',
        question: '신진 사대부가 고려 말에 받아들여 개혁의 바탕으로 삼은 학문은?',
        choices: [
          '양명학',
          '성리학',
          '실학',
          '도교',
        ],
        correctIndex: 1,
        whyPoints:
            '신진 사대부 = 성리학.',
        why:
            '성리학을 바탕으로 권문세족과 불교의 폐단을 비판했습니다.',
      ),
    ],
  );

  static const _mu = ScienceMemoryPack(
    formulas: ['홍건적=한족 농민군, 안동 피란', '왜구=해안·조세. 최영 홍산, 이성계 황산'],
    examples: ['최무선 진포 화포, 박위 쓰시마', '정세운·이방실·이성계가 홍건적 격퇴'],
    mustRemember: ['해안과 조세를 막은 것은 왜구이지 홍건적이 아니다', '신흥 무인은 외침을 막으며 자란다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-332-02-M-1',
        question: '진포에서 화포로 왜선을 격퇴한 사람은?',
        choices: ['박위', '최영', '최무선', '정세운'],
        correctIndex: 2,
        whyPoints:
            '최무선 = 진포 화포.\n'
            '박위 = 쓰시마.',
        why:
            '최무선은 화약과 화포를 만들어 진포에서 왜선을 불태웠습니다. 박위는 왜구의 근거지인 쓰시마섬을 토벌했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-332-02-M-2',
        question: '1380년 황산에서 왜구를 크게 무찌른 인물은?',
        choices: [
          '이성계',
          '최영',
          '최무선',
          '정지',
        ],
        correctIndex: 0,
        whyPoints:
            '황산 대첩(1380) = 이성계.',
        why:
            '진포 대첩은 최무선, 홍산 대첩은 최영입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-332-02-M-3',
        question: '최무선이 화약 무기를 만들려고 설치를 건의한 기구는?',
        choices: [
          '교정도감',
          '화통도감',
          '전민변정도감',
          '식목도감',
        ],
        correctIndex: 1,
        whyPoints:
            '화통도감 = 최무선(1377).',
        why:
            '최무선은 화약 무기를 만들 기구인 화통도감을 두자고 건의했고, 여기서 만든 화포로 진포에서 왜선을 물리쳤습니다.',
      ),
    ],
  );

  static const _wi = ScienceMemoryPack(
    formulas: ['1388 위화도 회군, 1391 과전법, 1392 조선', '온건파=정몽주, 급진파=정도전'],
    examples: ['철령위 요구 → 요동 정벌 → 회군', '과전법=불법 겸병 시정 + 경기 수조권 지급'],
    mustRemember: ['제거된 온건파는 정몽주이지 정도전이 아니다', '위화도는 요동을 치지 않고 서울로 돌아온 일이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-332-03-M-1',
        question: '고려를 무너뜨리고 새 왕조를 주장한 급진파 인물은?',
        choices: ['정도전', '정몽주', '길재', '이색'],
        correctIndex: 0,
        whyPoints:
            '급진파 = 정도전.\n'
            '온건파 = 정몽주.',
        why:
            '정도전은 고려를 무너뜨리고 새 왕조를 세워야 한다고 주장한 급진파입니다. 정몽주는 고려를 지키며 개혁하자는 온건파였습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-332-03-M-2',
        question: '명이 철령 이북의 땅을 요구하자 최영이 추진한 일은?',
        choices: [
          '위화도 회군',
          '쌍성총관부 설치',
          '강화도 천도',
          '요동 정벌',
        ],
        correctIndex: 3,
        whyPoints:
            '철령위 설치 통보 → 요동 정벌 추진.',
        why:
            '명이 철령 이북 땅을 요구하자 최영은 요동을 치자고 주장했습니다. 이성계는 4불가론을 들어 반대했고, 결국 위화도에서 군대를 돌렸습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-332-03-M-3',
        question: '이성계가 위화도에서 군대를 돌린 뒤 실시한 토지 제도는?',
        choices: [
          '직전법',
          '과전법',
          '영정법',
          '전시과',
        ],
        correctIndex: 1,
        whyPoints:
            '과전법(1391) = 신진 사대부의 경제 기반.',
        why:
            '권문세족의 대농장을 정리하고 관리에게 경기 지방의 수조권을 주었습니다.',
      ),
    ],
  );
}
