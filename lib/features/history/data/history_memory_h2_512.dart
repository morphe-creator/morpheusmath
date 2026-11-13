import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 512 암기.
class HistoryMemoryH2512 {
  HistoryMemoryH2512._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-512-01' => _t01,
    'HST2-512-02' => _t02,
    'HST2-512-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '영조 = 탕평파·탕평비·서원 정리',
      '균역법 = 군포 1필',
      '신문고 부활, 청계천 준설, 『속대전』',
    ],
    examples: [
      '산림 부정, 이조 전랑 권한 약화',
      '삼심제 엄격 적용',
    ],
    mustRemember: [
      '영조가 약하게 한 것은 이조 전랑의 권한입니다. 산림의 존재를 부정한 일과 짝으로 읽습니다.',
      '균역법은 영조의 민생 개혁이고, 대동법은 그보다 앞선 공납 개혁입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-512-01-M-1',
        question: '영조가 1746년 펴낸 법전은?',
        choices: [
          '『경국대전』',
          '『대전통편』',
          '『대전회통』',
          '『속대전』',
        ],
        correctIndex: 3,
        whyPoints:
            '영조 = 『속대전』.\n'
            '정조 = 『대전통편』.',
        why:
            '영조는 『경국대전』 이후 바뀐 법령을 정리해 1746년 『속대전』을 펴내 통치 질서를 안정시켰습니다. 『대전통편』은 정조, 『대전회통』은 고종 때 편찬되었고 『경국대전』은 성종 때 완성되었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-512-01-M-2',
        question: '영조가 탕평의 뜻을 알리려고 성균관에 세운 비석은?',
        choices: [
          '탕평비',
          '순수비',
          '척화비',
          '영세 불망비',
        ],
        correctIndex: 0,
        whyPoints:
            '탕평비 = 영조, 성균관.',
        why:
            '붕당의 폐해를 경계하는 내용을 새겼습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-512-01-M-3',
        question: '영조 때 백성의 억울함을 알리게 하려고 다시 설치한 것은?',
        choices: [
          '규장각',
          '신문고',
          '의창',
          '상평창',
        ],
        correctIndex: 1,
        whyPoints:
            '영조 = 신문고 부활, 균역법, 청계천 정비.',
        why:
            '백성을 위한 정책을 함께 펼쳤습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '정조 = 규장각·초계문신·장용영·화성',
      '통공 = 금난전권 폐지(육의전 제외)',
      '남인·소론 등용, 외척 제거',
    ],
    examples: [
      '장용영 ≠ 훈련도감',
      '화성은 사도세자 묘와 함께 읽음',
    ],
    mustRemember: [
      '정조의 친위 부대는 장용영입니다. 훈련도감은 왜란 때의 중앙군입니다.',
      '규장각은 도서관에서 출발해 정책 기구가 됩니다.',
      '붕당을 고르게 쓴 끝이, 정조 사후 세도 정치의 배경이 됩니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-512-02-M-1',
        question: '정조가 규장각 검서관으로 등용한 서얼 출신 실학자는?',
        choices: [
          '박지원',
          '박제가',
          '정약용',
          '홍대용',
        ],
        correctIndex: 1,
        whyPoints:
            '검서관 = 박제가·이덕무 등 서얼.\n'
            '규장각 = 인재 양성 기구.',
        why:
            '정조는 신분보다 능력을 보고 박제가, 이덕무, 유득공, 서이수 같은 서얼 출신 학자를 규장각 검서관으로 등용했습니다. 박지원, 정약용, 홍대용은 서얼이 아닌 양반 출신입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-512-02-M-2',
        question: '정조가 아버지의 묘를 옮기고 정치·군사적 기반으로 삼아 건설한 도시는?',
        choices: [
          '강화도',
          '남한산성',
          '한성',
          '수원 화성',
        ],
        correctIndex: 3,
        whyPoints:
            '수원 화성 = 정조, 정약용 거중기.',
        why:
            '장용영의 외영도 이곳에 두었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-512-02-M-3',
        question: '정조가 만든 국왕 친위 부대는?',
        choices: [
          '장용영',
          '별기군',
          '어영청',
          '훈련도감',
        ],
        correctIndex: 0,
        whyPoints:
            '장용영 = 정조 친위 부대.',
        why:
            '군사적으로 왕권을 뒷받침했습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '세도 = 순조·헌종·철종, 안동 김씨·풍양 조씨',
      '본거지 = 비변사',
      '삼정 = 전정·군정·환곡(환곡이 가장 아픔)',
    ],
    examples: [
      '매관매직, 과거 부정',
      '암행어사는 임시 처방',
    ],
    mustRemember: [
      '세도 가문이 장악한 중심은 의정부가 아니라 비변사입니다.',
      '환곡은 원래 봄의 구호였다가, 높은 이자로 변질됩니다.',
      '죽은 사람과 아이에게 군포를 물린 것이 군정의 문란입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-512-03-M-1',
        question: '세도 정치 시기 1811년 평안도에서 일어난 난은?',
        choices: [
          '홍경래의 난',
          '임술 농민 봉기',
          '동학 농민 운동',
          '만적의 난',
        ],
        correctIndex: 0,
        whyPoints:
            '홍경래의 난 = 1811 평안도.\n'
            '임술 농민 봉기 = 1862 진주.',
        why:
            '세도 정치로 매관매직과 삼정 문란이 심해지고 서북 지역이 차별받자 1811년 홍경래가 평안도에서 난을 일으켰습니다. 임술 농민 봉기는 1862년 진주에서, 동학 농민 운동은 1894년에 일어났고, 만적의 난은 고려 무신 정권 때입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-512-03-M-2',
        question: '세도 정치 시기에 문란해진 세 가지 수취 제도를 묶어 부르는 말은?',
        choices: [
          '삼별초',
          '삼포',
          '삼사',
          '삼정',
        ],
        correctIndex: 3,
        whyPoints:
            '삼정 = 전정·군정·환곡.',
        why:
            '관리의 수탈로 농민의 부담이 매우 커졌습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-512-03-M-3',
        question: '세도 정치 시기 권력을 독점한 대표 가문은?',
        choices: [
          '광산 김씨',
          '청주 한씨',
          '안동 김씨',
          '전주 이씨',
        ],
        correctIndex: 2,
        whyPoints:
            '세도 = 안동 김씨·풍양 조씨.',
        why:
            '몇몇 외척 가문이 비변사를 장악했습니다.',
      ),
    ],
  );
}
