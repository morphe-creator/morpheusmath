import 'dart:io';
import '../lib/templates/practice_txt/practice_txt.dart';

void main(List<String> args) {
  final partial = args.contains('--partial');
  final courses = [
    (
      'ESYS22',
      15,
      '지구시스템과학',
      'assets/science/earth_system_science_2022',
      'docs/science/earth_system_science_2022',
    ),
    (
      'WCG',
      13,
      '세계시민과 지리',
      'assets/social/electives_2022',
      'docs/world_citizenship_geography_2022',
    ),
  ];
  var problems = 0;
  var checked = 0;
  for (final (prefix, count, title, assets, docs) in courses) {
    final pattern = RegExp('^$prefix-[0-9]{2}\$');
    for (var i = 1; i <= count; i++) {
      final id = '$prefix-' + i.toString().padLeft(2, '0');
      try {
        final canonical = File('$docs/$id.txt');
        final practice = File('$docs/$id.practice.txt');
        if (!canonical.existsSync() && !practice.existsSync() && partial)
          continue;
        final concept = canonical.readAsStringSync();
        final raw = practice.readAsStringSync();
        for (final (name, content) in [
          ('$id.txt', concept),
          ('$id.practice.txt', raw),
        ]) {
          final appFile = File('$assets/$name');
          if (!appFile.existsSync() && partial) continue;
          if (appFile.readAsStringSync() != content)
            throw FormatException('runtime differs: $name');
        }
        final normalized = concept.replaceAll('\r\n', '\n');
        if (!normalized.split('\n').contains('@교과 $title') ||
            !normalized.split('\n').contains('@unit $id') ||
            !RegExp(
              r'^##\s+(?:Step\s+\d+\s+)?마지막 정리',
              multiLine: true,
            ).hasMatch(normalized) ||
            !normalized.contains('\n표:') &&
                !normalized.contains('\n그림:') &&
                !normalized.contains('\n그래프:')) {
          throw const FormatException('missing subject/unit/recap/visual');
        }
        final bank = parsePracticeTxt(
          raw,
          expectedUnit: id,
          unitPattern: pattern,
          imageExists: (path) => File(path).existsSync(),
        );
        final totals = [
          for (final stage in PracticeStage.values)
            bank.pool(stage).length + bank.statementPool(stage).length,
        ];
        if (totals[0] < 10 || totals.skip(1).any((n) => n == 0))
          throw FormatException('missing stage: $totals');
        final concepts = RegExp(
          r'^물음\s*[:：]',
          multiLine: true,
        ).allMatches(normalized).length;
        if (concepts < 4) throw const FormatException('missing concept checks');
        checked++;
        stdout.writeln('$id checks=$concepts stages=$totals');
      } catch (e) {
        problems++;
        stderr.writeln('$id: $e');
      }
    }
  }
  stdout.writeln('checked=$checked unresolved=$problems');
  exitCode = problems == 0 ? 0 : 1;
}
