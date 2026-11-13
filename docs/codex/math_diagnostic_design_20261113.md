# 수학 진단평가 설계안 (2026-11-13)

> 상태: 설계안(코드 수정 없음). **2026-11-13 사용자 확정: 12장의 D1~D19를 모두 확정했다**(추천안대로, D16·D18은 사용자 지정값).
> 범위: 수학만. 은설/흑설 말풍선은 넣지 않는다. 커밋·빌드·배포 없음.

---

## 1. 목표

1. 학년(시점)을 고르면 **그 이전 교과과정 전체**에서 문제를 무작위로 뽑아 한 번에 푸는 종합 진단을 만든다.
2. 결과를 **6축 육각형(레이더)** 과 **영역별 막대(띠) 그래프**로 보여 주고, 약한 영역·약한 단원을 짚는다.
3. 「이 계획으로 시작」을 누르면 약한 영역 단원이 앞쪽에 오도록 **학습계획(`lib/features/study_plan/**`) 일정**에 들어간다.
4. **트리가 늘어나도 손대지 않고 따라간다.** 문제 목록을 따로 만들지 않고, 진단을 시작할 때마다 레벨 레지스트리(`allSkillLevels`)에서 `implemented` 단원을 동적으로 모아 각 단원의 기존 생성기(`MathProblemGenerator`)로 문제를 만든다.
5. 새 단원이 영역·학년에 연결되지 않으면 **테스트가 실패해서** 바로 알 수 있게 한다.

---

## 2. 코드 조사 결과 (설계의 근거)

| 항목 | 위치 | 확인 내용 | 진단에 주는 의미 |
|---|---|---|---|
| 레벨 정의 | `lib/features/math_training/domain/grading_calculator.dart` `SkillLevelDefinition` | `id, tab, category(OperationCategory), levelNumber, gradeBand, highCourseScope, sGradeSeconds, implemented, isAdvanced, advancedOf, kind(normal/exam/mock), usesQuadraticOrHigherEquation, conceptRevised` | **학년(중1·중2…) 필드가 없다.** 학교급(`GradeBand`)과 고등 미적분의 `HighCourseScope(high2/high3)`만 있다. **난이도 필드도 없다.** 대신 단원별 시간 기준(`effectiveSGradeSeconds`, `aGradeThreshold`, `cGradeThreshold`)이 있다. |
| 탭 | `domain/math_skill_tab.dart` `MathSkillTab` | numbersAndExpressions, equations, functions, probability, geometry, sequences, matrices, sets, calculus (9개) | 탭만으로는 6축에 안 맞는다(예: 수와 식 탭 안에 사칙연산과 인수분해가 같이 있음). |
| 세부 분류 | `domain/grade_band.dart` `OperationCategory` | 약 90개 enum 값 | **축 매핑의 기본 단위로 쓰기 좋다.** Dart `switch` 식으로 매핑하면 새 enum 값이 생길 때 컴파일 오류로 누락을 막는다. |
| 레지스트리 | `data/skill_levels.dart` `allSkillLevels`, `findSkillLevel`, `levelsForTab`, `levelsForTabAndBand` | 여러 `*_levels.dart` 묶음을 펼친 목록. 학습소(`advancedAcademySkillLevels`)·실전(`practicalExamSkillLevels`)은 `allSkillLevels`에 없다. | 진단 풀 = `allSkillLevels`만. 학습소·실전은 자동 제외. |
| 학년 진도 | `domain/curriculum_progress_tree.dart` `CurriculumProgressTab` + `CurriculumProgressTree.lanesFor()` | 초등 / 중1 1·2학기 / 중2 1·2학기 / 중3 1·2학기 / 공통수학1 / 공통수학2 / 대수 / 미적분Ⅰ / 확률과 통계 / 기하. 각 탭은 교과서 중단원 `SkillTreeLane(title, levelIds)` 목록 | **학년 범위의 1차 기준으로 쓴다.** 일부 행은 ID를 직접 적었고(`_r('M-GEO',1,11)` 등), 일부는 `_byCategory`·`_byHighCourse`로 레지스트리에서 자동 수집한다. |
| 교육과정 위치 | `domain/curriculum_placement.dart` `curriculumPlacementFor(levelId)` | `course` 문자열: 「중1 수학」「중2~중3 수학」「초등 수학 (3~4학년)」「공통수학1」「미적분Ⅰ」 등 | 진도 트리에 없는 단원의 **보조 기준**(문자열 해석). 「중학교 수학」「고등학교 수학」 같은 모호한 값도 있다. |
| 해금 | `domain/math_level_progression.dart` `isMathLevelUnlocked` | 같은 탭·학교급 안에서 앞 기본 칸 클리어가 조건 | 진단은 해금과 무관하게 구현된 단원에서 출제한다(이전 과정 점검이 목적). |
| 생성기 | `data/math_problem_generator.dart` `MathProblemGenerator.generate(levelId, count, {typeId})`, `generateAsync(...)` | 동기 `generate`는 M-/H- 단원에서 파라메트릭 대체 경로. `QuizScreen`은 M-/H- 에 `generateAsync`(JSON DB)를 쓴다. 많은 단원이 `levelId.hashCode`로 시드를 고정한다. | 진단도 `generateAsync`를 써야 퀴즈와 같은 문제가 나온다. **같은 단원을 1문항만 부르면 매번 같은 문제가 나올 수 있다** → 여러 개 만들고 그중 무작위 선택. |
| 문항 | `domain/math_problem.dart` `MathProblem`, `ProblemAttempt`, `QuizSessionResult` | `question, answer, explanation, intermediateSteps, functionExtras, geometryExtras, isOxQuiz, practiceTypeId…` / `ProblemAttempt.elapsedMs` | 문항마다 걸린 시간이 이미 기록된다 → 속도 측정에 그대로 쓴다. `practiceTypeId`로 유형 다양성을 맞출 수 있다(없는 단원도 있음). |
| 퀴즈 화면 | `presentation/quiz/quiz_screen.dart` `QuizScreen(levelId, problemCount, retryProblems, isRetryMode, isWrongPoolMode)` (약 13,600줄) | `_problemLevelIds`로 **문항마다 다른 단원**을 이미 지원(오답노트 모드). 일반 모드는 시작 시 파랑별 1개 차감, 종료 시 최고점 기록·해금·XP·과제 확인을 한다. | 진단 전용 모드를 추가하면 그래프·전용 입력 위젯을 그대로 쓸 수 있다. 단, 점수 기록·파랑별·해금은 반드시 꺼야 한다. |
| 학습계획 1단계 진단 | `lib/features/study_plan/domain/study_plan_diagnostic.dart`, `presentation/study_plan_diagnostic_screen.dart` | 고른 단원마다 2~3문항, 동기 `generate`, 정답 비교는 공백 제거 문자열 일치. 결과는 `StudyUnitStatus`(강함/보통/약함, 0.8/0.5 기준). | 작업 기록(`docs/codex/worklog_study_plan_20261112.md`)에도 「그래프·전용 입력 유형은 단순 문답이라 약할 수 있음」이라고 적혀 있다. 종합 진단은 이 화면을 쓰지 않는다. |
| 학습계획 모델 | `study_plan_models.dart`, `study_plan_builder.dart` `composeStudyPlan`, `study_plan_scheduler.dart` | 상태 키 `subjectId|unitId`, `source` 문자열, `StudyPlanDocument.gradeBand`는 하나. 스케줄러는 `selectedUnitIds` 순서대로 큐를 만들고 약함 3배·보통 2배·강함 1배로 복제 | 약한 단원을 **앞쪽에** 두려면 `selectedUnitIds` 순서를 약한 순으로 넘기면 된다. 이전 학교급 단원(예: 고1 계획에 중등 단원)은 현재 카탈로그 밖이라 확인이 필요하다. |
| 모의시험 | `lib/core/exam/curriculum_exam.dart`, `lib/features/exam/curriculum_exam_setup_screen.dart`, `lib/features/history/data/history_exam.dart` | 문항 수 10/20/30, `StarEconomy.rangeExamYellowCost(n)` = 2문항당 노랑별 1개(올림), `WalletStarGate.trySpend(kind: yellow, requireConfirm: true)`, 끝나면 `onFinished`로 오답 반영 | 별 차감·확인 흐름을 그대로 따른다. 단 `SciencePredictItem`(객관식) 기반이라 수학 문항에는 그대로 못 쓴다. |
| 별 | `lib/core/constants/star_economy.dart` | `rangeExamQuestionsPerYellow = 2`, `rangeExamYellowCost()` | 진단 비용 계산에 재사용. |
| 오답 | `data/math_wrong_repository.dart` `MathWrongRepository.addWrong(levelId, problem)` | 키 = 단원+문항. 저장 키 `StorageKeys.mathWrongPool` | 진단 오답을 오답노트에 넣을 수 있다(결정 필요). |
| 저장 | `lib/core/constants/storage_keys.dart` `studyPlan = 'study_plan_v1'`, `lib/features/social/data/progress_ownership.dart` | 학습계획 키가 계정별 진도 묶음에 등록돼 있다 | 진단 결과 키도 같은 묶음에 등록해 계정 전환·로그아웃 흐름을 따르게 한다. |
| 차트 | `pubspec.yaml` | 차트 패키지 없음 | 육각형·막대는 `CustomPainter`로 직접 그린다(새 의존성 없음). |
| 라우트 | `lib/core/router/app_router.dart` | `AppRoutes.studyPlan = '/study-plan'`, `curriculumExam` 등 | `/math-diagnostic` 계열 라우트를 추가한다. |

---

## 3. 측정 모델

### 3.1 축 정의 (6축)

| 축 | id | 무엇을 재나 | 점수 |
|---|---|---|---|
| 수와 연산 | `number` | 자연수·분수·소수 사칙, 약수·배수, 정수·유리수, 거듭제곱, 제곱근·무리수, 복소수 | 난이도 가중 정답률 |
| 문자와 식 | `expression` | 단항식·다항식 계산, 곱셈공식·인수분해, 다항식(나머지정리 등), 유리식·무리식 | 난이도 가중 정답률 |
| 방정식·부등식 | `equation` | 일차·연립·이차 방정식, 일차·이차 부등식, 고등 방정식과 부등식 | 난이도 가중 정답률 |
| 함수 | `function` | 좌표평면, 정비례·반비례, 일차·이차함수, 함수 일반, 유리·무리·지수·로그함수, 삼각함수 그래프, 수열, 극한·미분·적분 | 난이도 가중 정답률 |
| 도형·측정 | `geometry` | 평면·입체도형, 합동·닮음, 피타고라스, 삼각비, 원, 측정, 평면좌표·직선·원의 방정식·도형의 이동 | 난이도 가중 정답률 |
| 계산 속도 | `speed` | 연산 문항의 문항당 시간 + 제한시간 안 정답 비율 | 속도 지수(3.4) |

- 이해 5축은 **시간을 쓰지 않는다.** 속도 축은 **정답률을 이해 축과 섞지 않는다.** (속도 문항도 맞고 틀림은 자기 영역의 이해 점수에 들어가되, 시간은 속도 축에만 쓴다.)
- 6축에 바로 맞지 않는 영역(확률·통계, 집합·명제, 행렬)은 3.2의 기본 매핑을 따르되, **확률·통계를 어디에 둘지는 결정 필요**(12번 D2).

### 3.2 단원 → 축 매핑 규칙 (확장성의 핵심)

우선순위 3단계로 정한다. 하드코딩 목록은 「예외」에만 쓴다.

1. **단원별 오버라이드** `diagnosticAxisOverrides[levelId]` (예외만, 작게 유지)
   - 예: `H-GEO-*` 중 삼각함수 그래프·방정식(1·6~21·52~54·61~65·67~70) → `function`(현재 `curriculum_placement.dart`의 삼각함수 줄기 판별과 같은 기준). 나머지 `H-GEO`는 `geometry`.
   - 예: 문장형 활용이 핵심인 단원을 다른 축으로 옮겨야 할 때.
2. **세부 분류 기본값** `diagnosticAxisOfCategory(OperationCategory)` — **모든 enum 값을 다루는 `switch` 식**(default 없음). `OperationCategory`에 값이 추가되면 컴파일이 깨져서 매핑 누락이 불가능하다.
   - `addition, subtraction, multiplication, division, additionSubtraction, multiplicationDivision, placeValue, negativeNumber, fractionConcept, ratio, percent, divisorMultiple, greatestCommonDivisor, leastCommonMultiple, exponents, complexNumber, matrices` → `number`
   - `monomialCalculation, polynomialCalculation, multiplicationFormulas, factorization, expressionCalculation, polynomial, rationalExpression, radicalExpression, sets, proposition, pattern` → `expression` (집합·명제·규칙은 「식과 논리」 성격. D2에서 바꿀 수 있음)
   - `basicEquation, distributiveEquation, fractionEquation, systemEquation, linearInequality, quadraticEquation` → `equation`
   - `coordinatePlane, linearFunction, quadraticFunction, functionGeneral, rationalFunction, radicalFunction, exponentialLog, arithmeticSequence, geometricSequence, sigma, limit, continuity, derivative, integral` → `function`
   - `lineSegmentRay, segmentDistance, verticalAngles, pointLinePlane, parallelAngles, triangleCongruence, rightTriangleCongruence, isoscelesTriangle, circumcenterProof, circumcenterAngle, triangleCenters, pythagoreanTheorem, specialRightTriangle, trigonometry, triangleSimilarity, quadrilateral, circleGeometry, solidGeometry, elementaryTriangle, measurement, planeCoordinate, lineEquation, figureMotion` → `geometry`
   - `countingPrinciple, statistics, probability, permutation, combination` → **D2 결정에 따름** (추천: 별도 막대 `data` + 레이더에는 표시 안 함, 아래 12번)
3. **탭 기본값** (위 두 단계로 안 정해지는 경우는 없지만, 안전망으로 남김): numbersAndExpressions→number, equations→equation, functions·sequences·calculus→function, geometry→geometry, sets→expression, matrices→number, probability→data.

**속도 대상 표시** `isSpeedEligible(level)`: 세부 분류가 사칙·분수·정수·거듭제곱·단항식·다항식 계산·곱셈공식 계열(위 `number`·`expression`의 계산형)이고, 문항이 객관식이 아닌 직접 계산형일 때만. 개념 판별·문장형은 속도에서 뺀다. 이것도 `switch` 식으로 만든다.

**새 단원 처리**: 새 단원은 기존 `OperationCategory`를 쓰면 **자동으로 축이 정해진다.** 새 분류를 추가하면 컴파일 오류 → 매핑 한 줄 추가. 테스트(10장)가 모든 구현 단원의 축·학년이 정해지는지 확인한다.

### 3.3 난이도 (현재 필드가 없으므로 유도값)

`MathProblem`·`SkillLevelDefinition`에 난이도 값이 없다. v1은 **단원 단위 유도 난이도** `d ∈ {1,2,3}`를 쓴다.

```
pos  = 단원이 속한 진도 행(SkillTreeLane) 안에서의 위치 / (행 길이 - 1)   // 0.0~1.0
d    = pos < 1/3 → 1 (기초), pos < 2/3 → 2 (표준), 그 외 → 3 (응용)
보정 = usesQuadraticOrHigherEquation 이면 +1 (최대 3)
       SkillLevelKind.mock/exam, isAdvanced 단원은 v1 출제 제외
```

- 가중치 `w(d)`: 1 → 1.0, 2 → 1.5, 3 → 2.0
- 장기적으로는 `SkillLevelDefinition`에 `diagnosticDifficulty` 선택 필드를 두고, 값이 있으면 유도값보다 우선한다(필드가 없어도 동작).
- 문항 단위 난이도가 생기면(`MathProblem`에 필드 추가) 같은 식에 그대로 들어간다.

### 3.4 점수식

**이해 5축** (축 a, 그 축 문항 집합 Q_a):

```
score_a = 100 × Σ_{i∈Q_a} w(d_i)·correct_i  /  Σ_{i∈Q_a} w(d_i)
이해 정도:  score ≥ 80 → 높음,  50 ≤ score < 80 → 보통,  score < 50 → 낮음
            (StudyUnitStatus.strengthFromAccuracy 의 0.8 / 0.5 기준과 맞춤)
신뢰도:     |Q_a| < 4 → 「측정 부족」(레이더 점선, 약점 판정에서 제외)
범위 없음:  선택 범위에 그 축 단원이 0개 → 「범위에 없음」(축 회색, 점수 없음)
```

**계산 속도** (속도 블록 문항 집합 S, 문항 i의 단원 기준 S초 `s_i = level.effectiveSGradeSeconds`, C 경계 `c_i = level.cGradeThreshold`, 걸린 시간 `t_i = elapsedMs/1000`):

```
f_i = 0                         (오답)
    = 1                         (정답, t_i ≤ s_i)
    = (c_i - t_i) / (c_i - s_i) (정답, s_i < t_i < c_i)  → 1~0 선형
    = 0                         (정답, t_i ≥ c_i)
speed = 100 × 평균(f_i)
보조 지표(결과 화면에 표시):
  - 문항당 평균 시간(초) = 평균(t_i)  (중앙값도 저장)
  - 제한시간 안 정답 비율 = |{정답 ∧ t_i ≤ a_i}| / |S|   (a_i = aGradeThreshold)
```

- 단원마다 이미 있는 S/A/C 시간 기준을 쓰므로 **단원이 늘어도 기준표를 따로 만들 필요가 없다.**
- 속도 블록에서는 문항마다 남은 시간 막대를 보여 준다(제한시간 = `c_i`). 시간이 다 돼도 넘어가지는 않고 0점 처리만 한다(아이 압박 완화, D6에서 바꿀 수 있음).
- 이해 문항은 타이머를 화면에 보여 주지 않는다(시간은 저장만).

**약한 단원** = 그 단원 문항 정답률 < 50% 이거나, 낮음 축에 속하면서 오답이 1개 이상인 단원. 정렬: 축 점수 오름차순 → 단원 정답률 오름차순 → 교과 진도 순.

**종합 한 줄** (선택): 이해 5축 평균(측정 부족 축 제외) + 속도. 등급 글자(S/A/B/C)는 쓰지 않는다(연습 등급과 혼동 방지).

---

## 4. 출제 알고리즘

### 4.1 학년 선택 단위

`GradeBand`(초/중/고)만으로는 「이전 과정」을 정할 수 없어서 진단 전용 시점을 둔다.

```
enum MathDiagnosticTarget { m1, m2, m3, h1, h2, h3 }   // 「이 학년을 시작하는 시점」
```

| 대상 | 이전 과정(진도 탭) | 직전 학년 |
|---|---|---|
| 중1 | 초등 | 초등 |
| 중2 | 초등, 중1 1·2학기 | 중1 1·2학기 |
| 중3 | 초등, 중1, 중2 1·2학기 | 중2 1·2학기 |
| 고1 | 초등, 중1~중3 | 중3 1·2학기 |
| 고2 | 중1~중3, 공통수학1·2 (초등 제외) | 공통수학1·2 |
| 고3 | 중3, 공통수학1·2, 대수, 미적분Ⅰ, 확률과 통계 | 대수, 미적분Ⅰ, 확률과 통계(선택과목은 D4) |

- 초등 학생은 영역 진단 대신 **초등 연산능력평가**(15장)를 본다(D5 결정, 2026-11-13). 초등 탭이 「1~2학년」「3~6학년」처럼 묶여 있어 학년 경계로 범위를 자르기 어렵기 때문이다.
- 학기 중간 시점(예: 중2 2학기 시작 → 중2 1학기 포함)은 옵션 「이번 학년 1학기까지 포함」으로 확장 가능.

### 4.2 범위 수집 (동적)

```
pool(target) =
  for tab in priorTabs(target):
    for lane in CurriculumProgressTree.lanesFor(tab):      // 대단원(행) 정보 유지
      for level in lane.levels:
        if eligible(level): add DiagnosticCandidate(level, tab, lane, axis, difficulty)
  + 진도 트리에 안 들어간 구현 단원 → curriculumPlacementFor(id).course 해석으로 tab 추정 → 맞으면 추가
eligible(level) = level.implemented
               && !level.isAdvanced            (D7: 심화 포함 여부)
               && level.kind == SkillLevelKind.normal
               && diagnosticAxisOf(level) != null
중복 제거: 같은 levelId가 여러 행에 있으면 첫 행(진도상 앞)만
```

- **하드코딩된 문제·단원 목록 없음.** 진도 트리 행이 `_byCategory`/`_byHighCourse`로 자동 수집되는 곳(공통수학1 다항식·행렬, 미적분, 확통 등)은 새 단원이 바로 들어온다.
- 진도 트리 행에 ID를 직접 적은 곳(중등 도형 등)은 새 단원을 그 행에 추가해야 하는데, 빠뜨려도 2번째 경로(`curriculumPlacementFor` 해석)로 잡히고, 둘 다 안 되면 **테스트가 실패**한다(10장 T2).

### 4.3 문항 수 옵션

| 옵션 | 총 문항 | 속도 블록 | 이해 문항 | 예상 시간 | 노랑별(2문항당 1, D3) |
|---|---|---|---|---|---|
| 빠른 진단 | 20 | 5 | 15 (축당 3) | 약 15분 | 10 |
| 표준 진단 (기본) | 30 | 6 | 24 (축당 약 5) | 약 25분 | 15 |
| 정밀 진단 | 40 | 8 | 32 (축당 약 6~7) | 약 35분 | 20 |

- 풀이 적으면 있는 만큼만(`CurriculumExam.cappedCount`와 같은 규칙), 화면에 「범위에 단원이 적어 N문항으로 줄였어요」 안내.

### 4.4 배분 (영역별 균등 → 대단원 고르게 → 난이도 섞기)

```
1) 속도 블록: speedPool = pool.where(isSpeedEligible)
   - 직전 학년 단원 70% / 그 이전 30% 비율로, 서로 다른 단원에서 뽑는다.
2) 이해 문항 M개를 「범위에 있는」 축 k개에 균등 배분:
   base = M ~/ k, 나머지 r개는 후보 단원이 많은 축부터 +1  → 축 간 차이 ≤ 1
   어떤 축 후보가 base보다 적으면 남는 수를 다른 축에 같은 규칙으로 재분배
3) 축 안에서 학년 가중(D1 추천안 C): 직전 학년 50%, 그 이전 과정 50%
4) 축 안에서 대단원(lane) 라운드로빈: 행을 섞은 뒤 한 바퀴씩 돌며 1단원씩 → 한 대단원 쏠림 방지
5) 난이도 목표 비율 기초:표준:응용 = 1:2:1 에 가깝게(가능한 범위에서)
6) 단원 중복 금지: 후보가 충분하면 한 단원 1문항. 부족하면 같은 단원 2번째 문항은 다른 practiceTypeId로
```

### 4.5 문항 생성·중복 방지·유형 다양성

```
for 각 배정 (level):
  problems = await generator.generateAsync(level.id, 4)     // M-/H-, 나머지는 generate
  problems = problems.where(isDiagnosticSafe)
  고르기: practiceTypeId가 아직 안 나온 것 우선 → 무작위 1개 (Random 주입 가능)
  지문 중복 키 = normalize(question)+'|'+normalize(answer) 로 세션 내 중복 제거
  생성 실패/빈 목록 → 같은 축·같은 행의 다른 단원으로 대체, 실패 단원은 결과에 기록(로그)
최종 순서: 속도 블록을 맨 앞(워밍업) → 이해 문항은 축을 섞어 배치(같은 축 3연속 금지)
객관식 정답 칸 균형: 기존 _shuffleMultipleChoiceAnswers 결과 위에서, 세션 전체 정답 번호 개수 차 ≤ 1 이 되게 한 번 더 맞춤(5지선다 원칙)
```

- `generate` 시드가 단원 id에 고정된 단원이 많아서 1개만 만들면 매번 같은 문제가 나온다 → **4개 만들고 그중 무작위 선택**.
- `isDiagnosticSafe`: 세션 화면 방식(D8)에 따라 다르다. QuizScreen 진단 모드(추천)면 거의 모든 문항 허용, 별도 화면이면 객관식·OX·짧은 직접 입력만 허용하고 `functionExtras`의 점 찍기·영역 선택, `intermediateSteps`, 전용 입력(연립 xy, 조립제법, a₁·d 등)은 제외.

### 4.6 재현성

`MathDiagnosticBlueprint.build(target, option, levels: allSkillLevels, random: Random(seed))` 처럼 **레벨 목록과 Random을 인자로 받는 순수 함수**로 만든다. 테스트에서 가짜 레벨 목록을 넣어 「새 단원이 자동 포함되는지」를 검증할 수 있다. 세션 seed는 결과에 저장해 같은 시험을 다시 볼 수 있게 한다.

---

## 5. 확장성 구조 요약

| 바뀌는 것 | 진단에서 할 일 |
|---|---|
| 기존 분류로 단원 추가(예: H-INT-21) | 없음. 레지스트리·진도 트리(자동 수집 행)에서 바로 들어오고 축은 `OperationCategory`로 정해진다. |
| 진도 트리 ID 직접 적은 행에 단원 추가 | 진도 트리 행에 ID를 넣으면 끝. 빠뜨리면 T2 테스트가 실패하며 ID를 알려 줌. |
| 새 `OperationCategory` 추가 | 축·속도 `switch`에 한 줄. 안 넣으면 컴파일 오류. |
| 새 `MathSkillTab` 추가 | 탭 기본값 `switch`에 한 줄(컴파일 오류로 알림). |
| 새 `CurriculumProgressTab` 추가(예: 고등 선택과목) | `priorTabs(target)` 표에 한 줄. T3 테스트가 「어느 대상에도 안 쓰이는 탭」을 경고. |
| 단원 난이도를 직접 지정하고 싶음 | `SkillLevelDefinition.diagnosticDifficulty`(선택 필드)만 채우면 유도값 대신 사용. |
| 문항 단위 난이도 도입 | 점수식 그대로, `d_i`를 문항 값으로. |
| 다른 과목 진단 | 축·범위·배분·채점 모델을 과목 무관하게(`subjectId` 포함) 두고, 수학 어댑터만 1차 구현. |

---

## 6. 화면 흐름

말풍선 캐릭터 없이, 학습계획 화면 톤(`StudyPlanTheme`)과 색 박스 카드를 쓴다.

### 6.1 진입
1. **학습계획 마법사**(`study_plan_wizard_screen.dart`) 진단 단계에 「종합 진단(이전 과정 전체)」 카드를 기존 「고른 단원 진단」 옆에 둔다.
2. **오늘 할 일 홈**(`study_plan_home_screen.dart`)에 「다시 진단하기」 작은 버튼.
3. (선택) 연산학습소 수학 화면의 학년 안내 근처 버튼. 로비 입구는 「오늘 할 일」 카드 A안이 정해지면 같이 붙인다.
- 라우트: `/math-diagnostic`(설정), `/math-diagnostic/session`, `/math-diagnostic/result`.

### 6.2 설정 화면
- 대상 학년 칩: 중1 · 중2 · 중3 · 고1 · 고2 · 고3
- 범위 표시: 「초등 ~ 중2 2학기 · 구현된 단원 N개」 (대단원 목록 접기/펼치기)
- 문항 수: 빠른 20 / 표준 30 / 정밀 40, 예상 시간·필요한 노랑별 표시
- 「시작」 → `WalletStarGate.trySpend(kind: yellow, requireConfirm: true)` (D3) → 세션

### 6.3 진행 화면
- 상단: 「계산 속도」/「이해」 구간 표시, 진행 `12/30`, 축 이름은 표시하지 않음(답을 유추하지 않게)
- 속도 구간: 문항별 남은 시간 막대, 입력 즉시 다음 문제
- 이해 구간: 타이머 숨김, 「모르겠어요」 버튼(오답 처리, 시간 미기록) — 찍기 방지
- 해설은 진단 중 보여 주지 않고 결과 화면에서 문항별로 볼 수 있게 한다
- 중간 종료: 「나가면 진단이 저장되지 않아요」 확인. 별 환급 없음(모의시험과 같게, D3)
- 연습용 파랑별 차감·최고점 기록·해금 기록·XP 지급 **안 함**

### 6.4 결과 화면
1. **육각형 레이더**(`CustomPainter`): 6축 0~100, 50·80 기준선, 측정 부족 축은 점선, 범위에 없는 축은 회색. 지난 진단이 있으면 회색 겹선으로 비교.
2. **영역별 막대(띠) 그래프**: 축마다 막대 + 낮음/보통/높음 라벨 + 문항 수. 막대를 누르면 그 축의 대단원별 정답(작은 띠)과 약한 단원 칩이 펼쳐진다.
3. **계산 속도 카드**: 문항당 평균 ○.○초, 제한시간 안 정답 ○/○.
4. **약한 단원 목록**(최대 8개): 단원 이름 · 대단원 · 학년(진도 탭 이름). 단원 이름은 번호가 아니라 실제 단원 이름으로 표시.
5. **문항 다시 보기**: 틀린 문항과 해설.
6. 하단 버튼: **「이 계획으로 시작」**(주), 「결과만 저장」(보조).

---

## 7. 학습계획 연결

### 7.1 상태 반영
- 단원별 결과 → `StudyUnitStatus` (기존 `strengthFromAccuracy` 0.8/0.5), `source: 'math_diagnostic'`, `lastAccuracyPercent` 기록.
- 이미 상태가 있으면 덮지 않고 기존 `_nudge` 규칙과 같은 방식으로 한 단계씩 조정(새 함수 `afterFullDiagnostic`, 기존 `afterExamScore`와 같은 성격).
- 진단에 안 나온 단원은 「축 점수」로 추정: 축이 낮음이면 그 축 단원 = 약함 후보, 높음이면 보통 유지(강함으로 올리지는 않음).

### 7.2 「이 계획으로 시작」
1. 학습계획 마법사를 **미리 채운 상태로** 연다: 학년 = 대상 학년의 학교급, 진단 단계는 완료로 건너뜀.
2. `selectedUnitIds` 순서 = **약한 단원(약한 축 순) → 대상 학년 추천 진도(`recommendStudyPlanUnits`)**. 기존 스케줄러가 목록 순서대로 큐를 만들고 약함을 3배로 넣기 때문에, 약한 단원이 앞쪽·자주 나온다. 스케줄러 수정 없이 동작.
3. 약한 단원 상한: 하루 분량·기간에 맞춰 최대 6~8개(넘치면 축별로 고르게 자름).
4. 사용자는 기간·하루 분량·쉬는 날만 고르고 시작.

### 7.3 확인이 필요한 제약
- `StudyPlanDocument.gradeBand`가 하나이고 `MathStudyPlanAdapter.catalog()`는 그 학교급 단원만 돌려준다. 고1 계획에 중3 약한 단원을 넣으면 **카탈로그 밖 단원**이 된다. 홈 화면·오늘 할 일이 `findSkillLevel`로 찾는지, 카탈로그로 찾는지 구현 단계에서 확인하고, 필요하면 「보충 단원」 목록 필드(`remedialUnitIds`)를 문서에 추가한다(D9).
- 이전 과정 단원은 해금 순서상 잠겨 있을 수 있다(그 학교급을 앱에서 안 풀었으면). 진단 보충 단원은 잠금과 무관하게 열어 줄지 결정 필요(D10, 추천: 계획 카드에서는 열어 줌, 트리 잠금은 그대로).

---

## 8. 데이터 저장

- 새 키 `StorageKeys.mathDiagnostic = 'math_diagnostic_v1'` (SharedPreferences, JSON)
- `progress_ownership.dart`의 계정별 키 목록에 추가(학습계획 키와 같은 자리) → 계정 전환·로그아웃·게스트 백업 흐름을 그대로 따름. 클라우드 동기화 포함 여부는 `cloud_sync_service`가 그 목록을 쓰는지 구현 때 확인.
- 최근 5회 보관(오래된 것부터 버림 — 저장 데이터 내부 회전이며 파일 삭제 아님).

```json
{
  "version": 1,
  "results": [{
    "id": "diag-20261113-0915",
    "takenAt": "2026-11-13T00:15:00Z",
    "target": "h1",
    "scopeMode": "allPriorWeighted",
    "option": 30,
    "seed": 123456,
    "axes": { "number": {"score": 82, "count": 5, "level": "high"}, "...": {} },
    "speed": { "score": 64, "avgSec": 7.8, "medianSec": 6.9, "inTime": 4, "count": 6 },
    "items": [{ "levelId": "M-QUAD-05", "axis": "equation", "tab": "middle3Term1",
                "lane": "이차방정식", "difficulty": 2, "correct": false,
                "elapsedMs": 41200, "speedBlock": false, "typeId": null }],
    "weakUnitIds": ["M-QUAD-05", "M-GEO-36"],
    "appliedToPlanId": null
  }]
}
```

- 문항 본문은 저장하지 않는다(용량). 다시 보기는 세션 직후에만, 또는 오답노트로 넘긴 것만(D11).

---

## 9. 별 / 입장료

- 모의시험 규칙을 그대로 쓴다: `StarEconomy.rangeExamYellowCost(문항 수)` = **2문항당 노랑별 1개** (20→10, 30→15, 40→20).
- 차감: `WalletStarGate.trySpend(kind: StarKind.yellow, requireConfirm: true, category: StarLedgerCategory.mathLesson, contentId: 'math-diagnostic')`. 원장 분류는 기존 `mathLesson`을 재사용(새 enum 값 불필요).
- 확정(D3): **계정당 첫 진단 1회 무료**, 이후 규칙대로 차감. 시작 후 중간 종료 시 환급 없음(모의시험과 같게).
- 진단은 연습이 아니므로 **파랑별 1개 차감/회복 로직을 타지 않는다**(QuizScreen 일반 모드의 `loseStar`/`gainStar` 우회).
- 보상 별은 v1 없음(학습계획 별 보상 단계에서 같이 정함).

---

## 10. 파일 계획

### 10.1 새 파일 (모두 현재 없음 — 확인함: `lib/features/math_diagnostic` 폴더 없음)

| 경로 | 내용 | 규모(줄) |
|---|---|---|
| `lib/features/math_diagnostic/domain/math_diagnostic_axis.dart` | `MathDiagnosticAxis` enum, `diagnosticAxisOfCategory`(전수 switch), 오버라이드, `isSpeedEligible`, 탭 기본값 | 150 |
| `lib/features/math_diagnostic/domain/math_diagnostic_scope.dart` | `MathDiagnosticTarget`, `priorTabs`, `immediateTabs`, 단원→진도 탭 해석(진도 트리 → placement 문자열 보조) | 150 |
| `lib/features/math_diagnostic/domain/math_diagnostic_difficulty.dart` | 행 위치 기반 유도 난이도, 가중치 | 60 |
| `lib/features/math_diagnostic/domain/math_diagnostic_blueprint.dart` | 후보 수집·축 균등 배분·행 라운드로빈·난이도 비율(순수 함수, Random 주입) | 220 |
| `lib/features/math_diagnostic/domain/math_diagnostic_scoring.dart` | 축 점수·속도 지수·약한 단원 | 150 |
| `lib/features/math_diagnostic/domain/math_diagnostic_models.dart` | 결과·문항 결과 모델 + JSON | 200 |
| `lib/features/math_diagnostic/data/math_diagnostic_item_builder.dart` | 생성기 호출(`generateAsync`), 안전 필터, 중복 제거, 정답 칸 균형 | 180 |
| `lib/features/math_diagnostic/data/math_diagnostic_repository.dart` | 저장·최근 5회·Provider | 80 |
| `lib/features/math_diagnostic/presentation/math_diagnostic_setup_screen.dart` | 학년·문항 수·범위 미리보기·별 차감 | 300 |
| `lib/features/math_diagnostic/presentation/math_diagnostic_result_screen.dart` | 레이더·막대·속도·약한 단원·버튼 | 400 |
| `lib/features/math_diagnostic/presentation/widgets/diagnostic_radar_chart.dart` | 육각형 `CustomPainter` | 160 |
| `lib/features/math_diagnostic/presentation/widgets/diagnostic_axis_bars.dart` | 영역 막대 + 펼침 | 160 |
| `lib/features/study_plan/domain/study_plan_from_diagnostic.dart` | 결과→`StudyUnitStatus`·단원 순서 | 100 |
| (D8=B일 때만) `lib/features/math_diagnostic/presentation/math_diagnostic_session_screen.dart` | 별도 진행 화면 | 450 |

### 10.2 수정 파일 (모두 존재 확인함, 수정 전 `.bak_*` 백업)

| 경로 | 변경 |
|---|---|
| `lib/core/constants/storage_keys.dart` | `mathDiagnostic` 키 추가 |
| `lib/features/social/data/progress_ownership.dart` | 계정별 키 목록에 추가 |
| `lib/core/router/app_router.dart` | `/math-diagnostic` 3개 라우트 |
| `lib/features/math_training/presentation/quiz/quiz_screen.dart` | (D8=A) `diagnostic` 인자(미리 만든 문항+문항별 levelId+속도 구간 표시)로 진입하는 모드. 점수 기록·파랑별·해금·XP·과제 확인 끔, 종료 시 `List<ProblemAttempt>`를 `pop`으로 돌려줌. 기존 `isWrongPoolMode`의 `_problemLevelIds` 구조 재사용 |
| `lib/features/study_plan/presentation/study_plan_wizard_screen.dart` | 진단 단계에 「종합 진단」 카드, 진단 결과로 미리 채워 여는 진입 인자 |
| `lib/features/study_plan/presentation/study_plan_home_screen.dart` | 「다시 진단하기」 버튼 |
| `lib/features/study_plan/domain/study_plan_models.dart` | `StudyUnitStatus.afterFullDiagnostic` (+D9면 `remedialUnitIds`) |
| `lib/features/math_training/domain/grading_calculator.dart` | (선택, 나중) `diagnosticDifficulty` 선택 필드 |

`curriculum_progress_tree.dart`, `curriculum_placement.dart`, `skill_levels.dart`, 생성기 파일은 **읽기만** 한다.

---

## 11. 테스트 계획 (`flutter test`만)

| 파일 | 검증 |
|---|---|
| `test/math_diagnostic_axis_test.dart` | T1: `allSkillLevels`의 구현·기본·normal 단원이 모두 축을 가진다(실패 시 ID 목록 출력). 속도 대상은 `number`/`expression` 축에만 있다. 삼각함수 `H-GEO` 오버라이드가 `function`. |
| `test/math_diagnostic_scope_test.dart` | T2: 구현 단원이 모두 진도 탭으로 해석된다(진도 트리 또는 placement 보조). 해석 안 되는 단원은 실패 — 새 단원 미배치 감지. 작은 「의도적 제외」 목록만 허용. T3: 모든 `CurriculumProgressTab`이 어떤 대상의 이전 과정에 쓰인다(선택과목 예외 명시). 대상별 이전 과정 표(4.1)가 맞다(예: 고1은 공통수학 미포함). |
| `test/math_diagnostic_blueprint_test.dart` | 문항 수 20/30/40 정확(풀이 충분할 때), 축 간 차이 ≤ 1, 범위에 없는 축 0문항, 단원 중복 없음(풀 충분 시), 한 대단원 쏠림 상한, 같은 seed → 같은 결과, **가짜 새 단원을 레벨 목록에 넣으면 풀에 자동 포함**, `implemented: false`·심화·mock 제외. |
| `test/math_diagnostic_scoring_test.dart` | 가중 정답률 예시값, 50/80 경계, 측정 부족(<4), 속도 f 선형 구간·오답 0, 약한 단원 정렬. |
| `test/math_diagnostic_item_builder_test.dart` | 배정 단원마다 문항이 생성되고 정답이 비어 있지 않다, 세션 내 지문 중복 없음, 객관식 정답 번호 개수 차 ≤ 1, 생성 실패 단원 대체. (전 단원 생성 스모크는 시간이 길면 대상 학년 1개씩만) |
| `test/study_plan_from_diagnostic_test.dart` | 결과 → 상태(약함/보통/강함, source), `selectedUnitIds`가 약한 단원 먼저, 상한 적용, 기존 상태와 합칠 때 한 단계씩. |
| `test/math_diagnostic_repository_test.dart` | JSON 왕복, 최근 5회 유지, 손상 데이터 무시. |

- 구현 단계마다 `flutter analyze` 오류 0 유지, 위 테스트 + 기존 `study_plan_*_test.dart`, `curriculum_progress_tree_test.dart`, `curriculum_exam_test.dart` 같이 실행.
- 참고: 현재 미분 테스트 3건(`H-DER-08`, `H-DER-18`, `H-DER-19`)은 Codex 작업 중이라 진단 작업과 별개로 본다.

---

## 12. 결정 항목 (2026-11-13 모두 확정)

> 아래 표의 「추천」 열이 곧 **확정안**이다. D5·D16·D18은 사용자가 직접 정했다. D9는 「구현 단계에서 실제 동작을 확인한 뒤 방식 선택」으로 확정(설계 단계에서 고를 수 없는 항목).

| # | 항목 | 선택지 | 추천 |
|---|---|---|---|
| **D1** | **학년 범위** | A) 직전 학년만 · B) 이전 과정 전체(균등) · C) 이전 과정 전체 + 직전 학년 50% 가중 | **C** (아래 비교) |
| D2 | 확률·통계(및 경우의 수) 위치 | a) 레이더 6축 유지, 확통은 막대에만 「자료와 가능성」으로 추가 · b) 7축(칠각형) · c) 계산 속도를 레이더 밖 카드로 빼고 확통을 6번째 축으로 · d) 확통을 수와 연산에 합침 | **a** (요청하신 6축 유지, 확통 약점도 계획에 반영) |
| D3 | 입장료 | 2문항당 노랑별 1개 그대로 · 첫 1회 무료 + 이후 규칙 · 무료 | **첫 1회 무료 + 이후 규칙** |
| D4 | 고3 대상의 선택과목 | 대수·미적분Ⅰ·확통 모두 · 사용자가 선택과목 고름 | 사용자가 고름(기본 전부) |
| D5 | 초등 대상 진단 | ~~v1 제외 · 포함~~ | **결정됨(2026-11-13): 영역 진단 대신 「초등 연산능력평가」 5레벨(15장)** |
| D6 | 속도 구간 시간 초과 | 0점만(계속 풀기) · 자동 넘김 | 0점만 |
| D7 | 심화(`isAdvanced`) 단원 | 제외 · 정밀 진단에만 일부 | 제외 |
| D8 | 진행 화면 | A) `QuizScreen`에 진단 모드 추가(그래프·전용 입력 그대로) · B) 별도 화면(객관식·짧은 입력만) | **A** (문항 유형 손실 없음, 기존 다단원 구조 있음. 단 13,600줄 파일 수정이라 백업·회귀 테스트 필수) |
| D9 | 이전 학교급 약한 단원을 계획에 넣는 방식 | 같은 `selectedUnitIds`에 넣기(동작 확인 후) · `remedialUnitIds` 별도 필드 | 구현 때 확인 후 결정 |
| D10 | 잠긴 이전 과정 단원 | 계획 카드에서만 열어 줌 · 진단 점수 높으면 트리도 해금 · 그대로 잠금 | 계획 카드에서만 열어 줌 |
| D11 | 진단 오답 → 오답노트 | 자동 추가 · 결과 화면에서 골라 추가 · 안 함 | 결과 화면에서 「오답노트에 넣기」 한 번에 |
| D12 | 진입 위치 | 학습계획 안에만 · 연산학습소 수학 화면에도 · 로비(A안 카드와 함께) | 학습계획 + 홈의 「다시 진단하기」 먼저 |
| D13 | 「중1 시작」 대상 | 영역 진단(초등 범위) 유지 · 연산능력평가로 대체 · 둘 다(연산평가 먼저) | 15.11 참고, **연산능력평가로 대체** 추천 |
| D14 | 레벨 통과 기준 | 정확도·속도 기준값 | 정확도 ≥ 80% **그리고** 속도 지수 ≥ 60 |
| D15 | 시작 레벨 | 항상 레벨 1 · 학년별 시작(아래 레벨은 짧은 확인만) | 학년별 시작 + 아래 레벨 4문항 확인 |
| D16 | 레벨 5(분수·소수 혼합) 문항 공급 | 기존 변환 단원만 · 분수·소수 혼합 계산 생성기 새로 만들기 | **확정: v1은 변환 단원(`E-NUM-03·07·08`, `E-PCT-06`) + 레벨 3·4 문항 섞기.** 혼합 계산 생성기는 다음 단계 |
| D17 | 문장제·시각 도우미 단원 | 연산평가에 포함 · 제외 | 제외(계산만 측정) |
| D18 | 연산평가 입장료 | 고정값 · 무료 · 사후 차감 | **확정: 계정당 첫 1회 무료, 이후 노랑별 10개 고정** |
| D19 | 깨끗한 숫자 기준 | 15.6 상한값 | 15.6 표 그대로 |

### D1 비교: 학년 범위

| | A) 직전 학년만 | B) 이전 과정 전체(균등) | C) 전체 + 직전 학년 가중 (추천) |
|---|---|---|---|
| 예: 고1 | 중3 1·2학기만 | 초등~중3 균등 | 중3 50% + 초등~중2 50% |
| 장점 | 짧고 정확도 높음, 바로 다음 진도와 직결 | 기초 결손(예: 분수·정수)까지 찾음 | 바로 필요한 내용 중심이면서 기초 결손도 잡음 |
| 단점 | 오래된 결손을 못 찾음, 축이 비는 경우 많음(예: 중3만으로는 방정식·부등식 축이 얇음) | 문항이 넓게 흩어져 축당 신뢰도 낮음, 너무 쉬운 문항 비중 큼 | 배분 로직이 조금 복잡(테스트로 보장) |
| 6축 채움 | 자주 비거나 측정 부족 | 잘 채움 | 잘 채움 |
| 학습계획 연결 | 다음 진도 위주 | 보충 위주 | 보충 + 다음 진도 균형 |

설정 화면에 「직전 학년만」 토글을 두면 A도 같은 구조로 지원된다(가중치 100%/0%).

---

## 13. 단계별 구현 순서와 규모

| 단계 | 내용 | 새/수정 | 대략 규모 |
|---|---|---|---|
| 1 | 도메인: 축 매핑·범위·난이도·배분·채점 + 테스트(T1~T3 포함) | 새 5 + 테스트 4 | 800~1,000줄 · 하루 이내 |
| 2 | 문항 빌더(`generateAsync`·중복·균형) + 테스트 | 새 1 + 테스트 1 | 250줄 |
| 3 | 진행: `QuizScreen` 진단 모드(D8=A) — 백업 후 최소 변경, 회귀 테스트 | 수정 1 | 150~250줄 변경 |
| 4 | 설정 화면 + 라우트 + 별 차감 | 새 1 + 수정 1 | 350줄 |
| 5 | 결과 화면(레이더·막대·속도·약한 단원) | 새 3 | 700줄 |
| 6 | 저장(키·계정 묶음) + 학습계획 연결(상태·미리 채운 마법사·다시 진단) | 새 2 + 수정 4 | 400줄 |
| 7 | 전체 analyze·test, 문서 정리, 사용자 확인 후 커밋 | — | — |

각 단계 끝에 `flutter analyze` 오류 0, 관련 `flutter test` 통과를 확인하고 다음 단계로 간다. 커밋은 사용자 확인 후.

---

## 14. 코드 조사에서 발견한 제약 (요약)

1. 레벨에 **학년(중1·중2…) 필드가 없다.** 학년은 `CurriculumProgressTree` 진도 탭(중1 1학기…)과 `curriculumPlacementFor().course` 문자열로만 알 수 있다. 진도 트리 행 일부는 ID를 직접 적어 두어서, 새 단원을 행에 안 넣으면 학년 미배치가 된다 → T2 테스트로 감지.
2. **난이도 정보가 없다**(단원·문항 모두). v1은 진도 행 안 위치로 유도한다.
3. 6축에 **확률·통계 축이 없다** → D2.
4. `generate`가 단원 id로 시드를 고정하는 경우가 많아 1문항만 뽑으면 반복된다 → 여러 개 생성 후 선택.
5. M-/H- 단원은 `QuizScreen`이 `generateAsync`(JSON DB)를 쓰는데 학습계획 1단계 진단은 동기 `generate`를 쓴다 → 종합 진단은 `generateAsync` 사용.
6. 학습계획 1단계 진단 화면은 문자열 일치 채점이라 그래프·전용 입력 문항에 약하다 → 종합 진단은 `QuizScreen` 진단 모드 추천(D8).
7. `QuizScreen` 일반 모드는 파랑별 차감·최고점·해금·XP·과제 확인을 자동으로 한다 → 진단 모드에서 모두 꺼야 한다.
8. `StudyPlanDocument`는 학교급 하나, 카탈로그도 그 학교급만 → 이전 학교급 보충 단원 처리 확인 필요(D9).
9. 차트 패키지가 없다 → `CustomPainter`.
10. 범위 모의시험 공통 틀(`CurriculumExam*`)은 `SciencePredictItem` 객관식 전용이라 수학 문항에 그대로 못 쓴다. 별 규칙(`rangeExamYellowCost`)과 `WalletStarGate` 흐름만 재사용.

---

## 15. 초등 연산능력평가 (2026-11-13 추가)

> 사용자 결정: 초등은 영역(육각형) 진단 대신 **연산능력평가**로 한다. 레벨 1~5, 각 레벨은 앞 레벨 내용을 섞어 출제하고, 레벨별로 정확도와 속도를 재서 통과하면 다음 레벨로 올라간다.

### 15.1 레벨 정의

| 레벨 | 이름 | 새로 들어오는 내용 | 섞이는 앞 레벨 |
|---|---|---|---|
| 1 | 덧셈·뺄셈 | 자연수 덧셈·뺄셈(한 자리 ~ 네 자리, 받아올림·받아내림, 괄호 있는 덧셈·뺄셈) | — |
| 2 | +곱셈·나눗셈 | 자연수 곱셈(구구단~20단, 두세 자리 곱셈), 나눗셈(몫, 나머지), 사칙 혼합 계산 | 1 |
| 3 | 소수 | 소수 덧셈·뺄셈(자릿수 맞추기), 소수×자연수·소수×소수, 소수÷자연수·소수÷소수 | 1, 2 |
| 4 | 분수 | 진분수·가분수·대분수 덧셈·뺄셈(약분·통분), 분수 곱셈, 분수 나눗셈(역수) | 1, 2, 3 |
| 5 | 분수·소수 혼합 | 분수↔소수 변환, 분수와 소수가 함께 나오는 계산 | 1, 2, 3, 4 |

### 15.2 단원 → 레벨 자동 매핑 (트리 확장 대응)

**문제:** `OperationCategory`만으로는 레벨을 못 나눈다. `add_13`(자연수+소수)과 `add_16`(진분수 덧셈)이 모두 `OperationCategory.addition`이고, 소수 곱셈 `E-DM-*`과 분수 곱셈 `E-FM-*`도 모두 `multiplication`이다. 사칙 혼합 `E-MIX-01~03`은 `placeValue`로 분류돼 있다. 그래서 **연산 종류(op)** 와 **수의 종류(numberKind)** 두 가지 태그로 나눈다.

```
enum ArithmeticOp { add, sub, mul, div, mixed }
enum ArithmeticNumberKind { natural, decimal, fraction, fractionDecimal }

eligible(level) = level.implemented && level.gradeBand == GradeBand.elementary
               && level.tab == MathSkillTab.numbersAndExpressions
               && level.kind == SkillLevelKind.normal && !level.isAdvanced
               && (op(level) != null)

op(level):      1) 오버라이드  2) category: addition→add, subtraction→sub,
                multiplication→mul, division→div  3) 그 외 → null(대상 아님)
numberKind(level):
                1) 오버라이드 (작게 유지)
                2) id 접두어 규칙: E-DM-, E-DD- → decimal / E-FM-, E-FD- → fraction
                3) 제목 키워드: '분수'와 '소수'가 둘 다 → fractionDecimal,
                   '분수'·'진분수'·'가분수'·'대분수' → fraction, '소수' → decimal
                   (단 '소인수'는 소수로 보지 않음 — 「소수(prime)」 오인 방지)
                4) 기본 → natural
arithmeticLevel(level) = switch (numberKind, op):
   (natural, add|sub)          → 1
   (natural, mul|div|mixed)    → 2
   (decimal, _)                → 3
   (fraction, _)               → 4
   (fractionDecimal, _)        → 5
```

- **오버라이드(현재 확인한 예외):** `E-MIX-01~03` → op `mixed`, natural(레벨 2). `E-NUM-03`(분수와 소수의 자유로운 변환), `E-NUM-07`(대분수를 소수로), `E-NUM-08`(가분수를 소수로), `E-PCT-06`(백분율↔분수·소수)은 op `mixed`, numberKind `fractionDecimal`(레벨 5). 이 목록은 「분류가 레벨과 안 맞는 단원」에만 쓰고, 일반 단원은 1~4 규칙으로 정해진다.
- **제외:** 방정식(`E-EQ-*`), 부등식 대소비교(`E-INEQ-*`), 비율·백분율 문장제(`E-RT-*`, `E-PCT-*`에서 06 제외), 식 만들기(`E-EX-*`), 자리값·어림(`E-NUM-01·02·06`, `E-RND-*`), 약수·배수(`E-MUL-11·12`). 카테고리 규칙에서 op가 null이라 자동 제외된다.
- **문장제·시각 도우미 단원**(제목에 「문장제」, 「도우미」, 「시각 지원」 — 예: `E-ADD-24`, `sub_03`, `E-ADD-25`, `E-FM-06`)은 계산 속도를 왜곡하므로 기본은 제외(D17). 「계산만」 규칙도 제목 키워드 + 오버라이드로 판정한다.
- **새 단원:** `add_21 분수 덧셈 (세 분수)`처럼 기존 분류와 제목 규칙을 따르면 자동으로 레벨 4에 들어간다. 키워드로도 안 정해지는 새 단원은 테스트(15.9 T-A1)가 실패하면서 ID를 알려 준다.

### 15.3 레벨별 출제 (앞 레벨 섞기)

| 레벨 | 문항 수 | 이번 레벨 | 앞 레벨 섞기 | 속도 측정 |
|---|---|---|---|---|
| 1 | 10 | 10 | — | 전 문항 |
| 2 | 12 | 8 | 4 (레벨 1) | 전 문항 |
| 3 | 12 | 8 | 4 (레벨 1·2 골고루) | 전 문항 |
| 4 | 12 | 8 | 4 (레벨 1~3 골고루) | 전 문항 |
| 5 | 12 | 7 | 5 (레벨 3·4 중심 3 + 레벨 1·2 2) | 전 문항 |

> 레벨 5 「이번 레벨」 7문항(D16 확정): 변환 단원(`E-NUM-03·07·08`, `E-PCT-06`)에서 가능한 만큼 뽑고, 모자라면 레벨 3(소수)·레벨 4(분수) 응용 단원 문항으로 채운다. 변환 단원이 3개 미만이면 레벨 5 결과에 「v1 범위(변환 중심)」 표시.

- 이번 레벨 문항은 **op별로 고르게**(덧셈·뺄셈·곱셈·나눗셈이 있으면 각각 최소 1문항) 그리고 단원 안 위치로 기초:표준:응용 1:2:1(3.3과 같은 유도 난이도).
- 단원 중복 금지, 문항은 단원마다 4개 만들어 무작위 1개(4.5와 같음). 세션 내 지문 중복 금지, 같은 op 3연속 금지.
- 섞는 앞 레벨 문항은 그 레벨의 **응용 쪽(행 뒤쪽 단원)** 위주로 뽑아, 기초가 흔들리는지 확인한다.

### 15.4 측정과 통과 기준

```
레벨 k 정확도  acc_k   = 정답 수 / 문항 수            (가중치 없음 — 연산은 맞고 틀림이 분명)
레벨 k 속도    speed_k = 100 × 평균(f_i)              (3.4의 f: 단원 S초~C경계 선형, 오답 0)
보조          평균 시간(초/문항), 제한시간 안 정답 비율
통과(D14)     acc_k ≥ 80%  그리고  speed_k ≥ 60
             acc_k ≥ 80% 이지만 speed_k < 60  → 「정확하지만 느림」: 통과로 보지 않고 멈춤, 결과에 속도 보완 표시
멈춤          통과 못 한 레벨에서 종료. 레벨 5 통과 시 「연산 5레벨 통과(완료)」
섞인 앞 레벨 문항은 레벨 통과 판정에는 포함, 약한 연산 집계에는 「원래 레벨·op」로 들어간다
```

- 속도 기준은 단원마다 이미 있는 `effectiveSGradeSeconds` / `cGradeThreshold`를 쓴다(구구단 `mul_02~20`은 `TimesTableConfig.sGradeSecondsForTable`). 기준표를 따로 만들 필요 없음.
- 시작 레벨(D15, 추천): 초1~2 → 레벨 1, 초3~4 → 레벨 2, 초5~6 → 레벨 3에서 시작. 시작 레벨 아래 레벨은 레벨마다 4문항 「확인」만 하고, 확인에서 3/4 미만이면 그 레벨로 내려가 정식으로 본다.
- 레벨 사이에 「잠깐 쉬기」 화면(누적 문항 수·지금까지 통과 레벨). 중간에 나가면 그때까지 통과한 레벨로 결과 저장.

### 15.5 약한 연산 판정

- 집계 칸 = (op × numberKind) — 예: 「분수의 뺄셈」, 「소수의 나눗셈」, 「자연수 곱셈」. 칸마다 정답률·속도.
- **약한 연산** = 문항 ≥ 3개인 칸에서 정답률 < 70% 이거나 속도 < 50. 문항이 2개 이하면 「확인 부족」으로 표시만.
- 정렬: 멈춘 레벨의 칸 → 정답률 낮은 순 → 속도 낮은 순. 최대 3개 표시.
- 칸 안에서 어떤 단원이 틀렸는지도 저장해, 약한 연산마다 **단원 이름**(예: 「분수 뺄셈 (통분)」, 「소수 ÷ 소수 (자릿수 맞추기)」)으로 보여 준다. 번호로 부르지 않는다.

### 15.6 깨끗한 숫자 규칙

생성기 문항을 그대로 쓰되, 진단용 필터를 한 번 더 건다(통과 못 하면 같은 단원에서 다시 고름, `elementary_problem_guidelines.dart`·`docs/math_problem_authoring_guidelines.md`의 정답 형식과 맞춤).

| 항목 | 기준(D19) |
|---|---|
| 자연수 | 피연산자·답 모두 0 이상, 답 ≤ 9,999 (레벨 1·2) |
| 나눗셈 | 레벨 2 「몫」 문항은 나누어떨어짐. 나머지 단원(`div_adv_02·04`, `E-DIV-10`)은 정답 형식이 나머지 입력이므로 그대로 허용 |
| 소수 | 피연산자 소수 둘째 자리까지, 답은 유한소수 둘째 자리까지(`formatDecimal` 표기), 끝자리 0 표기 없음 |
| 분수 | 분모 ≤ 12(레벨 4)·≤ 20(레벨 5), 답은 기약분수, 대분수 답은 단원 요구 형식, 입력은 `3/4` 형식 |
| 분수·소수 혼합 | 분모가 2·4·5·10·20·25처럼 유한소수로 바뀌는 수만 |
| 객관식 | 연산평가는 주관식 기본. 객관식이 섞이면 정답 칸 균형(개수 차 ≤ 1) |

### 15.7 결과 화면과 학습계획 연결

- 맨 위 한 줄: **「연산 3레벨 통과 · 약한 연산: 분수의 뺄셈, 소수의 나눗셈」**
- 5칸 계단 그림(통과 레벨 색칠, 멈춘 레벨에 「여기서부터」 표시) + 레벨별 정확도·속도 막대 2줄
- 약한 연산 카드(최대 3개): 연산 이름 · 틀린 단원 이름 · 문항당 평균 시간
- 「이 계획으로 시작」 → 학습계획 마법사를 미리 채워 연다. `gradeBand = elementary`이고 단원이 모두 초등이라 영역 진단의 이전 학교급 문제(D9)는 생기지 않는다.
  - `selectedUnitIds` 순서 = 약한 연산 칸의 틀린 단원 → 같은 칸의 아직 안 푼 단원 → 멈춘 레벨의 나머지 단원(op별 고르게) → 다음 레벨 첫 단원들
  - 상태: 약한 연산 단원 `UnitStrength.weak`, 통과 레벨 단원 `normal` 유지(강함으로 올리지 않음), `source: 'math_arithmetic'`

### 15.8 저장·별

- 같은 키 `math_diagnostic_v1`의 `results`에 `"type": "arithmetic"`로 저장(영역 진단은 `"type": "area"`).
- 저장 항목: `startLevel`, `passedLevel`(0~5), 레벨별 `{acc, speed, avgSec, count, passed, slowButAccurate}`, 칸별 약한 연산, 문항 결과(`levelId, arithmeticLevel, op, numberKind, correct, elapsedMs, mixedFrom`), seed.
- 별(D18 확정): 길이가 통과 여부에 따라 10~58문항으로 변하므로 문항 수 비례 대신 **계정당 첫 1회 무료, 이후 노랑별 10개 고정**. 시작할 때 `WalletStarGate.trySpend(kind: yellow, requireConfirm: true)`로 차감하고 중간 종료 환급은 없다. 첫 1회 무료 여부는 저장된 `results`에 `type: arithmetic` 기록이 있는지로 판단한다.
- 진행은 영역 진단과 같은 `QuizScreen` 진단 모드(D8)를 쓴다. 파랑별·최고점·해금·XP 없음.

### 15.9 파일·테스트 추가분

새 파일(모두 현재 없음):

| 경로 | 내용 | 규모(줄) |
|---|---|---|
| `lib/features/math_diagnostic/domain/elementary_arithmetic_tags.dart` | `ArithmeticOp`, `ArithmeticNumberKind`, 오버라이드, 제목 키워드 규칙, `arithmeticLevelOf(level)` | 150 |
| `lib/features/math_diagnostic/domain/elementary_arithmetic_blueprint.dart` | 레벨별 출제(섞기·op 균형·난이도), 시작 레벨·확인 문항, Random 주입 순수 함수 | 200 |
| `lib/features/math_diagnostic/domain/elementary_arithmetic_scoring.dart` | 레벨 통과·멈춤·약한 연산 칸 집계 | 150 |
| `lib/features/math_diagnostic/data/clean_number_filter.dart` | 15.6 필터 | 120 |
| `lib/features/math_diagnostic/presentation/elementary_arithmetic_result_screen.dart` + `widgets/arithmetic_level_ladder.dart` | 결과 한 줄·계단·막대·약한 연산 카드 | 450 |
| `test/elementary_arithmetic_assessment_test.dart` | 아래 T-A1~T-A8 | 250 |

테스트(`flutter test`):
- **T-A1 레벨 매핑 누락 감지:** 초등·수와 식 탭·구현·normal 단원 중 category가 사칙(덧셈·뺄셈·곱셈·나눗셈)이거나 제목에 연산 키워드가 있는 단원은 모두 레벨 1~5 중 하나이거나 명시 제외 목록에 있어야 한다. 아니면 ID 목록과 함께 실패.
- **T-A2 레벨 풀 크기:** 레벨 1~4는 이번 레벨 출제 수 이상의 단원, 레벨 5는 1개 이상(부족하면 경고 메시지로 D16 상기).
- **T-A3 대표 매핑:** `add_01`→1, `mul_07`·`div_adv_02`·`E-MIX-01`→2, `add_13`·`E-DM-02`·`E-DD-03`→3, `add_19`·`E-FM-04`·`E-FD-05`→4, `E-NUM-03`→5. 「소인수」 제목은 소수로 안 잡힘.
- **T-A4 자동 연결:** 가짜 단원(`add_21`, 제목 「분수 덧셈 (세 분수)」, category addition)을 레벨 목록에 넣으면 레벨 4 풀에 자동으로 들어간다.
- **T-A5 섞기 비율:** 레벨별 문항 수와 「이번/앞 레벨」 개수가 15.3 표와 같고, 이번 레벨 안에서 op 최소 1문항씩.
- **T-A6 통과·멈춤:** 80%/60 경계, 「정확하지만 느림」 멈춤, 시작 레벨 확인 실패 시 내려감.
- **T-A7 깨끗한 숫자:** 레벨별로 seed 여러 개로 만든 문항이 15.6 기준을 모두 만족.
- **T-A8 약한 연산·계획:** 칸 집계(≥3문항), 정렬, `selectedUnitIds` 순서, 상태 `weak`.

구현 순서에서는 13장 1단계(도메인) 뒤에 「1-b. 초등 연산평가 도메인 + T-A 테스트(약 600줄)」, 5단계(결과 화면) 뒤에 「5-b. 연산평가 결과 화면(약 450줄)」을 넣는다.

### 15.10 코드 조사에서 발견한 제약 (연산평가)

1. **수의 종류(자연수·소수·분수)를 나타내는 필드가 없다.** `add_*`/`sub_*`는 자연수·소수·분수 단원이 같은 `addition`/`subtraction` 분류다 → 제목 키워드 + id 접두어 + 작은 오버라이드로 판정하고 T-A1로 누락을 잡는다. 장기적으로는 `SkillLevelDefinition`에 선택 필드(`arithmeticNumberKind`)를 두면 키워드 판정이 필요 없어진다.
2. **사칙 혼합 `E-MIX-01~03`이 `placeValue` 분류**라 카테고리 규칙만으로는 빠진다 → 오버라이드.
3. **분수와 소수가 함께 나오는 계산 단원이 없다.** 레벨 5 후보는 변환 단원(`E-NUM-03·07·08`, `E-PCT-06`)뿐이라 풀이 얇다 → D16.
4. 구구단은 `mul_02~mul_20`, `div_02~div_20`(20단까지) 생성형이라 레벨 2 후보가 많다. 11~20단은 응용(행 뒤쪽)으로 잡혀 섞기 문항에 주로 나온다.
5. 「소수」는 소수(decimal)와 소수(prime)가 같은 글자라 제목 키워드 판정에 오인 위험이 있다(현재 초등 연산 단원에는 prime 뜻이 없음을 확인). 「소인수」 제외 규칙과 T-A3으로 막는다.

### 15.11 「중1 시작」 대상과의 관계 (D13)

4.1 표에서 중1 대상의 이전 과정은 「초등」이다. 초등 범위는 연산평가와 겹치므로 선택지는 셋이다.
- (추천) **중1 대상 = 연산능력평가로 대체.** 결과 「연산 N레벨 통과」가 중1 정수·유리수 진도 준비도와 바로 이어진다.
- 영역 진단 유지(도형·측정, 자료와 가능성까지 봄).
- 둘 다: 연산평가 먼저, 원하면 영역 진단 이어서.

---

## 16. 자동학습추천 (2026-11-13 추가, 수학 우선)

사용자 확정 흐름. 이 장은 기존 진단 엔진(1~15장) 위에 **복습 / 시험범위** 자동 추천을 붙인다. 역사적 결정표의 D12(학습계획 안 진입을 먼저)는 그대로 두고, 실제 진입은 아래 16.1의 **통합 로비 버튼(A안)** 을 따른다.

### 16.1 첫 실행·학년·역할

- 학습자 역할이 **학생**이면, 첫 실행에서 학년을 묻고 진단 응시를 권한다. 진단은 「나중에」로 건너뛸 수 있다.
- 역할이 **보호자(교사·학부모)** 또는 **일반학습자**이면 학년 질문과 진단 권유를 건너뛴다.
- 학년과 설정은 프로필에서 다시 고를 수 있다.
- 구현 시점 기준으로 계정에 역할(학생/보호자/일반학습자) 필드가 아직 없다. 역할 필드가 생기기 전에는 첫 실행 분기를 넣지 않고, 프로필 학년만 먼저 둔다(역할 필드 설계는 별도 확인).

### 16.2 진입

- 통합 로비 버튼 **안쪽 오른쪽 위(A안)** 에 「자동학습추천」을 둔다.
- 진단 시작 화면에서 두 길을 고른다.
  - **전체 진단** = 복습 모드. 예: 중2 → 이전 교육과정 전체(4장 범위, 기존 설계).
  - **이번 시험 대비 진단** = 시험범위 모드. 선택한 단원 및/또는 영역(축)만.

### 16.3 복습 모드

1. 학년(중1~고3)을 고른다. 초등 학습자는 영역 진단 대신 15장의 연산능력평가(D5/D13).
2. 이전 과정 전체 진단을 본다. 결과: 학습지 스타일 레이더 + 영역 막대, 직전 진단이 있으면 겹선.
3. 「자동 학습 시작」: 오답 단원 → 같은 단원·선수(같은 레인 앞 단원)·같은 영역 단원 순으로 큐를 만든다. 대상 학년 추천 진도는 뒤에 붙인다.
4. 큐를 다 소화하면 **같은 범위·다른 문항**으로 재진단을 권한다. 결과 화면에 이전 점수 겹선으로 변화를 보여 준다.

### 16.4 시험범위 모드

1. 과목(수학) + 시험 범위(단원 선택) 및/또는 앱 트리 영역(수와 연산, 문자와 식, 방정식·부등식, 함수, 도형·측정 = 진단 축. 자료와 가능성은 막대만)을 고른다.
2. 선택하면 「이번 시험 대비 진단」을 볼 수 있다(해당 범위·영역만 출제). 건너뛰고 바로 추천을 받을 수도 있다.
3. 하루 2~3단원을 추천한다(`dailyQuota`, 기본 3, 2 또는 3만).
4. 완료 단원이 5개가 될 때마다 **누적 복습**을 연다. 같은 날이어도 트리거당 한 번만 열고, 카운터는 0으로 되돌린다.
5. 누적 복습에서 틀린 단원은 큐 앞으로 다시 넣는다.
6. 범위를 모두 마치면 그 범위로 **모의고사**. 이전에 틀린 유형(`wrongTypeCounts`)을 앞에 둔다.

### 16.5 데이터 모델

저장 키는 8장과 같다: `StorageKeys.mathDiagnostic = 'math_diagnostic_v1'`. 최근 진단 5회 + 자동 계획 상태를 한 JSON에 둔다.

```json
{
  "version": 1,
  "hasUsedFreeDiagnostic": true,
  "results": [ "/* 8장 결과 + kind, examUnitIds, examAreaFilters */" ],
  "plan": {
    "mode": "review | examRange",
    "target": "m2",
    "examUnitIds": ["M-QUAD-05"],
    "examAreaFilters": ["function", "equation"],
    "queueUnitIds": ["M-QUAD-05", "M-QUAD-03"],
    "completedUnitIds": [],
    "completedSinceReview": 2,
    "wrongTypeCounts": { "quadratic-formula": 2 },
    "dailyQuota": 3,
    "lastReviewAtMs": null,
    "mockReady": false,
    "requestedBy": null,
    "resultRecipient": null
  }
}
```

- `requestedBy` / `resultRecipient`: 보호자가 진단을 요청하고 결과를 받아 보는 자리. v1은 필드만 두고 화면은 나중에.
- 학습계획 연결은 7장을 유지하되, 자동 추천 큐가 있으면 `composeStudyPlan`의 `selectedUnitIds`를 그 큐로 채운다. 하루 2~3단원 제한은 자동 추천 쪽이 먼저 자른다.

### 16.6 화면 (학습지 테마 — 우주 테마 사용 금지)

사용자 정정(2026-11-13): 진단·결과·계획·로비 진입 화면은 **국어학습실 학습지 톤**을 쓴다. `StudyPlanTheme`, `showCosmicDialog` / `CosmicDialogShell`, `StarryBackground` 같은 우주풍은 이 기능에 쓰지 않는다.

재사용할 기존 위젯·색:

| 용도 | 재사용 |
|---|---|
| 화면 배경 | `KoreanVocabularyPaper` / `KoreanVocabularyPaperPainter` (가로줄 공책, `SocialStudyChrome.paper` 0xFFF6F1E7) |
| 카드 | `SocialStudyChrome.paperCard` 0xFFFFFBF4, 테두리 `line` 0xFFD4C4A8, 모서리 16~20 |
| 글자 | 제목·본문 잉크 `SocialStudyChrome.ink` 0xFF2A241C 또는 국어 학습 `0xFF12345B`. 보조 `inkSoft` 0xFF6E6254. 굵기 w700~w900, 줄간격 약 1.45 |
| 밝은 ThemeData | `elementaryLightStudyTheme()` (primary 0xFF287BC1, 어두운 테마가 글자를 하얗게 만들지 않게) |
| 팝업 | `KoreanChildDialog` (바탕 0xFFF4FBFF, 테두리 0xFF9ED7F2, 버튼 스타일 `filledButtonStyle` / `outlinedButtonStyle` / `textButtonStyle`) |
| 축 막대 색 | `MathDiagnosticAxis.barColorValue` = 학습지 영역색 (파랑 0xFF287BC1, 인감 청록 0xFF1F4E5F, 초록 0xFF2F6B3A, 갈색 0xFF8A6A2F, 적갈색 0xFF8C3A2F, 속도 inkSoft, 확통 0xFF1F6F62). 네온 시안(0xFF7DD3FC) 금지 |

결과 화면 시각:

1. **육각 레이더** (`CustomPainter`): 크림색 카드 위에 그린다. 현재 점수는 `seal`/`primary` 부드러운 반투명 채움, 축 라벨은 잉크색으로 카드 밖에 읽기 쉽게. 50·80 기준선은 `line` 색 얇은 고리. 측정 부족 축은 점선, 범위 없음은 연한 회색. **직전 회차**는 `inkSoft` 겹선(채우지 않음)으로 변화를 보여 준다.
2. **영역 막대**: 축 색 솔리드 막대, 높음/보통/낮음 라벨, 문항 수. 탭하면 대단원 작은 띠와 약한 단원 칩이 펼쳐진다. 전환은 짧은 ease(200~300ms).
3. 속도 카드·약한 단원 목록도 같은 학습지 카드 안에서, 아이 친화적이되 장난감처럼 보이지 않게 간격과 타이포를 맞춘다.

로비 진입 버튼은 통합 로비 카드 스타일을 해치지 않게, 학습지 아이콘(공책·연필)과 짧은 라벨만 오른쪽 위에 얹는다.

### 16.7 구현 단계 (수학만, 단계마다 초록)

- **(a)** 진단 엔진: 축·범위·난이도·블루프린트·채점·저장(`math_diagnostic_v1`)·자동 계획 순수 함수 + 테스트. QuizScreen은 아직 수정하지 않는다.
- **(b)** QuizScreen 진단 모드(별·해금·XP 끔). 수정 전 `.bak_20261113auto`.
- **(c)** 결과 화면 레이더+막대 (학습지 스타일).
- **(d)** 자동 계획 연결(약한 단원, 선수/같은 영역, 하루 2~3, 5단원마다 복습, 틀린 유형 우선 모의고사).
- **(e)** 로비 통합 버튼 + 프로필 학년. 역할 스킵은 역할 필드가 생긴 뒤에 연결.

어휘 진단은 이 단계에 넣지 않는다.


### 16.8 역사·통합사회 일정 진도 계획 (과목 공용 모델)

수학 진단·약점 큐와 달리, 역사와 사회는 **맵(카탈로그) 순서대로 하루 2~3단원을 꾸준히 나가고, 약 5단원마다 기존 모의시험 엔진으로 복습**한다. 학습 계획 문서·스케줄 타입(`StudyPlanDocument`, `StudyPlanTask`, `composeStudyPlan`이 쓰는 같은 JSON)은 과목 비의존이다. 과목은 `subjectId`와 `StudyPlanSubjectAdapter`(또는 동일 계약의 코스 카탈로그)만 갈아 끼운다.

이 모드는 수학 자동추천(16.3–16.4)을 대체하지 않는다. 수학은 기존 진단 흐름을 유지한다.

#### 16.8.1 선택 코스 (기존 콘텐츠만)

역사학습소에서 고를 수 있는 과정:

| 화면 이름 | 코드·식별 | 단원 순서 | 복습 엔진 |
|---|---|---|---|
| 중등 세계사 | `history.world` (콘텐츠 prefix `HST3-`, 중2 세계사) | `historyWorldAreas` / `historyWorldUnits`의 맵 번호 순서 | `HistoryWorldExam` (`SocialQuestion` → `SciencePredictItem`, `CurriculumExam` paper) |
| 중등한국사 | `history.foundation` (중3 한국사, 존 id `h2-*`, 통칭 HST2) | `HistoryTree.foundation.zoneIds` (맵과 같은 존 순서) | `HistoryExam.setupArgs(HistoryTree.foundation)` |
| 고등한국사 | `history.standard` (고1 한국사, 존 id `h1-*`, 통칭 HST1) | `HistoryTree.standard.zoneIds` | `HistoryExam.setupArgs(HistoryTree.standard)` |

사회 교실. **지금은 통합사회만** 넣는다(지리·경제 등 다른 사회 과목은 아직 없음). 통합사회는 이미 있는 두 권이다. 한 과목, 권만 고른다:

| 화면 이름 | 코드·식별 | 단원 순서 | 복습 엔진 |
|---|---|---|---|
| 통합사회1 | `social.integrated1` (영역 `INT1-A*`) | `socialIntegrated1Areas` / `socialIntegrated1Units` | `SocialIntegratedExam`(신설, `HistoryWorldExam`과 같은 변환: `SocialQuestion` → `SciencePredictItem`, `CurriculumExam` paper). 단원 평가·단원 퀴즈 UI는 그대로 두고, 5단원 묶음 복습만 이 엔진을 쓴다. |
| 통합사회2 | `social.integrated2` (영역 `INT2-A*`) | `socialIntegrated2Areas` / `socialIntegrated2Units` | 위와 같음 |

새 문항·새 퀴즈 엔진을 만들지 않는다. 세계사 본문·연습은 통합사회 틀(`SocialIntegratedUnit` / `SocialQuestion`)을 쓰고, 중·고 한국사는 `HistoryForest` 존 + 기존 연습 문항(`SciencePredictItem`)을 쓴다. 이 구조 차이를 어댑터에서만 감춘다.

#### 16.8.2 일정 규칙

1. 학습자가 코스와 하루 할당(`dailyQuota`, **2 또는 3만**, 기본 3)을 고른다.
2. 단원은 **맵에 나온 순서 그대로** 넣는다. 약점 재배치나 레인 선수 삽입은 하지 않는다(수학 복습 모드와 다름).
3. 쉬는 요일은 비어두면 매일 진행. 있으면 그 요일은 건너뛴다.
4. 새로 나간 단원이 **5개**가 될 때마다 그 5개를 범위로 **누적 복습(모의시험)** 과제를 같은 날 뒤에 붙인다. 마지막에 5개가 안 되어도 남은 단원으로 한 번 복습한다.
5. 복습 과제의 `StudyPlanTask.kind`는 `review`이다. `unitId`는 스키마를 늘리지 않고 `review:<id1>,<id2>,...` 형식으로 범위를 적는다. 홈에서 `kind == review`이면 해당 코스의 기존 모의시험 설정으로 연다. 범위는 그 묶음 존/단원만 스코프로 둔다(`CurriculumExamSetupArgs.scopes`를 그 id로 좁히거나, 같은 `poolOf`에 그 id를 넘긴다).
6. 새 단원 과제는 기존 단원 화면으로 연다. 한국사: 해당 존의 학습(주제 화면 또는 맵). 세계사·통합사회: 해당 `unit`의 개념/연습(`SocialIntegratedNotesScreen` / quiz `layer`).

시작일은 오늘, 종료일은 배정에 필요한 학습일만큼 계산한다. `dailyMinutes`는 문서 필드만 채운다(할당×약 15분). 이 모드의 하루 절단은 분이 아니라 단원 수다.

#### 16.8.3 기존 수학 계획을 깨지 않을 것

`StudyPlanRepository`는 지금 `StorageKeys.studyPlan`에 **문서 하나**만 저장한다. 역사·사회 계획을 여기에 그대로 쓰면 수학 계획을 덮어쓴다.

결정: 과목별 맵을 새 키 `StorageKeys.studyPlansBySubject = 'study_plans_by_subject_v1'`에 둔다.

- `save(plan)`은 `plan.subjectId` 칸만 갱신한다. 다른 과목 문서는 그대로 둔다.
- `subjectId == math`(또는 레거시 문서)를 저장할 때는 기존 `study_plan_v1`에도 같이 써서, 예전 `load()` 경로가 깨지지 않게 한다.
- `load()`는 이전처럼 단일 문서를 돌려준다. 우선 `study_plans_by_subject_v1`의 수학(또는 게이트가 요청한 subject), 없으면 `study_plan_v1`.
- 교실의 「학습 계획」은 그 교실 과목 문서를 연다. 수학 로비의 기존 진입은 수학 문서를 연다.

프로필·계정 격리 키 목록(`progress_ownership.progressKeys`)에 새 키를 넣는다.

#### 16.8.4 화면

학습지 톤만 사용한다(16.6과 같음. 우주 테마 금지). 역사 한국사 모의시험 화면 자체는 기존 `CurriculumExamTheme.ink`를 그대로 두고, 이 기능이 새로 만드는 코스 선택·로비 카드만 학습지 톤으로 한다.

- 역사 교실: 통합 로비 카드. 본문 「학습 계획」, 오른쪽 위 「자동학습추천」→ 과정 선택(중등 세계사 / 중등한국사 / 고등한국사) + 하루 2·3단원.
- 사회 교실: 같은 카드. 과정은 통합사회1 / 통합사회2만.
- 「이 계획으로 시작」하면 해당 `subjectId` 문서를 저장하고 학습 계획 홈으로 간다.

#### 16.8.5 구현 단계 (수학 (b)–(e) 초록 이후, 단계마다 초록)

- **(f)** 과목 공용 `composeSteadyProgressionPlan` + `review:` 범위 인코딩 + 테스트. 저장소를 과목별 맵으로 확장(기존 수학 문서 유지).
- **(g)** 역사 3코스 + 통합사회 2권 어댑터(맵 순서 카탈로그). `SocialIntegratedExam` 헬퍼(기존 문항만).
- **(h)** 코스 선택 화면·교실 로비 카드·학습 계획 홈의 과목별 과제 열기(새 단원 / 모의시험 복습).

#### 16.8.6 하지 않는 것

- 역사·사회에 수학식 진단 레이더를 넣지 않는다.
- 세계사 문항을 한국사 `HistoryPractice` 형식으로 다시 쓰지 않는다. `SocialQuestion` 변환만 재사용한다.
- 통합사회 외에 다른 사회 과정을 만들지 않는다.
- 기존 수학 계획 JSON 필드를 지우거나, 수학 `composeStudyPlan` 경로를 이 규칙으로 바꾸지 않는다.
