# 역사학습소 세계사 교실 (2026-11-11, Asia/Seoul)

사용자 요청: 역사학습소에서 중등 세계사를 바로 열지 않고, 따로 배치한 교실로 들어가게 한다. 이후 고등 세계사를 같은 교실에 연결해 확장할 수 있게 한다. 커밋·삭제 없음. 백업 접미사 `.bak_20261111hi`.

## 이전 구조

- 2층 로비 → `/classroom/history` 역사학습실(`ClassroomHubScreen.history`)
  - 칠판 칸: 역사학습소 → `/history-training`
  - 칠판 칸: 한국사 연표 → `/history-training/timeline`
- 역사학습소(`HistoryTrainingScreen`)는 중등한국사 / 고등한국사 트리 맵이다.
  - 같은 줄의 칩 「중등 세계사」(좁은 화면은 「세계사」, 키 `history-world-chip`)가 `/history-training/world`로 바로 이동했다.
- `/history-training/world`는 통합사회 맵 화면을 `world: true`로 재사용한 중등 세계사(HST3-, 7대단원 55단원) 학습 지도다. 진도·이용권·개념정리 PDF는 기존 그대로다.
- 동아시아사 과정은 코드에 없다. 한국사는 학습소 맵의 두 트리로 이미 들어가 있으며, 이번엔 옮기지 않았다.

## 새 구조

역사학습소 칩 「세계사 교실」 → 세계사 교실 화면 → (중등 세계사 칸) 기존 학습 지도. 고등 세계사는 「준비 중」으로 비활성.

### 경로

- 새 경로: `AppRoutes.historyWorldClassroom` = `/history-training/world-class`
- 기존 경로 `/history-training/world` 및 하위 `quiz`/`notes`는 그대로 유지한다. 딥링크·숙제·진도는 교실을 거치지 않고도 지도를 연다.
- 지도에서 뒤로 가기가 스택에 없으면 예전처럼 학습소가 아니라 세계사 교실(`historyWorldClassroom`)로 보낸다. 툴팁도 「세계사 교실」이다.

### 파일

- 추가
  - `lib/features/history/data/history_world_classroom.dart` — 과정 목록(`historyWorldClassroomCourses`). 고등 본편이 생기면 항목에 `route`만 넣거나 줄을 추가하면 된다.
  - `lib/features/history/presentation/history_world_classroom_screen.dart` — 목록을 그대로 그리는 교실 화면. 역사학습소와 같은 갈색 톤, 기존 `ScienceMapHeader`/`LabChrome` 재사용.
  - `test/history_world_classroom_test.dart` — 목록 규칙, 학습소→교실→중등 지도 이동, 고등 칸 비활성, 기존 세계사 경로 유지.
- 수정 (백업 `.bak_20261111hi`)
  - `lib/features/history/presentation/history_training_screen.dart` — 칩을 「세계사 교실」로 바꾸고 `historyWorldClassroom`으로 보낸다. 키는 `history-world-classroom-chip`.
  - `lib/core/router/app_router.dart` — 상수와 `world-class` 하위 경로 추가. `world` 경로는 그대로 둔다.
  - `lib/features/social/presentation/social_integrated_training_screen.dart` — 세계사 지도의 기본 복귀 경로·뒤로 툴팁을 세계사 교실로 변경.

중등 세계사 본문·문제·진도 데이터는 옮기기만 했고 삭제하거나 바꾸지 않았다. 2층 역사학습실 칠판(한국사 연표 포함)과 중등/고등한국사 트리는 그대로다.

## 검사 (Asia/Seoul)

- `flutter analyze` 변경 파일 6개: **No issues found.**
- `flutter test`
  - `test/history_world_classroom_test.dart`: **+4 All tests passed.**
  - `test/history_world_catalog_test.dart`, `test/history_tree_layout_test.dart`, `test/history_practice_star_sync_test.dart`: 통과 (이전 실행에서 교실 테스트 한 건만 고친 뒤, 관련 테스트는 이미 통과).

## 남은 점 · 모호한 점

- **한국사**: 중등한국사·고등한국사는 이미 역사학습소 맵의 트리 전환으로 들어가 있다. 세계사처럼 별도 교실로 빼지는 않았다.
- **동아시아사**: 앱에 과정·화면이 없다. 만들지 않았다.
- **고등 세계사**: 지금은 목록의 비활성 칸뿐이다. 본편이 생기면 `historyWorldClassroomCourses`의 고등 항목에 경로를 넣고, 필요하면 `/history-training/world-high` 같은 하위 경로를 추가하면 된다.
- 중등 세계사 지도 헤더 제목은 기존처럼 「역사학습소」다. 단위 테스트가 이 문자열을 기대하며, 이번엔 바꾸지 않았다.