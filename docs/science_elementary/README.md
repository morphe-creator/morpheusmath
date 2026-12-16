# 초등 과학 새 학습소 (초1 기초 과학 → 초2~초6 확장)

## 구조
- 모델: `lib/features/science/elementary/domain/elem_science_models.dart`
  - `ElemScienceCourse`(학년) → `ElemScienceUnit`(단원) → `ElemScienceStep`(개념 탐색) · `ElemScienceMiniGame`(미니게임) · `ElemScienceTree`(연습) → `ElemScienceProblem`(문항)
- 레지스트리: `data/elem_science_courses.dart` — 초2~초6은 `units`를 채우고 `open: true`로 바꾸면 학년 탭에 열린다.
- 세션 규칙: `domain/elem_science_session.dart` — 세션 중복 0건, O/X 정답 40~60%, OXOX 번갈아 패턴·같은 답 3연속 금지, 객관식 보기 매번 섞기.
- 진도: SharedPreferences `elem_science_progress_v1`(JSON, 단계별 최고 별). 기존 과학 진도와 분리.
- 읽어주기: `presentation/elem_science_speech.dart` — 학습소 공용 설정(`elem_course_v1:read_aloud`, 호롱이·해설 목소리 크기)을 따른다. 첫 방문 때 한 번만 읽어주기를 켠다(`elem_science_progress_v1:read_aloud_seeded`).
- 진입: 과학학습소 지도(`science_training_screen.dart`) 왼쪽 아래 「🌱 초1 기초 과학」 버튼 → `openElemScienceHub` (라우터 변경 없음).

## 새 학년 추가 순서
1. `data/elem_science_gN_units_*.dart`에 단원을 `sciOx` / `sciPick`(첫 보기가 정답) / `sciSort`로 적는다.
2. 미니게임은 `ElemSciGameKind`의 6종 보드를 재사용하거나 새 보드를 `elemSciBoardFor`에 더한다.
3. `ElemScienceCourses.all`의 해당 학년을 채운다.
4. `test/elem_science_g1_test.dart`의 데이터 검사를 학년별로 복제한다.

## 콘텐츠 규칙
- 안내는 호롱이만(은설·흑설 말풍선 금지), 과학실 아트에 고양이 귀 금지.
- 일상 장면 먼저 → 원리 나중. 한 화면 2~3줄 해요체.
- 문제 그림에는 글자·정답 표시 금지. 설명 표시(`mark`)는 채점 뒤에만.
