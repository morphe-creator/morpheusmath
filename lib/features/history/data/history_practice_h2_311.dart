import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 3-1-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2311 {
  HistoryPracticeH2311._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-311-01' => founding,
        'HST2-311-02' => taejoPolicy,
        'HST2-311-03' => royalPower,
        _ => const [],
      };

  static const founding = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-311-01-P-1',
      question: '궁예가 호족을 탄압하자, 호족이 국왕으로 세운 인물은?',
      choices: ['견훤', '신검', '경순왕', '왕건'],
      correctIndex: 3,
      whyPoints:
          '왕건 = 918 고려.\n'
          '견훤 = 후백제.',
      why:
          '궁예를 내쫓고 왕건을 추대합니다. 918년 고려입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-01-P-2',
      question: '고려가 신라·후백제 주민과 함께 받아들여 통합 범위를 넓힌 유민은?',
      choices: ['말갈', '여진', '발해 유민', '왜의 사신'],
      correctIndex: 2,
      whyPoints:
          '발해 유민까지 포괄.\n'
          '여진만·말갈만이 아닙니다.',
      why:
          '발해 유민까지 품어 실질적 재통합을 이룹니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-01-P-3',
      question: '고려와 신라·후백제의 관계로 알맞은 것은?',
      choices: [
        '후백제와 우호, 신라와 대립',
        '신라와 우호, 후백제와 대립',
        '둘 다와 나당 동맹',
        '둘 다에 조공을 바침',
      ],
      correctIndex: 1,
      whyPoints:
          '신라 = 우호.\n'
          '후백제 = 대립.',
      why:
          '신라=우호, 후백제=대립입니다. 후백제↔신라가 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-01-P-4',
      question: '고려가 후백제와의 싸움에서 주도권을 잡은 전투는?',
      choices: [
        '고창(안동) 전투. 그 전 공산(대구)에서는 패했다',
        '공산(대구) 전투에서 견훤을 이겨 후삼국을 바로 통일했다',
        '황산벌 전투에서 계백의 군대를 이기고 후삼국을 통일했다',
        '기벌포 전투에서 당의 군대를 몰아내고 후삼국을 통일했다',
      ],
      correctIndex: 0,
      whyPoints:
          '공산(대구) = 패배.\n'
          '고창(안동) = 승리.',
      why:
          '고려는 공산(대구) 전투에서 견훤에게 크게 졌지만, 930년 고창(안동) 전투에서 이겨 후삼국 경쟁의 주도권을 잡았습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-01-P-5',
      question: '신라 경순왕이 고려에 나라를 넘기고, 고려가 후백제를 공격해 통일한 설명은?',
      choices: [
        '견훤이 경순왕을 멸망시키고 936년에 통일했다',
        '당이 후백제를 멸망시키고 신라를 속국으로 삼았다',
        '935년 신라가 투항하고 936년 후삼국이 통일되었다',
        '궁예가 936년에 후삼국을 통일하고 왕이 되었다',
      ],
      correctIndex: 2,
      whyPoints:
          '935 = 경순왕 항복.\n'
          '936 = 후백제 격파, 통일.',
      why:
          '935년 신라 경순왕이 스스로 고려에 나라를 넘겼고, 이듬해인 936년 고려는 신검의 후백제를 물리쳐 후삼국을 통일했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-01-P-6',
      question: '고려 통일의 원동력으로 가까운 것은?',
      choices: ['당군을 빌린 것', '골품제를 강화한 것', '여진과 동맹한 것', '지방 호족을 포섭한 것'],
      correctIndex: 3,
      whyPoints:
          '원동력 = 호족 포섭.\n'
          '당을 빌린 것은 신라 통일.',
      why:
          '호족 포섭이 원동력입니다. 당을 빌린 신라 통일과 헷갈리지 않도록 합니다.',
    ),
  ];

  static const taejoPolicy = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-311-02-P-1',
      question: '태조가 호족을 견제하기 위해 실시한 두 제도는?',
      choices: ['녹읍과 관료전', '9주와 5소경', '사심관과 기인', '집사부와 상대등'],
      correctIndex: 2,
      whyPoints:
          '사심관 = 출신 지역 감독.\n'
          '기인 = 자제를 개경에 둠.',
      why:
          '사심관(출신 지역의 향리 인사·수취·교화 감독), 기인(자제를 개경에 둠)입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-02-P-2',
      question: '태조 말 북진으로 넓어진 고려 영토의 범위는?',
      choices: ['대동강 이남만', '청천강에서 영흥만', '압록강에서 한강', '낙동강 하류'],
      correctIndex: 1,
      whyPoints:
          '북진 = 청천강 ~ 영흥만.\n'
          '대동강 이남은 신라 통일.',
      why:
          '청천강~영흥만입니다. 대동강 이남과 헷갈리지 않도록 합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-02-P-3',
      question: '태조의 호족 포섭으로 알맞은 것은?',
      choices: ['노비안검법으로 즉시 숙청', '골품제를 부활', '혼인, 왕씨 사성, 관직과 토지', '당의 도독으로 임명'],
      correctIndex: 2,
      whyPoints:
          '포섭 = 혼인·사성·관직·토지.\n'
          '노비안검법 = 광종.',
      why:
          '태조는 지방 호족과 혼인하고, 왕씨 성을 내려 주며, 관직과 토지를 주어 호족을 자기편으로 끌어들였습니다. 노비안검법은 뒤에 광종이 호족을 누르려고 실시한 제도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-02-P-4',
      question: '태조가 서경(평양)을 중시한 까닭으로 알맞은 것은?',
      choices: [
        '고구려를 계승한다는 뜻',
        '고조선을 계승한다는 뜻',
        '발해를 수도로 삼으려는 뜻',
        '신라 금성을 옮기려는 뜻',
      ],
      correctIndex: 0,
      whyPoints:
          '서경 = 평양, 고구려 계승.\n'
          '고조선으로 바꾸면 함정입니다.',
      why:
          '고구려 계승입니다. 고조선으로 바꾸면 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-02-P-5',
      question: '태조가 발해 유민을 받고 교류를 거절한 상대는?',
      choices: ['거란', '여진', '왜', '후백제'],
      correctIndex: 0,
      whyPoints:
          '배척 = 거란.\n'
          '여진으로 바꾸면 함정입니다.',
      why:
          '태조는 발해를 멸망시킨 거란을 적대해 거란이 보낸 낙타를 굶겨 죽이고 교류를 거절했습니다. 반면 나라를 잃은 발해 유민은 받아들였습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-02-P-6',
      question: '빈민을 구제하기 위해 태조가 설치한 창고는?',
      choices: ['국학', '주자감', '청해진', '흑창'],
      correctIndex: 3,
      whyPoints:
          '흑창 = 빈민 구제.\n'
          '취민유도 = 세금 감면.',
      why:
          '태조는 가난한 백성에게 곡식을 빌려주려고 흑창을 두었습니다. 흑창은 뒤에 의창으로 이어졌습니다.',
    ),
  ];

  static const royalPower = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-311-03-P-1',
      question: '태조가 후대 왕에게 남긴 교훈의 이름은?',
      choices: ['시무 28조', '8조법', '진대법', '훈요 10조'],
      correctIndex: 3,
      whyPoints:
          '훈요 10조 = 태조.\n'
          '시무 28조 = 최승로.',
      why:
          '훈요 10조입니다. 시무 28조는 최승로입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-03-P-2',
      question: '광종이 호족의 불법 노비를 양인으로 해방한 법은?',
      choices: ['기인 제도', '사심관 제도', '독서삼품과', '노비안검법'],
      correctIndex: 3,
      whyPoints:
          '노비안검법 = 광종.\n'
          '기인·사심관 = 태조.',
      why:
          '노비안검법입니다. 호족의 경제·군사 기반을 약화합니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-03-P-3',
      question: '태조 사후 혜종·정종 시기 왕권에 대한 설명으로 알맞은 것은?',
      choices: [
        '즉시 황제를 칭해 왕권이 바로 안정되었다',
        '외척·왕자 다툼과 서경 천도 실패로 불안정했다',
        '당이 왕을 임명해 고려 왕실을 대신 정했다',
        '골품제로 왕권이 세지고 귀족이 약해졌다',
      ],
      correctIndex: 1,
      whyPoints:
          '혜종 = 외척 위협.\n'
          '정종 = 서경 천도 실패.',
      why:
          '태조가 죽은 뒤 혜종은 외척 세력의 위협을 받았고, 정종은 서경 천도를 추진했지만 이루지 못해 왕권이 불안정했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-03-P-4',
      question: '광종이 유교 교양 인재를 뽑기 위해 실시한 것은?',
      choices: ['독서삼품과', '과거제', '빈공과', '화백 회의'],
      correctIndex: 1,
      whyPoints:
          '과거제 = 광종, 쌍기 건의.\n'
          '독서삼품과 = 신라, 빈공과 = 당.',
      why:
          '광종은 호족 대신 유교 지식을 갖춘 인재를 관리로 뽑아 왕권을 강화하려고 쌍기의 건의를 받아 과거제를 실시했습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-03-P-5',
      question: '성종이 받아들여 유교 정치의 근본으로 삼은 것은?',
      choices: ['쌍기의 시무 28조', '원효의 화쟁', '최승로의 시무 28조', '훈요 10조'],
      correctIndex: 2,
      whyPoints:
          '시무 28조 = 최승로.\n'
          '쌍기 = 과거제.',
      why:
          '최승로입니다. 쌍기는 과거제를 건의했습니다. 쌍기→최승로가 함정입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-311-03-P-6',
      question: '성종이 호족을 견제하려고 지방에 둔 것은?',
      choices: ['12목과 지방관', '9서당', '청해진', '안동도호부'],
      correctIndex: 0,
      whyPoints:
          '12목 = 성종, 지방관.\n'
          '9서당 = 신라 중앙군.',
      why:
          '12목을 설치하고 지방관을 파견하며 향리 제도를 마련합니다.',
    ),
  ];
}
