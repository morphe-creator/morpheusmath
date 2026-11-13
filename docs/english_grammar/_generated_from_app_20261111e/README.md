# 앱 Dart 내용으로 만든 Word (시험, 2026-11-11)

이 폴더는 앱의 `GrammarWorksheetExporter.buildDocxBytes`가
`theoryPagesFor`와 `practiceBankFor` 내용을 그대로 넣어 만든 시험 출력입니다.

- 기존 `docs/english_grammar/applied_manuscripts` 나 다른 Word는 덮어쓰지 않습니다.
- 정답 위치는 앱 화면과 같습니다(객관식 재배치, OX는 고정).
- 단원 조회는 unitIndex가 아니라 레벨/family ID를 씁니다. 31과 31-1, 85와 85-1이 가려지지 않습니다.

## 실행 방법

프로젝트 루트에서 (Flutter test만 사용):

```powershell
flutter test test/tools/export_grammar_from_app_docx_test.dart
```

기본 대상은 31-1 조동사2(`E-GR-B-15B-T`)와 85-1 화법(`E-GR-D-57B-T`)입니다.

다른 단원:

```powershell
$env:GRAMMAR_EXPORT_IDS = "E-GR-D-57-T,85-1,31-1"
$env:GRAMMAR_EXPORT_DIR  = "C:\\Users\\janghwi\\StudioProjects\\morpheusmath\\docs\\english_grammar\\_generated_from_app_20261111e"
flutter test test/tools/export_grammar_from_app_docx_test.dart
```

`GRAMMAR_EXPORT_IDS`에는 이론 레벨 ID, family ID, 또는 제목 접두(`31-1`)를 쉼표로 넣을 수 있습니다.

이미 같은 이름 Word가 있으면 덮어쓰지 않고 `.from_app_20261111` 옆 파일로 저장합니다.

## 이번 실행에서 만든 파일

- 문법학습소_81_도치1_개념+연습.docx  (E-GR-D-54-T)
- 81_도치1.json
- 문법학습소_82_도치2_개념+연습.docx  (E-GR-D-54B-T)
- 82_도치2.json
- 문법학습소_83_강조·부정표현_개념+연습.docx  (E-GR-D-55-T)
- 83_강조·부정표현.json
- 문법학습소_84_도치·강조·부정_총정리_개념+연습.docx  (E-GR-D-56-T)
- 84_도치·강조·부정_총정리.json
- 문법학습소_85_시제-심화1_·_완료진행형_개념+연습.docx  (E-GR-D-57-T)
- 85_시제-심화1_·_완료진행형.json
- 문법학습소_85-1_화법_개념+연습.docx  (E-GR-D-57B-T)
- 85-1_화법.json
- 문법학습소_86_문장구조-심화1_·_that의_다양한_역할_개념+연습.docx  (E-GR-D-58-T)
- 86_문장구조-심화1_·_that의_다양한_역할.json
- 문법학습소_87_문장구조-심화2_·_that인가_what인가_개념+연습.docx  (E-GR-D-58B-T)
- 87_문장구조-심화2_·_that인가_what인가.json
- 문법학습소_88_준동사-심화1_·_to_V인가_V-ing인가_개념+연습.docx  (E-GR-D-59-T)
- 88_준동사-심화1_·_to_V인가_V-ing인가.json
- 문법학습소_89_준동사-심화2_·_동사인가_준동사인가_개념+연습.docx  (E-GR-D-59B-T)
- 89_준동사-심화2_·_동사인가_준동사인가.json
