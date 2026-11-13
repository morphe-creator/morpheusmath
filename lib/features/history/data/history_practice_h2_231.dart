import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 역사② 2-3-1 연습. 빈칸·함정 OX를 객관식으로 옮김.
class HistoryPracticeH2231 {
  HistoryPracticeH2231._();

  static List<SciencePredictItem> forLevelId(String levelId) =>
      forTopic(HistoryForest.topicIdOf(levelId));

  static List<SciencePredictItem> forTopic(String id) => switch (id) {
        'HST2-231-01' => sillaBuddhist,
        'HST2-231-02' => scholarshipCulture,
        'HST2-231-03' => exchange,
        _ => const [],
      };

  static const sillaBuddhist = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-231-01-P-1',
      question: '‘나무아미타불’만 외우면 극락에 갈 수 있다고 가르쳐 불교를 대중화한 인물은?',
      choices: ['의상', '혜초', '원효', '최치원'],
      correctIndex: 2,
      whyPoints:
          '원효 = 아미타, 대중화.\n'
          '의상 = 화엄·부석사·관음.',
      why:
          '원효는 ‘나무아미타불’만 외워도 극락에 갈 수 있다는 아미타 신앙을 퍼뜨려 어려운 교리를 몰랐던 백성도 불교를 믿게 했습니다. 의상은 화엄 사상과 관음 신앙을 전했고, 혜초는 순례자, 최치원은 유학자입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-01-P-2',
      question: '혜초가 인도와 중앙아시아를 순례하고 쓴 책은?',
      choices: ['『왕오천축국전』', '『화랑세기』', '『발해고』', '『고승전』'],
      correctIndex: 0,
      whyPoints:
          '혜초 = 『왕오천축국전』.\n'
          '『화랑세기』 = 김대문.',
      why:
          '혜초는 인도와 중앙아시아의 여러 나라를 순례하고 보고 들은 것을 『왕오천축국전』에 기록했습니다. 『화랑세기』는 김대문이 쓴 화랑 이야기, 『발해고』는 조선 후기 유득공의 책, 『고승전』은 승려의 전기입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-01-P-3',
      question: '토함산에 인공으로 굴을 만들고 흙을 덮어 지은 석굴 사원은?',
      choices: ['부석사', '불국사', '쌍봉사', '석굴암'],
      correctIndex: 3,
      whyPoints:
          '석굴암 = 인공 석굴, 토함산.\n'
          '부석사 = 의상, 화엄.',
      why:
          '석굴암은 토함산에 돌을 쌓아 인공으로 굴을 만들고 흙을 덮어 지은 석굴 사원으로, 수학적 비례를 넣어 안정감 있게 지었습니다. 부석사는 의상이 세운 절이고, 불국사는 목조 건물과 탑을 갖춘 사찰입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-01-P-4',
      question: '당에서 화엄을 배우고 돌아와 부석사를 세운 인물은?',
      choices: ['원효', '의상', '혜초', '설총'],
      correctIndex: 1,
      whyPoints:
          '의상 = 화엄종, 부석사, 관음.\n'
          '원효 = 아미타.',
      why:
          '의상은 당에서 화엄 사상을 배우고 돌아와 부석사를 세우고 화엄종을 열었습니다. 원효는 당에 가지 않고 불교 대중화에 힘썼습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-01-P-5',
      question: '신라 말 승탑과 탑비가 유행한 까닭으로 알맞은 것은?',
      choices: [
        '교종이 유행했기 때문이다',
        '청해진이 설치되었기 때문이다',
        '거란이 침입했기 때문이다',
        '선종이 유행했기 때문이다',
      ],
      correctIndex: 3,
      whyPoints:
          '승탑·탑비 = 선종.\n'
          '교종으로 바꾸면 함정입니다.',
      why:
          '신라 말에는 경전 공부를 중시한 교종보다 스스로 깨닫는 것을 중시한 선종이 크게 유행했습니다. 선종 승려가 세상을 떠나면 사리를 모신 승탑과 행적을 적은 탑비를 세웠기 때문에 이 시기에 승탑과 탑비가 많아졌습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-01-P-6',
      question: '성덕 대왕 신종의 다른 이름은?',
      choices: ['에밀레종', '다보탑', '영광탑', '철감선사탑'],
      correctIndex: 0,
      whyPoints:
          '성덕 대왕 신종 = 에밀레종.\n'
          '영광탑 = 발해 벽돌 탑.',
      why:
          '성덕 대왕 신종은 아기를 넣어 만들었다는 전설 때문에 에밀레종이라고도 부릅니다. 다보탑은 불국사의 탑이고, 영광탑은 발해의 벽돌 탑, 철감선사탑은 선종 승려의 승탑이어서 종의 이름이 아닙니다.',
    ),
  ];

  static const scholarshipCulture = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-231-02-P-1',
      question: '당에 보내는 외교 문서를 작성하여 삼국 통일에 기여한 인물은?',
      choices: ['설총', '강수', '김대문', '원효'],
      correctIndex: 1,
      whyPoints:
          '강수 = 외교 문서.\n'
          '설총 = 이두, 김대문 = 『화랑세기』.',
      why:
          '강수는 6두품 출신 학자로 당에 보내는 외교 문서를 능숙하게 지어 삼국 통일 전쟁 중 신라가 당과 협력하는 데 기여했습니다. 설총은 이두를 정리했고, 김대문은 『화랑세기』를 썼습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-02-P-2',
      question: '원성왕 때 유교 경전 이해 수준을 상·중·하로 나누어 관리 등용에 참고한 것은?',
      choices: ['빈공과', '국학', '독서삼품과', '주자감'],
      correctIndex: 2,
      whyPoints:
          '독서삼품과 = 원성왕, 신라.\n'
          '빈공과 = 당, 주자감 = 발해.',
      why:
          '독서삼품과는 원성왕이 유교 경전을 읽은 수준을 상·중·하 세 등급으로 나눠 관리 임용에 참고한 제도입니다. 빈공과는 당에서 외국인에게 치른 시험, 국학은 신라의 유학 교육 기관, 주자감은 발해의 교육 기관입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-02-P-3',
      question: '발해 문화의 기반으로 알맞은 것은?',
      choices: ['고구려 문화', '신라 골품제', '가야 철기', '왜의 아스카'],
      correctIndex: 0,
      whyPoints:
          '기반 = 고구려.\n'
          '그 위에 당·말갈.',
      why:
          '발해는 고구려를 이은 나라여서 고구려 문화를 바탕으로 하고 당과 말갈 문화를 받아들였습니다. 신라의 골품제나 가야 철기, 일본의 아스카 문화는 발해 문화의 기반이 아닙니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-02-P-4',
      question: '발해가 유학을 가르치기 위해 설치한 기관은?',
      choices: ['국학', '주자감', '태학', '경당'],
      correctIndex: 1,
      whyPoints:
          '주자감 = 발해.\n'
          '국학 = 신라.',
      why:
          '발해는 고구려의 전통을 이어 유학 교육에도 힘써 수도 상경에 주자감을 두고 귀족 자제에게 유학을 가르쳤습니다. 국학은 통일 신라의, 태학과 경당은 고구려의 교육 기관입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-02-P-5',
      question: '굴식 돌방무덤에 모줄임천장을 갖춘 발해의 무덤은?',
      choices: [
        '정효 공주 무덤',
        '무령왕릉',
        '정혜 공주 무덤',
        '천마총',
      ],
      correctIndex: 2,
      whyPoints:
          '정혜 = 굴식 돌방·모줄임천장.\n'
          '정효 = 당 양식 벽돌무덤.',
      why:
          '정혜 공주 무덤은 굴식 돌방무덤에 모줄임천장을 한 고구려식 무덤으로, 발해가 고구려를 이었음을 보여 줍니다. 정효 공주 무덤은 당의 영향을 받은 벽돌무덤입니다. 무령왕릉은 백제, 천마총은 신라의 무덤입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-02-P-6',
      question: '이두를 정리하여 문자 보급에 힘쓴 인물은?',
      choices: ['강수', '최치원', '혜초', '설총'],
      correctIndex: 3,
      whyPoints:
          '설총 = 이두.\n'
          '최치원 = 빈공과.',
      why:
          '설총은 한자의 음과 뜻을 빌려 우리말을 적는 이두를 정리해 유교 경전을 쉽게 읽도록 했습니다. 최치원은 당의 빈공과에 합격한 6두품 학자입니다.',
    ),
  ];

  static const exchange = <SciencePredictItem>[
    SciencePredictItem(
      id: 'HST2-231-03-P-1',
      question: '신라 유학생 가운데 당에서 합격한 시험의 이름은?',
      choices: ['독서삼품과', '과거제', '빈공과', '진사시'],
      correctIndex: 2,
      whyPoints:
          '빈공과 = 당의 외국인 과거.\n'
          '독서삼품과 = 신라.',
      why:
          '빈공과는 당이 외국인에게 치르게 한 과거로, 신라는 골품제 때문에 관직에 한계가 있던 6두품 유학생이 당에서 출세하려고 응시했습니다. 김운경과 최치원 등이 합격했습니다. 독서삼품과는 신라 안의 제도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-03-P-2',
      question: '신라 시대 국제 무역항으로 아라비아 상인이 왕래한 곳은?',
      choices: ['울산항', '청해진', '당항성', '금성'],
      correctIndex: 0,
      whyPoints:
          '울산항 = 국제 무역항.\n'
          '청해진 = 장보고의 기지.',
      why:
          '울산항은 신라 때 아라비아 상인이 오가던 국제 무역항으로, 보석과 향료 같은 물품이 들어왔습니다. 청해진은 장보고가 완도에 세운 해상 기지이고, 당항성은 서해 쪽 교통 요지, 금성은 수도입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-03-P-3',
      question: '발해와 당의 교류로 산둥 반도에 설치된 숙소는?',
      choices: ['신라방', '발해관', '신라소', '청해진'],
      correctIndex: 1,
      whyPoints:
          '발해관 = 산둥의 발해 숙소.\n'
          '신라방 = 마을.',
      why:
          '발해 사신과 상인이 당에 오가면서 산둥 반도에 발해관이라는 숙소가 생겼습니다. 신라방은 신라 사람들이 모여 살던 마을입니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-03-P-4',
      question: '중국 동쪽 해안에 세워진 신라인 마을의 이름은?',
      choices: [
        '신라소',
        '신라원',
        '발해관',
        '신라방',
      ],
      correctIndex: 3,
      whyPoints:
          '신라방 = 마을.\n'
          '신라소 = 감독 관청.',
      why:
          '당의 동쪽 해안에는 신라 상인과 유학생이 모여 살던 마을인 신라방이 있었습니다. 신라소는 이들을 관리하던 관청, 신라원은 절입니다. 발해관은 발해 사신이 머문 숙소여서 신라인 마을이 아닙니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-03-P-5',
      question: '발해가 신라와 건국 초 대립하다 점차 교류가 활발해졌다는 설명은?',
      choices: [
        '맞다. 신라도를 통해 교류가 커졌다',
        '처음부터 나당 동맹을 맺었다',
        '발해관이 금성에 있었다',
        '거란이 신라도를 열었다',
      ],
      correctIndex: 0,
      whyPoints:
          '초기 대립 → 신라도 교류.\n'
          '신라방은 마을 이름입니다.',
      why:
          '발해는 건국 초 신라와 서로 경계했지만, 시간이 지나며 신라도라는 교통로로 사신이 오가 교류가 커졌습니다. 나당 동맹은 신라와 당의 동맹이고, 신라도를 연 것은 거란이 아니라 발해와 신라 사이의 필요 때문이었습니다.',
    ),
    SciencePredictItem(
      id: 'HST2-231-03-P-6',
      question: '완도에 청해진을 두고 동아시아 무역을 주도한 인물은?',
      choices: ['견훤', '장보고', '궁예', '강수'],
      correctIndex: 1,
      whyPoints:
          '장보고 = 청해진, 무역.\n'
          '견훤·궁예 = 후삼국.',
      why:
          '장보고는 완도에 청해진을 두고 해적을 소탕해 당·신라·일본을 잇는 바닷길 무역을 이끌었습니다. 견훤과 궁예는 신라 말 후삼국을 세운 인물이고, 강수는 외교 문서를 쓴 학자입니다.',
    ),
  ];
}
