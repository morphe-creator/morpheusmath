import 'dart:math';

import 'package:morpheusmath/features/math_training/data/function_definition_bank.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// H-FN-26·27 통과 문항의 공통 도구. 생성기 쪽 도우미와 은행 엔진을 함께 둔다.
/// 발문·보기는 문어체(~다)로 쓰고, 해설(left/right)은 반말을 그대로 둔다.
class GenItem {
  const GenItem({
    required this.typeId,
    required this.mode,
    required this.stem,
    required this.correct,
    required this.wrong,
    required this.left,
    required this.right,
  });

  final String typeId;
  final String mode;
  final String stem;
  final String correct;
  final List<String> wrong;
  final String left;
  final String right;
}

/// 생성기 정답 자체검증 기록. 어긋난 횟수는 테스트에서 0이어야 한다.
class GenCheck {
  int failures = 0;
  final sites = <String, int>{};

  void ok(bool claimed, bool brute) {
    if (claimed != brute) fail();
  }

  void fail() {
    failures++;
    final site = StackTrace.current.toString().split('\n')[2].trim();
    sites[site] = (sites[site] ?? 0) + 1;
  }

  void reset() {
    failures = 0;
    sites.clear();
  }
}

abstract final class GenKit {
  static String stemKey(String stem) =>
      stem.replaceAll(RegExp(r'\s+'), ' ').trim();

  /// 음수는 유니코드 마이너스로 쓴다.
  static String n(int v) => v < 0 ? '−${-v}' : '$v';

  static String signed(int v) => v < 0 ? '−${-v}' : '+$v';

  /// 문자 앞 계수. 1과 −1은 숫자를 생략한다.
  static String term(int a, String x) {
    if (a == 1) return x;
    if (a == -1) return '−$x';
    return '${n(a)}$x';
  }

  /// ax+b 꼴의 식.
  static String lin(int a, int b, {String x = 'x'}) {
    final buf = StringBuffer();
    if (a != 0) buf.write(term(a, x));
    if (b != 0 || a == 0) buf.write(a == 0 ? n(b) : signed(b));
    return buf.toString();
  }

  /// 다항식. coefs는 높은 차수부터.
  static String poly(List<int> coefs, {String x = 'x'}) {
    const sup = ['', '', '²', '³', '⁴'];
    final buf = StringBuffer();
    final deg = coefs.length - 1;
    for (var i = 0; i < coefs.length; i++) {
      final c = coefs[i];
      final p = deg - i;
      if (c == 0) continue;
      final body = p == 0 ? '${c.abs()}' : '${c.abs() == 1 ? '' : c.abs()}$x${sup[p]}';
      if (buf.isEmpty) {
        buf.write(c < 0 ? '−$body' : body);
      } else {
        buf.write(c < 0 ? '−$body' : '+$body');
      }
    }
    return buf.isEmpty ? '0' : buf.toString();
  }

  static int evalPoly(List<int> coefs, int x) {
    var v = 0;
    for (final c in coefs) {
      v = v * x + c;
    }
    return v;
  }

  static String setOf(Iterable<Object> items) => '{${items.join(',')}}';

  /// 원소 이름 묶음. 같은 개수라도 집합 모양이 달라지게 한다.
  static List<Object> labels(Random r, int count) {
    final families = <List<Object>>[
      [1, 2, 3, 4, 5, 6, 7],
      [0, 1, 2, 3, 4, 5, 6],
      [1, 3, 5, 7, 9, 11, 13],
      [2, 4, 6, 8, 10, 12, 14],
      ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
      [-1, 0, 1, 2, 3, 4, 5],
    ];
    final fam = families[r.nextInt(families.length)];
    return fam.take(count).toList();
  }

  static String labelStr(Object o) => o is int ? n(o) : '$o';

  static String setLabels(List<Object> xs) =>
      '{${xs.map(labelStr).join(',')}}';

  /// 정수 정답 하나와 오답 후보로 GenItem을 만든다. 오답이 모자라면 정답 근처 값으로 채운다.
  static GenItem? numItem(
    Random r,
    String typeId,
    String mode,
    String stem,
    int correct,
    List<int> cands,
    String left,
    String right, {
    int? min,
  }) {
    final ws = <int>[];
    for (final c in cands) {
      if (min != null && c < min) continue;
      if (c != correct && !ws.contains(c)) ws.add(c);
    }
    var k = 1;
    while (ws.length < 4 && k < 30) {
      for (final d in [k, -k]) {
        final c = correct + d;
        if (min != null && c < min) continue;
        if (c != correct && !ws.contains(c) && ws.length < 6) ws.add(c);
      }
      k++;
    }
    if (ws.length < 4) return null;
    final near = ws.take(2).toList();
    final rest = ws.skip(2).toList()..shuffle(r);
    final all = [...near, ...rest]..shuffle(r);
    return GenItem(
      typeId: typeId,
      mode: mode,
      stem: stem,
      correct: n(correct),
      wrong: [for (final w in all.take(4)) n(w)],
      left: left,
      right: right,
    );
  }

  static GenItem? textItem(
    Random r,
    String typeId,
    String mode,
    String stem,
    String correct,
    List<String> wrong,
    String left,
    String right,
  ) {
    final w = <String>[];
    for (final x in wrong) {
      if (x != correct && !w.contains(x)) w.add(x);
    }
    if (w.length < 4) return null;
    w.shuffle(r);
    return GenItem(
      typeId: typeId,
      mode: mode,
      stem: stem,
      correct: correct,
      wrong: w.take(4).toList(),
      left: left,
      right: right,
    );
  }

  static T pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];

  static int ipow(int b, int e) {
    var v = 1;
    for (var i = 0; i < e; i++) {
      v *= b;
    }
    return v;
  }

  static int range(Random r, int lo, int hi) => lo + r.nextInt(hi - lo + 1);

  static int nonZero(Random r, int lo, int hi) {
    var v = 0;
    while (v == 0) {
      v = range(r, lo, hi);
    }
    return v;
  }

  /// 〈보기〉 ㄱ·ㄴ·ㄷ 조합 이름.
  static String combo(List<int> idx) {
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    return [for (final i in idx) names[i]].join(', ');
  }

  static const allCombos = <List<int>>[
    [0],
    [1],
    [2],
    [0, 1],
    [0, 2],
    [1, 2],
    [0, 1, 2],
  ];
}

class PracticeItem {
  const PracticeItem({
    required this.typeId,
    required this.stem,
    required this.options,
    required this.answer,
    required this.left,
    required this.right,
    this.mode = 'fixed',
  });

  final String typeId;
  final String stem;
  final List<String> options;
  final int answer;
  final String left;
  final String right;
  final String mode;

  /// 정답은 두 번째 칸에 두고, 회차에서 [FunctionDefinitionBank.arrange]가 섞는다.
  factory PracticeItem.of({
    required String typeId,
    required String stem,
    required String correct,
    required List<String> wrong,
    required String left,
    required String right,
    String mode = 'fixed',
  }) {
    if (wrong.length < 4) throw StateError('보기 수가 부족하다: $stem');
    final options = [wrong[0], correct, wrong[1], wrong[2], wrong[3]];
    if (options.toSet().length != 5) throw StateError('보기가 겹친다: $stem');
    return PracticeItem(
      typeId: typeId,
      stem: stem,
      options: options,
      answer: 2,
      left: left,
      right: right,
      mode: mode,
    );
  }

  factory PracticeItem.fromGen(GenItem g) => PracticeItem.of(
    typeId: g.typeId,
    stem: g.stem,
    correct: g.correct,
    wrong: g.wrong,
    left: g.left,
    right: g.right,
    mode: g.mode,
  );

  MathProblem toProblem(String tail) {
    final shownStem = formalKo(stem);
    final shownOptions = [for (final o in options) formalKo(o)];
    final correctText = shownOptions[answer - 1];
    final buf = StringBuffer(shownStem.trimRight())..writeln();
    for (var i = 0; i < shownOptions.length; i++) {
      buf.writeln('${i + 1}. ${shownOptions[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$answer',
      explanation: DualPaneText.encode(
        '【이 문제 풀이】\n묻는 것: ${shownStem.split('\n').first}\n볼 것: ${fixDigitJosa(left)}',
        '① 문제의 조건을 먼저 정리해.\n'
            '② ${fixDigitJosa(right.replaceAll('=-', '=−'))}\n'
            '③ 따라서 ${answerSentence(correctText)}\n'
            '$tail',
        polish: false,
      ),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
    );
  }
}

/// 은행 엔진: 유형별로 고정 문항과 생성 문항을 섞고 묻는 방식을 돌려 뽑는다.
class PracticeBank {
  PracticeBank({
    required this.typeIds,
    required this.parseTypeIds,
    required this.fixed,
    required this.generate,
    required this.tail,
  });

  final List<String> typeIds;
  final List<String> Function(String? raw) parseTypeIds;
  final List<PracticeItem> fixed;
  final List<GenItem> Function(String typeId, int count, Random random)
  generate;
  final String tail;

  List<PracticeItem> _generated(String typeId, Random random) => [
    for (final g in generate(typeId, 90, random)) PracticeItem.fromGen(g),
  ];

  List<MathProblem> round({
    required int count,
    String? typeId,
    required Random random,
  }) {
    if (count <= 0) return const [];
    final ids = parseTypeIds(typeId);
    final selectedIds = (ids.isEmpty ? [...typeIds] : [...ids])..shuffle(random);
    final base = count ~/ selectedIds.length;
    final extra = count % selectedIds.length;
    final used = <String>{};
    final picked = <PracticeItem>[];
    for (var i = 0; i < selectedIds.length; i++) {
      final need = base + (i < extra ? 1 : 0);
      picked.addAll(_pick(selectedIds[i], need, random, used));
    }
    final shown = [for (final item in picked) item.toProblem(tail)];
    shown.shuffle(random);
    return FunctionDefinitionBank.arrange(shown, random);
  }

  List<PracticeItem> _pick(
    String typeId,
    int need,
    Random random,
    Set<String> used,
  ) {
    final fixedList = [
      for (final item in fixed)
        if (item.typeId == typeId) item,
    ];
    final out = <PracticeItem>[];
    // 고정 문항은 유형마다 덱을 돌려 가며 회차마다 일정 몫을 보장한다.
    final take = FixedDeck.take(
      '${typeIds.first}:$typeId',
      fixedList.length,
      FixedDeck.quota(need, fixedList.length, random),
      random,
      (i) => !used.contains(GenKit.stemKey(fixedList[i].stem)),
    );
    for (final i in take) {
      used.add(GenKit.stemKey(fixedList[i].stem));
      out.add(fixedList[i]);
    }
    final groups = <String, List<PracticeItem>>{};
    final seen = <String>{
      for (final item in fixedList) GenKit.stemKey(item.stem),
    };
    for (final item in _generated(typeId, random)) {
      final key = GenKit.stemKey(item.stem);
      if (used.contains(key) || !seen.add(key)) continue;
      groups.putIfAbsent(item.mode, () => []).add(item);
    }
    final order = groups.keys.toList()..shuffle(random);
    for (final list in groups.values) {
      list.shuffle(random);
    }
    while (out.length < need) {
      var added = false;
      for (final mode in order) {
        final list = groups[mode]!;
        if (list.isEmpty) continue;
        final item = list.removeLast();
        used.add(GenKit.stemKey(item.stem));
        out.add(item);
        added = true;
        if (out.length == need) break;
      }
      if (!added) break;
    }
    if (out.length < need) {
      final rest = [
        for (final item in fixedList)
          if (!used.contains(GenKit.stemKey(item.stem))) item,
      ]..shuffle(random);
      for (final item in rest) {
        if (out.length >= need) break;
        used.add(GenKit.stemKey(item.stem));
        out.add(item);
      }
    }
    return out;
  }
  List<MathProblem> fixedPoolForAudit() => [
    for (final item in fixed) item.toProblem(tail),
  ];

  Map<String, int> modeCountsForAudit(String typeId, Random random) {
    final out = <String, int>{};
    for (final item in [
      for (final item in fixed)
        if (item.typeId == typeId) item,
      ..._generated(typeId, random),
    ]) {
      out[item.mode] = (out[item.mode] ?? 0) + 1;
    }
    return out;
  }
}

/// 문제와 보기에 남은 반말 종결을 문어체로 바꾼다.
String formalKo(String text) {
  return text.split('\n').map((line) {
    var v = line;
    v = v.replaceAll('아니야', '아니다');
    v = v.replaceAllMapped(
      RegExp(r'((?![아어해여])[가-힣]|[0-9)\}\]])야(?!\s*[하한할해])(?=[\.\s,\?]|$)'),
      (m) => '${m[1]}이다',
    );
    v = v.replaceAllMapped(RegExp(r'이이다'), (m) => '이다');
    v = v.replaceAll(RegExp(r'나와(?=\.|$)'), '나온다');
    v = v.replaceAll(RegExp(r'만족해(?=\.|$)'), '만족한다');
    v = v.replaceAll(RegExp(r'아니(?:라서|어서)$'), '아니기 때문이다');
    v = v.replaceAll(RegExp(r'때문에$'), '때문이다');
    v = v.replaceAll(RegExp(r'(?:이)?라서$'), '이기 때문이다');
    v = v.replaceAllMapped(RegExp(r'(없|같)(어|아)서$'), (m) => '${m[1]}기 때문이다');
    v = v.replaceAll('하나다', '하나이다');
    v = v.replaceAll(RegExp(r'있어서$'), '있기 때문이다');
    v = v.replaceAll(RegExp(r'포함돼$'), '포함된다');
    v = v.replaceAll(RegExp(r'봐$'), '본다');
    v = v.replaceAll(RegExp(r'있어(?=\.|$)'), '있다');
    v = v.replaceAll(RegExp(r'없어(?=\.|$)'), '없다');
    return fixDigitJosa(v.replaceAll('=-', '=−'));
  }).join('\n');
}

/// 숫자 뒤 조사를 받침에 맞게 고친다. (1이, 2가, 3은, 4는 ...)
String fixDigitJosa(String text) {
  const withBatchim = '013678';
  const pairs = <String, List<String>>{
    '이': ['이', '가'],
    '가': ['이', '가'],
    '은': ['은', '는'],
    '는': ['은', '는'],
    '을': ['을', '를'],
    '를': ['을', '를'],
    '과': ['과', '와'],
    '와': ['과', '와'],
  };
  final fixed = text
      .replaceAll(RegExp(r'(?<=[≥≤<>=(,| ])-(?=[0-9])'), '−')
      .replaceAllMapped(
        RegExp(r'([2459])이(어야|야|라|니까)'),
        (m) => '${m[1]}${m[2] == '어야' ? '여야' : m[2]}',
      );
  return fixed
      .replaceAllMapped(
        RegExp(r'([036])로(?=[ ,.도만]|$)'),
        (m) => '${m[1]}으로',
      )
      .replaceAllMapped(
        RegExp(r'([0-9])(이|가|은|는|을|를|과|와)(?=[ ,.도만]|$)'),
        (m) {
          final pair = pairs[m[2]]!;
          return '${m[1]}${withBatchim.contains(m[1]!) ? pair[0] : pair[1]}';
        },
      );
}

String answerSentence(String text) {
  var value = text.trim();
  if (RegExp(r'[.!?]$').hasMatch(value)) return value;
  if (!RegExp(r'(이다|아니다|다)$').hasMatch(value)) {
    final last = value.codeUnitAt(value.length - 1);
    final isHangul = last >= 0xAC00 && last <= 0xD7A3;
    final isDigit = last >= 0x30 && last <= 0x39;
    final noBatchim = isHangul
        ? (last - 0xAC00) % 28 == 0
        : isDigit && '2459'.contains(value[value.length - 1]);
    value += noBatchim ? '야' : '이야';
  }
  return '$value.';
}

/// 고정 문항을 유형마다 섞은 덱으로 돌려 가며 뽑는다. 덱이 비면 다시 섞는다.
/// 앱을 켠 동안 유지되어, 몇 회차 안에 모든 고정 문항이 한 번씩 나온다.
abstract final class FixedDeck {
  static final Map<String, List<int>> _decks = {};

  static void reset() => _decks.clear();

  /// 한 유형에서 [need]문항 중 고정 문항으로 채울 개수(약 40%, 최소 1).
  static int quota(int need, int pool, Random random) {
    if (pool <= 0 || need <= 0) return 0;
    final q = need == 1
        ? (random.nextBool() ? 1 : 0)
        : max(1, (need * 0.4).round());
    return min(q, pool);
  }

  static List<int> take(
    String key,
    int pool,
    int n,
    Random random,
    bool Function(int index) ok,
  ) {
    final out = <int>[];
    if (pool <= 0 || n <= 0) return out;
    final deck = _decks.putIfAbsent(key, () => []);
    var guard = pool * 3;
    while (out.length < n && guard-- > 0) {
      if (deck.isEmpty) {
        deck.addAll(List<int>.generate(pool, (i) => i)..shuffle(random));
      }
      final i = deck.removeLast();
      if (i >= pool || out.contains(i) || !ok(i)) continue;
      out.add(i);
    }
    return out;
  }
}