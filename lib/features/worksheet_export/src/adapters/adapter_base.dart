import '../markup/inline_markup.dart';
import '../model/worksheet_model.dart';
import 'self_contained.dart';

/// 콘텐츠 패키지 → 학습지 표준 모델 어댑터.
///
/// 새 과목 · 단원은 어댑터를 만들어 [WorksheetRegistry] 에 등록만 하면 Word/PDF 추출 대상에 자동으로 들어간다.
/// (같은 어댑터 안의 새 단원은 콘텐츠 패키지 catalog 에 단원을 추가하는 것만으로 자동 반영)
abstract class WorksheetContentAdapter {
  String get id;
  String get label;
  List<WorksheetCourse> get courses;

  /// 단원 변환 (한 번만 만들고 캐시한다)
  List<WorksheetUnitSpec> buildUnits();

  List<WorksheetUnitSpec>? _cache;
  List<WorksheetUnitSpec> get units => _cache ??= [for (final u in buildUnits()) filterSelfContained(u)];
}

/// 생성기 공급원 하나에서 미리 펼쳐 둘 최대 변형 수 (50문항 상한보다 넉넉히)
const kMaxVariantsPerSource = 120;

String courseLabel(String area, String fallback) => switch (area) {
      'physics' => '물리학Ⅰ',
      'chemistry' => '화학Ⅰ',
      'life' => '생명과학Ⅰ',
      'earth' => '지구과학Ⅰ',
      'mechanics' => '역학과 에너지',
      _ => fallback,
    };

String gradeLabel(String area) => switch (area) {
      'tongsa' || 'korhist' => '고1',
      'physics' || 'chemistry' || 'life' || 'earth' => '고2 일반선택',
      'mechanics' => '고2·3 진로선택',
      _ => '고2·3 선택',
    };

final _circRe = RegExp(r'^[①-⑳]\s*');
String stripCircled(String s) => s.replaceFirst(_circRe, '');

bool isGlossHead(List<String> head) => head.length == 2 && head[0].contains('용어') && (head[1].contains('풀이') || head[1].contains('뜻'));

/// 용어 카드 → 개념 확인 5지선다 (오답 = 같은 단원의 다른 용어, 보기는 가나다순)
List<WorksheetProblem> termQuiz(List<(String, String)> terms) {
  final out = <WorksheetProblem>[];
  final n = terms.length;
  for (var i = 0; i < n; i++) {
    final pool = <String>{terms[i].$1};
    for (var k = 1; pool.length < 5 && k < n; k++) {
      pool.add(terms[(i + k * 3) % n].$1);
    }
    for (var k = 1; pool.length < 5 && k < n; k++) {
      pool.add(terms[(i + k) % n].$1);
    }
    final choices = pool.toList()..sort();
    out.add(WorksheetProblem(
      kind: WorksheetProblemKind.conceptCheck,
      stem: '다음 설명에 해당하는 용어로 가장 알맞은 것은?',
      materials: [MaterialPassage([('', terms[i].$2)])],
      choices: choices,
      answerIndex: choices.indexOf(terms[i].$1),
      explanation: ['**${terms[i].$1}** : ${terms[i].$2}'],
      sourceLabel: '핵심 용어 확인',
      dedupeKey: 'term:${terms[i].$1}',
    ));
  }
  return out;
}

/// 정수 범위 매개변수의 모든 조합 중 [valid] 한 것 (기본값 조합을 맨 앞에). 조합이 너무 많으면 앞에서 [cap]개까지만 본다.
List<Map<String, int>> enumerateParams(List<(String, int, int, int)> params, bool Function(Map<String, int>) valid, Map<String, int> defaults, {int cap = 20000}) {
  final out = <Map<String, int>>[];
  bool same(Map<String, int> a, Map<String, int> b) => a.length == b.length && a.keys.every((k) => a[k] == b[k]);
  try {
    if (defaults.length == params.length && valid(defaults)) out.add(Map.of(defaults));
  } catch (_) {}
  var acc = <Map<String, int>>[{}];
  for (final (name, lo, hi, step) in params) {
    final next = <Map<String, int>>[];
    for (final m in acc) {
      for (var v = lo; v <= hi; v += (step <= 0 ? 1 : step)) {
        next.add({...m, name: v});
        if (next.length > cap) break;
      }
      if (next.length > cap) break;
    }
    acc = next;
  }
  for (final m in acc) {
    bool ok;
    try {
      ok = valid(m);
    } catch (_) {
      ok = false;
    }
    if (ok && !out.any((o) => same(o, m))) out.add(m);
  }
  return out;
}

String _num(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(v.abs() < 1 ? 2 : 1);

List<List<String>> barRows(String yTitle, List<(String, double)> bars, String suffix) => [
      ['항목', yTitle.isEmpty ? '값' : yTitle],
      for (final (l, v) in bars) [l, '${_num(v)}${suffix.isEmpty ? '' : ' $suffix'}'],
    ];

String flowLine(List<String> nodes, List<String> edges) {
  final b = StringBuffer();
  for (var i = 0; i < nodes.length; i++) {
    b.write(nodes[i]);
    if (i < nodes.length - 1) b.write(i < edges.length && edges[i].isNotEmpty ? '  →(${edges[i]})  ' : '  →  ');
  }
  return b.toString();
}

String atomLine(String symbol, List<int> shells, String charge) => '$symbol${charge.isEmpty ? '' : '^{$charge}'} : 전자 배치 ${shells.join(', ')}';

String materialsKey(List<ProblemMaterial> ms) => [
      for (final m in ms)
        switch (m) {
          MaterialTable(:final rows) => rows.map((r) => r.join(',')).join(';'),
          MaterialPassage(:final entries) => entries.map((e) => e.$2).join(';'),
          MaterialBogi(:final items) => items.join(';'),
          MaterialFigure(:final key) => 'fig:$key',
          MaterialImage(:final png) => 'img:${png.length}',
        },
    ].join('|');

bool looksLikeQuestion(String s) => InlineMarkup.plain(s).contains('?');

final _leadRe = RegExp(r'^\*\*[^*]{1,12}\*\*\s*·\s*');
String stripLead(String s) => s.replaceFirst(_leadRe, '');

final _praiseRe = RegExp(r'^(정답|맞아요|맞아|좋아요|훌륭해요|바로 그거예요|바로 그거야|정확해요|정확해|그렇죠|맞습니다)\s*[!.]*\s*');
String stripPraise(String s) => s.replaceFirst(_praiseRe, '');

/// 호롱이 질문 → 서술형 문제 글
String essayStem(String ask) {
  final q = stripLead(ask).trim();
  return '$q  (그렇게 생각한 까닭을 함께 서술하시오.)';
}
