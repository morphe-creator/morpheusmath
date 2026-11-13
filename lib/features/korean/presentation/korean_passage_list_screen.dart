import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/presentation/english_ai_question_screen.dart';
import 'package:morpheusmath/features/korean/data/korean_exam_wrong_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_passage_repository.dart';
import 'package:morpheusmath/features/korean/domain/korean_models.dart';
import 'package:morpheusmath/features/korean/presentation/korean_passage_production_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';

class KoreanPassageListScreen extends ConsumerStatefulWidget {
  const KoreanPassageListScreen({super.key});

  @override
  ConsumerState<KoreanPassageListScreen> createState() =>
      _KoreanPassageListScreenState();
}

class _KoreanPassageListScreenState extends ConsumerState<KoreanPassageListScreen> {
  List<KoreanPassage> _passages = [];

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      // 비문학 분석실: 소설·시 지문은 prefs에 남겨 두고 목록에서만 제외.
      _passages = ref
          .read(koreanPassageRepositoryProvider)
          .loadSaved()
          .where((p) => p.passageKind == KoreanPassageKind.nonfiction)
          .toList();
    });
  }

  Future<void> _open(KoreanPassage p) async {
    if (p.passageKind != KoreanPassageKind.nonfiction) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('비문학 분석실은 비문학 지문만 열 수 있습니다.')),
      );
      return;
    }
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('지문 문제제작'),
        content: Text('「${p.title}」(${p.passageKind.labelKo})으로 이동할까요?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('취소')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('이동')),
        ],
      ),
    );
    if (go == true && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => KoreanPassageProductionScreen(passage: p)),
      );
      _reload();
      if (mounted) setState(() {});
    }
  }

  Future<void> _clearWrongNote() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(koreanExamWrongRepositoryProvider);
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
    ref.read(koreanWrongRefreshProvider.notifier).refresh();
    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.clearWrongNoteDone)),
      );
    }
  }

  Future<void> _retryWrongAnswers() async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(koreanExamWrongRepositoryProvider);
    final passagesById = {
      for (final passage in _passages) passage.id: passage,
    };
    final questions = repo.questionsForRetry().map((question) {
      final copy = Map<String, dynamic>.from(question);
      final snapshot = copy['_passageSnapshot'];
      if (snapshot is! Map ||
          (snapshot['text'] ?? '').toString().trim().isEmpty) {
        final passage = passagesById[copy['_passageId']?.toString()];
        if (passage != null) {
          copy['_passageSnapshot'] = {
            'id': passage.id,
            'title': passage.title,
            'text': passage.text,
            'level': 'korean',
          };
          copy['_passageTitle'] ??= passage.title;
        }
      }
      return copy;
    }).toList();
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wrongNoteEmpty)),
      );
      return;
    }

    final fallbackPassage = _passages.isNotEmpty
        ? _passages.first
        : const KoreanPassage(
            id: 'retry',
            title: '오답',
            text: '',
            passageKind: KoreanPassageKind.nonfiction,
          );

    final bridge = EnglishPassage(
      id: fallbackPassage.id,
      title: fallbackPassage.title,
      text: fallbackPassage.text,
      level: 'korean',
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EnglishAIQuestionScreen(
          title: l10n.retryWrongOnly,
          passage: bridge,
          questions: questions,
          questionType: 'composite',
          trackWrongAnswers: true,
          useKoreanWrongPool: true,
          forcePassageSplitLayout: true,
          inlinePassageActions: true,
          doubleTapToConfirm: true,
        ),
      ),
    );

    if (mounted) {
      ref.read(koreanWrongRefreshProvider.notifier).refresh();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(koreanWrongRefreshProvider);
    final wrongCount =
        ref.read(koreanExamWrongRepositoryProvider).loadAll().length;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('비문학 저장 지문')),
        body: Stack(
          children: [
            _passages.isEmpty
                ? const Center(
                    child: Text(
                      '저장된 비문학 지문이 없습니다.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    padding: responsivePadding(context).copyWith(bottom: 88),
                    itemCount: _passages.length,
                    itemBuilder: (_, i) {
                      final p = _passages[i];
                      return Card(
                        color: Colors.black.withValues(alpha: 0.35),
                        child: ListTile(
                          title: Text(p.title, style: const TextStyle(color: Colors.white)),
                          subtitle: Text(
                            '${p.passageKind.labelKo} · ${p.segments.length}${p.passageKind == KoreanPassageKind.poetry ? '행' : '문장'}',
                            style: const TextStyle(color: Colors.white54),
                          ),
                          onTap: () => _open(p),
                        ),
                      );
                    },
                  ),
            if (wrongCount > 0)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FloatingActionButton.extended(
                      heroTag: 'ko_clear_wrong',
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
                      heroTag: 'ko_retry_wrong',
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
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
