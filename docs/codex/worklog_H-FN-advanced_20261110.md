# H-FN 심화 칸 이식 작업 로그 (2026-11-10, 시작 18:04 KST)

- 요청: 사용자 [pt1519u] '심화쪽은 아직 왜 안넣었어?' → 28~30 기본 칸 완료 후 심화 칸을 같은 방식으로 이식.
- 규칙: 5지선다, 정답 슬롯 규칙, 유형별 4모드 이상, 고유 stem 30 이상, 회차 내 중복 0, FixedDeck, stepper 10~40(기본 20), recordsLevelUnlock, 백업 .bak_20261110t, 커밋/삭제 금지, flutter test만, analyze는 끝나고 1회.

## 0. graph_items 2건 이전부터 실패 근거
- practice_core.dart를 28~30 작업 직전본(.bak_20261110p)으로 되돌려 high_function_graph_items_test만 실행 -> 여전히 2건 실패(+0 -2). 복원 후 해시 동일 확인.
- 그 테스트가 쓰는 function_definition_bank.dart 마지막 수정은 11/10 10:47(28~30 작업 16시 이전), 테스트 파일은 10/30. 28~30 작업은 이 둘을 건드리지 않음 -> 이전(H-FN-23 FixedDeck 도입 단계)부터 있던 실패.

## 1. 범위·설계
- 심화 칸 9개(23-1, 24-1, 24-2, 25-1, 25-2, 27-1, 28-1, 29-1, 53), 유형 45개. H-FN-54/54-1(모의)은 Word가 없어 범위 밖이다.
- 폴더 lib\features\math_training\advanced\function\ 에 모은다: adv_common.dart(AdvUnit·Scn·공용 도우미), advanced_function_units.dart(목록), unit_<칸>.dart(칸마다 유형·고정문항·생성기).
- 고정 문항은 Word의 B 문제와 보강 예제를 손으로 옮긴다. 생성기는 격자·전수 조사로 정답을 따로 검증한다(GenCheck).

## 2. H-FN-23-1 구현
- unit_23_1.dart 작성: 5유형, 유형당 묻는 방식 5~6가지, 고정 문항 14개. smoke(12회차x10문항) 유형별 회차 고유 stem 116~120, 생성 고유 stem 482 이상, check 실패 0.


## 3. H-FN-24-1 구현
- unit_24_1.dart 작성: 5유형(일대일함수 판정, 계수·상수 범위, 절댓값·유한 정의역·세 구간, 유한 정의역 개수, 등호로 깨지는 경우), 고정 14개. 치역을 구간으로 계산하는 Seg 검증기로 정답을 따로 확인. smoke 회차 고유 stem 116~120, check 실패 0.


## 4. H-FN-24-2 구현
- unit_24_2.dart 작성: 5유형(정의역 제한, 이차+직선 만나기, 이어지지 않는 범위, 축의 한쪽, 조각이 만나지 않아도 일대일), 고정 14개. 이차 조각 축 판정과 치역 구간 계산(QSeg)으로 정답을 따로 확인. smoke 회차 고유 stem 115~120, check 실패 0.


## 5 H-FN-25-1 구현 (unit_25_1.dart)
- 유형 5: adv_bij_judge, adv_bij_const_R, adv_bij_interval, adv_bij_boundary_owner, adv_bij_two_piece_const (유형당 묻는 방식 4~5, 고정 14문항).
- 스모크: GenCheck 실패 0, 회차 고유 stem 118~120/120, 생성 고유 stem 885~1060.
- 고친 것: 두 조각이 똑같은 식인 보기 제거, "일대일대응일 때, 함수…일 때" 중복 문형 정리, abs_k의 계수 0 제거.

## 6 H-FN-25-2 구현 (unit_25_2.dart)
- 유형 5: adv_bij_quad_ends, adv_bij_letter_dom, adv_bij_quad_line, adv_bij_half_line, adv_bij_convex (유형당 묻는 방식 5~6, 고정 14문항).
- 새 검증 도구(adv_common): imgsTile, qsegsBijective, mixBijectiveR, rayOf, ySet. 정답은 전부 격자 탐색 + 치역 구간 계산으로 따로 확인.
- 스모크: GenCheck 실패 0, 생성 고유 stem 954~1049.
- 고친 것: ray_pq·ray_km은 축 바깥쪽 끝도 일대일대응이라 해가 하나로 정해지지 않았다 → f(0)=상수 조건을 더하고(ray_pq), 끝점 t가 주어진 m 구하기(ray_m)로 바꿈.

## 7 H-FN-27-1 구현 (unit_27_1.dart)
- 유형 5: adv_ci_coeff, adv_ci_compose, adv_ci_count_intersect, adv_ci_rational_const, adv_ci_comp_id (유형당 묻는 방식 4~5, 고정 14문항).
- 정답은 전부 열거(모든 함수 n^n, 모든 일대일대응, 정수 격자의 교차곱 비교)로 따로 확인. 〈보기〉 문장 10개의 참/거짓도 모든 f를 열거해서 확인.
- 스모크: GenCheck 실패 0, 회차 고유 stem 117~120/120, 생성 고유 stem 892~1078.

## 8 재개 (18:54, 한국 시간)
- 점검: advanced\function 폴더에 adv_common, advanced_function_units, unit_23_1·24_1·24_2·25_1·25_2·27_1이 있다(6칸 완료·스모크 통과). .bak_20261110t 백업은 아직 없다(기존 lib 파일을 아직 안 고침).
- 남은 일: 28-1(Word는 읽음) → 29-1 → 53 → 배선(생성기·quiz_screen, 고치기 직전에 다시 읽기) → 테스트 3종 → 기존 테스트 재확인 → 스모크 파일 보관 → analyze 1회.
- 영어·미분 Word 작업이 같은 PC에서 동시에 돌고 있어서 함수 폴더와 함수 전용 파일 외에는 건드리지 않는다.

## 9 H-FN-28-1 구현 (unit_28_1.dart)
- 유형 5: adv_comp_table_graph, adv_comp_piece_coeff, adv_comp_eq_count, adv_comp_fn, adv_comp_graph_read (유형당 묻는 방식 5, 고정 14문항).
- 정답 확인: 표 합성은 직접 계산, 반복 합성은 실제로 n번 반복, 방정식 근의 개수는 판별식 계산과 1/64 간격 부호 변화 탐색 두 가지로 대조(어긋나는 경우는 출제하지 않음), 함수 개수는 모든 f 열거, a_sum은 이차방정식 풀이와 정수 a 전수 탐색 대조.
- Word B-11은 수식이 깨져 f(x)=x−2로 보이지만 해설(f(t)=1에서 t=1,3 / f(x)=3에서 x=−1,5, 답 4)이 f(x)=|x−2|에서만 성립한다 → |x−2|로 복원해서 넣었다(보고에 적음).
- 스모크: GenCheck 실패 0, 회차 고유 stem 117~120/120, 생성 고유 stem 750~1071.

## 10 H-FN-29-1 구현 (19:12)
- unit_29_1.dart 작성(5유형: adv_inv_exists/yx_meet/compose/self/meet_area, 각 5~6 묻는 방식), 고정 14문항(B-1~12+보강2), advanced_function_units.dart에 buildUnit291 등록.
- 스모크 테스트 GenCheck 실패 0. 직접 검산(전수/격자/Vieta·수치근)으로 정답 검증.
- PowerShell here-string 파싱 문제로 이번 파일은 box에서 작성해 CopyFromBox로 전달함.
- 다음: H-FN-53 (unit_53.dart).

## 11 H-FN-53 구현 (19:19)
- unit_53.dart 작성(5유형: exam_comp_inv/oto_count/graph_yx/multi_cond/inv_comp_val, 각 5~6 묻는 방식), 고정 14문항(B-1~12+보강2), buildUnit53 등록.
- 스모크 GenCheck 실패 0. Word 정답 위치(옵션 번호)와 값을 B-1~12 전부 대조해 일치 확인.
- 29-1 해설 변수 표기(f(b)... x→b)·조사 보정 포함. 다음: 공용 파일 배선(백업 .bak_20261110t 먼저).

## 12 공용 파일 배선 1 (19:20)
- 백업 생성: high_function_problem_generator.dart / math_problem_generator.dart / quiz_screen.dart (.bak_20261110t).
- high_function_problem_generator.dart: AdvancedFunctionUnits.byLevel(levelId)?.round(...)를 _tidyMinus 앞에서 분기(+import).
- math_problem_generator.dart: AdvancedFunctionUnits.has(levelId)이면 raw 경로(MC 셔플/표준해설 건너뜀) + import.
- 다음: quiz_screen.dart 배선(고치기 직전에 다시 읽기).

## 13 quiz_screen.dart 배선 (19:21)
- 편집 직전에 다시 읽고 6곳만 수정: import 2줄, _usesFunctionTypeSheet(+AdvancedFunctionUnits.has), _typeTallies 기본 분기(adv.countsForGate), 유형 시트(adv.types, fixedSessionCount null, 표준 unlockHint), perType(AdvUnit.perTypeCount=10), catalogIds(adv.types).
- recordsLevelUnlock/스테퍼(10~40, 5단위, 기본 20)는 기존 FunctionDefinitionPractice 기본 분기를 그대로 사용.
- 다음: 테스트 3개 작성, 기존 테스트 재실행.

## 14 테스트 3개 작성 (19:23)
- test\advanced_function_diversity_test.dart / _unlock_test.dart / _practice_test.dart (9개 칸 전체 루프). 한 파일씩 실행.

- unlock_test 6/6 통과, diversity_test 8/8 통과(고유 stem≥30, 회차 중복 0, 슬롯 규칙, 문어체/금지어, 고정 문항 30회차 도달, GenCheck 0).

- practice_test 6/6 통과(unit_25_1 해설 '이어서'→'이니까'로 조사 규칙 맞춤). 다음: 기존 테스트 한 파일씩 재실행 → tmp_oto\adv_regress.txt 에 기록.

## 15 회귀 테스트·정리 (19:36)
- 기존 테스트 32개 파일 한 개씩 재실행(tmp_oto\adv_regress.txt): high_function_graph_items_test 2건만 실패(§0과 같은 2건, function_definition_bank 그래프 문항 집합 기대값), 나머지 전부 통과.
- 정리: unit_25_2 임시 조건 3곳 제거. 해설 버그 1건 수정(three_unknown: 경계 값 설명이 '−5=0'처럼 어긋남 → 왼쪽 값·오른쪽 값+c로 바로잡음).

## 16 스모크 테스트 보관·analyze (19:37)
- test\zz_adv_smoke_test.dart -> tmp_oto\zz_adv_smoke_test.dart.txt 로 이동(삭제 아님). 이제 flutter analyze 1회 실행.

- flutter analyze 1회 결과(tmp_oto\adv_analyze.txt): 전체 1017건(기존 info 위주), error 0, warning 3건 모두 내 파일 -> unit_25_2 _qlTail 삭제, practice_test 미사용 import 2개 삭제로 해결. 내 파일의 info 14건(중괄호·보간·문서 주석 꺾쇠)은 동작과 무관해 그대로 둠. analyze 재실행 없음. 수정 후 diversity/practice 테스트로 컴파일·동작 재확인.

- 정리 후 테스트: practice 6/6, diversity 8/8, unlock 확인. 심화 칸 작업 종료, 보고 단계.

## 17 재개 확인 (19:4x)
- 로그·.bak_20261110t 3개·advanced\function 파일 11개 상태 확인: 9개 칸 이식, 테스트, analyze 1회, 정리 모두 완료. 반복 작업 없음. 노트북(모르페우스2)에는 morpheusmath·로그가 없어 DESKTOP-GK8BP32 기준으로 확인.
