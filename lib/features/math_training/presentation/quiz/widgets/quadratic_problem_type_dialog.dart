import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';

class QuadraticTypeSelection {
  const QuadraticTypeSelection({required this.typeIds});

  final List<String> typeIds;
}

Future<QuadraticTypeSelection?> showQuadraticProblemTypeDialog(
  BuildContext context, {
  required String levelId,
}) {
  final types = quadraticProblemTypesFor(levelId);
  return showDialog<QuadraticTypeSelection>(
    context: context,
    barrierDismissible: true,
    builder: (context) => _QuadraticProblemTypeDialog(types: types),
  );
}

class _QuadraticProblemTypeDialog extends StatefulWidget {
  const _QuadraticProblemTypeDialog({required this.types});

  final List<QuadraticProblemType> types;

  @override
  State<_QuadraticProblemTypeDialog> createState() =>
      _QuadraticProblemTypeDialogState();
}

class _QuadraticProblemTypeDialogState
    extends State<_QuadraticProblemTypeDialog> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.types.map((type) => type.id).toSet();
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      key: const ValueKey('quadratic-type-dialog'),
      backgroundColor: const Color(0xFF173A4A),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 620),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '문제 유형 선택',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                '전체 유형이 기본으로 선택되어 있어. 원하는 유형만 골라도 돼.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    key: const ValueKey('quadratic-select-all'),
                    onPressed: () => setState(
                      () => _selected =
                          widget.types.map((type) => type.id).toSet(),
                    ),
                    child: const Text('전체 선택'),
                  ),
                  TextButton(
                    key: const ValueKey('quadratic-clear'),
                    onPressed: () => setState(() => _selected.clear()),
                    child: const Text('전체 해제'),
                  ),
                  const Spacer(),
                  Text(
                    '${_selected.length}/${widget.types.length}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
              Flexible(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.8,
                  padding: const EdgeInsets.only(top: 2, bottom: 10),
                  children: [
                    for (final type in widget.types)
                      InkWell(
                        key: ValueKey('quadratic-type-${type.id}'),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _toggle(type.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: _selected.contains(type.id)
                                ? const Color(0xFF2C8192)
                                : Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selected.contains(type.id)
                                  ? Colors.white70
                                  : Colors.white24,
                            ),
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _selected.contains(type.id),
                                onChanged: (_) => _toggle(type.id),
                                activeColor: Colors.white,
                                checkColor: const Color(0xFF2C8192),
                                side: const BorderSide(color: Colors.white70),
                              ),
                              Expanded(
                                child: Text(
                                  type.labelKo,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('취소'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const ValueKey('quadratic-start'),
                    onPressed: _selected.isEmpty
                        ? null
                        : () => Navigator.pop(
                              context,
                              QuadraticTypeSelection(
                                typeIds: [
                                  for (final type in widget.types)
                                    if (_selected.contains(type.id)) type.id,
                                ],
                              ),
                            ),
                    child: const Text('문제 시작'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
