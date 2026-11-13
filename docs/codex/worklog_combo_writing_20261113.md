# 작업 기록 — 영어 복합작문 1단계 (2026-11-13)

설계: `docs/codex/reading_writing_plan_20261113.md` (W1~W11, R1~R9 추천안 승인)

## 만든 것
- 엔진 `lib/features/english_combo_writing/`
  - `domain/combo_writing_models.dart` — 단계·문항·덩어리(슬롯)·카드 세 묶음·채점·슬롯 피드백·별 규칙
  - `domain/combo_writing_appeal.dart` — 이의 제기 프롬프트·응답 해석(판정 세 가지)
  - `data/combo_writing_bank.dart` — 자동 생성 은행(직접 고치지 않음)
  - `data/combo_writing_session.dart` — 한 판 6문항 뽑기(처음 보는 문항 먼저)
  - `data/combo_writing_store.dart` — `english_combo_writing_v1`(최고 별·본 문항·슬롯 통계), `english_combo_writing_candidates_v1`(AI 인정 답 후보)
  - `data/combo_writing_access.dart` — 입장료(W5)·선수 잠금(W6)
  - `presentation/combo_writing_map_screen.dart` — 단계 목록(학습지 테마)
  - `presentation/combo_writing_play_screen.dart` — 한 판(학습지 테마, 말풍선 없음)
  - `presentation/combo_writing_appeal_runner.dart` — 노랑별 1 → AI 판정 → 인정·실패 시 환급
- 원고 `docs/english_combo_writing/`
  - `combo_writing_a.json` — 원본(문항·정답·인정·힌트·슬롯 목표·함정·해설)
  - `복합작문_A띠_원고.docx` — 같은 내용 Word
  - 생성기 `tool/build_combo_writing.py` (python-docx): JSON → Dart 은행 + Word
- 테스트 `test/english_combo_writing_test.dart`, `test/english_combo_writing_screen_test.dart`

## 고친 기존 파일 (백업 `.bak_20261113combo`)
- `lib/core/router/app_router.dart` — `AppRoutes.englishComboWriting`, 경로 추가
- `lib/features/main/presentation/classroom_hub_screen.dart` — 영어 교실 칠판에 「복합작문」 버튼(문법학습소 다음)
- `lib/features/social/data/progress_ownership.dart` — 계정 묶음에 두 저장 키 등록

`storage_keys.dart`, `korean_vocabulary_tree_screen.dart`, 미분 파일, ColorBurst는 건드리지 않았다.
저장 키는 `ComboWritingStore` 안 상수로 두었다(storage_keys 동시 작업 충돌 회피).

## 규칙 반영
- W1 본관 독립 칸, W2 ①내용어 ②문법 형태(슬롯 목표 단어 + 인정 답의 다른 단어) ③함정
- W3 A띠 카드만, W4 처음 보는 문항만 문법 이름 힌트(다시 볼 때는 가리고 「힌트 보기」)
- W5 1·2단계 무료, 3단계부터 하늘별 3(`LessonStarPolicy.entryCost`, 3별이면 재입장 무료, 선생님 도구가 연 단계 무료)
- W6 선수 연습(-P) 별 1개 이상. 본관 별 기록 + 예전 문법 점수 기록 둘 다 본다. 선생님 도구·관리자는 잠금 통과
- W7 6/6=3별, 5/6=1별·통과(`LessonStarPolicy.starsFromAccuracy`)
- W8 이용권 없음
- W11 이의 제기: 기존 AI 경로(`generateCloudText` → 서버 `aiComplete`)와 `WalletStarGate.trySpend`(노랑 1, 확인 창) 그대로. 서버·Firebase 변경 없음.
  인정 → 정답·별 그대로, 노랑 1 환급, 후보 저장(이 기기에서는 다음부터 AI 없이 정답). 응답 실패·해석 실패도 환급.

## 문항
- E-CW-A-01 시제 + 조동사 10문항 (선수 E-GR-B-11-P 「19 시제 종합」, E-GR-B-15-P 「31 조동사1」)
- E-CW-A-02 조동사 + to부정사(목적) 9문항 (선수 E-GR-B-15-P, E-GR-B-21-P 「38 to부정사1」)
