import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-3-2 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2332 {
  HistoryPracticeH2332._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-332-01' => sadaebu,
    'HST2-332-02' => newWarriors,
    'HST2-332-03' => wihwaFall,
    _ => const [],
  };

  static const sadaebu = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-332-01-P-1',
      question: '신진 사대부가 받아들여 도덕과 명분을 중시한 학문은?',
      choices: ['훈고학', '풍수지리설', '도참설', '성리학'],
      correctIndex: 3,
      whyPoints:
          '성리학 = 주희, 도덕·명분.\n'
          '훈고학·풍수·도참이 아님.',
      why:
          '성리학입니다. 남송 주희가 집대성한 새 유학입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-01-P-2',
      question: '신진 사대부의 출신으로 알맞은 것은?',
      choices: ['원을 배경으로 자란 권문세족', '지방 향리나 하급 관리의 자제', '골품의 진골', '신라 6두품'],
      correctIndex: 1,
      whyPoints:
          '신진 = 향리·하급 관리의 자제.\n'
          '권문세족 = 원 배경.',
      why:
          '향리·하급 관리의 자제입니다. 권문세족과 출발이 다릅니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-01-P-3',
      question: '신진 사대부의 활동으로 알맞은 것은?',
      choices: [
        '정동행성을 설치하고 원의 내정을 더 받아들였다',
        '응방을 키워 매를 바치고 원의 수탈을 도왔다',
        '공민왕 개혁에 참여하고 권문세족의 횡포를 비판했다',
        '음서로 도평의사사를 세습하며 권문세족을 지켰다',
      ],
      correctIndex: 2,
      whyPoints:
          '활동 = 개혁 참여, 횡포 비판.\n'
          '정동행성·응방·음서는 권문·원의 자리.',
      why:
          '신진 사대부는 공민왕의 개혁에 참여해 권문세족의 횡포와 불교의 폐단을 비판했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-01-P-4',
      question: '신진 사대부가 중앙 정계에 오른 길로 알맞은 것은?',
      choices: ['음서를 통해 세습했다', '과거를 통해 진출했다', '무과만 보았다', '빈공과를 보았다'],
      correctIndex: 1,
      whyPoints:
          '신진 사대부 = 과거.\n'
          '권문세족 = 음서.',
      why:
          '과거입니다. 음서→과거가 함정입니다. 음서는 권문세족의 길입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-01-P-5',
      question: '사대부라는 말에 가까운 뜻은?',
      choices: [
        '글을 읽는 학자이자 정치하는 관료',
        '왕실에서 매를 기르는 응방 관리',
        '원의 공주와 혼인한 고려의 왕',
        '지방 향리만 가리키는 말',
      ],
      correctIndex: 0,
      whyPoints:
          '사 = 학자, 대부 = 관료.\n'
          '응방 관리가 아님.',
      why:
          '사대부의 사(士)는 글을 읽는 학자, 대부(大夫)는 정치를 하는 관료를 뜻합니다. 학문과 정치를 함께 하는 사람이라는 뜻입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-01-P-6',
      question: '신진 사대부의 경제 기반으로 가까운 것은?',
      choices: ['지방의 중소 지주', '원의 공주 농장', '전시과를 모든 백성에게 나눔', '정전의 부활'],
      correctIndex: 0,
      whyPoints:
          '경제 = 지방 중소 지주.\n'
          '뒤에 과전법으로 기반이 커짐.',
      why:
          '중소 지주입니다. 뒤에 과전법으로 기반이 커집니다.',
    ),
  ];

  static const newWarriors = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-332-02-P-1',
      question: '화포를 만들어 왜구를 격퇴하고, 쓰시마 섬을 토벌한 인물의 짝은?',
      choices: ['정세운과 이방실', '최무선과 박위', '기철과 신돈', '서희와 강감찬'],
      correctIndex: 1,
      whyPoints:
          '최무선 = 진포 화포.\n'
          '박위 = 쓰시마 토벌.',
      why:
          '최무선은 화포를 만들어 진포에서 왜구를 물리쳤고, 박위는 왜구의 근거지인 쓰시마섬을 토벌했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-02-P-2',
      question: '원이 기울자 일어나 두 차례 고려를 침입한 한족 농민 반란군은?',
      choices: ['왜구', '여진', '거란', '홍건적'],
      correctIndex: 3,
      whyPoints:
          '홍건적 = 한족 농민 반란군, 육지.\n'
          '왜구 = 해안 해적.',
      why:
          '원이 약해지자 중국에서 한족 농민 반란군인 홍건적이 일어나 두 차례 고려를 침입했습니다. 두 번째 침입 때 공민왕은 안동까지 피란했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-02-P-3',
      question: '해안을 약탈하고 조세 운송로를 막아 재정을 어렵게 한 세력은?',
      choices: ['홍건적', '여진', '왜구', '말갈'],
      correctIndex: 2,
      whyPoints:
          '왜구 = 해안·조세 운송.\n'
          '홍건적 = 육지 난군.',
      why:
          '왜구입니다. 해안·조세를 홍건적에 붙이면 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-02-P-4',
      question: '홍산 대첩과 황산 대첩의 인물로 알맞은 것은?',
      choices: [
        '최영이 홍산, 이성계가 황산',
        '이성계가 홍산, 최영이 황산',
        '최무선이 홍산, 박위가 황산',
        '신돈이 홍산, 기철이 황산',
      ],
      correctIndex: 0,
      whyPoints:
          '최영 = 홍산 대첩.\n'
          '이성계 = 황산 대첩.',
      why:
          '최영=홍산, 이성계=황산입니다. 산 이름을 바꾸면 틀립니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-02-P-5',
      question: '신흥 무인 세력이 중앙 정계로 오른 배경으로 알맞은 것은?',
      choices: [
        '음서로 도평의사사를 세습한 일',
        '정동행성을 설치한 일',
        '홍건적과 왜구를 격퇴한 공',
        '만권당에서 글을 읽은 일',
      ],
      correctIndex: 2,
      whyPoints:
          '신흥 무인 = 외침 격퇴로 성장.\n'
          '대표 = 최영·이성계.',
      why:
          '최영과 이성계 같은 무인들은 홍건적과 왜구를 물리친 공으로 백성의 신망을 얻고 중앙 정치에 진출했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-02-P-6',
      question: '홍건적을 격퇴한 인물로 묶은 것은?',
      choices: ['최무선, 박위, 윤관', '정세운, 이방실, 이성계', '강감찬, 양규, 서희', '이자겸, 묘청, 김부식'],
      correctIndex: 1,
      whyPoints:
          '홍건적 격퇴 = 정세운·이방실·이성계.\n'
          '최무선·박위 = 왜구.',
      why:
          '정세운·이방실·이성계입니다. 최무선·박위는 왜구 쪽입니다.',
    ),
  ];

  static const wihwaFall = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-332-03-P-1',
      question: '요동 정벌을 반대하던 이성계가 군대를 돌려 권력을 잡은 곳은?',
      choices: ['위화도', '강화도', '진도', '안동'],
      correctIndex: 0,
      whyPoints:
          '위화도 회군 = 1388.\n'
          '강화도 천도·진도 항전이 아님.',
      why:
          '이성계는 요동 정벌에 반대했지만 출정하게 되자, 압록강의 위화도에서 군대를 돌려 개경으로 돌아와 권력을 잡았습니다(1388).',
    ),
    SciencePredictItem(
      id: 'HST2-332-03-P-2',
      question: '경기 지역 토지의 수조권을 전·현직 관리에게 지급한 제도는?',
      choices: ['전시과', '정전', '과전법', '녹읍'],
      correctIndex: 2,
      whyPoints:
          '과전법 1391 = 경기 수조권.\n'
          '소유권 자체가 아님.',
      why:
          '과전법(1391)입니다. 조선의 기본 토지 제도로 이어집니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-03-P-3',
      question: '명이 철령위 지역을 자기 땅이라 하자 요동 정벌을 추진한 쪽은?',
      choices: ['이성계와 정도전', '우왕과 최영', '정몽주와 이색', '원 황실'],
      correctIndex: 1,
      whyPoints:
          '추진 = 우왕·최영.\n'
          '반대 = 이성계·신진 사대부.',
      why:
          '명이 철령 이북을 차지하겠다고 하자 우왕과 최영은 요동 정벌을 추진했습니다. 이성계와 신진 사대부는 이에 반대했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-03-P-4',
      question: '신진 사대부의 분열로 알맞은 것은?',
      choices: [
        '온건파는 새 왕조, 급진파는 고려 유지였다',
        '온건파와 급진파 모두 원을 다시 불러들이자고 했다',
        '온건파만 왜구를 이끌고 개경을 공격했다',
        '온건파는 고려를 유지하고, 급진파는 새 왕조를 주장했다',
      ],
      correctIndex: 3,
      whyPoints:
          '온건파 = 고려 유지, 점진 개혁.\n'
          '급진파 = 새 왕조.',
      why:
          '신진 사대부 가운데 정몽주 등 온건파는 고려를 유지하며 개혁하자고 했고, 정도전 등 급진파는 새 왕조를 세우자고 했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-03-P-5',
      question: '급진파가 제거하고 이성계를 왕으로 추대한 뒤 조선을 세울 때, 제거된 온건파의 대표는?',
      choices: ['정몽주', '정도전', '조준', '최영'],
      correctIndex: 0,
      whyPoints:
          '온건파 = 정몽주.\n'
          '급진파 = 정도전.',
      why:
          '정몽주입니다. 정도전은 급진파입니다. 정도전↔정몽주를 바꾸면 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-332-03-P-6',
      question: '과전법이 나눈 권리로 가까운 것은?',
      choices: [
        '신라의 녹읍을 다시 살린 제도',
        '원의 공주가 가진 농장을 받을 권리',
        '정동행성이 일본 원정을 지휘할 권리',
        '경기 지역에서 세금을 거둘 권리',
      ],
      correctIndex: 3,
      whyPoints:
          '과전법 = 경기 수조권.\n'
          '녹읍·정전이 아님.',
      why:
          '전·현직 관리 등급에 따라 경기 땅의 수조권을 나눕니다.',
    ),
  ];
}
