/// 밀도·부력 단원의 생성형 문항이 쓰는 숫자·표 글자 만들기.
///
/// 소수 둘째 자리까지 쓰고 뒤의 0은 뗀다(`2.50` → `2.5`, `10.00` → `10`).
String fluidN(num x) {
  var s = x.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
  }
  return s;
}

/// 밀도 표기: 정수값이면 소수 첫째 자리까지(`1.0`, `9.0`), 아니면 [fluidN].
String fluidNd(num x) =>
    (x - x.round()).abs() < 1e-9 ? x.toStringAsFixed(1) : fluidN(x);

/// 소수 둘째 자리로 쓰고, 딱 떨어지지 않으면 「약」을 붙인다.
String fluidApprox(num x) {
  final r = double.parse(x.toStringAsFixed(2));
  return (r - x).abs() < 1e-9 ? fluidN(r) : '약 ${fluidN(r)}';
}

/// 지문 안에 글로 넣는 표(도형 위젯 없이). 칸은 ` | `, 줄은 줄바꿈으로 나눈다.
String fluidTable(List<String> headers, List<List<String>> rows) =>
    [headers, ...rows].map((r) => r.join(' | ')).join('\n');

/// 인덱스 변수 값 목록 0..n-1.
List<Object> fluidIndexes(int n) => [for (var i = 0; i < n; i++) i];
