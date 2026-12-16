import 'package:morpheusmath/features/duel/domain/duel_models.dart';
import 'package:morpheusmath/features/science/data/mech_energy/ey_plain_text.dart';
import 'package:morpheusmath/features/science/data/mech_energy/mech_energy_catalog.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

import 'generated/revised_duel_electives.dart';

/// New content available in selected-topic rooms only.
/// This registry does not change the ranked arithmetic channels, homework
/// pickers, or any grade's compulsory diagnostic defaults.
abstract final class RevisedDuelElectives {
  static final _requiredMaterial = RegExp(
    r'(?:위의?|아래의?|다음(?:의)?|제시된|왼쪽(?:의)?|오른쪽(?:의)?)\s*(?:그림|그래프|삽화|사진|지도|표|자료)|〈자료|<자료',
  );
  static final _formulaPlaceholder = RegExp(r'\\(?:frac|sqrt|vec|dfrac)|[{}]');
  static const minStandaloneItems = 10;

  static final Map<String, RevisedDuelUnit> units = Map.unmodifiable({
    ...revisedDuelElectiveBank,
    for (final unit in MechEnergyCatalog.units)
      if (_fromMechanicalUnit(unit.topicId).length >= minStandaloneItems)
        'revised-science:' + unit.topicId: (
          course: '역학과 에너지',
          title: unit.title,
          science: true,
          items: _fromMechanicalUnit(unit.topicId),
        ),
  });

  static bool _isSupported(HomeworkSubject subject, RevisedDuelUnit unit) =>
      (subject == HomeworkSubject.science && unit.science) ||
      (subject == HomeworkSubject.social && !unit.science);

  static Map<String, List<(String id, String title)>> coursesFor(
    HomeworkSubject subject,
  ) {
    final result = <String, List<(String, String)>>{};
    for (final entry in units.entries) {
      final unit = entry.value;
      if (!_isSupported(subject, unit)) continue;
      (result[unit.course] ??= []).add((entry.key, unit.title));
    }
    return result;
  }

  /// Null means this registry does not own the requested stage and the
  /// existing homework/duel bank should still be checked.
  static List<DuelQuestion>? itemsFor(HomeworkSubject subject, String stageId) {
    final unit = units[stageId];
    if (unit == null) return null;
    return _isSupported(subject, unit) ? unit.items : const [];
  }

  static List<DuelQuestion> _fromMechanicalUnit(String topic) {
    final unit = MechEnergyCatalog.units.firstWhere(
      (unit) => unit.topicId == topic,
    );
    final out = <DuelQuestion>[];
    final seen = <String>{};
    for (final item in [...unit.practiceItems, ...unit.conceptItems]) {
      final prompt = EyPlainText.of(item.stem).trim();
      final raw = [for (final s in item.choices) EyPlainText.of(s).trim()];
      final ox =
          item.isOx && raw.first.startsWith('O') && raw.last.startsWith('X');
      if (item.figureId != null ||
          item.choiceFigureIds.isNotEmpty ||
          _requiredMaterial.hasMatch(prompt) ||
          prompt.isEmpty ||
          prompt.length > 420 ||
          _formulaPlaceholder.hasMatch(prompt) ||
          raw.length < 2 ||
          raw.length > 5 ||
          raw.any((s) => s.isEmpty || _formulaPlaceholder.hasMatch(s)) ||
          raw.toSet().length != raw.length ||
          item.correctIndex < 0 ||
          item.correctIndex >= raw.length ||
          !seen.add(prompt.replaceAll(RegExp(r'\s+'), '')))
        continue;
      out.add(
        DuelQuestion(
          id: '$topic:' + item.id,
          prompt: ox ? '다음 문장의 옳고 그름을 판단하세요.\n$prompt' : prompt,
          sentence: '',
          options: ox ? const ['O', 'X'] : raw,
          correctIndex: item.correctIndex,
        ),
      );
    }
    return List.unmodifiable(out);
  }
}
