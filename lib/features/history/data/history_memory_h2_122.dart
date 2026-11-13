import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2122 {
  HistoryMemoryH2122._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
        'HST2-122-01' => _peak,
        'HST2-122-02' => _rs,
        'HST2-122-03' => _jg,
        _ => null,
      };

  static const _peak = ScienceMemoryPack(
    formulas: [
      '근초고왕: 최광 영토, 고국원왕 전사, 동진·왜',
      '광개토: 영락·태왕. 장수왕: 평양(427), 한성(475)',
    ],
    examples: [
      '침류왕 384 동진 불교',
      '충주 고구려비 = 한강 점령 증거',
    ],
    mustRemember: [
      '장수왕 천도는 평양성이지 국내성이 아니다',
      '릉비(집안) ≠ 충주 고구려비(남한강)',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-122-01-M-1',
        question: '나제 동맹이 맺어진 까닭으로 가까운 것은?',
        choices: ['금관가야를 도우려고', '우산국을 복속하려고', '장수왕의 남진을 막으려고', '칠지도를 만들려고'],
        correctIndex: 2,
        why: '평양 천도 뒤 남진에 백제와 신라가 손을 잡습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-122-01-M-2',
        question: '4세기 후반 마한을 정복하고 평양성을 공격해 고국원왕을 전사시킨 백제 왕은?',
        choices: [
          '근초고왕',
          '성왕',
          '무령왕',
          '고이왕',
        ],
        correctIndex: 0,
        whyPoints:
            '근초고왕 = 백제 전성기(4세기).',
        why:
            '근초고왕은 마한 정복, 평양성 공격, 중국 동진·왜와의 교류로 백제의 전성기를 열었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-122-01-M-3',
        question: '장수왕이 427년에 수도를 옮긴 곳은?',
        choices: [
          '졸본',
          '한성',
          '평양',
          '국내성',
        ],
        correctIndex: 2,
        whyPoints:
            '장수왕 = 평양 천도(427).',
        why:
            '평양 천도 뒤 남진 정책을 펼쳐 475년 백제의 한성을 함락했습니다.',
      ),
    ],
  );

  static const _rs = ScienceMemoryPack(
    formulas: [
      '475 웅진(공주) → 538 사비(부여)',
      '법흥왕: 병부·율령·상대등·불교 공인·금관가야·건원',
    ],
    examples: [
      '무령왕 22담로, 벽돌무덤',
      '성왕 551 한강 회복 → 553 상실 → 554 관산성',
    ],
    mustRemember: [
      '웅진은 공주, 사비는 부여. 혼동하지 않는다',
      '지증왕의 왕호는 왕이지 마립간이 아니다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-122-02-M-1',
        question: '성왕이 바꾼 국호는?',
        choices: ['신라', '영락', '건원', '남부여'],
        correctIndex: 3,
        why:
            '성왕은 사비로 도읍을 옮기고 부여의 뒤를 잇는다는 뜻에서 나라 이름을 남부여로 바꾸었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-122-02-M-2',
        question: '백제 무령왕이 지방을 통제하려고 왕족을 파견한 곳은?',
        choices: [
          '4군',
          '22담로',
          '5경',
          '9주',
        ],
        correctIndex: 1,
        whyPoints:
            '무령왕 = 22담로에 왕족 파견.',
        why:
            '무령왕은 22담로에 왕족을 보내 지방 통제를 강화했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-122-02-M-3',
        question: '법흥왕 때 신라에서 이루어진 일로 알맞은 것은?',
        choices: [
          '국호를 신라로 확정',
          '한강 유역 차지',
          '율령 반포와 불교 공인',
          '삼국 통일 완성',
        ],
        correctIndex: 2,
        whyPoints:
            '법흥왕 = 율령 반포·불교 공인(이차돈).',
        why:
            '법흥왕은 율령을 반포하고 이차돈의 순교를 계기로 불교를 공인했습니다.',
      ),
    ],
  );

  static const _jg = ScienceMemoryPack(
    formulas: [
      '진흥왕: 화랑도, 한강(553), 대가야(562), 순수비',
      '금관가야 532 법흥 / 대가야 562 진흥',
    ],
    examples: [
      '한강 상류 연합 상대 = 성왕',
      '가야 멸망 원인: 소국 독자 권력 + 백제·신라 압박',
    ],
    mustRemember: [
      '한강 연합은 성왕이지 무령왕이 아니다',
      '전기 금관가야 ≠ 후기 대가야',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-122-03-M-1',
        question: '대가야의 위치로 알맞은 것은?',
        choices: ['김해', '고령', '경주', '공주'],
        correctIndex: 1,
        why:
            '대가야는 지금의 경북 고령을 중심으로 후기 가야 연맹을 이끌었습니다. 김해는 전기 가야 연맹을 이끈 금관가야의 중심지입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-122-03-M-2',
        question: '진흥왕이 넓힌 영토를 돌아보고 세운 비석으로 알맞은 것은?',
        choices: [
          '사택지적비',
          '광개토 대왕릉비',
          '중원 고구려비',
          '순수비',
        ],
        correctIndex: 3,
        whyPoints:
            '진흥왕 = 순수비(북한산 등).',
        why:
            '북한산, 황초령, 마운령, 창녕 등에 비석을 세워 넓힌 영토를 기념했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-122-03-M-3',
        question: '진흥왕이 화랑도를 국가 조직으로 정비한 목적으로 알맞은 것은?',
        choices: [
          '인재를 기르고 계층 간 갈등을 줄이기 위해',
          '당과 동맹을 맺기 위해',
          '불교를 금지하기 위해',
          '귀족 자제만 골라 관리로 뽑고 평민을 막기 위해',
        ],
        correctIndex: 0,
        whyPoints:
            '화랑도 = 인재 양성·계층 융화.',
        why:
            '귀족부터 평민까지 함께 어울리며 수련해 인재를 기르고 사회 갈등을 줄였습니다.',
      ),
    ],
  );
}
