import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2411 {
  HistoryMemoryH2411._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
        'HST2-411-01' => _fd,
        'HST2-411-02' => _gv,
        'HST2-411-03' => _dp,
        _ => null,
      };

  static const _fd = ScienceMemoryPack(
    formulas: [
      '1388 위화도, 1391 과전법, 1392 건국, 1394 한양',
      '호패법=태종. 경국대전=성종. 직전법=세조',
    ],
    examples: [
      '6조 직계제, 사병 철폐',
      '세종: 집현전, 4군 6진, 훈민정음',
    ],
    mustRemember: [
      '호패법은 태종의 일이지 세종의 일이 아니다',
      '세조는 집현전을 폐지하고 경연을 닫았다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-411-01-M-1',
        question: '호패법을 실시한 왕은?',
        choices: ['세종', '태종', '세조', '성종'],
        correctIndex: 1,
        whyPoints:
            '호패법 = 태종.\n'
            '세종 = 집현전·훈민정음.',
        why:
            '태종은 16세 이상 남자에게 호패를 차게 해 인구를 파악하고 세금과 군역을 매기는 데 썼습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-411-01-M-2',
        question: '조선 건국에 앞장서고 『조선경국전』을 지어 통치 기틀을 마련한 인물은?',
        choices: [
          '정도전',
          '이방원',
          '정몽주',
          '하륜',
        ],
        correctIndex: 0,
        whyPoints:
            '정도전 = 『조선경국전』, 한양 설계.',
        why:
            '민본과 재상 중심 정치를 내세웠습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-411-01-M-3',
        question: '6조 직계제를 실시하고 사병을 없앤 왕은?',
        choices: [
          '세종',
          '태조',
          '성종',
          '태종',
        ],
        correctIndex: 3,
        whyPoints:
            '태종 = 6조 직계제·사병 혁파·호패법.',
        why:
            '왕권을 강화하는 정책을 폈습니다.',
      ),
    ],
  );

  static const _gv = ScienceMemoryPack(
    formulas: [
      '의정부=3정승, 6조=집행, 3사=사헌·사간·홍문',
      '관찰사=도, 수령=군현. 군역 16~60세 양인 남자',
    ],
    examples: [
      '유향소=양반 자치, 향리 감찰',
      '봉수·역참·조운, 5위',
    ],
    mustRemember: [
      '관찰사와 수령의 자리를 바꾸면 틀린다',
      '3사는 왕권과 신권의 조화를 노린다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-411-02-M-1',
        question: '도에 파견되어 수령을 감독한 관리는?',
        choices: ['수령', '향리', '관찰사', '승지'],
        correctIndex: 2,
        whyPoints:
            '관찰사 = 도.\n'
            '수령 = 군현.',
        why:
            '관찰사는 8도에 파견되어 도 안의 수령을 감독했습니다. 수령은 각 군현을 다스린 지방관입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-411-02-M-2',
        question: '조선에서 국정을 총괄한 최고 기관은?',
        choices: [
          '의정부',
          '승정원',
          '사간원',
          '홍문관',
        ],
        correctIndex: 0,
        whyPoints:
            '의정부 = 최고 기관(3정승).',
        why:
            '승정원은 왕명 출납, 사간원은 간쟁을 맡았습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-411-02-M-3',
        question: '사헌부·사간원·홍문관을 함께 부르는 말은?',
        choices: [
          '6조',
          '삼사',
          '양사',
          '3정승',
        ],
        correctIndex: 1,
        whyPoints:
            '삼사 = 언론 기능, 권력 독점 견제.',
        why:
            '양사는 사헌부와 사간원 두 곳만 이릅니다.',
      ),
    ],
  );

  static const _dp = ScienceMemoryPack(
    formulas: [
      '성균관=최고 교육. 사대=명, 교린=여진·일본',
      '여진=4군 6진·무역소. 일본=쓰시마·3포',
    ],
    examples: [
      '음서는 줄고 고위직이 어렵다',
      '건국 초 명과 대립, 태종 이후 친선',
    ],
    mustRemember: [
      '일본 회유는 3포이지 무역소가 아니다',
      '4군 6진은 세종의 여진 강경책이다',
    ],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-411-03-M-1',
        question: '일본에 연 세 포구 정책은?',
        choices: ['3포 개항', '무역소', '4군 6진', '호패법'],
        correctIndex: 0,
        whyPoints:
            '일본 회유 = 3포.\n'
            '여진 회유 = 무역소.',
        why:
            '조선은 일본에 부산포·제포·염포의 세 포구를 열어 제한된 무역을 허락했습니다. 무역소는 여진과 교역하던 곳입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-411-03-M-2',
        question: '조선이 명과의 관계에서 내세운 정책은?',
        choices: [
          '쇄국',
          '교린',
          '북벌',
          '사대',
        ],
        correctIndex: 3,
        whyPoints:
            '명 = 사대, 여진·일본 = 교린.',
        why:
            '사대는 큰 나라를 섬겨 안정을 얻는 실리 외교였습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-411-03-M-3',
        question: '세종 때 압록강·두만강 유역에 설치해 국경을 넓힌 것은?',
        choices: [
          '삼포',
          '강동 6주',
          '4군 6진',
          '동북 9성',
        ],
        correctIndex: 2,
        whyPoints:
            '4군(최윤덕)·6진(김종서).',
        why:
            '오늘날 국경선의 기본 틀이 이때 갖추어졌습니다.',
      ),
    ],
  );
}
