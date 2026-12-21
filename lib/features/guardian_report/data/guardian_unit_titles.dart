import 'package:morpheusmath/features/history/data/history_forest.dart';
import 'package:morpheusmath/features/history/data/history_world_catalog.dart';
import 'package:morpheusmath/features/learning_status/domain/learning_status_models.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/social/presentation/homework_stage_tree_picker.dart';

/// Resolves names for display only. Never changes the saved identity of a record.
abstract final class GuardianUnitTitles {
  static final _officialHistory = _historyTitles();
  static final _math = {
    for (final level in allSkillLevels) level.id: level.titleKo,
  };
  static final _science = _titles(HomeworkCurriculumTrees.scienceTree());
  static final _social = _titles(HomeworkCurriculumTrees.socialTree());
  static final _korean = _titles([
    ...HomeworkCurriculumTrees.koreanTree(),
    ...HomeworkCurriculumTrees.nonfictionTree(),
  ]);
  static final _english = _titles(HomeworkCurriculumTrees.grammarTree());

  static final _historyUnit = RegExp(r'^(HST[12]-\d+)(?:-|$)');
  static final _internalCode = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_:/|.\-]*$');
  static final _numberedHistoryHeading = RegExp(r'^\d+(?:-\d+)+\s+');
  static final _stageSuffixes = RegExp(
    r'(?:[/|:](?:T|P|A|EX|OX|MEMORY|CONCEPT|PRACTICE|EXAM)|-(?:T|P|A))$',
    caseSensitive: false,
  );

  static Map<String, String> _historyTitles() {
    final out = <String, String>{
      for (final unit in historyWorldUnits) unit.id: unit.title,
    };
    for (final zone in HistoryForest.zones) {
      final unit = zone.titleKo.replaceFirst(_numberedHistoryHeading, '');
      out[zone.id] = unit;
      out['hist:${zone.id}'] = unit;
      for (final level in zone.levels) {
        out[level.id] = level.titleKo;
        final topic = HistoryForest.topicIdOf(level.id);
        if (topic != level.id) out.putIfAbsent(topic, () => level.titleKo);
        final base = _historyUnit.firstMatch(level.id)?.group(1);
        if (base != null) out.putIfAbsent(base, () => unit);
      }
    }
    return out;
  }

  static Map<String, String> _titles(Iterable<HomeworkTreeNode> roots) {
    final out = <String, String>{};
    void add(HomeworkTreeNode node) {
      if (node.id.isNotEmpty && node.titleKo.trim().isNotEmpty) {
        out[node.id] = node.titleKo;
      }
      for (final child in node.children) {
        add(child);
      }
    }

    for (final root in roots) {
      add(root);
    }
    return out;
  }

  static bool _isReadable(String s) =>
      s.isNotEmpty &&
      (!_internalCode.hasMatch(s) ||
          (RegExp(r'[A-Za-z]').hasMatch(s) &&
              !RegExp(r'[0-9:/|._-]').hasMatch(s) &&
              s != s.toUpperCase()));

  static String resolve(
    StatusSubject subject,
    String id, {
    String? savedTitle,
  }) {
    final saved = savedTitle?.trim() ?? '';
    final key = id.trim();
    if (_isReadable(saved) && saved != key) return saved;

    final titles = switch (subject) {
      StatusSubject.math => _math,
      StatusSubject.science => _science,
      StatusSubject.social => _social,
      StatusSubject.korean => _korean,
      StatusSubject.english => _english,
      StatusSubject.informatics => const <String, String>{},
    };
    final segments = key.split('|');
    final candidates = <String>{key, if (segments.length >= 2) segments[1]};
    for (final candidate in candidates.toList()) {
      candidates.add(candidate.replaceFirst(_stageSuffixes, ''));
    }
    // Keep the subject-specific catalog separate from the history namespace.
    for (final candidate in candidates) {
      final name =
          (subject == StatusSubject.social
              ? _officialHistory[candidate]
              : null) ??
          titles[candidate];
      if (name != null && name.isNotEmpty) return name;
    }
    if (_isReadable(saved)) return saved;
    if (RegExp(r'[가-힣]').hasMatch(key) && !key.contains('|')) return key;
    return '${subject.labelKo} 단원';
  }
}
