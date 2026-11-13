# 모페스쿨 수학 수정 진행 로그 (2026-11-01, Stage A: 버그)

- 작성: 2026-11-01 23:30경 (Asia/Seoul, UTC+9)
- 범위: Stage A(버그 7항)만 처리. **Stage B(P1 공백 레벨 신설)는 아직 시작하지 않음.**
- 원칙 준수: 기존 레벨 ID 변경 없음 · `lib/features/history`, `docs/history`, Codex 소유 `memory_h1_*` 미접촉 · ColorBurst 미접촉 · git 미사용 · 모든 파일 UTF-8(BOM 없음)·LF 유지 · 수정 전 mtime/SHA-256 확인 + `.bak_20261101<letter>` 백업(덮어쓰기 없음)

## 1. 변경 요약

| # | 항목 | 조치 | 파일 |
|---|------|------|------|
| 1 | SEQ-19 무한 루프 | (a₁, r) 63쌍(a₁ 1~9 × r ∈ {2,3,4,5,-2,-3,-4}, 항 ≤ 900)을 섞어 한 바퀴 돌고, 소진되면 다시 섞어 반복 → **항상 종료**, 40문항은 모두 서로 다름(count 1000도 즉시 종료). 보기 오답 생성에 r=-4, 5 대응 추가 | `arithmetic_sequence_problem_generator.dart` |
| 1+ | SEQ-24 (같은 유형 버그, 추가 발견) | (r,k,C) 96쌍이라 count ≥ 100에서 멈춤 → 600회 연속 중복이면 "낸 문제 목록"을 비우고 반복 허용 | 같은 파일 |
| 2 | H-CB-05 중복조합 | `generateAsync`에서 H-CB-05를 JSON 뱅크보다 **생성기 우선**으로 라우팅(구 뱅크 `H-CB-05.json`은 "조건 있는 조합"이라 제목과 달랐음; 파일은 보관). 생성기도 1문형 → **7문형**(과자 선택, ₙHᵣ 값, 음이 아닌 정수해, 양의 정수해, 각 종류 1개 이상, 같은 사탕 분배, (x+y+z)ⁿ 전개식 항의 개수). 해설은 "○ r개 + 칸막이 n-1개" 유도 포함. 표기는 ₃H₄, (x+y+z)⁵처럼 유니코드 첨자 | `math_problem_generator.dart`, `high_probability_problem_generator.dart` |
| 3 | H-CB-06 제목↔내용 | 제목을 내용(같은 것이 있는 순열 n!/(p!q!…))·이론 페이지 제목(조합6 — 같은 물건의 배열)에 맞춰 `Lv6. 같은 물건의 배열` / `Lv6. Arrangements with identical objects`로 변경. **ID·번호 불변** | `high_combination_levels.dart` |
| 4 | 빈 뱅크 H-PE-07·H-PE-08·H-CPX-07 | 뱅크 파일(`problems: []`)은 7월에 의도적으로 비운 것이라 이미 생성기로 fallback 중이었음 → 뱅크가 다시 채워져도 생성기가 우선하도록 `generateAsync`에 명시. 또한 문항 폭이 부족해서 보강: H-PE-07/08 문형 2→4개씩(n=6~11), 24종 서로 다른 문항(기존 10종). H-CPX-07 문항의 마지막 항 `n·i^n`(문자 n 그대로 출력되던 버그) → 실제 지수 위첨자(`10·i¹⁰`)로 수정 + 중복 방지 | `math_problem_generator.dart`, `high_probability_problem_generator.dart` |
| 5 | M-ADD/SUB/MUL/DIV-07~11 | **연결하지 않음.** `middle_number_levels.dart` 240·260·278·303행 주석에 "무리수 연산은 트리에서 숨김 (M-IRR 행에서 다룸). ID·생성기는 진도 호환으로 유지"라고 명시 → 의도된 숨김. 20개 모두 정의·생성기 정상, 레인 노출 없음, M-IRR-01~14 레인(중3 1학기)이 담당 | (변경 없음, 테스트로 고정) |
| 6 | M-QUAD-13 | **보고만(제거 안 함).** `M-QUAD-13 '두 근의 합과 곱'` = 근과 계수의 관계. 2015 개정 이후(2022 개정 포함) 근과 계수의 관계는 중학교 범위가 아니라 **고1 공통수학1(복소수와 이차방정식)** 소관임. 현재 중3 이차방정식 트리(equation_skill_tree)에 남아 있으며 M-QUAD-12(해가 주어진 상수)와 순서가 이어짐. 결정은 사용자 몫 | (변경 없음) |
| 7 | 테스트 | 아래 §3 | `test/math_fix_stage_a_test.dart`(신규), `test/high_perm_comb_suitability_test.dart`(조정) |

## 2. 파일별 백업·해시 (경로 기준 `C:\Users\janghwi\StudioProjects\morpheusmath\`)

| 파일 | 수정 전 mtime (Asia/Seoul) | 수정 전 SHA-256 | 백업 | 수정 후 SHA-256 |
|------|------|------|------|------|
| `lib\features\math_training\data\arithmetic_sequence_problem_generator.dart` | 2026-10-30 11:09:35 | 25164789ce006a7ae86cfe85e2c25f2ef0f5226d68f8dd3f0806d9b8d87f3991 | `.bak_20261101a` (원본), `.bak_20261101b` (SEQ-19 수정 직후·SEQ-24 수정 전 5559e239…) | 53936813594a95332ffc6cf2d10a41086c496c1a4164dd955343d02bad02768a |
| `lib\features\math_training\data\high_probability_problem_generator.dart` | 2026-10-31 00:01:39 | 21f95929e8a37381325ca6ba353e53a84b5e91998e8e11ff900051e545863977 | `.bak_20261101a` | 489ef1cbec9919f535eae393fd2b513d78454df1a18be21152b707caa61ab9ea |
| `lib\features\math_training\data\high_combination_levels.dart` | 2026-06-01 16:16:44 | 57fd9974bf4c1b23b879f1876608f62c73e13a9ac4f029229d537a21d3c38f41 | `.bak_20261101a` | ceabcca636776b0502924b40481220d236f8c020f5539ec405d422483328b05a |
| `lib\features\math_training\data\math_problem_generator.dart` | 2026-10-30 11:12:01 | 02c5154add8502600a9155e841338b0ec98a46938bf023929da0241cf227a6e4 | `.bak_20261101a` | 80adf0b3b3d7590808fb78676654f4763cb41db02597f5f65fa08c523335fe72 |
| `test\high_perm_comb_suitability_test.dart` | 2026-10-31 00:07:31 | 3d39495352e77866aa30146eee15105187309764af4dab3fdc511655e3723290 | `.bak_20261101a` | 647b7821d3e6b93e781514997b962ffd2dccf9d9e443d14b8882c266effaffba |
| `test\math_fix_stage_a_test.dart` | (신규) | — | — | 8f614d3548f84bb3e990ef8bc014d42d94fc2ae289247152d865c6115c0b1928 |
| `docs\codex\math_fix_log_20261101.md` | (신규, 이 문서) | — | — | — |

- 변경하지 않고 둔 것: `assets\questions\high\H-CB-05.json`(40,008 B, BOM 포함 원본 그대로), `H-PE-07.json`, `H-PE-08.json`, `H-CPX-07.json`(빈 뱅크 그대로).
- 전체 수정 파일 BOM 없음, CRLF 0(원본과 동일하게 LF).

## 3. 테스트·분석 결과

- `flutter analyze`(프로젝트 전체): **error 0**, warning 6(전부 기존: `function_definition_type_sheet.dart` 1건 + `tmp\social_review_fix_*` 5건, 내가 건드린 파일에는 error/warning 0), info 다수는 기존.
- `flutter test`(파일 1개씩 실행, dart test 미사용):

| 테스트 파일 | 결과 |
|------|------|
| `test\math_fix_stage_a_test.dart` (신규, 20개) | **All passed** |
| `test\high_perm_comb_suitability_test.dart` (조정, 46개) | **All passed** |
| `test\seq19_a1r_answer_test.dart` | All passed |
| `test\high_counting_perm_comb_theory_dual_test.dart` | All passed |
| `test\high_perm_comb_theory_coverage_test.dart` | All passed |
| `test\high_probability_theory_density_test.dart` | All passed |
| `test\high_training_completeness_audit_test.dart` | All passed |
| `test\math_problem_generator_smoke_test.dart` | All passed |
| `test\high_complex_eq_test.dart`, `high_complex_lv123_test.dart`, `high_complex_mul_test.dart`, `high_complex_square_sign_test.dart`, `high_matrix_complex_theory_test.dart` | All passed |
| `test\math_no_korean_short_answer_test.dart` | All passed |
| `test\high1_uniqueness_audit_test.dart` | **실패(기존)** — `H-EQ-18 unique=14`, `H-EQ-19 unique=12` (H-EQ 생성기, 이번 수정과 무관) |
| `test\middle_number_ops_review_test.dart` | **실패(기존)** — "기본도형4 꼭지각 ABC"(M-GEO-04) 1건, 이번 수정과 무관 (나머지 11개 통과) |

신규 테스트가 고정하는 내용:
1. SEQ-19: count 12/40/200/1000 모두 정확히 count개 반환(30초 제한), 40문항 전부 서로 다름, 4지선다·정답 보기·앞 4항 일치, a₁·r 다양성. SEQ-24: count 40/100/300 종료.
2. H-CB-05: 레벨 제목에 "중복조합", `generateAsync` 40문항 모두 중복조합·서로 다른 문항·6종 이상 문형, **정답을 전수 열거(직접 세기)로 독립 검증**.
3. H-CB-06: ID H-CB-01~13 그대로, 제목 "같은 물건의 배열", 문항 정답이 n!/(p!q!…)와 일치.
4. 빈 뱅크: 3개 파일의 `problems`가 실제로 비어 있음 + `generateAsync`가 20문항·전부 다름. H-CPX-07 마지막 항이 실제 지수(위첨자)이고 정답 보기가 직접 합산한 값과 일치. H-PE-07/08 8개 문형 정답을 순열 전수 열거(n ≤ 8)로 검증.
5. M-ADD/SUB/MUL/DIV-07~11: 20개 레벨 정의·생성기 존재, 어떤 진도 레인에도 없음, M-IRR 레인 존재.

기존 테스트 조정: `high_perm_comb_suitability_test.dart`의 "H-PE-07은 배제·비인접, H-PE-08은 슬롯 배제" 테스트는 문형이 2개뿐이라는 가정(그 외는 `fail`)이어서, 새 문형을 먼저 판별하는 분기만 추가(기존 분기·기대식은 그대로).

## 4. 부수 발견 / 확인 필요(수정하지 않음)

1. **H-CPX-05/06**: `i^{n}`, `i^$n`처럼 caret 표기가 남아 있음(H-CPX-06: `i + i² + ⋯ + i^43`). 규칙(진짜 위첨자)에 어긋남 → Stage B 이전에 같이 고칠지 결정 필요.
2. 문서 내보내기 파일(`docs\all_theory_export.json`, `docs\_s_grade_levels.json`, `docs\_v3_1r_rebuild_index.json`, `docs\_guide_v3_1.txt`, `docs\math_operations\levels\00_INDEX.md`)에는 H-CB-06의 옛 제목 "일부 같은 물건의 조합"이 남아 있음(자동 생성물로 보고 손대지 않음; 다음 내보내기 때 갱신됨).
3. H-CB-01~13 전 레벨이 JSON 뱅크를 먼저 쓰는 구조(H-CB-05만 생성기 우선으로 바꿈). 나머지 뱅크의 내용↔제목 일치 여부는 별도 점검 대상.
4. 작업 중 실수 1건: CopyFromBox 경로 인자 오류로 수정본 6개가 `C:\Users\janghwi\`에 임시 복사됐으나, 원본 해시 재확인 후 의도한 위치로 이동했고 임시 사본은 남아 있지 않음.
5. PC 임시 파일(분석용, 프로젝트 밖): `%TEMP%\mm_cov\`, `mm_cov.zip`, `%TEMP%\mm_json\`, `mm_json.zip`, `mm_grep.txt`, `C:\Users\janghwi\agent-tools\…txt` — 삭제 여부 미확인(사용자 답 대기).

## 5. 다음 단계

Stage B(P1 공백 레벨: 기하, 미적분, 확통 등)는 사용자가 재개를 지시할 때 시작. 신규 레벨은 기존 등록 패턴(레벨 파일 · 생성기 · 이론 페이지 · 진도 레인 · docs 워드 파일 · 맵 번호)에 맞춰 추가.
