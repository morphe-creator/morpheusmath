/// Astra batch 1 corrected independent review (41) and exact restricted SVG primitives.
const h1AstraBatch1Raw = r'''[
  {
    "code": "B1",
    "source_approved_code": "B1",
    "stageIds": [
      "고1-방정식-01/compute"
    ],
    "title": "복소수의 연산과 켤레",
    "difficulty": "기본",
    "displayTitle": "두 복소수의 곱",
    "problem": "i가 허수단위일 때 (2+3i)(1−i)를 a+bi 꼴로 나타내시오. 단, a와 b는 실수이다.",
    "prerequisite": {
      "prompt": "‘허수단위’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "허수단위는 제곱해서 −1이 되는 수로 정한 i야. 괄호를 푸는 규칙은 문자식과 같아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "곱의 준비",
        "explain": "괄호마다 항이 두 개야. 전개한 뒤 같은 종류를 모으려면 먼저 허수단위의 약속을 확인하자.",
        "question": "i와 i를 곱하면 어떤 값일까?",
        "choices": [
          "1",
          "−1"
        ],
        "answer": "−1",
        "feedback": [
          "음수의 제곱에 관한 실수의 성질을 i에 그대로 쓸 수 있는지 생각해 봐.",
          "맞아. 제곱하면 음의 실수가 돼."
        ],
        "boardAfter": [
          "i²=−1"
        ],
        "figureBefore": "실수부분·허수부분 두 칸을 비운다."
      },
      {
        "label": "네 번의 곱",
        "explain": "왼쪽의 2와 3i를 각각 오른쪽 두 항에 곱해. 특히 −i 앞에 붙은 부호를 같이 옮겨 적자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "2−2i+3i−3i²"
        ]
      },
      {
        "label": "마지막 항",
        "explain": "마지막 항에는 계수의 부호와 제곱의 부호가 함께 들어 있어.",
        "question": "−3i²만 계산하면 얼마일까?",
        "choices": [
          "3",
          "−3i",
          "−3"
        ],
        "answer": "3",
        "feedback": [
          "두 음수의 곱이라 양수가 돼.",
          "i를 한 번 곱한 식과 두 번 곱한 식을 구별해 봐.",
          "계수만 남기기 전에 제곱의 값을 대입해 봐."
        ],
        "boardAfter": [
          "−3i²=−3×(−1)=3"
        ]
      },
      {
        "label": "분류",
        "explain": "실수끼리는 실수끼리, i가 붙은 항끼리는 계수만 모으자. 허수부분은 i를 제외한 실수야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "실수부분 2+3, 허수부분 −2+3"
        ]
      },
      {
        "label": "두 부분 합치기",
        "explain": "마지막으로 두 묶음을 각각 더해 원래 요구한 순서로 써 보자.",
        "question": "전개한 곱을 정리한 결과는 무엇일까?",
        "choices": [
          "5−i",
          "5+i",
          "−1+i"
        ],
        "answer": "5+i",
        "feedback": [
          "허수항에서 절댓값이 더 큰 계수의 부호를 봐.",
          "실수부분은 5이고 허수부분은 1이야.",
          "제곱항을 실수 쪽으로 옮겨 적을 때의 부호를 다시 보자."
        ],
        "boardAfter": [
          "(2+3i)(1−i)=5+i"
        ],
        "figureAfter": "실수부분 5, 허수부분 1."
      },
      {
        "label": "검산과 마무리",
        "explain": "양쪽에 1−i의 켤레 1+i를 곱해 검산하자. 가운데 두 인수를 먼저 곱하면 전개 순서가 달라져.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(5+i)(1+i)=4+6i=2(2+3i), 1+i≠0"
        ]
      }
    ],
    "variant": {
      "problem": "(3+4i)÷(1−2i)를 a+bi 꼴로 나타내시오. a,b는 실수이다.",
      "reason": "곱은 바로 전개했지만 몫은 분모부터 실수로 만드는 편이 짧아. 몫을 두 실수로 놓고 계수를 비교해도 돼.",
      "solution": [
        "분모가 0이 아니므로 위아래에 1+2i를 곱해. 분모는 1−4i²=5야.",
        "분자는 3+10i+8i²=−5+10i야. 두 항을 각각 5로 나눠.",
        "답 · −1+2i",
        "검산 · (−1+2i)(1−2i)=−1+4+4i=3+4i"
      ]
    },
    "check": "(5+i)(1+i)=4+6i=2(2+3i), 1+i≠0",
    "status": "review_candidate"
  },
  {
    "code": "B2",
    "source_approved_code": "B2",
    "stageIds": [
      "고1-방정식-01/compute3",
      "고1-방정식-01/compute4"
    ],
    "title": "복소수 거듭제곱의 주기",
    "difficulty": "기본→응용",
    "displayTitle": "큰 지수의 계산",
    "problem": "허수단위 i에 대하여 i²⁰²⁷의 값을 구하시오.",
    "prerequisite": {
      "prompt": "‘지수법칙’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "같은 수를 거듭제곱한 것끼리 곱하면 지수를 더해. 예를 들어 a²·a³=a⁵이야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "처음 몇 항",
        "explain": "큰 지수부터 나누기 전에 작은 지수에서 출발하자. i를 두 번 곱하면 실수가 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "i¹=i, i²=−1"
        ],
        "figureBefore": "지수와 값을 적을 빈 두 줄만 둔다."
      },
      {
        "label": "묶음 완성",
        "explain": "앞에서 얻은 두 번째 거듭제곱을 다시 제곱해 보자. 같은 밑의 인수를 묶어서 없앨 수 있을까?",
        "question": "처음으로 값이 1이 되는 양의 지수는?",
        "choices": [
          "4",
          "2",
          "3"
        ],
        "answer": "4",
        "feedback": [
          "제곱의 값은 음수이고 홀수 거듭제곱은 허수야.",
          "제곱의 부호를 다시 확인해 봐.",
          "실수에 i를 한 번 더 곱하면 실수로 남을까?"
        ],
        "boardAfter": [
          "i⁴=(i²)²=1, iⁿ⁺⁴=iⁿ (n은 자연수)"
        ]
      },
      {
        "label": "큰 지수 나누기",
        "explain": "묶음을 최대한 많이 덜어 내자. 남기는 개수는 한 묶음의 크기보다 작아야 해.",
        "question": "완전한 묶음을 빼고 남는 지수는 얼마일까?",
        "choices": [
          "2",
          "1",
          "3"
        ],
        "answer": "3",
        "feedback": [
          "끝 두 자리까지 포함해 4의 배수를 빼 봐.",
          "바로 위의 배수까지 부족한 수와 남은 수는 달라.",
          "2024까지 묶었으니 세 인수가 남아."
        ],
        "boardAfter": [
          "2027=4×506+3"
        ]
      },
      {
        "label": "곱으로 분리",
        "explain": "지수의 덧셈을 같은 밑의 곱으로 풀어 쓰면 큰 부분이 얼마나 간단해지는지 보여.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "i²⁰²⁷=(i⁴)⁵⁰⁶·i³"
        ]
      },
      {
        "label": "주기표 읽기",
        "explain": "남은 세 인수 중 앞의 두 개를 먼저 곱한 뒤 마지막 i를 붙여 봐.",
        "question": "원래 식의 값은 무엇일까?",
        "choices": [
          "−i",
          "i",
          "1"
        ],
        "answer": "−i",
        "feedback": [
          "네 개씩 묶은 부분은 모두 1이고 i²·i=−i야.",
          "i를 두 번 더 곱했을 때 부호가 유지될까?",
          "나누어떨어질 때와 남는 인수가 있을 때를 구분해 봐."
        ],
        "boardAfter": [
          "i²⁰²⁷=−i"
        ],
        "figureAfter": "n=1,2,3,4의 값 i,−1,−i,1."
      },
      {
        "label": "검산과 마무리",
        "explain": "지수를 하나 올려 다음 주기의 끝에 도착하는지 확인해 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(−i)i=1=i²⁰²⁸, 2028=4×507"
        ]
      }
    ],
    "variant": {
      "problem": "(1+i)¹⁴을 a+bi 꼴로 나타내시오. a,b는 실수이다.",
      "reason": "밑이 합으로 바뀌었어. 지수를 곧장 4로 나누면 크기 변화를 놓쳐. 먼저 제곱을 계산해.",
      "solution": [
        "(1+i)²=2i이므로 (1+i)¹⁴=2⁷i⁷이야.",
        "i⁷=i³이고 2⁷=128이야. 묶음 밖의 수를 잊지 마.",
        "답 · −128i",
        "검산 · 네제곱으로 다시 묶으면 (−4)³·2i=−128i"
      ]
    },
    "check": "(−i)i=1=i²⁰²⁸, 2028=4×507",
    "status": "review_candidate"
  },
  {
    "code": "B3",
    "source_approved_code": "B3",
    "stageIds": [
      "고1-방정식-01/compute2"
    ],
    "title": "복소수가 서로 같을 조건·실수 조건",
    "difficulty": "기본→응용 하단",
    "displayTitle": "복소수 등식",
    "problem": "실수 a,b가 (a−1)+(b+2)i=3−i를 만족한다. 순서쌍 (a,b)를 구하시오.",
    "prerequisite": {
      "prompt": "‘복소수의 표현’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "실수 u,v를 써서 u+vi로 나타내. u와 v가 각각 실수부분과 허수부분이야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "부분의 의미",
        "explain": "a와 b가 실수라는 말에 밑줄을 긋자. 괄호 속에 허수단위가 더 숨어 있지 않아야 두 부분을 비교할 수 있어.",
        "question": "왼쪽의 허수부분은 어떤 값일까?",
        "choices": [
          "i를 포함한 항 전체",
          "문자 b 하나만",
          "i 앞 괄호 속 실수 전체"
        ],
        "answer": "i 앞 괄호 속 실수 전체",
        "feedback": [
          "허수항 전체와 그 항의 계수를 구분해 봐.",
          "괄호 안에서 어디까지가 i에 곱해지는지 봐.",
          "i 앞에 곱해진 실수 전체를 읽었어."
        ],
        "boardAfter": [
          "왼쪽의 실수부분 a−1, 허수부분 b+2"
        ],
        "figureBefore": "등호의 양쪽을 비교할 빈 표."
      },
      {
        "label": "실수부분",
        "explain": "서로 같은 복소수는 실수부분끼리 같아. 이 식에서는 a가 들어 있는 쪽부터 풀면 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a−1=3 → a=4"
        ]
      },
      {
        "label": "생략된 계수",
        "explain": "오른쪽에는 i 앞에 숫자가 보이지 않지? 부호까지 포함해 곱셈으로 되살려 봐.",
        "question": "허수부분끼리 비교한 등식은 무엇일까?",
        "choices": [
          "b+2=−1",
          "b+2=0",
          "b+2=1"
        ],
        "answer": "b+2=−1",
        "feedback": [
          "−i의 계수는 −1이야.",
          "오른쪽에 허수항이 있는지 다시 읽어 봐.",
          "숫자만 생략했을 때 앞의 기호도 사라지는지 보자."
        ],
        "boardAfter": [
          "b+2=−1"
        ]
      },
      {
        "label": "두 번째 미지수",
        "explain": "양변에서 2를 빼. 음수에서 양수를 빼면 수직선에서 더 왼쪽으로 가.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "b=−1−2=−3"
        ]
      },
      {
        "label": "순서 확인",
        "explain": "두 값을 구했으니 문제에서 요구한 순서에 맞춰 적자.",
        "question": "어느 순서쌍을 제출할까?",
        "choices": [
          "(4,−3)",
          "(−3,4)"
        ],
        "answer": "(4,−3)",
        "feedback": [
          "첫째 좌표가 a이고 둘째가 b야.",
          "두 값을 구한 순서와 좌표 이름을 확인해 봐."
        ],
        "boardAfter": [
          "(a,b)=(4,−3)"
        ],
        "figureAfter": "실수부분 3과 3, 허수부분 −1과 −1."
      },
      {
        "label": "검산과 마무리",
        "explain": "원래 식에서 두 괄호의 값을 따로 확인하면 순서와 부호를 동시에 점검할 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(4−1)+(−3+2)i=3−i"
        ]
      }
    ],
    "variant": {
      "problem": "실수 t에 대하여 (2+ti)(1−i)가 ⑴ 실수, ⑵ 순허수가 되는 t를 각각 구하시오.",
      "reason": "이번에는 비교할 오른쪽 수가 없어. 곱을 전개하고 각 조건에서 없어져야 할 부분을 찾아.",
      "solution": [
        "전개하면 (2+t)+(t−2)i야. 실수일 때는 t−2=0이야.",
        "순허수일 때는 2+t=0이면서 t−2≠0이어야 해.",
        "답 · ⑴ t=2, ⑵ t=−2",
        "검산 · 각각 대입하면 4와 −4i가 되어 순허수의 0 제외 조건도 맞아."
      ]
    },
    "check": "(4−1)+(−3+2)i=3−i",
    "status": "review_candidate"
  },
  {
    "code": "B5",
    "source_approved_code": "B5",
    "stageIds": [
      "고1-방정식-03/compute3"
    ],
    "title": "켤레근과 계수 역추론",
    "difficulty": "기본→응용",
    "displayTitle": "근에서 식 찾기",
    "problem": "실수 a,b에 대하여 x²+ax+b=0의 한 근이 1+4i이다. 다른 한 근과 a,b를 구하시오.",
    "prerequisite": {
      "prompt": "‘켤레복소수’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "실수부분은 두고 허수부분의 부호를 바꾼 수를 켤레라고 해. 합과 곱에 켤레를 취해도 각 항에 나눠 적용할 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "계수 읽기",
        "explain": "근 하나로 짝을 찾으려면 계수에 관한 조건을 먼저 읽어야 해. 등식 양쪽에 켤레를 취할 때를 생각해 봐.",
        "question": "여기서 켤레를 취해도 모든 계수가 유지되는 까닭은 무엇일까?",
        "choices": [
          "최고차항의 계수가 1이어서",
          "계수가 모두 실수여서"
        ],
        "answer": "계수가 모두 실수여서",
        "feedback": [
          "나머지 두 계수도 변하지 않는지까지 설명해야 해.",
          "방정식의 계수는 그대로이고 근만 켤레로 바뀌어."
        ],
        "boardAfter": [
          "실수 계수는 켤레를 취해도 그대로다."
        ],
        "figureBefore": "첫 근 1+4i만 적고 짝과 계수 칸은 비운다."
      },
      {
        "label": "짝이 되는 근",
        "explain": "주어진 근은 실수가 아니므로 켤레를 취하면 서로 다른 근이 하나 더 생겨. 이차식이라 이 둘로 충분해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "다른 근은 1−4i"
        ]
      },
      {
        "label": "합의 부호",
        "explain": "두 근을 α,β라고 하자. (x−α)(x−β)를 펼쳤을 때 x가 한 번만 나오는 항을 살펴봐.",
        "question": "일차항의 계수 a는 얼마일까?",
        "choices": [
          "−8i",
          "−2",
          "2"
        ],
        "answer": "−2",
        "feedback": [
          "두 근의 허수부분을 더할 때의 부호를 확인해.",
          "두 인수에서 상수항을 하나씩 꺼낼 때 각각 음의 부호가 붙어.",
          "근의 합과 전개한 일차항의 계수가 같은지 봐."
        ],
        "boardAfter": [
          "α+β=2, −a=2 → a=−2"
        ]
      },
      {
        "label": "곱의 부호",
        "explain": "상수항은 두 근을 곱하면 돼. 서로 켤레라서 가운데 항이 사라지는 합차 공식을 쓰자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "b=(1+4i)(1−4i)=1−(4i)²"
        ]
      },
      {
        "label": "상수항 결정",
        "explain": "마지막에는 i까지 함께 제곱해야 해. 이 수가 실수인지도 점검해 봐.",
        "question": "상수항은 얼마일까?",
        "choices": [
          "5",
          "−15",
          "17"
        ],
        "answer": "17",
        "feedback": [
          "곱에 등장한 4가 몇 개인지 세어 봐.",
          "숫자 4만 제곱한 것은 아닌지 봐.",
          "음수를 한 번 더 빼고 있어."
        ],
        "boardAfter": [
          "b=1−(−16)=17, 방정식은 x²−2x+17=0"
        ],
        "figureAfter": "두 근 1±4i, 합 2, 곱 17."
      },
      {
        "label": "검산과 마무리",
        "explain": "처음부터 근을 대입해도 풀 수 있지만 합과 곱을 쓰면 허수항이 일찍 사라져. 이번엔 대입으로 확인하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(1+4i)²−2(1+4i)+17=−15+8i−2−8i+17=0"
        ]
      }
    ],
    "variant": {
      "problem": "실수 a,b에 대하여 2x²+ax+b=0의 한 근이 2−i이다. a+b를 구하시오.",
      "reason": "켤레로 짝을 찾는 건 같아. 최고차항이 바뀌었으니 합과 곱을 계수에 그대로 옮기지 마.",
      "solution": [
        "두 근은 2±i이고 합은 4, 곱은 5야.",
        "−a/2=4, b/2=5에서 a=−8, b=10이야.",
        "답 · 2",
        "검산 · 2(x−2+i)(x−2−i)=2(x−2)²+2=2x²−8x+10"
      ]
    },
    "check": "(1+4i)²−2(1+4i)+17=−15+8i−2−8i+17=0",
    "status": "review_candidate"
  },
  {
    "code": "BV3",
    "source_approved_code": "BV3",
    "stageIds": [
      "고1-절댓값-02/compute"
    ],
    "title": "절댓값을 씌운 이차함수와 수평선 — 꺾인 높이로 교점 개수 나누기",
    "difficulty": "응용 상단",
    "displayTitle": "수평선과 네 교점",
    "problem": "실수 x에 대해 y=|x²−2x−3|의 그래프와 직선 y=t가 서로 다른 네 점에서 만나도록 하는 실수 t의 범위를 구하시오.",
    "prerequisite": {
      "prompt": "‘완전제곱과 절댓값’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "|u|는 수직선에서 u와 0의 거리야. 제곱 꼴은 0을 기준으로 해의 수를 가르는 데 유용해.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "높이의 기준",
        "explain": "교점의 개수가 달라지는 높이를 찾으려면 절댓값 안쪽 그래프부터 읽는 게 편해.",
        "question": "안쪽 식을 완전제곱으로 만든 결과는 무엇일까?",
        "choices": [
          "(x+1)²−4",
          "(x−1)²−4",
          "(x−1)²−3"
        ],
        "answer": "(x−1)²−4",
        "feedback": [
          "일차항의 부호를 확인해 봐.",
          "제곱에서 생긴 상수까지 보정했어.",
          "제곱을 전개해 상수항을 비교해 봐."
        ],
        "boardAfter": [
          "x²−2x−3=(x−1)²−4"
        ],
        "figureBefore": "좌표축과 절댓값 식만 제시한다. t는 고정하지 않는다."
      },
      {
        "label": "접히는 부분",
        "explain": "안쪽 식은 (x+1)(x−3)이기도 해. 두 영점 사이만 음수라 그 부분만 x축 위로 뒤집혀.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "영점 −1, 3  ·  (1,−4) → (1,4)"
        ]
      },
      {
        "label": "양의 높이",
        "explain": "t>0일 때 안쪽 값이 t이거나 −t이면 돼. 안쪽 값이 음수인 갈래를 정리해 봐.",
        "question": "안쪽 값이 −t일 때 제곱의 오른쪽은 무엇일까?",
        "choices": [
          "t−4",
          "4+t",
          "4−t"
        ],
        "answer": "4−t",
        "feedback": [
          "어느 쪽에 상수를 더해야 하는지 확인해.",
          "양의 높이에서 나온 식과 섞였는지 봐.",
          "상수를 이항하고 −t의 부호를 유지했어."
        ],
        "boardAfter": [
          "(x−1)²=4+t 또는 4−t"
        ]
      },
      {
        "label": "두 쌍이 될 조건",
        "explain": "첫 갈래는 t>0에서 늘 두 점이야. 두 번째도 서로 다른 두 점을 줘야 하고 두 갈래의 값이 겹쳐서는 안 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "t>0에서 네 점 ⇔ 4−t>0"
        ]
      },
      {
        "label": "경계 구별",
        "explain": "높이가 0이면 두 식이 같아지고, 봉우리에서는 안쪽 두 점이 하나로 합쳐져.",
        "question": "네 점이 생기는 범위는 어느 쪽일까?",
        "choices": [
          "0<t<4",
          "0≤t<4",
          "0<t≤4"
        ],
        "answer": "0<t<4",
        "feedback": [
          "양 끝에서 서로 다른 점의 수가 줄어들어.",
          "절댓값이 0인 두 식이 다른 해를 주는지 확인해.",
          "제곱이 0인 식의 서로 다른 해를 세어 봐."
        ],
        "boardAfter": [
          "t=0은 2점, t=4는 3점 → 0<t<4"
        ],
        "figureAfter": "y=|(x−1)²−4|와 y=3의 예시. 영점 −1,3과 봉우리 (1,4). 0과 4에서 각각 2점,3점.",
        "figureAfterAsset": "figures/BV3_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "범위 안과 밖에서 각각 수평선을 그려 보자. 음의 높이에는 점이 없다는 것도 확인해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "t=3이면 (x−1)²=7,1로 4점, t=5이면 9,−1로 2점"
        ]
      }
    ],
    "variant": {
      "problem": "방정식 |x²−2x−3|=t가 서로 다른 양의 실근을 정확히 세 개 갖도록 하는 실수 t를 구하시오.",
      "reason": "전체 교점 수를 센 뒤 x=0을 넘는 가지까지 따져야 해.",
      "solution": [
        "t>0에서 바깥쪽 두 근 1±√(4+t) 중 양수는 하나야.",
        "안쪽 두 근 1±√(4−t)가 모두 양수이고 달라야 하므로 0<4−t<1이야. t≤0에서는 세 양근이 불가능해.",
        "답 · 3<t<4",
        "검산 · t=3에서 안쪽 작은 근은 0, t=4에서 안쪽은 중근이므로 둘 다 제외해."
      ]
    },
    "check": "t=3이면 (x−1)²=7,1로 4점, t=5이면 9,−1로 2점",
    "status": "review_candidate"
  },
  {
    "code": "BV3_2",
    "source_approved_code": "BV3_2",
    "stageIds": [
      "고1-절댓값-02/compute2"
    ],
    "title": "절댓값 이차함수 방정식이 서로 다른 세 실근을 가질 때 — 접힌 봉우리 높이 읽기",
    "difficulty": "응용 상단",
    "displayTitle": "실근 수의 변화",
    "problem": "실수 k에 대하여 |x²−4x+3|=k의 서로 다른 실근 수를 k의 범위별로 분류하고, 정확히 세 개일 때의 k와 그 실근을 구하시오.",
    "prerequisite": {
      "prompt": "‘절댓값 그래프’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "함숫값에 절댓값을 씌우면 x축 아래에 있는 부분만 위로 뒤집혀. 같은 위치의 점은 한 번 세어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "먼저 걸러 내기",
        "explain": "절댓값의 결과가 어떤 부호를 가질 수 있는지부터 확인하자.",
        "question": "두 갈래로 풀기 전에 바로 제외할 수 있는 범위는?",
        "choices": [
          "k≤0",
          "k<0"
        ],
        "answer": "k<0",
        "feedback": [
          "안쪽이 0이 될 수 있는지 먼저 확인해야 해.",
          "절댓값은 음수가 될 수 없어."
        ],
        "boardAfter": [
          "k<0이면 해 없음"
        ],
        "figureBefore": "주어진 식과 빈 좌표축만 표시한다."
      },
      {
        "label": "접히는 높이",
        "explain": "x²−4x+3=(x−2)²−1이야. 원래 꼭짓점은 x축 아래라 접으면 위로 옮겨져.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "영점 1, 3  ·  접은 봉우리 (2,1)"
        ]
      },
      {
        "label": "두 식 세기",
        "explain": "k>0일 때 (x−2)²=1+k 또는 1−k야. 첫째 식에서는 두 근이 나와.",
        "question": "둘째 식이 서로 다른 실근을 하나만 주려면 어떤 조건이 필요할까?",
        "choices": [
          "1−k<0",
          "1−k>0",
          "1−k=0"
        ],
        "answer": "1−k=0",
        "feedback": [
          "실수의 제곱으로 만들 수 있는 값인지 보자.",
          "양수의 제곱근 두 개를 따로 세어 봐.",
          "0의 제곱근은 0 하나뿐이야."
        ],
        "boardAfter": [
          "세 근이려면 1−k=0 → k=1"
        ]
      },
      {
        "label": "실근 복원",
        "explain": "찾은 높이를 두 식에 넣자. 제곱 앞의 괄호를 풀 때 축의 위치를 다시 더해야 해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "k=1이면 x=2−√2, 2, 2+√2"
        ]
      },
      {
        "label": "나머지 구간",
        "explain": "k=0은 양쪽 식이 겹쳐. k>1이면 두 번째 식에는 실근이 없어.",
        "question": "0<k<1에서는 서로 다른 실근이 몇 개일까?",
        "choices": [
          "4개",
          "3개",
          "2개"
        ],
        "answer": "4개",
        "feedback": [
          "서로 다른 두 양수 각각에서 두 근씩 나와.",
          "제곱의 오른쪽이 0인 갈래가 있는지 봐.",
          "절댓값 안이 음수일 때를 빼놓지 않았는지 봐."
        ],
        "boardAfter": [
          "k=0은 2개, 0<k<1은 4개, k>1은 2개"
        ],
        "figureAfter": "y=|(x−2)²−1|와 y=1. 접힌 점 (2,1) 및 좌우 교점 (2±√2,1).",
        "figureAfterAsset": "figures/BV3_2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "세 후보에서 안쪽 값이 어떤 부호로 나오는지 확인한 다음 절댓값을 씌워 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(x−2)²−1의 값은 차례로 1, −1, 1"
        ]
      }
    ],
    "variant": {
      "problem": "실수 a에 대하여 |x²−4x+a|=2가 서로 다른 실근을 정확히 세 개 가질 때 a를 구하시오.",
      "reason": "선의 높이는 고정이고 포물선이 움직여. 두 제곱식 중 어느 쪽이 먼저 0이 되는지 비교해.",
      "solution": [
        "(x−2)²=6−a 또는 2−a야. 더 작은 쪽이 0이어야 다른 쪽은 양수로 남아.",
        "2−a=0이면 두 값은 4와 0이야. 6−a=0이면 나머지는 음수라 탈락해.",
        "답 · a=2",
        "검산 · x=0,2,4에서 안쪽 값은 2,−2,2이고 각 갈래에서 더 나올 해가 없어."
      ]
    },
    "check": "(x−2)²−1의 값은 차례로 1, −1, 1",
    "status": "review_candidate"
  },
  {
    "code": "C1",
    "source_approved_code": "C1",
    "stageIds": [
      "고1-방정식-02/compute",
      "고1-방정식-02/compute2"
    ],
    "title": "이차방정식의 판별식",
    "difficulty": "기본→응용",
    "displayTitle": "중근이 생길 때",
    "problem": "이차방정식 x²−4x+k=0이 중근을 갖게 하는 실수 k와 그 중근을 구하시오.",
    "prerequisite": {
      "prompt": "‘판별식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "ax²+bx+c=0에서 a≠0일 때 D=b²−4ac를 판별식이라 해. 근의 공식에서 근호 안에 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "같은 근",
        "explain": "두 근이 포개진다는 말은 그래프에서 x축과 만나는 위치가 한 군데라는 뜻이야.",
        "question": "실수 계수 이차방정식의 중근 조건은 무엇일까?",
        "choices": [
          "D=0",
          "D<0",
          "D>0"
        ],
        "answer": "D=0",
        "feedback": [
          "근의 공식에서 두 부호를 갈라놓는 부분이 사라져.",
          "실근이 존재하는지도 확인해 봐.",
          "서로 다른 두 근이 생기는 경우를 구별해 봐."
        ],
        "boardAfter": [
          "중근 조건 D=0"
        ],
        "figureBefore": "방정식만 제시하고 k를 임의로 정하지 않는다."
      },
      {
        "label": "계수 읽기",
        "explain": "판별식은 b²−4ac야. x 앞의 음수는 괄호로 묶어 제곱해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a=1, b=−4, c=k → D=16−4k"
        ]
      },
      {
        "label": "상수 결정",
        "explain": "첫 줄과 방금 얻은 식을 연결하자.",
        "question": "k를 얼마로 정해야 할까?",
        "choices": [
          "4",
          "−4",
          "16"
        ],
        "answer": "4",
        "feedback": [
          "두 항의 크기가 같아져 상쇄돼.",
          "음수에 음수를 곱하면 두 항이 상쇄될까?",
          "k 앞의 계수를 확인해 봐."
        ],
        "boardAfter": [
          "16−4k=0 → k=4"
        ]
      },
      {
        "label": "식 복원",
        "explain": "매개변수와 근은 다른 수야. 원래 방정식에 찾은 상수를 넣고 같은 인수 두 개를 찾아봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x²−4x+4=(x−2)²=0"
        ]
      },
      {
        "label": "중근 읽기",
        "explain": "제곱이 0이 되게 하는 괄호 안의 값을 읽자.",
        "question": "두 번 나타나는 근은 무엇일까?",
        "choices": [
          "x=4",
          "x=2",
          "x=−2"
        ],
        "answer": "x=2",
        "feedback": [
          "앞에서 구한 상수와 x를 구분해.",
          "같은 일차인수가 두 번 곱해져 있어.",
          "괄호에 직접 넣어 0이 되는지 봐."
        ],
        "boardAfter": [
          "중근 x=2"
        ],
        "figureAfter": "k=4일 때 y=(x−2)²이 (2,0)에서 x축에 접한다.",
        "figureAfterAsset": "figures/C1_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "완전제곱을 먼저 만들면 판별식을 쓰지 않고도 x축에 닿는 순간을 읽을 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(x−2)²+k−4의 최솟값은 k−4, k=4에서 0"
        ]
      }
    ],
    "variant": {
      "problem": "x²−2mx+m+2=0이 중근을 갖게 하는 실수 m과 각각의 중근을 구하시오.",
      "reason": "이번에는 두 계수에 문자가 있어. 판별식 자체가 이차식이 돼.",
      "solution": [
        "D/4=m²−m−2=(m−2)(m+1)=0이야.",
        "중근은 x=m이야. 두 매개변수 값을 모두 남겨.",
        "답 · (m,x)=(2,2), (−1,−1)",
        "검산 · 각각 (x−2)²=0과 (x+1)²=0으로 복원돼."
      ]
    },
    "check": "(x−2)²+k−4의 최솟값은 k−4, k=4에서 0",
    "status": "review_candidate"
  },
  {
    "code": "C2",
    "source_approved_code": "C2",
    "stageIds": [
      "고1-방정식-03/compute"
    ],
    "title": "근과 계수의 관계와 대칭식",
    "difficulty": "기본→응용",
    "displayTitle": "두 근으로 만든 식",
    "problem": "x²−7x+8=0의 두 근을 α,β라 하자. α²+β², 1/α+1/β, |α−β|를 차례로 구하시오.",
    "prerequisite": {
      "prompt": "‘근과 계수’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "두 근을 알면 최고차항 계수가 1인 이차식을 (x−α)(x−β)로 쓸 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "두 근의 정보",
        "explain": "세 식 모두 두 근의 이름을 바꿔도 값이 같아. 근을 하나씩 구하기 전에 인수 두 개를 전개해 보자.",
        "question": "합과 곱의 순서쌍 (s,p)는 무엇일까?",
        "choices": [
          "(7,8)",
          "(7,−8)",
          "(−7,8)"
        ],
        "answer": "(7,8)",
        "feedback": [
          "일차항은 합의 반대 부호, 상수항은 곱이야.",
          "두 인수의 상수항 부호를 곱해 봐.",
          "일차항이 두 인수에서 어떻게 나오는지 봐."
        ],
        "boardAfter": [
          "s=α+β=7, p=αβ=8"
        ],
        "figureBefore": "세 목표식만 적고 답 칸은 비운다."
      },
      {
        "label": "제곱의 합",
        "explain": "합을 제곱하면 원하지 않는 교차항이 두 번 생겨. 그만큼 빼면 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "α²+β²=s²−2p=49−16=33"
        ]
      },
      {
        "label": "역수의 합",
        "explain": "곱이 0이 아니니 두 근 모두 분모로 쓸 수 있어. 공통분모를 만들어 보자.",
        "question": "통분한 값을 고르면?",
        "choices": [
          "8/7",
          "7/8",
          "1/7"
        ],
        "answer": "7/8",
        "feedback": [
          "공통분모에 놓인 양이 무엇인지 확인해.",
          "분자에 두 근이 하나씩 남았어.",
          "더한 뒤 역수를 취하는 것과 각각의 역수를 더하는 것은 달라."
        ],
        "boardAfter": [
          "1/α+1/β=(α+β)/(αβ)=7/8"
        ]
      },
      {
        "label": "차의 제곱",
        "explain": "판별식이 49−32로 양수라 두 근은 실수야. 제곱의 합에서 교차항을 다시 빼자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(α−β)²=33−16=17"
        ]
      },
      {
        "label": "부호 선택",
        "explain": "차의 순서는 몰라도 절댓값이 가질 수 있는 부호는 알아.",
        "question": "마지막에 적어야 할 값은?",
        "choices": [
          "±√17",
          "√17",
          "17"
        ],
        "answer": "√17",
        "feedback": [
          "절댓값 바깥에 두 부호가 모두 필요한지 봐.",
          "거리를 나타내므로 음수가 아닌 제곱근만 남겨.",
          "차의 제곱까지 구했는지 차의 크기까지 구했는지 확인해."
        ],
        "boardAfter": [
          "|α−β|=√17"
        ],
        "figureAfter": "제곱합 33, 역수합 7/8, 차의 절댓값 √17."
      },
      {
        "label": "검산과 마무리",
        "explain": "직접 구한 두 근으로도 검사하자. 처음부터 이 방법을 쓰면 세 식마다 근호 정리가 반복돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(7±√17)/2의 합 7, 곱 8, 차의 크기 √17"
        ]
      }
    ],
    "variant": {
      "problem": "이차방정식 x²−5x+1=0의 두 근을 α,β라 할 때 α/β+β/α와 |1/α−1/β|를 구하시오.",
      "reason": "두 식 모두 분모가 있어. 공통분모가 0인지 확인한 뒤 분자만 바꿔 봐.",
      "solution": [
        "곱이 1이라 첫 값은 (25−2)/1이야.",
        "둘째 값은 |β−α|/|αβ|=√(25−4)/1이야.",
        "답 · 23, √21",
        "검산 · α와 β는 서로 역수야. 첫 값은 두 근의 제곱합이고 둘째 값의 제곱은 23−2=21이야."
      ]
    },
    "check": "(7±√17)/2의 합 7, 곱 8, 차의 크기 √17",
    "status": "review_candidate"
  },
  {
    "code": "C3",
    "source_approved_code": "C3",
    "stageIds": [
      "고1-방정식-05/compute"
    ],
    "title": "삼차·사차방정식(인수정리·치환)",
    "difficulty": "기본→응용",
    "displayTitle": "두 고차방정식",
    "problem": "다음 두 방정식의 실근을 각각 모두 구하시오. ⑴ x³−4x²+x+6=0  ⑵ x⁴−2x²−3=0",
    "prerequisite": {
      "prompt": "‘인수정리와 치환’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "f(c)=0이면 x−c가 인수야. 같은 식이 거듭 등장하면 한 문자로 묶을 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "삼차식의 후보",
        "explain": "첫 식의 좌변을 f(x)라 하자. 최고차항의 계수가 1이라 정수근이 있다면 6의 약수 중에 있어.",
        "question": "후보 2를 대입해 보자. 어느 일차식이 인수일까?",
        "choices": [
          "x−2",
          "x+2"
        ],
        "answer": "x−2",
        "feedback": [
          "대입값에서 0이 되는 인수를 찾았어.",
          "이 인수가 0이 되는 수를 다시 대입해 봐."
        ],
        "boardAfter": [
          "f(2)=8−16+2+6=0 → 인수 x−2"
        ],
        "figureBefore": "첫 식의 계수 1,−4,1,6만 표시. 조립수·곱·결과는 빈칸.",
        "tableBefore": {
          "divisorRoot": null,
          "coefficients": [
            1,
            -4,
            1,
            6
          ],
          "products": [
            null,
            null,
            null,
            null
          ],
          "result": [
            null,
            null,
            null,
            null
          ]
        },
        "tableAfter": [
          {
            "divisorRoot": 2,
            "coefficients": [
              1,
              -4,
              1,
              6
            ],
            "products": [
              null,
              null,
              null,
              null
            ],
            "result": [
              null,
              null,
              null,
              null
            ]
          }
        ]
      },
      {
        "label": "몫 계산",
        "explain": "조립제법에서 1을 내리고 2를 곱해 다음 칸에 더해. −4+2=−2, 1−4=−3, 6−6=0으로 이어져. 마지막 칸은 나머지야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "몫 x²−2x−3, 나머지 0"
        ],
        "figureAfter": "조립수 2, 계수 1,−4,1,6. 곱 행 공란,2,−4,−6. 아래 행 1,−2,−3,0. 끝 칸은 나머지.",
        "tableAfter": [
          {
            "divisorRoot": 2,
            "coefficients": [
              1,
              -4,
              1,
              6
            ],
            "products": [
              null,
              null,
              null,
              null
            ],
            "result": [
              1,
              null,
              null,
              null
            ]
          },
          {
            "divisorRoot": 2,
            "coefficients": [
              1,
              -4,
              1,
              6
            ],
            "products": [
              null,
              2,
              null,
              null
            ],
            "result": [
              1,
              -2,
              null,
              null
            ]
          },
          {
            "divisorRoot": 2,
            "coefficients": [
              1,
              -4,
              1,
              6
            ],
            "products": [
              null,
              2,
              -4,
              null
            ],
            "result": [
              1,
              -2,
              -3,
              null
            ]
          },
          {
            "divisorRoot": 2,
            "coefficients": [
              1,
              -4,
              1,
              6
            ],
            "products": [
              null,
              2,
              -4,
              -6
            ],
            "result": [
              1,
              -2,
              -3,
              0
            ]
          }
        ]
      },
      {
        "label": "삼차식 마무리",
        "explain": "몫을 두 일차식으로 쪼개자. 곱이 −3이고 합이 −2인 두 수를 찾아봐.",
        "question": "몫의 인수분해 결과는 무엇일까?",
        "choices": [
          "(x−3)(x+1)",
          "(x−3)(x−1)",
          "(x+3)(x−1)"
        ],
        "answer": "(x−3)(x+1)",
        "feedback": [
          "두 상수의 합과 곱이 모두 맞아. 원래 식으로 돌아갈 때는 처음 떼어 낸 인수도 붙여 줘.",
          "상수항끼리의 곱이 맞는지 봐.",
          "다시 전개해 일차항의 부호를 확인해."
        ],
        "boardAfter": [
          "f(x)=(x−2)(x−3)(x+1) → x=−1,2,3"
        ]
      },
      {
        "label": "사차식의 모양",
        "explain": "둘째 식에는 짝수 차수만 있어. 같은 덩어리를 문자 t로 바꾸면 이차식이 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "t=x² → t²−2t−3=(t−3)(t+1)=0"
        ]
      },
      {
        "label": "실근으로 돌아가기",
        "explain": "실수의 제곱이 될 수 있는 t만 남겨. 그리고 원래 문자로 돌아와야 해.",
        "question": "둘째 식의 실근을 빠짐없이 고르면?",
        "choices": [
          "√3만",
          "−√3, √3, −i, i",
          "−√3과 √3"
        ],
        "answer": "−√3과 √3",
        "feedback": [
          "제곱해서 같은 값이 나오는 다른 부호를 생각해.",
          "복소수 전체를 묻는지 실수만 묻는지 읽어 봐.",
          "서로 반대인 두 수의 제곱은 같아."
        ],
        "boardAfter": [
          "t=3 → x=±√3, t=−1 제외"
        ]
      },
      {
        "label": "검산과 마무리",
        "explain": "삼차식은 세 후보를 직접 넣고, 사차식은 두 제곱값의 가능성을 확인하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "f(−1)=f(2)=f(3)=0, x²=3이면 9−6−3=0"
        ]
      }
    ],
    "variant": {
      "problem": "x⁴−5x²+4=0의 네 실근 중 x>0인 근만 사용해 이들을 두 근으로 갖는 최고차항의 계수가 1인 이차방정식을 구하시오.",
      "reason": "이번에는 제곱값을 둘 다 살리되 원래 근의 부호를 걸러야 해.",
      "solution": [
        "t=x²로 놓으면 (t−1)(t−4)=0이므로 실근은 ±1, ±2야.",
        "양의 근만 뽑아 (x−1)(x−2)=0을 만들어.",
        "답 · x²−3x+2=0",
        "검산 · 양근 1,2에서 원래 식은 1−5+4=0, 16−20+4=0이야."
      ]
    },
    "check": "f(−1)=f(2)=f(3)=0, x²=3이면 9−6−3=0",
    "status": "review_candidate"
  },
  {
    "code": "C4",
    "source_approved_code": "C4",
    "stageIds": [
      "고1-방정식-05/compute3"
    ],
    "title": "연립이차방정식(대칭형·대입)",
    "difficulty": "응용",
    "displayTitle": "두 실수의 순서쌍",
    "problem": "x+y=7, x²+y²=25를 동시에 만족하는 모든 실수 순서쌍 (x,y)를 구하시오.",
    "prerequisite": {
      "prompt": "‘합의 제곱’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "(u+v)²은 u²+2uv+v²이야. 두 수를 바꿔도 값은 그대로야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "대칭 확인",
        "explain": "x와 y의 자리를 바꿔도 두 식이 그대로야. 합을 알고 있으니 제곱의 합과 비교해 보자.",
        "question": "두 값의 차에 남는 항은 무엇일까?",
        "choices": [
          "xy",
          "0",
          "2xy"
        ],
        "answer": "2xy",
        "feedback": [
          "두 괄호에서 서로 다른 문자를 고르는 순서를 세어 봐.",
          "합의 제곱을 직접 전개해 봐.",
          "곱으로 생기는 항이 두 번 나와."
        ],
        "boardAfter": [
          "(x+y)²−(x²+y²)=2xy"
        ],
        "figureBefore": "두 등식을 같은 크기로 나란히 적는다."
      },
      {
        "label": "곱 구하기",
        "explain": "수치를 넣고 등식의 양변을 2로 나누면 두 수의 곱이 정해져.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "2xy=49−25=24 → xy=12"
        ]
      },
      {
        "label": "방정식 만들기",
        "explain": "두 수를 근으로 가지는 (t−x)(t−y)를 펼쳐 봐. t는 두 수를 찾기 위한 임시 문자야.",
        "question": "어떤 방정식이 될까?",
        "choices": [
          "t²−7t+25=0",
          "t²−7t+12=0",
          "t²+7t+12=0"
        ],
        "answer": "t²−7t+12=0",
        "feedback": [
          "마지막 항에는 제곱합과 곱 중 무엇이 들어갈까?",
          "합과 곱의 자리가 맞아.",
          "t가 한 번 남는 두 항의 부호를 확인해."
        ],
        "boardAfter": [
          "t²−7t+12=0"
        ]
      },
      {
        "label": "두 값 복원",
        "explain": "곱이 12이고 합이 7인 자연수 두 개로 인수분해해. 두 근이 실수인 것도 바로 확인돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(t−3)(t−4)=0 → t=3 또는 4"
        ]
      },
      {
        "label": "순서 따지기",
        "explain": "앞에서 구한 두 근은 x와 y의 후보야. 각 후보를 원래 두 식에 맞춰 순서쌍으로 만들어 보자.",
        "question": "두 식을 동시에 만족하는 모든 순서쌍은 무엇일까?",
        "choices": [
          "(3,4)만",
          "(3,3), (4,4)",
          "(3,4), (4,3)"
        ],
        "answer": "(3,4), (4,3)",
        "feedback": [
          "x와 y의 자리를 바꾼 후보도 원래 두 조건에 맞는지 각각 확인해 봐.",
          "같은 수를 두 번 고르면 두 수의 합이 7인지 확인해 봐.",
          "두 순서쌍이 모두 합 7과 제곱의 합 25를 만족하고, x를 정하면 y도 하나로 정해져서 다른 해는 없어."
        ],
        "boardAfter": [
          "해는 (3,4), (4,3)"
        ],
        "figureAfter": "x행 3,4와 y행 4,3을 열별로 대응한다."
      },
      {
        "label": "검산과 마무리",
        "explain": "y를 먼저 없애는 방법도 가능해. 두 해를 원래 조건에서 한꺼번에 확인하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "3+4=7, 3²+4²=25. 대입해도 x²−7x+12=0"
        ]
      }
    ],
    "variant": {
      "problem": "실수 x,y가 x+2y=5, x²+y²=5를 만족할 때 모든 (x,y)를 구하시오.",
      "reason": "첫 식의 두 계수가 달라졌어. 서로 바꾸기 전에 계수가 1인 문자를 없애자.",
      "solution": [
        "x=5−2y를 넣으면 5y²−20y+20=0이야.",
        "5(y−2)²=0이므로 y=2이고 x=1이야.",
        "답 · (1,2)",
        "검산 · 1+4=5, 1²+2²=5야. 뒤집은 (2,1)은 첫 식에서 4가 되어 탈락해."
      ]
    },
    "check": "3+4=7, 3²+4²=25. 대입해도 x²−7x+12=0",
    "status": "review_candidate"
  },
  {
    "code": "CJ2",
    "source_approved_code": "CJ2",
    "stageIds": [
      "고1-원-01/compute2"
    ],
    "title": "원 위의 점과 고정점 사이 거리의 최대와 최소 — 중심을 지나는 한 줄로 보기",
    "difficulty": "응용",
    "displayTitle": "움직이는 점의 거리",
    "problem": "점 P가 원 (x−2)²+(y+1)²=9 위를 움직인다. A(6,2)에 대하여 PA의 최댓값과 최솟값을 구하시오.",
    "prerequisite": {
      "prompt": "‘삼각부등식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "두 점 사이를 한 점을 거쳐 가면 직선거리보다 짧을 수 없어. 중간점이 선분 위에 있을 때 길이가 같아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "움직이지 않는 길이",
        "explain": "P가 어디에 가도 바뀌지 않는 선분이 있어. 중심을 C라 부르자.",
        "question": "원 위에서 일정한 CP의 길이는?",
        "choices": [
          "3",
          "9"
        ],
        "answer": "3",
        "feedback": [
          "우변은 길이의 제곱이야.",
          "길이와 길이의 제곱을 구분해 봐."
        ],
        "boardAfter": [
          "C(2,−1), CP=3"
        ],
        "figureBefore": "주어진 원과 A(6,2)만 표시. 중심·반지름선·극점은 생략.",
        "figureBeforeAsset": "figures/CJ2_before.svg"
      },
      {
        "label": "고정점의 위치",
        "explain": "중심에서 A까지 가로로 4, 세로로 3만큼 가. 이 거리와 반지름을 비교하면 A의 위치를 알 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "CA=√(4²+3²)=5>3, A는 원 밖"
        ]
      },
      {
        "label": "가까운 쪽",
        "explain": "중심에서 P를 거쳐 A까지 갈 때 곧은 길보다 짧아질 수는 없어.",
        "question": "거리가 가장 짧아질 때 세 점의 순서는?",
        "choices": [
          "C, P, A",
          "P, C, A"
        ],
        "answer": "C, P, A",
        "feedback": [
          "P가 A 쪽 반지름의 끝이면 등호가 성립해.",
          "중심을 지나 반대편으로 갈 때 길이가 어떻게 변할까?"
        ],
        "boardAfter": [
          "CA≤CP+PA → PA≥2"
        ]
      },
      {
        "label": "먼 쪽",
        "explain": "이번에는 P에서 C를 거쳐 A로 가는 두 선분을 펴 봐. 두 길이의 합이 상한이 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "PA≤PC+CA=8, P와 A 사이에 C가 있으면 등호"
        ]
      },
      {
        "label": "범위와 달성",
        "explain": "두 위치 모두 직선 CA와 원이 만나는 점이야. 문제에서 요구한 순서대로 읽어 보자.",
        "question": "최대와 최소를 차례로 고르면?",
        "choices": [
          "(8,2)",
          "(8,0)",
          "(6,2)"
        ],
        "answer": "(8,2)",
        "feedback": [
          "두 끝값이 실제로 만들어져.",
          "P와 A가 같은 점이 될 수 있는지 확인해.",
          "지름과 고정점까지의 거리를 구별해 봐."
        ],
        "boardAfter": [
          "최댓값 8, 최솟값 2"
        ],
        "figureAfter": "C(2,−1)과 A의 직선 위에 가까운 점 (22/5,4/5), 먼 점 (−2/5,−14/5).",
        "figureAfterAsset": "figures/CJ2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "CA 방향으로 길이 3만큼 갔다가 반대로도 가 보자. 두 점 모두 중심에서의 거리가 같아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P=C±(12/5,9/5), CP²=9, PA=2 또는 8"
        ]
      }
    ],
    "variant": {
      "problem": "원 (x−2)²+(y+1)²=9 위를 움직이는 점 P와 A(3,−1)에 대하여 PA의 최솟값과 그때의 P를 구하시오.",
      "reason": "A가 원 안에 들어왔어. 중심에서 더 먼 점이 누구인지부터 비교해.",
      "solution": [
        "C(2,−1)에서 CA=1, CP=3이므로 CP≤CA+AP를 써.",
        "A를 지나 오른쪽으로 더 가면 원에 닿아. AP≥3−1에서 등호가 돼.",
        "답 · 최소 2, P(5,−1)",
        "검산 · (5−2)²+0²=9이고 두 점의 가로 차는 2야."
      ]
    },
    "check": "P=C±(12/5,9/5), CP²=9, PA=2 또는 8",
    "status": "review_candidate"
  },
  {
    "code": "CN1",
    "source_approved_code": "CN1",
    "stageIds": [
      "고1-원-01/compute"
    ],
    "title": "표준형에서 중심과 반지름 읽기 — 부호를 뒤집고 제곱근을 취하기",
    "difficulty": "기본",
    "displayTitle": "원의 세 수",
    "problem": "원 (x−2)²+(y+3)²=25의 중심을 (p,q), 반지름을 r라 할 때 p+q+r를 구하시오.",
    "prerequisite": {
      "prompt": "‘원의 정의’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "한 점에서 일정한 양의 거리만큼 떨어진 점 전체가 원이야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "좌표의 기준",
        "explain": "원은 중심에서 같은 거리만큼 떨어진 점들의 모임이야. 괄호는 좌표의 차이를 나타내.",
        "question": "첫 괄호가 0이 되는 x는?",
        "choices": [
          "−2",
          "2"
        ],
        "answer": "2",
        "feedback": [
          "선택한 수에서 2를 빼 봐.",
          "그 값이 중심의 가로 좌표야."
        ],
        "boardAfter": [
          "x−p=x−2 → p=2"
        ],
        "figureBefore": "식만 고정하고 눈금 위에 원이나 중심을 먼저 표시하지 않는다."
      },
      {
        "label": "세로 좌표",
        "explain": "두 번째 괄호도 똑같은 순서로 읽자. 덧셈을 음수를 빼는 꼴로 바꾸면 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "y+3=y−(−3) → q=−3"
        ]
      },
      {
        "label": "거리와 제곱",
        "explain": "왼쪽에는 거리의 제곱이 있어. 반지름은 양의 길이라는 점도 반영해.",
        "question": "반지름은 얼마일까?",
        "choices": [
          "5",
          "25",
          "±5"
        ],
        "answer": "5",
        "feedback": [
          "길이는 음수가 아니야.",
          "우변의 단위를 생각해 봐.",
          "방정식의 근 전체를 묻는지 길이를 묻는지 보자."
        ],
        "boardAfter": [
          "r²=25 → r=5"
        ]
      },
      {
        "label": "식 복사",
        "explain": "원래 식과 중심의 부호를 혼동하지 않도록 구한 값을 이름 옆에 적자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(p,q)=(2,−3), r=5"
        ]
      },
      {
        "label": "요구값",
        "explain": "좌표는 음수가 될 수 있어. 세 수를 길이처럼 전부 양수로 더하지 마.",
        "question": "세 수의 합은?",
        "choices": [
          "10",
          "4"
        ],
        "answer": "4",
        "feedback": [
          "두 번째 괄호가 0인 위치를 떠올려 봐.",
          "세로 좌표의 부호를 살렸어."
        ],
        "boardAfter": [
          "p+q+r=2−3+5=4"
        ],
        "figureAfter": "중심 (2,−3), 반지름 5인 원과 반지름선.",
        "figureAfterAsset": "figures/CN1_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "중심에서 오른쪽과 왼쪽으로 반지름만큼 이동해 두 점을 대입하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(7,−3), (−3,−3)에서 각각 (±5)²+0=25"
        ]
      }
    ],
    "variant": {
      "problem": "원 x²+y²−6x+8y=0의 중심을 (p,q), 반지름을 r라 하자. p+q+r와 원점이 원 위에 있는지 구하시오.",
      "reason": "괄호가 사라졌어. 제곱을 완성한 뒤 표준형을 읽자.",
      "solution": [
        "x항에 9, y항에 16을 보충해 양변에 같이 더하면 (x−3)²+(y+4)²=25야.",
        "중심은 (3,−4), 반지름은 5야. 원점을 원래 식에 넣어 봐.",
        "답 · 4, 원점은 원 위에 있다.",
        "검산 · 중심에서 원점까지의 거리 제곱이 9+16=25야."
      ]
    },
    "check": "(7,−3), (−3,−3)에서 각각 (±5)²+0=25",
    "status": "review_candidate"
  },
  {
    "code": "CN2",
    "source_approved_code": "CN2",
    "stageIds": [
      "고1-원-01/compute"
    ],
    "title": "중심과 지나는 점으로 원 정하기 — 반지름의 제곱은 거리 제곱 그대로",
    "difficulty": "기본 상단",
    "displayTitle": "한 점을 지나는 원",
    "problem": "중심이 C(1,−2)이고 P(4,2)를 지나는 원을 (x−p)²+(y−q)²=k라 할 때 p+q+k를 구하시오.",
    "prerequisite": {
      "prompt": "‘거리 공식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "두 좌표 차의 제곱을 더하면 두 점 사이 거리의 제곱이 돼.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "조건 배치",
        "explain": "중심과 원 위의 점은 맡은 역할이 달라. 좌표의 차를 잴 때 기준이 되는 점을 찾아봐.",
        "question": "괄호 속 p,q에는 어느 점의 좌표가 들어갈까?",
        "choices": [
          "C의 좌표",
          "P의 좌표"
        ],
        "answer": "C의 좌표",
        "feedback": [
          "모든 반지름의 공통 출발점이야.",
          "원 위의 점이 달라질 때 중심도 달라지는지 생각해 봐."
        ],
        "boardAfter": [
          "(p,q)=(1,−2)"
        ],
        "figureBefore": "점 C(1,−2), P(4,2)만 둔다.",
        "figureBeforeAsset": "figures/CN2_before.svg"
      },
      {
        "label": "두 방향",
        "explain": "C에서 P로 가는 이동량을 가로와 세로로 나누자. 음수를 뺄 때 괄호를 써.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "Δx=4−1=3, Δy=2−(−2)=4"
        ]
      },
      {
        "label": "우변 해석",
        "explain": "두 이동량으로 원의 우변을 직접 계산하면 제곱근을 썼다가 다시 제곱할 필요가 없어.",
        "question": "우변 k에 들어갈 값은?",
        "choices": [
          "5",
          "7",
          "25"
        ],
        "answer": "25",
        "feedback": [
          "구한 값이 반지름인지 그 제곱인지 살펴봐.",
          "직각으로 꺾어 간 두 길이의 합을 써도 될까?",
          "거리를 제곱한 값이 그대로 필요해."
        ],
        "boardAfter": [
          "k=CP²=3²+4²=25"
        ]
      },
      {
        "label": "방정식 복원",
        "explain": "세 좌표와 상수의 자리를 바르게 넣었는지 원의 식으로 읽어 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(x−1)²+(y+2)²=25"
        ]
      },
      {
        "label": "합 계산",
        "explain": "식에 보이는 덧셈 기호와 q 자체의 부호를 구분해.",
        "question": "요구한 합은?",
        "choices": [
          "24",
          "28"
        ],
        "answer": "24",
        "feedback": [
          "중심의 두 좌표에 우변을 더했어.",
          "세로 좌표를 괄호 속 기호 그대로 읽었는지 보자."
        ],
        "boardAfter": [
          "p+q+k=1−2+25=24"
        ],
        "figureAfter": "중심 C, 반지름 5인 원과 선분 CP.",
        "figureAfterAsset": "figures/CN2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "P와 중심에 관해 대칭인 점도 원 위에 있어야 해. 두 점의 중점도 확인해 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P(4,2), P′(−2,−6)에서 각각 9+16=25, 중점 C"
        ]
      }
    ],
    "variant": {
      "problem": "중심 C(1,−2)이고 P(4,2)를 지나는 원 위에 Q(t,1)이 있다. 가능한 모든 실수 t와 두 Q 사이의 거리를 구하시오.",
      "reason": "한 점에서 반지름을 정한 뒤 그 길이를 다른 점에 적용하는 단계가 늘었어.",
      "solution": [
        "CP²=25이고 CQ²=(t−1)²+9이므로 (t−1)²=16이야.",
        "t=1±4야. 두 점은 높이가 같아 가로 차만 재면 돼.",
        "답 · t=−3,5, 거리 8",
        "검산 · 두 점에서 중심까지의 거리 제곱은 각각 16+9=25이고 5−(−3)=8이야."
      ]
    },
    "check": "P(4,2), P′(−2,−6)에서 각각 9+16=25, 중점 C",
    "status": "review_candidate"
  },
  {
    "code": "CN3",
    "source_approved_code": "CN3",
    "stageIds": [
      "고1-원-01/compute"
    ],
    "title": "지름의 양 끝점으로 원 정하기 — 중심은 중점, 오른쪽은 지름 제곱의 사분의 일",
    "difficulty": "응용 하단",
    "displayTitle": "지름의 두 끝",
    "problem": "두 점 A(−1,2), B(5,2)에 대하여 선분 AB를 지름으로 하는 원의 방정식이 (x−p)²+(y−q)²=k일 때 p+q+k를 구하시오.",
    "prerequisite": {
      "prompt": "‘선분의 중점’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "두 끝 좌표의 평균으로 선분을 같은 길이로 나누는 위치를 구할 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "지름의 뜻",
        "explain": "지름은 중심을 지나고 두 끝이 원 위에 있어. 중심이 이 선분을 어떻게 가르는지 생각해 봐.",
        "question": "중심을 찾는 계산은 무엇일까?",
        "choices": [
          "좌표 차를 각각 반으로 나눈다",
          "두 좌표를 각각 평균 낸다"
        ],
        "answer": "두 좌표를 각각 평균 낸다",
        "feedback": [
          "출발점이 원점이 아닐 때 이동량과 위치를 구분해 봐.",
          "두 반지름의 길이가 같아 양 끝의 한가운데야."
        ],
        "boardAfter": [
          "중심은 AB의 중점"
        ],
        "figureBefore": "A(−1,2), B(5,2)와 지름 AB만 표시한다.",
        "figureBeforeAsset": "figures/CN3_before.svg"
      },
      {
        "label": "중심 좌표",
        "explain": "가로는 양 끝의 부호를 살려 더하고, 같은 높이는 그대로 유지해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "p=(−1+5)/2=2, q=2"
        ]
      },
      {
        "label": "지름 길이",
        "explain": "세로 차가 없으니 가로 차만으로 지름을 알 수 있어.",
        "question": "이 원의 반지름은 얼마일까?",
        "choices": [
          "3",
          "6"
        ],
        "answer": "3",
        "feedback": [
          "지름 한가운데에서 끝까지의 거리야.",
          "방금 잰 선분이 중심을 몇 번의 반지름으로 통과할까?"
        ],
        "boardAfter": [
          "AB=6 → r=3"
        ]
      },
      {
        "label": "제곱의 비",
        "explain": "길이를 절반으로 줄인 뒤 제곱하면 제곱한 길이의 4분의 1이 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "k=AB²/4=36/4=9"
        ]
      },
      {
        "label": "마지막 조립",
        "explain": "중심 두 좌표의 합에 k를 더하자.",
        "question": "최종 값은?",
        "choices": [
          "13",
          "7"
        ],
        "answer": "13",
        "feedback": [
          "원의 우변까지 반영했어.",
          "마지막에 더한 것이 길이인지 제곱인지 봐."
        ],
        "boardAfter": [
          "p+q+k=2+2+9=13"
        ],
        "figureAfter": "중심 (2,2), 반지름 3인 원.",
        "figureAfterAsset": "figures/CN3_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "두 끝점이 모두 같은 원 위에 있고 중심을 사이에 두는지 확인하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(−1−2)²=(5−2)²=9, 두 점 모두 y=2"
        ]
      }
    ],
    "variant": {
      "problem": "선분 AB가 지름이고 A(0,−3), B(6,5)이다. 이 원과 y축의 교점 중 A가 아닌 점을 구하시오.",
      "reason": "지름이 기울어졌고 이제 원의 식을 이용해 한 번 더 풀어야 해.",
      "solution": [
        "중심은 (3,1), AB²=36+64=100이므로 (x−3)²+(y−1)²=25야.",
        "x=0이면 (y−1)²=16이야. 두 높이 중 이미 주어진 쪽을 빼.",
        "답 · (0,5)",
        "검산 · 9+(5−1)²=25이고 다른 해 y=−3은 A야."
      ]
    },
    "check": "(−1−2)²=(5−2)²=9, 두 점 모두 y=2",
    "status": "review_candidate"
  },
  {
    "code": "CN4",
    "source_approved_code": "CN4",
    "stageIds": [
      "고1-원-01/compute"
    ],
    "title": "원 위의 점의 미지수 좌표 — 대입해 이차방정식 두 해의 합 구하기",
    "difficulty": "응용",
    "displayTitle": "원 위의 높이",
    "problem": "점 (5,t)가 원 (x−2)²+(y−1)²=25 위에 있다. 가능한 모든 실수 t의 합을 구하시오.",
    "prerequisite": {
      "prompt": "‘제곱방정식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "실수의 제곱이 양수이면 양수와 음수인 두 후보를 생각해. 0이면 한 값만 가능해.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "한 자리 고정",
        "explain": "한 좌표가 정해졌으니 원의 식에 그 값만 먼저 넣자.",
        "question": "고정된 가로 차의 제곱은?",
        "choices": [
          "9",
          "25"
        ],
        "answer": "9",
        "feedback": [
          "중심에서 떨어진 가로 거리만 계산했어.",
          "가로 좌표 자체를 제곱하기 전에 기준을 확인해."
        ],
        "boardAfter": [
          "(5−2)²=9"
        ],
        "figureBefore": "원 식과 x=5라는 조건만 적는다. 두 교점은 그리지 않는다."
      },
      {
        "label": "남은 제곱",
        "explain": "거리의 제곱에서 가로 좌표 차의 제곱을 빼면 세로 좌표 차의 제곱이 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "9+(t−1)²=25 → (t−1)²=16"
        ]
      },
      {
        "label": "부호와 위치",
        "explain": "원 위의 두 점은 중심 높이를 기준으로 위아래에 있어. 두 방향을 모두 살려 봐.",
        "question": "가능한 t를 모두 고르면?",
        "choices": [
          "5만",
          "5와 −3",
          "4와 −4"
        ],
        "answer": "5와 −3",
        "feedback": [
          "제곱해서 같은 수가 되는 반대 부호도 살펴봐.",
          "중심 높이에서 같은 거리만큼 움직였어.",
          "구한 값이 좌표인지 중심과의 차인지 보자."
        ],
        "boardAfter": [
          "t−1=±4 → t=5 또는 −3"
        ]
      },
      {
        "label": "대칭 확인",
        "explain": "두 점의 높이를 평균 내면 원의 중심 높이가 될까? 중심에서 위아래로 이동한 거리를 비교해 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "두 높이의 평균은 1"
        ]
      },
      {
        "label": "합 구하기",
        "explain": "평균의 두 배가 합이야. 직접 더해도 같아. 두 점 사이의 거리를 계산하는 것과 구분해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "5+(−3)=2"
        ],
        "figureAfter": "중심 (2,1), 반지름 5인 원과 x=5, 교점 (5,5),(5,−3).",
        "figureAfterAsset": "figures/CN4_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "구한 두 수를 원의 식에 각각 넣어 공통으로 만족하는지 확인하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "9+(5−1)²=9+(−3−1)²=25"
        ]
      }
    ],
    "variant": {
      "problem": "실수 a에 대해 원 (x−2)²+(y−1)²=25 위의 점 (a,t)가 정확히 하나일 때 가능한 모든 a와 그때의 t를 구하시오.",
      "reason": "두 높이를 찾던 문제에서 높이가 하나로 합쳐지는 순간을 찾는 문제로 바뀌었어.",
      "solution": [
        "(t−1)²=25−(a−2)²의 우변이 양수면 둘, 음수면 없어.",
        "우변이 0이면 a−2=±5이고 t=1이야.",
        "답 · a=−3 또는 7, 두 경우 모두 t=1",
        "검산 · 두 경우 가로 차의 제곱만으로 25가 채워져 세로 차는 0뿐이야."
      ]
    },
    "check": "9+(5−1)²=9+(−3−1)²=25",
    "status": "review_candidate"
  },
  {
    "code": "CP1",
    "source_approved_code": "CP1",
    "stageIds": [
      "고1-원-01/compute2"
    ],
    "title": "x축 위의 중심과 두 점 — 등거리 식에서 이차항이 지워진다",
    "difficulty": "응용",
    "displayTitle": "축 위의 중심",
    "problem": "중심이 x축 위에 있고 A(−1,4), B(6,3)을 지나는 원의 넓이를 Sπ라 할 때 S를 구하시오.",
    "prerequisite": {
      "prompt": "‘원의 반지름’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "같은 원의 두 점은 각각 중심까지 거리가 같아. 길이가 같으면 제곱도 같아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "중심 설정",
        "explain": "중심의 좌표를 둘 다 미지수로 두기 전에 축 조건을 써 보자.",
        "question": "조건을 만족하는 모든 중심을 어떻게 나타낼까?",
        "choices": [
          "(0,t)",
          "(t,0)"
        ],
        "answer": "(t,0)",
        "feedback": [
          "원점에서 오른쪽으로 이동할 때 바뀌는 좌표를 봐.",
          "가로로 움직여도 높이는 바뀌지 않아."
        ],
        "boardAfter": [
          "중심 C(t,0)"
        ],
        "figureBefore": "두 점 A(−1,4), B(6,3)과 좌표축만 둔다.",
        "figureBeforeAsset": "figures/CP1_before.svg"
      },
      {
        "label": "같은 반지름",
        "explain": "A와 B는 같은 원 위에 있어. 두 거리의 제곱을 비교하면 근호 없이 계산할 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(t+1)²+16=(t−6)²+9"
        ]
      },
      {
        "label": "공통항 소거",
        "explain": "양쪽에서 t²이 사라져. 일차항과 상수항을 각각 한쪽으로 모아 봐.",
        "question": "어떤 일차식이 남을까?",
        "choices": [
          "14t=62",
          "10t=28",
          "14t=28"
        ],
        "answer": "14t=28",
        "feedback": [
          "상수항도 양쪽에서 같은 수를 빼야 해.",
          "등호를 넘어간 항의 부호를 확인해.",
          "일차항의 차와 상수항의 차를 정확히 구했어."
        ],
        "boardAfter": [
          "2t+17=−12t+45 → 14t=28"
        ]
      },
      {
        "label": "중심 찾기",
        "explain": "일차식에서 t를 구하고 처음 설정한 좌표로 돌아가자. 이제 A와 B 중 계산하기 편한 한 점만 골라도 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "t=2, C(2,0), CA²=3²+4²"
        ]
      },
      {
        "label": "넓이 읽기",
        "explain": "원의 넓이는 반지름의 제곱에 π를 곱해. 문제에서 준 꼴과 나란히 놓고 π 앞만 보자.",
        "question": "S는 얼마일까?",
        "choices": [
          "25",
          "5"
        ],
        "answer": "25",
        "feedback": [
          "제곱한 반지름을 그대로 썼어.",
          "반지름과 넓이에서 π의 계수는 어떻게 다를까?"
        ],
        "boardAfter": [
          "넓이=25π → S=25"
        ],
        "figureAfter": "중심 (2,0), 반지름 5인 원과 두 반지름.",
        "figureAfterAsset": "figures/CP1_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "이번에는 B에서 거리를 재고, 중심이 축 위에 있는지도 확인하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "C(2,0), CB²=(2−6)²+3²=25=CA²"
        ]
      }
    ],
    "variant": {
      "problem": "중심이 y축 위에 있고 A(−1,4), B(6,4)를 지나는 원이 존재하는지 이유와 함께 답하시오.",
      "reason": "중심을 움직이는 방향이 바뀌었어. 미지수가 사라질 때 등식 자체가 참인지 확인해.",
      "solution": [
        "C(0,t)로 놓으면 CA²=1+(t−4)², CB²=36+(t−4)²야.",
        "두 값이 같으려면 1=36이어야 하므로 불가능해.",
        "답 · 존재하지 않는다.",
        "검산 · AB의 수직이등분선 x=5/2는 y축과 평행하고 서로 달라."
      ]
    },
    "check": "C(2,0), CB²=(2−6)²+3²=25=CA²",
    "status": "review_candidate"
  },
  {
    "code": "CP2",
    "source_approved_code": "CP2",
    "stageIds": [
      "고1-원-01/compute2"
    ],
    "title": "직선 위의 중심과 두 점 — 중심을 한 문자로 줄여 등거리에 넣기",
    "difficulty": "응용",
    "displayTitle": "직선 위의 중심",
    "problem": "중심이 직선 y=2x−1 위에 있고 A(5,7), B(−2,6)을 지나는 원의 중심을 (p,q)라 하자. p+q를 구하시오.",
    "prerequisite": {
      "prompt": "‘직선 위의 점’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "y가 x의 일차식으로 주어졌다면 x를 먼저 정하고 그 값을 식에 넣어 y를 구해.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "조건 줄이기",
        "explain": "중심 높이가 가로 좌표에 따라 정해져. 가로를 t라 쓰고 직선 위를 움직이게 하자.",
        "question": "어떤 좌표가 모든 t에서 주어진 직선 위에 있을까?",
        "choices": [
          "(2t−1,t)",
          "(t,2t−1)"
        ],
        "answer": "(t,2t−1)",
        "feedback": [
          "첫 좌표를 x 자리에 넣어 두 번째 좌표가 나오는지 봐.",
          "두 번째 자리에 직선의 식을 넣었어."
        ],
        "boardAfter": [
          "C(t,2t−1)"
        ],
        "figureBefore": "두 점 A(5,7), B(−2,6)과 직선 y=2x−1만 둔다.",
        "figureBeforeAsset": "figures/CP2_before.svg"
      },
      {
        "label": "거리 비교",
        "explain": "A까지 세로 차는 2t−8, B까지는 2t−7이야. 두 반지름의 제곱을 같게 놓자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(t−5)²+(2t−8)²=(t+2)²+(2t−7)²"
        ]
      },
      {
        "label": "전개",
        "explain": "제곱항은 양쪽 모두 5t²야. 교차항만 따로 모으면 부호 실수를 줄일 수 있어.",
        "question": "왼쪽 일차항의 계수는 얼마일까?",
        "choices": [
          "−42",
          "−21",
          "−26"
        ],
        "answer": "−42",
        "feedback": [
          "−10과 −32를 더했어.",
          "제곱을 전개할 때 교차항이 몇 번 나올까?",
          "세로 차의 t 앞에 곱해진 수를 확인해."
        ],
        "boardAfter": [
          "−42t+89=−24t+53"
        ]
      },
      {
        "label": "좌표 복원",
        "explain": "양변에 42t를 더하고 53을 빼서 가로 좌표를 얻어. 높이는 처음 정한 직선에서 읽어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "18t=36 → p=2, q=3"
        ]
      },
      {
        "label": "합 계산",
        "explain": "거리나 반지름을 묻는 게 아니야. 중심의 두 좌표로 마무리해.",
        "question": "답으로 제출할 값은?",
        "choices": [
          "5",
          "2"
        ],
        "answer": "5",
        "feedback": [
          "두 좌표를 빠짐없이 사용했어.",
          "중심을 정할 때 쓴 문자 하나만 적었는지 봐."
        ],
        "boardAfter": [
          "p+q=2+3=5"
        ],
        "figureAfter": "중심 (2,3), 반지름 5인 원과 두 반지름.",
        "figureAfterAsset": "figures/CP2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "중심 후보를 원래 직선에 넣자. 두 반지름은 가로 차와 세로 차의 크기가 서로 뒤바뀌는지 확인해 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "3=2×2−1, CA²=3²+4²=25=CB²=4²+3²"
        ]
      }
    ],
    "variant": {
      "problem": "A(5,7), B(−2,6)을 지나는 원의 중심이 직선 7x+y=17 위에 있다. 가능한 원의 개수와 가장 작은 반지름을 구하시오.",
      "reason": "등거리 조건과 주어진 직선이 같은 조건일 수 있어. 중심이 하나로 결정되는지부터 따져.",
      "solution": [
        "중심 C를 (p,q)로 두고 CA²−CB²=−14p−2q+34=0을 정리하면 7p+q=17이야. 직선 전체가 수직이등분선이므로 중심은 무수히 많아.",
        "AB의 중점 M에서 중심까지의 거리를 줄이면 r²=CM²+AM²도 줄어. C=M에서 가장 작아.",
        "답 · 무수히 많음, 최소 반지름 5√2/2",
        "검산 · M(3/2,13/2)는 직선 위이고 AB²=50이므로 최소 반지름 제곱은 50/4야."
      ]
    },
    "check": "3=2×2−1, CA²=3²+4²=25=CB²=4²+3²",
    "status": "review_candidate"
  },
  {
    "code": "CP3",
    "source_approved_code": "CP3",
    "stageIds": [
      "고1-원-01/compute2"
    ],
    "title": "세 점을 지나는 원의 일반형 — 대입하면 연립일차방정식이 된다",
    "difficulty": "응용 상단",
    "displayTitle": "세 점을 지나는 원",
    "problem": "세 점 P(4,3), Q(−3,2), R(5,−4)를 지나는 원의 방정식을 x²+y²+Ax+By+C=0이라 할 때 A+B+C를 구하시오.",
    "prerequisite": {
      "prompt": "‘연립일차방정식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "여러 식에 같은 항이 있으면 식끼리 빼서 미지수 수를 줄일 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "대입의 의미",
        "explain": "원의 식은 좌표에 대해서는 이차식이야. 주어진 좌표를 먼저 넣고 어떤 문자가 남는지 살펴봐.",
        "question": "P를 대입한 식의 오른쪽에 x²+y²을 이항하면 얼마일까?",
        "choices": [
          "−7",
          "−25",
          "25"
        ],
        "answer": "−25",
        "feedback": [
          "좌표를 더하는지 각 좌표의 제곱을 더하는지 봐.",
          "좌표 제곱의 합에 부호를 바꿨어.",
          "등호 반대편으로 옮긴 항의 부호를 확인해."
        ],
        "boardAfter": [
          "P에서 4A+3B+C=−25"
        ],
        "figureBefore": "세 점 P(4,3), Q(−3,2), R(5,−4)만 표시한다.",
        "figureBeforeAsset": "figures/CP3_before.svg"
      },
      {
        "label": "나머지 조건",
        "explain": "Q의 가로와 R의 세로는 음수야. 제곱할 때와 계수에 곱할 때 부호가 다르게 남아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "Q에서 −3A+2B+C=−13, R에서 5A−4B+C=−41"
        ]
      },
      {
        "label": "소거 순서",
        "explain": "C의 계수가 모두 같아서 식끼리 빼면 편해. P에서 Q를 빼고 R에서 P를 빼자.",
        "question": "R의 식에서 P의 식을 빼면 어떤 식이 될까?",
        "choices": [
          "A−7B=−16",
          "A−7B=16",
          "A−B=−16"
        ],
        "answer": "A−7B=−16",
        "feedback": [
          "세로 좌표의 차는 −4−3이야.",
          "좌변과 우변에서 뺀 순서를 맞춰 봐.",
          "세로 좌표 중 음수인 쪽을 확인해."
        ],
        "boardAfter": [
          "7A+B=−12, A−7B=−16"
        ]
      },
      {
        "label": "두 계수",
        "explain": "첫 식에 7을 곱하고 둘째 식을 더해 B를 지워. A를 구한 뒤 첫 식으로 돌아가.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "50A=−100 → A=−2, B=2"
        ]
      },
      {
        "label": "상수 복원",
        "explain": "P의 식에 대입하면 C를 찾을 수 있어. 마지막에 세 계수의 합까지 확인해.",
        "question": "A+B+C는 얼마일까?",
        "choices": [
          "−27",
          "−23"
        ],
        "answer": "−23",
        "feedback": [
          "두 항의 합을 더해야 할지 빼야 할지 봐.",
          "C는 −23이고 A와 B는 합이 0이라 C만 남아."
        ],
        "boardAfter": [
          "−8+6+C=−25 → C=−23, A+B+C=−23"
        ]
      },
      {
        "label": "검산과 마무리",
        "explain": "두 일차식에서 A가 하나로 정해졌어. 나머지 두 점과 양의 반지름도 점검하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "Q에서 13+6+4−23=0, R에서 41−10−8−23=0, r²=25"
        ],
        "figureAfter": "(x−1)²+(y+1)²=25인 원과 세 점.",
        "figureAfterAsset": "figures/CP3_after.svg"
      }
    ],
    "variant": {
      "problem": "세 점 (0,0), (2,2), (4,4)를 모두 지나는 원이 존재하는지 일반형으로 판정하시오.",
      "reason": "세 점이라는 개수만으로 결정하지 마. 원점을 먼저 넣으면 모순을 짧게 찾을 수 있어.",
      "solution": [
        "원점에서 C=0이야. 둘째 점을 넣으면 2A+2B=−8이야.",
        "셋째 점에서는 4A+4B=−32라서 A+B가 동시에 −4와 −8이어야 해.",
        "답 · 존재하지 않는다.",
        "검산 · 세 점이 모두 직선 y=x 위에 있고 직선과 원의 서로 다른 교점은 최대 두 개야."
      ]
    },
    "check": "Q에서 13+6+4−23=0, R에서 41−10−8−23=0, r²=25",
    "status": "review_candidate"
  },
  {
    "code": "D1",
    "source_approved_code": "D1",
    "stageIds": [
      "고1-방정식-06/compute2"
    ],
    "title": "절댓값 기호가 두 개인 부등식",
    "difficulty": "응용",
    "displayTitle": "두 절댓값의 합",
    "problem": "실수 x에 대하여 |x−2|+|x+1|≤7의 해를 구하시오.",
    "prerequisite": {
      "prompt": "‘절댓값과 거리’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "|x−a|는 수직선에서 두 위치 사이의 거리야. 절댓값 안이 음수면 부호를 바꿔 읽어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "두 거리",
        "explain": "절댓값 안이 0인 곳은 거리의 기준점이자 부호가 바뀌는 곳이야.",
        "question": "수직선을 가를 두 수는 무엇일까?",
        "choices": [
          "1과 2",
          "−1과 2"
        ],
        "answer": "−1과 2",
        "feedback": [
          "두 번째 식에 양의 수를 넣어 0이 되는지 보자.",
          "각 괄호를 0으로 만드는 위치야."
        ],
        "boardAfter": [
          "기준점 −1, 2"
        ],
        "figureBefore": "빈 수직선만 둔다."
      },
      {
        "label": "가운데",
        "explain": "두 기준점 사이에 서 있으면 양쪽까지의 거리 합이 두 점 사이의 길이와 같아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "−1≤x≤2에서 (2−x)+(x+1)=3≤7"
        ]
      },
      {
        "label": "왼쪽",
        "explain": "−1보다 작은 곳에서는 두 괄호가 모두 음수야. 절댓값을 풀 때 괄호 전체에 부호를 붙여.",
        "question": "왼쪽 구간에서 거리 합을 정리하면?",
        "choices": [
          "2x−1",
          "3−2x",
          "1−2x"
        ],
        "answer": "1−2x",
        "feedback": [
          "두 거리의 합이 음수가 되는지 살펴봐.",
          "두 번째 괄호 속 상수에도 음의 부호를 붙였니?",
          "2−x와 −x−1을 더했어."
        ],
        "boardAfter": [
          "x<−1에서 1−2x≤7 → −3≤x<−1"
        ]
      },
      {
        "label": "오른쪽",
        "explain": "2를 지나면 두 기준점에서 동시에 멀어져. 두 식 모두 그대로 더하면 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x>2에서 2x−1≤7 → 2<x≤4"
        ]
      },
      {
        "label": "이어 붙이기",
        "explain": "세 구간에서 각각 찾은 해를 한 수직선에 이어 붙여 봐. 경계에서 등호가 허용되는지 보자.",
        "question": "세 부분을 합친 해는?",
        "choices": [
          "−3<x<4",
          "−1≤x≤2",
          "−3≤x≤4"
        ],
        "answer": "−3≤x≤4",
        "feedback": [
          "양 끝에서 합이 7이면 허용될까?",
          "가운데를 벗어나자마자 7을 넘는지 확인해.",
          "가운데와 양쪽이 끊김 없이 이어져."
        ],
        "boardAfter": [
          "전체 해 −3≤x≤4"
        ],
        "figureAfter": "−3과 4를 모두 채운 닫힌 구간. 중간 기준점 −1,2는 짧은 눈금."
      },
      {
        "label": "검산과 마무리",
        "explain": "각 끝에서 한 칸 더 움직이며 두 거리가 어떻게 바뀌는지도 살펴보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "−3,4에서 합 7, −4,5에서 합 9"
        ]
      }
    ],
    "variant": {
      "problem": "실수 x에 대하여 2|x−2|+|x+1|≤7의 해를 구하시오.",
      "reason": "한 거리를 두 번 세므로 가운데 합도 변해. 같은 두 기준점을 쓰되 식은 세 구간 모두 따로 만들자.",
      "solution": [
        "x<−1에서는 3−3x≤7로 x≥−4/3, −1≤x≤2에서는 5−x≤7로 전부 가능해.",
        "x>2에서는 3x−3≤7로 x≤10/3이야. 각 구간에 맞는 부분만 이어.",
        "답 · −4/3≤x≤10/3",
        "검산 · 왼쪽 끝은 20/3+1/3=7, 오른쪽 끝은 8/3+13/3=7이야. 가운데 최댓값은 6이야."
      ]
    },
    "check": "−3,4에서 합 7, −4,5에서 합 9",
    "status": "review_candidate"
  },
  {
    "code": "D2",
    "source_approved_code": "D2",
    "stageIds": [
      "고1-방정식-06/compute3"
    ],
    "title": "이차부등식(부호 정리·중근)",
    "difficulty": "기본→응용 하단",
    "displayTitle": "이차부등식의 해",
    "problem": "실수 x에 대하여 −x²+5x−6≥0의 해를 구하시오.",
    "prerequisite": {
      "prompt": "‘인수분해’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "곱셈을 거꾸로 읽어 이차식을 두 일차식으로 만들면 각각의 부호를 조사할 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "부호 정리",
        "explain": "맨 앞의 음수를 없애면 곱의 부호를 읽기 편해져. 양변에 같은 음수를 곱할 때의 대소 관계를 생각해.",
        "question": "−1을 곱하면 부등호는 무엇이 될까?",
        "choices": [
          "왼쪽이 오른쪽 미만",
          "왼쪽이 오른쪽 이상",
          "왼쪽이 오른쪽 이하"
        ],
        "answer": "왼쪽이 오른쪽 이하",
        "feedback": [
          "양변이 같던 경우가 사라지는지 생각해 봐.",
          "예를 들어 2와 1에 각각 −1을 곱해 봐.",
          "대소가 뒤집히고 등호는 남아."
        ],
        "boardAfter": [
          "x²−5x+6≤0"
        ],
        "figureBefore": "원래 부등식과 빈 수직선만 둔다."
      },
      {
        "label": "인수분해",
        "explain": "곱이 6이고 합이 −5인 두 수를 정해. 두 일차식으로 나누면 부호가 바뀌는 자리가 보여.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(x−2)(x−3)≤0"
        ]
      },
      {
        "label": "사이의 부호",
        "explain": "두 근 사이에서 x−2와 x−3의 부호를 따로 읽어 봐.",
        "question": "2<x<3에서 두 인수의 부호는 순서대로 어떨까?",
        "choices": [
          "음수, 양수",
          "양수, 음수",
          "둘 다 양수"
        ],
        "answer": "양수, 음수",
        "feedback": [
          "어느 인수에서 더 큰 수를 빼는지 봐.",
          "작은 근은 지났고 큰 근에는 아직 못 미쳐.",
          "x가 두 근을 모두 지났는지 확인해."
        ],
        "boardAfter": [
          "2<x<3에서 (+)×(−)<0"
        ]
      },
      {
        "label": "바깥의 부호",
        "explain": "작은 근보다 왼쪽에서는 둘 다 음수이고 큰 근보다 오른쪽에서는 둘 다 양수야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x<2 또는 x>3에서 곱은 양수"
        ]
      },
      {
        "label": "끝점 포함",
        "explain": "곱이 0이 되더라도 정리한 부등식에 맞는지 살펴보자.",
        "question": "어떤 구간을 답으로 쓸까?",
        "choices": [
          "2<x<3",
          "x≤2 또는 x≥3",
          "2≤x≤3"
        ],
        "answer": "2≤x≤3",
        "feedback": [
          "두 근 자체를 원래 부등식에 넣어 봐.",
          "부호를 바꾼 뒤 곱에 요구한 방향을 읽어 봐.",
          "두 인수 중 하나만 0이어도 등호가 성립해."
        ],
        "boardAfter": [
          "해는 2≤x≤3"
        ],
        "figureAfter": "y=−x²+5x−6의 영점 2,3과 양 끝을 포함한 해 구간.",
        "figureAfterAsset": "figures/D2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "부호를 정리하기 전 식으로 돌아가 양 끝과 안팎을 검사하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x=2,3에서 0, x=5/2에서 1/4, x=0에서 −6"
        ]
      }
    ],
    "variant": {
      "problem": "실수 x에 대하여 x²−4x+4>0의 해를 구하시오.",
      "reason": "두 근이 포개지면 그 위치를 지나도 부호가 그대로야. 등호가 없는 점에도 유의해.",
      "solution": [
        "(x−2)²은 모든 실수에서 0 이상이야.",
        "0인 한 점만 제외하면 양수로 남아.",
        "답 · x<2 또는 x>2",
        "검산 · x=2에서 0이고 x=2±h에서 h≠0이면 h²>0이야."
      ]
    },
    "check": "x=2,3에서 0, x=5/2에서 1/4, x=0에서 −6",
    "status": "review_candidate"
  },
  {
    "code": "D3",
    "source_approved_code": "D3",
    "stageIds": [
      "고1-방정식-06/compute4"
    ],
    "title": "연립부등식과 정수해 개수",
    "difficulty": "응용",
    "displayTitle": "동시에 맞는 정수",
    "problem": "x²−6x+8≤0과 2x−5>1을 동시에 만족하는 정수 x의 개수를 구하시오.",
    "prerequisite": {
      "prompt": "‘공통부분’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "두 조건을 모두 만족하는 원소만 남긴 집합을 교집합이라고 해.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "첫째 범위",
        "explain": "정수가 몇 개인지 묻고 있어. 후보를 유한하게 줄일 수 있는 식부터 보자.",
        "question": "첫째 식의 실수해 범위는?",
        "choices": [
          "2<x<4",
          "x≤2 또는 x≥4",
          "2≤x≤4"
        ],
        "answer": "2≤x≤4",
        "feedback": [
          "등호를 허용하는지 봐.",
          "바깥에서 두 인수의 부호가 같은지 확인해.",
          "두 근 사이에서 인수의 부호가 다르고 양 끝도 가능해."
        ],
        "boardAfter": [
          "(x−2)(x−4)≤0 → 2≤x≤4"
        ],
        "figureBefore": "부등식 두 줄 아래에 빈 수직선을 둔다."
      },
      {
        "label": "후보 목록",
        "explain": "짧은 구간이면 가능한 정수를 전부 적어 두는 게 편해. 구간의 길이와 정수 개수는 달라.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "첫 조건의 후보 2,3,4"
        ]
      },
      {
        "label": "둘째 조건",
        "explain": "둘째 식에서 5를 양변에 더해. 나누는 수의 부호도 확인해.",
        "question": "둘째 조건의 해는?",
        "choices": [
          "x>3",
          "x≥3",
          "x<3"
        ],
        "answer": "x>3",
        "feedback": [
          "양수로 나눠서 방향과 엄격한 부등호가 유지돼.",
          "경계에서 원래 왼쪽 값이 1보다 큰지 봐.",
          "나눈 수가 음수인지 살펴봐."
        ],
        "boardAfter": [
          "2x>6 → x>3"
        ]
      },
      {
        "label": "공통부분",
        "explain": "두 조건을 동시에 만족하려면 각 후보가 두 검사를 모두 통과해야 해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "2≤x≤4와 x>3의 공통부분은 3<x≤4"
        ]
      },
      {
        "label": "개수로 답하기",
        "explain": "왼쪽 끝은 비우고 오른쪽 끝을 채워. 이제 그 안에 든 정수만 세자.",
        "question": "정수해가 몇 개일까?",
        "choices": [
          "2개",
          "4개",
          "1개"
        ],
        "answer": "1개",
        "feedback": [
          "두 끝을 모두 포함했는지 보자.",
          "남은 정수 자체를 개수로 적지 않았니?",
          "해의 값과 해의 개수를 구분했어."
        ],
        "boardAfter": [
          "x=4 한 개"
        ],
        "figureAfter": "3은 빈 점, 4는 채운 점. 공통구간에서 정수 4만 강조한다."
      },
      {
        "label": "검산과 마무리",
        "explain": "살아남은 후보와 탈락한 바로 앞 후보를 원래 식으로 확인해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x=4에서 0≤0, 3>1. x=3은 1>1이 거짓"
        ]
      }
    ],
    "variant": {
      "problem": "x²−6x+8≤0과 x>a를 동시에 만족하는 정수 x가 정확히 두 개가 되도록 실수 a의 범위를 구하시오.",
      "reason": "이제 정수 개수가 주어졌어. 남길 후보와 처음 탈락시킬 후보를 정하고 거꾸로 읽자.",
      "solution": [
        "후보 2,3,4 중 큰 두 수만 남아야 해. 2가 탈락하려면 a≥2야.",
        "3이 남으려면 a<3이고 그러면 4도 남아.",
        "답 · 2≤a<3",
        "검산 · a=2에서는 3,4가 남고 a=3에서는 4만 남아. 2보다 작으면 셋 모두 남아."
      ]
    },
    "check": "x=4에서 0≤0, 3>1. x=3은 1>1이 거짓",
    "status": "review_candidate"
  },
  {
    "code": "D5",
    "source_approved_code": "D5",
    "stageIds": [
      "고1-방정식-06/compute3"
    ],
    "title": "매개변수 부등식(항상 성립)",
    "difficulty": "기본→응용",
    "displayTitle": "항상 성립하는 조건",
    "problem": "모든 실수 x에 대하여 x²−4x+a≥0이 성립하도록 하는 실수 a의 범위를 구하시오.",
    "prerequisite": {
      "prompt": "‘완전제곱식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "(x−h)²은 음수가 되지 않아. 다만 x=h를 실제로 쓸 수 있는 구간인지 살펴야 해.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "가장 불리한 값",
        "explain": "모든 x에 대해 확인해야 해. 한 번의 검사로 충분하려면 그래프의 어느 높이를 검사해야 할까 생각해 봐.",
        "question": "어느 조건으로 충분할까?",
        "choices": [
          "어떤 한 점에서 값이 양수다",
          "가장 작은 값이 0 이상이다"
        ],
        "answer": "가장 작은 값이 0 이상이다",
        "feedback": [
          "다른 곳에서 음수가 될 여지를 생각해 봐.",
          "다른 값은 그보다 작을 수 없어."
        ],
        "boardAfter": [
          "왼쪽 식의 최솟값≥0"
        ],
        "figureBefore": "함수식만 제시. a를 고정하지 않는다."
      },
      {
        "label": "제곱 완성",
        "explain": "x²−4x에 상수 4를 보태고 같은 만큼 빼. 변하는 부분과 고정된 부분이 갈라져.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x²−4x+a=(x−2)²+a−4"
        ]
      },
      {
        "label": "최소의 위치",
        "explain": "실수의 제곱은 0보다 작아지지 않아. 그 하한이 실제로 가능한지 확인해.",
        "question": "가장 낮은 점의 x좌표는?",
        "choices": [
          "4",
          "2",
          "−2"
        ],
        "answer": "2",
        "feedback": [
          "일차항의 계수와 축을 구별해.",
          "제곱 안이 0이 돼.",
          "괄호가 0이 되는 수를 다시 넣어 봐."
        ],
        "boardAfter": [
          "x=2에서 최솟값 a−4"
        ]
      },
      {
        "label": "반드시 필요한 조건",
        "explain": "가장 낮은 곳에서도 원래 조건을 만족해야 하므로 그곳의 값으로 부등식을 세워.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a−4≥0"
        ]
      },
      {
        "label": "경계",
        "explain": "최솟값이 정확히 0일 때 x축에 한 번 닿아. 이 상황을 허용하는지 원문을 읽어 봐.",
        "question": "허용되는 a의 범위는?",
        "choices": [
          "a>4",
          "a≤4",
          "a≥4"
        ],
        "answer": "a≥4",
        "feedback": [
          "값이 0인 점도 실패인지 보자.",
          "a가 커질 때 그래프가 어디로 옮겨지는지 봐.",
          "닿아도 아래로 내려가지 않아."
        ],
        "boardAfter": [
          "a≥4"
        ],
        "figureAfter": "경계 a=4에서 y=(x−2)²과 x축의 접점 (2,0).",
        "figureAfterAsset": "figures/D5_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "이 값들이 충분한지도 보여야 해. 반대로 범위 밖에서는 한 점만 찾아도 탈락이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a≥4이면 두 항 모두 0 이상. a<4이면 x=2에서 음수"
        ]
      }
    ],
    "variant": {
      "problem": "0≤x≤1인 모든 x에 대해 x²−4x+a>0이 성립하도록 하는 실수 a의 범위를 구하시오.",
      "reason": "구간이 좁아져 축을 쓸 수 없어. 축에 가장 가까운 허용점을 찾고 등호도 다시 살펴.",
      "solution": [
        "0≤x≤1에서 (x−2)²은 x=1에서 가장 작아.",
        "최솟값이 a−3이므로 a−3>0이어야 해.",
        "답 · a>3",
        "검산 · a=3이면 x=1에서 0이라 탈락해. a>3이면 구간 전체에서 a−3 이상이라 양수야."
      ]
    },
    "check": "a≥4이면 두 항 모두 0 이상. a<4이면 x=2에서 음수",
    "status": "review_candidate"
  },
  {
    "code": "DC1",
    "source_approved_code": "DC1",
    "stageIds": [
      "고1-다항식-02/compute2"
    ],
    "title": "역수 대칭식으로 거듭제곱 값 구하기 — 제곱해서 가운데를 지우기",
    "difficulty": "응용",
    "displayTitle": "역수와 거듭제곱",
    "problem": "0이 아닌 실수 x에 대하여 x+1/x=3이다. x²+1/x²과 x³+1/x³을 차례로 구하시오.",
    "prerequisite": {
      "prompt": "‘역수’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "0이 아닌 수와 곱해 1이 되는 수가 그 수의 역수야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "변하지 않는 곱",
        "explain": "x를 직접 구하면 근호가 생겨. 주어진 두 항의 곱이 단순한지부터 확인하자.",
        "question": "두 항을 곱하면 무엇일까?",
        "choices": [
          "x²",
          "1"
        ],
        "answer": "1",
        "feedback": [
          "역수를 곱하는 것과 같은 수를 곱하는 것을 구별해.",
          "x가 0이 아니어서 약분돼."
        ],
        "boardAfter": [
          "x·(1/x)=1"
        ],
        "figureBefore": "주어진 합과 두 목표식만 둔다."
      },
      {
        "label": "합의 제곱",
        "explain": "제곱할 때 가운데 항은 곱의 두 배야. 양 끝 항만 남기려면 가운데 항을 빼면 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x²+1/x²=3²−2=7"
        ]
      },
      {
        "label": "한 차수 올리기",
        "explain": "처음 합과 방금 얻은 합을 곱해. 네 항 중에서 세제곱 둘을 제외한 나머지에 주목해.",
        "question": "두 교차항의 합은 얼마일까?",
        "choices": [
          "7",
          "3",
          "2"
        ],
        "answer": "3",
        "feedback": [
          "교차항의 지수가 약분 후 얼마인지 봐.",
          "약분하면 처음에 주어진 합이 돌아와.",
          "두 인수의 지수가 같은지 확인해 봐."
        ],
        "boardAfter": [
          "(x+1/x)(x²+1/x²)=x³+1/x³+x+1/x"
        ]
      },
      {
        "label": "원하는 항 분리",
        "explain": "왼쪽은 이미 아는 두 수의 곱이야. 오른쪽의 낮은 차수 부분만 빼자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x³+1/x³=3×7−3"
        ]
      },
      {
        "label": "결과 읽기",
        "explain": "문제의 두 값을 순서대로 적어 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "제곱합 7, 세제곱합 18"
        ],
        "figureAfter": "제곱합 7, 세제곱합 18."
      },
      {
        "label": "검산과 마무리",
        "explain": "이번엔 세제곱 공식을 직접 쓰자. 조건을 만족하는 실수도 x²−3x+1=0에서 실제로 나와.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "판별식 5>0, 곱 1. 3³−3×1×3=18"
        ]
      }
    ],
    "variant": {
      "problem": "0이 아닌 실수 x가 x−1/x=2를 만족할 때 x²+1/x²과 x³−1/x³을 구하시오.",
      "reason": "합이 차로 바뀌었어. 제곱했을 때 가운데 항의 부호부터 결정해.",
      "solution": [
        "4=x²+1/x²−2라서 제곱합은 6이야.",
        "(x−1/x)³=x³−1/x³−3(x−1/x)이므로 세제곱의 차는 8+6이야.",
        "답 · 6, 14",
        "검산 · x²−2x−1=0은 실근이 있고 곱이 −1이야. (x−1/x)(x²+1+1/x²)=2×7=14야."
      ]
    },
    "check": "판별식 5>0, 곱 1. 3³−3×1×3=18",
    "status": "review_candidate"
  },
  {
    "code": "DC2",
    "source_approved_code": "DC2",
    "stageIds": [
      "고1-다항식-04/compute"
    ],
    "title": "인수분해 꼴 항등식의 계수 맞추기 — 전개와 대입을 번갈아 쓰기",
    "difficulty": "응용",
    "displayTitle": "항등식의 두 계수",
    "problem": "모든 실수 x에 대해 (x²+ax+b)(x−2)=x³−3x²+4이다. 실수 a,b를 구하시오.",
    "prerequisite": {
      "prompt": "‘항등식’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "허용되는 모든 x에서 성립하는 다항식 등식은 같은 차수의 계수가 각각 같아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "값을 고르는 법",
        "explain": "모든 x에서 맞아야 하니까 계산이 짧은 수를 고를 수 있어. 한 문자만 남겨 보자.",
        "question": "b만 남는 등식을 얻으려면 어느 수를 넣을까?",
        "choices": [
          "x=0",
          "x=2"
        ],
        "answer": "x=0",
        "feedback": [
          "상수항끼리 바로 비교할 수 있어.",
          "한 인수가 0이 되면 미지수가 남아 있는지 봐."
        ],
        "boardAfter": [
          "x=0에서 −2b=4"
        ],
        "figureBefore": "원래 항등식만 제시한다."
      },
      {
        "label": "상수항",
        "explain": "양변을 −2로 나눠. 오른쪽에 보이는 4 자체가 b는 아니야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "b=−2"
        ]
      },
      {
        "label": "이차항 추적",
        "explain": "x²이 되는 곱을 모두 찾자. 한쪽에서 x를 고를 수도 있고 상수항을 고를 수도 있어.",
        "question": "왼쪽 x²의 계수는 어떤 식일까?",
        "choices": [
          "a",
          "a−2",
          "b−2a"
        ],
        "answer": "a−2",
        "feedback": [
          "곱에서 앞 괄호의 최고차항도 살펴봐.",
          "ax와 x의 곱, x²과 −2의 곱을 모았어.",
          "각 곱의 차수를 더해 확인해 봐."
        ],
        "boardAfter": [
          "이차항의 계수 a−2=−3"
        ]
      },
      {
        "label": "나머지 문자",
        "explain": "이차항에서 얻은 식을 풀어 두 문자를 모두 정하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a=−1, b=−2"
        ]
      },
      {
        "label": "보이지 않는 항",
        "explain": "두 문자의 값을 구했지만, 마지막으로 일차항도 확인해야 해. 왼쪽 두 인수에서 차수의 합이 1이 되는 곱만 골라 보자.",
        "question": "(x²+ax+b)(x−2)를 전개할 때 x의 계수를 a, b로 나타내면 어떤 식일까?",
        "choices": [
          "b+2a",
          "b−2a"
        ],
        "answer": "b−2a",
        "feedback": [
          "ax에 곱하는 상수의 부호와 b에 곱하는 항을 다시 확인해 봐.",
          "bx와 −2ax를 모으면 이 계수가 돼. 앞에서 구한 a와 b를 대입하면 0이라 오른쪽 일차항까지 일치해."
        ],
        "boardAfter": [
          "b−2a=−2+2=0"
        ],
        "figureAfter": "계수표 x³,x²,x,상수 순서로 양쪽 모두 1,−3,0,4."
      },
      {
        "label": "검산과 마무리",
        "explain": "찾은 이차식을 인수분해해 다시 곱하면 특정한 값뿐 아니라 모든 x에 대해 검산할 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(x−2)²(x+1)=x³−3x²+4"
        ]
      }
    ],
    "variant": {
      "problem": "실수 a,b,c에 대해 (x²+ax+b)(x−c)=x³−4x²+x+6이 항등식이고 c<0이다. a,b,c를 구하시오.",
      "reason": "이번에는 일차인수까지 몰라. 그 인수가 0이 되는 값부터 고르자.",
      "solution": [
        "우변에 −1을 넣으면 0이야. x+1로 나누면 x²−5x+6=(x−2)(x−3)이 남아.",
        "세 근 중 음수는 하나뿐이라 c가 정해지고 몫에서 a,b를 읽어.",
        "답 · a=−5, b=6, c=−1",
        "검산 · (x²−5x+6)(x+1)=x³−4x²+x+6이야."
      ]
    },
    "check": "(x−2)²(x+1)=x³−3x²+4",
    "status": "review_candidate"
  },
  {
    "code": "DC3",
    "source_approved_code": "DC3",
    "stageIds": [
      "고1-다항식-04/compute4"
    ],
    "title": "나누어떨어짐과 나머지로 계수 정하기 — 두 대입으로 계수 고정하기",
    "difficulty": "응용 상단",
    "displayTitle": "두 나눗셈 조건",
    "problem": "실수 a,b에 대하여 P(x)=x³+ax²+bx+2이다. P(x)가 x−1로 나누어떨어지고 x+2로 나눈 나머지가 6일 때 a,b와 P(2)를 구하시오.",
    "prerequisite": {
      "prompt": "‘나머지정리’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "P(x)=(x−c)Q(x)+r에서 x에 c를 넣으면 r만 남아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "첫 나눗셈",
        "explain": "나누는 식을 0으로 만들면 몫이 곱해진 항이 사라져. 나누어떨어진다는 말도 함께 반영해.",
        "question": "첫 조건은 무엇을 뜻할까?",
        "choices": [
          "P(1)=0",
          "P(−1)=0"
        ],
        "answer": "P(1)=0",
        "feedback": [
          "나머지가 없다는 말까지 반영했어.",
          "x−1을 0으로 만들 수 있는지 봐."
        ],
        "boardAfter": [
          "P(1)=0 → a+b=−3"
        ],
        "figureBefore": "두 나눗셈 조건만 나란히 둔다."
      },
      {
        "label": "두 번째 나눗셈",
        "explain": "x+2가 0이 되는 수를 넣어. 홀수 차수와 짝수 차수의 부호를 따로 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P(−2)=−8+4a−2b+2=6 → 2a−b=6"
        ]
      },
      {
        "label": "소거",
        "explain": "두 식에서 b 앞의 부호를 비교해. 계수를 키우지 않고 한 문자를 없앨 수 있어.",
        "question": "b를 없애려면 두 식을 어떻게 결합할까?",
        "choices": [
          "그대로 더한다",
          "첫째 식에서 둘째 식을 뺀다"
        ],
        "answer": "그대로 더한다",
        "feedback": [
          "서로 반대인 계수라 합이 0이야.",
          "빼기 기호가 둘째 식의 b에 미치는 영향을 봐."
        ],
        "boardAfter": [
          "(a+b)+(2a−b)=−3+6 → 3a=3"
        ]
      },
      {
        "label": "계수 결정",
        "explain": "a를 첫째 식에 돌려 넣어. 둘째 조건에 쓰인 입력과 마지막에 구할 입력은 부호가 달라.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a=1, b=−4 → P(x)=x³+x²−4x+2"
        ]
      },
      {
        "label": "새 입력",
        "explain": "x=2에서 홀수 차수 두 항을 먼저 합치면 계산이 짧아.",
        "question": "P(2)의 값은 얼마일까?",
        "choices": [
          "22",
          "6",
          "4"
        ],
        "answer": "6",
        "feedback": [
          "일차항 계수의 부호를 확인해.",
          "홀수 차수 두 항이 상쇄됐어.",
          "마지막 상수항까지 더했는지 봐."
        ],
        "boardAfter": [
          "P(2)=8+4−8+2=6"
        ],
        "figureAfter": "입력 1,−2,2와 출력 0,6,6의 대응표."
      },
      {
        "label": "검산과 마무리",
        "explain": "두 나눗셈의 원래 조건을 확인하자. 마지막 값이 나머지와 같아진 이유도 설명돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P(1)=1+1−4+2=0, P(−2)=−8+4+8+2=6, x³−4x는 ±2에서 0"
        ]
      }
    ],
    "variant": {
      "problem": "실수 a,b에 대하여 P(x)=x³+ax²+bx+2를 x−1과 x+1로 각각 나눈 나머지가 같다. P(2)=8일 때 a,b와 공통 나머지를 구하시오.",
      "reason": "나머지 값이 주어지지 않았어. 두 값을 서로 빼서 짝수 차수 항을 없애자.",
      "solution": [
        "P(1)−P(−1)=2+2b=0이므로 b=−1이야.",
        "P(2)=8+4a−2+2=8에서 a=0이야.",
        "답 · a=0, b=−1, 공통 나머지 2",
        "검산 · P(x)=x(x−1)(x+1)+2이므로 두 나눗셈의 나머지는 모두 2이고 P(2)=8이야."
      ]
    },
    "check": "P(1)=1+1−4+2=0, P(−2)=−8+4+8+2=6, x³−4x는 ±2에서 0",
    "status": "review_candidate"
  },
  {
    "code": "DC4",
    "source_approved_code": "DC4",
    "stageIds": [
      "고1-다항식-04/compute3"
    ],
    "title": "이차식으로 나눈 나머지 구하기 — 나누는 식의 두 근에서 읽기",
    "difficulty": "응용",
    "displayTitle": "나머지 구하기",
    "problem": "실수 계수 다항식 P(x)가 P(1)=5, P(2)=9를 만족한다. P(x)를 x²−3x+2로 나눈 나머지를 구하시오.",
    "prerequisite": {
      "prompt": "‘다항식의 나눗셈’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "나머지가 0이 아니면 그 차수는 나누는 식의 차수보다 작아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "나머지의 틀",
        "explain": "나누는 식의 차수를 먼저 보자. 아직 계수가 0일 가능성도 열어 두자.",
        "question": "두 대입 조건을 쓰기 전, 이차식으로 나눌 때 일반적으로 허용되는 나머지의 범위는?",
        "choices": [
          "상수만 가능",
          "반드시 일차",
          "일차 이하"
        ],
        "answer": "일차 이하",
        "feedback": [
          "일차항을 몫으로 더 나눌 수 있는지 봐.",
          "일반적인 나눗셈에서 나머지가 0일 수도 있는지 생각해 봐.",
          "이차식보다 차수가 낮아야 해."
        ],
        "boardAfter": [
          "R(x)=ax+b (a=0도 허용)"
        ],
        "figureBefore": "점 (1,5),(2,9)만 둔다. 미지의 P 그래프는 생략.",
        "figureBeforeAsset": "figures/DC4_before.svg"
      },
      {
        "label": "몫이 사라지는 자리",
        "explain": "몫을 Q(x)라 쓰자. 나누는 식을 인수분해하면 어떤 값을 넣을지 보여.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P(x)=(x−1)(x−2)Q(x)+ax+b"
        ]
      },
      {
        "label": "두 값 대입",
        "explain": "두 자리에서는 곱 전체가 0이 돼. 남은 식을 나란히 적어 보자.",
        "question": "x=2를 넣은 두 번째 식은?",
        "choices": [
          "2a+b=9",
          "a+2b=9"
        ],
        "answer": "2a+b=9",
        "feedback": [
          "a가 곱해진 자리에만 2를 넣었어.",
          "어느 문자 뒤에 x가 붙었는지 봐."
        ],
        "boardAfter": [
          "a+b=5, 2a+b=9"
        ]
      },
      {
        "label": "변화량",
        "explain": "입력이 1만큼 커질 때 나머지 값은 4만큼 커져. 두 식을 빼도 이 변화량이 나와.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a=9−5=4"
        ]
      },
      {
        "label": "상수항 구하기",
        "explain": "첫 번째 점에서 기울기에 해당하는 양을 빼면 남은 상수항을 얻어.",
        "question": "나머지는 무엇일까?",
        "choices": [
          "4x+1",
          "4x+5",
          "x+4"
        ],
        "answer": "4x+1",
        "feedback": [
          "두 점의 조건을 모두 사용했어.",
          "입력이 1일 때의 값을 절편으로 쓴 건 아닌지 봐.",
          "입력이 하나 늘었을 때 변화량을 확인해."
        ],
        "boardAfter": [
          "b=5−4=1 → R(x)=4x+1"
        ],
        "figureAfter": "나머지 직선 y=4x+1만 그린다. 원다항식 그래프로 오인하지 않게 구분한다.",
        "figureAfterAsset": "figures/DC4_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "후보를 두 점에서 확인하자. 일차 이하인 두 식의 차가 서로 다른 두 곳에서 0이면 그 차는 영다항식이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "R(1)=5, R(2)=9, 차수 조건으로 유일"
        ]
      }
    ],
    "variant": {
      "problem": "실수 계수 다항식 P(x)에 대해 P(1)=5, P(2)=9이다. (x−1)²으로 나눈 나머지가 하나로 정해지는지 보이고, 아니라면 예를 두 개 드시오.",
      "reason": "같은 근이 반복돼. 주어진 두 입력이 모두 몫을 없애는지부터 확인해.",
      "solution": [
        "P₁=4x+1, P₂=4x+1+(x−1)(x−2)는 두 조건을 모두 만족해.",
        "(x−1)(x−2)=(x−1)²−(x−1)이므로 두 번째 나머지는 첫 번째보다 x−1만큼 작아.",
        "답 · 정해지지 않음. 4x+1과 3x+2가 모두 가능",
        "검산 · P₂=x²+x+3=(x−1)²+3x+2이고 P₂(1)=5, P₂(2)=9야."
      ]
    },
    "check": "R(1)=5, R(2)=9, 차수 조건으로 유일",
    "status": "review_candidate"
  },
  {
    "code": "DC5",
    "source_approved_code": "DC5",
    "stageIds": [
      "고1-다항식-04/compute8"
    ],
    "title": "같은 값을 갖는 세 지점으로 삼차식 정하기 — 공통값을 빼면 세 근이 보인다",
    "difficulty": "응용 상단",
    "displayTitle": "세 곳에서 같은 값",
    "problem": "최고차항의 계수가 1인 삼차다항식 P(x)가 P(0)=P(1)=P(2)=4를 만족한다. P(3)과 P(−1)을 구하시오.",
    "prerequisite": {
      "prompt": "‘인수정리’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "다항식의 값이 0인 자리를 찾으면 대응하는 일차인수를 꺼낼 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "공통값 해석",
        "explain": "세 지점의 높이가 같아. 높이를 한꺼번에 옮겨서 인수정리를 적용할 수 있게 하자.",
        "question": "어느 식이 0,1,2를 모두 근으로 가질까?",
        "choices": [
          "P(x)+4",
          "P(x)−4",
          "P(x)"
        ],
        "answer": "P(x)−4",
        "feedback": [
          "공통 높이를 지우려면 어느 방향으로 옮겨야 할까?",
          "같은 높이를 빼면 세 곳 모두 0이 돼.",
          "주어진 세 함숫값이 정말 0인지 읽어 봐."
        ],
        "boardAfter": [
          "F(x)=P(x)−4 → F(0)=F(1)=F(2)=0"
        ],
        "figureBefore": "입력 0,1,2의 출력 4만 표시한다."
      },
      {
        "label": "차수 확인",
        "explain": "서로 다른 세 근에서 일차인수 세 개가 나와. 삼차라 더 남는 것은 상수뿐이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "F(x)=c·x(x−1)(x−2)"
        ]
      },
      {
        "label": "계수 고정",
        "explain": "상수 4를 빼도 삼차항은 바뀌지 않아. 곱에서 최고차항만 골라 비교하자.",
        "question": "c는 얼마일까?",
        "choices": [
          "4",
          "1"
        ],
        "answer": "1",
        "feedback": [
          "함숫값과 최고차항의 계수를 구분해.",
          "세 인수에서 x만 고른 항을 봤구나."
        ],
        "boardAfter": [
          "c=1 → P(x)=x(x−1)(x−2)+4"
        ]
      },
      {
        "label": "오른쪽 대입",
        "explain": "전개하지 말고 x=3을 그대로 넣어. 마지막에는 옮긴 높이를 돌려놓자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P(3)=3×2×1+4=10"
        ]
      },
      {
        "label": "왼쪽 대입",
        "explain": "x=−1일 때 세 인수의 부호를 먼저 세어 봐.",
        "question": "P(−1)의 값은?",
        "choices": [
          "−2",
          "10",
          "−6"
        ],
        "answer": "−2",
        "feedback": [
          "음수가 홀수 개라 곱은 음수야.",
          "음수 세 개의 곱을 확인해 봐.",
          "P와 F 중 어느 쪽을 계산했는지 봐."
        ],
        "boardAfter": [
          "P(−1)=(−1)(−2)(−3)+4=−2"
        ],
        "figureAfter": "x=−1,0,1,2,3에 대응하는 값 −2,4,4,4,10."
      },
      {
        "label": "검산과 마무리",
        "explain": "x=1을 기준으로 같은 거리의 두 입력을 비교하자. 가운데 높이를 빼면 두 값은 반대 부호야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "P(1+h)−4=h³−h, P(3)+P(−1)=8. 세 원조건도 성립"
        ]
      }
    ],
    "variant": {
      "problem": "삼차다항식 Q(x)가 Q(0)=Q(1)=Q(2)=4, Q(4)=16을 만족할 때 Q(3)을 구하시오.",
      "reason": "최고차항의 계수가 주어지지 않았어. 네 번째 점으로 배율을 결정하자.",
      "solution": [
        "Q(x)=c·x(x−1)(x−2)+4이므로 24c+4=16이야.",
        "c=1/2를 넣으면 Q(3)=6/2+4야.",
        "답 · 7",
        "검산 · Q(4)=24/2+4=16, 나머지 세 점에서는 곱이 모두 0이야."
      ]
    },
    "check": "P(1+h)−4=h³−h, P(3)+P(−1)=8. 세 원조건도 성립",
    "status": "review_candidate"
  },
  {
    "code": "E2",
    "source_approved_code": "E2",
    "stageIds": [
      "고1-방정식-04/compute3"
    ],
    "title": "이차함수 최대·최소(제한 구간·축 이동)",
    "difficulty": "응용 상단",
    "displayTitle": "구간 안의 최댓값과 최솟값",
    "problem": "0≤x≤3에서 함수 f(x)=x²−4x+1의 최댓값과 최솟값을 구하시오.",
    "prerequisite": {
      "prompt": "‘이차함수의 축’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "y=(x−h)²+k의 그래프는 x=h를 기준으로 대칭이야. 축에서 같은 거리의 두 높이는 같아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "거리로 읽기",
        "explain": "구간이 정해져 있으면 꼭짓점을 쓸 수 있는지부터 확인해야 해. 축이 보이는 꼴로 고쳐 보자.",
        "question": "같은 함수를 나타내는 식은?",
        "choices": [
          "(x−2)²+1",
          "(x−2)²−3"
        ],
        "answer": "(x−2)²−3",
        "feedback": [
          "전개한 뒤 상수항이 원식과 같은지 봐.",
          "제곱에서 생긴 4를 보정했어."
        ],
        "boardAfter": [
          "f(x)=(x−2)²−3"
        ],
        "figureBefore": "구간 양 끝 0과 3만 수직선에 둔다."
      },
      {
        "label": "축의 위치",
        "explain": "제곱 안을 0으로 만드는 x가 구간에 있는지 보자. 그때가 가장 낮아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "0≤2≤3 → f(2)=−3이 최솟값"
        ]
      },
      {
        "label": "어느 끝인가",
        "explain": "높이는 축에서 멀어질수록 커져. 양 끝이 축에서 얼마나 떨어져 있는지 재어 봐.",
        "question": "가장 높은 점의 x좌표는?",
        "choices": [
          "0",
          "3",
          "2"
        ],
        "answer": "0",
        "feedback": [
          "왼쪽 끝의 가로 거리가 더 길어.",
          "x 자체의 크기와 축까지의 거리는 달라.",
          "축에서는 제곱항이 가장 작아져."
        ],
        "boardAfter": [
          "축까지 거리 2와 1 → x=0이 더 멀다."
        ]
      },
      {
        "label": "끝값 계산",
        "explain": "두 끝을 모두 원래 식에 넣어 거리로 고른 위치를 수치로 비교하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "f(0)=1, f(3)=9−12+1=−2"
        ]
      },
      {
        "label": "정리",
        "explain": "최대와 최소 순서로 쓰고 그 값이 나오는 위치를 함께 읽어 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "최대 1 (x=0), 최소 −3 (x=2)"
        ],
        "figureAfter": "0≤x≤3에서만 y=(x−2)²−3을 그리고 (0,1),(2,−3),(3,−2) 표시.",
        "figureAfterAsset": "figures/E2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "제곱항 자체의 범위를 구해 보자. 중간에 더 큰 값이나 작은 값이 없다는 검산이 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "−2≤x−2≤1 → 0≤(x−2)²≤4 → −3≤f(x)≤1"
        ]
      }
    ],
    "variant": {
      "problem": "실수 a에 대하여 0≤x≤2에서 g(x)=x²−2ax+3의 최솟값을 a의 범위에 따라 구하시오.",
      "reason": "이번에는 축이 움직여. 구간에서 축에 가장 가까운 점을 찾아야 해.",
      "solution": [
        "g(x)=(x−a)²+3−a²이므로 최솟값을 만드는 x는 a<0이면 x=0, 0≤a≤2이면 x=a, a>2이면 x=2야.",
        "각 위치를 원래 식에 넣어 세 값을 얻어.",
        "답 · a<0은 3, 0≤a≤2는 3−a², a>2는 7−4a",
        "검산 · a=0에서 양쪽 식은 3, a=2에서는 −1로 이어져."
      ]
    },
    "check": "−2≤x−2≤1 → 0≤(x−2)²≤4 → −3≤f(x)≤1",
    "status": "review_candidate"
  },
  {
    "code": "E2_2",
    "source_approved_code": "E2_2",
    "stageIds": [
      "고1-방정식-04/compute3"
    ],
    "title": "오른쪽 끝이 움직이는 구간에서 이차함수의 최댓값·최솟값 — 꼭짓점과 끝값 비교의 경계 나누기",
    "difficulty": "심화 하단",
    "displayTitle": "오른쪽 끝이 변하는 구간",
    "problem": "실수 a>0에 대하여 0≤x≤a에서 f(x)=x²−4x+3의 최댓값과 최솟값을 a의 범위에 따라 구하시오.",
    "prerequisite": {
      "prompt": "‘구간의 끝값’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "구간 양 끝의 높이와 꼭짓점 높이를 따로 살펴. 실제로 구간 안에 있는 점만 후보야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "기준점",
        "explain": "오른쪽 끝만 움직이니까 축이 어디에 고정되어 있는지부터 알면 비교가 짧아져.",
        "question": "축은 어느 직선일까?",
        "choices": [
          "x=−2",
          "x=2",
          "x=4"
        ],
        "answer": "x=2",
        "feedback": [
          "괄호를 전개해 일차항을 확인해.",
          "괄호가 0이 되는 곳이야.",
          "일차항의 계수를 절반으로 나누는 과정을 봐."
        ],
        "boardAfter": [
          "f(x)=(x−2)²−1, f(0)=3"
        ],
        "figureBefore": "수직선에 0과 가변 끝 a만 표시하고 비례 눈금을 생략한다."
      },
      {
        "label": "최소의 위치",
        "explain": "오른쪽 끝이 축에 도달하기 전엔 계속 내려가. 한 번 축을 포함하면 구간이 늘어도 최저점은 남아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "최소는 0<a<2에서 f(a), a≥2에서 −1"
        ]
      },
      {
        "label": "최대 후보",
        "explain": "더 먼 끝을 찾으려면 두 끝의 높이가 같은 순간이 중요해. 높이의 차를 인수분해해 봐.",
        "question": "끝값의 차를 나타내는 식은?",
        "choices": [
          "a(a−2)",
          "a(a−4)",
          "a(a−4)+3"
        ],
        "answer": "a(a−4)",
        "feedback": [
          "축의 좌표와 일차항의 계수를 구별해.",
          "두 식에 공통인 상수항이 없어졌어.",
          "왼쪽 끝의 높이도 뺐는지 봐."
        ],
        "boardAfter": [
          "f(a)−f(0)=a²−4a=a(a−4)"
        ]
      },
      {
        "label": "같은 높이",
        "explain": "a가 양수라 첫 인수는 부호가 변하지 않아. 남은 인수가 0일 때 양쪽이 같은 높이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a=4에서 f(0)=f(4)=3, 양 끝 모두 최대"
        ]
      },
      {
        "label": "최대의 전환",
        "explain": "오른쪽 값에서 왼쪽 값을 뺐다는 순서를 기억하자. 차가 양수일 때만 오른쪽 끝이 왼쪽 끝보다 높아.",
        "question": "오른쪽 끝에서만 최대가 되는 조건은?",
        "choices": [
          "a>4",
          "a>2",
          "a≥4"
        ],
        "answer": "a>4",
        "feedback": [
          "동점이 되는 경계를 제외했어.",
          "축을 지난 직후에 곧바로 왼쪽 높이를 넘을까?",
          "경계에서 왼쪽도 같은 값인지 살펴봐."
        ],
        "boardAfter": [
          "최대는 0<a≤4에서 3, a>4에서 f(a)=a²−4a+3"
        ],
        "figureAfter": "예시 a=5에서 0≤x≤5의 y=(x−2)²−1. (0,3),(2,−1),(4,3),(5,8) 표시.",
        "figureAfterAsset": "figures/E2_2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "두 경계와 그 사이, 바깥의 실제 구간으로 각각 시험해 봐. 순서쌍은 최대, 최소 순이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "a=1,2,3,4,5 순서로 (3,0), (3,−1), (3,−1), (3,−1), (8,−1)"
        ]
      }
    ],
    "variant": {
      "problem": "f(x)=x²−4x+3을 a≤x≤a+2에서 본다. 최댓값과 최솟값의 차가 4가 되는 실수 a를 모두 구하시오.",
      "reason": "양 끝이 같이 움직여. 축이 안에 있는 경우와 두 끝이 축의 한쪽에 있는 경우를 나누자.",
      "solution": [
        "0≤a≤2이면 최소는 −1이고 차는 (2−a)²과 a² 중 큰 값이야. 4가 되려면 a=0 또는 2야.",
        "a<0 또는 a>2이면 단조 구간이므로 차는 |f(a+2)−f(a)|=|4a−4|>4야.",
        "답 · a=0 또는 a=2",
        "검산 · 두 구간 [0,2], [2,4]에서 최댓값 3, 최솟값 −1이야."
      ]
    },
    "check": "a=1,2,3,4,5 순서로 (3,0), (3,−1), (3,−1), (3,−1), (8,−1)",
    "status": "review_candidate"
  },
  {
    "code": "E3",
    "source_approved_code": "E3",
    "stageIds": [
      "고1-방정식-04/compute2"
    ],
    "title": "이차함수와 직선의 위치 관계·판별식",
    "difficulty": "응용",
    "displayTitle": "직선과 포물선",
    "problem": "포물선 y=x²−2x+3과 직선 y=2x+k가 ⑴ 접할 때, ⑵ 서로 다른 두 점에서 만날 때의 실수 k 조건을 각각 구하시오.",
    "prerequisite": {
      "prompt": "‘실근과 교점’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "교점의 좌표는 두 식을 동시에 만족해. 연립해서 얻은 이차방정식에는 판별식을 쓸 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "교점의 조건",
        "explain": "같은 가로 위치에서 두 그래프의 높이가 맞아야 해. 두 식에서 y를 없애자.",
        "question": "교점의 가로 좌표를 찾는 등식은?",
        "choices": [
          "x²−2x+3=0",
          "x²−2x+3=2x+k"
        ],
        "answer": "x²−2x+3=2x+k",
        "feedback": [
          "포물선과 어느 직선의 교점을 찾게 될지 봐.",
          "그 점이 두 식을 동시에 만족해."
        ],
        "boardAfter": [
          "x²−2x+3=2x+k"
        ],
        "figureBefore": "두 식만 표시하고 절편 k는 미정으로 둔다."
      },
      {
        "label": "하나의 식",
        "explain": "직선의 두 항을 모두 왼쪽으로 옮겨. 일차항과 상수항을 따로 모으자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "x²−4x+3−k=0"
        ]
      },
      {
        "label": "판별식",
        "explain": "각 실근마다 직선의 높이는 하나야. 실근 수를 세면 교점 수도 알 수 있어.",
        "question": "판별식의 4분의 1은?",
        "choices": [
          "13+k",
          "1−k",
          "1+k"
        ],
        "answer": "1+k",
        "feedback": [
          "일차항 계수를 반으로 줄였는지 봐.",
          "괄호 앞의 음수가 k에도 작용해.",
          "상수항 전체를 빼야 해."
        ],
        "boardAfter": [
          "D/4=(−2)²−(3−k)=1+k"
        ]
      },
      {
        "label": "접할 때",
        "explain": "접하면 두 실근이 한 점으로 겹쳐. 경계값에서 식이 완전제곱인지도 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "1+k=0 → k=−1, (x−2)²=0"
        ]
      },
      {
        "label": "두 교점",
        "explain": "겹친 한 점을 빼려면 경계를 포함하지 않아. 남은 쪽의 부호를 읽어 봐.",
        "question": "두 점에서 만날 조건은?",
        "choices": [
          "k<−1",
          "k>−1",
          "k≥−1"
        ],
        "answer": "k>−1",
        "feedback": [
          "판별식의 부호와 실근 수를 다시 대응해 봐.",
          "판별식이 양수라 서로 다른 두 근이 있어.",
          "접하는 한 점도 포함했는지 보자."
        ],
        "boardAfter": [
          "서로 다른 두 점은 k>−1, 만나지 않으면 k<−1"
        ],
        "figureAfter": "k=−1의 예시에서 포물선과 직선 y=2x−1, 접점 (2,3).",
        "figureAfterAsset": "figures/E3_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "높이 차를 제곱 꼴로 바꾸면 두 갈래와 접점의 좌표가 함께 확인돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(x−2)²=1+k. k=−1이면 x=2, 두 식 모두 y=3"
        ]
      }
    ],
    "variant": {
      "problem": "직선 y=mx+1이 포물선 y=x²+2에 접할 때 실수 m과 접점을 모두 구하시오.",
      "reason": "절편 대신 기울기가 바뀌어 판별식이 m의 이차식이 돼.",
      "solution": [
        "x²−mx+1=0에서 m²−4=0이야. 두 부호를 모두 살려.",
        "중근 x=m/2를 직선의 식에 넣으면 두 높이 모두 3이야.",
        "답 · m=2일 때 (1,3), m=−2일 때 (−1,3)",
        "검산 · 두 경우의 높이 차는 각각 (x−1)², (x+1)²으로 한 곳에서만 0이야."
      ]
    },
    "check": "(x−2)²=1+k. k=−1이면 x=2, 두 식 모두 y=3",
    "status": "review_candidate"
  },
  {
    "code": "F1",
    "source_approved_code": "F1",
    "stageIds": [
      "고1-경우-01/compute"
    ],
    "title": "합의 법칙과 곱의 법칙",
    "difficulty": "기본",
    "displayTitle": "옷을 고르는 두 방법",
    "problem": "서로 다른 상의 3벌과 서로 다른 하의 4벌이 있다. ⑴ 전체에서 옷 한 벌만 고르는 방법과 ⑵ 상의 한 벌과 하의 한 벌을 짝지어 입는 방법은 각각 몇 가지인가? 모든 짝이 가능하다.",
    "prerequisite": {
      "prompt": "‘경우의 수’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "한 가지 결과를 빠짐없이 한 번씩만 세는 것이 기본이야. 작은 목록으로 먼저 적어 봐.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "결과 한 개",
        "explain": "어떤 옷을 골랐을 때 선택이 끝나는지 생각해 봐. 한 결과를 적는 방법부터 다르거든.",
        "question": "⑴에서 상의 한 벌을 고른 다음에는 어떻게 할까?",
        "choices": [
          "하의도 하나 고른다",
          "그대로 선택을 마친다"
        ],
        "answer": "그대로 선택을 마친다",
        "feedback": [
          "결과에 옷이 몇 개 남는지 세어 봐.",
          "한 벌만 고르라는 조건을 채웠어."
        ],
        "boardAfter": [
          "⑴의 한 결과는 상의 하나 또는 하의 하나"
        ],
        "figureBefore": "상의 3개와 하의 4개를 별도 목록에 둔다. 연결선은 없다."
      },
      {
        "label": "겹침 확인",
        "explain": "상의 목록과 하의 목록에 같은 옷은 없어. 두 목록을 합쳐도 한 옷이 두 번 세어지지 않아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "⑴ 3+4=7가지"
        ]
      },
      {
        "label": "짝의 구조",
        "explain": "⑵에서는 상의를 고른 뒤에도 짝이 끝나지 않아. 특정 상의 하나에 붙일 수 있는 하의를 살펴봐.",
        "question": "첫 상의에 연결할 수 있는 하의는 몇 가지일까?",
        "choices": [
          "4가지",
          "3가지"
        ],
        "answer": "4가지",
        "feedback": [
          "금지된 짝이 없어서 하의 네 벌을 모두 연결할 수 있어.",
          "먼저 고른 옷이 하의 목록에서도 빠질까?"
        ],
        "boardAfter": [
          "상의 한 벌마다 하의 4가지"
        ]
      },
      {
        "label": "가지 더하기",
        "explain": "세 상의 각각에 같은 수의 선택이 붙어. 같은 수를 여러 번 더할 때 곱으로 줄일 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "⑵ 4+4+4=3×4=12가지"
        ],
        "figureAfter": "세 행에 각각 하의 네 칸을 채운다."
      },
      {
        "label": "계산 비교",
        "explain": "결과가 한 벌인지 한 쌍인지 말로 구별한 다음 계산과 연결해 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "배타적 선택은 합, 일정한 후속 선택은 곱"
        ]
      },
      {
        "label": "검산과 마무리",
        "explain": "하의부터 골라도 모든 짝을 한 번씩 만들 수 있어. 한 벌만 고르는 경우도 순서를 바꿔 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "한 벌 4+3=7, 한 쌍 4×3=12"
        ]
      }
    ],
    "variant": {
      "problem": "상의 A,B,C와 하의 1,2,3,4를 한 벌씩 짝짓는다. A는 1과 2, B는 4와 짝지을 수 없고 다른 제한은 없다. 가능한 짝은 몇 가지인가?",
      "reason": "상의마다 뒤에 오는 선택 수가 달라. 종류별로 나눠 세자.",
      "solution": [
        "A에는 3,4가 가능하고 B에는 1,2,3이 가능해.",
        "C에는 네 하의가 모두 가능하므로 2+3+4야.",
        "답 · 9가지",
        "검산 · 전체 12쌍에서 금지된 서로 다른 3쌍을 빼도 9야."
      ]
    },
    "check": "한 벌 4+3=7, 한 쌍 4×3=12",
    "status": "review_candidate"
  },
  {
    "code": "F2",
    "source_approved_code": "F2",
    "stageIds": [
      "고1-경우-02/compute",
      "고1-경우-02/compute2",
      "고1-경우-02/compute3"
    ],
    "title": "순열의 기본",
    "difficulty": "기본",
    "displayTitle": "세 자리의 배치",
    "problem": "서로 다른 5명 중 3명을 뽑아 1번, 2번, 3번 자리에 한 명씩 일렬로 세우는 경우의 수를 구하시오.",
    "prerequisite": {
      "prompt": "‘자리 배정’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "한 사람에게 자리를 정해 주면 그 사람을 또 배정할 수 없어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "결과의 구별",
        "explain": "사람의 명단이 같더라도 사진 속 위치가 달라지는지 보자.",
        "question": "세 명 중 두 명이 자리를 맞바꾸면 어떻게 셀까?",
        "choices": [
          "다른 결과로 센다",
          "같은 결과로 센다"
        ],
        "answer": "다른 결과로 센다",
        "feedback": [
          "번호별 사람이 달라졌어.",
          "명단만 제출하는 상황인지 확인해."
        ],
        "boardAfter": [
          "자리 번호가 달라지면 다른 배열"
        ],
        "figureBefore": "1,2,3번 빈 자리만 제시한다."
      },
      {
        "label": "첫 자리",
        "explain": "어느 누구도 아직 서 있지 않아. 첫 자리에는 다섯 명이 모두 올 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "1번 자리 5가지"
        ]
      },
      {
        "label": "한 명 사용",
        "explain": "이미 첫 자리에 선 사람은 또 설 수 없어. 누가 먼저 섰든 남는 수는 같아.",
        "question": "둘째 자리에 설 후보는 몇 명일까?",
        "choices": [
          "5명",
          "4명",
          "3명"
        ],
        "answer": "4명",
        "feedback": [
          "같은 사람이 두 자리에 동시에 서게 되는 경우를 살펴봐.",
          "앞에서 한 명만 사용했어.",
          "아직 정하지 않은 자리를 미리 빼지 않았니?"
        ],
        "boardAfter": [
          "2번 자리 5−1=4가지"
        ]
      },
      {
        "label": "마지막 자리",
        "explain": "서로 다른 두 사람이 자리를 차지했어. 남은 사람 가운데 한 명을 정하면 끝이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "3번 자리 5−2=3가지"
        ]
      },
      {
        "label": "전체 배열",
        "explain": "각 자리 선택이 이어져 하나의 줄을 만들어. 이미 순서까지 반영했어.",
        "question": "만들 수 있는 줄은 몇 가지일까?",
        "choices": [
          "10가지",
          "125가지",
          "60가지"
        ],
        "answer": "60가지",
        "feedback": [
          "자리바꿈까지 한 결과로 묶지 않았는지 봐.",
          "세 자리에서 같은 사람을 다시 골라도 될까?",
          "앞에서 선택할 때마다 남는 후보 수를 곱했어."
        ],
        "boardAfter": [
          "5×4×3=60가지"
        ],
        "figureAfter": "각 자리의 후보 수 5,4,3."
      },
      {
        "label": "검산과 마무리",
        "explain": "세 명을 먼저 정하는 방법으로 검산하자. 빠지는 두 사람을 고른 뒤 나머지를 세워도 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "빠질 두 명 5×4÷2=10, 각 명단 3!=6 → 60"
        ]
      }
    ],
    "variant": {
      "problem": "숫자 0,1,2,3,4 중 서로 다른 세 개를 한 번씩 사용해 세 자리 짝수를 몇 개 만들 수 있는가?",
      "reason": "이번에는 자리마다 자격이 달라. 0이 들어갈 수 있는 끝자리부터 나누자.",
      "solution": [
        "일의 자리가 0이면 백의 자리 4가지, 십의 자리 3가지야.",
        "일의 자리가 2 또는 4이면 백의 자리에 0과 사용한 숫자를 못 써. 2×3×3가지를 더해.",
        "답 · 30개",
        "검산 · 끝자리가 짝수인 배열 3×4×3에서 맨 앞이 0인 배열 2×3을 빼도 30이야."
      ]
    },
    "check": "빠질 두 명 5×4÷2=10, 각 명단 3!=6 → 60",
    "status": "review_candidate"
  },
  {
    "code": "F3",
    "source_approved_code": "F3",
    "stageIds": [
      "고1-경우-03/compute"
    ],
    "title": "조합의 기본",
    "difficulty": "기본",
    "displayTitle": "대표와 임원",
    "problem": "서로 다른 6명 중 ⑴ 역할이 같은 대표 2명을 뽑는 방법과 ⑵ 회장 1명과 부회장 1명을 뽑는 방법은 각각 몇 가지인가? 한 사람이 두 역할을 겸하지 않는다.",
    "prerequisite": {
      "prompt": "‘뽑기와 순서’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "같은 두 사람도 누가 무엇을 맡느냐에 따라 결과가 달라질 수 있어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "역할의 효과",
        "explain": "A와 B가 뽑혔다고 해 보자. 두 사람의 이름을 적는 순서를 바꿔도 최종 명단이 같은 상황을 찾아봐.",
        "question": "두 이름을 바꿔도 같은 결과인 것은?",
        "choices": [
          "둘 다",
          "⑴만",
          "⑵만"
        ],
        "answer": "⑴만",
        "feedback": [
          "두 사람의 이름 옆에 역할을 적어 비교해 봐.",
          "대표 두 명에게는 별도 직책이 없어.",
          "회장과 부회장의 업무가 바뀌어도 같을까?"
        ],
        "boardAfter": [
          "⑴은 명단, ⑵는 역할별 배정"
        ],
        "figureBefore": "대표와 임원 선출 조건을 두 줄로 제시한다."
      },
      {
        "label": "구별하는 쪽",
        "explain": "역할이 다른 쪽부터 세자. 회장을 정하면 그 사람을 빼고 부회장을 정해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "⑵ 6×5=30가지"
        ]
      },
      {
        "label": "중복 단위",
        "explain": "같은 대표 명단 {A,B}를 회장과 부회장처럼 나눠 세면 같은 명단이 반복돼.",
        "question": "역할을 지우면 위의 30을 얼마로 나눠야 할까?",
        "choices": [
          "2",
          "6"
        ],
        "answer": "2",
        "feedback": [
          "한 쌍마다 두 방향이 있어.",
          "전체 후보 수와 한 명단의 중복 횟수는 달라."
        ],
        "boardAfter": [
          "한 명단당 AB, BA 두 기록"
        ]
      },
      {
        "label": "대표 명단",
        "explain": "각 명단이 같은 횟수로 중복되므로 전체에서 한 번에 중복을 걷어내자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "⑴ 30÷2=15가지"
        ]
      },
      {
        "label": "답 순서",
        "explain": "계산은 회장부터 했지만 문제에서는 대표를 먼저 물었어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "대표 15가지, 회장·부회장 30가지"
        ],
        "figureAfter": "대표 한 쌍 AB에 회장·부회장 두 배정 AB,BA를 잇는다."
      },
      {
        "label": "검산과 마무리",
        "explain": "여섯 명에게 번호를 붙이고 작은 번호부터 짝을 만들면 중복 없이 셀 수 있어.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "대표 5+4+3+2+1=15, 각 쌍에서 회장 선택 2가지"
        ]
      }
    ],
    "variant": {
      "problem": "서로 다른 6명 중 회장 1명과 역할이 같은 위원 2명을 겸임 없이 뽑는다. A가 반드시 셋 중 한 명일 때 방법 수를 구하시오.",
      "reason": "모든 자리가 같지도 다르지도 않아. A가 맡는 역할부터 나누자.",
      "solution": [
        "A가 회장이면 나머지 다섯 중 위원 둘을 뽑아 5×4÷2=10가지야.",
        "A가 위원이면 회장 5가지, 나머지 위원 4가지여서 20가지야.",
        "답 · 30가지",
        "검산 · A 외의 두 사람을 먼저 고르는 10가지마다 회장을 세 명 중에서 정하면 30이야."
      ]
    },
    "check": "대표 5+4+3+2+1=15, 각 쌍에서 회장 선택 2가지",
    "status": "review_candidate"
  },
  {
    "code": "F4",
    "source_approved_code": "F4",
    "stageIds": [
      "고1-경우-02/compute"
    ],
    "title": "이웃하는 · 이웃하지 않는 순열",
    "difficulty": "응용",
    "displayTitle": "두 사람의 위치",
    "problem": "A와 B를 포함한 서로 다른 6명을 일렬로 세운다. ⑴ A와 B가 이웃하는 경우와 ⑵ 이웃하지 않는 경우의 수를 각각 구하시오.",
    "prerequisite": {
      "prompt": "‘팩토리얼’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "서로 다른 n명을 한 줄로 세우는 방법은 n부터 1까지 곱한 n!가지야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "붙이는 단위",
        "explain": "나란히 서야 하는 사람을 임시로 하나의 묶음으로 보면 줄이 짧아져.",
        "question": "묶음 내부의 순서를 정하기 전 배열할 대상은 몇 개일까?",
        "choices": [
          "6개",
          "5개",
          "4개"
        ],
        "answer": "5개",
        "feedback": [
          "묶음이 둘로 나뉘어 떨어질 가능성이 남지 않았는지 봐.",
          "두 자리가 한 단위로 바뀌었어.",
          "묶음 자체도 놓을 자리를 정했니?"
        ],
        "boardAfter": [
          "묶음 1개와 나머지 4명"
        ],
        "figureBefore": "여섯 자리 모두 비워 둔다. 묶음은 미리 주지 않는다."
      },
      {
        "label": "묶음 배치",
        "explain": "다섯 대상을 배열하는 동안에는 묶음을 한 덩어리로만 다뤄.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "바깥 배열 5!=120"
        ]
      },
      {
        "label": "묶음 풀기",
        "explain": "같은 위치에 묶음이 와도 안쪽에서 두 사람의 순서가 달라질 수 있어.",
        "question": "각 바깥 배열에서 내부 배치는 몇 가지일까?",
        "choices": [
          "2가지",
          "1가지"
        ],
        "answer": "2가지",
        "feedback": [
          "AB와 BA를 따로 세야 해.",
          "두 사람의 좌우가 바뀐 줄을 하나로 센 건 아닐까?"
        ],
        "boardAfter": [
          "⑴ 5!×2!=240가지"
        ]
      },
      {
        "label": "나머지 사건",
        "explain": "모든 줄은 두 사람이 붙거나 떨어지거나 둘 중 하나야. 두 경우가 겹치지 않아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "전체 6!=720"
        ]
      },
      {
        "label": "빼서 세기",
        "explain": "둘을 떨어뜨려 세는 대신 붙은 줄을 전체에서 걷어내자.",
        "question": "이웃하지 않는 경우의 수는?",
        "choices": [
          "600가지",
          "480가지",
          "240가지"
        ],
        "answer": "480가지",
        "feedback": [
          "제외한 묶음의 내부 순서를 모두 반영했니?",
          "전체를 두 부분으로 나눴어.",
          "두 경우가 똑같이 많아야 할 이유가 있는지 보자."
        ],
        "boardAfter": [
          "⑵ 720−240=480가지"
        ]
      },
      {
        "label": "검산과 마무리",
        "explain": "나머지 네 명을 세우면 양 끝을 포함해 빈틈이 다섯 곳이야. A와 B를 다른 틈에 넣어 검산하자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "4!×5×4=480, 240+480=720"
        ],
        "figureAfter": "나머지 네 명 앞뒤와 사이 다섯 틈에서 서로 다른 두 곳을 표시한다."
      }
    ],
    "variant": {
      "problem": "서로 다른 6명 A,B,C,D,E,F를 일렬로 세운다. A,B,C 중 어느 두 사람도 이웃하지 않는 배열은 몇 가지인가?",
      "reason": "세 사람이 전부 붙은 줄만 빼면 둘만 붙은 줄도 남아. 이번에는 빈틈으로 직접 세자.",
      "solution": [
        "D,E,F를 세우는 3!가지마다 양 끝을 포함해 네 틈이 생겨.",
        "A,B,C가 서로 다른 틈을 차례로 골라 4×3×2가지야.",
        "답 · 144가지",
        "검산 · 사용하지 않을 틈 4가지와 두 집단의 배열 3!×3!을 곱해도 144야."
      ]
    },
    "check": "4!×5×4=480, 240+480=720",
    "status": "review_candidate"
  },
  {
    "code": "G1",
    "source_approved_code": "G1",
    "stageIds": [
      "고1-행렬-01/compute",
      "고1-행렬-01/compute2"
    ],
    "title": "행렬 연산 — 덧셈·실수배·상등",
    "difficulty": "기본",
    "displayTitle": "두 행렬의 계산",
    "problem": "행렬 A=[2, −1; 0, 3], B=[1, 4; −2, 1]에 대하여 2A−3B를 구하시오. 대괄호 안에서 세미콜론은 행을 구분한다.",
    "prerequisite": {
      "prompt": "‘행과 열’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "가로줄이 행, 세로줄이 열이야. (i,j)는 위에서 i번째, 왼쪽에서 j번째 칸이야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "연산 구별",
        "explain": "먼저 크기를 보자. 두 행렬이 모두 2행 2열이고 앞에 붙은 수는 실수야.",
        "question": "한 칸을 채우려면 어떤 성분을 묶을까?",
        "choices": [
          "A의 한 행과 B의 한 열",
          "두 행렬에서 같은 위치의 성분"
        ],
        "answer": "두 행렬에서 같은 위치의 성분",
        "feedback": [
          "두 행렬을 서로 곱하라는 식인지 확인해.",
          "실수배와 뺄셈은 자리별로 처리해."
        ],
        "boardAfter": [
          "(i,j) 성분은 2aᵢⱼ−3bᵢⱼ"
        ],
        "figureBefore": "주어진 두 행렬을 2×2 표로 분리한다."
      },
      {
        "label": "실수배",
        "explain": "모든 칸에 앞의 수를 곱해. 여기서는 각각 2배와 3배를 만든 다음 뺄 거야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "2A=[4, −2; 0, 6], 3B=[3, 12; −6, 3]"
        ]
      },
      {
        "label": "첫 행",
        "explain": "오른쪽 위는 첫 수가 이미 음수야. 그 자리에서 양수를 더 빼면 어떻게 될까?",
        "question": "결과의 (1,2) 성분은?",
        "choices": [
          "14",
          "10",
          "−14"
        ],
        "answer": "−14",
        "feedback": [
          "앞에서 뒤를 빼는 순서를 확인해.",
          "두 행렬 사이의 연산 기호를 읽어 봐.",
          "음수에서 양수를 빼 크기가 더 작아져."
        ],
        "boardAfter": [
          "첫 행 (4−3, −2−12)=(1, −14)"
        ]
      },
      {
        "label": "둘째 행",
        "explain": "왼쪽 아래에는 음수를 빼는 계산이 있어. 바깥의 뺄셈과 성분의 부호가 함께 보이도록 괄호로 묶자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "둘째 행은 (0−(−6), 6−3)"
        ]
      },
      {
        "label": "행렬 완성",
        "explain": "계산한 값을 각 행의 원래 자리에 적자.",
        "question": "왼쪽 아래 (2,1) 성분은?",
        "choices": [
          "−6",
          "6"
        ],
        "answer": "6",
        "feedback": [
          "괄호를 없앨 때 바깥 부호를 살펴봐.",
          "음수를 뺀 만큼 값이 커져."
        ],
        "boardAfter": [
          "2A−3B=[1, −14; 6, 3]"
        ],
        "figureAfter": "결과 첫 행 1,−14와 둘째 행 6,3."
      },
      {
        "label": "검산과 마무리",
        "explain": "결과를 M이라 두고 뺐던 행렬을 다시 더해. 네 칸이 전부 일치해야 해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "M+3B=[4, −2; 0, 6]=2A"
        ]
      }
    ],
    "variant": {
      "problem": "실수 x,y에 대하여 A=[x, 1; y, 2], B=[1, y; 0, x]이다. 2A−B=[5, 4; −4, 1]이 성립하는지 판정하고 성립하면 x,y를 구하시오. 세미콜론은 행을 구분한다.",
      "reason": "각 문자가 두 번 나와. 두 칸으로 후보를 구한 뒤 다른 두 칸에서 모순이 없는지 확인해.",
      "solution": [
        "첫 행을 비교하면 2x−1=5와 2−y=4를 얻어. 따라서 x=3, y=−2야.",
        "둘째 행의 2y와 4−x가 각각 −4와 1이므로 두 조건도 맞아.",
        "답 · 성립한다. x=3, y=−2",
        "검산 · 2A=[6, 2; −4, 4]이고 B=[1, −2; 0, 3]을 빼면 네 성분이 모두 맞아."
      ]
    },
    "check": "M+3B=[4, −2; 0, 6]=2A",
    "status": "review_candidate"
  },
  {
    "code": "G2",
    "source_approved_code": "G2",
    "stageIds": [
      "고1-행렬-02/compute5"
    ],
    "title": "행렬 곱셈·거듭제곱 패턴",
    "difficulty": "응용",
    "displayTitle": "행렬의 거듭제곱",
    "problem": "A=[1, 3; 0, 1]일 때 A², A³, A⁸을 구하시오. 세미콜론은 행을 구분한다.",
    "prerequisite": {
      "prompt": "‘행렬의 곱’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "결과의 (i,j)는 왼쪽 i행과 오른쪽 j열을 순서대로 곱해 더한 수야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "곱의 자리",
        "explain": "같은 행렬도 곱할 때는 행과 열을 짝지어. 오른쪽 위 성분의 행 번호와 열 번호를 읽자.",
        "question": "오른쪽 위를 구하는 계산은?",
        "choices": [
          "3×3",
          "1×1+3×0",
          "1×3+3×1"
        ],
        "answer": "1×3+3×1",
        "feedback": [
          "성분마다 따로 제곱하는 연산인지 보자.",
          "오른쪽에서 어느 열을 골랐는지 확인해.",
          "왼쪽 첫 행과 오른쪽 둘째 열을 맞췄어."
        ],
        "boardAfter": [
          "(A²)의 (1,2) 성분은 1×3+3×1=6"
        ],
        "figureBefore": "A만 표시하고 거듭제곱 결과는 비운다."
      },
      {
        "label": "나머지 세 칸",
        "explain": "왼쪽 아래는 0이 유지돼. 대각선의 각 칸은 1과 0의 합이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "A²=[1, 6; 0, 1]"
        ]
      },
      {
        "label": "한 번 더",
        "explain": "A²의 첫 행을 A의 둘째 열과 곱해 보자. 나머지 세 칸은 같은 계산이야.",
        "question": "A³의 오른쪽 위 성분은?",
        "choices": [
          "9",
          "18",
          "12"
        ],
        "answer": "9",
        "feedback": [
          "1×3+6×1이야.",
          "두 수만 곱하고 멈추지 않았니?",
          "오른쪽에 곱한 것이 A인지 A²인지 보자."
        ],
        "boardAfter": [
          "A³=[1, 9; 0, 1]"
        ]
      },
      {
        "label": "규칙의 이유",
        "explain": "오른쪽 위를 임의의 실수 t로 놓아도 다른 세 칸이 그대로인지 네 칸을 계산해 봐.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "[1, t; 0, 1]A=[1, t+3; 0, 1]"
        ]
      },
      {
        "label": "여덟 번째",
        "explain": "A에서 출발해 A⁸까지 가는 동안 추가로 곱하는 횟수를 세어 봐.",
        "question": "A⁸의 오른쪽 위 성분은 얼마일까?",
        "choices": [
          "24",
          "27",
          "21"
        ],
        "answer": "24",
        "feedback": [
          "처음 한 번까지 합쳐 3이 여덟 개야.",
          "A에서 시작해 몇 번 더 곱했는지 봐.",
          "처음 행렬에 이미 들어 있는 수를 확인해."
        ],
        "boardAfter": [
          "3+7×3=24 → A⁸=[1, 24; 0, 1]"
        ],
        "figureAfter": "A²,A³,A⁸의 우상단 6,9,24를 강조한다."
      },
      {
        "label": "검산과 마무리",
        "explain": "지수를 절반으로 나눈 두 행렬을 곱해도 같은지 보자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "A⁴=(A²)²=[1, 12; 0, 1], A⁴A⁴의 오른쪽 위는 12+12=24"
        ]
      }
    ],
    "variant": {
      "problem": "B=[1, −1; 0, −1]일 때 B²⁰²⁷+B²⁰²⁸을 구하시오. 세미콜론은 행을 구분한다.",
      "reason": "오른쪽 아래 부호가 달라졌어. 일정하게 늘어난다고 가정하기 전에 제곱으로 주기를 살펴봐.",
      "solution": [
        "단위행렬을 E라 하면 B²=[1, 0; 0, 1]=E야. 오른쪽 위는 −1+1로 사라져.",
        "2027은 홀수이고 2028은 짝수라서 B+E를 계산해.",
        "답 · [2, −1; 0, 0]",
        "검산 · B(B+E)=E+B이고 결과 행렬에 B를 왼쪽에서 곱해도 그대로야."
      ]
    },
    "check": "A⁴=(A²)²=[1, 12; 0, 1], A⁴A⁴의 오른쪽 위는 12+12=24",
    "status": "review_candidate"
  },
  {
    "code": "G3",
    "source_approved_code": "G3",
    "stageIds": [
      "고1-행렬-02/compute6"
    ],
    "title": "행렬 조건·방정식 판정(반례)",
    "difficulty": "응용",
    "displayTitle": "행렬의 두 주장",
    "problem": "A=[1, 0; 0, 0], B=[0, 0; 1, 0]일 때 AB와 BA를 구하시오. 이를 이용해 실수 성분의 2×2 행렬에서 ⑴ AB=O이면 A=O 또는 B=O이다, ⑵ AB=BA이다가 각각 항상 참인지 판단하시오. O는 영행렬이고 세미콜론은 행을 구분한다.",
    "prerequisite": {
      "prompt": "‘영행렬과 반례’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "모든 성분이 0인 행렬을 O라고 해. 항상 참이라는 말은 어긋나는 예가 하나만 있어도 깨져.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "행 골라 보기",
        "explain": "A를 왼쪽에서 곱하면 그 첫 행 (1,0)이 오른쪽 행렬의 두 행을 어떤 비율로 섞을까?",
        "question": "AB의 첫 행은 B의 어느 행과 같을까?",
        "choices": [
          "둘째 행",
          "첫째 행"
        ],
        "answer": "첫째 행",
        "feedback": [
          "계수 1이 놓인 위치를 확인해 봐.",
          "첫째 행만 한 번 더해져."
        ],
        "boardAfter": [
          "AB의 첫 행=1×B의 첫 행+0×B의 둘째 행"
        ],
        "figureBefore": "A,B를 원래 순서로 제시하고 두 곱은 비운다."
      },
      {
        "label": "곱 완성",
        "explain": "B의 첫 행은 모두 0이야. A의 둘째 행도 0뿐이어서 곱의 둘째 행이 사라져.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "AB=[0, 0; 0, 0]=O"
        ]
      },
      {
        "label": "첫 주장",
        "explain": "반례가 되려면 가정은 맞고 결론이 틀려야 해. A와 B 각각에 남은 성분을 찾아봐.",
        "question": "두 행렬 자체에 대한 정확한 설명은?",
        "choices": [
          "둘 다 영행렬이 아니다",
          "둘 중 하나는 영행렬이다"
        ],
        "answer": "둘 다 영행렬이 아니다",
        "feedback": [
          "각각 1인 칸이 남아 있어.",
          "한 줄 전체가 0인 것과 모든 칸이 0인 것을 구별해."
        ],
        "boardAfter": [
          "A≠O, B≠O이지만 AB=O → ⑴ 거짓"
        ]
      },
      {
        "label": "순서 전환",
        "explain": "B를 왼쪽에 두면 첫 행은 사라져. 둘째 행 (1,0)은 A의 첫 행을 옮겨 와.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "BA=[0, 0; 1, 0]=B"
        ]
      },
      {
        "label": "둘째 주장",
        "explain": "두 행렬이 같으려면 모든 위치가 같아야 해. 다른 한 칸으로 충분해.",
        "question": "두 곱의 차이가 드러나는 자리는 어디일까?",
        "choices": [
          "둘째 행 첫째 열",
          "첫째 행 첫째 열",
          "첫째 행 둘째 열"
        ],
        "answer": "둘째 행 첫째 열",
        "feedback": [
          "바로 이 한 칸으로 교환법칙의 반례가 돼.",
          "두 곱의 첫 행을 나란히 놓아 봐.",
          "행 번호와 열 번호를 바꿔 읽지 않았니?"
        ],
        "boardAfter": [
          "(AB)의 (2,1)은 0, (BA)의 (2,1)은 1 → ⑵ 거짓"
        ],
        "figureAfter": "AB와 BA에서 (2,1)의 0과 1을 대비한다."
      },
      {
        "label": "검산과 마무리",
        "explain": "서로 다른 곱을 직접 한 칸씩 다시 계산해 보자. 이 예에서 다르다는 사실이 모든 쌍에서 다르다는 뜻은 아니야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "AB의 (2,1)=0×0+0×1=0, BA의 (2,1)=1×1+0×0=1"
        ]
      }
    ],
    "variant": {
      "problem": "A=[1, 0; 0, 0], X=[p, q; r, s]이고 p,q,r,s는 실수이다. AX=XA가 되기 위한 필요충분조건을 구하시오. 세미콜론은 행을 구분한다.",
      "reason": "한 반례를 찾던 문제에서 순서를 바꿔도 되는 행렬 전체를 찾는 문제로 바뀌었어.",
      "solution": [
        "AX=[p, q; 0, 0], XA=[p, 0; r, 0]이야.",
        "대응 성분을 비교하면 대각 밖의 두 칸에만 조건이 생겨.",
        "답 · q=r=0, p와 s는 임의의 실수",
        "검산 · 조건을 넣으면 두 곱 모두 [p, 0; 0, 0]이므로 충분해."
      ]
    },
    "check": "AB의 (2,1)=0×0+0×1=0, BA의 (2,1)=1×1+0×0=1",
    "status": "review_candidate"
  },
  {
    "code": "H2",
    "source_approved_code": "H2",
    "stageIds": [
      "고1-직선-04/compute"
    ],
    "title": "직선 방정식·평행수직",
    "difficulty": "응용",
    "displayTitle": "주어진 점을 지나는 직선",
    "problem": "직선 2x−3y+1=0에 수직이고 점 (1,3)을 지나는 직선의 방정식을 구하시오.",
    "prerequisite": {
      "prompt": "‘기울기’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "기울기는 가로 변화량이 0이 아닐 때 세로 변화량을 가로 변화량으로 나눈 값이야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "방향 읽기",
        "explain": "점만으로는 직선의 방향이 정해지지 않아. 기준 직선을 y에 대해 먼저 풀자.",
        "question": "기준 직선의 기울기는?",
        "choices": [
          "2/3",
          "3/2",
          "−2/3"
        ],
        "answer": "2/3",
        "feedback": [
          "x가 3 늘 때 y는 2 늘어.",
          "세로 변화량을 무엇으로 나누는지 봐.",
          "y항을 옮긴 뒤의 부호를 확인해."
        ],
        "boardAfter": [
          "3y=2x+1 → 기울기 2/3"
        ],
        "figureBefore": "직선 2x−3y+1=0과 점 (1,3)만 표시한다.",
        "figureBeforeAsset": "figures/H2_before.svg"
      },
      {
        "label": "수직 조건",
        "explain": "두 직선의 기울기가 모두 존재하고 수직이면 그 곱은 −1이야. 여기서는 기준 기울기가 0이 아니야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "(2/3)m=−1 → m=−3/2"
        ]
      },
      {
        "label": "점 이용",
        "explain": "직선 위의 다른 점 (x,y)까지 가는 가로·세로 변화량을 써 보자.",
        "question": "세로 변화량을 y−3으로 잡으면 가로 변화량은?",
        "choices": [
          "1−x",
          "x−1",
          "x−3"
        ],
        "answer": "x−1",
        "feedback": [
          "두 변화량의 출발점이 같은지 봐.",
          "같은 점에서 출발했어.",
          "주어진 점의 첫 좌표를 읽어 봐."
        ],
        "boardAfter": [
          "y−3=−(3/2)(x−1)"
        ]
      },
      {
        "label": "분모 없애기",
        "explain": "양변에 2를 곱하고 오른쪽 괄호 전체에 −3을 분배해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "2y−6=−3x+3"
        ]
      },
      {
        "label": "한쪽에 모으기",
        "explain": "x와 y의 계수를 양수로 쓰고 모든 항을 왼쪽으로 옮겨 봐.",
        "question": "3x+2y+c=0으로 쓸 때 c는?",
        "choices": [
          "9",
          "−3",
          "−9"
        ],
        "answer": "−9",
        "feedback": [
          "주어진 점을 넣어 좌변이 0인지 확인해.",
          "오른쪽의 상수항까지 옮겼는지 봐.",
          "두 상수가 같은 부호로 모여."
        ],
        "boardAfter": [
          "3x+2y−9=0"
        ],
        "figureAfter": "3x+2y−9=0을 추가하고 (1,3)을 통과하는지 확인한다.",
        "figureAfterAsset": "figures/H2_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "일반형 계수로 바로 검사해도 돼. 두 기울기의 곱이 −1이라는 식에서 분모를 없애면 계수 쌍의 곱을 더하는 방법이 나와.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "3×1+2×3−9=0, 2×3+(−3)×2=0"
        ]
      }
    ],
    "variant": {
      "problem": "점 (1,3)을 지나는 두 직선 중 ⑴ y=−2에 수직인 직선, ⑵ y=−2에 평행한 직선의 방정식을 각각 구하시오.",
      "reason": "기준이 수평선이라 기울기의 역수를 쓸 수 없어. 고정되는 좌표부터 읽어.",
      "solution": [
        "수직인 직선은 위아래로 움직여도 가로 좌표가 같아.",
        "평행한 직선은 좌우로 움직여도 세로 좌표가 같아.",
        "답 · 수직 x=1, 평행 y=3",
        "검산 · 두 식 모두 (1,3)을 지나며 x=1은 y=−2와 (1,−2)에서 직각으로 만나고 y=3은 만나지 않아."
      ]
    },
    "check": "3×1+2×3−9=0, 2×3+(−3)×2=0",
    "status": "review_candidate"
  },
  {
    "code": "H3",
    "source_approved_code": "H3",
    "stageIds": [
      "고1-직선-05/compute"
    ],
    "title": "점과 직선 거리",
    "difficulty": "응용",
    "displayTitle": "점에서 직선까지",
    "problem": "점 P(4,−1)에서 직선 3x−4y+2=0까지의 거리를 구하시오.",
    "prerequisite": {
      "prompt": "‘직각삼각형의 세 변’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "한 점과 직선 위의 여러 점을 이어 길이를 비교해 보자. 직각삼각형에서는 빗변이 가장 길어.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "거리의 뜻",
        "explain": "직선 위에서 점 P와 가장 가까운 곳을 H라 부르자. 다른 곳으로 가면 빗변을 걷는 셈이야.",
        "question": "최단 거리 PH와 주어진 직선은 어떤 관계일까?",
        "choices": [
          "평행하다",
          "수직이다"
        ],
        "answer": "수직이다",
        "feedback": [
          "두 점 중 H가 그 직선 위에 있다는 사실을 보자.",
          "직선 위의 다른 점까지 가면 직각삼각형의 빗변이 돼."
        ],
        "boardAfter": [
          "H는 P에서 직선에 내린 수선의 발"
        ],
        "figureBefore": "점 P(4,−1)과 직선 3x−4y+2=0만 표시한다.",
        "figureBeforeAsset": "figures/H3_before.svg"
      },
      {
        "label": "공식의 자리",
        "explain": "ax+by+c=0에서 대입한 크기를 계수의 길이로 나누면 같은 직선을 다른 배수로 써도 거리가 같아.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "d=|ax₀+by₀+c|/√(a²+b²)"
        ]
      },
      {
        "label": "점 대입",
        "explain": "세로 좌표도 음수야. y의 계수와 곱할 때 괄호로 묶어 봐.",
        "question": "분자의 값은 얼마일까?",
        "choices": [
          "18",
          "10",
          "16"
        ],
        "answer": "18",
        "feedback": [
          "두 음수의 곱과 상수항까지 반영했어.",
          "세로 좌표를 양수로 읽지 않았니?",
          "직선의 상수항도 대입식에 들어가는지 봐."
        ],
        "boardAfter": [
          "분자 |3×4−4×(−1)+2|=18"
        ]
      },
      {
        "label": "계수의 길이",
        "explain": "분모에는 방향을 정하는 두 계수만 들어가. 상수항은 직선을 평행이동할 뿐이야.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "분모 √(3²+(−4)²)=5"
        ]
      },
      {
        "label": "몫과 단위",
        "explain": "거리 공식을 완성하고 결과가 음수가 아닌지도 확인해.",
        "question": "점과 직선 사이의 거리는?",
        "choices": [
          "18/25",
          "18/5",
          "−18/5"
        ],
        "answer": "18/5",
        "feedback": [
          "계수 길이와 그 제곱을 구별해 봐.",
          "분자의 크기를 계수의 길이로 나눴어.",
          "거리에 부호가 남을 수 있을까?"
        ],
        "boardAfter": [
          "d=18/5"
        ]
      },
      {
        "label": "검산과 마무리",
        "explain": "P를 지나고 기울기가 −4/3인 수선 y+1=(−4/3)(x−4)과 원래 직선의 교점을 구하면 H(46/25,47/25)야. 직선 위인지와 길이를 확인해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "3×46−4×47+50=0, PH²=(54²+72²)/25²=324/25"
        ],
        "figureAfter": "H(46/25,47/25)에 수선을 내리고 PH를 표시한다.",
        "figureAfterAsset": "figures/H3_after.svg"
      }
    ],
    "variant": {
      "problem": "평행한 두 직선 3x−4y+2=0과 6x−8y−16=0 사이의 거리를 구하시오.",
      "reason": "두 직선의 상수항은 x,y의 계수를 먼저 맞춘 뒤 비교할 수 있어.",
      "solution": [
        "둘째 식을 2로 나누면 3x−4y−8=0이야.",
        "상수항 차의 절댓값 10을 계수 길이 5로 나눠.",
        "답 · 2",
        "검산 · 첫 직선의 점 (2,2)에서 둘째 직선까지 |6−8−8|/5=2야."
      ]
    },
    "check": "3×46−4×47+50=0, PH²=(54²+72²)/25²=324/25",
    "status": "review_candidate"
  },
  {
    "code": "H8",
    "source_approved_code": "H8",
    "stageIds": [
      "고1-직선-01/compute2"
    ],
    "title": "대칭이동·경로 최소",
    "difficulty": "심화 하단",
    "displayTitle": "축을 거치는 경로",
    "problem": "두 점 A(0,2), B(6,4)와 x축 위를 움직이는 점 P에 대하여 PA+PB의 최솟값과 그때의 P의 좌표를 구하시오.",
    "prerequisite": {
      "prompt": "‘선대칭’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "접는 선 위의 점에서 서로 대칭인 두 점까지 잰 거리는 같아.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "위치 확인",
        "explain": "A와 B가 축 위쪽에 함께 있어서 선분 AB를 그대로 따라가면 축을 거치지 못해. A를 축 너머로 옮겨 보자.",
        "question": "A를 x축에 대해 대칭한 좌표는?",
        "choices": [
          "(0,−2)",
          "(2,0)",
          "(0,2)"
        ],
        "answer": "(0,−2)",
        "feedback": [
          "가로 위치는 같고 높이의 부호만 바뀌어.",
          "두 좌표를 교환하는 대칭의 기준선을 떠올려 봐.",
          "원래 점이 대칭축 위에 있는지 봐."
        ],
        "boardAfter": [
          "A를 x축에 대칭한 점 A′(0,−2)"
        ],
        "figureBefore": "A(0,2), B(6,4), x축만 둔다. P는 위치를 지정하지 않는다.",
        "figureBeforeAsset": "figures/H8_before.svg"
      },
      {
        "label": "길이 보존",
        "explain": "P는 대칭축 위에 있어 A와 A′까지 거리가 같아. 어떤 P를 고르더라도 성립해.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "PA+PB=PA′+PB"
        ]
      },
      {
        "label": "등호 찾기",
        "explain": "두 조각을 한 선분으로 펴면 가장 짧아. P가 두 끝점 바깥의 연장선에 있어도 되는지 생각해.",
        "question": "어느 위치에서 등호가 성립할까?",
        "choices": [
          "선분 A′B와 x축의 교점",
          "A와 B의 가로 좌표를 평균 낸 점"
        ],
        "answer": "선분 A′B와 x축의 교점",
        "feedback": [
          "A′와 B가 축 반대쪽에 있으니 실제로 그 점을 지날 수 있어.",
          "두 높이가 다른데 같은 가로 거리를 나눠야 할까?"
        ],
        "boardAfter": [
          "PA′+PB≥A′B, 등호는 P가 선분 A′B 위에 있을 때"
        ]
      },
      {
        "label": "교점 계산",
        "explain": "A′에서 B까지 가로와 세로가 모두 6만큼 변해. 직선식을 구하고 높이를 0으로 두자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "직선 A′B는 y=x−2 → P(2,0)"
        ]
      },
      {
        "label": "길이 계산",
        "explain": "펴진 선분의 길이를 구하자. 직각변을 더한 값과 빗변을 구별해.",
        "question": "최솟값은 얼마일까?",
        "choices": [
          "12",
          "6√2",
          "√40"
        ],
        "answer": "6√2",
        "feedback": [
          "가로세로 길이를 따로 더하면 꺾인 길이 돼.",
          "제곱합에서 제곱근을 취했어.",
          "두 점을 잇는 길이 실제로 축을 통과하는지 봐."
        ],
        "boardAfter": [
          "최솟값 A′B=√(6²+6²)=6√2"
        ],
        "figureAfter": "A′(0,−2), 선분 A′B, P(2,0), 원래 경로 APB를 구별한다.",
        "figureAfterAsset": "figures/H8_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "원래 두 구간을 따로 재자. 반대로 B를 대칭한 B′(6,−4)를 써도 직선 AB′가 같은 점을 지나.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "PA=2√2, PB=4√2, 합 6√2. AB′의 식 y=2−x"
        ]
      }
    ],
    "variant": {
      "problem": "A(0,2), B(6,−4)이고 P는 x축 위에서 x좌표가 3 이상인 점이다. PA+PB의 최솟값과 그때의 P를 구하시오.",
      "reason": "두 점이 축의 반대쪽이라 먼저 선분 AB가 허용 구간에서 축과 만나는지 봐. 만나지 않으면 끝점에서 꺾이는 길과 비교해.",
      "solution": [
        "AB는 y=2−x이므로 축과 만나는 D(2,0)는 허용되지 않아. Q(3,0)로 놓고 P가 Q 오른쪽일 때를 보자.",
        "D는 변 AB 위에 있고 Q는 선분 DP의 양 끝점 사이에 있어. 따라서 Q는 삼각형 APB의 내부에 있어. 반직선 AQ가 변 PB와 만나는 점을 T라 두면 AQ+QB<AQ+QT+TB=AT+TB<AP+PT+TB=AP+PB야. 따라서 Q에서만 최소야.",
        "답 · P(3,0), 최솟값 √13+5",
        "검산 · Q에서 두 길이는 √(3²+2²)와 √(3²+4²)야. P가 Q 오른쪽이면 두 삼각부등식의 등호는 성립하지 않아."
      ],
      "figureAfterAsset": "figures/H8_variant.svg",
      "figureAfter": "풀이 후 예시 P(5,0). Q(3,0)는 DP 내부에 있고 AQ를 연장하면 PB 위의 T(27/5,−8/5)를 지난다."
    },
    "check": "PA=2√2, PB=4√2, 합 6√2. AB′의 식 y=2−x",
    "status": "review_candidate"
  },
  {
    "code": "H9",
    "source_approved_code": "H9",
    "stageIds": [
      "고1-직선-05/compute2"
    ],
    "title": "좌표도형 넓이 결합",
    "difficulty": "응용 상단",
    "displayTitle": "세 꼭짓점과 넓이",
    "problem": "좌표평면에서 세 점 A(0,0), B(4,3), C(7,1)을 꼭짓점으로 하는 삼각형 ABC의 넓이를 구하시오.",
    "prerequisite": {
      "prompt": "‘밑변과 높이’에 대해 배운 적 있니?",
      "scored": false,
      "routes": [
        {
          "label": "배웠어요",
          "next": "예측 시작"
        },
        {
          "label": "처음이에요. 설명을 볼래요",
          "review": "삼각형의 높이는 꼭짓점에서 맞은편 변을 포함하는 직선까지의 수직 거리야.",
          "next": "안내 읽기"
        },
        {
          "label": "이 유형은 건너뛸래요",
          "next": "목록으로 돌아가기"
        }
      ]
    },
    "steps": [
      {
        "label": "밑변 고르기",
        "explain": "어느 변을 밑변으로 골라도 돼. 여기서는 높이를 구할 때 원점을 대입하고 싶어.",
        "question": "높이를 잴 꼭짓점을 원점으로 두려면 어느 변이 밑변일까?",
        "choices": [
          "BC",
          "AC",
          "AB"
        ],
        "answer": "BC",
        "feedback": [
          "A의 맞은편 변을 골랐어.",
          "원점이 밑변 위에 있는지 확인해 봐.",
          "그 밑변의 맞은편 꼭짓점 이름을 봐."
        ],
        "boardAfter": [
          "밑변 BC, 높이는 A에서 직선 BC까지의 거리"
        ],
        "figureBefore": "A(0,0), B(4,3), C(7,1)의 삼각형만 그린다.",
        "figureBeforeAsset": "figures/H9_before.svg"
      },
      {
        "label": "직선 세우기",
        "explain": "B에서 C로 가로 3, 세로 −2만큼 움직여. 기울기와 점 B를 써서 식을 만들자.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "y−3=(−2/3)(x−4) → 2x+3y−17=0"
        ]
      },
      {
        "label": "밑변 길이",
        "explain": "가로세로의 변화량을 직각변으로 생각해. 부호는 제곱할 때 사라져.",
        "question": "밑변의 길이는?",
        "choices": [
          "13",
          "5",
          "√13"
        ],
        "answer": "√13",
        "feedback": [
          "거리의 제곱에서 멈추지 않았니?",
          "두 직각변을 따라간 길이인지 봐.",
          "두 좌표 차의 제곱을 더한 뒤 근호를 씌웠어."
        ],
        "boardAfter": [
          "BC=√(3²+(−2)²)=√13"
        ]
      },
      {
        "label": "높이",
        "explain": "A의 두 좌표는 모두 0이라 거리 공식의 분자에 상수항만 남아. 수선의 발은 변의 연장선 위여도 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "높이=|−17|/√(2²+3²)=17/√13"
        ]
      },
      {
        "label": "넓이",
        "explain": "밑변과 높이에 같은 근호가 나타났어. 소수로 바꾸지 말고 약분해 보자.",
        "question": "삼각형의 넓이는?",
        "choices": [
          "17",
          "17/13",
          "17/2"
        ],
        "answer": "17/2",
        "feedback": [
          "같은 밑변과 높이인 평행사변형과 비교해 봐.",
          "분자와 분모에서 사라지는 인수를 보자.",
          "밑변과 높이를 곱한 뒤 절반을 취했어."
        ],
        "boardAfter": [
          "넓이=√13×(17/√13)÷2=17/2"
        ],
        "figureAfter": "BC를 B 너머로 연장하고 H(34/13,51/13)와 수선 AH를 표시한다.",
        "figureAfterAsset": "figures/H9_after.svg"
      },
      {
        "label": "검산과 마무리",
        "explain": "가로 7, 세로 3인 직사각형으로 감싸자. 왼쪽 위와 오른쪽 위, 아래쪽에 남은 삼각형 세 개를 빼도 돼.",
        "question": null,
        "choices": [],
        "answer": null,
        "feedback": [],
        "boardAfter": [
          "7×3−(4×3+3×2+7×1)/2=17/2"
        ]
      }
    ],
    "variant": {
      "problem": "A(0,0), B(6,0)일 때 직선 y=x−2 위에서 삼각형 ABP의 넓이를 12로 만드는 점 P를 모두 구하시오.",
      "reason": "밑변이 수평이고 넓이가 주어졌어. 높이를 먼저 구한 뒤 양쪽 위치를 찾자.",
      "solution": [
        "P의 세로 좌표를 y라 두면 6|y|/2=12에서 y=4 또는 −4야.",
        "x=y+2를 이용해 두 직선과의 교점을 각각 구해.",
        "답 · (6,4), (−2,−4)",
        "검산 · 두 점 모두 y=x−2이고 높이의 절댓값이 4라서 넓이 12야."
      ]
    },
    "check": "7×3−(4×3+3×2+7×1)/2=17/2",
    "status": "review_candidate"
  }
]
''';
const h1AstraBatch1FiguresRaw = r'''{"figures/BV3_2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"117.111","y1":"284.919","x2":"522.889","y2":"284.919","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"537.89","y":"290.92","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"129.677","y1":"332.500","x2":"129.677","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"129.68","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"polyline","points":"155.176,94.597 155.292,94.999 155.408,95.401 155.524,95.802 155.640,96.203 155.756,96.604 155.872,97.005 155.989,97.405 156.105,97.805 156.221,98.205 156.337,98.605 156.453,99.004 156.569,99.403 156.685,99.801 156.801,100.200 156.917,100.598 157.033,100.996 157.150,101.393 157.266,101.790 157.382,102.187 157.498,102.584 157.614,102.980 157.730,103.377 157.846,103.772 157.962,104.168 158.078,104.563 158.195,104.958 158.311,105.353 158.427,105.747 158.543,106.141 158.659,106.535 158.775,106.929 158.891,107.322 159.007,107.715 159.123,108.108 159.239,108.500 159.356,108.892 159.472,109.284 159.588,109.676 159.704,110.067 159.820,110.458 159.936,110.849 160.052,111.239 160.168,111.629 160.284,112.019 160.401,112.409 160.517,112.798 160.633,113.187 160.749,113.576 160.865,113.964 160.981,114.353 161.097,114.740 161.213,115.128 161.329,115.515 161.445,115.902 161.562,116.289 161.678,116.676 161.794,117.062 161.910,117.448 162.026,117.833 162.142,118.219 162.258,118.604 162.374,118.989 162.490,119.373 162.607,119.757 162.723,120.141 162.839,120.525 162.955,120.908 163.071,121.291 163.187,121.674 163.303,122.057 163.419,122.439 163.535,122.821 163.651,123.202 163.768,123.584 163.884,123.965 164.000,124.346 164.116,124.726 164.232,125.106 164.348,125.486 164.464,125.866 164.580,126.245 164.696,126.625 164.813,127.003 164.929,127.382 165.045,127.760 165.161,128.138 165.277,128.516 165.393,128.893 165.509,129.270 165.625,129.647 165.741,130.024 165.857,130.400 165.974,130.776 166.090,131.152 166.206,131.527 166.322,131.902 166.438,132.277 166.554,132.652 166.670,133.026 166.786,133.400 166.902,133.774 167.019,134.147 167.135,134.520 167.251,134.893 167.367,135.266 167.483,135.638 167.599,136.010 167.715,136.382 167.831,136.753 167.947,137.125 168.063,137.495 168.180,137.866 168.296,138.236 168.412,138.606 168.528,138.976 168.644,139.346 168.760,139.715 168.876,140.084 168.992,140.452 169.108,140.821 169.224,141.189 169.341,141.557 169.457,141.924 169.573,142.291 169.689,142.658 169.805,143.025 169.921,143.391 170.037,143.757 170.153,144.123 170.269,144.489 170.386,144.854 170.502,145.219 170.618,145.583 170.734,145.948 170.850,146.312 170.966,146.676 171.082,147.039 171.198,147.402 171.314,147.765 171.430,148.128 171.547,148.491 171.663,148.853 171.779,149.214 171.895,149.576 172.011,149.937 172.127,150.298 172.243,150.659 172.359,151.019 172.475,151.379 172.592,151.739 172.708,152.099 172.824,152.458 172.940,152.817 173.056,153.176 173.172,153.534 173.288,153.892 173.404,154.250 173.520,154.608 173.636,154.965 173.753,155.322 173.869,155.679 173.985,156.035 174.101,156.391 174.217,156.747 174.333,157.103 174.449,157.458 174.565,157.813 174.681,158.168 174.798,158.523 174.914,158.877 175.030,159.231 175.146,159.584 175.262,159.938 175.378,160.291 175.494,160.643 175.610,160.996 175.726,161.348 175.842,161.700 175.959,162.052 176.075,162.403 176.191,162.754 176.307,163.105 176.423,163.455 176.539,163.805 176.655,164.155 176.771,164.505 176.887,164.854 177.004,165.203 177.120,165.552 177.236,165.901 177.352,166.249 177.468,166.597 177.584,166.945 177.700,167.292 177.816,167.639 177.932,167.986 178.048,168.332 178.165,168.679 178.281,169.025 178.397,169.370 178.513,169.716 178.629,170.061 178.745,170.406 178.861,170.750 178.977,171.094 179.093,171.438 179.210,171.782 179.326,172.125 179.442,172.469 179.558,172.811 179.674,173.154 179.790,173.496 179.906,173.838 180.022,174.180 180.138,174.521 180.254,174.863 180.371,175.203 180.487,175.544 180.603,175.884 180.719,176.224 180.835,176.564 180.951,176.903 181.067,177.243 181.183,177.582 181.299,177.920 181.416,178.258 181.532,178.596 181.648,178.934 181.764,179.272 181.880,179.609 181.996,179.946 182.112,180.282 182.228,180.619 182.344,180.955 182.460,181.290 182.577,181.626 182.693,181.961 182.809,182.296 182.925,182.631 183.041,182.965 183.157,183.299 183.273,183.633 183.389,183.966 183.505,184.300 183.621,184.633 183.738,184.965 183.854,185.298 183.970,185.630 184.086,185.961 184.202,186.293 184.318,186.624 184.434,186.955 184.550,187.286 184.666,187.616 184.783,187.946 184.899,188.276 185.015,188.606 185.131,188.935 185.247,189.264 185.363,189.592 185.479,189.921 185.595,190.249 185.711,190.577 185.827,190.904 185.944,191.232 186.060,191.559 186.176,191.885 186.292,192.212 186.408,192.538 186.524,192.864 186.640,193.189 186.756,193.514 186.872,193.839 186.989,194.164 187.105,194.489 187.221,194.813 187.337,195.137 187.453,195.460 187.569,195.783 187.685,196.107 187.801,196.429 187.917,196.752 188.033,197.074 188.150,197.396 188.266,197.717 188.382,198.039 188.498,198.360 188.614,198.680 188.730,199.001 188.846,199.321 188.962,199.641 189.078,199.961 189.195,200.280 189.311,200.599 189.427,200.918 189.543,201.236 189.659,201.554 189.775,201.872 189.891,202.190 190.007,202.507 190.123,202.824 190.239,203.141 190.356,203.458 190.472,203.774 190.588,204.090 190.704,204.405 190.820,204.721 190.936,205.036 191.052,205.351 191.168,205.665 191.284,205.979 191.401,206.293 191.517,206.607 191.633,206.920 191.749,207.233 191.865,207.546 191.981,207.859 192.097,208.171 192.213,208.483 192.329,208.795 192.445,209.106 192.562,209.417 192.678,209.728 192.794,210.039 192.910,210.349 193.026,210.659 193.142,210.969 193.258,211.278 193.374,211.587 193.490,211.896 193.607,212.204 193.723,212.513 193.839,212.821 193.955,213.128 194.071,213.436 194.187,213.743 194.303,214.050 194.419,214.356 194.535,214.663 194.651,214.969 194.768,215.275 194.884,215.580 195.000,215.885 195.116,216.190 195.232,216.495 195.348,216.799 195.464,217.103 195.580,217.407 195.696,217.710 195.813,218.013 195.929,218.316 196.045,218.619 196.161,218.921 196.277,219.223 196.393,219.525 196.509,219.826 196.625,220.128 196.741,220.429 196.857,220.729 196.974,221.030 197.090,221.330 197.206,221.629 197.322,221.929 197.438,222.228 197.554,222.527 197.670,222.826 197.786,223.124 197.902,223.422 198.018,223.720 198.135,224.017 198.251,224.315 198.367,224.612 198.483,224.908 198.599,225.205 198.715,225.501 198.831,225.797 198.947,226.092 199.063,226.387 199.180,226.682 199.296,226.977 199.412,227.271 199.528,227.566 199.644,227.859 199.760,228.153 199.876,228.446 199.992,228.739 200.108,229.032 200.224,229.324 200.341,229.616 200.457,229.908 200.573,230.200 200.689,230.491 200.805,230.782 200.921,231.073 201.037,231.363 201.153,231.653 201.269,231.943 201.386,232.233 201.502,232.522 201.618,232.811 201.734,233.100 201.850,233.388 201.966,233.676 202.082,233.964 202.198,234.252 202.314,234.539 202.430,234.826 202.547,235.113 202.663,235.399 202.779,235.686 202.895,235.972 203.011,236.257 203.127,236.543 203.243,236.828 203.359,237.112 203.475,237.397 203.592,237.681 203.708,237.965 203.824,238.249 203.940,238.532 204.056,238.815 204.172,239.098 204.288,239.380 204.404,239.662 204.520,239.944 204.636,240.226 204.753,240.507 204.869,240.788 204.985,241.069 205.101,241.350 205.217,241.630 205.333,241.910 205.449,242.190 205.565,242.469 205.681,242.748 205.798,243.027 205.914,243.305 206.030,243.584 206.146,243.862 206.262,244.139 206.378,244.417 206.494,244.694 206.610,244.971 206.726,245.247 206.842,245.524 206.959,245.800 207.075,246.075 207.191,246.351 207.307,246.626 207.423,246.901 207.539,247.175 207.655,247.449 207.771,247.723 207.887,247.997 208.004,248.271 208.120,248.544 208.236,248.817 208.352,249.089 208.468,249.361 208.584,249.634 208.700,249.905 208.816,250.177 208.932,250.448 209.048,250.719 209.165,250.989 209.281,251.260 209.397,251.530 209.513,251.799 209.629,252.069 209.745,252.338 209.861,252.607 209.977,252.876 210.093,253.144 210.210,253.412 210.326,253.680 210.442,253.947 210.558,254.214 210.674,254.481 210.790,254.748 210.906,255.014 211.022,255.280 211.138,255.546 211.254,255.812 211.371,256.077 211.487,256.342 211.603,256.606 211.719,256.871 211.835,257.135 211.951,257.399 212.067,257.662 212.183,257.925 212.299,258.188 212.415,258.451 212.532,258.713 212.648,258.976 212.764,259.237 212.880,259.499 212.996,259.760 213.112,260.021 213.228,260.282 213.344,260.542 213.460,260.802 213.577,261.062 213.693,261.322 213.809,261.581 213.925,261.840 214.041,262.099 214.157,262.357 214.273,262.615 214.389,262.873 214.505,263.131 214.621,263.388 214.738,263.645 214.854,263.902 214.970,264.158 215.086,264.414 215.202,264.670 215.318,264.926 215.434,265.181 215.550,265.436 215.666,265.691 215.783,265.945 215.899,266.199 216.015,266.453 216.131,266.707 216.247,266.960 216.363,267.213 216.479,267.466 216.595,267.718 216.711,267.971 216.827,268.222 216.944,268.474 217.060,268.725 217.176,268.976 217.292,269.227 217.408,269.478 217.524,269.728 217.640,269.978 217.756,270.227 217.872,270.477 217.989,270.726 218.105,270.975 218.221,271.223 218.337,271.471 218.453,271.719 218.569,271.967 218.685,272.214 218.801,272.461 218.917,272.708 219.033,272.955 219.150,273.201 219.266,273.447 219.382,273.693 219.498,273.938 219.614,274.183 219.730,274.428 219.846,274.672 219.962,274.917 220.078,275.161 220.195,275.404 220.311,275.648 220.427,275.891 220.543,276.134 220.659,276.376 220.775,276.618 220.891,276.860 221.007,277.102 221.123,277.344 221.239,277.585 221.356,277.826 221.472,278.066 221.588,278.306 221.704,278.546 221.820,278.786 221.936,279.026 222.052,279.265 222.168,279.504 222.284,279.742 222.401,279.980 222.517,280.218 222.633,280.456 222.749,280.694 222.865,280.931 222.981,281.168 223.097,281.404 223.213,281.641 223.329,281.877 223.445,282.112 223.562,282.348 223.678,282.583 223.794,282.818 223.910,283.053 224.026,283.287 224.142,283.521 224.258,283.755 224.374,283.988 224.490,284.221 224.607,284.454 224.723,284.687 224.839,284.919","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"polyline","points":"224.839,284.919 225.156,284.286 225.473,283.655 225.790,283.026 226.108,282.399 226.425,281.774 226.742,281.151 227.059,280.530 227.376,279.912 227.694,279.295 228.011,278.681 228.328,278.069 228.645,277.459 228.962,276.851 229.280,276.245 229.597,275.641 229.914,275.039 230.231,274.440 230.548,273.843 230.866,273.247 231.183,272.654 231.500,272.063 231.817,271.474 232.134,270.887 232.452,270.303 232.769,269.720 233.086,269.139 233.403,268.561 233.720,267.985 234.038,267.411 234.355,266.839 234.672,266.269 234.989,265.701 235.306,265.135 235.624,264.572 235.941,264.010 236.258,263.451 236.575,262.894 236.892,262.339 237.210,261.786 237.527,261.235 237.844,260.686 238.161,260.139 238.478,259.595 238.796,259.052 239.113,258.512 239.430,257.974 239.747,257.438 240.065,256.904 240.382,256.372 240.699,255.842 241.016,255.315 241.333,254.789 241.651,254.266 241.968,253.745 242.285,253.225 242.602,252.708 242.919,252.193 243.237,251.681 243.554,251.170 243.871,250.661 244.188,250.155 244.505,249.650 244.823,249.148 245.140,248.648 245.457,248.150 245.774,247.654 246.091,247.160 246.409,246.669 246.726,246.179 247.043,245.692 247.360,245.206 247.677,244.723 247.995,244.242 248.312,243.763 248.629,243.286 248.946,242.812 249.263,242.339 249.581,241.868 249.898,241.400 250.215,240.934 250.532,240.470 250.849,240.007 251.167,239.548 251.484,239.090 251.801,238.634 252.118,238.180 252.435,237.729 252.753,237.279 253.070,236.832 253.387,236.387 253.704,235.944 254.022,235.503 254.339,235.064 254.656,234.628 254.973,234.193 255.290,233.761 255.608,233.330 255.925,232.902 256.242,232.476 256.559,232.052 256.876,231.630 257.194,231.210 257.511,230.793 257.828,230.377 258.145,229.964 258.462,229.552 258.780,229.143 259.097,228.736 259.414,228.331 259.731,227.928 260.048,227.528 260.366,227.129 260.683,226.732 261.000,226.338 261.317,225.946 261.634,225.556 261.952,225.168 262.269,224.782 262.586,224.398 262.903,224.016 263.220,223.637 263.538,223.259 263.855,222.884 264.172,222.510 264.489,222.139 264.806,221.770 265.124,221.403 265.441,221.039 265.758,220.676 266.075,220.315 266.392,219.957 266.710,219.601 267.027,219.246 267.344,218.894 267.661,218.544 267.978,218.196 268.296,217.851 268.613,217.507 268.930,217.166 269.247,216.826 269.565,216.489 269.882,216.154 270.199,215.821 270.516,215.490 270.833,215.161 271.151,214.834 271.468,214.510 271.785,214.187 272.102,213.867 272.419,213.548 272.737,213.232 273.054,212.918 273.371,212.606 273.688,212.296 274.005,211.989 274.323,211.683 274.640,211.380 274.957,211.078 275.274,210.779 275.591,210.482 275.909,210.187 276.226,209.894 276.543,209.603 276.860,209.315 277.177,209.028 277.495,208.744 277.812,208.461 278.129,208.181 278.446,207.903 278.763,207.627 279.081,207.353 279.398,207.082 279.715,206.812 280.032,206.545 280.349,206.279 280.667,206.016 280.984,205.755 281.301,205.496 281.618,205.239 281.935,204.984 282.253,204.731 282.570,204.481 282.887,204.232 283.204,203.986 283.522,203.741 283.839,203.499 284.156,203.259 284.473,203.021 284.790,202.786 285.108,202.552 285.425,202.320 285.742,202.091 286.059,201.864 286.376,201.638 286.694,201.415 287.011,201.194 287.328,200.975 287.645,200.759 287.962,200.544 288.280,200.332 288.597,200.121 288.914,199.913 289.231,199.707 289.548,199.503 289.866,199.301 290.183,199.101 290.500,198.903 290.817,198.707 291.134,198.514 291.452,198.323 291.769,198.133 292.086,197.946 292.403,197.761 292.720,197.578 293.038,197.397 293.355,197.219 293.672,197.042 293.989,196.868 294.306,196.695 294.624,196.525 294.941,196.357 295.258,196.191 295.575,196.027 295.892,195.865 296.210,195.706 296.527,195.548 296.844,195.393 297.161,195.239 297.478,195.088 297.796,194.939 298.113,194.792 298.430,194.647 298.747,194.504 299.065,194.364 299.382,194.225 299.699,194.089 300.016,193.955 300.333,193.823 300.651,193.692 300.968,193.565 301.285,193.439 301.602,193.315 301.919,193.193 302.237,193.074 302.554,192.957 302.871,192.841 303.188,192.728 303.505,192.617 303.823,192.508 304.140,192.401 304.457,192.297 304.774,192.194 305.091,192.094 305.409,191.995 305.726,191.899 306.043,191.805 306.360,191.713 306.677,191.623 306.995,191.535 307.312,191.450 307.629,191.366 307.946,191.285 308.263,191.206 308.581,191.128 308.898,191.053 309.215,190.980 309.532,190.910 309.849,190.841 310.167,190.774 310.484,190.710 310.801,190.647 311.118,190.587 311.435,190.529 311.753,190.473 312.070,190.419 312.387,190.367 312.704,190.317 313.022,190.270 313.339,190.224 313.656,190.181 313.973,190.140 314.290,190.101 314.608,190.064 314.925,190.029 315.242,189.996 315.559,189.965 315.876,189.937 316.194,189.910 316.511,189.886 316.828,189.864 317.145,189.844 317.462,189.826 317.780,189.810 318.097,189.796 318.414,189.784 318.731,189.775 319.048,189.768 319.366,189.762 319.683,189.759 320.000,189.758 320.317,189.759 320.634,189.762 320.952,189.768 321.269,189.775 321.586,189.784 321.903,189.796 322.220,189.810 322.538,189.826 322.855,189.844 323.172,189.864 323.489,189.886 323.806,189.910 324.124,189.937 324.441,189.965 324.758,189.996 325.075,190.029 325.392,190.064 325.710,190.101 326.027,190.140 326.344,190.181 326.661,190.224 326.978,190.270 327.296,190.317 327.613,190.367 327.930,190.419 328.247,190.473 328.565,190.529 328.882,190.587 329.199,190.647 329.516,190.710 329.833,190.774 330.151,190.841 330.468,190.910 330.785,190.980 331.102,191.053 331.419,191.128 331.737,191.206 332.054,191.285 332.371,191.366 332.688,191.450 333.005,191.535 333.323,191.623 333.640,191.713 333.957,191.805 334.274,191.899 334.591,191.995 334.909,192.094 335.226,192.194 335.543,192.297 335.860,192.401 336.177,192.508 336.495,192.617 336.812,192.728 337.129,192.841 337.446,192.957 337.763,193.074 338.081,193.193 338.398,193.315 338.715,193.439 339.032,193.565 339.349,193.692 339.667,193.823 339.984,193.955 340.301,194.089 340.618,194.225 340.935,194.364 341.253,194.504 341.570,194.647 341.887,194.792 342.204,194.939 342.522,195.088 342.839,195.239 343.156,195.393 343.473,195.548 343.790,195.706 344.108,195.865 344.425,196.027 344.742,196.191 345.059,196.357 345.376,196.525 345.694,196.695 346.011,196.868 346.328,197.042 346.645,197.219 346.962,197.397 347.280,197.578 347.597,197.761 347.914,197.946 348.231,198.133 348.548,198.323 348.866,198.514 349.183,198.707 349.500,198.903 349.817,199.101 350.134,199.301 350.452,199.503 350.769,199.707 351.086,199.913 351.403,200.121 351.720,200.332 352.038,200.544 352.355,200.759 352.672,200.975 352.989,201.194 353.306,201.415 353.624,201.638 353.941,201.864 354.258,202.091 354.575,202.320 354.892,202.552 355.210,202.786 355.527,203.021 355.844,203.259 356.161,203.499 356.478,203.741 356.796,203.986 357.113,204.232 357.430,204.481 357.747,204.731 358.065,204.984 358.382,205.239 358.699,205.496 359.016,205.755 359.333,206.016 359.651,206.279 359.968,206.545 360.285,206.812 360.602,207.082 360.919,207.353 361.237,207.627 361.554,207.903 361.871,208.181 362.188,208.461 362.505,208.744 362.823,209.028 363.140,209.315 363.457,209.603 363.774,209.894 364.091,210.187 364.409,210.482 364.726,210.779 365.043,211.078 365.360,211.380 365.677,211.683 365.995,211.989 366.312,212.296 366.629,212.606 366.946,212.918 367.263,213.232 367.581,213.548 367.898,213.867 368.215,214.187 368.532,214.510 368.849,214.834 369.167,215.161 369.484,215.490 369.801,215.821 370.118,216.154 370.435,216.489 370.753,216.826 371.070,217.166 371.387,217.507 371.704,217.851 372.022,218.196 372.339,218.544 372.656,218.894 372.973,219.246 373.290,219.601 373.608,219.957 373.925,220.315 374.242,220.676 374.559,221.039 374.876,221.403 375.194,221.770 375.511,222.139 375.828,222.510 376.145,222.884 376.462,223.259 376.780,223.637 377.097,224.016 377.414,224.398 377.731,224.782 378.048,225.168 378.366,225.556 378.683,225.946 379.000,226.338 379.317,226.732 379.634,227.129 379.952,227.528 380.269,227.928 380.586,228.331 380.903,228.736 381.220,229.143 381.538,229.552 381.855,229.964 382.172,230.377 382.489,230.793 382.806,231.210 383.124,231.630 383.441,232.052 383.758,232.476 384.075,232.902 384.392,233.330 384.710,233.761 385.027,234.193 385.344,234.628 385.661,235.064 385.978,235.503 386.296,235.944 386.613,236.387 386.930,236.832 387.247,237.279 387.565,237.729 387.882,238.180 388.199,238.634 388.516,239.090 388.833,239.548 389.151,240.007 389.468,240.470 389.785,240.934 390.102,241.400 390.419,241.868 390.737,242.339 391.054,242.812 391.371,243.286 391.688,243.763 392.005,244.242 392.323,244.723 392.640,245.206 392.957,245.692 393.274,246.179 393.591,246.669 393.909,247.160 394.226,247.654 394.543,248.150 394.860,248.648 395.177,249.148 395.495,249.650 395.812,250.155 396.129,250.661 396.446,251.170 396.763,251.681 397.081,252.193 397.398,252.708 397.715,253.225 398.032,253.745 398.349,254.266 398.667,254.789 398.984,255.315 399.301,255.842 399.618,256.372 399.935,256.904 400.253,257.438 400.570,257.974 400.887,258.512 401.204,259.052 401.522,259.595 401.839,260.139 402.156,260.686 402.473,261.235 402.790,261.786 403.108,262.339 403.425,262.894 403.742,263.451 404.059,264.010 404.376,264.572 404.694,265.135 405.011,265.701 405.328,266.269 405.645,266.839 405.962,267.411 406.280,267.985 406.597,268.561 406.914,269.139 407.231,269.720 407.548,270.303 407.866,270.887 408.183,271.474 408.500,272.063 408.817,272.654 409.134,273.247 409.452,273.843 409.769,274.440 410.086,275.039 410.403,275.641 410.720,276.245 411.038,276.851 411.355,277.459 411.672,278.069 411.989,278.681 412.306,279.295 412.624,279.912 412.941,280.530 413.258,281.151 413.575,281.774 413.892,282.399 414.210,283.026 414.527,283.655 414.844,284.286 415.161,284.919","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"polyline","points":"415.161,284.919 415.277,284.687 415.393,284.454 415.510,284.221 415.626,283.988 415.742,283.755 415.858,283.521 415.974,283.287 416.090,283.053 416.206,282.818 416.322,282.583 416.438,282.348 416.555,282.112 416.671,281.877 416.787,281.641 416.903,281.404 417.019,281.168 417.135,280.931 417.251,280.694 417.367,280.456 417.483,280.218 417.599,279.980 417.716,279.742 417.832,279.504 417.948,279.265 418.064,279.026 418.180,278.786 418.296,278.546 418.412,278.306 418.528,278.066 418.644,277.826 418.761,277.585 418.877,277.344 418.993,277.102 419.109,276.860 419.225,276.618 419.341,276.376 419.457,276.134 419.573,275.891 419.689,275.648 419.805,275.404 419.922,275.161 420.038,274.917 420.154,274.672 420.270,274.428 420.386,274.183 420.502,273.938 420.618,273.693 420.734,273.447 420.850,273.201 420.967,272.955 421.083,272.708 421.199,272.461 421.315,272.214 421.431,271.967 421.547,271.719 421.663,271.471 421.779,271.223 421.895,270.975 422.011,270.726 422.128,270.477 422.244,270.227 422.360,269.978 422.476,269.728 422.592,269.478 422.708,269.227 422.824,268.976 422.940,268.725 423.056,268.474 423.173,268.222 423.289,267.971 423.405,267.718 423.521,267.466 423.637,267.213 423.753,266.960 423.869,266.707 423.985,266.453 424.101,266.199 424.217,265.945 424.334,265.691 424.450,265.436 424.566,265.181 424.682,264.926 424.798,264.670 424.914,264.414 425.030,264.158 425.146,263.902 425.262,263.645 425.379,263.388 425.495,263.131 425.611,262.873 425.727,262.615 425.843,262.357 425.959,262.099 426.075,261.840 426.191,261.581 426.307,261.322 426.423,261.062 426.540,260.802 426.656,260.542 426.772,260.282 426.888,260.021 427.004,259.760 427.120,259.499 427.236,259.237 427.352,258.976 427.468,258.713 427.585,258.451 427.701,258.188 427.817,257.925 427.933,257.662 428.049,257.399 428.165,257.135 428.281,256.871 428.397,256.606 428.513,256.342 428.629,256.077 428.746,255.812 428.862,255.546 428.978,255.280 429.094,255.014 429.210,254.748 429.326,254.481 429.442,254.214 429.558,253.947 429.674,253.680 429.790,253.412 429.907,253.144 430.023,252.876 430.139,252.607 430.255,252.338 430.371,252.069 430.487,251.799 430.603,251.530 430.719,251.260 430.835,250.989 430.952,250.719 431.068,250.448 431.184,250.177 431.300,249.905 431.416,249.634 431.532,249.361 431.648,249.089 431.764,248.817 431.880,248.544 431.996,248.271 432.113,247.997 432.229,247.723 432.345,247.449 432.461,247.175 432.577,246.901 432.693,246.626 432.809,246.351 432.925,246.075 433.041,245.800 433.158,245.524 433.274,245.247 433.390,244.971 433.506,244.694 433.622,244.417 433.738,244.139 433.854,243.862 433.970,243.584 434.086,243.305 434.202,243.027 434.319,242.748 434.435,242.469 434.551,242.190 434.667,241.910 434.783,241.630 434.899,241.350 435.015,241.069 435.131,240.788 435.247,240.507 435.364,240.226 435.480,239.944 435.596,239.662 435.712,239.380 435.828,239.098 435.944,238.815 436.060,238.532 436.176,238.249 436.292,237.965 436.408,237.681 436.525,237.397 436.641,237.112 436.757,236.828 436.873,236.543 436.989,236.257 437.105,235.972 437.221,235.686 437.337,235.399 437.453,235.113 437.570,234.826 437.686,234.539 437.802,234.252 437.918,233.964 438.034,233.676 438.150,233.388 438.266,233.100 438.382,232.811 438.498,232.522 438.614,232.233 438.731,231.943 438.847,231.653 438.963,231.363 439.079,231.073 439.195,230.782 439.311,230.491 439.427,230.200 439.543,229.908 439.659,229.616 439.776,229.324 439.892,229.032 440.008,228.739 440.124,228.446 440.240,228.153 440.356,227.859 440.472,227.566 440.588,227.271 440.704,226.977 440.820,226.682 440.937,226.387 441.053,226.092 441.169,225.797 441.285,225.501 441.401,225.205 441.517,224.908 441.633,224.612 441.749,224.315 441.865,224.017 441.982,223.720 442.098,223.422 442.214,223.124 442.330,222.826 442.446,222.527 442.562,222.228 442.678,221.929 442.794,221.629 442.910,221.330 443.026,221.030 443.143,220.729 443.259,220.429 443.375,220.128 443.491,219.826 443.607,219.525 443.723,219.223 443.839,218.921 443.955,218.619 444.071,218.316 444.187,218.013 444.304,217.710 444.420,217.407 444.536,217.103 444.652,216.799 444.768,216.495 444.884,216.190 445.000,215.885 445.116,215.580 445.232,215.275 445.349,214.969 445.465,214.663 445.581,214.356 445.697,214.050 445.813,213.743 445.929,213.436 446.045,213.128 446.161,212.821 446.277,212.513 446.393,212.204 446.510,211.896 446.626,211.587 446.742,211.278 446.858,210.969 446.974,210.659 447.090,210.349 447.206,210.039 447.322,209.728 447.438,209.417 447.555,209.106 447.671,208.795 447.787,208.483 447.903,208.171 448.019,207.859 448.135,207.546 448.251,207.233 448.367,206.920 448.483,206.607 448.599,206.293 448.716,205.979 448.832,205.665 448.948,205.351 449.064,205.036 449.180,204.721 449.296,204.405 449.412,204.090 449.528,203.774 449.644,203.458 449.761,203.141 449.877,202.824 449.993,202.507 450.109,202.190 450.225,201.872 450.341,201.554 450.457,201.236 450.573,200.918 450.689,200.599 450.805,200.280 450.922,199.961 451.038,199.641 451.154,199.321 451.270,199.001 451.386,198.680 451.502,198.360 451.618,198.039 451.734,197.717 451.850,197.396 451.967,197.074 452.083,196.752 452.199,196.429 452.315,196.107 452.431,195.783 452.547,195.460 452.663,195.137 452.779,194.813 452.895,194.489 453.011,194.164 453.128,193.839 453.244,193.514 453.360,193.189 453.476,192.864 453.592,192.538 453.708,192.212 453.824,191.885 453.940,191.559 454.056,191.232 454.173,190.904 454.289,190.577 454.405,190.249 454.521,189.921 454.637,189.592 454.753,189.264 454.869,188.935 454.985,188.606 455.101,188.276 455.217,187.946 455.334,187.616 455.450,187.286 455.566,186.955 455.682,186.624 455.798,186.293 455.914,185.961 456.030,185.630 456.146,185.298 456.262,184.965 456.379,184.633 456.495,184.300 456.611,183.966 456.727,183.633 456.843,183.299 456.959,182.965 457.075,182.631 457.191,182.296 457.307,181.961 457.423,181.626 457.540,181.290 457.656,180.955 457.772,180.619 457.888,180.282 458.004,179.946 458.120,179.609 458.236,179.272 458.352,178.934 458.468,178.596 458.584,178.258 458.701,177.920 458.817,177.582 458.933,177.243 459.049,176.903 459.165,176.564 459.281,176.224 459.397,175.884 459.513,175.544 459.629,175.203 459.746,174.863 459.862,174.521 459.978,174.180 460.094,173.838 460.210,173.496 460.326,173.154 460.442,172.811 460.558,172.469 460.674,172.125 460.790,171.782 460.907,171.438 461.023,171.094 461.139,170.750 461.255,170.406 461.371,170.061 461.487,169.716 461.603,169.370 461.719,169.025 461.835,168.679 461.952,168.332 462.068,167.986 462.184,167.639 462.300,167.292 462.416,166.945 462.532,166.597 462.648,166.249 462.764,165.901 462.880,165.552 462.996,165.203 463.113,164.854 463.229,164.505 463.345,164.155 463.461,163.805 463.577,163.455 463.693,163.105 463.809,162.754 463.925,162.403 464.041,162.052 464.158,161.700 464.274,161.348 464.390,160.996 464.506,160.643 464.622,160.291 464.738,159.938 464.854,159.584 464.970,159.231 465.086,158.877 465.202,158.523 465.319,158.168 465.435,157.813 465.551,157.458 465.667,157.103 465.783,156.747 465.899,156.391 466.015,156.035 466.131,155.679 466.247,155.322 466.364,154.965 466.480,154.608 466.596,154.250 466.712,153.892 466.828,153.534 466.944,153.176 467.060,152.817 467.176,152.458 467.292,152.099 467.408,151.739 467.525,151.379 467.641,151.019 467.757,150.659 467.873,150.298 467.989,149.937 468.105,149.576 468.221,149.214 468.337,148.853 468.453,148.491 468.570,148.128 468.686,147.765 468.802,147.402 468.918,147.039 469.034,146.676 469.150,146.312 469.266,145.948 469.382,145.583 469.498,145.219 469.614,144.854 469.731,144.489 469.847,144.123 469.963,143.757 470.079,143.391 470.195,143.025 470.311,142.658 470.427,142.291 470.543,141.924 470.659,141.557 470.776,141.189 470.892,140.821 471.008,140.452 471.124,140.084 471.240,139.715 471.356,139.346 471.472,138.976 471.588,138.606 471.704,138.236 471.820,137.866 471.937,137.495 472.053,137.125 472.169,136.753 472.285,136.382 472.401,136.010 472.517,135.638 472.633,135.266 472.749,134.893 472.865,134.520 472.981,134.147 473.098,133.774 473.214,133.400 473.330,133.026 473.446,132.652 473.562,132.277 473.678,131.902 473.794,131.527 473.910,131.152 474.026,130.776 474.143,130.400 474.259,130.024 474.375,129.647 474.491,129.270 474.607,128.893 474.723,128.516 474.839,128.138 474.955,127.760 475.071,127.382 475.187,127.003 475.304,126.625 475.420,126.245 475.536,125.866 475.652,125.486 475.768,125.106 475.884,124.726 476.000,124.346 476.116,123.965 476.232,123.584 476.349,123.202 476.465,122.821 476.581,122.439 476.697,122.057 476.813,121.674 476.929,121.291 477.045,120.908 477.161,120.525 477.277,120.141 477.393,119.757 477.510,119.373 477.626,118.989 477.742,118.604 477.858,118.219 477.974,117.833 478.090,117.448 478.206,117.062 478.322,116.676 478.438,116.289 478.555,115.902 478.671,115.515 478.787,115.128 478.903,114.740 479.019,114.353 479.135,113.964 479.251,113.576 479.367,113.187 479.483,112.798 479.599,112.409 479.716,112.019 479.832,111.629 479.948,111.239 480.064,110.849 480.180,110.458 480.296,110.067 480.412,109.676 480.528,109.284 480.644,108.892 480.761,108.500 480.877,108.108 480.993,107.715 481.109,107.322 481.225,106.929 481.341,106.535 481.457,106.141 481.573,105.747 481.689,105.353 481.805,104.958 481.922,104.563 482.038,104.168 482.154,103.772 482.270,103.377 482.386,102.980 482.502,102.584 482.618,102.187 482.734,101.790 482.850,101.393 482.967,100.996 483.083,100.598 483.199,100.200 483.315,99.801 483.431,99.403 483.547,99.004 483.663,98.605 483.779,98.205 483.895,97.805 484.011,97.405 484.128,97.005 484.244,96.604 484.360,96.203 484.476,95.802 484.592,95.401 484.708,94.999 484.824,94.597","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"line","x1":"155.176","y1":"189.758","x2":"484.824","y2":"189.758","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"6 3"},{"tag":"circle","cx":"185.42161261288288","cy":"189.75806451612902","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"circle","cx":"320.0","cy":"189.75806451612902","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"circle","cx":"454.5783873871171","cy":"189.75806451612902","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"}],"figures/BV3_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"133.258","y1":"303.578","x2":"506.742","y2":"303.578","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"521.74","y":"309.58","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"262.157","y1":"332.500","x2":"262.157","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"262.16","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"polyline","points":"156.395,72.206 156.475,72.658 156.555,73.109 156.634,73.560 156.714,74.011 156.794,74.462 156.874,74.913 156.954,75.363 157.034,75.813 157.114,76.263 157.194,76.713 157.273,77.162 157.353,77.611 157.433,78.060 157.513,78.509 157.593,78.958 157.673,79.406 157.753,79.854 157.832,80.302 157.912,80.750 157.992,81.197 158.072,81.645 158.152,82.092 158.232,82.539 158.312,82.985 158.392,83.432 158.471,83.878 158.551,84.324 158.631,84.769 158.711,85.215 158.791,85.660 158.871,86.105 158.951,86.550 159.030,86.995 159.110,87.439 159.190,87.883 159.270,88.327 159.350,88.771 159.430,89.214 159.510,89.658 159.589,90.101 159.669,90.544 159.749,90.986 159.829,91.429 159.909,91.871 159.989,92.313 160.069,92.755 160.149,93.196 160.228,93.637 160.308,94.078 160.388,94.519 160.468,94.960 160.548,95.400 160.628,95.841 160.708,96.281 160.787,96.720 160.867,97.160 160.947,97.599 161.027,98.038 161.107,98.477 161.187,98.916 161.267,99.354 161.347,99.793 161.426,100.231 161.506,100.668 161.586,101.106 161.666,101.543 161.746,101.980 161.826,102.417 161.906,102.854 161.985,103.290 162.065,103.727 162.145,104.163 162.225,104.598 162.305,105.034 162.385,105.469 162.465,105.904 162.544,106.339 162.624,106.774 162.704,107.209 162.784,107.643 162.864,108.077 162.944,108.511 163.024,108.944 163.104,109.378 163.183,109.811 163.263,110.244 163.343,110.676 163.423,111.109 163.503,111.541 163.583,111.973 163.663,112.405 163.742,112.837 163.822,113.268 163.902,113.699 163.982,114.130 164.062,114.561 164.142,114.991 164.222,115.422 164.302,115.852 164.381,116.281 164.461,116.711 164.541,117.140 164.621,117.570 164.701,117.999 164.781,118.427 164.861,118.856 164.940,119.284 165.020,119.712 165.100,120.140 165.180,120.568 165.260,120.995 165.340,121.422 165.420,121.849 165.499,122.276 165.579,122.703 165.659,123.129 165.739,123.555 165.819,123.981 165.899,124.407 165.979,124.832 166.059,125.257 166.138,125.682 166.218,126.107 166.298,126.531 166.378,126.956 166.458,127.380 166.538,127.804 166.618,128.227 166.697,128.651 166.777,129.074 166.857,129.497 166.937,129.920 167.017,130.342 167.097,130.765 167.177,131.187 167.257,131.609 167.336,132.030 167.416,132.452 167.496,132.873 167.576,133.294 167.656,133.715 167.736,134.136 167.816,134.556 167.895,134.976 167.975,135.396 168.055,135.816 168.135,136.235 168.215,136.654 168.295,137.073 168.375,137.492 168.454,137.911 168.534,138.329 168.614,138.747 168.694,139.165 168.774,139.583 168.854,140.000 168.934,140.418 169.014,140.835 169.093,141.252 169.173,141.668 169.253,142.085 169.333,142.501 169.413,142.917 169.493,143.332 169.573,143.748 169.652,144.163 169.732,144.578 169.812,144.993 169.892,145.408 169.972,145.822 170.052,146.236 170.132,146.650 170.211,147.064 170.291,147.478 170.371,147.891 170.451,148.304 170.531,148.717 170.611,149.129 170.691,149.542 170.771,149.954 170.850,150.366 170.930,150.778 171.010,151.189 171.090,151.601 171.170,152.012 171.250,152.423 171.330,152.833 171.409,153.244 171.489,153.654 171.569,154.064 171.649,154.474 171.729,154.883 171.809,155.293 171.889,155.702 171.969,156.111 172.048,156.519 172.128,156.928 172.208,157.336 172.288,157.744 172.368,158.152 172.448,158.559 172.528,158.967 172.607,159.374 172.687,159.781 172.767,160.187 172.847,160.594 172.927,161.000 173.007,161.406 173.087,161.812 173.166,162.217 173.246,162.623 173.326,163.028 173.406,163.433 173.486,163.838 173.566,164.242 173.646,164.646 173.726,165.050 173.805,165.454 173.885,165.858 173.965,166.261 174.045,166.664 174.125,167.067 174.205,167.470 174.285,167.872 174.364,168.275 174.444,168.677 174.524,169.079 174.604,169.480 174.684,169.882 174.764,170.283 174.844,170.684 174.924,171.084 175.003,171.485 175.083,171.885 175.163,172.285 175.243,172.685 175.323,173.085 175.403,173.484 175.483,173.883 175.562,174.282 175.642,174.681 175.722,175.080 175.802,175.478 175.882,175.876 175.962,176.274 176.042,176.671 176.121,177.069 176.201,177.466 176.281,177.863 176.361,178.260 176.441,178.656 176.521,179.053 176.601,179.449 176.681,179.845 176.760,180.240 176.840,180.636 176.920,181.031 177.000,181.426 177.080,181.821 177.160,182.215 177.240,182.610 177.319,183.004 177.399,183.398 177.479,183.791 177.559,184.185 177.639,184.578 177.719,184.971 177.799,185.364 177.879,185.756 177.958,186.149 178.038,186.541 178.118,186.933 178.198,187.324 178.278,187.716 178.358,188.107 178.438,188.498 178.517,188.889 178.597,189.279 178.677,189.670 178.757,190.060 178.837,190.450 178.917,190.840 178.997,191.229 179.076,191.618 179.156,192.007 179.236,192.396 179.316,192.785 179.396,193.173 179.476,193.561 179.556,193.949 179.636,194.337 179.715,194.724 179.795,195.112 179.875,195.499 179.955,195.886 180.035,196.272 180.115,196.659 180.195,197.045 180.274,197.431 180.354,197.816 180.434,198.202 180.514,198.587 180.594,198.972 180.674,199.357 180.754,199.742 180.834,200.126 180.913,200.510 180.993,200.894 181.073,201.278 181.153,201.662 181.233,202.045 181.313,202.428 181.393,202.811 181.472,203.194 181.552,203.576 181.632,203.958 181.712,204.340 181.792,204.722 181.872,205.103 181.952,205.485 182.031,205.866 182.111,206.247 182.191,206.627 182.271,207.008 182.351,207.388 182.431,207.768 182.511,208.148 182.591,208.527 182.670,208.907 182.750,209.286 182.830,209.665 182.910,210.043 182.990,210.422 183.070,210.800 183.150,211.178 183.229,211.556 183.309,211.933 183.389,212.311 183.469,212.688 183.549,213.065 183.629,213.442 183.709,213.818 183.788,214.194 183.868,214.570 183.948,214.946 184.028,215.322 184.108,215.697 184.188,216.072 184.268,216.447 184.348,216.822 184.427,217.196 184.507,217.571 184.587,217.945 184.667,218.318 184.747,218.692 184.827,219.065 184.907,219.439 184.986,219.812 185.066,220.184 185.146,220.557 185.226,220.929 185.306,221.301 185.386,221.673 185.466,222.045 185.546,222.416 185.625,222.787 185.705,223.158 185.785,223.529 185.865,223.899 185.945,224.270 186.025,224.640 186.105,225.010 186.184,225.379 186.264,225.749 186.344,226.118 186.424,226.487 186.504,226.855 186.584,227.224 186.664,227.592 186.743,227.960 186.823,228.328 186.903,228.696 186.983,229.063 187.063,229.431 187.143,229.798 187.223,230.164 187.303,230.531 187.382,230.897 187.462,231.263 187.542,231.629 187.622,231.995 187.702,232.360 187.782,232.725 187.862,233.090 187.941,233.455 188.021,233.820 188.101,234.184 188.181,234.548 188.261,234.912 188.341,235.276 188.421,235.639 188.501,236.003 188.580,236.366 188.660,236.728 188.740,237.091 188.820,237.453 188.900,237.815 188.980,238.177 189.060,238.539 189.139,238.901 189.219,239.262 189.299,239.623 189.379,239.984 189.459,240.344 189.539,240.705 189.619,241.065 189.698,241.425 189.778,241.784 189.858,242.144 189.938,242.503 190.018,242.862 190.098,243.221 190.178,243.580 190.258,243.938 190.337,244.296 190.417,244.654 190.497,245.012 190.577,245.369 190.657,245.727 190.737,246.084 190.817,246.440 190.896,246.797 190.976,247.153 191.056,247.510 191.136,247.866 191.216,248.221 191.296,248.577 191.376,248.932 191.456,249.287 191.535,249.642 191.615,249.997 191.695,250.351 191.775,250.705 191.855,251.059 191.935,251.413 192.015,251.767 192.094,252.120 192.174,252.473 192.254,252.826 192.334,253.179 192.414,253.531 192.494,253.883 192.574,254.235 192.653,254.587 192.733,254.938 192.813,255.290 192.893,255.641 192.973,255.992 193.053,256.342 193.133,256.693 193.213,257.043 193.292,257.393 193.372,257.743 193.452,258.092 193.532,258.442 193.612,258.791 193.692,259.140 193.772,259.489 193.851,259.837 193.931,260.185 194.011,260.533 194.091,260.881 194.171,261.229 194.251,261.576 194.331,261.923 194.411,262.270 194.490,262.617 194.570,262.963 194.650,263.309 194.730,263.655 194.810,264.001 194.890,264.347 194.970,264.692 195.049,265.037 195.129,265.382 195.209,265.727 195.289,266.072 195.369,266.416 195.449,266.760 195.529,267.104 195.608,267.447 195.688,267.791 195.768,268.134 195.848,268.477 195.928,268.820 196.008,269.162 196.088,269.504 196.168,269.846 196.247,270.188 196.327,270.530 196.407,270.871 196.487,271.212 196.567,271.553 196.647,271.894 196.727,272.235 196.806,272.575 196.886,272.915 196.966,273.255 197.046,273.595 197.126,273.934 197.206,274.273 197.286,274.612 197.365,274.951 197.445,275.289 197.525,275.628 197.605,275.966 197.685,276.304 197.765,276.641 197.845,276.979 197.925,277.316 198.004,277.653 198.084,277.990 198.164,278.326 198.244,278.663 198.324,278.999 198.404,279.335 198.484,279.670 198.563,280.006 198.643,280.341 198.723,280.676 198.803,281.011 198.883,281.345 198.963,281.680 199.043,282.014 199.123,282.348 199.202,282.681 199.282,283.015 199.362,283.348 199.442,283.681 199.522,284.014 199.602,284.347 199.682,284.679 199.761,285.011 199.841,285.343 199.921,285.675 200.001,286.006 200.081,286.337 200.161,286.668 200.241,286.999 200.320,287.330 200.400,287.660 200.480,287.990 200.560,288.320 200.640,288.650 200.720,288.979 200.800,289.309 200.880,289.638 200.959,289.967 201.039,290.295 201.119,290.624 201.199,290.952 201.279,291.280 201.359,291.607 201.439,291.935 201.518,292.262 201.598,292.589 201.678,292.916 201.758,293.243 201.838,293.569 201.918,293.895 201.998,294.221 202.078,294.547 202.157,294.873 202.237,295.198 202.317,295.523 202.397,295.848 202.477,296.173 202.557,296.497 202.637,296.821 202.716,297.145 202.796,297.469 202.876,297.792 202.956,298.116 203.036,298.439 203.116,298.762 203.196,299.084 203.275,299.407 203.355,299.729 203.435,300.051 203.515,300.373 203.595,300.694 203.675,301.016 203.755,301.337 203.835,301.658 203.914,301.978 203.994,302.299 204.074,302.619 204.154,302.939 204.234,303.259 204.314,303.578","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"polyline","points":"204.314,303.578 204.699,302.039 205.085,300.504 205.471,298.974 205.856,297.450 206.242,295.930 206.627,294.416 207.013,292.907 207.399,291.403 207.784,289.904 208.170,288.411 208.556,286.922 208.941,285.439 209.327,283.961 209.712,282.488 210.098,281.020 210.484,279.557 210.869,278.099 211.255,276.647 211.641,275.199 212.026,273.757 212.412,272.320 212.797,270.888 213.183,269.461 213.569,268.040 213.954,266.623 214.340,265.212 214.725,263.805 215.111,262.404 215.497,261.008 215.882,259.618 216.268,258.232 216.654,256.851 217.039,255.476 217.425,254.106 217.810,252.741 218.196,251.381 218.582,250.026 218.967,248.676 219.353,247.332 219.739,245.992 220.124,244.658 220.510,243.329 220.895,242.005 221.281,240.686 221.667,239.373 222.052,238.064 222.438,236.761 222.824,235.462 223.209,234.169 223.595,232.881 223.980,231.598 224.366,230.321 224.752,229.048 225.137,227.781 225.523,226.519 225.908,225.261 226.294,224.009 226.680,222.763 227.065,221.521 227.451,220.284 227.837,219.053 228.222,217.827 228.608,216.605 228.993,215.389 229.379,214.179 229.765,212.973 230.150,211.772 230.536,210.577 230.922,209.387 231.307,208.202 231.693,207.022 232.078,205.847 232.464,204.677 232.850,203.512 233.235,202.353 233.621,201.199 234.007,200.049 234.392,198.905 234.778,197.767 235.163,196.633 235.549,195.504 235.935,194.381 236.320,193.263 236.706,192.149 237.092,191.041 237.477,189.939 237.863,188.841 238.248,187.748 238.634,186.661 239.020,185.578 239.405,184.501 239.791,183.429 240.176,182.362 240.562,181.301 240.948,180.244 241.333,179.193 241.719,178.146 242.105,177.105 242.490,176.069 242.876,175.038 243.261,174.012 243.647,172.992 244.033,171.976 244.418,170.966 244.804,169.961 245.190,168.961 245.575,167.966 245.961,166.976 246.346,165.991 246.732,165.012 247.118,164.038 247.503,163.068 247.889,162.104 248.275,161.145 248.660,160.192 249.046,159.243 249.431,158.300 249.817,157.361 250.203,156.428 250.588,155.500 250.974,154.577 251.359,153.659 251.745,152.747 252.131,151.839 252.516,150.937 252.902,150.040 253.288,149.148 253.673,148.261 254.059,147.379 254.444,146.502 254.830,145.631 255.216,144.764 255.601,143.903 255.987,143.047 256.373,142.196 256.758,141.350 257.144,140.510 257.529,139.674 257.915,138.844 258.301,138.019 258.686,137.198 259.072,136.383 259.458,135.574 259.843,134.769 260.229,133.969 260.614,133.175 261.000,132.386 261.386,131.602 261.771,130.823 262.157,130.049 262.542,129.280 262.928,128.517 263.314,127.758 263.699,127.005 264.085,126.257 264.471,125.514 264.856,124.776 265.242,124.044 265.627,123.316 266.013,122.594 266.399,121.876 266.784,121.164 267.170,120.457 267.556,119.756 267.941,119.059 268.327,118.367 268.712,117.681 269.098,117.000 269.484,116.323 269.869,115.653 270.255,114.987 270.641,114.326 271.026,113.670 271.412,113.020 271.797,112.375 272.183,111.735 272.569,111.100 272.954,110.470 273.340,109.845 273.725,109.225 274.111,108.611 274.497,108.002 274.882,107.398 275.268,106.799 275.654,106.205 276.039,105.616 276.425,105.033 276.810,104.454 277.196,103.881 277.582,103.313 277.967,102.750 278.353,102.192 278.739,101.639 279.124,101.091 279.510,100.549 279.895,100.012 280.281,99.480 280.667,98.953 281.052,98.431 281.438,97.914 281.824,97.402 282.209,96.896 282.595,96.395 282.980,95.898 283.366,95.407 283.752,94.922 284.137,94.441 284.523,93.965 284.908,93.495 285.294,93.029 285.680,92.569 286.065,92.114 286.451,91.664 286.837,91.220 287.222,90.780 287.608,90.345 287.993,89.916 288.379,89.492 288.765,89.073 289.150,88.659 289.536,88.250 289.922,87.847 290.307,87.448 290.693,87.055 291.078,86.667 291.464,86.284 291.850,85.906 292.235,85.533 292.621,85.165 293.007,84.803 293.392,84.445 293.778,84.093 294.163,83.746 294.549,83.404 294.935,83.068 295.320,82.736 295.706,82.409 296.092,82.088 296.477,81.772 296.863,81.461 297.248,81.155 297.634,80.854 298.020,80.558 298.405,80.268 298.791,79.983 299.176,79.702 299.562,79.427 299.948,79.157 300.333,78.893 300.719,78.633 301.105,78.378 301.490,78.129 301.876,77.885 302.261,77.646 302.647,77.412 303.033,77.183 303.418,76.959 303.804,76.741 304.190,76.527 304.575,76.319 304.961,76.116 305.346,75.918 305.732,75.725 306.118,75.538 306.503,75.355 306.889,75.178 307.275,75.005 307.660,74.838 308.046,74.676 308.431,74.520 308.817,74.368 309.203,74.221 309.588,74.080 309.974,73.944 310.359,73.813 310.745,73.687 311.131,73.566 311.516,73.450 311.902,73.340 312.288,73.234 312.673,73.134 313.059,73.039 313.444,72.949 313.830,72.864 314.216,72.784 314.601,72.710 314.987,72.640 315.373,72.576 315.758,72.517 316.144,72.463 316.529,72.414 316.915,72.370 317.301,72.332 317.686,72.298 318.072,72.270 318.458,72.247 318.843,72.229 319.229,72.216 319.614,72.208 320.000,72.206 320.386,72.208 320.771,72.216 321.157,72.229 321.542,72.247 321.928,72.270 322.314,72.298 322.699,72.332 323.085,72.370 323.471,72.414 323.856,72.463 324.242,72.517 324.627,72.576 325.013,72.640 325.399,72.710 325.784,72.784 326.170,72.864 326.556,72.949 326.941,73.039 327.327,73.134 327.712,73.234 328.098,73.340 328.484,73.450 328.869,73.566 329.255,73.687 329.641,73.813 330.026,73.944 330.412,74.080 330.797,74.221 331.183,74.368 331.569,74.520 331.954,74.676 332.340,74.838 332.725,75.005 333.111,75.178 333.497,75.355 333.882,75.538 334.268,75.725 334.654,75.918 335.039,76.116 335.425,76.319 335.810,76.527 336.196,76.741 336.582,76.959 336.967,77.183 337.353,77.412 337.739,77.646 338.124,77.885 338.510,78.129 338.895,78.378 339.281,78.633 339.667,78.893 340.052,79.157 340.438,79.427 340.824,79.702 341.209,79.983 341.595,80.268 341.980,80.558 342.366,80.854 342.752,81.155 343.137,81.461 343.523,81.772 343.908,82.088 344.294,82.409 344.680,82.736 345.065,83.068 345.451,83.404 345.837,83.746 346.222,84.093 346.608,84.445 346.993,84.803 347.379,85.165 347.765,85.533 348.150,85.906 348.536,86.284 348.922,86.667 349.307,87.055 349.693,87.448 350.078,87.847 350.464,88.250 350.850,88.659 351.235,89.073 351.621,89.492 352.007,89.916 352.392,90.345 352.778,90.780 353.163,91.220 353.549,91.664 353.935,92.114 354.320,92.569 354.706,93.029 355.092,93.495 355.477,93.965 355.863,94.441 356.248,94.922 356.634,95.407 357.020,95.898 357.405,96.395 357.791,96.896 358.176,97.402 358.562,97.914 358.948,98.431 359.333,98.953 359.719,99.480 360.105,100.012 360.490,100.549 360.876,101.091 361.261,101.639 361.647,102.192 362.033,102.750 362.418,103.313 362.804,103.881 363.190,104.454 363.575,105.033 363.961,105.616 364.346,106.205 364.732,106.799 365.118,107.398 365.503,108.002 365.889,108.611 366.275,109.225 366.660,109.845 367.046,110.470 367.431,111.100 367.817,111.735 368.203,112.375 368.588,113.020 368.974,113.670 369.359,114.326 369.745,114.987 370.131,115.653 370.516,116.323 370.902,117.000 371.288,117.681 371.673,118.367 372.059,119.059 372.444,119.756 372.830,120.457 373.216,121.164 373.601,121.876 373.987,122.594 374.373,123.316 374.758,124.044 375.144,124.776 375.529,125.514 375.915,126.257 376.301,127.005 376.686,127.758 377.072,128.517 377.458,129.280 377.843,130.049 378.229,130.823 378.614,131.602 379.000,132.386 379.386,133.175 379.771,133.969 380.157,134.769 380.542,135.574 380.928,136.383 381.314,137.198 381.699,138.019 382.085,138.844 382.471,139.674 382.856,140.510 383.242,141.350 383.627,142.196 384.013,143.047 384.399,143.903 384.784,144.764 385.170,145.631 385.556,146.502 385.941,147.379 386.327,148.261 386.712,149.148 387.098,150.040 387.484,150.937 387.869,151.839 388.255,152.747 388.641,153.659 389.026,154.577 389.412,155.500 389.797,156.428 390.183,157.361 390.569,158.300 390.954,159.243 391.340,160.192 391.725,161.145 392.111,162.104 392.497,163.068 392.882,164.038 393.268,165.012 393.654,165.991 394.039,166.976 394.425,167.966 394.810,168.961 395.196,169.961 395.582,170.966 395.967,171.976 396.353,172.992 396.739,174.012 397.124,175.038 397.510,176.069 397.895,177.105 398.281,178.146 398.667,179.193 399.052,180.244 399.438,181.301 399.824,182.362 400.209,183.429 400.595,184.501 400.980,185.578 401.366,186.661 401.752,187.748 402.137,188.841 402.523,189.939 402.908,191.041 403.294,192.149 403.680,193.263 404.065,194.381 404.451,195.504 404.837,196.633 405.222,197.767 405.608,198.905 405.993,200.049 406.379,201.199 406.765,202.353 407.150,203.512 407.536,204.677 407.922,205.847 408.307,207.022 408.693,208.202 409.078,209.387 409.464,210.577 409.850,211.772 410.235,212.973 410.621,214.179 411.007,215.389 411.392,216.605 411.778,217.827 412.163,219.053 412.549,220.284 412.935,221.521 413.320,222.763 413.706,224.009 414.092,225.261 414.477,226.519 414.863,227.781 415.248,229.048 415.634,230.321 416.020,231.598 416.405,232.881 416.791,234.169 417.176,235.462 417.562,236.761 417.948,238.064 418.333,239.373 418.719,240.686 419.105,242.005 419.490,243.329 419.876,244.658 420.261,245.992 420.647,247.332 421.033,248.676 421.418,250.026 421.804,251.381 422.190,252.741 422.575,254.106 422.961,255.476 423.346,256.851 423.732,258.232 424.118,259.618 424.503,261.008 424.889,262.404 425.275,263.805 425.660,265.212 426.046,266.623 426.431,268.040 426.817,269.461 427.203,270.888 427.588,272.320 427.974,273.757 428.359,275.199 428.745,276.647 429.131,278.099 429.516,279.557 429.902,281.020 430.288,282.488 430.673,283.961 431.059,285.439 431.444,286.922 431.830,288.411 432.216,289.904 432.601,291.403 432.987,292.907 433.373,294.416 433.758,295.930 434.144,297.450 434.529,298.974 434.915,300.504 435.301,302.039 435.686,303.578","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"polyline","points":"435.686,303.578 435.766,303.259 435.846,302.939 435.926,302.619 436.006,302.299 436.086,301.978 436.165,301.658 436.245,301.337 436.325,301.016 436.405,300.694 436.485,300.373 436.565,300.051 436.645,299.729 436.725,299.407 436.804,299.084 436.884,298.762 436.964,298.439 437.044,298.116 437.124,297.792 437.204,297.469 437.284,297.145 437.363,296.821 437.443,296.497 437.523,296.173 437.603,295.848 437.683,295.523 437.763,295.198 437.843,294.873 437.922,294.547 438.002,294.221 438.082,293.895 438.162,293.569 438.242,293.243 438.322,292.916 438.402,292.589 438.482,292.262 438.561,291.935 438.641,291.607 438.721,291.280 438.801,290.952 438.881,290.624 438.961,290.295 439.041,289.967 439.120,289.638 439.200,289.309 439.280,288.979 439.360,288.650 439.440,288.320 439.520,287.990 439.600,287.660 439.680,287.330 439.759,286.999 439.839,286.668 439.919,286.337 439.999,286.006 440.079,285.675 440.159,285.343 440.239,285.011 440.318,284.679 440.398,284.347 440.478,284.014 440.558,283.681 440.638,283.348 440.718,283.015 440.798,282.681 440.877,282.348 440.957,282.014 441.037,281.680 441.117,281.345 441.197,281.011 441.277,280.676 441.357,280.341 441.437,280.006 441.516,279.670 441.596,279.335 441.676,278.999 441.756,278.663 441.836,278.326 441.916,277.990 441.996,277.653 442.075,277.316 442.155,276.979 442.235,276.641 442.315,276.304 442.395,275.966 442.475,275.628 442.555,275.289 442.635,274.951 442.714,274.612 442.794,274.273 442.874,273.934 442.954,273.595 443.034,273.255 443.114,272.915 443.194,272.575 443.273,272.235 443.353,271.894 443.433,271.553 443.513,271.212 443.593,270.871 443.673,270.530 443.753,270.188 443.832,269.846 443.912,269.504 443.992,269.162 444.072,268.820 444.152,268.477 444.232,268.134 444.312,267.791 444.392,267.447 444.471,267.104 444.551,266.760 444.631,266.416 444.711,266.072 444.791,265.727 444.871,265.382 444.951,265.037 445.030,264.692 445.110,264.347 445.190,264.001 445.270,263.655 445.350,263.309 445.430,262.963 445.510,262.617 445.589,262.270 445.669,261.923 445.749,261.576 445.829,261.229 445.909,260.881 445.989,260.533 446.069,260.185 446.149,259.837 446.228,259.489 446.308,259.140 446.388,258.791 446.468,258.442 446.548,258.092 446.628,257.743 446.708,257.393 446.787,257.043 446.867,256.693 446.947,256.342 447.027,255.992 447.107,255.641 447.187,255.290 447.267,254.938 447.347,254.587 447.426,254.235 447.506,253.883 447.586,253.531 447.666,253.179 447.746,252.826 447.826,252.473 447.906,252.120 447.985,251.767 448.065,251.413 448.145,251.059 448.225,250.705 448.305,250.351 448.385,249.997 448.465,249.642 448.544,249.287 448.624,248.932 448.704,248.577 448.784,248.221 448.864,247.866 448.944,247.510 449.024,247.153 449.104,246.797 449.183,246.440 449.263,246.084 449.343,245.727 449.423,245.369 449.503,245.012 449.583,244.654 449.663,244.296 449.742,243.938 449.822,243.580 449.902,243.221 449.982,242.862 450.062,242.503 450.142,242.144 450.222,241.784 450.302,241.425 450.381,241.065 450.461,240.705 450.541,240.344 450.621,239.984 450.701,239.623 450.781,239.262 450.861,238.901 450.940,238.539 451.020,238.177 451.100,237.815 451.180,237.453 451.260,237.091 451.340,236.728 451.420,236.366 451.499,236.003 451.579,235.639 451.659,235.276 451.739,234.912 451.819,234.548 451.899,234.184 451.979,233.820 452.059,233.455 452.138,233.090 452.218,232.725 452.298,232.360 452.378,231.995 452.458,231.629 452.538,231.263 452.618,230.897 452.697,230.531 452.777,230.164 452.857,229.798 452.937,229.431 453.017,229.063 453.097,228.696 453.177,228.328 453.257,227.960 453.336,227.592 453.416,227.224 453.496,226.855 453.576,226.487 453.656,226.118 453.736,225.749 453.816,225.379 453.895,225.010 453.975,224.640 454.055,224.270 454.135,223.899 454.215,223.529 454.295,223.158 454.375,222.787 454.454,222.416 454.534,222.045 454.614,221.673 454.694,221.301 454.774,220.929 454.854,220.557 454.934,220.184 455.014,219.812 455.093,219.439 455.173,219.065 455.253,218.692 455.333,218.318 455.413,217.945 455.493,217.571 455.573,217.196 455.652,216.822 455.732,216.447 455.812,216.072 455.892,215.697 455.972,215.322 456.052,214.946 456.132,214.570 456.212,214.194 456.291,213.818 456.371,213.442 456.451,213.065 456.531,212.688 456.611,212.311 456.691,211.933 456.771,211.556 456.850,211.178 456.930,210.800 457.010,210.422 457.090,210.043 457.170,209.665 457.250,209.286 457.330,208.907 457.409,208.527 457.489,208.148 457.569,207.768 457.649,207.388 457.729,207.008 457.809,206.627 457.889,206.247 457.969,205.866 458.048,205.485 458.128,205.103 458.208,204.722 458.288,204.340 458.368,203.958 458.448,203.576 458.528,203.194 458.607,202.811 458.687,202.428 458.767,202.045 458.847,201.662 458.927,201.278 459.007,200.894 459.087,200.510 459.166,200.126 459.246,199.742 459.326,199.357 459.406,198.972 459.486,198.587 459.566,198.202 459.646,197.816 459.726,197.431 459.805,197.045 459.885,196.659 459.965,196.272 460.045,195.886 460.125,195.499 460.205,195.112 460.285,194.724 460.364,194.337 460.444,193.949 460.524,193.561 460.604,193.173 460.684,192.785 460.764,192.396 460.844,192.007 460.924,191.618 461.003,191.229 461.083,190.840 461.163,190.450 461.243,190.060 461.323,189.670 461.403,189.279 461.483,188.889 461.562,188.498 461.642,188.107 461.722,187.716 461.802,187.324 461.882,186.933 461.962,186.541 462.042,186.149 462.121,185.756 462.201,185.364 462.281,184.971 462.361,184.578 462.441,184.185 462.521,183.791 462.601,183.398 462.681,183.004 462.760,182.610 462.840,182.215 462.920,181.821 463.000,181.426 463.080,181.031 463.160,180.636 463.240,180.240 463.319,179.845 463.399,179.449 463.479,179.053 463.559,178.656 463.639,178.260 463.719,177.863 463.799,177.466 463.879,177.069 463.958,176.671 464.038,176.274 464.118,175.876 464.198,175.478 464.278,175.080 464.358,174.681 464.438,174.282 464.517,173.883 464.597,173.484 464.677,173.085 464.757,172.685 464.837,172.285 464.917,171.885 464.997,171.485 465.076,171.084 465.156,170.684 465.236,170.283 465.316,169.882 465.396,169.480 465.476,169.079 465.556,168.677 465.636,168.275 465.715,167.872 465.795,167.470 465.875,167.067 465.955,166.664 466.035,166.261 466.115,165.858 466.195,165.454 466.274,165.050 466.354,164.646 466.434,164.242 466.514,163.838 466.594,163.433 466.674,163.028 466.754,162.623 466.834,162.217 466.913,161.812 466.993,161.406 467.073,161.000 467.153,160.594 467.233,160.187 467.313,159.781 467.393,159.374 467.472,158.967 467.552,158.559 467.632,158.152 467.712,157.744 467.792,157.336 467.872,156.928 467.952,156.519 468.031,156.111 468.111,155.702 468.191,155.293 468.271,154.883 468.351,154.474 468.431,154.064 468.511,153.654 468.591,153.244 468.670,152.833 468.750,152.423 468.830,152.012 468.910,151.601 468.990,151.189 469.070,150.778 469.150,150.366 469.229,149.954 469.309,149.542 469.389,149.129 469.469,148.717 469.549,148.304 469.629,147.891 469.709,147.478 469.789,147.064 469.868,146.650 469.948,146.236 470.028,145.822 470.108,145.408 470.188,144.993 470.268,144.578 470.348,144.163 470.427,143.748 470.507,143.332 470.587,142.917 470.667,142.501 470.747,142.085 470.827,141.668 470.907,141.252 470.986,140.835 471.066,140.418 471.146,140.000 471.226,139.583 471.306,139.165 471.386,138.747 471.466,138.329 471.546,137.911 471.625,137.492 471.705,137.073 471.785,136.654 471.865,136.235 471.945,135.816 472.025,135.396 472.105,134.976 472.184,134.556 472.264,134.136 472.344,133.715 472.424,133.294 472.504,132.873 472.584,132.452 472.664,132.030 472.743,131.609 472.823,131.187 472.903,130.765 472.983,130.342 473.063,129.920 473.143,129.497 473.223,129.074 473.303,128.651 473.382,128.227 473.462,127.804 473.542,127.380 473.622,126.956 473.702,126.531 473.782,126.107 473.862,125.682 473.941,125.257 474.021,124.832 474.101,124.407 474.181,123.981 474.261,123.555 474.341,123.129 474.421,122.703 474.501,122.276 474.580,121.849 474.660,121.422 474.740,120.995 474.820,120.568 474.900,120.140 474.980,119.712 475.060,119.284 475.139,118.856 475.219,118.427 475.299,117.999 475.379,117.570 475.459,117.140 475.539,116.711 475.619,116.281 475.698,115.852 475.778,115.422 475.858,114.991 475.938,114.561 476.018,114.130 476.098,113.699 476.178,113.268 476.258,112.837 476.337,112.405 476.417,111.973 476.497,111.541 476.577,111.109 476.657,110.676 476.737,110.244 476.817,109.811 476.896,109.378 476.976,108.944 477.056,108.511 477.136,108.077 477.216,107.643 477.296,107.209 477.376,106.774 477.456,106.339 477.535,105.904 477.615,105.469 477.695,105.034 477.775,104.598 477.855,104.163 477.935,103.727 478.015,103.290 478.094,102.854 478.174,102.417 478.254,101.980 478.334,101.543 478.414,101.106 478.494,100.668 478.574,100.231 478.653,99.793 478.733,99.354 478.813,98.916 478.893,98.477 478.973,98.038 479.053,97.599 479.133,97.160 479.213,96.720 479.292,96.281 479.372,95.841 479.452,95.400 479.532,94.960 479.612,94.519 479.692,94.078 479.772,93.637 479.851,93.196 479.931,92.755 480.011,92.313 480.091,91.871 480.171,91.429 480.251,90.986 480.331,90.544 480.411,90.101 480.490,89.658 480.570,89.214 480.650,88.771 480.730,88.327 480.810,87.883 480.890,87.439 480.970,86.995 481.049,86.550 481.129,86.105 481.209,85.660 481.289,85.215 481.369,84.769 481.449,84.324 481.529,83.878 481.608,83.432 481.688,82.985 481.768,82.539 481.848,82.092 481.928,81.645 482.008,81.197 482.088,80.750 482.168,80.302 482.247,79.854 482.327,79.406 482.407,78.958 482.487,78.509 482.567,78.060 482.647,77.611 482.727,77.162 482.806,76.713 482.886,76.263 482.966,75.813 483.046,75.363 483.126,74.913 483.206,74.462 483.286,74.011 483.366,73.560 483.445,73.109 483.525,72.658 483.605,72.206","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"line","x1":"156.395","y1":"130.049","x2":"483.605","y2":"130.049","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"6 3"},{"tag":"circle","cx":"166.96144377175406","cy":"130.04901960784312","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"circle","cx":"262.156862745098","cy":"130.04901960784312","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"circle","cx":"377.843137254902","cy":"130.04901960784312","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"circle","cx":"473.03855622824597","cy":"130.04901960784312","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"}],"figures/C1_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"283.333","x2":"467.500","y2":"283.333","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"289.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"221.667","y1":"332.500","x2":"221.667","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"221.67","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"polyline","points":"221.667,86.667 221.994,87.976 222.322,89.280 222.650,90.580 222.978,91.876 223.306,93.168 223.633,94.455 223.961,95.737 224.289,97.016 224.617,98.290 224.944,99.559 225.272,100.824 225.600,102.085 225.928,103.342 226.256,104.594 226.583,105.842 226.911,107.085 227.239,108.324 227.567,109.559 227.894,110.789 228.222,112.015 228.550,113.236 228.878,114.453 229.206,115.666 229.533,116.875 229.861,118.079 230.189,119.278 230.517,120.474 230.844,121.665 231.172,122.851 231.500,124.033 231.828,125.211 232.156,126.385 232.483,127.554 232.811,128.718 233.139,129.879 233.467,131.035 233.794,132.186 234.122,133.333 234.450,134.476 234.778,135.615 235.106,136.749 235.433,137.879 235.761,139.004 236.089,140.125 236.417,141.242 236.744,142.354 237.072,143.462 237.400,144.565 237.728,145.664 238.056,146.759 238.383,147.850 238.711,148.936 239.039,150.017 239.367,151.095 239.694,152.168 240.022,153.236 240.350,154.300 240.678,155.360 241.006,156.416 241.333,157.467 241.661,158.513 241.989,159.556 242.317,160.594 242.644,161.627 242.972,162.656 243.300,163.681 243.628,164.702 243.956,165.718 244.283,166.730 244.611,167.737 244.939,168.740 245.267,169.739 245.594,170.733 245.922,171.723 246.250,172.708 246.578,173.689 246.906,174.666 247.233,175.639 247.561,176.607 247.889,177.570 248.217,178.530 248.544,179.485 248.872,180.435 249.200,181.381 249.528,182.323 249.856,183.261 250.183,184.194 250.511,185.122 250.839,186.047 251.167,186.967 251.494,187.882 251.822,188.793 252.150,189.700 252.478,190.603 252.806,191.501 253.133,192.395 253.461,193.284 253.789,194.169 254.117,195.050 254.444,195.926 254.772,196.798 255.100,197.665 255.428,198.528 255.756,199.387 256.083,200.242 256.411,201.092 256.739,201.937 257.067,202.779 257.394,203.616 257.722,204.448 258.050,205.276 258.378,206.100 258.706,206.920 259.033,207.735 259.361,208.545 259.689,209.352 260.017,210.154 260.344,210.951 260.672,211.744 261.000,212.533 261.328,213.318 261.656,214.098 261.983,214.874 262.311,215.645 262.639,216.412 262.967,217.175 263.294,217.933 263.622,218.687 263.950,219.436 264.278,220.181 264.606,220.922 264.933,221.659 265.261,222.391 265.589,223.118 265.917,223.842 266.244,224.561 266.572,225.275 266.900,225.985 267.228,226.691 267.556,227.393 267.883,228.090 268.211,228.782 268.539,229.471 268.867,230.155 269.194,230.834 269.522,231.509 269.850,232.180 270.178,232.847 270.506,233.509 270.833,234.167 271.161,234.820 271.489,235.469 271.817,236.114 272.144,236.754 272.472,237.390 272.800,238.021 273.128,238.648 273.456,239.271 273.783,239.890 274.111,240.504 274.439,241.113 274.767,241.719 275.094,242.320 275.422,242.916 275.750,243.508 276.078,244.096 276.406,244.680 276.733,245.259 277.061,245.833 277.389,246.404 277.717,246.970 278.044,247.531 278.372,248.088 278.700,248.641 279.028,249.190 279.356,249.734 279.683,250.274 280.011,250.809 280.339,251.340 280.667,251.867 280.994,252.389 281.322,252.907 281.650,253.420 281.978,253.929 282.306,254.434 282.633,254.935 282.961,255.431 283.289,255.922 283.617,256.410 283.944,256.893 284.272,257.371 284.600,257.845 284.928,258.315 285.256,258.781 285.583,259.242 285.911,259.698 286.239,260.151 286.567,260.599 286.894,261.042 287.222,261.481 287.550,261.916 287.878,262.347 288.206,262.773 288.533,263.195 288.861,263.612 289.189,264.025 289.517,264.434 289.844,264.838 290.172,265.238 290.500,265.633 290.828,266.024 291.156,266.411 291.483,266.794 291.811,267.172 292.139,267.545 292.467,267.915 292.794,268.280 293.122,268.640 293.450,268.996 293.778,269.348 294.106,269.696 294.433,270.039 294.761,270.377 295.089,270.712 295.417,271.042 295.744,271.367 296.072,271.688 296.400,272.005 296.728,272.318 297.056,272.626 297.383,272.930 297.711,273.229 298.039,273.524 298.367,273.815 298.694,274.101 299.022,274.383 299.350,274.660 299.678,274.933 300.006,275.202 300.333,275.467 300.661,275.727 300.989,275.982 301.317,276.234 301.644,276.481 301.972,276.723 302.300,276.961 302.628,277.195 302.956,277.425 303.283,277.650 303.611,277.870 303.939,278.087 304.267,278.299 304.594,278.506 304.922,278.709 305.250,278.908 305.578,279.103 305.906,279.293 306.233,279.479 306.561,279.660 306.889,279.837 307.217,280.010 307.544,280.178 307.872,280.342 308.200,280.501 308.528,280.656 308.856,280.807 309.183,280.954 309.511,281.096 309.839,281.233 310.167,281.367 310.494,281.496 310.822,281.620 311.150,281.740 311.478,281.856 311.806,281.968 312.133,282.075 312.461,282.177 312.789,282.276 313.117,282.370 313.444,282.459 313.772,282.544 314.100,282.625 314.428,282.702 314.756,282.774 315.083,282.842 315.411,282.905 315.739,282.964 316.067,283.019 316.394,283.069 316.722,283.115 317.050,283.156 317.378,283.193 317.706,283.226 318.033,283.255 318.361,283.279 318.689,283.298 319.017,283.314 319.344,283.325 319.672,283.331 320.000,283.333 320.328,283.331 320.656,283.325 320.983,283.314 321.311,283.298 321.639,283.279 321.967,283.255 322.294,283.226 322.622,283.193 322.950,283.156 323.278,283.115 323.606,283.069 323.933,283.019 324.261,282.964 324.589,282.905 324.917,282.842 325.244,282.774 325.572,282.702 325.900,282.625 326.228,282.544 326.556,282.459 326.883,282.370 327.211,282.276 327.539,282.177 327.867,282.075 328.194,281.968 328.522,281.856 328.850,281.740 329.178,281.620 329.506,281.496 329.833,281.367 330.161,281.233 330.489,281.096 330.817,280.954 331.144,280.807 331.472,280.656 331.800,280.501 332.128,280.342 332.456,280.178 332.783,280.010 333.111,279.837 333.439,279.660 333.767,279.479 334.094,279.293 334.422,279.103 334.750,278.908 335.078,278.709 335.406,278.506 335.733,278.299 336.061,278.087 336.389,277.870 336.717,277.650 337.044,277.425 337.372,277.195 337.700,276.961 338.028,276.723 338.356,276.481 338.683,276.234 339.011,275.982 339.339,275.727 339.667,275.467 339.994,275.202 340.322,274.933 340.650,274.660 340.978,274.383 341.306,274.101 341.633,273.815 341.961,273.524 342.289,273.229 342.617,272.930 342.944,272.626 343.272,272.318 343.600,272.005 343.928,271.688 344.256,271.367 344.583,271.042 344.911,270.712 345.239,270.377 345.567,270.039 345.894,269.696 346.222,269.348 346.550,268.996 346.878,268.640 347.206,268.280 347.533,267.915 347.861,267.545 348.189,267.172 348.517,266.794 348.844,266.411 349.172,266.024 349.500,265.633 349.828,265.238 350.156,264.838 350.483,264.434 350.811,264.025 351.139,263.612 351.467,263.195 351.794,262.773 352.122,262.347 352.450,261.916 352.778,261.481 353.106,261.042 353.433,260.599 353.761,260.151 354.089,259.698 354.417,259.242 354.744,258.781 355.072,258.315 355.400,257.845 355.728,257.371 356.056,256.893 356.383,256.410 356.711,255.922 357.039,255.431 357.367,254.935 357.694,254.434 358.022,253.929 358.350,253.420 358.678,252.907 359.006,252.389 359.333,251.867 359.661,251.340 359.989,250.809 360.317,250.274 360.644,249.734 360.972,249.190 361.300,248.641 361.628,248.088 361.956,247.531 362.283,246.970 362.611,246.404 362.939,245.833 363.267,245.259 363.594,244.680 363.922,244.096 364.250,243.508 364.578,242.916 364.906,242.320 365.233,241.719 365.561,241.113 365.889,240.504 366.217,239.890 366.544,239.271 366.872,238.648 367.200,238.021 367.528,237.390 367.856,236.754 368.183,236.114 368.511,235.469 368.839,234.820 369.167,234.167 369.494,233.509 369.822,232.847 370.150,232.180 370.478,231.509 370.806,230.834 371.133,230.155 371.461,229.471 371.789,228.782 372.117,228.090 372.444,227.393 372.772,226.691 373.100,225.985 373.428,225.275 373.756,224.561 374.083,223.842 374.411,223.118 374.739,222.391 375.067,221.659 375.394,220.922 375.722,220.181 376.050,219.436 376.378,218.687 376.706,217.933 377.033,217.175 377.361,216.412 377.689,215.645 378.017,214.874 378.344,214.098 378.672,213.318 379.000,212.533 379.328,211.744 379.656,210.951 379.983,210.154 380.311,209.352 380.639,208.545 380.967,207.735 381.294,206.920 381.622,206.100 381.950,205.276 382.278,204.448 382.606,203.616 382.933,202.779 383.261,201.937 383.589,201.092 383.917,200.242 384.244,199.387 384.572,198.528 384.900,197.665 385.228,196.798 385.556,195.926 385.883,195.050 386.211,194.169 386.539,193.284 386.867,192.395 387.194,191.501 387.522,190.603 387.850,189.700 388.178,188.793 388.506,187.882 388.833,186.967 389.161,186.047 389.489,185.122 389.817,184.194 390.144,183.261 390.472,182.323 390.800,181.381 391.128,180.435 391.456,179.485 391.783,178.530 392.111,177.570 392.439,176.607 392.767,175.639 393.094,174.666 393.422,173.689 393.750,172.708 394.078,171.723 394.406,170.733 394.733,169.739 395.061,168.740 395.389,167.737 395.717,166.730 396.044,165.718 396.372,164.702 396.700,163.681 397.028,162.656 397.356,161.627 397.683,160.594 398.011,159.556 398.339,158.513 398.667,157.467 398.994,156.416 399.322,155.360 399.650,154.300 399.978,153.236 400.306,152.168 400.633,151.095 400.961,150.017 401.289,148.936 401.617,147.850 401.944,146.759 402.272,145.664 402.600,144.565 402.928,143.462 403.256,142.354 403.583,141.242 403.911,140.125 404.239,139.004 404.567,137.879 404.894,136.749 405.222,135.615 405.550,134.476 405.878,133.333 406.206,132.186 406.533,131.035 406.861,129.879 407.189,128.718 407.517,127.554 407.844,126.385 408.172,125.211 408.500,124.033 408.828,122.851 409.156,121.665 409.483,120.474 409.811,119.278 410.139,118.079 410.467,116.875 410.794,115.666 411.122,114.453 411.450,113.236 411.778,112.015 412.106,110.789 412.433,109.559 412.761,108.324 413.089,107.085 413.417,105.842 413.744,104.594 414.072,103.342 414.400,102.085 414.728,100.824 415.056,99.559 415.383,98.290 415.711,97.016 416.039,95.737 416.367,94.455 416.694,93.168 417.022,91.876 417.350,90.580 417.678,89.280 418.006,87.976 418.333,86.667","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"circle","cx":"320.0","cy":"283.3333333333333","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"273.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"T"}],"figures/CJ2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"168.611","x2":"467.500","y2":"168.611","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"174.61","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"238.056","y1":"332.500","x2":"238.056","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"238.06","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"303.6111111111111","cy":"201.38888888888889","r":"98.33333333333334","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"224.944","y1":"260.389","x2":"434.722","y2":"103.056","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"434.72222222222223","cy":"103.05555555555556","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"448.72","y":"93.06","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"303.6111111111111","cy":"201.38888888888889","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"317.61","y":"191.39","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"},{"tag":"circle","cx":"382.27777777777777","cy":"142.38888888888889","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"396.28","y":"132.39","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"224.94444444444446","cy":"260.3888888888889","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"238.94","y":"250.39","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"Q"}],"figures/CJ2_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"168.611","x2":"467.500","y2":"168.611","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"174.61","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"238.056","y1":"332.500","x2":"238.056","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"238.06","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"303.6111111111111","cy":"201.38888888888889","r":"98.33333333333334","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"circle","cx":"434.72222222222223","cy":"103.05555555555556","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"448.72","y":"93.06","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"}],"figures/CN1_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"111.250","x2":"467.500","y2":"111.250","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"117.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"122.91666666666666","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"442.917","y2":"185.000","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/CN2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"135.833","x2":"467.500","y2":"135.833","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"141.83","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"295.417","y1":"332.500","x2":"295.417","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"295.42","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"122.91666666666666","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"393.750","y2":"86.667","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"}],"figures/CN2_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"135.833","x2":"467.500","y2":"135.833","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"141.83","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"295.417","y1":"332.500","x2":"295.417","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"295.42","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"}],"figures/CN3_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"135.625","y1":"258.750","x2":"504.375","y2":"258.750","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"519.38","y":"264.75","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"246.250","y1":"332.500","x2":"246.250","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"246.25","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"110.625","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"209.375","y1":"185.000","x2":"430.625","y2":"185.000","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"209.375","cy":"185.0","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"223.38","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"430.625","cy":"185.0","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"444.62","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/CN3_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"135.625","y1":"258.750","x2":"504.375","y2":"258.750","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"519.38","y":"264.75","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"246.250","y1":"332.500","x2":"246.250","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"246.25","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"209.375","y1":"185.000","x2":"430.625","y2":"185.000","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"209.375","cy":"185.0","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"223.38","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"430.625","cy":"185.0","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"444.62","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"}],"figures/CN4_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"209.583","x2":"467.500","y2":"209.583","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"215.58","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"122.91666666666666","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"393.750","y1":"332.500","x2":"393.750","y2":"37.500","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"393.75","cy":"283.3333333333333","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"273.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/CP1_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"185.000","x2":"467.500","y2":"185.000","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"191.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"122.91666666666666","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"246.250","y2":"86.667","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"418.333","y2":"111.250","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"circle","cx":"246.25","cy":"86.66666666666667","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"260.25","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"418.3333333333333","cy":"111.25","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"432.33","y":"101.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/CP1_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"185.000","x2":"467.500","y2":"185.000","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"191.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"246.25","cy":"86.66666666666667","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"260.25","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"418.3333333333333","cy":"111.25","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"432.33","y":"101.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"}],"figures/CP2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"258.750","x2":"467.500","y2":"258.750","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"264.75","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"122.91666666666666","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"246.250","y1":"332.500","x2":"393.750","y2":"37.500","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"393.750","y2":"86.667","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"221.667","y2":"111.250","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"221.66666666666669","cy":"111.25","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"235.67","y":"101.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/CP2_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"258.750","x2":"467.500","y2":"258.750","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"264.75","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"246.250","y1":"332.500","x2":"393.750","y2":"37.500","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"221.66666666666669","cy":"111.25","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"235.67","y":"101.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"}],"figures/CP3_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"160.417","x2":"467.500","y2":"160.417","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"166.42","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"295.417","y1":"332.500","x2":"295.417","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"295.42","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"122.91666666666666","fill":"none","stroke":"#00716b","stroke-width":"2.6"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"393.750","y2":"86.667","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"221.667","y2":"111.250","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"line","x1":"320.000","y1":"185.000","x2":"418.333","y2":"258.750","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"5 5"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"221.66666666666669","cy":"111.25","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"235.67","y":"101.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"Q"},{"tag":"circle","cx":"418.3333333333333","cy":"258.75","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"432.33","y":"248.75","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"R"},{"tag":"circle","cx":"320.0","cy":"185.0","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"175.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/CP3_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"160.417","x2":"467.500","y2":"160.417","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"166.42","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"295.417","y1":"332.500","x2":"295.417","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"295.42","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"393.75","cy":"86.66666666666667","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"221.66666666666669","cy":"111.25","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"235.67","y":"101.25","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"Q"},{"tag":"circle","cx":"418.3333333333333","cy":"258.75","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"432.33","y":"248.75","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"R"}],"figures/D2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"98.750","y1":"185.000","x2":"541.250","y2":"185.000","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"556.25","y":"191.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"polyline","points":"172.500,295.625 172.992,294.643 173.483,293.665 173.975,292.690 174.467,291.718 174.958,290.749 175.450,289.784 175.942,288.822 176.433,287.863 176.925,286.908 177.417,285.956 177.908,285.007 178.400,284.061 178.892,283.119 179.383,282.180 179.875,281.244 180.367,280.311 180.858,279.382 181.350,278.456 181.842,277.533 182.333,276.614 182.825,275.698 183.317,274.785 183.808,273.875 184.300,272.969 184.792,272.066 185.283,271.166 185.775,270.270 186.267,269.377 186.758,268.487 187.250,267.600 187.742,266.717 188.233,265.837 188.725,264.960 189.217,264.086 189.708,263.216 190.200,262.349 190.692,261.485 191.183,260.625 191.675,259.768 192.167,258.914 192.658,258.063 193.150,257.216 193.642,256.372 194.133,255.531 194.625,254.694 195.117,253.860 195.608,253.029 196.100,252.201 196.592,251.377 197.083,250.556 197.575,249.738 198.067,248.923 198.558,248.112 199.050,247.304 199.542,246.499 200.033,245.698 200.525,244.900 201.017,244.105 201.508,243.313 202.000,242.525 202.492,241.740 202.983,240.958 203.475,240.180 203.967,239.405 204.458,238.633 204.950,237.864 205.442,237.099 205.933,236.337 206.425,235.578 206.917,234.822 207.408,234.070 207.900,233.321 208.392,232.575 208.883,231.833 209.375,231.094 209.867,230.358 210.358,229.625 210.850,228.896 211.342,228.170 211.833,227.447 212.325,226.728 212.817,226.012 213.308,225.299 213.800,224.589 214.292,223.883 214.783,223.180 215.275,222.480 215.767,221.783 216.258,221.090 216.750,220.400 217.242,219.713 217.733,219.030 218.225,218.350 218.717,217.673 219.208,216.999 219.700,216.329 220.192,215.662 220.683,214.998 221.175,214.338 221.667,213.681 222.158,213.027 222.650,212.376 223.142,211.729 223.633,211.085 224.125,210.444 224.617,209.806 225.108,209.172 225.600,208.541 226.092,207.913 226.583,207.289 227.075,206.668 227.567,206.050 228.058,205.435 228.550,204.824 229.042,204.216 229.533,203.611 230.025,203.010 230.517,202.412 231.008,201.817 231.500,201.225 231.992,200.637 232.483,200.052 232.975,199.470 233.467,198.891 233.958,198.316 234.450,197.744 234.942,197.175 235.433,196.610 235.925,196.048 236.417,195.489 236.908,194.933 237.400,194.381 237.892,193.832 238.383,193.286 238.875,192.744 239.367,192.205 239.858,191.669 240.350,191.136 240.842,190.607 241.333,190.081 241.825,189.558 242.317,189.038 242.808,188.522 243.300,188.009 243.792,187.499 244.283,186.993 244.775,186.490 245.267,185.990 245.758,185.493 246.250,185.000 246.742,184.510 247.233,184.023 247.725,183.540 248.217,183.060 248.708,182.583 249.200,182.109 249.692,181.639 250.183,181.172 250.675,180.708 251.167,180.247 251.658,179.790 252.150,179.336 252.642,178.885 253.133,178.438 253.625,177.994 254.117,177.553 254.608,177.115 255.100,176.681 255.592,176.250 256.083,175.822 256.575,175.398 257.067,174.977 257.558,174.559 258.050,174.144 258.542,173.733 259.033,173.325 259.525,172.920 260.017,172.518 260.508,172.120 261.000,171.725 261.492,171.333 261.983,170.945 262.475,170.560 262.967,170.178 263.458,169.799 263.950,169.424 264.442,169.052 264.933,168.683 265.425,168.318 265.917,167.956 266.408,167.597 266.900,167.241 267.392,166.889 267.883,166.540 268.375,166.194 268.867,165.851 269.358,165.512 269.850,165.176 270.342,164.843 270.833,164.514 271.325,164.188 271.817,163.865 272.308,163.545 272.800,163.229 273.292,162.916 273.783,162.606 274.275,162.300 274.767,161.997 275.258,161.697 275.750,161.400 276.242,161.107 276.733,160.817 277.225,160.530 277.717,160.246 278.208,159.966 278.700,159.689 279.192,159.415 279.683,159.145 280.175,158.878 280.667,158.614 281.158,158.353 281.650,158.096 282.142,157.842 282.633,157.591 283.125,157.344 283.617,157.100 284.108,156.859 284.600,156.621 285.092,156.387 285.583,156.156 286.075,155.928 286.567,155.703 287.058,155.482 287.550,155.264 288.042,155.049 288.533,154.838 289.025,154.630 289.517,154.425 290.008,154.223 290.500,154.025 290.992,153.830 291.483,153.638 291.975,153.450 292.467,153.265 292.958,153.083 293.450,152.904 293.942,152.729 294.433,152.557 294.925,152.388 295.417,152.222 295.908,152.060 296.400,151.901 296.892,151.745 297.383,151.593 297.875,151.444 298.367,151.298 298.858,151.155 299.350,151.016 299.842,150.880 300.333,150.747 300.825,150.618 301.317,150.492 301.808,150.369 302.300,150.249 302.792,150.133 303.283,150.020 303.775,149.910 304.267,149.803 304.758,149.700 305.250,149.600 305.742,149.503 306.233,149.410 306.725,149.320 307.217,149.233 307.708,149.149 308.200,149.069 308.692,148.992 309.183,148.918 309.675,148.848 310.167,148.781 310.658,148.717 311.150,148.656 311.642,148.599 312.133,148.545 312.625,148.494 313.117,148.446 313.608,148.402 314.100,148.361 314.592,148.323 315.083,148.289 315.575,148.258 316.067,148.230 316.558,148.205 317.050,148.184 317.542,148.166 318.033,148.151 318.525,148.140 319.017,148.132 319.508,148.127 320.000,148.125 320.492,148.127 320.983,148.132 321.475,148.140 321.967,148.151 322.458,148.166 322.950,148.184 323.442,148.205 323.933,148.230 324.425,148.258 324.917,148.289 325.408,148.323 325.900,148.361 326.392,148.402 326.883,148.446 327.375,148.494 327.867,148.545 328.358,148.599 328.850,148.656 329.342,148.717 329.833,148.781 330.325,148.848 330.817,148.918 331.308,148.992 331.800,149.069 332.292,149.149 332.783,149.233 333.275,149.320 333.767,149.410 334.258,149.503 334.750,149.600 335.242,149.700 335.733,149.803 336.225,149.910 336.717,150.020 337.208,150.133 337.700,150.249 338.192,150.369 338.683,150.492 339.175,150.618 339.667,150.747 340.158,150.880 340.650,151.016 341.142,151.155 341.633,151.298 342.125,151.444 342.617,151.593 343.108,151.745 343.600,151.901 344.092,152.060 344.583,152.222 345.075,152.388 345.567,152.557 346.058,152.729 346.550,152.904 347.042,153.083 347.533,153.265 348.025,153.450 348.517,153.638 349.008,153.830 349.500,154.025 349.992,154.223 350.483,154.425 350.975,154.630 351.467,154.838 351.958,155.049 352.450,155.264 352.942,155.482 353.433,155.703 353.925,155.928 354.417,156.156 354.908,156.387 355.400,156.621 355.892,156.859 356.383,157.100 356.875,157.344 357.367,157.591 357.858,157.842 358.350,158.096 358.842,158.353 359.333,158.614 359.825,158.878 360.317,159.145 360.808,159.415 361.300,159.689 361.792,159.966 362.283,160.246 362.775,160.530 363.267,160.817 363.758,161.107 364.250,161.400 364.742,161.697 365.233,161.997 365.725,162.300 366.217,162.606 366.708,162.916 367.200,163.229 367.692,163.545 368.183,163.865 368.675,164.188 369.167,164.514 369.658,164.843 370.150,165.176 370.642,165.512 371.133,165.851 371.625,166.194 372.117,166.540 372.608,166.889 373.100,167.241 373.592,167.597 374.083,167.956 374.575,168.318 375.067,168.683 375.558,169.052 376.050,169.424 376.542,169.799 377.033,170.178 377.525,170.560 378.017,170.945 378.508,171.333 379.000,171.725 379.492,172.120 379.983,172.518 380.475,172.920 380.967,173.325 381.458,173.733 381.950,174.144 382.442,174.559 382.933,174.977 383.425,175.398 383.917,175.822 384.408,176.250 384.900,176.681 385.392,177.115 385.883,177.553 386.375,177.994 386.867,178.438 387.358,178.885 387.850,179.336 388.342,179.790 388.833,180.247 389.325,180.708 389.817,181.172 390.308,181.639 390.800,182.109 391.292,182.583 391.783,183.060 392.275,183.540 392.767,184.023 393.258,184.510 393.750,185.000 394.242,185.493 394.733,185.990 395.225,186.490 395.717,186.993 396.208,187.499 396.700,188.009 397.192,188.522 397.683,189.038 398.175,189.558 398.667,190.081 399.158,190.607 399.650,191.136 400.142,191.669 400.633,192.205 401.125,192.744 401.617,193.286 402.108,193.832 402.600,194.381 403.092,194.933 403.583,195.489 404.075,196.048 404.567,196.610 405.058,197.175 405.550,197.744 406.042,198.316 406.533,198.891 407.025,199.470 407.517,200.052 408.008,200.637 408.500,201.225 408.992,201.817 409.483,202.412 409.975,203.010 410.467,203.611 410.958,204.216 411.450,204.824 411.942,205.435 412.433,206.050 412.925,206.668 413.417,207.289 413.908,207.913 414.400,208.541 414.892,209.172 415.383,209.806 415.875,210.444 416.367,211.085 416.858,211.729 417.350,212.376 417.842,213.027 418.333,213.681 418.825,214.338 419.317,214.998 419.808,215.662 420.300,216.329 420.792,216.999 421.283,217.673 421.775,218.350 422.267,219.030 422.758,219.713 423.250,220.400 423.742,221.090 424.233,221.783 424.725,222.480 425.217,223.180 425.708,223.883 426.200,224.589 426.692,225.299 427.183,226.012 427.675,226.728 428.167,227.447 428.658,228.170 429.150,228.896 429.642,229.625 430.133,230.358 430.625,231.094 431.117,231.833 431.608,232.575 432.100,233.321 432.592,234.070 433.083,234.822 433.575,235.578 434.067,236.337 434.558,237.099 435.050,237.864 435.542,238.633 436.033,239.405 436.525,240.180 437.017,240.958 437.508,241.740 438.000,242.525 438.492,243.313 438.983,244.105 439.475,244.900 439.967,245.698 440.458,246.499 440.950,247.304 441.442,248.112 441.933,248.923 442.425,249.738 442.917,250.556 443.408,251.377 443.900,252.201 444.392,253.029 444.883,253.860 445.375,254.694 445.867,255.531 446.358,256.372 446.850,257.216 447.342,258.063 447.833,258.914 448.325,259.768 448.817,260.625 449.308,261.485 449.800,262.349 450.292,263.216 450.783,264.086 451.275,264.960 451.767,265.837 452.258,266.717 452.750,267.600 453.242,268.487 453.733,269.377 454.225,270.270 454.717,271.166 455.208,272.066 455.700,272.969 456.192,273.875 456.683,274.785 457.175,275.698 457.667,276.614 458.158,277.533 458.650,278.456 459.142,279.382 459.633,280.311 460.125,281.244 460.617,282.180 461.108,283.119 461.600,284.061 462.092,285.007 462.583,285.956 463.075,286.908 463.567,287.863 464.058,288.822 464.550,289.784 465.042,290.749 465.533,291.718 466.025,292.690 466.517,293.665 467.008,294.643 467.500,295.625","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"line","x1":"246.250","y1":"185.000","x2":"393.750","y2":"185.000","stroke":"#be481f","stroke-width":"5","stroke-dasharray":"none"},{"tag":"circle","cx":"246.25","cy":"185.0","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"circle","cx":"393.75","cy":"185.0","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"}],"figures/D5_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"283.333","x2":"467.500","y2":"283.333","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"289.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"221.667","y1":"332.500","x2":"221.667","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"221.67","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"polyline","points":"221.667,86.667 221.994,87.976 222.322,89.280 222.650,90.580 222.978,91.876 223.306,93.168 223.633,94.455 223.961,95.737 224.289,97.016 224.617,98.290 224.944,99.559 225.272,100.824 225.600,102.085 225.928,103.342 226.256,104.594 226.583,105.842 226.911,107.085 227.239,108.324 227.567,109.559 227.894,110.789 228.222,112.015 228.550,113.236 228.878,114.453 229.206,115.666 229.533,116.875 229.861,118.079 230.189,119.278 230.517,120.474 230.844,121.665 231.172,122.851 231.500,124.033 231.828,125.211 232.156,126.385 232.483,127.554 232.811,128.718 233.139,129.879 233.467,131.035 233.794,132.186 234.122,133.333 234.450,134.476 234.778,135.615 235.106,136.749 235.433,137.879 235.761,139.004 236.089,140.125 236.417,141.242 236.744,142.354 237.072,143.462 237.400,144.565 237.728,145.664 238.056,146.759 238.383,147.850 238.711,148.936 239.039,150.017 239.367,151.095 239.694,152.168 240.022,153.236 240.350,154.300 240.678,155.360 241.006,156.416 241.333,157.467 241.661,158.513 241.989,159.556 242.317,160.594 242.644,161.627 242.972,162.656 243.300,163.681 243.628,164.702 243.956,165.718 244.283,166.730 244.611,167.737 244.939,168.740 245.267,169.739 245.594,170.733 245.922,171.723 246.250,172.708 246.578,173.689 246.906,174.666 247.233,175.639 247.561,176.607 247.889,177.570 248.217,178.530 248.544,179.485 248.872,180.435 249.200,181.381 249.528,182.323 249.856,183.261 250.183,184.194 250.511,185.122 250.839,186.047 251.167,186.967 251.494,187.882 251.822,188.793 252.150,189.700 252.478,190.603 252.806,191.501 253.133,192.395 253.461,193.284 253.789,194.169 254.117,195.050 254.444,195.926 254.772,196.798 255.100,197.665 255.428,198.528 255.756,199.387 256.083,200.242 256.411,201.092 256.739,201.937 257.067,202.779 257.394,203.616 257.722,204.448 258.050,205.276 258.378,206.100 258.706,206.920 259.033,207.735 259.361,208.545 259.689,209.352 260.017,210.154 260.344,210.951 260.672,211.744 261.000,212.533 261.328,213.318 261.656,214.098 261.983,214.874 262.311,215.645 262.639,216.412 262.967,217.175 263.294,217.933 263.622,218.687 263.950,219.436 264.278,220.181 264.606,220.922 264.933,221.659 265.261,222.391 265.589,223.118 265.917,223.842 266.244,224.561 266.572,225.275 266.900,225.985 267.228,226.691 267.556,227.393 267.883,228.090 268.211,228.782 268.539,229.471 268.867,230.155 269.194,230.834 269.522,231.509 269.850,232.180 270.178,232.847 270.506,233.509 270.833,234.167 271.161,234.820 271.489,235.469 271.817,236.114 272.144,236.754 272.472,237.390 272.800,238.021 273.128,238.648 273.456,239.271 273.783,239.890 274.111,240.504 274.439,241.113 274.767,241.719 275.094,242.320 275.422,242.916 275.750,243.508 276.078,244.096 276.406,244.680 276.733,245.259 277.061,245.833 277.389,246.404 277.717,246.970 278.044,247.531 278.372,248.088 278.700,248.641 279.028,249.190 279.356,249.734 279.683,250.274 280.011,250.809 280.339,251.340 280.667,251.867 280.994,252.389 281.322,252.907 281.650,253.420 281.978,253.929 282.306,254.434 282.633,254.935 282.961,255.431 283.289,255.922 283.617,256.410 283.944,256.893 284.272,257.371 284.600,257.845 284.928,258.315 285.256,258.781 285.583,259.242 285.911,259.698 286.239,260.151 286.567,260.599 286.894,261.042 287.222,261.481 287.550,261.916 287.878,262.347 288.206,262.773 288.533,263.195 288.861,263.612 289.189,264.025 289.517,264.434 289.844,264.838 290.172,265.238 290.500,265.633 290.828,266.024 291.156,266.411 291.483,266.794 291.811,267.172 292.139,267.545 292.467,267.915 292.794,268.280 293.122,268.640 293.450,268.996 293.778,269.348 294.106,269.696 294.433,270.039 294.761,270.377 295.089,270.712 295.417,271.042 295.744,271.367 296.072,271.688 296.400,272.005 296.728,272.318 297.056,272.626 297.383,272.930 297.711,273.229 298.039,273.524 298.367,273.815 298.694,274.101 299.022,274.383 299.350,274.660 299.678,274.933 300.006,275.202 300.333,275.467 300.661,275.727 300.989,275.982 301.317,276.234 301.644,276.481 301.972,276.723 302.300,276.961 302.628,277.195 302.956,277.425 303.283,277.650 303.611,277.870 303.939,278.087 304.267,278.299 304.594,278.506 304.922,278.709 305.250,278.908 305.578,279.103 305.906,279.293 306.233,279.479 306.561,279.660 306.889,279.837 307.217,280.010 307.544,280.178 307.872,280.342 308.200,280.501 308.528,280.656 308.856,280.807 309.183,280.954 309.511,281.096 309.839,281.233 310.167,281.367 310.494,281.496 310.822,281.620 311.150,281.740 311.478,281.856 311.806,281.968 312.133,282.075 312.461,282.177 312.789,282.276 313.117,282.370 313.444,282.459 313.772,282.544 314.100,282.625 314.428,282.702 314.756,282.774 315.083,282.842 315.411,282.905 315.739,282.964 316.067,283.019 316.394,283.069 316.722,283.115 317.050,283.156 317.378,283.193 317.706,283.226 318.033,283.255 318.361,283.279 318.689,283.298 319.017,283.314 319.344,283.325 319.672,283.331 320.000,283.333 320.328,283.331 320.656,283.325 320.983,283.314 321.311,283.298 321.639,283.279 321.967,283.255 322.294,283.226 322.622,283.193 322.950,283.156 323.278,283.115 323.606,283.069 323.933,283.019 324.261,282.964 324.589,282.905 324.917,282.842 325.244,282.774 325.572,282.702 325.900,282.625 326.228,282.544 326.556,282.459 326.883,282.370 327.211,282.276 327.539,282.177 327.867,282.075 328.194,281.968 328.522,281.856 328.850,281.740 329.178,281.620 329.506,281.496 329.833,281.367 330.161,281.233 330.489,281.096 330.817,280.954 331.144,280.807 331.472,280.656 331.800,280.501 332.128,280.342 332.456,280.178 332.783,280.010 333.111,279.837 333.439,279.660 333.767,279.479 334.094,279.293 334.422,279.103 334.750,278.908 335.078,278.709 335.406,278.506 335.733,278.299 336.061,278.087 336.389,277.870 336.717,277.650 337.044,277.425 337.372,277.195 337.700,276.961 338.028,276.723 338.356,276.481 338.683,276.234 339.011,275.982 339.339,275.727 339.667,275.467 339.994,275.202 340.322,274.933 340.650,274.660 340.978,274.383 341.306,274.101 341.633,273.815 341.961,273.524 342.289,273.229 342.617,272.930 342.944,272.626 343.272,272.318 343.600,272.005 343.928,271.688 344.256,271.367 344.583,271.042 344.911,270.712 345.239,270.377 345.567,270.039 345.894,269.696 346.222,269.348 346.550,268.996 346.878,268.640 347.206,268.280 347.533,267.915 347.861,267.545 348.189,267.172 348.517,266.794 348.844,266.411 349.172,266.024 349.500,265.633 349.828,265.238 350.156,264.838 350.483,264.434 350.811,264.025 351.139,263.612 351.467,263.195 351.794,262.773 352.122,262.347 352.450,261.916 352.778,261.481 353.106,261.042 353.433,260.599 353.761,260.151 354.089,259.698 354.417,259.242 354.744,258.781 355.072,258.315 355.400,257.845 355.728,257.371 356.056,256.893 356.383,256.410 356.711,255.922 357.039,255.431 357.367,254.935 357.694,254.434 358.022,253.929 358.350,253.420 358.678,252.907 359.006,252.389 359.333,251.867 359.661,251.340 359.989,250.809 360.317,250.274 360.644,249.734 360.972,249.190 361.300,248.641 361.628,248.088 361.956,247.531 362.283,246.970 362.611,246.404 362.939,245.833 363.267,245.259 363.594,244.680 363.922,244.096 364.250,243.508 364.578,242.916 364.906,242.320 365.233,241.719 365.561,241.113 365.889,240.504 366.217,239.890 366.544,239.271 366.872,238.648 367.200,238.021 367.528,237.390 367.856,236.754 368.183,236.114 368.511,235.469 368.839,234.820 369.167,234.167 369.494,233.509 369.822,232.847 370.150,232.180 370.478,231.509 370.806,230.834 371.133,230.155 371.461,229.471 371.789,228.782 372.117,228.090 372.444,227.393 372.772,226.691 373.100,225.985 373.428,225.275 373.756,224.561 374.083,223.842 374.411,223.118 374.739,222.391 375.067,221.659 375.394,220.922 375.722,220.181 376.050,219.436 376.378,218.687 376.706,217.933 377.033,217.175 377.361,216.412 377.689,215.645 378.017,214.874 378.344,214.098 378.672,213.318 379.000,212.533 379.328,211.744 379.656,210.951 379.983,210.154 380.311,209.352 380.639,208.545 380.967,207.735 381.294,206.920 381.622,206.100 381.950,205.276 382.278,204.448 382.606,203.616 382.933,202.779 383.261,201.937 383.589,201.092 383.917,200.242 384.244,199.387 384.572,198.528 384.900,197.665 385.228,196.798 385.556,195.926 385.883,195.050 386.211,194.169 386.539,193.284 386.867,192.395 387.194,191.501 387.522,190.603 387.850,189.700 388.178,188.793 388.506,187.882 388.833,186.967 389.161,186.047 389.489,185.122 389.817,184.194 390.144,183.261 390.472,182.323 390.800,181.381 391.128,180.435 391.456,179.485 391.783,178.530 392.111,177.570 392.439,176.607 392.767,175.639 393.094,174.666 393.422,173.689 393.750,172.708 394.078,171.723 394.406,170.733 394.733,169.739 395.061,168.740 395.389,167.737 395.717,166.730 396.044,165.718 396.372,164.702 396.700,163.681 397.028,162.656 397.356,161.627 397.683,160.594 398.011,159.556 398.339,158.513 398.667,157.467 398.994,156.416 399.322,155.360 399.650,154.300 399.978,153.236 400.306,152.168 400.633,151.095 400.961,150.017 401.289,148.936 401.617,147.850 401.944,146.759 402.272,145.664 402.600,144.565 402.928,143.462 403.256,142.354 403.583,141.242 403.911,140.125 404.239,139.004 404.567,137.879 404.894,136.749 405.222,135.615 405.550,134.476 405.878,133.333 406.206,132.186 406.533,131.035 406.861,129.879 407.189,128.718 407.517,127.554 407.844,126.385 408.172,125.211 408.500,124.033 408.828,122.851 409.156,121.665 409.483,120.474 409.811,119.278 410.139,118.079 410.467,116.875 410.794,115.666 411.122,114.453 411.450,113.236 411.778,112.015 412.106,110.789 412.433,109.559 412.761,108.324 413.089,107.085 413.417,105.842 413.744,104.594 414.072,103.342 414.400,102.085 414.728,100.824 415.056,99.559 415.383,98.290 415.711,97.016 416.039,95.737 416.367,94.455 416.694,93.168 417.022,91.876 417.350,90.580 417.678,89.280 418.006,87.976 418.333,86.667","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"circle","cx":"320.0","cy":"283.3333333333333","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"273.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"T"}],"figures/DC4_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"274.615","y1":"309.808","x2":"365.385","y2":"309.808","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"380.38","y":"315.81","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"297.308","y1":"332.500","x2":"297.308","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"297.31","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"285.962","y1":"332.500","x2":"359.712","y2":"37.500","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"320.0","cy":"196.34615384615384","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"186.35","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"342.6923076923077","cy":"105.57692307692307","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"356.69","y":"95.58","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"Q"}],"figures/DC4_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"274.615","y1":"309.808","x2":"365.385","y2":"309.808","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"380.38","y":"315.81","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"297.308","y1":"332.500","x2":"297.308","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"297.31","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"320.0","cy":"196.34615384615384","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"186.35","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"342.6923076923077","cy":"105.57692307692307","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"356.69","y":"95.58","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"Q"}],"figures/E2_2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"226.136","y1":"278.864","x2":"413.864","y2":"278.864","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"428.86","y":"284.86","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"252.955","y1":"332.500","x2":"252.955","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"252.95","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"polyline","points":"252.955,198.409 253.178,199.301 253.402,200.190 253.625,201.074 253.848,201.955 254.072,202.832 254.295,203.706 254.519,204.575 254.742,205.441 254.966,206.304 255.189,207.162 255.413,208.017 255.636,208.868 255.860,209.716 256.083,210.559 256.307,211.399 256.530,212.235 256.754,213.068 256.977,213.897 257.201,214.722 257.424,215.543 257.648,216.361 257.871,217.174 258.095,217.985 258.318,218.791 258.542,219.594 258.765,220.393 258.989,221.188 259.212,221.979 259.436,222.767 259.659,223.551 259.883,224.331 260.106,225.108 260.330,225.881 260.553,226.650 260.777,227.416 261.000,228.177 261.223,228.935 261.447,229.690 261.670,230.440 261.894,231.187 262.117,231.930 262.341,232.669 262.564,233.405 262.788,234.137 263.011,234.865 263.235,235.590 263.458,236.310 263.682,237.027 263.905,237.741 264.129,238.450 264.352,239.156 264.576,239.858 264.799,240.556 265.023,241.251 265.246,241.942 265.470,242.629 265.693,243.313 265.917,243.993 266.140,244.669 266.364,245.341 266.587,246.010 266.811,246.674 267.034,247.336 267.258,247.993 267.481,248.647 267.705,249.297 267.928,249.943 268.152,250.585 268.375,251.224 268.598,251.859 268.822,252.491 269.045,253.118 269.269,253.742 269.492,254.362 269.716,254.979 269.939,255.591 270.163,256.200 270.386,256.806 270.610,257.407 270.833,258.005 271.057,258.599 271.280,259.190 271.504,259.776 271.727,260.359 271.951,260.938 272.174,261.514 272.398,262.086 272.621,262.654 272.845,263.218 273.068,263.778 273.292,264.335 273.515,264.888 273.739,265.438 273.962,265.983 274.186,266.525 274.409,267.064 274.633,267.598 274.856,268.129 275.080,268.656 275.303,269.179 275.527,269.699 275.750,270.215 275.973,270.727 276.197,271.235 276.420,271.740 276.644,272.241 276.867,272.738 277.091,273.232 277.314,273.722 277.538,274.208 277.761,274.690 277.985,275.169 278.208,275.644 278.432,276.115 278.655,276.582 278.879,277.046 279.102,277.506 279.326,277.962 279.549,278.415 279.773,278.864 279.996,279.309 280.220,279.750 280.443,280.188 280.667,280.622 280.890,281.052 281.114,281.478 281.337,281.901 281.561,282.320 281.784,282.736 282.008,283.147 282.231,283.555 282.455,283.959 282.678,284.360 282.902,284.756 283.125,285.149 283.348,285.538 283.572,285.924 283.795,286.306 284.019,286.684 284.242,287.058 284.466,287.429 284.689,287.796 284.913,288.159 285.136,288.518 285.360,288.874 285.583,289.226 285.807,289.574 286.030,289.919 286.254,290.260 286.477,290.597 286.701,290.930 286.924,291.260 287.148,291.586 287.371,291.908 287.595,292.226 287.818,292.541 288.042,292.852 288.265,293.159 288.489,293.463 288.712,293.763 288.936,294.059 289.159,294.351 289.383,294.640 289.606,294.925 289.830,295.206 290.053,295.483 290.277,295.757 290.500,296.027 290.723,296.294 290.947,296.556 291.170,296.815 291.394,297.070 291.617,297.322 291.841,297.569 292.064,297.813 292.288,298.054 292.511,298.290 292.735,298.523 292.958,298.752 293.182,298.977 293.405,299.199 293.629,299.417 293.852,299.631 294.076,299.841 294.299,300.048 294.523,300.251 294.746,300.450 294.970,300.646 295.193,300.838 295.417,301.026 295.640,301.210 295.864,301.391 296.087,301.568 296.311,301.741 296.534,301.911 296.758,302.076 296.981,302.238 297.205,302.397 297.428,302.551 297.652,302.702 297.875,302.849 298.098,302.993 298.322,303.132 298.545,303.268 298.769,303.400 298.992,303.529 299.216,303.654 299.439,303.775 299.663,303.892 299.886,304.006 300.110,304.116 300.333,304.222 300.557,304.324 300.780,304.423 301.004,304.518 301.227,304.609 301.451,304.697 301.674,304.780 301.898,304.861 302.121,304.937 302.345,305.010 302.568,305.078 302.792,305.144 303.015,305.205 303.239,305.263 303.462,305.317 303.686,305.367 303.909,305.414 304.133,305.456 304.356,305.496 304.580,305.531 304.803,305.563 305.027,305.591 305.250,305.615 305.473,305.635 305.697,305.652 305.920,305.665 306.144,305.674 306.367,305.680 306.591,305.682 306.814,305.680 307.038,305.674 307.261,305.665 307.485,305.652 307.708,305.635 307.932,305.615 308.155,305.591 308.379,305.563 308.602,305.531 308.826,305.496 309.049,305.456 309.273,305.414 309.496,305.367 309.720,305.317 309.943,305.263 310.167,305.205 310.390,305.144 310.614,305.078 310.837,305.010 311.061,304.937 311.284,304.861 311.508,304.780 311.731,304.697 311.955,304.609 312.178,304.518 312.402,304.423 312.625,304.324 312.848,304.222 313.072,304.116 313.295,304.006 313.519,303.892 313.742,303.775 313.966,303.654 314.189,303.529 314.413,303.400 314.636,303.268 314.860,303.132 315.083,302.993 315.307,302.849 315.530,302.702 315.754,302.551 315.977,302.397 316.201,302.238 316.424,302.076 316.648,301.911 316.871,301.741 317.095,301.568 317.318,301.391 317.542,301.210 317.765,301.026 317.989,300.838 318.212,300.646 318.436,300.450 318.659,300.251 318.883,300.048 319.106,299.841 319.330,299.631 319.553,299.417 319.777,299.199 320.000,298.977 320.223,298.752 320.447,298.523 320.670,298.290 320.894,298.054 321.117,297.813 321.341,297.569 321.564,297.322 321.788,297.070 322.011,296.815 322.235,296.556 322.458,296.294 322.682,296.027 322.905,295.757 323.129,295.483 323.352,295.206 323.576,294.925 323.799,294.640 324.023,294.351 324.246,294.059 324.470,293.763 324.693,293.463 324.917,293.159 325.140,292.852 325.364,292.541 325.587,292.226 325.811,291.908 326.034,291.586 326.258,291.260 326.481,290.930 326.705,290.597 326.928,290.260 327.152,289.919 327.375,289.574 327.598,289.226 327.822,288.874 328.045,288.518 328.269,288.159 328.492,287.796 328.716,287.429 328.939,287.058 329.163,286.684 329.386,286.306 329.610,285.924 329.833,285.538 330.057,285.149 330.280,284.756 330.504,284.360 330.727,283.959 330.951,283.555 331.174,283.147 331.398,282.736 331.621,282.320 331.845,281.901 332.068,281.478 332.292,281.052 332.515,280.622 332.739,280.188 332.962,279.750 333.186,279.309 333.409,278.864 333.633,278.415 333.856,277.962 334.080,277.506 334.303,277.046 334.527,276.582 334.750,276.115 334.973,275.644 335.197,275.169 335.420,274.690 335.644,274.208 335.867,273.722 336.091,273.232 336.314,272.738 336.538,272.241 336.761,271.740 336.985,271.235 337.208,270.727 337.432,270.215 337.655,269.699 337.879,269.179 338.102,268.656 338.326,268.129 338.549,267.598 338.773,267.064 338.996,266.525 339.220,265.983 339.443,265.438 339.667,264.888 339.890,264.335 340.114,263.778 340.337,263.218 340.561,262.654 340.784,262.086 341.008,261.514 341.231,260.938 341.455,260.359 341.678,259.776 341.902,259.190 342.125,258.599 342.348,258.005 342.572,257.407 342.795,256.806 343.019,256.200 343.242,255.591 343.466,254.979 343.689,254.362 343.913,253.742 344.136,253.118 344.360,252.491 344.583,251.859 344.807,251.224 345.030,250.585 345.254,249.943 345.477,249.297 345.701,248.647 345.924,247.993 346.148,247.336 346.371,246.674 346.595,246.010 346.818,245.341 347.042,244.669 347.265,243.993 347.489,243.313 347.712,242.629 347.936,241.942 348.159,241.251 348.383,240.556 348.606,239.858 348.830,239.156 349.053,238.450 349.277,237.741 349.500,237.027 349.723,236.310 349.947,235.590 350.170,234.865 350.394,234.137 350.617,233.405 350.841,232.669 351.064,231.930 351.288,231.187 351.511,230.440 351.735,229.690 351.958,228.935 352.182,228.177 352.405,227.416 352.629,226.650 352.852,225.881 353.076,225.108 353.299,224.331 353.523,223.551 353.746,222.767 353.970,221.979 354.193,221.188 354.417,220.393 354.640,219.594 354.864,218.791 355.087,217.985 355.311,217.174 355.534,216.361 355.758,215.543 355.981,214.722 356.205,213.897 356.428,213.068 356.652,212.235 356.875,211.399 357.098,210.559 357.322,209.716 357.545,208.868 357.769,208.017 357.992,207.162 358.216,206.304 358.439,205.441 358.663,204.575 358.886,203.706 359.110,202.832 359.333,201.955 359.557,201.074 359.780,200.190 360.004,199.301 360.227,198.409 360.451,197.513 360.674,196.614 360.898,195.711 361.121,194.804 361.345,193.893 361.568,192.978 361.792,192.060 362.015,191.138 362.239,190.213 362.462,189.283 362.686,188.350 362.909,187.414 363.133,186.473 363.356,185.529 363.580,184.581 363.803,183.629 364.027,182.674 364.250,181.715 364.473,180.752 364.697,179.785 364.920,178.815 365.144,177.841 365.367,176.863 365.591,175.882 365.814,174.897 366.038,173.908 366.261,172.915 366.485,171.919 366.708,170.919 366.932,169.915 367.155,168.907 367.379,167.896 367.602,166.881 367.826,165.862 368.049,164.840 368.273,163.814 368.496,162.784 368.720,161.750 368.943,160.713 369.167,159.672 369.390,158.627 369.614,157.578 369.837,156.526 370.061,155.470 370.284,154.411 370.508,153.347 370.731,152.280 370.955,151.209 371.178,150.135 371.402,149.056 371.625,147.974 371.848,146.888 372.072,145.799 372.295,144.706 372.519,143.609 372.742,142.508 372.966,141.404 373.189,140.296 373.413,139.184 373.636,138.068 373.860,136.949 374.083,135.826 374.307,134.699 374.530,133.569 374.754,132.435 374.977,131.297 375.201,130.155 375.424,129.010 375.648,127.861 375.871,126.708 376.095,125.551 376.318,124.391 376.542,123.227 376.765,122.059 376.989,120.888 377.212,119.713 377.436,118.534 377.659,117.351 377.883,116.165 378.106,114.975 378.330,113.781 378.553,112.583 378.777,111.382 379.000,110.177 379.223,108.969 379.447,107.756 379.670,106.540 379.894,105.320 380.117,104.097 380.341,102.869 380.564,101.638 380.788,100.404 381.011,99.165 381.235,97.923 381.458,96.677 381.682,95.427 381.905,94.174 382.129,92.917 382.352,91.656 382.576,90.391 382.799,89.123 383.023,87.851 383.246,86.575 383.470,85.296 383.693,84.013 383.917,82.726 384.140,81.435 384.364,80.141 384.587,78.843 384.811,77.541 385.034,76.236 385.258,74.926 385.481,73.613 385.705,72.297 385.928,70.976 386.152,69.652 386.375,68.324 386.598,66.993 386.822,65.657 387.045,64.318","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"circle","cx":"252.95454545454544","cy":"198.4090909090909","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"266.95","y":"188.41","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"306.59090909090907","cy":"305.6818181818182","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"320.59","y":"295.68","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"360.22727272727275","cy":"198.4090909090909","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"374.23","y":"188.41","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"},{"tag":"circle","cx":"387.04545454545456","cy":"64.31818181818183","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"401.05","y":"54.32","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"D"}],"figures/E2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"197.083","y1":"135.833","x2":"442.917","y2":"135.833","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"457.92","y":"141.83","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"246.250","y1":"332.500","x2":"246.250","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"246.25","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"polyline","points":"246.250,86.667 246.496,87.649 246.742,88.628 246.988,89.606 247.233,90.580 247.479,91.553 247.725,92.522 247.971,93.490 248.217,94.455 248.463,95.417 248.708,96.377 248.954,97.335 249.200,98.290 249.446,99.242 249.692,100.192 249.938,101.140 250.183,102.085 250.429,103.028 250.675,103.968 250.921,104.906 251.167,105.842 251.413,106.775 251.658,107.705 251.904,108.633 252.150,109.559 252.396,110.482 252.642,111.402 252.887,112.321 253.133,113.236 253.379,114.150 253.625,115.060 253.871,115.969 254.117,116.875 254.363,117.778 254.608,118.679 254.854,119.578 255.100,120.474 255.346,121.367 255.592,122.258 255.838,123.147 256.083,124.033 256.329,124.917 256.575,125.798 256.821,126.677 257.067,127.554 257.312,128.428 257.558,129.299 257.804,130.168 258.050,131.035 258.296,131.899 258.542,132.760 258.788,133.620 259.033,134.476 259.279,135.331 259.525,136.182 259.771,137.032 260.017,137.879 260.262,138.723 260.508,139.565 260.754,140.405 261.000,141.242 261.246,142.076 261.492,142.908 261.738,143.738 261.983,144.565 262.229,145.390 262.475,146.212 262.721,147.032 262.967,147.850 263.212,148.665 263.458,149.477 263.704,150.287 263.950,151.095 264.196,151.900 264.442,152.702 264.688,153.503 264.933,154.300 265.179,155.096 265.425,155.888 265.671,156.679 265.917,157.467 266.163,158.252 266.408,159.035 266.654,159.816 266.900,160.594 267.146,161.369 267.392,162.142 267.637,162.913 267.883,163.681 268.129,164.447 268.375,165.210 268.621,165.971 268.867,166.730 269.113,167.486 269.358,168.239 269.604,168.990 269.850,169.739 270.096,170.485 270.342,171.228 270.587,171.970 270.833,172.708 271.079,173.445 271.325,174.178 271.571,174.910 271.817,175.639 272.062,176.365 272.308,177.089 272.554,177.811 272.800,178.530 273.046,179.246 273.292,179.960 273.538,180.672 273.783,181.381 274.029,182.088 274.275,182.792 274.521,183.494 274.767,184.194 275.012,184.891 275.258,185.585 275.504,186.277 275.750,186.967 275.996,187.654 276.242,188.338 276.488,189.021 276.733,189.700 276.979,190.378 277.225,191.052 277.471,191.725 277.717,192.395 277.962,193.062 278.208,193.727 278.454,194.390 278.700,195.050 278.946,195.707 279.192,196.362 279.438,197.015 279.683,197.665 279.929,198.313 280.175,198.958 280.421,199.601 280.667,200.242 280.913,200.880 281.158,201.515 281.404,202.148 281.650,202.779 281.896,203.407 282.142,204.032 282.387,204.656 282.633,205.276 282.879,205.895 283.125,206.510 283.371,207.124 283.617,207.735 283.863,208.343 284.108,208.949 284.354,209.553 284.600,210.154 284.846,210.752 285.092,211.348 285.337,211.942 285.583,212.533 285.829,213.122 286.075,213.708 286.321,214.292 286.567,214.874 286.812,215.453 287.058,216.029 287.304,216.603 287.550,217.175 287.796,217.744 288.042,218.310 288.288,218.875 288.533,219.436 288.779,219.996 289.025,220.552 289.271,221.107 289.517,221.659 289.762,222.208 290.008,222.755 290.254,223.300 290.500,223.842 290.746,224.381 290.992,224.918 291.238,225.453 291.483,225.985 291.729,226.515 291.975,227.042 292.221,227.567 292.467,228.090 292.712,228.610 292.958,229.127 293.204,229.642 293.450,230.155 293.696,230.665 293.942,231.172 294.188,231.678 294.433,232.180 294.679,232.681 294.925,233.178 295.171,233.674 295.417,234.167 295.663,234.657 295.908,235.145 296.154,235.631 296.400,236.114 296.646,236.594 296.892,237.072 297.137,237.548 297.383,238.021 297.629,238.492 297.875,238.960 298.121,239.426 298.367,239.890 298.613,240.351 298.858,240.809 299.104,241.265 299.350,241.719 299.596,242.170 299.842,242.618 300.087,243.065 300.333,243.508 300.579,243.950 300.825,244.388 301.071,244.825 301.317,245.259 301.562,245.690 301.808,246.119 302.054,246.546 302.300,246.970 302.546,247.391 302.792,247.810 303.038,248.227 303.283,248.641 303.529,249.053 303.775,249.462 304.021,249.869 304.267,250.274 304.512,250.676 304.758,251.075 305.004,251.472 305.250,251.867 305.496,252.259 305.742,252.648 305.988,253.036 306.233,253.420 306.479,253.803 306.725,254.182 306.971,254.560 307.217,254.935 307.462,255.307 307.708,255.677 307.954,256.045 308.200,256.410 308.446,256.772 308.692,257.132 308.938,257.490 309.183,257.845 309.429,258.198 309.675,258.548 309.921,258.896 310.167,259.242 310.413,259.585 310.658,259.925 310.904,260.263 311.150,260.599 311.396,260.932 311.642,261.262 311.887,261.591 312.133,261.916 312.379,262.240 312.625,262.560 312.871,262.879 313.117,263.195 313.363,263.508 313.608,263.819 313.854,264.128 314.100,264.434 314.346,264.737 314.592,265.038 314.837,265.337 315.083,265.633 315.329,265.927 315.575,266.218 315.821,266.507 316.067,266.794 316.312,267.078 316.558,267.359 316.804,267.638 317.050,267.915 317.296,268.189 317.542,268.460 317.788,268.730 318.033,268.996 318.279,269.261 318.525,269.522 318.771,269.782 319.017,270.039 319.262,270.293 319.508,270.545 319.754,270.795 320.000,271.042 320.246,271.286 320.492,271.528 320.738,271.768 320.983,272.005 321.229,272.240 321.475,272.472 321.721,272.702 321.967,272.930 322.212,273.155 322.458,273.377 322.704,273.597 322.950,273.815 323.196,274.030 323.442,274.242 323.688,274.453 323.933,274.660 324.179,274.866 324.425,275.068 324.671,275.269 324.917,275.467 325.163,275.662 325.408,275.855 325.654,276.046 325.900,276.234 326.146,276.419 326.392,276.602 326.637,276.783 326.883,276.961 327.129,277.137 327.375,277.310 327.621,277.481 327.867,277.650 328.113,277.816 328.358,277.979 328.604,278.140 328.850,278.299 329.096,278.455 329.342,278.608 329.587,278.760 329.833,278.908 330.079,279.055 330.325,279.198 330.571,279.340 330.817,279.479 331.062,279.615 331.308,279.749 331.554,279.881 331.800,280.010 332.046,280.136 332.292,280.260 332.538,280.382 332.783,280.501 333.029,280.618 333.275,280.732 333.521,280.844 333.767,280.954 334.012,281.061 334.258,281.165 334.504,281.267 334.750,281.367 334.996,281.464 335.242,281.558 335.488,281.651 335.733,281.740 335.979,281.828 336.225,281.912 336.471,281.995 336.717,282.075 336.962,282.152 337.208,282.227 337.454,282.300 337.700,282.370 337.946,282.437 338.192,282.502 338.438,282.565 338.683,282.625 338.929,282.683 339.175,282.738 339.421,282.791 339.667,282.842 339.913,282.890 340.158,282.935 340.404,282.978 340.650,283.019 340.896,283.057 341.142,283.092 341.387,283.126 341.633,283.156 341.879,283.185 342.125,283.210 342.371,283.234 342.617,283.255 342.863,283.273 343.108,283.289 343.354,283.303 343.600,283.314 343.846,283.322 344.092,283.328 344.337,283.332 344.583,283.333 344.829,283.332 345.075,283.328 345.321,283.322 345.567,283.314 345.812,283.303 346.058,283.289 346.304,283.273 346.550,283.255 346.796,283.234 347.042,283.210 347.288,283.185 347.533,283.156 347.779,283.126 348.025,283.092 348.271,283.057 348.517,283.019 348.762,282.978 349.008,282.935 349.254,282.890 349.500,282.842 349.746,282.791 349.992,282.738 350.238,282.683 350.483,282.625 350.729,282.565 350.975,282.502 351.221,282.437 351.467,282.370 351.712,282.300 351.958,282.227 352.204,282.152 352.450,282.075 352.696,281.995 352.942,281.912 353.188,281.828 353.433,281.740 353.679,281.651 353.925,281.558 354.171,281.464 354.417,281.367 354.663,281.267 354.908,281.165 355.154,281.061 355.400,280.954 355.646,280.844 355.892,280.732 356.137,280.618 356.383,280.501 356.629,280.382 356.875,280.260 357.121,280.136 357.367,280.010 357.613,279.881 357.858,279.749 358.104,279.615 358.350,279.479 358.596,279.340 358.842,279.198 359.087,279.055 359.333,278.908 359.579,278.760 359.825,278.608 360.071,278.455 360.317,278.299 360.562,278.140 360.808,277.979 361.054,277.816 361.300,277.650 361.546,277.481 361.792,277.310 362.038,277.137 362.283,276.961 362.529,276.783 362.775,276.602 363.021,276.419 363.267,276.234 363.512,276.046 363.758,275.855 364.004,275.662 364.250,275.467 364.496,275.269 364.742,275.068 364.988,274.866 365.233,274.660 365.479,274.453 365.725,274.242 365.971,274.030 366.217,273.815 366.462,273.597 366.708,273.377 366.954,273.155 367.200,272.930 367.446,272.702 367.692,272.472 367.938,272.240 368.183,272.005 368.429,271.768 368.675,271.528 368.921,271.286 369.167,271.042 369.413,270.795 369.658,270.545 369.904,270.293 370.150,270.039 370.396,269.782 370.642,269.522 370.887,269.261 371.133,268.996 371.379,268.730 371.625,268.460 371.871,268.189 372.117,267.915 372.363,267.638 372.608,267.359 372.854,267.078 373.100,266.794 373.346,266.507 373.592,266.218 373.837,265.927 374.083,265.633 374.329,265.337 374.575,265.038 374.821,264.737 375.067,264.434 375.312,264.128 375.558,263.819 375.804,263.508 376.050,263.195 376.296,262.879 376.542,262.560 376.787,262.240 377.033,261.916 377.279,261.591 377.525,261.262 377.771,260.932 378.017,260.599 378.262,260.263 378.508,259.925 378.754,259.585 379.000,259.242 379.246,258.896 379.492,258.548 379.738,258.198 379.983,257.845 380.229,257.490 380.475,257.132 380.721,256.772 380.967,256.410 381.212,256.045 381.458,255.677 381.704,255.307 381.950,254.935 382.196,254.560 382.442,254.182 382.688,253.803 382.933,253.420 383.179,253.036 383.425,252.648 383.671,252.259 383.917,251.867 384.163,251.472 384.408,251.075 384.654,250.676 384.900,250.274 385.146,249.869 385.392,249.462 385.637,249.053 385.883,248.641 386.129,248.227 386.375,247.810 386.621,247.391 386.867,246.970 387.113,246.546 387.358,246.119 387.604,245.690 387.850,245.259 388.096,244.825 388.342,244.388 388.587,243.950 388.833,243.508 389.079,243.065 389.325,242.618 389.571,242.170 389.817,241.719 390.062,241.265 390.308,240.809 390.554,240.351 390.800,239.890 391.046,239.426 391.292,238.960 391.538,238.492 391.783,238.021 392.029,237.548 392.275,237.072 392.521,236.594 392.767,236.114 393.012,235.631 393.258,235.145 393.504,234.657 393.750,234.167","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"circle","cx":"246.25","cy":"86.66666666666667","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"260.25","y":"76.67","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"344.5833333333333","cy":"283.3333333333333","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"358.58","y":"273.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"393.75","cy":"234.16666666666666","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"224.17","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}],"figures/E3_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"240.577","y1":"287.115","x2":"399.423","y2":"287.115","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"414.42","y":"293.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"285.962","y1":"332.500","x2":"285.962","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"285.96","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"274.615","y1":"332.500","x2":"399.423","y2":"82.885","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"polyline","points":"245.115,63.823 245.327,65.007 245.539,66.187 245.751,67.363 245.963,68.536 246.174,69.704 246.386,70.868 246.598,72.029 246.810,73.185 247.022,74.337 247.233,75.486 247.445,76.630 247.657,77.771 247.869,78.908 248.081,80.040 248.292,81.169 248.504,82.294 248.716,83.415 248.928,84.532 249.139,85.644 249.351,86.753 249.563,87.858 249.775,88.959 249.987,90.057 250.198,91.150 250.410,92.239 250.622,93.324 250.834,94.405 251.046,95.483 251.257,96.556 251.469,97.626 251.681,98.691 251.893,99.753 252.105,100.810 252.316,101.864 252.528,102.913 252.740,103.959 252.952,105.001 253.164,106.039 253.375,107.072 253.587,108.102 253.799,109.128 254.011,110.150 254.223,111.168 254.434,112.182 254.646,113.192 254.858,114.199 255.070,115.201 255.282,116.199 255.493,117.193 255.705,118.184 255.917,119.170 256.129,120.153 256.341,121.131 256.552,122.106 256.764,123.076 256.976,124.043 257.188,125.006 257.399,125.964 257.611,126.919 257.823,127.870 258.035,128.817 258.247,129.760 258.458,130.699 258.670,131.634 258.882,132.565 259.094,133.492 259.306,134.415 259.517,135.334 259.729,136.249 259.941,137.161 260.153,138.068 260.365,138.971 260.576,139.871 260.788,140.766 261.000,141.658 261.212,142.545 261.424,143.429 261.635,144.309 261.847,145.184 262.059,146.056 262.271,146.924 262.483,147.788 262.694,148.647 262.906,149.503 263.118,150.355 263.330,151.203 263.542,152.048 263.753,152.888 263.965,153.724 264.177,154.556 264.389,155.384 264.601,156.209 264.812,157.029 265.024,157.845 265.236,158.658 265.448,159.466 265.659,160.271 265.871,161.071 266.083,161.868 266.295,162.661 266.507,163.449 266.718,164.234 266.930,165.015 267.142,165.792 267.354,166.565 267.566,167.334 267.777,168.099 267.989,168.860 268.201,169.617 268.413,170.370 268.625,171.119 268.836,171.864 269.048,172.606 269.260,173.343 269.472,174.076 269.684,174.806 269.895,175.531 270.107,176.253 270.319,176.970 270.531,177.684 270.743,178.394 270.954,179.099 271.166,179.801 271.378,180.499 271.590,181.193 271.802,181.883 272.013,182.569 272.225,183.251 272.437,183.929 272.649,184.603 272.861,185.273 273.072,185.939 273.284,186.601 273.496,187.259 273.708,187.914 273.919,188.564 274.131,189.210 274.343,189.853 274.555,190.491 274.767,191.126 274.978,191.756 275.190,192.383 275.402,193.006 275.614,193.625 275.826,194.239 276.037,194.850 276.249,195.457 276.461,196.060 276.673,196.659 276.885,197.254 277.096,197.845 277.308,198.432 277.520,199.015 277.732,199.594 277.944,200.170 278.155,200.741 278.367,201.308 278.579,201.872 278.791,202.431 279.003,202.986 279.214,203.538 279.426,204.086 279.638,204.629 279.850,205.169 280.062,205.704 280.273,206.236 280.485,206.764 280.697,207.288 280.909,207.808 281.121,208.324 281.332,208.836 281.544,209.344 281.756,209.848 281.968,210.348 282.179,210.844 282.391,211.336 282.603,211.824 282.815,212.309 283.027,212.789 283.238,213.266 283.450,213.738 283.662,214.206 283.874,214.671 284.086,215.132 284.297,215.588 284.509,216.041 284.721,216.490 284.933,216.934 285.145,217.375 285.356,217.812 285.568,218.245 285.780,218.674 285.992,219.099 286.204,219.520 286.415,219.937 286.627,220.350 286.839,220.759 287.051,221.165 287.263,221.566 287.474,221.963 287.686,222.357 287.898,222.746 288.110,223.132 288.322,223.513 288.533,223.891 288.745,224.264 288.957,224.634 289.169,225.000 289.381,225.361 289.592,225.719 289.804,226.073 290.016,226.423 290.228,226.769 290.439,227.111 290.651,227.449 290.863,227.783 291.075,228.113 291.287,228.439 291.498,228.761 291.710,229.080 291.922,229.394 292.134,229.704 292.346,230.011 292.557,230.313 292.769,230.612 292.981,230.906 293.193,231.197 293.405,231.483 293.616,231.766 293.828,232.045 294.040,232.319 294.252,232.590 294.464,232.857 294.675,233.120 294.887,233.379 295.099,233.634 295.311,233.885 295.523,234.132 295.734,234.375 295.946,234.614 296.158,234.850 296.370,235.081 296.582,235.308 296.793,235.532 297.005,235.751 297.217,235.967 297.429,236.178 297.641,236.386 297.852,236.589 298.064,236.789 298.276,236.985 298.488,237.176 298.699,237.364 298.911,237.548 299.123,237.728 299.335,237.904 299.547,238.076 299.758,238.244 299.970,238.408 300.182,238.568 300.394,238.724 300.606,238.876 300.817,239.025 301.029,239.169 301.241,239.309 301.453,239.446 301.665,239.578 301.876,239.707 302.088,239.831 302.300,239.952 302.512,240.068 302.724,240.181 302.935,240.290 303.147,240.394 303.359,240.495 303.571,240.592 303.783,240.685 303.994,240.774 304.206,240.859 304.418,240.940 304.630,241.017 304.842,241.090 305.053,241.159 305.265,241.225 305.477,241.286 305.689,241.343 305.901,241.397 306.112,241.446 306.324,241.492 306.536,241.533 306.748,241.571 306.959,241.604 307.171,241.634 307.383,241.660 307.595,241.681 307.807,241.699 308.018,241.713 308.230,241.723 308.442,241.729 308.654,241.731 308.866,241.729 309.077,241.723 309.289,241.713 309.501,241.699 309.713,241.681 309.925,241.660 310.136,241.634 310.348,241.604 310.560,241.571 310.772,241.533 310.984,241.492 311.195,241.446 311.407,241.397 311.619,241.343 311.831,241.286 312.043,241.225 312.254,241.159 312.466,241.090 312.678,241.017 312.890,240.940 313.102,240.859 313.313,240.774 313.525,240.685 313.737,240.592 313.949,240.495 314.161,240.394 314.372,240.290 314.584,240.181 314.796,240.068 315.008,239.952 315.219,239.831 315.431,239.707 315.643,239.578 315.855,239.446 316.067,239.309 316.278,239.169 316.490,239.025 316.702,238.876 316.914,238.724 317.126,238.568 317.337,238.408 317.549,238.244 317.761,238.076 317.973,237.904 318.185,237.728 318.396,237.548 318.608,237.364 318.820,237.176 319.032,236.985 319.244,236.789 319.455,236.589 319.667,236.386 319.879,236.178 320.091,235.967 320.303,235.751 320.514,235.532 320.726,235.308 320.938,235.081 321.150,234.850 321.362,234.614 321.573,234.375 321.785,234.132 321.997,233.885 322.209,233.634 322.421,233.379 322.632,233.120 322.844,232.857 323.056,232.590 323.268,232.319 323.479,232.045 323.691,231.766 323.903,231.483 324.115,231.197 324.327,230.906 324.538,230.612 324.750,230.313 324.962,230.011 325.174,229.704 325.386,229.394 325.597,229.080 325.809,228.761 326.021,228.439 326.233,228.113 326.445,227.783 326.656,227.449 326.868,227.111 327.080,226.769 327.292,226.423 327.504,226.073 327.715,225.719 327.927,225.361 328.139,225.000 328.351,224.634 328.563,224.264 328.774,223.891 328.986,223.513 329.198,223.132 329.410,222.746 329.622,222.357 329.833,221.963 330.045,221.566 330.257,221.165 330.469,220.759 330.681,220.350 330.892,219.937 331.104,219.520 331.316,219.099 331.528,218.674 331.739,218.245 331.951,217.812 332.163,217.375 332.375,216.934 332.587,216.490 332.798,216.041 333.010,215.588 333.222,215.132 333.434,214.671 333.646,214.206 333.857,213.738 334.069,213.266 334.281,212.789 334.493,212.309 334.705,211.824 334.916,211.336 335.128,210.844 335.340,210.348 335.552,209.848 335.764,209.344 335.975,208.836 336.187,208.324 336.399,207.808 336.611,207.288 336.823,206.764 337.034,206.236 337.246,205.704 337.458,205.169 337.670,204.629 337.882,204.086 338.093,203.538 338.305,202.986 338.517,202.431 338.729,201.872 338.941,201.308 339.152,200.741 339.364,200.170 339.576,199.594 339.788,199.015 339.999,198.432 340.211,197.845 340.423,197.254 340.635,196.659 340.847,196.060 341.058,195.457 341.270,194.850 341.482,194.239 341.694,193.625 341.906,193.006 342.117,192.383 342.329,191.756 342.541,191.126 342.753,190.491 342.965,189.853 343.176,189.210 343.388,188.564 343.600,187.914 343.812,187.259 344.024,186.601 344.235,185.939 344.447,185.273 344.659,184.603 344.871,183.929 345.083,183.251 345.294,182.569 345.506,181.883 345.718,181.193 345.930,180.499 346.142,179.801 346.353,179.099 346.565,178.394 346.777,177.684 346.989,176.970 347.201,176.253 347.412,175.531 347.624,174.806 347.836,174.076 348.048,173.343 348.259,172.606 348.471,171.864 348.683,171.119 348.895,170.370 349.107,169.617 349.318,168.860 349.530,168.099 349.742,167.334 349.954,166.565 350.166,165.792 350.377,165.015 350.589,164.234 350.801,163.449 351.013,162.661 351.225,161.868 351.436,161.071 351.648,160.271 351.860,159.466 352.072,158.658 352.284,157.845 352.495,157.029 352.707,156.209 352.919,155.384 353.131,154.556 353.343,153.724 353.554,152.888 353.766,152.048 353.978,151.203 354.190,150.355 354.402,149.503 354.613,148.647 354.825,147.788 355.037,146.924 355.249,146.056 355.461,145.184 355.672,144.309 355.884,143.429 356.096,142.545 356.308,141.658 356.519,140.766 356.731,139.871 356.943,138.971 357.155,138.068 357.367,137.161 357.578,136.249 357.790,135.334 358.002,134.415 358.214,133.492 358.426,132.565 358.637,131.634 358.849,130.699 359.061,129.760 359.273,128.817 359.485,127.870 359.696,126.919 359.908,125.964 360.120,125.006 360.332,124.043 360.544,123.076 360.755,122.106 360.967,121.131 361.179,120.153 361.391,119.170 361.603,118.184 361.814,117.193 362.026,116.199 362.238,115.201 362.450,114.199 362.662,113.192 362.873,112.182 363.085,111.168 363.297,110.150 363.509,109.128 363.721,108.102 363.932,107.072 364.144,106.039 364.356,105.001 364.568,103.959 364.779,102.913 364.991,101.864 365.203,100.810 365.415,99.753 365.627,98.691 365.838,97.626 366.050,96.556 366.262,95.483 366.474,94.405 366.686,93.324 366.897,92.239 367.109,91.150 367.321,90.057 367.533,88.959 367.745,87.858 367.956,86.753 368.168,85.644 368.380,84.532 368.592,83.415 368.804,82.294 369.015,81.169 369.227,80.040 369.439,78.908 369.651,77.771 369.863,76.630 370.074,75.486 370.286,74.337 370.498,73.185 370.710,72.029 370.922,70.868 371.133,69.704 371.345,68.536 371.557,67.363 371.769,66.187 371.981,65.007 372.192,63.823","stroke":"#00716b","stroke-width":"2.8","fill":"none"},{"tag":"circle","cx":"331.34615384615387","cy":"219.03846153846155","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"345.35","y":"209.04","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"T"}],"figures/H2_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"266.944","x2":"467.500","y2":"266.944","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"272.94","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"172.500","y1":"321.574","x2":"467.500","y2":"124.907","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"238.056","y1":"70.278","x2":"401.944","y2":"316.111","stroke":"#00716b","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"303.6111111111111","cy":"168.61111111111111","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"317.61","y":"158.61","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"}],"figures/H2_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"266.944","x2":"467.500","y2":"266.944","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"272.94","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"270.833","y1":"332.500","x2":"270.833","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"270.83","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"172.500","y1":"321.574","x2":"467.500","y2":"124.907","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"303.6111111111111","cy":"168.61111111111111","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"317.61","y":"158.61","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"}],"figures/H3_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"151.429","y1":"248.214","x2":"488.571","y2":"248.214","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"503.57","y":"254.21","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"235.714","y1":"332.500","x2":"235.714","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"235.71","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"151.429","y1":"290.357","x2":"488.571","y2":"37.500","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"404.286","y1":"290.357","x2":"313.257","y2":"168.986","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"6 3"},{"tag":"circle","cx":"404.2857142857143","cy":"290.3571428571429","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"418.29","y":"280.36","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"313.25714285714287","cy":"168.9857142857143","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"327.26","y":"158.99","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"H"}],"figures/H3_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"151.429","y1":"248.214","x2":"488.571","y2":"248.214","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"503.57","y":"254.21","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"235.714","y1":"332.500","x2":"235.714","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"235.71","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"151.429","y1":"290.357","x2":"488.571","y2":"37.500","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"404.2857142857143","cy":"290.3571428571429","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"418.29","y":"280.36","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"}],"figures/H8_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"221.875","x2":"467.500","y2":"221.875","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"227.88","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"209.375","y1":"332.500","x2":"209.375","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"209.38","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"209.375","y1":"148.125","x2":"283.125","y2":"221.875","stroke":"#00716b","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"283.125","y1":"221.875","x2":"430.625","y2":"74.375","stroke":"#00716b","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"209.375","y1":"295.625","x2":"283.125","y2":"221.875","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"5 4"},{"tag":"line","x1":"209.375","y1":"295.625","x2":"209.375","y2":"148.125","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"3 4"},{"tag":"circle","cx":"209.375","cy":"148.125","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"223.38","y":"138.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"430.625","cy":"74.375","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"444.62","y":"64.38","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"209.375","cy":"295.625","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"223.38","y":"285.62","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A′"},{"tag":"circle","cx":"283.125","cy":"221.875","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"297.12","y":"211.88","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"}],"figures/H8_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"221.875","x2":"467.500","y2":"221.875","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"227.88","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"209.375","y1":"332.500","x2":"209.375","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"209.38","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"circle","cx":"209.375","cy":"148.125","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"223.38","y":"138.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"430.625","cy":"74.375","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"444.62","y":"64.38","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"}],"figures/H8_variant.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"172.500","y1":"148.125","x2":"467.500","y2":"148.125","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"482.50","y":"154.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"209.375","y1":"332.500","x2":"209.375","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"209.38","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"209.375","y1":"74.375","x2":"430.625","y2":"295.625","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"209.375","y1":"74.375","x2":"393.750","y2":"148.125","stroke":"#00716b","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"430.625","y1":"295.625","x2":"393.750","y2":"148.125","stroke":"#00716b","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"209.375","y1":"74.375","x2":"408.500","y2":"207.125","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"320.000","y1":"148.125","x2":"430.625","y2":"295.625","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"6 4"},{"tag":"line","x1":"320.000","y1":"148.125","x2":"467.500","y2":"148.125","stroke":"#355ca1","stroke-width":"4","stroke-dasharray":"none"},{"tag":"circle","cx":"209.375","cy":"74.375","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"223.38","y":"64.38","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"430.625","cy":"295.625","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"444.62","y":"285.62","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"393.75","cy":"148.125","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"407.75","y":"138.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"P"},{"tag":"circle","cx":"283.125","cy":"148.125","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"297.12","y":"138.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"D"},{"tag":"circle","cx":"320.0","cy":"148.125","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"334.00","y":"138.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"Q"},{"tag":"circle","cx":"408.5","cy":"207.125","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"422.50","y":"197.12","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"T"},{"tag":"text","x":"113.00","y":"48.00","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#355ca1","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x ≥ 3"}],"figures/H9_after.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"98.750","y1":"283.333","x2":"541.250","y2":"283.333","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"556.25","y":"289.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"147.917","y1":"332.500","x2":"147.917","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"147.92","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"147.917","y1":"283.333","x2":"344.583","y2":"135.833","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"344.583","y1":"135.833","x2":"492.083","y2":"234.167","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"492.083","y1":"234.167","x2":"147.917","y2":"283.333","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"147.917","y1":"283.333","x2":"276.506","y2":"90.449","stroke":"#be481f","stroke-width":"2.4","stroke-dasharray":"6 3"},{"tag":"line","x1":"276.506","y1":"90.449","x2":"344.583","y2":"135.833","stroke":"#355ca1","stroke-width":"2.4","stroke-dasharray":"6 3"},{"tag":"circle","cx":"147.91666666666669","cy":"283.3333333333333","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"161.92","y":"273.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"344.5833333333333","cy":"135.83333333333334","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"358.58","y":"125.83","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"492.0833333333333","cy":"234.16666666666666","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"506.08","y":"224.17","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"},{"tag":"circle","cx":"276.5064102564103","cy":"90.44871794871796","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"290.51","y":"80.45","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"H"}],"figures/H9_before.svg":[{"tag":"rect","width":"640","height":"370","rx":"16","fill":"#fbfcfd"},{"tag":"line","x1":"98.750","y1":"283.333","x2":"541.250","y2":"283.333","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"556.25","y":"289.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"x"},{"tag":"line","x1":"147.917","y1":"332.500","x2":"147.917","y2":"37.500","stroke":"#91a5ad","stroke-width":"1.5","stroke-dasharray":"none"},{"tag":"text","x":"147.92","y":"28.50","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"y"},{"tag":"line","x1":"147.917","y1":"283.333","x2":"344.583","y2":"135.833","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"344.583","y1":"135.833","x2":"492.083","y2":"234.167","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"line","x1":"492.083","y1":"234.167","x2":"147.917","y2":"283.333","stroke":"#173549","stroke-width":"2.4","stroke-dasharray":"none"},{"tag":"circle","cx":"147.91666666666669","cy":"283.3333333333333","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"161.92","y":"273.33","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"A"},{"tag":"circle","cx":"344.5833333333333","cy":"135.83333333333334","r":"5.2","fill":"#173549","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"358.58","y":"125.83","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"B"},{"tag":"circle","cx":"492.0833333333333","cy":"234.16666666666666","r":"5.2","fill":"#be481f","stroke":"white","stroke-width":"1.5"},{"tag":"text","x":"506.08","y":"224.17","font-size":"17","font-family":"DejaVu Sans","font-weight":"bold","fill":"#173549","text-anchor":"middle","stroke":"#fbfcfd","stroke-width":"4","paint-order":"stroke","text":"C"}]}''';
