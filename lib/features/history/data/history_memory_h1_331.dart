import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 331 암기.
class HistoryMemoryH1331 {
  HistoryMemoryH1331._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-331-01' => _t01,
    'HST1-331-02' => _t02,
    'HST1-331-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '봉오동(1920)=홍범도 대한 독립군 등 연합',
      '훈춘 사건=청산리의 구실',
      '청산리(1920)=김좌진 북로 군정서 + 홍범도 ≠ 서로 군정서',
    ],
    examples: [
      '봉오동 ≠ 김좌진의 단독',
      '국내 진공 ≠ 국내 비밀 결사',
    ],
    mustRemember: [
      '[조심하기] 봉오동의 주인공은 홍범도입니다. 김좌진이 아닙니다.',
      '[조심하기] 청산리의 주체는 북로 군정서입니다. 서로 군정서가 아닙니다.',
      '[조심하기] 훈춘 사건은 청산리의 구실입니다. 봉오동의 원인이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-331-01-M-1',
        question: '봉오동에서 일본군을 이긴 독립군의 중심으로 알맞은 것은?',
        choices: [
          '홍범도의 대한 독립군 등 연합',
          '김좌진의 북로 군정서',
          '지청천의 한국광복군',
          '임병찬의 독립 의군부',
        ],
        correctIndex: 0,
        whyPoints:
            '봉오동=홍범도.\n'
            '청산리=김좌진.',
        why:
            '1920년 정규군을 상대로 이긴 첫 큰 싸움입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '간도 참변=일본군 학살 / 자유시=러시아 적군',
      '3부=참의부·정의부·신민부 ≠ 국민부',
      '미쓰야(1925)→국민부(남)·혁신 의회(북)',
    ],
    examples: [
      '신민부 ≠ 신민회',
      '한국 독립군 ≠ 한국광복군',
    ],
    mustRemember: [
      '[조심하기] 간도 참변은 일본군의 학살입니다. 자유시가 아닙니다.',
      '[조심하기] 3부는 참의부·정의부·신민부입니다. 국민부가 아닙니다.',
      '미쓰야 협정은 1925년 일제와 만주 군벌이 맺은 협정입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-331-02-M-1',
        question: '청산리를 전후하여 일본군이 간도 한인 마을을 학살한 일은?',
        choices: [
          '간도 참변',
          '자유시 참변',
          '제암리 학살',
          '만보산 사건',
        ],
        correctIndex: 0,
        whyPoints:
            '간도=일본군.\n'
            '자유시=러시아 적군.',
        why:
            '봉오동·청산리 전투 이후 일본군이 한인 사회를 탄압한 사건입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '의열단(1919)=김원봉·지린, 신채호 조선 혁명 선언',
      '김익상=총독부 / 김상옥=종로 / 나석주=동척',
      '한인 애국단(1931)=김구, 이봉창·윤봉길',
    ],
    examples: [
      '조선 혁명 선언 ≠ 한인 애국단',
      '윤봉길 ≠ 의열단',
    ],
    mustRemember: [
      '[조심하기] 의열단은 김원봉입니다. 김구가 아닙니다.',
      '『조선 혁명 선언』은 의열단의 지침입니다.',
      '[조심하기] 윤봉길의 의거는 한인 애국단입니다. 의열단이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-331-03-M-1',
        question: '1919년 만주 지린에서 의열단을 조직한 사람은?',
        choices: [
          '김원봉',
          '김구',
          '신채호',
          '나석주',
        ],
        correctIndex: 0,
        whyPoints:
            '김원봉=의열단.\n'
            '김구=한인 애국단.',
        why:
            '김원봉이 조직한 무장 독립운동 단체입니다.',
      ),
    ],
  );
}
