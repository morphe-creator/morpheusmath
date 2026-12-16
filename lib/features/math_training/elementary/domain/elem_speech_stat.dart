/// 통계(고3 확률과 통계) 기호를 읽는 말로 바꾼다. [elemSpeechText]가 앞부분에서 한 번 부른다.
///
/// - 표본평균 `X̄` · `x̄` → 「엑스 바」, 표준편차 `σ` → 「시그마」
/// - 절댓값 `|Z|` · `|X̄ − 50|` → 「Z의 절댓값」 · 「X̄ − 50의 절댓값」
/// - `E(X)` · `V(X)` · `σ(X)` → 「X의 기댓값」 · 「X의 분산」 · 「X의 표준편차」, `B(n, p)` · `N(m, σ²)`는 「이항분포 B」 · 「정규분포 N」
/// 통계 기호가 없는 글은 그대로 둔다(다른 단원의 읽기를 바꾸지 않는다).
library;

final RegExp _hasStat = RegExp('[σ\u0304]|[EV]\\([^()]*\\)|[BN]\\([^()]*,[^()]*\\)|\\|Z\\||정규분포|표본평균|신뢰구간|신뢰도|확률변수|표준편차|분산|기댓값');

String elemStatSpoken(String s) {
  if (!_hasStat.hasMatch(s)) return s;
  var t = s;
  t = t.replaceAllMapped(RegExp(r'\|([^|]{1,40})\|'), (m) => ' ${m[1]}의 절댓값 ');
  t = t.replaceAllMapped(RegExp(r'([EV])\(([^()]{1,20})\)'), (m) => ' ${m[2]}의 ${m[1] == 'E' ? '기댓값' : '분산'} ');
  t = t.replaceAllMapped(RegExp(r'σ\(([^()]{1,20})\)'), (m) => ' ${m[1]}의 표준편차 ');
  t = t.replaceAll('X\u0304', ' 엑스 바 ').replaceAll('x\u0304', ' 엑스 바 ').replaceAll('\u0304', ' 바 ');
  t = t.replaceAll('σ', ' 시그마 ');
  t = t.replaceAllMapped(RegExp(r'(?<![A-Za-z])B\('), (m) => '이항분포 B(');
  t = t.replaceAllMapped(RegExp(r'(?<![A-Za-z])N\('), (m) => '정규분포 N(');
  t = t.replaceAll('이항분포 이항분포', '이항분포').replaceAll('정규분포 정규분포', '정규분포');
  return t.replaceAll(RegExp(r' {2,}'), ' ');
}
