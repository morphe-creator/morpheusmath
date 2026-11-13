import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 134 암기.
class HistoryMemoryH1134 {
  HistoryMemoryH1134._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-134-01' => _t01,
    'HST1-134-02' => _t02,
    'HST1-134-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '부마국, 폐하 → 전하, 2성 6부 → 첨의부·4사',
      '정동행성 = 일본 원정 뒤에도 잔류',
      '쌍성 = 철령 이북, 동녕 = 서경, 탐라 = 제주',
    ],
    examples: [
      '응방 = 해동청, 다루가치 = 감찰',
      '몽골풍 ≠ 고려양',
    ],
    mustRemember: [
      '[조심하기] 정동행성은 일본 원정을 위해 둔 기구입니다. 삼별초 토벌용이 아닙니다.',
      '격하는 폐하를 전하로 낮춘 일입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-134-01-M-1',
        question: '고려가 원의 사위 나라가 된 관계를 무엇이라 하는가?',
        choices: [
          '부마국',
          '나당 동맹',
          '해동천하',
          '금 사대',
        ],
        correctIndex: 0,
        whyPoints:
            '부마국 = 태자가 원 공주와 혼인.',
        why:
            '왕자는 원에서 자란 뒤 돌아와 왕이 됩니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '권문세족 = 음서·대농장, 기철 = 친원',
      '쌍성 탈환, 정동행성이문소·정방 폐지',
      '전민변정도감 = 신돈, 성균관 → 신진 사대부',
    ],
    examples: [
      '만권당 = 충선왕, 이제현',
      '도평의사사 개칭 = 충렬왕',
    ],
    mustRemember: [
      '[조심하기] 공민왕이 공격한 것은 쌍성총관부입니다. 동녕부가 아닙니다.',
      '전민변정도감은 토지와 노비를 되돌립니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-134-02-M-1',
        question: '원 간섭기에 원을 배경으로 등장한 지배 세력은?',
        choices: [
          '권문세족',
          '신진 사대부',
          '사림',
          '6두품',
        ],
        correctIndex: 0,
        whyPoints:
            '권문세족 = 음서·대농장.\n'
            '신진 사대부 = 과거·공민왕 개혁.',
        why:
            '통역·환관·응방에 문벌·무신 가문이 더해집니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '홍건적 2차 = 개경 함락·안동, 최무선 = 진포 화포',
      '온건파 = 다수, 급진파 = 소수(정도전)',
      '위화도 회군 → 과전법 → 1392 조선',
    ],
    examples: [
      '최영 홍산, 이성계 황산, 박위 대마도',
      '이인임 축출 ≠ 기철 숙청',
    ],
    mustRemember: [
      '[조심하기] 급진파는 소수입니다. 다수가 왕조를 바꾸자고 한 것이 아닙니다.',
      '공민왕이 안동으로 피란한 적은 홍건적입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-134-03-M-1',
        question: '홍건적 2차 침입 때 공민왕이 피란한 곳은?',
        choices: [
          '안동',
          '나주',
          '강화도',
          '진도',
        ],
        correctIndex: 0,
        whyPoints:
            '홍건적 2차 = 개경 함락, 안동.\n'
            '나주 = 현종, 거란 2차.',
        why:
            '원의 토벌을 피해 넘어온 한족 반란군입니다.',
      ),
    ],
  );
}
