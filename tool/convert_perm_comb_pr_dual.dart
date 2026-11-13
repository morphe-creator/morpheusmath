// Convert H-PE / H-CB monologue theory → dual; create H-PR dual theory.
// Run: dart run tool/convert_perm_comb_pr_dual.dart
import 'dart:io';

final root = Directory.current;
final data = Directory('${root.path}/lib/features/math_training/data');

String monoToDual(String mono) {
  mono = mono.trim();
  if (mono.startsWith('__DIAGRAM:')) return mono;
  final m = RegExp(r'【([^】]+)】\s*\n*(.*)', dotAll: true).firstMatch(mono);
  if (m == null) {
    final lines = mono.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final left = lines.isEmpty ? mono : lines.first;
    return '<<<LEFT>>>\n$left\n<<<RIGHT>>>\n$mono';
  }
  final title = m.group(1)!;
  final body = (m.group(2) ?? '').trim();
  final bodyLines = body.split('\n');
  final key = <String>[];
  for (final line in bodyLines) {
    if (key.length >= 10) break;
    if (line.trim().isEmpty && key.length >= 4) break;
    key.add(line);
  }
  final left = '【$title】\n${key.join('\n')}'.trim();
  final rest = bodyLines.skip(key.length).join('\n').trim();
  var right = rest.length > 20 ? rest : body;
  if (right.isEmpty) right = body.isEmpty ? left : body;
  return '<<<LEFT>>>\n$left\n<<<RIGHT>>>\n$right';
}

String dartEscape(String s) => s
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll('\r\n', '\n')
    .replaceAll('\n', r'\n')
    .replaceAll(r'$', r'\$');

List<String> parseListItems(String body) {
  final items = <String>[];
  var i = 0;
  final n = body.length;
  while (i < n) {
    while (i < n && ' \t\n\r,'.contains(body[i])) {
      i++;
    }
    if (i >= n) break;
    final parts = <String>[];
    while (i < n) {
      while (i < n && ' \t\n\r+'.contains(body[i])) {
        i++;
      }
      if (i >= n || body[i] == ',') break;
      if (body[i] != "'") break;
      i++;
      final s = StringBuffer();
      while (i < n) {
        if (body[i] == r'\' && i + 1 < n) {
          final nxt = body[i + 1];
          if (nxt == 'n') {
            s.write('\n');
            i += 2;
            continue;
          }
          if (nxt == "'") {
            s.write("'");
            i += 2;
            continue;
          }
          if (nxt == r'\') {
            s.write(r'\');
            i += 2;
            continue;
          }
          if (nxt == r'$') {
            s.write(r'$');
            i += 2;
            continue;
          }
          s.write(body[i]);
          i++;
          continue;
        }
        if (body[i] == "'") {
          i++;
          break;
        }
        s.write(body[i]);
        i++;
      }
      parts.add(s.toString());
    }
    if (parts.isNotEmpty) items.add(parts.join());
  }
  return items;
}

List<(String, List<String>)> extractConstLists(String src, String prefix) {
  // static const pe01 = <String>[ ... ];
  final re = RegExp(
    r'static const (' + prefix + r'\d+) = <String>\[(.*?)\];',
    dotAll: true,
  );
  final out = <(String, List<String>)>[];
  for (final m in re.allMatches(src)) {
    out.add((m.group(1)!, parseListItems(m.group(2)!)));
  }
  return out;
}

void convertPe() {
  final path = File('${data.path}/high_permutation_theory_pages.dart');
  final src = path.readAsStringSync();
  final lists = extractConstLists(src, 'pe');
  if (lists.length != 16) {
    stderr.writeln('PE lists: ${lists.map((e) => e.$1).toList()}');
    exit(1);
  }

  // Keep header titles from original switch via regex
  final titleMatches = RegExp(
    r"'H-PE-(\d+)' => '([^']+)'",
  ).allMatches(src);
  final titles = <int, String>{};
  for (final m in titleMatches) {
    titles[int.parse(m.group(1)!)] = m.group(2)!;
  }

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 순열(H-PE-01~16) 개념 정리 — dual.')
    ..writeln('///')
    ..writeln('/// 연결: 합·곱(H-PR) → nPr → 조건·원·중복·응용·확률.')
    ..writeln('class HighPermutationTheoryPages {')
    ..writeln('  HighPermutationTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-PE-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(5));')
    ..writeln('    return n != null && n >= 1 && n <= 16;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) => switch (levelId) {');
  for (var i = 1; i <= 16; i++) {
    final id = 'H-PE-${i.toString().padLeft(2, '0')}';
    final t = titles[i] ?? '순열$i — 개념 정리';
    b.writeln("        '$id' => '$t',");
  }
  b
    ..writeln("        _ => '순열 — 개념 정리',")
    ..writeln('      };')
    ..writeln()
    ..writeln(
        '  static List<String> pagesFor(String levelId) => switch (levelId) {');
  for (var i = 1; i <= 16; i++) {
    final id = 'H-PE-${i.toString().padLeft(2, '0')}';
    final key = 'pe${i.toString().padLeft(2, '0')}';
    b.writeln("        '$id' => $key,");
  }
  b
    ..writeln('        _ => const [],')
    ..writeln('      };')
    ..writeln();

  for (final (name, pages) in lists) {
    // name like pe01
    final num = int.parse(RegExp(r'\d+').firstMatch(name)!.group(0)!);
    final key = 'pe${num.toString().padLeft(2, '0')}';
    b
      ..writeln('  // ── H-PE-${num.toString().padLeft(2, '0')} ──')
      ..writeln('  static final $key = <String>[');
    for (final p in pages) {
      b.writeln("    '${dartEscape(monoToDual(p))}',");
    }
    b
      ..writeln('  ];')
      ..writeln();
  }
  b.writeln('}');
  path.writeAsStringSync(b.toString());
  stdout.writeln('wrote PE ${lists.length}');
}

void convertCb() {
  final path = File('${data.path}/high_combination_theory_pages.dart');
  final src = path.readAsStringSync();
  final lists = extractConstLists(src, 'cb');
  if (lists.length != 13) {
    stderr.writeln('CB lists: ${lists.map((e) => e.$1).toList()}');
    exit(1);
  }

  final titleMatches = RegExp(
    r"'H-CB-(\d+)' => '([^']+)'",
  ).allMatches(src);
  final titles = <int, String>{};
  for (final m in titleMatches) {
    titles[int.parse(m.group(1)!)] = m.group(2)!;
  }

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 조합(H-CB-01~13) 개념 정리 — dual.')
    ..writeln('///')
    ..writeln('/// 연결: 순열 nPr → nCr → 조건·중복·응용·이항·확률.')
    ..writeln('class HighCombinationTheoryPages {')
    ..writeln('  HighCombinationTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-CB-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(5));')
    ..writeln('    return n != null && n >= 1 && n <= 13;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) => switch (levelId) {');
  for (var i = 1; i <= 13; i++) {
    final id = 'H-CB-${i.toString().padLeft(2, '0')}';
    final t = titles[i] ?? '조합$i — 개념 정리';
    b.writeln("        '$id' => '$t',");
  }
  b
    ..writeln("        _ => '조합 — 개념 정리',")
    ..writeln('      };')
    ..writeln()
    ..writeln(
        '  static List<String> pagesFor(String levelId) => switch (levelId) {');
  for (var i = 1; i <= 13; i++) {
    final id = 'H-CB-${i.toString().padLeft(2, '0')}';
    final key = 'cb${i.toString().padLeft(2, '0')}';
    b.writeln("        '$id' => $key,");
  }
  b
    ..writeln('        _ => const [],')
    ..writeln('      };')
    ..writeln();

  for (final (name, pages) in lists) {
    final num = int.parse(RegExp(r'\d+').firstMatch(name)!.group(0)!);
    final key = 'cb${num.toString().padLeft(2, '0')}';
    b
      ..writeln('  // ── H-CB-${num.toString().padLeft(2, '0')} ──')
      ..writeln('  static final $key = <String>[');
    for (final p in pages) {
      b.writeln("    '${dartEscape(monoToDual(p))}',");
    }
    b
      ..writeln('  ];')
      ..writeln();
  }
  b.writeln('}');
  path.writeAsStringSync(b.toString());
  stdout.writeln('wrote CB ${lists.length}');
}

String dual(String left, String right) =>
    '<<<LEFT>>>\n${left.trim()}\n<<<RIGHT>>>\n${right.trim()}';

void writePr() {
  // Build dual pages for H-PR-01~11
  final pr = <int, List<String>>{};

  // 01 합·곱 기본
  pr[1] = [
    dual(
      '【합·곱의 법칙】\n'
      '합 (또는 · 택일)\n'
      '  → 더한다\n'
      '곱 (그리고 · 연속)\n'
      '  → 곱한다',
      '동시에 안 일어나면 합.\n'
      '단계로 이어지면 곱.\n\n'
      '예) 버스 3 또는 기차 5 → 3+5\n'
      '예) A→B 3, B→C 4 → 3×4',
    ),
    dual(
      '【길찾기】\n'
      '구간 안: 곱\n'
      '갈래 사이: 합\n\n'
      'A ── B ── C',
      '한 경로 A→B→C:\n'
      '  (A→B)×(B→C)\n'
      '두 경로 중 하나:\n'
      '  경로1 + 경로2\n\n'
      '그림과 가짓수를 맞춰 검산.',
    ),
    dual(
      '【왕복 · 대칭】\n'
      '같은 길 왕복\n'
      '  B→C = C→B\n'
      '  A→B = B→A\n\n'
      '(일방 명시 시 예외)',
      '예) A↔B 2, B↔C 3\n'
      '  A→B→C→B→A\n'
      '  = 2×3×3×2 = 36\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 02 심화 합·곱
  pr[2] = [
    dual(
      '【합·곱 심화】\n'
      '문장에서\n'
      '  “또는” / “그리고”\n'
      '를 먼저 표시',
      '복합: 경우 나누기(합)\n'
      '후 각 경우 안은 곱.\n\n'
      '한 줄: 구조 파악 → 합/곱 배치.',
    ),
    dual(
      '【예】\n'
      '상의 3 · 하의 4\n'
      '  → 3×4=12\n'
      '버스 2 또는 지하철 3\n'
      '  → 2+3=5',
      '옷을 고른 뒤 교통:\n'
      '  12×5 = 60\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '① 또는/그리고\n'
      '② 구간·단계 나열\n'
      '③ 곱 후 합',
      '다음: 약수 개수(곱),\n'
      '전개 항 수, 응용.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 03 약수의 개수
  pr[3] = [
    dual(
      '【약수 개수】\n'
      'n = pᵃ·qᵇ·rᶜ…\n'
      '개수\n'
      '  =(a+1)(b+1)(c+1)…',
      '각 소인수마다 지수 0~a\n'
      '→ a+1가지 (곱의 법칙).\n\n'
      '나열 없이 곱으로 센다.',
    ),
    dual(
      '【예】\n'
      '12 = 2²·3¹\n'
      '  (2+1)(1+1)=6\n'
      '60 = 2²·3·5\n'
      '  3×2×2=12',
      '소수 거듭제곱 확인.\n'
      '표·나무로 경우 나열도 가능.\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '① 소인수분해\n'
      '② 각 지수+1\n'
      '③ 곱',
      '합의 법칙이 아님 —\n'
      '“동시에 고르는” 구조 = 곱.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 04 전개 항 수
  pr[4] = [
    dual(
      '【전개 · 항의 개수】\n'
      '괄호 곱 = 각 괄호에서\n'
      '항 하나씩 골라 곱\n\n'
      '조각 수 ≠ 항상 항 수',
      '동류항: 문자·차수 같으면 합침.\n'
      '동류항 없으면 조각=항.\n'
      '있으면 줄어듦.',
    ),
    dual(
      '【예 · 동류항 없음】\n'
      '(a+b)(c+d)\n'
      '  → 4항 = 2×2\n'
      '(a+b+c)(x+y)\n'
      '  → 6 = 3×2',
      '문자 집합이 안 겹치면\n'
      '보통 동류항 없음.',
    ),
    dual(
      '【예 · 동류항 있음】\n'
      '(a+b)² → 3항\n'
      '(조각 4, ab=ba)\n'
      '(a+b+c)² → 6항\n'
      '(조각 9)',
      '곱으로 센 다음\n'
      '동류항으로 줄이는지 확인!\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 05 합·곱 종합
  pr[5] = [
    dual(
      '【합·곱 종합】\n'
      '길찾기 · 선택 · 약수\n'
      '· 전개 항 수\n'
      '모두 합·곱의 변형',
      '구조만 보면:\n'
      '  택일 → 합\n'
      '  단계·동시 선택 → 곱\n'
      '  전개 → 곱 후 동류항',
    ),
    dual(
      '【풀이 습관】\n'
      '① 또는/그리고\n'
      '② 경우 나누기\n'
      '③ 곱 계산\n'
      '④ 합으로 모음',
      '다음: 확률의 뜻\n'
      '(경우의 수 / 전체).\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【한 줄】\n'
      '합·곱 = 경우의 수\n'
      '엔진 전부',
      '순열·조합·확률로 이어짐.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 06 확률의 뜻
  pr[6] = [
    dual(
      '【확률의 뜻】\n'
      'P(A)= n(A)/n(S)\n\n'
      '0 ≤ P ≤ 1\n'
      'P(S)=1, P(∅)=0',
      '같은 가능성이면\n'
      '원하는 경우 / 전체 경우.\n\n'
      '경우의 수 단원과 직결.',
    ),
    dual(
      '【예】\n'
      '주사위 짝수\n'
      '  2,4,6 → 3/6=1/2\n'
      '카드 한 장 에이스\n'
      '  4/52=1/13',
      '전체·원하는 집합을\n'
      '먼저 명확히.\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '① 전체 n(S)\n'
      '② 사건 n(A)\n'
      '③ 비',
      '다음: 여사건 1−P(A).\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 07 여사건
  pr[7] = [
    dual(
      '【여사건】\n'
      'Aᶜ : A가 아닌 것\n'
      'P(Aᶜ)=1−P(A)\n\n'
      '“적어도” → 여사건 자주',
      '직접 세기가 어려울 때\n'
      '반대 경우를 센다.\n\n'
      '예) 모두 실패의 반대\n'
      '  = 적어도 한 번 성공',
    ),
    dual(
      '【예】\n'
      'P(A)=2/5\n'
      '  P(Aᶜ)=3/5\n'
      '주사위 6 아님\n'
      '  1−1/6=5/6',
      '「적어도 한 개」 유형은\n'
      '여사건부터 검토.\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      'P(A)+P(Aᶜ)=1\n'
      '직접 vs 여사건\n'
      '중 쉬운 쪽',
      '다음: 합사건 A∪B.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 08 합사건
  pr[8] = [
    dual(
      '【합사건】\n'
      'P(A∪B)\n'
      '=P(A)+P(B)−P(A∩B)\n\n'
      '배반이면 ∩=0\n'
      '  → 그냥 합',
      '겹친 부분을 한 번 빼야\n'
      '이중 계산이 사라짐.\n\n'
      '벤 다이어그램 직관.',
    ),
    dual(
      '【예】\n'
      'P(A)=0.3, P(B)=0.5\n'
      'P(A∩B)=0.1\n'
      '  P(A∪B)=0.7',
      '배반: 동시에 안 일어남\n'
      '  P(A∪B)=P(A)+P(B)\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '① 배반 여부\n'
      '② 공식 선택\n'
      '③ 계산',
      '다음: 조건부 P(A|B).\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 09 조건부
  pr[9] = [
    dual(
      '【조건부확률】\n'
      'P(A|B)\n'
      '= P(A∩B)/P(B)\n'
      '(P(B)>0)\n\n'
      '표본공간을 B로 축소',
      '“B가 일어났을 때 A”\n'
      '전체 대신 B만 분모.\n\n'
      '곱: P(A∩B)=P(B)P(A|B)',
    ),
    dual(
      '【예】\n'
      '카드 한 장\n'
      '빨강일 때 에이스\n'
      '  2/26 = 1/13',
      '전체 에이스 확률 1/13과\n'
      '우연히 같을 수 있음\n'
      '(독립이면 항상 같음).\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '① ∩ 와 B 확인\n'
      '② 비로 계산\n'
      '③ 곱 공식 역이용',
      '다음: 독립·종속.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 10 독립·종속
  pr[10] = [
    dual(
      '【독립】\n'
      'P(A∩B)=P(A)P(B)\n'
      '⇔ P(A|B)=P(A)\n\n'
      '한 사건이 다른\n'
      '확률을 안 바꿈',
      '종속: 한쪽이 다른 쪽에 영향.\n'
      '복원 추출 ≈ 독립 가정 자주.\n'
      '비복원 → 보통 종속.',
    ),
    dual(
      '【예】\n'
      '동전 두 번\n'
      '앞·앞: (1/2)(1/2)=1/4\n'
      '주머니 공 비복원\n'
      '  → 두 번째 확률이 변함',
      '검산: P(A|B) ?=? P(A)\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '독립 ⇔ 곱 성립\n'
      '종속 ⇔ 조건부 변화',
      '다음: 독립시행·이항.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  // 11 독립시행
  pr[11] = [
    dual(
      '【독립시행】\n'
      '같은 시행 n번\n'
      '각 회 독립\n'
      '성공 확률 p 일정',
      'n번 중 r번 성공:\n'
      '  nCr · pʳ · (1−p)ⁿ⁻ʳ\n'
      '(이항분포 확률)',
    ),
    dual(
      '【예】\n'
      '동전 3번, 앞 2번\n'
      '  3C2 · (1/2)³ = 3/8\n'
      '성공 p=1/3, 2회 중 1\n'
      '  2C1·(1/3)(2/3)',
      '조합으로 “어느 회가 성공”\n'
      '배치 수를 곱함.\n\n'
      '「연산시작」으로 연습!',
    ),
    dual(
      '【정리】\n'
      '① n, r, p\n'
      '② nCr\n'
      '③ pʳ(1−p)ⁿ⁻ʳ',
      '경우의 수(조합) + 확률 곱.\n\n'
      '「연산시작」으로 연습!',
    ),
  ];

  final b = StringBuffer()
    ..writeln(
        "import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';")
    ..writeln()
    ..writeln('/// 고등 합·곱·확률 기초(H-PR-01~11) 개념 정리 — dual.')
    ..writeln('///')
    ..writeln('/// 01~05 합·곱 법칙 · 06~11 확률 기초.')
    ..writeln('class HighCountingProbabilityTheoryPages {')
    ..writeln('  HighCountingProbabilityTheoryPages._();')
    ..writeln()
    ..writeln(
        '  static String d(String left, String right) => DualPaneText.encode(left, right);')
    ..writeln()
    ..writeln('  static bool hasTheory(String levelId) {')
    ..writeln("    if (!levelId.startsWith('H-PR-')) return false;")
    ..writeln('    final n = int.tryParse(levelId.substring(5));')
    ..writeln('    return n != null && n >= 1 && n <= 11;')
    ..writeln('  }')
    ..writeln()
    ..writeln('  static String headerTitle(String levelId) => switch (levelId) {')
    ..writeln("        'H-PR-01' => '합·곱 법칙1 — 기본',")
    ..writeln("        'H-PR-02' => '합·곱 법칙2 — 응용',")
    ..writeln("        'H-PR-03' => '합·곱 법칙3 — 약수의 개수',")
    ..writeln("        'H-PR-04' => '합·곱 법칙4 — 전개·동류항',")
    ..writeln("        'H-PR-05' => '합·곱 법칙5 — 종합',")
    ..writeln("        'H-PR-06' => '확률1 — 확률의 뜻',")
    ..writeln("        'H-PR-07' => '확률2 — 여사건',")
    ..writeln("        'H-PR-08' => '확률3 — 합사건',")
    ..writeln("        'H-PR-09' => '확률4 — 조건부확률',")
    ..writeln("        'H-PR-10' => '확률5 — 독립과 종속',")
    ..writeln("        'H-PR-11' => '확률6 — 독립시행',")
    ..writeln("        _ => '경우의 수·확률 — 개념 정리',")
    ..writeln('      };')
    ..writeln()
    ..writeln(
        '  static List<String> pagesFor(String levelId) => switch (levelId) {');
  for (var i = 1; i <= 11; i++) {
    final id = 'H-PR-${i.toString().padLeft(2, '0')}';
    final key = 'pr${i.toString().padLeft(2, '0')}';
    b.writeln("        '$id' => $key,");
  }
  b
    ..writeln('        _ => const [],')
    ..writeln('      };')
    ..writeln();

  for (final e in pr.entries) {
    final key = 'pr${e.key.toString().padLeft(2, '0')}';
    b
      ..writeln('  // ── H-PR-${e.key.toString().padLeft(2, '0')} ──')
      ..writeln('  static final $key = <String>[');
    for (final p in e.value) {
      b.writeln("    '${dartEscape(p)}',");
    }
    b
      ..writeln('  ];')
      ..writeln();
  }
  b.writeln('}');

  final out = File('${data.path}/high_counting_probability_theory_pages.dart');
  out.writeAsStringSync(b.toString());
  stdout.writeln('wrote PR ${pr.length} → ${out.path}');
}

void main() {
  convertPe();
  convertCb();
  writePr();
}
