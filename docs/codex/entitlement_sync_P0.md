# Codex 작업 지시서 — 이용권 동기화 P0 (entitlement_sync_P0)

작성일: 2026-11-01 (Asia/Seoul) · 프로젝트: `C:\Users\janghwi\StudioProjects\morpheusmath` (Flutter)
대상: (A) 이용권 서버 동기화 확대, (B) 직접 해금 목록 가드·동기화, (C) 단일 기기 로그인

---

## 0. 공통 규칙 (모든 항목에 적용)

1. **백업 먼저.** 수정할 파일은 같은 폴더에 `파일명.bak_YYYYMMDDx` 로 복사한 뒤 수정한다. 예: `account_entitlement_guard.dart.bak_20261101a`. 이미 있으면 `b`, `c` … 다음 빈 글자를 쓰고 **기존 백업은 절대 덮어쓰지 않는다.** 새로 만드는 파일은 백업이 필요 없다.
2. **UTF-8 (BOM 없음)** 으로만 저장한다. PowerShell 5.1 의 `Set-Content`/`>` 는 BOM 이나 CP949 를 만들 수 있으니 쓰지 말고, 편집기 저장 또는 `[IO.File]::WriteAllText(path, text, (New-Object Text.UTF8Encoding($false)))` 를 쓴다. 한글 주석·문구가 깨지지 않았는지 저장 후 다시 열어 확인한다.
3. **`flutter analyze`** 를 마지막에 한 번 돌려 새 오류·경고가 0 인지 확인한다.
4. **`flutter test` 는 파일 하나씩** (`flutter test test/파일명.dart`). `dart test` 는 쓰지 않는다. 전체 `flutter test` 한 번에 돌리지 않는다.
5. **레벨/단원/콘텐츠 ID 는 바꾸지 않는다.** (`E-GR-D-*`, `HST*-`, `INT1-/INT2-`, 한글 activity id `concept/pronounce/dictation/word/speech` 등.) 저장 키 문자열(`*_owned`, `hangul_paid_level_unlock_v1`, `direct_content_unlocks_v1`)도 그대로 둔다.
6. **`memory_h1_*` 파일은 수정하지 않는다.**
7. **git commit/push/stash 등 git 명령을 쓰지 않는다.**
8. **`firestore.rules` 는 이번 작업에서 수정·배포하지 않는다.** 아래 §C-6 에서 현재 규칙으로 충분함을 확인했다. 규칙을 바꿔야 할 일이 생기면 코드를 멈추고 먼저 사용자에게 묻는다. `firebase deploy` 도 묻지 않고 실행하지 않는다.
9. `.secrets`, `key.properties`, ColorBurst/colorburstV2 는 열지도 수정하지도 않는다.
10. 새 패키지(`uuid` 등)를 `pubspec.yaml` 에 추가하지 않는다 (현재 pubspec 에 `uuid` 없음). 필요하면 사용자에게 먼저 묻는다.
11. 작업 순서: **A → B → C**. 각 항목이 끝날 때마다 해당 테스트를 돌리고, 마지막에 analyze.
12. 각 항목 끝에 "변경 파일 목록 / 만든 백업 목록 / 돌린 테스트 결과" 를 짧게 보고한다.

### 현재 구조 요약 (읽고 시작할 것)

- 이용권 로컬 키: `lib/core/constants/storage_keys.dart` L100-123 (`*TreeOwned`), L53 `hangulPaidLevelUnlock`(JSON 문자열), L130 `directContentUnlocksV1`(StringList).
- 계정별 격리(가드): `lib/core/services/account_entitlement_guard.dart` L21-42 `keys` 목록, `bindTo` L57, `releaseOnSignOut` L77, `_stashAndClear` L95, `_restoreStash` L107, `_copy` L116 (String / List<String> / bool / int / double 지원).
- 서버 동기화: `lib/features/social/data/cloud_sync_service.dart`
  - L90-98 `treePassesSyncedKey`, `_treePassFields` (지금은 socialInt1 / socialInt2 / historyWorld 3개뿐)
  - L195-212 `_syncedTreePassFields`, `_pendingTreePassFields`, `hasPendingTreePasses`
  - L216-242 `pushTreePasses()` (merge 쓰기, 8초 타임아웃, 성공 시 synced 기록)
  - L255-272 `_restoreTreePasses(data)`
  - L275-301 `onSignedIn()` (L296 에서 `pushTreePasses`), L594 에서 복원 호출, L1121-1139 `flushPushNow` 의 `hasPendingTreePasses` 조건과 `pushTreePasses` 호출
- 구매 직후 업로드는 통합사회 화면만 한다: `lib/features/social/presentation/social_integrated_training_screen.dart` L402-406.
- 서버 규칙: `firestore.rules` L62-73 `users/{uid}` — 본인(`isMe`)은 `billing` 과 `progress.*Stars` 만 못 바꾸고 나머지 필드는 자유롭게 쓸 수 있다.
- 기존 테스트: `test/account_entitlement_guard_test.dart`(62줄, 가드), `test/cloud_sync_push_policy_test.dart`(푸시 정책). 둘 다 먼저 읽고 스타일을 맞춘다. 패키지 `fake_cloud_firestore`, `firebase_auth_mocks` 가 dev 의존성에 있다.

---

## A. 영문법·국어 어휘·한글 이용권을 서버(users/{uid}.treePasses)에 동기화

### A-1. 목표
영문법 3개, 국어 어휘 7개, 한글 유료 해금이 통합사회처럼 계정(Firestore `users/{uid}.treePasses`)을 따라가게 한다. 재설치·다른 기기 로그인·계정 전환 후에도 복원되어야 한다. 이용권은 **켜기만 하고 끄지 않는다**(기존 정책 유지).

### A-2. Firestore 필드 설계
`users/{uid}.treePasses` 는 기존처럼 하나의 map 이다. 필드 이름은 아래로 고정한다.

| 로컬 키 (StorageKeys) | treePasses 필드 | 타입 |
|---|---|---|
| socialInt1TreeOwned / socialInt2TreeOwned / historyWorldTreeOwned | socialInt1 / socialInt2 / historyWorld (기존) | bool true |
| englishGrammarCoreTreeOwned | englishGrammarCore | bool true |
| englishGrammarModifiersTreeOwned | englishGrammarModifiers | bool true |
| englishGrammarApplicationsTreeOwned | englishGrammarApplications | bool true |
| koreanVocabTreeElementaryOwned | koreanVocabElementary | bool true |
| koreanVocabTreeMiddle1Owned / Middle2 / Middle3 | koreanVocabMiddle1 / Middle2 / Middle3 | bool true |
| koreanVocabTreeHigh1Owned / High2 / High3 | koreanVocabHigh1 / High2 / High3 | bool true |
| hangulPaidLevelUnlock (JSON `{activity: 열린 최고 레벨}`) | **hangulPaid** | **map<string,int>** |

**한글은 bool 이 아니라 "activity → 별로 열어 둔 최고 레벨" 의 map 이다.** (`korean_hangul_level_progress.dart` L62-75 `_readPaidUnlocks`, L99-114 `unlockWithStars` 가 `{ "concept": 3, "pronounce": 2 }` 형태 JSON 을 `hangul_paid_level_unlock_v1` 에 저장.) 따라서:

- 서버 형태: `treePasses.hangulPaid = { concept: 3, pronounce: 2, ... }`. 키는 `KoreanHangulActivity` 의 5개(concept, pronounce, dictation, word, speech)만 허용하고 값은 `1..levelCount(activity)` 로 clamp 한다 (`korean_hangul_level_progress.dart` L17-24).
- **병합 규칙은 "activity 별 max".** 로컬과 서버 중 큰 값을 채택하고 절대 낮추지 않는다. 쓰기는 `runTransaction`(읽고 max 계산 후 `set(..., merge)`)으로 하거나, 최소한 직전에 서버 값을 읽어 max 를 구해 쓴다. 단순 덮어쓰기 금지(오래된 기기가 높은 값을 낮출 수 있음).
- 복원은 `hangul_paid_level_unlock_v1` JSON 을 max 로 병합해서 다시 저장한다 (이미 로컬 값이 더 크면 유지).
- 통과로 열린 진도(`hangul_level_progress_v1`)는 이용권이 아니라 진도이므로 이번 범위가 아니다. 건드리지 않는다.

### A-3. "아직 못 올린 것" 추적
- bool 필드: 기존 `cloud_tree_passes_synced_v1`(쉼표 구분 필드 이름 문자열)에 새 필드 이름을 그대로 추가해서 쓴다. 키 이름과 형식은 바꾸지 않는다 (기존 설치와 가드 테스트 `test/account_entitlement_guard_test.dart` L6, L19 가 이 키를 쓴다).
- 한글 map: 새 로컬 키 `cloud_entitlement_sets_synced_v1` (JSON 문자열: `{"hangulPaid":{"concept":3},"directUnlocks":[...]}` = "서버에 이미 올린 값"). 로컬 값이 이 기록보다 크거나 항목이 많으면 "pending". **이 키는 계정별이므로 가드 `keys` 에 반드시 추가한다** (기존 `cloud_tree_passes_synced_v1` 가 L41 에 있는 것과 같은 이유).
- `hasPendingTreePasses` (L212) 가 bool 필드와 set(한글·B항목 directUnlocks) 둘 다 반영하도록 확장한다. `flushPushNow` L1121-1128 의 조기 return 조건이 이 getter 를 쓰므로 자동으로 적용되는지 확인한다.
- 오프라인이면 `pushTreePasses()` 는 false 를 돌려주고 pending 은 남아서, 다음 `flushPushNow`(앱 복귀·백그라운드·로그인) 때 다시 올라간다. 이 흐름을 그대로 재사용한다.

### A-4. 수정할 곳과 단계

**Step 1. 매핑 확장 — `cloud_sync_service.dart` L94-98 `_treePassFields`**
- 위 표에서 새 bool 10개(영문법 3 + 어휘 7)를 추가한다 (기존 3 + 새 10 = 13개 bool. 한글 `hangulPaid` 는 map 이라 별도 처리).
- 로컬 키는 `StorageKeys.*` 상수로 쓴다. 어휘 키 문자열은 `korean_vocab_tree_elementary5to6_owned` 처럼 `elementary5to6` 가 들어간다 (`storage_keys.dart` L116-123). 상수를 쓰면 안전하다.
- 테스트하기 쉽도록 "필드 매핑 / pending 계산 / 한글 max 병합" 은 Firebase 없이 호출 가능한 순수 함수(예: 새 파일 `lib/core/services/entitlement_sync_codec.dart` 의 static 함수들)로 분리한다. `CloudSyncService` 는 그 함수를 호출만 한다.

**Step 2. 업로드 — `pushTreePasses()` (L216-242)**
- bool pending 은 기존처럼 `treePasses.{field}: true` 를 `SetOptions(merge: true)` 로 쓴다.
- 한글 pending 이 있으면 A-2 의 max 병합으로 `treePasses.hangulPaid` 를 쓴다 (트랜잭션 또는 읽기→max→merge set). 같은 호출 안에서 `treePassesUpdatedAt` 도 갱신한다.
- 성공한 필드만 synced 기록에 넣는다. 일부만 성공해도 안전하게 재시도되어야 한다.
- 기존 가드 호출 순서 유지: `_bindEntitlementOwner(user)` → `_progressAllowed(user)` 확인 후 쓰기 (L220-224).

**Step 3. 복원 — `_restoreTreePasses(data)` (L255-272), 호출부 L594**
- 서버 `treePasses` 의 bool 필드를 위 매핑대로 로컬에 `setBool(key, true)`. 이미 true 면 그대로.
- `hangulPaid` map 을 로컬 JSON 과 activity 별 max 로 병합해 `hangul_paid_level_unlock_v1` 에 저장. 알 수 없는 activity 키, int 가 아닌 값, 범위를 벗어난 값은 무시/clamp.
- 복원한 항목은 synced 기록에도 넣어 곧바로 재업로드되지 않게 한다.
- 복원은 `_progressAllowed(user)` 가 true 일 때만 (L594 현재 구조 유지).

**Step 4. 구매 직후 업로드 호출 추가** (통합사회 화면 L402-406 방식 참고: 구매 성공 시 `cloud.pushTreePasses().ignore()`)
1. `lib/features/english_grammar/presentation/grammar_training_screen.dart` L427-438 — `store.purchaseEnglishTree(...)` 가 `ok` 일 때 `ref.read(cloudSyncServiceProvider).pushTreePasses().ignore()`.
2. `lib/features/korean/presentation/korean_vocabulary_tree_screen.dart` L558-562 — `store.purchaseKoreanVocabularyTree(band, wallet)` 가 `ok` 일 때 같은 호출.
3. `lib/features/korean/presentation/hangul_level_list_screen.dart` L129-142 — `progress.unlockWithStars(...)` 가 `opened == true` 일 때 같은 호출 (`KoreanHangulLevelProgress` 는 prefs 만 알고 ref 가 없으므로 화면 쪽에서 호출).
- 통합사회 화면 L395-401 처럼 "로그인 상태인데 서버에 닿지 않으면 먼저 알리고 선택"하는 오프라인 안내(`_confirmOfflinePurchase`)는 **이번 범위에 넣지 않는다.** 대신 pending 으로 남아 나중에 올라가는 것을 테스트로 보장한다. (넣고 싶으면 사용자에게 먼저 묻는다.)
- 이 화면들이 `ref`/`cloudSyncServiceProvider` 를 쓸 수 있는지(ConsumerState 인지) 확인하고, 위젯 테스트에서 Firebase 가 없을 때 예외가 나지 않게 `isCloudAvailable == false` 면 조용히 반환하는 기존 동작(L216-219: `_user`/`_db` 가 null 이면 false)에 의존한다.

**Step 5. 가드 `keys` 갱신 — `account_entitlement_guard.dart` L21-42**
- 영문법·어휘·한글 키는 이미 들어 있다(L25-35). 새 키 `cloud_entitlement_sets_synced_v1` 를 L41 옆에 추가한다 (B 항목의 `directContentUnlocksV1` 와 함께).

### A-5. 인수 테스트 (A)
새 파일 `test/entitlement_sync_codec_test.dart` (+ 필요 시 `test/cloud_sync_tree_passes_test.dart`). 각 테스트는 Firebase 초기화 없이 돌아야 한다.
1. 매핑: 영문법 3 + 어휘 7 + 기존 3 = bool 13개가 모두 서로 다른 서버 필드 이름에 대응한다 (중복·누락 없음).
2. pending 계산: 로컬에 영문법 core 만 true, synced 기록이 비어 있으면 pending = `{englishGrammarCore}`. synced 에 있으면 비어 있다.
3. 한글 병합: 로컬 `{concept:3}`, 서버 `{concept:2, word:1}` → 결과 `{concept:3, word:1}`. 서버가 더 낮은 값을 가져도 서버 값이 낮아지지 않는다(max). 알 수 없는 키(`foo`)·음수·`levelCount` 초과 값은 무시/clamp.
4. 복원: 서버 treePasses 에 `englishGrammarModifiers:true`, `koreanVocabHigh2:true`, `hangulPaid:{pronounce:2}` 가 있으면 로컬 키가 켜지고 한글 JSON 이 병합되며, 이미 올라간 것으로 기록되어 `hasPending` 이 false.
5. 오프라인 재업로드: 업로드가 실패한 뒤에도 pending 이 남아 있고, 다음 시도에서 성공하면 pending 이 비워진다 (`pushOverride`/`cloudAvailableOverride` 등 기존 `@visibleForTesting` 훅을 쓰거나 codec 수준에서 검증).
6. 계정 격리 연동: 계정 A 로 영문법 이용권 → 로그아웃(가드) → 계정 B 에서는 `ownsEnglishTree` false, A 로 돌아오면 true (`account_entitlement_guard_test.dart` 에 케이스 추가).
7. 실행: `flutter test test/entitlement_sync_codec_test.dart`, `flutter test test/account_entitlement_guard_test.dart`, `flutter test test/cloud_sync_push_policy_test.dart` — 각각 따로.

---

## B. direct_content_unlocks_v1 을 가드 + 서버 동기화

### B-1. 배경
수학·과학·단어장·국어 어휘의 "만능별로 바로 열기" 구매는 모두 `StorageKeys.directContentUnlocksV1`(`direct_content_unlocks_v1`, StringList) 에 쌓인다. 쓰는 곳:
`content_progression.dart` L31-53 (`addDirectUnlock`, `addDirectUnlocks`) ← `skill_tree_map.dart` L148, `science_training_screen.dart` L325, `word_training_screen.dart` L123, `korean_vocabulary_tree_screen.dart` L509, `korean_vocabulary_unlock.dart` L157-161·L202(마이그레이션). 읽는 곳: `history_training_screen.dart` L92, `social_integrated_training_screen.dart` L198, 각 지도 화면.
이 키가 가드(`account_entitlement_guard.dart` L21-42)에도 서버에도 없어서, 같은 기기에서 계정을 바꾸면 구매가 다른 계정에 보이고 재설치하면 사라진다.

### B-2. 수정 단계
**Step 1. 가드 `keys` 에 추가** — `account_entitlement_guard.dart` L21-42 에 `StorageKeys.directContentUnlocksV1` 를 넣는다. `_copy` 는 이미 `List<String>` 을 지원하므로(L120-121) 추가 코드 없이 uid 별 stash/복원이 된다. 빈 리스트와 "키 없음"을 구분해 `_stashAndClear`(L95-105)의 `containsKey` 처리가 그대로 동작하는지 테스트로 확인한다.

**Step 2. 서버 필드** — `users/{uid}.directUnlocks` (문자열 배열) 와 `directUnlocksUpdatedAt`(ISO 문자열). 병합은 **합집합**이다: 업로드는 `FieldValue.arrayUnion(pendingIds)` 로 추가만 하고(절대 제거하지 않음), 복원은 서버 배열을 로컬 목록과 합집합으로 저장한다 (`ContentProgression.addDirectUnlocks` 재사용 가능).
- `users/{uid}` 문서는 친구도 읽는다(`firestore.rules` L63). 콘텐츠 ID 목록이라 민감 정보는 아니지만, 규칙 변경 없이 갈 수 있는 현재 위치(`users/{uid}`)에 쓰는 것이 지시 사항이다. `privateProgress` 서브컬렉션은 규칙이 과목 5개·허용 필드로 막혀 있어(L115-131) 쓸 수 없다.
- 크기: Firestore 문서 1MiB 한도. 업로드 전에 개수 상한(예: 5000개)을 두고 초과분은 로그만 남기고 건너뛴다.

**Step 3. pending 추적/복원** — A-3 의 `cloud_entitlement_sets_synced_v1` JSON 의 `directUnlocks` 배열에 "서버에 올린 id" 를 기록하고, 로컬 목록과의 차집합이 pending. `pushTreePasses()` 의 한 번의 호출 안에서 같이 올린다(이름은 그대로 두거나 `pushEntitlements()` 로 바꾸되, 기존 호출부 `onSignedIn` L296, `flushPushNow` L1139, 소셜 화면 L406 이 계속 컴파일되도록 한다). 복원은 `_restoreTreePasses`(또는 같은 위치에서 호출하는 새 함수)에서 `data['directUnlocks']` 를 읽는다.

**Step 4. 구매 직후 호출** — 바로 열기 성공 직후 `pushTreePasses().ignore()` 를 호출한다: `skill_tree_map.dart` L148 뒤, `science_training_screen.dart` L325 뒤, `word_training_screen.dart` L123 뒤, `korean_vocabulary_tree_screen.dart` L509 뒤. (`skill_tree_map.dart` 는 `ProviderContainer` 를 쓰는 함수형이므로 `container.read(cloudSyncServiceProvider)` 를 쓴다.) 어려우면 `ContentProgression.addDirectUnlock(s)` 안이 아니라 각 호출부에서 호출하고, 못 하는 곳은 보고서에 이유를 적는다. 최소 보장: `flushPushNow`(복귀·백그라운드) 가 pending 을 올린다.

**Step 5. 어휘 마이그레이션 주의** — `korean_vocabulary_unlock.dart` L202 `_openStudiedUnits` 는 "공부한 묶음을 열어 두는" 자동 마이그레이션으로 `addDirectUnlocks` 를 부른다. 이것은 구매가 아니라 자동 해금이므로 서버에 올라가도 무해하지만 개수가 많아질 수 있다. 상한(위 5000)과 함께 허용하되, 수치를 보고서에 적는다.

### B-3. 포함하지 않는 것 (별도 결정으로 표시)
- **`lesson_best_stars_v1` (`storage_keys.dart` L97) 은 가드/동기화에 넣지 않는다.** 이용권이 아니라 진도다(3별 재입장 면제와 선생님 구독의 "열어 본 단계" 면제에 쓰임). 계정 간 노출·서버 백업을 할지는 사용자의 별도 결정 사항이므로 코드에 손대지 말고, 최종 보고서에 "별도 결정 필요" 한 줄로만 적는다.

### B-4. 인수 테스트 (B)
`test/account_entitlement_guard_test.dart` 에 추가(기존 케이스는 수정하지 말고 새 `test(...)` 만 추가):
1. 계정 A 에서 `direct_content_unlocks_v1 = ['M-1','SCI-3']` → `releaseOnSignOut` 후 값이 null → 계정 B `bindTo` 후에도 null → B 가 `['W-1']` 추가 → B 로그아웃 → A 로 `bindTo` 하면 `['M-1','SCI-3']` 복원, B 의 `['W-1']` 은 보이지 않는다.
2. `discard: true` (계정 삭제) 이면 stash 도 남지 않는다.
3. `cloud_entitlement_sets_synced_v1` 도 계정별로 격리된다.
4. 한글 `hangul_paid_level_unlock_v1` 문자열도 같은 방식으로 격리된다 (이미 keys 에 있으므로 회귀 테스트).
5. codec 테스트: 로컬 `{a,b,c}` / synced `{a}` → pending `{b,c}`; 서버 `{a,z}` 복원 후 로컬이 `{a,b,c,z}` (합집합, 순서 무관, 중복 없음); 빈 문자열 id 는 제외 (`directUnlockIds` 의 `isNotEmpty` 필터와 동일).
6. 실행: `flutter test test/account_entitlement_guard_test.dart`, `flutter test test/entitlement_sync_codec_test.dart`.

---

## C. 단일 기기 로그인 (한 계정은 한 기기에서만 활성)

### C-1. 목표
같은 구글 계정으로 새 기기에서 로그인하면, 기존 기기는 앱을 다시 열거나 복귀할 때 "다른 기기에서 로그인했어요" 안내 후 자동 로그아웃된다. 로그아웃은 기존 `GoogleAuthService.signOut()` 경로(`google_auth_service.dart` L159-175)를 그대로 써서 가드(`_releaseEntitlements` L252-264 → `AccountEntitlementGuard.releaseOnSignOut`)가 이용권을 uid 몫으로 격리하게 한다.

### C-2. 기기 ID
- 새 로컬 prefs 키 `device_install_id_v1` (예: `StorageKeys.deviceInstallId`). 값은 앱 첫 실행(설치) 때 한 번 만드는 무작위 ID.
- **uuid 패키지는 pubspec 에 없다.** `dart:math` 의 `Random.secure()` 로 16바이트를 만들어 UUID v4 형식(또는 32자리 hex) 문자열로 생성한다 (규칙 §0-10: 패키지 추가 금지).
- **이 키는 가드 `keys` 에 넣지 않는다.** 기기 정체성이라서 로그아웃·계정 전환 후에도 유지되어야 한다. 반대로 지우면 안 된다. 앱 데이터 삭제/재설치 시 새 ID 가 되는 것은 의도된 동작이다.
- 생성/읽기를 한 곳(예: `lib/core/services/device_session_service.dart` 의 `DeviceIdentity.getOrCreate(prefs)`)에 모은다. 하드웨어 식별자(IMEI, ANDROID_ID 등)는 쓰지 않는다 — `users/{uid}` 는 친구도 읽을 수 있으므로(`firestore.rules` L63) 무작위 값만 올린다.

### C-3. 서버 필드
`users/{uid}` 에 `activeDeviceId`(string), `activeDeviceAt`(ISO 문자열, 필요하면 서버 시각), `activeDevicePlatform`(`android`/`ios`/`windows` 등, 선택) 를 **merge 로** 쓴다.

### C-4. 언제 쓰고(claim) 언제 비교하는가
핵심: **"로그인 순간"만 선점(claim)하고, "앱 시작/복귀"는 비교만 한다.** 그렇지 않으면 세션 복원만 해도 서로 빼앗는 핑퐁이 생긴다.

1. **대화형 로그인 직후 = claim.** `cloud_sync_service.dart` `onSignedIn()` (L275) 에 옵션 `claimDevice`(기본 false)를 추가하고, 사용자가 직접 로그인하는 호출부에서만 true 로 넘긴다: `google_sign_in_probe_sheet.dart` L55, `profile_setup_screen.dart` L99, `settings_sheet.dart` L117, `progress_friends_screen.dart` L417 (각 호출이 실제 대화형 로그인 직후인지 읽어서 확인하고, 아니면 보고). `onSignedIn` 안에서는 `ensureUserProfile()` 이후에 claim 한다 (이 때 `_bindEntitlementOwner` 가 이미 지나간 뒤여야 한다).
2. **앱 시작 = 비교만.** `main.dart` L183-194 의 부트스트랩이 세션 복원 후 `onSignedIn()` 을 부른다(claim 없음). 그 직후 `checkActiveDevice()` 를 한 번 부른다 (기존 10초 타임아웃 안에서, 실패해도 부트스트랩을 막지 않는다).
3. **앱 복귀 = 비교만.** `main.dart` L216-222 `didChangeAppLifecycleState` 의 `resumed` 에서 `flushPushNow` 와 별개로 `checkActiveDevice()` 호출(예: 최소 30~60초 간격 스로틀).
4. `checkActiveDevice()` 규칙 (서버값을 `GetOptions(source: Source.server)` 로 읽는다 — `isServerReachable` L135-155 참고):
   - 로그인 상태가 아니거나 Firebase 미준비/오프라인/읽기 실패 → **아무 것도 하지 않는다 (절대 로그아웃 금지).**
   - 서버에 `activeDeviceId` 가 없다(기존 계정 첫 실행) → 이 기기가 claim 한다 (채택).
   - 서버 값 == 로컬 ID → 정상.
   - 서버 값 != 로컬 ID → **불일치 처리(C-5).**
5. **claim 실패(오프라인) 보호.** 로그인 직후 claim 쓰기가 실패하면 로컬 prefs 에 `device_claim_pending_uid_v1 = uid` 를 남기고(이 키도 기기 단위라 가드에 넣지 않는다), `checkActiveDevice()` 는 pending 이 이 uid 면 **먼저 claim 을 재시도하고, 성공 전에는 불일치로 쫓아내지 않는다.** 안 그러면 오프라인에서 막 로그인한 기기가 이전 기기 값과 비교되어 자기 자신이 로그아웃된다.
6. 로그아웃 시: `activeDeviceId` 를 지우지 않는다(남아 있어도 다음 로그인이 덮어쓴다). 로그아웃한 기기가 다시 claim 하지 않도록 `checkActiveDevice()` 는 로그인 상태에서만 동작한다.

### C-5. 불일치 처리 (다이얼로그 → signOut)
1. 한 번에 하나만 뜨게 `_mismatchDialogShowing` 플래그로 중복 방지.
2. 루트 네비게이터 컨텍스트로 모달 다이얼로그(`barrierDismissible: false`)를 띄운다. 루트 `navigatorKey` 는 `lib/core/router/app_router.dart`(`routerProvider`) 에서 찾아 쓰고, 없으면 최소 변경으로 노출한다(라우트·경로 ID 는 바꾸지 않는다).
   - 제목: **다른 기기에서 로그인했어요**
   - 본문 예: 이 계정이 다른 기기에서 로그인되어 이 기기에서는 로그아웃돼요. 다시 쓰려면 이 기기에서 다시 로그인해 주세요.
   - 버튼: 확인 하나.
3. 확인 후 순서: (a) 미전송 이용권 업로드 시도 `pushTreePasses()` 를 짧은 타임아웃으로 한 번(실패해도 진행; 이용권은 합집합/켜기 전용이라 안전), (b) `GoogleAuthService.signOut()` 호출 → 내부에서 `_releaseEntitlements` 가 이용권을 uid 몫으로 격리하고 로컬 플래그를 비운다. 설정 화면의 로그아웃 경로(`settings_sheet.dart` L157-162)는 그대로 둔다.
4. signOut 후 `googleAccountProvider` 를 invalidate 해서 UI 가 로그아웃 상태로 갱신되게 한다 (`settings_sheet.dart` L164 참고).
5. 계정 삭제 경로(`google_auth_service.dart` L385-402)는 건드리지 않는다.

### C-6. Firestore 규칙 확인 (코드로 확인함 — 규칙 수정 불필요)
`firestore.rules` L68-72: `allow update: if isMe(uid) && freeHomeworkSendsUsed 비감소 && billingUnchanged() && progressStarsUnchanged()`. `activeDeviceId` / `activeDeviceAt` / `activeDevicePlatform` / `treePasses` / `directUnlocks` 는 이 조건에 걸리지 않으므로 본인 merge 쓰기가 허용된다. 읽기는 L63(본인 + 수락된 친구). **즉, 규칙 배포는 필요 없다.** 구현 후 `fake_cloud_firestore` 로는 규칙을 검증할 수 없으므로, 실제 규칙 검증이 필요하면 사용자에게 에뮬레이터/배포 여부를 묻는다. 참고: `users/{uid}` 는 친구가 읽을 수 있어 `activeDeviceId`/`treePasses` 가 친구에게 보일 수 있다(랜덤 값이라 위험은 낮음). 또한 클라이언트가 `treePasses` 를 직접 쓸 수 있는 것은 기존 통합사회와 같은 한계이며 이번 범위에서 서버 검증은 하지 않는다 (필요하면 별도 과제로 보고).

### C-7. 인수 테스트 (C)
새 파일 `test/device_session_test.dart` — 순수 로직 중심 (Firebase 없이):
1. `DeviceIdentity.getOrCreate`: 처음엔 새 ID 를 만들어 prefs 에 저장하고, 두 번째 호출은 같은 값을 돌려준다. 형식은 UUID v4 또는 32자 hex, 호출마다 서로 다른 설치는 서로 다른 ID(두 개의 mock prefs 로 확인).
2. 가드 비간섭: `AccountEntitlementGuard.releaseOnSignOut` / `bindTo` 후에도 `device_install_id_v1` 은 그대로 남는다 (가드 keys 에 없음을 `AccountEntitlementGuard.keys` 로 직접 단언).
3. 판정 함수(순수 함수로 분리: `DeviceSessionDecision decide({serverId, localId, claimPendingForUid, uid, reachable})`):
   - 오프라인/읽기 실패 → `ignore`
   - 서버 id 없음 → `claim`
   - 서버 id == 로컬 → `ok`
   - 서버 id != 로컬, claim pending 이 이 uid → `retryClaim` (kick 아님)
   - 서버 id != 로컬, pending 없음 → `kick`
4. 위젯 테스트(가능하면): `kick` 일 때 문구 "다른 기기에서 로그인했어요" 가 표시되고, 확인을 누르면 signOut 콜백이 한 번만 불리며(중복 다이얼로그 방지), 가드가 이용권을 stash 한다 (`signOut` 을 fake 로 주입).
5. `fake_cloud_firestore` 가 이미 쓰일 수 있는 구조라면: A 기기가 claim → B 기기가 claim → A 의 `checkActiveDevice` 결과가 `kick`, B 는 `ok`.
6. 실행: `flutter test test/device_session_test.dart`, `flutter test test/account_entitlement_guard_test.dart`.

---

## D. 마무리 체크리스트
- [ ] 수정한 모든 파일에 `.bak_20261101x` 백업이 있다(기존 백업 미덮어씀). 새 파일은 목록만.
- [ ] 모든 수정·신규 파일이 UTF-8 무BOM 이고 한글이 깨지지 않았다.
- [ ] `flutter analyze` 결과 새 오류/경고 0.
- [ ] 테스트를 파일 단위로 따로 실행해 통과: `entitlement_sync_codec_test`, `account_entitlement_guard_test`, `cloud_sync_push_policy_test`, `device_session_test`.
- [ ] 레벨/콘텐츠/라우트 ID, 저장 키 문자열, `memory_h1_*`, `firestore.rules`, `pubspec.yaml` 변경 없음.
- [ ] git 명령 사용 없음, 배포 없음.
- [ ] 보고서: 변경 파일, 백업 파일, 테스트 결과, 못 한 항목/이유, 별도 결정 필요 사항(① `lesson_best_stars_v1` 동기화 여부, ② 서버 측 이용권 검증 부재, ③ 한글 전체 이용권 신설·가격 — 이 문서 범위 아님).
