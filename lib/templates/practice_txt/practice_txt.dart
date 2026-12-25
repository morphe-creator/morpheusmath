/// 교과 공통 문제 txt(`*.practice.txt`) 파서 — 정보 `INF-xx.practice.txt` 문법을 그대로 따르고
/// 사회(윤리와 사상 등)가 쓰는 칸만 더한 것. 화면 의존 없음(순수 Dart).
///
/// 블록: `@unit` · `@concept자료` 머리말 → `@자료 ID` → `@진술 ID`(공유 OX 은행) → `@문항 ID`.
/// - 정보 원고의 필드(제목 · 본문 · 행 · 이미지 · 그래프 / 단계 · 자료 · 질문 · 보기 · 정답 · 오류구절 · 교정 · 해설)는 뜻이 같다.
/// - 더한 것: `@자료` 의 `화자:`(사상가 목소리 글) · `대화: 갑 | 말`(갑·을 대화) · `벤: A | B | C` + `영역: ㄱ | AB`(세 집합 벤 그림),
///   `@진술` 블록(진술 · 정답 O/X · 해설 · 자료 · 단계 · 사상가 · 오류구절 · 교정),
///   `@문항` 의 `ㄱ: 진술ID` ~ `ㅁ: 진술ID`(〈보기〉 조합형, 정답이 진술의 O/X 와 맞는지 자동 검사).
/// 오류는 [FormatException]('N행: …')으로 바로 알린다. 품질 점검(정답 위치 · 극단어 등)은 [reviewPracticeBank].
library;

import 'dart:math' show Random;

enum PracticeStage {
  ox('OX'),
  evidence('자료해석'),
  practicalOne('실전1'),
  practicalTwo('실전2');

  const PracticeStage(this.label);
  final String label;

  static PracticeStage? byLabel(String label) =>
      PracticeStage.values.where((s) => s.label == label).firstOrNull;
}

/// 세 집합 벤 그림의 영역 코드: A · B · C(하나만), AB · AC · BC(둘만), ABC(셋 모두).
const practiceVennCodes = ['A', 'B', 'C', 'AB', 'AC', 'BC', 'ABC'];

class PracticeVenn {
  const PracticeVenn(this.labels, this.regions);

  /// 원 A · B · C 이름(3개).
  final List<String> labels;

  /// 영역 표지(ㄱ~ㅁ 등) → 영역 코드.
  final Map<String, String> regions;
}

class PracticeSource {
  const PracticeSource({
    required this.id,
    required this.title,
    this.speaker,
    this.body = const [],
    this.dialogue = const [],
    this.rows = const [],
    this.image,
    this.graph,
    this.venn,
  });

  final String id;
  final String title;

  /// 사상가 목소리 글의 화자(예: 갑, 공자). 없으면 일반 자료.
  final String? speaker;
  final List<String> body;

  /// 갑·을 대화: (화자, 말) 차례대로.
  final List<(String, String)> dialogue;
  final List<List<String>> rows;
  final String? image;
  final String? graph;
  final PracticeVenn? venn;
}

class PracticeStatement {
  const PracticeStatement({
    required this.id,
    required this.stage,
    required this.text,
    required this.truth,
    required this.explanation,
    this.sourceId,
    this.thinker,
    this.errorPhrase,
    this.correction,
    this.pairId,
  });

  final String id;

  /// OX(자료 없음) · 자료해석(자료를 보고 판단) · 실전2(새 자료 전용).
  final PracticeStage stage;
  final String text;
  final bool truth;
  final String explanation;
  final String? sourceId;
  final String? thinker;

  /// X 진술에서 틀린 구절(진술 안에 한 번만 나옴)과 바른 표현.
  final String? errorPhrase;
  final String? correction;

  /// 같은 내용을 긍정·부정으로 뒤집은 짝 진술 ID(같은 〈보기〉나 같은 OX 회차에 함께 넣지 않음).
  final String? pairId;
}

class PracticeQuestion {
  const PracticeQuestion({
    required this.id,
    required this.stage,
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
    this.sourceId,
    this.bogi = const [],
    this.errorClause,
    this.correction,
  });

  final String id;
  final PracticeStage stage;
  final String? sourceId;
  final String prompt;
  final List<String> options;

  /// OX 문항은 'O' · 'X', 객관식은 '1'~'5'.
  final String answer;
  final String explanation;

  /// 〈보기〉: (표지 ㄱ~ㅁ, 진술 ID).
  final List<(String, String)> bogi;
  final int? errorClause;
  final String? correction;

  int? get answerIndex => int.tryParse(answer) == null ? null : int.parse(answer) - 1;
}

class PracticeBank {
  const PracticeBank(this.unitId, this.conceptSourceIds, this.sources, this.statements, this.questions);

  final String unitId;
  final Set<String> conceptSourceIds;
  final Map<String, PracticeSource> sources;
  final Map<String, PracticeStatement> statements;
  final List<PracticeQuestion> questions;

  Iterable<PracticeQuestion> pool(PracticeStage stage) => questions.where((q) => q.stage == stage);

  Iterable<PracticeStatement> statementPool(PracticeStage stage, {String? sourceId}) =>
      statements.values.where((s) => s.stage == stage && (sourceId == null || s.sourceId == sourceId));

  /// 짝 진술이 공유하는 대표 그룹 ID를 돌려준다.
  String pairGroupOf(String statementId) {
    final visited = <String>{};
    var best = statementId;
    final queue = <String>[statementId];
    while (queue.isNotEmpty) {
      final cur = queue.removeLast();
      if (!visited.add(cur)) continue;
      if (cur.compareTo(best) < 0) best = cur;
      final st = statements[cur];
      if (st?.pairId != null && statements.containsKey(st!.pairId)) {
        queue.add(st.pairId!);
      }
      for (final other in statements.values) {
        if (other.pairId == cur && !visited.contains(other.id)) {
          queue.add(other.id);
        }
      }
    }
    return best;
  }

  /// 은행에서 [count]개를 뽑는다(O · X 반씩, 회차 [round] 마다 다른 묶음). 문항은 순환 선택하고 OX 표시 순서는 회차별로 섞어요.
  List<PracticeStatement> draw(PracticeStage stage, int count, {int round = 0, String? sourceId}) {
    final allPool = statementPool(stage, sourceId: sourceId).toList();
    if (allPool.any((s) => s.pairId != null)) {
      final grouped = <String, List<PracticeStatement>>{};
      for (final s in allPool) {
        grouped.putIfAbsent(pairGroupOf(s.id), () => []).add(s);
      }
      var seed = 0;
      for (final c in '$unitId/${stage.name}/$round/$count/${sourceId ?? ''}'.codeUnits) {
        seed = (seed * 131 + c) & 0x7fffffff;
      }
      final random = Random(seed);
      final groupKeys = grouped.keys.toList()..sort();
      groupKeys.shuffle(random);
      final takeCount = count < groupKeys.length ? count : groupKeys.length;
      final chosenKeys = groupKeys.take(takeCount).toList();
      final targetYes = round.isEven ? takeCount ~/ 2 : takeCount - (takeCount ~/ 2);
      var yesLeft = targetYes;
      var noLeft = takeCount - targetYes;
      final picked = <PracticeStatement>[];
      final flexible = <List<PracticeStatement>>[];
      for (final key in chosenKeys) {
        final members = grouped[key]!;
        final oMember = members.where((s) => s.truth).firstOrNull;
        final xMember = members.where((s) => !s.truth).firstOrNull;
        if (oMember != null && xMember != null) {
          flexible.add([oMember, xMember]);
        } else {
          final only = members.first;
          picked.add(only);
          if (only.truth) {
            yesLeft--;
          } else {
            noLeft--;
          }
        }
      }
      for (final pair in flexible) {
        if (yesLeft > 0 && (noLeft <= 0 || random.nextBool())) {
          picked.add(pair[0]);
          yesLeft--;
        } else if (noLeft > 0) {
          picked.add(pair[1]);
          noLeft--;
        } else {
          picked.add(pair[0]);
        }
      }
      if (picked.length >= 4 && picked.any((s) => s.truth) && picked.any((s) => !s.truth)) {
        for (var attempt = 0; attempt < 24; attempt++) {
          picked.shuffle(random);
          var run = 1;
          var longest = 1;
          for (var i = 1; i < picked.length; i++) {
            run = picked[i].truth == picked[i - 1].truth ? run + 1 : 1;
            if (run > longest) longest = run;
          }
          if (longest > 1 && longest <= 3) return picked;
        }
      }
      return picked;
    }
    final yes = allPool.where((s) => s.truth).toList();
    final no = allPool.where((s) => !s.truth).toList();
    var nNo = count ~/ 2 < no.length ? count ~/ 2 : no.length;
    final nYes = count - nNo < yes.length ? count - nNo : yes.length;
    if (nYes + nNo < count) nNo = count - nYes < no.length ? count - nYes : no.length;
    List<PracticeStatement> take(List<PracticeStatement> list, int n) =>
        [for (var k = 0; k < n; k++) list[(round * n + k) % list.length]];
    final o = take(yes, nYes);
    final x = take(no, nNo);
    // OX는 같은 문항 묶음을 보존하되 O/X가 번갈아 정답이 되는 패턴은 피한다.
    // 같은 단원·회차는 화면이 다시 만들어져도 같은 순서를 얻는다.
    if (stage == PracticeStage.ox && o.isNotEmpty && x.isNotEmpty && o.length + x.length >= 4) {
      var seed = 0;
      for (final c in '$unitId/$round/$count/${sourceId ?? ''}'.codeUnits) {
        seed = (seed * 131 + c) & 0x7fffffff;
      }
      final random = Random(seed);
      final candidate = [...o, ...x];
      for (var attempt = 0; attempt < 24; attempt++) {
        candidate.shuffle(random);
        var run = 1;
        var longest = 1;
        for (var i = 1; i < candidate.length; i++) {
          run = candidate[i].truth == candidate[i - 1].truth ? run + 1 : 1;
          if (run > longest) longest = run;
        }
        if (longest > 1 && (longest <= 3 || (o.length - x.length).abs() > 2)) {
          return candidate;
        }
      }
      // 충분한 O/X가 있는 회차에 극히 드물게 적합한 섞기가 없으면 기존
      // 분산 순서에서 중간 두 항목을 바꿔, 자동으로 번갈아 찍는 풀이를 막는다.
      final mixed = <PracticeStatement>[
        for (var i = 0; i < o.length || i < x.length; i++) ...[
          if (i < o.length) o[i],
          if (i < x.length) x[i],
        ],
      ];
      if (o.length >= 2 && x.length >= 2) {
        final second = mixed[1];
        mixed[1] = mixed[2];
        mixed[2] = second;
      }
      return mixed;
    }

    // 자료해석의 기존 순번은 그대로 둔다.
    return [
      for (var i = 0; i < o.length || i < x.length; i++) ...[
        if (round.isEven && i < x.length) x[i],
        if (i < o.length) o[i],
        if (round.isOdd && i < x.length) x[i],
      ],
    ];
  }

  /// 〈보기〉 조합형 문항에서 옳은 표지 집합.
  Set<String> trueLabels(PracticeQuestion q) => {
        for (final (label, id) in q.bogi)
          if (statements[id]!.truth) label,
      };
}

class _Block {
  _Block(this.kind, this.id, this.line);
  final String kind;
  final String id;
  final int line;
  final fields = <String, List<String>>{};
  List<String> all(String tag) => fields[tag] ?? const [];
  String? optional(String tag) => fields[tag]?.single;
  String take(String tag) => optional(tag) ?? _invalid(line, '@$kind $id: $tag 필드가 없어요.');
}

Never _invalid(int line, String message) => throw FormatException('$line행: $message');

final _validId = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$');
final _defaultUnit = RegExp(r'^[A-Z][A-Z0-9]*-\d{2}$');
final _marker = RegExp(r'^@(unit|concept자료|자료|진술|문항)\s+(.+)$');
final _field = RegExp(r'^([^:：]+)[:：]\s*(.+)$');
final _webp = RegExp(r'^assets/(?:[A-Za-z0-9_-]+/)*[A-Za-z0-9_-]+\.webp$', caseSensitive: false);
const bogiLabels = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ', 'ㅁ'];

const _sourceTags = {'제목', '본문', '행', '이미지', '그래프', '화자', '대화', '벤', '영역'};
const _statementTags = {'진술', '정답', '해설', '자료', '단계', '사상가', '오류구절', '교정', '짝'};
const _questionTags = {'단계', '자료', '질문', '보기', '정답', '오류구절', '교정', '해설', ...bogiLabels};
const _repeat = {'본문', '행', '보기', '대화', '영역'};

/// 조합 보기 글(예: 「ㄱ, ㄷ」)을 표지 집합으로. 조합 글이 아니면 null.
Set<String>? parseBogiCombo(String option) {
  final parts = option.split(',').map((s) => s.trim()).toList();
  if (parts.isEmpty || parts.any((p) => !bogiLabels.contains(p))) return null;
  if (parts.toSet().length != parts.length) return null;
  return parts.toSet();
}

/// UTF-8 문제 txt 를 읽는다. [unitPattern] 기본은 `XXX-00` 꼴(INF-01 · THT-01 · INT2-01 …).
PracticeBank parsePracticeTxt(
  String raw, {
  String? expectedUnit,
  RegExp? unitPattern,
  bool Function(String path)? imageExists,
}) {
  final lines = raw.replaceFirst(RegExp(r'^\uFEFF'), '').split(RegExp(r'\r?\n'));
  String? unitId;
  Set<String>? conceptIds;
  var conceptLine = 0;
  _Block? active;
  final blocks = <_Block>[];
  final ids = <(String, String)>{};
  for (var i = 0; i < lines.length; i++) {
    final line = i + 1;
    final text = lines[i].trim();
    if (text.isEmpty || text.startsWith('#')) continue;
    final marker = _marker.firstMatch(text);
    if (marker != null) {
      final kind = marker[1]!;
      final id = marker[2]!.trim();
      if (kind == 'unit' || kind == 'concept자료') {
        if (blocks.isNotEmpty) _invalid(line, '머리말은 블록 전에 써 주세요.');
        if (kind == 'unit') {
          if (unitId != null || !(unitPattern ?? _defaultUnit).hasMatch(id)) _invalid(line, '중복되거나 잘못된 @unit입니다.');
          if (expectedUnit != null && id != expectedUnit) _invalid(line, '@unit이 개념 원고와 달라요: $expectedUnit');
          unitId = id;
        } else {
          if (conceptIds != null) _invalid(line, '@concept자료가 중복됐어요.');
          final parts = id == '-' ? <String>[] : id.split(',').map((s) => s.trim()).toList();
          if (parts.any((s) => !_validId.hasMatch(s)) || parts.toSet().length != parts.length) {
            _invalid(line, '@concept자료에는 서로 다른 ID를 쉼표로 연결해 주세요.');
          }
          conceptIds = parts.toSet();
          conceptLine = line;
        }
      } else {
        final idKind = kind == '진술' ? '문항' : kind; // 진술과 문항은 같은 ID 공간
        if (!_validId.hasMatch(id) || !ids.add((idKind, id))) _invalid(line, '중복되거나 잘못된 @$kind ID: $id');
        active = _Block(kind, id, line);
        blocks.add(active);
      }
      continue;
    }
    final field = _field.firstMatch(text);
    if (field == null || active == null) _invalid(line, '형식을 알 수 없어요: $text');
    final tag = field[1]!.trim();
    final value = field[2]!.trim();
    final tags = switch (active.kind) { '자료' => _sourceTags, '진술' => _statementTags, _ => _questionTags };
    if (!tags.contains(tag) || value.isEmpty) _invalid(line, '이 블록에는 「$tag」 필드를 쓸 수 없거나 값이 비었어요.');
    final values = active.fields.putIfAbsent(tag, () => []);
    if (values.isNotEmpty && !_repeat.contains(tag)) _invalid(line, '「$tag」 필드가 중복됐어요.');
    values.add(value);
  }
  if (unitId == null || conceptIds == null) _invalid(0, '@unit과 @concept자료가 모두 필요해요.');

  // ── 자료 ──
  final sources = <String, PracticeSource>{};
  for (final b in blocks.where((b) => b.kind == '자료')) {
    final rows = [for (final row in b.all('행')) row.split('|').map((s) => s.trim()).toList(growable: false)];
    if (rows.isNotEmpty && (rows.first.length < 2 || rows.any((r) => r.length != rows.first.length || r.contains('')))) {
      _invalid(b.line, '@자료 ${b.id}: 행은 빈 칸 없이 같은 열 개수여야 해요.');
    }
    final image = b.optional('이미지');
    if (image != null && (!_webp.hasMatch(image) || imageExists?.call(image) == false)) {
      _invalid(b.line, '@자료 ${b.id}: 이미지가 없거나 assets/…의 WebP가 아니에요.');
    }
    final graph = b.optional('그래프');
    if (graph != null &&
        (graph != '막대' || rows.length < 2 || rows.first.length != 2 || rows.skip(1).any((row) => num.tryParse(row[1])?.isFinite != true))) {
      _invalid(b.line, '@자료 ${b.id}: 막대 그래프에는 머리행과 두 열의 유한한 수치 자료가 필요해요.');
    }
    final dialogue = <(String, String)>[];
    for (final d in b.all('대화')) {
      final k = d.indexOf('|');
      final who = k < 0 ? '' : d.substring(0, k).trim();
      final say = k < 0 ? '' : d.substring(k + 1).trim();
      if (who.isEmpty || say.isEmpty || say.contains('|')) _invalid(b.line, '@자료 ${b.id}: 대화는 「대화: 갑 | 말」 꼴이어야 해요.');
      dialogue.add((who, say));
    }
    PracticeVenn? venn;
    final vennLine = b.optional('벤');
    if (vennLine != null || b.all('영역').isNotEmpty) {
      final labels = (vennLine ?? '').split('|').map((s) => s.trim()).toList();
      if (labels.length != 3 || labels.any((s) => s.isEmpty) || labels.toSet().length != 3) {
        _invalid(b.line, '@자료 ${b.id}: 벤은 「벤: A이름 | B이름 | C이름」 세 칸이 필요해요.');
      }
      final regions = <String, String>{};
      for (final r in b.all('영역')) {
        final p = r.split('|').map((s) => s.trim()).toList();
        if (p.length != 2 || p[0].isEmpty || !practiceVennCodes.contains(p[1])) {
          _invalid(b.line, '@자료 ${b.id}: 영역은 「영역: ㄱ | AB」 꼴(코드 A · B · C · AB · AC · BC · ABC)이어야 해요.');
        }
        if (regions.containsKey(p[0]) || regions.containsValue(p[1])) _invalid(b.line, '@자료 ${b.id}: 영역 표지나 코드가 겹쳐요.');
        regions[p[0]] = p[1];
      }
      if (regions.length < 2) _invalid(b.line, '@자료 ${b.id}: 영역은 2개 이상 필요해요.');
      venn = PracticeVenn(List.unmodifiable(labels), Map.unmodifiable(regions));
    }
    final speaker = b.optional('화자');
    if (speaker != null && b.all('본문').isEmpty) _invalid(b.line, '@자료 ${b.id}: 화자가 있으면 본문(그 사람의 말)이 필요해요.');
    if (rows.isEmpty && b.all('본문').isEmpty && image == null && dialogue.isEmpty && venn == null) {
      _invalid(b.line, '@자료 ${b.id}: 본문, 행, 이미지, 대화, 벤 가운데 하나 이상이 필요해요.');
    }
    sources[b.id] = PracticeSource(
      id: b.id,
      title: b.take('제목'),
      speaker: speaker,
      body: List.unmodifiable(b.all('본문')),
      dialogue: List.unmodifiable(dialogue),
      rows: List.unmodifiable(rows.map((row) => List<String>.unmodifiable(row))),
      image: image,
      graph: graph,
      venn: venn,
    );
  }
  for (final id in conceptIds) {
    if (!sources.containsKey(id)) _invalid(conceptLine, '정의되지 않은 개념 자료 ID: $id');
  }

  // ── 진술(공유 OX 은행) ──
  final statements = <String, PracticeStatement>{};
  final statementTexts = <String>{};
  for (final b in blocks.where((b) => b.kind == '진술')) {
    final text = b.take('진술');
    final answer = b.take('정답');
    if (answer != 'O' && answer != 'X') _invalid(b.line, '@진술 ${b.id}: 정답은 O 또는 X여야 해요.');
    final src = b.optional('자료') ?? '-';
    final sourceId = src == '-' ? null : src;
    if (sourceId != null && !sources.containsKey(sourceId)) _invalid(b.line, '@진술 ${b.id}: 존재하는 자료 ID가 필요해요.');
    final stageLabel = b.optional('단계');
    final stage = stageLabel == null
        ? (sourceId == null ? PracticeStage.ox : PracticeStage.evidence)
        : PracticeStage.byLabel(stageLabel);
    if (stage == null || stage == PracticeStage.practicalOne) _invalid(b.line, '@진술 ${b.id}: 단계는 OX · 자료해석 · 실전2 가운데 하나예요.');
    if (stage == PracticeStage.ox && sourceId != null) _invalid(b.line, '@진술 ${b.id}: OX 진술은 자료 없이 판단해요(자료: -).');
    if (stage != PracticeStage.ox && sourceId == null) _invalid(b.line, '@진술 ${b.id}: ${stage.label} 진술에는 자료 ID가 필요해요.');
    final error = b.optional('오류구절');
    final correction = b.optional('교정');
    if (answer == 'X') {
      if (error == null || correction == null || correction == error) {
        _invalid(b.line, '@진술 ${b.id}: X 진술은 오류구절과 다른 교정 문구가 필요해요.');
      }
      final at = text.indexOf(error);
      if (at < 0 || text.indexOf(error, at + 1) >= 0) _invalid(b.line, '@진술 ${b.id}: 오류구절은 진술 안에 그대로 한 번만 나와야 해요.');
    } else if (error != null || correction != null) {
      _invalid(b.line, '@진술 ${b.id}: O 진술에는 오류구절과 교정을 쓰지 않아요.');
    }
    if (!statementTexts.add(text.replaceAll(RegExp(r'\s+'), ''))) _invalid(b.line, '@진술 ${b.id}: 같은 진술이 겹쳐요.');
    statements[b.id] = PracticeStatement(
      id: b.id,
      stage: stage,
      text: text,
      truth: answer == 'O',
      explanation: b.take('해설'),
      sourceId: sourceId,
      thinker: b.optional('사상가'),
      errorPhrase: error,
      correction: correction,
      pairId: b.optional('짝'),
    );
  }
  final pairGroup = <String, String>{};
  for (final s in statements.values) {
    final pid = s.pairId;
    if (pid == null) continue;
    if (pid == s.id || !statements.containsKey(pid)) {
      _invalid(0, '@진술 ${s.id}: 존재하는 다른 짝 진술 ID가 필요해요: $pid');
    }
    final rootA = pairGroup[s.id] ?? s.id;
    final rootB = pairGroup[pid] ?? pid;
    final merged = rootA.compareTo(rootB) <= 0 ? rootA : rootB;
    pairGroup[s.id] = merged;
    pairGroup[pid] = merged;
  }

  // ── 문항 ──
  final questions = <PracticeQuestion>[];
  final lowerSources = {...conceptIds};
  final secondSources = <String, int>{};
  for (final s in statements.values) {
    if (s.sourceId == null) continue;
    if (s.stage == PracticeStage.practicalTwo) {
      secondSources.putIfAbsent(s.sourceId!, () => 0);
    } else {
      lowerSources.add(s.sourceId!);
    }
  }
  for (final b in blocks.where((b) => b.kind == '문항')) {
    final kind = b.take('단계');
    final stage = PracticeStage.byLabel(kind);
    if (stage == null) _invalid(b.line, '알 수 없는 평가 단계: $kind');
    final src = b.take('자료');
    final sourceId = src == '-' ? null : src;
    final bogi = <(String, String)>[
      for (final label in bogiLabels)
        if (b.optional(label) case final id?) (label, id),
    ];
    final needsSource = stage == PracticeStage.evidence || stage == PracticeStage.practicalTwo || (stage == PracticeStage.practicalOne && bogi.isEmpty);
    if ((sourceId == null && needsSource) || (sourceId != null && !sources.containsKey(sourceId))) {
      _invalid(b.line, '@문항 ${b.id}: 존재하는 자료 ID가 필요해요.');
    }
    if (sourceId != null) {
      if (stage == PracticeStage.practicalTwo) {
        secondSources.putIfAbsent(sourceId, () => b.line);
      } else {
        lowerSources.add(sourceId);
      }
    }
    final prompt = b.take('질문');
    final options = b.all('보기');
    final answer = b.take('정답');
    final error = b.optional('오류구절');
    final correction = b.optional('교정');
    final errorClause = int.tryParse(error ?? '');
    final ox = stage == PracticeStage.ox;
    if (options.length != (ox ? 3 : 5) || options.toSet().length != options.length) {
      _invalid(b.line, '${stage.label}: 서로 다른 보기 ${ox ? 3 : 5}개가 필요해요.');
    }
    if (ox) {
      if (bogi.isNotEmpty) _invalid(b.line, 'OX 문항에는 〈보기〉를 쓰지 않아요.');
      if (answer != 'O' && answer != 'X') _invalid(b.line, 'OX의 정답은 O 또는 X여야 해요.');
      if (answer == 'X' && (errorClause == null || errorClause < 1 || errorClause > 3 || correction == null || correction == options[errorClause - 1])) {
        _invalid(b.line, 'X 문항은 오류구절 번호(1~3)와 다른 교정 문구가 필요해요.');
      }
      if (answer == 'O' && (error != null || correction != null)) _invalid(b.line, 'O 문항에는 오류구절과 교정을 쓰지 않아요.');
      final ranges = <(int, int)>[];
      for (final clause in options) {
        final start = prompt.indexOf(clause);
        if (start < 0 || prompt.indexOf(clause, start + 1) >= 0) _invalid(b.line, 'OX 보기는 질문에 그대로 한 번만 나오는 구절이어야 해요: $clause');
        final end = start + clause.length;
        if (ranges.any((span) => start < span.$2 && span.$1 < end)) _invalid(b.line, 'OX 구절은 서로 겹칠 수 없어요.');
        ranges.add((start, end));
      }
    } else {
      if (!RegExp(r'^[1-5]$').hasMatch(answer)) _invalid(b.line, '객관식 정답은 1~5번이어야 해요.');
      if (error != null || correction != null) _invalid(b.line, '오류구절과 교정은 X 문항에서만 써요.');
    }
    if (bogi.isNotEmpty) {
      // 〈보기〉 표지는 ㄱ부터 빈틈없이, 진술은 은행에 있어야 한다.
      for (var k = 0; k < bogi.length; k++) {
        if (bogi[k].$1 != bogiLabels[k]) _invalid(b.line, '@문항 ${b.id}: 〈보기〉 표지는 ㄱ부터 차례로 써 주세요.');
        final st = statements[bogi[k].$2];
        if (st == null) _invalid(b.line, '@문항 ${b.id}: 〈보기〉 ${bogi[k].$1}의 진술 ${bogi[k].$2}이 없어요.');
        if (stage == PracticeStage.practicalOne && st.stage == PracticeStage.practicalTwo) {
          _invalid(b.line, '@문항 ${b.id}: 실전1 〈보기〉는 OX · 자료해석 진술로만 만들어요.');
        }
        if (stage == PracticeStage.practicalTwo && st.stage != PracticeStage.practicalTwo) {
          _invalid(b.line, '@문항 ${b.id}: 실전2 〈보기〉는 실전2 진술(새 자료)로 만들어요.');
        }
        if (st.sourceId != null && st.sourceId != sourceId) _invalid(b.line, '@문항 ${b.id}: 〈보기〉 ${bogi[k].$1} 진술의 자료가 문항 자료와 달라요.');
      }
      if (bogi.map((e) => e.$2).toSet().length != bogi.length) _invalid(b.line, '@문항 ${b.id}: 〈보기〉 진술이 겹쳐요.');
      final bogiPairGroups = <String>{};
      for (final (_, sid) in bogi) {
        if (!bogiPairGroups.add(pairGroup[sid] ?? sid)) {
          _invalid(b.line, '@문항 ${b.id}: 〈보기〉에 짝 진술이 함께 들어갈 수 없어요.');
        }
      }
      final used = {for (final e in bogi) e.$1};
      final combos = [for (final o in options) parseBogiCombo(o)];
      if (combos.any((c) => c == null || !used.containsAll(c))) _invalid(b.line, '@문항 ${b.id}: 〈보기〉 문항의 보기는 「ㄱ, ㄴ」 같은 조합이어야 해요.');
      final truth = {for (final (label, id) in bogi) if (statements[id]!.truth) label};
      final hits = [for (var k = 0; k < combos.length; k++) if (combos[k]!.length == truth.length && combos[k]!.containsAll(truth)) k];
      if (hits.length != 1) _invalid(b.line, '@문항 ${b.id}: 진술의 O/X로 맞는 조합 보기가 정확히 하나여야 해요(옳은 것: ${truth.join(', ')}).');
      if ('${hits.single + 1}' != answer) _invalid(b.line, '@문항 ${b.id}: 정답 ${hits.single + 1}번이어야 해요(진술 O/X 기준).');
    }
    final venn = sourceId == null ? null : sources[sourceId]!.venn;
    if (venn != null) {
      for (final o in options) {
        final k = o.indexOf(':');
        if (k > 0 && !venn.regions.containsKey(o.substring(0, k).trim())) _invalid(b.line, '@문항 ${b.id}: 보기의 영역 표지가 벤 자료에 없어요: $o');
      }
    }
    questions.add(PracticeQuestion(
      id: b.id,
      stage: stage,
      sourceId: sourceId,
      prompt: prompt,
      options: List.unmodifiable(options),
      answer: answer,
      explanation: b.take('해설'),
      bogi: List.unmodifiable(bogi),
      errorClause: errorClause,
      correction: correction,
    ));
  }
  for (final stage in PracticeStage.values) {
    final has = questions.any((q) => q.stage == stage) || statements.values.any((s) => s.stage == stage);
    if (!has) _invalid(0, '${stage.label} 문항이 없어요.');
  }
  for (final entry in secondSources.entries) {
    if (lowerSources.contains(entry.key)) _invalid(entry.value, '실전2 자료는 앞 단계에서 재사용할 수 없어요: ${entry.key}');
  }
  return PracticeBank(unitId, Set.unmodifiable(conceptIds), Map.unmodifiable(sources), Map.unmodifiable(statements), List.unmodifiable(questions));
}

/// 품질 점검(경고 목록, 빈 목록이면 통과). 정답 위치 쏠림 · 극단어 오답 · 정답만 긴 보기 · O/X 균형.
List<String> reviewPracticeBank(PracticeBank bank, {List<String> extremeWords = const ['항상', '오직', '모든', '절대', '반드시', '전혀']}) {
  final out = <String>[];
  final extreme = RegExp(extremeWords.map(RegExp.escape).join('|'));
  for (final s in bank.statements.values) {
    if (!s.truth && extreme.hasMatch(s.text)) out.add('${s.id}: X 진술에 극단어가 있어요(${extreme.firstMatch(s.text)![0]}).');
  }
  for (final stage in [PracticeStage.ox, PracticeStage.evidence]) {
    final pool = bank.statementPool(stage).toList();
    if (pool.isEmpty) continue;
    final yes = pool.where((s) => s.truth).length;
    if ((yes - (pool.length - yes)).abs() > (pool.length / 4).ceil()) out.add('${stage.label} 진술 O $yes · X ${pool.length - yes}: 균형을 맞춰 주세요.');
  }
  for (final stage in [PracticeStage.evidence, PracticeStage.practicalOne, PracticeStage.practicalTwo]) {
    final pool = bank.pool(stage).toList();
    if (pool.length < 3) continue;
    final counts = <String, int>{};
    for (final q in pool) {
      counts[q.answer] = (counts[q.answer] ?? 0) + 1;
    }
    final most = counts.values.fold(0, (a, b) => a > b ? a : b);
    if (most > (pool.length / 2).ceil() || (pool.length >= 4 && counts.length < 3)) out.add('${stage.label}: 정답 위치가 몰려 있어요 $counts.');
    var longest = 0;
    for (final q in pool) {
      if (q.bogi.isNotEmpty) continue;
      final i = q.answerIndex!;
      final len = q.options[i].length;
      if (q.options.every((o) => o == q.options[i] || o.length < len)) longest++;
    }
    if (longest > (pool.length * 0.2).ceil()) out.add('${stage.label}: 정답이 가장 긴 문항이 $longest개예요(20% 이하 권장).');
    for (final q in pool) {
      if (q.bogi.isNotEmpty) continue;
      for (var k = 0; k < q.options.length; k++) {
        if (k != q.answerIndex && extreme.hasMatch(q.options[k])) out.add('${q.id}: 오답 보기에 극단어가 있어요: ${q.options[k]}');
      }
    }
  }
  return out;
}
