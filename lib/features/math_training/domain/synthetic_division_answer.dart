/// 조립제법 순차 입력.
/// 정답 포맷: `syn:3,5,-2` (쉼표 구분 정수, 부호 허용)
class SyntheticDivisionAnswerInput {
  List<String> slots = [];
  int activeIndex = 0;

  int get slotCount => slots.length;

  void configure(int count) {
    if (count < 1) count = 1;
    if (slots.length == count) return;
    slots = List.filled(count, '');
    activeIndex = 0;
  }

  void ensureConfiguredFromExpected(String expectedAnswer) {
    final n = parseSyntheticExpected(expectedAnswer)?.length ?? 0;
    if (n > 0) configure(n);
  }

  bool get isComplete {
    if (slots.isEmpty) return false;
    for (final s in slots) {
      if (s.isEmpty || s == '-' || int.tryParse(s) == null) return false;
    }
    return true;
  }

  String get activeValue =>
      slots.isEmpty ? '' : slots[activeIndex.clamp(0, slots.length - 1)];

  void selectIndex(int i) {
    if (slots.isEmpty) return;
    activeIndex = i.clamp(0, slots.length - 1);
  }

  void appendDigit(String digit) {
    if (slots.isEmpty) return;
    final i = activeIndex.clamp(0, slots.length - 1);
    slots[i] = '${slots[i]}$digit';
  }

  void toggleSign() {
    if (slots.isEmpty) return;
    final i = activeIndex.clamp(0, slots.length - 1);
    slots[i] = _toggleSigned(slots[i]);
  }

  void backspace() {
    if (slots.isEmpty) return;
    final i = activeIndex.clamp(0, slots.length - 1);
    final s = slots[i];
    if (s.isNotEmpty) {
      slots[i] = s.substring(0, s.length - 1);
    } else if (i > 0) {
      activeIndex = i - 1;
    }
  }

  void clear() {
    if (slots.isEmpty) return;
    slots = List.filled(slots.length, '');
    activeIndex = 0;
  }

  void replaceActive(String value) {
    if (slots.isEmpty) return;
    final i = activeIndex.clamp(0, slots.length - 1);
    slots[i] = value;
  }

  /// 활성 칸에 정수 반영 후 다음 칸으로 (마지막이면 유지)
  void setActiveAndAdvance(String value) {
    if (slots.isEmpty) return;
    final i = activeIndex.clamp(0, slots.length - 1);
    slots[i] = value;
    if (i < slots.length - 1) {
      activeIndex = i + 1;
    }
  }

  String get combined {
    if (!isComplete) return '';
    final nums = <int>[];
    for (final s in slots) {
      final n = int.tryParse(s);
      if (n == null) return '';
      nums.add(n);
    }
    return formatSyntheticAnswer(nums);
  }

  String? get incompleteWarningMessage {
    if (slots.isEmpty) return '입력 칸을 준비 중입니다.';
    for (var i = 0; i < slots.length; i++) {
      final s = slots[i];
      if (s.isEmpty || s == '-' || int.tryParse(s) == null) {
        return '${i + 1}번째 칸에 수를 입력해 주세요.';
      }
    }
    return null;
  }

  SyntheticDivisionAnswerInput copy() {
    final c = SyntheticDivisionAnswerInput();
    c.slots = List<String>.from(slots);
    c.activeIndex = activeIndex;
    return c;
  }

  /// 필기 인식: 활성 칸 교체 후 다음 칸으로 이동
  SyntheticDivisionAnswerInput applyInkRecognition(String recognized) {
    final next = copy();
    final normalized = recognized.trim().replaceAll(' ', '');
    if (normalized.isEmpty || next.slots.isEmpty) return next;

    // 전체 syn: 한 번에
    final full = parseSyntheticExpected(normalized);
    if (full != null && full.length == next.slots.length) {
      next.slots = [for (final n in full) '$n'];
      next.activeIndex = next.slots.length - 1;
      return next;
    }

    final signed = RegExp(r'^-?\d+$').firstMatch(normalized);
    if (signed != null) {
      next.setActiveAndAdvance(signed.group(0)!);
      return next;
    }

    // 숫자·부호만 추출
    final m = RegExp(r'-?\d+').firstMatch(normalized);
    if (m != null) {
      next.setActiveAndAdvance(m.group(0)!);
    }
    return next;
  }

  static String _toggleSigned(String value) {
    if (value.isEmpty) return '-';
    if (value == '-') return '';
    if (value.startsWith('-')) return value.substring(1);
    return '-$value';
  }
}

String formatSyntheticAnswer(List<int> values) =>
    'syn:${values.join(',')}';

List<int>? parseSyntheticExpected(String raw) {
  final t = raw.trim();
  if (!t.startsWith('syn:')) return null;
  final body = t.substring(4).trim();
  if (body.isEmpty) return null;
  final parts = body.split(RegExp(r'[,，\s]+'));
  final out = <int>[];
  for (final p in parts) {
    if (p.isEmpty) continue;
    final n = int.tryParse(p);
    if (n == null) return null;
    out.add(n);
  }
  return out.isEmpty ? null : out;
}

bool syntheticAnswersEqual(String expected, String user) {
  final e = parseSyntheticExpected(expected);
  final u = parseSyntheticExpected(user);
  if (e == null || u == null) return false;
  if (e.length != u.length) return false;
  for (var i = 0; i < e.length; i++) {
    if (e[i] != u[i]) return false;
  }
  return true;
}

bool needsSyntheticSequentialInput(String levelId, String expectedAnswer) {
  // H-POLY: 조립 과정 칸 · 나머지정리2(일차 나머지 m,n) 등 syn: 형식
  if (!levelId.startsWith('H-POLY-')) return false;
  return expectedAnswer.trim().startsWith('syn:');
}

/// 조립제법: coeffs 내림차순 [최고차 … 상수], (x − r)
/// 반환: 아래 행 (몫 계수 + 나머지), 길이 = coeffs.length
List<int> syntheticBottomRow(List<int> coeffs, int r) {
  if (coeffs.isEmpty) return const [];
  final out = <int>[];
  var acc = coeffs.first;
  out.add(acc);
  for (var i = 1; i < coeffs.length; i++) {
    acc = coeffs[i] + r * acc;
    out.add(acc);
  }
  return out;
}

/// 아래 행에서 「내려쓰기」를 제외한 합으로 채워지는 칸들 (과정 중 합)
List<int> syntheticSumEntries(List<int> coeffs, int r) {
  final bottom = syntheticBottomRow(coeffs, r);
  if (bottom.length <= 1) return const [];
  return bottom.sublist(1);
}
