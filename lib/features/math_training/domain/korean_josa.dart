/// 수학 문제 글에 붙는 조사(을/를, 이/가, 은/는, 와/과, 으로/로)와
/// '-(으)면' 활용을 앞말의 받침에 맞춰 고릅니다.
///
/// 숫자·분수·단위는 소리 내어 읽는 대로 판단합니다.
/// - `10` 십(받침 ㅂ), `3` 삼(ㅁ), `2` 이(받침 없음), `7` 칠(ㄹ)
/// - `5/7` 칠분의 오 → 분자 `5` 기준
/// - `kg` 킬로그램(ㅁ), `L` 리터·`m` 미터(받침 없음)
library;

const _unitReadings = <String, String>{
  'kg': '램', 'g': '램', 'mg': '램',
  'km': '터', 'm': '터', 'cm': '터', 'mm': '터',
  'L': '터', 'mL': '터', 'l': '터', 'ml': '터',
  't': '톤', '%': '트', '°': '도',
};

/// 숫자 문자열(정수·소수)의 마지막 읽는 소리.
String _numberSound(String digits) {
  if (digits.contains('.')) {
    return _digitSound(digits[digits.length - 1]);
  }
  final n = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  var z = 0;
  for (var i = n.length - 1; i >= 0 && n[i] == '0'; i--) {
    z++;
  }
  if (z == 0 || z == n.length) return _digitSound(n[n.length - 1]);
  if (z == 1) return '십';
  if (z == 2) return '백';
  if (z == 3) return '천';
  if (z < 8) return '만';
  if (z < 12) return '억';
  return '조';
}

String _digitSound(String d) => const {
      '0': '영', '1': '일', '2': '이', '3': '삼', '4': '사',
      '5': '오', '6': '육', '7': '칠', '8': '팔', '9': '구',
    }[d] ??
    '이';

/// 앞말의 마지막 소리(한글 한 글자). 알 수 없으면 null.
String? koreanLastSound(String word) {
  final w = word.trimRight();
  if (w.isEmpty) return null;
  // 분수·대분수: 분자 기준
  final frac = RegExp(r'(\d+)/(\d+)$').firstMatch(w);
  if (frac != null) return _numberSound(frac.group(1)!);
  final unit = RegExp(r'(\d)\s?(kg|mg|km|cm|mm|mL|ml|g|m|L|l|t|%|°)$').firstMatch(w);
  if (unit != null) return _unitReadings[unit.group(2)!];
  final num = RegExp(r'\d+(?:\.\d+)?$').firstMatch(w);
  if (num != null) return _numberSound(num.group(0)!);
  final last = w[w.length - 1];
  final code = last.codeUnitAt(0);
  if (code >= 0xAC00 && code <= 0xD7A3) return last;
  final u = RegExp(r'(kg|mg|km|cm|mm|mL|ml|g|m|L|l|t|%|°)$').firstMatch(w);
  if (u != null) return _unitReadings[u.group(1)!];
  return null;
}

int _jong(String syllable) => (syllable.codeUnitAt(0) - 0xAC00) % 28;

/// 받침이 있으면 true, 없으면 false, 알 수 없으면 null.
bool? koreanHasBatchim(String word) {
  final s = koreanLastSound(word);
  if (s == null) return null;
  return _jong(s) != 0;
}

/// 받침이 ㄹ 인지 (으로/로, -(으)면 판단용).
bool koreanEndsWithRieul(String word) {
  final s = koreanLastSound(word);
  return s != null && _jong(s) == 8;
}

String _pick(String word, String withBatchim, String without) {
  final b = koreanHasBatchim(word);
  return '$word${b == false ? without : withBatchim}';
}

/// 사과 → 사과를, 조각 → 조각을
String eulReul(String word) => _pick(word, '을', '를');

/// 공 → 공이, 구슬 → 구슬이, 쪽지 → 쪽지가
String iGa(String word) => _pick(word, '이', '가');

/// 조각 → 조각은, 주스 → 주스는
String eunNeun(String word) => _pick(word, '은', '는');

/// 조각 → 조각과, 피자 → 피자와
String gwaWa(String word) => _pick(word, '과', '와');

/// 조각 → 조각으로, 3 → 3으로, 7 → 7로, L → L로
String euroRo(String word) {
  final b = koreanHasBatchim(word);
  if (b == false || koreanEndsWithRieul(word)) return '$word로';
  return '$word으로';
}

/// 동사 줄기에 '-(으)면': 먹 → 먹으면, 쓰 → 쓰면, 나누 → 나누면, 만들 → 만들면
String verbMyeon(String stem) {
  final b = koreanHasBatchim(stem);
  if (b == false || koreanEndsWithRieul(stem)) return '$stem면';
  return '$stem으면';
}

// ---------------------------------------------------------------------------
// 초등 문제 글 전체 다듬기: 템플릿이 조사를 고정해 둔 곳('조각를', '5 을', '공이(가)')을
// 앞말 받침에 맞게 고칩니다. 조사처럼 보이는 글자가 낱말 일부일 수 있는 경우는 건드리지 않도록
// 수·분수·수+단위·수+세는 말, 그리고 문장제에 쓰는 명사 목록 뒤에서만 고칩니다.
// ---------------------------------------------------------------------------

const _josaParticles = r'(으로|로|을|를|은|는|와|과|이|가)';
const _josaBoundary = r"""(?=$|[\s,.?!)\]·:'"~…])""";
const _counterWords = '개월|개|장|권|팩|자루|조각|판|통|명|마리|원|살|번|칸|묶음|상자|모둠|팀|병|'
    '봉지|송이|쪽|줄|층|대|켤레|그루|알|컵|배|등분|시간|분|초|일|주|달|년|도|점|쌍|걸음|바퀴|잔|곳|가지|조|억|만|천|백';
const _contextNouns = '조각|양|금액|무게|길이|부피|피자|케이크|사과|우유|연필|사탕|스티커|구슬|책|공|'
    '종이컵|지우개|학생|친구|리본|색종이|초콜릿|주스|밀가루|철사|동전|설탕|끈|나이|블록|수납함|상자|'
    '수조|서랍|아이스박스|벽돌|캔|화분|쪽지|용돈|종이|수박|음료|모둠|팀|팩|권|장|자루';

final _numberJosa = RegExp(
  r'(?<![\d/.A-Za-z])(\d+ \d+/\d+|\d+/\d+|\d+(?:\.\d+)?'
  r'(?:\s?(?:kg|mg|km|cm|mm|mL|g|m|L|%|°)|(?:' '$_counterWords' r'))?)'
  r'( ?)' '$_josaParticles$_josaBoundary',
);
final _nounJosa = RegExp(
  r'(?<![가-힣])(' '$_contextNouns' r')' '$_josaParticles$_josaBoundary',
);
final _altJosa = RegExp(
  r'([0-9A-Za-z가-힣/%°.]+)\s?(이\(가\)|가\(이\)|을\(를\)|를\(을\)|은\(는\)|는\(은\)|과\(와\)|와\(과\)|\(으\)로)',
);
final _wrongMyeon = RegExp(r'(쓰|나누|마시|따르|자르|모으|가르|그리|만들|지우|바꾸|고르|누르|부르)으면');

String _particleFor(String word, String p) {
  switch (p) {
    case '을':
    case '를':
      return eulReul(word).substring(word.length);
    case '이':
    case '가':
      return iGa(word).substring(word.length);
    case '은':
    case '는':
      return eunNeun(word).substring(word.length);
    case '와':
    case '과':
      return gwaWa(word).substring(word.length);
    case '으로':
    case '로':
      return euroRo(word).substring(word.length);
  }
  return p;
}

String _altParticle(String alt) {
  if (alt.startsWith('이') || alt.startsWith('가')) return '이';
  if (alt.startsWith('을') || alt.startsWith('를')) return '을';
  if (alt.startsWith('은') || alt.startsWith('는')) return '은';
  if (alt.startsWith('과') || alt.startsWith('와')) return '과';
  return '으로';
}

/// 초등 문제 글의 조사·활용을 앞말에 맞게 고친 글을 돌려줍니다.
/// 예: `피자 5/7조각를` → `피자 5/7조각을`, `0.8 를 15 배` → `0.8을 15 배`,
/// `빨간 공이(가)` → `빨간 공이`, `나누으면` → `나누면`
String fixKoreanJosa(String text) {
  if (text.isEmpty) return text;
  var t = text.replaceAllMapped(_altJosa, (m) {
    final w = m.group(1)!;
    return '$w${_particleFor(w, _altParticle(m.group(2)!))}';
  });
  t = t.replaceAllMapped(_wrongMyeon, (m) => '${m.group(1)}면');
  t = t.replaceAllMapped(_numberJosa, (m) {
    final w = m.group(1)!;
    return '$w${_particleFor(w, m.group(3)!)}';
  });
  t = t.replaceAllMapped(_nounJosa, (m) {
    final w = m.group(1)!;
    return '$w${_particleFor(w, m.group(2)!)}';
  });
  return t;
}
