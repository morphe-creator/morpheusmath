import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 고등한국사 471 암기.
class HistoryMemoryH1471 {
  HistoryMemoryH1471._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST1-471-01' => _t01,
    'HST1-471-02' => _t02,
    'HST1-471-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '주체=김일성 / 선군=김정일 / 시장 자율=김정은',
      '1972 북=사회주의 헌법 ≠ 남=유신',
      '1984 합영법 / 2002 7·1 조치',
    ],
    examples: [
      '사회주의 헌법 ≠ 유신 헌법',
      '합영법 ≠ 천리마',
      '자율 확대 ≠ 김정일',
    ],
    mustRemember: [
      '주체사상은 김일성 유일 체제를 받칩니다.',
      '[조심하기] 북한의 1972년 헌법은 사회주의 헌법입니다. 유신이 아닙니다.',
      '선군 정치는 김정일의 통치 방식입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-471-01-M-1',
        question: '김일성 1인 독재를 사상으로 받친 이념은?',
        choices: [
          '주체사상',
          '선군 정치',
          '실학',
          '위정척사',
        ],
        correctIndex: 0,
        whyPoints:
            '주체=김일성.\n'
            '선군=김정일.',
        why:
            '중·소 분쟁 속에서 독자 노선을 내세운 이론입니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1972 7·4=자주·평화·대단결',
      '1991 기본 합의서·유엔 동시 가입=노태우',
      '2000 6·15 김대중 / 2007 10·4 노무현 / 2018 판문점 문재인',
    ],
    examples: [
      '7·4 ≠ 기본 합의서',
      '햇볕=김대중 ≠ 김영삼',
      '천안함=이명박 ≠ 박근혜 개성 폐쇄',
    ],
    mustRemember: [
      '7·4 성명의 세 원칙은 자주·평화·민족적 대단결입니다.',
      '남북 기본 합의서는 1991년 노태우 정부의 최초 공식 합의입니다.',
      '첫 남북 정상 회담은 2000년 김대중 정부입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-471-02-M-1',
        question: '1972년 남북이 합의한 통일 3대 원칙이 담긴 문서는?',
        choices: [
          '7·4 남북 공동 성명',
          '남북 기본 합의서',
          '4·27 판문점 선언',
          '홍범 14조',
        ],
        correctIndex: 0,
        whyPoints:
            '7·4=자주·평화·대단결.\n'
            '기본 합의서=1991.',
        why:
            '처음으로 남북 정부가 통일 원칙에 합의한 성명입니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '독도=러일 전쟁 중 시마네 편입 / 평화선 1952 이승만',
      '동북공정=고조선·고구려·발해',
      '위안부 아시아 연대 1992 / 한·중·일 공동 교재',
    ],
    examples: [
      '평화선=한국 ≠ 일본 편입',
      '동북공정 ≠ 독도',
      '잊기 ≠ 공유',
    ],
    mustRemember: [
      '독도는 러일 전쟁 중 일본이 강제 편입한 우리 고유 영토입니다.',
      '평화선 선언은 이승만 정부가 독도 주권을 밝힌 선언입니다.',
      '동북공정은 고조선·고구려·발해를 중국사로 넣으려 한 사업입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST1-471-03-M-1',
        question: '러일 전쟁 중 일본이 시마네 현에 강제 편입한 우리 영토는?',
        choices: [
          '독도',
          '제주도',
          '백령도',
          '대마도',
        ],
        correctIndex: 0,
        whyPoints:
            '독도 1905 편입.\n'
            '연합국 각서가 일본 영토에서 제외.',
        why:
            '주인이 없는 땅이라는 논리로 가져온 섬입니다.',
      ),
    ],
  );
}
