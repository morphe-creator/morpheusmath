# 한글학습소 1·2학년 어휘 작업 기록 (2026-11-13)

규칙은 기존 파일 수정 전에 `.bak_20261113hvocab` 백업, `flutter test`만 사용, analyze 오류 0, 있는 파일만 import, 커밋·빌드·배포 없음, ColorBurst·은설/흑설·Word·낱말 그림 없음. quiz_screen·로비·학습 계획·math_diagnostic은 다른 작업자가 고치는 중이므로 손대지 않음.

---

## 1단계 (데이터) — 완료 (2026-11-13 12:12, Asia/Seoul)

### 한 일
- 출제에 넣는 낱말 **470개** 모두에 초등 1학년 눈높이 어린이 뜻·예문(해요체 한 문장)을 넣었다.
  - 0단계 기초 낱말 100개(1등급, 「눈」은 몸·날씨 두 줄)
  - 1~12단계, 14단계(2등급). 1~3단계는 초안 뜻을 다듬어 유지.
- 13단계 민감 어휘(강도, 숨지다, 출산하다, 빨아먹다 등 30개)는 **출제 풀에서 제외**. `AnnexGrade12Vocab.excludedSensitiveWords`에 이름만 남김.
- 「눈길」은 2등급 원뜻이 *눈이 향하는 방향*이라, 날씨 단계가 아니라 **5단계 우리 몸**으로 옮김.
- 기초 「눈」(날씨)의 원뜻이 눈(신체) 뜻과 섞여 있던 것을 공식 목록(동형어 번호 4)으로 고침.
- Dart 모델·목록·한 판 도우미를 새 파일로 추가. 기존 파일은 수정하지 않아 백업 없음.

### 새 파일
- `lib/features/korean/data/annex_grade12_vocabulary.dart`
  - `activityId = annex_vocab`, `doorLabel = 1·2학년 어휘`
  - 한 판 6문항, `passesRound(5)` 통과(80%와 같은 식 `correct * 5 >= total * 4`)
  - 0·1단계는 `openFromStart`
  - 출제 순서: 0, 1, …, 12, 14
  - 출처 문구 `sourceLine` (국립국어원 목록, 공공누리 제1유형)
  - `diagnosticBeginnerPool()` — 진단 화면은 아직 건드리지 않는 데이터 접근자
- `test/annex_grade12_vocabulary_test.dart`

### 확인
- `flutter test test/annex_grade12_vocabulary_test.dart` — **6개 모두 통과**
- `flutter analyze` (위 두 파일) — **No issues found**

### 다음
2단계에서 활동 화면을 이어서 구현함.


---

## 2단계 (활동) — 완료 (2026-11-13 12:18, Asia/Seoul)

### 한 일
- 한 판에서 다섯 가지 활동을 섞어 낸다(한 판에 세 가지, 같은 유형이 연속되지 않음).
  1. 뜻 고르기 — 기존 `koreanVocabularyMeaningsAreTooSimilar`로 비슷한 뜻 보기 제외
  2. 초성 블록 맞추기 — `koreanVocabChoseong` 재사용, 끌어다 놓기·누르기도 가능
  3. 카드 뒤집기 짝맞추기 — 낱말·뜻 4쌍
  4. 끌어다 놓기로 문장 빈칸 채우기 — 활용형은 초성·중성이 같으면 빈칸으로 처리(날아오르다→올랐어요)
  5. 소리 듣고 고르기 — 기존 `WordTtsService.speakKorean`, 「다시 들려 주기」
- 한 판 6문항, 처음 맞힌 것만 점수, 5개면 통과. 틀린 문항은 같은 자리에서 다시 고를 수 있고, **판이 끝나면 한 번 더** 푼다(점수는 그대로).
- 화면은 한글학습소와 같은 교실 배경·색·소리 설정. 은설·흑설 없음. 낱말 그림 없음.
- 문·해금·도감·보상은 아직 연결하지 않음. `onFinished(correct, total, collectedIds)`만 준비.
- 로비·quiz_screen·학습 계획·math_diagnostic은 수정하지 않음. 기존 파일 수정 없음(백업 없음).

### 새 파일
- `lib/features/korean/data/annex_grade12_vocab_activities.dart`
- `lib/features/korean/presentation/annex_grade12_vocab_play_screen.dart`
- `test/annex_grade12_vocab_activities_test.dart`

### 확인
- `flutter test test/annex_grade12_vocab_activities_test.dart test/annex_grade12_vocabulary_test.dart` — **13개 모두 통과**
- `flutter analyze`(위 자료·활동·화면·테스트 파일) — **No issues found**

### 다음(3단계) 시작점
한글학습소 교실에 「1·2학년 어휘」문을 달고, 단계 목록·해금(0·1단계는 처음부터 열림, 80%, 통과 시 노랑별 1개), 「낱말 도감」, 이용권은 기존 한글학습소 해금을 따른다. 기존 파일을 고치기 전에 `.bak_20261113hvocab`로 복사. 손대지 말 것: quiz_screen, 로비, 학습 계획, math_diagnostic. 진단 화면은 4단계(접근자 `diagnosticBeginnerPool()`는 이미 있음). 커밋하지 않음.


---

## 3단계 (해금·보상·도감·문) — 완료 (2026-11-13 12:30, Asia/Seoul)

### 한 일
- 한글학습소 교실에 「1·2학년 어휘」 문을 달았다. 문 키는 `hangul-door-annex_vocab`. 아이콘은 `Icons.auto_stories_rounded`. 위치는 「상황에 맞는 말」 다음.
- 단계 목록은 표시 순서 14개다. 내용 번호 0·1~12·14를 1~14단계로 보여 주고, 13단계(민감 어휘)는 목록에 없다.
- 처음부터 1·2단계(기초·학교)가 열린다. 1단계를 통과해도 열린 범위는 그대로 2이고, 2단계를 통과하면 3단계가 열린다. 통과 기준은 기존과 같이 80%(6문항 중 5개).
- 각 표시 단계를 **처음 통과할 때만** 노랑별 1개를 준다. 다시 풀면 별은 없다. 손님 계정은 기존 `addStars` 규칙을 그대로 따른다. 학습 화면은 `StatefulWidget`을 유지하고, 별 지갑은 `ProviderScope.containerOf`로만 읽는다.
- 「낱말 도감」을 단계 목록 보조 칸으로 열 수 있다. 맞힌 낱말의 뜻·예문·소리를 보고, 아직 모으지 않은 낱말은 「아직 모으지 못한 낱말」로만 가린다. 저장 키는 `annex_vocab_album_v1`.
- 출처 문구(국립국어원 목록, 공공누리 제1유형)를 단계 목록 아래와 도감·결과 화면에 둔다.
- 한글학습소 전체 이용권의 별 해금 동기화 목록(`EntitlementSyncCodec.hangulActivities`)에 `annex_vocab`을 넣었다. 가격은 기존 한글 활동과 같이 다음 단계당 노랑별 75개.
- 로비·quiz_screen·학습 계획·math_diagnostic·ColorBurst는 수정하지 않았다. 기존 파일은 고치기 전에 `.bak_20261113hvocab`로 복사했다.

### 새 파일
- `lib/features/korean/data/annex_grade12_vocab_album.dart`
- `lib/features/korean/presentation/annex_grade12_vocab_album_screen.dart`
- `test/annex_grade12_vocab_progress_test.dart`

### 수정한 파일 (백업 `.bak_20261113hvocab`)
- `lib/features/korean/data/korean_hangul_level_progress.dart` — `annexVocab`, 단계 수 14, `initiallyOpenThrough(2)`
- `lib/features/korean/data/annex_grade12_vocabulary.dart` — 표시 순서 도우미(`playableLevelCount`, `displayIndexOf`, `levelNumberForDisplay`)
- `lib/features/korean/presentation/hangul_level_list_screen.dart` — 출처용 `footer`
- `lib/features/korean/presentation/korean_hangul_learning_screen.dart` — 문, 도감, 놀이 연결, 첫 통과 별
- `lib/core/constants/storage_keys.dart` — `annexVocabAlbum`
- `lib/core/services/entitlement_sync_codec.dart` — `hangulActivities`에 `annexVocab`
- `test/korean_hangul_layout_test.dart`, `test/korean_hangul_levels_test.dart`

### 확인
- `flutter test` (자료·활동·진도·단계·교실 배치·이용권 코덱) 모두 통과. 가로 800×360에서는 그리드가 보이는 카드만 만들므로, 14단계 카드는 스크롤한 뒤 확인하도록 배치 테스트만 고쳤다.
- `flutter analyze` (이 기능에서 만진 파일) — **No issues found**

---

## 4단계 (진단 초급 풀 훅) — 완료 (2026-11-13 12:30, Asia/Seoul)

### 한 일
- 진단·로비·학습 계획 화면은 고치지 않고, 나중에 그 화면이 가져 쓸 수 있는 데이터 접근자만 남겼다.
- `AnnexGrade12DiagnosticHook.beginnerPool()`은 `AnnexGrade12Vocab.diagnosticBeginnerPool()`을 감싼다. 출제 대상 470개만 주고, 13단계 민감 어휘(강도, 숨지다, 출산하다, 빨아먹다 등)는 빠진다.

### 새 파일
- `lib/features/korean/data/annex_grade12_diagnostic_hook.dart`

### 확인
- 진도 테스트의 훅 검증 포함, 위 `flutter test`·`flutter analyze`로 함께 확인했다.

### 남긴 일
- 커밋하지 않음. 빌드·배포 없음.
- 어휘평가(진단) 초급 화면에 이 훅을 실제로 연결하는 작업, 이용권 가격 조정은 이 범위 밖이다. 3~4학년 본관 어휘는 5단계에서 이어서 넣었다.
- 로비 화면·통합 버튼·로비 캐릭터 에셋은 다른 작업자가 고치는 중이므로 손대지 않았다.


---

## 5단계 (본관 3·4학년 어휘) — 완료 (2026-11-13 12:50, Asia/Seoul)

### 한 일
- 본관 어휘학습소(코드명 국어 어휘훈련소) 학년 칩 맨 앞에 「3·4학년 어휘」문을 달았다. 기존 「초등 고학년」초성 가지·문법적 표현·비문학 어휘는 그대로 두었다.
- 국립국어원 3등급 일반어 후보 500개 가운데 품사·뜻이 겹치는 줄은 없었고, 민감·속된 16개(회초리, 고름, 새어머니, 짝짓다, 발사되다 등)는 출제 풀에서 제외했다. 출제 낱말은 **484개**.
- 주제 단계 14개를 순서대로 열리게 했다. 1·2단계(날씨와 하늘, 산과 들의 자연)는 처음부터 열린다. 한 판 6문항, 처음 5개를 맞히면 통과(80%).
- 보상은 별관 노랑별 1개가 아니라 **본관 어휘학습소 별 규칙**을 따른다. `LessonStarPolicy.starsFromAccuracy`로 단계마다 0~3개를 매기고, 더 좋은 기록만 `korean_vocab_stars_v1`에 남긴다. 6문항 만점은 별 3개, 5개(약 83%)는 별 1개, 그 미만은 0개. 다음 단계는 앞 단계를 통과(별 1개 이상)해야 열린다. 초성 가지의 “별 2개여야 다음”은 쓰지 않았다. 파란별 입장료와 학년 트리 이용권은 이 칸에 붙이지 않았다.
- 활동은 뜻 고르기, 문장 빈칸, 초성 보고 쓰기, 비슷한말·반대말(자료가 있을 때만), 소리 듣고 고르기. 한 판에 세 가지를 섞는다. 뜻을 새로 지어 내지 않고 공식 뜻을 어린이 문장으로 다듬었다.
- 「낱말 도감」과 출처 문구(국립국어원 목록, 공공누리 제1유형)를 단계 목록·도감·결과 화면에 두었다. 화면은 국어학습실과 같은 문제지 테마(`KoreanVocabularyPaper`, `SocialStudyChrome`)이며 우주 테마·은설·흑설·낱말 그림은 없다.
- `Grade34DiagnosticHook.intermediatePool()`만 남겨 두어, 나중에 국어 진단 화면이 가져 쓸 수 있게 했다. 진단·로비·학습 계획 화면은 고치지 않았다.

### 새 파일
- `lib/features/korean/data/grade34_vocabulary.dart`
- `lib/features/korean/data/grade34_vocab_activities.dart`
- `lib/features/korean/data/grade34_vocab_album.dart`
- `lib/features/korean/data/grade34_diagnostic_hook.dart`
- `lib/features/korean/presentation/grade34_vocab_play_screen.dart`
- `lib/features/korean/presentation/grade34_vocab_album_screen.dart`
- `test/grade34_vocabulary_test.dart`
- `test/grade34_vocab_activities_test.dart`
- `test/grade34_vocab_progress_test.dart`

### 수정한 파일 (백업 `.bak_20261113vocab34`)
- `lib/features/korean/presentation/korean_vocabulary_tree_screen.dart` — 「3·4학년 어휘」칩, 단계 목록, 도감·놀이 연결
- `lib/core/constants/storage_keys.dart` — `grade34VocabAlbum`
- `docs/codex/worklog_hangul_vocab_20261113.md`

### 확인
- `flutter analyze` (이 기능에서 만진 파일 11개) — **No issues found**.
- `flutter test` `test/grade34_vocabulary_test.dart` `test/grade34_vocab_activities_test.dart` `test/grade34_vocab_progress_test.dart` — **20개 모두 통과**.
- 기존 `test/korean_vocabulary_tree_test.dart` — **11개 모두 통과**(기본 초등 고학년 초성 보기와 칩 배치가 깨지지 않음).
- 확인 중 고친 것: 효과음은 `playCorrect`/`playWrong`을 쓰도록 맞춤. 비슷한말 유형을 만들지 못할 때 같은 활동이 연속되지 않게 `buildRound`를 다듬음.

### 남긴 일·결정 사항
- 커밋하지 않음. 빌드·배포·Word 파일 없음. 어휘학습소에는 문법학습소와 같은 Word 원고가 없어 앱 전용으로 두었다.
- 어휘평가 화면에 `intermediatePool()`을 실제로 연결하는 작업, 파란별 입장료·3·4학년 트리 이용권 여부는 이 범위 밖이다. 진단 설계 초안의 “중급=중등 본관” 이름과 `intermediatePool` 명칭이 겹치므로, 연결할 때 축 이름을 한 번 더 보면 좋다.
- 로비·quiz_screen·학습 계획·math_diagnostic·ColorBurst·미분 파일은 손대지 않았다.

---

## 6단계 (본관 3·4학년 어휘 파란별 소모) — 완료 (2026-11-13 13:30, Asia/Seoul)

### 한 일
- 본관 어휘훈련소와 같은 파란별 입장 규칙을 「3·4학년 어휘」 단계에도 적용했다.
- 비용은 `StarEconomy.koreanVocabularyAttemptCost`(**파란별 1개**). `korean_vocabulary_tree_screen.dart`의 `_takeBlue`를 그대로 쓴다. 열 때마다 빠지고, 중간에 나와도 돌려주지 않는다(어휘 묶음·복습과 같음. 수학 연산 A/S 환급과는 다름).
- 지갑(`lessonContainerOf`)이 없으면 그대로 연다. 파란별이 모자라면 안내 상자가 아니라 스낵바 「파란별이 부족해.」를 띄운다.
- 1·2단계는 `StarEconomy.freeLessonChapterCount`와 같이 파란별이 들지 않는다. 순서 해금(1·2단계 처음부터 열림, 다음 단계는 통과 시)과 본관 정답률 별(0~3)은 그대로다.
- 3·4학년 칸에는 전용 트리 이용권을 두지 않았고, 초등 고학년 등 다른 학년 이용권으로 파란별을 면제하지 않는다. 낱말 도감은 입장료가 없다.

### 수정한 파일 (백업 `.bak_20261113vocab34b`)
- `lib/features/korean/presentation/korean_vocabulary_tree_screen.dart` — `_openGrade34Level`에서 `_takeBlue` 호출, 3·4학년 칸은 다른 학년 이용권 면제 제외
- `lib/features/korean/data/grade34_vocabulary.dart` — `isBlueStarFree`
- `test/grade34_vocab_progress_test.dart` — 파란별 위젯 테스트
- `docs/codex/worklog_hangul_vocab_20261113.md`

### 확인
- `flutter analyze` (만진 파일 11개 + 진도 테스트) — **No issues found**.
- `flutter test` `test/grade34_vocabulary_test.dart` `test/grade34_vocab_activities_test.dart` `test/grade34_vocab_progress_test.dart` `test/korean_vocabulary_tree_test.dart` — **37개 모두 통과**.
- 진도 위젯 테스트에서 2단계 카드가 첫 화면을 연 뒤 가려져 처음에는 실패해, `ensureVisible`·`pumpAndSettle`로 고쳤다.

### 남긴 일·결정 사항
- 커밋하지 않음. 빌드·배포 없음.
- 3·4학년 전용 트리 이용권(만능별)은 아직 없다. 둘지는 이후에 정하면 된다.
- 로비·quiz_screen·학습 계획·math_diagnostic·ColorBurst·미분 파일은 손대지 않았다.
