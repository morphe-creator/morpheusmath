# 영문법학습소 · 호롱이 설명 구조 (2026-12-17)

장휘님 방향(t3823u): 「왜 이 문법이 필요한지」를 쉽게 설명 · 공용 템플릿 · 왼쪽 기억할 개념 / 오른쪽 호롱이 설명 · 영작 전 개념 O/X + 객관식.

## 한 단원 흐름
1. 인트로 — 호롱이가 「왜 이 문법이 필요할까?」를 생활 장면으로 묻는다 (공용 intro 형식).
2. 장면(2~4개) — 왼쪽 「기억할 개념」 보드(공식 · 예문(핵심 강조 + 뜻) · 비교표 · 포인트 · 한 줄 정리), 오른쪽 호롱이 대화(중간 물음 포함). 보드 칸은 대사 순서(at)에 맞춰 하나씩 나타난다.
3. [별도 화면] 개념 O/X — 공용 O/X 화면(두 번 터치 확정 · 해설 탭 · 글자 크기).
4. [별도 화면] 개념 객관식 — 공용 실전 화면.
5. 기존 영작 연습(compose/complete) 노드로 이동 — 진도 · 별 · 숙제 처리는 기존과 같다.

## 파일
- 데이터 형식: lib/features/english_grammar/domain/grammar_lesson_spec.dart (검사 함수 grammarLessonIssues 포함)
- 단원 데이터: lib/features/english_grammar/data/lessons/lesson_*.dart
- 등록: lib/features/english_grammar/data/lessons/grammar_lesson_registry.dart (여기 있는 단원만 새 흐름, 나머지는 기존 개념 화면)
- 어댑터: presentation/grammar_lesson_plan.dart (ElemLessonPlan · AssessmentItem 으로 변환)
- 왼쪽 보드: presentation/grammar_concept_board.dart (공용 페이지 레지스트리에 eg.conceptBoard 등록)
- 화면: presentation/grammar_concept_lesson_screen.dart (라우터 theory 경로에서 등록 단원만 이 화면으로)
- 테스트: test/grammar_hollong_lesson_test.dart

## 파일럿 이관 단원
- E-GR-B-00-T 00 문법이란
- E-GR-B-01-T 01 문장의 핵심
- E-GR-B-ART-T 03 관사1
- E-GR-B-02-T 08 1형식

## 다음 단원 이관 방법
1. lesson_<id>.dart 하나를 만든다(기존 원고의 핵심을 살리되, 첫 장면은 「왜 필요한가」 생활 장면).
2. 장면마다 board(at 0 칸 하나 이상) + beats. 물음은 choices/answer/reactions.
3. oxQuiz 4개 이상(O·X 섞기), choiceQuiz 3개 이상(보기 3~5개).
4. registry 목록에 한 줄 추가 → flutter test test/grammar_hollong_lesson_test.dart.
5. Cycle 2 단원은 Cycle 1 기초를 다시 강의하지 않는다.
