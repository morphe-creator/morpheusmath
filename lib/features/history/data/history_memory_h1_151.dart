import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 151 암기.
class HistoryMemoryH1151 {
  HistoryMemoryH1151._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-151-01' => _t01,
    'HST1-151-02' => _t02,
    'HST1-151-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '과전법 = 수조권, 직전법 = 세조',
      '6조 직계제 = 태종·세조, 의정부 서사제 = 세종',
      '경국대전 시작 = 세조, 완성 = 성종',
    ],
    examples: [
      '호패법 = 태종, 집현전 = 세종, 홍문관 = 성종',
      '정도전 = 재상 중심, 태종 = 국왕 중심',
    ],
    mustRemember: [
      '[조심하기] 태종은 6조 직계제입니다. 의정부 서사제가 아닙니다.',
      '[조심하기] 직전법은 세조입니다. 태종이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-151-01-M-1',
        question: '이성계와 급진파가 경제적 실권을 잡은 제도는?',
        choices: [
          '과전법',
          '직전법',
          '전시과',
          '녹읍',
        ],
        correctIndex: 0,
        whyPoints:
            '과전법 = 경기 수조권.\n'
            '직전법 = 세조, 현직만.',
        why:
            '땅을 준 소유권이 아니라 세금을 거둘 권리입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '의정부 = 총괄, 6조 = 집행',
      '3사 = 사헌부·사간원·홍문관',
      '승정원 = 비서, 의금부 = 사법',
    ],
    examples: [
      '3사 ≠ 고려 삼사(회계)',
      '성균관 ≠ 국자감',
    ],
    mustRemember: [
      '[조심하기] 조선의 3사는 사헌부·사간원·홍문관입니다. 고려의 삼사(회계)가 아닙니다.',
      '승정원과 의금부는 왕권을 뒷받침합니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-151-02-M-1',
        question: '3정승이 국정을 총괄하고, 실무를 집행한 기구의 짝은?',
        choices: [
          '의정부와 6조',
          '6조와 의정부',
          '승정원과 의금부',
          '사헌부와 사간원',
        ],
        correctIndex: 0,
        whyPoints:
            '의정부 = 총괄.\n'
            '6조 = 집행.',
        why:
            '자리가 바뀌면 재상과 실무가 뒤바뀝니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '관찰사 = 도, 수령 = 군현',
      '봉수 = 위급, 역참 = 통신, 조운 = 세곡',
      '과거 = 문·무·잡과, 음서 축소',
    ],
    examples: [
      '유향소 = 사족, 향리 = 실무',
      '5위 = 중앙, 진관 = 세조 이후 지방',
    ],
    mustRemember: [
      '관찰사는 도에, 수령은 군현에 갑니다.',
      '[조심하기] 조선 과거는 문과·무과·잡과입니다. 승과가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-151-03-M-1',
        question: '관찰사와 수령의 자리로 알맞은 것은?',
        choices: [
          '관찰사는 도에, 수령은 군현에 파견했다',
          '관찰사는 군현에, 수령은 도에 파견했다',
          '둘 다 한성부에만 두었다',
          '둘 다 향·부곡·소에만 두었다',
        ],
        correctIndex: 0,
        whyPoints:
            '관찰사 = 도.\n'
            '수령 = 군현.',
        why:
            '향·부곡·소는 일반 군현으로 올렸습니다.',
      ),
    ],
  );
}
