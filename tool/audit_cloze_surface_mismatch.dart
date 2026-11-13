// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:morpheusmath/features/word_training/data/cloze_surface_form.dart';
import 'package:morpheusmath/features/word_training/domain/word_cloze_data.dart';

/// cloze blank_form vs 런타임 정답 표면형 / 문장 문맥 불일치 감사.
///
/// 사용: `dart run tool/audit_cloze_surface_mismatch.dart`
void main() {
  final dir = Directory('assets/words');
  var files = 0;
  var checked = 0;
  final issues = <String>[];

  for (final entity in dir.listSync().whereType<File>()) {
    if (!entity.path.endsWith('.json')) continue;
    files++;
    final root = jsonDecode(entity.readAsStringSync()) as Map<String, dynamic>;
    final themes = (root['themes'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    for (final theme in themes) {
      final groups =
          (theme['groups'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      for (final g in groups) {
        final clozeMap = g['cloze'] as Map?;
        if (clozeMap == null) continue;
        final essential = (g['essential'] as Map?)?.cast<String, dynamic>();
        final lemma = essential?['en'] as String? ??
            (g['en'] as String?) ??
            '?';
        checked++;
        try {
          final cloze = WordClozeData.fromJson(
            clozeMap.cast<String, dynamic>(),
          );
          final surface = ClozeSurfaceForm.surfaceForTarget(
            lemma: lemma,
            essentialLemma: lemma,
            cloze: cloze,
          );
          final blank = cloze.blankForm.trim();
          final name = entity.uri.pathSegments.last;

          // blank가 문장/예문과 맞는지
          final main = (g['mainExample'] as String?) ?? '';
          if (blank.isNotEmpty &&
              main.isNotEmpty &&
              !main.toLowerCase().contains(blank.toLowerCase())) {
            issues.add(
              '$name | $lemma: blank_form "$blank" not in mainExample',
            );
          }

          // agreement-only 구식 계산과 런타임 정답이 다르면 데이터 점검 권장
          final agrOnly = ClozeSurfaceForm.surface(
            lemma: lemma,
            forms: cloze.verbForms,
            agreement: cloze.agreement,
          );
          if (blank.isNotEmpty &&
              _norm(blank) != _norm(agrOnly) &&
              _norm(surface) == _norm(blank)) {
            // 런타임이 blank를 따르므로 학습은 OK. agreement 메타만 오래된 경우.
            // 문장 강제 문맥이면 agreement 수정 권장.
            final forced = ClozeSurfaceForm.resolveAgreement(cloze);
            if (forced.usage != cloze.agreement.usage ||
                forced.tense != cloze.agreement.tense) {
              issues.add(
                '$name | $lemma: agreement outdated '
                '(${cloze.agreement.usage}/${cloze.agreement.tense} → '
                '${forced.usage}/${forced.tense}); '
                'blank="$blank" agrOnly="$agrOnly" runtime="$surface"\n'
                '  ${cloze.sentence}',
              );
            }
          }

          // 런타임 정답이 blank와 다르면(문장 강제) blank 수정도 검토
          if (blank.isNotEmpty && _norm(surface) != _norm(blank)) {
            issues.add(
              '$name | $lemma: runtime "$surface" != blank_form "$blank"\n'
              '  ${cloze.sentence}',
            );
          }
        } catch (e) {
          issues.add(
            '${entity.uri.pathSegments.last} | $lemma: parse error $e',
          );
        }
      }
    }
  }

  print('Scanned $files files, $checked cloze groups');
  if (issues.isEmpty) {
    print('OK — no cloze surface mismatches flagged');
    return;
  }
  print('FLAGGED ${issues.length}:');
  for (final i in issues) {
    print(' - $i');
  }
  // 정보성 감사 — 종료 코드 0 (CI 하드페일 원하면 exit(1))
}

String _norm(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
