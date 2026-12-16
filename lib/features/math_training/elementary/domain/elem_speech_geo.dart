/// 기하(고3) 벡터 기호를 읽는 말로 바꾼다. [elemSpeechText]가 앞부분에서 한 번 부른다.
///
/// - `a⃗` · `AB⃗`(글자 뒤 화살표 결합 문자 U+20D7) → 「벡터 a」 · 「벡터 AB」
/// - 영벡터 `0⃗` → 「영벡터」
/// - 크기 `|a⃗|` → 「벡터 a의 크기」, 내적 `a⃗ · b⃗` → 「벡터 a, 벡터 b의 내적」
/// 벡터 기호가 없는 글은 그대로 둔다(다른 단원의 읽기를 바꾸지 않는다).
library;

const String _arrow = '\u20D7';
const String _name = r'([A-Z]{1,2}|[a-z])';

String elemGeoSpoken(String s) {
  if (!s.contains(_arrow)) return s;
  var t = s.replaceAll('0$_arrow', ' 영벡터 ');
  t = t.replaceAllMapped(RegExp('\\|$_name$_arrow\\|'), (m) => ' 벡터 ${m[1]}의 크기 ');
  t = t.replaceAllMapped(RegExp('$_name$_arrow · $_name$_arrow'), (m) => ' 벡터 ${m[1]}, 벡터 ${m[2]}의 내적 ');
  t = t.replaceAllMapped(RegExp('$_name$_arrow'), (m) => ' 벡터 ${m[1]} ');
  return t.replaceAll(RegExp(r' {2,}'), ' ');
}
