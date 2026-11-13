# 고등 함수 Word 동기화 P2 작업 보고

기준 지침: `docs/codex/math_function_sync_P2.md`  
기준 원고: `docs/math/revised/개정_H-FN-23_함수의 정의.docx`

## P2-A(+E) · H-FN-23 함수의 정의 — 2026-11-10

### 반영 결과

- Word의 개념 순서인 `함수의 뜻 → 정의역·공역·치역 → 그래프 판정 → 식·구간식`으로 앱 개념 페이지를 다시 배열했다.
- Word의 개념이해 13문항을 모두 반영했다.
  - 객관식 9문항, OX 4문항
  - 문제 문장은 격식체, 설명은 비격식 대화체로 분리했다.
- Word 개념연산 B의 12문항 유형을 기존 문제은행에 반영했다.
  - 함수 판정·식 판정·구간식 4문항
  - 정의역·공역·치역·분모 조건 4문항
  - 함수 개수 세기 4문항
  - 앱 연산 화면의 5지선다 계약 때문에 Word의 주관식 답은 같은 수치를 묻는 5지선다로 바꾸고, 정답 수와 풀이 과정은 Word와 일치시켰다.
- 기존 9개 세부 유형은 유지하고 Word 보강 유형 2개를 추가했다.
  - `map_table_fn` 대응표로 함수 여부 판정: 10문항
  - `codomain_range_myth` 공역과 치역 구분: 10문항
  - 유형 선택창은 총 11유형, 최대 110문항으로 갱신했다.
- 개념 마지막의 유형별 예제도 9개에서 11개로 늘려 연산 유형과 1:1로 맞췄다.
- 작은 화면(800×600)에서 11개 유형을 스크롤해 마지막 유형까지 선택할 수 있는 위젯 테스트를 추가했다.
- 기본 칸에는 모의 4점 초반 문항을 넣지 않았다.
- 학생 노출 문자열에 내부 코드 `H-FN-`가 없는지 테스트했다.

### Word 대조표

| 항목 | Word | 앱 반영 | 결과 |
|---|---:|---:|---|
| 개념 큰 단락 | 4 | 4 | 일치 |
| 개념이해 | 13 | 13 | 일치 |
| 개념연산 B | 3유형·12문항 | 기존 세부 유형에 12문항 반영 | 내용·정답 일치, 주관식만 5지선다화 |
| 보강 신규 유형 | 2 | 2 | 일치 |
| 유형별 예제 | 기존 9 + 신규 2 | 11 | 일치 |

### 수정 파일과 백업

- `lib/features/math_training/data/high_function_theory_pages.dart`
  - 백업: `high_function_theory_pages.dart.bak_20261110a`
- `lib/features/math_training/domain/function_definition_practice.dart`
  - 백업: `function_definition_practice.dart.bak_20261110a`
- `lib/features/math_training/data/function_definition_bank.dart`
  - 백업: `function_definition_bank.dart.bak_20261110a`
- `lib/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart`
  - 백업: `function_definition_type_sheet.dart.bak_20261110a`
- `test/function_definition_practice_test.dart`
  - 백업: `function_definition_practice_test.dart.bak_20261110a`
- `test/high_function_examples_test.dart`
  - 백업: `high_function_examples_test.dart.bak_20261110a`
- 원고 검사 보조 도구: `tool/extract_docx_omml.py`
  - 수정 전 백업: `extract_docx_omml.py.bak_20261110a`

### 검증

- `flutter test test/function_definition_practice_test.dart` — 통과
- `flutter test test/high_function_examples_test.dart` — 통과
- `flutter test test/high_function_theory_test.dart` — 통과
- `flutter test test/high_function_quality_balance_test.dart` — 통과
- `flutter analyze` — 전체 프로젝트의 기존 경고·정보 998건으로 종료(오류 출력 없음)
  - 이번 수정으로 확인된 미사용 보조 함수 1건과 테스트 표현 1건은 정리했다.
  - 수정한 소스 4개와 핵심 테스트 1개를 각각 다시 분석했고 모두 `No issues found`를 확인했다.
  - 전체 경고에는 이번 작업 범위 밖의 기존 파일과 `tmp` 아래 과거 복사본 경고가 포함돼 있다.

### 다음 작업

- P2-A(+E) H-FN-24 일대일함수 Word 대조 및 이식
- H-FN-54 / H-FN-54-1은 기준 Word가 없어 내용 이식하지 않음

## P2-A(+E) · H-FN-24 일대일함수 — 2026-11-10

### 반영 결과

- Word의 개념 순서인 `일대일함수의 뜻 → 그래프·식 판정과 정의역 제한 → 두 직선으로 이루어진 함수 → 일대일함수의 개수`를 앱 개념 페이지에 반영했다.
- Word의 개념이해 13문항을 모두 반영했다.
  - 정답 위치는 Word 순서인 `②, X, ④, ①, O, ⑤, ③, ①, ④, X, ②, O, ⑤`를 유지했다.
  - 문제 문장은 격식체, 개념 설명과 해설은 비격식 대화체로 분리했다.
- Word 개념연산 B의 4유형·16문항을 문제은행에 반영했다.
  - 일대일함수 판정 4문항
  - 두 직선으로 이루어진 함수의 일대일 조건 4문항
  - 이차함수의 정의역 제한 4문항
  - 일대일함수의 개수 세기 4문항
  - 앱 연산 화면의 5지선다 계약에 맞춰 Word의 주관식 문항은 같은 정답을 묻는 5지선다로 바꿨고, 정답 수치와 풀이 논리는 Word와 일치시켰다.
- 기존 진도 기록과 유형 ID를 보존하기 위해 기존 6유형은 변경하지 않고 보강 유형 2개를 뒤에 추가했다.
  - `oto_mono` 증가·감소와 일대일: 10문항
  - `oto_slope` 일차함수의 기울기 조건: 10문항
  - 유형 선택창은 총 8유형, 전체 선택 시 최대 80문항으로 갱신했다.
- 전체 회차는 선택한 유형을 순환하며 고르게 뽑도록 바꿨다. 80문항 회차에서는 8유형이 각각 10문항씩 출제된다.
- 고정 문항과 유형별 생성 문항을 섞어 출제하도록 보강했다.
  - 8개 유형 모두 다회차 고유 stem 30개 이상을 확인했다.
  - 각 유형은 숫자만 바꾼 한 가지 발문이 아니라 최소 3가지 이상의 묻는 방식을 제공한다.
  - 단일 유형 40문항 회차에서 stem 중복 0, 정답 번호별 개수 차 1 이하, 3연속 정답 없음, 2연속 정답 2회 이하를 확인했다.
- 고정 4지선다 2문항은 5지선다로 보완해 전체 문제의 정답 번호를 1~5번에 고르게 배치했다.
- 정답만 유독 긴 보기로 드러나지 않도록 자연스러운 오개념 보기를 보강했고, H-FN-23~30 공통 편향 검사 기준 40% 이하를 통과했다.
- 개념 마지막의 유형별 예제도 기존 6개에 신규 2개를 더해 8개로 맞췄다.
- 작은 화면(800×600)에서 마지막 유형까지 스크롤하고 선택할 수 있는 위젯 테스트를 추가했다.
- 기본 칸에는 모의 4점 초반 문항을 넣지 않았고, 학생 노출 문자열에 내부 코드 `H-FN-`가 없는지 검사했다.

### Word 대조표

| 항목 | Word | 앱 반영 | 결과 |
|---|---:|---:|---|
| 개념 큰 단락 | 4 | 4 | 일치 |
| 개념이해 | 13 | 13 | 문항·정답 위치 일치 |
| 개념연산 B | 4유형·16문항 | 고정 은행에 16문항 반영 | 내용·정답 일치, 주관식만 5지선다화 |
| 보강 신규 유형 | 2 | 2 | `oto_mono`, `oto_slope` 일치 |
| 유형별 예제 | 기존 6 + 신규 2 | 8 | 일치 |
| 전체 유형 선택 | 기존 6 유지 + 신규 2 추가 | 8유형·80문항 | 진도 ID 보존, 균등 배분 |

### 수정 파일과 백업

- `lib/features/math_training/data/high_function_theory_pages.dart`
  - 백업: `high_function_theory_pages.dart.bak_20261110b`
- `lib/features/math_training/data/one_to_one_bank.dart`
  - 백업: `one_to_one_bank.dart.bak_20261110a`, `one_to_one_bank.dart.bak_20261110b`
- `lib/features/math_training/domain/one_to_one_practice.dart`
  - 백업: `one_to_one_practice.dart.bak_20261110a`
- `lib/features/math_training/presentation/quiz/quiz_screen.dart`
  - 백업: `quiz_screen.dart.bak_20261110a`
- `lib/features/math_training/presentation/quiz/widgets/function_definition_type_sheet.dart`
  - 백업: `function_definition_type_sheet.dart.bak_20261110b`
- `test/one_to_one_practice_test.dart`
  - 백업: `one_to_one_practice_test.dart.bak_20261110a`, `one_to_one_practice_test.dart.bak_20261110b`
- `test/high_function_examples_test.dart`
  - 백업: `high_function_examples_test.dart.bak_20261110b`

### 검증

- `flutter test test/one_to_one_practice_test.dart` — 8개 테스트 통과
- `flutter test test/high_function_examples_test.dart` — 통과
- `flutter test test/high_function_theory_test.dart` — 15개 테스트 통과
- `flutter test test/high_function_quality_balance_test.dart` — 통과
- 수정한 이론·은행·도메인·유형 선택창·테스트 파일의 개별 `flutter analyze` — `No issues found`
- `quiz_screen.dart` 개별 분석 — 오류·경고 0, 이번 작업과 무관한 기존 정보 안내 7건

### P2-E 다양성 보강 결과

- 고정 문항만 쓰지 않고 생성기와 Word 고정 문항을 혼합했다.
- 여러 회차를 실측하여 모든 유형이 고유 stem 30개 이상과 묻는 방식 3가지 이상을 충족함을 확인했다.
- 회차 내 중복 0, 유형 균등 배분, 정답 슬롯 균형, 정답 길이 편향 검사를 모두 통과했다.
- H-FN-24는 Word 이식과 P2-E 다양성 보강을 모두 완료한 것으로 판정한다.

### 다음 작업

- P2-A(+E) H-FN-25 일대일대응 Word 대조 및 이식
- H-FN-54 / H-FN-54-1은 기준 Word가 없어 내용 이식하지 않음
