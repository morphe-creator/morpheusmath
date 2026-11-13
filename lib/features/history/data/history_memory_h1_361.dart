import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 361 암기.
class HistoryMemoryH1361 {
  HistoryMemoryH1361._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-361-01' => _t01,
    'HST1-361-02' => _t02,
    'HST1-361-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '만보산 1931=배척 / 만주 사변 1931=연합의 문',
      '남=국민부·조선 혁명군·양세봉',
      '북=혁신 의회·한국 독립군·지청천',
    ],
    examples: [
      '한·중 연합 ≠ 만보산',
      '연합 시작 ≠ 중·일 전쟁 1937',
      '봉오동=앞 장',
    ],
    mustRemember: [
      '[조심하기] 한·중 연합의 문은 만주 사변입니다. 만보산이 아닙니다.',
      '조선 혁명군은 남만주, 한국 독립군은 북만주입니다.',
      '[조심하기] 한·중 연합의 시작은 중·일 전쟁이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-361-01-M-1',
        question: '1931년 한국인과 중국인이 서로를 밀치게 된 사건은?',
        choices: [
          '만보산 사건',
          '만주 사변',
          '훈춘 사건',
          '자유시 참변',
        ],
        correctIndex: 0,
        whyPoints:
            '만보산=배척.\n'
            '만주 사변=연합의 문.',
        why:
            '일제가 한·중 민족 간 갈등을 조장한 사건입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '조선 혁명군=양세봉·남·의용군·영릉가',
      '한국 독립군=지청천·북·호로군·대전자령(1933)',
      '한국 독립군 ≠ 한국광복군',
    ],
    examples: [
      '영릉가 ≠ 쌍성보',
      '의용군 ≠ 호로군',
      '김원봉=관내 다음 장',
    ],
    mustRemember: [
      '영릉가는 양세봉의 조선 혁명군입니다.',
      '대전자령은 지청천의 한국 독립군입니다.',
      '[조심하기] 한국 독립군은 한국광복군이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-361-02-M-1',
        question: '남만주에서 중국 의용군과 연합한 부대는?',
        choices: [
          '양세봉의 조선 혁명군',
          '지청천의 한국 독립군',
          '김좌진의 북로 군정서',
          '이봉창의 한인 애국단',
        ],
        correctIndex: 0,
        whyPoints:
            '양세봉=남·의용군.\n'
            '지청천=북·호로군.',
        why:
            '영릉가 전투로 이어진 남만주 한·중 연합 작전입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '동북 인민 혁명군 1933 → 동북 항일 연군 1936',
      '조국 광복회 1936 ≠ 신간회',
      '보천보 1937 ≠ 봉오동 1920',
    ],
    examples: [
      '유격 ≠ 조선 혁명군',
      '보천보=국내 습격',
      '연해주 이동=대공세 뒤',
    ],
    mustRemember: [
      '동북 항일 연군은 1936년 확대된 유격대입니다.',
      '[조심하기] 보천보는 1937년입니다. 봉오동이 아닙니다.',
      '[조심하기] 조국 광복회는 신간회가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-361-03-M-1',
        question: '1936년 동북 인민 혁명군을 확대한 유격대는?',
        choices: [
          '동북 항일 연군',
          '조선 혁명군',
          '한국광복군',
          '북로 군정서',
        ],
        correctIndex: 0,
        whyPoints:
            '연군 1936.\n'
            '조선 혁명군=양세봉.',
        why:
            '중국 공산당이 중심에 선 무장입니다.',
      ),
    ],
  );
}
