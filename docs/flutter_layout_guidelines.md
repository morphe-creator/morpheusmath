# Flutter 레이아웃 가이드라인 (RenderBox / 팝업 / 버튼)

`RenderBox was not laid out`, 팝업이 안 보이거나, 버튼이 화면 가로로 늘어나는 문제를 막는 프로젝트 규칙입니다.

구현 헬퍼: `lib/core/layout/overflow_safe.dart`  
관련 버튼: `lib/core/widgets/star_burst_button.dart`

---

## 1. 절대 하지 말 것

| 금지 | 이유 |
|------|------|
| `IntrinsicHeight` / `IntrinsicWidth` 안에 `LayoutBuilder` / `StarBurstButton` | LayoutBuilder는 intrinsic 크기를 계산하지 못함 → 레이아웃 예외 |
| Dialog 안 `Column` + `Expanded` 만 두고 높이 상한 없음 | 높이가 unbounded → Expanded 실패 |
| loose 제약에서 `width: double.infinity` / 무조건 `maxWidth` 채우기 | 인트로 시작 버튼처럼 가로 풀폭 |
| `ListView`를 높이 없는 `Column`에 `shrinkWrap: false`로 배치 | vertical unbounded |
| `Row`에 긴 `Text`를 `Expanded` 없이 배치 | 가로 overflow |

---

## 2. Dialog / 팝업 표준 패턴

프로젝트 기본값은 중앙 팝업입니다. 사용자가 하단에서 올라오는 방식을 명시적으로 요구한 경우에만 `showModalBottomSheet`를 사용합니다. 특히 설정, 안내, 짧은 선택 창은 중앙 `Dialog`를 우선하며, 팝업 안의 내용은 화면 높이에 맞춘 `maxHeight`와 `Flexible` 또는 `SingleChildScrollView`로 오버플로우를 방지합니다.

### A. 옵션 선택형 (내용이 짧거나 중간)

```dart
Dialog(
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: 480,
      maxHeight: MediaQuery.sizeOf(context).height * 0.88,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min, // 중요
      children: [
        header,
        Flexible( // Expanded 대신 Flexible → 짧으면 축소
          child: SingleChildScrollView(child: body),
        ),
        footer,
      ],
    ),
  ),
);
```

또는 `SafeDialogColumn(header: ..., body: ..., footer: ...)`.

### B. 단어 목록 등 리스트형 (스크롤 목록이 핵심)

**고정 높이**를 줘 Column + Expanded가 항상 유계(bounded)가 되게 합니다.

```dart
SizedBox(
  width: (screenW - 40).clamp(280, 480),
  height: (screenH * 0.75).clamp(280, 640),
  child: Column(
    children: [
      header,
      Expanded(child: list),
      footer,
    ],
  ),
);
```

또는 `SafeListDialogShell(child: Column(...))`.

---

## 3. StarBurstButton 너비

| 의도 | 사용법 |
|------|--------|
| 내용만큼 (인트로 시작 등) | `StarBurstButton(...)` 기본 |
| Row/Expanded 칸을 채움 | `Expanded(child: StarBurstButton(expandWidth: true, ...))` |
| 최대 폭만 제한 | `ConstrainedBox(maxWidth: 280, child: StarBurstButton(expandWidth: true))` |

내부 정책: **tight width**(min≈max) 이거나 `expandWidth: true` 일 때만 가로를 채웁니다.  
Column 자식처럼 max만 넓은 loose 제약에서는 늘어나지 않습니다.

---

## 4. 단어학습 팝업 체크리스트

- [ ] 테마 선택 → `WordThemeLaunchDialog`: `mainAxisSize: min` + `Flexible` 스크롤
- [ ] 하단 버튼 행: **IntrinsicHeight 사용 안 함**
- [ ] 단어 확인 팝업: **고정 height** + `WordThemeWordList(expand: true)`
- [ ] `expand: true` 인 목록은 반드시 **유계 높이 부모** 안

---

## 5. 증상 → 원인 빠른 매핑

| 증상 | 의심 지점 |
|------|-----------|
| `RenderBox was not laid out` / `RenderPhysicalShape` | Dialog Column+Expanded, IntrinsicHeight+LayoutBuilder |
| 팝업이 안 보이거나 즉시 깨짐 | 위와 동일 (레이아웃 예외로 빌드 실패) |
| 버튼만 가로로 끝없이 김 | StarBurstButton / infinity width in loose Column |
| 가로 모드에서만 깨짐 | 고정 폭 SegmentedButton + Row, 짧은 세로 높이 |

---

## 6. 수정 후 확인

1. 세로·가로 회전 모두에서 인트로 **시작** 버튼 폭이 적당함
2. 단어학습 → 테마 탭 → 학습/테스트 팝업 표시
3. 팝업에서 **단어 확인** → 목록 스크롤·닫기
4. `flutter analyze` 해당 파일 무이슈

## 7. 화면 버튼·글자 대비 규칙 (공용 평가·학습소)

이 기준은 신규 화면과 수정하는 기존 화면에 적용한다. 특히 OX, 객관식, 해설 및 사회·과학·정보 공용 템플릿은 아래 조합을 기본으로 사용한다.

### 필수

- **밝은 베이지·아이보리·연한 색 바탕에 흰색 글자/아이콘을 쓰지 않는다.** 예: `#E7DCC8` + `#FFFFFF`는 **1.36:1**로 금지한다. 같은 베이지에 `#2A241C`를 쓰면 **11.31:1**이다.
- 버튼 글자·문제 본문·보기·해설·힌트·상태 문구의 대비는 실제 렌더링된 앞색과 뒷색 사이 **최소 4.5:1**이다. 프로젝트는 비활성 상태의 보이는 글자도 같은 기준으로 운영한다. 본문을 `opacity`로 일괄 낮추지 않는다.
- 흰색은 아래 진한 청록의 주요 동작, 또는 각각 대비를 확인한 짙은 상태 배지 안에서만 사용한다. 밝은 카드의 글자색은 시스템 라이트/다크 기본값에 맡기지 말고 **표면과 글자색을 함께 지정**한다.
- 선택/정답/오답을 **색으로만** 전달하지 않는다. `선택`, `정답`, `내 답`, `오답` 문구 중 해당하는 상태와 체크·테두리 같은 표식을 함께 둔다. 입력/확정 전에는 정답과 해설을 표시하지 않는다. 모의시험은 제출 뒤까지 공개하지 않는다.

### 권장색

| 상태 | 배경 | 글자 | 대비 |
|---|---|---|---:|
| 본문·기본 보기 | `#FFFBF4` | `#2A241C` | 14.89:1 |
| 베이지 카드·보조 버튼 | `#E7DCC8` | `#2A241C` | 11.31:1 |
| 주요 버튼 | `#1F4E5F` | `#FFFFFF` | 9.08:1 |
| 주요 버튼 누름 | `#163A47` | `#FFFFFF` | 12.14:1 |
| 선택 | `#E4EFF1` | `#1F4E5F` | 7.74:1 |
| 정답 | `#E5F2E9` | `#245638` | 7.39:1 |
| 오답 | `#FFEDE7` | `#86352A` | 7.24:1 |
| 비활성 버튼 | `#EDE5D6` | `#5A4E40` | 6.46:1 |

이미 쓰는 `EyChrome.filled()`·`EyChrome.outlined()`의 상태별 색을 우선 사용한다. 별도 표시색이 필요하면 표의 쌍을 함께 재사용하고, 새 색은 대비를 계산한 뒤 추가한다. 대비를 얹는 장식 테두리로 대신하지 않는다.

### 공용 평가 레이아웃과 검수

- 가로 화면 기본: 왼쪽 발문·표/그래프/사료, 오른쪽 보기·채점 후 해설. 자료가 길면 왼쪽 폭을 늘린다. 좁은 화면에서는 문제 → 보기 → 채점 해설 순서로 한 열에 둔다.
- OX의 문장은 통째로 먼저 읽히게 한다. 틀린 부분을 찾아야 할 때는 `X` 확정 뒤에 크게 줄바꿈되는 구절 보기 또는 명확한 강조로 제시한다. 보기 옆에 숫자·기호뿐 아니라 필요한 설명을 둔다.
- 좁은 화면, 가로 화면, 큰 글자, OS 라이트/다크에서 일반·눌림·선택·정답·오답·비활성 상태를 검사한다. 긴 보기는 줄바꿈하고, 글자를 과도하게 줄이거나 흰 글자 기본값을 그대로 물려받지 않는다.
- 참고: [W3C: 텍스트 최소 대비](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html), [W3C: 색상에만 의미를 의존하지 않기](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html).
