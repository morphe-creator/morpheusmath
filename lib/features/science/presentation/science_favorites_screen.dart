import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/data/science_favorite_record.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_statement.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_favorite_type_badge.dart';

/// 다시 보기(즐겨찾기) 목록. 종류 딱지가 붙고, 종류별로 걸러 볼 수 있다.
class ScienceFavoritesScreen extends ConsumerStatefulWidget {
  const ScienceFavoritesScreen({super.key});

  @override
  ConsumerState<ScienceFavoritesScreen> createState() =>
      _ScienceFavoritesScreenState();
}

/// 항목 id → 화면에 보일 문장. 못 찾으면 id만 보인다.
Map<String, String> scienceFavoriteTexts({
  required Iterable<Map<String, List<ScienceDualPage>>> pages,
  required Iterable<Map<String, List<SciencePredictItem>>> items,
  required Iterable<Map<String, List<ScienceStatement>>> statements,
}) {
  final out = <String, String>{};
  for (final byTopic in pages) {
    for (final list in byTopic.values) {
      for (final page in list) {
        for (final check in page.shortChecks) {
          out[check.id] = check.question;
        }
      }
    }
  }
  for (final byTopic in items) {
    for (final list in byTopic.values) {
      for (final item in list) {
        out[item.id] = item.question;
      }
    }
  }
  for (final byTopic in statements) {
    for (final list in byTopic.values) {
      for (final statement in list) {
        out[statement.id] = statement.text;
      }
    }
  }
  return out;
}

class _ScienceFavoritesScreenState
    extends ConsumerState<ScienceFavoritesScreen> {
  Map<String, String> _texts = const {};
  bool _loading = true;
  ScienceFavoriteType? _filter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // 문장을 못 읽어도 목록(id와 종류)은 그대로 보여 준다.
    try {
      final middle1 = await ScienceMiddle1Json.loadAll();
      final high1 = await ScienceHigh1Json.loadAll();
      _texts = scienceFavoriteTexts(
        pages: [
          for (final unit in middle1) unit.pagesByTopic,
          for (final unit in high1) unit.pagesByTopic,
        ],
        items: [
          for (final unit in middle1) ...[
            unit.practiceByTopic,
            unit.examByTopic,
            unit.advancedByTopic,
          ],
          for (final unit in high1) ...[
            unit.practiceByTopic,
            unit.examByTopic,
            unit.advancedByTopic,
          ],
        ],
        statements: [
          for (final unit in middle1) unit.statementsByTopic,
          for (final unit in high1) unit.statementsByTopic,
        ],
      );
    } catch (_) {
      _texts = const {};
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('다시 보기')),
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _body(),
        ),
      ),
    );
  }

  Widget _body() {
    final record = ref.read(scienceFavoriteRecordProvider);
    final grouped = record.byType();
    if (grouped.isEmpty) {
      return const Center(
        child: Text(
          '아직 다시 보기에 담은 항목이 없어요.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
    final total = grouped.values.fold<int>(0, (sum, ids) => sum + ids.length);
    final selected = _filter != null && grouped.containsKey(_filter)
        ? _filter
        : null;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: Text('전체 $total'),
              selected: selected == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
            for (final entry in grouped.entries)
              ChoiceChip(
                key: ValueKey('science-favorite-filter-${entry.key.name}'),
                label: Text('${entry.key.labelKo} ${entry.value.length}'),
                selected: selected == entry.key,
                onSelected: (_) => setState(() => _filter = entry.key),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (final entry in grouped.entries)
          if (selected == null || selected == entry.key)
            for (final id in entry.value) _tile(record, entry.key, id),
      ],
    );
  }

  Widget _tile(
    ScienceFavoriteRecord record,
    ScienceFavoriteType type,
    String id,
  ) {
    final text = _texts[id];
    return Card(
      key: ValueKey('science-favorite-item-$id'),
      color: const Color(0xFF172033),
      child: ListTile(
        title: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ScienceFavoriteTypeBadge(type: type),
          ),
        ),
        subtitle: Text(
          text ?? id,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, height: 1.4),
        ),
        trailing: IconButton(
          tooltip: '다시 보기에서 제거',
          onPressed: () async {
            await record.toggle(id);
            if (mounted) setState(() {});
          },
          icon: const Icon(Icons.star_rounded, color: Color(0xFFFFD54F)),
        ),
      ),
    );
  }
}
