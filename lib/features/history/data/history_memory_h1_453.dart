import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 453 암기.
class HistoryMemoryH1453 {
  HistoryMemoryH1453._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-453-01' => _t01,
    'HST1-453-02' => _t02,
    'HST1-453-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '박종철 고문 → 4·13 호헌 → 이한열 → 6·10 → 6·29',
      '구호=호헌 철폐·독재 타도·직선제',
      '개헌=5년 단임 직선',
    ],
    examples: [
      '박종철 ≠ 이한열',
      '호헌 ≠ 6·29',
      '6월 ≠ 5·18 계엄 철폐',
    ],
    mustRemember: [
      '박종철은 고문으로 숨졌고, 이한열은 최루탄에 쓰러졌습니다.',
      '4·13 호헌은 간선 유지, 6·29는 직선제 수용입니다.',
      '6월 항쟁의 결과 헌법은 5년 단임 직선제입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-453-01-M-1',
        question: '1987년 경찰 고문으로 목숨을 잃은 서울대생은?',
        choices: [
          '박종철',
          '이한열',
          '전태일',
          '김주열',
        ],
        correctIndex: 0,
        whyPoints:
            '박종철=고문치사.\n'
            '이한열=최루탄.',
        why:
            '경찰의 은폐 시도가 드러나면서 6월 민주 항쟁으로 이어지는 계기가 되었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '노태우=북방 외교·올림픽·3당 합당·유엔 동시 가입',
      '김영삼=실명제·지방 자치 전면·바로 세우기',
      '지방 자치 부분=노태우 / 전면=김영삼',
    ],
    examples: [
      '북방 외교 ≠ 김영삼',
      '실명제 ≠ 노태우',
      '햇볕 ≠ 문민',
    ],
    mustRemember: [
      '북방 외교와 서울 올림픽은 노태우 정부입니다.',
      '금융 실명제와 지방 자치 전면은 김영삼 정부입니다.',
      '역사 바로 세우기로 전두환·노태우가 재판받았습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-453-02-M-1',
        question: '소련·중국 등 사회주의 국가와 외교를 연 북방 외교의 정부는?',
        choices: [
          '노태우 정부',
          '김영삼 정부',
          '이승만 정부',
          '대한 제국',
        ],
        correctIndex: 0,
        whyPoints:
            '북방 외교=노태우.\n'
            '실명제=김영삼.',
        why:
            '서울 올림픽과 남북 유엔 동시 가입도 같은 정부의 자리입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '1997 김대중=첫 평화적 정권 교체',
      '박근혜=현직 대통령 파면 / 문재인=세 번째 교체',
      '1991 의회·1995 단체장=지방 자치 전면',
    ],
    examples: [
      '첫 교체=김대중 ≠ 노무현',
      '파면=박근혜 ≠ 이명박',
      '하나회 해체=김영삼 ≠ 노무현',
    ],
    mustRemember: [
      '1997년 김대중 당선이 첫 여야 평화적 정권 교체입니다.',
      '헌정 사상 첫 현직 대통령 파면은 박근혜입니다.',
      '지방 자치 전면 실시는 김영삼 정부입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-453-03-M-1',
        question: '1997년 대선의 의미로 알맞은 것은?',
        choices: [
          '처음으로 여야 간 평화적 정권 교체가 이루어졌다',
          '유신이 시작되었다',
          '5·16이 재연되었다',
          '간선제가 부활하였다',
        ],
        correctIndex: 0,
        whyPoints:
            '김대중 당선=첫 교체.\n'
            '노무현=참여 정부.',
        why:
            '투표로 여야가 자리를 바꾼 헌정의 이정표입니다.',
      ),
    ],
  );
}
