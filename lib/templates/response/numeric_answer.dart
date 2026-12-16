/// 수치 입력 읽기: 정수 · 소수 · 분수(6/4) · 대분수(1 1/2) · 뒤에 붙은 단위(3 cm).
///
/// 공용 답변 대응 모듈([ResponseEngine])의 수치 입력 대응이 쓴다. 화면은 몰라도 된다.
library;

/// 읽어 낸 수와 단위.
class NumericValue {
  const NumericValue(this.value, this.unit, this.raw);

  final double value;

  /// 수 뒤에 붙은 단위(공백 제거). 없으면 빈 문자열.
  final String unit;

  /// 학생이 쓴 글 그대로(앞뒤 공백 제거).
  final String raw;

  bool get hasUnit => unit.isNotEmpty;

  /// 같은 값인지(6/4 = 1.5 = 3/2). 상대 오차 [tolerance] 안이면 같다고 본다.
  bool sameValue(double other, {double tolerance = 1e-9}) {
    final scale = other.abs() < 1 ? 1.0 : other.abs();
    return (value - other).abs() <= tolerance * scale;
  }

  static final RegExp _re = RegExp(
    r'^([+-]?)\s*(?:(\d+)\s+)?(\d+(?:\.\d+)?|\.\d+)(?:\s*/\s*(\d+(?:\.\d+)?))?\s*(.*)$',
  );

  /// 읽을 수 없으면 null.
  static NumericValue? parse(String input) {
    final raw = input.trim();
    final s = raw.replaceAll('−', '-').replaceAll('－', '-').replaceAll(',', '');
    if (s.isEmpty) return null;
    final m = _re.firstMatch(s);
    if (m == null) return null;
    final sign = m.group(1) == '-' ? -1.0 : 1.0;
    final whole = m.group(2);
    final top = double.parse(m.group(3)!.startsWith('.') ? '0${m.group(3)}' : m.group(3)!);
    final den = m.group(4);
    final unit = (m.group(5) ?? '').replaceAll(' ', '');
    // 단위는 숫자로 시작하지 않는다(「1 5」 같은 글은 읽지 않는다).
    if (unit.isNotEmpty && RegExp(r'^[\d./]').hasMatch(unit)) return null;
    double v;
    if (den != null) {
      final d = double.parse(den);
      if (d == 0) return null;
      v = top / d;
      if (whole != null) v += double.parse(whole);
    } else {
      if (whole != null) return null;
      v = top;
    }
    return NumericValue(sign * v, unit, raw);
  }
}

/// 단위 비교용 정리: 공백 · 대소문자 · 제곱 표기(m^2 = m²) 차이를 없앤다.
String normalizeUnit(String unit) =>
    unit.replaceAll(' ', '').toLowerCase().replaceAll('^2', '²').replaceAll('^3', '³');
