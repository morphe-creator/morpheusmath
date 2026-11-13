import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/math_training/domain/wrong_note_meta.dart';

Future<WrongNoteListFilter?> showWrongNoteListFilterSheet({
  required BuildContext context,
  required WrongNoteListFilter current,
}) {
  return showDialog<WrongNoteListFilter>(
    context: context,
    builder: (ctx) => _ListFilterDialog(current: current),
  );
}

Future<({WrongNoteDifficulty difficulty, WrongNoteCause cause})?>
    showWrongNoteTagSheet({
  required BuildContext context,
  WrongNoteDifficulty? difficulty,
  WrongNoteCause? cause,
  DateTime? createdAt,
}) {
  return showDialog<({WrongNoteDifficulty difficulty, WrongNoteCause cause})>(
    context: context,
    builder: (ctx) => _TagDialog(
      difficulty: difficulty ?? WrongNoteDifficulty.mid,
      cause: cause ?? WrongNoteCause.other,
      createdAt: createdAt,
    ),
  );
}

Future<bool> confirmWrongNoteDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => CosmicDialogShell(
      title: '오답노트 삭제',
      accentColor: const Color(0xFFFBBF24),
      maxWidth: 380,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('삭제'),
        ),
      ],
      child: const Text(
        '이 오답을 노트에서 삭제할까요?',
        style: TextStyle(color: Colors.white70, height: 1.4),
      ),
    ),
  );
  return ok == true;
}

class _ListFilterDialog extends StatefulWidget {
  const _ListFilterDialog({required this.current});
  final WrongNoteListFilter current;

  @override
  State<_ListFilterDialog> createState() => _ListFilterDialogState();
}

class _ListFilterDialogState extends State<_ListFilterDialog> {
  late Set<WrongNoteDifficulty> _diffs;
  late Set<WrongNoteCause> _causes;
  late WrongNoteDateBucket _date;

  @override
  void initState() {
    super.initState();
    _diffs = {...widget.current.difficulties};
    _causes = {...widget.current.causes};
    _date = widget.current.dateBucket;
  }

  @override
  Widget build(BuildContext context) {
    return CosmicDialogShell(
      title: '오답 모아보기 필터',
      accentColor: const Color(0xFFFBBF24),
      maxWidth: 440,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            const WrongNoteListFilter(),
          ),
          child: const Text('초기화'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            WrongNoteListFilter(
              difficulties: _diffs,
              causes: _causes,
              dateBucket: _date,
            ),
          ),
          child: const Text('적용'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('난이도', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final d in WrongNoteDifficulty.values)
                FilterChip(
                  label: Text(d.labelKo),
                  selected: _diffs.contains(d),
                  visualDensity: VisualDensity.compact,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _diffs.add(d);
                    } else {
                      _diffs.remove(d);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('오답 원인', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final c in WrongNoteCause.values)
                FilterChip(
                  label: Text(c.labelKo),
                  selected: _causes.contains(c),
                  visualDensity: VisualDensity.compact,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _causes.add(c);
                    } else {
                      _causes.remove(c);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('오답 날짜', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final d in WrongNoteDateBucket.values)
                ChoiceChip(
                  label: Text(d.labelKo),
                  selected: _date == d,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _date = d),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TagDialog extends StatefulWidget {
  const _TagDialog({
    required this.difficulty,
    required this.cause,
    this.createdAt,
  });
  final WrongNoteDifficulty difficulty;
  final WrongNoteCause cause;
  final DateTime? createdAt;

  @override
  State<_TagDialog> createState() => _TagDialogState();
}

class _TagDialogState extends State<_TagDialog> {
  late WrongNoteDifficulty _diff;
  late WrongNoteCause _cause;

  @override
  void initState() {
    super.initState();
    _diff = widget.difficulty;
    _cause = widget.cause;
  }

  @override
  Widget build(BuildContext context) {
    final created = widget.createdAt;
    final dateLabel = created == null
        ? '날짜 없음'
        : '${created.year}.${created.month.toString().padLeft(2, '0')}.${created.day.toString().padLeft(2, '0')}';
    return CosmicDialogShell(
      title: '난이도 · 오답 원인',
      accentColor: const Color(0xFFFBBF24),
      maxWidth: 420,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, (difficulty: _diff, cause: _cause)),
          child: const Text('저장'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '분석 후 모아서 볼 때 쓰입니다.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Text(
            '오답 날짜  $dateLabel',
            style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 13),
          ),
          const SizedBox(height: 12),
          const Text('난이도', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final d in WrongNoteDifficulty.values)
                ChoiceChip(
                  label: Text(d.labelKo),
                  selected: _diff == d,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _diff = d),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Text('오답 원인', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final c in WrongNoteCause.values)
                ChoiceChip(
                  label: Text(c.labelKo),
                  selected: _cause == c,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _cause = c),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
