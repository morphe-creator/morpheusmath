import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2322 {
  HistoryMemoryH2322._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-322-01' => _inv,
    'HST2-322-02' => _res,
    'HST2-322-03' => _pea,
    _ => null,
  };

  static const _inv = ScienceMemoryPack(
    formulas: ['강동성=거란 격퇴. 1231 박서 귀주성, 다루가치', '1232 강화도 천도. 저고여 피살'],
    examples: ['칭기즈 칸 13세기 통일', '강동성 ≠ 강동 6주, 귀주성 ≠ 귀주 대첩'],
    mustRemember: ['강동성의 적은 거란이지 여진이 아니다', '수도는 강화도로 옮긴 것이지 개경이 아니다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-322-01-M-1',
        question: '강화도 천도의 해는?',
        choices: ['993', '1019', '1231', '1232'],
        correctIndex: 3,
        whyPoints:
            '강화도 천도 = 1232.\n'
            '1231 = 1차 침입, 박서.',
        why:
            '1232년입니다. 1231은 1차 침입입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-322-01-M-2',
        question: '몽골이 고려를 침입한 13세기 무렵의 상황으로 알맞은 것은?',
        choices: [
          '고려가 몽골을 먼저 정복했다',
          '몽골이 큰 제국을 세우며 주변을 정복하고 있었다',
          '송이 몽골을 물리치고 동아시아 전체를 다스리고 있었다',
          '거란이 동아시아를 통일했다',
        ],
        correctIndex: 1,
        whyPoints:
            '13세기 = 몽골 제국의 팽창.',
        why:
            '몽골은 사신 피살을 구실로 1231년 고려를 침입했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-322-01-M-3',
        question: '최우가 1232년 강화도로 도읍을 옮긴 까닭으로 알맞은 것은?',
        choices: [
          '몽골군이 바다 싸움에 약했기 때문',
          '송과 바닷길 교역을 크게 늘리기 위해',
          '여진을 막으려고',
          '송과 교역하려고',
        ],
        correctIndex: 0,
        whyPoints:
            '강화 천도 = 장기 항전.',
        why:
            '몽골 기병은 물을 건너 싸우는 데 약했습니다.',
      ),
    ],
  );

  static const _res = ScienceMemoryPack(
    formulas: ['김윤후: 처인성 살리타(1232), 충주성(1253)', '초조대장경·황룡사 소실, 팔만대장경=강화도에서 조판'],
    examples: ['충주성 1231=노비·천민', '부곡민과 처인성'],
    mustRemember: ['팔만대장경은 강화도 천도 시기에 경판을 새겨 만든 것이다', '초조대장경은 부인사에서 불에 탔다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-322-02-M-1',
        question: '살리타를 사살한 곳은?',
        choices: ['처인성', '귀주성', '충주성', '강화도'],
        correctIndex: 0,
        whyPoints:
            '살리타 = 처인성, 김윤후, 1232.\n'
            '귀주성 = 박서.',
        why:
            '승려 김윤후는 처인성에서 부곡민과 함께 싸워 몽골 장수 살리타를 사살했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-322-02-M-2',
        question: '부처의 힘으로 몽골을 물리치려고 만든 대장경은?',
        choices: [
          '거란 침입 때 만든 초조대장경',
          '팔만대장경(재조대장경)',
          '금속 활자로 찍은 직지심체요절',
          '의천이 모은 교장(속장경)',
        ],
        correctIndex: 1,
        whyPoints:
            '팔만대장경 = 강화도에서 조판. 지금은 합천 해인사에 보관.',
        why:
            '팔만대장경은 몽골 침입을 부처의 힘으로 물리치려 강화도 천도 시기에 경판을 새겨 만들었습니다. 지금은 합천 해인사에 보관되지만, 만든 곳은 해인사가 아닙니다. 초조대장경은 거란 침입 때 만들었고 몽골 침입 때 불탔습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-322-02-M-3',
        question: '몽골 침입 때 충주성에서 노비 문서를 불태우며 백성을 이끈 인물은?',
        choices: [
          '김통정',
          '최우',
          '김윤후',
          '배중손',
        ],
        correctIndex: 2,
        whyPoints:
            '김윤후 = 처인성·충주성.',
        why:
            '노비 문서를 불태워 신분 해방을 약속하자 노비들이 함께 싸웠습니다.',
      ),
    ],
  );

  static const _pea = ScienceMemoryPack(
    formulas: ['최씨 붕괴 → 원종·쿠빌라이 강화, 부마국', '삼별초: 강화→진도→제주. 대몽 항쟁의 마지막 단계'],
    examples: ['임유무 피살, 개경 환도', '고려+몽골 연합이 제주에서 진압'],
    mustRemember: ['환도를 거부한 것은 삼별초이지 별무반이 아니다', '삼별초는 개경 환도와 대몽 강화에 반대해 항전했다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-322-03-M-1',
        question: '삼별초의 마지막 근거지는?',
        choices: ['제주도', '진도', '강화도', '개경'],
        correctIndex: 0,
        whyPoints:
            '경로 = 강화도 → 진도 → 제주.\n'
            '진압 = 고려+몽골 연합.',
        why:
            '삼별초는 강화도에서 진도로, 다시 제주도로 옮겨 가며 싸웠지만 1273년 제주도에서 진압되었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-322-03-M-2',
        question: '삼별초가 개경 환도에 반대하며 처음 근거지로 삼은 곳은?',
        choices: [
          '완도',
          '진도',
          '제주도',
          '강화도',
        ],
        correctIndex: 1,
        whyPoints:
            '삼별초 = 강화도 → 진도 → 제주도.',
        why:
            '배중손이 진도, 김통정이 제주도에서 항쟁을 이끌었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-322-03-M-3',
        question: '고려가 몽골과 강화하고 개경으로 돌아간 해는?',
        choices: [
          '1231년',
          '1232년',
          '1270년',
          '1388년',
        ],
        correctIndex: 2,
        whyPoints:
            '개경 환도 = 1270.',
        why:
            '삼별초는 이에 반대해 봉기했고 1273년 제주도에서 진압되었습니다.',
      ),
    ],
  );
}
