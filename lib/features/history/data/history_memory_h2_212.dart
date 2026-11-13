import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2212 {
  HistoryMemoryH2212._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
        'HST2-212-01' => _bj,
        'HST2-212-02' => _un,
        'HST2-212-03' => _bh,
        _ => null,
      };

  static const _bj = ScienceMemoryPack(
    formulas: [
      '나당 동맹: 대동강 이북은 당',
      '황산벌 → 660 사비, 백강은 왜',
    ],
    examples: [
      '김춘추, 고구려는 죽령 이북을 요구해 결렬',
      '복신·도침 주류성, 흑치상지 임존성',
    ],
    mustRemember: [
      '백강 상대는 왜이지 고구려가 아니다',
      '황산벌은 계백, 백강은 부흥·왜이다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-212-01-M-1',
        question: '백제 멸망 해는?',
        choices: ['660', '668', '676', '698'],
        correctIndex: 0,
        whyPoints:
            '백제 멸망 = 660 사비.\n'
            '고구려 = 668 평양.',
        why:
            '사비성 함락 660년입니다. 668은 고구려 평양입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-212-01-M-2',
        question: '660년 황산벌에서 신라군에 맞서 싸운 백제 장군은?',
        choices: [
          '흑치상지',
          '김유신',
          '계백',
          '복신',
        ],
        correctIndex: 2,
        whyPoints:
            '황산벌 = 계백 vs 김유신.',
        why:
            '계백의 결사대는 끝내 패했고 사비성이 함락되어 백제가 멸망했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-212-01-M-3',
        question: '백제 멸망 뒤 복신·도침·흑치상지 등이 벌인 운동은?',
        choices: [
          '나당 전쟁',
          '후삼국 통일',
          '고구려 부흥 운동',
          '백제 부흥 운동',
        ],
        correctIndex: 3,
        whyPoints:
            '백제 부흥 운동 = 복신·도침·흑치상지·부여풍.',
        why:
            '왜의 지원군까지 왔지만 백강 전투에서 패하고 내부 분열로 실패했습니다.',
      ),
    ],
  );

  static const _un = ScienceMemoryPack(
    formulas: [
      '668 평양, 676 대동강 이남',
      '웅진도독부·계림도독부·안동도호부',
    ],
    examples: [
      '고연무 오골성, 검모잠 한성, 안승 금마저',
      '매소성 675, 기벌포 676',
    ],
    mustRemember: [
      '통일은 대동강 이남이지 한반도 전체가 아니다',
      '당의 관청 설치는 한반도 지배 야심이다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-212-02-M-1',
        question: '신라 삼국 통일의 해는?',
        choices: ['660', '668', '676', '698'],
        correctIndex: 2,
        whyPoints:
            '삼국 통일 = 676, 대동강 이남.\n'
            '660 = 백제, 668 = 고구려, 698 = 발해.',
        why:
            '기벌포 뒤 대동강 이남에서 당을 몰아낸 676년입니다. '
            '660은 백제 사비, 668은 고구려 평양, 698은 발해입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-212-02-M-2',
        question: '고구려가 668년 멸망하게 된 내부 원인으로 알맞은 것은?',
        choices: [
          '수도를 국내성으로 다시 옮겨 방어가 약해진 것',
          '불교의 수용',
          '신라와의 동맹',
          '연개소문 사후 아들들 사이의 권력 다툼',
        ],
        correctIndex: 3,
        whyPoints:
            '고구려 멸망 = 연개소문 사후 분열 + 나당 연합.',
        why:
            '연개소문의 아들들이 권력을 다투면서 나당 연합군의 공격을 막지 못했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-212-02-M-3',
        question: '신라가 당군을 몰아낸 나당 전쟁의 대표 전투의 짝은?',
        choices: [
          '귀주·처인성',
          '매소성·기벌포',
          '황산벌·백강',
          '살수·안시성',
        ],
        correctIndex: 1,
        whyPoints:
            '나당 전쟁 = 매소성(675)·기벌포(676).',
        why:
            '신라는 두 전투에서 이겨 676년 당군을 몰아내고 삼국 통일을 이루었습니다.',
      ),
    ],
  );

  static const _bh = ScienceMemoryPack(
    formulas: [
      '대조영, 천문령, 동모산 698',
      '지배층=고구려계, 피지배층=말갈',
    ],
    examples: [
      '외교 문서: 고려 국왕',
      '남북국: 유득공 『발해고』',
    ],
    mustRemember: [
      '지배층의 다수는 고구려 유민이지 말갈이 아니다',
      '발해 왕은 스스로 고려라 불렀다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-212-03-M-1',
        question: '남북국 시대를 처음 이름 붙인 책은?',
        choices: ['『신집』', '『서기』', '『발해고』', '『국사』'],
        correctIndex: 2,
        whyPoints:
            '남북국 = 유득공 『발해고』.\n'
            '남북조 = 중국.\n'
            '후삼국 = 신라 말.',
        why:
            '유득공의 『발해고』에서 남북국이라 불렀습니다. '
            '남북조는 중국, 후삼국은 신라 말입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-212-03-M-2',
        question: '698년 동모산에서 발해를 세운 인물은?',
        choices: [
          '대무예',
          '대흠무',
          '걸사비우',
          '대조영',
        ],
        correctIndex: 3,
        whyPoints:
            '698 발해 건국 = 대조영.',
        why:
            '고구려 유민과 말갈인을 이끌고 동모산에서 나라를 세웠습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-212-03-M-3',
        question: '발해가 고구려를 계승했음을 보여 주는 근거로 알맞은 것은?',
        choices: [
          '말갈인이 피지배층에 많았음',
          '일본에 보낸 국서에서 고려 국왕이라 칭함',
          '당이 발해 왕을 발해 국왕으로 책봉하며 인정함',
          '당의 3성 6부를 받아들임',
        ],
        correctIndex: 1,
        whyPoints:
            '고려 국왕 칭호 = 고구려 계승 의식.',
        why:
            '발해 왕은 일본에 보낸 외교 문서에서 스스로 고려(고구려) 국왕이라 불렀습니다.',
      ),
    ],
  );
}
