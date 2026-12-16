import 'dart:math';

import 'package:flutter/material.dart';
import 'science_assessment_menu.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';

const spectrumUnit = '빛과 스펙트럼';
const spectrumOx = <AssessmentItem>[
  AssessmentItem(
    id: 'S06-OX1',
    prompt: "연속 스펙트럼에서는 넓은 파장 범위에 빛이 이어져 나타나요.",
    clauses: ["연속 스펙트럼에서는", "넓은 파장 범위에 빛이", "이어져 나타나요."],
    explanation: "일정 범위에 빛이 연속해서 나타나는지가 기준이에요.",
  ),
  AssessmentItem(
    id: 'S06-OX2',
    prompt: "두 광원 모두 빛을 내요. 두 광원이 내는 빛의 스펙트럼은 모두 연속 스펙트럼이에요. 분광기는 빛을 파장에 따라 나누어 보여 줘요.",
    statementContext: "뜨겁게 달군 금속 A와 들뜬 저밀도 기체 B에서 나온 빛을 각각 분광기로 관측해요.",
    clauses: [
      "두 광원 모두 빛을 내요.",
      "두 광원이 내는 빛의 스펙트럼은 모두 연속 스펙트럼이에요.",
      "분광기는 빛을 파장에 따라 나누어 보여 줘요.",
    ],
    falseClause: 1,
    correction: "달군 금속 A에서는 연속 스펙트럼이, 저밀도 기체 B에서는 밝은 선 스펙트럼이 나타나요.",
    explanation: "둘 다 빛을 내지만 파장의 분포가 달라요. 들뜬 기체의 원자에서는 에너지 차이에 해당하는 특정 파장의 빛이 나와요.",
  ),
  AssessmentItem(
    id: 'S06-OX3',
    prompt: "연속광이 더 차가운 기체를 지나면 그 기체가 흡수한 파장에서는 빛이 약해져 어두운 선이 나타날 수 있어요.",
    clauses: [
      "연속광이 더 차가운 기체를 지나면",
      "그 기체가 흡수한 파장에서는",
      "빛이 약해져 어두운 선이 나타날 수 있어요.",
    ],
    explanation: "흡수 기체를 지나며 그 파장의 빛이 약해져요.",
  ),
  AssessmentItem(
    id: 'S06-OX4',
    prompt: "흡수와 방출에서 원자가 주고받는 에너지의 크기는 같아요. 흡수선과 방출선의 파장은 서로 달라요. 흡수선은 주변보다 어둡게, 방출선은 주변보다 밝게 나타나요.",
    statementContext: "같은 원소에서 같은 두 에너지 준위 사이의 흡수와 방출을 비교해요.",
    clauses: [
      "흡수와 방출에서 원자가 주고받는 에너지의 크기는 같아요.",
      "흡수선과 방출선의 파장은 서로 달라요.",
      "흡수선은 주변보다 어둡게, 방출선은 주변보다 밝게 나타나요.",
    ],
    falseClause: 1,
    correction: "흡수선과 방출선의 파장은 같아요.",
    explanation: "같은 전이의 에너지 차가 같으므로 빛의 파장도 같아요.",
  ),
  AssessmentItem(
    id: 'S06-OX5',
    prompt: "프리즘은 이미 들어온 빛을 파장에 따라 다른 방향으로 나누며 새 원소를 만드는 장치는 아니에요.",
    clauses: ["프리즘은 이미 들어온 빛을", "파장에 따라 다른 방향으로 나누며", "새 원소를 만드는 장치는 아니에요."],
    explanation: "분광은 원래 빛을 파장별로 구분하는 과정이에요.",
  ),
  AssessmentItem(
    id: 'S06-OX6',
    prompt:
        "노란 선 하나만 같아도 두 기체에 들어 있는 원소가 같다고 확정할 수 있어요. 서로 다른 원소도 비슷한 색의 선을 낼 수 있어요. 각 원소의 특징을 확인하려면 여러 선의 파장을 비교할 수 있어요.",
    clauses: [
      "노란 선 하나만 같아도 두 기체에 들어 있는 원소가 같다고 확정할 수 있어요.",
      "서로 다른 원소도 비슷한 색의 선을 낼 수 있어요.",
      "각 원소의 특징을 확인하려면 여러 선의 파장을 비교할 수 있어요.",
    ],
    falseClause: 0,
    correction: "노란 선 하나만으로는 두 기체에 들어 있는 원소가 같다고 확정할 수 없어요.",
    explanation: "비슷한 색으로 보이는 서로 다른 파장선을 구분해야 해요.",
  ),
  AssessmentItem(
    id: 'S06-OX7',
    prompt: "미지 기체의 여러 선이 수소의 특징적인 선과 대응하면 수소가 들어 있다는 근거가 돼요.",
    clauses: ["미지 기체의 여러 선이", "수소의 특징적인 선과 대응하면", "수소가 들어 있다는 근거가 돼요."],
    explanation: "여러 파장의 일치는 그 원소가 있다는 근거지만, 다른 원소가 없다는 뜻은 아니에요.",
  ),
  AssessmentItem(
    id: 'S06-OX8',
    prompt:
        "한 천체의 밝은 선을 봤을 때 그 선 하나의 밝기만으로 원소의 함량을 확정해요. 실제 밝기는 관측 조건에도 영향을 받아요.",
    clauses: [
      "한 천체의 밝은 선을 봤을 때",
      "그 선 하나의 밝기만으로 원소의 함량을 확정해요.",
      "실제 밝기는 관측 조건에도 영향을 받아요.",
    ],
    falseClause: 1,
    correction: "선 하나의 밝기만으로 원소의 함량을 확정할 수 없어요.",
    explanation: "밝기는 온도, 관측 조건 등에도 달라져요. 이 모형은 세기를 비교하는 자료가 아니에요.",
  ),
  AssessmentItem(
    id: 'S06-OX9',
    prompt: "분광 그림에서 가로축이 파장이면 두 선의 파장 위치를 비교할 때 두 그림의 가로 눈금도 확인해야 해요.",
    clauses: [
      "분광 그림에서 가로축이 파장이면",
      "두 선의 파장 위치를 비교할 때",
      "두 그림의 가로 눈금도 확인해야 해요.",
    ],
    explanation: "그림 너비가 다르면 같은 위치처럼 보여도 실제 파장은 다를 수 있어요.",
  ),
  AssessmentItem(
    id: 'S06-OX10',
    prompt: "연속 스펙트럼에 나타난 어두운 선은 해당 파장의 빛이 기체를 지나면서 더 강해진 부분이에요.",
    clauses: ["연속 스펙트럼에 나타난 어두운 선은", "해당 파장의 빛이 기체를 지나면서", "더 강해진 부분이에요."],
    falseClause: 2,
    correction: "약해진 부분이에요.",
    explanation: "흡수된 파장의 빛은 주변 파장보다 약하게 기록돼요.",
  ),
  AssessmentItem(
    id: 'S06-OX11',
    prompt:
        "같은 백열등의 빛을 두 번 나눠 볼 때 한쪽에만 차가운 기체를 두면 두 기록의 바탕은 이어져도 한쪽에만 흡수선이 보일 수 있어요.",
    clauses: [
      "같은 백열등의 빛을 두 번 나눠 볼 때",
      "한쪽에만 차가운 기체를 두면",
      "두 기록의 바탕은 이어져도 한쪽에만 흡수선이 보일 수 있어요.",
    ],
    explanation:
        "광원은 같으니 두 기록 모두 연속 띠가 바탕이에요. 기체를 통과한 쪽에서만 기체가 흡수한 파장의 세기가 줄어요.",
  ),
  AssessmentItem(
    id: 'S06-OX12',
    prompt: "연속광이 없는 어두운 곳에서 들뜬 저밀도 기체가 내는 빛을 보았더니 밝은 띠 위에 어두운 선이 나타났어요.",
    clauses: [
      "연속광이 없는 어두운 곳에서",
      "들뜬 저밀도 기체가 내는 빛을 보았더니",
      "밝은 띠 위에 어두운 선이 나타났어요.",
    ],
    falseClause: 2,
    correction: "기체가 내는 빛만 보므로 어두운 배경 위에 밝은 선이 나타나요.",
    explanation:
        "배경을 먼저 확인해요. 약해질 연속광이 없다면 흡수선 모양이 아니라 기체가 직접 낸 밝은 선을 찾는 게 맞아요.",
  ),
  AssessmentItem(
    id: 'S06-OX13',
    prompt:
        "별빛에 어두운 선이 있을 때 그 위치가 기준 원소의 방출선들과 맞으면 별 대기에 그 원소가 있다는 근거로 쓸 수 있어요.",
    clauses: [
      "별빛에 어두운 선이 있을 때",
      "그 위치가 기준 원소의 방출선들과 맞으면",
      "별 대기에 그 원소가 있다는 근거로 쓸 수 있어요.",
    ],
    explanation:
        "겉모양은 밝은 선과 어두운 선으로 달라도, 같은 전이를 비교하면 파장 위치가 같아요. 그 일치가 원소의 단서예요.",
  ),
  AssessmentItem(
    id: 'S06-OX14',
    prompt:
        "기체의 방출선과 별빛의 흡수선은 겉모양이 달라요. 그래서 두 자료의 파장 위치는 비교할 수 없어요. 두 기록의 단위는 모두 nm예요.",
    clauses: [
      "기체의 방출선과 별빛의 흡수선은 겉모양이 달라요.",
      "그래서 두 자료의 파장 위치는 비교할 수 없어요.",
      "두 기록의 단위는 모두 nm예요.",
    ],
    falseClause: 1,
    correction: "겉모양이 달라도 같은 단위의 파장 위치를 비교할 수 있어요.",
    explanation:
        "분광 기록의 역할을 구분해 보세요. 밝고 어두운지는 생성 방식, 파장 위치는 같은 원소의 같은 전이를 찾는 근거예요.",
  ),
  AssessmentItem(
    id: 'S06-OX15',
    prompt:
        "시료의 여러 선이 기준 A에 맞고 A에 없는 다른 선도 관측됐다면 A가 있다는 판단과 그 나머지 선의 해석을 나눠야 해요.",
    clauses: [
      "시료의 여러 선이 기준 A에 맞고",
      "A에 없는 다른 선도 관측됐다면",
      "A가 있다는 판단과 그 나머지 선의 해석을 나눠야 해요.",
    ],
    explanation: "A의 선이 맞는다고 해서 모든 선의 출처가 A인 것은 아니에요. 남는 선은 다른 원소인지 별도로 비교해요.",
  ),
  AssessmentItem(
    id: 'S06-OX16',
    prompt:
        "안 보인 선을 근거로 그 원소가 없다고 확정해요. 기준선 두 개 중 하나만 검출됐어요. 나머지 하나는 장비의 측정 범위 밖에 있어요.",
    clauses: [
      "안 보인 선을 근거로 그 원소가 없다고 확정해요.",
      "기준선 두 개 중 하나만 검출됐어요.",
      "나머지 하나는 장비의 측정 범위 밖에 있어요.",
    ],
    falseClause: 0,
    correction: "측정 범위 밖의 선으로 그 원소의 부재를 확정할 수 없어요.",
    explanation: "측정하지 못한 것과 측정했는데 나오지 않은 것은 달라요. 범위를 넓혀 확인할 때까지 판단을 유보해요.",
  ),
  AssessmentItem(
    id: 'S06-OX17',
    prompt:
        "두 분광 그림에서 가로 눈금의 시작과 끝이 다르면 같은 가로 길이의 중앙에 그려진 선도 실제 파장은 서로 다를 수 있어요.",
    clauses: [
      "두 분광 그림에서 가로 눈금의 시작과 끝이 다르면",
      "같은 가로 길이의 중앙에 그려진 선도",
      "실제 파장은 서로 다를 수 있어요.",
    ],
    explanation:
        "400~700 nm의 가운데는 550 nm지만 500~700 nm의 가운데는 600 nm예요. 그림의 비율 대신 숫자 눈금을 읽어요.",
  ),
  AssessmentItem(
    id: 'S06-OX18',
    prompt:
        "두 선의 파장은 480 nm와 630 nm예요. 630 nm가 더 짧은 파장이에요. 가로축은 오른쪽으로 갈수록 파장이 커져요.",
    clauses: [
      "두 선의 파장은 480 nm와 630 nm예요.",
      "630 nm가 더 짧은 파장이에요.",
      "가로축은 오른쪽으로 갈수록 파장이 커져요.",
    ],
    falseClause: 1,
    correction: "630 nm가 더 긴 파장이에요.",
    explanation: "nm는 같은 단위예요. 색 느낌으로 판단하지 말고 480과 630을 직접 비교하면 돼요.",
  ),
  AssessmentItem(
    id: 'S06-OX19',
    prompt: "흡수선이 어둡게 보이는 것은 그 파장 쪽 빛이 주변보다 약하다는 뜻이므로 기록된 빛의 세기가 꼭 0일 필요는 없어요.",
    clauses: [
      "흡수선이 어둡게 보이는 것은",
      "그 파장 쪽 빛이 주변보다 약하다는 뜻이므로",
      "기록된 빛의 세기가 꼭 0일 필요는 없어요.",
    ],
    explanation: "어두운 선은 주변과의 상대적인 차이로 보일 수 있어요. ‘약해짐’과 ‘완전히 사라짐’을 구별해요.",
  ),
  AssessmentItem(
    id: 'S06-OX20',
    prompt:
        "이 기록만으로 그 기체의 고유 흡수선을 찾았다고 볼 수 있어요. 기체를 지난 뒤 띠의 모든 부분이 비슷하게 어두워졌어요. 특정 파장에 좁은 어두운 선은 생기지 않았어요.",
    clauses: [
      "이 기록만으로 그 기체의 고유 흡수선을 찾았다고 볼 수 있어요.",
      "기체를 지난 뒤 띠의 모든 부분이 비슷하게 어두워졌어요.",
      "특정 파장에 좁은 어두운 선은 생기지 않았어요.",
    ],
    falseClause: 0,
    correction: "이 기록만으로 그 기체의 고유 흡수선을 찾았다고 볼 수 없어요.",
    explanation: "전체가 흐려지는 것과 일부 파장에 좁은 선이 생기는 것은 달라요. 원소를 비교할 특징선이 관측되지 않았어요.",
  ),
  AssessmentItem(
    id: 'S06-OX21',
    prompt:
        "뜨겁고 조밀한 광원과 들뜬 저밀도 기체를 각각 보았더니 첫 기록에는 이어지는 띠, 둘째에는 밝은 선이 나왔어요. 두 기록은 같은 분광기로도 서로 다르게 나타날 수 있어요.",
    clauses: [
      "뜨겁고 조밀한 광원과 들뜬 저밀도 기체를 각각 보았더니",
      "첫 기록에는 이어지는 띠, 둘째에는 밝은 선이 나왔어요.",
      "두 기록은 같은 분광기로도 서로 다르게 나타날 수 있어요.",
    ],
    explanation:
        "분광기는 들어온 빛을 나눌 뿐이에요. 두 광원이 보내는 파장이 다르면 같은 기기로 봐도 기록 모양이 달라져요.",
  ),
  AssessmentItem(
    id: 'S06-OX22',
    prompt:
        "같은 기체를 보는 두 실험이에요. 같은 장치이므로 광원의 유무를 바꿔도 두 실험 결과는 반드시 같아요. 한 실험에만 뒤에서 연속광을 비춰요.",
    clauses: [
      "같은 기체를 보는 두 실험이에요.",
      "같은 장치이므로 광원의 유무를 바꿔도 두 실험 결과는 반드시 같아요.",
      "한 실험에만 뒤에서 연속광을 비춰요.",
    ],
    falseClause: 1,
    correction: "같은 장치라도 연속광 배경의 유무에 따라 관측되는 선의 모양이 달라질 수 있어요.",
    explanation:
        "기체 뒤에서 빛을 보내면 밝은 배경에서 약해진 파장을 볼 수 있어요. 배경 없이 들뜬 기체가 낸 빛을 보면 밝은 선이 보여요.",
  ),
  AssessmentItem(
    id: 'S06-OX23',
    prompt:
        "밝은 선의 파장 위치를 비교하는 활동에서 화면 색상 때문에 색을 구분하기 어렵다면 눈금과 선의 위치를 읽어 원소 후보를 비교할 수 있어요.",
    clauses: [
      "밝은 선의 파장 위치를 비교하는 활동에서",
      "화면 색상 때문에 색을 구분하기 어렵다면",
      "눈금과 선의 위치를 읽어 원소 후보를 비교할 수 있어요.",
    ],
    explanation: "같은 색 이름에 여러 파장이 들어갈 수 있어요. 숫자 눈금을 맞춘 비교가 색 이름보다 정밀해요.",
  ),
  AssessmentItem(
    id: 'S06-OX24',
    prompt:
        "그래도 겹친 선 하나만 비교하는 편이 두 원소를 구별하기에 더 좋아요. 두 원소의 대표선이 하나 겹칠 수 있어요. 겹치지 않는 다른 대표선도 자료에 있어요.",
    clauses: [
      "그래도 겹친 선 하나만 비교하는 편이 두 원소를 구별하기에 더 좋아요.",
      "두 원소의 대표선이 하나 겹칠 수 있어요.",
      "겹치지 않는 다른 대표선도 자료에 있어요.",
    ],
    falseClause: 0,
    correction: "겹치지 않는 다른 대표선까지 비교해야 두 원소를 더 잘 구별할 수 있어요.",
    explanation: "겹치는 선은 두 후보 모두를 지지할 수 있어요. 후보마다 다르게 나타나는 선이 구별에 더 유용해요.",
  ),
  AssessmentItem(
    id: 'S06-OX25',
    prompt: "분광기에서 고른 눈금 간격을 확인했더니 눈금 한 칸이 10 nm라면 세 칸의 차이는 30 nm로 읽어요.",
    clauses: [
      "분광기에서 고른 눈금 간격을 확인했더니",
      "눈금 한 칸이 10 nm라면",
      "세 칸의 차이는 30 nm로 읽어요.",
    ],
    explanation: "칸 수에 한 칸의 값을 곱해요. 선 자체의 넓이나 색의 개수를 세는 문제가 아니에요.",
  ),
  AssessmentItem(
    id: 'S06-OX26',
    prompt:
        "관측값을 기준과 맞추려면 모든 관측 파장에 10 nm를 더해요. 같은 분광기에서 모든 관측 위치가 10 nm 크게 기록됐어요. 기준 자료에는 그런 오류가 없어요.",
    clauses: [
      "관측값을 기준과 맞추려면 모든 관측 파장에 10 nm를 더해요.",
      "같은 분광기에서 모든 관측 위치가 10 nm 크게 기록됐어요.",
      "기준 자료에는 그런 오류가 없어요.",
    ],
    falseClause: 0,
    correction: "모든 관측 파장에서 10 nm를 빼요.",
    explanation: "기록값 = 실제값 + 10 nm예요. 실제값을 구하는 연산은 더하기의 반대인 빼기예요.",
  ),
  AssessmentItem(
    id: 'S06-OX27',
    prompt:
        "두 표본에서 같은 원소의 특징선 여러 개가 보이더라도 이 자료가 선의 위치만 나타냈다면 두 표본의 원소 함량이 같은지는 판단할 수 없어요.",
    clauses: [
      "두 표본에서 같은 원소의 특징선 여러 개가 보이더라도",
      "이 자료가 선의 위치만 나타냈다면",
      "두 표본의 원소 함량이 같은지는 판단할 수 없어요.",
    ],
    explanation:
        "원소를 구분하는 단서와 양을 재는 자료는 달라요. 함량 판단에는 세기와 측정 조건 같은 추가 정보가 필요해요.",
  ),
  AssessmentItem(
    id: 'S06-OX28',
    prompt:
        "얇은 기체가 특정 파장의 연속광을 흡수해요. 다른 파장의 빛까지 전부 사라져요. 들어오는 빛에는 기체가 흡수하지 않는 파장도 있어요.",
    clauses: [
      "얇은 기체가 특정 파장의 연속광을 흡수해요.",
      "다른 파장의 빛까지 전부 사라져요.",
      "들어오는 빛에는 기체가 흡수하지 않는 파장도 있어요.",
    ],
    falseClause: 1,
    correction: "다른 파장의 빛은 남을 수 있어요.",
    explanation:
        "특정 파장을 골라 약하게 만들기 때문에 연속 띠 위에 좁은 어두운 선이 나타나요. 전 구간이 비는 것은 아니에요.",
  ),
  AssessmentItem(
    id: 'S06-OX29',
    prompt:
        "시료에서 기준과 맞지 않는 선을 보았을 때 눈금 오차 가능성이 남아 있다면 눈금이 올바른지 확인한 뒤 새 원소 후보를 비교하는 편이 타당해요.",
    clauses: [
      "시료에서 기준과 맞지 않는 선을 보았을 때",
      "눈금 오차 가능성이 남아 있다면",
      "눈금이 올바른지 확인한 뒤 새 원소 후보를 비교하는 편이 타당해요.",
    ],
    explanation:
        "파장이 틀리게 기록되면 이미 알고 있는 같은 선도 어긋나 보여요. 측정 조건을 확인하고 남는 차이를 해석해요.",
  ),
  AssessmentItem(
    id: 'S06-OX30',
    prompt:
        "수소와 헬륨의 특징선을 함께 지닌 별빛이 있을 때 두 종류의 기준선이 각각 관측에 대응한다면 오직 수소만 있다는 결론이 가장 타당해요.",
    clauses: [
      "수소와 헬륨의 특징선을 함께 지닌 별빛이 있을 때",
      "두 종류의 기준선이 각각 관측에 대응한다면",
      "오직 수소만 있다는 결론이 가장 타당해요.",
    ],
    falseClause: 2,
    correction: "수소와 헬륨이 모두 관측을 설명하는 후보예요.",
    explanation: "수소와 맞는 선에만 주목하면 헬륨과 맞는 별도 단서를 놓쳐요. 두 기준을 모두 설명하는 결론을 골라요.",
  ),
];
final spectrumOne = <AssessmentItem>[
  AssessmentItem(
    id: 'S06-P1-1',
    prompt: "미지 시료의 관측선을 아래 두 기준으로 비교할 때, 가장 적절한 판단은?",
    options: [
      "A만 포함된 시료",
      "B만 포함된 시료",
      "A와 B가 함께 포함된 시료",
      "비교할 선이 없는 시료",
      "A와 B가 전혀 포함되지 않은 시료",
    ],
    correctOption: 2,
    explanation:
        "먼저 같은 눈금에서 위치를 맞춰요. 430·520 nm는 A, 460·610 nm는 B에 대응해요. A나 B 하나만으로는 다른 두 선을 설명하지 못하므로 둘이 섞인 판단이 적절해요.",
    material: _sampleBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-2',
    prompt: "미지 시료의 520 nm 선에 대응하는 기준은?",
    options: [
      "A 기준 430 nm",
      "B 기준 460 nm",
      "B 기준 610 nm",
      "A 기준 520 nm",
      "A와 B 기준 중 대응 없음",
    ],
    correctOption: 3,
    explanation:
        "520 nm 눈금을 위아래로 따라가요. A의 긴 파장선이 520 nm예요. 430 nm는 A의 다른 선이고, B의 460·610 nm는 위치가 달라요.",
    material: _sampleBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-3',
    prompt: "미지 시료의 610 nm 선이 기기 오작동으로 누락됐다면 어떻게 판단할까요?",
    options: [
      "460 nm가 남으니 B 가능성을 남기고 610 nm를 다시 관측한다",
      "B가 반드시 없다고 기록하고 다른 선은 더 비교하지 않는다",
      "520 nm가 보이므로 A가 전혀 포함되지 않았다고 기록한다",
      "누락된 선이 생겼으므로 파장 단위 자체를 바꾸어 보고한다",
      "610 nm가 없으니 시료의 모든 선이 A에 해당한다고 본다",
    ],
    correctOption: 0,
    explanation:
        "B의 또 다른 선 460 nm가 남아 있어요. 610 nm를 못 본 이유가 오작동이므로 B를 제외할 수 없어요. A의 520 nm는 B 여부를 가려 주지 않으니 누락 구간을 다시 측정해요.",
    material: _sampleBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-4',
    prompt: "미지 시료의 A와 B 함량이 같은지 이 자료만으로 말할 수 있나요?",
    options: [
      "선 개수가 같으니 반드시 A와 B의 함량이 같다",
      "A의 맨 왼쪽 선이 더 왼쪽이므로 A의 함량이 크다",
      "B의 가장 긴 파장이 더 크므로 B의 함량이 크다",
      "시료의 선 개수가 네 개라서 A와 B가 각각 절반이다",
      "그림에는 세기나 보정 정보가 없어 함량은 판단할 수 없다",
    ],
    correctOption: 4,
    explanation:
        "선의 위치는 종류를 가리는 단서예요. 선의 개수나 길고 짧은 파장을 함량으로 바꿔 읽을 수는 없어요. 함량을 비교하려면 세기와 관측 조건을 별도로 확인해야 해요.",
    material: _sampleBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-5',
    prompt: "B의 가장 긴 파장에 해당하는 선을 다시 찾는 가장 적절한 방법은?",
    options: [
      "A의 기준선 두 곳을 먼저 더한 값을 확인한다",
      "같은 파장 눈금에서 610 nm에 미지 시료의 선이 있는지 확인한다",
      "그림에 가장 많이 쓰인 색을 먼저 세어 빈도를 기록한다",
      "미지 시료의 첫 번째 선과 B 기준의 마지막 선을 비교한다",
      "두 그림의 총 길이를 재어 같으면 같은 원소라고 기록한다",
    ],
    correctOption: 1,
    explanation:
        "B의 두 선 460·610 nm 중 더 긴 것은 610 nm예요. 두 줄에서 그 눈금을 맞춰 확인해요. 선 순서나 막대 길이, 색 빈도는 파장이 같다는 근거가 아니에요.",
    material: _sampleBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-6',
    prompt: "두 기준의 대표선이 하나씩 겹칠 때, 기록 M에서 기준 R을 기준 S와 구별해 주는 선은?",
    options: [
      "460 nm의 공통선",
      "510 nm의 R 단독선",
      "580 nm의 S 단독선",
      "두 기준에 없는 620 nm",
      "두 기준 눈금의 시작점",
    ],
    correctOption: 1,
    explanation:
        "공통선 460 nm는 R과 S를 모두 지지해요. M의 나머지 선 510 nm는 R에만 맞고, S의 구별선은 580 nm예요. 620 nm나 눈금 시작점은 관측된 증거가 아니에요.",
    material: _overlapBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-7',
    prompt: "기준 S가 섞였는지 추가 조사하려면 무엇을 하는 게 가장 좋을까요?",
    options: [
      "510 nm를 기록해 R을 찾는다",
      "공통선 460 nm만 여러 번 확인한다",
      "기준선의 색 이름을 다시 적는다",
      "580 nm 부근의 약한 선을 다시 측정한다",
      "두 기준의 선 위치를 평균 낸다",
    ],
    correctOption: 3,
    explanation:
        "S를 구별할 파장은 580 nm예요. 460 nm는 R도 만들 수 있고, 510 nm는 R의 쪽 증거예요. 색 이름이나 파장의 평균은 S가 내는 실제 선을 확인해 주지 않아요.",
    material: _overlapBoard,
  ),
  AssessmentItem(
    id: 'S06-P1-8',
    prompt: "재측정에서 M에 460·510·580 nm의 선이 모두 보였어요. 모형의 두 기준으로 어떻게 설명할까요?",
    options: [
      "R과 S가 함께 설명할 수 있다",
      "R의 대표선 두 개만으로 설명된다",
      "S의 대표선 두 개만으로 설명된다",
      "460 nm 선은 두 기준에 없다고 봐야 한다",
      "선 세 개는 두 기준 어느 쪽과도 관련 없다",
    ],
    correctOption: 0,
    explanation:
        "R은 460·510 nm, S는 460·580 nm를 설명해요. R 또는 S 하나만 남기면 다른 쪽 고유선이 설명되지 않아요. 공통선이 두 번 그려져야 하는 것은 아니에요.",
    material: _overlapBoard,
  ),
];
final spectrumTwo = <AssessmentItem>[
  AssessmentItem(
    id: 'S06-P2-1',
    prompt: "자료 2에서 필터를 지난 뒤 새로 나타난 변화는?",
    options: [
      "연속광의 일부인 450·590 nm가 약해진다",
      "450·590 nm에만 밝은 선이 새로 나타난다",
      "모든 파장의 빛이 똑같이 약해진다",
      "540·650 nm만 남고 나머지 빛은 사라진다",
      "연속광의 모든 파장이 길어져 눈금 밖으로 이동한다",
    ],
    correctOption: 0,
    explanation:
        "윗줄과 아랫줄의 배경 띠는 이어져요. 새로 어두워진 위치만 찍으면 450·590 nm예요. 밝은 선이 생긴 것도, 모든 파장이 똑같이 감소한 것도 아니에요.",
    material: _filterBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-2',
    prompt: "필터를 지난 뒤 관측과 가장 잘 맞는 기준 기체는?",
    options: [
      "P만 해당한다",
      "Q만 해당한다",
      "P와 Q의 선이 모두 나타난다",
      "P와 Q 어느 쪽에도 선이 대응하지 않는다",
      "배경이 이어지므로 기준 파장을 비교할 수 없다",
    ],
    correctOption: 1,
    explanation:
        "아래 줄의 450·590 nm가 모두 Q와 맞아요. P의 540·650 nm에는 어두운 선이 없어요. 띠가 이어져도 그 위의 어두운 선을 비교할 수 있어요. 비교 범위는 이 모형의 두 기준이에요.",
    material: _filterBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-3',
    prompt: "같은 기체의 같은 전이에서 나오는 방출선을 그리면?",
    options: [
      "450·590 nm 사이가 밝은 띠 하나로 이어진다",
      "540·650 nm에 어두운 선이 두 개 남는다",
      "450·590 nm에 밝은 선이 나타난다",
      "모든 파장이 비어 있는 어두운 띠가 된다",
      "기준 P와 Q의 모든 선이 함께 나타난다",
    ],
    correctOption: 2,
    explanation:
        "흡수할 때와 방출할 때 같은 전이의 에너지 차는 같아요. 따라서 450·590 nm라는 위치는 유지되고, 어두운 선 대신 밝은 선으로 바뀌어요. 다른 기준인 P의 값으로 옮기거나 두 선 사이를 띠로 채우지 않아요.",
    material: _filterBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-4',
    prompt: "두 개의 검은 선만 보일 때 가장 신중한 결론은?",
    options: [
      "Q의 양이 광원보다 반드시 많다",
      "P는 어떤 조건에서도 빛을 흡수하지 않는다",
      "미지 기체의 모든 원소를 이미 확정했다",
      "Q와 대응하는 선이 관찰됐으나 다른 원소나 함량은 별도 판단이 필요하다",
      "검은 선 두 개의 파장을 더하면 원소를 유일하게 정할 수 있다",
    ],
    correctOption: 3,
    explanation:
        "두 위치가 Q의 기준선과 맞는다는 것까지만 확인했어요. 제시되지 않은 원소를 지우거나 Q의 양을 확정할 수는 없어요. 파장의 합도 원소를 구별하는 기준이 아니에요.",
    material: _filterBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-5',
    prompt: "측정 파장축 전체가 실제보다 5 nm 길게 읽혔다면 먼저 무엇을 할까요?",
    options: [
      "모든 관측 파장에서 5 nm를 빼고 기준선과 다시 비교한다",
      "첫 번째 어두운 선에서만 5 nm를 빼고 두 번째는 그대로 둔다",
      "모든 관측 파장에 5 nm를 더하고 기준선의 숫자도 같이 바꾼다",
      "관측된 파장 두 개를 더한 뒤 절반을 기준선과 비교한다",
      "눈금 오류는 밝기에만 영향을 주므로 비교는 그대로 한다",
    ],
    correctOption: 0,
    explanation:
        "기록값이 실제보다 5 nm 길다면 실제값은 기록값 − 5 nm예요. 전체에 같은 오류가 있으니 한 선만 고치거나 평균을 내면 안 돼요. 기준 자료는 바꾸지 않고 보정한 관측값을 대조해요.",
    material: _filterBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-6',
    prompt: "좁은 범위 기록 (나)를 기준 X·Y와 비교하면 어떤 해석이 적절할까요?",
    options: [
      "두 기준의 특징선이 모두 확인됐다",
      "660 nm가 안 보이므로 Y는 없다고 확정된다",
      "X의 두 선은 확인되고, Y는 추가 관측이 필요하다",
      "520 nm는 Y에만 있으므로 X를 제외한다",
      "어두운 선은 기준의 밝은 선과 비교할 수 없다",
    ],
    correctOption: 2,
    explanation:
        "460·520 nm는 X의 두 기준선과 맞아요. 520 nm는 Y와도 겹치고, Y만 구별해 주는 660 nm는 (나)의 범위 밖이에요. 660 nm를 못 본 건 Y가 없다는 증거가 아니에요. 흡수선과 방출선은 밝기 모양이 달라도 같은 파장 위치로 비교해요.",
    material: _bandBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-7',
    prompt: "같은 시료의 더 넓은 기록 (가)까지 함께 보면 뒤에 있는 기체에 대한 근거는 어떻게 달라질까요?",
    options: [
      "520 nm가 겹치므로 여전히 두 기준을 전혀 구별할 수 없다",
      "두 기록의 선 개수가 다르므로 시료가 바뀌었다",
      "660 nm에서 빛이 강해져 Y가 직접 빛을 냈다",
      "460 nm가 보이지만 기준 X는 빼야 한다",
      "X의 460 nm뿐 아니라 Y의 660 nm도 확인된다",
    ],
    correctOption: 4,
    explanation:
        "넓게 보면 460·520·660 nm에 어두운 선이 있어요. 460은 X, 660은 Y를 가려 주는 선이에요. 좁은 기록에 선이 하나 적은 건 관측 범위 차이예요. 660 nm는 밝은 선이 아니라 약해진 부분이에요.",
    material: _bandBoard,
  ),
  AssessmentItem(
    id: 'S06-P2-8',
    prompt: "(가)의 결과를 두고 ‘X와 Y의 양이 같다’고 말한 친구에게 무엇이라고 설명할까요?",
    options: [
      "공통선 하나가 있으니 두 원소의 양은 같다",
      "원소를 찾는 근거는 있지만 이 자료로 양은 비교할 수 없다",
      "두 원소 모두 대표선이 두 개라 양도 같다",
      "660 nm가 더 긴 파장이므로 Y의 양이 더 많다",
      "밝은 띠가 더 많이 남았으므로 X가 더 많다",
    ],
    correctOption: 1,
    explanation:
        "대표선 위치는 어느 원소가 있는지 가려내는 단서예요. 겹친 선의 수나 파장 크기는 농도의 단위가 아니고, 모형에도 실제 선의 세기나 보정 정보가 없어요. 양을 말하려면 별도 자료가 필요해요.",
    material: _bandBoard,
  ),
];

final spectrumAssessment = ScienceUnitAssessment(
  title: spectrumUnit,
  caption: '선의 위치로 증거를 찾아요',
  keyPrefix: 'spectrum-mode',
  ox: spectrumOx,
  one: spectrumOne,
  two: spectrumTwo,
  mixPracticeMaterials: true,
);

List<AssessmentItem> spectrumOxSession([Random? random]) =>
    spectrumAssessment.select(AssessmentMode.ox, random);

List<AssessmentItem> spectrumPracticeSession(
  List<AssessmentItem> bank, [
  Random? random,
]) => spectrumAssessment.select(
  identical(bank, spectrumOne)
      ? AssessmentMode.practice1
      : AssessmentMode.practice2,
  random,
);
Widget _sampleBoard(BuildContext context) => const _SpectrumBoard(
  title: '자료 1 · 방출선 비교',
  note: '연습용 자료. 세 막대는 같은 파장 눈금을 써요. 선의 밝기는 비교하지 않아요.',
  rows: [
    (label: '기준 A', lines: [430, 520], background: false),
    (label: '기준 B', lines: [460, 610], background: false),
    (label: '미지 시료', lines: [430, 460, 520, 610], background: false),
  ],
);

Widget _filterBoard(BuildContext context) => const _SpectrumBoard(
  title: '자료 2 · 필터 전후',
  note: '기준 P: 540·650 nm / 기준 Q: 450·590 nm. 예시 자료는 대표선의 위치만 나타내요.',
  rows: [
    (label: '필터 전', lines: [], background: true),
    (label: '필터 후', lines: [450, 590], background: true),
  ],
);

Widget _overlapBoard(BuildContext context) => const _SpectrumBoard(
  title: '자료 1-B · 겹치는 선',
  note: '모형 자료. 두 기준의 대표선은 같은 눈금으로 기록했어요.',
  rows: [
    (label: '기준 R', lines: [460, 510], background: false),
    (label: '기준 S', lines: [460, 580], background: false),
    (label: '시료 M', lines: [460, 510], background: false),
  ],
);
Widget _bandBoard(BuildContext context) => const _SpectrumBoard(
  title: '자료 2-B · 넓게 볼 때, 좁게 볼 때',
  note: '같은 시료를 두 범위에서 관측했어요. (나)는 440~600 nm 구간만 기록했어요. 음영 밖은 관측하지 않은 구간이에요.',
  rows: [
    (label: '기준 X 방출', lines: [460, 520], background: false),
    (label: '기준 Y 방출', lines: [520, 660], background: false),
    (label: '(가) 전체 흡수 기록', lines: [460, 520, 660], background: true),
    (label: '(나) 일부 흡수 기록', lines: [460, 520], background: true),
  ],
  limitedLast: true,
);

typedef _SpectrumRow = ({String label, List<int> lines, bool background});

class _SpectrumBoard extends StatelessWidget {
  const _SpectrumBoard({
    required this.title,
    required this.note,
    required this.rows,
    this.limitedLast = false,
  });
  final String title, note;
  final List<_SpectrumRow> rows;
  final bool limitedLast;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 6),
      Text(note, style: const TextStyle(height: 1.3)),
      const SizedBox(height: 10),
      for (final row in rows) ...[
        Text(row.label, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Semantics(
          container: true,
          image: true,
          label:
              '${row.label}: ${row.lines.isEmpty ? '400부터 700 나노미터까지 연속 띠' : row.lines.join(', ') + (row.background ? ' 나노미터에서 어두운 선' : ' 나노미터에 밝은 선')}',
          child: SizedBox(
            height: 27,
            child: CustomPaint(
              painter: _SpectrumLines(
                row.lines,
                row.background,
                limitedLast && row.label == rows.last.label,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text('400'), Text('500'), Text('600'), Text('700 nm')],
      ),
      const SizedBox(height: 6),
      const Text(
        '가는 안내선: 10 nm 간격',
        style: TextStyle(color: Color(0xFF506066), fontSize: 13),
      ),
    ],
  );
}

class _SpectrumLines extends CustomPainter {
  const _SpectrumLines(this.lines, this.background, this.limited);
  final List<int> lines;
  final bool background;
  final bool limited;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..color = const Color(0xFF162338);
    if (background) {
      paint.shader = const LinearGradient(
        colors: [
          Color(0xFF7647A6),
          Color(0xFF2459A4),
          Color(0xFF0DA684),
          Color(0xFFF6D868),
          Color(0xFFCB4446),
        ],
      ).createShader(rect);
    }
    canvas.drawRect(rect, paint);
    if (limited) {
      final mask = Paint()..color = const Color(0xff71808a);
      canvas.drawRect(
        Rect.fromLTRB(0, 0, size.width * 40 / 300, size.height),
        mask,
      );
      canvas.drawRect(
        Rect.fromLTRB(size.width * 200 / 300, 0, size.width, size.height),
        mask,
      );
    }
    for (var i = 1; i < 30; i++) {
      final x = size.width * i / 30;
      canvas.drawLine(
        Offset(x, size.height - (i % 10 == 0 ? 10 : 4)),
        Offset(x, size.height),
        Paint()..color = const Color(0x80FFFFFF),
      );
    }
    for (final line in lines) {
      final x = (line - 400) / 300 * size.width;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        Paint()
          ..strokeWidth = 4
          ..color = background
              ? const Color(0xFF101828)
              : const Color(0xFFB6FAF3),
      );
    }
  }

  @override
  bool shouldRepaint(_SpectrumLines prior) =>
      prior.lines != lines ||
      prior.background != background ||
      prior.limited != limited;
}
