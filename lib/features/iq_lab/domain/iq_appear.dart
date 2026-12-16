import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';

/// 화면에 실제로 달라 보이는 속성만으로 도형 지문을 만든다.
///
/// - 원·정사각형·마름모는 정사각 칸 안에서 회전·좌우반전이 보이지 않는다.
/// - 세모·화살은 화면에서 실제로 가리키는 방향만 비교한다.
/// - L자 도형은 회전과 좌우 반전의 조합이 달라도 같은 모양이면 같은 키를 쓴다.
/// - mark는 0이 아니면 가운데 점으로만 그려지므로 1 이상은 같다.
String iqGlyphAppearKey(IqGlyph? glyph) {
  if (glyph == null) return '.';
  final mark = glyph.mark == 0 ? 0 : 1;
  final fill = glyph.fill;
  final shape = glyph.shape;
  switch (shape) {
    case 'circle':
    case 'square':
    case 'diamond':
      return '$shape:$fill:0:0:$mark';
    case 'triangle':
    case 'arrow':
      final dir = _pointyDirection(glyph.turns, glyph.mirrored);
      return '$shape:$fill:$dir:0:$mark';
    case 'lblock':
      final corner = _lBlockCorner(glyph.turns, glyph.mirrored);
      return '$shape:$fill:$corner:0:$mark';
    default:
      return '$shape:$fill:${glyph.turns % 4}:${glyph.mirrored ? 1 : 0}:$mark';
  }
}

/// 위=0, 오른=1, 아래=2, 왼=3.
/// 회전한 뒤 화면 기준 좌우 반전을 적용하므로, 반전 상태에서는 방향이 반대로 돈다.
int _pointyDirection(int turns, bool mirrored) {
  final normalized = turns % 4;
  return mirrored ? (4 - normalized) % 4 : normalized;
}

/// 기본 L자는 └ 모양이다. 반환값은 └, ┌, ┐, ┘ 순서의 화면 모양이다.
int _lBlockCorner(int turns, bool mirrored) {
  final normalized = turns % 4;
  return mirrored ? (3 - normalized) % 4 : normalized;
}

bool iqGlyphLooksSame(IqGlyph? a, IqGlyph? b) =>
    iqGlyphAppearKey(a) == iqGlyphAppearKey(b);

String iqVisualAppearKey(IqVisualSpec? spec) {
  if (spec == null) return '';
  final cells = spec.cells.map(iqGlyphAppearKey).join(',');
  return '${spec.kind}:${spec.columns}:${spec.promptIndex ?? -1}:${spec.foldAxis ?? ''}:$cells';
}

/// 수험자에게 보이는 보기 네 칸의 지문.
List<String> iqChoiceAppearKeys(IqItem item) {
  if (item.choiceVisuals != null &&
      item.choiceVisuals!.length == item.choices.length) {
    return [
      for (var i = 0; i < item.choices.length; i++)
        item.usesSlotLabels
            ? iqVisualAppearKey(item.choiceVisuals![i])
            : '${item.choices[i]}|${iqVisualAppearKey(item.choiceVisuals![i])}',
    ];
  }
  if (item.typeId == 'odd_one' && item.visual != null) {
    return [for (final cell in item.visual!.cells) iqGlyphAppearKey(cell)];
  }
  return List<String>.from(item.choices);
}

bool iqHasDuplicateChoices(IqItem item) {
  if (item.typeId == 'odd_one') {
    return !iqOddOneHasUniqueVisibleAnswer(item);
  }
  final keys = iqChoiceAppearKeys(item);
  if (keys.length < 2) return false;
  return keys.toSet().length != keys.length;
}

/// 다른 것 찾기는 세 칸이 같아 보이는 것이 정상이다.
/// 불량은 정답 칸이 화면에서 유일하지 않은 경우(회전만 다른 원 등)다.
bool iqOddOneHasUniqueVisibleAnswer(IqItem item) {
  final cells = item.visual?.cells;
  if (cells == null || cells.length != item.choices.length) return false;
  if (item.answerIndex < 0 || item.answerIndex >= cells.length) return false;
  final keys = [for (final cell in cells) iqGlyphAppearKey(cell)];
  final ans = keys[item.answerIndex];
  return keys.where((k) => k == ans).length == 1;
}

/// raw 키가 다른데 화면에서는 같은 보기 쌍이 있으면 true.
bool iqHasHiddenAttributeCollision(IqItem item) {
  if (item.choiceVisuals == null ||
      item.choiceVisuals!.length != item.choices.length) {
    if (item.typeId == 'odd_one' && item.visual != null) {
      final cells = item.visual!.cells;
      if (item.answerIndex >= 0 && item.answerIndex < cells.length) {
        final ans = cells[item.answerIndex];
        for (var i = 0; i < cells.length; i++) {
          if (i == item.answerIndex) continue;
          final other = cells[i];
          if (ans == null || other == null) continue;
          if (ans.key != other.key && iqGlyphLooksSame(ans, other)) return true;
        }
      }
    }
    return false;
  }
  for (var i = 0; i < item.choiceVisuals!.length; i++) {
    for (var j = i + 1; j < item.choiceVisuals!.length; j++) {
      final a = item.choiceVisuals![i];
      final b = item.choiceVisuals![j];
      if (a == null || b == null) continue;
      if (iqVisualAppearKey(a) == iqVisualAppearKey(b) && a.key != b.key) {
        return true;
      }
    }
  }
  return false;
}
