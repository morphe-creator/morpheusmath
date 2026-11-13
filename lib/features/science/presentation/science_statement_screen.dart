import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/data/science_favorite_record.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/domain/science_statement.dart';
import 'package:morpheusmath/features/science/presentation/science_favorites_screen.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_favorite_type_badge.dart';

enum ScienceStatementSource { all, figure, problemType, statement }

String? scienceStatementSourceId(
  ScienceStatement statement,
  ScienceStatementSource source,
) => switch (source) {
  ScienceStatementSource.all => null,
  ScienceStatementSource.figure => statement.figureId,
  ScienceStatementSource.problemType => statement.problemTypeId,
  ScienceStatementSource.statement => statement.id,
};

List<String> scienceStatementSourceIds(
  Iterable<ScienceStatement> statements,
  ScienceStatementSource source,
) {
  final ids = <String>{
    for (final statement in statements)
      ?scienceStatementSourceId(statement, source),
  }.toList()..sort();
  return ids;
}

bool scienceStatementMatchesSource(
  ScienceStatement statement,
  ScienceStatementSource source,
  String sourceId,
) =>
    sourceId.isEmpty || scienceStatementSourceId(statement, source) == sourceId;

class ScienceStatementScreen extends ConsumerStatefulWidget {
  const ScienceStatementScreen({super.key, required this.topicId});

  final String topicId;

  @override
  ConsumerState<ScienceStatementScreen> createState() =>
      _ScienceStatementScreenState();
}

class _ScienceStatementScreenState
    extends ConsumerState<ScienceStatementScreen> {
  var _loading = true;
  Object? _error;
  var _index = 0;
  bool? _selected;
  var _answered = false;
  var _onlyFavorites = false;
  var _onlyWrong = false;
  var _source = ScienceStatementSource.all;
  var _sourceId = '';
  final Set<String> _wrongIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      if (ScienceHigh1Json.isHigh1Topic(widget.topicId)) {
        await ScienceHigh1Json.loadTopic(widget.topicId);
      } else {
        await ScienceMiddle1Json.loadTopic(widget.topicId);
      }
    } catch (error) {
      _error = error;
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  List<ScienceStatement> get _statements =>
      ScienceHigh1Json.isHigh1Topic(widget.topicId)
      ? ScienceHigh1Json.statementsForTopic(widget.topicId)
      : ScienceMiddle1Json.statementsForTopic(widget.topicId);

  List<ScienceStatement> get _items {
    final favorites = ref.read(scienceFavoriteRecordProvider).all();
    return [
      for (final statement in _statements)
        if ((!_onlyFavorites || favorites.contains(statement.id)) &&
            (!_onlyWrong || _wrongIds.contains(statement.id)) &&
            scienceStatementMatchesSource(statement, _source, _sourceId))
          statement,
    ];
  }

  void _resetAnswer() {
    _selected = null;
    _answered = false;
  }

  void _pick(bool value, ScienceStatement statement) {
    if (_answered) return;
    setState(() {
      _selected = value;
      _answered = true;
      if (value != statement.isTrue) _wrongIds.add(statement.id);
    });
  }

  void _move(int delta, int length) {
    if (length == 0) return;
    setState(() {
      _index = (_index + delta).clamp(0, length - 1);
      _resetAnswer();
    });
  }

  void _filtersChanged(VoidCallback update) {
    setState(() {
      update();
      _index = 0;
      _resetAnswer();
    });
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('O/X 지문 DB'),
          actions: [
            IconButton(
              tooltip: '다시 보기 목록',
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => const ScienceFavoritesScreen(),
                  ),
                );
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.star_outline_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Text(
                    '지문을 불러오지 못했어요.\n$_error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                )
              : _body(),
        ),
      ),
    );
  }

  Widget _body() {
    final items = _items;
    final safeIndex = items.isEmpty ? 0 : _index.clamp(0, items.length - 1);
    if (_index != safeIndex) _index = safeIndex;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<ScienceStatementSource>(
                value: _source,
                dropdownColor: const Color(0xFF1B2433),
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(
                    value: ScienceStatementSource.all,
                    child: Text('전체 출처'),
                  ),
                  DropdownMenuItem(
                    value: ScienceStatementSource.figure,
                    child: Text('FG 그림'),
                  ),
                  DropdownMenuItem(
                    value: ScienceStatementSource.problemType,
                    child: Text('PT 유형'),
                  ),
                  DropdownMenuItem(
                    value: ScienceStatementSource.statement,
                    child: Text('ST 지문'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  _filtersChanged(() {
                    _source = value;
                    _sourceId = '';
                  });
                },
              ),
              if (_source != ScienceStatementSource.all)
                DropdownButton<String>(
                  value: _sourceId,
                  dropdownColor: const Color(0xFF1B2433),
                  style: const TextStyle(color: Colors.white),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(switch (_source) {
                        ScienceStatementSource.figure => '전체 FG',
                        ScienceStatementSource.problemType => '전체 PT',
                        ScienceStatementSource.statement => '전체 ST',
                        ScienceStatementSource.all => '전체 출처',
                      }),
                    ),
                    for (final id in scienceStatementSourceIds(
                      _statements,
                      _source,
                    ))
                      DropdownMenuItem(value: id, child: Text(id)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      _filtersChanged(() => _sourceId = value);
                    }
                  },
                ),
              FilterChip(
                label: const Text('즐겨찾기만'),
                selected: _onlyFavorites,
                onSelected: (value) =>
                    _filtersChanged(() => _onlyFavorites = value),
              ),
              FilterChip(
                label: const Text('틀린 것만'),
                selected: _onlyWrong,
                onSelected: (value) =>
                    _filtersChanged(() => _onlyWrong = value),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  '조건에 맞는 지문이 없어요.',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            )
          else
            Expanded(
              child: _statementCard(items[safeIndex], safeIndex, items.length),
            ),
        ],
      ),
    );
  }

  Widget _statementCard(ScienceStatement statement, int index, int total) {
    final favorites = ref.read(scienceFavoriteRecordProvider);
    final favorite = favorites.isFavorite(statement.id);
    final correct = _answered && _selected == statement.isTrue;
    return Card(
      color: const Color(0xFF172033),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${index + 1}/$total',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(width: 10),
                const ScienceFavoriteTypeBadge(
                  type: ScienceFavoriteType.statement,
                ),
                const Spacer(),
                IconButton(
                  tooltip: favorite ? '즐겨찾기 제거' : '즐겨찾기 추가',
                  onPressed: () async {
                    await favorites.toggle(
                      statement.id,
                      type: ScienceFavoriteType.statement,
                    );
                    if (mounted) setState(() {});
                  },
                  icon: Icon(
                    favorite ? Icons.star_rounded : Icons.star_border_rounded,
                    color: favorite ? const Color(0xFFFFD54F) : Colors.white70,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      statement.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        height: 1.5,
                      ),
                    ),
                    if (_answered) ...[
                      const SizedBox(height: 18),
                      Text(
                        correct ? '맞았어요.' : '다시 확인해 보자.',
                        style: TextStyle(
                          color: correct
                              ? const Color(0xFF81C784)
                              : const Color(0xFFE57373),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      if (!statement.isTrue &&
                          statement.correction.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          '바른 문장\n${statement.correction}',
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        '이유\n${statement.reason}',
                        style: const TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (!_answered)
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _pick(true, statement),
                      child: const Text('O'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _pick(false, statement),
                      child: const Text('X'),
                    ),
                  ),
                ],
              )
            else
              Row(
                children: [
                  TextButton(
                    onPressed: index > 0 ? () => _move(-1, total) : null,
                    child: const Text('이전'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: index + 1 < total ? () => _move(1, total) : null,
                    child: const Text('다음'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
