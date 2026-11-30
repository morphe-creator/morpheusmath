import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 111 암기.
class HistoryMemoryH1111 {
  HistoryMemoryH1111._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-111-01' => _t01,
    'HST1-111-02' => _t02,
    'HST1-111-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '구석기 = 뗀석기, 동굴·막집, 이동',
      '신석기 = 간석기, 움집, 빗살무늬 토기',
      '민무늬 토기 = 청동기',
      '애니미즘 ≠ 토테미즘',
    ],
    examples: [
      '빗살무늬 토기, 가락바퀴',
      '유적지는 주로 해안·강가',
    ],
    mustRemember: [
      '[조심하기] 구석기의 사냥 도구는 뗀석기입니다. 간석기가 아닙니다.',
      '자연물·자연 현상의 영혼을 믿는 일은 애니미즘입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-111-01-M-1',
        question: '구석기 사람들이 짐승을 사냥할 때 쓴 돌 도구는?',
        choices: [
          '간석기',
          '뗀석기',
          '비파형 동검',
          '세형 동검',
        ],
        correctIndex: 1,
        whyPoints:
            '구석기 = 뗀석기.\n'
            '간석기는 신석기입니다.',
        why:
            '돌을 깨서 날을 세운 뗀석기와 뼈 도구로 사냥했습니다. 간석기는 돌을 갈아 만든 신석기의 도구입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '청동 = 무기·제기, 농기구 = 간석기, 민무늬 토기',
      '고조선 범위 = 비파형 동검·탁자식 고인돌·미송리식 토기',
      '8조법 절도 = 노비 (12배는 부여)',
    ],
    examples: [
      '다호리 붓 = 한자',
      '위만 = 한·진 중계 무역',
    ],
    mustRemember: [
      '청동기 농기구는 간석기입니다. 철기 시대에 철제 농기구가 퍼집니다.',
      '고조선에서 도둑질한 자는 노비가 됩니다. 12배 배상은 부여의 법입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-111-02-M-1',
        question: '청동기 시대 지배층의 대표 무덤은?',
        choices: [
          '움집',
          '고인돌',
          '굴식 돌방무덤',
          '벽돌무덤',
        ],
        correctIndex: 1,
        whyPoints:
            '고인돌 = 청동기 지배층.',
        why:
            '거대한 돌을 올리려면 많은 인력이 필요합니다. 부와 권력의 크기를 보여 주는 무덤입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '부여 영고 12월, 고구려 동맹 10월, 동예 무천 10월, 삼한 5·10월',
      '1책 12법 = 부여, 책화 = 동예, 민며느리 = 옥저',
      '삼한 = 제정 분리, 철 = 변한',
    ],
    examples: [
      '사출도 = 마·우·저·구',
      '서옥제 = 고구려',
    ],
    mustRemember: [
      '[조심하기] 삼한은 소도를 둔 제정 분리 사회입니다. 제정일치가 아닙니다.',
      '철을 낙랑·왜에 보낸 쪽은 변한입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-111-03-M-1',
        question: '부여에서 가축 이름을 딴 대가의 이름으로 알맞은 것은?',
        choices: [
          '마가·우가·저가·구가',
          '상대등·시중·병부',
          '6좌평·16관등',
          '천군·신지·읍군',
        ],
        correctIndex: 0,
        whyPoints:
            '사출도 = 마·우·저·구.',
        why:
            '왕을 내는 부족과 네 가축 부족이 연맹한 나라입니다.',
      ),
    ],
  );
}
