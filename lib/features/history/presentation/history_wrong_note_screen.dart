import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/exam/curriculum_exam.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/history/data/history_domains.dart';
import 'package:morpheusmath/features/history/data/history_map_eras.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class HistoryWrongNoteScreen extends ConsumerWidget {
  const HistoryWrongNoteScreen({super.key, required this.classroom});

  final HistoryWrongClassroom classroom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(historyWrongRefreshProvider);
    final records = ref.watch(historyWrongRepositoryProvider).listFor(classroom);
    final backdrop = _backdropOf(classroom);
    final ink = classroom != HistoryWrongClassroom.world;
    return Scaffold(
      backgroundColor: ink ? const Color(0xFF120C08) : SocialStudyChrome.paper,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (backdrop != null)
            Positioned.fill(
              child: Image.asset(
                backdrop,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stack) =>
                    const ColoredBox(color: Color(0xFF1A140C)),
              ),
            ),
          if (ink)
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xDD120C08),
                      Color(0xA6120C08),
                      Color(0xE6120C08),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(
                  classroom: classroom,
                  count: records.length,
                  ink: ink,
                  onBack: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(_mapRoute(classroom));
                    }
                  },
                  onRetryAll: records.isEmpty
                      ? null
                      : () => _openRetry(context, classroom, records),
                ),
                Expanded(
                  child: records.isEmpty
                      ? Center(
                          child: Text(
                            '아직 오답이 없어요.',
                            style: TextStyle(
                              color: ink
                                  ? LabChrome.cream.withValues(alpha: 0.8)
                                  : SocialStudyChrome.ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
                            for (final group in _groupsOf(records)) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        group.title,
                                        style: TextStyle(
                                          color: ink
                                              ? const Color(0xFFFFD54F)
                                              : SocialStudyChrome.seal,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => _openRetry(
                                        context,
                                        classroom,
                                        group.records,
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: ink
                                            ? const Color(0xFFFFD54F)
                                            : SocialStudyChrome.seal,
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        '이 단원 다시 풀기',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (final record in group.records)
                                _WrongCard(record: record, ink: ink),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String? _backdropOf(HistoryWrongClassroom classroom) {
    if (classroom == HistoryWrongClassroom.world) return null;
    final tree = classroom == HistoryWrongClassroom.standard
        ? HistoryTree.standard
        : HistoryTree.foundation;
    final eras = tree.mapEras;
    return eras.isNotEmpty ? eras.first.backdropAsset : null;
  }

  static String _mapRoute(HistoryWrongClassroom classroom) {
    return classroom == HistoryWrongClassroom.world
        ? AppRoutes.historyWorld
        : AppRoutes.historyTraining;
  }

  static List<_WrongGroup> _groupsOf(List<HistoryWrongRecord> records) {
    final groups = <String, _WrongGroup>{};
    for (final record in records) {
      final key = '${record.zoneTitleKo} · ${record.topicTitleKo}';
      final group = groups.putIfAbsent(
        key,
        () => _WrongGroup(title: key, records: <HistoryWrongRecord>[]),
      );
      group.records.add(record);
    }
    return groups.values.toList();
  }
}

Future<void> _openRetry(
  BuildContext context,
  HistoryWrongClassroom classroom,
  List<HistoryWrongRecord> records,
) async {
  if (records.isEmpty) return;
  final items = [for (final record in records) record.toItem()];
  final theme = classroom == HistoryWrongClassroom.world
      ? CurriculumExamTheme.paper
      : CurriculumExamTheme.ink;
  await context.push(
    AppRoutes.curriculumExamSession,
    extra: CurriculumExamSessionArgs(
      titleKo: '${classroom.titleKo} 오답 다시 풀기',
      theme: theme,
      accent: classroom == HistoryWrongClassroom.world
          ? SocialStudyChrome.seal
          : const Color(0xFFFFD54F),
      items: items,
      mapRoute: classroom == HistoryWrongClassroom.world
          ? AppRoutes.historyWorld
          : AppRoutes.historyTraining,
      backdropAsset: HistoryWrongNoteScreen._backdropOf(classroom),
      onFinished: (answeredItems, answers) {
        HistoryWrongRepository.applyExam(
          classroom: classroom,
          items: answeredItems,
          answers: answers,
          review: true,
        );
      },
    ),
  );
}

class _WrongGroup {
  _WrongGroup({required this.title, required this.records});

  final String title;
  final List<HistoryWrongRecord> records;
}

class _Header extends StatelessWidget {
  const _Header({
    required this.classroom,
    required this.count,
    required this.ink,
    required this.onBack,
    required this.onRetryAll,
  });

  final HistoryWrongClassroom classroom;
  final int count;
  final bool ink;
  final VoidCallback onBack;
  final VoidCallback? onRetryAll;

  @override
  Widget build(BuildContext context) {
    final fg = ink ? LabChrome.cream : SocialStudyChrome.ink;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: Icon(Icons.arrow_back, color: fg),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '오답노트',
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                Text(
                  '${classroom.titleKo} · $count문항',
                  style: TextStyle(
                    color: fg.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (onRetryAll != null)
            TextButton(
              onPressed: onRetryAll,
              style: TextButton.styleFrom(
                foregroundColor: ink
                    ? const Color(0xFFFFD54F)
                    : SocialStudyChrome.seal,
              ),
              child: const Text(
                '다시 풀기',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}

class _WrongCard extends StatelessWidget {
  const _WrongCard({required this.record, required this.ink});

  final HistoryWrongRecord record;
  final bool ink;

  @override
  Widget build(BuildContext context) {
    final picked = record.lastPickedIndex;
    final pickedLabel = (picked >= 0 && picked < record.choices.length)
        ? record.choices[picked]
        : '답을 고르지 않음';
    final correctLabel = (record.correctIndex >= 0 &&
            record.correctIndex < record.choices.length)
        ? record.choices[record.correctIndex]
        : '';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: ink
            ? const Color(0xE6EFE6D6)
            : SocialStudyChrome.paperCard.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ink
              ? const Color(0xFFFFD54F).withValues(alpha: 0.55)
              : SocialStudyChrome.line,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            record.question,
            style: const TextStyle(
              color: Color(0xFF6D4C41),
              fontWeight: FontWeight.w800,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '내가 고른 답: $pickedLabel',
            style: const TextStyle(
              color: Color(0xFF8D3B2F),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          Text(
            '정답: $correctLabel',
            style: const TextStyle(
              color: Color(0xFF3E5C3A),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          if (record.explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              record.explanation,
              style: const TextStyle(
                color: Color(0xFF6D4C41),
                fontWeight: FontWeight.w500,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            '연속 정답 ${record.correctStreak}/3 · 틀린 횟수 ${record.wrongCount}회 · 최근 ${_formatSeoul(record.lastWrongAt)}',
            style: TextStyle(
              color: const Color(0xFF6D4C41).withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatSeoul(DateTime utc) {
    final seoul = utc.toUtc().add(const Duration(hours: 9));
    String two(int n) => n.toString().padLeft(2, '0');
    return '${seoul.year}.${two(seoul.month)}.${two(seoul.day)} (한국 시간)';
  }
}

class HistoryWrongNoteHeaderButton extends ConsumerWidget {
  const HistoryWrongNoteHeaderButton({
    super.key,
    required this.classroom,
    required this.foreground,
    required this.background,
    required this.side,
  });

  final HistoryWrongClassroom classroom;
  final Color foreground;
  final Color background;
  final BorderSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(historyWrongRefreshProvider);
    final count =
        ref.watch(historyWrongRepositoryProvider).countFor(classroom);
    return TextButton(
      key: ValueKey('history-wrong-note-${classroom.name}'),
      onPressed: () => context.push(
        '${AppRoutes.historyWrongNote}?classroom=${classroom.name}',
      ),
      style: TextButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: background,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: side,
      ),
      child: Text(
        count > 0 ? '오답노트 $count' : '오답노트',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}