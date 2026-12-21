# 도토(Codex) 작업 지시서 — 5층 「제2외국어관 (일본어·한자 학습소)」 데이터·단원 확장 가이드

> 작성일: 2026-12-18  
> 대상 프로젝트: `C:\Users\janghwi\StudioProjects\morpheusmath`  
> 목적: 모과장이 구축한 5층 「제2외국어관」 코어 아키텍처와 4기능(쓰기·읽기·듣기·말하기) 엔진 위에, 도토(Codex)가 **3단계 하이브리드 커리큘럼(재미있게 외우는 가나 입문 → 중·고등 교과서 기초 → JLPT 영역별 실전)**에 맞춰 데이터를 안전하고 일관되게 확장할 수 있도록 정리한 실행 지시서입니다.

---

## 1. 절대 규칙 (반드시 준수)

1. **프로젝트 범위 엄수**: `C:\Users\janghwi\StudioProjects\morpheusmath`만 수정합니다. **ColorBurst(`colorburstV2`) 파일·자산·캐릭터 이름은 절대 건드리지 않습니다.**
2. **테스트 명령**: 반드시 `flutter test`만 사용합니다. `dart test`는 `dart:ui` 오류가 나므로 절대 금지합니다.
3. **정적 분석**: 작업 후 반드시 `flutter analyze`를 실행해 **0 issues**를 확인합니다.
4. **커밋 금지**: 장휘님의 명시적 지시 전에는 `git commit`을 실행하지 않습니다.
5. **개발자 전용 게이트 유지**: 5층 오른쪽 문 「제2외국어관」은 현재 **개발자 전용 게이트**(`AdminConfig.isAdminFromPrefs` 또는 `--dart-define=SECOND_LANGUAGE_READY=true`)로 잠겨 있으며, 일반 학생 계정에서는 「공사 중」으로 표시됩니다. 장휘님이 정식 공개를 지시하기 전까지 이 게이트를 해제하지 마세요.
6. **코어 UI/서비스 보존**: 특별한 요청이 없으면 코어 엔진 파일은 구조를 깨뜨리지 말고, `assets/second_language/*.json`과 `manifest.json` 확장 중심으로 작업합니다.

---

## 2. 확정 3단계 하이브리드 커리큘럼 로드맵

| 단계 | 구성 방식 | 대상·목표 | 핵심 콘텐츠 |
| :--- | :--- | :--- | :--- |
| **1단계 · 입문** | **단일 코스 직진** | **재미있게 외우는 가나 코스** & 발음 기초 | 히라가나·가타카나 모양 연상 스토리 + 배운 글자만 조합한 단어 읽기 미니 보스전 + 쌍둥이 글자 집중 미션 + 4기능 리듬 학습 + 기초 인사·숫자 |
| **2단계 · 기초 (중·고등 일본어 교과서 수준)** | **단일 코스 직진** | 학교 내신·수행평가 완벽 대비 | 2022 개정 중·고등 일본어Ⅰ·Ⅱ 핵심 문형(`です/ます`, 조사, `い/な`형용사, 동사 활용, `て`형, 생활 회화) + **기초 한자(부수·획순·한일 비교)** 병행 |
| **3단계 · 실전 (JLPT 대비)** | **영역 분리** | 급수별 합격 실전 대비 | **어휘·한자 / 문법 / 독해 / 청해** 영역별 집중 훈련 + 급수별(**N5 → N4 → N3 → N2 → N1**) 통합 모의시험 |

---

## 3. 전체 아키텍처 및 파일 맵

```text
assets/second_language/
├── manifest.json                 # ★ 로더 진입점 (새 JSON 파일 추가 시 여기에 경로 등록)
├── hiragana_pilot.json           # 시범 완료: 히라가나 あ행 · か행 (10자)
├── katakana_pilot.json           # 시범 완료: 가타카나 ア행 (5자)
├── kanji_pilot.json              # 시범 완료: 기초 한자 5자 (日·月·火·水·木)
└── jlpt_n5_sample.json           # 시범 완료: JLPT N5 시범 5문항

lib/features/floor5/presentation/
└── floor5_hub_screen.dart        # 5층 오른쪽 문 → SecondLanguageHubScreen (개발자 전용 게이트 적용)

lib/features/second_language/
├── domain/
│   ├── second_language_models.dart      # StrokeGuide, KanaCharacter, KanjiEntry, JlptLevelTrack 등
│   └── second_language_progress.dart    # RevisedClassroomProgress ('second_language') 진도 저장
├── data/
│   └── second_language_repository.dart  # manifest.json 파싱 + 가나/한자 자동 퀴즈 생성기
├── services/
│   ├── japanese_tts_client.dart         # WordTtsService ja-JP 어댑터 (1.0x / 0.65x)
│   ├── pronunciation_recorder_service.dart # record + audioplayers + 선택적 speech_to_text(ja_JP)
│   └── japanese_ink_hook.dart           # 선택적 ML Kit DigitalInk ('ja') 훅
└── presentation/
    ├── second_language_hub_screen.dart  # UnitSelectSplitView 기반 4세그먼트 허브
    ├── kana_study_screen.dart           # 가나 4기능 통합 학습 화면
    ├── kanji_study_screen.dart          # 한자 4기능 + 한일 상용한자 비교 화면
    ├── vocab_practice_screen.dart       # 기초 어휘·회화 듣기·말하기 화면
    ├── reading_quiz_screen.dart         # 공용 4지선다 퀴즈(2번 탭 확정·TTS·해설·진도저장)
    └── widgets/
        ├── stroke_tracing_canvas.dart   # 따라쓰기 캔버스 + 획순 애니메이션 코어
        └── speaking_practice_panel.dart # 듣기·녹음·내 발음 비교·STT 공용 패널
```

---

## 4. JSON 데이터 스키마 및 획 좌표 작성 규칙

### 4-1. `manifest.json` 등록 규칙
새 JSON 파일을 `assets/second_language/`에 추가한 뒤 `manifest.json`의 해당 배열(`kanaFiles`, `kanjiFiles`, `jlptFiles`)에 경로만 추가하면 허브와 4기능 화면·자동 퀴즈가 즉시 반영됩니다. (`pubspec.yaml`에는 이미 `- assets/second_language/` 폴더 전체가 등록되어 있습니다.)

### 4-2. 획 좌표(`strokes`) 작성 규칙
- **정규화 좌표계**: `[x, y]` 모두 `0.0` ~ `1.0` 범위의 소수 (예: `[0.24, 0.27]`).
- `(0.0, 0.0)` = 캔버스 좌상단, `(1.0, 1.0)` = 캔버스 우하단. 여백을 고려해 실제 글자는 `0.14 ~ 0.86` 영역 안에 배치합니다.
- 각 획은 **최소 2개 이상의 점**을 순서대로 넣습니다(직선은 2점, 곡선은 4~9점 권장).
- `strokes` 배열의 길이가 곧 글자의 **정확한 총 획수**가 되며, `StrokeTracingCanvas`가 자동으로 번호 배지(`1, 2, 3...`), 끝점 화살표, 획순 애니메이션, 획수 완료 피드백을 렌더링합니다.
- `hint`는 초·중등 학생이 이해하기 쉬운 짧은 한국어 획 방향 안내로 작성합니다.

### 4-3. 가나(히라가나·가타카나) JSON 스키마
```json
{
  "units": [
    {
      "id": "hira_sa",
      "number": 3,
      "title": "히라가나 さ행 (さ · し · す · せ · そ)",
      "script": "hiragana",
      "summary": "자음 s 소리가 붙는 さ행 5글자를 연상 스토리와 단어 미니 보스전으로 익힙니다.",
      "isReady": true,
      "characters": [
        {
          "id": "hira_sa_1",
          "char": "さ",
          "script": "hiragana",
          "rowId": "hira_sa",
          "romaji": "sa",
          "koreanPronunciation": "사",
          "mnemonic": "호롱이 팁: 사과(さ)가 접시 위에 톡! 위 가로선 하나, 비스듬히 내려 아래 둥근 접시!",
          "strokes": [
            { "hint": "위 가로선", "points": [[0.24, 0.30], [0.74, 0.26]] }
          ],
          "examples": [
            { "word": "かさ", "reading": "かさ (카사)", "romaji": "kasa", "meaningKo": "우산 (か+さ 조합!)" },
            { "word": "あさ", "reading": "あさ (아사)", "romaji": "asa", "meaningKo": "아침 (あ+さ 조합!)" }
          ]
        }
      ]
    }
  ]
}
```

### 4-4. 한자 JSON 스키마
```json
{
  "units": [
    {
      "id": "kanji_basic_02",
      "number": 2,
      "title": "기초 한자 2 — 자연과 숫자 (金 · 土 · 山 · 川 · 田)",
      "summary": "요일과 자연을 나타내는 기초 한자 5자를 비교 학습합니다.",
      "isReady": true,
      "entries": [
        {
          "id": "kanji_kin",
          "char": "金",
          "koreanHunEum": "쇠 금 / 성 김",
          "radical": "金",
          "radicalMeaning": "쇠 금 (제부수)",
          "onyomi": ["キン", "コン"],
          "kunyomi": ["かね", "かな"],
          "jlptLevel": "N5",
          "comparisonNote": "한국 '금'은 일본 음독 'キン'으로 대응하며, 돈(おかね)은 훈독 'かね'를 씁니다.",
          "strokes": [
            { "hint": "왼쪽 빗금", "points": [[0.50, 0.14], [0.20, 0.44]] }
          ],
          "koreanExamples": ["금요일(金曜日)", "황금(黃金)"],
          "japaneseExamples": [
            { "word": "金曜日", "reading": "きんようび (킨요-비)", "romaji": "kinyoubi", "meaningKo": "금요일" }
          ]
        }
      ]
    }
  ]
}
```

### 4-5. JLPT 영역별 · 통합 모의시험 JSON 스키마
```json
{
  "tracks": [
    {
      "id": "jlpt_n5_vocab",
      "level": "N5",
      "number": 1,
      "title": "JLPT N5 · 어휘·한자 집중",
      "summary": "N5 필수 한자 읽기와 기초 어휘 영역 집중 훈련",
      "isReady": true,
      "questions": [
        {
          "id": "n5_v1",
          "badge": "JLPT N5 · 어휘·한자",
          "prompt": "문제 본문",
          "subPrompt": "지시문",
          "ttsText": "일본어 음성 텍스트(청해·발음 확인용)",
          "choices": ["보기1", "보기2", "보기3", "보기4"],
          "correctIndex": 0,
          "explanation": "명확한 정답 및 오답 해설"
        }
      ]
    }
  ]
}
```

---

## 5. 단계별 도토(Codex) 작업 지시문 (복사해 바로 사용)

### Stage 1 — 입문 (단일 코스 직진): **재미있게 외우는 히라가나·가타카나 코스** + 기초 인사·숫자

> **★ 입문 코스 필수 재미 설계 4원칙 (Phase 1-A · 1-B 공통 적용)**  
> 1. **모양 연상 스토리(`mnemonic`) + 호롱이 한마디 팁**: 단순 암기 금지! 글자 모양에서 발음이 바로 떠오르는 재치 있는 연상 스토리와 호롱이 말투의 짧은 한마디 팁을 모든 글자에 넣습니다.  
> 2. **배운 행의 글자만으로 바로 실제 일본어 단어 읽기 미니 보스전**: 아직 안 배운 글자를 섞지 않고, **지금까지 배운 행의 글자만으로 조합되는 실제 단어**로 성취감을 줍니다! (예: あ행만 배워도 `あい(사랑)·いえ(집)·うえ(위)·あお(파랑)`, か행까지 합치면 `かお(얼굴)·あか(빨강)·いけ(연못)·こえ(목소리)·えき(역)`!)  
> 3. **헷갈리는 쌍둥이 글자 집중 미션**: 학생들이 가장 자주 헷갈리는 짝을 별도 미니 퀴즈·비교 팁으로 집중 공략합니다! (히라가나: `わ/れ/ね`, `ぬ/め`, `は/ほ`, `さ/き`, `る/ろ` / 가타카나: `シ/ツ`, `ソ/ン`, `ク/ケ/タ`, `ア/マ`, `ウ/ワ`)  
> 4. **듣기(TTS)·따라쓰기·말하기(녹음) 짧은 교차 리듬 학습**: 한 글자당 "원어민 듣기 → 획순 따라쓰기 → 내 발음 녹음 비교 → 배운 글자 단어 바로 읽기"로 1~2분 안에 리듬감 있게 끊어 가도록 분량과 요약을 맞춥니다.

#### Phase 1-A: 히라가나 재미있게 외우는 코스 완성 (さ행 ~ わ행 · ん + 쌍둥이 글자 미션 + 탁음·반탁음·요음)
> **도토 지시문:**  
> `docs/second_language/DOTO_SECOND_LANGUAGE_GUIDE.md`의 스키마와 **입문 코스 재미 설계 4원칙**을 따라 `assets/second_language/hiragana_rest.json`을 작성하고 `manifest.json`의 `kanaFiles`에 등록해 줘.
> - 대상: `hira_sa`(さ행), `hira_ta`(た행), `hira_na`(な행), `hira_ha`(は행), `hira_ma`(ま행), `hira_ya`(や행 3자), `hira_ra`(ら행), `hira_wa`(わ·を·ん 3자), `hira_dakuten`(대표 탁음·반탁음 10자), `hira_yoon`(대표 요음 6자).
> - **필수 재미 요소 반영**:
>   1. 모든 글자의 `mnemonic`에 **모양 연상 스토리 + 호롱이 한마디 팁** 작성.
>   2. 각 행의 `examples`에는 **해당 행까지 배운 글자만으로 조합되는 실제 일본어 단어**를 우선 배치(단원 마지막 미니 보스전 느낌의 누적 단어 읽기 퀴즈가 자동 생성되도록!).
>   3. **헷갈리는 쌍둥이 글자 집중 미션**(`わ/れ/ね`, `ぬ/め`, `は/ほ`, `さ/き`, `る/ろ`) 전용 비교 퀴즈 세트를 추가해 구별 포인트를 해설에 명확히 적어 줘.
>   4. 모든 글자에 정확한 획순 수, 0~1 정규화 획 좌표(`strokes`)를 빠짐없이 넣어 줘.
> - 완료 후 `flutter analyze` 및 `flutter test test/features/second_language/second_language_core_test.dart`를 실행해 0 issues / 전체 통과를 확인하고 커밋은 하지 마.

#### Phase 1-B: 가타카나 재미있게 외우는 코스 + 쌍둥이 글자(`シ/ツ`, `ソ/ン`) 미션 + 기초 인사·숫자
> **도토 지시문:**  
> `docs/second_language/DOTO_SECOND_LANGUAGE_GUIDE.md`의 스키마와 **입문 코스 재미 설계 4원칙**을 따라 `assets/second_language/katakana_rest.json`을 작성하고 `manifest.json`의 `kanaFiles`에 등록해 줘.
> - 대상: `kata_ka`(カ행) ~ `kata_wa`(ワ·ヲ·ン) 전체 + 외래어 장음(`ー`) 예시 포함.
> - **필수 재미 요소 반영**:
>   1. 모든 글자의 `mnemonic`에 직선·도형 모양 연상 스토리 + 호롱이 팁 작성.
>   2. 각 행의 `examples`에 지금까지 배운 가타카나만으로 읽히는 친숙한 외래어·메뉴·브랜드형 생활 단어(예: `カメラ`, `ケーキ`, `コーヒー`, `トマト`) 배치.
>   3. 가타카나 최대 고비인 **쌍둥이 글자 집중 미션(`シ/ツ`, `ソ/ン`, `ク/ケ/タ`, `ウ/ワ`)** 비교 팁과 전용 퀴즈를 포함해 점의 방향(위→아래 vs 왼쪽→오른쪽)을 확실히 구분하게 구성.
>   4. 함께 `VocabConversationUnit` 데이터(또는 `vocab_intro.json` 로더 확장)에 **기초 인사·자기소개·숫자(1~100)·요일** 표현을 추가해 듣기·말하기 리듬 학습으로 연결해 줘.
> - 완료 후 `flutter analyze` 및 `flutter test test/features/second_language/`로 검증하고 커밋은 하지 마.

- [ ] Phase 1-A: `hiragana_rest.json` (연상 스토리 + 누적 단어 미니 보스전 + 쌍둥이 글자 미션) 완성 및 검증
- [ ] Phase 1-B: `katakana_rest.json` (외래어 미니 보스전 + `シ/ツ`·`ソ/ン` 미션) + 기초 인사·숫자 완성 및 검증

---

### Stage 2 — 기초: 중·고등 일본어 교과서 수준 (단일 코스 직진) + 기초 한자 병행

#### Phase 2-A: 2022 개정 중·고등 일본어Ⅰ·Ⅱ 핵심 문형 & 생활 회화
> **도토 지시문:**  
> 학교 내신·수행평가까지 커버되는 **2022 개정 중·고등 일본어Ⅰ·Ⅱ** 단일 직진 코스를 `assets/second_language/school_japanese_units.json`으로 설계·작성해 줘.
> - 필수 단원 순서:
>   1. 명사문과 `です / じゃありません` · 지시어(`これ·それ·あれ`)
>   2. 핵심 조사(`は·が·を·に·で·へ·と·の`)
>   3. `い`형용사 · `な`형용사 현재/부정/과거 활용
>   4. 동사 1·2·3그룹 구분과 `ます`형
>   5. 동사 `て`형 활용(`〜てください`, `〜ています`, `〜てもいいです`)
>   6. 비교·희망·권유(`〜たい`, `〜ましょう`, `より / のほうが`) 및 학교·여행 생활 회화
> - 각 단원마다 핵심 표현 듣기·말하기 연습(TTS + 녹음 비교) + 내신형 4지선다 퀴즈(`ReadingQuizItem`) 최소 8문항 이상을 연결하고 `flutter analyze`·`flutter test`로 검증해 줘(커밋 금지).

#### Phase 2-B: 교육/상용 기초 한자 80~160자 병행 확장
> **도토 지시문:**  
> `assets/second_language/kanji_pilot.json`(1단원 日·月·火·水·木)에 이어 `kanji_basic_part1.json` ~ `kanji_basic_part3.json`을 작성하고 `manifest.json`의 `kanjiFiles`에 등록해 줘.
> - 1차 목표: 기초 한자 80자(단원당 5자, 총 16단원: 요일·숫자·방향·사람·자연·학교·시간·기초 동사).
> - 2차 목표: 중·고등 일본어Ⅱ·JLPT N4 연계 한자 80자 추가(누적 160자).
> - 모든 한자에 한국 훈음(`koreanHunEum`), 부수(`radical`), 일본 음독(`onyomi`)·훈독(`kunyomi`), 한일 자형/용법 비교 메모(`comparisonNote`), 한국어/일본어 예시, 정확한 획순 좌표를 빠짐없이 넣어 줘.
> - 완료 후 `flutter analyze` 및 `flutter test test/features/second_language/` 통과 확인(커밋 금지).

- [ ] Phase 2-A: 중·고등 일본어Ⅰ·Ⅱ 핵심 문형·생활 회화 6단원+ 완성
- [ ] Phase 2-B: 기초 한자 80자 → 160자 확장 및 검증

---

### Stage 3 — 실전: JLPT 대비 (영역 분리 + 급수별 통합 모의시험)

#### Phase 3-A: JLPT N5 → N4 → N3 영역별 집중 훈련 (어휘·한자 / 문법 / 독해 / 청해)
> **도토 지시문:**  
> `assets/second_language/jlpt_n5_sample.json` 구조를 확장해 급수별로 **4개 영역(어휘·한자 / 문법 / 독해 / 청해)**을 분리한 문제 은행 JSON(`jlpt_n5_areas.json`, `jlpt_n4_areas.json`, `jlpt_n3_areas.json`)을 작성하고 `manifest.json`의 `jlptFiles`에 등록해 줘.
> - 영역별 구성:
>   - `어휘·한자`: 한자 읽기, 표기, 문맥 어휘
>   - `문법`: 조사·활용·문형 빈칸 및 문장 배열
>   - `독해`: 짧은 안내문·일기·대화문 지문 이해
>   - `청해`: `ttsText`에 대화/발화 일본어 원문을 넣어 TTS(1.0x/0.65x)로 듣고 푸는 듣기 문항
> - 급수별 각 영역 최소 10문항 이상(급수당 40문항+)으로 구성하고 명확한 한국어 해설을 포함해 줘.

#### Phase 3-B: 급수별(N5 → N4 → N3 → N2 → N1) 통합 모의시험
> **도토 지시문:**  
> 각 급수의 4개 영역을 실제 시험 비율로 섞은 **통합 모의시험 트랙**(`jlpt_n5_mock.json` ~ `jlpt_n1_mock.json`)을 추가하고 `manifest.json`에 등록해 줘.
> - 완료 후 `flutter analyze` 및 `flutter test test/features/second_language/ test/floor5_hub_test.dart` 통과 확인(커밋 금지).

- [ ] Phase 3-A: JLPT N5·N4·N3 4개 영역 분리 훈련 완성
- [ ] Phase 3-B: N5→N1 급수별 통합 모의시험 확장 및 검증

---

## 6. 도토 작업 후 필수 검증 명령어 (PowerShell)

```powershell
cd C:\Users\janghwi\StudioProjects\morpheusmath
flutter analyze
flutter test test/features/second_language/second_language_core_test.dart test/floor5_hub_test.dart test/floor5_tech_home_gate_test.dart
```
