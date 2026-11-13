import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2313 {
  HistoryMemoryH2313._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-313-01' => _mb,
    'HST2-313-02' => _coup,
    'HST2-313-03' => _up,
    _ => null,
  };

  static const _mb = ScienceMemoryPack(
    formulas: ['문벌=혼인·음서·공음전. 이자겸 1126, 묘청 1135', '서경=풍수·칭제건원, 진압=김부식'],
    examples: ['경원 이씨, 경주 김씨', '대화궁, 대위·천개'],
    mustRemember: ['묘청의 난을 진압한 것은 김부식이지 이자겸이 아니다', '칭제건원은 황제와 독자 연호이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-313-01-M-1',
        question: '이자겸의 난이 일어난 해는?',
        choices: ['918', '1126', '1135', '1170'],
        correctIndex: 1,
        whyPoints:
            '이자겸의 난 = 1126.\n'
            '묘청의 난 = 1135. 진압=김부식.',
        why:
            '이자겸의 난은 1126년에 일어났습니다. 1135년은 묘청이 서경에서 난을 일으킨 해입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-313-01-M-2',
        question: '묘청이 서경 천도를 주장하며 내세운 것은?',
        choices: [
          '금에 대한 사대와 개경 중심 정치',
          '개경 귀족을 우대하는 정책',
          '금나라 정벌과 칭제 건원',
          '송과 외교를 끊자는 주장',
        ],
        correctIndex: 2,
        whyPoints:
            '묘청 = 서경 천도·칭제 건원·금 정벌.',
        why:
            '김부식 등 개경 세력의 반대로 실패하자 서경에서 난을 일으켰습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-313-01-M-3',
        question: '인종의 명으로 김부식이 쓴, 현존하는 가장 오래된 역사서는?',
        choices: [
          '『삼국사기』',
          '『삼국유사』',
          '『제왕운기』',
          '『동명왕편』',
        ],
        correctIndex: 0,
        whyPoints:
            '김부식 = 『삼국사기』.\n'
            '일연 = 『삼국유사』.',
        why:
            '김부식은 묘청의 난을 진압한 뒤 인종의 명으로 『삼국사기』를 썼습니다. 『삼국유사』는 일연, 『제왕운기』는 이승휴, 『동명왕편』은 이규보가 쓴 책입니다.',
      ),
    ],
  );

  static const _coup = ScienceMemoryPack(
    formulas: ['1170 정중부·이의방, 중방', '최충헌 4대 60년, 교정도감'],
    examples: ['고위 관직·군 지휘권·토지 분배에서 무신 차별', '봉사 10조는 실천하지 않음'],
    mustRemember: ['정변의 무신은 이의방이지 이의민이 아니다', '중방은 무신 회의 기구이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-313-02-M-1',
        question: '무신 정변의 해는?',
        choices: ['936', '1126', '1135', '1170'],
        correctIndex: 3,
        whyPoints:
            '무신 정변 = 1170, 정중부·이의방.\n'
            '1126 이자겸, 1135 묘청.',
        why:
            '1170년 정중부 등 무신들이 문신 중심 정치와 차별에 반발해 정변을 일으켰습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-313-02-M-2',
        question: '무신 정변이 일어난 배경으로 알맞은 것은?',
        choices: [
          '무신에 대한 차별과 하급 군인의 불만',
          '과거제의 폐지',
          '승려들이 정치에 나서는 것을 막으려는 왕의 뜻',
          '몽골의 침입',
        ],
        correctIndex: 0,
        whyPoints:
            '무신 정변(1170) = 무신 차별.',
        why:
            '문신 중심의 정치에서 무신은 승진과 대우에서 차별을 받았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-313-02-M-3',
        question: '최충헌이 정권을 잡은 뒤 설치한 최고 권력 기구는?',
        choices: [
          '정방',
          '도방',
          '교정도감',
          '중방',
        ],
        correctIndex: 2,
        whyPoints:
            '교정도감 = 최씨 정권 최고 기구.',
        why:
            '도방은 사병 집단, 정방은 최우가 만든 인사 기구입니다.',
      ),
    ],
  );

  static const _up = ScienceMemoryPack(
    formulas: ['도방(사병), 정방(인사), 서방(문인), 삼별초', '망이·망소이=명학소, 만적=개경 노비'],
    examples: ['김사미·효심=경상도, 삼국 부흥=평양·경주·담양', '정방이지 중방이 아니다'],
    mustRemember: ['최우의 인사 기구는 정방이지 중방이 아니다', '명학소 봉기는 망이·망소이이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-313-03-M-1',
        question: '최우의 인사 기구는?',
        choices: ['중방', '서방', '정방', '도방'],
        correctIndex: 2,
        whyPoints:
            '정방 = 최우, 인사.\n'
            '중방 = 무신 회의.',
        why:
            '최우는 자기 집에 정방을 두고 관리 임명을 마음대로 했습니다. 중방은 무신 정변 직후의 무신 회의 기구입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-313-03-M-2',
        question: '최씨 정권의 사병 성격을 띤 군사 조직으로, 몽골과 끝까지 싸운 부대는?',
        choices: [
          '광군',
          '삼별초',
          '별무반',
          '속오군',
        ],
        correctIndex: 1,
        whyPoints:
            '삼별초 = 좌별초·우별초·신의군.',
        why:
            '몽골과 강화한 뒤에도 진도·제주도로 옮겨 항쟁했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-313-03-M-3',
        question: '“왕후장상의 씨가 따로 있겠는가”라며 신분 해방을 꾀한 노비는?',
        choices: [
          '만적',
          '효심',
          '김사미',
          '망이·망소이',
        ],
        correctIndex: 0,
        whyPoints:
            '만적의 난(1198) = 신분 해방.',
        why:
            '최충헌의 노비 만적은 신분은 타고나는 것이 아니라며 개경에서 신분 해방을 꾀했습니다. 망이·망소이는 공주 명학소에서 봉기했습니다.',
      ),
    ],
  );
}
