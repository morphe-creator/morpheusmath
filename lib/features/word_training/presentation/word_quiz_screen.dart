import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class WordQuizScreen extends ConsumerStatefulWidget {
  const WordQuizScreen({
    super.key,
    required this.themeId,
    required this.count,
    this.isWrongPoolMode = false,
  });

  final String themeId;
  final int count;
  final bool isWrongPoolMode;

  @override
  ConsumerState<WordQuizScreen> createState() => _WordQuizScreenState();
}

class _WordQuizScreenState extends ConsumerState<WordQuizScreen> {
  List<WordQuizQuestion>? _questions;
  var _loadFailed = false;
  var _index = 0;
  var _correct = 0;
  var _answered = false;
  var _finished = false;
  int? _currentStreak;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _refreshWrongPoolUi() {
    ref.read(wordWrongRefreshProvider.notifier).refresh();
  }

  Future<void> _load() async {
    try {
      if (widget.isWrongPoolMode) {
        final wrongRepo = ref.read(wordWrongRepositoryProvider);
        final records = wrongRepo.loadAll();
        if (!mounted) return;
        if (records.isEmpty) {
          setState(() => _loadFailed = true);
          return;
        }
        final distractors = await wordRepository.allEnglishChoices();
        final questions = wordRepository.buildWrongPoolQuiz(records, distractors);
        if (!mounted) return;
        setState(() {
          _questions = questions;
          _loadFailed = false;
        });
        return;
      }

      final theme = await wordRepository.themeById(widget.themeId);
      if (!mounted) return;
      if (theme == null || theme.words.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      final questions = wordRepository.buildQuiz(theme, widget.count);
      if (!mounted) return;
      if (questions.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }
      setState(() {
        _questions = questions;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
    }
  }

  Future<void> _pick(String choice) async {
    if (_answered || _questions == null) return;
    final q = _questions![_index];
    final wrongRepo = ref.read(wordWrongRepositoryProvider);
    final isCorrect = choice == q.correctEn;

    if (widget.isWrongPoolMode) {
      if (isCorrect) {
        _correct++;
        final removed = await wrongRepo.recordCorrectInWrongPool(
          themeId: q.themeId,
          en: q.correctEn,
        );
        if (!removed) {
          final record = wrongRepo
              .loadAll()
              .where((r) => r.key == '${q.themeId}::${q.correctEn}')
              .firstOrNull;
          _currentStreak = record?.correctStreak;
        } else {
          _currentStreak = WordWrongRepository.streakToRemove;
        }
        await ref.read(hapticServiceProvider).correct();
      } else {
        await wrongRepo.recordWrongInWrongPool(
          themeId: q.themeId,
          en: q.correctEn,
        );
        _currentStreak = 0;
        await ref.read(hapticServiceProvider).wrong();
      }
      _refreshWrongPoolUi();
    } else {
      if (isCorrect) {
        _correct++;
        await ref.read(hapticServiceProvider).correct();
      } else {
        await wrongRepo.addWrong(
          themeId: q.themeId,
          en: q.correctEn,
          ko: q.promptKo,
        );
        _refreshWrongPoolUi();
        await ref.read(hapticServiceProvider).wrong();
      }
    }

    setState(() => _answered = true);
  }

  void _next() {
    if (_questions == null) return;
    if (_index + 1 >= _questions!.length) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _currentStreak = null;
    });
  }

  void _handleBack(BuildContext context) {
    _refreshWrongPoolUi();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wordTraining);
    }
  }

  Widget _backButton(BuildContext context) {
    return StarBurstButton(
      onPressed: () => _handleBack(context),
      padding: const EdgeInsets.all(8),
      borderRadius: 10,
      child: const Icon(Icons.arrow_back, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final questions = _questions;

    if (_loadFailed) {
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.wordTraining);
        },
        child: StarryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(leading: _backButton(context)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.isWrongPoolMode
                          ? l10n.wordWrongPoolEmpty
                          : l10n.levelNotFound,
                      style: const TextStyle(color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    StarBurstButton(
                      onPressed: () => _handleBack(context),
                      child: Text(l10n.back),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (questions == null) {
      return const StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_finished) {
      return PopScope(
        canPop: context.canPop(),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(AppRoutes.wordTraining);
        },
        child: StarryBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              leading: _backButton(context),
              title: Text(
                widget.isWrongPoolMode
                    ? l10n.wordWrongPoolComplete
                    : l10n.wordQuizComplete,
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.wordCorrectCount(_correct, questions.length),
                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                  if (widget.isWrongPoolMode) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.wordWrongPoolStreakHint,
                      style: const TextStyle(color: Colors.white54, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 24),
                  StarBurstButton(
                    onPressed: () => _handleBack(context),
                    child: Text(l10n.back),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final q = questions[_index];
    final streak = _currentStreak;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.wordTraining);
      },
      child: StarryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: _backButton(context),
            title: Text(
              widget.isWrongPoolMode
                  ? l10n.wordWrongPoolProgress(_index + 1, questions.length)
                  : '${_index + 1} / ${questions.length}',
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    widget.isWrongPoolMode
                        ? l10n.wordWrongPoolPrompt
                        : l10n.wordQuizPrompt,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  if (widget.isWrongPoolMode && streak != null && _answered) ...[
                    const SizedBox(height: 6),
                    Text(
                      streak >= WordWrongRepository.streakToRemove
                          ? l10n.wordWrongPoolRemoved
                          : l10n.wordWrongPoolStreakCount(
                              streak,
                              WordWrongRepository.streakToRemove,
                            ),
                      style: TextStyle(
                        color: streak >= WordWrongRepository.streakToRemove
                            ? Colors.lightGreenAccent
                            : Colors.amber,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    q.promptKo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final choice in q.choices)
                        StarBurstButton(
                          onPressed: _answered ? null : () => _pick(choice),
                          backgroundColor: _answered
                              ? (choice == q.correctEn
                                  ? Colors.green.withValues(alpha: 0.4)
                                  : Colors.red.withValues(alpha: 0.3))
                              : null,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          child: Text(
                            choice,
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  if (_answered)
                    StarBurstButton(
                      onPressed: _next,
                      child: Text(
                        _index + 1 >= questions.length
                            ? l10n.viewResults
                            : l10n.nextProblem,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
