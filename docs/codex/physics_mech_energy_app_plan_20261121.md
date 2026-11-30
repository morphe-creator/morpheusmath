# 역학과 에너지 앱 반영 검토안 (2026-11-21, Asia/Seoul)

사용자 요청(t2072u): 과학학습소 안에서 **물리 옆에 「역학과 에너지」** 갈래를 두고(물리Ⅱ에 가까운 수준),
화면은 **왼쪽 요점 · 오른쪽 학생–선생님 문답**. 요점은 새로 쓰고, 소단원 1·2를 먼저 입력한다.

## 1. 기존 과학학습소 구조 (읽은 결과)

| 층 | 파일 | 하는 일 |
| --- | --- | --- |
| 갈래 칩 | `lib\features\science\data\physics_domains.dart` (`PhysicsDomain`) | 물리·화학·생명·지구과학·기타. 칩은 `PhysicsDomain.values` 순서로 그려진다. 갈래마다 `zoneIds`. |
| 지도(숲) | `lib\features\science\data\physics_forest.dart` (`PhysicsForest.zones` / `learningZones`) | 존(`ScienceMapZone`)과 레벨(`ScienceLevel`, id·kind·unitIndex). 순서 = 배열 순서. 해금 = 앞 레벨 기록(`ScienceScoreRepository.bestFor(levelId)`). |
| 지도 화면 | `lib\features\science\presentation\science_training_screen.dart` | 노드를 누르면 `AppRoutes.scienceTopic?levelId=…`로 이동. 별로 바로 열기(만능별). |
| 토픽 화면 | `lib\features\science\presentation\science_topic_screen.dart` | 개념(`ScienceConceptBook`, 칠판 톤 `ScienceDualPage` = 왼쪽 요점 · 오른쪽 이야기) / 연습(`SciencePracticeBook`). 하늘별 1개 선소모, 정답률 90% 이상 환급, `recordSchoolLesson` + `savePracticeBest`/`saveTheoryBest`. |
| 데이터 | Dart 상수(`physics_topic_pages.dart` 등) + 중1·고1 JSON 자산(`assets/science/*/data`, 비동기 로드) | |
| 수식 | 과학 기존 화면은 평문. 수학 문답은 `TheoryChatView` + `BoxAwareMathText`(분수 `/`, 지수 `^`, 근호 √만, 아래첨자 없음). | |

기존 「왼쪽 요점 · 오른쪽 이야기」(`ScienceDualPage`) 구조가 이미 있어서, 새 화면도 같은 좌우 배치를 따른다.
다만 칠판(어두운) 톤·평문이라, 지침서 결정대로 **종이 노트 톤의 새 화면**을 두고 오른쪽을 말풍선 문답으로 바꾼다.

## 2. 결정한 입력 방식

| 지침서의 열린 결정 | 택한 것 | 이유 |
| --- | --- | --- |
| ① 옛 힘역학 존 유지 | **유지**(숨기지·지우지 않음). 새 존 `mech-energy`만 추가 | 사용자 결정. 기존 `P-ME-*` 진도 보존 |
| ② `P-EY-00` 자리 | **만들지 않음** | 지침서 §10-2 |
| ③ 공식(전역) 지도 번호 | **매기지 않음**. 존 안 순서만 1A-T, 1A-P, 1B-T … | 카드 `do_not_update_official_map_yet` 유지 |
| ④ `unitIndex` | **21** (`MechEnergyCatalog.unitIndex`) | 기존 버킷과 겹치지 않음. 21에 의존하는 코드 없음 |
| ⑤ 화면 | **새 화면 `EyTopicScreen`** (같은 라우트 `scienceTopic`에서 `P-EY-`이면 분기) | 종이 톤·수식 조판·좌우 문답. 별·기록 규칙은 기존과 같게 연결 |
| ⑥ 줄노트 | **그리지 않음**. 단색 종이 + 카드 + 테두리 | 지침서 §10-6. 전용 배경은 시안 선택 대기 |
| (사용자) 갈래 위치 | **`PhysicsDomain.mechEnergy`를 물리 바로 다음**에 추가, `zoneIds = ['mech-energy']` | 칩 줄에서 「물리」 옆에 「역학과 에너지」가 보인다. 물리 갈래의 기존 존은 그대로 |

### 데이터 형식
- **Dart 상수(자동 생성)**: `lib\features\science\data\mech_energy\ey_unit_01a.dart` …
  - 원본은 박스 `/workspace/phys_mech_energy/unitXX`(최종 Word를 만든 빌드: 문답 미리보기, `questions_XX.py`, `resource_map`).
  - 생성기: 박스 `/workspace/mech_app/gen/gen.py`, 요점 글: `/workspace/mech_app/gen/points.py`.
  - JSON 자산 대신 Dart를 고른 이유: 동기 로드(연습·해금·테스트가 단순), analyze로 형식 검사, 기존 고급 과학 데이터와 같은 방식.
- 수식은 LaTeX를 앱 표기(`^{}`, `_{}`, `\frac{}{}`, `\sqrt{}`, `\vec{}`)로 바꿔 넣고 `EyMathText`로 조판한다
  (`BoxAwareMathText`는 `F_{장력}`, `v_{0x}` 같은 아래첨자를 그리지 못함).
- 그림: `docs\codex\physics_mech_energy\<단원>\figures\*.png` → `assets\science\img\P-EY-<단원>\`. 본문에는 그리지 않고 [도형 보기] 팝업만.

### 화면 구성 (가로 2400×1080, 논리 914×411)
- 개념(-T): 위 머리줄(뒤로 · 「개념 · 단원명」 · n/7쪽), 가운데 **왼쪽 요점(42%) | 오른쪽 문답(58%)**, 아래 **버튼 한 줄**(이전 · 쪽 번호 · 다음 / 마지막 쪽은 「개념 문제 8개 풀기」).
  - 요점 상자: **핵심**(빨강 C62828/FDECEA) · **왜 그럴까?**(초록 2E7D32/EEF7EE) · **기억할 것**(노랑 E0B000/FFF8E1, Word KEY 원문).
  - 문답: 학생 왼쪽 · 선생님 오른쪽 말풍선(TheoryChatView와 같은 색). FIG 자리는 [도형 보기] 버튼.
  - 「빠른 계산을 위한 공식 정리」(Word WHY)는 문답 끝 접이식 상자.
  - 「전체 개념 총정리」: 왼쪽 「한눈에 보는 …」, 오른쪽 절별 기억할 것 5상자.
- 개념 문제: 문답과 분리, 마지막 쪽 뒤에 8문항(O/X·5지). 결과 → 개념 기록(`saveTheoryBest`).
- 연습(-P): 기본 10 + 유형 18~20. 왼쪽 문제·보기([도형 보기]) | 오른쪽 해설(정답·해설·고른 보기의 틀린 이유). 하늘별 1개, 90% 이상 환급, `savePracticeBest`. 숙제 훅 `MechEnergyCatalog.onPracticeCompleted`(지금 null).
- 버튼: 종이용 밝은 `ColorScheme`(primary seal, onPrimary 흰색)의 on 색만 사용. 상태별 대비는 테스트로 4.5:1 이상 확인.

### 진도 ID 규칙
- 토픽 `P-EY-01A`, 개념 `P-EY-01A-T`, 연습 `P-EY-01A-P`. 기록 키 = levelId. 심화 `-A`·실험 `-L` 없음.
- 모의 `P-EY-I-M1`·`P-EY-I-M2`(exam)는 Ⅰ의 본단원이 다 들어간 뒤 추가(이번에는 등록하지 않음, 빈 노드 금지).

## 3. 이번 입력 범위
- 「소단원 1·2」 = 성취기준 [12역학01-01] 01(1A 벡터와 힘의 합성, 1B 알짜힘과 운동 예측) + [12역학01-02] 02(2A 포물선 운동, 2B 포물선과 역학적 에너지).
- 4단원 × (요점·문답 7쪽 + 개념 8) + 연습(기본 10 + 유형 18/18/20/18).

## 4. 다음 단계 제안
1. 유형 카드의 `template`(숫자 바꾸기) 생성기 — 지금은 Word 대표 문항 그대로.
2. 3A~6 입력 → 통합 모의 M1·M2(보기 은행) 등록.
3. 전용 배경(시안 선택 후)·트리 배경.
