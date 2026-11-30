# 역학과 에너지 대단원 Ⅰ 앱 이식 지시서 — physics_mech_energy_sync_P1

- 작성일: 2026-11-20 (Asia/Seoul)
- 개정: 2026-11-20 저녁 (Asia/Seoul) — 사용자 결정(t2041u) 반영. 트리 병행, 선수 복습 생략, 별·숙제 훅, 전용 배경 시안 선택 대기.
- 개정: 2026-11-20 밤 (Asia/Seoul) — 사용자 지적(t2042u). 화면은 가로 모드 기본, 배경 에셋 2400×1080 기준.
- 대상: 프로젝트 `C:\Users\janghwi\StudioProjects\morpheusmath` (Flutter)
- 범위: 『역학과 에너지』 대단원 Ⅰ (시공간과 운동) — 학습 단위 1A·1B·2A·2B·3A·3B·4A·4B·5·6 와 통합 모의 `P-EY-I-M1`·`P-EY-I-M2`
- 이 문서는 **Codex가 앱에 이식할 때 따르는 지침서**이다. 지침서를 쓰는 단계에서는 앱 코드를 바꾸지 않았다.
- 보고서: 단계마다 `docs\codex\physics_mech_energy_sync_P1_report.md`에 누적한다(없으면 새로 만든다). 양식은 §9.

---

## 0. 작업 규칙 (먼저 읽을 것)

1. **Word가 기준(canonical)이다.** 우선순위: 바탕 화면 모페스쿨의 신판 Word 12개 > 이 문서와 `docs\codex\physics_mech_energy\` 자료 > 기존 앱 코드. 개념 문장·문항·정답·해설·그림 뜻이 원본이다. 기존 힘역학 콘텐츠와 비교하거나 가져오지 않는다.
2. **백업:** 고치는 모든 파일은 같은 폴더에 `파일명.bak_YYYYMMDDx`로 먼저 복사한다. `x`는 그날 *아직 안 쓴 다음 글자*다(`Get-ChildItem 파일명.bak_YYYYMMDD*`로 확인). 이미 있는 백업은 덮어쓰지 않는다. 백업 파일은 삭제·수정하지 않는다.
3. **`android\`의 `res`·`assets`, 프로젝트 `assets\` 아래에는 `.bak_*`를 두지 않는다.** 이 경로를 고치기 전에 프로젝트 루트(또는 `docs\_backup\`)의 `_backup\YYYYMMDDx\`로 복사한다.
4. **테스트:** `flutter test <파일 하나>`를 한 파일씩 돌린다. **`dart test`는 쓰지 않는다.** 폴더 통째로 돌리지 않는다. 코드를 바꾼 뒤에는 `flutter analyze`를 돌려 **에러 0**을 확인한다(경고가 늘면 보고한다).
5. **import는 실제로 있는 파일만.** 새 파일을 만든 *뒤에* import한다. `Test-Path`나 `Select-String`으로 존재를 확인한다. 검색은 `rg` 대신 PowerShell `Select-String`을 쓴다.
6. **하지 말 것:** 사용자가 요청하기 전에는 git 명령(commit·checkout·stash·reset 등), `flutter run`(스토어에 설치된 앱과 충돌), AAB·배포·파이어베이스 업로드, 파일 삭제, `ColorBurst`·`colorburstV2` 접근, `secrets\`·`key.properties` 열기. 파일은 UTF-8(BOM 없음)로 저장한다. 읽을 때는 `-Encoding UTF8`을 쓴다.
7. **기존 과학 레벨 ID는 바꾸지 않는다.** `P-ME-C1-*`, `P-ME-C2-*`, `P-ME-EN-*`, `P-ME-P1-*`, `P-ME-P2-*`, `P-FL-*` 등 이미 있는 ID와 진도·점수 키를 재사용하거나 덮어 쓰지 않는다. 새 단원은 접두어 `P-EY-`만 쓴다. 점수·숙제·대결 기록은 `levelId` 문자열이 키다.
8. **학생 화면 문자열에 내부 코드(`P-EY-01A`, `P-ME-…`)를 쓰지 않는다.** 다른 단원을 언급할 때는 번호나 「앞 단원」「다음 단원」이 아니라 **구체적 단원 이름**만 쓴다. 문제 문장에서 다른 단원을 가리키지 않는다.
9. 단계(P1~P5)마다 끝내고 결과를 보고서에 누적한다. 확신 없는 항목은 보고서의 ‘보류·시안 선택·향후 확장’에 적고 **임의로 정하지 말고** 보고한다. 이미 §10에 적힌 확정 결정은 바꾸지 않는다.
10. **날짜가 들어간 기존 파일은 삭제하지 않는다.** `*.bak_YYYYMMDDx` 같은 백업이 모두 해당한다.
11. 문자 집합을 섞지 않는다. `궤도`, `휘어진`, 로마 숫자 `Ⅰ`(U+2160)을 다른 글자로 바꿔 적지 않는다.

---

## 1. 목표와 범위

### 1-1. 목표

1. 신판 Word 12개(본단원 10 + Ⅰ 통합 모의 2)를 앱 **과학학습소 지도**, **개념 화면**, **문제 연습**, **통합 모의**에 반영한다.
2. 과학학습소에 『역학과 에너지』 **새 트리**를 추가한다(`tree_design.md`, ID는 `P-EY-`). 기존 힘역학 트리(`PhysicsForest`의 `P-ME-*` 존·레벨)는 그대로 두고 숨기거나 지우지 않는다. 두 트리는 병행한다. 기존 힘역학 문항·문장을 매핑하거나 재사용하지 않는다.
3. 유형마다 템플릿으로 숫자가 다른 문항을 만들고, 모의는 보기 은행으로 회차마다 다르게 출제한다.
4. 수식은 앱 공용 위젯으로 실제로 조판한다. 그림은 본문 흐름이 아니라 도면 탭·[도형 보기]로 연다.

**이번 범위에 넣지 않는 것**

- 선수 복습 `P-EY-00` — 지금 만들지 않는다. **빈 자리·잠긴 자리·더미 레벨을 두지 않는다.** 나중에 물리Ⅰ 트리를 채운 뒤 관련 개념을 연결해 추천하는 방식만 쓴다(§10 ‘향후 확장’).
- 대단원 Ⅱ·Ⅲ, `P-EY-ALL-M`.
- 기존 힘역학·물리1/물리2 역학 개편, ColorBurst, 스토어 빌드.

### 1-2. 레벨 ID · 제목 · 지도 순서

접두어 **`P-EY-`**. 개념은 `-T`, 연습은 `-P`. 모의는 접미사 없이 `P-EY-I-M1`·`P-EY-I-M2` (`ScienceNodeKind.exam`으로 등록할 것).

| 학습 순 | 토픽 ID | 개념 ID | 연습 ID | 단원명 | 책 | 성취기준 | 존 안 지도 순서 |
| --- | --- | --- | --- | --- | --- | --- | ---: |
| Ⅰ-1 | `P-EY-01A` | `P-EY-01A-T` | `P-EY-01A-P` | 벡터와 힘의 합성 | 01 앞 | [12역학01-01] | 1 |
| Ⅰ-2 | `P-EY-01B` | `P-EY-01B-T` | `P-EY-01B-P` | 알짜힘과 운동 예측 | 01 뒤 | [12역학01-01] | 2 |
| Ⅰ-3 | `P-EY-02A` | `P-EY-02A-T` | `P-EY-02A-P` | 포물선 운동 | 02 앞 | [12역학01-02] | 3 |
| Ⅰ-4 | `P-EY-02B` | `P-EY-02B-T` | `P-EY-02B-P` | 포물선과 역학적 에너지 | 02 뒤 | [12역학01-02] | 4 |
| Ⅰ-5 | `P-EY-03A` | `P-EY-03A-T` | `P-EY-03A-P` | 등속 원운동 | 03 앞 | [12역학01-03] | 5 |
| Ⅰ-6 | `P-EY-03B` | `P-EY-03B-T` | `P-EY-03B-P` | 진자의 운동 | 03 뒤 | [12역학01-03] | 6 |
| Ⅰ-7 | `P-EY-04A` | `P-EY-04A-T` | `P-EY-04A-P` | 케플러 법칙과 중력 | 04 앞 | [12역학01-04] | 7 |
| Ⅰ-8 | `P-EY-04B` | `P-EY-04B-T` | `P-EY-04B-P` | 인공위성과 원 궤도 | 04 뒤 | [12역학01-04] | 8 |
| Ⅰ-9 | `P-EY-05` | `P-EY-05-T` | `P-EY-05-P` | 탈출 속도와 발사체 | 05 | [12역학01-05] | 9 |
| Ⅰ-10 | `P-EY-06` | `P-EY-06-T` | `P-EY-06-P` | 등가 원리와 휘어진 시공간 | 06 | [12역학01-06] | 10 |
| Ⅰ-모의 | — | — | — | 시공간과 운동 통합 모의 1 | 01~06 | 01-01~01-06 | 11 (`P-EY-I-M1`) |
| Ⅰ-모의 | — | — | — | 시공간과 운동 통합 모의 2 | 01~06 | 01-01~01-06 | 12 (`P-EY-I-M2`) |

2026-11-20 기준으로 앱 `lib\`·`test\`·`docs\science`에서 **`P-EY-` ID는 아직 없다.** 이 ID를 다른 과목에 쓰지 않았는지 P1에서 한 번 더 검색한다.

**`P-EY-00`은 표에 넣지 않는다.** 레벨·존·잠긴 별·더미 노드로 등록하지 않는다.

**심화 `-A`:** `PhysicsForest._withAdvanced`는 연습 노드 뒤에 `심화 1`을 자동으로 붙인다. Ⅰ에는 심화 Word가 없으므로, 새 존에는 **`_withAdvanced`를 적용하지 않는다.** 빈 `-A` 별을 만들지 않는다. (나중에 심화를 쓰면 사용자에게 보고한 뒤에만 추가한다.)

**실험 `-L`:** 이번 범위에 새 실험 별을 두지 않는다. 기존 낙하·포물선·말뚝 실험 ID는 그대로 둔다.

### 1-3. 사용자 확정 결정 (임의로 바꾸지 말 것)

아래는 이미 정해진 것이다. 구현 중 이와 다르게 가지 않는다.

1. **과학학습소 트리는 병행한다.** 기존 힘역학 존·레벨(`PhysicsForest`의 `P-ME-*`, 예: 힘의 종류·움직임·에너지·물리1 역학·물리2 역학)은 **그대로 두고 숨기거나 지우지 않는다.** ID·진도·점수 키도 그대로다. 『역학과 에너지』는 **별도 새 트리·새 존**으로 추가한다(`tree_design.md`, ID는 `P-EY-`만). 새 존 입구 제목은 ‘역학과 에너지’로 둔다. 화면 제목에 학년명이나 ‘물리2’를 쓰지 않는 기존 습관을 유지한다.
2. **기존 힘역학은 비교·재사용하지 않는다.** 새 단원 문장·문항·그림을 옛 `P-ME-*` 콘텐츠에 맞추거나 합치지 않는다.
3. **기존 레벨 ID와 진도 보존.** `P-ME-C2-*` 등 옛 ID를 바꾸거나 지워 진도·점수가 리셋되지 않게 한다. 새 콘텐츠는 `P-EY-`만 추가한다. 두 트리는 지도에 함께 보인다.
4. **개념 문답은 좌우 말풍선.** Word에 있는 화자 표기를 그대로 쓴다. 기본은 왼쪽 **학생**, 오른쪽 **선생님**. 과학 화면에는 **은설·흑설 캐릭터, 고양이 귀, 캐릭터 얼굴을 쓰지 않는다.**
   - 재사용: `lib\features\math_training\domain\theory_chat_page.dart` (`TheoryChatPage`, `TheoryChatTurn`, 표지 `__THEORY_CHAT__` / `<<<S>>>` / `<<<T>>>` / `<<<KEY>>>` / `<<<WHY>>>` / `<<<FIG>>>`)
   - 재사용: `lib\features\math_training\presentation\quiz\widgets\theory_chat_view.dart` (`TheoryChatView`). 중등 확률·미분·적분 개념이 이미 이 위젯을 쓴다. 말풍선 라벨은 위젯이 ‘학생’·‘선생님’으로 그린다. 과학에서도 이 위젯을 재사용하고, 새 말풍선 체계를 만들지 않는다.
5. **참고 도면은 본문 흐름이 아니다.** 개념 화면은 **「개념 | 도면」 탭**을 둔다. 그림은 개념 탭에 인라인으로 끼우지 않는다. 본문의 [도형 보기]는 도면 탭으로 이동하고 해당 그림을 강조한다. 문제 화면에서는 [도형 보기] 버튼으로 도면 탭 또는 팝업을 연다.
   - 버튼 위젯: `lib\features\math_training\presentation\quiz\widgets\popup_figure_button.dart` (`PopupFigureButton`, 기본 라벨 `도형 보기`). 문제 쪽 팝업으로 재사용한다.
   - `TheoryChatView`의 `<<<FIG>>>` 기본 동작은 대화 사이에 그림을 바로 그린다. **이 인라인 배치를 개념 본문 기본으로 복사하지 말 것.** 개념 화면에서는 FIG를 [도형 보기] 버튼으로만 드러내고, 실제 그림은 도면 탭에 모은다. 필요하면 얇은 래퍼만 추가한다.
6. **화면 바탕은 통합사회 노트 디자인을 기본으로 한다.** 물리 개념·문제 화면의 종이 배경·여백·테두리·잉크 톤은 통합사회 노트를 기본 원칙으로 한다. 뼈대·기본 색은 아래를 재사용한다.
   - `lib\features\social\presentation\social_study_chrome.dart` — `SocialStudyChrome` (`paper` `#F6F1E7`, `paperCard` `#FFFBF4`, `paperDeep` `#E7DCC8`, `ink` `#2A241C`, `inkSoft` `#6E6254`, `line` `#D4C4A8`, `seal` `#1F4E5F`, `peace` `#1F6F62` 등)
   - 화면 뼈대: `lib\features\social\presentation\social_integrated_notes_screen.dart` (`SocialIntegratedNotesScreen`) — `Scaffold(backgroundColor: SocialStudyChrome.paper)`, 안쪽 `paperCard` + `line` 테두리, 여백 `EdgeInsets.fromLTRB(12, 8, 12, 12)`. 앱은 가로 모드가 기본이다. 폭 720 이상에서 헤더는 한 줄(뒤로·제목·참고 버튼), 본문은 넓은 카드 안에 둔다(이중 노트는 좌 핵심·우 설명).
   - 읽기 칸·글자 크기: `lib\features\social\presentation\social_topic_notes.dart` (`SocialTopicNotes`, `SocialFontSizeButtons`)
   - 문제 카드·보기 칸 뼈대: `lib\features\social\presentation\social_integrated_quiz_screen.dart` (`_QuizFrame`, `_QuestionCard`, `_ChoiceTile`). 보기 칸의 정답/오답/선택 배경(`#E5F4EC` / `#F8E4DC` / `#E4F0F2`)과 `ink` 글자 대비는 AA를 통과한다. **비활성 버튼 색 쌍은 그대로 복사하지 말 것(§1-5).**
   - 실제 줄이 그어진 노트 `CustomPaint`는 통합사회 화면에 없다. 구현 기본은 크림 종이 배경, 카드, `line` 테두리, 잉크 타이포, 여백이다. 본문 위에 줄노트 `CustomPaint`를 새로 깔지 않는다. 모눈·궤적 같은 장식은 배경 이미지가 채택되면 그 에셋으로만 처리한다.
   - **역학과 에너지 전용 배경 이미지·색 토큰은 허용한다.** 사회 노트의 `SocialStudyChrome`을 직접 고쳐 사회 화면에 영향을 주지 말고, 전용 파일을 둔다(§1-3-13). 버튼·본문 대비 규칙(§1-5)은 전용 토큰·배경 위에서도 그대로 적용한다. 배경 이미지는 **시안 선택 대기**이다. 채택 전까지는 단색 `paper`(또는 선택 시 전용 다크 면)만 쓰고, 미선택 시안을 앱 에셋으로 넣지 않는다.
7. **수식은 실제로 조판한다.** 본문·보기·해설·말풍선 모두 `lib\core\widgets\box_aware_math_text.dart`의 `BoxAwareMathText`를 쓴다(이 위젯을 `TheoryChatView`도 이미 쓴다). 원본 LaTeX(`\frac`, `^`, `_{`, `\mathrm{m\,s^{-2}}` 등)가 화면에 그대로 남지 않게 한다. 단위 지수는 특히 빠지면 안 된다.
8. **유형마다 다양한 문제.** 카드 JSON의 `template`(매개변수 집합)로 숫자를 바꿔 출제한다. 한 유형을 고정 문항 하나만으로 끝내지 않는다.
9. **모의는 보기 은행.** `P-EY-I-M1`·`P-EY-I-M2`는 슬롯마다 변형 3개(대표·가·나)가 있다. 회차마다 슬롯별로 하나를 뽑아, 같은 시도가 같은 숫자·같은 보기가 되지 않게 한다. 두 모의는 발문·숫자를 공유하지 않는다.
10. **깨끗한 수.** Word와 같은 원칙: \(g=10\), 가상 행성 \(g=10\), \(R=5.0\times 10^{6}\,\mathrm{m}\). 미적분·타원 정량 공식·3B에서 단진자의 \(T=2\pi\sqrt{L/g}\)를 넣지 않는다.
11. **기호는 `symbol_table.md`.** 장력은 \(F_{\text{장력}}\). `R`(사거리 vs 행성 반지름), `a`(장반경 vs 가속도)처럼 단원 사이 충돌은 기호표·첫 사용 설명을 따른다.
12. **버튼 글자 대 배경 대비(§1-5).** WCAG AA를 만족하는 쌍만 쓴다. 전용 배경·토큰을 쓰더라도 일반 글자 **4.5:1**, 큰 굵은 글자 **3:1** 규칙은 유지한다.
13. **전용 테마 확장·에셋 경로(제안, 채택 전 파일은 만들지 않아도 된다).** 시안이 정해진 뒤 P2에서 아래를 따른다.
    - 색 토큰: `lib\features\science\presentation\theme\mech_energy_chrome.dart` — `MechEnergyChrome`. 밝은 면은 `SocialStudyChrome`의 `paper`/`paperCard`/`paperDeep`/`ink`/`inkSoft`/`line`/`seal`/`peace`를 기본값으로 가져오고, 필요한 강조·다크 면만 추가한다. `SocialStudyChrome` 원본은 수정하지 않는다.
    - 배경 이미지: `assets/science/bg/mech_energy/` (예: `ey_bg_light.png`, 다크 시안이 채택되면 `ey_bg_dark.png`). `pubspec.yaml`에 경로를 등록한다. `assets` 안에 `.bak`를 두지 않는다.
    - **화면은 가로 모드 기본, 배경 에셋 2400×1080 기준(비율 대응: cover + 중앙 안전영역).** 앱은 `sensorLandscape`·가로 방향이 기본이다(`main.dart`, `AndroidManifest`). 에셋은 2400×1080으로 두고, 기기 비율이 다를 때는 `BoxFit.cover`로 맞춘다. 장식은 가장자리(좌우 여백 포함)에만 두어, cover로 잘려도 중앙 본문 안전영역은 비어 있게 한다. 세로 시안은 보관용(`bg_proposals/_portrait/`)이며 앱에 넣지 않는다.
    - 위젯은 `MechEnergyChrome`만 참조하게 해, 나중에 숙제 화면 등에도 같은 토큰을 붙일 수 있게 한다.
14. **별 소모는 기존 과학 화면과 동일 규칙**을 적용한다. 새 비용표를 만들지 않는다. 개념·연습 진입의 별 차감·해금·기록 키는 기존 과학학습소 정책을 그대로 쓰고, 키는 `levelId` 문자열이다.
15. **숙제 등은 지금 붙이지 않는다.** 완성 뒤에 붙일 수 있게 **훅·인터페이스만** 열어 둔다. 예: 연습 완료·레벨 노드에서 기존 과학 숙제 API를 나중에 연결할 수 있는 선택 콜백/`levelId` 진입점. 지금 숙제 UI·별도 진도 저장소를 만들지 않는다.
16. **지도 번호와 `unitIndex`.** 공식(인쇄·전역) 지도 번호는 지금 새로 매기지 않는다. 앱 존 내부 순서만 `tree_design.md`·§1-2 표(1~12)에 맞춘다. `ScienceLevel.unitIndex`는 Ⅰ 전체(`P-EY-01A`~`06`, `P-EY-I-M1`, `P-EY-I-M2`)에 **새 버킷 상수 21**을 쓴다(기존 움직임=2, 에너지=3, 물리2 역학=10 등과 겹치지 않게). 존 안 순서는 `unitIndex`가 아니라 존 레벨 배열 순서다. `unitIndex` 숫자에 의존하는 코드가 있으면 P1에서 보고만 하고, 21을 임의로 바꾸지 않는다.

### 1-4. Word · 문서 폴더 · 지도 번호 동기화

단원을 앱에 추가할 때는 **(가) Word 보조 복사본을 `docs\science`에 두고, (나) 지도 순서·ID 표를 코드와 같이 맞춘다.** 수학의 `docs\codex\math_edit_map.md`와 같은 규칙이다.

- Word 기준본(12개): `C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\`
  - `1A. 벡터와 힘의 합성.docx`
  - `1B. 알짜힘과 운동 예측.docx`
  - `2A. 포물선 운동.docx`
  - `2B. 포물선과 역학적 에너지.docx`
  - `3A. 등속 원운동.docx`
  - `3B. 진자의 운동.docx`
  - `4A. 케플러 법칙과 중력.docx`
  - `4B. 인공위성과 원 궤도.docx`
  - `5. 탈출 속도와 발사체.docx`
  - `6. 등가 원리와 휘어진 시공간.docx`
  - `Ⅰ-M1. 시공간과 운동 통합 모의 1.docx`
  - `Ⅰ-M2. 시공간과 운동 통합 모의 2.docx`
- 보조 복사본 제안 경로: `docs\science\levels\고등\역학과에너지\` (폴더가 없으면 만들고, 파일 이름은 기준본과 같게). 기존 `docs\science\levels\힘역학_개념.docx`, `학년별\고등_물리학I_역학_*.docx` 등은 **덮어 쓰지 않는다.**
- 앱 쪽 지도 순서는 §1-2 표와 `PhysicsForest.learningZones`가 같아야 한다. P1에서 `docs\codex\science_mech_energy_edit_map.md`를 만들어 ID·제목·지도 순서·Word 경로·Dart 경로를 한 표로 유지한다. 단원을 넣거나 순서를 바꾸면 이 표와 코드를 함께 고친다.
- 카드 JSON의 `resource_map`에는 `do_not_update_official_map_yet: true`, `numbering_not_applied: true`가 있다. **공식(인쇄·전역) 지도 번호를 지금 새로 매기지 말 것.** 앱 존 내부 순서만 `tree_design.md`·§1-2 표에 맞춘다(§1-3-16).

### 1-5. 버튼 대비 규칙 (WCAG AA)

물리 개념·문제 화면의 모든 버튼(탭, [도형 보기], 확인·다음, 보기 칸, 글자 크기, 비활성, 정답/오답 피드백)에 적용한다.

1. **명암비**는 일반 글자 **4.5:1 이상**, 큰 굵은 글자(18pt / 14pt bold 이상)는 **3:1 이상**.
2. **상태마다** 계산한다: 기본, 누름, 비활성, 선택, 정답 피드백, 오답 피드백.
3. 앱에는 `lib\core\theme\app_theme.dart`의 **`AppTheme.dark`만** 있다(시드 `#7C9CFF`, `surface` `#0F1A33`). 통합사회 노트는 이 다크 테마 *위에* 종이색을 고정으로 깐다. 역학과 에너지 화면도 기본은 종이를 깐다. 다크 배경 시안이 채택되면 `MechEnergyChrome`의 다크 토큰으로 면을 깔고, 그때는 밝은 글자 쌍을 다시 계산해 §1-5를 통과시켜야 한다.
4. **`Theme.of(context).colorScheme`의 `onPrimary` 등을 다크 스킴 그대로 종이 버튼에 쓰지 말 것.** 다크 스킴 색은 우주 배경용이다. 종이 화면은 (가) 검증된 `SocialStudyChrome`/`MechEnergyChrome` 쌍을 쓰거나, (나) 종이 표면용 **로컬 `ColorScheme`(Brightness.light)** 을 만들어 `onPrimary`/`onSurface`를 그 스킴에서 가져온다. 다크 배경을 쓸 때도 앱 전역 다크 스킴을 그대로 버튼에 올리지 말고, 전용 로컬 스킴으로 대비를 맞춘다.
5. **흰 글자 + 연한 파스텔**, **어두운 글자 + 어두운 면**을 만들지 않는다.
6. 종이(`paper`/`paperCard`) 위에서 버튼이 배경에 묻히지 않게, `seal` 또는 그와 동등한 대비의 면·테두리를 둔다.

**통과하는 참고 쌍 (2026-11-20 계산, 사회 노트)**

- 흰 글자 on `seal` `#1F4E5F` → 약 9.08:1
- 흰 글자 on `peace` `#1F6F62` → 약 5.99:1
- `ink` on `paper` / `paperCard` → 13~15:1
- `seal` 글자 on `paper` (Outlined) → 약 8.06:1
- `_ChoiceTile` 본문 `ink` on 정답 `#E5F4EC` / 오답 `#F8E4DC` / 선택 `#E4F0F2` → 모두 4.5:1 이상

**복사하지 말 것 (사회 노트에 이미 있는 미달·위험, 고치지 말고 물리에서만 피할 것)**

- `SocialIntegratedQuizScreen`의 `FilledButton.styleFrom(disabledBackgroundColor: SocialStudyChrome.paperDeep, disabledForegroundColor: SocialStudyChrome.inkSoft)` — `inkSoft` on `paperDeep` 약 **4.37:1**, 일반 글자 AA 미달(큰 굵은 글자 3:1은 통과). 비활성에 이 쌍을 그대로 가져오지 말 것. 글자를 더 어둡게 하거나 면을 더 밝혀 4.5:1을 맞춘다.
- `SocialStudyChrome.market` `#8A6A2F` on `paper` — 약 **4.46:1**. 버튼·본문 글자로 쓰지 말 것.
- 흰 글자를 `paper` / `paperCard` / `paperDeep` 위에 올리는 조합(약 1.03~1.36:1)은 금지. 정상 `Filled`가 흰 글자+`seal`인 것과, 비활성에서 면만 연하게 바꾸고 글자를 하양으로 남기는 것을 혼동하지 말 것.

P5에서 대비 검사 헬퍼·위젯 테스트와 스크린샷 확인을 필수로 한다(§6).

---

## 2. 개념 화면 (P2 명세)

### 2-1. 화면 구조

단원마다 개념 노드(`*-T`) 화면:

1. 바탕·카드·잉크는 §1-3-6의 통합사회 노트 크롬을 재사용한다.
2. 상단에 단원 제목(학생에게 보이는 이름만)과 글자 크기 버튼(`SocialFontSizeButtons` 재사용 가능).
3. **탭: 「개념」 | 「도면」.** 기본 탭은 개념이다. 도면이 하나도 없으면 도면 탭을 숨기거나 비활성으로 두고, 그 사실을 보고한다.
4. **개념 탭:** `TheoryChatView`로 Word 문답을 순서대로 보여 준다. 자료는 `docs\codex\physics_mech_energy\<단원코드>\theory_chat_preview_*.txt`의 `__THEORY_CHAT__` 묶음이다. 쪽마다 제목(`<<<TITLE>>>`), 학생/선생님 턴, `<<<KEY>>>` 기억할 것, 필요하면 `<<<WHY>>>`.
5. **도면 탭:** 그 단원 참고 도면 PNG를 캡션과 함께 모은 목록(또는 갤러리). 파일과 설명은 각 단원 `*_resource_map.json`의 `resources`, 문답의 `<<<FIG>>>__DIAGRAM:…__`와 맞춘다. 본문 [도형 보기]로 들어왔으면 해당 항목을 스크롤하고 테두리·배경으로 강조한다.
6. 개념 이해 문항(카드 `개념1.json` 등, OX·5지)은 **대화 쪽과 분리**한다. 기존 과학의 개념 확인 단계(`ScienceConceptBook`의 개념 문제) 또는 수학 `TheoryMcPage`처럼, 문답을 읽은 뒤에 이어 붙인다. 대화 말풍선 안에 퀴즈를 넣지 않는다.
7. 수식은 모두 `BoxAwareMathText`.

### 2-2. 문장·표기

- Word 문장을 임의로 쉽게 바꾸거나 캐릭터 대사를 넣지 않는다.
- 은설·흑설·고양이 귀·캐릭터 이름을 과학 문자열에 쓰지 않는다. 기존 힘역학 실험 목표문에 은설·흑설이 남아 있어도, 새 `P-EY-` 문자열에는 넣지 않는다.
- 기호·단위는 `symbol_table.md`와 Word의 첫 사용 설명을 따른다.

### 2-3. 그림

- 개념 도면 파일: `docs\codex\physics_mech_energy\01A\figures\` 등(예: `E0.png`…, 일부 `P-Txx.png`).
- 앱 에셋 제안: `assets/science/img/P-EY-01A/` … (`pubspec.yaml`의 기존 `assets/science/img/P-FL-01/` 패턴).
- 문제 그림도 같은 에셋 규칙을 쓰고, 문제 본문에는 버튼을 두어 팝업(`PopupFigureButton`) 또는 문제 화면의 도면 탭을 연다.

---

## 3. 문제 유형과 생성기 (P3)

### 3-1. 자료

각 단원 `docs\codex\physics_mech_energy\<코드>\cards\` 의 `T-*.json`, `B-*.json`, `개념*.json`.

- 대표 문항: `stem`, `options`(5지) 또는 OX, `answer`, `solution`, `distractor_reasons`.
- 다양성: 일부 카드에 `template.kind = "parametrized"` 와 `params`·`answer_rule`이 있다. 이 템플릿으로 숫자가 다른 문항을 만든다. 템플릿이 없는 유형은 Word/카드를 보고 같은 뼈대로 매개변수 집합을 보강하되, **정답 규칙을 임의로 추측하지 말고** 검산 가능한 규칙만 넣는다. 부족하면 보고서에 적고 임의로 추측하지 않는다.
- `authoring_bundle_not_student_payload: true` 인 필드는 학생 화면에 그대로 노출하지 않는다.

### 3-2. 재사용 후보 (새 병렬 체계를 먼저 만들지 말 것)

- `lib\features\science\domain\science_param_item.dart`
- `lib\features\science\domain\science_choice_pool.dart`
- `lib\features\science\domain\science_choice_balance.dart` (보기 균형)
- 등록: `lib\features\science\data\science_item_registry.dart` 및 연습 연결부(`physics_curriculum_practice.dart` 등). 기존 `P-ME-*` 풀을 덮어 쓰지 말고 `P-EY-`만 추가한다.

### 3-3. 회차 규칙

- 5지선다, 보기 서로 다름, 정답 하나. 정답 슬롯(①~⑤)이 한쪽으로 치우치지 않게 `science_choice_balance` 원칙을 따른다.
- 한 회차에서 같은 stem이 중복되지 않게 한다.
- 유형마다 숫자가 다른 문항이 나오게 한다(템플릿 값 집합을 실제로 사용).
- 수·각은 Word와 같이 깨끗한 값(3-4-5, 30°·60°·90°, \(g=10\) 등)을 우선한다.

---

## 4. 문항·물리 규칙

1. 교과서 어휘. 기호는 처음 나올 때 뜻을 적는다.
2. \(g=10\). 가상 행성 \(g=10\), \(R=5.0\times 10^{6}\,\mathrm{m}\), \(GM=gR^{2}=2.5\times 10^{14}\).
3. 미적분 없음. 타원 정량 공식 없음. 3B에서 단진자 주기 \(T=2\pi\sqrt{L/g}\)를 넣지 않는다(Word와 같게).
4. 관성력은 \(F_{\text{관성}}\), 겉보기 무게 \(N=m(g\pm a)\).
5. 금지어(새 `P-EY-` 문자열): 은설, 흑설, 고양이 귀, 내부 ID, ‘번호만’ 같은 출제 안내문.
6. 단위는 `\mathrm{m\,s^{-2}}`처럼 조판되어 지수가 보여야 한다.

---

## 5. 퀴즈 흐름과 모의 (P4)

### 5-1. 본단원 연습

기존 과학학습소의 개념→연습 흐름·**별 소모 정책을 그대로** 따르되, **화면 룩은 사회 노트(또는 채택된 전용 배경)** 이다. 우주 테마 `CurriculumExamTheme.cosmic`을 Ⅰ 개념·연습의 기본 배경으로 쓰지 않는다. (`ScienceExam`의 학습소 전체 모의시험은 기존 존용으로 남아 있어도, `P-EY-` 통합 모의와 섞지 않는다.)

통과·해금·별 차감은 기존 과학 화면과 같은 규칙, 같은 키(`levelId`)를 쓴다. 새 ID만 추가한다. **숙제 화면은 지금 연결하지 않는다.** 나중에 붙일 수 있게 연습 완료·레벨 진입에 훅만 남겨 둔다(§1-3-15).

### 5-2. 통합 모의 `P-EY-I-M1` · `P-EY-I-M2`

- 자료: `docs\codex\physics_mech_energy\I-M1\` · `I-M2\` 의 `*_bank.json`(슬롯 20 × 변형 3), 카드, `figures\`.
- 한 회분: 5지 20문항, 권장 시간 60분, 5점×20=100. 안내(목적·범위 01A~06·시간·채점)와 Ⅰ 기호표를 모의 서두에 둔다.
- 각 슬롯의 `variants`에서 회차마다 하나를 뽑는다(`label`: 대표·가·나). 같은 사용자의 다른 시도는 가능한 한 다른 변형이 나오게 한다.
- M1과 M2는 은행이 다르다. 문항·숫자를 섞어 쓰지 않는다.
- 시드 참고: M1 인쇄본 `20261127`, M2 `20261128`(은행 JSON `seed_printed`).
- 정답 슬롯 균형: 20문항이면 ①~⑤가 각 4개, 같은 번호가 3번 연속되지 않게(Word `slots_ok`와 같게).
- 그림이 있는 문항은 [도형 보기]로만 연다(인라인 본문 삽입 금지).

---

## 6. 테스트와 검증

### 6-1. 일반 규칙

§0-4와 같다. `flutter test test\<파일>.dart`만, 한 파일씩. 뒤이어 `flutter analyze` 에러 0.

### 6-2. 필수 테스트 (새 파일, 제안)

| 테스트 파일 | 검사 |
| --- | --- |
| `test\physics_ey_map_order_test.dart` | `P-EY-` ID가 §1-2 순서대로 **새 존**에 있다 · 기존 `P-ME-*` 존·레벨이 지도에 그대로 남아 있다(숨기지 않음) · `_withAdvanced`로 빈 `-A`가 생기지 않았다 · `P-EY-` 중복 없음 · `P-EY-00` ID·더미 레벨이 없다 · 새 레벨 `unitIndex`는 21 |
| `test\physics_ey_theory_structure_test.dart` | 단원마다 문답 쪽 수·KEY·도면 id가 미리보기/resource_map과 맞다 · 개념 문제가 대화와 분리되어 있다 · 은설·흑설·고양이 귀가 새 문자열에 없다 |
| `test\physics_ey_generator_test.dart` | 유형별 템플릿이 다른 숫자를 만든다 · 한 회차 stem 중복 0 · 5지·정답 하나·슬롯 치우침 없음 · 정답을 규칙으로 다시 계산해 카드/생성 결과와 대조(오라클) |
| `test\physics_ey_mock_bank_test.dart` | M1·M2 슬롯 20·변형 3 · 두 모의 발문/숫자 비공유 · 보기 은행에서 뽑으면 회차가 달라질 수 있다 · 배점 100 |
| `test\physics_ey_math_render_test.dart` | 대표 문장·단위를 `BoxAwareMathText`로 그렸을 때 원본 `\frac`·`^`·`_{`가 화면에 그대로 남지 않는다 |
| `test\physics_ey_button_contrast_test.dart` | 물리 버튼 스타일(기본·누름·비활성·선택·정답·오답, 종이 배경)의 명암비를 헬퍼로 계산해 4.5:1(큰 굵은 글자는 3:1) 미만이면 실패. §1-5의 ‘복사 금지’ 쌍이 물리 스타일에 쓰이면 실패 |
| `test\physics_ey_banned_terms_test.dart` | 새 레벨의 개념·문제·해설·보기에 금지어·내부 ID 없음 |

기존 과학 테스트(`science_curriculum_overhaul_test.dart`, `science_figure_buttons_test.dart` 등)는 깨지지 않게 유지한다. 삭제하지 않는다. 지도에 존이 늘어나 실패하면, 옛 존 가정만 고치고 옛 ID 기대를 지우지 않는다.

### 6-3. 스크린샷 확인 (P5, 자동 테스트와 별도)

개념(문답 좌우, 개념|도면 탭, [도형 보기]→강조), 문제([도형 보기] 팝업/탭), 버튼이 종이 위에서 읽히는지, 은설·흑설·고양이 귀가 없는지. 보고서에 파일 경로를 남긴다. `flutter run`으로 스토어 설치본과 겹치게 실행하지 말 것(§8). 위젯 테스트 펌핑·오프스크린으로 가능한 범위만 자동하고, 실기기는 사용자가 열 때까지 보고만 한다.

---

## 7. 작업 순서 (단계)

한 단계를 끝낼 때마다 §9 양식으로 보고하고 다음으로 간다.

### P1 — 자료 반입과 트리 (콘텐츠 화면은 최소)

**할 일**

- `docs\codex\physics_mech_energy\` 자료를 읽고, 그림을 `assets/science/img/P-EY-…/`로 복사한 뒤 `pubspec.yaml`에 경로를 등록한다(`assets\` 안에 `.bak`를 만들지 말 것).
- Word 12개를 `docs\science\levels\고등\역학과에너지\`에 보조 복사한다(있으면 백업 후).
- `docs\codex\science_mech_energy_edit_map.md`를 만들고 §1-2와 동기화한다.
- `lib\features\science\data\physics_forest.dart`(또는 같은 역할의 새 파일 + 기존 파일에서 존만 연결)에 **새 존** `역학과 에너지`(제안 id: `mech-energy`)와 §1-2 레벨을 **추가**한다. **기존 존·레벨을 삭제·개명·숨기지 않는다.** 두 트리가 `zones`/`learningZones`에 함께 있어야 한다. `_withAdvanced`는 새 존에 쓰지 않는다. `P-EY-00` 노드를 만들지 않는다. 새 레벨 `unitIndex`는 21.
- `P-EY-` 충돌 검색을 다시 한다.

**수정·생성 후보:** `physics_forest.dart`, (선택) `lib\features\science\data\physics_mech_energy_levels.dart`, `pubspec.yaml`, `docs\science\levels\고등\역학과에너지\*.docx`, `docs\codex\science_mech_energy_edit_map.md`, `assets/science/img/P-EY-*/`, `test\physics_ey_map_order_test.dart`.

**완료 기준:** 지도에 새 존의 Ⅰ 12개 노드(본단원 10×개념/연습 + 모의 2)가 표 순서로 보인다(`P-EY-00` 없음). 옛 힘역학 존·ID가 그대로 보인다. analyze 0, 맵 테스트 통과.

### P2 — 개념 화면

§2대로 단원 1A부터 순서대로 문답·도면 탭·개념 문제·노트 룩·수식 위젯을 붙인다. 버튼 스타일은 §1-5를 한 모듈로 모아 재사용한다. 별 소모는 기존 과학 규칙을 이 새 루트에 연결한다. 숙제는 훅만 남긴다. 배경 시안이 아직이면 단색 `paper`로 두고, 채택된 뒤에만 전용 에셋·`MechEnergyChrome`을 넣는다.

**수정·생성 후보:** 새 화면/위젯(예: `lib\features\science\presentation\ey_concept_screen.dart` 등, 이름은 기존 스타일을 따른다), 문답 데이터, 라우터 연결, `test\physics_ey_theory_structure_test.dart`, `test\physics_ey_button_contrast_test.dart`(스타일이 생긴 뒤), `test\physics_ey_math_render_test.dart` 일부.

**완료 기준:** 10개 본단원 개념이 좌우 문답으로 열리고, 도면은 탭에만 있으며, [도형 보기]가 해당 그림을 강조한다. 은설/흑설/고양이 귀 없음. 수식 조판. 대비 테스트 통과.

### P3 — 문제 생성기

본단원 연습 생성기·은행·등록. 템플릿으로 숫자 다양화, 오라클 검산.

**완료 기준:** 10개 연습 노드가 생성 문항을 내고, 다양성·슬롯·정답 대조 테스트 통과.

### P4 — 통합 모의

M1·M2 보기 은행 출제, 안내·기호표·[도형 보기], 배점·시간.

**완료 기준:** `physics_ey_mock_bank_test.dart` 통과. 회차마다 변형이 달라질 수 있다.

### P5 — 테스트·QA

남은 테스트, `flutter analyze` 에러 0, 대비 헬퍼, 스크린샷 검토, 보고서 정리, 보류·시안 선택·향후 확장을 재확인한다. 커밋·스토어 빌드는 하지 않는다.

---

## 8. 금지 사항

- 사용자에게 묻지 않고 **git commit / checkout / stash / reset** 하지 않는다.
- **ColorBurst**·`colorburstV2`를 열거나 수정하지 않는다.
- 스토어에 설치된 앱이 있는 동안 **`flutter run`하지 않는다.**
- **AAB**·스토어 업로드·서명 키를 만들지 않는다.
- 기존 `P-ME-*` 등 ID를 바꾸거나 진도를 지우는 마이그레이션을 임의로 하지 않는다. 옛 힘역학 존을 지도에서 숨기거나 삭제하지 않는다.
- `P-EY-00` 빈 자리·더미 레벨을 만들지 않는다.
- 공식(전역) 지도 번호를 카드 JSON 플래그와 다르게 임의로 매기지 않는다. 새 레벨 `unitIndex` 21을 임의로 바꾸지 않는다.
- 배경 시안이 채택되기 전에 미선택 배경 이미지를 앱 에셋으로 넣지 않는다. `SocialStudyChrome`를 직접 고쳐 사회 화면에 영향을 주지 않는다.
- 과학 화면에 은설·흑설 말풍선·고양이 귀를 넣지 않는다.
- 개념 본문에 도면을 인라인으로 흐르게 하지 않는다.
- `dart test`를 쓰지 않는다. `android\…\res` 또는 `assets\`에 `.bak`를 남기지 않는다.
- Word 기준본을 삭제하지 않는다.

---

## 9. 보고 양식

`docs\codex\physics_mech_energy_sync_P1_report.md`에 아래를 이어 붙인다.

```
## <단계> <날짜> (Asia/Seoul)

### 완료 범위
### 수정 파일·새 파일·백업
### 반영 내용
### 테스트·분석 (`flutter test` 파일별, `flutter analyze` 에러 수)
### Word·카드 대조 메모
### 지도·기존 ID·진도 영향
### 버튼 대비·스크린샷
### 보류·시안 선택·향후 확장
```

---

## 10. 확정 결정 (2026-11-20, 임의로 바꾸지 말 것)

아래는 사용자 결정(t2041u)과 이전에 제안해 확정한 내용이다. 구현 중 이와 다르게 가지 않는다. 세부 적용은 §1-3과 같다.

1. **트리 병행.** 기존 힘역학 1~4 내용(`PhysicsForest`의 `P-ME-*` 존·레벨)은 그대로 둔다. 숨기거나 지우지 않고, ID·진도도 그대로다. 역학과 에너지는 별도 새 트리(`P-EY-*`)로 새로 만든다. 두 트리는 지도에 함께 보인다.
2. **선수 복습 `P-EY-00`은 만들지 않는다.** 빈 자리·잠긴 자리·더미 레벨 금지.
3. **공식(전역) 지도 번호는 지금 매기지 않는다.** 카드 `resource_map`의 `do_not_update_official_map_yet`을 유지한다. 앱에서는 존 내부 순서만 `tree_design.md`·§1-2 표 순서(1~12)에 맞춘다.
4. **`ScienceLevel.unitIndex`는 21.** Ⅰ의 `P-EY-` 레벨에 새 버킷 상수 21을 공통으로 쓴다. 존 안 노출 순서는 트리 설계 순서이지 `unitIndex` 값이 아니다. 의존 코드가 있으면 P1에서 보고만 한다.
5. **개념·연습은 사회 노트형 새 루트**로 둔다. 기존 `ScienceTopicScreen`의 우주 톤을 Ⅰ의 기본 룩으로 쓰지 않는다. **별 소모는 기존 과학 화면과 동일 규칙**을 이 루트에 연결한다. **숙제 등은 지금 붙이지 않고**, 완성 후 연결할 훅·인터페이스만 연다.
6. **줄노트 `CustomPaint`는 새로 그리지 않는다.** 기본은 종이+테두리+여백(+ 채택되면 전용 배경 이미지)이다.
7. **심화 `-A`·실험 `-L`·전 범위 `P-EY-ALL-M`.** 이번 범위 밖이다. 새 존에 `_withAdvanced`를 쓰지 않는다.
8. **학습 화면 배경은 사회 노트 기본(단색), 전용 배경 미확정.** 학습(노트·퀴즈) 화면은 통합사회 노트(`SocialStudyChrome`)의 단색 종이를 기본으로 쓴다. 역학과 에너지 전용 학습 배경 이미지·색 토큰(`MechEnergyChrome`, `assets/science/bg/mech_energy/`)은 아직 정하지 않았다. **화면은 가로 모드 기본.** 이전에 만든 학습 화면용 가로 시안은 참고용으로 그대로 둔다(박스 `phys_mech_energy/bg_proposals/`, 바탕 화면 `모페스쿨\배경시안\`, 세로 보관본은 각 `_portrait\`). 사용자가 고르기 전에는 단색 종이만 쓰고, 미선택 에셋을 앱에 넣지 않는다. 버튼·본문 대비 WCAG AA 4.5:1(큰 굵은 글자 3:1)은 유지한다.
9. **트리(지도) 배경 이미지: 시안 선택 대기.** 학습 화면 배경과 별개다. 에셋은 가로 **2400×1080** 기준(기존 트리처럼 뷰포트에 고정하고 cover, 노드가 지나는 중앙 밴드 약 40–65%는 차분하게). 시안 3종은 박스 `phys_mech_energy/tree_bg_proposals/`와 바탕 화면 `모페스쿨\트리배경시안\`에 있다. 고르기 전에는 앱에 넣지 않는다.

### 향후 확장: 개념 연결 추천

선수 복습 단원이나 빈 노드를 두지 않는다. 나중에 **물리Ⅰ 트리**(`mech-p1` 등)를 채운 뒤, 역학과 에너지 단원과 관련 개념을 연결해 학습 화면에 **추천(제안)** 하는 방식으로 간다. 이번 이식 범위에서 추천 UI·더미 링크를 만들지 않는다.

---

## 11. 자료 위치 요약

- Word 기준본: `C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\` (위 12개 파일명, 2026-11-20 단위 지수 수정본)
- Word 보조 복사본(P1에서 배치): `docs\science\levels\고등\역학과에너지\`
- Codex용 카드 JSON·그림 PNG·문답 미리보기(이번 지침과 함께 복사됨): `docs\codex\physics_mech_energy\`
  - `01A\`…`06\` — `cards\`, `figures\`, `*_resource_map.json`, `theory_chat_preview_*.txt`
  - `I-M1\`, `I-M2\` — `*_bank.json`, `cards\`, `figures\`, `*_resource_map.json`
  - `MANIFEST.md`, `symbol_table.md`, `tree_design.md`, `design_I_mock.md`
- 이 지시서: `docs\codex\physics_mech_energy_sync_P1.md`
- 이 지시서 백업(2026-11-20 저녁 개정 전): `docs\codex\_backup\2026-11-20_2004\physics_mech_energy_sync_P1.md`
- 보고서: `docs\codex\physics_mech_energy_sync_P1_report.md` (작업 시작 때 생성)
- 편집 지도(P1에서 생성): `docs\codex\science_mech_energy_edit_map.md`
- 트리·기호 원본(박스 설계): 위 폴더에 복사본이 있다.
- 학습 화면 배경 시안(참고만, 전용 배경 미확정, 가로 2400×1080): 박스 `/workspace/phys_mech_energy/bg_proposals/`, 바탕 화면 `C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\배경시안\` (세로 보관본은 각 `_portrait\`). 학습 화면은 사회 노트 단색이 기본이다.
- 트리(지도) 배경 시안(선택 대기, 가로 2400×1080, 뷰포트 고정 cover): 박스 `/workspace/phys_mech_energy/tree_bg_proposals/`, 바탕 화면 `C:\Users\janghwi\OneDrive\바탕 화면\모페스쿨\트리배경시안\`
- 전용 토큰·에셋(시안 채택 후): `lib\features\science\presentation\theme\mech_energy_chrome.dart`, `assets/science/bg/mech_energy/`
- 재사용 코드:
  - 문답: `theory_chat_page.dart`, `theory_chat_view.dart`
  - 도형 버튼: `popup_figure_button.dart`
  - 수식: `box_aware_math_text.dart`
  - 노트 룩: `social_study_chrome.dart`, `social_integrated_notes_screen.dart`, `social_topic_notes.dart`, `social_integrated_quiz_screen.dart`(대비 미달 쌍 제외). 전용 토큰이 생기면 `mech_energy_chrome.dart`를 함께 쓴다(사회 원본은 수정하지 않음).
  - 생성·보기: `science_param_item.dart`, `science_choice_pool.dart`, `science_choice_balance.dart`
  - 숲: `physics_forest.dart`, `science_models.dart` (`ScienceLevel`, `ScienceMapZone`, `ScienceNodeKind`)
