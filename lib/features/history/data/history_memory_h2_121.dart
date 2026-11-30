import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2121 {
  HistoryMemoryH2121._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-121-01' => _gg,
    'HST2-121-02' => _bj,
    'HST2-121-03' => _sg,
    _ => null,
  };

  static const _gg = ScienceMemoryPack(
    formulas: [
      '중앙 집권 = 관등·지방관·안정된 왕위 세습·율령·불교·정복',
      '국내성 천도(1세기 초) → 태조 → 고국천 → 미천·고국원 → 소수림',
    ],
    examples: ['진대법: 봄에 빌려 10월에 갚음 (고국천왕)', '소수림왕: 불교, 태학, 율령'],
    mustRemember: [
      '고국천왕 무렵 부자 상속 원칙이 자리 잡지만 실제 후계자는 동생 산상왕',
      '평양성에서 전사한 왕은 고국원왕이지 고국천왕이 아니다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-121-01-M-1',
        question: '고구려 행정 5부의 이름으로 알맞은 것은?',
        choices: ['동·서·남·북·중', '마가·우가·구가·저가', '박·석·김', '6좌평'],
        correctIndex: 0,
        whyPoints:
            '행정 5부 = 동·서·남·북·중.\n'
            '마가·우가·구가·저가 = 부여 제가.\n'
            '부족 이름 5부와 헷갈리지 않도록 합니다.',
        why:
            '고국천왕 때 부족 이름 5부가 동·서·남·북·중 행정 단위로 바뀝니다. '
            '마가·우가·구가·저가는 부여의 제가, 박·석·김은 신라, 6좌평은 백제입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-121-01-M-2',
        question: '평양성에서 전사한 고구려 왕은?',
        choices: ['고국천왕', '소수림왕', '태조왕', '고국원왕'],
        correctIndex: 3,
        whyPoints:
            '고국원왕 = 평양성 전사.\n'
            '고국천왕 = 진대법.',
        why: '고국원왕 때 백제가 평양성을 치자 왕이 전사합니다. 고국천왕으로 바꾸면 틀립니다.',
      ),
      SciencePredictItem(
        id: 'HST2-121-01-M-3',
        question: '소수림왕이 한 일로 알맞은 것은?',
        choices: ['빈민을 구제하는 진대법', '동옥저를 복속한 일', '6좌평과 16관등의 정비', '불교 수용·태학·율령'],
        correctIndex: 3,
        whyPoints:
            '소수림왕 = 불교, 태학, 율령.\n'
            '진대법 = 고국천왕.\n'
            '동옥저 복속 = 태조왕.',
        why: '소수림왕은 전진과 교류하며 불교를 받아들이고 태학을 세우고 율령을 반포합니다.',
      ),
    ],
  );

  static const _bj = ScienceMemoryPack(
    formulas: ['온조 + 한강 토착 → 마한 소국에서 백제', '고이왕: 마한 세력 통합, 군사권·관등·관복 정비'],
    examples: ['한강 = 농경·철기·교통·중국 문물', '석촌동 무덤 ≈ 고구려 계통'],
    mustRemember: [
      '목지국은 마한의 중심국, 고이왕 때 백제가 마한 세력을 점차 압도',
      '근초고왕의 큰 확장은 4세기 후반 백제의 전성기에 해당한다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-121-02-M-1',
        question: '백제가 중국 문물을 받기 유리했던 까닭으로 가까운 것은?',
        choices: ['동남쪽이라 왜와 가깝다', '한강이 서해로 열린다', '졸본이 산간이다', '낙동강 하류이다'],
        correctIndex: 1,
        whyPoints:
            '백제 = 한강, 서해로 열림.\n'
            '졸본 = 고구려 산간.\n'
            '낙동강 = 가야.',
        why:
            '한강은 서해로 열려 중국 문물을 비교적 빨리 받아들입니다. '
            '동남쪽은 신라, 졸본은 고구려 초기, 낙동강 하류는 가야입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-121-02-M-2',
        question: '고이왕 때 백제가 나라의 기틀을 갖추어 간 모습은?',
        choices: [
          '군사권과 관리 조직을 정비하였다',
          '평양으로 천도하였다',
          '화랑도를 개편하였다',
          '독서삼품과를 실시하였다',
        ],
        correctIndex: 0,
        whyPoints:
            '고이왕 = 군사권과 관리 조직 정비.\n'
            '평양 천도 = 장수왕.',
        why:
            '3세기 고이왕은 군사권과 관리 조직을 왕 중심으로 정비했습니다. 목지국을 곧바로 병합했다고 단정하기보다 백제가 마한 세력을 점차 압도한 흐름으로 이해합니다.',
      ),
      SciencePredictItem(
        id: 'HST2-121-02-M-3',
        question: '『삼국사기』가 고이왕 때 정비되었다고 전하는 백제 관등은?',
        choices: ['고구려의 진대법', '신라의 마립간 칭호', '6좌평 16관등제', '신라의 골품 제도'],
        correctIndex: 2,
        whyPoints:
            '『삼국사기』 기록: 6좌평·16관등·관복 = 고이왕.\n'
            '진대법 = 고구려.\n'
            '마립간·골품 = 신라.',
        why:
            '『삼국사기』는 고이왕 때 6좌평·16관등과 관복을 정비했다고 전합니다. 완성된 체계는 후대에 갖추어졌다는 견해도 함께 기억합니다.',
      ),
    ],
  );

  static const _sg = ScienceMemoryPack(
    formulas: ['신라: 사로국 → 내물왕 마립간·김씨 세습', '가야: 변한 연합, 금관가야(김해)가 전기 주도'],
    examples: ['왕호: 거서간 → 차차웅 → 이사금 → 마립간 → 왕', '왜 격퇴: 광개토대왕, 금관가야 타격'],
    mustRemember: ['박·석·김씨이지 이씨가 아니다', '도움은 광개토대왕이지 근초고왕이 아니다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-121-03-M-1',
        question: '금관가야가 성장한 바탕으로 알맞은 것은?',
        choices: ['진대법', '6좌평', '영고', '철과 중계 무역'],
        correctIndex: 3,
        whyPoints:
            '금관가야 = 김해, 철 + 중계 무역.\n'
            '대가야 = 고령, 후기.',
        why:
            '김해의 철과 낙동강 하류의 길이 전기 가야 연맹을 먹여 살립니다. 진대법은 고구려, 6좌평은 백제입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-121-03-M-2',
        question: '신라에서 ‘마립간’이라는 왕호를 쓰고 김씨가 왕위를 이어받기 시작한 왕은?',
        choices: [
          '법흥왕',
          '내물 마립간',
          '지증왕',
          '진흥왕',
        ],
        correctIndex: 1,
        whyPoints:
            '내물 마립간 = 김씨 왕위 세습.',
        why:
            '4세기 후반 내물 마립간 때 김씨가 왕위를 독점해 이어받았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-121-03-M-3',
        question: '전기 가야 연맹을 이끈 나라와 그 중심지의 짝으로 알맞은 것은?',
        choices: [
          '금관가야 – 김해',
          '아라가야 – 함안',
          '대가야 – 고령',
          '소가야 – 고성',
        ],
        correctIndex: 0,
        whyPoints:
            '전기 가야 = 금관가야(김해).',
        why:
            '고구려의 공격으로 금관가야가 약해진 뒤에는 고령의 대가야가 후기 가야 연맹을 이끌었습니다.',
      ),
    ],
  );
}
