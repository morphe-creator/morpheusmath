# 작업 로그 — 영문법 심화(2번째) 트리 개념정리 수정

- 날짜: 2026-11-11 (Asia/Seoul)
- 승인: t1570u (t1569u 검토 후)
- 범위: 앱 Dart 개념정리만. Word 파일은 수정하지 않음.
- 프로젝트: `C:\Users\janghwi\StudioProjects\morpheusmath`
- 백업 접미사: `.bak_20261111gt` (편집 전, 기존 bak 없음)
- 금지 준수: ColorBurst 미접촉, 삭제 없음, git commit/build/deploy 없음, `flutter test`만 사용, 기존 파일만 import, 공식 맵 번호 유지, 기존 문항 ID 유지

## 편집 파일 (12)

경로: `lib\features\english_grammar\data\`

| 단원 | 파일 | 쪽수 | 비고 |
|------|------|------|------|
| 52 | grammar_coord_conj_track.dart | 11 (유지) | for / yet / nor |
| 55 | grammar_coord_conj4_track.dart | 10 (유지) | while 대조 + MC |
| 56 | grammar_adv_clause2_track.dart | 11 (유지, 상한 12) | unless 등 기존 쪽에 직조 |
| 57 | grammar_noun_clause1_track.dart | 10 (유지) | 동격 that 마무리 |
| 58 | grammar_noun_clause2_track.dart | 10 (유지) | whether 양보·자리 |
| 62 | grammar_relative2_track.dart | 10→11 | 제한/비제한 새 쪽 |
| 68 | grammar_rel_summary_track.dart | 10 (유지) | 비제한/that 제약 보강 |
| 69 | grammar_participle_clause1_track.dart | 13 (유지) | 연결 문장 + 조건·양보 읽기 |
| 70 | grammar_participle_clause2_track.dart | 12 (유지) | 조건·양보 읽기 |
| 73 | grammar_comparison1_track.dart | 11 (유지) | 제목·왜 비교가 필요한가 |
| 75 | grammar_comparison3_track.dart | 11 (유지) | 56 지시 + fewer than |
| 77 | grammar_conditional1_track.dart | 10 (유지) | 비교를 마치며 + 56 연결 |

연습 은행(practice bank)과 테스트 파일은 수정하지 않음. 기존 필수 문자열·ID는 유지됨.

## 수정 내용 (우선순위 1–6, 이어서 ⑪–⑮)

### 1. 58 whether or not — 양보 부사절 vs 목적어 명사절
- 5쪽 본문을 자리 대비로 다시 씀. 예: `I don't know whether he will come or not.`(목적어 명사절) vs `Whether or not he comes, we will start at nine.`(양보 부사절, 56 양보와 같은 층).
- 새 개념확인 MC `d52g-e1`.

### 2. 62·68 제한 vs 비제한, that 불가 자리
- 62에 새 쪽 추가: `7. 설명을 한정하는가, 덧붙이는가 · 제한과 비제한`. 기존 `7. 명사절 that…`은 `8.`로 재번호.
- 짝 예문: `The students who arrived late waited outside.`(늦은 학생만) / `The students, who arrived late, waited outside.`(전부 늦음, 부가 설명). `Mina's father, who lives in Busan, …`. 콤마 뒤·전치사 바로 뒤 that 불가(`*in that` / `*to that`).
- 새 MC `d52k-e1`, `d52k-e2`, `d52k-e3`.
- 68 관계대명사 총정리 쪽에 같은 제약을 보강하고 MC `d52q-a11`, `d52q-a12` 추가. 기존 `*to that I spoke` 설명과 모순 없이 확장.

### 3. 57 동격 that 그 쪽에서 마무리
- `뒤에서 자세히 다룹니다.` 삭제. 동격 that은 fact/news/idea의 내용을 풀어 줌, 앞 명사를 빼면 역할이 달라짐, 이 자리 that은 자주 빼지 않는 것이 기본이라고 같은 쪽에서 마무리.
- 관계대명사 that만 `뒤 단원에서 이어서 읽습니다`로 남김(실제로 뒤 단원 주제).
- 기존 `d52f-c3` 보기 `The fact he was late surprised me.를 동격의 that 기본형으로 보기`를 `The fact he was late surprised me.`로 다듬고 해설을 새 본문과 맞춤.

### 4. 56 unless / as soon as / as long as / in case, 75가 56을 가리킴
- 시간 쪽에 `as soon as`(`집에 도착하자마자… when보다 바로 이어서`).
- 조건 쪽 제목을 `2. 조건 · if / unless / as long as / in case`로 넓힘. `Unless it rains, we will start.` ≈ if not, 예외 조건을 막는 느낌 등.
- 시간·조건절 현재형 원칙을 이 접속사들에도 적용한다고 한 줄 보강.
- 새 MC `d52e-b4`(unless), `d52e-b5`(as long as). 쪽수는 11 유지.
- 75 `as가 반복되어도 모두 비교는 아니다` 첫머리에 56에서 이미 배운 as soon as / as long as를 원급 비교와 가리기 위해 다시 본다고 연결.

### 5. 69·73·77 2쪽 ‘이전 단원’ 연결, 73 제목·본문 일치
- 69 2쪽 제목: `관계절을 지나 · 부사절을 분사로 짧게 쓰다`. 68 관계절을 마친 뒤, 이미 아는 분사로 56 부사절을 줄인다고 연결. `The boy swimming…`은 1트리 형용사적 분사의 ‘이전 단원’이 아니라 이미 아는 쓰임으로 위치 조정.
- 73 2쪽 제목: `왜 비교가 필요할까`. 분사구문을 떠나 비교로 옮김. `Mina is tall.`만으로는 상대적 관계가 안 보인다는 이유로 본문을 맞춤. 표 `afterParagraphIndex` 2→4.
- 77 2쪽 제목: `비교를 마치며 · 왜 가정법이 필요할까`. 비교를 마치고 조건·가정으로 옮기며 56 `If it rains tomorrow…`와 연결. 기존 ‘왜 가정법이 필요할까’ 실질(과거형=현실 거리)은 유지.

### 6. 58 ‘중등 기본 단계’ 삭제, 주어·보어·전치사 뒤 whether
- 해당 문장 삭제.
- `Whether he comes or not is not important.` / `The question is whether we should wait.` 추가. 이 자리와 전치사 뒤·to부정사 앞에서는 if를 잘 쓰지 않는다고 정리.
- 새 MC `d52g-d4`.

### 7. ⑪–⑮ (사용자: 영어 작업 완성)
- 56 even though: although와 같은 양보, ‘그런 상황인데도’가 더 강함. (‘실제 사실과 반대되는 결과’ 표현 교정)
- 52 for / yet / nor: 등위 무리로 짧게 보강. `He stayed home, for he was sick.`(뜻은 because와 닮았지만 등위), yet(그런데도), nor. 목표·용어·읽기 순서도 함께 업데이트.
- 55·56 while 대조: `Mina likes tea, while Joon prefers coffee.` ‘동안’이 아니라 ‘반면’. 55에 MC `d52d-c5`.
- 69–70 분사구문 조건·양보 읽기: `Turning left, you will see the station.` / `Worn by anyone, the coat looks nice.` 새 공식이 아니라 문맥 갈래.
- 75 fewer than: `Fewer than 20 students joined the club.` 가산 명사, 표에 한 줄 추가. 기존 Less than 문장은 유지하고 학교 문법에서는 fewer를 익혀 둔다고 덧붙임.
- 56 so that: 목적은 can/could류와 자주 함께. 조동사 없이 실제 결과로 읽히는 경우(`so that everyone understood`)와 구분.

## 추가된 쪽·문항

- 추가된 이론 쪽: 62 한 쪽뿐 (`7. 설명을 한정하는가…`). 다른 단원은 기존 쪽에 직조.
- 새 개념확인 MC (기존 ID 유지, 신규 ID만 추가):
  - 58: `d52g-e1`, `d52g-d4`
  - 62: `d52k-e1`, `d52k-e2`, `d52k-e3`
  - 68: `d52q-a11`, `d52q-a12`
  - 56: `d52e-b4`, `d52e-b5`
  - 55: `d52d-c5`
- 기존 문항 수정: 57 `d52f-c3` 보기·해설만.

## 분석·테스트 (Asia/Seoul)

- `flutter analyze` 변경 12파일: 2026-11-11 12:44–12:44 KST, **No issues found!** (exit 0)
- `flutter test` (flutter test만):
  - 직접 관련 12개 단원 테스트 + `grammar_answer_position_balance_test.dart` + `grammar_modifier_line_glossary_test.dart`: 2026-11-11 12:44:36–12:45:06 KST, **53 passed**
  - `grammar_that_roles_test.dart`(단원 86, 동격 that 인접): 12:45대 KST, **3 passed**
  - 합계 모두 통과, exit 0
- 새 import 없음. 연습 은행 길이·작문 전용 조건 유지.

## 열리지 않은 점 / 후속

- Word 공식 원고는 사용자 지시에 따라 동기화하지 않음. 나중에 맞출 때 이 로그의 본문 샘플을 기준으로 하면 됨.
- 연습 은행에는 비제한·unless·for/yet/nor 등 새 개념 작문 문항을 넣지 않음(이번 작업은 개념정리 중심).
- 검토 우선순위 밖이던 기타 갭은 손대지 않음.
- 피타고라스 참고 이미지는 저장만 하고, 이번 영어 작업에는 사용하지 않음.
- git commit / 빌드 / 배포는 하지 않음.

---

## 후속 (t1571u, 2026-11-11 Asia/Seoul) — that 이유·해석 보강 + 작문 문항

- 승인: t1571u. 앱 Dart만, Word 미수정. 백업 `.bak_20261111gu`. 커밋/빌드/배포/삭제/ColorBurst 없음.

### 1. 62·68 판정 (수정 전 → 후)

- **수정 전(약함):** that을 비제한·전치사 뒤에서 “쓰지 않는다”는 결론만 있었고, *왜* 그런지는 거의 없었다. 해석 차이는 “어떤 ~인지 / 그런데 그 ~은 …” 한 줄 느낌에 그쳤다. `He has two sons who/ , who` 짝 예문, 앞에서 꾸며 읽기 vs 끊고 읽기, 앞 절 전체 which, that이 한정 표지라는 이유, 전치사 뒤에 못 오는 이유(완전한 대명사가 아님)가 없었다.
- **수정 후:** 같은 쪽에 이유→해석→느낌을 이어서 보강했다. 쪽수는 62=11, 68=10 유지.
  - 해석: 제한은 앞에서 꾸며 ‘~한 N’, 비제한은 선행사에서 한번 끊고 ‘그런데/그리고 그 N은 ~’.
  - 짝 예문: `He has two sons who are doctors.`(의사인 아들이 둘, 다른 아들도 있을 수 있음) / `He has two sons, who are doctors.`(아들은 둘, 둘 다 의사).
  - that 이유: “that은 선행사를 한정·식별하는 표지에 가깝습니다. ‘어떤 N인지’를 가려 주는 느낌이라, 잠깐 멈추고 이미 정해진 대상에 정보를 보태는 자리와는 잘 맞지 않습니다.”
  - 전치사: “that은 완전한 대명사라기보다 연결·한정의 표지에 가까워, in which / to whom처럼 전치사 바로 뒤에 오는 자리에는 두지 않습니다.”
  - which 계속적: `He arrived late, which surprised everyone.` → 앞 절 전체를 받아 ‘그런데 그 일은 ~’.
- 새 개념확인 MC: 62 `d52k-e4`(두 아들), `d52k-e5`(that을 안 쓰는 이유). 68 `d52q-a13`(which=앞 절 전체), `d52q-a14`(두 아들).

### 2. 작문 은행 추가 (gCompose, 기존 형식, 고유 한글 줄기, 대소문자 타일 충돌 없음)

| 은행 | 단원 | 이전→이후 | 추가 ID와 개념 |
|------|------|-----------|----------------|
| grammar_practice_relative2_bank.dart | 62 | 30→33 | d52k-w31 제한 두 아들(who/that 인정), w32 비제한 두 아들, w33 Mina's father 비제한(that 오답) |
| grammar_practice_rel_summary_bank.dart | 68 | 30→33 | d52q-w31·w32 which=앞 문장, w33 비제한 which(차) |
| grammar_practice_noun_clause1_bank.dart | 57 | 30→33 | d52f-w31–w33 동격 that (fact/news/rumor) |
| grammar_practice_noun_clause2_bank.dart | 58 | 30→32 | d52g-w31 주어 whether, w32 보어 whether |
| grammar_practice_adv_clause2_bank.dart | 56 | 30→34 | d52e-w31 unless, w32 as soon as, w33 as long as, w34 in case |
| grammar_practice_coord_conj_bank.dart | 52 | 30→33 | d52-w31 for, w32 yet, w33 nor |
| grammar_practice_coord_conj4_bank.dart | 55 | 30→32 | d52d-w31·w32 while 대조 |
| grammar_practice_participle_clause1_bank.dart | 69 | 30→32 | d52r-w31·w32 분사구문 조건 |
| grammar_practice_participle_clause2_bank.dart | 70 | 30→32 | d52s-w31·w32 분사구문 양보 |
| grammar_practice_comparison3_bank.dart | 75 | 30→32 | d52x-w31·w32 fewer than |

- 비제한 작문은 쉼표를 앞 단어에 붙여(`sons,`) 타일을 잇는 공백 규칙을 지켰다. 제한 w31만 `gRelPerson`으로 who/that을 함께 받는다.
- 해당 단원 테스트의 `expect(bank.length, 30)`을 새 개수에 맞게 수정. 62 who/that 일괄 검사는 *that이 인정되는 문항*에만 적용하고, 비제한(that 불가)은 that을 오답 타일로 두도록 예외를 넣었다.

### 3. 분석·테스트 (Asia/Seoul)

- `flutter analyze` 변경 22파일: 2026-11-11 13:01–13:01 KST, **No issues found** (exit 0).
- `flutter test` (flutter test만): 관련 10개 단원 테스트는 전부 통과. `grammar_answer_position_balance_test.dart` 통과.
- `grammar_practice_item_test.dart`의 ‘모든 작문 문항은 영어 정답을 문제 칸에 넣지 않는다’만 실패. 원인은 이번 편집이 아니라 77 가정법 은행 `d52z-w1`의 `tenseHint: '현실적인 조건'`(시제 단원이 아닌데 `〔…〕`가 붙음). 이 작업에서는 해당 파일을 수정하지 않음. 후속으로 힌트를 빼거나 테스트 허용 목록을 검토하면 됨.

### 열리지 않은 점

- Word 미동기화(지시).
- 77 `tenseHint`로 인한 `grammar_practice_item_test` 1건은 이번 범위 밖에서 남김.
- 커밋/빌드/배포 없음.
