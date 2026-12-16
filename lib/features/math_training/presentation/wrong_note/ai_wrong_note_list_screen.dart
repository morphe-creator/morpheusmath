import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/ai_math_learning_palette.dart';
import 'package:morpheusmath/features/math_training/data/ai_wrong_note_repository.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';
import 'package:morpheusmath/features/math_training/presentation/wrong_note/wrong_note_filter_sheet.dart';

class AiWrongNoteListScreen extends ConsumerStatefulWidget {
  const AiWrongNoteListScreen({super.key});

  @override
  ConsumerState<AiWrongNoteListScreen> createState() =>
      _AiWrongNoteListScreenState();
}

class _AiWrongNoteListScreenState extends ConsumerState<AiWrongNoteListScreen> {
  WrongNoteListFilter _filter = const WrongNoteListFilter();
  var _editing = false;
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    ref.watch(aiWrongNoteRefreshProvider);
    final repo = ref.read(aiWrongNoteRepositoryProvider);
    final items = repo.filtered(filter: _filter);

    return Theme(
      data: AiMathLearningPalette.theme(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing ? '편집 (${_selected.length})' : 'AI 수학 문제 풀이'),
          leading: IconButton(
            tooltip: '수업실',
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.classroomMath);
              }
            },
            icon: const Icon(Icons.arrow_back),
          ),
          actions: [
            if (_editing) ...[
              IconButton(
                tooltip: '삭제',
                onPressed: _selected.isEmpty
                    ? null
                    : () async {
                        if (!await confirmWrongNoteDelete(context)) return;
                        await repo.deleteMany(_selected);
                        ref.read(aiWrongNoteRefreshProvider.notifier).refresh();
                        if (mounted) {
                          setState(() {
                            _selected.clear();
                            _editing = false;
                          });
                        }
                      },
                icon: const Icon(Icons.delete_outline),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _editing = false;
                  _selected.clear();
                }),
                child: const Text('완료'),
              ),
            ] else
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '문제 필터',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        final next = await showWrongNoteListFilterSheet(
                          context: context,
                          current: _filter,
                        );
                        if (next != null && mounted) {
                          setState(() => _filter = next);
                        }
                      },
                      icon: Icon(
                        _filter.isActive
                            ? Icons.filter_alt
                            : Icons.filter_alt_outlined,
                        color: _filter.isActive
                            ? AiMathLearningPalette.blue
                            : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: IconButton.filled(
                        tooltip: '새 문제 분석',
                        style: IconButton.styleFrom(
                          backgroundColor: AiMathLearningPalette.blue,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () =>
                            context.push(AppRoutes.aiWrongNoteStudio),
                        icon: const Icon(Icons.add_a_photo_outlined),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: SizedBox.expand(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: AiMathLearningPalette.card(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_filter.isActive && !_editing)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final d in _filter.difficulties)
                              _FilterTag(label: '난이도 ${d.labelKo}'),
                            for (final c in _filter.causes)
                              _FilterTag(label: c.labelKo),
                            if (_filter.dateBucket != WrongNoteDateBucket.all)
                              _FilterTag(label: _filter.dateBucket.labelKo),
                          ],
                        ),
                      ),
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                              child: Text(
                                _filter.isActive
                                    ? '이 필터에 맞는 오답이 없습니다.'
                                    : '오답 목록이 비어 있습니다.\n어려운 문제를 사진으로 찍어 AI 풀이를 만드세요.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AiMathLearningPalette.muted,
                                  height: 1.45,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const Divider(
                                color: AiMathLearningPalette.border,
                                height: 1,
                              ),
                              itemBuilder: (context, i) {
                                final r = items[i];
                                final date = r.createdAt;
                                final dateLabel =
                                    '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
                                final selected = _selected.contains(r.id);
                                return Material(
                                  color: Colors.transparent,
                                  child: ListTile(
                                    selected: selected,
                                    selectedTileColor:
                                        AiMathLearningPalette.sky,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 4,
                                    ),
                                    leading: _editing
                                        ? Icon(
                                            selected
                                                ? Icons.check_box
                                                : Icons.check_box_outline_blank,
                                            color: selected
                                                ? AiMathLearningPalette.blue
                                                : AiMathLearningPalette.muted,
                                          )
                                        : Icon(
                                            r.hasImage
                                                ? Icons.photo_outlined
                                                : Icons.note_alt_outlined,
                                            color: AiMathLearningPalette.muted,
                                          ),
                                    title: Text(
                                      r.heading,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AiMathLearningPalette.ink,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      [
                                        if (r.difficulty != null)
                                          '난이도 ${r.difficulty!.labelKo}',
                                        if (r.cause != null) r.cause!.labelKo,
                                        dateLabel,
                                        if (!r.isAnalyzed) '미분석',
                                      ].join(' · '),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AiMathLearningPalette.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    onLongPress: () {
                                      setState(() {
                                        _editing = true;
                                        _selected.add(r.id);
                                      });
                                    },
                                    onTap: () {
                                      if (_editing) {
                                        setState(() {
                                          if (selected) {
                                            _selected.remove(r.id);
                                          } else {
                                            _selected.add(r.id);
                                          }
                                        });
                                        return;
                                      }
                                      context.push(
                                        AppRoutes.aiWrongNoteStudio,
                                        extra: r.id,
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterTag extends StatelessWidget {
  const _FilterTag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AiMathLearningPalette.sky,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AiMathLearningPalette.border),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AiMathLearningPalette.ink, fontSize: 11),
      ),
    );
  }
}
