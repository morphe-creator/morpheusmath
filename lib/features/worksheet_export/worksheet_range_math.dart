/// 수학 학습소 「모의시험 보기」 (T-231, 2026-12-05).
///
/// 입구: 진도별 보기 왼쪽 버튼 열(점수확인 · 오답노트 아래). 범위 = 학년 탭(초1~고) → 대단원(교과서 중단원 줄)
/// → 소단원(레벨 Lv1~). 난이도 = 레벨 위치로 매핑 (쉬움 · 보통 · 어려움, 심화 칸 = 어려움).
/// 문항은 [MathProblemGenerator] 가 만든 [MathProblem] 을 공용 모델([WorksheetProblem])로 감싸 범위 생성기에 붙인다.
/// - Word: 기존 [MathWorksheetExporter] 로 저장 (수식은 그 문서 표기 그대로 · O/X 단독 문항은 「옳은 것 / 옳지 않은 것」 5지선다로 묶는다).
/// - 앱: 공용 [MockExamScreen] (수식은 [BoxAwareMathText] 로 분수 · 위첨자 · 근호 막대 표시).
/// 레벨별 단원 팝업의 「문서로 저장」은 그대로다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/content_progression.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/math_training/data/math_problem_generator.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/training_score_repository.dart';
import 'package:morpheusmath/features/math_training/domain/curriculum_progress_tree.dart';
import 'package:morpheusmath/features/math_training/domain/grading_calculator.dart';
import 'package:morpheusmath/features/math_training/domain/math_level_progression.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_export_policy.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:morpheusmath/features/math_training/services/worksheet_figure_renderer.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_range_launcher.dart';
import 'package:morpheusmath/templates/mock_exam/mock_exam.dart';

/// 만든 공용 문항 → 원래 [MathProblem] (Word 로 낼 때 수식 표기를 그대로 쓰려고)
final Expando<MathProblem> _mathOrigin = Expando<MathProblem>('mathOrigin');
final _examOrigins = Expando<(String, MathProblem)>('examOrigin');

class _Lane {
  _Lane(this.tab, this.index, this.lane, this.exportable, this.diff, this.topicOf);
  final CurriculumProgressTab tab;
  final int index;
  final SkillTreeLane lane;

  /// 모의시험에 쓸 수 있는 레벨 (구현됨 · 인쇄 가능)
  final List<SkillLevelDefinition> exportable;
  final Map<String, WorksheetDifficulty> diff;
  final Map<String, String> topicOf;
}

/// 레벨 난이도 매핑: 기본 칸은 줄 안 순서로 3등분(1칸이면 보통), 심화 칸 · 실전 · 모의평가 칸 = 어려움.
Map<String, WorksheetDifficulty> mathLevelDifficulty(List<SkillLevelDefinition> levels) {
  final basic = [for (final l in levels) if (!l.isAdvanced && l.kind == SkillLevelKind.normal) l];
  final out = <String, WorksheetDifficulty>{};
  for (var i = 0; i < basic.length; i++) {
    final k = basic.length == 1 ? 1 : (i * 3) ~/ basic.length;
    out[basic[i].id] = WorksheetDifficulty.values[k.clamp(0, 2)];
  }
  for (final l in levels) {
    out.putIfAbsent(l.id, () => WorksheetDifficulty.hard);
  }
  return out;
}

class MathRangeCatalog {
  MathRangeCatalog._();

  static final Map<String, _Lane> _lanes = {};
  static List<WorksheetRangeGroup>? _groups;

  static List<WorksheetRangeGroup> groups() => _groups ??= _build();

  static List<WorksheetRangeGroup> _build() {
    final out = <WorksheetRangeGroup>[];
    for (final tab in CurriculumProgressTab.values) {
      final course = WorksheetCourse(id: 'math/${tab.name}', label: tab.labelKo, gradeLabel: tab.labelKo, themeColor: 0xFF2563EB);
      final units = <WorksheetUnitSpec>[];
      final lanes = CurriculumProgressTree.lanesFor(tab);
      for (var li = 0; li < lanes.length; li++) {
        final lane = lanes[li];
        final all = lane.levels;
        final labels = progressLaneLevelLabels(all);
        final diff = mathLevelDifficulty(all);
        final ok = [for (final l in all) if (l.implemented && supportsWordWorksheetExport(l)) l];
        if (ok.isEmpty) continue;
        final used = <String>{};
        final topicOf = <String, String>{};
        for (final l in ok) {
          var t = '${labels[l.id] ?? 'Lv'} ${l.titleKo}';
          if (!used.add(t)) t = '$t (${l.id})';
          used.add(t);
          topicOf[l.id] = t;
        }
        final id = 'math:${tab.name}:$li';
        _lanes[id] = _Lane(tab, li, lane, ok, diff, topicOf);
        units.add(WorksheetUnitSpec(
          id: id,
          badge: tab.labelKo,
          title: lane.title,
          course: course,
          summary: const [],
          explanation: const [],
          topics: [for (final l in ok) topicOf[l.id]!],
          sources: [
            for (final l in ok)
              GeneratedProblemSource(
                kind: WorksheetProblemKind.practice,
                label: topicOf[l.id]!,
                variantCount: _poolSize,
                topic: topicOf[l.id],
                difficulty: diff[l.id],
                build: _LevelPool(l, topicOf[l.id]!, diff[l.id]!).at,
              ),
          ],
        ));
      }
      if (units.isNotEmpty) out.add(WorksheetRangeGroup(tab.labelKo, units));
    }
    return out;
  }

  static const _poolSize = 20;

  /// 단원(줄)의 레벨 전체 (잠금 판정용)
  static List<SkillLevelDefinition> allLevelsOf(String unitId) => _lanes[unitId]?.lane.levels ?? const [];
  static List<SkillLevelDefinition> levelsOf(String unitId) => _lanes[unitId]?.exportable ?? const [];
  static Map<String, WorksheetDifficulty> difficultyOf(String unitId) => _lanes[unitId]?.diff ?? const {};
  static Map<String, String> topicsOf(String unitId) => _lanes[unitId]?.topicOf ?? const {};
}

/// 레벨 하나의 문항 묶음. 처음 쓸 때 한 번 만들어 둔다.
class _LevelPool {
  _LevelPool(this.level, this.topic, this.diff);
  final SkillLevelDefinition level;
  final String topic;
  final WorksheetDifficulty diff;
  List<WorksheetProblem>? _items;

  List<WorksheetProblem> _make() {
    List<MathProblem> raw;
    try {
      raw = MathProblemGenerator().generate(level.id, MathRangeCatalog._poolSize);
    } catch (_) {
      raw = const [];
    }
    final seen = <String>{};
    final out = <WorksheetProblem>[];
    for (final p in raw) {
      if (p.functionExtras != null || p.animalCounter != null || p.fractionShading != null || p.popupFigureRef != null) continue;
      if (!seen.add(p.question)) continue;
      final w = mathProblemToWorksheet(p, levelId: level.id, topic: topic, difficulty: diff, label: topic);
      if (w != null) out.add(w);
    }
    return out;
  }

  WorksheetProblem at(int idx, int seed) {
    final items = _items ??= _make();
    if (items.isEmpty) {
      return WorksheetProblem(kind: WorksheetProblemKind.practice, stem: '(이 레벨은 문제를 만들지 못했어요)', dedupeKey: 'math-empty:${level.id}', topic: topic, difficulty: diff);
    }
    return items[idx % items.length];
  }
}

final _mcLine = RegExp(r'^\s*([1-9])\.\s+(\S.*)$');

String _plainAnswer(MathProblem p) {
  var a = p.answer.trim();
  if (a.startsWith('syn:')) a = a.substring(4).replaceAll(',', ', ');
  return a;
}

/// [MathProblem] → 공용 문항. 객관식은 보기 · 정답 번호를 뽑고, O/X 는 보기 [O, X], 나머지는 주관식.
/// 해석이 안 되는 객관식은 null (시험에서 뺀다).
WorksheetProblem? mathProblemToWorksheet(MathProblem p, {required String levelId, required String topic, required WorksheetDifficulty difficulty, String label = ''}) {
  final key = 'math:$levelId:${p.question}';
  WorksheetProblem make({required String stem, List<String> choices = const [], int? answerIndex, String? answerText}) {
    final w = WorksheetProblem(
      kind: WorksheetProblemKind.practice,
      stem: stem,
      choices: choices,
      answerIndex: answerIndex,
      answerText: answerText,
      explanation: [if (p.explanation.trim().isNotEmpty) p.explanation.trim()],
      sourceLabel: label,
      dedupeKey: key,
      topic: topic,
      difficulty: difficulty,
    );
    _mathOrigin[w] = p;
    return w;
  }

  if (p.isOxQuiz) {
    final a = p.answer.trim().toUpperCase();
    if (a != 'O' && a != 'X') return null;
    return make(stem: p.question, choices: const ['O', 'X'], answerIndex: a == 'O' ? 0 : 1);
  }
  final lines = p.question.split('\n');
  final firstChoice = lines.indexWhere((l) => _mcLine.hasMatch(l) && _mcLine.firstMatch(l)!.group(1) == '1');
  if (firstChoice >= 0) {
    final choices = <String>[];
    for (var i = firstChoice; i < lines.length; i++) {
      final m = _mcLine.firstMatch(lines[i]);
      if (m == null || m.group(1) != '${choices.length + 1}') break;
      choices.add(m.group(2)!.trim());
    }
    if (choices.length >= 2) {
      final ans = _plainAnswer(p);
      var idx = RegExp(r'^[1-9]$').hasMatch(ans) ? int.parse(ans) - 1 : choices.indexOf(ans);
      if (idx < 0 || idx >= choices.length) return null;
      return make(stem: lines.take(firstChoice).join('\n').trim(), choices: choices, answerIndex: idx);
    }
  }
  return make(stem: p.question, answerText: _plainAnswer(p));
}

// ───────────────────────── O/X → 5지선다 묶음 (Word) ─────────────────────────

String? _statementOf(String q) {
  final t = q.replaceAll(RegExp(r'\s*\(O/?X\)\s*'), ' ').trim();
  for (final (suffix, repl) in const [('인가요?', '이다.'), ('인가?', '이다.'), ('일까요?', '이다.'), ('맞나요?', '맞다.'), ('맞을까요?', '맞다.'), ('인지 판단하시오.', '이다.')]) {
    if (t.endsWith(suffix)) return t.substring(0, t.length - suffix.length) + repl;
  }
  return null;
}

String _oxPlain(String q) => q.replaceAll(RegExp(r'\s*\(O/?X\)\s*'), ' ').trim();

/// O/X 문항을 5개씩 「옳은 것은? / 옳지 않은 것은?」 5지선다로 묶는다. (옳은 것 = 1 O + 4 X, 옳지 않은 것 = 1 X + 4 O)
/// 짝이 안 맞아 못 묶은 O/X 는 Word 에 넣지 않는다.
List<MathProblem> bundleOxForWord(List<WorksheetProblem> oxs, {int seed = 0}) {
  final os = <WorksheetProblem>[], xs = <WorksheetProblem>[];
  for (final w in oxs) {
    final p = _mathOrigin[w];
    if (p == null) continue;
    (p.answer.trim().toUpperCase() == 'O' ? os : xs).add(w);
  }
  final rng = math.Random(seed);
  final out = <MathProblem>[];
  var toggle = false;
  while (true) {
    final canA = os.isNotEmpty && xs.length >= 4;
    final canB = xs.isNotEmpty && os.length >= 4;
    if (!canA && !canB) break;
    final useB = canB && (!canA || toggle);
    toggle = !toggle;
    final odd = useB ? xs.removeAt(0) : os.removeAt(0); // 정답 문항
    final rest = useB ? [for (var i = 0; i < 4; i++) os.removeAt(0)] : [for (var i = 0; i < 4; i++) xs.removeAt(0)];
    final group = [odd, ...rest]..shuffle(rng);
    final statements = [for (final w in group) _statementOf(_mathOrigin[w]!.question)];
    final all = statements.every((s) => s != null);
    final stem = all
        ? (useB ? '다음 중 옳지 않은 것은?' : '다음 중 옳은 것은?')
        : (useB ? '다음 물음 중 답이 ‘X’(아니다)인 것은?' : '다음 물음 중 답이 ‘O’(그렇다)인 것은?');
    final lines = [for (var i = 0; i < group.length; i++) '${i + 1}. ${all ? statements[i] : _oxPlain(_mathOrigin[group[i]]!.question)}'];
    final ans = group.indexOf(odd) + 1;
    final expl = [
      for (var i = 0; i < group.length; i++)
        '${i + 1}번 ${_mathOrigin[group[i]]!.answer.trim().toUpperCase() == 'O' ? '옳음' : '옳지 않음'}: ${_mathOrigin[group[i]]!.explanation.trim()}',
    ];
    out.add(MathProblem(question: '$stem\n${lines.join('\n')}', answer: '$ans', explanation: expl.join('\n')));
  }
  return out;
}

/// 뽑힌 문항(넉넉히 뽑은 것)에서 Word 문항 [total] 개를 만든다. O/X 5개 = 1문항으로 세어 모자라지 않게 채운다.
List<MathProblem> mathWordProblems(List<WorksheetProblem> picked, int total, {int seed = 0}) {
  final normal = <MathProblem>[];
  final ox = <WorksheetProblem>[];
  var slots = 0.0;
  for (final w in picked) {
    if (slots >= total) break;
    final p = _mathOrigin[w];
    if (p == null || w.dedupeKey.startsWith('math-empty:')) continue;
    if (w.choices.length == 2 && p.isOxQuiz) {
      ox.add(w);
      slots += .2;
    } else {
      normal.add(p);
      slots += 1;
    }
  }
  final out = [...normal, ...bundleOxForWord(ox, seed: seed)];
  return out.length > total ? out.sublist(0, total) : out;
}

/// 뽑힌 문항 → 앱 시험 문항 (도형 그림이 필요한 문항은 앱 시험에서 뺀다)
List<MockExamItem> mathExamItems(List<(WorksheetProblem, WorksheetUnitSpec)> picked, int total) {
  final out = <MockExamItem>[];
  for (final (w, u) in picked) {
    if (out.length >= total) break;
    final p = _mathOrigin[w];
    if (p == null || w.dedupeKey.startsWith('math-empty:') || p.geometryExtras != null) continue;
    final prefix = p.answerPrefix?.trim() ?? '';
    final ans = w.answerText ?? '';
    final examItem = MockExamItem(
      stem: w.stem,
      choices: w.choices,
      answerIndex: w.answerIndex,
      answerText: w.isChoice ? null : ans,
      altAnswers: w.isChoice || prefix.isEmpty ? const [] : [ans.startsWith(prefix) ? ans.substring(prefix.length) : '$prefix$ans'],
      explanation: w.explanation,
      area: '${u.badge} ${u.title}',
      subArea: w.topic,
      math: true,
    );
    final end = w.dedupeKey.indexOf(':', 5);
    if (w.dedupeKey.startsWith('math:') && end > 5) {
      _examOrigins[examItem] = (w.dedupeKey.substring(5, end), p);
    }
    out.add(examItem);
  }
  return out;
}

// ───────────────────────── 흐름 ─────────────────────────

/// 심화(어려움) 이용 자격: 그 단원의 어려움 레벨이 모두 열려 있어야 한다 (순서대로 클리어 · 만능별로 바로 열기 · 전체 열기).
WorksheetPassGate _mathGate(WidgetRef ref) => WorksheetPassGate(
      lockedHelp: '수학 학습소 지도에서 앞 레벨을 클리어하거나, 레벨을 눌러 만능별로 바로 열면 심화 문제를 쓸 수 있어요.',
      lockedUnits: (context, sel) async {
        final prefs = ref.read(sharedPreferencesProvider);
        final unlockAll = ContentProgression.unlockAll(prefs);
        final direct = ContentProgression.directUnlockIds(prefs);
        final locked = <WorksheetUnitSpec>[];
        for (final u in sel.units) {
          final all = MathRangeCatalog.allLevelsOf(u.id);
          final diff = MathRangeCatalog.difficultyOf(u.id);
          final topicOf = MathRangeCatalog.topicsOf(u.id);
          final scores = ref.read(trainingScoreRepositoryProvider).scoresForLevels([for (final l in all) l.id]);
          bool cleared(String id) => scores[id] != null;
          var lockedHere = false;
          for (var i = 0; i < all.length && !lockedHere; i++) {
            final l = all[i];
            if (diff[l.id] != WorksheetDifficulty.hard || !topicOf.containsKey(l.id)) continue;
            if (!sel.topicOn(u, topicOf[l.id])) continue;
            final open = unlockAll || direct.contains(l.id) || isMathLevelUnlocked(levels: all, index: i, unlockAll: false, isCleared: cleared);
            if (!open) lockedHere = true;
          }
          if (lockedHere) locked.add(u);
        }
        return locked;
      },
    );

String _safeName(String s) => s.replaceAll(RegExp(r'[\\/:*?"<>|·\s()]+'), '_').replaceAll(RegExp('_+'), '_');

/// 수학 학습소 입구 「모의시험 보기」 전체 흐름.
///
/// [worksheet] = 「학습지 만들기」(2026-12-14): 같은 범위 시트에서 대단원 · 소단원(레벨)을 고른다.
/// 소단원을 하나만 고르면 그 레벨의 개념정리 쪽을 앞에 넣고, Word 는 수식 조판이 검증된 수학 전용 출력기로 낸다.
Future<void> openMathRangeExam(BuildContext context, WidgetRef ref, {CurriculumProgressTab? initialTab, Color accent = const Color(0xFF2563EB), bool worksheet = false}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  void snack(String m) => messenger?.showSnackBar(SnackBar(content: Text(m)));

  final groups = MathRangeCatalog.groups();
  var initial = 0;
  for (var i = 0; i < groups.length; i++) {
    if (initialTab != null && groups[i].label == initialTab.labelKo) initial = i;
  }
  final choice = await showWorksheetRangeSheet(context, groups: groups, initialGroup: initial, accent: accent, title: worksheet ? '학습지 만들기' : '모의시험 보기');
  if (choice == null || !context.mounted) return;
  final sel = await checkRangePassForHard(context, choice.selection, accent, gate: _mathGate(ref));
  if (sel == null || !context.mounted) return;

  final range = WorksheetRange.build(sel);
  final unit = range.spec;
  final cap = range.capacity;
  if (cap.maxTotal == 0) {
    snack('고른 범위 · 난이도에 맞는 문제가 없어요. 난이도를 바꿔 보세요.');
    return;
  }
  final seed = DateTime.now().millisecondsSinceEpoch % 100000;
  // O/X 묶음 · 도형 문항 제외로 줄어드는 만큼 넉넉히 뽑는다.
  final want = math.min(cap.maxTotal, choice.total * 2);
  final picked = range.pickWithUnits(range.initialCounts(want), seed: seed);

  if (choice.inApp) {
    final items = mathExamItems(picked, choice.total);
    if (items.isEmpty) {
      snack('앱 시험으로 낼 수 있는 문제가 없어요. 범위를 바꾸거나 Word로 받아 보세요.');
      return;
    }
    final wrongRepo = ref.read(mathWrongRepositoryProvider);
    final wrongRefresh = ref.read(mathWrongRefreshProvider.notifier);
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MockExamScreen(spec: MockExamSpec(title: '수학 모의시험 · ${unit.title}', subtitle: unit.subtitle, accent: accent, items: items,
        onWrongAnswer: (item) async {
          if (_examOrigins[item] case (final levelId, final original)) {
            await wrongRepo.addWrong(levelId: levelId, problem: original);
            if (context.mounted) wrongRefresh.refresh();
          }
        },
      )),
    ));
    return;
  }

  final problems = mathWordProblems([for (final (w, _) in picked) w], choice.total, seed: seed);
  if (problems.isEmpty) {
    snack('Word로 낼 수 있는 문제가 없어요. 범위를 바꿔 보세요.');
    return;
  }
  final first = MathRangeCatalog.levelsOf(sel.units.first.id).first;
  // 학습지: 고른 소단원(레벨)이 하나면 그 레벨의 개념정리를 함께 넣는다.
  final picks = <SkillLevelDefinition>[
    for (final u in sel.units)
      for (final l in MathRangeCatalog.levelsOf(u.id))
        if (sel.topicOn(u, MathRangeCatalog.topicsOf(u.id)[l.id])) l,
  ];
  final conceptLevel = worksheet && picks.length == 1 ? picks.single : null;
  final title = sel.units.length == 1 ? '${sel.units.first.badge} ${sel.units.first.title}' : '${sel.units.first.badge} ${sel.units.first.title} 외 ${sel.units.length - 1}개 단원';
  final level = SkillLevelDefinition(
    id: 'RANGE-EXAM',
    tab: first.tab,
    category: first.category,
    levelNumber: 0,
    titleKo: '${worksheet ? '학습지' : '모의시험'} · $title (${sel.mode.label})',
    titleEn: 'Mock exam',
    gradeBand: first.gradeBand,
    sGradeSeconds: first.sGradeSeconds,
  );

  final nav = Navigator.of(context, rootNavigator: true);
  var busyOpen = true;
  final status = ValueNotifier<String>('문제를 정리하고 있어요…');
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => PopScope(
      canPop: false,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.6)),
              const SizedBox(width: 16),
              ValueListenableBuilder<String>(valueListenable: status, builder: (_, v, _) => Text(v, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            ]),
          ),
        ),
      ),
    ),
  ).whenComplete(() => busyOpen = false);
  void closeBusy() {
    if (busyOpen && nav.mounted) {
      busyOpen = false;
      nav.pop();
    }
  }

  try {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final needFigs = problems.where((p) => p.geometryExtras != null).length;
    if (needFigs > 0) status.value = '도형 캡처 0/$needFigs…';
    if (!context.mounted) return closeBusy();
    final figures = await WorksheetFigureRenderer.renderAll(context, problems, onProgress: (d, t) => status.value = '도형 캡처 $d/$t…');
    status.value = 'Word 파일 저장 중…';
    final file = await MathWorksheetExporter.export(
      level: conceptLevel ?? level,
      problems: problems,
      fileName: '모페스쿨_수학_${worksheet ? '학습지' : '모의시험'}_${_safeName(title)}_${_safeName(sel.mode.label)}_${problems.length}문항.docx',
      includeAnswerKey: true,
      includeConcept: conceptLevel != null,
      saveToDevice: true,
      figureImages: figures,
    );
    closeBusy();
    if (!context.mounted) return;
    await showDocumentSavedDialog(
      context: context,
      filePath: file.path,
      shareText: '모페스쿨 수학 ${worksheet ? '학습지' : '모의시험'} · $title',
      shareSubject: worksheet ? '모페스쿨 수학 학습지' : '모페스쿨 수학 모의시험',
      bullets: [
        if (worksheet) conceptLevel != null ? '개념정리 + 문제 학습지' : '소단원을 하나만 고르면 개념정리도 함께 들어가요',
        '시험 범위 ${sel.units.length}개 단원 · 난이도 ${sel.mode.label}',
        '${problems.length}문항 · 정답·해설은 문제 다음 페이지',
        'O/X는 「옳은 것 / 옳지 않은 것」 5지선다로 묶었어요',
        if (sel.noHardUnitIds.isNotEmpty) '열리지 않은 ${sel.noHardUnitIds.length}개 단원은 심화 제외',
      ],
    );
  } catch (e) {
    closeBusy();
    snack('${worksheet ? '학습지' : '모의시험'} 만들기 실패: $e');
  }
}
