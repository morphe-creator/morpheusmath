import 'package:morpheusmath/features/math_training/elementary/presentation/elem_choice_mark.dart';

import 'template/spec.dart';
import 'units/catalog.dart';

/// 입학진단평가 · 대결실에서 쓰는 중등 과학 글자 문항 (단원 데이터에서 자동으로 뽑는다).
class SciQuizItem {
  const SciQuizItem({required this.id, required this.unitId, required this.unitIndex, required this.unitTitle, required this.kind, required this.question, required this.choices, required this.correct, required this.explain, this.passage});
  final String id; // 예: mid_sci_v2_u01:d0
  final String unitId; // 예: mid_sci_v2_u01
  final int unitIndex; // 0 … 22
  final String unitTitle;
  final String kind; // 개념 · 분류 · 심화 · 자료
  final String question;
  final List<String> choices;
  final int correct;
  final String explain;
  final String? passage; // 자료 문항의 표(글자)
  bool get hasPassage => passage != null;

  /// 시험지 형식 선지(① … ⑤). Word 시험지 내보내기 · 화면이 같은 함수([elemNumberedChoices])로 붙인다(t3260u).
  List<String> get markedChoices => elemNumberedChoices(choices);
}

/// 중1 = 1~7, 중2 = 8~15, 중3 = 16~23 단원
const sciGradeRanges = {1: (0, 7), 2: (7, 15), 3: (15, 23)};

String sciUnitId(int index) => 'mid_sci_v2_u${(index + 1).toString().padLeft(2, '0')}';
int? sciUnitIndexOf(String id) {
  final m = RegExp(r'^mid_sci_v2_u(\d\d)$').firstMatch(id);
  if (m == null) return null;
  final i = int.parse(m.group(1)!) - 1;
  return i >= 0 && i < allUnits.length ? i : null;
}

int sciGradeOfUnit(int index) => index < 7 ? 1 : (index < 15 ? 2 : 3);

const _sup = {'0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴', '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹', '+': '⁺', '-': '⁻', '−': '⁻', 'n': 'ⁿ'};
const _sub = {'0': '₀', '1': '₁', '2': '₂', '3': '₃', '4': '₄', '5': '₅', '6': '₆', '7': '₇', '8': '₈', '9': '₉', '+': '₊', '-': '₋'};
const _sym = {'times': ' × ', 'cdot': ' · ', 'div': ' ÷ ', 'Delta': 'Δ', 'approx': ' ≈ ', 'to': ' → ', 'Phi': 'Φ', 'lambda': 'λ', 'sigma': 'σ', 'pi': 'π', 'eta': 'η', 'deg': '°', 'pm': ' ± ', 'rightleftharpoons': ' ⇌ ', 'minus': '−', 'delta': 'δ', 'rightarrow': ' → ', 'leftarrow': ' ← ', 'mu': 'μ', 'circ': '°'};

/// 마크업(**굵게**, $수식$)을 글자로. 글자로 옮길 수 없는 수식(분수 등)이면 null.
String? sciPlain(String s) {
  final out = StringBuffer();
  var math = false;
  var i = 0;
  while (i < s.length) {
    final c = s[i];
    if (c == '*' && i + 1 < s.length && s[i + 1] == '*') {
      i += 2;
      continue;
    }
    if (c == r'$') {
      math = !math;
      i++;
      continue;
    }
    if (math && c == r'\') {
      var j = i + 1;
      while (j < s.length && RegExp(r'[A-Za-z]').hasMatch(s[j])) {
        j++;
      }
      final cmd = s.substring(i + 1, j);
      final v = _sym[cmd];
      if (v == null) return null; // \frac 등
      out.write(v);
      i = j;
      continue;
    }
    if (math && (c == '^' || c == '_')) {
      final map = c == '^' ? _sup : _sub;
      String grp;
      if (i + 1 < s.length && s[i + 1] == '{') {
        final end = s.indexOf('}', i + 2);
        if (end < 0) return null;
        grp = s.substring(i + 2, end);
        i = end + 1;
      } else if (i + 1 < s.length) {
        grp = s[i + 1];
        i += 2;
      } else {
        return null;
      }
      for (final ch in grp.split('')) {
        final m = map[ch];
        if (m == null) return null;
        out.write(m);
      }
      continue;
    }
    if (math && (c == '{' || c == '}')) {
      i++;
      continue;
    }
    out.write(c);
    i++;
  }
  if (math) return null;
  return out.toString().replaceAll(RegExp(r'[ \t]{2,}'), ' ').trim();
}

List<String>? _plainAll(List<String> xs) {
  final r = <String>[];
  for (final x in xs) {
    final p = sciPlain(x);
    if (p == null || p.isEmpty) return null;
    r.add(p);
  }
  return r.toSet().length == r.length ? r : null; // 보기 중복이면 버림
}

String? _tableText(List<MaterialSpec> ms) {
  final parts = <String>[];
  for (final m in ms) {
    if (m is TableSpec) {
      final rows = <String>[];
      for (final row in m.rows) {
        final cells = _plainAll(row.map((e) => e.isEmpty ? '-' : e).toList()) ?? row.map(sciPlain).whereType<String>().toList();
        if (cells.length != row.length) return null;
        rows.add(cells.join(' | '));
      }
      final cap = m.caption == null ? null : sciPlain(m.caption!);
      parts.add([if (cap != null && cap.isNotEmpty) '[$cap]', ...rows].join('\n'));
    } else if (m is BarSpec) {
      final cap = m.caption == null ? null : sciPlain(m.caption!);
      final title = sciPlain(m.yTitle) ?? '';
      final lines = <String>[];
      for (final b in m.bars) {
        final l = sciPlain(b.label);
        if (l == null) return null;
        final v = b.value == b.value.roundToDouble() ? b.value.toInt().toString() : b.value.toString();
        lines.add('$l: $v');
      }
      parts.add([if (cap != null && cap.isNotEmpty) '[$cap]', if (title.isNotEmpty) '($title)', ...lines].join('\n'));
    } else {
      return null; // 그래프 · 그림 자료는 글자로 옮기지 않는다
    }
  }
  return parts.isEmpty ? null : parts.join('\n\n');
}

final Map<int, List<SciQuizItem>> _cache = {};

/// 한 단원의 문항: 개념대화 · 분류 놀이 · 심화 질문 (+ withPassage면 표·막대 자료 소통)
List<SciQuizItem> sciQuizItemsOf(int index, {bool withPassage = true}) {
  final all = _cache.putIfAbsent(index, () => _build(index));
  return withPassage ? all : all.where((e) => !e.hasPassage).toList();
}

List<SciQuizItem> _build(int index) {
  final u = allUnits[index];
  final id = sciUnitId(index);
  final title = sciPlain(u.title) ?? u.title;
  final out = <SciQuizItem>[];
  void add(String key, String kind, String q, List<String> cs, int correct, String explain, {String? passage}) {
    final pq = sciPlain(q);
    final pcs = _plainAll(cs);
    final pe = sciPlain(explain) ?? '';
    if (pq == null || pq.isEmpty || pcs == null || pcs.length < 2 || correct < 0 || correct >= pcs.length) return;
    out.add(SciQuizItem(id: '$id:$key', unitId: id, unitIndex: index, unitTitle: title, kind: kind, question: pq, choices: pcs, correct: correct, explain: pe, passage: passage));
  }

  for (var i = 0; i < u.dialogue.length; i++) {
    final d = u.dialogue[i];
    add('d$i', '개념', d.ask, d.choices, d.correct, d.right);
  }
  for (var k = 0; k < u.interactions.length; k++) {
    final it = u.interactions[k];
    if (it is SortSpec && it.bins.length >= 2) {
      for (var i = 0; i < it.items.length; i++) {
        final s = it.items[i];
        add('s${k}_$i', '분류', '「${s.label}」은(는) 어느 쪽에 들어갈까요?', it.bins, s.bin, s.why);
      }
    }
  }
  for (var i = 0; i < u.deep.length; i++) {
    final d = u.deep[i];
    if (d.ask != null && d.choices.length >= 2) add('h$i', '심화', d.ask!, d.choices, d.correct, d.answerNote);
  }
  for (var s = 0; s < u.steps.length; s++) {
    final talks = u.steps[s].talks;
    for (var i = 0; i < talks.length; i++) {
      final t = talks[i];
      final passage = _tableText(t.materials);
      if (passage == null) continue;
      add('t$s$i', '자료', t.ask, t.choices, t.correct, t.explain, passage: passage);
    }
  }
  return out;
}

/// 학년(1~3)의 단원 번호들
List<int> sciUnitsOfGrade(int grade) {
  final r = sciGradeRanges[grade.clamp(1, 3)]!;
  return [for (var i = r.$1; i < r.$2; i++) i];
}
