import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/function_definition_practice.dart';

class FunctionTypeSelection {
  const FunctionTypeSelection({required this.typeIds, required this.count});

  final List<String> typeIds;
  final int count;
}

/// 함수 연습에서 유형을 하나, 여러 개, 또는 전부 고른다.
/// 기본값은 함수1이다. 함수2는 여덟 유형과 기존 여섯 유형의 숫자 연습 문구를 넘긴다.
class FunctionDefinitionTypeSheet extends StatefulWidget {
  const FunctionDefinitionTypeSheet({
    super.key,
    required this.scores,
    this.types = FunctionDefinitionPractice.types,
    this.drillSourceIds = FunctionDefinitionPractice.drillSourceIds,
    this.groupLabel = '열한 유형',
    this.perTypeCount = FunctionDefinitionPractice.perTypeCount,
    this.passCorrect = FunctionDefinitionPractice.passCorrect,
    this.drillNote = ' 숫자 연습은 함숫값, 유리식, 구간식의 수를 바꾼 문제이고 통과 기록에는 들어가지 않아.',
    this.fixedSessionCount,
    this.sessionMin = FunctionDefinitionPractice.sessionMin,
    this.sessionMax = FunctionDefinitionPractice.sessionMax,
    this.initialSessionCount = FunctionDefinitionPractice.sessionCount,
    this.unlockHint,
  });

  final Map<String, FunctionTypeScore> scores;
  final List<FunctionDefinitionType> types;
  final List<String> drillSourceIds;
  final String groupLabel;
  final int perTypeCount;
  final int passCorrect;
  final String drillNote;

  /// null이 아니면 한 회 문항 수를 이 값으로 고정하고 조절 버튼을 숨긴다.
  final int? fixedSessionCount;
  final int sessionMin;
  final int sessionMax;
  final int initialSessionCount;

  /// 해금 안내. null이면 유형 전부 통과 문구(24·25 기본)를 쓴다.
  final String? unlockHint;

  @override
  State<FunctionDefinitionTypeSheet> createState() =>
      _FunctionDefinitionTypeSheetState();
}

class _FunctionDefinitionTypeSheetState
    extends State<FunctionDefinitionTypeSheet> {
  final _selected = <String>{};

  late int _questionCount;

  int get _roundCount => widget.fixedSessionCount ?? _questionCount;

  int get _minCount => widget.fixedSessionCount ?? widget.sessionMin;

  int get _maxCount => widget.fixedSessionCount ?? widget.sessionMax;

  @override
  void initState() {
    super.initState();
    _questionCount = widget.fixedSessionCount ?? widget.initialSessionCount;
  }

  List<String> get _drillIds => [
    for (final type in widget.types)
      if (_selected.contains(type.id) &&
          widget.drillSourceIds.contains(type.id))
        type.id,
  ];

  int get _drillCount => _drillIds.length * widget.perTypeCount;

  @override
  Widget build(BuildContext context) {
    final types = widget.types;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    return Material(
      color: const Color(0xFF1A3A4A),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  children: [
                    const Text(
                      '유형을 골라.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.fixedSessionCount != null
                          ? '한 회는 ${widget.fixedSessionCount}문항이야. '
                                '한 유형만 고르면 묻는 방식을 섞어 풀고, '
                                '여러 유형을 고르면 그 문항을 고르게 나눠. '
                                '전부를 고르면 서로 다른 유형이 최대한 나와.'
                          : '한 회 기본은 ${widget.initialSessionCount}문항이고, '
                                '${widget.sessionMin}문항부터 ${widget.sessionMax}문항까지 '
                                '5개 단위로 고를 수 있어. '
                                '한 유형만 고르면 묻는 방식을 섞어 풀고, '
                                '여러 유형을 고르면 문항을 고르게 나눠. '
                                '전부를 고르면 서로 다른 유형이 최대한 나와.',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        OutlinedButton(
                          key: const ValueKey('fn23-select-all'),
                          onPressed: () => setState(() {
                            _selected
                              ..clear()
                              ..addAll(types.map((type) => type.id));
                          }),
                          child: const Text('전체 선택'),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton(
                          onPressed: _selected.isEmpty
                              ? null
                              : () => setState(_selected.clear),
                          child: const Text('선택 해제'),
                        ),
                        const Spacer(),
                        if (widget.fixedSessionCount == null) ...[
                          IconButton(
                            key: const ValueKey('fn23-count-down'),
                            tooltip: '문항 5개 줄이기',
                            onPressed: _questionCount <= _minCount
                                ? null
                                : () => setState(
                                    () => _questionCount -=
                                        FunctionDefinitionPractice.sessionStep,
                                  ),
                            icon: const Icon(Icons.remove_circle_outline),
                            color: Colors.white,
                          ),
                          Text(
                            key: const ValueKey('fn23-count-label'),
                            '$_questionCount문항',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            key: const ValueKey('fn23-count-up'),
                            tooltip: '문항 5개 늘리기',
                            onPressed: _questionCount >= _maxCount
                                ? null
                                : () => setState(
                                    () => _questionCount +=
                                        FunctionDefinitionPractice.sessionStep,
                                  ),
                            icon: const Icon(Icons.add_circle_outline),
                            color: Colors.white,
                          ),
                        ] else
                          Text(
                            '$_roundCount문항',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 2,
                            crossAxisSpacing: 8,
                            childAspectRatio: 3.8,
                          ),
                      itemCount: types.length,
                      itemBuilder: (context, index) {
                        final type = types[index];
                        final checked = _selected.contains(type.id);
                        return InkWell(
                          key: ValueKey('fn23-type-${type.id}'),
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => setState(() {
                            if (checked) {
                              _selected.remove(type.id);
                            } else {
                              _selected.add(type.id);
                            }
                          }),
                          child: Row(
                            children: [
                              Checkbox(
                                value: checked,
                                onChanged: (value) => setState(() {
                                  if (value == true) {
                                    _selected.add(type.id);
                                  } else {
                                    _selected.remove(type.id);
                                  }
                                }),
                                activeColor: const Color(0xFF64D8CB),
                                checkColor: const Color(0xFF12333E),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                              Expanded(
                                child: Text(
                                  '${type.labelKo}\n${_subtitle(type)}',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '유형마다 ${widget.perTypeCount}개 중 '
                      '${widget.passCorrect}개 이상이면 그 유형을 통과해. '
                      '${widget.unlockHint ?? '${widget.groupLabel}이 모두 통과되면 다음 칸이 열려.'}'
                      '${widget.drillSourceIds.isEmpty ? '' : widget.drillNote}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.drillSourceIds.isNotEmpty) ...[
                      OutlinedButton(
                        key: const ValueKey('fn23-drill'),
                        onPressed: _drillIds.isEmpty
                            ? null
                            : () => Navigator.pop(
                                context,
                                FunctionTypeSelection(
                                  typeIds: [
                                    for (final id in _drillIds) 'drill:$id',
                                  ],
                                  count: _drillCount,
                                ),
                              ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF80DEEA)),
                        ),
                        child: Text(
                          _drillIds.isEmpty
                              ? '숫자 연습'
                              : '숫자 연습 · $_drillCount문항',
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilledButton(
                      key: const ValueKey('fn23-start'),
                      onPressed: _selected.isEmpty
                          ? null
                          : () {
                              final ids = [
                                for (final type in types)
                                  if (_selected.contains(type.id)) type.id,
                              ];
                              Navigator.pop(
                                context,
                                FunctionTypeSelection(
                                  typeIds: ids,
                                  count: _roundCount,
                                ),
                              );
                            },
                      child: Text(
                        _selected.isEmpty ? '유형을 골라' : '시작 · $_roundCount문항',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(FunctionDefinitionType type) {
    final score = widget.scores[type.id];
    if (score == null || score.total == 0) {
      return '아직 없음';
    }
    final state = score.passed ? '통과' : '다시 풀기';
    return '최근 ${score.correct}/${score.total} · $state';
  }
}
