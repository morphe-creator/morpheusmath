# 초등 학습소 페이지 템플릿

원고(`docs/elementary_concepts/*.md`)에서 **페이지 형식 이름만 고르고 내용만 채우면**,
애니메이션과 내용이 한 번에 적용됩니다. 원고만 바꿀 때는 Dart 를 고치지 않고,
`dart run tool/sync_elem_concepts.dart` 한 번이면 끝납니다. 형식 이름·필수 줄·그림 아이디가
틀리면 스크립트가 어느 트리·어느 Step 인지 한국어로 알려 주고, 아무것도 반영하지 않습니다.
(그래서 원고만 바꾼 경우에는 `flutter analyze`·테스트를 따로 돌릴 필요가 없습니다.)

## 한눈에 고르기

| 이름 (영문 = 한글) | 언제 쓰나 | 화면 |
|---|---|---|
| `intro` = 인트로 | 단원 맨 처음 | 왼쪽 단원 제목 \| 오른쪽 호롱의 시작 질문 |
| `dialogue` = 대화 | **일반 페이지** (형식을 안 쓰면 이것) | 왼쪽 칠판(식·규칙·계산 줄), 오른쪽 호롱 대화·입력 |
| `infographic` = 인포그래픽 | 그림으로 한눈에 설명할 때 | 왼쪽 그림(눌러서 크게), 오른쪽 호롱 해설 |
| `compare` = 비교 | 두 식·두 결과를 나란히 보일 때 | 인포그래픽과 같고 그림 영역이 더 넓음 |
| `supplement` = 보충학습 | 본편 개념 옆에 붙는 보충(배수 판정법 등) | 본편 Step과 따로, 「보충학습」 단추로 연다. 맨 위에 보충학습 띠, 왼쪽 칠판·오른쪽 호롱 |
| `choice` = 객관식 | 연습 문제(보기 고르기) | 왼쪽 문항, 오른쪽 연습장(필기). 연습 화면이 자동으로 고름 |
| `choiceFigure` = 그림 객관식 | 그림이 있는 보기 문제 | 왼쪽 그림·문항, 오른쪽 연습장 |
| `input` = 주관식 | 연습 문제(숫자·분수 입력) | 왼쪽 문항, 오른쪽 연습장 |
| `inputFigure` = 그림 주관식 | 그림이 있는 입력 문제 | 왼쪽 그림·문항, 오른쪽 연습장 |

모르는 형식이거나 `형식:` 줄이 없으면 `dialogue` 로 그립니다(예전 원고 그대로 동작).
원고에서는 영문 이름도 한글 이름도 됩니다(`형식: 비교` = `형식: compare`).
다른 이름: 인트로 = 시작·도입, 대화 = 일반·기본·칠판, 인포그래픽 = 그림·도해, 비교 = 대조.

## 원고 문법

### intro (인트로)
```
## 인트로
질문: 여러 개가 있는 덧셈과 뺄셈은 어떻게 계산하면 좋을까?
```
- 필수: `질문:`  선택: `단원:` (왼쪽에 보일 제목, 없으면 원고 맨 위 `# 제목`)
- `호롱:` 대사는 쓰지 않습니다. 하단 Step 칩에는 `시작` 으로 보이고, Step 번호는 인트로를 빼고 셉니다.
- `## 시작` 도 같은 뜻입니다.

### dialogue (대화) — 일반
```
## Step 1 덧셈·뺄셈만 있을 때
호롱: 왼쪽부터 차례로 계산해.
칠판: 25 − 12 + 13
규칙: 덧셈과 뺄셈만 있으면 왼쪽부터
중간식: 25 − 12 = ①
물음: ①의 값은?
정답: 13
```
`칠판/규칙/중간식/물음/보기/정답/힌트/풀이/반응/채움` 은 기존 문법 그대로입니다
(`docs/elementary_concepts/README.md` 참고). `학생:` 줄은 오른쪽에서 들어오는 학생 말풍선이 됩니다.

### infographic (인포그래픽)
```
## Step 2 섞인 식의 약속
형식: 인포그래픽
호롱: 약속은 세 겹이야.
그림: mix02_flow
호롱: 첫째는 ( ) 안, 둘째는 곱셈·나눗셈, 셋째는 덧셈·뺄셈이야.
```
- 필수: `그림:` 한 줄 이상 (그림 아이디는 `elem_concept_figures.dart` 에 등록된 것).
- 그림을 누르면 별도 전체 화면 창에서 크게 열립니다(두 손가락 확대·이동, 닫기 버튼).
- 이 형식에서는 `칠판:` 계산 줄을 쓰지 않습니다(계산은 dialogue 로).

### compare (비교)
```
## Step 4 괄호가 있으면 값이 달라져요
형식: 비교
호롱: 두 식을 나란히 볼까?
그림: mix01_compare
호롱: 왼쪽은 33, 오른쪽은 23이야.
```
왼쪽·오른쪽이 함께 들어 있는 비교 그림을 씁니다. 나머지는 infographic 과 같습니다.


### supplement (보충학습)
```
## 보충 끝자리로 보는 2·5·10의 배수
형식: 보충학습
붙임: 5
호롱: 끝자리가 짝수면 2의 배수야.
```
- 제목은 `## 보충` 또는 `## 보충학습` 으로 시작한다. `형식:` 줄을 빼도 보충학습이다.
- 본편 `## Step` 화면 수에는 넣지 않는다. 개념 화면 아래쪽 「보충학습」 단추로 따로 열린다.
- 선택: `붙임: 5` — 본편 Step 5부터 단추가 나타난다(없으면 마지막 Step).
- 호롱 대사·칠판·물음 문법은 대화(dialogue)와 같다. 닫을 때는 「본편으로」.

## 움직임 (모든 형식 공통)
- 페이지 `다음`/Step 이동: 새 페이지가 옆에서 밀려 들어옵니다 (`ElemPageTransition`).
- 호롱 말: 「입력 중 …」 점이 잠깐 보인 뒤 말풍선이 미끄러져 나타납니다 (`ElemChatMessage`).
  학생 말풍선은 오른쪽에서 들어옵니다. 입력칸·키패드는 말풍선 뒤에 이어서 나타납니다 (`ElemAppear`).
- 모두 `elem_page_motion.dart` 의 `ElemPageMotion` 에서 시간을 한 곳에서 조절합니다.
  `ElemPageMotion.enabled = false` 이거나 기기의 「애니메이션 줄이기」가 켜져 있으면 바로 완성된 모습입니다.

## 효과음 (지금은 무음)
`elem_page_sfx.dart` 의 `ElemPageSfx.play(ElemSfxEvent.xxx)` 가 모든 템플릿의 소리 자리입니다.
순간: `tap`, `messageAppear`, `pageNext`, `pagePrev`, `infographicOpen`, `infographicClose`, `correct`, `wrong`.
나중에 소리를 붙이려면 앱 시작 코드 한 곳에서 이렇게만 연결합니다(템플릿 코드는 그대로).
```dart
ElemPageSfx.player = (event) {
  switch (event) {
    case ElemSfxEvent.messageAppear: /* 소리 재생 */ break;
    case ElemSfxEvent.tap: /* ... */ break;
    default: break;
  }
};
```
새 패키지·소리 파일은 아직 넣지 않았습니다. 소리 파일을 `assets` 에 넣고 위 한 곳에서 재생하면 됩니다.

## 맞는 형식이 없을 때: 새 템플릿 만들기
1. `domain/elem_page_types.dart` 의 `ElemPageTypes.specs` 에 `ElemPageSpec` 한 개를 더합니다
   (영문 `key`, 한글 `label`, 한 줄 `summary`, 별칭, 이 형식 전용 줄 `fieldTags`, 필수 필드 `requiredFields`,
   대사 필요 여부 `needsBeats`, 그림 필요 여부 `needsFigure`).
   이렇게 하면 원고 검사(필수 줄·오류 안내)가 자동으로 따라옵니다.
2. 이 폴더에 `elem_page_이름.dart` 를 만들고 `Widget buildElemPageXxx(ElemPageContext c)` 를 씁니다.
   - `c.board()` 왼쪽 칠판, `c.chat()` 오른쪽 호롱 대화, `c.figure` 그림, `c.field('질문')` 형식 전용 내용.
   - 애니메이션은 `elem_page_motion.dart` 의 `ElemAppear`, `ElemChatMessage` 를 가져다 씁니다.
   - 그림 카드·크게 보기는 `elem_page_infographic.dart` 의 `ElemFigureCard`, `showElemFigureZoom` 을 씁니다.
   - 터치·등장 순간에는 `ElemPageSfx.play(...)` 를 부릅니다.
3. `elem_page_registry.dart` 의 `_builders` 에 `ElemPageTypes.xxx: buildElemPageXxx` 한 줄을 더합니다.
4. 이 README 의 「한눈에 고르기」 표와 문법 한 칸을 더합니다.
5. `dart run tool/sync_elem_concepts.dart` 로 원고 검사, 변경한 파일만 `flutter analyze`.

## 파일 지도
| 파일 | 역할 |
|---|---|
| `elem_page_template.dart` | 템플릿이 받는 재료 `ElemPageContext`, 함수 모양 |
| `elem_page_registry.dart` | 형식 이름 → 템플릿 연결(없으면 dialogue) |
| `elem_page_intro.dart` / `_dialogue` / `_infographic` / `_compare` | 형식별 화면 |
| `elem_page_motion.dart` | 페이지 전환·나타나기·채팅 메시지 애니메이션 |
| `elem_page_sfx.dart` | 효과음 중앙 호출구(기본 무음) |
| `domain/elem_page_types.dart` | 형식 목록·필수 규칙(원고 검사에도 사용) |