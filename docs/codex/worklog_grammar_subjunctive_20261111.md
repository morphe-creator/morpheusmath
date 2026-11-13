# 가정법 77–80 수정 작업 기록 (2026-11-11)

승인: t1565u / pt1565u  
작업 시각: 2026-11-11 (Asia/Seoul)  
범위: 영문법 학습소 가정법 단원 77–80 (앱 Dart + Word). ColorBurst 미수정. git commit / build / deploy 없음. 파일 삭제 없음.

## 백업

모든 대상 파일을 편집 전 `.bak_20261111gp`로 복사해 두었다 (원본 유지, 삭제 없음).

Dart / 테스트 (같은 폴더):

- `lib/features/english_grammar/data/grammar_conditional{1,2,3,summary}_track.dart.bak_20261111gp`
- `lib/features/english_grammar/data/grammar_practice_conditional{1,2,3,summary}_bank.dart.bak_20261111gp`
- `test/grammar_conditional{1,2,3,summary}_test.dart.bak_20261111gp`

Word:

- `docs/english_grammar/_current_export/심화/77_가정법1/문법학습소_77_가정법1_개념+연습.docx.bak_20261111gp` (78–80 동일 규칙)
- `docs/english_grammar/개념정리_수정본/문법학습소_77_가정법1_개념+연습.docx.bak_20261111gp` (78–80 동일 규칙)

참고: Word 공식 파일명은 `문법학습소_N_…_개념+연습.docx`이며, 심화는 단원 폴더 아래, 개념정리_수정본은 `docs/english_grammar/개념정리_수정본/`에 있다 (`_current_export/개념정리_수정본` 경로는 없음).

## 변경 파일 (라이브)

앱:

- `lib/features/english_grammar/data/grammar_conditional1_track.dart`
- `lib/features/english_grammar/data/grammar_conditional2_track.dart`
- `lib/features/english_grammar/data/grammar_conditional3_track.dart`
- `lib/features/english_grammar/data/grammar_conditional_summary_track.dart`
- `lib/features/english_grammar/data/grammar_practice_conditional1_bank.dart`
- `lib/features/english_grammar/data/grammar_practice_conditional2_bank.dart`
- `lib/features/english_grammar/data/grammar_practice_conditional3_bank.dart`
- `lib/features/english_grammar/data/grammar_practice_conditional_summary_bank.dart`
- `test/grammar_conditional1_test.dart`
- `test/grammar_conditional3_test.dart`
- `test/grammar_conditional_summary_test.dart`
- (`test/grammar_conditional2_test.dart`는 백업만, 문항 수 변경 없음)

Word (심화 · 개념정리_수정본 양쪽 동기화):

- `문법학습소_77_가정법1_개념+연습.docx`
- `문법학습소_78_가정법2_개념+연습.docx`
- `문법학습소_79_가정법3_개념+연습.docx`
- `문법학습소_80_가정법_총정리_개념+연습.docx`

전달용 사본: `/workspace/subjunctive_20261111/` (짧은 이름 `77_가정법1.docx` 등과 공식 파일명 둘 다).

## 정확성 수정

1. **80 작문 d53c-w26~w30 해설 교체**  
   기존에 다른 문항 해설이 붙어 있던 문제를, 각 문장에 맞는 해설로 바꿨다.  
   - w26 `I wish I could swim better` → 현재 능력에 대한 바람  
   - w27 `I wish it would stop raining` → 앞으로의 변화  
   - w28 `It looks as if it is going to rain` → 현실적 판단(현재형=사실 단정 아님)  
   - w29 `Were I you I would wait` → If 생략 Were 도치, 의문문 아님  
   - w30 `If the plan were to fail…` → were to의 원격 미래 가정

2. **w29 한글 조건 명시**  
   한글 뜻은 w23과 같이 「내가 너라면 기다릴 텐데.」이므로, 앱·Word 힌트를 `〔If 생략 · Were 도치〕`로 명시하고 해설에 If 생략을 밝혔다.

3. **d52z-a2 해설**  
   「실제로 나는 새가 아닙니다. 새가 된 상황을 현실과 거리를 두고 상상합니다.」

4. **d52z-w18 영어**  
   정답/타일을 `… while watching people listen to my presentation`으로 자연스럽게 수정.

5. **as if 단정 완화** (d53b-w14, d53c-w16)  
   ‘마치 본 것처럼’이므로 봤다고 단정하지는 않지만, 문장만으로 절대 안 봤다고 단정하지는 않는다고 완화.

6. **d53c-w18 해설**  
   otherwise가 아니라 if절 기준: `if we had not checked the map`이 과거의 조건이고, `might have gotten lost`가 결과.

7. **작문 타일 대소문자 겹침** (테스트 실패 원인, 기존 문항)  
   gCompose는 대소문자를 구분하므로 `Had`/`Were` 정답 옆에 소문자 `had`/`were` 오답이 남았다.  
   d53b-w10, w18, w19와 d53c-w10, w19의 겹치는 오답을 `If` 등으로 바꿨다. 기존 `would`/`had`/`were` 패턴의 대소문자 일치 겹침은 gCompose가 이미 걸러 주므로 그대로 두었다.

## Why 보강 (본문 흐름에 이어서, 별도 Why 상자 아님)

**77 2쪽 제목/본문 불일치 해소 + 과거형=현실 거리**  
제목 「왜 가정법이 필요할까」에 맞춰 본문을 다시 썼다. 견본:

> 사실과 현실적인 조건만으로는, 화자가 “지금은 그렇지 않다”고 보는 상황을 말하기 어렵습니다. 영어는 이미 있는 과거형을 조금 다른 용도로 빌려 씁니다. 과거형은 원래 시간적으로 지금에서 떨어진 일을 나타내지만, 가정법에서는 현실에서도 한 걸음 떨어진 상황을 나타내는 표지가 됩니다.

후속 쪽에도 “시간적으로 ‘지금이 아님’뿐 아니라 ‘현실이 아님’을 표시하는 데에도 쓰인다”는 한 줄을 보강했다.

**78 had + p.p. 한 단계 더 뒤**  
견본:

> 현재의 비현실에 과거형을 썼으니, 이미 끝난 과거의 비현실은 그보다 한 단계 더 먼 형태인 had + p.p.를 씁니다.

**79 도치 이유**  
견본:

> 이 세 형태가 절 맨 앞에 오면 그 자체로 조건절의 표지가 되어 if를 생략할 수 있습니다. Had I known...은 일반 의문문처럼 답을 기다리는 문이 아니라, 뒤에 주절이 와야 조건과 결과의 관계가 완성되는 조건절입니다.

## 신규 내용 (79, wish 흐름에 이어서)

새 이론 쪽 **「5. I hope, It's time, would rather · 같은 거리에서 다른 느낌」** (이후 쪽 번호 6–11로 재배열, 총 12쪽 ≤ 14). 견본:

> wish로 현재의 아쉬움과 과거의 후회, 앞으로의 변화를 구별하는 법을 보았습니다. 같은 현실과의 거리가 다른 표현에서는 기대, 재촉, 선호처럼 느낌이 달라지기도 합니다.  
> I hope는 “그랬으면 좋겠다”는 기대이고, I wish는 “현실은 그렇지 않은데” 하는 아쉬움에 가깝습니다.  
> It's time you went to bed. → 여기서 went는 실제 과거가 아닙니다. “이미 할 때가 되었는데 아직 하지 않았다”는 재촉·늦은 느낌이 있습니다.  
> I would rather stay home. → 자신의 선호(동사원형). I would rather you didn't tell anyone. → 상대 행동 + 과거형. 지나간 일에는 had + p.p.

80 총정리에도 wish 뒤에 짧은 연결 문단을 넣었다:

> 같은 거리의 원리는 I hope, It's time, would rather에도 이어집니다. … 형태 목록을 늘리기보다, 그 과거형이 아쉬움인지 재촉인지 선호인지를 느낌으로 읽습니다.

용어·목표 문구도 이에 맞춰 갱신. 미니체크 d53b-a13/a14/a15, 종합 d53b-g16, d53c-g16–g19 추가. 작문은 compose 유지.

79 작문 추가: w31–w36 (I hope / It's time / would rather 원형·과거형 / But for / If it had not been for).  
80 작문 추가: w31–w34 (I hope / It's time / would rather + had p.p. / But for).

원본 작문 문항에는 Word에 있던 `tenseHint`를 앱에도 복원해 앱·Word를 맞췄다.

## 문항 수

| 단원 | 이론 쪽 | 개념확인 MC | 작문(compose) |
|------|---------|-------------|----------------|
| 77 가정법1 | 10 (수 동일, 본문 수정) | 34 | 30 |
| 78 가정법2 | 11 (본문 수정) | 34 | 30 |
| 79 가정법3 | 11 → **12** | 37 → **41** (a13–a15, g16) | 30 → **36** (w31–w36) |
| 80 총정리 | 10 | 31 → **35** (g16–g19) | 30 → **34** (w31–w34) |

은설/흑설 등 신규 인물 없음. 공식 맵 번호 77–80 유지.

## Word

python-docx로 공식 내보내기 레이아웃에 맞춰 재작성 (A4, 여백 약 2cm / 하단 1", 맑은 고딕, 제목 14pt, 소제목 12pt, 본문 10pt, `<< >>` 굵게+밑줄, 비교 상자, 용어정리 공통 5항+단원 용어, 개념확인 ①②③④, 영작 연습 [작문], 정답 앞 쪽 나눔, 짧은 해설에 초보자 한 줄, 객관식 정답 위치는 앱과 같이 단원 순환 균형). 앱 본문과 동기화. 심화·개념정리_수정본에 동일 파일 복사.

## flutter analyze / test

작업 기계: PC `cebc80ce-d3f2-4d12-9379-4e464af6eb98`, 프로젝트 `C:\Users\janghwi\StudioProjects\morpheusmath`.  
`flutter test`만 사용 (`dart test` 아님). 변경 Dart 12개 파일만 analyze.

중간 수정:

- 79 이론 `It's time` 작은따옴표 미이스케이프, 작문 뱅크 `),,` 중복 쉼표 → 수정 후 analyze 통과.
- 작문 타일 대소문자 겹침 5문항 수정 후 테스트 통과.

최종 결과 (구문 수정·겹침 수정 직후):

- `flutter analyze` (변경 트랙·뱅크·테스트 12파일): **No issues found!** (약 2.4초)
- `flutter test test/grammar_conditional1_test.dart test/grammar_conditional2_test.dart test/grammar_conditional3_test.dart test/grammar_conditional_summary_test.dart`: **All tests passed!** (12 tests)

이후 변경은 d53c-w29 `tenseHint`/해설 문자열뿐이며 구문에 영향 없음. git commit·빌드·배포는 하지 않았다.

## 남아 있는 점

- 앱 번들 `applied_manuscripts` 경로에는 이 단원 docx가 없었고, 요청된 심화·개념정리_수정본만 갱신했다. 교실 내보내기가 에셋 원고를 쓰도록 바뀌어 있다면 그 경로는 별도 확인이 필요하다.
- 작문 정답은 공식 내보내기와 같이 단어 사이 공백만 사용한다 (`If I were you I would wait`). 구두점·대소문자 정규화는 기존과 같다.
- `gotten` 등 미·영 표기 차이는 기존 문장을 유지했다.
- 기존 작문 오답 타일 중 정답과 철자가 같은 것은 gCompose가 제거하므로, 일부 문항은 실질 오답이 3개보다 적을 수 있다. 이번엔 테스트가 실패한 대소문자 충돌만 고쳤다.
