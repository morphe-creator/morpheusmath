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
$env:GRAMMAR_EXPORT_DIR  = "C:\\Users\\janghwi\\StudioProjects\\morpheusmath\\docs\\english_grammar\\_generated_from_app_20261111f"
flutter test test/tools/export_grammar_from_app_docx_test.dart
```

`GRAMMAR_EXPORT_IDS`에는 이론 레벨 ID, family ID, 또는 제목 접두(`31-1`)를 쉼표로 넣을 수 있습니다.

이미 같은 이름 Word가 있으면 덮어쓰지 않고 `.from_app_20261111` 옆 파일로 저장합니다.

## 이번 실행에서 만든 파일

- 문법학습소_05_명사_종류의_길_개념+연습.docx  (E-GR-B-NOUN-T)
- 05_명사_종류의_길.json
- 문법학습소_32_분사1_개념+연습.docx  (E-GR-B-17-T)
- 32_분사1.json
- 문법학습소_33_분사2_개념+연습.docx  (E-GR-B-18-T)
- 33_분사2.json
- 문법학습소_34_분사3_개념+연습.docx  (E-GR-B-19-T)
- 34_분사3.json
- 문법학습소_38_to부정사1_개념+연습.docx  (E-GR-B-21-T)
- 38_to부정사1.json
- 문법학습소_39_to부정사2_개념+연습.docx  (E-GR-B-21B-T)
- 39_to부정사2.json
- 문법학습소_40_to부정사3_개념+연습.docx  (E-GR-B-21C-T)
- 40_to부정사3.json
- 문법학습소_41_to부정사4_개념+연습.docx  (E-GR-B-21D-T)
- 41_to부정사4.json
- 문법학습소_42_to부정사5_개념+연습.docx  (E-GR-B-21E-T)
- 42_to부정사5.json
- 문법학습소_52_등위접속사1_개념+연습.docx  (E-GR-D-52-T)
- 52_등위접속사1.json
- 문법학습소_53_접속사2_개념+연습.docx  (E-GR-D-52B-T)
- 53_접속사2.json
- 문법학습소_54_접속사3_개념+연습.docx  (E-GR-D-52C-T)
- 54_접속사3.json
- 문법학습소_55_접속사4_개념+연습.docx  (E-GR-D-52D-T)
- 55_접속사4.json
- 문법학습소_56_부사절접속사_개념+연습.docx  (E-GR-D-52E-T)
- 56_부사절접속사.json
- 문법학습소_57_명사절접속사1_개념+연습.docx  (E-GR-D-52F-T)
- 57_명사절접속사1.json
- 문법학습소_58_명사절접속사2_개념+연습.docx  (E-GR-D-52G-T)
- 58_명사절접속사2.json
- 문법학습소_59_명사절접속사3_개념+연습.docx  (E-GR-D-52H-T)
- 59_명사절접속사3.json
- 문법학습소_60_접속사총정리_개념+연습.docx  (E-GR-D-52I-T)
- 60_접속사총정리.json
- 문법학습소_61_관계대명사1_개념+연습.docx  (E-GR-D-52J-T)
- 61_관계대명사1.json
- 문법학습소_62_관계대명사2_개념+연습.docx  (E-GR-D-52K-T)
- 62_관계대명사2.json
- 문법학습소_63_관계대명사3_개념+연습.docx  (E-GR-D-52L-T)
- 63_관계대명사3.json
- 문법학습소_64_관계대명사4_개념+연습.docx  (E-GR-D-52M-T)
- 64_관계대명사4.json
- 문법학습소_65_관계대명사5_개념+연습.docx  (E-GR-D-52N-T)
- 65_관계대명사5.json
- 문법학습소_66_관계부사1_개념+연습.docx  (E-GR-D-52O-T)
- 66_관계부사1.json
- 문법학습소_67_관계부사2_개념+연습.docx  (E-GR-D-52P-T)
- 67_관계부사2.json
- 문법학습소_68_관계대명사·관계부사_총정리_개념+연습.docx  (E-GR-D-52Q-T)
- 68_관계대명사·관계부사_총정리.json
- 문법학습소_69_분사구문1_개념+연습.docx  (E-GR-D-52R-T)
- 69_분사구문1.json
- 문법학습소_70_분사구문2_개념+연습.docx  (E-GR-D-52S-T)
- 70_분사구문2.json
- 문법학습소_71_분사구문3_개념+연습.docx  (E-GR-D-52T-T)
- 71_분사구문3.json
- 문법학습소_72_분사구문_총정리_개념+연습.docx  (E-GR-D-52U-T)
- 72_분사구문_총정리.json
- 문법학습소_73_비교1_개념+연습.docx  (E-GR-D-52V-T)
- 73_비교1.json
- 문법학습소_74_비교2_개념+연습.docx  (E-GR-D-52W-T)
- 74_비교2.json
- 문법학습소_75_비교3_개념+연습.docx  (E-GR-D-52X-T)
- 75_비교3.json
- 문법학습소_76_비교_총정리_개념+연습.docx  (E-GR-D-52Y-T)
- 76_비교_총정리.json
- 문법학습소_77_가정법1_개념+연습.docx  (E-GR-D-52Z-T)
- 77_가정법1.json
- 문법학습소_78_가정법2_개념+연습.docx  (E-GR-D-53-T)
- 78_가정법2.json
- 문법학습소_79_가정법3_개념+연습.docx  (E-GR-D-53B-T)
- 79_가정법3.json
- 문법학습소_80_가정법_총정리_개념+연습.docx  (E-GR-D-53C-T)
- 80_가정법_총정리.json
