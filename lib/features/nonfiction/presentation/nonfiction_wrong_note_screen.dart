import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_choice_text.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_models.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';

class NonfictionWrongNoteScreen extends ConsumerWidget {
  const NonfictionWrongNoteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(nonfictionWrongRecordsProvider);
    return Scaffold(
      backgroundColor: SocialStudyChrome.paper,
      appBar: AppBar(
        backgroundColor: SocialStudyChrome.paper,
        foregroundColor: SocialStudyChrome.ink,
        elevation: 0,
        title: const Text(
          '비문학 오답노트',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: IconButton(
          key: const ValueKey('nonfiction-wrong-back'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.nonfictionLineage);
            }
          },
        ),
        actions: [
          if (records.isNotEmpty)
            TextButton(
              key: const ValueKey('nonfiction-wrong-retry-all'),
              onPressed: () => _openRetry(context, records),
              style: TextButton.styleFrom(
                foregroundColor: SocialStudyChrome.seal,
              ),
              child: const Text(
                '다시 풀기',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
      body: records.isEmpty
          ? const Center(
              child: Text(
                '아직 저장된 오답이 없어요.',
                style: TextStyle(color: SocialStudyChrome.inkSoft),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: records.length,
              separatorBuilder: (context, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final record = records[records.length - 1 - index];
                final unit = NonfictionCatalog.byId(record.unitId);
                final source = nonfictionQuestionForWrong(record);
                // 틀렸을 때 보였던 순서로 번호를 붙인다. 예전 기록은 원고 순서.
                final order = nonfictionSafeOrder(
                  record.displayOrder,
                  record.choices.length,
                );
                String mark(int original) =>
                    nonfictionChoiceMark(order.indexOf(original));
                final explanation = nonfictionRenderChoiceRefs(
                  source?.explanation ?? record.explanation,
                  order,
                );
                final pickedNote = nonfictionRenderChoiceRefs(
                  source?.choiceExplanation(record.pickedIndex) ?? '',
                  order,
                );
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: SocialStudyChrome.paperCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: SocialStudyChrome.line),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${unit?.title ?? record.unitId}  ·  ${_layerLabel(record)}  ${record.questionNo}번',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: SocialStudyChrome.seal,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: '삭제',
                              onPressed: () async {
                                await NonfictionWrongRepository(
                                  ref.read(sharedPreferencesProvider),
                                ).remove(record.key);
                                ref
                                    .read(
                                      nonfictionWrongRefreshProvider.notifier,
                                    )
                                    .bump();
                              },
                              icon: const Icon(Icons.delete_outline),
                              color: SocialStudyChrome.inkSoft,
                            ),
                          ],
                        ),
                        Text(
                          '연속 정답 ${record.correctStreak}/3',
                          style: const TextStyle(color: SocialStudyChrome.inkSoft),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          record.prompt,
                          style: const TextStyle(
                            color: SocialStudyChrome.ink,
                            fontWeight: FontWeight.w700,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '내 답 ${mark(record.pickedIndex)}  ·  정답 ${mark(record.answerIndex)}',
                          style: const TextStyle(
                            color: SocialStudyChrome.justice,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (var d = 0; d < order.length; d++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${nonfictionChoiceMark(d)}  ${record.choices[order[d]]}',
                              key: ValueKey(
                                'nonfiction-wrong-choice-${record.key}-$d',
                              ),
                              style: TextStyle(
                                color: SocialStudyChrome.ink,
                                fontWeight: order[d] == record.answerIndex
                                    ? FontWeight.w900
                                    : FontWeight.w500,
                                height: 1.35,
                              ),
                            ),
                          ),
                        if (pickedNote.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            '내가 고른 ${mark(record.pickedIndex)}  $pickedNote',
                            style: const TextStyle(
                              color: SocialStudyChrome.justice,
                              height: 1.45,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          explanation,
                          style: const TextStyle(
                            color: SocialStudyChrome.ink,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                key: ValueKey(
                                  'nonfiction-wrong-retry-${record.key}',
                                ),
                                onPressed: () => _openRetry(context, [record]),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: SocialStudyChrome.ink,
                                ),
                                child: const Text(
                                  '다시 풀기',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                key: ValueKey(
                                  'nonfiction-wrong-go-${record.key}',
                                ),
                                onPressed: () => _goUnit(context, record),
                                style: FilledButton.styleFrom(
                                  backgroundColor: SocialStudyChrome.seal,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text(
                                  '단원으로 가기',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  static String _layerLabel(NonfictionWrongRecord record) {
    return switch (record.layer) {
      'passage' => '실전',
      'overview' => '총괄',
      _ => '확인',
    };
  }
}

Future<void> _openRetry(
  BuildContext context,
  List<NonfictionWrongRecord> records,
) async {
  if (records.isEmpty) return;
  final unitId = records.length == 1 ? records.first.unitId : '_retry';
  await context.push(
    '${AppRoutes.nonfictionQuiz}/$unitId?layer=retry',
    extra: records,
  );
}

Future<void> _goUnit(
  BuildContext context,
  NonfictionWrongRecord record,
) async {
  final unit = NonfictionCatalog.byId(record.unitId);
  final question = nonfictionQuestionForWrong(record);
  var targets = <String>[];
  if (unit?.kind == NonfictionUnitKind.overview) {
    targets = [for (final id in question?.reviewUnits ?? const <String>[]) id];
  }
  if (targets.isEmpty && unit != null) targets = [unit.id];
  if (targets.isEmpty) return;

  Future<void> open(String id) async {
    final dest = NonfictionCatalog.byId(id);
    if (!context.mounted) return;
    if (dest != null && dest.hasNotes) {
      context.push('${AppRoutes.nonfictionNotes}/$id');
      return;
    }
    if (dest != null) {
      context.push('${AppRoutes.nonfictionQuiz}/$id');
    }
  }

  if (targets.length == 1) {
    await open(targets.first);
    return;
  }

  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: SocialStudyChrome.paperCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SocialStudyChrome.line),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '다시 볼 단원',
                style: TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < targets.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        key: ValueKey('nonfiction-wrong-review-${targets[i]}'),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          open(targets[i]);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: SocialStudyChrome.seal,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          NonfictionCatalog.byId(targets[i])?.title ??
                              targets[i],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('닫기'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
