/// 과목 학습소 입구 「모의시험 보기」 (T-231, 2026-12-05).
///
/// 입구 버튼 [WorksheetRangeButton](「학습 자유이용권」 옆) → [openWorksheetRangeExport]
///   → 범위 시트(학년 탭 · 대단원 체크 · 소단원 · 난이도 · 문항 수) → 심화 포함이면 학습 자유이용권 확인
///   → 「Word로 받기」: 기존 설정 시트 → [WorksheetExporter.render] (렌더러는 그대로) → 저장 · [showDocumentSavedDialog]
///   → 「앱에서 시험 보기」: 공용 템플릿 [MockExamScreen] (lib/templates/mock_exam) → 제출 → 결과 화면.
/// 단원 화면의 「학습지」 버튼([openWorksheetExport])은 그대로 둔다.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/content_download/content_download_flow.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/features/learning_pass/learning_pass_catalog.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';
import 'package:morpheusmath/features/social/middle/data/mid_social_courses.dart';
import 'package:morpheusmath/features/worksheet_export/src/model/problem_group.dart';
import 'package:morpheusmath/features/worksheet_export/unified_worksheet_exporter.dart';
import 'package:morpheusmath/features/worksheet_export/worksheet_export_launcher.dart';
import 'package:morpheusmath/templates/mock_exam/mock_exam.dart';

export 'worksheet_export_launcher.dart' show WorksheetAdapterIds;

/// 어댑터의 과목(학년) 묶음 → 범위 시트 탭
List<WorksheetRangeGroup> worksheetRangeGroups(String adapterId) {
  WorksheetContentAdapter? adapter;
  for (final a in WorksheetExportHub.registry.adapters) {
    if (a.id == adapterId) adapter = a;
  }
  if (adapter == null) return const [];
  final courses = adapter.courses;
  final grades = [for (final c in courses) c.gradeLabel];
  final uniqueGrades = grades.toSet().length == grades.length;
  return [
    for (final c in courses)
      WorksheetRangeGroup(uniqueGrades ? c.gradeLabel : c.label, [for (final u in adapter.units) if (u.course.id == c.id) u]),
  ].where((g) => g.units.isNotEmpty).toList();
}

/// 학습지 단원 → (학습 자유이용권 과목, 이용권 단원 id). 이용권이 없는 과목은 null(제한 없음).
(LearningPassSubject, String)? worksheetPassOf(WorksheetUnitSpec u) {
  final cid = u.course.id;
  int? tail(String prefix) => cid.startsWith(prefix) ? int.tryParse(cid.substring(prefix.length)) : null;
  final sci = tail('mid_sci_v2/g');
  if (sci != null) return (LearningPassSubjects.midScienceV2(sci), u.id);
  final es = tail('elem_social/g');
  if (es != null) return (LearningPassSubjects.elemSocial(es), u.id);
  final ms = tail('mid_social_v2/soc');
  if (ms != null) {
    for (final c in MidSocialCourses.all) {
      for (final x in c.units) {
        if (x.code == u.id) return (LearningPassSubjects.midSocial(ms), x.id);
      }
    }
  }
  return null;
}

enum _PassChoice { open, skipHard }

/// 심화(어려움) 이용 자격 확인 규칙. 과목마다 다르다 (사회 · 과학 = 학습 자유이용권, 수학 = 레벨 열림).
class WorksheetPassGate {
  const WorksheetPassGate({required this.lockedUnits, this.openPass, this.lockedHelp = ''});

  /// 고른 범위 중 심화를 쓸 수 없는 단원
  final Future<List<WorksheetUnitSpec>> Function(BuildContext context, WorksheetRangeSelection sel) lockedUnits;

  /// 이용권 창을 여는 동작 (없으면 안내만)
  final Future<void> Function(BuildContext context, WorksheetUnitSpec unit, Color accent)? openPass;

  /// [openPass] 가 없을 때 대신 보여 줄 안내
  final String lockedHelp;
}

/// 학습 자유이용권(과학 · 사회) 규칙
final WorksheetPassGate learningPassGate = WorksheetPassGate(
  lockedUnits: (context, sel) async {
    final locked = <WorksheetUnitSpec>[];
    for (final u in sel.units) {
      final p = worksheetPassOf(u);
      if (p == null) continue;
      final a = await learningPassAccessOf(context, subject: p.$1, unitId: p.$2);
      if (!a.canOpen) locked.add(u);
    }
    return locked;
  },
  openPass: (context, u, accent) async {
    final p = worksheetPassOf(u)!;
    await showLearningPassSheet(context, subject: p.$1, focusUnitId: p.$2, accent: accent);
  },
);

/// 심화(어려움)가 들어가는 선택이면, 이용권 없는 단원을 안내하고 이용권 창으로 잇는다.
/// 돌려주는 선택: 끝까지 이용권이 없는 단원은 심화를 뺀다. 취소하면 null.
Future<WorksheetRangeSelection?> checkRangePassForHard(BuildContext context, WorksheetRangeSelection sel, Color accent, {WorksheetPassGate? gate}) async {
  if (!sel.wantsHard) return sel;
  final g = gate ?? learningPassGate;
  while (true) {
    final locked = await g.lockedUnits(context, sel);
    if (!context.mounted) return null;
    if (locked.isEmpty) return sel;
    final allLocked = locked.length == sel.units.length;
    final hardOnly = sel.mode == WorksheetDifficultyMode.hard;
    final canOpen = g.openPass != null;
    final choice = await showDialog<_PassChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('학습 자유이용권이 필요해요!', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text(
          '심화 문제는 이용권이 있는(열린) 단원에서만 만들 수 있어요.\n\n'
          '이용권이 없는 단원: ${[for (final u in locked) '${u.badge} ${u.title}'].join(', ')}\n\n'
          '${!canOpen && g.lockedHelp.isNotEmpty ? '${g.lockedHelp}\n\n' : ''}'
          '${hardOnly && allLocked ? '이용권을 열거나 난이도를 쉬움 · 보통으로 바꿔 주세요.' : '「심화 빼고 만들기」를 누르면 이 단원들은 쉬움 · 보통 문제만 넣어요.'}',
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('취소')),
          if (!(hardOnly && allLocked))
            TextButton(key: const ValueKey('rangeSkipHard'), onPressed: () => Navigator.of(ctx).pop(_PassChoice.skipHard), child: const Text('심화 빼고 만들기')),
          if (canOpen)
            FilledButton(
              key: const ValueKey('rangeOpenPass'),
              style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white),
              onPressed: () => Navigator.of(ctx).pop(_PassChoice.open),
              child: const Text('학습 자유이용권 보기'),
            ),
        ],
      ),
    );
    if (!context.mounted || choice == null) return null;
    if (choice == _PassChoice.skipHard) return sel.copyWith(noHardUnitIds: {for (final u in locked) u.id});
    await g.openPass!(context, locked.first, accent);
    if (!context.mounted) return null;
    // 다시 확인 (산 단원은 정상으로 넘어간다)
  }
}

/// 문항 자료 → 앱 화면 위젯 (표 · 지문 · 보기 · 그림)
Widget Function() _materialWidget(ProblemMaterial m) => () => switch (m) {
      MaterialTable(:final rows, :final caption) => _MatBox(caption: caption, child: Table(
          border: TableBorder.all(color: const Color(0xFFCBD5E1)),
          defaultColumnWidth: const IntrinsicColumnWidth(),
          children: [
            for (var r = 0; r < rows.length; r++)
              TableRow(children: [
                for (final c in rows[r])
                  Padding(padding: const EdgeInsets.all(6), child: Text(InlineMarkup.plain(c), style: TextStyle(fontWeight: r == 0 ? FontWeight.w800 : FontWeight.w500))),
              ]),
          ],
        )),
      MaterialPassage(:final entries, :final title) => _MatBox(caption: title, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (l, t) in entries) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(l.isEmpty ? InlineMarkup.plain(t) : '$l  ${InlineMarkup.plain(t)}', style: const TextStyle(height: 1.45))),
        ])),
      final MaterialBogi bogi => _MatBox(caption: '<${bogi.title}>', child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < bogi.items.length; i++) Text('${bogi.labelAt(i, fallback: 'ㄱㄴㄷㄹㅁㅂ')}. ${InlineMarkup.plain(bogi.items[i])}', style: const TextStyle(height: 1.45)),
        ])),
      MaterialFigure(:final build, :final aspect) => AspectRatio(aspectRatio: aspect, child: build()),
      MaterialImage(:final png) => Image.memory(png),
    };

class _MatBox extends StatelessWidget {
  const _MatBox({required this.child, this.caption});
  final Widget child;
  final String? caption;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFCBD5E1))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (caption != null && caption!.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(caption!, style: const TextStyle(fontWeight: FontWeight.w800))),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: child),
        ]),
      );
}

/// 범위에서 뽑은 문항 → 공용 모의시험 문항
List<MockExamItem> worksheetRangeExamItems(WorksheetRange range, int total, {int seed = 0}) {
  final pairs = range.pickWithUnits(range.initialCounts(total), seed: seed);
  final probs = [for (final (p, _) in pairs) p];
  return [
    for (var i = 0; i < pairs.length; i++)
      MockExamItem(
        stem: InlineMarkup.plain(probs[i].stem),
        reviewSubject: worksheetPassOf(pairs[i].$2)?.$1.id,
        reviewId: '${pairs[i].$2.id}|${probs[i].dedupeKey}',
        choices: [for (final c in probs[i].choices) InlineMarkup.plain(c)],
        answerIndex: probs[i].answerIndex,
        answerText: probs[i].answerText == null ? null : InlineMarkup.plain(probs[i].answerText!),
        explanation: [for (final e in probs[i].explanation) InlineMarkup.plain(e), if (probs[i].trap != null) '함정: ${InlineMarkup.plain(probs[i].trap!)}'],
        area: '${pairs[i].$2.badge} ${pairs[i].$2.title}',
        subArea: probs[i].topic,
        groupBanner: ProblemGroup.bannerFor(probs, i),
        materials: [for (final m in ProblemGroup.materialsFor(probs, i, repeatShared: true)) _materialWidget(m)],
      ),
  ];
}

/// 입구 「모의시험 보기」 전체 흐름. 취소 · 실패는 안내만 하고 조용히 끝난다.
///
/// [worksheet] = 「학습지 만들기」: 같은 범위 시트(대단원 · 소단원)에서 고른 뒤 개념(1단) + 문제(2단) 학습지로 시작한다.
Future<void> openWorksheetRangeExport(BuildContext context, WidgetRef ref, {required String adapterId, String? initialCourseId, Color accent = const Color(0xFF2563EB), bool worksheet = false, List<WorksheetRangeGroup>? groupsOverride, WorksheetPassGate? passGate, bool? centered, WorksheetRangeOutput output = WorksheetRangeOutput.both, String? wrongNoteSubject}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  void snack(String m) => messenger?.showSnackBar(SnackBar(content: Text(m)));

  final groups = groupsOverride ?? worksheetRangeGroups(adapterId);
  if (groups.isEmpty) {
    snack(worksheet ? '이 학습소는 아직 학습지를 만들 수 없어요.' : '이 학습소는 아직 모의시험을 만들 수 없어요.');
    return;
  }
  var initial = 0;
  for (var i = 0; i < groups.length; i++) {
    if (groups[i].units.first.course.id == initialCourseId) initial = i;
  }
  final choice = await showWorksheetRangeSheet(
    context,
    groups: groups,
    initialGroup: initial,
    accent: accent,
    title: worksheet ? '학습지 만들기' : '모의시험 보기',
    centered: centered ?? (adapterId == WorksheetAdapterIds.midSciV2 ||
        adapterId == WorksheetAdapterIds.midSocialV2),
    output: output,
  );
  if (choice == null || !context.mounted) return;
  final sel = await checkRangePassForHard(context, choice.selection, accent, gate: passGate);
  if (sel == null || !context.mounted) return;

  final range = WorksheetRange.build(sel);
  final unit = range.spec;
  if (range.capacity.maxTotal == 0 && (choice.inApp || unit.summary.isEmpty)) {
    snack('고른 범위 · 난이도에 맞는 문제가 없어요. 난이도를 바꿔 보세요.');
    return;
  }
  if (choice.inApp) {
    final items = worksheetRangeExamItems(range, choice.total, seed: DateTime.now().millisecondsSinceEpoch % 100000);
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => MockExamScreen(spec: MockExamSpec(title: '모의시험 · ${unit.title}', subtitle: unit.subtitle, accent: accent, items: items, wrongNoteSubject: wrongNoteSubject)),
    ));
    return;
  }
  bool teacher;
  try {
    teacher = contentDownloadIsTeacher(ref);
  } catch (_) {
    teacher = false;
  }
  final formats = worksheetFormatsFor(teacher: teacher);
  final cap = range.capacity;
  final req = await showWorksheetExportOptionsSheet(
    context,
    unit,
    allowedFormats: formats,
    initial: WorksheetRequest(
      unit: unit,
      docType: worksheet ? WorksheetDocType.explanation : WorksheetDocType.summary,
      composition: cap.maxTotal == 0
          ? WorksheetComposition.conceptOnly
          : (worksheet ? WorksheetComposition.conceptAndProblems : WorksheetComposition.problemsOnly),
      format: formats.first,
      counts: range.initialCounts(choice.total),
      seed: DateTime.now().millisecondsSinceEpoch % 100000,
    ),
  );
  if (req == null || !context.mounted) return;

  final nav = Navigator.of(context, rootNavigator: true);
  var busyOpen = true;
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
              Text(worksheet ? '학습지를 만들고 있어요…' : '시험지를 만들고 있어요…', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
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
    final problems = req.composition.hasProblems ? range.pick(req.counts, seed: req.seed) : const <WorksheetProblem>[];
    final fonts = req.format == WorksheetFormat.pdf ? await WorksheetExportHub.fonts() : null;
    final banner = await WorksheetExportHub.closingBanner();
    final bytes = await WorksheetExporter.render(req, fonts: fonts, problems: problems, rasterizer: OffscreenFigureRasterizer(), closingBanner: banner);
    final dir = await MathWorksheetExporter.preferredSaveDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}${Platform.pathSeparator}${req.fileName}');
    await file.writeAsBytes(bytes, flush: true);
    closeBusy();
    if (!context.mounted) return;
    await showDocumentSavedDialog(
      context: context,
      filePath: file.path,
      shareText: '모페스쿨 ${worksheet ? '학습지' : '시험지'} · ${unit.badge} ${unit.title}',
      shareSubject: worksheet ? '모페스쿨 학습지' : '모페스쿨 시험지',
      bullets: [
        '${worksheet ? '학습 범위' : '시험 범위'} ${sel.units.length}개 단원 · 난이도 ${sel.mode.label}',
        '${req.docType.label} · ${req.composition.label}${req.composition.hasProblems ? ' · ${problems.length}문항' : ''}',
        if (sel.noHardUnitIds.isNotEmpty) '이용권 없는 ${sel.noHardUnitIds.length}개 단원은 심화 제외',
        '${req.format.label} 파일',
      ],
    );
  } catch (e) {
    closeBusy();
    snack('${worksheet ? '학습지' : '시험지'} 만들기 실패: $e');
  }
}

/// 학습소 입구 「모의시험 보기」 버튼 (흰 바탕 + 진한 글씨, 테두리 테마색)
class WorksheetRangeButton extends ConsumerWidget {
  const WorksheetRangeButton({super.key, required this.adapterId, this.initialCourseId, this.accent = const Color(0xFF2563EB), this.compact = false, this.worksheet = false, this.onOpen});

  final String adapterId;
  final String? initialCourseId;
  final Color accent;
  final bool compact;

  /// true = 「학습지 만들기」(소단원 선택 → 개념 1단 · 문제 2단 학습지), false = 「모의시험 보기」
  final bool worksheet;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: worksheet ? '학습지 만들기' : '모의시험 보기',
      child: Material(
        key: ValueKey(worksheet ? 'worksheetMake-$adapterId' : 'worksheetRange-$adapterId'),
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999), side: BorderSide(color: accent, width: 1.6)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onOpen ?? () => openWorksheetRangeExport(context, ref, adapterId: adapterId, initialCourseId: initialCourseId, accent: accent, worksheet: worksheet),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: compact ? 6 : 9),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(worksheet ? Icons.description_rounded : Icons.assignment_rounded, size: compact ? 18 : 20, color: accent),
              const SizedBox(width: 4),
              Text(worksheet ? '학습지 만들기' : '모의시험 보기', style: const TextStyle(color: Color(0xFF1A2332), fontWeight: FontWeight.w800, fontSize: 14)),
            ]),
          ),
        ),
      ),
    );
  }
}
