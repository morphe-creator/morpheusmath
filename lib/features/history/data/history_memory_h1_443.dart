import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 443 암기.
class HistoryMemoryH1443 {
  HistoryMemoryH1443._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-443-01' => _t01,
    'HST1-443-02' => _t02,
    'HST1-443-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '10·26 뒤 최규하 / 1979.12.12 신군부',
      '서울의 봄=퇴진·계엄 철폐·유신 폐지',
      '1980.5.17 계엄 전국 확대',
    ],
    examples: [
      '12·12 ≠ 10·26 ≠ 5·16',
      '서울의 봄 ≠ 5·18',
      '직후 대통령=최규하 ≠ 전두환',
    ],
    mustRemember: [
      '12·12는 신군부가 군사권을 장악한 쿠데타입니다.',
      '10·26 직후 대통령은 최규하입니다.',
      '서울의 봄의 구호는 신군부 퇴진과 계엄 철폐입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-443-01-M-1',
        question: '1979년 12월 12일 전두환·노태우 등이 군사권을 장악한 사건은?',
        choices: [
          '12·12 사태',
          '10·26 사태',
          '5·16 군사 정변',
          '4·19 혁명',
        ],
        correctIndex: 0,
        whyPoints:
            '12·12=신군부.\n'
            '10·26=박정희 피살.',
        why:
            '유신을 죽인 총 다음에, 신군부의 총이 울린 날입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1980.5.18 광주 / 공수 부대·발포·시민군',
      '5.27 전남 도청 진압',
      '2011 유네스코 세계 기록 유산',
    ],
    examples: [
      '구호=신군부 퇴진·계엄 철폐',
      '아시아에 영향 줌 ≠ 받음',
      '시민군 ≠ 미국 조직',
    ],
    mustRemember: [
      '5·18은 신군부 퇴진과 계엄 철폐를 요구한 민주화 운동입니다.',
      '계엄군 발포 이후 시민군이 조직되었습니다.',
      '기록물은 2011년 유네스코 세계 기록 유산으로 등재되었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-443-02-M-1',
        question: '1980년 광주에서 신군부 퇴진과 계엄 철폐를 요구한 운동은?',
        choices: [
          '5·18 민주화 운동',
          '4·19 혁명',
          '6월 민주 항쟁',
          '3·1 운동',
        ],
        correctIndex: 0,
        whyPoints:
            '5·18=광주.\n'
            '6월 항쟁=1987, 뒤 장.',
        why:
            '계엄 확대와 휴교령에 맞선 한 도시의 목소리가 나라의 민주를 향합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '국보위 → 통일 주체 11대 / 선거인단 12대',
      '개헌=7년 단임 간선',
      '강압: 언론·삼청 / 유화: 통행금지 해제·교복·프로 야구',
    ],
    examples: [
      '통행금지=해제 ≠ 실시',
      '11대=통일 주체 ≠ 12대=선거인단',
      '올림픽=노태우 ≠ 전두환',
    ],
    mustRemember: [
      '전두환 11대는 통일 주체 국민 회의에서 선출되었습니다.',
      '야간 통행금지는 실시가 아니라 해제입니다.',
      '삼청 교육대는 강압 정책입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-443-03-M-1',
        question: '5·18 진압 뒤 신군부가 국정을 장악하려고 만든 기구는?',
        choices: [
          '국가 보위 비상 대책 위원회',
          '국가 재건 최고 회의',
          '통일 주체 국민 회의',
          '반민 특위',
        ],
        correctIndex: 0,
        whyPoints:
            '국보위=신군부 국정.\n'
            '최고 회의=5·16.',
        why:
            '상임 위원장은 전두환입니다. 공직 숙청과 삼청, 언론 통폐합이 여기서 나갑니다.',
      ),
    ],
  );
}
