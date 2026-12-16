/// 초등 개념 원고 마크다운을 [ElemScreen] · [ElemLessonPlan] 으로 바꾼다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_solve_aid.dart';

/// 트리 하나 분량의 개념 원고.
class ElemConceptLesson {
  const ElemConceptLesson({
    required this.unitId,
    required this.treeId,
    required this.title,
    this.keyPoints = const [],
    this.explainLines = const [],
    this.explainFigures = const [],
    this.misconceptionLines = const [],
    this.misconceptionFigures = const [],
    this.check,
    this.checkLines = const [],
    this.checkFigures = const [],
    this.plan,
    this.recapLines,
    this.recapStartLine = 0,
  });

  final String unitId;
  final String treeId;
  final String title;
  final List<String> keyPoints;
  final List<ElemLine> explainLines;
  final List<ElemFigure> explainFigures;
  final List<ElemLine> misconceptionLines;
  final List<ElemFigure> misconceptionFigures;
  final ElemCheck? check;
  final List<ElemLine> checkLines;
  final List<ElemFigure> checkFigures;
  final ElemLessonPlan? plan;

  /// 트리 끝 `## 마지막 정리` 구역의 줄들(제목 줄 제외). 없으면 null.
  /// 본편 Step 에는 넣지 않는다. 공용 템플릿 `templates/concept_recap` 의 `parseConceptRecap` 으로 읽는다.
  final List<String>? recapLines;

  /// [recapLines] 첫 줄의 원본 줄 번호(1부터, 검사 메시지용).
  final int recapStartLine;

  List<ElemScreen> toScreens() {
    if (plan != null && plan!.steps.isNotEmpty) return plan!.toScreens();
    final pages = <ElemScreen>[
      _page(
        title: title.isEmpty ? '원리 설명' : title,
        lines: explainLines,
        figures: explainFigures,
      ),
      _page(
        title: '오해하기 쉬운 점',
        lines: misconceptionLines,
        figures: misconceptionFigures,
      ),
    ];
    if (check != null || checkLines.isNotEmpty) {
      pages.add(_page(
        title: '확인하기',
        lines: checkLines,
        figures: checkFigures,
        check: check,
      ));
    }
    return pages;
  }

  ElemScreen _page({
    required String title,
    required List<ElemLine> lines,
    required List<ElemFigure> figures,
    ElemCheck? check,
  }) =>
      ElemScreen(
        title: title,
        lines: lines,
        keyPoints: keyPoints,
        figures: figures,
        figure: figures.isEmpty ? null : figures.first,
        figureOpen: figures.isNotEmpty,
        check: check,
      );
}

/// `## Step` 또는 `## 핵심` / `## 설명` / `## 오개념` / `## 점검` 형식의 파서.
class ElemConceptMarkdown {
  const ElemConceptMarkdown._();

  static List<ElemConceptLesson> parseDocument(String raw) {
    final lessons = <ElemConceptLesson>[];
    var unitId = '';
    final chunks = _splitTrees(raw);
    for (final chunk in chunks) {
      if (chunk.unitId.isNotEmpty) unitId = chunk.unitId;
      if (chunk.treeId.isEmpty) continue;
      lessons.add(_parseLesson(chunk, unitId: unitId));
    }
    if (lessons.isEmpty) {
      throw FormatException('개념 원고에 @tree 가 없습니다.');
    }
    return lessons;
  }

  static ElemConceptLesson _parseLesson(_TreeChunk chunk, {required String unitId}) {
    if (unitId.isEmpty) {
      throw FormatException('@unit 이 없습니다: ${chunk.treeId}');
    }
    final List<ElemConceptStep> steps;
    try {
      steps = _parseSteps(chunk.body, unitTitle: chunk.docTitle.isEmpty ? chunk.title : chunk.docTitle);
    } on FormatException catch (e) {
      throw FormatException('${chunk.treeId}: ${e.message}');
    }
    if (steps.isNotEmpty) {
      final main = [for (final s in steps) if (!s.isSupplement) s];
      final supplements = [for (final s in steps) if (s.isSupplement) s];
      if (main.isEmpty) {
        throw FormatException('${chunk.treeId}: 본편 Step이 없습니다. 보충학습만 있을 수는 없어요.');
      }
      int? after;
      for (final s in supplements) {
        final raw = s.fields['afterStep'];
        if (raw == null || raw.trim().isEmpty) continue;
        after = int.tryParse(raw.replaceAll(RegExp(r'[^0-9]'), ''));
        break;
      }
      return ElemConceptLesson(
        unitId: unitId,
        treeId: chunk.treeId,
        title: chunk.title,
        plan: ElemLessonPlan(
          unitId: unitId,
          treeId: chunk.treeId,
          title: chunk.title,
          steps: main,
          supplements: supplements,
          supplementAfter: after,
        ),
        recapLines: chunk.recap,
        recapStartLine: chunk.recapStartLine,
      );
    }
    final sections = _splitSections(chunk.body);
    final keyPoints = _parseKeyPoints(sections['핵심'] ?? '');
    if (keyPoints.isEmpty) {
      throw FormatException('${chunk.treeId}: ## 핵심 이 비어 있습니다.');
    }
    final explain = _parseSpoken(sections['설명'] ?? '');
    if (explain.lines.isEmpty) {
      throw FormatException('${chunk.treeId}: ## 설명 이 비어 있습니다.');
    }
    final miss = _parseSpoken(sections['오개념'] ?? '');
    if (miss.lines.isEmpty) {
      throw FormatException('${chunk.treeId}: ## 오개념 이 비어 있습니다.');
    }
    final checkRaw = sections['점검'] ?? '';
    final checkSpoken = checkRaw.trim().isEmpty ? const _SpokenBlock() : _parseSpoken(checkRaw);
    final check = checkRaw.trim().isEmpty ? null : _parseCheck(checkRaw);
    final prompt = _checkPrompt(checkRaw);
    return ElemConceptLesson(
      unitId: unitId,
      treeId: chunk.treeId,
      title: chunk.title,
      keyPoints: keyPoints,
      explainLines: explain.lines,
      explainFigures: explain.figures,
      misconceptionLines: miss.lines,
      misconceptionFigures: miss.figures,
      check: check,
      checkLines: [
        if (prompt.isNotEmpty) ElemLine(ElemLineKind.teacher, prompt),
      ],
      checkFigures: checkSpoken.figures,
      recapLines: chunk.recap,
      recapStartLine: chunk.recapStartLine,
    );
  }

  static final _stepHeading = RegExp(r'^##\s+(?:Step|스텝)\s*(\d+)\s*(.*)$');
  static final _supplementHeading = RegExp(r'^##\s+보충(?:학습)?(?:\s+(?:Step|스텝)?\s*\d+)?\s*(.*)$');
  static final _introHeading = RegExp('^##\\s+(${ElemPageTypes.introHeadings.join('|')})(?:\\s+(.*))?\$');
  /// 트리 끝 정리 구역 제목(공용 `templates/concept_recap` 의 `## 마지막 정리` 와 같은 문법).
  static final _recapHeading = RegExp(r'^##\s*마지막\s*정리\s*$');
  static final _pageTag = RegExp(r'^([가-힣A-Za-z0-9]+)\s*[:：]\s*(.*)$');

  /// `## Step N 제목` 또는 `## 인트로` 한 덩어리가 페이지 하나다.
  /// 형식은 `형식: 비교` 한 줄로 고른다(없으면 대화).
  static List<ElemConceptStep> _parseSteps(String body, {String unitTitle = ''}) {
    final steps = <ElemConceptStep>[];
    final lines = body.replaceAll('\r\n', '\n').split('\n');
    String? title;
    var introHeading = false;
    var supplementHeading = false;
    final buf = StringBuffer();

    void flush() {
      final name = title;
      if (name == null) return;
      steps.add(_buildStep(name, buf.toString(), introHeading: introHeading, supplementHeading: supplementHeading, unitTitle: unitTitle));
      buf.clear();
    }

    for (final raw in lines) {
      final trimmed = raw.trim();
      final match = _stepHeading.firstMatch(trimmed);
      final intro = match == null ? _introHeading.firstMatch(trimmed) : null;
      if (match != null) {
        flush();
        final rest = match.group(2)!.trim();
        title = rest.isEmpty ? 'Step ${match.group(1)}' : rest;
        introHeading = false;
        supplementHeading = false;
        continue;
      }
      if (intro != null) {
        flush();
        final rest = (intro.group(2) ?? '').trim();
        title = rest.isEmpty ? intro.group(1)! : rest;
        introHeading = true;
        supplementHeading = false;
        continue;
      }
      final supp = _supplementHeading.firstMatch(trimmed);
      if (supp != null) {
        flush();
        final rest = (supp.group(1) ?? '').trim();
        title = rest.isEmpty ? '보충학습' : rest;
        introHeading = false;
        supplementHeading = true;
        continue;
      }
      if (title != null) buf.writeln(raw);
    }
    flush();
    return steps;
  }

  /// 페이지 한 장: 형식·형식 전용 필드를 읽고, 형식 규칙(필수 내용)을 검사한다.
  static ElemConceptStep _buildStep(
    String name,
    String body, {
    required bool introHeading,
    bool supplementHeading = false,
    required String unitTitle,
  }) {
    String? typeRaw;
    final rest = StringBuffer();
    final tagged = <String, String>{};
    for (final raw in body.split('\n')) {
      final m = _pageTag.firstMatch(raw.trim());
      if (m != null && m.group(1) == ElemPageTypes.typeTag) {
        typeRaw = m.group(2)!.trim();
        continue;
      }
      if (m != null && ElemPageTypes.specs.any((s) => s.fieldTags.containsKey(m.group(1)))) {
        tagged[m.group(1)!] = m.group(2)!.trim();
        continue;
      }
      rest.writeln(raw);
    }

    final ElemPageSpec spec;
    if (typeRaw != null && typeRaw.isNotEmpty) {
      final found = ElemPageTypes.find(typeRaw);
      if (found == null) {
        throw FormatException('Step "$name": 알 수 없는 형식 "$typeRaw". 쓸 수 있는 형식: ${ElemPageTypes.help}');
      }
      spec = found;
    } else {
      spec = ElemPageTypes.specOf(introHeading
          ? ElemPageTypes.intro
          : (supplementHeading ? ElemPageTypes.supplement : ElemPageTypes.dialogue));
    }

    final fields = <String, String>{};
    for (final e in spec.fieldTags.entries) {
      final v = tagged[e.key];
      if (v != null && v.isNotEmpty) fields[e.value] = v;
    }
    for (final tag in tagged.keys) {
      if (!spec.fieldTags.containsKey(tag)) {
        throw FormatException('Step "$name": "$tag:" 줄은 ${spec.key}(${spec.label}) 형식에서 쓰지 않아요.');
      }
    }
    if (spec.fieldTags.containsValue('unitTitle') && !fields.containsKey('unitTitle') && unitTitle.isNotEmpty) {
      fields['unitTitle'] = unitTitle;
    }
    for (final req in spec.requiredFields) {
      if ((fields[req] ?? '').isEmpty) {
        final tag = spec.fieldTags.entries.firstWhere((e) => e.value == req).key;
        throw FormatException('Step "$name": ${spec.key}(${spec.label}) 형식에는 "$tag:" 줄이 필요해요.');
      }
    }

    var beats = _parseBeats(rest.toString());
    if (spec.needsBeats && beats.isEmpty) {
      throw FormatException('Step "$name" 에 대사가 없습니다.');
    }
    if (spec.needsFigure && !beats.any((b) => b.figure != null)) {
      throw FormatException('Step "$name": ${spec.key}(${spec.label}) 형식에는 "그림:" 줄이 필요해요.');
    }
    if (!spec.needsBeats) {
      if (beats.isNotEmpty) {
        throw FormatException('Step "$name": ${spec.key}(${spec.label}) 형식에는 호롱 대사를 쓰지 않아요. ${spec.fieldTags.keys.map((t) => '"$t:"').join(', ')} 줄만 쓰세요.');
      }
      beats = [ElemStepBeat(speech: fields['question'] ?? '')];
    }
    return ElemConceptStep(title: name, beats: beats, type: spec.key, fields: fields);
  }

  static List<ElemStepBeat> _parseBeats(String body) {
    final beats = <_BeatDraft>[];
    _BeatDraft? cur;

    void start({required String speech, bool student = false}) {
      cur = _BeatDraft(speech: speech, student: student);
      beats.add(cur!);
    }

    for (final raw in body.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final spoken = _spokenLine(line);
      if (spoken != null) {
        start(speech: spoken.text, student: spoken.kind == ElemLineKind.student);
        continue;
      }
      cur ??= () {
        final d = _BeatDraft();
        beats.add(d);
        return d;
      }();
      final tagged = RegExp(r'^(반응\s+[^:：]+?)\s*[:：]\s*(.*)$').firstMatch(line) ??
          RegExp(r'^([가-힣A-Za-z0-9 ]+?)\s*[:：]\s*(.*)$').firstMatch(line);
      if (tagged == null) continue;
      final tag = tagged.group(1)!.trim();
      final value = tagged.group(2)!.trim();
      if (tag == '칠판') {
        cur!.boardExpr = value;
      } else if (tag == '규칙') {
        cur!.boardRule = value;
      } else if (tag == '중간식') {
        cur!.boardWork = value;
      } else if (tag == '채움' || tag == '결과식') {
        cur!.boardFill = value;
      } else if (tag == '물음') {
        // 한 장면에 물음이 이미 있으면 새 장면으로 나눠, 두 번째 확인문제가 앞 문제를 덮어쓰지 않게 한다.
        if (cur!.question.isNotEmpty) {
          start(speech: '', student: false);
        }
        cur!.question = value;
      } else if (tag == '보기') {
        cur!.choices = value.split(RegExp(r'\s*\|\s*')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      } else if (tag == '정답') {
        cur!.answerRaw = value;
      } else if (tag == '시도 횟수') {
        final tries = int.tryParse(value);
        if (tries == null || tries < 1 || tries > 3) {
          throw const FormatException('시도 횟수는 1~3이어야 해요.');
        }
        cur!.maxTries = tries;
      } else if (tag == '힌트') {
        cur!.hint = value;
      } else if (tag == '풀이') {
        cur!.reveal = value;
      } else if (tag == '예제') {
        cur!.workedFlag = RegExp(r'^(예|네|true|yes|y|1)$', caseSensitive: false).hasMatch(value);
      } else if (tag == '예제식') {
        cur!.workedExpr = value;
      } else if (tag == '풀이단계') {
        final cut = value.indexOf('|');
        cur!.workedSteps.add(cut < 0
            ? ElemWorkedStep(say: value)
            : ElemWorkedStep(say: value.substring(0, cut).trim(), board: value.substring(cut + 1).trim()));
      } else if (tag == '참고제목') {
        cur!.refTitle = value;
      } else if (tag == '참고식') {
        cur!.refLines = [for (final l in value.split(RegExp(r'\s;\s'))) if (l.trim().isNotEmpty) l.trim()];
      } else if (tag == '참고') {
        cur!.refFigure = _lookupFigure(value);
      } else if (tag == '힌트그림') {
        cur!.hintFigure = _lookupFigure(value);
      } else if (tag.startsWith('반응')) {
        final key = tag.substring(2).trim();
        if (key.isNotEmpty) cur!.reactions[key] = value;
      } else if (tag.startsWith('그림')) {
        cur!.figure = _lookupFigure(value);
      }
    }

    return [for (final d in beats) d.toBeat()];
  }

  static List<_TreeChunk> _splitTrees(String raw) {
    final lines = raw.replaceAll('\r\n', '\n').split('\n');
    final chunks = <_TreeChunk>[];
    var unitId = '';
    var title = '';
    var docTitle = '';
    String? treeId;
    final buf = StringBuffer();
    // `## 마지막 정리` 구역: 본편(Step)에 섞이지 않게 따로 모은다(트리마다 하나, 다음 `# ` · `@tree` 앞까지).
    List<String>? recap;
    var recapStart = 0;

    void flush() {
      final id = treeId;
      if (id == null) return;
      chunks.add(_TreeChunk(
        unitId: unitId,
        treeId: id,
        title: title,
        body: buf.toString(),
        docTitle: docTitle,
        recap: recap,
        recapStartLine: recapStart,
      ));
      buf.clear();
      treeId = null;
      title = '';
      recap = null;
      recapStart = 0;
    }

    for (var i = 0; i < lines.length; i++) {
      final rawLine = lines[i];
      final line = rawLine.trimRight();
      final trimmed = line.trim();
      if (trimmed.startsWith('# ') && !trimmed.startsWith('##')) {
        // `# 제목`은 이어지는 트리의 왼쪽 단원 제목이다. 현재 트리를 먼저 닫아야
        // 다음 소단원 제목(예: 원과 부채꼴)이 이전 트리 인트로에 붙지 않는다.
        flush();
        docTitle = trimmed.substring(2).trim();
        continue;
      }
      if (trimmed.startsWith('@unit ')) {
        unitId = trimmed.substring(6).trim();
        continue;
      }
      if (trimmed.startsWith('@tree ')) {
        flush();
        treeId = trimmed.substring(6).trim();
        title = '';
        continue;
      }
      if (trimmed.startsWith('@title ')) {
        title = trimmed.substring(7).trim();
        continue;
      }
      if (treeId != null && recap == null && _recapHeading.hasMatch(trimmed)) {
        recap = <String>[];
        recapStart = i + 2;
        continue;
      }
      if (treeId != null) {
        final r = recap;
        if (r != null) {
          r.add(line);
        } else {
          buf.writeln(line);
        }
      }
    }
    flush();
    return chunks;
  }

  static Map<String, String> _splitSections(String body) {
    final map = <String, String>{};
    final lines = body.split('\n');
    String? current;
    final buf = StringBuffer();

    void flush() {
      final name = current;
      if (name == null) return;
      map[name] = buf.toString();
      buf.clear();
    }

    for (final line in lines) {
      final heading = _headingName(line.trim());
      if (heading != null) {
        flush();
        current = heading;
        continue;
      }
      if (current != null) buf.writeln(line);
    }
    flush();
    return map;
  }

  static String? _headingName(String trimmed) {
    if (!trimmed.startsWith('## ')) return null;
    final name = trimmed.substring(3).trim();
    switch (name) {
      case '핵심':
      case '중요개념':
        return '핵심';
      case '설명':
      case '원리':
        return '설명';
      case '오개념':
      case '오해':
      case '오해하기 쉬운 점':
        return '오개념';
      case '점검':
      case '확인':
        return '점검';
      default:
        return name;
    }
  }

  static List<String> _parseKeyPoints(String body) {
    final points = <String>[];
    for (final raw in body.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      if (line.startsWith('- ')) {
        points.add(line.substring(2).trim());
      } else if (line.startsWith('· ') || line.startsWith('• ')) {
        points.add(line.substring(2).trim());
      } else if (RegExp(r'^\d+[.)]\s').hasMatch(line)) {
        points.add(line.replaceFirst(RegExp(r'^\d+[.)]\s+'), ''));
      }
    }
    return points;
  }

  static _SpokenBlock _parseSpoken(String body) {
    final lines = <ElemLine>[];
    final figures = <ElemFigure>[];
    for (final raw in body.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      if (RegExp(r'^그림\s*[12]?\s*[:：]').hasMatch(line)) {
        final rest = line.split(RegExp(r'[:：]')).skip(1).join(':').trim();
        if (rest.isNotEmpty) figures.add(_lookupFigure(rest));
        continue;
      }
      if (line.startsWith('물음:') || line.startsWith('보기:') || line.startsWith('정답:')) continue;
      final spoken = _spokenLine(line);
      if (spoken != null) lines.add(spoken);
    }
    return _SpokenBlock(lines: lines, figures: figures);
  }

  static ElemLine? _spokenLine(String line) {
    final match = RegExp(r'^(호롱이?|선생님|선생|학생|왜)\s*[:：]\s*(.*)$').firstMatch(line);
    if (match == null) return null;
    final who = match.group(1)!;
    final text = match.group(2)!.trim();
    if (text.isEmpty) return null;
    final kind = switch (who) {
      '학생' => ElemLineKind.student,
      '왜' => ElemLineKind.why,
      _ => ElemLineKind.teacher,
    };
    return ElemLine(kind, text);
  }

  static ElemFigure _lookupFigure(String rest) {
    final parts = rest.split('|');
    final id = parts.first.trim();
    final caption = parts.length > 1 ? parts.sublist(1).join('|').trim() : '';
    final figure = ElemConceptFigures.lookup(id, caption: caption.isEmpty ? null : caption);
    if (figure == null) {
      throw FormatException('알 수 없는 그림 아이디: $id');
    }
    return figure;
  }

  static ElemCheck? _parseCheck(String body) {
    String prompt = '';
    var choices = <String>[];
    String? answerRaw;
    var explain = '';
    for (final raw in body.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('물음:')) {
        prompt = line.substring(3).trim();
      } else if (line.startsWith('보기:')) {
        choices = line
            .substring(3)
            .split(RegExp(r'\s*\|\s*'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      } else if (line.startsWith('정답:')) {
        answerRaw = line.substring(3).trim();
      } else {
        final spoken = _spokenLine(line);
        if (spoken != null && spoken.kind == ElemLineKind.teacher && explain.isEmpty) {
          explain = spoken.text;
        }
      }
    }
    if (prompt.isEmpty || choices.length < 2 || answerRaw == null) return null;
    var index = int.tryParse(answerRaw);
    index ??= choices.indexOf(answerRaw);
    if (index < 0 || index >= choices.length) {
      throw FormatException('점검 정답이 보기 안에 없습니다: $answerRaw');
    }
    return ElemCheck(choices: choices, answerIndex: index, reveal: explain);
  }

  static String _checkPrompt(String body) {
    for (final raw in body.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('물음:')) return line.substring(3).trim();
    }
    return '';
  }
}

class _BeatDraft {
  _BeatDraft({this.speech = '', this.student = false});

  String speech;
  bool student;
  String boardExpr = '';
  String boardWork = '';
  String boardRule = '';
  String boardFill = '';
  String question = '';
  String? answerRaw;
  int maxTries = 3;
  List<String> choices = const [];
  String hint = '';
  String reveal = '';
  Map<String, String> reactions = {};
  ElemFigure? figure;

  // 풀이 도움 자료(예제 · 참고 칸 · 힌트 그림), 원고 줄은 elem_solve_aid.dart 머리말 참고.
  bool workedFlag = false;
  String workedExpr = '';
  final workedSteps = <ElemWorkedStep>[];
  String refTitle = '';
  List<String> refLines = const [];
  ElemFigure? refFigure;
  ElemFigure? hintFigure;

  ElemSolveAid? _aid() {
    if (workedFlag && workedSteps.length < 2) {
      throw FormatException('"예제: 예" 물음에는 "풀이단계:" 줄이 2개 이상 필요해요. (물음: $question)');
    }
    if (!workedFlag && workedSteps.isNotEmpty) {
      throw FormatException('"풀이단계:" 줄은 "예제: 예" 물음에서만 써요. (물음: $question)');
    }
    final ElemReference? ref = (refLines.isEmpty && refFigure == null)
        ? null
        : ElemReference(title: refTitle.isEmpty ? '참고' : refTitle, lines: refLines, figure: refFigure);
    final worked = workedFlag ? ElemWorkedExample(steps: List.of(workedSteps), expr: workedExpr) : null;
    if (worked == null && ref == null && hintFigure == null) return null;
    return ElemSolveAid(worked: worked, reference: ref, hintFigure: hintFigure);
  }

  ElemStepBeat toBeat() {
    ElemStepPrompt? prompt;
    if (question.isNotEmpty && answerRaw != null) {
      var answer = answerRaw!;
      if (choices.isNotEmpty) {
        final index = int.tryParse(answer);
        if (index != null && index >= 0 && index < choices.length) {
          answer = choices[index];
        }
      }
      prompt = ElemStepPrompt(
        question: question,
        answer: answer,
        choices: choices,
        hint: hint,
        reveal: reveal,
        reactions: Map<String, String>.from(reactions),
        boardFill: boardFill,
        maxTries: maxTries,
        aid: _aid(),
      );
    } else if (workedFlag || workedSteps.isNotEmpty || refLines.isNotEmpty || refFigure != null || hintFigure != null) {
      throw FormatException('풀이 도움 줄(예제 · 풀이단계 · 참고 · 힌트그림)은 "물음:"과 "정답:"이 있는 장면에서만 써요.');
    }
    return ElemStepBeat(
      speech: speech,
      student: student,
      boardExpr: boardExpr,
      boardWork: boardWork,
      boardRule: boardRule,
      figure: figure,
      prompt: prompt,
    );
  }
}

class _TreeChunk {
  const _TreeChunk({
    required this.unitId,
    required this.treeId,
    required this.title,
    required this.body,
    this.docTitle = '',
    this.recap,
    this.recapStartLine = 0,
  });
  final String docTitle;
  final List<String>? recap;
  final int recapStartLine;
  final String unitId;
  final String treeId;
  final String title;
  final String body;
}

class _SpokenBlock {
  const _SpokenBlock({this.lines = const [], this.figures = const []});
  final List<ElemLine> lines;
  final List<ElemFigure> figures;
}
