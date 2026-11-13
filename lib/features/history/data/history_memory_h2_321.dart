import 'package:morpheusmath/features/science/domain/science_models.dart';

class HistoryMemoryH2321 {
  HistoryMemoryH2321._();

  static ScienceMemoryPack? forTopic(String id) => switch (id) {
    'HST2-321-01' => _khi,
    'HST2-321-02' => _jur,
    'HST2-321-03' => _ex,
    _ => null,
  };

  static const _khi = ScienceMemoryPack(
    formulas: [
      '견제=거란, 우호=송. 1차 서희 강동 6주',
      '2차 강조(구실)·현종 친조 약속(철수)·양규(활약), 개경 함락',
    ],
    examples: ['광군, 청천강~압록강 축성', '발해를 멸망시킨 쪽은 거란'],
    mustRemember: ['발해를 멸망시킨 것은 거란이지 송이 아니다', '양규와 강조를 혼동하지 않는다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-321-01-M-1',
        question: '강동 6주를 외교로 얻은 인물은?',
        choices: ['강감찬', '서희', '윤관', '양규'],
        correctIndex: 1,
        whyPoints:
            '강동 6주 = 서희, 993.\n'
            '동북 9성 = 윤관.',
        why:
            '993년 거란이 쳐들어오자 서희는 소손녕과 담판을 벌여 고려가 고구려를 이은 나라임을 밝히고 강동 6주를 얻었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-321-01-M-2',
        question: '거란의 2차 침입 때 퇴각하는 거란군을 공격해 포로를 구한 장수는?',
        choices: [
          '양규',
          '서희',
          '윤관',
          '강감찬',
        ],
        correctIndex: 0,
        whyPoints:
            '2차 침입 = 양규 활약.',
        why:
            '현종이 나주까지 피란했지만 양규가 흥화진 등에서 거란군을 괴롭혔습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-321-01-M-3',
        question: '거란이 고려를 처음 침입하며 내세운 요구는?',
        choices: [
          '몽골과 동맹할 것',
          '고려 왕이 직접 거란 수도에 와서 항복할 것',
          '강화도로 천도할 것',
          '송과 관계를 끊고 거란과 교류할 것',
        ],
        correctIndex: 3,
        whyPoints:
            '1차 침입(993) = 송과 단교 요구.',
        why:
            '거란은 고려가 송과 관계를 끊고 거란과 교류하기를 바랐습니다. 서희는 이 점을 짚어 협상하고 강동 6주를 얻어 냈습니다.',
      ),
    ],
  );

  static const _jur = ScienceMemoryPack(
    formulas: ['3차 강감찬 귀주 1019. 나성·천리장성=거란 뒤', '별무반·동북 9성(1109 반환), 금 사대'],
    examples: ['여진 초=부모의 나라, 아골타 1115', '강동 6주≠동북 9성'],
    mustRemember: ['나성·천리장성은 거란 침입 뒤이지 여진 뒤가 아니다', '동북 9성과 강동 6주를 혼동하지 않는다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-321-02-M-1',
        question: '귀주 대첩의 해는?',
        choices: ['993', '1019', '1109', '1115'],
        correctIndex: 1,
        whyPoints:
            '귀주 대첩 = 1019, 강감찬.\n'
            '993 서희, 1109 9성 반환.',
        why:
            '1019년입니다. 993은 서희, 1109는 9성 반환입니다.',
      ),
      SciencePredictItem(
        id: 'HST2-321-02-M-2',
        question: '여진을 정벌하려고 윤관의 건의로 만든 특수 부대는?',
        choices: [
          '별무반',
          '삼별초',
          '광군',
          '훈련도감',
        ],
        correctIndex: 0,
        whyPoints:
            '별무반 = 윤관, 여진 정벌.',
        why:
            '기병인 신기군, 보병인 신보군, 승병인 항마군으로 이루어졌습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-321-02-M-3',
        question: '윤관이 여진을 몰아내고 쌓은 성은?',
        choices: [
          '강동 6주',
          '4군 6진',
          '동북 9성',
          '천리장성',
        ],
        correctIndex: 2,
        whyPoints:
            '동북 9성(1107).',
        why:
            '여진의 요청과 방어의 어려움으로 1년여 만에 돌려주었습니다.',
      ),
    ],
  );

  static const _ex = ScienceMemoryPack(
    formulas: ['가장 활발=송, 벽란도=예성강, 코리아', '유황·수은=일본이지 여진이 아니다'],
    examples: ['거란 대장경 → 고려 대장경', '송: 나전칠기 ↔ 비단·서적'],
    mustRemember: ['유황·수은 수입은 일본이다', '국제항은 벽란도이다'],
    quizzes: [
      SciencePredictItem(
        id: 'HST2-321-03-M-1',
        question: '국제 무역항은?',
        choices: ['울산항', '금주만', '청해진', '벽란도'],
        correctIndex: 3,
        whyPoints:
            '벽란도 = 예성강 하구 국제항.\n'
            '울산항 = 신라.',
        why:
            '고려의 국제 무역항은 개경 가까이 예성강 어귀에 있던 벽란도입니다. 송·아라비아 상인까지 이곳을 드나들었습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-321-03-M-2',
        question: '고려 때 예성강 하구의 벽란도가 번성한 까닭은?',
        choices: [
          '왜구의 근거지였기 때문',
          '몽골군이 고려를 침략하려고 직접 지은 항구였기 때문',
          '개경과 가까운 국제 무역항이었기 때문',
          '조선의 수도였기 때문',
        ],
        correctIndex: 2,
        whyPoints:
            '벽란도 = 개경 가까운 국제 무역항.',
        why:
            '송, 일본, 아라비아 상인까지 오가며 교역했습니다.',
      ),
      SciencePredictItem(
        id: 'HST2-321-03-M-3',
        question: '‘코리아(Korea)’라는 이름이 서양에 알려진 계기는?',
        choices: [
          '조선이 영국과 수교하며 국호를 알려서',
          '신라가 당과 교역해서',
          '발해가 일본과 교역해서',
          '아라비아 상인이 고려와 교역해서',
        ],
        correctIndex: 3,
        whyPoints:
            '벽란도 + 아라비아 상인 → 고려 이름이 알려짐.',
        why:
            '송을 거쳐 온 아라비아 상인이 벽란도에서 교역했습니다.',
      ),
    ],
  );
}
