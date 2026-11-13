# 영어 지문분석 로그인 강제 (2026-11-10, Asia/Seoul)

로그인하지 않은 채 지문분석을 누르면 조용히 실패하지 않고, 안내창을 띄운 뒤 기존 매점 로그인 흐름으로 보내도록 했다. 우편·함수 파일은 건드리지 않았다. 커밋·빌드·배포는 하지 않았다.

## 바꾼 파일
- 신규: `lib/core/services/passage_analysis_login_gate.dart`
- 수정(백업 `.bak_20261110x`): `english_passage_production_screen.dart`, `english_passage_analysis_screen.dart`, `english_passage_memorization_screen.dart`
- 테스트: `test/passage_analysis_login_gate_test.dart`

## 동작
- 로그인 여부는 기존 `isServerAiAvailable()`(Firebase 준비 + `FirebaseAuth.instance.currentUser != null`)로 확인한다.
- 로그인이 아니면 분석을 시작하지 않고, '지문분석은 로그인 후 사용할 수 있어요' 안내창(취소 / 로그인하기)을 띄운다.
- 로그인하기는 로비 게스트 안내와 같이 기존 매점 화면(`AppRoutes.shop`)으로 이동한다. 새 로그인 화면은 만들지 않았다. 로그인 후 다시 지문분석 버튼을 누르면 된다. 자동으로 분석을 이어 가지 않는다.
- 적용 위치: 제작 화면 지문분석 버튼(새 분석·기존 DB에서 학습/보충을 고른 경우, 별 차감 전), 암기 화면의 AI 부족분 보충, 분석 화면의 백그라운드/전경 파이프라인·AI 보충·문장 분석·정리요약·어휘 재분석. 캐시만 보는 학습 열기는 로그인 없이 그대로 둔다.
- AI 호출이 로그인 부재로 실패하면 일반 '분석 실패'로 숨기지 않고 같은 안내창을 띄운다. 로그에는 `[지문분석] 로그인이 필요해요`가 남는다.

## 테스트·분석
- `flutter test test/passage_analysis_login_gate_test.dart`: 4개 전부 통과 (미로그인→안내창·취소 시 시작 안 함, 로그인하기→매점 이동, 로그인됨→안내 없이 true).
- `flutter analyze`(바꾼 dart 4개): 오류·경고 0. 기존 화면 코드의 info 41개.

## 고치지 않은 같은 AI 호출 진입점 (목록만)
- 영어 제작 화면: 제목·문법·내용일치·어휘 변형·작문 카드 등 문제 유형 AI 생성, 지문 번역, AI 지문 추출/문장 붙이기
- `english_ai_question_screen.dart`: 문제 화면의 `generateCloudText`
- `english_data_production_screen.dart`, `passage_ai_extract_capture.dart`, `passage_append_source_dialog.dart`: AI 지문 추출
- 국어: `korean_passage_analysis_screen.dart`, `korean_passage_production_screen.dart`, `korean_data_production_screen.dart` (분석 방식 선택·AI 호출)
- 수학 오답: `ai_wrong_note_studio_screen.dart`

## 완성된 지문에서 바로 진입 / 재분석 (t1540u, 2026-11-10 20:14, Asia/Seoul)

이미 분석이 끝난 영어 지문에서도 분석 팝업이 다시 뜨던 문제를 고쳤다. 완성된 지문은 '바로 진입'과 '재분석'을 고르게 하고, 바로 진입은 저장된 결과만으로 학습 화면에 들어가게 했다. 우편·함수 파일은 건드리지 않았다. 커밋·빌드·배포는 하지 않았다.

### 팝업이 뜨던 원인
- 제작 화면은 완성 여부가 아니라 `_hasAnalysisDb`(`AiProblemBankUtils.hasBankData('analysis')`: 정리요약 또는 문장 분석이 하나라도 있으면 true)만 보고, 학습/암기 선택창을 띄운 뒤 학습을 고르면 로그인 게이트·분석 방식 선택·`supplementInBackground: true`로 들어갔다. 완성된 지문도 같은 경로였다.
- t1539u에서 넣은 로그인 게이트가 `_runIncrementalAiPipeline` 맨 앞, `hasGaps` 확인보다 앞에 있어, 캐시만 여는 진입이거나 부족한 항목이 없어도 파이프라인이 시작되면 '지문분석은 로그인 후 사용할 수 있어요' 안내가 뜰 수 있었다.
- 그래서 분석이 끝난 지문에서도 분석 관련 팝업이 다시 보였다.

### 완성 판정 기준
- `_hasAnalysisDb` / `hasBankData`가 아니다. `AnalysisDataUtils.isPassageAnalysisComplete`이며, 내부는 `!AnalysisDataUtils.buildSupplementPlan(...).hasGaps`이다. 문장 목록이 비어 있으면 미완성이다.
- 모든 문장에 분석이 있어야 하고, 직독직해는 AI 품질(실제 구/절 2개 이상, 자리 표시·통문장이 아님)이어야 하며, 어휘 또는 문법 중 하나 이상이 비어 있지 않아야 한다.
- 정리요약은 `passageSummary.overallSummary`가 공백이 아니어야 한다.
- 일부만 있으면 `hasGaps`가 true여서, 지금처럼 학습/암기 목적지 창과 부족분 보충 흐름을 탄다(이 경로는 별을 차감하지 않는다).

### 동작
- 완성된 지문에서 지문분석 버튼을 누르면 선택창(제목: '분석이 되어 있어요')이 뜬다. 기본 선택은 '바로 진입'과 '재분석'이며, 취소도 있다. 기존에 이 버튼으로 들어가던 암기 경로는 잃지 않도록 '암기'를 보조 버튼으로 남겨 두었다.
- 바로 진입: `_openPassageLearning()` 기본값(`useCachedOnly: true`). 로그인이 없어도 되고, 분석 팝업·진행바·별 차감·AI 호출이 없다. 분석 화면 `initState`는 캐시만 읽고 파이프라인을 시작하지 않으며, `_runIncrementalAiPipeline`도 `useCachedOnly`이면 로그인 게이트보다 앞에서 바로 끝난다.
- 재분석: 지금의 유료 분석 흐름(로그인 확인, 별 차감 안내, 분석 방식 선택)을 탄 뒤 `forceRegenerate: true`로 들어간다. 캐시를 건너뛰지 않으면 완성 계획이라 별만 차감되고 파이프라인이 바로 끝날 수 있다.
- 미완성인데 분석 DB가 일부 있으면 기존 학습/암기 창. 학습은 로그인·방식 선택 후 부족분 보충, 별은 없다. 분석이 전혀 없으면 기존 유료 새 분석.

### 바꾼 파일
- 신규: `lib/core/services/passage_analysis_complete_entry.dart`, `test/passage_analysis_complete_entry_test.dart`
- 수정(백업 `.bak_20261110y`): `lib/features/english/domain/analysis_data_utils.dart`, `lib/features/english/presentation/english_passage_production_screen.dart`, `lib/features/english/presentation/english_passage_analysis_screen.dart`

### 테스트·분석
- `flutter test test/passage_analysis_complete_entry_test.dart test/passage_analysis_login_gate_test.dart`: 11개 전부 통과. 완성 판정(문장·요약 충족 / 문장 누락 / 요약 공백 / 어휘·문법 둘 다 없음), 바로 진입은 캐시만·재분석은 유료 흐름, 선택창에서 바로 진입·재분석 선택, 기존 로그인 게이트 4개.
- `flutter analyze`(바꾼 dart 4개: 위 수정 파일과 `passage_analysis_complete_entry.dart`): 오류·경고 0. 기존 화면 코드의 info 41개(종료 코드 1).

