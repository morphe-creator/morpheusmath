import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 2-1-2 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2212 {
  HistoryPracticeH2212._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-212-01' => baekje,
        'HST2-212-02' => goguryeoUnification,
        'HST2-212-03' => balhae,
        _ => const [],
      };

  static const baekje = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-212-01-P-1',
      question: '고구려 침략에 실패한 당이 신라의 제안을 받아들여 맺은 것은?',
      choices: ['나당 동맹', '나제 동맹', '십자형 외교', '천리 장성'],
      correctIndex: 0,
      whyPoints:
          '나당 동맹 = 신라 + 당, 김춘추.\n'
          '나제 동맹 = 백제 + 신라.\n'
          '안시성을 친 황제는 당 태종.',
      why:
          '김춘추가 추진한 신라-당 동맹입니다. 안시성 원정이 실패한 뒤 당은 신라와 손을 잡는 쪽으로 기울었습니다. '
          '나제 동맹은 백제와 신라의 옛 동맹, 십자형 외교는 수 때의 도식입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-01-P-2',
      question: '김유신이 계백의 결사대를 물리친 전투는?',
      choices: ['백강 전투', '황산벌 전투', '매소성 전투', '살수 대첩'],
      correctIndex: 1,
      whyPoints:
          '황산벌 = 김유신 vs 계백, 660 앞.\n'
          '백강 = 부흥군·왜.\n'
          '살수 = 을지문덕.',
      why:
          '황산벌에서 김유신이 계백의 5천 결사대를 물리치고 길이 열립니다. '
          '백강은 부흥군과 왜, 매소성은 뒤에 당을 몰아낸 싸움, 살수는 을지문덕입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-01-P-3',
      question: '주류성에서 백제 부흥 운동을 이끈 인물은?',
      choices: ['고연무와 검모잠', '흑치상지', '계백과 의자왕', '복신과 도침'],
      correctIndex: 3,
      whyPoints:
          '복신·도침 = 주류성.\n'
          '흑치상지 = 임존성.\n'
          '고연무·검모잠 = 고구려 부흥.',
      why:
          '복신과 도침이 주류성에서, 흑치상지가 임존성에서 백제 부흥 운동을 이끕니다. '
          '고연무와 검모잠은 고구려 부흥입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-01-P-4',
      question: '백제의 공격으로 위기에 처한 신라가 김춘추를 고구려에 보낸 결과는?',
      choices: [
        '즉시 나당 연합이 평양을 함락했다',
        '발해가 건국되었다',
        '죽령 이북을 요구받아 거절당했다',
        '계림도독부가 설치되었다',
      ],
      correctIndex: 2,
      whyPoints:
          '고구려 = 죽령 이북 요구 → 결렬.\n'
          '그다음이 당으로 가는 나당 동맹.',
      why:
          '김춘추가 고구려에 도움을 청하자 고구려는 신라가 차지한 죽령 이북 땅을 돌려 달라고 요구해 협상이 깨졌습니다. 그래서 김춘추는 당으로 가서 나당 동맹을 맺었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-01-P-5',
      question: '백강 전투에서 나당 연합과 맞선 쪽은?',
      choices: ['백제 부흥군과 고구려', '발해와 말갈', '백제 부흥군과 왜', '돌궐과 수'],
      correctIndex: 2,
      whyPoints:
          '백강 = 백제 부흥군 + 왜.\n'
          '고구려로 바꾸면 함정입니다.',
      why:
          '663년 백강에서 백제 부흥군과 왜가 나당 연합과 맞섰습니다. 왜입니다. 고구려로 바꾸면 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-01-P-6',
      question: '백제 멸망 연도와 함락된 수도는?',
      choices: ['660년, 사비성', '668년, 평양성', '676년, 금성', '698년, 동모산'],
      correctIndex: 0,
      whyPoints:
          '백제 멸망 = 660, 사비성.\n'
          '고구려 멸망 = 668, 평양성.',
      why:
          '660년 나당 연합이 사비성을 함락해 백제가 멸망합니다. '
          '668은 고구려 평양, 676은 신라가 당을 몰아낸 해, 698은 발해입니다.',
    ),
  ];

  static const goguryeoUnification = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-212-02-P-1',
      question: '나당 연합이 함락하여 고구려를 멸망시킨 수도는?',
      choices: ['사비성', '평양성', '국내성', '한성'],
      correctIndex: 1,
      whyPoints:
          '고구려 멸망 = 668, 평양성.\n'
          '사비성 = 백제 660.\n'
          '국내성 = 고구려 옛 수도.',
      why:
          '668년 나당 연합이 평양성을 함락해 고구려가 멸망합니다. '
          '사비성은 백제, 국내성은 그 이전의 옛 수도, 한성은 백제의 한강 도읍입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-02-P-2',
      question: '오골성과 한성을 근거지로 고구려 부흥을 이끈 인물은?',
      choices: ['고연무와 검모잠', '복신과 도침', '을지문덕과 연개소문', '대조영과 유득공'],
      correctIndex: 0,
      whyPoints:
          '고연무 = 오골성, 검모잠 = 한성.\n'
          '복신·도침 = 백제 주류성.\n'
          '대조영 = 발해.',
      why:
          '고연무는 오골성, 검모잠은 한성에서 고구려 부흥 운동을 이끕니다. '
          '복신과 도침은 백제 주류성, 을지문덕은 살수, 대조영은 발해입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-02-P-3',
      question: '신라가 당군을 몰아내고 삼국 통일을 이룬 뒤 차지한 영역은?',
      choices: ['한강 이북', '압록강 이북', '낙동강 하류', '대동강 이남'],
      correctIndex: 3,
      whyPoints:
          '삼국 통일 = 676, 대동강 이남.\n'
          '이북은 당·발해의 자리.',
      why:
          '676년 기벌포 싸움에서 이긴 신라는 당군을 몰아내고 대동강 이남 땅을 차지했습니다. 이것이 신라의 삼국 통일입니다. '
          '대동강 이북은 당이 차지했다가 뒤에 발해의 영토가 되었습니다. 한강 이북·압록강 이북으로 바꾸면 틀립니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-02-P-4',
      question: '당이 백제·고구려 땅에 두어 한반도를 지배하려 한 관청은?',
      choices: [
        '고구려의 교육 기관인 태학과 경당',
        '신라의 최고 관직 상대등과 병부',
        '웅진도독부와 안동도호부',
        '백제 부흥군의 근거지 주류성과 임존성',
      ],
      correctIndex: 2,
      whyPoints:
          '웅진도독부 = 백제 땅.\n'
          '안동도호부 = 고구려 땅.\n'
          '계림도독부 = 신라까지 겨눔.',
      why:
          '당은 백제 땅에 웅진도독부, 고구려 땅에 안동도호부를 두어 한반도 전체를 지배하려 했습니다. 신라는 이에 맞서 나당 전쟁을 벌였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-02-P-5',
      question: '당의 20만을 막아 낸 신라의 전투로 알맞은 짝은?',
      choices: ['황산벌과 백강', '살수와 안시성', '천문령과 동모산', '매소성과 기벌포'],
      correctIndex: 3,
      whyPoints:
          '매소성 675, 기벌포 676.\n'
          '황산벌·백강 = 백제.\n'
          '천문령·동모산 = 발해.',
      why:
          '675년 매소성, 676년 기벌포에서 신라가 당의 20만을 막아 냅니다. '
          '황산벌과 백강은 백제, 살수와 안시성은 수·당과의 고구려 전쟁, 천문령과 동모산은 발해입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-02-P-6',
      question: '신라 삼국 통일의 한계로 알맞은 것은?',
      choices: [
        '당을 이용했고 대동강 이남에 그쳤다',
        '발해를 먼저 멸망시키고 당과 맞섰다',
        '수가 신라를 병합해 통일 국가를 세웠다',
        '골품제를 폐지하고 평등 사회를 열었다',
      ],
      correctIndex: 0,
      whyPoints:
          '한계 = 당을 이용, 대동강 이남.\n'
          '의의 = 스스로 당을 몰아냄, 문화 융합.',
      why:
          '당의 힘을 빌려 백제·고구려를 친 일과, 대동강 이남에 그친 불완전 통일이 한계입니다. '
          '스스로 당을 몰아낸 자주성은 의의입니다. 한계와 의의를 헷갈리지 않도록 합니다.',
    ),
  ];

  static const balhae = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-212-03-P-1',
      question: '고구려 유민과 말갈을 이끌고 발해를 세운 인물은?',
      choices: ['안승', '대조영', '고연무', '김춘추'],
      correctIndex: 1,
      whyPoints:
          '대조영 = 발해, 698 동모산.\n'
          '안승 = 보덕국.\n'
          '고연무 = 오골성.',
      why:
          '대조영이 고구려 유민과 말갈을 이끌고 698년 동모산에서 발해를 세웁니다. '
          '안승은 금마저의 보덕국, 고연무는 오골성 부흥, 김춘추는 나당 동맹입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-03-P-2',
      question: '발해 왕이 일본에 보낸 문서에서 스스로를 부른 이름은?',
      choices: ['고구려의 최고 관직 대막리지', '신라의 왕호 마립간', '백제 성왕의 국호 남부여', '고려(고구려)의 국왕'],
      correctIndex: 3,
      whyPoints:
          '발해 왕 = 고려(고구려) 국왕.\n'
          '대막리지 = 연개소문.\n'
          '마립간 = 신라.',
      why:
          '일본에 보낸 문서에 고려·고려 국왕이라 적어 고구려 계승을 드러냅니다. '
          '대막리지는 고구려 관직, 마립간은 신라 내물왕, 남부여는 백제 성왕입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-03-P-3',
      question: '통일 신라와 발해가 남과 북으로 공존한 시기의 이름은?',
      choices: ['남북조', '위진', '남북국 시대', '후삼국'],
      correctIndex: 2,
      whyPoints:
          '남북국 = 통일 신라 + 발해.\n'
          '남북조 = 중국.\n'
          '후삼국 = 신라 말.',
      why:
          '유득공이 『발해고』에서 남북국이라 불렀습니다. 남쪽 통일 신라와 북쪽 발해가 같이 있던 시기입니다. '
          '남북조는 중국, 후삼국은 신라 말입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-03-P-4',
      question: '신라 삼국 통일이 민족 문화 발전의 토대가 되었다는 설명은?',
      choices: [
        '발해가 신라를 멸망시킨 일이 그 바탕이 되었기 때문이다',
        '당이 계림도독부를 두어 직접 통치했기 때문이다',
        '고구려·백제 사람과 문화가 융합되었기 때문이다',
        '살수 대첩에서 수의 대군을 물리쳤기 때문이다',
      ],
      correctIndex: 2,
      whyPoints:
          '의의 = 삼국 사람과 문화의 융합.\n'
          '발해가 신라를 멸망시킨 것이 아닙니다.',
      why:
          '삼국 통일로 고구려·백제 사람과 문화가 신라 안에서 함께 어우러졌습니다. 이것이 민족 문화가 발전하는 바탕이 되었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-03-P-5',
      question: '발해 지배층에 대한 설명으로 알맞은 것은?',
      choices: [
        '말갈인이 많고 고구려 유민은 일부이다',
        '고구려 유민이 중심이고 말갈은 일부이다',
        '신라 진골만으로 지배층이 이루어졌다',
        '당에서 보낸 도독이 나라를 지배했다',
      ],
      correctIndex: 1,
      whyPoints:
          '지배층 = 고구려 유민 중심, 말갈은 일부.\n'
          '피지배층 = 주로 말갈.',
      why:
          '말갈과 고구려 유민의 자리를 바꾸면 함정입니다. 피지배층이 주로 말갈입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-212-03-P-6',
      question: '대조영이 당의 추격을 물리친 뒤 도읍을 정한 곳은?',
      choices: ['동모산', '평양성', '사비성', '금마저'],
      correctIndex: 0,
      whyPoints:
          '동모산 = 발해 첫 도읍, 698.\n'
          '금마저 = 안승 보덕국.\n'
          '평양 = 고구려 멸망.',
      why:
          '천문령에서 당의 추격을 물리친 뒤 동모산에 도읍합니다. 금마저는 안승의 보덕국, 평양성은 고구려, 사비성은 백제입니다.',
    ),
  ];
}
