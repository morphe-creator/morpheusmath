# 영문법 학습소 나무1 정리 + 31-1 조동사2 (2026-11-11)

- 시각: 2026-11-11 14:00 KST (Asia/Seoul)
- 승인: t1573u / pt1573u
- 범위: 앱 Dart만. Word는 원본으로만 읽음. 커밋·빌드·배포 없음. ColorBurst 미접촉. 기존 단원 번호 유지.
- 백업 접미사: `.bak_20261111gw` (편집 전 복사, 삭제 없음)

## 한 줄 요약

나무1(00–51, 07B)과 응용(81–89)의 우선 이론 정리를 반영하고, 조동사2를 표시 번호 31-1(id: `E-GR-B-15B`)로 조동사1 바로 뒤에 끼웠습니다. 기존 32 이후 번호·unitIndex는 밀지 않았습니다.

## 변경 파일

### 신규
- `lib/features/english_grammar/data/grammar_modal2_track.dart`
- `lib/features/english_grammar/data/grammar_practice_modal2_bank.dart`
- `test/grammar_modal2_test.dart`

### 수정 (백업 `.bak_20261111gw`)
- `grammar_prep_track.dart` (24)
- `grammar_tense_track.dart` (16, 19, 14 제목)
- `grammar_basic_unit1.dart` (01, 31-1 등록)
- `grammar_unit1_patterns.dart` (13 어조)
- `grammar_perception_track.dart` (49 어조)
- `grammar_eval1_track.dart` (50 어조)
- `grammar_eval2_track.dart` (51 어조)
- `grammar_inversion1_track.dart` (81 어조)
- `grammar_that_roles_track.dart` (86 어조)
- `grammar_to_v_gerund_track.dart` (88 어조)
- `grammar_qty_track.dart` (07B)
- `grammar_perf_prog_track.dart` (85)
- `grammar_agreement_track.dart` (02)
- `grammar_article_zero_track.dart` (04)
- `grammar_modal1_track.dart` (31 예고)
- `grammar_passive4_track.dart` (28 예고)
- `grammar_practice_banks.dart`
- `grammar_practice_session.dart`
- `grammar_map_layout.dart` (`unitNameInside` 31-1 접두 제거)
- `grammar_manuscripts.dart` (가족 id `E-GR-B-15B` 등록만)
- `test/grammar_map_layout_test.dart`
- `test/grammar_participle_test.dart` (31-1 삽입 뒤 인접)
- `test/grammar_cycle1_capstone_test.dart` (02·04 이론 쪽 수 상한 8→10)

### 복원(최종 원본과 동일)
- `grammar_cycle3_causative_track.dart` — 43–46 제목을 A로 바꿨다가, 기존 규약(내용 절 미니문항 + 끝 페이지 `개념확인 B`)과 테스트에 맞춰 백업본으로 되돌림.

## 단원별 수정 요지

- **24 전치사1**: `prep_track_content.json`으로 끊긴 본문 복구. about 예는 `a book about animals`(주제)와 `about ten cookies`(대략)를 분리. 개념확인 A/B 추가. 전치사2 예고를 닫고, 07에서 형식을 안 바꿈 + 이 단원에서 의미 자리·결합까지 살펴보았다고 마무리.
- **16 과거**: 목표, 규칙/불규칙 형태 한 쪽, 과거 습관 짧게(used to/would는 31-1로 연결), 개념확인 A/B, 마지막 한 줄.
- **19 시제 종합**: 제목을 ‘지금까지 배운 시제 지도’로 바꾸고, 완료 시제는 다음 단원부터라고 예고.
- **01 문장의 핵심**: 끊긴 문장 복구(“목적어처럼 대상을 적어 주는 말이 있으면…”). 목표(00=읽는 태도, 01=S+V 표시)와 마지막 한 줄 추가. goalKo를 합니다체로.
- **어조(합니다체)**: 13, 14, 49, 50, 51, 81, 86, 88. 예) “현재형을 써요” → “씁니다”, “확인하자” → “확인합니다”.
- **07B**: 제목 ‘명사에 양을 붙이다’. little / a little을 few / a few와 대칭으로 설명·요약.
- **85**: 2쪽을 ‘이전 단원의 핵심’과 ‘1. 왜 완료와 진행을 함께 쓸까’로 분리.
- **43–46**: 제목 변경은 되돌림. 내용 절의 미니문항이 A 역할, 끝 페이지는 기존처럼 `개념확인 B`.
- **02**: ‘같은 원리로 읽는 몇 가지 장면’ — 집합명사, either/neither, the number of vs a number of.
- **04**: 같은 원리 쪽 추가(the+형용사, 악기 the piano, go to school / the school). 기존 ‘읽는 순서’는 7번으로.

## 31-1 조동사2 구조

- 표시 번호 `31-1`, id `E-GR-B-15B-T/P`, unitIndex 31(기존 32를 밀지 않음), 메인 스파인, 31 연습 다음·32 분사1 앞.
- 이론 15쪽: 목표, 핵심, could/would/might 확장, had to, had better, used to vs would, 조동사+have+p.p. 이유, must/cannot have, should have, may/might/could have, 판단 순서, 개념확인 A/B/C, 마지막 한 줄(분사1로 연결).
- 개념확인 객관식 18문항(4지선다 16 + OX 2, 슬롯·O/X 균형 맞춤).
- 작문 은행 30문항(`b15b-w1`–`w30`), 유일한 한글 줄기, 타일 대소문자 충돌 없음, tenseHint 없음, compose-only 등록.
- 31·28 예고 문구를 “31-1 조동사2”로 갱신.
- 원고 `docs/.../B16_조동사2_내용.docx`는 참고만. 조동사+수동은 28에서 이미 다루므로 자리는 짧게 확인하고, 요청 주제로 확장.

## 분석·테스트

- `flutter analyze` 변경 파일: No issues found.
- `flutter test` (관련 `test/grammar_*.dart` + `homework_grammar_label_test.dart`만, dart test 아님).
  - 이 작업으로 고친 항목은 통과: 조동사2 신규 3개, 맵 레이아웃, OX 균형, 캡스톤 쪽 수, 분사1 인접, 원고 가족 수, 작문 뱅크, 숙제 라벨, 수동태4 등.
  - 남은 실패 5건은 이번 내용 변경과 무관한 기존 불일치로 판단(소스 미수정 또는 43–46은 백업과 동일 복원). `theoryPagesFor` 뒤 `correctIndex` 기대값:
    - `grammar_causative_test` 사역동사2 `d47-a2` (기대 0, 실제 1)
    - `grammar_infinitive_test` to부정사1·4·5
    - `grammar_perception_test` 지각동사1 `d49-a3` (OX O인데 기대 1)

## 열어둠

- 화법(간접화법 등)은 맵 전체 고등 공백. 사용자 결정 후 착수.
- 31-1 반영 원고 Word(`applied_manuscripts/E-GR-B-15B.docx`)는 만들지 않음(Word 편집 금지). 가족 id만 등록. 워드 받기는 후속.
- 워크시트 내보내기가 unitIndex로만 키를 쓰면 31과 31-1이 겹칠 수 있음. 테스트가 요구하지 않아 수출기는 그대로 둠.
- 피타고라스 이미지는 기존처럼 보류.

---

# t1574u (2026-11-11, Asia/Seoul) — 기존 테스트 5건 수정 · 85-1 화법 · 앱→Word 시험

백업 접미: `.bak_20261111gx`. 커밋/빌드/배포/ColorBurst/삭제 없음. Flutter test만 사용.

## 1. 기존 실패 테스트 5건

원인: 데이터(정답 문구)는 맞았고, 테스트가 `theoryPagesFor` 뒤 **원본 `correctIndex`**를 기대한 것이 문제였다. `theoryPagesFor`는 표시용으로 4지선다 정답 위치를 ①→②→③→④로 돌리고, OX는 순서를 바꾸지 않는다.

수정(테스트만, 트랙 데이터 불변):

- `grammar_causative_test.dart` 사역동사2 `d47-a2`: `options[correctIndex] == '밖에 나가도록 허락했다'` (원본 index 0 → 표시 1).
- `grammar_infinitive_test.dart`
  - to부정사1 `b21-a3`: OX이므로 `isOxQuiz` + 정답 `'O'` (테스트가 1을 기대한 것이 오류. OX는 재배치하지 않음).
  - to부정사4 `b21d-b3`: 정답 문구 `'for는 행동·상황 평가, of는 사람의 성질·태도 평가'` (원본 0 → 표시 1).
  - to부정사5 `b21e-a1`: 정답 문구 `'그는 너무 피곤해서 걸을 수 없다'` (원본 1 → 표시 0).
- `grammar_perception_test.dart` 지각동사1 `d49-a3`: OX, 정답 `'O'` (기대 1이 오류).

해당 3파일 20테스트 통과 후, 전체 `test/grammar_*.dart` + `homework_grammar_label_test.dart`: 2026-11-11 14:28 (Asia/Seoul) **+230 All tests passed**.

## 2. 새 단원 85-1 화법

- 표시 번호 `85-1`, id `E-GR-D-57B-T/P`, unitIndex 85(기존 86을 밀지 않음), 메인 스파인, 85 완료진행형 다음 · 86 that의 다양한 역할 앞.
- 신규 파일: `grammar_reported_speech_track.dart`, `grammar_practice_reported_speech_bank.dart`, `test/grammar_reported_speech_test.dart`.
- 이론 15쪽: 목표(85 기준 시점·59 간접의문 연결), 핵심, 1 왜 화법이 필요한가, 2 say/tell, 3 인칭·지시어·시간·장소 이동, 4 시제 후퇴, 5 시제가 그대로인 경우(진리·유효한 습관), 6 평서문 that절, 7 의문문(if/whether, 의문사+평서 어순, 59 연결), 8 명령문 tell/ask + O + (not) to V, 9 읽고 고르는 순서, 개념확인 A/B/C, 마지막 한 줄(86 that 역할 예고).
- 개념확인 18문항(4지선다 16 + OX 2). 처음에는 a4·b6이 모두 X여서 O/X 40–60% 균형에 안 맞음 → **b6을 참 문장으로 바꿔 O** (a4는 X 유지). 내용 취지는 같음(후퇴는 공식이 아니라 판단).
- 작문 은행 30문항(`d57b-w1`–`w30`), compose-only, 유일한 한글 줄기, 타일 대소문자 충돌 없음.
- 등록: `grammar_basic_unit1.dart`(import/주석/spread/glossary/theory), `grammar_practice_banks.dart`, `grammar_practice_session.dart`(`E-GR-D-57B-P`), `grammar_manuscripts.dart`(가족 `E-GR-D-57B`, 반영 Word는 아직 없음).
- 85 마지막 쪽에 85-1 예고, 86 ‘이전 단원의 핵심’에 화법 that절  incoming 한 줄.
- 인접 테스트: `grammar_cycle1_capstone_test.dart`, `grammar_that_roles_test.dart`를 `57-P` 바로 다음이 아니라 `57B-P` 다음 `58-T`로 수정. `grammar_map_layout_test.dart`에 `unitNameInside(E-GR-D-57B-T) == '화법'` 추가.

분석·테스트:

- `flutter analyze` 변경 파일: No issues found.
- 관련 테스트(화법·캡스톤·that 역할·맵·정답 위치·숙제 라벨) 28건 통과.
- 전체 문법 테스트 + 숙제 라벨: **+233 All tests passed** (기존 230 + 화법 신규 3). Windows에서 `grammar_*.dart` 글로브는 Flutter가 경로 문자 오류를 내므로 파일 목록을 펼쳐 실행.

## 3. 앱 Dart → Word 시험

기존 `applied_manuscripts` / `개념정리_수정본`은 덮어쓰지 않음.

- 스크립트: `test/tools/export_grammar_from_app_docx_test.dart`
- 방식: 앱의 `GrammarWorksheetExporter.buildDocxBytes` + `theoryPagesFor` / `practiceBankFor`. unitIndex가 아니라 레벨/family ID로 조회해 31과 31-1, 85와 85-1이 겹치지 않음. 정답 위치는 앱 화면과 같음.
- 실행: 프로젝트 루트에서 `flutter test test/tools/export_grammar_from_app_docx_test.dart`
- 다른 단원: `$env:GRAMMAR_EXPORT_IDS = "E-GR-D-57-T,85-1,31-1"` (이론 ID, family ID, 또는 제목 접두). 출력 폴더는 `$env:GRAMMAR_EXPORT_DIR`.
- 같은 이름 Word가 있으면 덮어쓰지 않고 `.from_app_20261111` 옆 파일로 저장.
- 출력 (2026-11-11 14:38, Asia/Seoul):
  - `docs\english_grammar\_generated_from_app_20261111\문법학습소_31-1_조동사2_개념+연습.docx`
  - `docs\english_grammar\_generated_from_app_20261111\문법학습소_85-1_화법_개념+연습.docx`
  - 같은 폴더의 `31-1_조동사2.json`, `85-1_화법.json`, `README.md`
  - 상자 복사: `/workspace/grammar_gen_20261111/` (동일 파일)

## 열어둠

- 31-1·85-1 반영 원고 Word(`applied_manuscripts`)는 아직 없음. 이번 생성물은 시험 폴더에만 있음.
- 워크시트 내보내기의 `theoryOfUnit(unitIndex)`는 31/31-1, 85/85-1이 겹칠 수 있음. 이번 시험 스크립트는 family ID를 쓰므로 그 경로는 피함. 수출기 본체는 수정하지 않음.
- 피타고라스 이미지는 기존처럼 보류.

---

# t1575u (2026-11-11 16:35, Asia/Seoul) — 85-1 화법 쉬운 설명 시험본 Word (비교용, 앱 미수정)

앱 Dart는 수정하지 않음. grammar_reported_speech_track.dart 등 lib 파일 불변(마지막 기록 2026-11-11 14:31). 커밋/빌드/배포/ColorBurst/삭제 없음. 코드 변경이 없어 flutter test·analyze는 실행하지 않음.

요청이 비교 시험으로 바뀌어, 기존 85-1 생성 Word를 덮어쓰지 않고 문체만 다시 쓴 시험본 Word를 따로 만들었습니다.

## 시험본

- 프로젝트: `docs\english_grammar\_generated_from_app_20261111b\문법학습소_85-1_화법_쉬운설명_시험본.docx`
- 상자: `/workspace/grammar_gen_20261111b/문법학습소_85-1_화법_쉬운설명_시험본.docx`
- 비교용 원본(그대로 유지, 2026-11-11 14:38): `docs\english_grammar\_generated_from_app_20261111\문법학습소_85-1_화법_개념+연습.docx`

개념확인 18문항·작문 30문항·정답 48줄은 원본 Word와 동일. 바뀐 것은 표지 안내, 학습 목표, 개념정리, 용어정리의 설명입니다. 은설·흑설 말풍선은 넣지 않았습니다.

문체: 수학 기본서처럼 합니다체·짧은 문장, 쉬운 예 → 규칙 → 이유 → 읽는 방법 → 한 줄 정리. 「얼굴」「자리로 가르다」「전달자의 좌표」 같은 비유는 쉬운 말로 바꿈.

핵심 표현:

- say / tell: 「둘 다 “말하다”로 옮기기 쉽지만, 자리가 다릅니다.」 → 「둘 다 “말하다”로 옮기기 쉽습니다. 하지만 용어가 다릅니다. 쓰임이 같지 않다는 뜻입니다.」
- 86 예고: 「다음 단원 86에서는 이 that이 하는 여러 얼굴을 자리로 가릅니다.」 → 「다음 86단원에서는 that이 문장에서 어떤 역할들을 하는지 하나씩 정리합니다.」(마지막 한 줄의 예고도 같은 문장으로 맞춤)

## 어색한 표현 검색 (live .dart, bak 제외)

정확 구 「여러 얼굴을 자리로」: 85-1 `grammar_reported_speech_track.dart` 90행만. 이번 시험본 Word에서만 고쳤고, 앱은 그대로 둠.

정확 구 「자리가 다릅니다」:

- 85-1 `grammar_reported_speech_track.dart` 87행 (시험본 Word만 수정, 앱 유지)
- 86 `grammar_that_roles_track.dart` 84행 — 「모양은 같아도 문장 안에서 차지하는 자리가 다릅니다.」(앱 미수정)
- 그 밖: `grammar_infinitive_track.dart` 594, `grammar_participle_track.dart` 192·342(제목), `grammar_practice_capstone_bank.dart` 84·178·206·364, `grammar_relative3_track.dart` 71. 목록만 기록, 수정 없음.

비슷한 비유:

- 86 `grammar_that_roles_track.dart` 72행 — 「그 that이 하는 일이 항상 같은지를 자리로 가릅니다.」
- 85-1 마지막 한 줄 — 「자리와 앞뒤 관계로 가릅니다.」(시험본 Word에서만 쉬운 문장으로 교체)
- 85 완료진행형 `grammar_perf_prog_track.dart` 제목 「been의 여러 얼굴」
- to부정사 목표 「현재분사·동명사·to부정사를 자리로 가르고」
- 명사 종류의 길·수량 단원의 「명사의 여러 얼굴」

85/85-1/86 앱 본문은 이번 비교 시험 방침에 따라 손대지 않음.

---

# t1578u (2026-11-11 16:54, Asia/Seoul) — 85-1 화법 개념정리를 쉬운 설명으로 교체, 앱에서 Word 재생성

백업: `lib\features\english_grammar\data\grammar_reported_speech_track.dart.bak_20261111gz` (25,020바이트, 삭제 없음). 커밋/빌드/배포/ColorBurst/다른 단원 수정 없음.

## 앱 개념정리 교체

`grammar_reported_speech_track.dart`의 학습 목표, 개념정리, 용어정리, 개념확인 A/B/C 안내문을 쉬운 설명 시험본 문체로 바꿨습니다. 합니다체·짧은 문장, 쉬운 예 → 규칙 → 이유 → 읽는 방법 → 한 줄 정리. 은설·흑설 말풍선 없음.

개념확인 18문항(4지선다 16 + OX 2)과 작문 30문항은 그대로입니다. 정답·선택지 불변.

say / tell 문장은 시험본의 「용어가 다릅니다. 쓰임이 같지 않다는 뜻입니다.」 대신 아래처럼 다듬었습니다.

- 최종: 「말을 전하는 동사 가운데 가장 자주 쓰는 것이 say와 tell입니다. 둘 다 “말하다”로 옮기기 쉽지만, 쓰는 방법이 다릅니다. tell은 바로 뒤에 듣는 사람이 와야 합니다.」
- 이어서 say는 내용에 초점(said to me), tell은 목적어를 바로 뒤에 두는 예를 두었습니다.
- 86 예고: 「다음 86단원에서는 that이 문장에서 어떤 역할들을 하는지 하나씩 정리합니다.」

## 검사

- `flutter analyze lib\features\english_grammar\data\grammar_reported_speech_track.dart`: No issues found. (3.7s)
- `flutter test` (`test\grammar_*.dart` 65개 + `test\homework_grammar_label_test.dart`, 글로브 없이 파일 목록을 펼침, dart test 아님): 2026-11-11 16:53 (Asia/Seoul) **+233 All tests passed**.

## Word

앱 내보내기 스크립트로 새 폴더에만 씀. 기존 `_generated_from_app_20261111` / `_generated_from_app_20261111b`는 덮어쓰지 않음.

- `85-1 = "85-1"`
- `C:\Users\janghwi\StudioProjects\morpheusmath\docs\english_grammar\_generated_from_app_20261111c = "...\docs\english_grammar\_generated_from_app_20261111c"`
- `flutter test test\tools\export_grammar_from_app_docx_test.dart`
- 출력 (2026-11-11 16:53, Asia/Seoul): `docs\english_grammar\_generated_from_app_20261111c\문법학습소_85-1_화법_개념+연습.docx`
- 상자: `/workspace/grammar_gen_20261111c/문법학습소_85-1_화법_개념+연습.docx`
- 같은 폴더에 `85-1_화법.json`, `README.md`

Word 확인: say/tell·86 예고 반영, 옛 「자리가 다릅니다」「여러 얼굴을 자리로」 없음, 정답 48줄(개념확인 18 + 작문 30) 유지.
