# 과학 앱 구조 점검과 개편 설계 (P0) — 2026-11-02

대상: `lib/features/science/` (중1 과학 콘텐츠를 앱에 넣기 위한 준비)
근거: 아래 파일을 실제로 읽고 작성했다. 코드는 이 문서 작성 중 수정하지 않았다(P2 오타·라벨 수정은 별도 항목, 맨 아래 참조).
콘텐츠 원본: `docs/science/middle1/` (교사용·학생용 docx, 학생용 PDF, `data/중1_U0N_data.json`, `03_템플릿_스키마_v1.2.md`).

읽은 파일: `domain/science_models.dart`, `domain/science_choice_pool.dart`, `domain/science_param_item.dart`, `domain/science_choice_balance.dart`, `data/science_item_source.dart`, `data/science_item_registry.dart`, `data/physics_forest.dart`, `data/physics_curriculum_pages.dart`, `data/physics_curriculum_practice.dart`, `data/science_concept_checks.dart`, `data/science_middle1.dart`, `presentation/science_topic_screen.dart`, `presentation/science_training_screen.dart`, `presentation/widgets/science_practice_book.dart`, `presentation/widgets/science_figure_view.dart`, `presentation/widgets/science_scroll_widgets.dart`(ScienceRefImage), `lib/core/content_download/*`, `pubspec.yaml`, `test/science_*`.

---

## 1. 지금 구조 한눈에

| 층 | 파일 | 하는 일 |
|---|---|---|
| 맵·레벨 | `data/physics_forest.dart` | `ScienceLevel`(id, kind, 제목) 목록. 레벨 id는 `주제id-T/-P/-L/-A`. `topicIdOf`가 뒤 두 글자를 떼서 주제 id를 얻는다. `_withAdvanced`가 연습(-P) 뒤에 심화(-A)를 자동으로 붙인다. |
| 종류 | `domain/science_models.dart` | `ScienceNodeKind {theory, lab, practice, advanced}`. `isQuiz = isPractice \|\| isAdvanced`. |
| 중1 필터 | `data/science_middle1.dart` | `ScienceMiddle1.topicIds`가 하드코딩 집합. 새 주제(P-FL-06, E-SUN-04~06 등)는 여기 없다. |
| 개념 쪽 | `data/physics_curriculum_pages.dart` → `PhysicsCurriculumPages.forTopic` | 고급 → 교과 → 기존 순으로 `ScienceDualPage` 목록을 고른다. 쪽마다 `figures`(`ScienceFigure`), `checkIds`가 있다. |
| 연습 문항 | `data/physics_curriculum_practice.dart` | `forLevelId`: `-A`이면 힘역학 심화 은행, 아니면 `forTopic`. 마지막에 `ScienceItemRegistry.instance.apply`가 풀·매개변수형 문항을 구체화한다. |
| 문항 모델 | `science_models.dart` `SciencePredictItem` | `id, question, choices(자유 길이), correctIndex, why, whyPoints, imageAsset, sceneAsset, tables, wrongReasons, keepChoiceOrder`. |
| 문항 등록 | `science_item_source.dart`, `science_item_registry.dart` | 슬롯 id 정규식 `^(.*)-(?:P\|A\|M)-[^-]+$`. `ScienceItemSlots.topicOf/seedFor/randomFor`. `-X`는 아직 모른다. |
| 개념 확인 | `science_concept_checks.dart` | `-K-` 슬롯. 시범 단원 P-FL-01, P-FL-03만. |
| 화면 | `science_topic_screen.dart` | `ScienceTopicScreen(levelId)`. `_isPractice`는 `level.isQuiz` 또는 id가 `-P/-A`로 끝남. 연습은 `shuffledChoices` 후 문항을 섞는다. 파일럿 별 흐름(`ScienceStarFlow`: 개념 3, 연습 1)과 틀린 문항 재도전, `recordSchoolLesson`·`ScienceScoreRepository`로 정산. 경로 `AppRoutes.scienceTopic?levelId=`. |
| 연습 UI | `science_practice_book.dart` `_ChoiceList` | 보기 4개이고 모두 10자 이하일 때만 2×2 격자. 아니면 세로 목록(`1. `, `2. `…). |
| 그림 | `science_figure_view.dart`, `ScienceRefImage` | `ScienceFigure(asset, placeholder, caption, notes, takeaway)`. `Image.asset` 전용, 실패하면 자리표시 카드. `assets/science/img/<주제>/`는 pubspec에 P-FL-01·P-FL-03만 등록. |
| 원격 콘텐츠 | `lib/core/content_download/` | `ContentDownloadService`(Storage 메타 sha256·크기, `.part`→이름 변경, `.sha256` 사이드카, `getApplicationSupportDirectory()/content_cache/<경로>`), 정책 `decideContentDownload`, 흐름 `runContentDownload`. 버킷 `morphetrainning.firebasestorage.app`. |
| 저장 | `StorageKeys.scienceBestScores` | 최고 점수. 과학 즐겨찾기는 없음. |

JSON 가져오기: 과학에는 아직 없다. 앱 다른 곳은 `rootBundle.loadString` + `jsonDecode`(예: `assets/words/middle_passive_idioms.json`) 패턴을 쓴다.

---

## 2. 실전 `-X` 레벨

목표: 단원마다 개념(-T) → 연습(-P) → 실전(-X). 실전은 JSON의 `exam`(5지선다, 단원별 14~19문항, 난이도 쉬움/보통/어려움, 문항 id `주제id-X1…`)을 쓴다.

바꿀 곳(작은 순):
1. `physics_forest.dart` `topicIdOf`: `-X`도 떼도록 한 줄 추가. `_withAdvanced`와 같은 방식으로 `_withExam`을 만들거나, 중1 단원 목록에서 `-P` 뒤에 `-X`를 직접 넣는다(레벨 id 추가만, 기존 id 변경 금지).
2. `science_models.dart`: `ScienceNodeKind.exam` 추가, `isExam`, `isQuiz`에 포함. `switch (next.kind)`가 완전 일치 검사를 하므로 `nextCtaLabel`(「실전 풀기」)과 맵 아이콘 쪽 switch도 함께 컴파일 오류로 잡힌다.
3. `science_item_source.dart`: 슬롯 정규식을 `(?:P|A|M|X)`로 넓히고, `ScienceItemSlots.topicOf/seedFor`가 `-X-`를 받게 한다. 실전 문항 id는 JSON의 `X-` id를 그대로 쓴다.
4. `physics_curriculum_practice.dart` `forLevelId`: `levelId.endsWith('-X')`이면 JSON 로더의 `exam` 목록을 반환.
5. `science_topic_screen.dart` `_isPractice`: `-X`를 포함. 실전은 별 소모·정산을 연습과 분리할지 정한다(권장: 최고점 `savePracticeBest`에 `kind`를 함께 저장해 연습/실전 기록을 따로).
6. `ScienceMiddle1.topicIds`에 새 주제 추가(없으면 중1 필터에서 안 보임).

주의: `test/science_curriculum_overhaul_test.dart` 등 기존 테스트에 `choices.length == 4` 단언이 많다(§5). 실전만 5지선다로 두면 기존 테스트는 건드리지 않는다.

---

## 3. O/X 진술 DB 화면

데이터: JSON `statements`(U05 120·U06 80·U07 120개; 필드 `statementId, figureId, problemTypeId, conceptRef, topicId, text, isTrue, correction, reason, difficulty, kind`). `statementGroups`가 그림(FG-)·유형(PT-)별로 진술 묶음과 조건 문구를 가진다.

설계:
- 모델 `ScienceStatement{id(=statementId), topicId, figureId, problemTypeId, text, isTrue, correction, reason, difficulty}` 새 파일 `domain/science_statement.dart`.
- 저장소 `ScienceStatementRepository`: JSON 로더(§7)에서 읽어 메모리에 둔다.
- 화면 `ScienceStatementScreen(topicId)`: 카드 한 장에 진술 하나, O/X 버튼 → 정답이면 이유, 오답이면 「바른 문장」(`correction`)과 이유. 필터: 주제, 출처 종류(FG/PT/ST), 즐겨찾기만, 틀린 것만.
- 경로: `AppRoutes`에 `scienceStatements?topicId=` 추가, 주제 화면(`ScienceTopicScreen`) 상단에 진입 버튼.
- 점수는 별·정산과 연결하지 않는다(복습용). 필요하면 `ScienceScoreRepository`에 키만 추가.

연습 문항과 달리 보기 섞기·시드가 필요 없고, 풀 슬롯 체계(`-P-/-A-/-M-`)와 겹치지 않도록 id를 그대로 쓴다.

---

## 4. 즐겨찾기

현재 과학에는 즐겨찾기가 없다. 국어 어휘의 `KoreanVocabularyStudyRecord.toggleFavorite/favoriteIds` 패턴을 그대로 쓴다.

- 키: `StorageKeys.scienceFavorites = 'science_favorites_v1'` (SharedPreferences, `scienceBestScores` 옆에 추가).
- 저장 형식: 문자열 id 목록(`ST-…`, `X-…`, `FG-…` 모두 허용). 형식이 같아 O/X 화면과 실전 문항이 같은 저장소를 쓴다.
- 클래스 `ScienceFavoriteRecord`: `toggle(id)`, `isFavorite(id)`, `all()`.
- UI: 별 아이콘을 O/X 카드와 실전 문항 해설 영역에 둔다. 「즐겨찾기만 보기」 필터 하나.
- 계정 동기화는 처음엔 하지 않는다(기기 저장). 동기화는 `entitlement_sync_P0.md`와 같은 방식으로 나중에.

---

## 5. SciencePredictItem 4→5지선다

구조는 이미 열려 있다. `choices`는 자유 길이 리스트이고 `shuffledChoices()`도 길이에 의존하지 않는다. 바꿀 곳:

| 위치 | 현재 | 할 일 |
|---|---|---|
| `science_choice_pool.dart` `choiceCount` | 기본 4, 검증 허용 3~6 | 5지 풀은 `choiceCount: 5`로 선언(오답 규칙 ≥ 4개). 기존 풀은 그대로. |
| `science_param_item.dart` `choiceCount` | 기본 4, `wrongRules ≥ choiceCount-1` | 5지 템플릿은 오답 규칙 4개 이상. |
| `science_choice_balance.dart` | `positionLow 0.22 / positionHigh 0.28`(4지용), 주석 「보기 4개」 | 5지는 정답 위치 몫이 0.2 근처다. `lowFor(n)=0.8/n`, `highFor(n)=1.2/n`처럼 n으로 계산하게 바꾸거나 5지용 상수를 따로 둔다. `positionShares(items, choiceCount)`는 이미 일반형이다. |
| `science_practice_book.dart` `_ChoiceList._grid` | 4개·10자 이하일 때만 격자 | 5개는 자동으로 세로 목록. 수정 불필요. 번호는 `'${index+1}. '`라 ①~⑤ 표기는 선택. |
| 반복문 | `cart_practice_pane.dart:159`, `science_answer_tutor.dart:22`, `science_concept_book.dart:707` | 모두 `choices.length`를 쓰므로 영향 없음(실행 확인은 구현 때). |
| 숨은 버그 | `SciencePredictItem.shuffledChoices()`가 복사본에 `keepChoiceOrder`를 넘기지 않는다 | 복사 때 `keepChoiceOrder: keepChoiceOrder`를 넣는다. 4지에서도 보기 순서 고정 문항(숫자순 보기)이 한 번 섞인 뒤 다시 섞이는 문제가 생긴다. JSON 문항은 `numsort`로 정렬해 두었으므로 5지 도입 전에 고쳐야 한다. |

테스트 영향: `science_curriculum_overhaul_test.dart`(107·593·628·656·681줄 `== 4`), `science_fluid_density_buoyancy_test.dart`(99·124·209·213줄), `science_buoyancy_check_items_test.dart`/`science_concept_check_items_test.dart`(68줄)가 기존 단원의 4지를 고정한다. 기존 단원은 그대로 4지이므로 통과한다. 새 JSON 단원만 5지로 들어오게 하고(`>= 3` 검사인 `science_content_integrity_test`는 그대로 통과), 기존 4지 테스트는 건드리지 않는다. 정답 위치 균형 검사는 `science_choice_bias_test.dart`에 5지용 케이스를 새로 추가한다.

JSON 쪽 약속: `practiceMc`·`exam` 문항은 `options` 5개(각 `text, isAnswer, reason, basis`), 정답은 `isAnswer`가 true인 1개다. 앱 모델로 옮길 때 `choices`=options의 text, `correctIndex`=정답 위치, `wrongReasons`=오답 reason으로 매핑한다. 숫자형 보기는 `numsort` 순서이므로 `keepChoiceOrder: true`로 가져온다.

---

## 6. 인포그래픽 슬롯과 원격 WebP(Firebase Storage)

현재: `ScienceFigure.asset`은 앱 번들 PNG만 가리킨다(1600×1000). 중1 신규 단원 그림은 약 100장이라 번들에 모두 넣으면 앱이 무거워진다. 슬롯만 두고 원격으로 받는다.

설계:
- Storage 경로: `science/middle1/infographics/<FG-id>.webp` (예: `FG-TH-05.webp`). 개정판은 `<FG-id>_v2.webp`로 새 파일을 올리고 JSON의 `figures[].remotePath` 값만 바꾼다. 메타데이터 `customMetadata.sha256`을 기록한다.
- 모델: `ScienceFigure`에 선택 필드 `remotePath`(String?)를 추가한다. 기존 번들 그림은 `asset`을 그대로 쓰고 `remotePath`가 null이다.
- 뷰어: `ScienceFigureViewer`에서 `remotePath != null`이면 `FutureBuilder`로 캐시를 본다.
  1. `content_cache/<remotePath>`가 있고 `.sha256`이 맞으면 `Image.file`.
  2. 없으면 자리표시 카드 + 「그림 받기」 버튼. 눌렀을 때 `ContentDownloadService.download`.
  3. 실패·미연결이면 지금처럼 `ScienceFigurePlaceholderCard`(그림 설명 문구)를 보여준다.
- 정책: 읽기 전용 그림이라 `decideContentDownload`의 무료 경로(freeFirst/openCache)를 쓰고 노란 별 재다운로드는 쓰지 않는다. Firestore 기록(`users/{uid}/contentDownloads`)은 남기지 않는 경량 경로를 `ContentDownloadService`에 옵션으로 둔다(과학 그림은 권한 구분 없음).
- 라벨: 그림에는 글자를 넣지 않고(라벨 목록을 JSON `figures[]`에 `labels`로 둠) 앱이 위에 겹쳐 그린다. 교사용·학생용 docx도 같은 방식이다.
- 번들 폴백: `pubspec.yaml`은 폴더 단위 자산 등록이라 신규 폴더는 등록하지 않는다. `science_figure_assets_test.dart`는 P-FL-01·03만 검사하므로 영향 없다.
- 의존성: 추가 패키지 없음(`firebase_storage`, `path_provider` 이미 있음). `Image.file`은 WebP를 지원한다. 앱은 이미 `assets/image/*.webp`를 쓴다.
- 오프라인 미리받기: 단원 진입 시 그 단원 그림만 백그라운드로 받는 옵션을 후속 과제로 둔다.

`ScienceRefImage`(연습 왼쪽 고정 높이 그림)는 `asset` 전용이므로 같은 방식의 원격 변형을 만들되, 실전·연습 문항 그림(`imageAsset`)은 1차 범위에서 제외한다.

---

## 7. JSON 가져오기

`docs/science/middle1/data/중1_U0N_data.json`을 앱 데이터로 읽는다. 구조는 `03_템플릿_스키마_v1.2.md` 참조.

단계:
1. 파일을 앱 번들로 옮긴다: `assets/science/m1/U05.json` 식으로 ASCII 이름을 붙여 복사하고(한글 파일명은 번들 경로에 부적합) pubspec에 폴더 한 줄을 등록한다. 또는 §6처럼 Storage에서 받는다(콘텐츠 갱신이 앱 업데이트 없이 가능).
2. 로더 `ScienceMiddle1Json.load(unitId)`:
   - `schemaVersion`(지금 `1.0`)이 앱이 아는 값이 아니면 거부하고 로그를 남긴다.
   - 변환: `topics[].sections → ScienceDualPage`, `practiceMc → SciencePredictItem`(5지, `keepChoiceOrder: true`), `exam → -X 문항`, `statements → ScienceStatement`, `figures → ScienceFigure(remotePath)`, `essaySlots`는 슬롯만이라 무시.
   - 검증: id 중복 금지, 정답(`isAnswer`)이 정확히 1개, 보기 중복 금지, 진술의 `figureId`가 `figures`에 존재, 모든 id가 기존 레벨·문항 id와 겹치지 않을 것(기존 id는 바꾸지 않고 추가만). 새 문항 id(`-PM1`, `-X1`)는 기존 슬롯 정규식 `-(P|A|M)-…`와 모양이 달라 충돌하지 않는다.
3. 연결: `PhysicsCurriculumPages.forTopic`과 `PhysicsCurriculumPractice._rawForTopic`의 맨 앞(고급 앞)에 「JSON 단원이면 로더 결과」 분기를 한 줄 추가한다. 기존 단원은 영향 없음.
4. 테스트(새 파일): `science_middle1_json_test.dart` — 7개 파일의 id·정답 범위·5지·정답 위치 균형·그림 참조·금지어(`science_forbidden_words_test`의 1단계 금지어) 점검.

---

## 8. 권장 순서

1. `shuffledChoices`의 `keepChoiceOrder` 복사 누락 수정(작음, 테스트 한 줄 추가).
2. 정답 위치 균형 검사를 n지 일반형으로.
3. JSON 로더 + 검증 테스트(§7).
4. `-X` 레벨(§2) + `ScienceMiddle1.topicIds` 갱신.
5. O/X 화면(§3) + 즐겨찾기(§4).
6. 원격 WebP 그림(§6).

각 단계는 독립이라 한 번에 하나씩 `flutter analyze` + 관련 테스트 파일만 돌린다.

---

## 9. 같이 처리한 P2 수정(2026-11-02, 백업 `.bak_20261102b`)

- `data/physics_topic_pages.dart`: 「무거해/무거한/무거하다」 → 무거워/무거운/무겁다.
- `data/physics_topic_practice.dart`: 「은설:」·「흑설:」 해설 머리말 삭제, 빙산 해설의 「약 84 %」를 「밀도가 바닷물에 가까워 대부분이 잠긴다」로.
- `data/force_kinds_pages.dart`, `force_kinds_practice.dart`, `science_memory_packs.dart`: 「g가 약 10/6」 → 「달의 중력은 지구의 6분의 1, 30 N ÷ 6 = 5 N」.
- `data/physics_advanced_pages.dart`, `physics_advanced_practice.dart`, `physics_mechanics_advanced.dart`, `science_memory_packs.dart`: 「√」 표기를 「제곱근」 말로 풀어 쓰고(`2π × (m ÷ k의 제곱근)`), 같은 문항의 슬래시 분수(1/16배, π/2 등)를 말·숫자로. 코드 주석의 √는 그대로 둠.
- `science_practice_book.dart`, `cart_practice_pane.dart`: 낡은 주석(은설/흑설 말풍선).
- `test/science_forbidden_words_test.dart`: 라벨을 지워 위반이 사라진 예외 2건(`item:P-ME-EN-03-P-1`, `item:P-ME-EN-04-P-1`)을 목록에서 삭제(래칫 테스트가 오래된 예외를 실패로 보기 때문).

남은 것(이번엔 안 건드림): 고등 심화 문항의 다른 슬래시 분수(`2π/ω`, `1/50 s` 등), 서술·보기 안의 「은설/흑설」 이름 사용(`physics_mechanics_advanced.dart:101,151`, C2-03 쪽 등), `ScienceMiddle1.topicIds` 누락 주제. 수식 조판 위젯이 없는 한 말풀이로 쓰는 것이 현재 최선이다.


## 추가: 짧은 점검(주관식) 화면 방식 — 2026-11-02 확정

- 짧은 점검 문항은 직접 입력하지 않는다. '정답 보기 후 스스로 채점' 방식으로 한다.
- 흐름: 문항 표시 → 학생이 머릿속으로 답함 → [정답 보기] 버튼 → 정답과 짧은 해설 표시 → [맞았어요] / [다시 볼래요] 버튼.
- [다시 볼래요]를 누른 문항은 즐겨찾기(다시 보기 목록)에 자동으로 넣는다. 즐겨찾기 저장소는 O/X 지문 즐겨찾기와 같은 것을 쓰고, 항목 종류로 구분한다.
- 스스로 채점한 결과는 점수나 별 보상에 넣지 않는다. 진행 표시(본 문항 수)만 남긴다.
- 텍스트 입력칸, 정답 문자열 비교, 동의어 처리는 만들지 않는다.
- 테스트: 정답 보기 전에는 해설이 숨겨져 있는지, [다시 볼래요]를 누르면 즐겨찾기에 1회만 추가되는지 확인한다(flutter test만 사용).