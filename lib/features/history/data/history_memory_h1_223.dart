import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 223 암기.
class HistoryMemoryH1223 {
  HistoryMemoryH1223._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-223-01' => _t01,
    'HST1-223-02' => _t02,
    'HST1-223-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '온건=양무·동도서기·김홍집·어윤중·김윤식',
      '급진=메이지·문명개화·김옥균·박영효·홍영식',
      '임오 이후 분화, 차관 실패 → 정변',
    ],
    examples: [
      '온건=청과 관계 유지·점진 개혁, 급진=청 간섭 배제·신속 개혁',
      '우정총국 정변 = 급진이지 온건이 아님',
    ],
    mustRemember: [
      '[조심하기] 온건은 양무와 동도서기입니다. 메이지가 아닙니다.',
      '[조심하기] 급진은 문명개화론입니다. 동도서기가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-223-01-M-1',
        question: '개화파가 온건과 급진으로 갈린 배경으로 옳은 것은?',
        choices: [
          '임오군란 이후 개화의 방법과 청에 대한 입장이 달라서',
          '위정척사가 개화파에 합류해서',
          '강화도 조약 이전에 이미 갈려서',
          '갑오개혁의 결과로',
        ],
        correctIndex: 0,
        whyPoints:
            '임오 이후 분화.\n'
            '대청 입장.\n'
            '속도의 차이.',
        why:
            '임오군란 이후 청의 내정 간섭이 강화되면서 개혁의 속도와 청에 대한 입장이 달라졌습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '갑신(1884)=급진, 우정총국, 3일, 진압=청',
      '한성=조선–일본, 톈진=청–일본',
      '정강=사대 청산·문벌 폐지·내각·지조법',
    ],
    examples: [
      '제물포=임오, 한성=갑신',
      '의의=최초 정치 개혁, 한계=민중 지지 부족',
    ],
    mustRemember: [
      '[조심하기] 갑신을 일으킨 쪽은 급진 개화파입니다. 온건이 아닙니다.',
      '[조심하기] 진압한 쪽은 청입니다. 일본이 아닙니다.',
      '한성 조약은 조선–일본, 톈진 조약은 청–일본입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-223-02-M-1',
        question: '갑신정변(1884)을 일으킨 세력과 무대로 옳은 것은?',
        choices: [
          '급진 개화파, 우정총국 개국 축하연',
          '온건 개화파, 박문국',
          '구식 군인, 선혜청',
          '위정척사, 영남 만인소',
        ],
        correctIndex: 0,
        whyPoints:
            '급진=우정총국.\n'
            '온건≠정변.\n'
            '임오=구식 군인.',
        why:
            '우정총국 개국 축하연은 급진 개화파가 정변을 일으킨 장소입니다. 온건 개화파의 활동과 구분해야 합니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '거문도(1885)=영국, 구실=러시아 남하',
      '조러 밀약설(체결 여부 미확정), 중립화론=묄렌도르프·부들러·유길준',
      '고종 자주=내무부·육영 공원·미국 공사관',
    ],
    examples: [
      '갑신 후 간섭 심화=청',
      '거문도 ≠ 미국, 비밀 협약 ≠ 독일',
    ],
    mustRemember: [
      '[조심하기] 거문도를 점령한 나라는 영국입니다. 미국이 아닙니다.',
      '고종이 접근하려 한 상대는 러시아였지만, 조러 밀약설의 실제 체결 여부는 확정되지 않았습니다.',
      '갑신 이후 내정 간섭이 깊어진 쪽은 청입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-223-03-M-1',
        question: '갑신정변 이후 내정 간섭이 깊어진 나라는?',
        choices: [
          '청',
          '일본',
          '영국',
          '미국',
        ],
        correctIndex: 0,
        whyPoints:
            '갑신 후=청 간섭.\n'
            '일본 장악은 이후.',
        why:
            '갑신정변 실패 뒤 청의 조선 내정 간섭이 더욱 강화되었습니다.',
      ),
    ],
  );
}
