import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2341 {
  HistoryMemoryH2341._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-341-01' => _life,
    'HST2-341-02' => _rel,
    'HST2-341-03' => _art,
    _ => null,
  };

  static const _life = ScienceMemoryPack(
    formulas: ['양인·천인. 고려 백정=양민 ≠ 조선 백정', '의창=흉년, 상평창=물가, 동서 대비원=의료'],
    examples: ['균분 상속, 출생 순서 호적, 재혼 가능', '친가와 외가를 모두 중시'],
    mustRemember: ['고려의 백정은 농민이지 조선의 천민이 아니다', '의창은 빌려 주고 추수 뒤에 갚는다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-341-01-M-1',
        question: '흉년 구제 창고는?',
        choices: ['상평창', '동서 대비원', '정방', '의창'],
        correctIndex: 3,
        whyPoints:
            '의창 = 흉년 구제.\n'
            '상평창 = 물가, 동서 대비원 = 의료.',
        why:
            '의창은 흉년이 들었을 때 곡식을 빌려주어 백성을 돕던 창고입니다. 상평창은 물가를 안정시키는 기구입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-341-01-M-2',
        question: '고려 시대 향·부곡·소 주민의 처지로 알맞은 것은?',
        choices: [
          '일반 군현민보다 세금 부담이 많았다',
          '과거를 볼 수 없는 노비였다',
          '모두 양반이었다',
          '세금과 군역을 모두 면제받고 특권을 누렸다',
        ],
        correctIndex: 0,
        whyPoints:
            '향·부곡·소 = 특수 행정 구역, 차별.',
        why:
            '법적으로는 양인이지만 거주 이전이 제한되고 부담이 컸습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-341-01-M-3',
        question: '고려 시대 여성의 지위로 알맞은 것은?',
        choices: [
          '제사는 반드시 장남만 지냈다',
          '족보에 아들만 올리고 딸은 뺐다',
          '재산을 아들딸 구별 없이 고르게 상속',
          '여성의 재혼(재가)이 엄격히 금지되었다',
        ],
        correctIndex: 2,
        whyPoints:
            '고려 여성 = 균분 상속, 재가 가능.',
        why:
            '태어난 순서대로 호적에 올리고 제사도 돌아가며 지냈습니다.',
      ),
    ],
  );

  static const _rel = ScienceMemoryPack(
    formulas: ['의천=교종 중심, 지눌=선종 중심', '삼국사기≠삼국유사. 직지=현존하는 가장 오래된 금속 활자본'],
    examples: ['국자감=개경, 향교=지방. 안향이 성리학 소개', '상정고금예문=최초로 알려짐(소실). 하늘·별 제사=도교'],
    mustRemember: ['우리나라에 전하는 가장 오래된 역사서는 삼국사기이다', '의천과 지눌의 통합 축을 바꾸면 틀린다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-341-02-M-1',
        question: '수선사 결사를 모은 승려는?',
        choices: ['의천', '일연', '지눌', '김부식'],
        correctIndex: 2,
        whyPoints:
            '지눌 = 수선사, 선종 중심.\n'
            '의천 = 천태종, 교종 중심.',
        why:
            '지눌은 수선사 결사를 만들어 불교계를 바로잡자고 했고, 선종을 중심으로 교종을 함께 닦자고 했습니다. 의천은 교종을 중심으로 천태종을 열었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-341-02-M-2',
        question: '교종과 선종의 통합을 위해 해동 천태종을 연 승려는?',
        choices: [
          '혜심',
          '지눌',
          '요세',
          '의천',
        ],
        correctIndex: 3,
        whyPoints:
            '의천 = 천태종, 교관겸수.',
        why:
            '의천은 교종을 중심으로 선종을 아우르려고 해동 천태종을 열었습니다. 지눌은 선종을 중심으로 조계종을 키우고 정혜쌍수를 내세웠습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-341-02-M-3',
        question: '김부식이 인종의 명으로 편찬한 현존 가장 오래된 역사서는?',
        choices: [
          '『삼국사기』',
          '『삼국유사』',
          '『동명왕편』',
          '『제왕운기』',
        ],
        correctIndex: 0,
        whyPoints:
            '『삼국사기』(1145) = 김부식, 기전체.',
        why:
            '『삼국유사』는 일연이 원 간섭기에 쓰고 단군 이야기를 실었습니다.',
      ),
    ],
  );

  static const _art = ScienceMemoryPack(
    formulas: ['봉정사 극락전=대표 고려 목조. 경천사=원, 월정사=송', '순청자 11세기, 상감 청자 12세기 중엽'],
    examples: ['관촉사 대형 석불, 나전칠기, 불화 금·은', '주심포·배흘림기둥'],
    mustRemember: ['경천사지 10층 석탑은 원이지 송이 아니다', '상감은 표면을 파고 다른 색 흙을 넣는 기법이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-341-03-M-1',
        question: '상감 기법이 들어간 자기는?',
        choices: ['순청자', '백자', '상감 청자', '토기'],
        correctIndex: 2,
        whyPoints:
            '상감 = 파고 흙을 넣음.\n'
            '순청자 = 11세기.',
        why:
            '상감 청자는 그릇 표면을 파낸 자리에 다른 색의 흙을 메워 무늬를 낸 고려의 독창적인 청자입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-341-03-M-2',
        question: '고려 귀족이 즐겨 쓴 푸른 빛깔의 고급 자기는?',
        choices: [
          '청자',
          '백자',
          '옹기',
          '민무늬 토기',
        ],
        correctIndex: 0,
        whyPoints:
            '고려 = 청자.\n'
            '조선 = 백자.',
        why:
            '고려 귀족은 푸른 빛깔의 청자를 즐겨 썼고, 상감 기법이 더해지며 예술성이 높아졌습니다. 백자는 조선 시대에 널리 퍼졌고, 옹기는 서민의 생활 그릇, 민무늬 토기는 청동기 시대 토기입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-341-03-M-3',
        question: '고려 후기 원의 영향을 받은 석탑은?',
        choices: [
          '정림사지 5층 석탑',
          '경천사지 10층 석탑',
          '불국사 3층 석탑',
          '월정사 8각 9층 석탑',
        ],
        correctIndex: 1,
        whyPoints:
            '경천사지 10층 석탑 = 원 영향, 대리석.',
        why:
            '월정사 탑은 송의 영향을 받은 고려 전기 탑입니다.',
      ),
    ],
  );
}
