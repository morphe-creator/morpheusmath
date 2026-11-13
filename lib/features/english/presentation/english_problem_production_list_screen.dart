import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/data/english_passage_repository.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/data/english_exam_wrong_repository.dart';
import 'package:morpheusmath/features/english/data/english_wrong_repository.dart';
import 'package:morpheusmath/features/english/domain/practical_exam_builder.dart';
import 'package:morpheusmath/features/english/presentation/english_ai_question_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_passage_production_screen.dart';
import 'package:morpheusmath/features/english/presentation/widgets/passage_edit_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_studio_help_texts.dart';
import 'package:morpheusmath/features/english/presentation/widgets/passage_production_launch_dialog.dart';
import 'package:morpheusmath/features/english/presentation/widgets/practical_exam_count_dialog.dart';
import 'package:morpheusmath/features/english/services/english_problem_set_exporter.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

/// 문제 생산소
/// 저장된 지문들을 "윈도우 아이콘" 스타일로 나열
/// 선택 시 "지문생산으로 넘어가시겠습니까?" 확인 후 생산 화면으로 이동
class EnglishProblemProductionListScreen extends ConsumerStatefulWidget {
  const EnglishProblemProductionListScreen({super.key});

  @override
  ConsumerState<EnglishProblemProductionListScreen> createState() =>
      _EnglishProblemProductionListScreenState();
}

class _EnglishProblemProductionListScreenState
    extends ConsumerState<EnglishProblemProductionListScreen> {
  List<EnglishPassage> _passages = [];
  final Set<String> _selectedIds = {}; // multi-select for "시험지 제작" (Word)
  bool _multiSelectMode = false;
  bool _examSelectMode = false;
  final Set<String> _examSelectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadPassages();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 다른 화면(데이터 생산소 등)에서 돌아왔을 때 최신 목록을 반영
    _loadPassages();
  }

  Future<void> _loadPassages() async {
    final repo = ref.read(englishPassageRepositoryProvider);
    final list = repo.loadSaved();
    if (mounted) {
      setState(() {
        _passages = list;
        // clear stale selections on refresh
        _selectedIds.removeWhere((id) => !_passages.any((p) => p.id == id));
        _examSelectedIds.removeWhere((id) => !_passages.any((p) => p.id == id));
        if (_selectedIds.isEmpty) _multiSelectMode = false;
        if (_examSelectedIds.isEmpty) _examSelectMode = false;
      });
    }
  }

  void _toggleSelect(EnglishPassage p) {
    setState(() {
      if (_selectedIds.contains(p.id)) {
        _selectedIds.remove(p.id);
      } else {
        _selectedIds.add(p.id);
      }
      if (_selectedIds.isNotEmpty) _multiSelectMode = true;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _multiSelectMode = false;
    });
  }

  void _toggleExamSelect(EnglishPassage p) {
    setState(() {
      if (_examSelectedIds.contains(p.id)) {
        _examSelectedIds.remove(p.id);
      } else {
        _examSelectedIds.add(p.id);
      }
    });
  }

  void _clearExamSelection() {
    setState(() {
      _examSelectedIds.clear();
      _examSelectMode = false;
    });
  }

  void _startExamSelectMode() {
    setState(() {
      _examSelectMode = true;
      _examSelectedIds.clear();
      _clearSelection();
      _multiSelectMode = false;
    });
  }

  Future<void> _finishExamSelection() async {
    final l10n = AppLocalizations.of(context)!;
    if (_examSelectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.examSelectPassageRequired)),
      );
      return;
    }

    final selected = _passages.where((p) => _examSelectedIds.contains(p.id)).toList();
    final maxPossible = selected.length * PracticalExamBuilder.maxPerPassage;
    if (maxPossible <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.examNoQuestionsAvailable)),
      );
      return;
    }

    try {
      final count = await showPracticalExamCountDialog(
        context: context,
        passageCount: selected.length,
        maxPossible: maxPossible,
      );
      if (!mounted) return;
      if (count == null) return;

      final questions = PracticalExamBuilder.build(
        passages: selected,
        totalQuestions: count,
      );

      if (questions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.examNoQuestionsAvailable)),
        );
        return;
      }

      if (questions.length < count) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.examPartialQuestionsIssued(count, questions.length),
            ),
          ),
        );
      }

      if (!await WalletStarGate.spendForExam(
        context: context,
        ref: ref,
        actionLabel: l10n.practicalExamPractice,
      )) {
        return;
      }
      if (!mounted) return;

      _clearExamSelection();

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EnglishAIQuestionScreen(
            title: l10n.practicalExamPractice,
            passage: selected.first,
            questions: questions,
            questionType: 'practical_exam',
            trackWrongAnswers: true,
            examStarCharged: true,
          ),
        ),
      );

      if (mounted) {
        ref.read(englishWrongRefreshProvider.notifier).refresh();
        setState(() {});
      }
    } catch (e, st) {
      debugPrint('Practical exam launch failed: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('실전 시험을 시작하지 못했습니다. ($e)'),
          ),
        );
      }
    }
  }

  Future<void> _clearWrongNote() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(englishExamWrongRepositoryProvider);
    final count = repo.loadAll().length;
    if (count == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wrongNoteEmpty)),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearWrongNoteTitle),
        content: Text(l10n.clearWrongNoteConfirm(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.clearWrongNote),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await repo.clearAll();
    ref.read(englishWrongRefreshProvider.notifier).refresh();
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clearWrongNoteDone)),
      );
    }
  }

  Future<void> _retryWrongAnswers() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(englishExamWrongRepositoryProvider);
    final questions = repo.questionsForRetry();
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wrongNoteEmpty)),
      );
      return;
    }

    final fallbackPassage = _passages.isNotEmpty
        ? _passages.first
        : const EnglishPassage(id: 'retry', title: '오답', text: '');

    if (!await WalletStarGate.spendForExam(
      context: context,
      ref: ref,
      actionLabel: l10n.retryWrongOnly,
    )) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnglishAIQuestionScreen(
          title: l10n.retryWrongOnly,
          passage: fallbackPassage,
          questions: questions,
          questionType: 'practical_exam',
          trackWrongAnswers: true,
          examStarCharged: true,
        ),
      ),
    );

    if (mounted) {
      ref.read(englishWrongRefreshProvider.notifier).refresh();
      setState(() {});
    }
  }

  Future<void> _startCustomTestPaper() async {
    if (_selectedIds.isEmpty) return;

    final l10n = AppLocalizations.of(context)!;
    final selected = _passages.where((p) => _selectedIds.contains(p.id)).toList();

    // Simple config "wizard" dialog for v1 (per plan: list, aux marking, basic layout choice, then export)
    // Later can expand to full per-passage type selector + header editor.
    bool useTwoColumn = true;
    final auxIds = <String>{};

    const accent = Color(0xFF7DD3FC);
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialog) => CosmicDialogShell(
          title: l10n.examSheetCustomizeTitle,
          accentColor: accent,
          maxWidth: 440,
          actions: [
            TextButton(
              style: CosmicDialogShell.cancelButtonStyle,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: CosmicDialogShell.primaryButtonStyle(accent),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.generateWordExamSheet),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.examSheetSelectedPassages(selected.length),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ...selected.map(
                (p) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    p.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    l10n.sentenceCount(p.sentences.length),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                  value: auxIds.contains(p.id),
                  activeColor: accent,
                  checkColor: Colors.black87,
                  onChanged: (v) {
                    setDialog(() {
                      if (v == true) {
                        auxIds.add(p.id);
                      } else {
                        auxIds.remove(p.id);
                      }
                    });
                  },
                  secondary: Text(
                    l10n.supplementaryLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              const Divider(color: Colors.white12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.examSheetLayoutTwoColumn,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  l10n.examSheetLayoutTwoColumnDesc,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                value: useTwoColumn,
                activeThumbColor: accent,
                onChanged: (v) => setDialog(() => useTwoColumn = v),
              ),
              Text(
                '※ 헤더(학교명/총점 등), 학생용/선생님용 버전, 더 세밀한 타입 선택은 향후 확장 예정. 현재는 각 지문의 저장된 AI 데이터 전체를 사용합니다.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.54),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (proceed != true) return;

    // Build configs for exporter (all banks for simplicity; user can pre-filter in production per passage if needed)
    final configs = selected.map((p) {
      final banks = p.aiProblemBanks ?? <String, dynamic>{};
      final sets = <String, List<Map<String, dynamic>>>{};
      banks.forEach((k, v) {
        if (v is List) {
          sets[k] = List<Map<String, dynamic>>.from(v);
        } else if (v is Map && v['questions'] is List) {
          sets[k] = List<Map<String, dynamic>>.from(v['questions'] as List);
        }
      });
      return PassageTestConfig(
        passage: p,
        problemSets: sets,
        isAuxiliary: auxIds.contains(p.id),
      );
    }).toList();

    try {
      final file = await EnglishProblemSetExporter.exportMulti(
        configs: configs,
        layout: useTwoColumn ? LayoutMode.twoColumnExam : LayoutMode.singleColumn,
        headerInfo: {
          'school': 'OO고등학교',
          'subject': '영어',
          'date': DateTime.now().toString().substring(0, 10),
          'total': '50',
          'time': '60',
        },
        studentVersion: true,
      );

      if (!mounted) return;
      await showDocumentSavedDialog(
        context: context,
        filePath: file.path,
        shareText: l10n.examSheetCustomizeTitle,
        bullets: [
          useTwoColumn ? '한 페이지 좌우 2단 시험지' : '1단 연습지',
          '선택한 지문 ${configs.length}편',
        ],
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.examSheetGenerateFailed('$e'))),
        );
      }
    } finally {
      _clearSelection();
    }
  }

  Future<void> _onPassageTap(EnglishPassage passage) async {
    if (_examSelectMode) {
      _toggleExamSelect(passage);
      return;
    }
    if (_multiSelectMode) {
      _toggleSelect(passage);
      return;
    }

    final proceed = await PassageProductionLaunchDialog.show(context, passage);
    if (proceed != true || !mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnglishPassageProductionScreen(passage: passage),
      ),
    );
  }

  Future<void> _editPassage(EnglishPassage passage) async {
    final updated = await PassageEditDialog.show(context, passage);
    if (updated == null || !mounted) return;

    final repo = ref.read(englishPassageRepositoryProvider);
    await repo.updatePassage(updated);
    await _loadPassages();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('「${updated.title}」지문이 수정되었습니다.')),
      );
    }
  }

  Future<void> _deletePassage(EnglishPassage passage) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.passageDeleteTitle),
        content: Text(l10n.passageDeleteConfirm(passage.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repo = ref.read(englishPassageRepositoryProvider);
      await repo.deletePassage(passage.id);
      await _loadPassages();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.passageDeleted(passage.title))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(englishWrongRefreshProvider);
    final wrongCount = ref.read(englishExamWrongRepositoryProvider).loadAll().length;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            _examSelectMode
                ? '${l10n.practicalExam} (${_examSelectedIds.length})'
                : _selectedIds.isNotEmpty
                    ? l10n.problemProductionMultiSelect(_selectedIds.length)
                    : l10n.problemProductionTitle,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: [
            if (_examSelectMode) ...[
              TextButton(
                onPressed: _clearExamSelection,
                child: Text(l10n.cancel, style: const TextStyle(color: Colors.white70)),
              ),
            ] else if (_selectedIds.isNotEmpty) ...[
              TextButton.icon(
                onPressed: _startCustomTestPaper,
                icon: const Icon(Icons.description, color: Colors.cyanAccent),
                label: Text(l10n.examSheetWordButton, style: const TextStyle(color: Colors.cyanAccent)),
              ),
            ],
            if (!_examSelectMode)
              IconButton(
                icon: Icon(_multiSelectMode ? Icons.check_box : Icons.check_box_outline_blank),
                onPressed: () {
                  setState(() {
                    _multiSelectMode = !_multiSelectMode;
                    if (!_multiSelectMode) _selectedIds.clear();
                  });
                },
                tooltip: _multiSelectMode ? l10n.multiSelectEnd : l10n.multiSelectStart,
              ),
            if (_multiSelectMode && _selectedIds.isNotEmpty && !_examSelectMode)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clearSelection,
                tooltip: l10n.clearSelection,
              ),
            if (!_examSelectMode)
              const EnglishStudioHelpButton(
                kind: EnglishStudioHelpKind.problemStudio,
              ),
            const WalletStarAppBarAction(focus: StarKind.yellow),
          ],
        ),
        body: Stack(
          children: [
            SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_examSelectMode) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.deepOrangeAccent.withValues(alpha: 0.7)),
                    ),
                    child: Text(
                      l10n.examSelectPassagesHint,
                      style: const TextStyle(
                        color: Colors.deepOrangeAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ] else ...[
                  Text(
                    l10n.savedPassagesHeader,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.problemProductionFooter,
                    style: const TextStyle(color: Colors.cyanAccent, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    EnglishStudioHelpTexts.problemStudioStepHint,
                    style: TextStyle(color: Colors.amberAccent, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 12),

                if (_passages.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.folder_open, size: 64, color: Colors.white30),
                          const SizedBox(height: 16),
                          Text(
                            l10n.noSavedPassages,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadPassages,
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 160,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.1,
                        ),
                        itemCount: _passages.length,
                        itemBuilder: (context, index) {
                          final p = _passages[index];
                          final sentences = p.sentences.length;

                          final isSelected = _examSelectMode
                              ? _examSelectedIds.contains(p.id)
                              : _selectedIds.contains(p.id);
                          return InkWell(
                            onTap: () => _onPassageTap(p),
                            onLongPress: () {
                              if (_examSelectMode) {
                                _toggleExamSelect(p);
                                return;
                              }
                              if (!_multiSelectMode) {
                                setState(() => _multiSelectMode = true);
                              }
                              _toggleSelect(p);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.cyan.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isSelected ? Colors.cyanAccent : Colors.white24,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      // 윈도우 아이콘 스타일 상단 영역 (미리보기 느낌)
                                      Expanded(
                                        child: Container(
                                          margin: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(alpha: 0.3),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          alignment: Alignment.center,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.description_outlined,
                                                size: 32,
                                                color: Colors.white54,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                l10n.sentenceCount(sentences),
                                                style: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      // 아래 제목
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                        child: Text(
                                          p.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // 편집·삭제 버튼 — multi/exam 모드에서는 숨김
                                if (!_multiSelectMode && !_examSelectMode) ...[
                                  Positioned(
                                    top: 4,
                                    left: 4,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => _editPassage(p),
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.edit_outlined,
                                            size: 18,
                                            color: Color(0xFF80DEEA),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () => _deletePassage(p),
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                // Multi-select checkbox indicator
                                if (_multiSelectMode || _examSelectMode)
                                  Positioned(
                                    top: 4,
                                    left: 4,
                                    child: Icon(
                                      isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                      color: isSelected
                                          ? (_examSelectMode ? Colors.deepOrangeAccent : Colors.cyanAccent)
                                          : Colors.white54,
                                      size: 22,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (wrongCount > 0) ...[
                    FloatingActionButton.extended(
                      heroTag: 'clear_wrong',
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
                      onPressed: _clearWrongNote,
                      icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white),
                      label: Text(
                        l10n.clearWrongNote,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FloatingActionButton.extended(
                      heroTag: 'retry_wrong',
                      backgroundColor: Colors.redAccent.withValues(alpha: 0.9),
                      onPressed: _retryWrongAnswers,
                      icon: const Icon(Icons.replay, color: Colors.white),
                      label: Text(
                        l10n.retryWrongButton(wrongCount),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  FloatingActionButton.extended(
                    heroTag: 'practical_exam',
                    backgroundColor: _examSelectMode
                        ? Colors.greenAccent.shade700
                        : Colors.deepOrangeAccent,
                    onPressed: _examSelectMode ? _finishExamSelection : _startExamSelectMode,
                    icon: Icon(
                      _examSelectMode ? Icons.check : Icons.school_outlined,
                      color: Colors.white,
                    ),
                    label: Text(
                      _examSelectMode ? l10n.selectionComplete : l10n.practicalExam,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
