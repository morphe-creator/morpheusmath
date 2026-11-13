# M-GEO 피타고라스·무게중심 개정 Word 반영 + 82·83 등록 (2026-11-12, Asia/Seoul)

## 1. docs Word 반영 (구판 → 창고, 개정본은 기존 파일명으로)

창고: `docs\math_operations\levels\창고\20261112_M-GEO_피타고라스_무게중심\` (기존 창고 폴더가 없어 새로 만듦. 하위 `docs_루트\`, `중등_levels\<원래 폴더>\`)
원본: 바탕 화면 `모페스쿨\개정_M-GEO-…docx` (box 사본과 MD5 동일 확인)

| 단원 | 새 파일(개정본) | 구판 이동 위치 |
|---|---|---|
| 30 | `docs\개념정리_중등도형_M-GEO-30_삼각형18 (무게중심).docx`<br>`docs\math_operations\levels\중등\삼각형_중심\M-GEO-30_삼각형18_(무게중심).docx` | 창고\docs_루트\…, 창고\중등_levels\삼각형_중심\… |
| 31 | `docs\개념정리_중등도형_M-GEO-31_삼각형19 (중선·중점연결).docx`<br>`docs\math_operations\levels\중등\삼각형_중심\M-GEO-31_삼각형19_(중선·중점연결).docx` | 창고\docs_루트\…, 창고\중등_levels\삼각형_중심\… |
| 34 | `docs\개념정리_중등도형_M-GEO-34_삼각형21 (피타고라스1).docx`<br>`docs\math_operations\levels\중등\피타고라스\M-GEO-34_삼각형21_(피타고라스_정리).docx` | 창고\docs_루트\…, 창고\중등_levels\피타고라스\… |
| 35 | `docs\개념정리_중등도형_M-GEO-35_삼각형22 (피타고라스1 · 역).docx`<br>`docs\math_operations\levels\중등\피타고라스\M-GEO-35_삼각형22_(피타고라스_역).docx` | 창고\docs_루트\…, 창고\중등_levels\피타고라스\… |
| 36 | `docs\개념정리_중등도형_M-GEO-36_삼각형24 (피타고라스2 · 특수각).docx`<br>`docs\math_operations\levels\중등\특수_직각삼각형\M-GEO-36_삼각형23_(특수_직각삼각형).docx` | 창고\docs_루트\…, 창고\중등_levels\특수_직각삼각형\… |
| 67 | `docs\개념정리_중등도형_M-GEO-67_삼각형23 (피타고라스2).docx` | 창고\docs_루트\… |
| 76 | `docs\개념정리_중등도형_M-GEO-76_삼각형31 (무게중심과 넓이).docx` | 창고\docs_루트\… |
| 82 (신규) | `docs\개념정리_중등도형_M-GEO-82_삼각형35 (피타고라스 심화).docx` | — |
| 83 (신규) | `docs\개념정리_중등도형_M-GEO-83_삼각형36 (무게중심 심화).docx` | — |

참고: 루트 구판 30·31·34·35·36·67은 약 3KB짜리 빈 틀이었고, 76만 188KB 실제 원고였다. 창고에 12개 보관.

## 2. 82·83 앱 등록 (잠금 칸)

- `lib\features\math_training\data\middle_geometry_levels.dart`
  - `_middleGeo`에 `bool implemented = true` 선택 인자 추가(기존 단원 동작 그대로).
  - 끝(81 뒤)에 `M-GEO-82` 삼각형35 (피타고라스 심화), pythagoreanTheorem, levelNumber 35, `implemented: false` / `M-GEO-83` 삼각형36 (무게중심 심화), triangleCenters, levelNumber 36, `implemented: false`.
- `lib\features\math_training\domain\geometry_skill_tree.dart`: `middleTriangleLevelIds` 끝에 82, 83 → 표시 Lv35, Lv36.
  - 81처럼 「뒤에 이어 붙이는」 기존 규칙을 따랐다. 36 뒤에 끼우면 37~81의 표시 번호(Lv25~34)가 모두 밀리므로 하지 않았다.
- `lib\features\math_training\domain\curriculum_progress_tree.dart`: 중3-2 「피타고라스2」 줄 `['M-GEO-67','M-GEO-36','M-GEO-82']`, 중2-2 「삼각형의 성질」 줄 끝(76 뒤)에 83.
- 잠금 칸 동작: `implemented: false`이면 스킬트리에서 흐리게 보이고 눌러도 잠김 안내만 뜬다. 숙제·대결·워크시트·완료율에서도 빠진다(기존 H-FN 심화 칸과 같은 방식).
- 주의: 문항 생성기에 82·83 분기가 없어 기본값(다각형 내각) 문항으로 빠진다. **이식 전에 implemented를 풀면 안 된다.**

## 3. 테스트 조정 (모두 .bak_20261112geo 백업)

- `test\middle_geometry_display_order_test.dart`: 삼각형 줄 길이 34→36. 「모든 M-GEO는 implemented」 검사에 `pendingPort = {'M-GEO-82','M-GEO-83'}` 예외.
- `test\middle_geometry_theory_coverage_test.dart`: 이론 커버리지 검사에서 82·83 제외.
- `test\middle_geometry_pythagoras_split_test.dart`: 피타고라스2 줄 기대값에 82 추가.
- `test\middle_geometry_20261027_reinforce_test.dart`: 삼각형 줄 길이 36, `sublist(28)` 끝에 82·83 추가.
- 이식 끝나면 위 예외(pendingPort, 82·83 제외)를 풀 것.

## 4. 결과

- `flutter test` (관련 18개 파일: middle_geometry_* 13개, curriculum_progress_tree, curriculum_placement, math_homework_catalog, duel_math_scope, math_problem_generator_smoke): **146개 모두 통과**.
  - 첫 실행 때 실패 2건: pythagoras_split(피타고라스2 줄 정확 비교), reinforce(삼각형 줄 길이 34 고정). 원인은 82·83 추가로 기대값이 바뀐 것. 위처럼 기대값을 갱신해 해결.
  - 처음에 elementary_*·high_* 등 54개 파일을 한꺼번에 돌렸는데 `elementary_answer_consistency_test`(초등 60600문항 감사)에서 15분 넘게 진행이 없어 중단했다. 이번 변경과 무관한 무거운 감사라 대상에서 뺐다. 그 시점까지 실패는 없었다.
- `flutter analyze` (수정 Dart 7개): **No issues found** (오류 0).
- 커밋·빌드·배포·Firebase 없음.

## 5. 백업 파일 (.bak_20261112geo)

- lib: middle_geometry_levels.dart, geometry_skill_tree.dart, curriculum_progress_tree.dart
- test: middle_geometry_display_order_test.dart, middle_geometry_theory_coverage_test.dart, middle_geometry_pythagoras_split_test.dart, middle_geometry_20261027_reinforce_test.dart
- docs\codex\math_edit_map.md

## 6. 남은 일 (앱 이식)

앱 Dart는 아직 구판 내용이다. Word 개정본과 맞추려면:

| 단원 | 현재 개념 Dart | 현재 문항 Dart | 이식할 것 |
|---|---|---|---|
| 30 | theory_pages `centroid` | generator `_centroidProblem` | 중점연결·닮음으로 2:1 설명, 색 상자 3종, 개념확인 OX 8, 유형 확장(30문항 다양성) |
| 31 | theory_pages `midseg` | `_midsegmentProblem` | 보강 유형·개념확인 |
| 34 | theory_pages `pythLen` | 34 전용 분기(946행 근처) | 피타고라스 수(3·4·5 등 n배), x² 값 묻기 유형, 「이 단원에서 쓰는 수」 절 |
| 35 | `pythConv` | 35 분기 | 예각·둔각 판별 |
| 36 | `specialRt` | 36 분기 | 1:1:√2, 1:√3:2 유도 |
| 67 | `pythRoot` | `_pythagoreanRootProblem` | x²=5 → √5 연결, 좌표 거리, 직육면체 대각선 |
| 76 | reinforce_pages `_centroidAreaCycle` + theory | `_centroidAreaProblem` | 보강 유형 |
| 82 | 없음 | 없음 | 신규: 입체·종이접기·세 반원·최단거리 개념 페이지 + 생성기 분기 + 테스트, 그 뒤 implemented 해제 |
| 83 | 없음 | 없음 | 신규: 좌표 평균, A=3G−B−C, G′ 개념 페이지 + 생성기 분기 + 테스트, 그 뒤 implemented 해제 |

이식 뒤 할 일: `conceptRevised: true` 표시, 해당 단원 테스트 보강, 이 지도(`math_edit_map.md`)의 「앱 Dart는 구판」 표시 제거.
