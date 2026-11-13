import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2231 {
  HistoryMemoryH2231._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
        'HST2-231-01' => _bud,
        'HST2-231-02' => _sch,
        'HST2-231-03' => _ex,
        _ => null,
      };

  static const _bud = ScienceMemoryPack(
    formulas: [
      '원효=아미타·대중화, 의상=화엄·부석사·관음',
      '혜초 『왕오천축국전』, 석굴암=인공 석굴',
    ],
    examples: [
      '불국사 3층 석탑·다보탑, 성덕 대왕 신종',
      '승탑·탑비는 선종. 철감선사탑',
    ],
    mustRemember: [
      '승탑 유행은 선종이지 교종이 아니다',
      '원효의 아미타와 의상의 관음을 혼동하지 않는다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-231-01-M-1',
        question: '화엄종을 전하고 부석사를 세운 사람은?',
        choices: ['원효', '혜초', '의상', '강수'],
        correctIndex: 2,
        whyPoints:
            '의상 = 화엄·부석사·관음.\n'
            '원효 = 아미타.',
        why:
            '의상은 당에서 화엄 사상을 배워 와 모든 존재가 서로 어우러진다는 화엄종을 전하고, 왕권 아래 사회를 하나로 묶는 데 도움을 주었습니다. 부석사도 세웠습니다. 원효는 아미타 신앙으로 불교를 대중에게 퍼뜨렸습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-231-01-M-2',
        question: '통일 신라 때 세운 석굴암과 불국사를 만들게 한 인물은?',
        choices: [
          '김대성',
          '원효',
          '의상',
          '혜초',
        ],
        correctIndex: 0,
        whyPoints:
            '석굴암·불국사 = 김대성(경덕왕 때).',
        why:
            '김대성은 통일 신라 경덕왕 때 불국사와 석굴암을 짓도록 한 인물입니다. 불국사에는 다보탑과 석가탑이 있어 불교 이상 세계를 돌로 나타냈습니다. 원효·의상·혜초는 승려로, 사찰 건립을 주도한 인물이 아닙니다.',
      ),
      SciencePredictItem(
        id: 'HST2-231-01-M-3',
        question: '‘나무아미타불’만 외워도 극락에 갈 수 있다며 불교 대중화에 힘쓴 승려는?',
        choices: [
          '혜초',
          '자장',
          '의상',
          '원효',
        ],
        correctIndex: 3,
        whyPoints:
            '원효 = 불교 대중화(아미타 신앙).',
        why:
            '원효는 어려운 교리를 몰라도 ‘나무아미타불’만 외우면 극락에 갈 수 있다고 가르쳐 귀족 중심이던 불교를 일반 백성에게 퍼뜨렸습니다. 의상은 화엄 사상을 펼치고 부석사를 세웠고, 혜초는 인도를 순례했습니다.',
      ),
    ],
  );

  static const _sch = ScienceMemoryPack(
    formulas: [
      '강수 외교, 설총 이두, 김대문 『화랑세기』',
      '국학·독서삼품과(신라), 주자감(발해)',
    ],
    examples: [
      '정혜=굴식 돌방·모줄임천장, 정효=벽돌·당 벽화',
      '상경성=장안성 모방, 기반=고구려',
    ],
    mustRemember: [
      '발해 유학 기관은 주자감이지 국학이 아니다',
      '모줄임천장은 정혜이지 정효가 아니다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-231-02-M-1',
        question: '발해 유학 교육 기관은?',
        choices: ['국학', '주자감', '독서삼품과', '빈공과'],
        correctIndex: 1,
        whyPoints:
            '주자감 = 발해.\n'
            '국학 = 신라.',
        why:
            '발해는 고구려의 전통 위에 유학을 가르치려고 주자감을 두었습니다. 신라의 유학 교육 기관은 국학이고, 독서삼품과는 관리 선발 제도, 빈공과는 당에서 외국인에게 치른 시험입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-231-02-M-2',
        question: '원성왕 때 유교 경전 실력으로 관리를 뽑으려 한 제도는?',
        choices: [
          '독서삼품과',
          '과거제',
          '음서제',
          '천거제',
        ],
        correctIndex: 0,
        whyPoints:
            '독서삼품과(788) = 유교 실력 평가.',
        why:
            '원성왕은 왕권을 강화하려고 788년 유교 경전 실력으로 관리를 뽑는 독서삼품과를 만들었습니다. 그러나 진골 귀족이 골품제를 지키려고 반대해 큰 효과를 거두지 못했습니다. 과거제는 고려 광종 때 시작됩니다.',
      ),
      SciencePredictItem(
        id: 'HST2-231-02-M-3',
        question: '당의 빈공과에 급제하고 「토황소격문」을 쓴 신라 학자는?',
        choices: [
          '김부식',
          '설총',
          '최치원',
          '강수',
        ],
        correctIndex: 2,
        whyPoints:
            '최치원 = 빈공과 급제, 토황소격문.',
        why:
            '최치원은 6두품이라 신라에서 높은 관직에 오르기 어려워 당에 가서 빈공과에 급제하고 「토황소격문」으로 이름을 날렸습니다. 귀국해 개혁안을 올렸지만 진골 귀족의 반대로 받아들여지지 않았습니다.',
      ),
    ],
  );

  static const _ex = ScienceMemoryPack(
    formulas: [
      '빈공과, 신라방=마을, 울산항, 발해관',
      '장보고 청해진, 신라도',
    ],
    examples: [
      '최치원·김운경, 당항성 교역',
      '담비 모피 → 일본 귀족',
    ],
    mustRemember: [
      '신라인 마을은 신라방이지 신라소가 아니다',
      '발해 숙소는 산둥의 발해관이다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-231-03-M-1',
        question: '신라인 마을의 이름은?',
        choices: ['신라소', '신라원', '신라방', '발해관'],
        correctIndex: 2,
        whyPoints:
            '신라방 = 마을.\n'
            '신라소 = 관청.',
        why:
            '당에 건너간 신라 사람들은 산둥 반도 등에 신라방이라는 마을을 이루고 살았습니다. 신라소는 이들을 다스리던 관청입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-231-03-M-2',
        question: '통일 신라 때 청해진을 설치해 해상 무역을 장악한 인물은?',
        choices: [
          '김대성',
          '최치원',
          '혜초',
          '장보고',
        ],
        correctIndex: 3,
        whyPoints:
            '청해진(완도) = 장보고.',
        why:
            '장보고는 완도에 청해진을 설치해 해적을 몰아내고 당·신라·일본을 잇는 바닷길의 무역을 장악했습니다. 그 결과 막대한 부와 군사력을 쌓았습니다. 김대성·최치원·혜초는 무역과 관계가 없습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-231-03-M-3',
        question: '인도와 중앙아시아를 여행하고 『왕오천축국전』을 쓴 승려는?',
        choices: [
          '의천',
          '혜초',
          '원효',
          '의상',
        ],
        correctIndex: 1,
        whyPoints:
            '『왕오천축국전』 = 혜초.',
        why:
            '혜초는 바닷길로 인도에 가서 여러 나라를 순례하고 『왕오천축국전』을 남겼습니다. 이 책은 신라 사람이 인도와 중앙아시아까지 넓은 세계와 교류했음을 보여 주며, 8세기 중앙아시아 사정을 알려 주는 귀한 기록입니다.',
      ),
    ],
  );
}
