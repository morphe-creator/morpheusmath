import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2311 {
  HistoryMemoryH2311._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-311-01' => _found,
    'HST2-311-02' => _policy,
    'HST2-311-03' => _royal,
    _ => null,
  };

  static const _found = ScienceMemoryPack(
    formulas: ['918 고려, 고구려 계승, 송악, 천수', '신라 우호·후백제 대립, 공산 패·고창 승, 935·936'],
    examples: ['궁예 축출 → 왕건 추대', '견훤 항복, 경순왕, 신검 격파'],
    mustRemember: ['신라와 우호이지 후백제와 우호가 아니다', '후삼국을 통합하고 발해계 유민도 받아들였다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-311-01-M-1',
        question: '고려 건국의 해는?',
        choices: ['918', '926', '935', '936'],
        correctIndex: 0,
        whyPoints:
            '고려 건국 = 918.\n'
            '935 = 신라, 936 = 통일.',
        why:
            '왕건은 918년 고려를 세웠습니다. 936년은 고려가 후삼국을 통일한 해입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-311-01-M-2',
        question: '936년 후삼국을 통일한 싸움에서 고려가 이긴 상대는?',
        choices: [
          '거란',
          '궁예의 후고구려',
          '견훤의 신라',
          '신검의 후백제',
        ],
        correctIndex: 3,
        whyPoints:
            '936 일리천 전투 → 후백제 멸망 → 통일.',
        why:
            '견훤은 아들 신검에게 쫓겨나 고려에 투항했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-311-01-M-3',
        question: '935년 고려에 스스로 항복한 신라의 마지막 왕은?',
        choices: [
          '경순왕',
          '문무왕',
          '진성 여왕',
          '경애왕',
        ],
        correctIndex: 0,
        whyPoints:
            '경순왕 = 935 고려에 귀순.',
        why:
            '태조는 경순왕을 우대해 경주의 사심관으로 삼았습니다.',
      ),
    ],
  );

  static const _policy = ScienceMemoryPack(
    formulas: ['포섭=혼인·사성·관직, 견제=사심관·기인', '서경=평양, 청천강~영흥만, 거란 배척'],
    examples: ['흑창, 취민유도, 연등회·팔관회', '사심관 최초=경순왕'],
    mustRemember: ['계승은 고구려이지 고조선이 아니다', '배척 대상은 거란이지 여진이 아니다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-311-02-M-1',
        question: '호족 자제를 개경에 둔 제도는?',
        choices: ['사심관 제도', '과거제', '12목', '기인 제도'],
        correctIndex: 3,
        whyPoints:
            '기인 = 자제를 개경에 둠.\n'
            '사심관 = 출신 지역 감독.',
        why:
            '기인입니다. 사심관은 출신 지역의 향리 인사·수취·교화를 감독했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-311-02-M-2',
        question: '태조가 지방 호족을 출신 지역의 사심관으로 임명한 목적은?',
        choices: [
          '과거제를 시행하려고',
          '지방 통제에 호족을 활용하려고',
          '거란과 친선을 맺으려고',
          '호족의 땅을 모두 빼앗아 백성에게 나눠 주려고',
        ],
        correctIndex: 1,
        whyPoints:
            '사심관 제도 = 호족 견제·활용.',
        why:
            '기인 제도와 함께 호족을 회유하고 통제한 정책입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-311-02-M-3',
        question: '태조가 고구려를 계승한다는 뜻에서 추진한 정책은?',
        choices: [
          '중립 외교',
          '쇄국 정책',
          '북진 정책',
          '남진 정책',
        ],
        correctIndex: 2,
        whyPoints:
            '북진 정책 = 서경 중시, 고구려 계승.',
        why:
            '태조 왕건은 고구려를 잇는다는 뜻에서 서경(평양)을 중시하고 북쪽으로 영토를 넓히는 북진 정책을 폈습니다.',
      ),
    ],
  );

  static const _royal = ScienceMemoryPack(
    formulas: ['훈요 10조, 노비안검법, 과거제(쌍기)', '시무 28조=최승로, 12목'],
    examples: ['혜종·정종 불안정, 광종 공복·황제 칭호', '성종 유교 정치'],
    mustRemember: ['시무 28조는 최승로이지 쌍기가 아니다', '노비안검법은 광종이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-311-03-M-1',
        question: '과거제를 건의한 인물은?',
        choices: ['최승로', '강수', '설총', '쌍기'],
        correctIndex: 3,
        whyPoints:
            '쌍기 = 과거제.\n'
            '최승로 = 시무 28조.',
        why:
            '광종 때 중국에서 귀화한 쌍기가 과거제를 건의했습니다. 최승로는 성종에게 시무 28조를 올린 인물입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-311-03-M-2',
        question: '노비안검법을 실시해 호족 세력을 약하게 한 왕은?',
        choices: [
          '성종',
          '태조',
          '광종',
          '현종',
        ],
        correctIndex: 2,
        whyPoints:
            '광종 = 노비안검법·과거제.',
        why:
            '억울하게 노비가 된 사람을 풀어 주어 호족의 경제·군사 기반을 약하게 했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-311-03-M-3',
        question: '성종에게 시무 28조를 올린 유학자는?',
        choices: [
          '최승로',
          '쌍기',
          '정도전',
          '김부식',
        ],
        correctIndex: 0,
        whyPoints:
            '최승로 = 시무 28조.',
        why:
            '성종은 유교 정치 이념에 따라 제도를 정비했습니다.',
      ),
    ],
  );
}
