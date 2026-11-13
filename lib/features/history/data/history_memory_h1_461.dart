import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 461 암기.
class HistoryMemoryH1461 {
  HistoryMemoryH1461._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-461-01' => _t01,
    'HST1-461-02' => _t02,
    'HST1-461-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1995 세계 무역 기구 / 1996 경제 협력 개발 기구',
      '1997 보유고 고갈 → 김영삼 구제 금융 요청',
      '원인=문어발 확장·동남아 위기·자본 회수',
    ],
    examples: [
      '신청=김영삼 ≠ 극복=김대중',
      '외환 위기 ≠ 3저·석유 파동',
      '세계 무역 기구 ≠ 국제 통화 기금',
    ],
    mustRemember: [
      '1997년 구제 금융을 요청한 정부는 김영삼 정부입니다.',
      '세계 무역 기구는 자유 무역의 기구이고, 국제 통화 기금은 구제 금융의 기구입니다.',
      '외환 위기는 보유고 고갈과 환율 급등의 위기입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-461-01-M-1',
        question: '1997년 외환 위기 때 구제 금융을 요청한 정부는?',
        choices: [
          '김영삼 정부',
          '김대중 정부',
          '박정희 정부',
          '이승만 정부',
        ],
        correctIndex: 0,
        whyPoints:
            '신청=김영삼.\n'
            '극복=김대중.',
        why:
            '문민의 개혁 끝에 나라 곳간이 비어, 국제 기구의 문을 두드린 정부입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '김대중=구조 조정·노사정·조기 상환',
      '1998 금 모으기 ≠ 1907 국채 보상',
      '사회적 비용=실업·비정규직·양극화',
    ],
    examples: [
      '금 모으기 ≠ 국채 보상·물산 장려',
      '노사정=김대중 ≠ 청문회',
      '조기 상환=성공 ≠ 실패',
    ],
    mustRemember: [
      '외환 위기를 넘긴 구조 조정의 정부는 김대중 정부입니다.',
      '[조심하기] 금 모으기는 1998년의 운동입니다. 국채 보상이 아닙니다.',
      '조기 상환은 성공했으나 비정규직과 양극화가 남았습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-461-02-M-1',
        question: '강도 높은 구조 조정으로 구제 금융을 앞당겨 갚은 정부는?',
        choices: [
          '김대중 정부',
          '김영삼 정부',
          '박정희 정부',
          '전두환 정부',
        ],
        correctIndex: 0,
        whyPoints:
            '극복=김대중.\n'
            '신청=김영삼.',
        why:
            '부실 기업과 은행을 통폐합하고 공적 자금을 넣은 정부입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '1인 가구·다문화·외국인 근로자=증가',
      '청년 실업·비정규직·양극화=심화',
      '한류=1990년대 드라마 / 월드컵 2002·평창 2018',
    ],
    examples: [
      '1인 가구 ≠ 감소',
      '다문화 가정 ≠ 감소',
      '한류 ≠ 청년 문화',
    ],
    mustRemember: [
      '1인 가구와 다문화 가정은 늘고 있습니다.',
      '외환 위기 이후 비정규직과 양극화가 심화되었습니다.',
      '한류는 1990년대 드라마를 중심으로 본격화했습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-461-03-M-1',
        question: '산업화·도시화 이후 가족 형태의 변화로 알맞은 것은?',
        choices: [
          '핵가족과 1인 가구가 증가하였다',
          '1인 가구가 급속히 줄어들었다',
          '대가족만 남았다',
          '가족이 모두 농촌으로 돌아갔다',
        ],
        correctIndex: 0,
        whyPoints:
            '1인 가구=증가.\n'
            '줄어들었다로 읽으면 반대.',
        why:
            '작아진 집과 늘어난 나이가 같은 사회의 모습입니다.',
      ),
    ],
  );
}
