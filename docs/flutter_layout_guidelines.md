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
