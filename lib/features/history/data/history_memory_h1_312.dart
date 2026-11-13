import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 312 암기.
class HistoryMemoryH1312 {
  HistoryMemoryH1312._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-312-01' => _t01,
    'HST1-312-02' => _t02,
    'HST1-312-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '3·1 후 문화 통치=민족 분열 ≠ 민족 말살',
      '문관 총독 규정 ≠ 실제 임명(0명)',
      '보통 경찰(겉) + 경찰 확대·고등 경찰·치안 유지법(속)',
    ],
    examples: [
      '태형·제복 폐지',
      '조선일보·동아일보 + 검열',
    ],
    mustRemember: [
      '[조심하기] 문화 통치의 본질은 민족 분열입니다. 민족 말살이 아닙니다.',
      '문관 총독은 한 명도 임명되지 않았습니다.',
      '겉은 보통 경찰이지만 경찰 규모는 커집니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-312-01-M-1',
        question: '3·1 운동 이후 일제가 내건 통치의 이름은?',
        choices: [
          '문화 통치',
          '무단 통치의 강화',
          '통감부의 부활',
          '황국 신민화',
        ],
        correctIndex: 0,
        whyPoints:
            '문화 통치=1920년대.\n'
            '본질=분열.',
        why:
            '통치 방식을 일부 완화한 것처럼 보였지만 식민 지배는 계속되었습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '부·면 협의회=자문 ≠ 의결·조선 의회',
      '교육 확대 표방 ≠ 취학률 평등',
      '민족 개조론·자치론·참정권론 → 분열',
    ],
    examples: [
      '친일 단체 후원',
      '제한된 자유 + 항일 탄압',
    ],
    mustRemember: [
      '지방 협의회는 의결권이 없는 자문입니다.',
      '[조심하기] 문관 총독·참정권 보장은 표방이지 사실이 아닙니다.',
      '[조심하기] 문화 통치는 완전한 자유가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-312-02-M-1',
        question: '부·면 협의회·도 평의회의 성격으로 알맞은 것은?',
        choices: [
          '의결권 없는 자문 기구',
          '조선 의회로서 참정권을 보장한 기구',
          '임시 의정원',
          '만민 공동회',
        ],
        correctIndex: 0,
        whyPoints:
            '자문·친일 인사.\n'
            '의결권 없음.',
        why:
            '[조심하기] 지방 자치를 표방한 자문 기구였을 뿐, 조선 의회나 참정권을 보장한 제도가 아닙니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '산미 증식(1920~1934)=이출>증산, 1인당 소비↓',
      '회사령 폐지(1920)=허가→신고 ≠ 허가로 전환',
      '관세 폐지(1923), 신은행령(1928)',
    ],
    examples: [
      '수리 조합비 → 소작농',
      '산미 ≠ 토지 조사',
    ],
    mustRemember: [
      '산미 증식으로 한국인의 식량은 나아지지 않습니다.',
      '[조심하기] 1920년 회사령 폐지는 신고제입니다. 허가제가 아닙니다.',
      '[조심하기] 산미 증식은 1920년대입니다. 토지 조사가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-312-03-M-1',
        question: '일본의 식량 부족을 한국 쌀로 메우려 한 정책은?',
        choices: [
          '산미 증식 계획',
          '토지 조사 사업',
          '남면북양 정책',
          '화폐 정리 사업',
        ],
        correctIndex: 0,
        whyPoints:
            '산미=1920년대.\n'
            '토지 조사=1910년대.',
        why:
            '한국에서 생산한 쌀을 일본으로 반출하려 한 정책입니다.',
      ),
    ],
  );
}
