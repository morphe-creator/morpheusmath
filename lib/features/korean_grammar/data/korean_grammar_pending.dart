import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 아직 개정 원고를 채우지 않은 별. 음운 1단원 다음 반영용.
List<ScienceDualPage> koreanGrammarPendingPages(String title) => [
  ScienceDualPage(
    title: '개정 원고를 펼치다',
    points:
        '이 별은 개정 zip의 내용정리로 다시 씁니다.\n'
        '개정 DualPane과 단원 총괄평가는 모두 반영했습니다.',
    story:
        '이 별($title)의 본문은 개정 원고 내용정리로 다시 씁니다.\n'
        '음운부터 국어사 DualPane과 단원 총괄평가 1·2세트는 반영했습니다.',
    glossary:
        '예: PH·WD·ST·DC·OR·HS와 총괄평가 세트는 반영됨.\n'
        '  이 별($title)은 다음 반영에서 본문을 채웁니다.',
  ),
  ScienceDualPage(
    title: '요약',
    points: title,
    story:
        '한 줄 정리: 개정 본문은 다음 반영에서 채웁니다.\n'
        '이미 반영한 단원의 질문 순서는 그대로 가져옵니다.',
    glossary: '예: $title — 개정 원고 대기.',
  ),
];

ScienceMemoryPack koreanGrammarPendingMemory(String tag) => ScienceMemoryPack(
  formulas: const ['개정 원고를 이어서 반영합니다.'],
  examples: const ['음운부터 국어사 DualPane과 단원 총괄평가 1·2세트는 반영되었습니다.'],
  mustRemember: const ['이 별의 본문은 다음 반영에서 채웁니다.'],
  quizzes: [
    SciencePredictItem(
      id: '$tag-M-1',
      question: '뜻을 가르는 단위는?',
      choices: const ['음운', '음성', '음절'],
      correctIndex: 0,
      why: '음운은 뜻을 가르는 단위입니다.',
    ),
    SciencePredictItem(
      id: '$tag-M-2',
      question: '한 번에 내는 덩어리는?',
      choices: const ['음절', '음운', '음성'],
      correctIndex: 0,
      why: '음절은 한 번에 내는 덩어리입니다.',
    ),
    SciencePredictItem(
      id: '$tag-M-3',
      question: '된소리되기의 갈래는?',
      choices: const ['교체', '축약', '탈락'],
      correctIndex: 0,
      why: '된소리되기는 수가 그대로인 교체입니다. 거센소리되기는 축약입니다.',
    ),
  ],
);

List<SciencePredictItem> koreanGrammarPendingPractice(String id) => [
  SciencePredictItem(
    id: '$id-P-1',
    question: '음운은 무엇인가?',
    choices: const [
      '뜻을 가르는 단위',
      '한 번에 내는 덩어리',
      '입에서 나온 실제 소리',
      '글자의 획',
      '첫자리 ㅇ',
    ],
    correctIndex: 0,
    why: '음운은 뜻을 가르는 단위입니다.',
  ),
  SciencePredictItem(
    id: '$id-P-2',
    question: '음절은 무엇인가?',
    choices: const ['한 번에 내는 덩어리', '뜻을 가르는 단위', '길이', '목청', '로마자'],
    correctIndex: 0,
    why: '음절은 한 번에 내는 덩어리입니다.',
  ),
  SciencePredictItem(
    id: '$id-P-3',
    question: '교체의 수로 옳은 것은?',
    choices: const [
      '수는 그대로, 소리만 바뀜',
      '수가 줄어 자리가 빔',
      '수가 늘어 소리가 덧남',
      '둘이 셋째 소리로 합침',
      '음절 수가 반드시 줄어듦',
    ],
    correctIndex: 0,
    why: '교체는 수가 그대로입니다.',
  ),
  SciencePredictItem(
    id: '$id-P-4',
    question: '거센소리되기의 갈래는?',
    choices: const ['축약', '된소리되기와 같은 교체', '첨가', '유음화', '첫자리 ㅇ'],
    correctIndex: 0,
    why: '거센소리되기는 둘이 하나로 줄어드는 축약입니다.',
  ),
  SciencePredictItem(
    id: '$id-P-5',
    question: '‘아’의 첫자리 ㅇ은?',
    choices: const ['소리가 아닙니다', '종성처럼 센다', '긴소리다', '울림소리다', '거센소리다'],
    correctIndex: 0,
    why: '첫자리 ㅇ은 표기를 갖추는 자리입니다.',
  ),
];
