// Read-only CLI: dart run tool/check_informatics_txt.dart concept.txt practice.txt
import 'dart:io';

import 'package:morpheusmath/features/informatics/domain/informatics_concept_txt.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';

void main(List<String> args) {
  if (args.length >= 2 && args.first == '--catalog') {
    exitCode =
        args.length == 2 ||
            (args.length == 3 && args.last == '--require-practice')
        ? _checkCatalog(args[1], requirePractice: args.length == 3)
        : 64;
    return;
  }
  if (args.length != 2) {
    stderr.writeln(
      '사용: dart run tool/check_informatics_txt.dart <개념.txt> <평가.practice.txt>',
    );
    exitCode = 64;
    return;
  }
  bool assetExists(String path) => File(path).existsSync();
  var current = args.first;
  try {
    final manifest = File('pubspec.yaml');
    final assetPattern = RegExp(r'^\s*-\s*(assets/\S*/)\s*$');
    final assetDirs = <String>{
      if (manifest.existsSync())
        for (final line in manifest.readAsLinesSync())
          if (assetPattern.firstMatch(line) case final m?) m[1]!,
    };
    _auditConcept(current, File(current).readAsStringSync());
    final concept = parseInformaticsConcept(
      File(current).readAsStringSync(),
      imageExists: assetExists,
      assetDirs: assetDirs,
    );
    for (final issue in concept.warnings) {
      stdout.writeln('$current:$issue');
    }
    current = args.last;
    final practice = parseInformaticsPractice(
      File(current).readAsStringSync(),
      expectedUnit: concept.lesson.unitId,
      imageExists: (path) =>
          assetExists(path) &&
          (assetDirs.isEmpty ||
              assetDirs.contains(path.substring(0, path.lastIndexOf('/') + 1))),
    );
    final counts = InformaticsPracticeStage.values
        .map((s) => '${s.label} ${practice.pool(s).length}')
        .join(' · ');
    stdout.writeln(
      '${concept.lesson.unitId}: 개념 ${concept.lesson.plan!.steps.length}단계 · ${practice.sources.length}개 자료 · $counts',
    );
  } on FormatException catch (e) {
    stderr.writeln('$current: ${e.message}');
    exitCode = 1;
  } on FileSystemException catch (e) {
    stderr.writeln('$current: ${e.message}');
    exitCode = 1;
  }
}

// Catalogue check uses the same lesson parser as the app. No writes.
int _checkCatalog(String folder, {required bool requirePractice}) {
  final root = Directory(folder);
  final units = Directory('${root.path}/units');
  final pilot = File('${root.path}/INF-01.txt');
  final files = [
    pilot,
    if (units.existsSync())
      ...units.listSync().whereType<File>().where(
        (f) => RegExp(r'^INF-\d{2}\.txt$').hasMatch(f.uri.pathSegments.last),
      ),
  ]..sort((a, b) => a.uri.pathSegments.last.compareTo(b.uri.pathSegments.last));
  final found = <String>{};
  var errors = 0;
  var stepCount = 0;
  var promptCount = 0;

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    try {
      if (!found.add(name)) throw const FormatException('중복 단원 파일');
      final raw = file.readAsStringSync();
      _auditConcept(name, raw);

      final concept = parseInformaticsConcept(raw);
      final lesson = concept.lesson;
      if (name != '${lesson.unitId}.txt') {
        throw FormatException('파일과 단원 ID가 일치하지 않아요: ${lesson.unitId}');
      }
      final steps = lesson.plan!.steps;
      final prompts = steps
          .expand((step) => step.beats)
          .where((beat) => beat.prompt != null)
          .length;
      final expectedSteps = RegExp(
        r'^##[ \t]*(?:Step\s+\d+|인트로)(?=\s|$)',
        multiLine: true,
        caseSensitive: false,
      ).allMatches(raw).length;
      final expectedPrompts = RegExp(
        r'^물음\s*[:：]',
        multiLine: true,
      ).allMatches(raw).length;
      if (steps.length != expectedSteps || prompts != expectedPrompts) {
        throw FormatException(
          '개념 페이지/물음 누락: ${steps.length}/$expectedSteps, $prompts/$expectedPrompts',
        );
      }
      for (final issue in concept.warnings) {
        stdout.writeln('$name:$issue');
      }
      stepCount += steps.length;
      promptCount += prompts;
      stdout.writeln(
        '${lesson.unitId} ${lesson.title}: ${steps.length}단계 · 개념 내 물음 $prompts개',
      );
    } on FormatException catch (e) {
      stderr.writeln('$name: ${e.message}');
      errors++;
    } on FileSystemException catch (e) {
      stderr.writeln('$name: ${e.message}');
      errors++;
    }
  }
  for (var index = 1; index <= 30; index++) {
    final name = 'INF-${index.toString().padLeft(2, '0')}.txt';
    if (!found.contains(name)) {
      stderr.writeln('$name: 파일 없음');
      errors++;
    }
  }
  final requiredIds = [
    for (var i = 1; i <= 30; i++) 'INF-${i.toString().padLeft(2, '0')}',
  ];
  final practiceIds = {
    ...requiredIds,
    for (final name in found) name.replaceFirst('.txt', ''),
  }.toList()..sort();
  var banks = 0;
  var questions = 0;
  for (final id in practiceIds) {
    final bank = File(
      id == 'INF-01'
          ? '${root.path}/INF-01.practice.txt'
          : '${units.path}/$id.practice.txt',
    );
    if (!bank.existsSync()) {
      if (requirePractice && requiredIds.contains(id)) {
        stderr.writeln('$id 별도 평가 파일 없음');
        errors++;
      }
      continue;
    }
    if (!found.contains('$id.txt')) {
      stderr.writeln('$id 평가 파일에 대응하는 개념 TXT가 없어요.');
      errors++;
      continue;
    }
    try {
      final practice = parseInformaticsPractice(
        bank.readAsStringSync(),
        expectedUnit: id,
        imageExists: (p) => File(p).existsSync(),
      );
      verifyInformaticsPracticePlan(practice);
      banks++;
      questions += practice.questions.length;
      final counts = InformaticsPracticeStage.values
          .map((s) => '${s.label} ${practice.pool(s).length}')
          .join(' · ');
      stdout.writeln('$id 별도 평가: $counts');
    } on FormatException catch (e) {
      stderr.writeln('${bank.path}: ${e.message}');
      errors++;
    } on FileSystemException catch (e) {
      stderr.writeln('${bank.path}: ${e.message}');
      errors++;
    }
  }
  stdout.writeln('정보 평가 은행: $banks개 단원 · $questions문항');

  stdout.writeln(
    '정보 카탈로그: ${found.length}개 파일 · 개념 $stepCount단계 · 개념 내 물음 $promptCount개 · 오류 $errors',
  );
  return errors == 0 ? 0 : 1;
}

void _auditConcept(String name, String raw) {
  final seen = <String>{};
  String? hint;
  var hintLine = 0;
  final lines = raw.split(RegExp(r'\r?\n'));
  final speaker = RegExp(r'^(?:호롱이?|학생)\s*[:：]\s*(.+)$');
  final hintField = RegExp(r'^힌트\s*[:：]\s*(.+)$');
  final solution = RegExp(r'^풀이\s*[:：]\s*(.+)$');
  String fingerprint(String s) => s.replaceAll(RegExp(r'[\s.!?。！？]'), '');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.startsWith('##') || line.startsWith('물음:')) hint = null;
    if (speaker.firstMatch(line) case final m?) {
      if (!seen.add(fingerprint(m[1]!))) {
        stdout.writeln('$name:${i + 1}: [대사 중복] $line');
      }
    }
    if (hintField.firstMatch(line) case final m?) {
      hint = fingerprint(m[1]!);
      hintLine = i + 1;
    }
    if (solution.firstMatch(line) case final m?) {
      if (hint case final h?
          when h.length >= 8 && fingerprint(m[1]!).contains(h)) {
        stdout.writeln('$name:$hintLine: [힌트 중복] 풀이 문장을 그대로 사용했어요.');
      }
      hint = null;
    }
  }
}
