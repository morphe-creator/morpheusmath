# 공통수학1 곱셈공식 보강 2차 `CM1-POLY-20261220-A02`

외장하드 공통수학1 교재의 인쇄면 28~30쪽과 실제 앱 생성기를 대조했습니다. 기존 Lv6·7은 전개 중심이어서 조건으로 식의 값을 구하는 두 유형만 새로 작성했습니다. 문장·수치·보기·해설은 원문을 옮기지 않았습니다.

| 레벨 | 유형 ID | 추가 문항 |
|---|---|---|
| Lv6 `H-POLY-06` | `IDENTITY-SQUARE-VALUE` | 두 수의 합 또는 차와 곱으로 제곱의 합 구하기: 기초 1, 표준 2 |
| Lv7 `H-POLY-07` | `IDENTITY-CUBE-VALUE` | 합과 곱으로 세제곱의 합 구하기, 또는 제곱의 합에서 곱을 먼저 구하기: 표준 2, 응용 1 |

파일: `lib/features/math_training/data/high_polynomial_gap_batch_a02.dart`.

- 문항별: 해당 항목에 `enabled: false`를 지정합니다.
- 유형별: `disabledMathGapA02Types`에 유형 ID를 넣습니다.
- 배치 전체: `mathGapA02Enabled = false`로 바꿉니다.
- 기존 문제, 진도 키, 세션 문항 수는 유지합니다. 대상 레벨의 3·8·13번째 자리에서만 새 문제가 나오며, 1~2문항 세션에는 나오지 않습니다.

