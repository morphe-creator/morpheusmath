import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-2-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2321 {
  HistoryPracticeH2321._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
    'HST2-321-01' => khitanWar,
    'HST2-321-02' => jurchen,
    'HST2-321-03' => exchange,
    _ => const [],
  };

  static const khitanWar = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-321-01-P-1',
      question: '고려 광종 때(962년) 거란을 견제하려고 사신을 보내 교류를 시작한 나라는?',
      choices: ['송', '왜', '신라', '후백제'],
      correctIndex: 0,
      whyPoints:
          '962년 광종 → 송과 교류 시작.\n'
          '거란을 견제하며 송의 문물을 받음.',
      why:
          '정답은 ① 송입니다. 거란이 발해를 멸망시키자 고려는 거란을 경계하며 북진 정책을 폈습니다. 광종은 962년 송에 사신을 보내 교류를 시작했고, 이로써 북쪽의 거란을 견제하면서 송의 선진 문물도 받아들였습니다.\n'
          '② 왜(일본)와는 이 시기에 정식 외교 관계를 열지 않았습니다.\n'
          '③ 신라는 935년에 고려에 항복해 이미 사라진 나라입니다.\n'
          '④ 후백제는 936년에 고려에 멸망했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-01-P-2',
      question: '서희가 소손녕과 담판하여 압록강 동쪽에서 확보한 땅은?',
      choices: ['동북 9성', '청천강~영흥만', '대동강 이남', '강동 6주'],
      correctIndex: 3,
      whyPoints:
          '강동 6주 = 서희, 외교.\n'
          '동북 9성 = 윤관, 여진.',
      why:
          '서희는 담판으로 압록강 동쪽의 강동 6주를 얻었습니다. 동북 9성은 뒤에 윤관이 여진을 몰아내고 쌓은 성입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-01-P-3',
      question: '10세기 만주에서 발해를 멸망시키고 세력을 키운 나라는?',
      choices: ['송', '거란', '금', '왜'],
      correctIndex: 1,
      whyPoints:
          '발해 멸망 = 거란.\n'
          '송 = 960 중국 통일.',
      why:
          '10세기에 거란은 만주에서 세력을 키워 926년 발해를 멸망시켰습니다. 송은 중국 땅에 있던 나라입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-01-P-4',
      question: '고려가 송과 가깝게 지내자 거란이 침입했다는 설명은?',
      choices: [
        '거란이 송을 돕기 위해 고려를 거쳐 내려왔다',
        '여진이 1차로 침입해 고려-송 연합을 막았다',
        '서희가 거란을 멸망시키고 송과 국경을 맞댔다',
        '거란은 고려와 송의 연합을 막으려 침입했다',
      ],
      correctIndex: 3,
      whyPoints:
          '거란의 목적 = 고려-송 연합 저지.\n'
          '송을 도우러 온 것이 아님.',
      why:
          '거란은 송과 싸우기 전에 고려가 송과 손잡는 것을 막으려고 고려를 먼저 침입했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-01-P-5',
      question: '거란 2차 침입 때 철수하는 거란군을 공격하고 포로를 구출한 인물은?',
      choices: ['강조', '서희', '양규', '윤관'],
      correctIndex: 2,
      whyPoints:
          '양규 = 퇴로 공격·포로 구출.\n'
          '강조 = 침입 구실(정변).',
      why:
          '양규입니다. 강조의 정변은 침입 구실이 되었고, 현종의 친조 약속은 철수의 계기가 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-01-P-6',
      question: '거란 1차 침입 때 담판을 벌인 고려 측 인물은?',
      choices: ['강감찬', '양규', '서희', '윤관'],
      correctIndex: 2,
      whyPoints:
          '1차 = 서희, 993.\n'
          '3차 = 강감찬, 1019.',
      why:
          '993년 거란의 1차 침입 때 서희가 소손녕과 담판해 강동 6주를 얻었습니다. 강감찬은 3차 침입 때 귀주에서 크게 이긴 장군입니다.',
    ),
  ];

  static const jurchen = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-321-02-P-1',
      question: '거란 3차 침입 때 귀주에서 크게 이긴 인물은?',
      choices: ['서희', '양규', '강감찬', '강조'],
      correctIndex: 2,
      whyPoints:
          '3차 = 강감찬, 귀주 1019.\n'
          '1차 서희, 2차 양규.',
      why:
          '1019년 거란의 3차 침입 때 강감찬은 귀주에서 거란군을 크게 무찔렀습니다. 서희는 1차 침입 때 외교 담판을 한 인물입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-02-P-2',
      question: '숙종 때 윤관이 여진 정벌을 위해 편성한 부대는?',
      choices: ['광군', '삼별초', '9서당', '별무반'],
      correctIndex: 3,
      whyPoints:
          '별무반 = 윤관, 여진.\n'
          '광군 = 거란 대비. 삼별초 = 최씨.',
      why:
          '윤관은 기병 중심인 여진을 상대하려고 신기군(기병), 신보군(보병), 항마군(승병)으로 이루어진 별무반을 만들었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-02-P-3',
      question: '개경 나성과 국경 천리장성을 쌓은 때로 알맞은 것은?',
      choices: [
        '거란 침입 이후 국방을 강화할 때',
        '여진 침입 이후에만 성을 쌓을 때',
        '무신 정변 직후 최씨가 집권할 때',
        '발해가 건국되며 북방을 열 때',
      ],
      correctIndex: 0,
      whyPoints:
          '나성·천리장성 = 거란 침입 뒤.\n'
          '여진 뒤가 아님. 고구려 천리장성과도 다름.',
      why:
          '거란 침입 뒤입니다. 여진→거란이 함정입니다. 고구려 천리장성과도 구분합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-02-P-4',
      question: '윤관이 여진을 몰아내고 쌓은 성에 대한 설명으로 알맞은 것은?',
      choices: [
        '강동 6주를 쌓아 영토로 삼았다가 1109년에 반환했다',
        '동북 9성을 쌓아 영토로 삼았다가 1109년에 반환했다',
        '동북 9성을 쌓아 여진 땅을 영원히 차지했다',
        '벽란도에 성을 쌓아 송과의 무역을 지켰다',
      ],
      correctIndex: 1,
      whyPoints:
          '동북 9성 = 윤관, 1109 반환.\n'
          '강동 6주 = 서희, 외교.',
      why:
          '윤관은 여진을 몰아내고 동북 9성을 쌓았습니다. 그러나 여진이 거듭 돌려 달라고 하고 지키기도 어려워 1109년 돌려주었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-02-P-5',
      question: '여진이 금을 세우고 거란을 멸망시킨 뒤 고려에 한 요구는?',
      choices: ['사대 관계', '강동 6주 반환', '나당 동맹', '음서 폐지'],
      correctIndex: 0,
      whyPoints:
          '금 사대 = 이자겸 등 수용.\n'
          '묘청 = 금 정벌 주장.',
      why:
          '여진은 금을 세우고 거란을 멸망시킨 뒤 고려에 신하의 나라가 되라는 사대를 요구했습니다. 당시 권력을 쥔 이자겸은 전쟁을 피하려고 이를 받아들였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-02-P-6',
      question: '고려 건국 초 많은 여진 부족이 고려를 부른 말은?',
      choices: ['상국', '부모의 나라', '남부여', '해동성국'],
      correctIndex: 1,
      whyPoints:
          '건국 초 = 부모의 나라.\n'
          '12세기 = 위협.',
      why:
          '부모의 나라로 섬겼습니다. 12세기에 위협으로 바뀝니다.',
    ),
  ];

  static const exchange = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-321-03-P-1',
      question: '고려가 가장 활발히 교류한 나라는?',
      choices: ['거란', '여진', '송', '왜'],
      correctIndex: 2,
      whyPoints:
          '가장 활발 = 송.\n'
          '초조대장경·청자·음악.',
      why:
          '송입니다. 문물·청자·대장경에 영향이 컸습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-03-P-2',
      question: '예성강 하구의 국제 무역항은?',
      choices: ['벽란도', '울산항', '청해진', '당항성'],
      correctIndex: 0,
      whyPoints:
          '벽란도 = 예성강 하구, 개경 근처.\n'
          '울산항=신라, 청해진=장보고.',
      why:
          '벽란도입니다. 송·일본·아라비아 상인이 옵니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-03-P-3',
      question: '거란에서 들여 온 대장경에 대한 설명으로 알맞은 것은?',
      choices: [
        '고려 대장경 편찬에 도움이 되었다',
        '초조대장경을 불태우는 데 쓰였다',
        '일본에서만 간행되어 고려에는 없었다',
        '향교에서 쓰는 유학 교과서였다',
      ],
      correctIndex: 0,
      whyPoints:
          '거란 대장경 → 고려 대장경.\n'
          '초조대장경 소실은 대몽 전쟁.',
      why:
          '고려는 거란에서 들여온 대장경을 참고해 고려의 대장경을 만드는 데 도움을 받았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-03-P-4',
      question: '인삼·곡식·서적을 수출하고 유황·수은을 수입한 상대는?',
      choices: ['여진', '거란', '금', '일본'],
      correctIndex: 3,
      whyPoints:
          '일본 = 유황·수은.\n'
          '여진 = 농기구·포목 ↔ 은·모피·말.',
      why:
          '일본입니다. 여진으로 바꾸면 함정입니다. 여진은 농기구·포목 ↔ 은·모피·말입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-03-P-5',
      question: '아라비아 상인으로 서방 세계에 알려진 고려의 이름은?',
      choices: ['계림', '코리아', '해동성국', '남부여'],
      correctIndex: 1,
      whyPoints:
          '코리아 = 아라비아 상인, 벽란도.\n'
          '해동성국 = 발해.',
      why:
          '벽란도를 드나든 아라비아 상인들이 고려를 서방에 알렸습니다. 이때 고려라는 이름이 전해져 코리아라는 이름이 생겼습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-321-03-P-6',
      question: '송에 수출한 물품으로 알맞은 묶음은?',
      choices: ['유황·수은·진주·모피', '말갈 토기와 여진 말 무역품', '금·은·인삼·나전칠기', '녹읍·관료전·식읍 같은 토지'],
      correctIndex: 2,
      whyPoints:
          '송 수출 = 금·은·인삼·나전칠기.\n'
          '유황·수은 = 일본.',
      why:
          '금은·인삼·나전칠기를 내고 비단·약재·서적을 받습니다.',
    ),
  ];
}
