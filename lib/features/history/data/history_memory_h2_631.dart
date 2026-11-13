import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 중등한국사 631 암기.
class HistoryMemoryH2631 {
  HistoryMemoryH2631._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-631-01' => _t01,
    'HST2-631-02' => _t02,
    'HST2-631-03' => _t03,
    _ => null,
  };

  static const _t01 = ScienceMemoryPack(
    formulas: [
      '1917 대동단결, 1919 헌장·헌법',
      '1948. 7. 17 제헌 헌법',
      '민주 공화국, 주권 재민',
    ],
    examples: [
      '임시 의정원·국무원·법원',
      '3·1 정신 계승',
    ],
    mustRemember: [
      '제헌 헌법은 임시 정부의 법통을 잇는다고 전문에 적습니다.',
      '당시 대통령 선출은 간선이었습니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-631-01-M-1',
        question: '1941년 임시 정부 건국 강령의 바탕이 된 조소앙의 사상은?',
        choices: [
          '인내천',
          '삼균주의',
          '실사구시',
          '민족 자결주의',
        ],
        correctIndex: 1,
        whyPoints:
            '삼균주의 = 정치·경제·교육 균등.\n'
            '1941 건국 강령의 바탕.',
        why:
            '조소앙의 삼균주의는 정치·경제·교육의 균등을 내세웠고, 1941년 임시 정부 건국 강령의 바탕이 되어 광복 뒤 국가의 모습에 영향을 주었습니다. 인내천은 동학, 실사구시는 실학, 민족 자결주의는 윌슨의 주장입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-631-01-M-2',
        question: '대한민국 임시 헌장 제1조의 내용은?',
        choices: [
          '대한민국은 입헌 군주제로 함',
          '대한민국은 신탁 통치를 받음',
          '대한민국은 민주 공화제로 함',
          '대한민국은 황제가 통치함',
        ],
        correctIndex: 2,
        whyPoints:
            '임시 헌장(1919. 4) = 민주 공화제.',
        why:
            '우리 역사에서 처음 민주 공화국을 헌법 문서에 적었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-631-01-M-3',
        question: '대한민국 임시 정부가 광복을 앞두고 한 일로 알맞은 것은?',
        choices: [
          '미국과 소련에 신탁 통치를 해 달라고 요청했다',
          '조선 총독부와 손잡았다',
          '대한 제국을 다시 세웠다',
          '한국광복군을 만들어 일본에 맞섰다',
        ],
        correctIndex: 3,
        whyPoints:
            '임시 정부 = 한국광복군(1940) 창설.',
        why:
            '광복 뒤 세울 나라의 모습도 미리 준비했습니다.',
      ),
    ],
  );

  static const _t02 = ScienceMemoryPack(
    formulas: [
      '1952 발췌 개헌 = 직선제',
      '1954 사사오입 = 중임 제한 철폐',
      '조봉암 사형',
    ],
    examples: [
      '2/3 = 136, 찬성 135',
      '전쟁 중 계엄 표결',
    ],
    mustRemember: [
      '2대 총선에서 이승만 지지 세력은 다수가 되지 못했습니다.',
      '사사오입은 한 표가 모자란 개헌입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-631-02-M-1',
        question: '이승만이 정권 연장을 위해 이끈 1950년대의 여당은?',
        choices: [
          '민주당',
          '진보당',
          '한국 독립당',
          '자유당',
        ],
        correctIndex: 3,
        whyPoints:
            '자유당 = 이승만의 여당.\n'
            '집권 연장 = 발췌·사사오입 개헌.',
        why:
            '이승만은 국회에서 지지가 줄자 자유당을 만들어 발췌 개헌과 사사오입 개헌으로 집권을 이어 갔습니다. 민주당은 야당이었고, 진보당은 조봉암이 이끈 혁신 정당이며, 한국 독립당은 김구가 이끈 정당입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-631-02-M-2',
        question: '1952년 전쟁 중 부산에서 대통령 직선제로 바꾼 개헌은?',
        choices: [
          '3선 개헌',
          '발췌 개헌',
          '사사오입 개헌',
          '유신 헌법',
        ],
        correctIndex: 1,
        whyPoints:
            '1952 발췌 개헌 = 직선제.',
        why:
            '국회 간선으로는 재선이 어렵자 계엄 속에서 강제로 통과시켰습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-631-02-M-3',
        question: '사사오입 개헌의 핵심 내용은?',
        choices: [
          '초대 대통령의 중임 제한을 없앴다',
          '대통령을 국회에서 뽑게 했다',
          '대통령 임기를 6년으로 늘리고 연임을 막았다',
          '내각 책임제를 도입했다',
        ],
        correctIndex: 0,
        whyPoints:
            '1954 사사오입 = 초대 대통령 중임 제한 철폐.',
        why:
            '부결 선포 뒤 반올림을 내세워 가결로 뒤집었습니다.',
      ),
    ],
  );

  static const _t03 = ScienceMemoryPack(
    formulas: [
      '3·15 부정 선거 → 김주열 → 4·19 → 4·26 하야',
      '내각제, 총리 장면',
      '시민 혁명의 첫 성공',
    ],
    examples: [
      '교수단 시위 4·25',
      '이기붕 부통령 후보',
    ],
    mustRemember: [
      '4·19는 학생과 시민이 독재를 무너뜨린 첫 혁명입니다.',
      '내각의 총리는 장면입니다. 허정은 과도 내각입니다.',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-631-03-M-1',
        question: '4·19 혁명 때 이승만의 하야를 촉구하는 시국 선언을 발표한 사람들은?',
        choices: [
          '대학 교수단',
          '군인',
          '노동조합',
          '정당 지도자',
        ],
        correctIndex: 0,
        whyPoints:
            '교수단 시국 선언(4.25).\n'
            '4.26. 이승만 하야.',
        why:
            '1960년 4월 25일 대학 교수단이 시국 선언을 발표하고 거리 행진에 나서자 학생과 시민의 투쟁이 더욱 커졌고, 4월 26일 이승만이 하야했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-631-03-M-2',
        question: '4·19 혁명 직후 헌법 개정으로 바뀐 정부 형태는?',
        choices: [
          '유신 체제',
          '내각 책임제와 양원제',
          '대통령 직선제와 단원제',
          '대통령 선거인단 간선제',
        ],
        correctIndex: 1,
        whyPoints:
            '1960. 6 개헌 = 내각 책임제·양원제.',
        why:
            '윤보선은 대통령, 장면은 국무총리로 실권을 맡았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-631-03-M-3',
        question: '4·19 혁명의 역사적 의미로 알맞은 것은?',
        choices: [
          '군인이 정권을 잡은 사건',
          '왕정을 되살린 운동',
          '학생과 시민이 독재 정권을 무너뜨린 민주 혁명',
          '외국 군대가 들어와 정부를 바꾸려고 일으킨 전쟁',
        ],
        correctIndex: 2,
        whyPoints:
            '4·19 = 학생·시민의 민주 혁명.',
        why:
            '현행 헌법 전문도 4·19 민주 이념을 계승한다고 밝히고 있습니다.',
      ),
    ],
  );
}
