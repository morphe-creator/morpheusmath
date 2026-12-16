/// 수학 대본(텍스트) → [MathScript]. 오류는 던지지 않고 [MathScript.issues] 에 모은다.
///
/// 줄 형식은 `lib/templates/README.md` 7절과 `assets/math_script/` 의 샘플을 본다.
library;

import 'math_expr.dart';
import 'math_script_model.dart';

const _keywords = {
  '제목', '문제', '최종정답', '해설', '카드', '카드사용', '쪽', //
  '호롱', '질문', '정답', //
  '왼쪽', '그래프', '구간', '세로', '점', '강조', '점선', '음영', '그림',
};

const _circled = '①②③④⑤';
final _keyLine = RegExp(r'^([^\s:：|]{1,6})\s*[:：]\s*(.*)$');
final _bogiLine = RegExp(r'^([ㄱㄴㄷㄹㅁ])\s*[.．)]\s*(.+)$');
final _imageId = RegExp(r'^[A-Za-z]{1,8}-[0-9A-Za-z]{1,12}$');

int? _choiceNo(String s) {
  final t = s.trim();
  if (t.isEmpty) return null;
  final i = _circled.indexOf(t[0]);
  if (i >= 0) return i;
  final n = int.tryParse(t);
  if (n != null && n >= 1 && n <= 5) return n - 1;
  return null;
}

/// 맨 바깥 구분자 [sep] 로 나눈다(괄호 안은 건너뜀).
List<String> _splitTop(String s, String sep) {
  final out = <String>[];
  var depth = 0, st = 0;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (c == '(') depth++;
    if (c == ')') depth--;
    if (c == sep && depth == 0) {
      out.add(s.substring(st, i));
      st = i + 1;
    }
  }
  out.add(s.substring(st));
  return out.map((e) => e.trim()).toList();
}

class _Opts {
  bool dashed = false, bold = false, fresh = false, keep = false;
  int? color;
  String? label;
}

_Opts _readOpts(List<String> parts) {
  final o = _Opts();
  for (final p in parts.skip(1)) {
    if (p.isEmpty) continue;
    if (scriptColorNames.containsKey(p)) {
      o.color = scriptColorNames[p];
    } else if (p == '점선') {
      o.dashed = true;
    } else if (p == '굵게') {
      o.bold = true;
    } else if (p == '새로') {
      o.fresh = true;
    } else if (p == '유지') {
      o.keep = true;
    } else {
      o.label = p;
    }
  }
  return o;
}

class _Parser {
  _Parser(this.src, this.knownImageIds);
  final String src;
  final Set<String>? knownImageIds;
  final script = MathScript();

  LeftState carry = LeftState.empty;
  ScriptPage? page;
  ScriptStep? stepT; // 현재 대사
  int tKind = 0; // 0 carry · 1 step.left · 2 step.afterLeft
  ScriptStep? openChoice;
  bool lastWasChoice = false;
  int line = 0;

  void err(String m) => script.issues.add(ScriptIssue(line, m));
  void warn(String m) =>
      script.issues.add(ScriptIssue(line, m, IssueSeverity.warning));

  LeftState getLeft() => switch (tKind) {
        1 => stepT!.left,
        2 => stepT!.afterLeft ?? stepT!.left,
        _ => carry,
      };

  void setLeft(LeftState s) {
    switch (tKind) {
      case 1:
        stepT!.left = s;
      case 2:
        stepT!.afterLeft = s;
      default:
        if (page != null && page!.steps.isEmpty) page!.initialLeft = s;
    }
    carry = s;
  }

  ScriptPage ensurePage() => page ??= _newPage('');
  ScriptPage _newPage(String title) {
    final p = ScriptPage(title, carry);
    script.pages.add(p);
    return p;
  }

  void closeChoice() {
    final s = openChoice;
    if (s != null && s.hasChoices) {
      if (s.choices.length < 2) {
        script.issues.add(ScriptIssue(s.line, '보기가 2개 이상 있어야 해요'));
      }
      if (s.answer == null) {
        script.issues.add(ScriptIssue(s.line, '보기 아래에 「정답: ②」 줄이 없어요'));
      } else {
        for (var i = 0; i < s.choices.length; i++) {
          if (s.choices[i].reaction == null) {
            script.issues.add(ScriptIssue(
              s.line,
              '보기 ${_circled[i]} 에 →반응 줄이 없어요',
              IssueSeverity.warning,
            ));
          }
        }
      }
    }
    openChoice = null;
    lastWasChoice = false;
  }

  ScriptStep? addStep(StepKind kind, String text, {String? cardId}) {
    closeChoice();
    if (text.trim().isEmpty) {
      err('대사 내용이 비어 있어요');
      return null;
    }
    final p = ensurePage();
    final s = ScriptStep(
        kind: kind, text: text.trim(), left: carry, line: line, cardId: cardId);
    p.steps.add(s);
    stepT = s;
    tKind = 1;
    return s;
  }

  void run() {
    final lines = src.replaceAll('\r\n', '\n').split('\n');
    for (var n = 0; n < lines.length; n++) {
      line = n + 1;
      var raw = lines[n];
      if (n == 0 && raw.startsWith('\uFEFF')) raw = raw.substring(1);
      final t = raw.trim();
      if (t.isEmpty || t.startsWith('#')) continue;
      _one(t);
    }
    closeChoice();
    line = 0;
    if (script.title.isEmpty) warn('「제목:」 줄이 없어요');
    if (script.stepCount == 0) err('호롱 · 질문 대사가 하나도 없어요');
    _validateStates();
  }

  void _one(String t) {
    if (_circled.contains(t[0])) return _choice(t);
    if (t.startsWith('→') || t.startsWith('->')) {
      return _reaction(t.substring(t.startsWith('→') ? 1 : 2).trim());
    }
    final bm = _bogiLine.firstMatch(t);
    if (bm != null) {
      script.bogi.add('${bm.group(1)}. ${bm.group(2)!.trim()}');
      return;
    }
    final m = _keyLine.firstMatch(t);
    if (m == null) return err("알 수 없는 줄: '${_clip(t)}' (「이름: 내용」 꼴이어야 해요)");
    final key = m.group(1)!, arg = m.group(2)!.trim();
    if (!_keywords.contains(key)) {
      return err("알 수 없는 줄 이름 '$key' (쓸 수 있는 이름: ${_keywords.join(' ')})");
    }
    switch (key) {
      case '제목':
        script.title = arg;
        if (arg.isEmpty) err('제목이 비어 있어요');
      case '문제':
        if (arg.isEmpty) return err('문제 내용이 비어 있어요');
        script.problem.add(arg);
      case '최종정답':
        if (_choiceNo(arg) == null) err("최종정답은 ①~⑤ 중 하나여야 해요: '$arg'");
        script.finalAnswer = arg;
      case '해설':
        if (arg.isEmpty) return err('해설 내용이 비어 있어요');
        script.explanation.add(arg);
      case '카드':
        _cardDef(arg);
      case '카드사용':
        final c = script.cards[arg];
        if (c == null) return err("정의되지 않은 카드 '$arg' (「카드: 번호 | 문장」 으로 먼저 정의)");
        addStep(StepKind.card, c.text, cardId: c.id);
      case '쪽':
        closeChoice();
        page = _newPage(arg.isEmpty ? '${script.pages.length + 1}쪽' : arg);
        stepT = null;
        tKind = 0;
      case '호롱':
        addStep(StepKind.horong, arg);
      case '질문':
        final s = addStep(StepKind.question, arg);
        if (s != null) openChoice = s;
      case '정답':
        _answer(arg);
      default:
        _aux(key, arg);
    }
  }

  String _clip(String s) => s.length > 30 ? '${s.substring(0, 30)}…' : s;

  void _cardDef(String arg) {
    final p = _splitTop(arg, '|');
    if (p.length < 2 || p[0].isEmpty || p.sublist(1).join('|').trim().isEmpty) {
      return err('카드는 「카드: 번호 | 문장」 꼴이에요');
    }
    if (script.cards.containsKey(p[0])) return err("카드 번호 '${p[0]}' 가 두 번 나왔어요");
    script.cards[p[0]] = ScriptCard(p[0], p.sublist(1).join('|').trim());
  }

  void _choice(String t) {
    final s = openChoice;
    if (s == null) return err('보기(①…)는 「질문:」 아래에만 쓸 수 있어요');
    if (s.answer != null) return err('「정답:」 뒤에는 보기를 더할 수 없어요');
    final no = _circled.indexOf(t[0]);
    if (no != s.choices.length) {
      return err('보기 번호가 ${_circled[s.choices.length]} 순서가 아니에요');
    }
    final text = t.substring(1).trim();
    if (text.isEmpty) return err('보기 내용이 비어 있어요');
    s.choices.add(ChoiceSpec(text));
    lastWasChoice = true;
  }

  void _reaction(String text) {
    final s = openChoice;
    if (s == null || !s.hasChoices || !lastWasChoice) {
      return err('→ 줄은 보기(①…) 바로 아래에만 쓸 수 있어요');
    }
    if (text.isEmpty) return err('→ 뒤 대사가 비어 있어요');
    final i = s.choices.length - 1;
    if (s.choices[i].reaction != null) return err('보기 ${_circled[i]} 에 → 줄이 두 번 나왔어요');
    s.choices[i] = ChoiceSpec(s.choices[i].text, reaction: text);
    lastWasChoice = false;
  }

  void _answer(String arg) {
    final s = openChoice;
    if (s == null || !s.hasChoices) {
      return err('「정답:」 은 보기(①…)가 있는 질문 아래에만 쓸 수 있어요(문제 전체 답은 「최종정답:」)');
    }
    if (s.answer != null) return err('정답이 두 번 나왔어요');
    final no = _choiceNo(arg);
    if (no == null || no >= s.choices.length) {
      return err("정답 '$arg' 가 보기 범위(①~${_circled[s.choices.length - 1]}) 밖이에요");
    }
    s.answer = no;
    stepT = s;
    tKind = 2;
    lastWasChoice = false;
  }

  // ───────── 왼쪽 칠판 줄 ─────────

  void _aux(String key, String arg) {
    var st = getLeft();
    try {
      switch (key) {
        case '왼쪽':
          final p = _splitTop(arg, '|');
          final o = _readOpts([''] + p);
          // 첫 조각이 '새로'/'유지' 일 수 있어 따로 본다
          var fresh = o.fresh, caption = o.label;
          if (p.isNotEmpty && p.first == '새로') fresh = true;
          if (fresh) st = LeftState.empty;
          if (caption != null) st = st.copyWith(caption: caption);
        case '그림':
          if (!_imageId.hasMatch(arg)) {
            return err("그림 번호 '$arg' 모양이 이상해요(예: M-0725)");
          }
          if (knownImageIds != null && !knownImageIds!.contains(arg)) {
            return err("없는 그림 번호 '$arg'");
          }
          st = st.copyWith(imageId: arg);
        case '그래프':
          st = _graph(st, arg);
        case '구간' || '세로':
          st = _range(st, key, arg);
        case '점':
          st = _point(st, arg);
        case '강조' || '점선':
          st = _mark(st, arg, dashed: key == '점선');
        case '음영':
          st = _shade(st, arg);
      }
    } on ExprError catch (e) {
      return err('$key 줄: ${e.message}');
    } on FormatException catch (e) {
      return err('$key 줄: ${e.message}');
    }
    setLeft(st);
  }

  LeftState _graph(LeftState st, String arg) {
    final p = _splitTop(arg, '|');
    final o = _readOpts(p);
    final body = p.first;
    final eq = body.indexOf('=');
    String lhs = '', rhs = body;
    if (eq >= 0) {
      lhs = body.substring(0, eq).trim();
      rhs = body.substring(eq + 1).trim();
    }
    var name = '';
    String? autoLabel;
    if (lhs.isNotEmpty && lhs != 'y') {
      final m = RegExp(r"^([fgh])('*)\s*(\(\s*x\s*\))?$").firstMatch(lhs);
      if (m == null) {
        throw FormatException("그래프 왼쪽 '$lhs' 는 y, f(x), f'(x) 꼴이어야 해요"
            '(세로선은 「강조: x=0」)');
      }
      if (m.group(2)!.isEmpty) {
        name = m.group(1)!;
      } else {
        // f'(x) 같은 도함수 그래프는 f 로 부를 수 없게 따로 이름을 둔다(f' 는 f 의 도함수라서)
        name = 'd${st.curves.length}';
        autoLabel = lhs.endsWith(')') ? lhs : "$lhs(x)";
      }
    }
    final expr = parseExprChecked(rhs, st.context);
    final curves = [...st.curves];
    if (name.isNotEmpty) {
      curves.removeWhere((c) => c.name == name); // 같은 이름은 바꿔 놓기
    }
    if (name.isEmpty) {
      final used = curves.map((c) => c.name).toSet();
      name = ['f', 'g', 'h'].firstWhere((n) => !used.contains(n),
          orElse: () => 'c${curves.length}');
    }
    curves.add(CurveSpec(
      name: name,
      source: rhs,
      expr: expr,
      label: o.label ?? autoLabel,
      dashed: o.dashed,
      bold: o.bold,
      color: o.color,
      line: line,
    ));
    return st.copyWith(curves: curves);
  }

  double _num(String s, LeftState st) {
    final e = parseExprChecked(s, st.context);
    if (e.hasX) throw ExprError("'$s' 는 숫자 식이어야 해요(x 없이)");
    final v = e.eval(0, st.context);
    if (!v.isFinite) throw ExprError("'$s' 값을 계산할 수 없어요");
    return v;
  }

  LeftState _range(LeftState st, String key, String arg) {
    final parts = arg.split('~');
    if (parts.length != 2) throw FormatException("$key 은 「a~b」 꼴이에요: '$arg'");
    final a = _num(parts[0], st), b = _num(parts[1], st);
    if (!(a < b)) throw FormatException("$key 의 앞 수가 뒤 수보다 작아야 해요: '$arg'");
    return key == '구간'
        ? st.copyWith(xMin: a, xMax: b)
        : st.copyWith(yMin: a, yMax: b);
  }

  LeftState _point(LeftState st, String arg) {
    final p = _splitTop(arg, '|');
    final o = _readOpts(p);
    final body = p.first;
    if (!(body.startsWith('(') && body.endsWith(')'))) {
      throw FormatException("점은 「점: (x, y)」 꼴이에요: '$body'");
    }
    final xy = _splitTop(body.substring(1, body.length - 1), ',');
    if (xy.length != 2) throw FormatException("점 좌표가 두 개가 아니에요: '$body'");
    final pt = PointSpec(_num(xy[0], st), _num(xy[1], st),
        label: o.label, color: o.color, line: line);
    return st.copyWith(points: [...st.points, pt]);
  }

  LeftState _mark(LeftState st, String arg, {required bool dashed}) {
    final p = _splitTop(arg, '|');
    final o = _readOpts(p);
    final m = RegExp(r'^([xy])\s*=\s*(.+)$').firstMatch(p.first);
    if (m == null) throw FormatException("「x=값」 또는 「y=값」 꼴이어야 해요: '${p.first}'");
    final mk = MarkLineSpec(
      vertical: m.group(1) == 'x',
      value: _num(m.group(2)!, st),
      dashed: dashed || o.dashed,
      label: o.label,
      color: o.color,
      line: line,
    );
    return st.copyWith(marks: [...st.marks, mk]);
  }

  LeftState _shade(LeftState st, String arg) {
    final p = _splitTop(arg, '|');
    final o = _readOpts(p);
    final body = p.first;
    final cm = RegExp(r'^(.+?)(<=|>=|≤|≥|<|>)(.+)$').firstMatch(body);
    if (cm != null) {
      final op = switch (cm.group(2)) { '≤' => '<=', '≥' => '>=', var s => s! };
      final ctx = st.context;
      final l = parseExprChecked(cm.group(1)!, ctx);
      final r = parseExprChecked(cm.group(3)!, ctx);
      final cond = ShadeCond(l, op, r, body);
      return st.copyWith(shades: [
        ...st.shades,
        ShadeSpec(cond: cond, label: o.label, color: o.color ?? 0xFFE53935, line: line),
      ]);
    }
    final parts = body.split('~');
    if (parts.length != 2) {
      throw FormatException("음영은 「a~b」 또는 「f'<0」 꼴이에요: '$body'");
    }
    double edge(String s, double inf) {
      final t = s.trim();
      if (t == '∞' || t == '+∞') return 1e9;
      if (t == '-∞' || t == '−∞') return -1e9;
      return _num(t, st);
    }

    final a = edge(parts[0], -1), b = edge(parts[1], 1);
    if (!(a < b)) throw FormatException("음영 구간의 앞 수가 뒤 수보다 작아야 해요: '$body'");
    return st.copyWith(shades: [
      ...st.shades,
      ShadeSpec(lo: a, hi: b, label: o.label, color: o.color ?? 0xFFE53935, line: line),
    ]);
  }

  // ───────── 마무리 검사 ─────────

  void _validateStates() {
    final seen = <String>{};
    void issue(int ln, String m, [IssueSeverity sev = IssueSeverity.error]) {
      if (seen.add('$ln|$m')) script.issues.add(ScriptIssue(ln, m, sev));
    }

    String f(double v) =>
        v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(3);

    void check(LeftState s) {
      final hasRange = s.xMin != null && s.xMax != null;
      final firstLine = [
        ...s.curves.map((c) => c.line),
        ...s.points.map((c) => c.line),
        ...s.marks.map((c) => c.line),
      ];
      if (s.hasGraph && !hasRange && firstLine.isNotEmpty) {
        final ln = firstLine.reduce((a, b) => a < b ? a : b);
        issue(ln, '「구간: a~b」 줄이 없어 기본 구간 −3~3 으로 그려요', IssueSeverity.warning);
      }
      final yR = s.yMin != null && s.yMax != null;
      for (final p in s.points) {
        if (hasRange && (p.x < s.xMin! - 1e-9 || p.x > s.xMax! + 1e-9)) {
          issue(p.line,
              '점 (${f(p.x)}, ${f(p.y)}) 이 구간 ${f(s.xMin!)}~${f(s.xMax!)} 밖에 있어요');
        }
        if (yR && (p.y < s.yMin! - 1e-9 || p.y > s.yMax! + 1e-9)) {
          issue(p.line,
              '점 (${f(p.x)}, ${f(p.y)}) 이 세로 범위 ${f(s.yMin!)}~${f(s.yMax!)} 밖에 있어요');
        }
        if (s.curves.isNotEmpty) {
          final ctx = s.context;
          final on = s.curves.any((c) {
            final v = c.expr.eval(p.x, ctx);
            return v.isFinite && (v - p.y).abs() <= 1e-6 * (1 + p.y.abs());
          });
          if (!on) {
            issue(p.line, '점 (${f(p.x)}, ${f(p.y)}) 이 어느 그래프 위에도 있지 않아요(의도한 점이면 무시)',
                IssueSeverity.warning);
          }
        }
      }
      for (final m in s.marks) {
        if (m.vertical && hasRange && (m.value < s.xMin! - 1e-9 || m.value > s.xMax! + 1e-9)) {
          issue(m.line, '세로선 x=${f(m.value)} 이 구간 ${f(s.xMin!)}~${f(s.xMax!)} 밖에 있어요');
        }
        if (!m.vertical && yR && (m.value < s.yMin! - 1e-9 || m.value > s.yMax! + 1e-9)) {
          issue(m.line, '가로선 y=${f(m.value)} 이 세로 범위 밖에 있어요');
        }
      }
      for (final sh in s.shades) {
        if (hasRange && sh.lo != null && (sh.hi! < s.xMin! || sh.lo! > s.xMax!)) {
          issue(sh.line, '음영 구간이 보이는 구간 ${f(s.xMin!)}~${f(s.xMax!)} 밖이에요');
        }
      }
    }

    for (final p in script.pages) {
      check(p.initialLeft);
      for (final s in p.steps) {
        check(s.left);
        if (s.afterLeft != null) check(s.afterLeft!);
      }
    }
  }
}

/// 대본 텍스트를 읽어 [MathScript] 를 돌려준다. [knownImageIds] 를 주면 「그림:」 번호가 목록에 있는지도 본다.
MathScript parseMathScript(String src, {Set<String>? knownImageIds}) {
  final p = _Parser(src, knownImageIds);
  p.run();
  p.script.issues.sort((a, b) => a.line.compareTo(b.line));
  return p.script;
}
