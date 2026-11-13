import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 231 암기.
class HistoryMemoryH1231 {
  HistoryMemoryH1231._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-231-01' => _t01,
    'HST1-231-02' => _t02,
    'HST1-231-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '최시형=2대 교주·포접제, 최제우=교조 신원',
      '공주·삼례=종교, 보은·금구=종교+정치',
      '면직물 유입 + 곡물 유출 → 반일',
    ],
    examples: [
      '인내천·외세 배척 → 삼남 교세',
      '삼정·탐관오리 = 농촌 동요',
    ],
    mustRemember: [
      '[조심하기] 교세를 키운 손은 최시형입니다. 최제우가 아닙니다.',
      '공주·삼례는 종교, 보은·금구는 종교에 정치를 더한 집회입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-231-01-M-1',
        question: '개항 이후 농민의 반감을 키운 경제 침탈로 알맞은 것은?',
        choices: [
          '값싼 영국산 면직물 유입과 일본의 곡물 유출',
          '당백전 발행',
          '척화비 건립',
          '거문도 점령',
        ],
        correctIndex: 0,
        whyPoints:
            '면직물=수공업 타격.\n'
            '곡물 유출=식량 부족.',
        why:
            '외국산 면직물 유입과 곡물 유출로 국내 수공업과 농촌 경제가 불안해졌습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '고부=조병갑·만석보·전봉준, 군수=박원명, 안핵사=이용태',
      '1차=무장·백산·황토현·황룡촌·전주 → 전주 화약',
      '집강소 ≠ 교정청',
    ],
    examples: [
      '청=아산만, 일본=인천(톈진 조약)',
      '폐정 개혁안 = 신분·세금·토지',
    ],
    mustRemember: [
      '[조심하기] 안핵사는 이용태입니다. 박원명이 아닙니다.',
      '[조심하기] 농민 자치는 집강소입니다. 교정청이 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-231-02-M-1',
        question: '고부 농민 봉기의 직접 배경으로 옳은 것은?',
        choices: [
          '군수 조병갑의 탐학과 만석보 수탈',
          '일본의 경복궁 점령',
          '영국의 거문도 점령',
          '갑신정변',
        ],
        correctIndex: 0,
        whyPoints:
            '조병갑.\n'
            '만석보=물세.\n'
            '전봉준.',
        why:
            '조병갑이 기존 보가 있는데도 만석보를 새로 쌓게 하고 물세를 거둔 일이 고부 봉기의 배경입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '2차=일본 경복궁, 남접 전봉준 + 북접 손병희 → 우금치 패배',
      '반봉건·반외세, 갑오에 영향, 의병 계승',
      '한계=근대 설계 부재',
    ],
    examples: [
      '1차=탐학·탄압, 2차=외세',
      '우금치 ≠ 승리',
    ],
    mustRemember: [
      '[조심하기] 2차 봉기의 불씨는 일본의 경복궁 점령입니다. 청이 아닙니다.',
      '남접은 전봉준, 북접은 손병희입니다.',
      '[조심하기] 우금치는 패배입니다. 승리가 아닙니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-231-03-M-1',
        question: '제2차 동학 농민 운동의 배경으로 옳은 것은?',
        choices: [
          '일본이 경복궁을 점령하고 내정을 간섭해서',
          '청이 경복궁을 점령해서',
          '안핵사 이용태의 탄압만으로',
          '조병갑이 만석보를 쌓아서',
        ],
        correctIndex: 0,
        whyPoints:
            '2차=일본.\n'
            '1차=이용태.\n'
            '고부=조병갑.',
        why:
            '일본군의 경복궁 점령과 내정 간섭이 제2차 봉기의 배경입니다. 청군이 경복궁을 점령한 사건이 아닙니다.',
      ),
    ],
  );
}
