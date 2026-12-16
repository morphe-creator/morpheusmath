import 'staged_reading_models.dart';

// Source: docs/staged_reading/SCI-S1-02_별그림자_원고.txt
const kScienceReadingShadow = StagedReadingUnit(
  id: 'SR-science-S1-02',
  field: 'science',
  fieldLabelKo: '과학',
  stage: 1,
  number: 2,
  kind: StagedReadingUnitKind.unit,
  title: "별 그림자가 사라진 까닭",
  storyParagraphs: [
    "벽에 나타난 별",
    "지우가 교실 벽에 손전등을 비췄어요. 벽에 동그란 빛이 보였어요.",
    "지우는 두꺼운 종이로 만든 별을 손전등과 벽 사이에 들었어요. 벽에 어두운 별 모양이 생겼어요.",
    "“별이 벽에 나타났어!”",
    "지우는 손전등을 그대로 두었어요. 종이 별만 빛이 닿지 않는 옆쪽으로 옮겼어요.",
    "벽에서 별 그림자가 사라졌어요. 동그란 빛은 그대로 있었어요.",
    "“불을 끈 것도 아닌데 왜 별이 사라졌을까?”",
  ],
  explainParagraphs: [
    "빛이 지나가는 길",
    "손전등에서 나온 빛이 벽에 닿으면 벽이 밝아 보여요. 빛이 지나가는 길에 두꺼운 종이를 두면, 종이에 막힌 빛은 그 뒤의 벽에 닿지 못해요. 그래서 밝은 곳 사이에 어두운 그림자가 생겨요.",
    "종이를 빛이 지나가지 않는 곳으로 옮기면, 이제 종이가 손전등 빛을 막지 않아요. 다시 빛이 벽에 닿아요.",
  ],
  introPlacement: StagedReadingIntroPlacement.frontHint,
  frontHint: ["무엇을 그대로 두고, 무엇을 바꾸었는지 찾아요."],
  connect: [
    "그림자놀이를 할 때 종이 대신 손으로 빛을 가려 보세요. 손 모양을 바꾸면 벽의 그림자는 어떻게 달라질까요? 손전등은 사람이나 동물의 눈에 비추지 않아요.",
  ],
  glossary: {
    "비추다": "빛이 어떤 곳에 닿게 하다. 예) 손전등으로 바닥을 비춰요.",
    "가리다": "무언가 앞을 막아 그 뒤에 바로 닿거나 보이지 않게 하다. 예) 종이가 벽으로 가는 빛을 가렸어요.",
    "그림자": "물건에 빛이 막혀 그 뒤에 생긴 어두운 부분. 예) 가로등 아래 바닥에 내 그림자가 보여요.",
  },
  questions: [
    StagedReadingQuestion(
      id: 'SR-science-S1-02-Q1',
      no: 1,
      prompt: "지우가 처음에 벽을 비춘 것은 무엇인가요?",
      choices: ["창문", "손전등", "거울", "휴대 전화"],
      answerIndex: 1,
      explanation: "이야기 첫 문장에 지우가 ‘손전등’을 벽에 비췄다고 나와요.",
      passageRef: 'story',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-02-Q2',
      no: 2,
      prompt: "종이 별을 옮길 때 지우가 그대로 둔 것은 무엇인가요?",
      choices: ["별의 자리", "별을 든 손", "벽에 보인 별 그림자", "켜진 손전등"],
      answerIndex: 3,
      explanation: "‘손전등을 그대로 두었어요’라는 문장이 근거예요. 옆으로 옮긴 것은 종이 별이에요.",
      passageRef: 'story',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-02-Q3',
      no: 3,
      prompt: "종이 별을 옆으로 옮긴 뒤 벽에서 무엇이 보였나요?",
      choices: [
        "동그란 빛만 보였어요.",
        "별 그림자만 보였어요.",
        "빛과 별 그림자가 모두 보였어요.",
        "빛도 별 그림자도 보이지 않았어요.",
      ],
      answerIndex: 0,
      explanation:
          "마지막 문단에서 그림자는 사라졌지만 동그란 빛은 남았어요. 손전등이 꺼졌다면 동그란 빛도 사라졌을 거예요.",
      passageRef: 'story',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-02-Q4',
      no: 4,
      prompt: "설명 글에 따르면 별로 가려졌던 벽이 어둡게 보인 까닭은 무엇인가요?",
      choices: [
        "벽이 종이 별을 밀어냈기 때문이에요.",
        "종이 별이 손전등의 불을 껐기 때문이에요.",
        "종이 별이 벽으로 가는 빛을 막았기 때문이에요.",
        "종이 별이 벽에 닿았기 때문이에요.",
      ],
      answerIndex: 2,
      explanation:
          "첫 설명 문단에 두꺼운 종이에 막힌 빛이 그 뒤의 벽에 닿지 못한다고 했어요. 종이가 벽에 닿을 필요는 없어요.",
      passageRef: 'explain',
    ),
    StagedReadingQuestion(
      id: 'SR-science-S1-02-Q5',
      no: 5,
      prompt: "새 종이 배로 같은 놀이를 해요. 두 글을 읽고 생각해 보세요. 종이 배 그림자를 보려면 어떻게 해야 하나요?",
      choices: [
        "손전등과 벽 사이에서 종이 배로 빛을 가려요.",
        "손전등과 벽 사이에 종이 배를 두고 불을 꺼요.",
        "벽에 빛을 비추고 종이 배는 손전등 뒤에 둬요.",
        "손전등 빛을 벽에 비추고 종이 배는 빛이 닿지 않는 옆에 둬요.",
      ],
      answerIndex: 0,
      explanation:
          "이야기에서는 종이 별을 빛이 지나가는 곳에 둬야 그림자가 보였어요. 설명 글의 원리를 종이 배에 옮기면, 켠 손전등과 벽 사이에서 빛을 막아야 해요. 불을 끄거나 빛이 지나가지 않는 곳에 물건을 두면 이 놀이에서 벽에 그 모양이 나타나지 않아요.",
      passageRef: 'explain',
    ),
  ],
);
