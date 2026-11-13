import 'dart:math';

import 'package:morpheusmath/features/science/domain/science_models.dart';

/// 자료 하나(표·글)에 딸린 O/X 지문 하나.
///
/// 통합사회의 '자료 OX'처럼 같은 자료를 두고 여러 보기를 O/X로 판단하게 한다.
/// 같은 [facet]을 가진 지문은 서로 겹치거나 맞서는 내용이므로 한 실전 문항의
/// 보기로 같이 쓰지 않는다.
class ScienceOxStatement {
  const ScienceOxStatement({
    required this.id,
    required this.text,
    required this.isTrue,
    required this.reason,
    required this.correction,
    required this.difficulty,
    required this.facet,
  });

  final String id;
  final String text;
  final bool isTrue;

  /// 왜 그런지(해설).
  final String reason;

  /// 틀린 지문일 때 바르게 고친 문장. 옳은 지문은 빈 문자열.
  final String correction;
  final String difficulty;
  final String facet;
}

/// 같은 자료를 공유하는 O/X 지문 묶음(통합사회의 '사례 1' 한 덩어리).
class ScienceOxSet {
  const ScienceOxSet({
    required this.setId,
    required this.topicId,
    required this.conceptRef,
    required this.title,
    required this.materials,
    required this.statements,
    this.figureId,
  });

  final String setId;
  final String topicId;
  final String conceptRef;
  final String title;
  final String? figureId;

  /// 풀이에 쓰는 자료(글·표). 문제 화면에서는 해설 칸의 「자료」 탭에 둔다.
  /// 정답이 되는 내용이나 외워야 할 사실(화석의 시기·종류 등)을 직접 쓰지 않는다.
  final List<ScienceMaterial> materials;
  final List<ScienceOxStatement> statements;

  /// 모든 자료 글을 이어 붙인 것(검사용).
  String get materialText => [
    for (final m in materials)
      if (m.text.trim().isNotEmpty) m.text.trim(),
  ].join('\n');

  /// 첫 번째 표(없으면 null).
  ScienceTheoryTable? get materialTable {
    for (final m in materials) {
      if (m.table != null) return m.table;
    }
    return null;
  }

  /// 문제 글에서 자료 탭을 가리키는 말.
  String get materialRef =>
      materials.length > 1 ? '‘자료1’~‘자료${materials.length}’ 탭의 자료' : '‘자료’ 탭의 자료';

  Iterable<ScienceOxStatement> get trues => statements.where((s) => s.isTrue);
  Iterable<ScienceOxStatement> get falses => statements.where((s) => !s.isTrue);

  List<ScienceTheoryTable> get tables => [
    for (final m in materials)
      if (m.table != null) m.table!,
  ];
}

enum ScienceOxExamKind { pickTrue, pickFalse, combo }

/// O/X 지문 묶음에서 연습·실전 문항을 만든다. 순수 Dart라서 시드를 주면 재현된다.
class ScienceOxBuilder {
  ScienceOxBuilder._();

  static const _letters = ['ㄱ', 'ㄴ', 'ㄷ'];

  /// ㄱㄴㄷ 조합 보기의 표준 순서(작은 것부터).
  static const _comboOrder = <List<int>>[
    [0],
    [1],
    [2],
    [0, 1],
    [0, 2],
    [1, 2],
    [0, 1, 2],
  ];

  // ───────────────────────── 연습: O/X ─────────────────────────

  /// 지문 하나를 O/X 문항으로. 보기 순서는 늘 O, X이다.
  static SciencePredictItem practiceItem(
    ScienceOxSet set,
    ScienceOxStatement s,
  ) {
    final question = [
      '[${s.difficulty} · 자료 O/X] ${set.title}',
      '${set.materialRef}를 보고, 다음 설명이 옳으면 O, 옳지 않으면 X를 고르세요.\n“${s.text}”',
    ].join('\n\n');
    final why = s.isTrue
        ? '옳은 설명이다. ${s.reason}'
        : '옳지 않은 설명이다. ${s.correction}'
              '${s.reason.isEmpty ? '' : ' ${s.reason}'}';
    return SciencePredictItem(
      id: s.id,
      question: question,
      choices: const ['O', 'X'],
      correctIndex: s.isTrue ? 0 : 1,
      why: why,
      materials: set.materials,
      wrongReasons: s.isTrue
          ? [null, '이 설명은 옳으므로 X가 아니다. ${s.reason}']
          : ['이 설명은 옳지 않으므로 O가 아니다. ${s.correction}', null],
      keepChoiceOrder: true,
    );
  }

  /// 모든 자료에서 골고루, 옳음과 틀림이 비슷하게 섞이도록 [count]개를 뽑는다.
  static List<SciencePredictItem> practiceSession(
    List<ScienceOxSet> sets, {
    int count = 20,
    Random? random,
  }) {
    if (sets.isEmpty || count <= 0) return const [];
    final rnd = random ?? Random();
    final order = [...sets]..shuffle(rnd);
    final trues = {
      for (final set in order) set.setId: (set.trues.toList()..shuffle(rnd)),
    };
    final falses = {
      for (final set in order) set.setId: (set.falses.toList()..shuffle(rnd)),
    };
    final out = <SciencePredictItem>[];
    var wantTrue = rnd.nextBool();
    var cursor = 0;
    var emptyRun = 0;
    while (out.length < count && emptyRun <= order.length * 2) {
      final set = order[cursor % order.length];
      cursor++;
      final primary = wantTrue ? trues[set.setId]! : falses[set.setId]!;
      final secondary = wantTrue ? falses[set.setId]! : trues[set.setId]!;
      final pool = primary.isNotEmpty ? primary : secondary;
      if (pool.isEmpty) {
        emptyRun++;
        continue;
      }
      emptyRun = 0;
      out.add(practiceItem(set, pool.removeLast()));
      wantTrue = !wantTrue;
    }
    return out;
  }

  // ───────────────────────── 실전: 5지선다 ─────────────────────────

  /// O/X 지문에서 5지선다 [count]개를 만든다.
  ///
  /// - 같은 자료의 지문만 한 문항에 쓴다.
  /// - 문항 종류는 '옳은 것', '옳지 않은 것', 'ㄱㄴㄷ 조합'을 돌아가며 쓴다.
  /// - 정답 번호는 1~5번이 고르게 나오도록 미리 정한다(5개 단위로 한 번씩).
  static List<SciencePredictItem> examItems(
    List<ScienceOxSet> sets, {
    int count = 10,
    Random? random,
  }) {
    if (sets.isEmpty || count <= 0) return const [];
    final rnd = random ?? Random();
    final slots = <int>[];
    final kinds = <ScienceOxExamKind>[];
    final setOrder = <ScienceOxSet>[];
    while (slots.length < count) {
      slots.addAll([0, 1, 2, 3, 4]..shuffle(rnd));
    }
    while (kinds.length < count) {
      kinds.addAll([...ScienceOxExamKind.values]..shuffle(rnd));
    }
    while (setOrder.length < count) {
      setOrder.addAll([...sets]..shuffle(rnd));
    }
    final out = <SciencePredictItem>[];
    final seenItems = <String>{};
    final usedStatements = <String>{};
    for (var i = 0; i < count; i++) {
      SciencePredictItem? item;
      for (var attempt = 0; attempt < 60 && item == null; attempt++) {
        // 앞쪽 시도에서는 정답 번호와 새 지문을 지키고, 안 되면 조금씩 풀어 준다.
        final strictSlot = attempt < 40;
        final avoid = attempt < 30 ? usedStatements : const <String>{};
        final set = attempt < 20 ? setOrder[i] : sets[rnd.nextInt(sets.length)];
        final kind = attempt < 45
            ? kinds[i]
            : ScienceOxExamKind.values[rnd.nextInt(3)];
        final candidate = _build(
          set,
          kind,
          slots[i],
          rnd,
          avoid: avoid,
          strictSlot: strictSlot,
        );
        if (candidate != null && seenItems.add(candidate.id)) {
          item = candidate;
          usedStatements.addAll(_lastStatementIds);
        }
      }
      if (item != null) out.add(item);
    }
    return out;
  }

  static List<String> _lastStatementIds = const [];

  static SciencePredictItem? _build(
    ScienceOxSet set,
    ScienceOxExamKind kind,
    int slot,
    Random rnd, {
    required Set<String> avoid,
    required bool strictSlot,
  }) {
    switch (kind) {
      case ScienceOxExamKind.pickTrue:
        return _buildPick(
          set,
          wantTrue: true,
          slot: slot,
          rnd: rnd,
          avoid: avoid,
        );
      case ScienceOxExamKind.pickFalse:
        return _buildPick(
          set,
          wantTrue: false,
          slot: slot,
          rnd: rnd,
          avoid: avoid,
        );
      case ScienceOxExamKind.combo:
        return _buildCombo(
          set,
          slot: slot,
          rnd: rnd,
          avoid: avoid,
          strictSlot: strictSlot,
        );
    }
  }

  static String _stem(ScienceOxSet set, String ask) {
    return ['[실전 · 자료] ${set.title}', ask].join('\n\n');
  }

  /// 정답 1개 + 오답 4개(서로 다른 facet) 고르기.
  static List<ScienceOxStatement>? _distinct(
    Iterable<ScienceOxStatement> pool,
    int n,
    Set<String> taken,
    Set<String> avoid,
    Random rnd,
  ) {
    final shuffled = pool.toList()..shuffle(rnd);
    // 아직 안 쓴 지문을 먼저.
    shuffled.sort((a, b) {
      final au = avoid.contains(a.id) ? 1 : 0;
      final bu = avoid.contains(b.id) ? 1 : 0;
      return au.compareTo(bu);
    });
    final picked = <ScienceOxStatement>[];
    final facets = {...taken};
    for (final s in shuffled) {
      if (facets.contains(s.facet)) continue;
      picked.add(s);
      facets.add(s.facet);
      if (picked.length == n) return picked;
    }
    return null;
  }

  static SciencePredictItem? _buildPick(
    ScienceOxSet set, {
    required bool wantTrue,
    required int slot,
    required Random rnd,
    required Set<String> avoid,
  }) {
    final answerPool = wantTrue ? set.trues : set.falses;
    final otherPool = wantTrue ? set.falses : set.trues;
    final answers = _distinct(answerPool, 1, const {}, avoid, rnd);
    if (answers == null) return null;
    final answer = answers.single;
    final others = _distinct(otherPool, 4, {answer.facet}, avoid, rnd);
    if (others == null) return null;
    final ordered = [...others]..shuffle(rnd);
    ordered.insert(slot, answer);
    _lastStatementIds = [for (final s in ordered) s.id];
    final ask = wantTrue
        ? '${set.materialRef}에 대한 설명으로 옳은 것은?'
        : '${set.materialRef}에 대한 설명으로 옳지 않은 것은?';
    String explain(ScienceOxStatement s) =>
        s.isTrue ? '옳은 설명이다. ${s.reason}' : '옳지 않은 설명이다. ${s.correction}';
    return SciencePredictItem(
      id: _itemId(set.topicId, wantTrue ? 'T' : 'F', ordered),
      question: _stem(set, ask),
      choices: [for (final s in ordered) s.text],
      correctIndex: slot,
      why: explain(answer),
      materials: set.materials,
      wrongReasons: [
        for (final s in ordered) identical(s, answer) ? null : explain(s),
      ],
      keepChoiceOrder: true,
    );
  }

  static SciencePredictItem? _buildCombo(
    ScienceOxSet set, {
    required int slot,
    required Random rnd,
    required Set<String> avoid,
    required bool strictSlot,
  }) {
    final picked = _distinct(set.statements, 3, const {}, avoid, rnd);
    if (picked == null || !picked.any((s) => s.isTrue)) return null;
    final truth = [
      for (var i = 0; i < 3; i++)
        if (picked[i].isTrue) i,
    ];
    final k = _comboOrder.indexWhere(
      (c) => c.length == truth.length && _sameList(c, truth),
    );
    // 정답이 slot 번째에 오려면 앞에서 slot개, 뒤에서 4-slot개가 필요하다.
    final lo = max(0, k - 2);
    final hi = min(4, k);
    var target = slot;
    if (target < lo || target > hi) {
      if (strictSlot) return null;
      target = target < lo ? lo : hi;
    }
    final before = [for (var i = 0; i < k; i++) i]..shuffle(rnd);
    final after = [for (var i = k + 1; i < _comboOrder.length; i++) i]
      ..shuffle(rnd);
    final chosen = <int>[...before.take(target), k, ...after.take(4 - target)]
      ..sort();
    if (chosen.length != 5) return null;
    final choices = [for (final c in chosen) _comboLabel(_comboOrder[c])];
    final answerIndex = chosen.indexOf(k);
    _lastStatementIds = [for (final s in picked) s.id];
    final boxes = ScienceTheoryTable(
      headers: const ['보기', '내용'],
      rows: [
        for (var i = 0; i < 3; i++) [_letters[i], picked[i].text],
      ],
      columnFlex: ScienceTheoryTable.boxColumnFlex,
    );
    String line(int i) => picked[i].isTrue
        ? '${_letters[i]}은 옳은 설명이다. ${picked[i].reason}'
        : '${_letters[i]}은 옳지 않은 설명이다. ${picked[i].correction}';
    final why = [for (var i = 0; i < 3; i++) line(i)].join(' ');
    final wrong = <String?>[];
    for (var j = 0; j < 5; j++) {
      if (j == answerIndex) {
        wrong.add(null);
        continue;
      }
      final combo = _comboOrder[chosen[j]];
      final notes = <String>[];
      for (var i = 0; i < 3; i++) {
        final inCombo = combo.contains(i);
        if (inCombo && !picked[i].isTrue) {
          notes.add(
            '${_letters[i]}은 옳지 않은 설명인데 포함되었다. ${picked[i].correction}',
          );
        } else if (!inCombo && picked[i].isTrue) {
          notes.add('${_letters[i]}은 옳은 설명인데 빠졌다. ${picked[i].reason}');
        }
      }
      wrong.add(notes.join(' '));
    }
    return SciencePredictItem(
      id: _itemId(set.topicId, 'C', picked),
      question: _stem(
        set,
        '${set.materialRef}에 대한 설명으로 옳은 것만을 <보기>에서 있는 대로 고른 것은?',
      ),
      choices: choices,
      correctIndex: answerIndex,
      why: why,
      tables: [boxes],
      materials: set.materials,
      wrongReasons: wrong,
      keepChoiceOrder: true,
    );
  }

  static String _comboLabel(List<int> combo) =>
      [for (final i in combo) _letters[i]].join(', ');

  static bool _sameList(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// 같은 지문 조합이면 같은 id(순서와 무관)가 되도록 해서 틀린 문제 기록이 이어진다.
  static String _itemId(
    String topicId,
    String code,
    List<ScienceOxStatement> statements,
  ) {
    final ids = [for (final s in statements) s.id]..sort();
    var hash = 0x811c9dc5;
    for (final unit in '$code|${ids.join('|')}'.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return 'OXX-$topicId-$code-${hash.toRadixString(16).padLeft(8, '0')}';
  }
}
