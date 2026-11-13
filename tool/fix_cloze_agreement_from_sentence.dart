// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:morpheusmath/features/word_training/data/cloze_surface_form.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';

/// 문장 문맥(will/to/did…)에 맞게 cloze.agreement.usage/tense를 갱신.
///
/// 사용: `dart run tool/fix_cloze_agreement_from_sentence.dart`
void main() {
  final dir = Directory('assets/words');
  var filesTouched = 0;
  var groupsFixed = 0;

  for (final entity in dir.listSync().whereType<File>()) {
    if (!entity.path.endsWith('.json')) continue;
    final root =
        jsonDecode(entity.readAsStringSync()) as Map<String, dynamic>;
    final themes =
        (root['themes'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    var changed = false;

    for (final theme in themes) {
      final groups =
          (theme['groups'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      for (final g in groups) {
        final clozeMap = g['cloze'];
        if (clozeMap is! Map) continue;
        final cloze = WordClozeData.fromJson(
          clozeMap.cast<String, dynamic>(),
        );
        final wc =
            (cloze.agreement.wordClass).toLowerCase();
        // 동사 cloze만 문장 문맥으로 agreement 보정
        if (wc != 'verb' && wc.isNotEmpty) continue;

        final resolved = ClozeSurfaceForm.resolveAgreement(cloze);
        if (resolved.usage == cloze.agreement.usage &&
            resolved.tense == cloze.agreement.tense) {
          continue;
        }
        // 문장이 원형 등을 강제할 때만 갱신
        if (resolved.usage != 'bare_infinitive' &&
            resolved.usage != 'infinitive') {
          continue;
        }

        final agr =
            (clozeMap['agreement'] as Map).cast<String, dynamic>();
        final en = (g['essential'] as Map?)?['en'] ?? '?';
        print(
          '${entity.uri.pathSegments.last} | $en: '
          '${cloze.agreement.usage}/${cloze.agreement.tense} → '
          '${resolved.usage}/${resolved.tense}',
        );
        agr['usage'] = resolved.usage;
        agr['tense'] = resolved.tense;
        // word_class는 건드리지 않음 (modifier/adjective 보존)
        changed = true;
        groupsFixed++;
      }
    }

    if (changed) {
      entity.writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert(root)}\n',
      );
      filesTouched++;
    }
  }

  print('Done. files=$filesTouched groupsFixed=$groupsFixed');
}
