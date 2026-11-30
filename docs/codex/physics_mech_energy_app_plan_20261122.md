# 역학과 에너지 앱 반영 — 2026-11-22 보완

## 1. 노드 ID 규칙 (P-EY- 만 사용)
| 노드 | ID | 화면 | 기록 |
|---|---|---|---|
| 개념(요점+문답, 개념 문제 8) | `P-EY-<u>-T` | EyTopicScreen 개념 | saveTheoryBest |
| 기본 문제 10 | `P-EY-<u>-B` (신설) | EyTopicScreen 연습 | savePracticeBest, 파랑별 1개, 90% 이상 환급 |
| 유형 문제 | `P-EY-<u>-P` (기존 ID 유지) | EyTopicScreen 연습 | 같음 |
| 통합 모의 | `P-EY-I-M1`, `P-EY-I-M2` (ScienceNodeKind.exam) | EyTopicScreen 모의 | savePracticeBest, 노랑별 rangeExamYellowCost(20)=10개, 확인 창, 환급 없음 |

`<u>` = 01A 01B 02A 02B 03A 03B 04A 04B 05 06. 지도 순서는 단위마다 T → B → P, 끝에 M1 → M2.

## 2. 진행 기록 보존 (MechEnergyCatalog.migrateSplitPractice)
- 예전 `-P`는 기본+유형을 한꺼번에 풀었다. `-P` 기록의 total이 지금 유형 문항 수보다 크고 `-B` 기록이 없으면 그 기록을 `-B`에 복사한다.
- `-P` 기록은 지우지 않는다. 잠금 해제(앞 노드 기록 유무)가 끊기지 않는다.
- ScienceTrainingScreen이 처음 그려진 뒤 한 번 실행한다(여러 번 실행해도 결과 같음).

## 3. 통합 모의
- 데이터: `ey_mock_i.dart` (Word `Ⅰ-M{n}` bank.json에서 생성). 20칸 × 변형 3, 선택지 5개, 오답 이유 4개.
- 지도 노드: 칸마다 변형 하나를 무작위로 골라 20문항. 그림 문항은 [도형 보기]로 연다.
- 과학 모의시험 범위 「역학과 에너지」: `ScienceExam.practicePool`이 이 존에서 `MechEnergyCatalog.examPool()`을 쓴다. 모의시험 화면은 그림·수식 조판이 없으므로 그림 없는 변형만(84문항) 넣고 수식은 `EyPlainText`로 글자 표기(√, ⁻², a/b)한다. 노랑별은 기존 규칙(2문항당 1개).

## 4. 단원 지칭
- 대화·문제·해설에서 다른 단원을 번호나 위치("다음 단원", "앞 단원", "3단원", "4A의")로만 부르지 않는다. "앞에서 배운 벡터와 힘의 합성", "뒤에서 배울 단진동"처럼 내용 이름을 쓴다.
- 테스트 `physics_ey_theory_structure_test.dart`가 이를 검사한다.
