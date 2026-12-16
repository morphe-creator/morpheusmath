import 'staged_reading_models.dart';

// Source: docs/staged_reading/SCI-S1-03_반짝이면_다_붙을까_원고.txt
const kScienceReadingMagnet = StagedReadingUnit(
  id: 'SR-science-S1-03',
  field: 'science',
  fieldLabelKo: '과학',
  stage: 1,
  number: 3,
  kind: StagedReadingUnitKind.unit,
  title: "반짝이면 다 붙을까?",
  storyParagraphs: [
    "자석에 딱 붙은 클립",
    "지우의 책상에 모양이 비슷한 클립이 두 개 있었어요. 선생님은 하나는 쇠로, 하나는 플라스틱으로 만들었다고 알려 주셨어요.",
    "지우는 빨간 막대 자석의 한쪽 끝을 쇠 클립 가까이에 가져갔어요. 딱! 쇠 클립이 움직여 자석에 붙었어요. 지우는 쇠 클립을 떼고, 자석의 같은 끝을 플라스틱 클립에 가까이 댔어요. 플라스틱 클립은 그대로 있었어요.",
    "책상에 반짝이는 은박지도 있었어요. 선생님은 알루미늄이라는 금속을 종이처럼 얇게 편 것이라고 했어요.",
    "“이것도 반짝이니까 붙을 것 같아.”",
    "지우는 같은 자석을 은박지 가까이에 가져갔어요. 은박지는 책상 위에 그대로 있었어요.",
    "“어? 반짝이는 것만 보고는 모르겠네.”",
  ],
  explainParagraphs: [
    "겉모습 말고 무엇을 볼까?",
    "자석은 닿기 전에도 쇠 클립처럼 일부 물건을 끌어당겨요. 이야기에서 쇠 클립은 움직여 붙었지만, 플라스틱 클립과 은박지는 붙지 않았어요.",
    "쇠와 알루미늄은 둘 다 금속이에요. 하지만 지우가 자석을 가까이 대었을 때는 서로 다른 결과가 나왔어요. 반짝이는 빛깔이나 모양만 보고 붙을지 정하기는 어려워요. 먼저 짐작하고, 실제로 가까이 대어 확인할 수 있어요.",
  ],
  introPlacement: StagedReadingIntroPlacement.frontHint,
  frontHint: ["지우가 미리 짐작한 일과 실제로 본 일을 나누어 읽어요."],
  connect: [
    "선생님이 준비한 큰 자석과 물건을 관찰해요. 붙을지 먼저 짐작하고, 확인한 뒤 생각이 어떻게 바뀌었는지 말해 보세요. 작은 자석은 입에 넣지 않아요.",
  ],
  glossary: {
    "짐작": "확인하기 전에 그럴 것이라고 생각하는 것. 예) 반짝이는 은박지도 붙을 거라고 짐작해요.",
    "재료": "물건을 만드는 데 쓰는 것. 예) 이 클립은 플라스틱을 재료로 만들었어요.",
    "끌어당기다": "자기 쪽으로 오게 하다. 예) 자석이 쇠 클립을 자기 쪽으로 끌어당겨요.",
  },
  questions: [
    StagedReadingQuestion(
      id: 'SR-science-S1-03-Q1',
      no: 1,
      prompt: "지우가 처음으로 자석을 가까이 가져간 물건은 무엇인가요?",
      choices: ["은박지", "쇠 클립", "플라스틱 클립", "책상"],
      answerIndex: 1,
      explanation: "‘쇠 클립 가까이에 가져갔어요’가 먼저 나와요. 그 뒤에 플라스틱 클립과 은박지를 살폈어요.",
      passageRef: 'story',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-03-Q2',
      no: 2,
      prompt: "지우가 두 클립을 비교할 때 실제로 본 일은 무엇인가요?",
      choices: [
        "두 클립이 모두 자석에 붙었어요.",
        "두 클립이 모두 제자리에 있었어요.",
        "쇠 클립이 움직여 자석에 붙었어요.",
        "플라스틱 클립만 자석에 붙었어요.",
      ],
      answerIndex: 2,
      explanation: "쇠 클립이 ‘딱!’ 하고 붙었고 플라스틱 클립은 그대로였어요. 어떤 물건이 움직였는지 따로 찾아 보세요.",
      passageRef: 'story',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-03-Q3',
      no: 3,
      prompt: "지우가 은박지를 확인하기 전에 한 짐작은 무엇인가요?",
      choices: [
        "은박지도 반짝이니까 붙을 것 같아요.",
        "쇠 클립이 자석에 붙었어요.",
        "플라스틱 클립이 그대로 있었어요.",
        "은박지가 움직이지 않았어요.",
      ],
      answerIndex: 0,
      explanation: "‘붙을 것 같아’는 확인하기 전에 한 생각이에요. 나머지는 지우가 보고 난 뒤 알게 된 일이에요.",
      passageRef: 'story',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-03-Q4',
      no: 4,
      prompt: "모양이 비슷한 두 클립의 결과가 달랐어요. 글에서 그 까닭을 찾을 때 무엇을 살펴야 하나요?",
      choices: [
        "어느 클립을 맨 처음 살폈는지",
        "두 클립의 이름이 몇 글자인지",
        "책상 위에서 각 클립이 놓인 쪽",
        "두 클립을 무엇으로 만들었는지",
      ],
      answerIndex: 3,
      explanation:
          "같은 자석의 같은 끝을 가까이 댔지만 하나는 쇠, 하나는 플라스틱이었어요. 모양보다 만든 재료를 살펴야 해요.",
      passageRef: 'explain',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-03-Q5',
      no: 5,
      prompt: "반짝이는 단추를 발견했어요. 글에서 배운 방법대로 하려면 어떻게 하나요?",
      choices: [
        "자석을 단추에 가까이 대고 결과를 확인해요.",
        "동그란 단추이므로 자석에 붙는다고 정해요.",
        "은박지와 색이 비슷하므로 안 붙는다고 정해요.",
        "단추를 다른 클립에 가까이 대고 결과를 확인해요.",
      ],
      answerIndex: 0,
      explanation: "은박지는 반짝였지만 붙지 않았어요. 새 물건도 겉모습만 보고 정하지 않고 자석을 대어 직접 확인해요.",
      passageRef: 'explain',
    ),
  ],
);
