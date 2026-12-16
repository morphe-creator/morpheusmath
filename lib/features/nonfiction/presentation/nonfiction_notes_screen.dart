import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/star_recharge_entry_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/lesson_chapters.dart';
import 'package:morpheusmath/core/services/lesson_mastery_store.dart';
import 'package:morpheusmath/core/services/lesson_star_policy.dart';
import 'package:morpheusmath/core/widgets/learning_entry_confirm_dialog.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_progress.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/social/presentation/social_topic_notes.dart';

class NonfictionNotesScreen extends ConsumerStatefulWidget {
  const NonfictionNotesScreen({super.key, required this.unitId});

  final String unitId;

  @override
  ConsumerState<NonfictionNotesScreen> createState() =>
      _NonfictionNotesScreenState();
}

class _Page {
  const _Page({
    required this.title,
    required this.leftLabel,
    required this.left,
    required this.rightLabel,
    required this.right,
    this.table,
  });

  final String title;
  final String leftLabel;
  final String left;
  final String rightLabel;
  final String right;
  final NonfictionTable? table;
}

({String terms, String explanations}) nonfictionGlossaryColumns(
  List<NonfictionGlossaryItem> glossary,
) {
  final terms = [
    for (final item in glossary)
      item.who == null || item.who!.isEmpty
          ? item.term
          : '${item.term}  (${item.who})',
  ];
  final explanations = [for (final item in glossary) item.explanation];
  return (terms: terms.join('\n\n'), explanations: explanations.join('\n\n'));
}

class _NonfictionNotesScreenState extends ConsumerState<NonfictionNotesScreen> {
  final _controller = PageController();
  var _index = 0;
  var _fontScale = socialNotesFontScaleDefault;
  var _ready = false;
  var _blocked = false;
  int? _entryCost;
  var _notesRecorded = false;

  NonfictionUnit? get _unit => NonfictionCatalog.byId(widget.unitId);

  @override
  void initState() {
    super.initState();
    final unit = _unit;
    if (unit == null) {
      _ready = true;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_charge());
    });
  }

  Future<void> _charge() async {
    if (!mounted) return;
    final unit = _unit;
    if (unit == null) {
      setState(() => _ready = true);
      return;
    }
    final store = ref.read(lessonMasteryStoreProvider);
    final wallet = ref.read(gamificationRepositoryProvider);
    final plan = NonfictionProgress.entryPlan(store, unit, LessonStage.concept);
    if (plan.cost <= 0) {
      setState(() => _ready = true);
      return;
    }
    final confirmed = await LearningEntryConfirmDialog.show(
      context,
      title: unit.displayTitle,
      blueCost: plan.cost,
    );
    if (!confirmed) {
      if (mounted) await Navigator.of(context).maybePop();
      return;
    }
    if (!mounted) return;
    if (wallet.blueStars < plan.cost) {
      setState(() {
        _ready = true;
        _blocked = true;
      });
      return;
    }
    final ok = await chargeLessonEntry(
      store: store,
      wallet: wallet,
      track: NonfictionProgress.track,
      levelId: unit.id,
      stage: LessonStage.concept,
      category: NonfictionProgress.ledgerCategory,
      labelKo: NonfictionProgress.ledgerLabelKo,
      costOverride: plan.cost,
    );
    if (!mounted) return;
    ref.invalidate(gamificationRepositoryProvider);
    setState(() {
      _ready = true;
      _blocked = !ok;
      if (ok) _entryCost = plan.cost;
    });
  }

  Future<void> _maybeCompleteNotes() async {
    if (!mounted) return;
    final unit = _unit;
    if (unit == null || _notesRecorded) return;
    final pages = _pagesOf(unit);
    if (pages.isEmpty || _index != pages.length - 1) return;
    _notesRecorded = true;
    final store = ref.read(lessonMasteryStoreProvider);
    await NonfictionProgress.recordNotesComplete(store, unit);
    if (!mounted) return;
    ref.invalidate(lessonMasteryStoreProvider);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_Page> _pagesOf(NonfictionUnit unit) {
    final pages = <_Page>[];
    if (unit.start.trim().isNotEmpty) {
      final lineage = unit.lineage;
      pages.add(
        _Page(
          title: '① 시작하기',
          leftLabel: '줄기',
          left: lineage == null
              ? unit.overviewMeta
              : '줄기: ${lineage.stem}\n앞 사람: ${lineage.previous}\n다음 사람: ${lineage.next}',
          rightLabel: '설명',
          right: unit.start,
        ),
      );
    }
    if (unit.oneLine.trim().isNotEmpty) {
      pages.add(
        _Page(
          title: '② 한 줄 핵심',
          leftLabel: '요점',
          left: unit.oneLine,
          rightLabel: '설명',
          right: unit.explain.isNotEmpty ? unit.explain.first : unit.start,
        ),
      );
    }
    for (final section in unit.conceptSections) {
      pages.add(
        _Page(
          title: section.heading,
          leftLabel: section.table == null ? '핵심' : '안내',
          left: section.table == null
              ? '핵심 쟁점과 각 사상의 답을 연결해 보세요.'
              : section.paragraphs.isEmpty
              ? '표의 항목을 서로 비교하며 읽어 보세요.'
              : section.paragraphs.join('\n\n'),
          rightLabel: section.table == null ? '설명' : '비교',
          right: section.table == null ? section.paragraphs.join('\n\n') : '',
          table: section.table,
        ),
      );
    }
    if (unit.explain.length > (unit.oneLine.trim().isEmpty ? 0 : 1) ||
        (unit.oneLine.trim().isEmpty && unit.explain.isNotEmpty)) {
      final body = unit.oneLine.trim().isEmpty
          ? unit.explain
          : unit.explain.skip(1).toList();
      if (body.isNotEmpty) {
        pages.add(
          _Page(
            title: '③ 알기 쉬운 설명',
            leftLabel: '요점',
            left: unit.oneLine.isNotEmpty
                ? unit.oneLine
                : '핵심을 오른쪽에서 차근히 읽어 보세요.',
            rightLabel: '설명',
            right: body.join('\n\n'),
          ),
        );
      }
    }
    if (unit.examples.isNotEmpty) {
      pages.add(
        _Page(
          title: '④ 예시 더 보기',
          leftLabel: '요점',
          left: '구체적인 사례로 다시 보면 핵심이 더 선명해져요.',
          rightLabel: '예시',
          right: [for (final ex in unit.examples) '• $ex'].join('\n'),
        ),
      );
    }
    if (unit.compare != null && !unit.compare!.isEmpty) {
      pages.add(
        _Page(
          title: unit.compare!.heading.isEmpty
              ? '⑤ 앞 사람과 무엇이 다른가'
              : unit.compare!.heading,
          leftLabel: '쉽게 말하면',
          left: unit.compare!.note,
          rightLabel: '비교',
          right: '',
          table: unit.compare,
        ),
      );
    }
    if (unit.flow != null && !unit.flow!.isEmpty) {
      pages.add(
        _Page(
          title: unit.flow!.heading.isEmpty ? '흐름 한눈에 보기' : unit.flow!.heading,
          leftLabel: '한눈에',
          left: unit.flow!.note,
          rightLabel: '흐름',
          right: '',
          table: unit.flow,
        ),
      );
    }
    if (unit.differenceTable != null && !unit.differenceTable!.isEmpty) {
      pages.add(
        _Page(
          title: unit.differenceTable!.heading.isEmpty
              ? '철학자별 차이'
              : unit.differenceTable!.heading,
          leftLabel: '안내',
          left: '누가 무엇을 물었고 어디서 갈라졌는지를 표로 정리했어요.',
          rightLabel: '차이',
          right: '',
          table: unit.differenceTable,
        ),
      );
    }
    if (unit.confusedPairs.isNotEmpty) {
      for (final pair in unit.confusedPairs) {
        pages.add(
          _Page(
            title: pair.title,
            leftLabel: '쉽게 말하면',
            left: pair.table.note,
            rightLabel: '비교',
            right: unit.confusedIntro,
            table: pair.table,
          ),
        );
      }
    }
    if (unit.glossary.isNotEmpty) {
      final glossary = nonfictionGlossaryColumns(unit.glossary);
      pages.add(
        _Page(
          title: '개념어',
          leftLabel: '개념어',
          left: glossary.terms,
          rightLabel: '설명',
          right: glossary.explanations,
        ),
      );
    }
    if (pages.isEmpty) {
      pages.add(
        const _Page(
          title: '개념 정리',
          leftLabel: '안내',
          left: '이 단원의 개념 정리를 준비하고 있어요.',
          rightLabel: '설명',
          right: '',
        ),
      );
    }
    return pages;
  }

  void _go(int index, int length) {
    final next = index.clamp(0, length - 1);
    if (next == _index || !_controller.hasClients) return;
    setState(() => _index = next);
    unawaited(_maybeCompleteNotes());
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    if (unit == null) {
      return Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: Center(
          child: TextButton(
            onPressed: () => context.go(AppRoutes.nonfictionLineage),
            child: const Text('트리를 찾을 수 없어요. 돌아가기'),
          ),
        ),
      );
    }
    if (!_ready || _blocked) {
      return Scaffold(
        backgroundColor: SocialStudyChrome.paper,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    key: const ValueKey('nonfiction-notes-gate'),
                    _blocked
                        ? '하늘 별 ${StarEconomy.blueConceptEntryCost}개가 필요해요.\n만능별로 바꾸거나 충전한 뒤 다시 들어와 주세요.'
                        : '하늘 별을 확인하고 있어요.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w800,
                      height: 1.45,
                    ),
                  ),
                  if (_blocked) ...[
                    const SizedBox(height: 14),
                    StarRechargeEntryButton(
                      kind: StarKind.blue,
                      needed: StarEconomy.blueConceptEntryCost,
                      color: SocialStudyChrome.seal,
                      onResolved: () async {
                        if (!mounted) return;
                        setState(() {
                          _blocked = false;
                          _ready = false;
                        });
                        await _charge();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }
    final pages = _pagesOf(unit);
    final index = _index.clamp(0, pages.length - 1);
    final last = index == pages.length - 1;
    if (last) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_maybeCompleteNotes());
      });
    }
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('nonfiction-notes-back'),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.nonfictionLineage);
                      }
                    },
                    icon: const Icon(Icons.arrow_back),
                    color: SocialStudyChrome.ink,
                  ),
                  Expanded(
                    child: Text(
                      '${unit.title} · 개념 정리',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  SocialFontSizeButtons(
                    scale: _fontScale,
                    onDecrease: _fontScale <= socialNotesFontScaleMin
                        ? null
                        : () => setState(() {
                            _fontScale = (_fontScale - socialNotesFontScaleStep)
                                .clamp(
                                  socialNotesFontScaleMin,
                                  socialNotesFontScaleMax,
                                );
                          }),
                    onIncrease: _fontScale >= socialNotesFontScaleMax
                        ? null
                        : () => setState(() {
                            _fontScale = (_fontScale + socialNotesFontScaleStep)
                                .clamp(
                                  socialNotesFontScaleMin,
                                  socialNotesFontScaleMax,
                                );
                          }),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pages[index].title,
                      key: const ValueKey('nonfiction-notes-topic'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: SocialStudyChrome.ink,
                        fontWeight: FontWeight.w900,
                        fontSize: 16 * _fontScale,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('nonfiction-notes-prev'),
                    onPressed: index > 0
                        ? () => _go(index - 1, pages.length)
                        : null,
                    child: const Text('이전'),
                  ),
                  Text(
                    '${index + 1} / ${pages.length}',
                    style: const TextStyle(
                      color: SocialStudyChrome.inkSoft,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('nonfiction-notes-next'),
                    onPressed: last ? null : () => _go(index + 1, pages.length),
                    child: const Text('다음'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_entryCost != null) ...[
                SocialLessonChargeNotice(cost: _entryCost!),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (next) {
                    if (next == _index) return;
                    setState(() => _index = next);
                    unawaited(_maybeCompleteNotes());
                  },
                  itemBuilder: (context, i) =>
                      _NotesBody(page: pages[i], fontScale: _fontScale),
                ),
              ),
              if (last &&
                  unit.checkQuestions.isNotEmpty &&
                  NonfictionProgress.checkOpen(
                    ref.read(lessonMasteryStoreProvider),
                    unit,
                  )) ...[
                const SizedBox(height: 10),
                FilledButton(
                  key: const ValueKey('nonfiction-notes-to-check'),
                  onPressed: () async {
                    await _maybeCompleteNotes();
                    if (!context.mounted) return;
                    context.push(
                      '${AppRoutes.nonfictionQuiz}/${unit.id}?layer=check',
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: SocialStudyChrome.seal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    '확인 문제',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotesBody extends StatelessWidget {
  const _NotesBody({required this.page, required this.fontScale});

  final _Page page;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final bodyStyle = TextStyle(
      color: SocialStudyChrome.ink,
      height: 1.5,
      fontSize: 15 * fontScale,
    );
    Widget pane(String label, String body, {Widget? extra}) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: SocialStudyChrome.paperCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SocialStudyChrome.line),
        ),
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Text(
              label,
              style: TextStyle(
                color: SocialStudyChrome.seal,
                fontWeight: FontWeight.w900,
                fontSize: 13 * fontScale,
              ),
            ),
            if (body.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(body, style: bodyStyle),
            ],
            if (extra != null) ...[const SizedBox(height: 10), extra],
          ],
        ),
      );
    }

    final table = page.table;
    final tableView = table == null || table.isEmpty
        ? null
        : _NoteTable(table: table, fontScale: fontScale);

    return LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < 640;
        if (narrow) {
          return Column(
            children: [
              Expanded(flex: 2, child: pane(page.leftLabel, page.left)),
              const SizedBox(height: 8),
              Expanded(
                flex: 3,
                child: pane(page.rightLabel, page.right, extra: tableView),
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 2, child: pane(page.leftLabel, page.left)),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: pane(page.rightLabel, page.right, extra: tableView),
            ),
          ],
        );
      },
    );
  }
}

class _NoteTable extends StatelessWidget {
  const _NoteTable({required this.table, required this.fontScale});

  final NonfictionTable table;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: SocialStudyChrome.ink,
      fontSize: 13 * fontScale,
      height: 1.35,
    );
    final head = style.copyWith(fontWeight: FontWeight.w900);
    return Table(
      border: TableBorder.all(color: SocialStudyChrome.line, width: 1),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFEFE4D2)),
          children: [
            for (final cell in table.headers)
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(cell, style: head),
              ),
          ],
        ),
        for (final row in table.rows)
          TableRow(
            children: [
              for (final cell in row)
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(cell, style: style),
                ),
            ],
          ),
      ],
    );
  }
}
