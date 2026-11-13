/// 유치원~초등 2학년을 위한 초등 수학 놀이의 첫 학습 트리.
///
/// 기존 중·고등 수학의 문제 유형 트리와 분리해, 숫자를 처음 만나는
/// 학습자가 '보기 → 만져 보기 → 말해 보기 → 짧게 확인하기' 순서로
/// 천천히 올라가도록 구성한다.
enum EarlyMathStage { preschool, grade1, grade2 }

class EarlyMathUnit {
  const EarlyMathUnit({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.stage,
    required this.colorKey,
    required this.activities,
  });

  final String id;
  final String title;
  final String shortDescription;
  final EarlyMathStage stage;
  final String colorKey;
  final List<String> activities;
}

class EarlyMathCurriculum {
  EarlyMathCurriculum._();

  static const units = <EarlyMathUnit>[
    EarlyMathUnit(
      id: 'early-number-01',
      title: '숫자와 친해지기',
      shortDescription: '숫자를 보고, 듣고, 눌러 보며 숫자와 인사해요.',
      stage: EarlyMathStage.preschool,
      colorKey: 'mint',
      activities: ['1부터 5까지 만나기', '숫자 눌러 듣기', '같은 개수 찾기', '숫자와 그림 연결하기'],
    ),
    EarlyMathUnit(
      id: 'early-number-02',
      title: '1부터 10까지 세기',
      shortDescription: '물건을 하나씩 세며 1부터 10까지 익혀요.',
      stage: EarlyMathStage.preschool,
      colorKey: 'sky',
      activities: ['하나씩 세기', '마지막 숫자 찾기', '10까지 순서 맞추기', '빠진 숫자 찾기'],
    ),
    EarlyMathUnit(
      id: 'early-number-12',
      title: '뛰어세기',
      shortDescription: '2씩, 5씩, 10씩 뛰면서 빈칸의 수를 찾아요.',
      stage: EarlyMathStage.preschool,
      colorKey: 'lavender',
      activities: ['2씩 뛰어세기', '5씩 뛰어세기', '10씩 뛰어세기', '빈칸의 수 찾기'],
    ),
    EarlyMathUnit(
      id: 'early-number-03',
      title: '많다, 적다, 같다',
      shortDescription: '그림을 비교하며 수의 많고 적음을 알아봐요.',
      stage: EarlyMathStage.preschool,
      colorKey: 'yellow',
      activities: ['더 많은 쪽 찾기', '더 적은 쪽 찾기', '같은 수 찾기', '비교 기호 놀이'],
    ),
    EarlyMathUnit(
      id: 'early-number-04',
      title: '모양과 위치 놀이',
      shortDescription: '동그라미, 세모, 네모와 위치를 재미있게 익혀요.',
      stage: EarlyMathStage.preschool,
      colorKey: 'peach',
      activities: ['같은 모양 찾기', '모양 이름 듣기', '위·아래·옆 찾기', '모양으로 그림 만들기'],
    ),
    EarlyMathUnit(
      id: 'early-number-13',
      title: '시계 읽기',
      shortDescription: '시계를 보고 지금 시각과 나중 시각을 맞혀요.',
      stage: EarlyMathStage.preschool,
      colorKey: 'green',
      activities: [
        '정각 읽기',
        '30분 읽기',
        '5분 단위 읽기',
        '5분 단위로 몇 분 뒤',
        '10분부터 20분 뒤',
        '60분 안에서 몇 분 뒤',
      ],
    ),
    EarlyMathUnit(
      id: 'early-number-05',
      title: '10보다 큰 수',
      shortDescription: '10개 묶음과 하나를 보며 11부터 20까지 알아봐요.',
      stage: EarlyMathStage.grade1,
      colorKey: 'blue',
      activities: ['11부터 20까지 읽기', '10개 묶음 만들기', '십의 자리와 일의 자리', '수직선에서 수 찾기'],
    ),
    EarlyMathUnit(
      id: 'early-number-06',
      title: '앞 수와 뒤 수',
      shortDescription: '수의 순서를 살펴보고 앞뒤에 오는 수를 찾아요.',
      stage: EarlyMathStage.grade1,
      colorKey: 'lavender',
      activities: ['앞에 오는 수 찾기', '뒤에 오는 수 찾기', '수의 순서 이어 붙이기', '빠진 수 채우기'],
    ),
    EarlyMathUnit(
      id: 'early-number-07',
      title: '더하기는 모으기',
      shortDescription: '두 무리를 모아 보며 더하기의 뜻을 느껴요.',
      stage: EarlyMathStage.grade1,
      colorKey: 'orange',
      activities: ['그림을 모아 세기', '더하기 식 만들기', '한 자리 수 더하기', '수직선으로 더하기'],
    ),
    EarlyMathUnit(
      id: 'early-number-08',
      title: '빼기는 덜어 내기',
      shortDescription: '그림에서 덜어 내며 뺄셈의 뜻을 느껴요.',
      stage: EarlyMathStage.grade1,
      colorKey: 'coral',
      activities: ['그림에서 덜어 내기', '뺄셈 식 만들기', '한 자리 수 빼기', '남은 수 찾기'],
    ),
    EarlyMathUnit(
      id: 'early-number-09',
      title: '두 자리 수 계산',
      shortDescription: '십의 자리와 일의 자리를 살펴보며 계산해요.',
      stage: EarlyMathStage.grade2,
      colorKey: 'teal',
      activities: ['두 자리 수 읽기', '받아올림 없는 더하기', '받아내림 없는 빼기', '계산 결과 비교하기'],
    ),
    EarlyMathUnit(
      id: 'early-number-10',
      title: '생활 속 수학',
      shortDescription: '시간, 순서, 물건을 고르며 생활 속 수학을 만나요.',
      stage: EarlyMathStage.grade2,
      colorKey: 'green',
      activities: [
        '정각 시계 읽기',
        '몇 시간 몇 분 뒤',
        '차례와 순서 알기',
        '물건의 개수 세기',
        '간단한 돈 계산하기',
      ],
    ),
    EarlyMathUnit(
      id: 'early-number-11',
      title: '규칙 이어 보기',
      shortDescription: '색, 모양, 숫자의 반복 규칙을 찾아 이어 가요.',
      stage: EarlyMathStage.grade2,
      colorKey: 'purple',
      activities: ['색깔 규칙 찾기', '모양 규칙 찾기', '숫자 규칙 이어 보기', '다음에 올 그림 고르기'],
    ),
  ];

  static List<EarlyMathUnit> unitsFor(EarlyMathStage stage) => [
    for (final unit in units)
      if (unit.stage == stage) unit,
  ];
}
