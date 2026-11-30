import 'dart:math';

/// 화면에 붙이는 보기 번호.
const String kNonfictionChoiceMarks = '①②③④⑤';

final RegExp _choiceRefToken = RegExp(r'\{([①②③④⑤]+)(?:\|([^}]*))?\}');

/// 보기를 새로 섞는다. 반환값 `order[화면 칸] = 원고 보기 번호`.
List<int> nonfictionShuffledOrder(int length, Random random) =>
    List<int>.generate(length, (i) => i)..shuffle(random);

/// [order]가 0..length-1의 올바른 순서인지. 아니면 원고 순서를 쓴다.
List<int> nonfictionSafeOrder(List<int>? order, int length) {
  final identity = List<int>.generate(length, (i) => i);
  if (order == null || order.length != length) return identity;
  final sorted = [...order]..sort();
  for (var i = 0; i < length; i++) {
    if (sorted[i] != i) return identity;
  }
  return order;
}

/// 화면 칸 [display](0부터)의 번호 표시.
String nonfictionChoiceMark(int display) =>
    display >= 0 && display < kNonfictionChoiceMarks.length
        ? kNonfictionChoiceMarks[display]
        : '?';

/// 해설 속 `{④|는}`·`{①③|은}` 자리표를 화면 번호로 바꾼다.
///
/// [order]는 `order[화면 칸] = 원고 보기 번호`. 조사는 바뀐 번호의 받침에 맞춘다
/// (①일·③삼은 받침 있음, ②이·④사·⑤오는 없음, ①일은 ㄹ받침이라 「로」).
/// 자리표가 없는 예전 글은 그대로 둔다.
String nonfictionRenderChoiceRefs(String text, List<int> order) {
  if (!text.contains('{')) return text;
  return text.replaceAllMapped(_choiceRefToken, (match) {
    final displays = <int>[
      for (final unit in match.group(1)!.split(''))
        _displayOf(kNonfictionChoiceMarks.indexOf(unit), order),
    ]..sort();
    final marks = displays.map(nonfictionChoiceMark).join();
    final particle = match.group(2) ?? '';
    return marks + nonfictionParticleAfterMark(displays.last, particle);
  });
}

int _displayOf(int original, List<int> order) {
  final display = order.indexOf(original);
  return display < 0 ? original : display;
}

/// 화면 칸 [display] 번호 뒤에 붙는 조사를 받침에 맞게 고른다.
String nonfictionParticleAfterMark(int display, String particle) {
  if (particle.isEmpty) return '';
  final number = display + 1;
  final batchim = number == 1 || number == 3;
  final rieul = number == 1;
  return switch (particle) {
    '은' || '는' => batchim ? '은' : '는',
    '이' || '가' => batchim ? '이' : '가',
    '을' || '를' => batchim ? '을' : '를',
    '과' || '와' => batchim ? '과' : '와',
    '으로' || '로' => batchim && !rieul ? '으로' : '로',
    _ => particle,
  };
}
